# One change of the website, from a GitHub issue to a reviewed draft pull request: plan, implement, gate, review, fix, pull request.
# OpenCode starts it (see AGENTS.md). By hand: `beehest item add`, then `beehest run issue-<number>` in the repository folder.
# The settings that you can change are the names in capitals below. No line holds a path of your machine.
#
#   * plan reads the code and returns a plan;
#   * implement makes the change and writes the commit message;
#   * the engine commits, then runs the gate itself. No agent says whether the checks passed;
#   * review is another model in a new session. It reads the whole diff of the exact commit that passed the gate;
#   * fix gets the findings, and the gate and the review run again;
#   * the engine pushes an approved commit to GitHub as a branch and opens a draft pull request. Nothing merges.

load("@beehest//review_fix.star", "is_void", "void_names")

# The two models, as opencode-go/<model id>. `opencode models opencode-go` lists the ids of your plan.
# Keep them from two different makers, so that the reviewer does not share the blind spots of the writer.
WRITER = "opencode-go/deepseek-v4.1-flash"
REVIEWER = "opencode-go/glm-5.3"

# The branch that the pull requests go into. Keep it the same as base_branch in the project file.
BASE = "main"

# The runner of runners.star. Beehest never picks OpenCode by itself, so every agent step names it.
RUNNER = "opencode"

# The sandbox of every agent step: it reads and writes the work folder, reaches these two hosts, and cannot open the rest of
# your home folder. To turn it off, set this to None and set sandbox = "off" in the project file.
SANDBOX = sandbox(network = ["opencode.ai", "models.dev"])

# The longest time of one agent step, and the longest time with no output. OpenCode prints nothing while a model thinks
# or while a command runs, and also when your plan is over its limit. So a short IDLE stops good work, and no IDLE waits for an hour.
TIMEOUT = "30m"
IDLE = "8m"

# The gate-and-review passes of one item. The last pass has no fix, because nothing would review that fix.
MAX_PASSES = 3

# The gates in a row that may give no verdict before the item stops.
VOID_LIMIT = 3

MESSAGE = ["commit_subject", "commit_body"]

def step(name, item, model, **more):
    """Runs one agent step with the settings that all steps share, and stops the item when a cap cut the step short."""
    done = agent(name = name, prompt = "prompts/%s.md" % name, model = model, runner = RUNNER, timeout = TIMEOUT, idle_timeout = IDLE, sandbox = SANDBOX, **more)

    if done.stop != "":
        fail("REFUSE: the %s step stopped at the %s cap before it finished. Split the item into smaller ones." % (name, done.stop))
    return done

def judged(item):
    """Runs the gate of the project file until it gives a verdict. A gate that was killed says nothing about the code, so it runs again."""
    for _ in range(VOID_LIMIT):
        check = gate(name = "check")

        if not is_void(check):
            return check

    fail("REFUSE: the gate gave no verdict %d times in a row. The steps with no result: %s. Run the gate command by hand and fix it." % (VOID_LIMIT, void_names(check)))

def closing(item):
    """Returns the line that makes GitHub close the issue when the pull request merges. The id issue-12 or issue-12-2 names issue 12."""
    parts = item.id.split("-")

    if len(parts) > 1 and parts[0] == "issue" and parts[1].isdigit():
        return "\n\nCloses #" + parts[1]
    return ""

def main(item):
    checks = facts().gate

    plan = step("plan", item, WRITER, edits = False, inputs = {"item": item})

    # The commit that the item starts from. The review reads everything after it, also when a fix added more commits.
    start = plan.head_sha

    step("implement", item, WRITER, outputs = MESSAGE, output_tries = 3, inputs = {"item": item, "plan": plan.text, "gate": checks})

    for number in range(MAX_PASSES):
        check = judged(item)

        if check.passed:
            review = step(
                "review",
                item,
                REVIEWER,
                pin = check.head,
                edits = False,
                outputs = {"verdict": {"enum": ["approve", "changes"]}, "findings": {"type": "string"}},
                output_tries = 3,
                inputs = {"item": item, "start": start},
            )

            if review.verdict == "approve":
                push(name = "push", branch = item.id, head = check.head, expect = "")
                note = "\n\nThe checks passed and %s approved commit %s." % (REVIEWER, check.head[:12])
                pr_open(name = "open", title = item.title, body = item.body.strip() + note + closing(item), base = BASE)
                return

            findings = review.findings or "The review asked for changes and named none. Compare the diff with the task and fix what is missing."
        else:
            findings = check.report or "The gate failed and printed nothing. Run `%s` and fix every failure." % checks

        if number < MAX_PASSES - 1:
            step("fix", item, WRITER, outputs = MESSAGE, output_tries = 3, inputs = {"item": item, "plan": plan.text, "findings": findings, "start": start, "gate": checks})

    fail("REFUSE: %d passes ended with no approved commit, so there is no pull request. The last findings:\n%s" % (MAX_PASSES, findings))
