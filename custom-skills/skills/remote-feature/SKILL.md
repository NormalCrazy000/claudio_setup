---
name: remote-feature
description: Use when the user wants the open GitHub or GitLab issues, feature requests or bug reports of the current project saved locally, one file per issue, in a remote-feature folder (e.g. "scarica le issue", "export the issues", "sync feature requests from GitLab", "aggiorna remote-feature").
---

# remote-feature

Goal: a folder `remote-feature/` at the git root with **one Markdown file per open
issue** of the project's GitHub or GitLab repo. Closed issues are never exported. Each file holds the title and the description
copied exactly as written, the linked merge/pull requests, and every other detail the
API returns.

The title, description and comments are copied byte for byte: never summarise,
translate, reformat or fix them.

Fetch the data with CLI calls one by one. If a script would help (e.g. many issues),
first ask the user: say that you want to write a script, what it will do and where it
will live, and write it only after they agree. If they say no, go on with CLI calls.
Put an agreed script in a temporary folder, not in the project.

## 1. Find the provider and the repo

Read the remote: `git remote get-url origin` (or the remote/URL the user names).
`git@host:group/repo.git` and `https://host/group/repo.git` both give `host` and
`group/repo` (GitLab paths can have subgroups: keep the whole path).

- Host contains `github` → GitHub. Use `gh` (logged in; `--hostname <host>` for Enterprise).
- Anything else → GitLab. Use `glab api` if `glab` is installed and logged in, otherwise
  `curl` on `https://<host>/api/v4/` with header `PRIVATE-TOKEN: $GITLAB_TOKEN`.
  The project id in URLs is the path URL-encoded (`group%2Frepo`).

If the user is not authenticated, stop and tell them the command to run
(`! gh auth login`, `! glab auth login`, or set `GITLAB_TOKEN` with `read_api`).

## 2. Fetch

Fetch only open issues. Apply a further filter only if the user asks one (e.g. only
the `feature` label). Page through everything: `per_page=100` and
`page=1,2,…` until a page is shorter than 100.

| Data | GitHub (`gh api …`) | GitLab (`/api/v4/…`) |
|---|---|---|
| Issues | `repos/{o}/{r}/issues?state=open&direction=asc`: **skip items with a `pull_request` field** (they are PRs) | `projects/{id}/issues?scope=all&state=opened&sort=asc` |
| Comments | `repos/{o}/{r}/issues/{n}/comments` | `projects/{id}/issues/{iid}/notes?sort=asc`: `system: false` notes are comments |
| Linked MR/PR | `repos/{o}/{r}/issues/{n}/timeline`: `cross-referenced` events whose `source.issue.pull_request` is set (merged if `pull_request.merged_at`) | `projects/{id}/issues/{iid}/closed_by` and `…/related_merge_requests` |
| Commits | timeline events `referenced` / `closed` with `commit_id` | — |
| History | timeline events: closed, reopened, labeled, unlabeled, assigned, milestoned, renamed, locked, transferred, marked_as_duplicate | notes with `system: true` |

GitLab.com hides notes and MR links from anonymous calls even on public projects: if
those calls return 401/403, write the files anyway and tell the user what is missing.

## 3. Write one file per issue

Path: `remote-feature/<number padded to 4 digits>-<title slug>.md`, e.g.
`remote-feature/0042-add-dark-mode.md` (slug: lowercase, non-alphanumerics → `-`, max
60 chars). If a file for the same number exists with another slug (title changed),
delete it. Re-running overwrites the files: it is a sync. A file in `remote-feature/`
whose issue is no longer open (closed since the last run) is deleted.

Content, in this order (omit empty fields and empty sections, except Description and
Comments):

````markdown
---
provider: "github"
repo: "owner/repo"
ref: "owner/repo#42"
number: 42
url: "https://github.com/owner/repo/issues/42"
state: "open"
type: "Feature"
author: "alice"
labels: ["enhancement", "ui"]
assignees: ["bob"]
milestone: "v2.0"
created_at: "2026-01-10T09:00:00Z"
updated_at: "2026-02-01T12:00:00Z"
comments_count: 3
reactions: {"+1": 5}
merge_requests: ["owner/repo#57"]
---

# owner/repo#42 Add dark mode

## Description

<body, verbatim; "_(no description)_" if empty>

## Linked merge requests

- [owner/repo#57](https://github.com/owner/repo/pull/57) Dark theme (merged)

## Referenced commits

- [1a2b3c4d5e6f](<commit url>)

## Comments (3)

### @bob on 2026-01-11T10:00:00Z

<comment body, verbatim>

## History

- 2026-01-12T08:00:00Z @bob assigned: bob
- 2026-01-10T09:05:00Z @alice labeled: ui
````

Front matter values are written as JSON (valid YAML, safe with `:` and `#` in titles).
For GitLab use `iid` as the number, `description` as the body, `web_url`, and add any
of `weight`, `epic`, `severity`, `due_date`, `confidential`, `time_estimate`,
`time_spent` that is set.

## 4. Report

Say how many files were written and where, how many were deleted because their issue
was closed, which filter was used, and anything that
could not be fetched (e.g. GitLab comments without a token).
