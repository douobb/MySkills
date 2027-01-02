# MySkills

[繁體中文](README.md)

This repository maintains personal project-workflow Skills, concise platform global rules, and multi-agent collaboration guardrails for **Codex** and **Google Antigravity**. Both platforms work independently; when collaborating across models in [Orca](https://github.com/stablyai/orca), official Orca Skills handle native dispatch and messaging while this repository provides the optional `orca-collaboration` preferences and safety guardrails.

## Five-Directory Architecture & Responsibilities

```text
.
├── shared/
│   ├── skills/                     # 7 cross-platform workflow Skills (including project-context, engineering-investigation)
│   └── rules/
│       └── agent-collaboration.md  # Multi-agent guardrails (scope, UI/UX, docs, review & safety)
├── codex/
│   ├── skills/                     # 3 Codex-adapted Skills (docs / git / handoff)
│   ├── agents/
│   │   └── luna-worker.toml        # Codex native Subagent (gpt-6-luna + max)
│   └── AGENTS.md                   # Concise Codex global rule source
├── antigravity/
│   ├── skills/                     # 3 Antigravity-adapted Skills (docs / git / handoff)
│   └── GEMINI.md                   # Concise Antigravity global rule source
├── orca/
│   └── skills/
│       └── orca-collaboration/
│           ├── SKILL.md                    # Task-driven model recommendation, pre-work check & preferences
│           └── references/
│               └── model-preferences.md    # Overridable personal model & quota reference
├── MyVault/
│   ├── AGENTS.md                   # Authoritative MyVault Steward Agent instructions
│   ├── README.md                   # Three-layer architecture, deployment guide & roadmap
│   └── templates/                  # Core project and cross-project knowledge templates
├── install.ps1
├── AGENTS.md                       # Governs only the MySkills repository itself
├── .gitignore
├── README.md
└── README.en.md
```

| Layer | Responsibilities |
|---|---|
| `codex/AGENTS.md`, `antigravity/GEMINI.md` | Standalone daily development preferences, native prompting tools, safety baselines, and concise Orca entry |
| `shared/rules/agent-collaboration.md` | Cross-platform multi-agent guardrails (minimal edits, UI/UX & formal-doc protection, independent read-only review, approvals, lightweight overrun checks) |
| `orca/skills/orca-collaboration/` | Optional personal collaboration policy: task-driven model recommendation, single pre-work confirmation, and overridable model preferences (`references/model-preferences.md`) |
| `MyVault/` | Authoritative personal Markdown knowledge base (MyVault) Steward Agent rules, three-layer architecture docs, and core templates (paired with the shared `project-context` Skill) |
| Official Orca Skills (`orchestration`, `orca-cli`, `orca-computer-use`) | Native dispatch, task tracking, messaging, Q&A, and reporting (installed and maintained upstream, never forked here) |

## Skills & Sources

| Skill | Location | Source | Description |
|---|---|---|---|
| `initialize-project-structure` | `shared/skills/` | Authored for this repository | Creates a minimal, technology-agnostic project scaffold and default private ignore rules |
| `write-project-prd` | `shared/skills/` | Authored for this repository | Creates or incrementally updates a private-by-default `docs/PRD.md` |
| `write-project-todo` | `shared/skills/` | Authored for this repository | Creates or incrementally updates a private-by-default `TODO.md` checklist |
| `write-project-readme` | `shared/skills/` | Authored for this repository | Synchronizes Traditional Chinese and English README files from verified facts |
| `code-review` | `shared/skills/` | External skill with personal modifications | Original source currently unconfirmed; read-only code review including independent multi-agent checks |
| `engineering-investigation` | `shared/skills/` | Authored for this repository | Falsifiable investigation, root-cause analysis, architecture evaluation, and benchmarked performance analysis for complex engineering problems |
| `project-context` | `shared/skills/` | Authored for this repository | Connects project Agents to the personal Markdown knowledge base (MyVault) for on-demand context loading, project progress/decision updates, research synthesis, and doc migration (own project folder only; no MyVault Git sync) |
| `manage-project-docs` | `codex/`, `antigravity/` | Authored for this repository | Inventories and classifies `docs/` for independent public readability; adapted per platform |
| `manage-project-git` | `codex/`, `antigravity/` | Authored for this repository | Safely initializes Git, scans secrets/private paths, commits, and pushes; adapted for each platform's prompts and sandbox |
| `manage-project-handoff` | `codex/`, `antigravity/` | Authored for this repository | Maintains a single private short-term snapshot at `docs/private/HANDOFF.md` |
| `orca-collaboration` | `orca/skills/` | Authored for this repository | Optional; enabled by default for Orca primary Agents (and via `/orca-collaboration`) for task-driven model recommendations and collaboration preferences |
| `ui-ux-pro-max` | External install | External skill | From [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill); install separately |

Except for the skills explicitly marked as external or adapted above, all remaining skills were authored by this repository's owner. See [orca/skills/orca-collaboration/SKILL.md](orca/skills/orca-collaboration/SKILL.md) and [references/model-preferences.md](orca/skills/orca-collaboration/references/model-preferences.md) for collaboration preferences.

## Installation and Activation

### 1. Install MySkills (10 Core Skills Require No Orca Dependency)

Use the root [install.ps1](install.ps1) script (PowerShell on Windows):

```powershell
# Preview changes (writes nothing)
.\install.ps1 -Target all -DryRun

# Install core Skills and shared guardrails only (without orca-collaboration)
.\install.ps1 -Target all

# Optionally include orca-collaboration (with references/model-preferences.md) for selected targets
.\install.ps1 -Target all -IncludeOrca -DryRun
.\install.ps1 -Target all -IncludeOrca

# Also back up and update global rules and Codex Luna Subagent
.\install.ps1 -Target all -IncludeOrca -IncludeGlobalRules -IncludeCodexAgents
```

**Target paths and safeguards:**

- **Managed same-name sync & third-party protection**: `%USERPROFILE%\.codex\skills\` for Codex and `%USERPROFILE%\.gemini\config\skills\` for Antigravity (platform-specific entries override `shared/`). The installer only syncs and replaces same-named Skills managed by this repository (save personal edits back into this repo or keep a backup); other differently named third-party or custom Skills (such as `ui-ux-pro-max`) are never overwritten or deleted. `-IncludeOrca` controls installing/updating `orca-collaboration` without removing a previously installed copy when omitted.
- **Shared guardrails**: Syncs `shared/rules/agent-collaboration.md` to `%USERPROFILE%\.codex\references\` and `%USERPROFILE%\.gemini\config\skills\_shared\` (inside Antigravity's readable skills tree without `SKILL.md`, avoiding standalone chat interference or Codex's `.rules`).
- **Default sync mode (`Copy`)**: Uses physical directory copies (`-Mode Junction` optional); leaves `config.toml` and `default.rules` untouched, and protects global rules unless `-IncludeGlobalRules` / `-IncludeCodexAgents` is explicitly passed (creating `.bak` backups first).

### 2. Optional: Enable Multi-Agent Collaboration with Orca

1. Install the `agy` CLI (Windows PowerShell: `irm https://antigravity.google/cli/install.ps1 | iex`) and [Orca Desktop](https://orca.dev/) per official docs, and enable Orchestration in Orca settings.
2. Install official Orca Skills independently via Orca's official command (`install.ps1` does not install external tools):

```bash
npx skills add https://github.com/stablyai/orca --skill orchestration --global
npx skills add https://github.com/stablyai/orca --skill orca-cli --global
# Optional: desktop and external browser GUI control
npx skills add https://github.com/stablyai/orca --skill orca-computer-use --global
```

3. **Collaboration Workflow**:
   - **Auto-enable with standalone isolation**: Enabled by default when an Orca primary Agent starts coding tasks (manual `/orca-collaboration` remains supported); standalone Antigravity/Codex chats and dispatched Workers are unaffected.
   - **Task-driven recommendations & single pre-work confirmation**: Before new features or larger changes, the Coordinator briefly states goal, scope, recommended models/duties (with optional fallback), protected items, and verification using [references/model-preferences.md](orca/skills/orca-collaboration/references/model-preferences.md). One approval covers routine dispatches and review fixes within scope (Git writes and sandbox elevations still require separate approval); inline overrides never modify the preferences file.

> [!NOTE]
> The default daily collaboration workflow (`Neon → Hydrogen → Sol → Neon`, Worker reuse for fixes, UI/UX and formal-doc guardrails, Orca embedded browser, and single-action sandbox approval) has been verified locally on Windows with `agy` CLI and Orca Desktop; Codex as Orca Coordinator, Claude/Astra Workers, fallback model switching, and cross-platform Coordinator handoffs remain to be validated in live runs.

### 3. Optional Codex Setting: Same-Turn Questions Outside Plan Mode

To enable `request_user_input` outside Plan mode in Codex, add the following to `%USERPROFILE%\.codex\config.toml`:

```toml
[features]
default_mode_request_user_input = true
```

Add only this key if `[features]` already exists; it does not replace system permission approvals, and skills fall back to ordinary conversation when disabled. [Official configuration schema](https://developers.openai.com/codex/config-schema.json)

## Platform Comparison

| Aspect | Codex | Google Antigravity |
|---|---|---|
| Global rules path | `%USERPROFILE%\.codex\AGENTS.md` | `%USERPROFILE%\.gemini\GEMINI.md` |
| Global skills path | `%USERPROFILE%\.codex\skills\` | `%USERPROFILE%\.gemini\config\skills\` |
| Shared guardrails path | `%USERPROFILE%\.codex\references\agent-collaboration.md` | `%USERPROFILE%\.gemini\config\skills\_shared\agent-collaboration.md` |
| Native structured prompts | `request_user_input` | `ask_question` (plain chat for simple approvals) |
| Standalone subagents | `agents/luna-worker.toml` (Luna Max) | Native subagent tools |
| Orca collaboration entry | Primary Agent auto-loads `orca-collaboration` (native Orca dispatch); Workers follow shared guardrails without mixing native subagents | Primary Agent auto-loads `orca-collaboration`; standalone mode unaffected |

## References & Acknowledgements

MySkills draws inspiration from the engineering principles and workflows of the following open-source projects, integrating selected ideas into its own Skills and rules without depending on their full workflows:

- [Cyber Slave Owner](https://github.com/1314521gjy/cyber-slave-owner): Multi-agent collaboration, engineering investigation, outcome-level verification, and context management.
- [pstack](https://github.com/cursor/plugins/tree/main/pstack): Code minimalism, engineering design, evidence-driven verification, and preventing recurring mistakes.
- [Matt Pocock Skills](https://github.com/mattpocock/skills): Test-driven development, domain modeling, modular design, and writing agent documentation.
