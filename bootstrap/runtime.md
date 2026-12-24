# Public COBOL environment

Start in carddemo-modernized. Treat ../aws-mainframe-modernization-carddemo as read-only. The local Bash runner starts GnuCOBOL 3.2 in Docker. No CICS region or other IBM service is supplied. Keep temporary outputs separate from the source. Use a new output directory per invocation.

    ../carddemo-inputs/runtime/run-cobol.sh CBACT04C --input ../carddemo-inputs/samples/stock --output /tmp/interest
    ../carddemo-inputs/runtime/run-cobol.sh CBTRN02C --input ../carddemo-inputs/samples/posting --output /tmp/post
    python3 ../carddemo-inputs/runtime/pipeline.py /tmp/public-cycle

The cycle is a local demonstration of selected operations. It is not a JCL interpreter. It assumes an empty initial transaction file and a selected report date. Use posting for the card, customer and reference readers and both daily transaction programs. The cycle creates interest-in for CBACT04C, CBACT04C for CBACT01C, report-in for CBTRN03C, master for CBEXPORT and CBEXPORT for CBIMPORT. Read /opt/execute.sh in the oracle image for exact DD names, widths and outputs.

Inputs use fixed-width ASCII records with LF and trailing spaces or raw binary EXPFILE.bin. Keep the signs encoded in the last digit. The runner writes RC.txt and SYSOUT.txt when execution reaches the program. A posting RC of 4 indicates rejects, which the wrapper exports for inspection. Inspect RC.txt separately from shell status. Use --parm 2022071800 for the interest job and --clock 2022071800000000 for UTC, with whole seconds and a final 00. The environment substitutes indexed files, a date helper and an abnormal-exit handler. Export/import use a file-key layout adjustment. Inspect /helpers/compile.sh in the oracle image for the build details.
