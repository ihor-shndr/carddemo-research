       identification division.
       program-id. COBDATFT.
       data division.
       linkage section.
       copy CODATECN.
       procedure division using CODATECN-REC.
      * Only the type 2 -> type 2 path requested by CBACT01C.
           if CODATECN-TYPE not = '2' or CODATECN-OUTTYPE not = '2'
              display 'Unsupported date conversion' upon stderr
              move 16 to return-code
              stop run
           end-if
           move CODATECN-INP-DATE(1:4) to CODATECN-0UT-DATE(1:4)
           move CODATECN-INP-DATE(6:2) to CODATECN-0UT-DATE(5:2)
           move CODATECN-INP-DATE(9:2) to CODATECN-0UT-DATE(7:2)
           goback.
