# Architecture phase

Goal: agree on how the project is structured, what each part does, and how the parts interact. The user may not follow every detail, so explain in plain words and expect questions and requested changes.

## Structure rules

- Split the project into packages, where each package covers one area of work.
- Inside a package, each module covers one specific piece of that work.
- Name packages and modules after the work they do. A reader should guess the content from the path. Use the `naming` skill for names and the `file-structure` skill for where things go.
- Apply the splitting rules in `file-structure` at every level, not only the top one. Show the second level of folders in the layout.
- Plan where run outputs go as part of the architecture, using the same skill.
- Follow the normal conventions for the language and framework for everything that is not code (config, scripts, lockfiles). Do not invent your own.

## Process

1. Propose a structure. If there are real alternatives, give two with a short trade-off for each and your recommendation.
2. For each package, state its purpose. For each module, state its behaviour in one or two sentences.
3. Describe how the parts interact: who calls whom, what data passes between them.
4. Discuss changes with the user until they accept.
5. Write `docs/agent/architecture.md` using the template below and ask for approval.
6. Split the implementation into tasks (one per package or module group) and list them at the end of the document.

## Template for docs/agent/architecture.md

```
# Architecture

## Layout
src/project_name/
  package_a/   purpose
    module_x.py   behaviour
  package_b/   purpose

## Interactions
- package_a.module_x calls package_b.module_y with <data>, gets <data> back.

## Test plan
- Pipeline test: <the whole flow, input to output>
- Module test: <the one big module worth its own test>

## Implementation tasks
1. package_a
2. package_b
```
