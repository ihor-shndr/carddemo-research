# E1 launch prompt

Start in the target repository so the plugin writes its analysis and implementation there. From the folder containing `repos/`:

```bash
cd repos/carddemo-modernized
claude --add-dir ../aws-mainframe-modernization-carddemo ../carddemo-inputs
```

Paste the entire block below as one message.

```text
/code-modernization:modernize carddemo --source ../aws-mainframe-modernization-carddemo

Use ../carddemo-inputs/instructions/migration-brief.md as my answers.
Goal: transform.

Preserve observable business behavior exactly, including known quirks.
Deliver one integrated application covering the complete supplied system.

Include the full migration brief verbatim in analysis/carddemo/INTENT.md
alongside the plugin's standard intent fields.

The local COBOL runner and public samples are in ../carddemo-inputs/runtime
and ../carddemo-inputs/samples. Read ../carddemo-inputs/runtime/README.md.

Treat the AWS checkout and carddemo-inputs as read-only. Keep all generated
artifacts in the current target repository.
Use only the supplied project materials. Ask me only what the brief
does not answer.
```

Check the intent before preflight. Let the plugin generate its own modernization plan for approval.
