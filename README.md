# COBOL Student Fee Payment Update and Report

A GnuCOBOL program that applies a sequential file of student payments to an indexed Student Master File, then prints an Outstanding Fees Report sorted by student name.

## What it does

1. **Update** - reads each payment from `StudPay.dat`, finds the student in the indexed master by Student-Number, adds the payment to Amount-Paid and rewrites the record. Payments for unknown students are rejected and shown on the console.
2. **Report** - uses the alternate key (Student-Name, duplicates allowed) with `START` and `READ ... NEXT RECORD` to list students in ascending name order. Only students whose Amount-Paid is less than Fees-Owed are shown, followed by the total outstanding.

Report layout follows the print layout chart (Student Name, Student No., Fees, Amt Paid, Amt Outstnd, then the total). Fees has a floating dollar sign and commas with no decimals. Amount Paid, Outstanding and Total have a floating dollar sign, commas and two decimals.

COBOL features used: indexed files with an alternate key, print file, `START`, `READ ... NEXT RECORD`, `WRITE`, `REWRITE`, `IF`, `PERFORM`, `ADD`, `SUBTRACT`.

## Project layout

```
src/MKMASTER.cbl        builds data/StudMast.dat from data/StudIn.dat
src/STUDFEES.cbl        applies payments and prints Fees.rpt
data/StudIn.dat         sample student records
data/StudPay.dat        sample payments
docs/sample-output.txt  example report
```

## Record layouts

Numeric fields are stored as digits with an implied decimal point (for example, `000250` in a 6-digit amount field is 2.50).

| File | Fields (width) |
|------|----------------|
| Student master | Student-Number (7, primary key), Student-Name (30, alternate key with duplicates), Gender (1), Course-Code (4), Fees-Owed (4), Amount-Paid (6, 2 decimals) |
| Payments | Student-Number (7), Payment (6, 2 decimals) |

## Build and run

Requires [GnuCOBOL](https://gnucobol.sourceforge.io/) (`cobc`).

```bash
mkdir -p bin
cobc -x -free -o bin/mkmaster src/MKMASTER.cbl
cobc -x -free -o bin/studfees src/STUDFEES.cbl

./bin/mkmaster     # creates data/StudMast.dat (re-run to reset the master)
./bin/studfees     # applies payments, writes Fees.rpt
cat Fees.rpt
```

## Sample output

```
                       OUTSTANDING FEES REPORT
                       -----------------------

STUDENT NAME                   STUDENT NO.  FEES     AMT PAID     AMT OUTSTND

Kelly, Niamh                    1000003     $7,200       $0.00    $7,200.00
O Brien, Ciaran                 1000002     $8,500   $6,000.00    $2,500.00
Ryan, Siobhan                   1000005     $7,200   $4,000.00    $3,200.00
Ryan, Siobhan                   1000009     $6,800   $2,500.50    $4,299.50
Walsh, Conor                    1000006     $8,500   $2,500.00    $6,000.00

                                         TOTAL OUTSTANDING =      $23,199.50
```
