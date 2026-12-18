       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABEND.
      *> Fails the step on purpose: RETURN-CODE 8, the classic
      *> "something is wrong but we're not sure what" severity.
       PROCEDURE DIVISION.
           DISPLAY "::error title=S0C7::Data exception in PAYROLL-CALC"
           MOVE 8 TO RETURN-CODE
           GOBACK.
