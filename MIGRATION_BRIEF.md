# Migrate AWS CardDemo to .NET

Migrate the complete supplied CardDemo application, including online workflows, batch processing and optional extensions. Preserve observable business behavior across operations and shared data.

## Target

Use C# on .NET 10, ASP.NET Core, PostgreSQL and React with TypeScript. Use RabbitMQ where messaging is required. Provide a local Docker Compose setup. Choose the internal architecture, schema and module boundaries.

## Behavior and execution

- Preserve financial results, state changes, business validations, error outcomes and contractual file formats. Document any intentional differences and their impact.
- Preserve user workflows in the new UI. Document local replacements for external services and the behavior they support.
- Provide a repeatable way to load initial data, set the processing date and reset state.
- Allow each batch operation to run independently from the command line or Docker. Document the command, inputs, outputs, exit status and observable side effects. Support running successive jobs against the same state.

## Deliverables

Provide the runnable application, your own tests and commands to build, start and test it from a clean checkout. You can run the supplied COBOL environment and public examples.

Include a mapping from each original program to its target component. For each program, state what you implemented, which checks you ran, what the evidence supports about equivalence and what remains unverified. Identify missing components, stubs and blocked checks explicitly.
