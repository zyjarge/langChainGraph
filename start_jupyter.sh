#!/usr/bin/env bash
# 启动 Jupyter Notebook，绑定 venv 的 kernel，启动前检测端口占用
set -e
cd "$(dirname "$0")"

# 激活虚拟环境
# shellcheck disable=SC1091
source .venv/bin/activate

PORT="${PORT:-8888}"

# 把 venv 注册为 Jupyter kernel（幂等）
KERNEL_NAME="langchain-study"
python -m ipykernel install --user \
    --name "$KERNEL_NAME" \
    --display-name "Python (langchain-study)" \
    --env "VIRTUAL_ENV=$(pwd)/.venv" \
    --env "PATH=$(pwd)/.venv/bin:$PATH" \
    >/dev/null 2>&1 || true

# --- 端口占用检测 ---
# 找出占用 PORT 的所有 PID（IPv4 / IPv6 都查）
find_pids_on_port() {
    # 优先用 ss（更快）；都拿不到再用 lsof
    local pids
    pids=$(ss -ltnp "sport = :$PORT" 2>/dev/null \
        | sed -nE 's/.*pid=([0-9]+).*/\1/p' | sort -u)
    if [[ -z "$pids" ]] && command -v lsof >/dev/null 2>&1; then
        pids=$(lsof -ti tcp:"$PORT" 2>/dev/null | sort -u)
    fi
    echo "$pids"
}

port_in_use() {
    [[ -n "$(find_pids_on_port)" ]]
}

describe_process() {
    local pid="$1"
    local cmd
    cmd=$(ps -o pid,user,comm,args --pid "$pid" 2>/dev/null | tail -n +2)
    echo "  PID=$pid  $cmd"
}

handle_port_conflict() {
    local pids
    pids="$(find_pids_on_port)"
    [[ -z "$pids" ]] && return 0

    echo ""
    echo "⚠️  端口 $PORT 已被以下进程占用："
    while IFS= read -r pid; do
        [[ -n "$pid" ]] && describe_process "$pid"
    done <<< "$pids"
    echo ""

    # 无 TTY 时 (例如 systemd / cron / 容器里没交互) 默认跳过
    if [[ ! -t 0 ]]; then
        echo "ℹ️  检测到非交互终端，自动 SKIP（不杀进程）。"
        echo "   如需覆盖：执行 PORT=8888 ./start_jupyter.sh 并强制选择 1/2/3"
        return 1
    fi

    local choice
    # PS3 是 select 的提示符
    PS3="请选择 [1-3]: "
    select choice in \
        "Kill 占用进程并继续启动" \
        "换端口启动（输入新端口）" \
        "取消启动"
    do
        case "$REPLY" in
            1)
                echo "🔪 Killing: $pids"
                # shellcheck disable=SC2086
                kill -9 $pids 2>/dev/null || true
                sleep 1
                if port_in_use; then
                    echo "❌ 杀进程后端口仍被占用 (可能没权限)。请检查后再试。"
                    return 1
                fi
                echo "✅ 端口 $PORT 已释放"
                return 0
                ;;
            2)
                local new_port
                while :; do
                    read -rp "请输入新端口 (1024-65535): " new_port
                    if [[ "$new_port" =~ ^[0-9]+$ ]] \
                        && (( new_port >= 1024 && new_port <= 65535 )); then
                        PORT="$new_port"
                        echo "➡️  将使用端口 $PORT"
                        # 递归检查新端口
                        if port_in_use; then
                            echo "⚠️  端口 $PORT 也被占用了。"
                            # 不递归调用，避免 select 套娃；直接再走一次交互
                            handle_port_conflict || return 1
                        fi
                        return 0
                    fi
                    echo "❌ 无效端口，请重试"
                done
                ;;
            3)
                echo "👋 已取消启动"
                return 1
                ;;
            *)
                echo "❌ 无效选项，请输入 1/2/3"
                ;;
        esac
    done
}

# 主流程
if port_in_use; then
    if ! handle_port_conflict; then
        exit 1
    fi
fi

echo ""
echo "✅ Kernel '$KERNEL_NAME' 已注册"
echo "🚀 启动 Jupyter Notebook  http://localhost:$PORT"
echo "   (Ctrl-C 退出)"
echo ""

exec jupyter notebook \
    --ip=0.0.0.0 \
    --port="$PORT" \
    --no-browser \
    --allow-root \
    --IdentityProvider.token='' \
    --ServerApp.password='' \
    --ServerApp.allow_origin='*' \
    --ServerApp.disable_check_xsrf=True \
    --ServerApp.root_dir="$(pwd)"
