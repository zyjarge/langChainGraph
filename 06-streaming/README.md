# 06 - Streaming

> **对应官方文档**: [LangGraph Streaming](https://docs.langchain.com/oss/python/langgraph/streaming)

## 🎯 学习目标

让 agent 输出不是"等所有完成一次性返回"，而是**边生成边显示**：

1. `stream` / `astream` — 按 chunk 流式输出
2. `astream_events` — 订阅事件流（tool 调用、节点切换、token）
3. `stream_mode="messages"` — 按 message 流式
4. `stream_mode="values"` — 按 state 增量流式
5. LangGraph Studio 可视化

## 📖 理论要点

### 1. LangChain `model.stream()`

```python
for chunk in model.stream([HumanMessage("...")]):
    print(chunk.content, end="", flush=True)
```

`AIMessageChunk` 累积组成完整 `AIMessage`。

### 2. LangGraph `app.stream()` modes

| Mode | 输出粒度 | 适用 |
|---|---|---|
| `"values"` | 每次 invoke 后**完整 state** | 想看 state 演化 |
| `"updates"` | 每次 invoke 后**节点增量** | 想看哪些节点改了什么 |
| `"messages"` | 每条**消息 chunk** | LLM token-level 流式 |
| `"events"` (v1) | 类型化 event dicts | debugging |
| `"events"` (v3, beta) | typed `ChatModelStream` | 高级用法 |

```python
for event in app.stream({"messages": [HumanMessage("...")]}, config):
    # event 是 dict: {node_name: state_update}
    print(event)
```

### 3. `astream_events` — 细粒度事件

```python
async for event in app.astream_events(input, config, version="v2"):
    if event["event"] == "on_chat_model_stream":
        # LLM 生成的每个 token
        print(event["data"]["chunk"].content, end="")
    elif event["event"] == "on_tool_start":
        print(f"🔧 Tool called: {event['name']}")
```

事件类型:
- `on_chain_start` / `on_chain_end` — 节点开始/结束
- `on_chat_model_start` / `on_chat_model_stream` / `on_chat_model_end` — LLM 调用
- `on_tool_start` / `on_tool_end` — Tool 调用
- `on_retriever_start` / `on_retriever_end` — Retriever

## 🛠️ 本章实操

> **状态**: 待开发

计划添加的 notebook：
- `01-token-stream.ipynb` — `model.stream()` + `app.stream(messages mode)`
- `02-state-stream.ipynb` — `app.stream(values mode)` / `updates mode`
- `03-event-stream.ipynb` — `app.astream_events` v2 + v3

## ⏭️ 下一步

完成本章后, 进入 [07-production](../07-production/) 学习生产化（LangSmith、可观测性、部署）。