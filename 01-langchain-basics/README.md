# 01 - LangChain 1.x 现代 API 基础

> **对应官方文档**: [LangChain v1 Models](https://docs.langchain.com/oss/python/langchain/models) + [Messages](https://reference.langchain.com/python/langchain/messages) + [Output Parsers](https://docs.langchain.com/oss/python/langchain/output-parsers)

## 🎯 学习目标

掌握 LangChain 1.x 现代 API 的 4 大基础能力 — 这些是 **LangGraph 自身不提供的**，但 LangGraph 节点内部要用：

| 能力 | 来源 | LangGraph 替代? |
|---|---|---|
| 模型统一入口 `init_chat_model` | `langchain.chat_models` | ❌ 必须学 |
| Prompt 模板 | `langchain.prompts` | ⚠️ 节点会用 |
| Output Parser (结构化输出) | `langchain.output_parsers` | ⚠️ 节点会用 |
| LCEL 组合 (`Runnable*`) | `langchain_core.runnables` | ⚠️ 节点本身是 Runnable |

## 📖 理论要点

### 1. `init_chat_model` — 模型统一入口

LangChain v1 抛弃了 0.x 各种 `ChatOpenAI` / `ChatAnthropic` 直连类，**统一用 `init_chat_model(provider="...")`**：

```python
from langchain.chat_models import init_chat_model

# OpenAI
model = init_chat_model("gpt-4o-mini", model_provider="openai")

# Anthropic
model = init_chat_model("claude-sonnet-4-5", model_provider="anthropic")

# 本项目用 minimax (Anthropic 兼容协议)
model = init_chat_model(
    model="MiniMax-M3",
    model_provider="anthropic",        # 用 Anthropic 协议格式
    api_key=os.environ["MINIMAX_KEY"],
    base_url="https://api.minimaxi.com/anthropic",
)
```

`model_provider` 是**协议格式**名，不是模型厂商。`provider="anthropic"` 也可以指向 MiniMax，只要 MiniMax 暴露 Anthropic 兼容 endpoint。

### 2. Prompt — `ChatPromptTemplate`

```python
from langchain_core.prompts import ChatPromptTemplate

prompt = ChatPromptTemplate.from_messages([
    ("system", "你是助手。"),
    ("placeholder", "{messages}"),   # MessagesPlaceholder 简写
    ("human", "{input}"),
])
```

支持的 role：`system` / `human` / `ai` / `placeholder` / `tool`。
**1.x 关键**：用 `placeholder` 接收消息列表（不要用 `MessagesPlaceholder` 旧类）。

### 3. Output Parser

| Parser | 输出 | 适用 |
|---|---|---|
| `StrOutputParser` | `str` | 最常用 |
| `PydanticOutputParser` | Pydantic 对象 | 需要结构化字段 |
| `JsonOutputParser` | `dict` | 需要 JSON |
| 1.x 推荐 `model.with_structured_output(Schema)` | 直接拿 Pydantic 对象 | 简单场景 |

### 4. LCEL 组合 — Runnable

```python
chain = prompt | model | parser
#       组合: 字符串 + 元组 + 函数 都行

# 并行
chain = RunnableParallel(
    translation=chain1,
    summary=chain2,
)

# 条件
chain = RunnableBranch(
    (lambda x: len(x["q"]) > 30, chain_long),
    chain_default,
)
```

## 🛠️ 本章实操

打开 [`01-fundamentals.ipynb`](./01-fundamentals.ipynb) — 4 个章节，每个章节对应上面一个能力:

- Ch1 `@tool` 装饰器 — Tool 定义
- Ch2 `bind_tools()` — 让模型可用 tool
- Ch3 Output Parser — 结构化输出
- Ch4 LCEL 进阶 — RunnableParallel / RunnableBranch / RunnableLambda

**12/13 cell 已真实跑通**（含 minimax 真实 API 调用）。

## ⏭️ 下一步

完成本章后, 进入 [02-tools-and-agents](../02-tools-and-agents/) 把 tool 和 ReAct agent 真正串起来。