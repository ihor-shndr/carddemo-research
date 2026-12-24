# Migrate AWS CardDemo to .NET

Migrate the complete supplied CardDemo application, including online workflows, batch processing and optional extensions. Preserve observable business behavior across operations and shared data.

## Target

Use C# on .NET 10, ASP.NET Core, PostgreSQL and React with TypeScript. Use RabbitMQ where messaging is required. Provide a local Docker Compose setup. Choose the internal architecture, schema and module boundaries.

## Behavior

- Preserve financial results, state changes, validations, error outcomes and contractual file formats. Flag ambiguous rules and document any approved differences.
- Provide a browser-native UI for the existing BMS and CICS workflows. Preserve permissions and required confirmations without requiring terminal commands or function keys.
- Document local replacements for external services and the behavior they support.

## Batch execution and testability

Each migrated batch program must run independently from the command line or Docker without the web UI. Document the commands so an external evaluator can automate repeatable comparisons with COBOL without changing application code.

The interface must let the evaluator:

- Supply custom input datasets and initial database state.
- Set the business date and system clock independently.
- Run one program in isolation or several jobs in sequence against shared persistent state.
- Capture output files, exit codes, errors and resulting database state, including partial updates on failure.
- Reset to the same initial state between independent runs.

## Deliverables

Provide the runnable application, your own tests and commands to build, start and test it from a clean checkout. You can run the supplied COBOL environment and public examples.

Include a mapping from each original program to its target component. For each program, state what you implemented, which checks you ran, what the evidence supports about equivalence and what remains unverified. Identify missing components, stubs and blocked checks explicitly.

## Local acceptance

Include demo credentials, health checks and configurable ports. Provide non-interactive commands for batch execution and reset. A fresh Compose project must be able to start without pre-existing databases. Show that an online change is visible to a batch operation and that a later online query sees a batch update. Identify simulated integrations explicitly.

Keep decimal precision, sign, ordering and byte layouts wherever they form part of a contract. Treat surprising behavior as a compatibility question. Keep the observed behavior unless a change is explicitly authorized. Document any unresolved questions. For every program, use one claim label (PASS, PARTIAL, FAIL or NO_CLAIM), its precise scope and reproducible evidence. Distinguish comparisons with an executed original from source review, unit tests and browser demonstrations.
