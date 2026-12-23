---
description: "See how a change to the website goes, look at the result, and merge it when you say so. Arguments: [issue number]"
---

Show the user how a change of the website goes. The issue number or the id: $ARGUMENTS

The id of a change is `issue-<number>`. If none is given, take the newest item of `beehest status`. Its lines start with the run, such as `item-issue-12-r1`: the id in it is `issue-12`. Edit no file of the website yourself.

Run `beehest status` and `tail -n 20 reports/<id>.log`. Then do the one part that fits.

**It still runs.** Say in one sentence which step runs now: plan, write (`implement`), checks (`gate`), review or fix. Then stop.

**It finished.** The approved change is a draft pull request from the branch `<id>`.

1. Read it: `gh pr view <id> --json number,url,isDraft,state`, `git fetch origin main <id>`, and `git diff origin/main...origin/<id> -- . ':(exclude)site'`. Say in two or three plain sentences what changed and in which files. Say so if it differs from what the issue asks. Give the address of the pull request.
2. Make a preview. It does not touch the files of the user:

   ```sh
   mkdir -p reports/preview-<id>
   git archive origin/<id> site | tar -x -C reports/preview-<id>
   nohup python3 -m http.server 8768 --bind 127.0.0.1 -d reports > reports/preview.log 2>&1 < /dev/null &
   ```

   If the port is in use, a preview server already runs, and that is fine.
3. Give the address of each changed page, such as `http://127.0.0.1:8768/preview-<id>/site/events.html`. Ask the user to look at it, also in a narrow window.
4. Run `gh pr checks <pull request>`. If a check still runs or failed, say so. Do not merge before all of them pass.
5. Ask: "Merge it? This publishes the website." Merge only after a clear yes to this question:

   ```sh
   gh pr ready <pull request>
   gh pr merge <pull request> --merge --delete-branch
   git pull --ff-only
   ```

   If GitHub reports a conflict, say so. Propose to close the pull request and to run the change again.

**The user wants it different.** Do not edit the branch. Ask what must be different, then close the pull request with `gh pr close <pull request>` after a yes. Then follow `.opencode/commands/site-change.md` for the same issue, with the wish added to the task.

**It failed or stopped.** Say in plain words which step stopped and why, from the log. Then offer what fits, and wait for the answer:

- A limit of the plan or a lost connection: run `beehest resume <id>`, then `nohup beehest run <id> flamingo-site > reports/<id>.log 2>&1 < /dev/null &`.
- Three passes with no approval: show the last findings. Propose a smaller or clearer task.
- The push or the pull request failed: show the error. `gh auth status` and `ssh -T git@github.com` show if the login works. Then resume as above.
- The user wants to start again from zero: run `beehest cancel <id>`, then the same `nohup beehest run` command.
