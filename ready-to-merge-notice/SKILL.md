---
name: ready-to-merge-notice
description: Write a plain-text notice that lists the user's PRs that are ready to merge, grouped by feature, with stacked PRs in merge order. Use when the user asks for a "PRs ready to merge" message, a merge notice, or a list of ready PRs to paste into a chat that has no Markdown or rich-text support.
---

# Write a plain-text "PRs ready to merge" notice

Write a short notice that the user pastes into a team chat. That chat shows raw text only, so the
notice has no Markdown and no rich text.

## 1. Collect the PRs

List the user's open PRs. Use the time window the user gives. The default is the last 2 weeks.

```bash
gh pr list --author @me --state open --search "created:>=<YYYY-MM-DD>" --limit 100 \
  --json number,title,url,isDraft,baseRefName,headRefName,mergeStateStatus,mergeable,reviewDecision,statusCheckRollup
```

For each candidate PR, count its unresolved review threads:

```bash
gh api graphql -f query='{repository(owner:"<owner>",name:"<repo>"){pullRequest(number:<n>){reviewThreads(first:100){nodes{isResolved}}}}}' \
  --jq '[.data.repository.pullRequest.reviewThreads.nodes[]|select(.isResolved==false)]|length'
```

## 2. Decide which PRs are ready

A PR is ready when all of these are true:

- It is open and not a draft.
- `mergeStateStatus` is `CLEAN`. That means no conflicts and no failing required checks.
- No check failed. A PR with no checks at all is not ready, and you say so to the user.
- It has no unresolved review threads.
- Its base is the default branch, or another PR in the same stack that is also ready.

If a check failed, read its log before you exclude the PR. A runner that lost its connection is not
a code failure. Tell the user, and offer to re-run the job.

## 3. Group the PRs into features

- A stack is one feature. You find a stack by following `baseRefName` to another PR's `headRefName`.
  List its PRs from the bottom of the stack to the top. That is the merge order.
- A single PR is one feature.
- When two PRs fix the same thing, ask the user which one to list. List only that one.
- Leave out any PR or feature the user excludes. Remember the exclusions for the rest of the
  conversation.
- PRs whose base is neither the default branch nor another ready PR in the same stack, such as a
  long-lived feature branch, count only when the user wants them.

## 4. Write the notice

Format rules:

- Use plain text only. Do not use `#` headings, `**bold**`, `*italics*`, backticks, tables or
  `[text](url)` links.
- The first line is: PRs ready to merge
- Number the features, not the PRs: 1., 2., 3.
- Under each feature, write one short sentence that says what changes for the user. Use simple
  words. Do not describe the code.
- List each PR on its own line, starting with "- ".
- Write each PR line as: #<number> <short label> - <full URL>
- Write out the full URL, because the chat will not turn PR numbers into links.
- Leave out the short label when the feature has only one PR.
- For a stack, write "Merge in this order:" before its PR lines.
- Name a PR that only adds or changes database migrations "Database migration".
- Put one blank line between features.
- Do not add a "Before you merge" section, warnings or review status, unless the user asks for them.

Give the notice inside one fenced code block, so the user can copy it as it is. Put any notes for
the user (conflicts, PRs left out and why) outside the code block, after it, in one or two short
sentences.

## Template

```
PRs ready to merge

1. <Feature name>
   <One sentence on what changes.> Merge in this order:
   - #<n> <Label> - <URL>
   - #<n> <Label> - <URL>

2. <Feature name>
   <One sentence on what changes.>
   - #<n> - <URL>
```

## Example

```
PRs ready to merge

1. Inline replies in Team chat
   Reply to one message without starting a thread. Merge in this order:
   - #1579 Database migration - https://github.com/timetablehq/timetable/pull/1579
   - #1580 API and dashboard - https://github.com/timetablehq/timetable/pull/1580
   - #1581 Studio app - https://github.com/timetablehq/timetable/pull/1581

2. Online after a reconnect
   People no longer show as offline after a reconnect.
   - #1516 - https://github.com/timetablehq/timetable/pull/1516

3. Long-press the You tab to switch studios
   - #1503 - https://github.com/timetablehq/timetable/pull/1503
```

## After the notice

If the user asks about merge order, check which ready PRs change the same files, and test real
conflicts with `git merge-tree --write-tree origin/<a> origin/<b>`. Tell the user which merges will
need a rebase. Do not add this to the notice itself.
