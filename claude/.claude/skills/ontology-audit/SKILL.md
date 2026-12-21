---
name: ontology-audit
description: Audit a codebase for code that works around a mismatch between what a domain concept is and how the code models it, grouped by root cause.
disable-model-invocation: true
---

# Ontology audit

Find every **workaround**: code that exists only because the model of a concept disagrees with what the concept *is*, in its identity, kind, cardinality, lifecycle, dimension or relationships. A workaround is a symptom; its **root cause** is the modelling mismatch, and the root cause is what the report is organised around. This audit only reads: it edits no file.

If the user named an area, audit only that area.

**Mode.** Count the lines of hand-written, non-test code in scope, the contract and schema included (`wc -l`); operational config does not count. Up to 5,000 lines, run **solo**: you audit every slice yourself, which costs about a fifth of the tokens and finds most of what auditors find. Above 5,000, or when the user asks for subagents, run with **auditors**. Tell the user the count and the mode before step 2.

## Steps

1. **Read the model.** Read the glossary (`GLOSSARY.md`, `CONTEXT.md`, or the map that points to several), the ADRs, the architecture doc and any earlier review, audit or backlog of deferred findings (look in `docs/` and at the repo root). When the glossary does not define the domain concepts, take them from the README, guides and diagrams, and say so in the report. Note the generated-code directories. Done when you can name every domain concept and say which files hold it.

2. **Slice.** In scope is the hand-written application code with its contract (an API spec, or the message and event schemas between services), schema and tests. Operational config (deployment values, alert rules, dashboards, autoscaler config) is in scope only where a reference leads into it: that is where copied invariants hide. Build scripts, hooks and CI are out. Split it into 3–4 concept slices, each a cluster of related domain concepts with the files of every layer that holds them (in a repo with one package per service, the package) and its part of the contract and schema. Add one **cross-cutting** slice for the translation layers: error mapping, request or message decoding, middleware, retries and dead-lettering, persistence setup and wiring. Then give every concept exactly one **owner** slice, including concepts whose code spans several slices (a filter in another slice's query, field paths used everywhere). A relationship between two concepts belongs to the owner of the one that contains it: a line's quantity belongs to the line. Done when every in-scope file belongs to a slice and every concept has one owner.

3. **Audit.** The brief in [AUDITOR-BRIEF.md](AUDITOR-BRIEF.md) says what to look for and how to report it.
   - **Auditors:** launch one `general-purpose` subagent per slice, all in one message, each with the brief filled in for its slice, with the concepts it owns and the concepts the other slices own. Done when every auditor has reported.
   - **Solo:** apply the brief to each slice in turn, its tests last. Before each slice, reread the brief's list of shapes and look for every one of them. After the last slice, walk the list of shapes once more across the whole codebase: shapes that span concepts (one type with several meanings, one sentinel or error with several meanings, codes kept as free text) hide from a slice-by-slice pass. Done when every file of every slice has been read, tests included, and the final pass is complete.

4. **Verify.** Drop what does not hold; move what is doubtful, or covered by the brief's exclusions, to borderline.
   - **Auditors:** for every finding you will cite, open at least one of its locations and confirm the code does what the auditor claims. Done when every cited finding has one location you checked yourself.
   - **Solo:** reopen every `path:line` you will cite, since line numbers recalled from earlier reads drift. Done when every cited location has been reopened.

5. **Merge.** A root cause is one modelling mismatch. When the same mismatch recurs across concepts (the same sentinel, the same type serving as draft and saved entity), it is one root cause that names every concept it affects. Keep two different mismatches apart even when one larger refactor would remove both: the leverage list in the report groups them. Done when no two root causes describe the same mismatch, whether for the same concept or different ones.

6. **Report** to the user, in the user's language, in this shape:
   - One opening sentence: how many root causes, and which few explain the most code.
   - One section per root cause, the one with most workarounds first. The heading states the mismatch in one sentence ("A shipment's status is a nullable timestamp, not a state"). Under it, one bullet per workaround: `path:line`, as a clickable repo-relative link when the audited repo is the working directory and as plain text otherwise, and what that code does to compensate. Mark with "(known)" anything an earlier review already reported, and with "(ADR NNNN)" anything a recorded decision chose deliberately.
   - **Borderline**: findings that may be ordinary logic, one line each.
   - **Glossary gaps**: places where the glossary itself is silent or contradicts the code, and glossary concepts the code does not implement yet, if any.
   - **Highest leverage**: at most five model changes, each naming the root causes it would remove and any ADR it would reopen.
   - Last line, in the user's language. **Auditors:** "Every finding was checked against the code at one location at least; the other locations come from the auditors." **Solo:** "Audited by a single agent: every cited location was reopened, but no second reader reviewed the findings."
