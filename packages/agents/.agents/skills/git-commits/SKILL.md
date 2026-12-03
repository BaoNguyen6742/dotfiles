---
name: git-commits
description: How to commit work in the user's projects, covering commit message format and splitting work into small commits. Use this whenever creating a git commit, preparing to commit, setting up git for a project, or when the user asks to save, commit or checkpoint work.
---

# Git commits

## Setup

If git is not set up in the project, or `user.name` / `user.email` are missing, ask the user to configure it. Do not configure it yourself.

## Message format

```
One-line summary of what the commit does

- Detail of one change
- Detail of another change
- Why, if it is not obvious
```

- Summary line: imperative mood, 72 characters or fewer.
- Blank line after the summary.
- At least one bullet below. Each bullet is one concrete change.

## Splitting

Each commit does one specific thing. If the diff mixes unrelated work (a new module, a dependency change, a formatting pass), split it into separate commits using `git add -p` or by staging files separately.

## When to commit

- After a validated task, when the user has accepted the result. Do not commit unfinished or failing work.
- Do not push unless the user asks.
- Docstrings added after approval are their own commit.

## Optional hook

`scripts/commit-msg.sh` rejects messages that do not follow the format. Install it with:

```
cp <this-skill-folder>/scripts/commit-msg.sh .git/hooks/commit-msg
chmod +x .git/hooks/commit-msg
```
