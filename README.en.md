# MySkills

[繁體中文](README.md)

This repository maintains custom project-workflow Skills, shared multi-agent collaboration rules, concise platform global rule sources, and an installation script for both **Codex** and **Google Antigravity**. Both platforms work completely independently; when multi-model collaboration is needed with [Orca](https://github.com/stablyai/orca), Coordinators load the optional `orca-collaboration` Skill on demand alongside official Orca Skills.

## Four-Directory Architecture & Responsibilities

```text
.
├── shared/
│   ├── skills/                     # 5 cross-platform workflow Skills
│   └── rules/
│       └── agent-collaboration.md  # Generic role duties, Worker guardrails, approvals & acceptance
├── codex/
│   ├── skills/                     # 3 Codex-adapted Skills (docs / git / handoff)
│   ├── agents/
│   │   └── luna-worker.toml        # Codex native Subagent (gpt-6-luna + max)
│   └── AGENTS.md                   # Concise Codex global rule source
├── antigravity/
│   ├── skills/                     # 3 Antigravity-adapted Skills (docs / git / handoff)
│   └── GEMINI.md                   # Concise Antigravity global rule source (with on-demand entry)
├── orca/
│   └── skills/
│       └── orca-collaboration/
│           ├── SKILL.md                    # Role-based workflows, model precedence & pre-work check
│           └── references/
│               └── model-preferences.md    # Overridable personal default models & effort levels
├── install.ps1
├── AGENTS.md                       # Governs only the MySkills repository itself
├── .gitignore
├── README.md
└── README.en.md
```

| Layer | Responsibilities |
|---|---|
| `codex/AGENTS.md`, `antigravity/GEMINI.md` | Standalone daily development rules, native prompting tools, and safety baselines |
| `shared/rules/agent-collaboration.md` | Tool- and model-agnostic definitions for 5 roles (Coordinator / Designer / Executor / Reviewer / Researcher), UI/UX and formal-doc protection, approvals, sandbox, and verification |
| `orca/skills/orca-collaboration/` | Role-based flexible workflows (default daily `Coordinator → Executor → Reviewer → Coordinator`), pre-implementation confirmation, and overridable personal model preferences (`references/model-preferences.md`) |
| Official Orca Skills (`orchestration`, `orca-cli`, `orca-computer-use`) | Actual dispatch, task management, messaging, and reporting (installed and maintained upstream, never forked here) |

## Skills & Sources

| Skill | Location | Source | Description |
|---|---|---|---|
| `initialize-project-structure` | `shared/skills/` | Authored for this repository | Creates a minimal, technology-agnostic project scaffold and default private ignore rules |
| `write-project-prd` | `shared/skills/` | Authored for this repository | Creates or incrementally updates a private-by-default `docs/PRD.md` |
| `write-project-todo` | `shared/skills/` | Authored for this repository | Creates or incrementally updates a private-by-default `TODO.md` checklist |
| `write-project-readme` | `shared/skills/` | Authored for this repository | Synchronizes Traditional Chinese and English README files from verified facts |
| `code-review` | `shared/skills/` | External skill with personal modifications | Original source currently unconfirmed; read-only code review including independent Reviewer checks |
| `manage-project-docs` | `codex/`, `antigravity/` | Authored for this repository | Inventories and classifies `docs/` for independent public readability; adapted per platform |
| `manage-project-git` | `codex/`, `antigravity/` | Authored for this repository | Safely initializes Git, scans secrets/private paths, commits, and pushes; adapted for each platform's prompts and sandbox |
| `manage-project-handoff` | `codex/`, `antigravity/` | Authored for this repository | Maintains a single private short-term snapshot at `docs/private/HANDOFF.md` |
| `orca-collaboration` | `orca/skills/` | Authored for this repository | Optional; enabled by default for Orca primary Coordinators (and manually via `/orca-collaboration`) for role-based collaboration and overridable model preferences |
| `ui-ux-pro-max` | External install | External skill | From [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill); install separately |

Except for the skills explicitly marked as external or adapted above, all remaining skills were authored by this repository's owner. See [orca/skills/orca-collaboration/SKILL.md](orca/skills/orca-collaboration/SKILL.md) and [references/model-preferences.md](orca/skills/orca-collaboration/references/model-preferences.md) for full workflows and personal defaults.

## Installation and Activation

### 1. Install MySkills (8 Core Skills Require No Orca Dependency)

Use the root [install.ps1](install.ps1) script (PowerShell on Windows):

```powershell
# Preview changes (writes nothing)
.\install.ps1 -Target all -DryRun

# Install core Skills and shared collaboration rules only (without orca-collaboration)
.\install.ps1 -Target all

# Optionally include orca-collaboration (with references/model-preferences.md) for selected targets
.\install.ps1 -Target all -IncludeOrca -DryRun
.\install.ps1 -Target all -IncludeOrca

# Also back up and update global rules and Codex Luna Subagent
.\install.ps1 -Target all -IncludeOrca -IncludeGlobalRules -IncludeCodexAgents
```

**Target paths and safeguards:**

- **Skills & overwrite behavior**: `%USERPROFILE%\.codex\skills\` for Codex and `%USERPROFILE%\.gemini\config\skills\` for Antigravity (platform-specific entries override `shared/`). Syncing a managed skill replaces the same-named target folder with the repository version; save any personal edits back into this repo or keep a separate copy. `-IncludeOrca` syncs `orca-collaboration` and its `references/` to selected targets; omitting `-IncludeOrca` simply skips installing/updating it without removing a previously installed copy.
- **Shared collaboration rules**: Syncs `shared/rules/agent-collaboration.md` to `%USERPROFILE%\.codex\references\` and `%USERPROFILE%\.gemini\config\skills\_shared\` (inside Antigravity's readable skills tree without `SKILL.md`, avoiding standalone chat interference or Codex's `.rules` directory).
- **Default sync mode (`Copy`)**: Uses physical directory copies (`-Mode Junction` optional); never overwrites or removes unrelated third-party skills (such as `ui-ux-pro-max`), unknown custom skills, `config.toml`, or `default.rules`, and protects global rules unless `-IncludeGlobalRules` / `-IncludeCodexAgents` is explicitly passed (creating `.bak` backups first).

### 2. Optional: Enable Multi-Agent Collaboration with Orca

1. Install the `agy` CLI (Windows PowerShell: `irm https://antigravity.google/cli/install.ps1 | iex`) and [Orca Desktop](https://orca.dev/) per official docs, and enable Orchestration in Orca settings.
2. Install official Orca Skills independently via Orca's official command (`install.ps1` does not install external tools):

```bash
npx skills add https://github.com/stablyai/orca --skill orchestration --global
npx skills add https://github.com/stablyai/orca --skill orca-cli --global
# Optional: desktop and external browser GUI control
npx skills add https://github.com/stablyai/orca --skill orca-computer-use --global
```

3. **Activation & Role-Based Collaboration**:
   - **Auto-enable with standalone isolation**: Enabled by default in Orca primary Agent chats without a Worker preamble (manual `/orca-collaboration` remains supported); standalone Antigravity and Codex chats are unaffected.
   - **Role-based, task-driven recommendations & inline overrides**: Roles (Coordinator / Designer / Executor / Reviewer / Researcher) are decoupled from models, with personal preferences, complexity, and quota principles centralized in [references/model-preferences.md](orca/skills/orca-collaboration/references/model-preferences.md). Coordinators proactively recommend models per task, and inline overrides (or pre-approved fallback models) never modify the defaults file.
   - **Single pre-implementation confirmation**: Before starting new features or larger changes, the Coordinator briefly summarizes goal, scope, recommended roles/models with rationale, optional fallback, protected items, and verification. One approval covers routine dispatches, review fixes, and pre-approved fallback switches within scope (Git writes and sandbox elevations still require separate approval). Cross-platform Coordinator handoffs can use `manage-project-handoff` to record collaboration context and reference IDs.

> [!NOTE]
> The default daily collaboration workflow (`Neon → Hydrogen → Sol → Neon`, Executor session reuse, UI/UX and formal-doc guardrails, Orca embedded browser, and single-action sandbox approval) has been verified locally on Windows with `agy` CLI and Orca Desktop; Codex as Orca Coordinator, Claude/Astra Workers, fallback switching, and cross-platform Coordinator handoffs remain to be validated in live runs.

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
| Shared collaboration rules | `%USERPROFILE%\.codex\references\agent-collaboration.md` | `%USERPROFILE%\.gemini\config\skills\_shared\agent-collaboration.md` |
| Native structured prompts | `request_user_input` | `ask_question` (plain chat for simple approvals) |
| Standalone subagents | `agents/luna-worker.toml` (Luna Max) | Native subagent tools |
| Orca collaboration role | Can auto-load `orca-collaboration` as Coordinator (unified Orca dispatch); follows shared guardrails in Worker mode without spawning subagents | Auto-loads `orca-collaboration` as Orca Coordinator (standalone mode unaffected) |
