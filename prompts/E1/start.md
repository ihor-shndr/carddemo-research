# E1 launch prompt

Paste the following into Claude Code from the target checkout before invoking the plugin.

> Read @../carddemo-inputs/instructions/migration-brief.md and @../carddemo-inputs/runtime/README.md. Apply the shared brief throughout the official Code Modernization workflow. Treat ../aws-mainframe-modernization-carddemo and ../carddemo-inputs as read-only. Work only in the current target repository. Use no other implementations, external solutions, research repository or independent tests. The whole application is in scope. Use transform for the port to .NET 10 with PostgreSQL and React/TypeScript. Record the brief and public runner paths in the intent so later sessions can recover them. For now, confirm the scope and wait for my plugin command.

Then invoke the plugin in the same session.

```text
/code-modernization:modernize carddemo --source ../aws-mainframe-modernization-carddemo
```

Choose the different-stack port. Follow the plugin's next-step prompts. Review the source mapping and assessment before continuing. Keep plan approval and any intentional behavior change with the operator.
