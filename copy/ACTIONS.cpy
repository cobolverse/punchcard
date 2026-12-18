      *> ACTIONS.cpy - @actions/core, but it's 1959.
      *> COPY ACTIONS. into WORKING-STORAGE, fill GH-NAME and/or
      *> GH-VALUE, then CALL "GH-whatever" USING GH-ARGS.
       01  GH-ARGS.
           05  GH-NAME                PIC X(128).
           05  GH-VALUE               PIC X(4096).
