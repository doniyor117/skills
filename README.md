# skills

My custom skills, one folder each, on the [Agent Skills](https://agentskills.io) standard.

| Skill | What it does |
| --- | --- |
| [`no-ai-slop`](no-ai-slop) | Write prose that reads like a person wrote it, not a language model. |
| [`doniyors-writing`](doniyors-writing) | Draft or edit text in Doniyor's voice in English, Uzbek, or Russian. |

## Quickstart

Pick where the skills should live. All three routes install the same skills.

| Scope | Who gets it | Skills (script) | Plugins (Claude Code) |
| --- | --- | --- | --- |
| **User** | You, in every project | `~/.claude/skills` | `--scope user` (default) |
| **Workspace** | Everyone who opens this project | `./.claude/skills` | `--scope project` |
| **Local** | You, in this project only | n/a | `--scope local` |

### 1. Skills, with the install script

Run it from the project folder for a workspace install, or anywhere for a user install. It works from a clone or on its own: without a clone it downloads the repo first.

**Windows** (PowerShell 5.1 or 7+):

```powershell
# user: every project
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/doniyor117/skills/main/install.ps1)))

# workspace: this project only, one skill
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/doniyor117/skills/main/install.ps1))) -Scope workspace no-ai-slop

# from a clone
.\install.ps1 -List
.\install.ps1 -Scope workspace -Force
```

If PowerShell blocks a local `.\install.ps1`, run `powershell -ExecutionPolicy Bypass -File .\install.ps1` once. The one-liner above isn't affected.

**macOS, Linux, WSL:**

```bash
# user: every project
curl -fsSL https://raw.githubusercontent.com/doniyor117/skills/main/install.sh | bash

# workspace: this project only, one skill
curl -fsSL https://raw.githubusercontent.com/doniyor117/skills/main/install.sh | bash -s -- --workspace no-ai-slop

# from a clone
./install.sh --list
./install.sh --workspace --force
```

| Option (PowerShell / bash) | Meaning |
| --- | --- |
| `-List` / `--list` | Show available skills and exit |
| `-Scope workspace` / `--workspace` | Install to `.claude/skills` in the current folder instead of your home folder |
| `-Target DIR` / `--target DIR` | Install to any folder |
| `-Force` / `--force` | Overwrite a skill that is already installed |
| names after the options | Install only those skills (default: all) |

For a workspace install, commit `.claude/skills` so teammates get the skills when they pull.

### 2. Plugins, in Claude Code

```
/plugin marketplace add doniyor117/skills
/plugin install no-ai-slop@doniyor-skills
/plugin install doniyors-writing@doniyor-skills
```

Or from a terminal, choosing the scope:

```bash
claude plugin marketplace add doniyor117/skills --scope project
claude plugin install no-ai-slop@doniyor-skills --scope project
```

To make a workspace pick the plugins up for everyone automatically, put this in the project's `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "doniyor-skills": { "source": { "source": "github", "repo": "doniyor117/skills" } }
  },
  "enabledPlugins": {
    "no-ai-slop@doniyor-skills": true,
    "doniyors-writing@doniyor-skills": true
  }
}
```

### 3. Other agents

Through the [skills](https://skills.sh) CLI:

```bash
npx skills add doniyor117/skills                        # pick from the list
npx skills add doniyor117/skills --skill no-ai-slop     # one skill
```

### 4. claude.ai

Zip one skill folder (for example `no-ai-slop/`) and upload it under Settings, Capabilities, Skills.

## Adding a skill

Create a folder named exactly like the skill's `name`, with a `SKILL.md` inside, and add an entry to `.claude-plugin/marketplace.json`. Each skill's own `AGENTS.md` has its maintenance rules.

The standalone repos `no-ai-slop` and `writing-skill` are superseded by this one.
