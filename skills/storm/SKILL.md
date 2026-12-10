---
name: storm
description: Synthesis of Topic Outlines through Retrieval and Multi-perspective Question Asking (STORM & Co-STORM). Researches any topic, collects internet/local references, simulates perspective-guided expert interviews, generates structured outlines, and synthesizes full-length Wikipedia-style reports grounded with comprehensive citations.
---

# STORM: Knowledge Curation & Long-form Synthesis

STORM (Stanford University) is an LLM system that conducts automated deep research on any topic and synthesizes comprehensive, cited reports from scratch.

## Architecture & Workflow

STORM breaks down long-form research and writing into two core stages:

1. **Pre-writing Stage (Research & Outline)**:
   - **Perspective-Guided Question Asking**: Discovers multiple expert perspectives on the topic to ask nuanced questions.
   - **Simulated Multi-turn Conversation**: Simulates dialogues between an information seeker and domain experts grounded in real search results (DuckDuckGo, Bing, Tavily, SearXNG, You.com, or local documents).
   - **Outline Generation**: Hierarchically organizes discovered facts into an outline.

2. **Writing Stage (Article Synthesis & Grounding)**:
   - **Drafting Sections**: Generates detailed content for each outline section grounded in retrieved citations.
   - **Citation Linking**: Automatically maps claims to URL / document citations.
   - **Polishing**: Refines flow, removes redundancy, and formats tables and summaries.

3. **Co-STORM (Collaborative Research)**:
   - Allows human and AI agents to collaboratively steer information seeking, discourse, and outline refinement.

## Running STORM

Install `knowledge-storm` or run from repository root `/home/ydoucare/Work/skills/storm`:

```bash
# Set search and model keys
export OPENAI_API_KEY="your-key"
# or export LITELLM_MODEL="gemini/gemini-2.5-pro" / "anthropic/claude-3-7-sonnet"

# Run topic research
python3 -m knowledge_storm.storm_wiki.main \
    --output-dir ./storm_output \
    --topic "Topic Name" \
    --retriever-type duckduckgo
```

## Python API Usage

```python
from knowledge_storm import STORMWikiRunnerArguments, STORMWikiRunner, STORMWikiLMConfigs
from knowledge_storm.rm import DuckDuckGoSearchRM

# Configure retriever and language models
runner_args = STORMWikiRunnerArguments(output_dir="./results")
lm_configs = STORMWikiLMConfigs()
runner = STORMWikiRunner(runner_args, lm_configs, rm=DuckDuckGoSearchRM())

# Execute research pipeline
runner.run(
    topic="Quantum Computing Scalability",
    do_research=True,
    do_generate_outline=True,
    do_generate_article=True
)
```

## When to Use

- When tasked with synthesizing an in-depth survey, technical report, or market research on a topic.
- When producing grounded documentation requiring verified citations and multi-perspective coverage.
- When exploring unfamiliar domains where standard single-prompt retrieval misses critical subtopics.
