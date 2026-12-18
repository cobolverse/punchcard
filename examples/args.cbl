       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY ACTIONS.
       01  WS-ARG                     PIC X(64).
       01  WS-COUNT                   PIC 9(2) VALUE 0.
       01  WS-JOINED                  PIC X(256) VALUE SPACES.
       01  WS-PTR                     PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
           ACCEPT WS-COUNT FROM ARGUMENT-NUMBER
           PERFORM WS-COUNT TIMES
               ACCEPT WS-ARG FROM ARGUMENT-VALUE
               STRING FUNCTION TRIM(WS-ARG) "," DELIMITED BY SIZE
                   INTO WS-JOINED WITH POINTER WS-PTR
           END-PERFORM
           MOVE "args" TO GH-NAME
           MOVE WS-JOINED TO GH-VALUE
           CALL "GH-SET-OUTPUT" USING GH-ARGS
           GOBACK.
