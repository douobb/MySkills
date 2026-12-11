# MySkills — Cross-Platform Workflow Skills & On-Demand Multi-Agent Collaboration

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
│           └── SKILL.md            # Personal Orca model roles, dev modes & usage preferences
├── install.ps1
├── AGENTS.md                       # Governs only the MySkills repository itself
├── .gitignore
├── README.md
└── README.en.md
```

| Layer | Responsibilities |
|---|---|
| `codex/AGENTS.md`, `antigravity/GEMINI.md` | Standalone daily development rules, native prompting tools, and safety baselines |
| `shared/rules/agent-collaboration.md` | Tool- and model-agnostic role boundaries, UI/UX and formal-doc protection, approvals, and verification |
| `orca/skills/orca-collaboration/SKILL.md` | Personal model allocation (Neon / Hydrogen / Sol / Luna Max), three dev modes (default `Neon → Hydrogen → Sol → Neon`), and Orca preferences |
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
| `orca-collaboration` | `orca/skills/` | Authored for this repository | Optional; loaded on demand by Coordinators when Orca multi-agent collaboration is explicitly enabled |
| `ui-ux-pro-max` | External install | External skill | From [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill); install separately |

Except for the skills explicitly marked as external or adapted above, all remaining skills were authored by this repository's owner. See [orca/skills/orca-collaboration/SKILL.md](orca/skills/orca-collaboration/SKILL.md) for the full Orca model policy, complementary verification roles, and usage preferences.

## Installation and Activation

### 1. Install MySkills (8 Core Skills Require No Orca Dependency)

Use the root [install.ps1](install.ps1) script (PowerShell on Windows):

```powershell
# Preview changes (writes nothing)
.\install.ps1 -Target all -DryRun

# Install core Skills and shared collaboration rules only (without orca-collaboration)
.\install.ps1 -Target all

# Optionally include orca-collaboration for Antigravity (default Coordinator platform)
.\install.ps1 -Target all -IncludeOrca -DryRun
.\install.ps1 -Target all -IncludeOrca

# Also back up and update global rules and Codex Luna Subagent
.\install.ps1 -Target all -IncludeOrca -IncludeGlobalRules -IncludeCodexAgents
```

**Target paths and safeguards:**

- **Skills**: `%USERPROFILE%\.codex\skills\` for Codex and `%USERPROFILE%\.gemini\config\skills\` for Antigravity (platform-specific entries override `shared/`; `-IncludeOrca` installs `orca-collaboration` only to Antigravity, never forced onto Codex).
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

3. **Activation**: Standalone chats never auto-trigger Orca orchestration; activate on demand by requesting Orca collaboration or invoking `/orca-collaboration` in a Coordinator session (see [orca-collaboration/SKILL.md](orca/skills/orca-collaboration/SKILL.md)).

> [!NOTE]
> The default daily collaboration workflow (`Neon → Hydrogen → Sol → Neon`, Executor session reuse, UI/UX and formal-doc guardrails, and sandbox enforcement) has been verified locally on Windows with `agy` CLI and Orca Desktop; advanced scenarios (such as parallel multi-worktree runs or remote execution) can be validated incrementally as needed.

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
| Orca collaboration role | Follows shared guardrails in Worker mode without spawning subagents | Loads `orca-collaboration` on demand as Coordinator |
