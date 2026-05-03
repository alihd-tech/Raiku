# Social AI Agent

A Raku-based autonomous agent that manages social media operations using a local LLM (Ollama/llama.cpp).

** This is a Prototype Just For Fun , Dont Use Raku For these things "PLEASE" !
its around ~2-5x slower compared to Nodejs or Go or even Python (better on resources and runtime),
This is simply a foolish approach :)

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
