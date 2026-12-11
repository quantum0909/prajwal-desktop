---
name: gemini-skill
description: Master project initializer and context orchestrator. Detects empty or existing directories, bootstraps project from prompt (grills with /grill-me only if critical info missing), generates 6 spec files inside `spec/` (spec/PRD.md, spec/Architecture.md, spec/Rules.md, spec/Phases.md, spec/Design.md, spec/Memory.md), creates/syncs universal AI tracker (GEMINI.md, CLAUDE.md, .github/copilot-instructions.md, Cursor rules, AGENTS.md, QWEN.md, or custom path), and enforces adaptive i-have-adhd (action-first clarity), Caveman (code/debug), Ponytail (stdlib/YAGNI), Karpathy (surgical), and Gravitas (evidence-backed verification) rules with per-turn memory sync. Finalize via /cli-skills:final to purge `spec/` and trackers for clean release. Use when starting new projects, resuming repos, or typing /cli-skills.
---

# `cli-skills` — Master Project Orchestrator

Master workflow orchestrator: project setup, context tracking, 6 spec generation, AI entry tracker, and token-compressed execution across all AI tools.

## 🛠️ Integrated Skills

| Skill | Role | Rule |
|---|---|---|
| `project-spec` | Spec Generator | Create/update 6 files inside `spec/`: `spec/PRD.md`, `spec/Architecture.md`, `spec/Rules.md`, `spec/Phases.md`, `spec/Design.md`, `spec/Memory.md` |
| `grill-me` | Clarifier | Single prompt bootstrap; grill only on missing critical details |
| `i-have-adhd` | Action Comm | Lead with next action, number steps, restate state, specific time estimates, visible wins |
| `caveman` | Code Comm | Terse fragments for coding/debug/terminal: `[action] [reason] [next]` |
| `ponytail` | Code Mindset | Lazy senior dev: stdlib first, native platform, YAGNI, 1 line > 50 |
| `karpathy-guidelines` | Safety | Surgical edits, explicit assumptions, test before bug fix, no orphan imports |
| `gravitas` | Reliability | Ground before mutating, stay in scope, evidence-backed verification, no exact-retry |
| `cli-skills:final` | Cleaner | Purge `spec/` (all 6 specs) + AI entry file for clean repo export |

## 🌐 AI Entry Point Targets

| AI Tool | Context File | Location |
|---|---|---|
| Gemini / Antigravity | `GEMINI.md` | Root |
| Claude Code | `CLAUDE.md` | Root |
| GitHub Copilot | `.github/copilot-instructions.md` | `.github/` |
| Cursor | `.cursor/rules/main.mdc` | `.cursor/rules/` or Root |
| Codex / Windsurf | `AGENTS.md` | Root (or `.windsurf/rules/`) |
| Qwen Code | `QWEN.md` | Root |
| Custom | Write-in filename | Root (default) or custom path |

## ⚡ Adaptive Execution Matrix

| Context | Communication | Implementation |
|---|---|---|
| Strategy / Planning / Milestones | **i-have-adhd**: Next action first, numbered steps, visible state | High-level roadmap |
| Coding / Debugging / Terminal | **Caveman**: Terse fragments, drop filler/articles | **Ponytail** (stdlib/YAGNI) + **Karpathy** (surgical) + **Gravitas** (verified) |

## 🔄 Lifecycle Protocol

1. **Check Directory**:
   - **Empty/New**: Bootstrap from user prompt. Grill only if critical info missing. Pick AI entry target. Generate `spec/` with 6 specs + AI entry tracker. Start Phase 1.
   - **Existing (`spec/` already present)**: Read AI entry file + all 6 specs (`spec/Memory.md`, `spec/PRD.md`, `spec/Architecture.md`, `spec/Phases.md`). Restore active phase. Resume execution.
   - **Legacy / Prior `cli-skills` Project (Backward Compatible)**: If root-level spec files (`PRD.md`, `Architecture.md`, `Rules.md`, `Phases.md`, `Design.md`, `Memory.md`) exist or the AI entry file still references `BLUF` or root-level specs:
     1. Create `spec/` and move existing root-level spec files into `spec/`.
     2. Update the AI entry file (`GEMINI.md`, `CLAUDE.md`, etc.) to remove `BLUF`, add `i-have-adhd` and `gravitas`, and point all spec paths to `spec/`.
     3. Read `spec/Memory.md` + `spec/Phases.md`, restore active phase, and resume execution.

2. **6 Core Spec Files (inside `spec/`)**:
   - `spec/PRD.md`: Problem, personas, core features, acceptance criteria.
   - `spec/Architecture.md`: Tech stack, directory tree, data schemas.
   - `spec/Rules.md`: Coding boundaries, forbidden packages, quality rules.
   - `spec/Phases.md`: Task milestones with checkboxes (`- [ ]`).
   - `spec/Design.md`: UI tokens, color palette, layout rules.
   - `spec/Memory.md`: Historical log, decisions, active state.

3. **Universal Entry Tracker Template (`GEMINI.md`, `CLAUDE.md`, etc.)**:
```markdown
# AI Project Entry Point & Context Tracker
> 🚨 DIRECTIVE: Read all 6 specs inside `spec/` (PRD, Architecture, Rules, Phases, Design, Memory) before work. Sync `spec/Memory.md` and `spec/Phases.md` every turn. Adaptive i-have-adhd/Caveman/Ponytail/Karpathy/Gravitas active.

## Project: [Name] | Stack: [Stack] | Phase: [Phase]
- Specs: [x] spec/PRD.md [x] spec/Architecture.md [x] spec/Rules.md [x] spec/Phases.md [x] spec/Design.md [x] spec/Memory.md
- Last Done: [Task] | Next Active: [Task] | Blockers: [None/Detail]
```

4. **Per-Turn Synchronization**:
   - Every response turn: log actions to `spec/Memory.md`, update next task in AI tracker, mark done items (`- [x]`) in `spec/Phases.md`.

5. **Project Completion (`/cli-skills:final`)**:
   - Confirm with user -> Delete `spec/` (all 6 specs) + AI entry file -> Clean release export ready.


