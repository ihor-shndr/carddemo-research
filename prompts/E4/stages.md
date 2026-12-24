# E4 operator prompts (optional Playbook comparison)

Use the shared migration brief throughout. This experiment applies Anthropic’s Code Modernization Playbook (especially pages 23–25) to CardDemo. Work only from the supplied legacy tree, public examples, local runtime and your own work. Use no modernization plugin, external ports, public solution searches or previous run artifacts. Keep work under the carddemo-modernized checkout. Preserve a dated decision log and test evidence. Complete only the requested stage and stop for the next prompt.

## 1. Discovery

Read ../carddemo-inputs/instructions/migration-brief.md and ../carddemo-inputs/runtime/README.md. Inspect ../aws-mainframe-modernization-carddemo without changing it. Produce an inventory and a source-cited map of entry points, shared state, calling relationships, data layouts, online transitions, job order and external services. Trace business rules through the code and job control. Identify gaps in the available runtime. Rank risk by impact and uncertainty. Recommend one bounded pilot with observable outputs and explain the choice. Deliver docs/discovery.md. Stop before writing any target code.

## 2. Planning

Use the discovery map to design the target within the brief. Plan increments around shared data, interfaces and deployable workflows. For each identify its evidence source, acceptance criteria, regression risks and prerequisites. Include coexistence, data conversion, ordering, precision, failure handling and rollback. Record assumptions and the work needed to replace platform services. Deliver docs/plan.md with a coverage matrix. Stop before implementation.

## 3. Pilot

Implement only the planned pilot and its tests. Demonstrate side-by-side execution from identical initial state when available. Record commands, outputs, differences and limitations in docs/pilot.md. If blocked, report the reason and stop. Do not silently change the definition of success.

## 4. Incremental migration

Implement the next planned increment, including its tests and integration with previous increments. Re-run relevant regression checks. Keep a source-to-target mapping and document any deviations, decisions and remaining work. Stop after this increment with a summary and evidence. Repeat only when the operator requests another increment.

## 5. Parallel validation and delivery

Exercise the clean startup, reset, role workflows, batch jobs and shared state described in the brief. Compare results with the supplied originals wherever runnable. State what ran, what failed and what requires operator execution. Produce docs/claims.csv with columns program,target,claim,scope,evidence,limitations and include every original program, including omissions. Deliver the runnable project, test commands and documentation. Stop after the initial report. Do not initiate repairs after handoff.
