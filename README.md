# Social AI Agent

A Raku-based autonomous agent that manages social media operations using a local LLM (Ollama/llama.cpp). Supports posting, replying to mentions, and scheduled content generation.

## Features
- Local LLM inference (no API costs, private)
- Multi-platform support (Twitter, Bluesky, Mastodon – extendable)
- RAG memory for conversation context
- Tool/function calling for actions (post, reply, fetch)
- Workflow orchestration with `LLM::Graph`
- Async event loop with `Supply`

## Requirements
- Raku (2024.02+)
- [Ollama](https://ollama.com) with a model pulled (e.g., `llama3.2:3b`)
- API credentials for each social platform you use

## Installation

```bash
git clone https://github.com/alihd-tech/Raiku
cd /{dir}
zef install --deps-only .
cp .env.example .env
# Edit .env with your keys and Ollama URL