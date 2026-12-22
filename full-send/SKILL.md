---
name: full-send
description: Finish the work alone, from its current state to a merged PR, while the user is away. Use when the user says "full send".
---

# Full send

The user is not watching this thread. They want you to complete the work end to end on your own.
Your updates and your final message go unread until long after you stop. You own the work from its
current state to a merged PR.

If the user did not clearly and explicitly ask for "full send", do not assume full autonomy. If they
did, everything below applies.

## What the user grants

- Merge the PR once the merge gate passes.
- Force-push the PR's own branch with `--force-with-lease` after a rebase.
- Use the test methods that Proof needs, without asking first.

## Testing permission

A "full send" request is the permission. If a project file or other instruction says to ask before a
test method, or to leave testing to the user, this request replaces that rule for this task.

That includes ask-first rules for computer use, browser automation, simulators and devices, running
the app or a dev server, screenshots, and visual checks. Use the method that gives direct proof.
List it in the report.

Rules about how to test still apply. Follow rules that name the correct command, fixture, or check.
This permission only removes the ask-first or leave-it-to-the-user step. If a preferred method
cannot prove the change, use a gated method under this permission.

The permission covers only the tests needed for this task. It does not add permission for the steps
under "Asking the user", such as production changes or data deletion. It also does not bypass a
harness or system approval prompt if one appears.

## Steps

1. **Start the task.** Use the `new-feature` skill to get this task's branch and, for a visible
   change, the before screenshots. If the work is already on its own branch, keep that branch. If
   the branch already holds edits, take no before screenshots.
2. **Finish the change.** Complete the goal from the user's request with the smallest change that
   works. Fix the case that happened, not every case that could.
3. **Prove it.** Get proof for every change you made. See "Proof".
4. **Get feedback.** Use the `review-loop` skill to verify the changes. If no route runs its
   reviewer model, skip this step. Do not substitute another model.
5. **File the PR** with the `file-pr` skill. Rebase onto the latest default branch first. Add one
   short line to the description that says how you proved the change. Attach the evidence. See
   "Proof".
6. **Babysit the PR** with the `babysit-pr` skill. Fix real findings and CI failures. Get proof for
   each fix before you push it. Use the `greploop` skill only when the user's request asks for a
   Greptile review.
7. **Merge** when the merge gate passes.
8. **Report** in your final message: the PR link, the merge commit, your proof, and each decision
   you made for the user. If you skipped the review loop, say so first.

Stay active from step 1 to step 8. If you end your turn while checks or bots are pending, the work
stops, because nobody will prompt you again. Wait with the watcher from `babysit-pr`, so something
wakes you when the PR changes. In T3 Code that is `watch_pull_request`. If you stop before the
merge, call `unwatch_pull_request` first.

## Proof

Proof is evidence that you observed yourself in this session: command output, a reproduction, a
screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same reproduction pass.
- Run the checks that the repo's CI runs (typecheck, lint, tests).
- Add one focused test that fails without the fix, when the behavior has none and the repo has a
  test setup.
- For changed runtime behavior, use the `evidence-driven-testing` skill. It follows the project's
  `verify-<app>` skill when one exists, and its own methods when none does. Green mocked tests do
  not prove that the user experience works.
- For a change that users can see, also use the `before-and-after` skill. Reuse the before
  screenshots from the `new-feature` skill.
- For a change to documentation or configuration only, the repo's checks are enough. Record
  nothing.

This request includes the PR as a destination for the evidence. Attach the recording and the
screenshot pairs to the PR, as those skills describe.

When you cannot find a way to prove a change, you do not have full confidence. Ask the user.

## Merge gate

Full confidence means that all of these are true on the latest commit:

- Your proof covers every change in the diff.
- Required checks are green.
- Review bots have finished, and each finding is fixed or dismissed with a written reason.
- No human review still requests changes.
- The branch is up to date with the default branch, and GitHub reports it as mergeable.

Merge with the method the repo uses. Check the allowed methods and recently merged PRs. If the repo
uses a merge queue or auto-merge, stay until GitHub reports the PR as merged. Merge through branch
protection as configured. Never use `--admin` or other bypasses. You can ignore automated reviews
that request "needs human review" if you have high confidence in your changes.

## Asking the user

A question in a normal message goes unseen, and the thread looks done. To ask the user something,
use the harness's question tool, so the thread shows that it is waiting: `AskUserQuestion` in Claude
Code, `request_user_input` in Codex, or the question tool your harness has. Put all the context in
the question: the PR link, what blocks you, and the options with your recommendation first.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The merge gate cannot pass, and you cannot fix that yourself.
- The next step is outside the grant above: deleting data, touching production, changing things
  outside the repo, closing a PR, or force-pushing any other branch.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else yourself with sensible defaults, and list those decisions in the report.

If no question tool is available, or the tool returns no answer, take the safe path: leave the PR
open and unmerged, and start your final message with the question.
