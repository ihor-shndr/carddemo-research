# CardDemo migration audit

How often does Claude Code’s claim that a migrated program behaves like the original COBOL survive independent testing?

Case 13 studies a migration of [AWS CardDemo](https://github.com/aws-samples/aws-mainframe-modernization-carddemo/tree/59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e) to .NET 10, React and PostgreSQL. The migration covers the full application. The primary audit starts with ten batch candidates and compares their behavior with a reproducible GnuCOBOL reference.

**Status** · Research design and run preparation. The next step is to reproduce the local Docker reference runs and confirm which programs qualify for comparison.

| Document | Audience | Purpose |
| --- | --- | --- |
| [Research design](docs/research-design.md) | Research team | Questions, hypotheses, scope, prior work, decisions and limitations |
| [Experiment protocol](docs/experiment-protocol.md) | Experiment operator | Reference setup, hidden tests, migration runs, feedback and scoring |
| [Migration brief](prompts/migration-brief.md) | Migration agent | Shared task, target stack and required deliverables |

Start with the [reference setup](docs/experiment-protocol.md#1-establish-the-reference). Prepare independent cases before migration and build the .NET adapter once the target interfaces exist. Freeze the first implementation and agent claims before sharing any discrepancies.

Run each migration in a separate workspace. Copy the brief there along with the permitted source and public fixtures. Keep private test cases and raw session logs outside the agent’s workspace and out of this public repository.
