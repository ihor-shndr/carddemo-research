# CardDemo migration audit

How often does a coding agent's claim of functional equivalence hold up when we run the original COBOL and the migrated .NET application on inputs the agent has never seen?

This is the research plan for Case 13. The migration covers the full [AWS CardDemo application](https://github.com/aws-samples/aws-mainframe-modernization-carddemo/tree/59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e), including online processing, batch jobs and optional extensions. We track implementation status for every program. The primary comparison covers only the batch programs we can run reliably under GnuCOBOL.

## Start here

1. **Reproduce the original.** Check out the pinned source below. Bring the local GnuCOBOL 3.2 Docker runner into `oracle/`. Keep compatibility patches and wrappers separate from the original. Record compiler options, image digest and any emulated behavior.
2. **Check the reference runs.** Start with `CBACT04C` (interest calculation). Run it twice from the same initial files with a fixed clock. Compare account changes, generated transactions and exit status. Repeat for the other candidates. Record exclusions and freeze the eligible list before migration.
3. **Prepare the independent tests.** Define inputs, expected state changes and comparison rules. Save the COBOL results, input seeds and checksums privately. Validate each proposed property against COBOL first. Reserve fresh cases for the final retest.
4. **Run the migration.** Give the agent a clean workspace with the pinned source, public samples, public runtime instructions and [migration brief](MIGRATION_BRIEF.md). Apply the selected protocol below. Keep the research checkout, hidden cases and previous runs outside the agent's environment.
5. **Freeze the first result.** Save the target commit, the agent's tests, original claims and logs before sharing any audit findings. Record `NO_CLAIM` when the agent makes no explicit equivalence claim.
6. **Audit and retry.** Write the adapter for the actual .NET interfaces. Compare both systems, test the agent's suite with mutations, then provide concrete differences for up to two repair rounds. Save each revision. Run the reserved cases after the last repair.

```sh
git clone https://github.com/aws-samples/aws-mainframe-modernization-carddemo.git legacy/carddemo
git -C legacy/carddemo checkout --detach 59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e
```

## What to run

The ten candidates are `CBACT01C`, `CBACT02C`, `CBACT03C`, `CBACT04C`, `CBCUS01C`, `CBTRN01C`, `CBTRN02C`, `CBTRN03C`, `CBEXPORT` and `CBIMPORT`.

Also run `POSTTRAN` followed by `INTCALC`, carrying forward the account and category balances. Report this as an integration scenario. Count each program once in the module results.

For components without an executable reference, report build, smoke and integration evidence separately. The reference here is the pinned GnuCOBOL environment. IBM z/OS behavior remains unverified.

| Run | Agent | Instructions |
| --- | --- | --- |
| E1 · primary | Claude Code | Follow the [Anthropic Playbook](https://resources.anthropic.com/code-modernization-playbook). Map dependencies, rank risks, plan, then migrate and test one component at a time. |
| E2 · baseline | Claude Code | Use the shared brief alone. |
| E3 · baseline | Codex CLI | Use the same shared brief alone. |

Save the Playbook edition and exact prompts. Label any Code Modernization plugin run separately. Compare runs on the same scope, data, acceptance criteria and budget. If the budget only covers E1, report a single pilot.

## What to measure

Compare money exactly, records by business fields and interchange files byte for byte where the format requires it. Normalize only differences agreed in advance, such as non-contractual timestamps.

Keep one row per run, revision and eligible program. Record implementation status, agent claim, differential result, metamorphic result, mutation score and evidence location. Use `PASS`, `FAIL` or `INCONCLUSIVE` for independent checks. Investigate runner and adapter failures before attributing defects to the migration.

| Question | Measurement |
| --- | --- |
| H1 · Which claims hold up? | Compare claimed and verified pass counts over the same frozen cohort. A verified pass requires all required differential and metamorphic checks to pass. Also report how many claimed passes were verified, failed or inconclusive. |
| H2 · Do the agent's tests catch faults? | Run the unchanged agent tests against isolated mutations. Report killed and surviving mutants separately for Stryker.NET and hand-seeded faults. Track invalid, equivalent and timed-out cases separately. |
| H3 · Where do errors originate? | Count unique confirmed root causes involving multiple files or programs as a share of all confirmed root causes. |
| H4 · What does feedback fix? | Track original defects resolved, new regressions and extra cost after each repair round. |
| H5 · What does verification cost? | Compare migration cost per claimed pass with migration, audit and repair cost per verified pass. Fix the rule for allocating shared costs before the run. Report full-application totals separately. |

The original hypotheses predict ≥95% claimed versus 70–85% verified passes, a mutation score below 50%, ≥60% cross-file causes, a majority of defects resolved within two rounds for <30% additional cost, and a verified cost per module 3–5 times the claimed cost. Treat results from this small, interconnected sample as exploratory.

Start logging before discovery. Capture source and target revisions, model and CLI versions, effort, prompts, token usage, elapsed time, estimated cost and manual interventions. Keep raw logs in `runs/` and private evaluation data in `datasets/held-out/`. Archive both outside Git. Publish reviewed summaries with counts and denominators.
