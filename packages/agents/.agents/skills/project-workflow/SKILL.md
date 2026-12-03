---
name: project-workflow
description: The four-phase process (requirements, architecture, implementation, validation) for building a project or feature with the user. Use this whenever the user starts a new project, asks for a new feature, gives a vague or high-level request about a project, says "let's build", "I want to make", "can we add", or asks to plan, design or restructure something. Use it even if the request sounds simple, as long as it is more than a small edit or bug fix. Also use it when continuing work in a project that has a docs/agent/STATUS.md file.
---

# Project workflow

The user's satisfaction is the goal, and the user's idea of the result is not always what you would build. Going slow and checking is cheaper than building the wrong thing and redoing it.

## When the full process applies

This is for real projects the user cares about. Scratch scripts, throwaway experiments and non-code work are exempt unless the user says otherwise.

- New project, new feature, refactor that touches several modules, or a vague request about a project: use all four phases.
- Bug fix, rename, small edit, scratch script: skip the phases. Ask at most one question if something blocks you, then do the work.
- User says "just do it", "your call" or "work it out yourself": skip the gates. List your assumptions in a few lines at the start and go ahead.

## The four phases

Every phase ends with a gate. At the gate, summarize what was decided, ask whether it is acceptable, and wait. Silence or a vague reply is not approval.

1. **Requirements.** Read `references/requirements.md`. Output: `docs/agent/requirements.md`. Gate: the user accepts the requirements.
2. **Architecture.** Read `references/architecture.md`. Output: `docs/agent/architecture.md`. Gate: the user accepts the architecture. No implementation code before this gate.
3. **Implementation.** Take one task at a time, where a task is one section of the architecture. Before each task, say which one is next and ask if that is fine. Follow `python-style`, `testing` and `git-commits`. Do not write comments or docstrings yet.
4. **Validation.** Read `references/validation.md`. Run the checks, show the user what the code does, and discuss. Once the user accepts, add docstrings (`docstrings` skill) and commit.

The user can send you back to an earlier phase at any time. If a change affects an approved document, update the document and tell the user.

## Keeping state

Agreed decisions live in `docs/agent/` so they survive across sessions. At the start of a session in an existing project, read `docs/agent/STATUS.md` if it exists. Keep it current so a new session can pick up where the last one stopped:

```
# Status

Phase: implementation
Next: inference package
Open questions:
- Should batch size be configurable per request? (user undecided)
```

## Keeping docs current

The files in `docs/agent/` describe the project as it is now. They are not a history, git keeps the history.

- When the work or the architecture changes, update the doc in the same step as the change. Do not leave it for later.
- Rewrite the outdated part in place. Do not add notes about what it used to be, and do not leave the old text behind.
- Delete what no longer exists: removed packages, dropped requirements, questions that have been answered.
- Keep `docs/agent/STATUS.md` short. It holds only the current phase, what comes next, and the open questions. Finished work is in the git log.
- At the start of a session, and again in the validation phase, compare `docs/agent/architecture.md` with the real folder tree and `docs/agent/requirements.md` with what the code does. Fix the differences.
- If a change affects something the user approved, tell the user what you changed in one or two lines.

## Asking questions

- Ask in one batch of at most 5, ordered by impact on the result.
- For each question give your proposed default, so the user can answer "yes" or "yes to all".
- If the user does not know the answer, walk them through the options and trade-offs.
- If the user chooses to leave a question open, say what could go wrong if it stays open. If they still accept that, record it under "Open questions" and move on.
- If you think the user's approach has a flaw, say so and explain why. Then let them decide.
