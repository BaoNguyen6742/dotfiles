# Requirements phase

Goal: both you and the user agree on what is being built, and the user considers that acceptable as a base for the architecture.

## What to find out

Only ask about what is still unclear. Skip anything the user already told you.

- Goal: what problem does this solve, and for whom?
- Inputs and outputs: what goes in, what comes out, in what format?
- Scope: what is explicitly not part of this?
- Constraints: language, frameworks, hardware, performance, deadlines, existing code to build on.
- Done: how will the user decide it works?

## Process

1. Restate your understanding in a few lines.
2. Ask your batch of questions, each with a proposed default.
3. Update the restatement with the answers and ask if anything is still off.
4. Write `docs/agent/requirements.md` using the template below and ask for approval.

## Template for docs/agent/requirements.md

```
# Requirements

## Goal
One or two sentences.

## Inputs and outputs
- Input: ...
- Output: ...

## In scope
- ...

## Out of scope
- ...

## Constraints
- ...

## Done means
- ...

## Open questions
- Question, and what could go wrong if it stays open.
```
