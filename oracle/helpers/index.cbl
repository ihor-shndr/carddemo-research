identification division.
program-id. bridge.
environment division.
input-output section.
file-control.
select flat-file assign to FLATFILE organization sequential.
select ix-file assign to IXFILE organization indexed
access dynamic record key ix-key file status fs.
data division.
file section.
fd flat-file.
01 raw-row pic x(WIDTH).
fd ix-file.
01 ix-row.
PREFIX
  05 ix-key pic x(KEYLEN).
  05 filler pic x(TAIL).
working-storage section.
01 fs pic xx.
01 act pic x(8).
procedure division.
 accept act from argument-value
 if act = 'load'
   open input flat-file output ix-file
   if fs not = '00' perform failed end-if
   perform forever
     read flat-file at end exit perform end-read
     write ix-row from raw-row
     if fs not = '00' perform failed end-if
   end-perform
 else
   open input ix-file output flat-file
   if fs not = '00' perform failed end-if
   perform forever
     read ix-file next record
     if fs = '10' exit perform end-if
     if fs not = '00' perform failed end-if
     write raw-row from ix-row
   end-perform
 end-if
 close flat-file ix-file
 stop run.
failed.
 display 'Index status ' fs upon stderr
 move 17 to return-code stop run.
