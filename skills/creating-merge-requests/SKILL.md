---
name: creating-merge-requests
description: Creates a GitHub pull request or GitLab merge request for the current branch on request - either directly through gh/glab, or by producing only the title and description text ready to paste. Gathers the diff, commits, linked issue and roadmap, checks the branch is clean and tests pass, and writes a structured description. Use when the user asks to open, create, or prepare a pull request, PR, merge request, or MR, or to write a PR/MR description.
---

# Creating merge requests

**Hard rules:**
- Always ask the mode first (step 1). Never create the PR/MR on the remote unless the user chose "Create directly".
- Never push to or open a PR/MR from the default branch. Never force-push.
- Never invent test results: report only what was actually run.

## 1. Preflight and mode

1. `git rev-parse --show-toplevel`, `git branch --show-current`, `git status --short`, `git remote -v`.
2. Detect the platform from the remote URL (`github.com` → GitHub; `gitlab` in host, or self-hosted → ask). Find the default branch:
   - GitHub: `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`
   - GitLab: `glab repo view --output json | jq -r .default_branch` (fallback `git symbolic-ref refs/remotes/origin/HEAD`)
3. Ask the user, in one question round:
   - **Mode**: "Create directly" (recommended if the CLI is authenticated) / "Text only, I'll paste it".
   - **Target branch**: the default branch (recommended) / other.
   - **Draft**: yes / no (only for "Create directly").
4. For "Create directly": check `gh auth status` or `glab auth status`. If not authenticated, tell the user the login command (suggest `! gh auth login` / `! glab auth login`) or offer text-only mode.

## 2. Check the branch

1. Uncommitted changes → stop and ask whether to commit them first (with Conventional Commits messages) or leave them out.
2. `git fetch origin` and check the branch is not behind the target in a conflicting way (`git merge-tree` or a test merge in a temporary worktree). Report conflicts; do not rebase without asking.
3. Working files `ISSUE-*.md` and `ROADMAP-*.md` in the diff: ask whether to remove them from the branch before the PR/MR (recommended: remove, they are working notes). If removed, read them first: they feed the description.
4. Run the project's tests and checks if they have not been run on the current HEAD in this session. If they fail, report and ask whether to proceed (the description must then state it).

## 3. Gather the content

- `git log --oneline <target>..HEAD` and `git diff --stat <target>...HEAD`; read the full diff.
- Linked issue: from the branch name (`issue/N-...`), `ISSUE-N.md`, commit messages, or ask. Read its title and description.
- Roadmap: `ROADMAP-*.md` if present (goal, decisions, risks).

## 4. Write title and description

**Title**: Conventional Commits style, ≤ 72 chars, imperative, describing the whole change: `feat(auth): add password reset via email`. If the repo uses another convention (check recent merged PRs/MRs), follow it.

**Description** (always in English unless the repo's PRs use another language):

```markdown
## Why
The problem or goal in 1-3 sentences.

## What
- Main changes, as bullets grouped by area.

## How to test
Exact commands or steps a reviewer can run.

## Checks
- Tests: <command> — passed/failed
- Lint / type check / analyzers: <commands> — passed/failed

## Risks / notes
Breaking changes, migrations, config changes, follow-up issues. "None" is fine.

Closes #N
```

Keep it about the change as a whole; the diff shows the details. Omit `Closes #N` if there is no linked issue.

## 5a. Mode "Create directly"

1. Push the branch if it has no upstream or is ahead: `git push -u origin <branch>`.
2. Write the description to a temporary file, then:
   - GitHub: `gh pr create --base <target> --head <branch> --title "<title>" --body-file <file> [--draft]`
   - GitLab: `glab mr create --source-branch <branch> --target-branch <target> --title "<title>" --description "$(cat <file>)" --remove-source-branch --yes [--draft]`
3. Return the PR/MR URL printed by the command.

## 5b. Mode "Text only"

Output exactly two fenced blocks and nothing else to copy: first the title, then the description (as `markdown`). After them, one line with the branch → target and whether the branch is pushed.
