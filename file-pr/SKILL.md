---
name: file-pr
description: File a concise pull request. Use when the user asks to file, open, or create a PR.
---

# File PR

File a pull request whose title and description tell a reader why the change matters.

## Before you file

Check whether a PR for this branch already exists. Review the diff locally against the base branch
(usually `origin/main`) and make sure its contents match the goal.

## Title

PR titles usually become commit messages, so follow the repository's title conventions. Look at
recently merged PRs and the Git history for examples. Prefer a short, human-readable title that says
why the change matters.

Bad:

> perf(server): negotiate permessage-deflate on the websocket

Good:

> perf(server): cut websocket frame size by 70%+ with gzipping

## Description

Write for a reader who has not seen the task. Say what people can do now, not which files changed.
Use the sections below in this order. Leave out a section that has nothing to say. If the repository
has a pull request template, keep its headings and fit this content into it.

```markdown
## Summary

<The problem, in one or two sentences. Then what changes for the person who uses it.>

- **<Key point>.** <A decision, limit, or effect that the reader needs.>

| Before | After |
| --- | --- |
| ![<what it shows>](<path>) | ![<what it shows>](<path>) |

### How it works

<The behavior and its rules.>

<details>
<summary>The API</summary>

<Endpoints, schemas, or other reference detail.>

</details>

### Does this break anything?

<What stays the same. Then each risk, known bug, or migration.>

### Testing

<What the tests cover, which checks pass, and what you tried by hand.>

<details>
<summary>Recording</summary>

<What the video shows.>

<uploaded video URL, alone on its line>

</details>

### Issues

- Closes #<number>

Reviewed with <model>: <N> rounds, approved.

Created with <model> in <harness>.
```

**Scale it to the change.** A small fix needs only a short summary, one or two sentences of testing,
and the closing lines. Drop the headings when the whole description fits in a few short paragraphs.

### Summary

Open with a simple explanation of the problem, based on the user's original prompt. Then explain the
solution briefly. Do not lead with an inventory of the implementation.

Bad:

> Removed implicit workspace carry-over from every "new thread" entry point (cmd+n / cmd+shift+o, sidebar v1/v2 buttons, command palette). New threads inherit only the project from context; branch, worktree, and env mode always come from the configured defaults. Deleted buildContextualThreadOptions, startNewThreadInProjectFromContext, and the v1 sidebar's seed-context machinery.

Good:

> My "new worktree" default was ignored when starting new threads on existing worktrees. Super unintuitive. Now your preferences always apply.

Use bullets only for points that the opening does not cover. Add the screenshots when the change is
visible and the task asks for them. If they no longer match the final code, say what differs.

### How it works

Explain behavior that the reader cannot guess from the summary. Use a table when several cases
follow the same pattern. Put endpoint lists and other reference detail in a `<details>` block. Leave
a blank line after `<summary>` and before `</details>`, so that GitHub renders the Markdown.

### Does this break anything?

Answer the question directly. Include this section when the change touches existing behavior, data,
an API, or permissions. Name each known bug that the PR leaves in place, and say whether it existed
before.

### Testing

State only what you ran or saw. Separate automated checks from what you tried by hand. Say what you
did not test, and which results are from before a later change or merge. Put a recording in a
`<details>` block, with one or two sentences on what it shows.

### Issues

List each issue on its own line. Use `Closes #<number>` only when the PR completes the issue. Use
`Part of #<number>` when it does not.

### Closing lines

- **Review:** add this line only when another model reviewed the change. Give the real verdict. If
  behavior changed after the last review, say which change the reviewer did not see.
- **Model and harness:** always end with this line. Include subagent models that wrote part of the
  change. If different models wrote different parts, say which. Use the model name that the harness
  reports. If the model identity is not available, name the harness and do not guess a model.

## Submit

1. Check the title, description, quotes, and attachments for secrets and private details.
2. Open a real PR, not a draft, so review bots run.
3. If `gh pr create` fails because the GraphQL rate limit is used up, open the PR through REST: `gh
   api repos/<owner>/<repo>/pulls -f title=... -f head=... -f base=... -F body=@<file>`.
4. If the user also asked you to babysit the PR, continue with the `babysit-pr` skill.

Do not post a follow-up PR comment unless it serves the user's request. When a comment is needed,
use the `leaving-pr-comments` skill.
