# 07 - 生产化 (Production)

> **对应官方文档**: [LangSmith Observability](https://docs.langchain.com/langsmith/observability) + [LangGraph Deploy](https://docs.langchain.com/langsmith/deployment) + [LangChain v1 Releases](https://docs.langchain.com/oss/python/releases/langchain-v1)

## 🎯 学习目标

把 demo 变成可上线的生产 agent：

1. **LangSmith 观测** — tracing / 调试 / 评估
2. **配置化模型** — `init_chat_model` + `configurable_fields`
3. **Rate limit / retry / fallback** — 应对生产异常
4. **部署选项** — LangGraph Platform / 自托管 / Docker
5. **A/B 测试与评估** — LangSmith Evaluations

## 📖 理论要点

### 1. LangSmith 观测

注册 [smith.langchain.com](https://smith.langchain.com)，设置环境变量：

```bash
export LANGSMITH_TRACING=true
export LANGSMITH_API_KEY=lsv2_...
export LANGSMITH_PROJECT=my-agent-project
```

LangChain 自动上传所有 LLM/tool 调用 trace 到 LangSmith。

### 2. 配置化模型 — `configurable_fields`

```python
# 同一份代码可以切换不同 provider/model
model = init_chat_model(
    model="MiniMax-M3",
    model_provider="anthropic",
    configurable_fields=("model", "model_provider"),  # 运行时可换
)

# 运行时切换
config = {"configurable": {"model": "gpt-4o", "model_provider": "openai"}}
r = model.invoke(messages, config=config)
```

### 3. 异常处理

```python
from langchain_core.runnables import RunnableWithFallbacks

# 多个模型 fallback
robust_model = (
    init_chat_model("primary-model", "openai")
    .with_fallbacks([
        init_chat_model("backup-model", "openai"),
        init_chat_model("claude-sonnet-4-5", "anthropic"),
    ])
    .with_retry(stop_after_attempt=3)
)
```

### 4. Rate Limiting

```python
from langchain_core.rate_limiters import InMemoryRateLimiter

model = init_chat_model(
    "gpt-4o-mini", "openai",
    rate_limiter=InMemoryRateLimiter(
        requests_per_second=0.5,  # 每 2 秒 1 个请求
    ),
)
```

### 5. 部署选项

| 方式 | 适用 |
|---|---|
| **LangGraph Platform** (官方云) | 快速托管，自动扩缩容 |
| **自托管 + Docker** | 数据敏感场景 |
| **自托管 + Kubernetes** | 大规模生产 |
| **本地 `app.invoke()`** | dev/test |

### 6. LangSmith Evaluation

```python
from langsmith import evaluate

def agent(inputs):
    return app.invoke(inputs, config={"configurable": {"thread_id": "test"}})

results = evaluate(
    agent,
    data=dataset_name,
    evaluators=[correctness, latency],
)
```

## 🛠️ 本章实操

> **状态**: 待开发（需要 LangSmith 账号，本项目当前用 minimax 自建环境）

计划添加的 notebook：
- `01-langsmith-tracing.ipynb` — 配置 LangSmith，看 trace
- `02-configurable-model.ipynb` — 运行时切换模型
- `03-fallback-and-retry.ipynb` — `with_fallbacks` + `with_retry`
- `04-rate-limiting.ipynb` — 限流

## 🎓 课程结束

到这里你已经有了完整的 LangChain 1.x + LangGraph 知识体系。下一步可以：

1. 读 [LangChain Academy](https://academy.langchain.com/) 官方课程
2. 看 [LangGraph Gallery](https://github.com/langchain-ai/langgraph/tree/main/examples) 真实例子
3. 用 [LangGraph Studio](https://docs.langchain.com/langsmith/studio) 可视化调试你的 agent
4. 部署到 [LangGraph Platform](https://langchain-ai.github.io/langgraph/concepts/langgraph_platform/) 试运行

祝你**成为真正的 Agent 工程师**！🚀