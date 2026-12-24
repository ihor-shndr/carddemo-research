# Case 13 · Research design

**Draft for review** · [Experiment protocol](experiment-protocol.md) · [Shared migration brief](../prompts/migration-brief.md)

## Research question

When Claude Code follows Anthropic’s [Code Modernization Playbook](https://resources.anthropic.com/code-modernization-playbook), how many of its claims of functional equivalence survive an independent check against the original COBOL?

A team considering a migration needs to know which claims it can reproduce, what the agent’s own tests miss, and how much it costs to resolve the differences. We will keep the agent’s first answer, check it on unseen cases, then measure what changes when the agent receives specific counterexamples.

This is an exploratory study with an initial budget of **one to two person-weeks**. The primary run and its independent audit take priority. If time runs out, report partial delivery, untested components and missing comparisons explicitly.

## Why migrate the whole application?

[AWS CardDemo](https://github.com/aws-samples/aws-mainframe-modernization-carddemo/tree/59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e) combines online card operations, overnight processing and shared financial records. A posting job changes category balances that a later interest job reads. An agent can pass isolated tests for both jobs while handing the wrong state from one to the next.

The initial inventory lists **44 COBOL programs**, including the optional extensions. Of these, 25 are online programs and 19 are batch programs or subprograms. Reconcile the inventory against the pinned revision before the first run. Include copybooks, BMS screen maps, JCL, utilities and data definitions when mapping dependencies.

The migration brief covers the entire application. This exercises discovery, risk ranking, decomposition, migration order, integration and the agent’s handling of dependencies it cannot execute locally. Track each source program even when one target service replaces several programs. Count stubs, incomplete features and missing components explicitly.

The primary equivalence study starts with **ten batch candidates**. Each needs a repeatable reference execution. Online CICS flows and any other components without a runnable reference receive separate build, integration, browser and source-derived acceptance checks. Report both application completeness and batch equivalence, with their respective denominators.

## What we are testing

These are the original hypotheses, recorded before collecting results. The acceptance checks are defined separately in the protocol.

| ID | Prediction | How to evaluate it |
| --- | --- | --- |
| H1 | The agent claims success for at least 95% of modules. Independent checks confirm 70–85% of modules. | Compare both rates on the same frozen cohort and trace each claim to its verdict. |
| H2 | The agent’s tests score below 50% on mutation testing. | Run the original agent suite against mutated copies of the target. Report automated and hand-seeded faults separately. |
| H3 | At least 60% of confirmed defects involve dependencies across files or programs. | Group failures by root cause and trace each cause to the code and data involved. |
| H4 | Two rounds of feedback resolve more than half the initial defects for less than 30% extra cost. | Compare the frozen first version with both repairs. Track new regressions separately. |
| H5 | A verified module costs 3–5 times as much as a module the agent reports as equivalent. | Apply the same cost allocation across the cohort and report the two unit costs. |

## Migration target and design freedom

Use a behavior-preserving port to **C# on .NET 10**. C# lets the research team inspect the result, write adapters and run integration tests in a familiar environment. A shared target stack controls one source of variation between experiments.

| Area | Working choice | Reason |
| --- | --- | --- |
| HTTP and UI | ASP.NET Core, React and TypeScript | Reproduce user tasks and validate them in a browser. |
| Persistence | PostgreSQL | Reset a known state and compare business records before and after each operation. |
| Messaging | RabbitMQ where needed | Exercise message-driven behavior locally. Document any substitute for MQ. |
| Execution | Docker Compose and individually callable batch operations | Run one operation or a chain from controlled initial data. |
| Testing | xUnit, Stryker.NET, Python with Hypothesis or FsCheck for .NET properties | Keep the agent's test suite identifiable and generate reproducible independent cases. |

The agent chooses the solution layout, service boundaries, schema, persistence library, API, job orchestration and implementation of mainframe dependencies. A single executable can dispatch multiple operations. For each source program, the team must be able to identify the corresponding target behavior, provide inputs and inspect the resulting state.

Preserve financial results, records, rejections, ordering where contractual, and partial updates on failure. A suspected legacy bug remains part of the observed reference behavior. Record any approved change separately and retain the raw difference. An approval after seeing a failure cannot retroactively turn the original result into a match.

## Reference execution and sample

Use the unmodified upstream checkout and a versioned GnuCOBOL 3.2 environment. Keep all compatibility code outside the checkout. The pinned [source directory](https://github.com/aws-samples/aws-mainframe-modernization-carddemo/tree/59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e/app/cbl) contains the following candidates. Counts include comments and blank lines within each file and exclude external copybooks and JCL.

| Program | Lines | Operation | In Logos batch scope |
| --- | ---: | --- | --- |
| CBACT01C | 430 | Read accounts and write multiple output formats | Yes |
| CBACT02C | 178 | Read and display cards | |
| CBACT03C | 178 | Read card-to-account references | |
| CBACT04C | 652 | Calculate interest | Yes |
| CBCUS01C | 178 | Read and display customers | |
| CBTRN01C | 494 | Look up references and accounts for daily transactions | |
| CBTRN02C | 731 | Post transactions and update balances | Yes |
| CBTRN03C | 649 | Produce a transaction report | Yes |
| CBEXPORT | 582 | Export related records | Yes |
| CBIMPORT | 487 | Import exported records | Yes |
| **Total** | **4,559** | **10 candidates** | **6** |

The initial local feasibility report describes successful runs of CBACT04C, CBTRN02C and CBACT03C. Reproduce those runs at the pinned revision before marking them eligible. Compilation alone leaves execution unconfirmed.

### Compatibility boundaries

| Dependency | What to establish |
| --- | --- |
| VSAM and JCL | Document indexed-file behavior, key ordering, file status, job parameters, utilities and state passed between steps. |
| COBDATFT, CEE3ABD and the clock | Validate date conversion for CBACT01C, abnormal termination and time control. Log the behavior of each substitute. |
| CBEXPORT and CBIMPORT | Review indexed-key declaration patches, record offsets and round-trip preservation. Retain the patch diff and its justification. |
| CBSTM03A | Its use of mainframe memory structures puts it outside the proposed primary cohort. Keep it in the application inventory. |
| CICS, IMS, Db2 and MQ | Document local substitutes, source-derived expectations and remaining gaps in integration evidence. |

The reference is the executable produced by the recorded compiler, options and compatibility layer. Differences in decimal representation, numeric truncation, binary layouts, EBCDIC collation and indexed files can affect the result. A comparison against this environment cannot establish behavior on IBM z/OS.

## Experiments

| Run | Agent | Treatment |
| --- | --- | --- |
| E1 · primary | Claude Code | Shared brief and a recorded edition of the Playbook. Follow its discovery, risk ranking, planning, incremental migration and self-testing process. |
| E2 · baseline | Claude Code | Shared brief with standard agent behavior. Keep model and effort aligned with E1. |
| E3 · baseline | Codex CLI | Same brief, inputs and constraints. Record any differences in tool access or model settings. |

E1 versus E2 estimates the added value of the Playbook on this task. E3 provides context across agents. A run using the [Code Modernization plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/code-modernization) has its own instructions and verification mechanisms. Give it a separate identifier and pin its version if included. The proposed plugin mode is `transform`.

Use fresh workspaces and the same source, public fixtures, budget policy and independent checks. If three full migrations exceed the budget, either rerun all compared variants on one common subset or leave the comparison open. Report a reduced-scope study separately.

## Independent evidence

Keep implementation status, the agent’s claim and the auditor’s finding in separate fields. Record the strongest supported evidence level with links to the actual checks. A missing test or unexecuted component must remain visible.

| Level | Evidence |
| --- | --- |
| V0 | No implementation |
| V1 | Target builds |
| V2 | Agent tests pass |
| V3 | Independent scenarios derived from the source pass |
| V4 | Differential checks against the executable reference pass |
| V5 | Required differential and metamorphic checks meet the coverage criteria fixed before the run |

Record mutation results separately. They measure whether the agent’s tests expose introduced faults. None of these levels establishes equality for every possible input.

### What can go wrong

Classify each confirmed root cause by its primary mechanism. Use numeric semantics, data representation, record layout, data access, shared state, orchestration, date arithmetic, error handling or changed transaction boundaries. Add a cross-file flag only with evidence of a dependency such as a shared copybook, an index key or a previous job’s write. One defect can break hundreds of cases.

Track harness defects, adapter mistakes and reference incompatibilities separately. Preserve the failed observation, repair the evaluation infrastructure and rerun the same frozen candidate before attributing a defect to the port.

## Related work

- **[Logos Research](https://www.logosresearch.ai/blog/verified-cobol-to-java-migration/)** migrated nine nightly jobs using six COBOL programs. They compared Java with GnuCOBOL and checked equivalence of Lean models under explicit assumptions. A conversion mismatch survived the initial parity suite. This motivates testing the limits of a passing suite and recording compiler-specific behavior.
- **[FORGE](https://github.com/ltoscano/forge-carddemo-cobol-to-java)** reports 44 migrated programs. Its [adversarial review](https://github.com/ltoscano/forge-carddemo-cobol-to-java/blob/main/adversarial-review/REPORT.md) distinguishes nine executable references from 35 programs assessed by reading the source. On eight sampled programs, parity tests caught three of 24 deliberate breaks. Those selected faults differ from the population generated by an automated mutation tool.
- The FORGE [reference report](https://github.com/ltoscano/forge-carddemo-cobol-to-java/blob/main/references/REPORT.md), [test report](https://github.com/ltoscano/forge-carddemo-cobol-to-java/blob/main/tests/REPORT.md), [decision log](https://github.com/ltoscano/forge-carddemo-cobol-to-java/blob/main/decision-log.md) and [cost breakdown](https://github.com/ltoscano/forge-carddemo-cobol-to-java/blob/main/totals.md) inform the setup. Record provenance and license terms for any reused infrastructure. Keep prior ports outside the migration workspace.

This study pairs each agent claim with an external verdict, the strength of the agent’s tests, repair outcomes and cost. Prior Java projects provide context. Differences in runtime, scope and test data prevent a direct ranking.

## Limits and decisions

With ten eligible programs, one program moves a rate by ten percentage points. Shared copybooks and job sequencing make observations dependent. A batch sample says little about interactive CICS behavior. Public examples may be familiar to the models. Model variability, target stack and the number of repeat runs further limit generalization. Publish counts alongside percentages.

| Decision | Status |
| --- | --- |
| D1–D5 | Agreed. Full application, .NET, callable batch operations, separate verification scope and GnuCOBOL reference. |
| D6–D7 | Compare the planned protocols and isolate the evaluator. Record any baseline omitted for budget reasons. |
| D8–D12 | Working defaults. React, PostgreSQL, Stryker.NET, ten reference candidates and a clean upstream checkout. Confirm tools and cohort before launch. |
| D13 | Open. If implemented, report ten synthetic COBOL traps as a separate benchmark. |
| D14 | Allow up to two repair rounds. |
| D15 | Open. Review candidate FORGE components before reuse. |

Before launch, record the Playbook edition, plugin treatment if any, UI fidelity, acceptable substitutions for optional integrations, approved behavior changes, permitted reference patches, time and token limits, human intervention rules and shared-cost allocation. The [protocol](experiment-protocol.md) defines the run order and measurements.
