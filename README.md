# Punchcard

**[cobolverse.github.io/punchcard](https://cobolverse.github.io/punchcard/)**: punch a card, then submit a job.

**Run COBOL as GitHub Actions steps. Your CI is now a mainframe.**

GitHub Actions workflows are job control language with better marketing. Punchcard closes the loop: the steps themselves are COBOL. Inputs come in through the environment, outputs go out through `GITHUB_OUTPUT`, the job summary is written with `WRITE`, annotations are `DISPLAY`ed, and a nonzero `RETURN-CODE` fails the step. It compiles with GnuCOBOL on the runner, so nothing is mocked. It is a joke, and it works.

## Two ways to submit your deck

### 1. A program file

```yaml
- uses: actions/checkout@v4
- id: payroll
  uses: cobolverse/punchcard@main
  with:
    program: examples/payroll.cbl
    inputs: |
      raise-pct=4.25
      fiscal-year=2026
- run: echo "Total ${{ fromJSON(steps.payroll.outputs.outputs)['total-payroll'] }}"
```

### 2. COBOL as a shell

Run the action once with no `program`, and every later step can be COBOL, inline:

```yaml
- uses: cobolverse/punchcard@main          # mounts GnuCOBOL and the `cobol` shell
- id: audit
  shell: cobol {0}
  run: |
    IDENTIFICATION DIVISION.
    PROGRAM-ID. AUDIT.
    DATA DIVISION.
    WORKING-STORAGE SECTION.
    COPY ACTIONS.
    PROCEDURE DIVISION.
        MOVE "verdict" TO GH-NAME
        MOVE "APPROVED BY THE MAINFRAME" TO GH-VALUE
        CALL "GH-SET-OUTPUT" USING GH-ARGS
        GOBACK.
- run: echo "${{ steps.audit.outputs.verdict }}"
```

Inline steps are free format, because YAML has no respect for column 8. Files with a sequence area are compiled fixed format. Set `format:` if the guess is wrong.

## The toolkit: `@actions/core`, but 1959

`COPY ACTIONS.` gives you `GH-ARGS` (`GH-NAME PIC X(128)`, `GH-VALUE PIC X(4096)`). Fill it, then `CALL "<entry>" USING GH-ARGS`.

| Entry | Does | JavaScript equivalent |
|---|---|---|
| `GH-GET-INPUT` | `GH-NAME` in, `GH-VALUE` out, from `INPUT_<NAME>` | `core.getInput` |
| `GH-SET-OUTPUT` | `GH-NAME=GH-VALUE` to `$GITHUB_OUTPUT` | `core.setOutput` |
| `GH-EXPORT-VAR` | sets an env var for later steps | `core.exportVariable` |
| `GH-ADD-PATH` | prepends `GH-VALUE` to `PATH` | `core.addPath` |
| `GH-SUMMARY` | one Markdown line to the job summary | `core.summary` |
| `GH-NOTICE` / `GH-WARNING` / `GH-ERROR` | annotation, `GH-NAME` is the title | `core.notice` etc. |
| `GH-DEBUG` | `::debug::` | `core.debug` |
| `GH-MASK` | hides `GH-VALUE` in logs | `core.setSecret` |
| `GH-GROUP` / `GH-ENDGROUP` | collapsible log group | `core.startGroup` |
| `GH-SET-FAILED` | error annotation, then `STOP RUN RETURNING 1` | `core.setFailed`, but final |

Off GitHub, the file-writing entries print what they would have written, so the same program runs on your laptop, or your mainframe.

You can also skip the toolkit: `DISPLAY "::warning::TPS report missing cover sheet"` works, and so does `MOVE 8 TO RETURN-CODE`.

## Action reference

| Input | Default | Meaning |
|---|---|---|
| `program` | | `.cbl` file to compile and run. Empty means install only. |
| `inputs` | | `name=value` per line, exported as `INPUT_<NAME>` (dashes become underscores). |
| `args` | | Command-line arguments, for `ACCEPT ... FROM ARGUMENT-VALUE`. |
| `format` | `auto` | `fixed`, `free` or `auto`. |
| `cobc-flags` | | Extra `cobc` flags, such as `-std=ibm`. |

| Output | Meaning |
|---|---|
| `outputs` | JSON object of every `GH-SET-OUTPUT`. Read with `fromJSON(...)`. |
| `return-code` | The program's `RETURN-CODE`. |

Composite actions must declare their outputs up front, and COBOL programs decide theirs at run time, so `program:` mode hands them back as one JSON object. In `shell: cobol {0}` steps there is no wrapper, so `steps.<id>.outputs.<name>` works directly.

Compile errors become annotations on the right file and line, followed by "Please resubmit your deck."

## What's in the box

- `action.yml`: the composite action.
- `bin/cobol`: compile-and-go, also the custom shell.
- `bin/install-cobol`: installs GnuCOBOL (apt, dnf, apk or Homebrew) and puts `cobol` on `PATH`.
- `lib/ACTIONS-CORE.cbl`, `copy/ACTIONS.cpy`: the toolkit.
- `examples/payroll.cbl`: a payroll run in packed decimal with `ROUNDED`, a Markdown summary table, outputs, an exported env var, a Y2K warning and a notice.
- `.github/workflows/demo.yml`: the demo. Check its run's Summary tab.
- `.github/workflows/test.yml`: self-tests on Ubuntu 22.04, 24.04 and a Debian container.

## Limits

- Linux runners are tested. macOS should work through Homebrew and is not tested. Windows gets an error suggesting a mainframe.
- GnuCOBOL 3.x from the distribution. No gcobol yet.
- Output values are single lines, up to 4096 bytes. No EBCDIC.
- `inputs` names are uppercased with dashes turned into underscores, so `fiscal-year` is `INPUT_FISCAL_YEAR`.
