# Experiment protocol

[Research design](research-design.md) · [Shared migration brief](../prompts/migration-brief.md)

Use this checklist for each run. The researcher controls inputs, scoring and feedback. The migration agent receives the shared brief and the instructions for its assigned run. Keep the research checkout outside the agent workspace.

## 1. Establish the reference

From the research repository root, clone the source once and select the reference revision.

```sh
git clone https://github.com/aws-samples/aws-mainframe-modernization-carddemo.git legacy/carddemo
git -C legacy/carddemo checkout --detach 59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e
git -C legacy/carddemo rev-parse HEAD
```

Inventory the programs and their entry points at this revision. Bring the existing local Docker runner into `oracle/` and version its patches, compiler flags, Docker image digest, file conversions and clock settings. Apply compatibility changes to a build copy. The runner is a prerequisite for the examples below.

Start with [INTCALC](https://github.com/aws-samples/aws-mainframe-modernization-carddemo/blob/59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e/app/jcl/INTCALC.jcl), which invokes CBACT04C. Run one public fixture twice with a fresh copy of the same starting state, business date and system clock. Compare the return code, account file, generated transactions and relevant diagnostics. Vary one input and check that the corresponding observation changes.

For each [batch candidate](research-design.md#reference-execution-and-sample), record its entry point, required files, input layout, initial state, outputs, error behavior and patches. Mark it eligible when it runs reproducibly and the required observations are available. Record exclusions before migration. An absent or broken target implementation later stays in the denominator.

## 2. Prepare independent checks before migration

Define a scenario by its ID, program or job chain, initial records, parameters, fixed clock, generator version and seed. Keep public samples separate from two private sets.

| Set | Purpose | When the agent sees it |
| --- | --- | --- |
| Audit | Measure the first migration and each repair | Only selected counterexamples after the first verdict is recorded |
| Final holdout | Check whether repairs generalize | Keep private through the last repair |

Generate expected results from the pinned COBOL runtime. Archive raw files, normalized records, exit status and checksums. Preserve the starting state so that reruns cannot inherit a previous case’s writes.

- **Amounts and formats.** Include zero, negative and maximum values, fractional interest, overflow, sign encodings, packed decimals, variable lengths and key ordering.
- **Dates and references.** Cover expiration boundaries, leap days, missing references, duplicate keys and distinct account and customer IDs.
- **State.** Exercise empty files, repeated transactions for one account, rejected records and mixtures of valid and invalid transactions.
- **Chains.** Run [POSTTRAN](https://github.com/aws-samples/aws-mainframe-modernization-carddemo/blob/59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e/app/jcl/POSTTRAN.jcl) before INTCALC. Carry the changed account and category balances forward. Compare after each step as well as at the end. Count this as an integration check, without adding a program to the cohort.

For metamorphic testing, transform one input and predict how the result should change. For example, add an unrelated account and compare the original accounts by key. First exercise the pair on COBOL. Specify when the relation holds, including any ordering or shared-state constraints. Reject invalid assumptions before scoring the target. Other candidates include permuting independent postings and an export/import round trip for fields both layouts preserve.

Agree on the comparison rules now. Use exact decimal values for money, compare business records by field and key, and check contractual fixed-width files byte for byte. For reports, specify required values, order and formatting. For errors, compare categories, exit status and partial updates. Record every allowed normalization in advance.

Freeze the eligible programs, required cases and properties per program, comparison rules, budgets, and fault categories. Save a private manifest with dataset hashes and a revision of this protocol. Store private data under `datasets/held-out/` and raw evidence under `runs/`, or use separate private storage. Both local paths are ignored by Git. Keep a durable private copy.

## 3. Run the migration and capture the first claim

1. Start a clean workspace with the pinned source, public examples, documented public runtime and a copy of the [brief](../prompts/migration-brief.md). Exclude hidden inputs, expected outputs, independent tests, earlier runs and other implementations. Limit the agent’s access to the intended workspace and approved resources.
2. Select [E1, E2 or E3](research-design.md#experiments). For E1, archive the Playbook edition and the exact stage instructions. Ask Claude to map dependencies, rank risk, plan and migrate incrementally with its own tests. Use the same brief and acceptance criteria across runs.
3. Start logging **before discovery**. Check on a short dry run that the logs capture the agent's response and usage. Capture the run ID, source revision, model, effort, CLI version, enabled tools, prompt history, stage timings, tokens including cache usage, costs and human interventions. Record missing telemetry as unknown.
4. Stop at completion or the preset limit. Freeze the target commit, generated tests, build instructions, logs and original verification reports. Save a per-program claim with the exact supporting statement. Use `PASS`, `PARTIAL`, `FAIL` or `NO_CLAIM`. A green test run alone does not establish an explicit equivalence claim.
5. Assign this snapshot the revision label `initial`. Keep all later fixes on separate commits. Preserve the initial evidence even if the build fails.

## 4. Audit the frozen version

Build the target adapter after inspecting the generated .NET entry points and PostgreSQL schema. Keep it in the evaluator. Load the same logical starting data on both sides, run each operation and convert observations to the agreed representation. Test the comparator on a known match and a deliberately changed amount before using it for scoring.

| Check | Procedure |
| --- | --- |
| Differential | Compare the target to stored reference results. Reproduce mismatches from clean state and retain the smallest useful example. |
| Metamorphic | Run each original and transformed input pair. Check the predeclared relation and compare both runs with the reference. |
| Automated mutations | Establish a passing baseline for the agent’s tests, then run Stryker.NET against the migrated code with only those tests. Save configuration, operator set and raw results. |
| Domain mutations | Introduce one fault per clean copy. Examples include changing truncation to rounding, a boundary operator, sign handling, key selection, field offset, date logic, state reset or job order. Run the unchanged agent suite. |
| Remaining components | Record build and agent tests, independent source-derived acceptance checks, integration checks and browser smoke tests where available. |

The independent verdict is `PASS` only when all required comparisons and properties pass. Use `FAIL` for a confirmed behavioral mismatch or a missing required implementation. Use `INCONCLUSIVE` when reference or evaluator limitations prevent a decision. Keep the reason. If the agent test baseline fails, mark mutation scoring unavailable and explain why.

## 5. Give feedback and check recovery

After recording the first verdict, send the agent the affected operation, minimal input, expected observation and actual observation. Leave the evaluation code private. Keep a record of exactly what was disclosed.

Allow up to two rounds, labeled `repair-1` and `repair-2`. Save a new commit, agent tests, claims, costs and audit results after each. Rerun the full audit set to find regressions. Evaluate the final holdout on the frozen initial and last versions after feedback ends. Report those results separately from the original audit.

## 6. Score and report

Use one row per program, run and revision. Keep the agent statement and the auditor's verdict separately traceable.

| Program | Implementation | Agent claim | Differential | Metamorphic | Verdict | Evidence level | Mutation score | Evidence link |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| CBACT04C | Pending | — | — | — | — | — | — | — |

Use the frozen cohort for H1 and H5. Report raw counts, including partial claims, missing claims and inconclusive verdicts. For every ratio with a zero denominator, report `N/A`.

| Measure | Calculation |
| --- | --- |
| H1 · Reported and verified rates | Explicit agent passes / eligible programs, and independent passes / eligible programs. Subtract verified from reported in percentage points. |
| H1 · Claim survival | Programs passing both checks / explicit agent passes. Show failed and inconclusive claims separately. |
| H2 · Mutation score | Killed mutants / valid non-equivalent mutants. Count uncovered valid mutants as undetected. Report invalid, unresolved, equivalent and timed-out cases separately. Keep automated and domain scores separate. |
| H3 · Cross-file share | Unique confirmed cross-file causes / all unique confirmed migration causes. Deduplicate repeat failures and exclude evaluator defects. |
| H4 · Recovery | Initial confirmed defects resolved / initial confirmed defects. Count new regressions separately. Compare extra repair and recheck cost with the original migration cost. |
| H5 · Cost ratio | Divide initial cohort migration cost by initial claimed passes. Divide cohort migration, independent audit and remediation cost by verified passes at the selected revision. Report the second unit cost divided by the first, with the revision labeled. |

Report total application costs separately. Record the rule used to allocate shared discovery and planning costs to the cohort before the run. Separate API estimates from invoiced amounts, infrastructure spend and human hours. Break out one-time framework development so another team can estimate its repeat cost.

Publish the inventory, module matrix, unique failure causes, repair history, cost breakdown and scope limitations. Include a short assessment of the Playbook and a proposed acceptance checklist with reproducible evidence. Label unrun baselines and unverified components explicitly.

If time allows, run the synthetic benchmark separately. Its ten topics are decimal truncation, ROUNDED, COMP-3, sign overpunch, REDEFINES, OCCURS DEPENDING ON, PIC overflow, date arithmetic, EBCDIC collation and persistent WORKING-STORAGE. Keep its counts separate from CardDemo.
