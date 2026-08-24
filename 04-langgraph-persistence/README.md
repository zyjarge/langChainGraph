# 04 - LangGraph 持久化 (Persistence)

> **对应官方文档**: [LangGraph Persistence](https://docs.langchain.com/oss/python/langgraph/persistence) + [LangGraph Store](https://docs.langchain.com/oss/python/langgraph/store)

## 🎯 学习目标

把 state 从"内存"扩展到**持久化存储**，让 agent 真正能跨进程、跨重启：

1. Checkpointer 类型 (`InMemorySaver` / `SqliteSaver` / `PostgresSaver` / `RedisSaver`)
2. SqliteSaver 实战（单机）
3. 自定义 checkpointer（pickle 演示）
4. `get_state()` / `update_state()` 操作
5. LangGraph `Store` 做长期 memory（跨 thread、跨用户）

## 📖 理论要点

### Checkpointer 类型对照

| Saver | 独立 pip 包 | 适用 |
|---|---|---|
| `InMemorySaver` | `langgraph` 主包 | 开发/测试 |
| `SqliteSaver` | `langgraph-checkpoint-sqlite` | 单机/个人 |
| `PostgresSaver` | `langgraph-checkpoint-postgres` | 生产 |
| `RedisSaver` | `langgraph-checkpoint-redis` | 分布式 |

**接口完全一样** — 换 saver 业务逻辑零改动。

### 安装

```bash
pip install langgraph                    # InMemorySaver 在主包
pip install langgraph-checkpoint-sqlite  # SQLite
pip install langgraph-checkpoint-postgres
pip install langgraph-checkpoint-redis
```

### 基本用法

```python
from langgraph.checkpoint.sqlite import SqliteSaver

# 进程 1: 写入
with SqliteSaver.from_conn_string("state.db") as saver:
    app = workflow.compile(checkpointer=saver)
    app.invoke({"messages": [HumanMessage("...")]},
               config={"configurable": {"thread_id": "u1"}})

# 进程 2 (重启后): 读取
with SqliteSaver.from_conn_string("state.db") as saver:
    app = workflow.compile(checkpointer=saver)
    app.invoke({"messages": [HumanMessage("...")]},
               config={"configurable": {"thread_id": "u1"}})  # 历史自动恢复
```

### Store vs Checkpointer (正交)

| 维度 | Checkpointer | Store |
|---|---|---|
| 管 | 对话状态 | 长期知识 |
| 范围 | thread 内 | 跨 thread、跨用户 |
| 数据 | messages + 全 state | 任意 key-value |
| 接口 | `app.get_state()` / `app.update_state()` | `store.put/get/search` |

Store 典型用途：
- **Semantic memory**: 用户偏好 ("张三忌海鲜")
- **Episodic memory**: 过去的成功案例
- **Procedural memory**: 行为规则

Store 语义检索需要配 embedding (`init_embeddings("model-name")`)。

## 🛠️ 本章实操

> **状态**: 待开发（演示代码已在 `03-langgraph-stategraph/01-persistence-basics.ipynb` Ch5/Ch6 覆盖）

计划添加的 notebook：
- `01-sqlite-checkpointer.ipynb` — SqliteSaver 实战
- `02-store-semantic-memory.ipynb` — Store 长期记忆
- `03-postgres-checkpointer.ipynb` — PostgresSaver 实战 (需要 Postgres)

## ⏭️ 下一步

完成本章后, 进入 [05-langgraph-hil](../05-langgraph-hil/) 学习 Human-in-the-Loop。