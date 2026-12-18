      *>================================================================
      *> ACTIONS-CORE - the GitHub Actions toolkit, in COBOL.
      *>
      *> Every entry point takes one parameter laid out like GH-ARGS
      *> (see copy/ACTIONS.cpy): GH-NAME PIC X(128), GH-VALUE X(4096).
      *>
      *>   GH-GET-INPUT     GH-NAME -> GH-VALUE   (env INPUT_<NAME>)
      *>   GH-SET-OUTPUT    GH-NAME=GH-VALUE >> $GITHUB_OUTPUT
      *>   GH-EXPORT-VAR    GH-NAME=GH-VALUE >> $GITHUB_ENV
      *>   GH-ADD-PATH      GH-VALUE         >> $GITHUB_PATH
      *>   GH-SUMMARY       GH-VALUE         >> $GITHUB_STEP_SUMMARY
      *>   GH-NOTICE        ::notice title=GH-NAME::GH-VALUE
      *>   GH-WARNING       ::warning title=GH-NAME::GH-VALUE
      *>   GH-ERROR         ::error title=GH-NAME::GH-VALUE
      *>   GH-DEBUG         ::debug::GH-VALUE
      *>   GH-MASK          ::add-mask::GH-VALUE
      *>   GH-GROUP         ::group::GH-VALUE
      *>   GH-ENDGROUP      ::endgroup::
      *>   GH-SET-FAILED    ::error:: then STOP RUN RETURNING 1
      *>================================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-GET-INPUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ENV-NAME                PIC X(140).
       LINKAGE SECTION.
       01  LK-ARGS.
           05  LK-NAME                PIC X(128).
           05  LK-VALUE               PIC X(4096).
       PROCEDURE DIVISION USING LK-ARGS.
           MOVE SPACES TO WS-ENV-NAME
           STRING "INPUT_" FUNCTION UPPER-CASE(FUNCTION TRIM(LK-NAME))
               DELIMITED BY SIZE INTO WS-ENV-NAME
           INSPECT WS-ENV-NAME REPLACING ALL "-" BY "_"
           MOVE SPACES TO LK-VALUE
           ACCEPT LK-VALUE FROM ENVIRONMENT WS-ENV-NAME
               ON EXCEPTION MOVE SPACES TO LK-VALUE
           END-ACCEPT
           GOBACK.
       END PROGRAM GH-GET-INPUT.

      *>----------------------------------------------------------------
      *> GH-APPEND: shared plumbing. Appends one line to the file whose
      *> path is in environment variable LK-VAR. Off-GitHub (variable
      *> unset) it prints what it would have written, so programs run
      *> fine on your laptop, or your mainframe.
      *>----------------------------------------------------------------
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-APPEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GH-FILE ASSIGN TO WS-PATH
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  GH-FILE.
       01  GH-RECORD                  PIC X(4300).
       WORKING-STORAGE SECTION.
       01  WS-PATH                    PIC X(1024).
       01  WS-STATUS                  PIC XX.
       LINKAGE SECTION.
       01  LK-VAR                     PIC X(32).
       01  LK-LINE                    PIC X(4300).
       PROCEDURE DIVISION USING LK-VAR LK-LINE.
           MOVE SPACES TO WS-PATH
           ACCEPT WS-PATH FROM ENVIRONMENT FUNCTION TRIM(LK-VAR)
               ON EXCEPTION MOVE SPACES TO WS-PATH
           END-ACCEPT
           IF WS-PATH = SPACES
               DISPLAY "[punchcard] " FUNCTION TRIM(LK-VAR) " << "
                   FUNCTION TRIM(LK-LINE TRAILING)
               GOBACK
           END-IF
           OPEN EXTEND GH-FILE
           IF WS-STATUS NOT = "00"
               DISPLAY "::warning title=punchcard::cannot open "
                   FUNCTION TRIM(LK-VAR) " (file status " WS-STATUS ")"
               GOBACK
           END-IF
           MOVE LK-LINE TO GH-RECORD
           WRITE GH-RECORD
           CLOSE GH-FILE
           GOBACK.
       END PROGRAM GH-APPEND.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-SET-OUTPUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-VAR                     PIC X(32) VALUE "GITHUB_OUTPUT".
       01  WS-LINE                    PIC X(4300).
       LINKAGE SECTION.
       01  LK-ARGS.
           05  LK-NAME                PIC X(128).
           05  LK-VALUE               PIC X(4096).
       PROCEDURE DIVISION USING LK-ARGS.
           MOVE SPACES TO WS-LINE
           STRING FUNCTION TRIM(LK-NAME) "="
               FUNCTION TRIM(LK-VALUE TRAILING)
               DELIMITED BY SIZE INTO WS-LINE
           CALL "GH-APPEND" USING WS-VAR WS-LINE
           GOBACK.
       END PROGRAM GH-SET-OUTPUT.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-EXPORT-VAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-VAR                     PIC X(32) VALUE "GITHUB_ENV".
       01  WS-LINE                    PIC X(4300).
       LINKAGE SECTION.
       01  LK-ARGS.
           05  LK-NAME                PIC X(128).
           05  LK-VALUE               PIC X(4096).
       PROCEDURE DIVISION USING LK-ARGS.
           MOVE SPACES TO WS-LINE
           STRING FUNCTION TRIM(LK-NAME) "="
               FUNCTION TRIM(LK-VALUE TRAILING)
               DELIMITED BY SIZE INTO WS-LINE
           CALL "GH-APPEND" USING WS-VAR WS-LINE
           GOBACK.
       END PROGRAM GH-EXPORT-VAR.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-ADD-PATH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-VAR                     PIC X(32) VALUE "GITHUB_PATH".
       01  WS-LINE                    PIC X(4300).
       LINKAGE SECTION.
       01  LK-ARGS.
           05  LK-NAME                PIC X(128).
           05  LK-VALUE               PIC X(4096).
       PROCEDURE DIVISION USING LK-ARGS.
           MOVE LK-VALUE TO WS-LINE
           CALL "GH-APPEND" USING WS-VAR WS-LINE
           GOBACK.
       END PROGRAM GH-ADD-PATH.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-SUMMARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-VAR                     PIC X(32)
                                      VALUE "GITHUB_STEP_SUMMARY".
       01  WS-LINE                    PIC X(4300).
       LINKAGE SECTION.
       01  LK-ARGS.
           05  LK-NAME                PIC X(128).
           05  LK-VALUE               PIC X(4096).
       PROCEDURE DIVISION USING LK-ARGS.
           MOVE LK-VALUE TO WS-LINE
           CALL "GH-APPEND" USING WS-VAR WS-LINE
           GOBACK.
       END PROGRAM GH-SUMMARY.

      *>----------------------------------------------------------------
      *> GH-ANNOTATE: ::<kind> title=<name>::<value>
      *>----------------------------------------------------------------
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-ANNOTATE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-KIND                    PIC X(8).
       01  LK-ARGS.
           05  LK-NAME                PIC X(128).
           05  LK-VALUE               PIC X(4096).
       PROCEDURE DIVISION USING LK-KIND LK-ARGS.
           IF LK-NAME = SPACES
               DISPLAY "::" FUNCTION TRIM(LK-KIND) "::"
                   FUNCTION TRIM(LK-VALUE TRAILING)
           ELSE
               DISPLAY "::" FUNCTION TRIM(LK-KIND) " title="
                   FUNCTION TRIM(LK-NAME) "::"
                   FUNCTION TRIM(LK-VALUE TRAILING)
           END-IF
           GOBACK.
       END PROGRAM GH-ANNOTATE.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-NOTICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-KIND                    PIC X(8) VALUE "notice".
       LINKAGE SECTION.
       01  LK-ARGS                    PIC X(4224).
       PROCEDURE DIVISION USING LK-ARGS.
           CALL "GH-ANNOTATE" USING WS-KIND LK-ARGS
           GOBACK.
       END PROGRAM GH-NOTICE.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-WARNING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-KIND                    PIC X(8) VALUE "warning".
       LINKAGE SECTION.
       01  LK-ARGS                    PIC X(4224).
       PROCEDURE DIVISION USING LK-ARGS.
           CALL "GH-ANNOTATE" USING WS-KIND LK-ARGS
           GOBACK.
       END PROGRAM GH-WARNING.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-ERROR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-KIND                    PIC X(8) VALUE "error".
       LINKAGE SECTION.
       01  LK-ARGS                    PIC X(4224).
       PROCEDURE DIVISION USING LK-ARGS.
           CALL "GH-ANNOTATE" USING WS-KIND LK-ARGS
           GOBACK.
       END PROGRAM GH-ERROR.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-DEBUG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-ARGS.
           05  LK-NAME                PIC X(128).
           05  LK-VALUE               PIC X(4096).
       PROCEDURE DIVISION USING LK-ARGS.
           DISPLAY "::debug::" FUNCTION TRIM(LK-VALUE TRAILING)
           GOBACK.
       END PROGRAM GH-DEBUG.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-MASK.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-ARGS.
           05  LK-NAME                PIC X(128).
           05  LK-VALUE               PIC X(4096).
       PROCEDURE DIVISION USING LK-ARGS.
           DISPLAY "::add-mask::" FUNCTION TRIM(LK-VALUE)
           GOBACK.
       END PROGRAM GH-MASK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-GROUP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-ARGS.
           05  LK-NAME                PIC X(128).
           05  LK-VALUE               PIC X(4096).
       PROCEDURE DIVISION USING LK-ARGS.
           DISPLAY "::group::" FUNCTION TRIM(LK-VALUE TRAILING)
           GOBACK.
       END PROGRAM GH-GROUP.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-ENDGROUP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-ARGS                    PIC X(4224).
       PROCEDURE DIVISION USING LK-ARGS.
           DISPLAY "::endgroup::"
           GOBACK.
       END PROGRAM GH-ENDGROUP.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. GH-SET-FAILED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-KIND                    PIC X(8) VALUE "error".
       LINKAGE SECTION.
       01  LK-ARGS                    PIC X(4224).
       PROCEDURE DIVISION USING LK-ARGS.
           CALL "GH-ANNOTATE" USING WS-KIND LK-ARGS
           STOP RUN RETURNING 1.
       END PROGRAM GH-SET-FAILED.
