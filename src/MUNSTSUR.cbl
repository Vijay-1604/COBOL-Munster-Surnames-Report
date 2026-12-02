>>SOURCE FORMAT IS FREE
*> ---------------------------------------------------------------
*> MUNSTSUR - Munster Surnames Frequency Report
*>
*> Reads the Census Population File (comma separated: census
*> number, surname, county), keeps only the Munster counties and
*> reports the ten most frequent surnames in each county.
*>
*> 1. SORT ... INPUT PROCEDURE unpacks each CSV record with UNSTRING
*>    and RELEASEs only Munster records to the sort.
*> 2. The sort orders them on ascending County within which
*>    ascending Surname.
*> 3. SORT ... OUTPUT PROCEDURE RETURNs the sorted records, counts
*>    the households for each surname (control breaks on surname
*>    and county) and keeps the top ten in a table.
*> 4. The report is printed with 3 counties per page (print chart:
*>    heading lines 2-5, surname lines 6-15, 18-27 and 30-39,
*>    end of report line 44, programmer lines 46-47).
*> ---------------------------------------------------------------
IDENTIFICATION DIVISION.
PROGRAM-ID. MUNSTSUR.

ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT CENSUS-FILE ASSIGN TO "data/Census.dat"
        ORGANIZATION IS LINE SEQUENTIAL.
    SELECT SORT-FILE ASSIGN TO "SORTWORK".
    SELECT REPORT-FILE ASSIGN TO "Surnames.rpt"
        ORGANIZATION IS LINE SEQUENTIAL.

DATA DIVISION.
FILE SECTION.
FD CENSUS-FILE.
01 CENSUS-REC           PIC X(80).

SD SORT-FILE.
01 SORT-REC.
   05 SORT-COUNTY       PIC X(9).
   05 SORT-SURNAME      PIC X(20).

FD REPORT-FILE.
01 PRINT-LINE           PIC X(80).

WORKING-STORAGE SECTION.
*> ---- programmer details printed at the end of the report ----
01 WS-PROGRAMMER-NAME   PIC X(20) VALUE "VIJAY L".
01 WS-PROGRAMMER-ID     PIC X(7)  VALUE "0000000".

*> ---- unpacked census record ----
01 WS-UNPACKED.
   05 WS-CENSUS-NO      PIC X(10).
   05 WS-SURNAME        PIC X(20).
   05 WS-COUNTY         PIC X(9).
      88 MUNSTER-COUNTY VALUE "CLARE" "CORK" "KERRY"
                              "LIMERICK" "TIPPERARY" "WATERFORD".

01 WS-FLAGS.
   05 WS-CENSUS-EOF     PIC X VALUE "N".
      88 END-OF-CENSUS  VALUE "Y".
   05 WS-SORT-EOF       PIC X VALUE "N".
      88 NO-MORE-SORTED VALUE "Y".

01 WS-COUNTS.
   05 WS-RECORDS-READ   PIC 9(7) VALUE ZERO.
   05 WS-RECORDS-KEPT   PIC 9(7) VALUE ZERO.

*> ---- control break fields ----
01 WS-CURRENT-COUNTY    PIC X(9).
01 WS-CURRENT-SURNAME   PIC X(20).
01 WS-SURNAME-COUNT     PIC 9(5).

*> ---- top ten table for the current county ----
01 WS-TOP-TABLE.
   05 TOP-ENTRY OCCURS 10 TIMES.
      10 TOP-SURNAME    PIC X(20).
      10 TOP-COUNT      PIC 9(5).

01 WS-I                 PIC 99.
01 WS-J                 PIC 99.

*> ---- page / line control ----
01 WS-PAGE-NO           PIC 99 VALUE ZERO.
01 WS-ACTUAL-LINE       PIC 99.
01 WS-BLOCK-END         PIC 99.
01 WS-NEXT-START        PIC 99.
01 WS-ADVANCE           PIC 99.

*> ---- report layouts (columns follow the print chart) ----
01 TITLE-LINE.
   05 FILLER            PIC X(5)  VALUE SPACES.
   05 FILLER            PIC X(35) VALUE
      "MUNSTER SURNAMES - FREQUENCY REPORT".

01 HEADING-LINE.
   05 FILLER            PIC X(10) VALUE "  COUNTY".
   05 FILLER            PIC X(9)  VALUE "POSITION".
   05 FILLER            PIC X(22) VALUE "SURNAME".
   05 FILLER            PIC X(5)  VALUE "COUNT".

01 DETAIL-LINE.
   05 DL-COUNTY         PIC X(9).
   05 FILLER            PIC X(5)  VALUE SPACES.
   05 DL-POSITION       PIC Z9.
   05 FILLER            PIC X(3)  VALUE SPACES.
   05 DL-SURNAME        PIC X(20).
   05 FILLER            PIC X(2)  VALUE SPACES.
   05 DL-COUNT          PIC ZZ,ZZ9.

01 END-LINE.
   05 FILLER            PIC X(6)  VALUE SPACES.
   05 FILLER            PIC X(23) VALUE "**** END OF REPORT ****".

01 PROGRAMMER-NAME-LINE.
   05 FILLER            PIC X(1)  VALUE SPACES.
   05 FILLER            PIC X(17) VALUE "PROGRAMMER NAME :".
   05 FILLER            PIC X(1)  VALUE SPACES.
   05 PN-NAME           PIC X(20).

01 PROGRAMMER-ID-LINE.
   05 FILLER            PIC X(1)  VALUE SPACES.
   05 FILLER            PIC X(17) VALUE "PROGRAMMER ID   :".
   05 FILLER            PIC X(1)  VALUE SPACES.
   05 PI-ID             PIC X(7).

PROCEDURE DIVISION.
MAIN-PARA.
    SORT SORT-FILE
        ON ASCENDING KEY SORT-COUNTY SORT-SURNAME
        INPUT PROCEDURE IS INPUT-PROC THRU INPUT-EXIT
        OUTPUT PROCEDURE IS OUTPUT-PROC THRU OUTPUT-EXIT

    DISPLAY "MUNSTSUR complete."
    DISPLAY "  Census records read    : " WS-RECORDS-READ
    DISPLAY "  Munster records sorted : " WS-RECORDS-KEPT
    DISPLAY "  Pages printed          : " WS-PAGE-NO
    DISPLAY "  Report written to Surnames.rpt"
    STOP RUN.

*> ---------------------------------------------------------------
*> INPUT PROCEDURE - unpack the CSV records, keep Munster only
*> ---------------------------------------------------------------
INPUT-PROC.
    OPEN INPUT CENSUS-FILE
    PERFORM UNTIL END-OF-CENSUS
        READ CENSUS-FILE
            AT END SET END-OF-CENSUS TO TRUE
            NOT AT END PERFORM UNPACK-AND-RELEASE
        END-READ
    END-PERFORM
    CLOSE CENSUS-FILE.
INPUT-EXIT.
    EXIT.

UNPACK-AND-RELEASE.
    ADD 1 TO WS-RECORDS-READ
    INSPECT CENSUS-REC REPLACING ALL X"0D" BY SPACE
    MOVE SPACES TO WS-UNPACKED
    UNSTRING CENSUS-REC DELIMITED BY ","
        INTO WS-CENSUS-NO WS-SURNAME WS-COUNTY
    END-UNSTRING

    MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-COUNTY)) TO WS-COUNTY
    MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-SURNAME)) TO WS-SURNAME

    IF MUNSTER-COUNTY AND WS-SURNAME NOT = SPACES
        MOVE WS-COUNTY  TO SORT-COUNTY
        MOVE WS-SURNAME TO SORT-SURNAME
        RELEASE SORT-REC
        ADD 1 TO WS-RECORDS-KEPT
    END-IF.

*> ---------------------------------------------------------------
*> OUTPUT PROCEDURE - count surnames, keep top ten, print report
*> ---------------------------------------------------------------
OUTPUT-PROC.
    OPEN OUTPUT REPORT-FILE
    PERFORM RETURN-NEXT
    PERFORM PROCESS-COUNTY UNTIL NO-MORE-SORTED
    PERFORM WRITE-END-OF-REPORT
    CLOSE REPORT-FILE.
OUTPUT-EXIT.
    EXIT.

RETURN-NEXT.
    RETURN SORT-FILE
        AT END SET NO-MORE-SORTED TO TRUE
    END-RETURN.

PROCESS-COUNTY.
    MOVE SORT-COUNTY TO WS-CURRENT-COUNTY
    PERFORM CLEAR-TABLE
    PERFORM PROCESS-SURNAME
        UNTIL NO-MORE-SORTED
           OR SORT-COUNTY NOT = WS-CURRENT-COUNTY
    PERFORM PRINT-COUNTY.

CLEAR-TABLE.
    PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 10
        MOVE SPACES TO TOP-SURNAME(WS-I)
        MOVE ZERO   TO TOP-COUNT(WS-I)
    END-PERFORM.

PROCESS-SURNAME.
    MOVE SORT-SURNAME TO WS-CURRENT-SURNAME
    MOVE ZERO TO WS-SURNAME-COUNT
    PERFORM UNTIL NO-MORE-SORTED
               OR SORT-COUNTY NOT = WS-CURRENT-COUNTY
               OR SORT-SURNAME NOT = WS-CURRENT-SURNAME
        ADD 1 TO WS-SURNAME-COUNT
        PERFORM RETURN-NEXT
    END-PERFORM
    PERFORM INSERT-IN-TABLE.

*> The table is kept in descending count order. A new surname goes
*> in front of the first entry with a smaller count, so surnames
*> with equal counts stay in alphabetical order.
INSERT-IN-TABLE.
    MOVE 1 TO WS-I
    PERFORM UNTIL WS-I > 10
               OR WS-SURNAME-COUNT > TOP-COUNT(WS-I)
        ADD 1 TO WS-I
    END-PERFORM

    IF WS-I <= 10
        PERFORM VARYING WS-J FROM 10 BY -1 UNTIL WS-J <= WS-I
            MOVE TOP-ENTRY(WS-J - 1) TO TOP-ENTRY(WS-J)
        END-PERFORM
        MOVE WS-CURRENT-SURNAME TO TOP-SURNAME(WS-I)
        MOVE WS-SURNAME-COUNT   TO TOP-COUNT(WS-I)
    END-IF.

*> ---------------------------------------------------------------
*> Printing
*> ---------------------------------------------------------------
PRINT-COUNTY.
    IF WS-PAGE-NO = ZERO
        PERFORM NEW-PAGE
    ELSE
        COMPUTE WS-NEXT-START = WS-BLOCK-END + 3
        IF WS-NEXT-START + 9 > 39
            PERFORM NEW-PAGE
        END-IF
    END-IF

    COMPUTE WS-NEXT-START = WS-BLOCK-END + 3
    COMPUTE WS-ADVANCE = WS-NEXT-START - WS-ACTUAL-LINE

    PERFORM VARYING WS-I FROM 1 BY 1
            UNTIL WS-I > 10 OR TOP-COUNT(WS-I) = ZERO
        MOVE SPACES TO DL-COUNTY
        IF WS-I = 1
            MOVE WS-CURRENT-COUNTY TO DL-COUNTY
        END-IF
        MOVE WS-I             TO DL-POSITION
        MOVE TOP-SURNAME(WS-I) TO DL-SURNAME
        MOVE TOP-COUNT(WS-I)   TO DL-COUNT
        IF WS-I = 1
            WRITE PRINT-LINE FROM DETAIL-LINE
                AFTER ADVANCING WS-ADVANCE LINES
            MOVE WS-NEXT-START TO WS-ACTUAL-LINE
        ELSE
            WRITE PRINT-LINE FROM DETAIL-LINE
                AFTER ADVANCING 1 LINE
            ADD 1 TO WS-ACTUAL-LINE
        END-IF
    END-PERFORM

    COMPUTE WS-BLOCK-END = WS-NEXT-START + 9.

NEW-PAGE.
    ADD 1 TO WS-PAGE-NO
    *> The first record in the file is already printed on line 2
    *> (the file starts one line down); later pages start with an
    *> empty line 1 after the page eject.
    IF WS-PAGE-NO > 1
        MOVE SPACES TO PRINT-LINE
        WRITE PRINT-LINE AFTER ADVANCING PAGE
    END-IF
    WRITE PRINT-LINE FROM TITLE-LINE   AFTER ADVANCING 1 LINE
    WRITE PRINT-LINE FROM HEADING-LINE AFTER ADVANCING 3 LINES
    MOVE 5 TO WS-ACTUAL-LINE
    MOVE 3 TO WS-BLOCK-END.

WRITE-END-OF-REPORT.
    IF WS-PAGE-NO = ZERO
        PERFORM NEW-PAGE
    END-IF
    COMPUTE WS-ADVANCE = 44 - WS-ACTUAL-LINE
    WRITE PRINT-LINE FROM END-LINE AFTER ADVANCING WS-ADVANCE LINES
    MOVE WS-PROGRAMMER-NAME TO PN-NAME
    WRITE PRINT-LINE FROM PROGRAMMER-NAME-LINE AFTER ADVANCING 2 LINES
    MOVE WS-PROGRAMMER-ID TO PI-ID
    WRITE PRINT-LINE FROM PROGRAMMER-ID-LINE AFTER ADVANCING 1 LINE.
