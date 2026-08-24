# 05 - Human-in-the-Loop

> **对应官方文档**: [LangGraph Interrupts](https://docs.langchain.com/oss/python/langgraph/interrupts) + [Time Travel](https://docs.langchain.com/oss/python/langgraph/use-time-travel) + [Functional API](https://docs.langchain.com/oss/python/langgraph/functional-api)

## 🎯 学习目标

Agent 在生产场景必须有"人类介入"能力：

1. `interrupt()` — 暂停执行等人工决策
2. `Command(resume=...)` — 恢复执行
3. **动态断点** — 条件性暂停（如金额 > 10000 时）
4. **Time Travel** — 回滚到历史 checkpoint
5. **Editing state** — 人类修改 state 后再继续

## 📖 理论要点

### 1. `interrupt()` — 最简单的暂停

```python
from langgraph.types import interrupt

def sensitive_tool(state):
    # 调用 tool 前先问人
    decision = interrupt({"action": "approve $1000 transfer?"})
    if not decision["approved"]:
        return {"messages": [AIMessage("User declined.")]}
    return do_transfer(state)
```

调用 `interrupt()` 时：
- 图立即**暂停**
- state **自动保存**到 checkpointer
- 返回值作为 `interrupt` 字段传给调用方

### 2. 恢复 — `Command(resume=...)`

```python
from langgraph.types import Command

# 恢复时传入人工决定
app.invoke(
    Command(resume={"approved": True}),
    config={"configurable": {"thread_id": "u1"}},
)
```

### 3. 动态断点 — `interrupt_before` / `interrupt_after`

不需要改节点代码，在 `compile` 时指定：

```python
app = workflow.compile(
    checkpointer=saver,
    interrupt_before=["tools"],     # 每次跑 tools 节点前都暂停
    interrupt_after=["draft_reply"], # draft_reply 后暂停让人审
)
```

### 4. Time Travel

```python
# 获取历史 checkpoint 列表
states = list(app.get_state_history(config))

# 选一个回滚
app.update_state(
    config,
    values={"messages": [...]},  # 修改后的 state
    as_node="some_node",         # 重新从这个节点开始跑
)
```

### 5. Functional API 替代方案 (`@entrypoint` + `@task`)

不想画图？用 Functional API 写控制流：

```python
from langgraph.func import entrypoint, task

@task
def call_llm(messages): return model.invoke(messages)

@entrypoint(checkpointer=saver)
def my_agent(messages):
    while True:
        resp = call_llm(messages).result()
        if not resp.tool_calls:
            break
        # 工具调用
        ...
    return messages
```

适合 "if/for/while" 复杂的控制流，不用画图。

## 🛠️ 本章实操

> **状态**: 待开发

计划添加的 notebook：
- `01-interrupt-basics.ipynb` — `interrupt()` + `Command(resume=...)`
- `02-dynamic-breakpoints.ipynb` — `interrupt_before` / `interrupt_after`
- `03-time-travel.ipynb` — `get_state_history` + `update_state(as_node=)`
- `04-functional-api.ipynb` — `@entrypoint` / `@task`

## ⏭️ 下一步

完成本章后, 进入 [06-streaming](../06-streaming/) 学习如何流式输出 LLM 响应。