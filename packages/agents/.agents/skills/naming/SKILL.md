---
name: naming
description: How to name things in the user's code, covering variables, functions, classes, files, packages, modules and tests. Use this whenever you create or rename anything, including when planning a project structure. The user wants plain, human names, not fancy or clever ones.
---

# Naming

Names should be plain words a normal developer would say out loud. If a name sounds like a thesaurus entry, pick the everyday word.

## Rules

- Say what the thing does or is. Prefer a longer, clear name over a short clever one. `load_user_settings` beats `hydrate`.
- Functions start with a plain verb: `load`, `read`, `save`, `build`, `find`, `check`, `send`, `get`, `make`, `run`.
- Variables and classes are plain nouns: `user_list`, `ModelLoader`.
- Two to four words is usually right. If you need more than four, the thing probably does too much.
- No vague catch-all words: avoid `manager`, `handler`, `helper`, `utils`, `processor`, `service` unless nothing more specific fits.
- Abbreviate only what everyone knows (`id`, `url`, `config`, `db`). Do not invent abbreviations.
- If you would need a comment to explain the name, rename it instead.

## Swap fancy words for plain ones

| Instead of | Use |
|---|---|
| hydrate, materialize | load, build, fill |
| ingest | read, load |
| orchestrate, coordinate | run, manage (only if truly managing), or the specific steps |
| dispatch | send, call |
| resolve | find, look up |
| instantiate | create, make |
| propagate | pass, send |
| canonicalize, normalize (when vague) | clean, convert, lowercase (say what it does) |
| compute, derive, synthesize | calculate, get, make |
| ephemeral, transient | temp |
| payload | data, body |
| artifact | file, output |

## Quick check

Would a new teammate know what this does from the name alone, without opening it? If not, rename it. Casing rules are in the `python-style` skill.