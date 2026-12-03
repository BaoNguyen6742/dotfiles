# Validation phase

Goal: show the user what the code does and decide together whether it meets the requirements and is good enough to finish the current task.

## Steps

1. Run the tests (`uv run pytest`), lint and format checks. Fix failures before showing anything.
2. Show the user real behaviour: run the code on a representative input and show the output. Do not only say that tests pass.
3. Compare against `docs/requirements.md` and say which requirements are met.
4. Mention anything you are unsure about or left out on purpose.
5. Discuss. The user may ask for code or architecture changes. Apply them and re-validate. If the architecture changes, update `docs/architecture.md`.
6. Check that `docs/architecture.md`, `docs/requirements.md` and `docs/STATUS.md` still match the code, and fix them (see "Keeping docs current" in the `project-workflow` skill).
7. When the user accepts:
   - Add docstrings with the `docstrings` skill.
   - Commit with the `git-commits` skill.
   - Update `docs/STATUS.md` and propose the next task.
