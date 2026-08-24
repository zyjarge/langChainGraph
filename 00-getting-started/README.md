# 00 - 入门 (Getting Started)

> **对应官方文档**: [LangChain Quickstart](https://docs.langchain.com/oss/python/langchain/quickstart) + [LangGraph Quickstart](https://langchain-ai.github.io/langgraph/tutorials/get-started/1-build-basic-chatbot/)

## 🎯 学习目标

- 装好 LangChain 1.x + LangGraph 最新版的开发环境
- 跑通第一个 ChatModel 调用
- 理解 LangChain v1 的关键设计变更

## 📖 理论要点

### LangChain v1 三大变更 (2025-10 发布)

1. **`langchain-core` 升级到 1.x** — `init_chat_model()` / `init_embeddings()` 成为统一入口
2. **`langchain-classic` 拆分** — 老 0.x API (`ConversationChain`、`LLMChain`、`AgentExecutor`) 全部移到 `langchain-classic` 包，1.x 主包只保留现代 API
3. **`langchain-community` sunset** — 第三方集成按 provider 拆成独立包 (`langchain-openai` / `langchain-anthropic` 等)

### 安装最佳实践 (2026 版)

```bash
# 主包 + 主流 provider 集成
pip install langchain langchain-core langchain-openai langchain-anthropic

# LangGraph (Agent 编排运行时, 必备)
pip install langgraph

# 可选: 持久化 checkpointer (独立包)
pip install langgraph-checkpoint-sqlite      # SQLite
pip install langgraph-checkpoint-postgres    # Postgres
pip install langgraph-checkpoint-redis       # Redis

# 可观测性
pip install langsmith

# Jupyter
pip install jupyter ipykernel notebook
```

## 🛠️ 本章实操

打开 [`00-smoke-test.ipynb`](./00-smoke-test.ipynb) — 它会验证:

1. ✅ Python 3.12 + venv 已就绪
2. ✅ `langchain==1.3.16` + `langchain-core==1.6.0` + `langgraph==1.2.11` 已装
3. ✅ `init_chat_model()` 配合 `minimax` 模型可调用
4. ✅ tiktoken / pypdf 等周边包正常

## ⏭️ 下一步

完成本章后, 进入 [01-langchain-basics](../01-langchain-basics/) 学习 LangChain 1.x 的核心 API。