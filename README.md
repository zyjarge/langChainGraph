# LangChain & LangGraph 学习+实践项目

> **目标**: 系统学习 LangChain 1.x + LangGraph 最新版，从入门到生产级 agent 开发。
>
> **理念**: 每个章节都有**理论 (README) + 实操 (notebook)**，所有 notebook 必须真实跑通（验证 `execution_count` 非 None）。

## 📚 课程目录

| # | 章节 | 内容 | 状态 |
|---|---|---|---|
| 00 | [Getting Started](./00-getting-started/) | 环境 + 第一个 ChatModel 调用 | ✅ |
| 01 | [LangChain 1.x Basics](./01-langchain-basics/) | `init_chat_model` / Prompt / Output Parser / LCEL | ✅ |
| 02 | [Tools & Agents](./02-tools-and-agents/) | `@tool` / `bind_tools` / `ToolNode` / ReAct | 📝 设计完成 |
| 03 | [LangGraph StateGraph](./03-langgraph-stategraph/) | state / reducer / node / edge | ✅ |
| 04 | [LangGraph Persistence](./04-langgraph-persistence/) | checkpointer / Store / SqliteSaver | 📝 设计完成 |
| 05 | [LangGraph Human-in-the-Loop](./05-langgraph-hil/) | `interrupt()` / `Command(resume=)` / Time Travel | 📝 设计完成 |
| 06 | [Streaming](./06-streaming/) | `stream` / `astream_events` / event types | 📝 设计完成 |
| 07 | [Production](./07-production/) | LangSmith / 配置化模型 / 部署 | 📝 设计完成 |

> ✅ = 有可运行 notebook | 📝 = 设计文档完成，notebook 待开发

## 🚀 快速开始

### 环境要求

- Python 3.12+
- venv / uv / poetry 任选
- minimax API key（项目默认用此模型测试）

### 安装步骤

```bash
# 1. 克隆/进入项目
cd ~/workspace/langChainGraph

# 2. 创建 venv
python3 -m venv .venv
source .venv/bin/activate

# 3. 安装依赖
pip install -r requirements.txt

# 4. 配置模型 API key
echo "MINIMAX_KEY=sk-cp-..." > .env

# 5. 启动 Jupyter
./start_jupyter.sh
# 浏览器打开 http://localhost:8888
```

## 📁 项目结构

```
langChainGraph/
├── README.md                  ← 本文件
├── requirements.txt           ← 依赖锁定
├── start_jupyter.sh            ← 启动 Jupyter (端口冲突检测 + kill 选项)
├── .env.example                ← 环境变量模板
├── .gitignore
│
├── 00-getting-started/         ← 入门
│   ├── README.md
│   └── 00-smoke-test.ipynb
│
├── 01-langchain-basics/        ← LangChain 1.x 现代 API
│   ├── README.md
│   └── 01-fundamentals.ipynb
│
├── 02-tools-and-agents/         ← Tools & ReAct Agent
│   ├── README.md
│   └── (待开发)
│
├── 03-langgraph-stategraph/    ← StateGraph 核心
│   ├── README.md
│   └── 01-persistence-basics.ipynb
│
├── 04-langgraph-persistence/   ← 持久化
│   └── README.md
│
├── 05-langgraph-hil/           ← Human-in-the-Loop
│   └── README.md
│
├── 06-streaming/               ← Streaming
│   └── README.md
│
└── 07-production/             ← 生产化
    └── README.md
```

## 🎯 学习路径建议

### 路线 A: 速通 (1 周)

1. ✅ **00 + 01**: 跑通环境 + 掌握 LangChain 基础
2. **02**: 写一个能跑的 ReAct agent
3. **03**: 理解 LangGraph 状态图
4. **04**: 让 agent 能记忆 + 持久化

### 路线 B: 进阶 (2-3 周)

速通路线 + 5/6/7 章节完整学习，包括：
- Human-in-the-Loop 设计模式
- Streaming 与实时交互
- LangSmith 可观测性 + 评估
- 部署到 LangGraph Platform

### 路线 C: 实战驱动

直接看 `02-tools-and-agents/`，从"做一个能用的 agent"开始，遇到不懂的回头查 01/03 章节。

## 🔧 实测版本

```python
langchain==1.3.16
langchain-core==1.6.0
langgraph==1.2.11
langchain-anthropic==1.6.1
python==3.12
```

## ⚠️ 重要避坑 (LangChain 1.x)

1. **`RunnableWithMessageHistory` 1.6.0 有 bug**，且官方 1.3.3 已 deprecate → **改用 LangGraph checkpointer + thread_id**
2. **`trim_messages` 1.x 无 `max_messages` 参数** → 用 `max_tokens + token_counter=len` 或手写 trim 函数
3. **LangGraph `StateGraph.invoke` 返回 dict** — model_step 返回 `{"messages": AIMessage}` 时，`r["messages"]` 是单条 AIMessage，直接 `.content`，不要 `[-1]`
4. **`SqliteSaver/PostgresSaver/RedisSaver` 在独立 pip 包** — `langgraph-checkpoint-{sqlite,postgres,redis}`
5. **minimax 后端 quirk**（不适用于真正的 Claude API）:
   - `with_structured_output()` 返回 None → 用 LCEL + PydanticOutputParser
   - `model.invoke([System, H, A, H, A, H])` 混合 history 可能错乱 → history 序列化成文本塞 system

## 📚 参考资料

- [LangChain 官方文档](https://docs.langchain.com/)
- [LangGraph 官方文档](https://langchain-ai.github.io/langgraph/)
- [LangChain v1 Releases](https://docs.langchain.com/oss/python/releases/langchain-v1)
- [LangChain Academy](https://academy.langchain.com/)
- [LangGraph GitHub](https://github.com/langchain-ai/langgraph)

## 🤝 贡献

每个章节的 notebook 必须：
1. 用真实 API 调用验证（不能只是 syntax 正确）
2. 每个 code cell 必须 `execution_count` 非 None（用 `jupyter nbconvert --execute` 验证）
3. 顶部标注 `[旧→新]` / `[全新]` / `[LangChain 必须]` 标签
4. 代码注释清楚、可独立运行

---

🎓 **Happy Learning!**  从第一个 ChatModel 调用，到生产级 Agent 部署——一步一步来。