# How to work on this website

If your message starts with "This is an automated step", beehest started you. Then ignore this file and do that step.

## Every change goes through beehest

When the user asks for a change to the website in any words ("work on this", "work on issue 12", "fix", "add", "the menu looks wrong"), never edit, commit or push yourself, also when the change is one word. First read `.opencode/commands/site-change.md` and follow it, with the request of the user in place of `$ARGUMENTS`.

When the user asks how it goes, wants to see the result, wants it different or says to merge, read `.opencode/commands/site-check.md` and follow it.

Edit files yourself only when the user says so, such as "do it directly" or "without beehest". For a question, just answer it.

## The project

- The website is a static site made by Python scripts. They use the standard library only: no npm, no framework, no packages.
- Text is in `data/pages/<page>.md`. Settings and the menu are in `data/site.json`. The look (the `CSS` constant) and the layout are in `scripts/build.py`.
- `site/` is made by the build and is committed. Never edit it by hand. Build it with `python3 scripts/build.py --no-write-back --no-auto-translate`.
- `sh scripts/ci.sh` runs all checks. The work is in GitHub issues and pull requests: use `gh`. A merge or a push to `main` publishes the website, so ask before each one.
- `OPERATIONS.md` describes the content and the build. `STYLE.md` describes the look. Read the one that fits before you answer or write a task.
- Leave `data/The Flank.md` and every `.fcenc` file alone, unless the user names them.
