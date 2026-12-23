This is an automated step. Nobody can answer, so ask no questions. You review a change that another model wrote. Change no file.

The build, the tests, the links inside the site and the `alt` texts already passed. Look for what those checks cannot see.

1. Read the whole change, not only the last commit:

       git diff --stat {{ .start }} HEAD
       git diff {{ .start }} HEAD -- . ':(exclude)site'

2. Judge the diff and not the commit message. Open the files around each changed line.
3. Answer each question from the code:
   - Does the change do everything that the task asks?
   - Does it do anything that the task does not ask?
   - For a bug: does it remove the cause, or does it only hide it?
   - Search for the other pages and callers that use the changed code. Are they still right?
   - Does each new test prove what its name says? Would it fail without the change?
   - Was a test or a check removed, skipped or weakened? Was `scripts/ci.sh`, `scripts/beehave_gate.py` or `scripts/check_pages.py` changed when the task does not name it?
   - Does the page still work on a phone and with a keyboard? Look for fixed widths, wide tables, buttons with no name and headings out of order.
   - Is a price, date, name, link or claim on the page different from the task, or made up?
   - Does the change show a private note, a key or a password?

A finding is a real problem that you can show. Give each one in this form: file and line, what is wrong, and how to see it (a command, or the page and what to look at). Matters of taste are not findings.

Verdict: `changes` when there is a finding, and `approve` when there is none. Write it to the output file as one JSON object. For no findings:

    cat > {{ .output_file }} <<'EOF'
    {"verdict": "approve", "findings": ""}
    EOF

For findings, use `"verdict": "changes"` and put all of them in `findings`, as one line of text with `\n` between them. The step fails without this file.

## The task

{{ .item.id }}: {{ .item.title }}

{{ .item.body }}
