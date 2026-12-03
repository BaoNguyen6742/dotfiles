---
name: python-style
description: Coding conventions for Python in the user's projects, covering naming, uv package management, error handling, module layout and when to write comments. Use this whenever writing, editing, reviewing or refactoring Python code, adding a dependency, creating a module or package, or setting up a Python project, even for small changes.
---

# Python style

These conventions are for real projects the user cares about. For scratch scripts and throwaway experiments, skip them unless the user asks.

## Naming

| Thing | Style | Example |
|---|---|---|
| Variable, function, module | `snake_case` | `load_model`, `batch_size` |
| Class | `PascalCase` | `ModelLoader` |
| Class variable | `Pascal_Snake_Case` | `Max_Retries = 3` |
| Module-level constant | `UPPER_SNAKE_CASE` (assumed, confirm) | `DEFAULT_TIMEOUT = 30` |

Instance attributes set in `__init__` are normal variables, so `snake_case`.

If ruff's naming rules complain about `Pascal_Snake_Case`, add the specific rule to the ignore list in `pyproject.toml`.

## Packages with uv

- Add: `uv add <package>`. Remove: `uv remove <package>`. Dev tools: `uv add --dev <package>`.
- Never use `uv pip install`. It does not record the dependency in `pyproject.toml`, and the install must be reproducible.
- Run things with `uv run`.

## Layout

- Where new files go: see the `project-structure` skill. Word choice for names: see the `naming` skill.
- One package per area of work, one module per specific piece of it.
- Use a `src/` layout unless the project already does something else.
- Tests live in `tests/`, see the `testing` skill.

## Error handling

Let it crash by default. Catch an error only when the program can do something useful with it:

- Validate at the edges, where outside data enters (API requests, files, user input).
- Do not wrap internal calls in try/except "just in case".
- When you do catch, catch the specific exception, not bare `except` or `except Exception`.

```python
# Good: input from outside is validated once, at the boundary
def load_config(path: Path) -> dict:
    if not path.exists():
        raise FileNotFoundError(f"Config not found: {path}")
    return tomllib.loads(path.read_text())

# Bad: hides real bugs
def predict(x):
    try:
        return model(x)
    except Exception:
        return None
```

## Comments and docstrings

Do not write comments or docstrings while implementing. The user may still change the code. They are added after the user approves it, in the validation phase. See the `docstrings` skill. A short comment is fine only if the code would be misleading without it.

## Commands

Adjust these if the project already uses something else.

- Tests: `uv run pytest`
- Lint and format: `uv run ruff check .` and `uv run ruff format .`

## Checks

Run `scripts/check_banned_words.sh` before showing work. It fails if the word "smoke" appears in `src/` or `tests/`.
