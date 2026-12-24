# GnuCOBOL reference

Run from the research root. Build requires a local AWS clone containing commit `59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e`. The optional argument is its path. No checkout changes are necessary.

```sh
./oracle/build.sh ../repos/aws-mainframe-modernization-carddemo
./oracle/verify.sh
./oracle/verify-batch.sh
./oracle/run-cobol.sh CBACT04C --input datasets/public/stock --output runs/example-01
python3 oracle/pipeline.py runs/cycle-01
```

Choose fresh output directories. The public [runtime guide](../bootstrap/runtime.md) gives the stage inputs. The host wrapper starts one networkless container per invocation. Claude Code runs on the host and uses a copy of this wrapper. Pipeline orchestration runs with Python. The 16-digit UTC clock defaults to 2022071800000000 and the interest job parameter to 2022071800. Keep hundredths at 00. A runtime probe showed other hundredths can be lost. The shell accepts a program RC 4 only for CBTRN02C. Read the program's RC.txt separately. Missing inputs or invalid record widths can fail before COBOL runs. Record infrastructure failures separately.

## Provenance and limits

- AWS [CardDemo](https://github.com/aws-samples/aws-mainframe-modernization-carddemo/tree/59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e) supplies ten source programs, thirteen COPY layouts, assembler reference and ASCII data. build.sh exports only selected files via git show to a temporary context and checks source.sha256. Fixed-width text records preserve trailing spaces and zoned signs. The data is named by DD. Pad cardxref from 36 to 50 bytes. DATEPARM is an 80-byte local record for 2022-07-18. TRANFILE starts empty.
- [V2 Digital](https://github.com/V2-Digital/aisdlc-carddemo/tree/0cdf1ab52ab1bfb3a6a270621f913cbb4655fa05/legacy) supplies cdfiles.cbl, pgmdrv.cbl, cee3abd.cbl and golden files under reference. See LICENSE and NOTICE. verify.sh checks 14 files across three scenarios. These controls share GnuCOBOL infrastructure and cannot establish IBM behavior.
- GnuCOBOL 3.2, Debian trixie on ARM64, Berkeley DB indexed files, -fsign=EBCDIC, -fassign-clause=ibm, -ftab-width=1. The Debian base digest is pinned. Package revisions may change on rebuild. Preserve the local image ID and retain the built image for a frozen run.
- helpers/compile.sh adapts only the CBIMPORT and CBEXPORT FD keys in temporary source copies. See patches/ for exact diffs. The four bytes at 28–31 represent the sequence. COBDATFT implements only the requested 2/2 date formatting. CEE3ABD maps abnormal termination to RC 16. Abrupt exits may have no exported partial state. Runtime libxml version warnings on stderr are outside application output.
- The pipeline demonstrates logical job boundaries and a local merge. It does not run CICS, emulate the scheduler, implement both TRANBKP steps or produce PRTCATBL. It uses a local report date and stable card ordering. The three readers and CBTRN01C run independently. No claim of full nightly or mainframe equivalence.
- verify-batch.sh checks repeatability, selected lengths, named fields after export/import and a known single-record report discrepancy. A passing regression preserves observed behavior, including anomalies. Keep these checks and their reports outside the agent workspace.
