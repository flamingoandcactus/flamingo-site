This is an automated step. Nobody can answer, so ask no questions. Do the task below now.

Rules:

1. Do what the task asks and nothing else. Do not tidy, rename or reformat other code.
2. Fix the cause, not the symptom. If the plan is wrong, follow the task and the code.
3. For a bug or new behavior in a script, first write a test in `tests/`, run it and see it fail. Then make the change and see it pass. A change of text needs no test.
4. Use what the repository already has before you write new code. The scripts use the Python standard library only.
5. Never remove, skip or weaken a test or a check to make it pass. Do not edit `scripts/ci.sh`, `scripts/beehave_gate.py` or `scripts/check_pages.py`, unless the task names them.
6. Never edit `site/` by hand. Edit `data/` or `scripts/`, then build it with this exact command:

       python3 scripts/build.py --no-write-back --no-auto-translate

7. Leave `data/The Flank.md` and every file that ends in `.fcenc` alone, unless the task names them.
8. For a page: one `h1`, headings in order, an `alt` text on each image, link text that says where it goes, and nothing wider than a phone screen of 360 pixels.
9. Put no password, key or token in a file. Read and write only files in this folder.

When the change is done, build the site with the command of rule 6. Then run the checks and fix every failure:

    {{ .gate }}

Do not run `git add`, `git commit` or `git push`. The engine commits your files.

Last, write the commit message to the output file. The subject is one line that says what changed. The body says why, in one to three plain sentences. Use exactly this form:

    cat > {{ .output_file }} <<'EOF'
    {"commit_subject": "one line", "commit_body": "plain sentences"}
    EOF

The step fails without this file.

## The task

{{ .item.id }}: {{ .item.title }}

{{ .item.body }}

## The plan

{{ .plan }}
