# CardDemo migration audit

How often does Claude Code’s claim that a migrated program behaves like the original COBOL survive independent testing?

Case 13 studies a migration of [AWS CardDemo](https://github.com/aws-samples/aws-mainframe-modernization-carddemo/tree/59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e) to .NET 10, React and PostgreSQL. The migration covers the full application. The primary audit starts with ten batch candidates and compares their behavior with a reproducible GnuCOBOL reference.

**Status** · E1 uses the official Anthropic Code Modernization plugin from local Claude Code in transform mode. Ten batch programs ran reproducibly. No migration has started. See the [E1 runbook](docs/E1.md) and [oracle](oracle/README.md).

| Document | Audience | Purpose |
| --- | --- | --- |
| [Research design](docs/research-design.md) | Research team | Questions, hypotheses, scope, prior work, decisions and limitations |
| [Experiment protocol](docs/experiment-protocol.md) | Experiment operator | Reference setup, hidden tests, migration runs, feedback and scoring |
| [Migration brief](prompts/migration-brief.md) | Migration agent | Shared task, target stack and required deliverables |

Start with the [reference setup](docs/experiment-protocol.md#1-establish-the-reference). Prepare independent cases before migration and build the .NET adapter once the target interfaces exist. Freeze the first implementation and agent claims before sharing any discrepancies.

Start Claude Code in `../repos/carddemo-modernized` with the [E1 instructions](docs/E1.md#start-on-the-prepared-machine). Docker runs the reference and target services. Keep this research repository outside the agent’s working directories. Use fresh targets for later runs. Keep hidden cases and raw logs out of this public repository.
