      *>================================================================
      *> PAYROLL - the quarterly payroll run, now a CI step.
      *>
      *> Inputs  : raise-pct     percent raise for everyone (9V99)
      *>           fiscal-year   four digits, because we learned
      *> Outputs : total-payroll new monthly payroll, to the penny
      *>           headcount     employees processed
      *> Env     : PAYROLL_STATUS for every later step in the job
      *> Summary : a Markdown table, rendered by GitHub, typed by COBOL
      *>================================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAYROLL.
       AUTHOR. A MAINFRAME, BY WAY OF UBUNTU-LATEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY ACTIONS.
       01  WS-RAISE-TEXT              PIC X(16).
       01  WS-RAISE-PCT               PIC 9(3)V99 VALUE 3.50.
       01  WS-YEAR-TEXT               PIC X(16).
       01  WS-FISCAL-YEAR             PIC 9(4)    VALUE 2026.
       01  WS-STAFF-TABLE.
           05  FILLER  PIC X(30) VALUE "GRACE HOPPER        0007500000".
           05  FILLER  PIC X(30) VALUE "JEAN SAMMET         0006900000".
           05  FILLER  PIC X(30) VALUE "BOB BEMER           0006250050".
           05  FILLER  PIC X(30) VALUE "MARY HAWES          0006100025".
           05  FILLER  PIC X(30) VALUE "HOWARD BROMBERG     0005800099".
       01  WS-STAFF REDEFINES WS-STAFF-TABLE.
           05  WS-EMP OCCURS 5 TIMES INDEXED BY EMP-IX.
               10  WS-EMP-NAME        PIC X(20).
               10  WS-EMP-SALARY      PIC 9(8)V99.
       01  WS-NEW-SALARY              PIC 9(8)V99    COMP-3.
       01  WS-OLD-TOTAL               PIC 9(10)V99   COMP-3 VALUE 0.
       01  WS-NEW-TOTAL               PIC 9(10)V99   COMP-3 VALUE 0.
       01  WS-HEADCOUNT               PIC 9(4)       VALUE 0.
       01  WS-SHOW-OLD                PIC $$$,$$$,$$9.99.
       01  WS-SHOW-NEW                PIC $$$,$$$,$$9.99.
       01  WS-SHOW-TOTAL              PIC $$$,$$$,$$9.99.
       01  WS-SHOW-PCT                PIC ZZ9.99.
       01  WS-PLAIN-TOTAL             PIC 9(10).99.
       01  WS-SHOW-COUNT              PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM READ-INPUTS
           PERFORM CHECK-FOR-Y2K
           MOVE "Payroll run" TO GH-VALUE
           CALL "GH-GROUP" USING GH-ARGS
           PERFORM WRITE-SUMMARY-HEADER
           PERFORM PROCESS-EMPLOYEE
               VARYING EMP-IX FROM 1 BY 1 UNTIL EMP-IX > 5
           CALL "GH-ENDGROUP" USING GH-ARGS
           PERFORM WRITE-SUMMARY-FOOTER
           PERFORM SET-OUTPUTS
           MOVE 0 TO RETURN-CODE
           GOBACK.

       READ-INPUTS.
           MOVE "raise-pct" TO GH-NAME
           CALL "GH-GET-INPUT" USING GH-ARGS
           IF GH-VALUE NOT = SPACES
               MOVE GH-VALUE TO WS-RAISE-TEXT
               COMPUTE WS-RAISE-PCT =
                   FUNCTION NUMVAL(WS-RAISE-TEXT)
           END-IF
           MOVE "fiscal-year" TO GH-NAME
           CALL "GH-GET-INPUT" USING GH-ARGS
           IF GH-VALUE NOT = SPACES
               MOVE GH-VALUE TO WS-YEAR-TEXT
               COMPUTE WS-FISCAL-YEAR =
                   FUNCTION NUMVAL(WS-YEAR-TEXT)
           END-IF
           MOVE WS-RAISE-PCT TO WS-SHOW-PCT
           DISPLAY "PAYROLL: FY " WS-FISCAL-YEAR
               ", RAISE " FUNCTION TRIM(WS-SHOW-PCT) "%".

       CHECK-FOR-Y2K.
           IF WS-FISCAL-YEAR < 2000
               MOVE "Y2K" TO GH-NAME
               MOVE "Fiscal year is before 2000. We fixed this once."
                   TO GH-VALUE
               CALL "GH-WARNING" USING GH-ARGS
           END-IF.

       PROCESS-EMPLOYEE.
           COMPUTE WS-NEW-SALARY ROUNDED =
               WS-EMP-SALARY (EMP-IX) * (1 + WS-RAISE-PCT / 100)
           ADD WS-EMP-SALARY (EMP-IX) TO WS-OLD-TOTAL
           ADD WS-NEW-SALARY TO WS-NEW-TOTAL
           ADD 1 TO WS-HEADCOUNT
           MOVE WS-EMP-SALARY (EMP-IX) TO WS-SHOW-OLD
           MOVE WS-NEW-SALARY TO WS-SHOW-NEW
           DISPLAY "  " WS-EMP-NAME (EMP-IX) WS-SHOW-OLD " -> "
               WS-SHOW-NEW
           MOVE SPACES TO GH-VALUE
           STRING "| " FUNCTION TRIM(WS-EMP-NAME (EMP-IX))
                  " | " FUNCTION TRIM(WS-SHOW-OLD)
                  " | " FUNCTION TRIM(WS-SHOW-NEW) " |"
               DELIMITED BY SIZE INTO GH-VALUE
           CALL "GH-SUMMARY" USING GH-ARGS.

       WRITE-SUMMARY-HEADER.
           MOVE SPACES TO GH-VALUE
           STRING "## Payroll, fiscal year " WS-FISCAL-YEAR
                  " (raise " FUNCTION TRIM(WS-SHOW-PCT) "%)"
               DELIMITED BY SIZE INTO GH-VALUE
           CALL "GH-SUMMARY" USING GH-ARGS
           MOVE "| Employee | Old salary | New salary |"
               TO GH-VALUE
           CALL "GH-SUMMARY" USING GH-ARGS
           MOVE "|---|--:|--:|" TO GH-VALUE
           CALL "GH-SUMMARY" USING GH-ARGS.

       WRITE-SUMMARY-FOOTER.
           MOVE WS-NEW-TOTAL TO WS-SHOW-TOTAL
           MOVE SPACES TO GH-VALUE
           STRING "| **Total** | | **" FUNCTION TRIM(WS-SHOW-TOTAL)
                  "** |"
               DELIMITED BY SIZE INTO GH-VALUE
           CALL "GH-SUMMARY" USING GH-ARGS
           MOVE SPACES TO GH-VALUE
           CALL "GH-SUMMARY" USING GH-ARGS
           MOVE "_Computed in packed decimal (COMP-3) with ROUNDED. "
               TO GH-VALUE
           CALL "GH-SUMMARY" USING GH-ARGS
           MOVE "No floating point was harmed._" TO GH-VALUE
           CALL "GH-SUMMARY" USING GH-ARGS.

       SET-OUTPUTS.
           MOVE WS-NEW-TOTAL TO WS-PLAIN-TOTAL
           MOVE "total-payroll" TO GH-NAME
           MOVE FUNCTION TRIM(WS-PLAIN-TOTAL LEADING) TO GH-VALUE
           INSPECT GH-VALUE REPLACING LEADING "0" BY " "
           MOVE FUNCTION TRIM(GH-VALUE) TO GH-VALUE
           CALL "GH-SET-OUTPUT" USING GH-ARGS
           MOVE "headcount" TO GH-NAME
           MOVE WS-HEADCOUNT TO WS-SHOW-COUNT
           MOVE FUNCTION TRIM(WS-SHOW-COUNT) TO GH-VALUE
           CALL "GH-SET-OUTPUT" USING GH-ARGS
           MOVE "PAYROLL_STATUS" TO GH-NAME
           MOVE "BALANCED" TO GH-VALUE
           CALL "GH-EXPORT-VAR" USING GH-ARGS
           MOVE "Payroll" TO GH-NAME
           MOVE SPACES TO GH-VALUE
           STRING "Balanced to the penny: "
                  FUNCTION TRIM(WS-SHOW-TOTAL) " for "
                  FUNCTION TRIM(WS-SHOW-COUNT) " employees."
               DELIMITED BY SIZE INTO GH-VALUE
           CALL "GH-NOTICE" USING GH-ARGS.
