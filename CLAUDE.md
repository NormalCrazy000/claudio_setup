# claudio_setup

Plugin `dev-workflow`: the skills live in `skills/`.

## Keeping the feature skills in sync

`feature-workflow` and `feature-lite` share the same core on purpose, duplicated
because `feature-lite` must stay a single self-contained file (it's pasted as-is into
chats with no file access, such as Microsoft Copilot Chat):

- Spec (acceptance criteria, non-goals, design, security impact)
- Plan (task format, ordering, T-final)
- TDD rules (RED/GREEN/REFACTOR, no production code without a failing test, test naming)
- Doc-comment rules
- Review-by-reading checklists (static analysis, security, mental mutation of tests)

When you change one of these in either skill, apply the same change to the other in
the same commit, adapted to its setting (with tools vs. chat-only). `feature-lite` must
never link to other files.
