---
name: code-smells
description: Scan a codebase for Fowler's code smells and rank the refactors that remove them by impact, effort and risk.
argument-hint: "[path or area]"
disable-model-invocation: true
---

# Code smells

Find the **smells** in a codebase (Fowler, _Refactoring_, ch. 3) and turn them into a short, ranked list of refactors. A smell is a symptom; the report is organised around the **refactor** that removes it, since one refactor often clears several smells. This scan only reads: it edits no file.

If the user named a path or area, scan only that, but follow references out of it to judge duplication and shotgun surgery. If they named specific smells, look only for those.

A smell counts when it has a **cost**: a bug it caused or hides, a commit that had to touch many places, a rule that cannot be tested on its own, a planned change it makes harder. Size and repetition point to where to look; the cost decides whether it is reported.

## Steps

1. **Read the ground rules.** Read the coding standards, ADRs, glossary and any backlog or earlier review (look at the repo root and in `docs/`). A documented decision overrides a smell. Done when you can say which patterns the repo chose on purpose.

2. **Measure.** In scope is hand-written code: production code first, then tests, then scripts and CI. Leave out generated, vendored and lock files. Collect with commands, not by eye:
   - lines per file, and the longest functions;
   - functions with many parameters;
   - blocks, helpers and literal lists that appear in more than one file;
   - files that change together: `git log --no-merges --name-only`, which is the evidence for shotgun surgery and divergent change. Skip bulk commits (imports, renames, formatting). For each pair that stands out, check in the current code that the shared cause is still there: a later refactor may have removed it, and history keeps counting it.

   Done when you have the numbers for each. If the repo has too little history for the last one, say so in the report.

3. **Read and match.** Read every production file in scope and match it against each smell in the catalogue below, the measured hot spots first. When the scope is too large to read whole, read the hot spots and their callers, and list what you did not read. Done when every smell in the catalogue has either a candidate with `path:line` or an explicit "none found".

4. **Verify.** Reopen every `path:line` you will cite. For duplication, compare the copies and note where they differ: a difference is either a reason to keep them apart or a latent bug. For each candidate, name its cost. Done when every candidate has a checked location and a named cost, or has moved to "Leave alone".

5. **Group and rank.** Merge candidates that one refactor would remove. Rank by impact, then lower effort, then lower risk:
   - **Impact**: how much of the cost goes away, and how often it is paid.
   - **Effort**: files touched, and whether it fits in one PR.
   - **Risk**: whether behaviour, a wire format, a schema or an operator's log or metric can change, and whether tests cover it.

   Done when each refactor stands as one PR, and any that depends on another says so.

6. **Report** to the user, in the user's language, in the shape below.

## Catalogue

**Too big**
- **Long Method**: one function mixes several jobs or levels of abstraction. Long but linear and cohesive is fine. → extract by job.
- **God Class**: one type or module holds unrelated responsibilities. → split by reason to change.
- **Long Parameter List**: callers pass many values, or flags that select behaviour. → parameter object, or separate functions.
- **Data Clumps**: the same few values travel together. → one type.
- **Primitive Obsession**: a string or number stands in for a domain concept (status, reason, money, id). → a small type.

**Hard to change**
- **Duplicated Code**: the same logic, not just the same look, in several places. → one shared home.
- **Shotgun Surgery**: one logical change needs edits in many files. → gather what changes together.
- **Divergent Change**: one module changes for unrelated reasons. → split it.
- **Repeated Switches**: the same branching on the same type recurs. → one map, or polymorphism.
- **Mutable Shared Data**: state that is written from many places. → one owner.

**Coupled**
- **Feature Envy**: a function uses another module's data more than its own. → move it there.
- **Message Chains**: callers walk `a.b().c().d()`. Fluent builders are fine. → hide the walk.
- **Insider Trading**: two modules rely on each other's internals. → a narrow interface.
- **Middle Man**: a type that mostly delegates. → call the target.
- **Refused Bequest**: a subtype ignores most of what it inherits. → composition.

**Not worth having**
- **Speculative Generality**: hooks, parameters or abstractions with one user. → inline.
- **Dead Code**: nothing reaches it, checked by search, including reflection, config and templates. → delete.
- **Lazy Element**: a wrapper that adds nothing. → inline.
- **Mysterious Name**: a name that hides or misstates what the thing does. → rename.
- **Comments as deodorant**: a comment that explains confusing code. Comments that give a reason are fine. → make the code clear.

## Report

- **Opening**: one or two sentences with the dominant problem and the overall state of the code. If the code is clean, say so and keep the list short.
- **Table**: `# | Refactor | Smells | Impact | Effort | Risk`, highest impact first, at most ten rows.
- **One section per refactor**:
  - **Where**: `path:line` for each place, as clickable links when the repo is the working directory.
  - **Cost**: the evidence (commit, bug, backlog item, untestable rule).
  - **Proposal**: the target shape in one or two sentences, naming the new function or type.
  - **Watch out**: behaviour that would change, latent bugs found, and docs or scripts that point at the code to be moved. Omit when empty.
- **Leave alone**: candidates that look like smells but are justified, one line each with the reason, plus the catalogue smells with no candidate, on one line.
- **Recommended order**: the order you would do them in and why, when it differs from the table.
- **Coverage**: what was not read, and that no tests were run.

End by asking which refactor to start with. Each one is a separate change, made only when the user picks it.
