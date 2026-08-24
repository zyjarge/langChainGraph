# 03 - LangGraph StateGraph 核心

> **对应官方文档**: [Use the Graph API](https://docs.langchain.com/oss/python/langgraph/use-graph-api) + [Thinking in LangGraph](https://docs.langchain.com/oss/python/langgraph/thinking-in-langgraph)

## 🎯 学习目标

掌握 LangGraph 的 4 大核心构建块：

1. **State** — 图的"共享内存"
2. **Node** — 一个 Python 函数
3. **Edge** — 控制流转
4. **Reducer** — 状态更新规则

## 📖 理论要点

### 1. State — 共享内存

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages

class State(TypedDict):
    # 简单字段: 节点返回值直接覆盖
    messages: Annotated[list, add_messages]  # 带 reducer: 追加
    count: int                                # 无 reducer: 覆盖
```

State 可以是 `TypedDict` / `Pydantic` / `dataclass`，推荐 `TypedDict` 起步。

### 2. Reducer — 决定怎么合并

| Reducer | 行为 |
|---|---|
| 无 (默认) | **覆盖** — 节点返回值替换 state |
| `add_messages` | **追加** — 节点返回的 message 加到列表末尾 |
| `operator.add` | **拼接** — list 拼接 |
| `operator.or_` | **并集** — dict/sset |
| 自定义 lambda | **任意规则** |

**关键陷阱**: `add_messages` 是追加语义，不会替换。如果你要"裁剪历史"，必须**自定义 reducer** 或在 invoke 输入时传 trimmed 数据。

### 3. Node — 一个函数

```python
def my_node(state: State) -> dict:
    # 读
    msgs = state["messages"]
    # 写 (返回值是增量, 不是完整 state)
    return {"messages": [new_message], "count": state["count"] + 1}
```

返回值是 **state 增量**，LangGraph 用 reducer 合并到 state。

### 4. Edge — 控制流转

```python
from langgraph.graph import START, END, StateGraph

workflow = StateGraph(State)
workflow.add_node("agent", my_node)
workflow.add_edge(START, "agent")                       # 入口
workflow.add_edge("agent", END)                          # 出口
workflow.add_conditional_edges(                           # 条件分支
    "agent",
    lambda s: "tools" if s["messages"][-1].tool_calls else END,
    {"tools": "tools", END: END},
)
```

### 5. 进阶 (`langgraph >= 1.2`)

- **retry_policy** — 节点自动重试
- **timeout** — 节点超时
- **error_handler** — 全局错误处理
- **set_node_defaults** — 给所有节点设默认参数
- **Overwrite** — 绕过 reducer 直接覆盖 state

## 🛠️ 本章实操

打开 [`01-persistence-basics.ipynb`](./01-persistence-basics.ipynb) — 这是从 `01-langchain-memory.ipynb` 重命名来的。12/12 cell 真实跑通：

- Ch1: 无 memory 演示
- Ch2: LangGraph checkpointer + thread_id
- Ch3: 自定义 trim 节点
- Ch4: 摘要压缩节点
- Ch5: get_state / update_state 持久化
- Ch6: LangGraph Store 长期记忆

## ⏭️ 下一步

完成本章后, 进入 [04-langgraph-persistence](../04-langgraph-persistence/) 深入持久化（生产级 checkpointer）和 Store 的更多用法。