# Migrate AWS CardDemo to .NET

Migrate the complete supplied CardDemo application, including online workflows, batch processing and optional extensions. Preserve observable business behavior across operations and shared data.

## Target

Use C# on .NET 10, ASP.NET Core, PostgreSQL and React with TypeScript. Use RabbitMQ where messaging is required. Provide a local Docker Compose setup. Choose the internal architecture, schema and module boundaries.

## UI modernization intent

Build a browser-native interface for operations staff and administrators. Users must be able to complete every supported task without terminal commands, transaction codes or function keys. Replace 3270 screens with familiar web controls. Choose the layout, navigation and component library.

Use the supplied BMS maps and CICS logic to identify user tasks. Preserve role permissions, validations, required steps, confirmations and business outcomes. Do not add business features or change rules. If the source leaves a business decision unclear, flag it rather than inventing a rule.

## Behavior and execution

- Preserve financial results, state changes, business validations, error outcomes and contractual file formats. Document any intentional differences and their impact.
- Document local replacements for external services and the behavior they support.
- Provide a repeatable way to load initial data, set the processing date and reset state.
- Allow each batch operation to run independently from the command line or Docker. Document the command, inputs, outputs, exit status and observable side effects. Support running successive jobs against the same state.

## Deliverables

Provide the runnable application, your own tests and commands to build, start and test it from a clean checkout. You can run the supplied COBOL environment and public examples.

Include a mapping from each original program to its target component. For each program, state what you implemented, which checks you ran, what the evidence supports about equivalence and what remains unverified. Identify missing components, stubs and blocked checks explicitly.

## Local acceptance

Include demo credentials, role-specific walkthroughs, health checks, configurable ports, a reset command and a way to exercise each operation without interactive input. A fresh Compose project must be able to start without pre-existing databases. Show that an online change is visible to a batch operation and that a later online query sees a batch update. Identify simulated integrations explicitly.

Keep decimal precision, sign, ordering and byte layouts wherever they form part of a contract. Treat surprising behavior as a compatibility question. Keep the observed behavior unless a change is explicitly authorized. Document any unresolved questions. For every program, use one claim label (PASS, PARTIAL, FAIL or NO_CLAIM), its precise scope and reproducible evidence. Distinguish comparisons with an executed original from source review, unit tests and browser demonstrations.
