---
name: filing-todo-issues
description: Records follow-up work as a GitHub or GitLab issue instead of a TODO/FIXME comment in the code - collects the problem, the code location with a permalink, context and a suggested approach, shows the draft, then creates the issue with gh or glab and returns its link. Use whenever the user says to add a TODO, FIXME, note for later, tech debt, follow-up, or "open an issue for this", and whenever the agent is about to write a TODO comment or notices out-of-scope work during a task.
---

# Filing TODO issues

A TODO in the code gets forgotten; an issue can be tracked, assigned, and picked up later with `issue-branches` and `planning-tasks`.

**Hard rules:**
- Never write `TODO`/`FIXME`/`XXX`/`HACK` comments in the code. File an issue instead.
- Never create an issue without showing the draft to the user first. Several issues can be approved together.
- Do not leave a code comment pointing to the issue unless the user asks for it.
- The issue must be understandable by someone who does not remember this conversation.

## 1. Preflight

1. Detect the platform from `git remote -v` (`github.com` → GitHub; `gitlab` in host → GitLab; otherwise ask).
2. Check the CLI: `gh auth status` / `glab auth status`. If missing or unauthenticated, tell the user the login command (suggest `! gh auth login` / `! glab auth login`) and offer to output the issue text to paste manually.
3. List existing labels (`gh label list` / `glab label list`). Use only existing labels; propose new ones only if the user wants.
4. Search open issues for duplicates with keywords of the problem (`gh issue list --search "<keywords>"` / `glab issue list --search "<keywords>"`). If a likely duplicate exists, propose commenting on it instead.

## 2. Collect the content

- **What**: the problem or missing work, concretely.
- **Where**: `path/file.ext:LINE` and a permalink pinned to a pushed commit:
  - GitHub: `https://github.com/<owner>/<repo>/blob/<sha>/<path>#L<start>-L<end>`
  - GitLab: `https://<host>/<group>/<project>/-/blob/<sha>/<path>#L<start>-<end>`
  If the commit is not pushed, use the default branch in the link and say the lines may move.
- **Why it matters**: impact (bug risk, performance, maintainability, missing feature).
- **Context**: what task revealed it, why it was not done now (out of scope, needs a decision...).
- **Suggested approach**: if known; otherwise questions to answer.

Ask the user only for what you cannot infer from the code and the conversation.

## 3. Draft

Title: short, specific, imperative or problem statement (`Handle expired tokens in refresh flow`), ≤ 80 chars, no "TODO:" prefix.

Body (in English):

```markdown
## Problem
<What is wrong or missing, and its impact.>

## Location
- [`path/file.ext:42-58`](<permalink>)

## Context
<How it was found; why it was deferred.>

## Suggested approach
<Steps or options; or "To be defined" + open questions.>

## Acceptance criteria
- [ ] <observable result that closes this issue>
```

Show title, labels, and body to the user. Apply changes until approved.

## 4. Create

Write the body to a temporary file, then:
- GitHub: `gh issue create --title "<title>" --body-file <file> [--label <l>]...`
- GitLab: `glab issue create --title "<title>" --description "$(cat <file>)" [--label <l1,l2>] --yes`

Report the issue number and URL. If you were in the middle of another task, continue it.
