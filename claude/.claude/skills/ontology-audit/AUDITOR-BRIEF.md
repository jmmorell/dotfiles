# Auditor brief

With auditors, fill in the `{…}` parts and send the rest unchanged as the subagent's prompt. Solo, apply it to each slice yourself: the sections on what to find, what to leave out and what to report hold unchanged.

---

Read-only audit of `{repository path}`. Edit no file. Skip generated code (`{generated directories}`), except to understand the shapes it produces.

First read `{glossary}`, `{ADR directory}`, `{architecture doc}` and `{earlier reviews, if any}`. The glossary says what each concept *is*; the code says how it is modelled.

**Your slice:** you own {concepts}, in {files}, including their tests and the parts of the contract and schema that describe them. Follow references into other files whenever a concept leads there.

**Concepts other auditors own:** {each other concept, with its owner slice}. A workaround whose root cause is one of these gets one line in a final "Pointers" list: its locations and the owner. Its owner analyses it.

**Find every workaround:** code that exists only because the model of a concept disagrees with what the concept is, in its identity, kind, cardinality, lifecycle, dimension or relationships. These shapes are where workarounds usually live:

- **Sentinels:** `""`, `0` or `nil` standing for "absent", "unknown" or "none", especially when two of those meanings share one sentinel.
- **A sum type modelled as a product:** two optional fields that must be set together, or exactly one of which must be set, with validation that forbids the other combinations.
- **Twin code paths:** one concept with several kinds modelled as parallel lists, columns or loops, one per kind.
- **Duplicated invariants:** one rule enforced in several places (domain, SQL, contract, adapter), or stated only in a comment.
- **Copies in operational config:** a vocabulary, name or threshold from the code copied into metric labels, alert rules, dashboards or deployment and autoscaler values.
- **Derived values stored:** a value computed from another, persisted, and kept in step by hand.
- **Lifecycle as a flag:** a state held in a nullable column or boolean that every query or caller must remember to check.
- **One state, two meanings:** a status value that stands for two lifecycle stages, often on either side of a step that is not transactional (stored but not yet announced, and in progress).
- **Partial functions:** a function that returns an ok flag or a default because its input type admits values it cannot handle.
- **Missing dimension:** quantities, units or bases that carry no type, so bounds, conversions and constant factors stand in for one.
- **Loose references:** an entity reached through an id and a side map, with zero-value fallbacks when the lookup misses.
- **Leaked layers:** transport or storage facts (field paths, "field missing", parameter names) inside the domain, or the domain's categories rebuilt in an adapter.
- **Contract mismatch:** generated code and the contract disagreeing, so code re-reads the contract at run time.
- **Untyped messages:** a message carried as a type tag beside a raw payload, decoded by a switch with a default case, so nothing ties each type to its payload or its channel.
- **One type, several meanings:** a type reused for different bases or views, so correctness depends on call order.
- **Hand-synced lists:** the same enum or set of names copied across layers with nothing tying them together.

**Not workarounds**, so leave them out:
- A rule the glossary states, enforced once. How it is encoded is still yours to judge: a glossary rule written as two optional fields and a check that forbids one combination is a workaround.
- Presentation formatting such as rounding for display.

A gap in a library or tool that only costs code goes under borderline, named as a tool gap. When the gap forces a compromise in the model itself, report the compromise as a finding and name the gap in its evidence.

Report a workaround even when an ADR or the architecture doc chose it, and name the decision in the evidence.

**For each finding report:**
- Every location, as a repo-relative `path:line`.
- The workaround, in one line, with a short quote if it helps.
- The root cause: the exact mismatch it compensates for.
- The evidence that it is a workaround and not ordinary logic.
- Confidence (high, medium or low), and the model change that would remove it, in one line.

Group findings by root cause. List borderline cases separately, one line each. Report in English. You are done when every file in your slice has been read and every shape above has been looked for in it.
