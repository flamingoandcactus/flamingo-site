This is an automated step. Nobody can answer, so ask no questions. A check or a reviewer found problems in the change for the task below. Fix them now.

Rules:

1. Read the change so far: `git diff {{ .start }} HEAD -- . ':(exclude)site'`
2. Fix every finding. Find the cause of each one first, then fix the cause.
3. If a finding is wrong, do not change the code for it. Say why in `commit_body`.
4. Change nothing that the task and the findings do not need.
5. Never remove, skip or weaken a test or a check to make it pass. Do not edit `scripts/ci.sh`, `scripts/beehave_gate.py` or `scripts/check_pages.py`, unless the task names them.
6. Never edit `site/` by hand. Edit `data/` or `scripts/`, then build it with this exact command:

       python3 scripts/build.py --no-write-back --no-auto-translate

7. Leave `data/The Flank.md` and every file that ends in `.fcenc` alone, unless the task names them.
8. Put no password, key or token in a file. Read and write only files in this folder.

When the fix is done, build the site with the command of rule 6. Then run the checks and fix every failure:

    {{ .gate }}

Do not run `git add`, `git commit` or `git push`. The engine commits your files.

Last, write the commit message to the output file, in exactly this form:

    cat > {{ .output_file }} <<'EOF'
    {"commit_subject": "one line", "commit_body": "plain sentences"}
    EOF

The step fails without this file.

## The findings

{{ .findings }}

## The task

{{ .item.id }}: {{ .item.title }}

{{ .item.body }}

## The plan

{{ .plan }}
