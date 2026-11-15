---
name: issue-branches
description: Fetches the open issues of the current git repo (GitHub or GitLab) and, for each one, creates a local branch `issue/N-slug` containing an `ISSUE-N.md` file with the issue's full content (description, comments, metadata), ready to be planned with the planning-tasks skill. Does not analyze the code, plan, or fix anything. Use when the user asks to turn issues into branches, prepare issue branches, pull issues locally, or invokes /issue-branches.
---

# Issue branches

Turn every (filtered) open issue of the current repository into a dedicated local branch holding a single `ISSUE-<n>.md` file with the issue's content, so work can start later by checking out the branch and running the `planning-tasks` skill on that file.

**Hard rules:**
- The only file you create on each branch is `ISSUE-<n>.md`. Never modify code.
- Do not analyze the code, propose fixes, or plan: that is the job of `planning-tasks`. Report the issue content faithfully.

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

## 4. Confirm

For each issue compute:
- **slug**: title lowercased, transliterated to ASCII, non-alphanumerics → `-`, collapsed/trimmed dashes, max 40 chars (cut at a dash boundary). Empty → `issue`.
- **branch**: `issue/<n>-<slug>`.
- **skip** if a branch `issue/<n>-*` already exists locally (`git branch --list "issue/<n>-*"`) or on the remote (`git branch -r --list "*/issue/<n>-*"`). Match on the number, not the full name, because titles may have changed.

Show the user a compact table (number, title, branch, new/skip) and the total, then ask for confirmation before creating anything.

## 5. Create the branches (without touching the user's checkout)

Use a single temporary worktree so the user's working tree, current branch and uncommitted changes are never touched:

```bash
WT="$(mktemp -d)/issue-wt"
git worktree add --detach "$WT" <base>
```

For each non-skipped issue, in order:
1. `git -C "$WT" checkout -q --detach <base>` then `git -C "$WT" checkout -q -b issue/<n>-<slug>`.
2. Write `$WT/ISSUE-<n>.md` (section 6).
3. `git -C "$WT" add ISSUE-<n>.md && git -C "$WT" commit -q -m "docs: add issue #<n> description"`.
4. Verify the commit touched only that file: `git -C "$WT" show --stat --format= HEAD`.

If an issue fails (API error, etc.), report it, delete the half-made branch if it has no commit, and continue with the next one.

At the end, always clean up: `git worktree remove --force "$WT"` (and `git worktree prune`).

## 6. `ISSUE-<n>.md` template

Keep the issue's original language and wording: this file is the requirement, not an interpretation. Do not add analysis, causes, or proposed fixes. Keep images and attachments as links; do not download them.

```markdown
# Issue #<n>: <title>

- **Link:** <url>
- **Platform:** GitHub | GitLab
- **Author:** <author> · **Opened:** <YYYY-MM-DD>
- **Labels:** <labels or "none"> · **Assignees:** <or "none"> · **Milestone:** <or "none">
- **Base branch:** <base> @ <short sha>
- **Fetched:** <YYYY-MM-DD>

## Description
<issue body, verbatim>

## Comments
### <author> — <YYYY-MM-DD>
<comment body, verbatim>

(or "No comments.")
```

## 7. Wrap-up

1. Print a summary: branches created, skipped (with reason), failed.
2. Ask the user (AskUserQuestion) whether to push the new branches to the remote: "Don't push" (default) / "Push all new branches". If yes: `git push -u origin <branch>` for each created branch (only those created in this run). Never force-push.
3. Remind them: to work on an issue, `git checkout issue/<n>-<slug>` and ask to plan it (the `planning-tasks` skill reads `ISSUE-<n>.md` and writes `ROADMAP-<n>.md`).
