This is an automated step. Nobody can answer, so ask no questions. Write a plan for the task below. Change no file.

1. Read `OPERATIONS.md`. Read `STYLE.md` too when the task changes how a page looks.
2. If the task is a bug, find the cause first. Name the file and the line that make it happen. Do not plan a change that only hides it.
3. Search the repository for code that already does what you need. Plan to use it, not to write a second one.
4. Find every page and every caller that uses what you will change.

Answer with this plan, in plain text and under 40 lines:

- Cause (for a bug) or goal (for anything else): one or two sentences.
- Files to change. Pages are written in `data/pages/`, and the look is in `scripts/build.py`. `site/` is built output, so never plan an edit by hand there.
- Other pages that the change touches.
- The check that proves it: for a bug or new behavior in a script, a test in `tests/` that fails before the change. For a change of text, the words that must appear on the page.

Plan only what the task asks for. Read only files in this folder.

## The task

{{ .item.id }}: {{ .item.title }}

{{ .item.body }}
