# 02 - Tools & Agents

> **对应官方文档**: [LangChain Tools](https://docs.langchain.com/oss/python/langchain/tools) + [LangGraph Agents Overview](https://docs.langchain.com/oss/python/langgraph/agents)

## 🎯 学习目标

把 01 章学的 `@tool` + `bind_tools()` 串成**真正能用的 agent**：

1. `@tool` 装饰器（已学）— Tool 定义
2. `model.bind_tools()`（已学）— 模型可选工具
4. `ToolNode` — 自动执行 tool calls
5. `create_react_agent` — 一行起 ReAct
6. 手写 ReAct 循环 — 理解原理

## 📖 理论要点

### ReAct = Reasoning + Acting

```
用户问题
  ↓
思考 (Reason): "我需要调 get_weather"
  ↓
行动 (Action): 调 tool
  ↓
观察 (Observe): 拿到 tool 结果
  ↓
再思考: "信息够了, 输出答案"
  ↓
返回答案
```

### 两条路线

**A. 快速原型 (1 行起)**：

```python
from langgraph.prebuilt import create_react_agent
agent = create_react_agent(model, tools=[...], checkpointer=InMemorySaver())
agent.invoke({"messages": [HumanMessage("...")]}, config={"configurable": {"thread_id": "u1"}})
```

**B. 手写循环 (理解原理)**：

```python
def should_continue(state):
    last = state["messages"][-1]
    return "tools" if last.tool_calls else "__end__"

workflow = StateGraph(AgentState)
workflow.add_node("agent", call_model)
workflow.add_node("tools", ToolNode(tools))
workflow.set_entry_point("agent")
workflow.add_conditional_edges("agent", should_continue)
workflow.add_edge("tools", "agent")  # 工具结果回 agent 再思考
app = workflow.compile()
```

## 🛠️ 本章实操

计划添加的 notebook：

- `01-tools-and-bind.ipynb` — Tool 定义 + bind_tools + 简单 chain
- `02-react-agent-prebuilt.ipynb` — `create_react_agent` 一行起 ReAct
- `03-react-agent-manual.ipynb` — 手写 ReAct 循环
- `04-agent-with-memory.ipynb` — Agent + checkpointer + thread_id

> **状态**: 待开发 (现有代码在 01-fundamentals.ipynb Ch1/Ch2)

## ⏭️ 下一步

完成本章后, 进入 [03-langgraph-stategraph](../03-langgraph-stategraph/) 深入 LangGraph 的 StateGraph、reducer、节点路由。