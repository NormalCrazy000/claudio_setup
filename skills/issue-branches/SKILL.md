---
name: issue-branches
description: Fetch the open issues of the current git repo (GitHub or GitLab), and for each one create a local branch `issue/<n>-<slug>` containing an `ISSUE-<n>.md` file in the repo root that explains the issue and proposes how to fix it, based on an analysis of the code. Does NOT write the fix itself. Use when the user asks to turn issues into branches, prepare issue branches, triage/plan issues per branch, or invokes /issue-branches.
---

# Issue branches

Turn every (filtered) open issue of the current repository into a dedicated local branch holding a single analysis file, so the fix can be attempted later by checking out the branch and reading the file.

**Hard rule: never write or modify code that fixes the issue.** The only file you create or change on each branch is `ISSUE-<n>.md`. Reading code to analyze it is expected; editing it is not.

## 1. Preflight

1. Confirm you are inside a git repo: `git rev-parse --show-toplevel`. If not, stop and tell the user.
2. Ask the user (AskUserQuestion) **which platform hosts the issues**: GitHub or GitLab. Show the output of `git remote -v` in the question so they can tell (it may be self-hosted GitLab).
3. Check the CLI for that platform:
   - GitHub → `gh` installed and `gh auth status` OK.
   - GitLab → `glab` installed and `glab auth status` OK (for self-hosted, glab picks the host from the remote; if auth fails, suggest `! glab auth login --hostname <host>`).
   - If the CLI is missing or not authenticated, stop and tell the user the exact command to fix it (suggest the `! <command>` prefix for interactive logins).
4. `git fetch --all --prune` so remote branches are known.

## 2. Choose the base branch

Find the remote default branch:
- GitHub: `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`
- GitLab: `glab repo view --output json | jq -r .default_branch` (fallback: `git symbolic-ref refs/remotes/origin/HEAD`)

Always ask the user (AskUserQuestion) which branch to start from, offering: the remote default branch (first, recommended), the current branch (`git branch --show-current`), and "Other". Use `origin/<branch>` if it exists remotely, so local unpushed drift doesn't leak in, unless the user picked a local-only branch.

## 3. Optional filter

Ask the user (AskUserQuestion) whether to filter the open issues: "All open issues" (recommended) or filter by label / assignee / milestone (they can type values via "Other"). Then fetch:

**GitHub**
```bash
gh issue list --state open --limit 1000 \
  --json number,title,body,labels,assignees,milestone,author,createdAt,url \
  [--label L] [--assignee A] [--milestone M]
# comments per issue:
gh issue view <n> --json comments -q '.comments[] | {author: .author.login, body, createdAt}'
```
(`gh issue list` already excludes pull requests.)

**GitLab**
```bash
glab api --paginate "projects/:id/issues?state=opened&per_page=100[&labels=L][&assignee_username=A][&milestone=M]"
# comments per issue (skip system notes):
glab api --paginate "projects/:id/issues/<iid>/notes?per_page=100" | jq '[.[] | select(.system==false)]'
```
Use `iid` (not `id`) as the issue number on GitLab.

## 4. Plan and confirm

For each issue compute:
- **slug**: title lowercased, transliterated to ASCII, non-alphanumerics → `-`, collapsed/trimmed dashes, max 40 chars (cut at a dash boundary). Empty → `issue`.
- **branch**: `issue/<n>-<slug>`.
- **skip** if a branch `issue/<n>-*` already exists locally (`git branch --list "issue/<n>-*"`) or on the remote (`git branch -r --list "*/issue/<n>-*"`). Match on the number, not the full name, because titles may have changed.

Show the user a compact table (number, title, branch, new/skip) and the total, then ask for confirmation before creating anything. If there are many issues (>15), mention that each one requires reading code and offer to process only a subset.

## 5. Create the branches (without touching the user's checkout)

Use a single temporary worktree so the user's working tree, current branch and uncommitted changes are never touched:

```bash
WT="$(mktemp -d)/issue-wt"
git worktree add --detach "$WT" <base>
```

For each non-skipped issue, in order:
1. `git -C "$WT" checkout -q --detach <base>` then `git -C "$WT" checkout -q -b issue/<n>-<slug>`.
2. Analyze (section 6) by reading files **inside `$WT`** (it holds the base-branch code).
3. Write `$WT/ISSUE-<n>.md` (section 7).
4. `git -C "$WT" add ISSUE-<n>.md && git -C "$WT" commit -q -m "docs: analysis and fix proposal for issue #<n>"`.
5. Verify the commit touched only that file: `git -C "$WT" show --stat --format= HEAD`.

If an issue fails (API error, etc.), report it, delete the half-made branch if it has no commit, and continue with the next one.

At the end, always clean up: `git worktree remove --force "$WT"` (and `git worktree prune`).

## 6. Analysis (read-only)

For each issue, use the issue text and comments to locate the relevant code:
- grep for error messages, identifiers, file names, UI strings, and keywords from the issue;
- read the most relevant files/functions; follow calls as far as needed to understand the cause;
- check recent history if useful (`git -C "$WT" log --oneline -n 20 -- <file>`).

Form a hypothesis of the root cause and a concrete plan. Mark clearly what is verified (you read the code) vs. what is a guess. If the issue is unclear, a feature request, or a question, say so and adapt the proposal (e.g. design options, questions for the reporter). Do not run the app, the tests, or any build that modifies files.

For many issues, you may run the analyses of independent issues in parallel with subagents, each given the worktree path, the issue data and the file template, and instructed to only read code and return the file content; you then write and commit the files yourself, one at a time.

## 7. `ISSUE-<n>.md` template

Always write in **English**, regardless of the issue's language (translate quoted content as a summary; keep the original link).

```markdown
# Issue #<n>: <title>

- **Link:** <url>
- **Platform:** GitHub | GitLab
- **Author:** <author> · **Opened:** <YYYY-MM-DD>
- **Labels:** <labels or "none"> · **Assignees:** <or "none"> · **Milestone:** <or "none">
- **Base branch:** <base> @ <short sha>
- **Analysis date:** <YYYY-MM-DD>

## Summary
What the issue is about, in a few sentences, including relevant points from the comments.

## Expected vs actual behavior
(For bugs. For features: the requested behavior and motivation.)

## Steps to reproduce
From the issue, or "Not provided" plus a suggested way to reproduce.

## Relevant code
- `path/to/file.ext:LINE` — why it matters
- ...

## Root cause analysis
What is most likely causing it. Label each claim as **Verified** (seen in the code) or **Hypothesis**.

## Proposed fix
Numbered steps describing what to change and where, in prose. Small illustrative pseudo-snippets are fine only to clarify an idea; do not write the actual implementation.

## Alternatives considered
Other approaches and trade-offs (optional if trivial).

## Testing plan
How to verify the fix: tests to add/update, manual checks, edge cases.

## Risks and open questions
Side effects, unknowns, things to ask the reporter.

## Estimated complexity
Low / Medium / High, with one line of justification.
```

## 8. Wrap-up

1. Print a summary: branches created, skipped (with reason), failed.
2. Ask the user (AskUserQuestion) whether to push the new branches to the remote: "Don't push" (default) / "Push all new branches". If yes: `git push -u origin <branch>` for each created branch (only those created in this run). Never force-push.
3. Remind them: to work on an issue later, `git checkout issue/<n>-<slug>` and read `ISSUE-<n>.md`.
