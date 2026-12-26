---
name: security
description: >-
  Use when the user wants to check a whole project's security: whether vulnerability checks and tests run both in CI and locally, adding Trivy and OSV-Scanner where they are missing, and whether the code has bugs or security problems (e.g. "controlla la sicurezza del progetto", "security check", "ci sono controlli di sicurezza?", "cerca bug nel progetto"). For a report on vulnerable dependencies only, use audit.
---

# security

Check that the project is protected by automatic checks, and look for bugs in its
code. Change nothing before the user approves.

## 1. Checks in place

Read the CI configuration and what runs locally (build files, scripts, git hooks,
Makefile, docs). For both CI and local, find out whether these exist and really run:

- **vulnerability checks**: dependencies, and also secrets, container images and
  infrastructure files if the project has them;
- **tests**.

A check that is disabled, never triggered, or whose failure is ignored counts as
missing: say why. Run the tests and the vulnerability checks that are already
available locally, and report the result.

If vulnerability checks are missing, propose both of these, in CI and with one
command to run locally, unless the project already has an equivalent:

- **Trivy**: dependencies, secrets, container images, infrastructure files;
- **OSV-Scanner** (Google): dependencies, on OSV data.

If tests are missing, propose them with the project's usual framework, starting from
the riskiest code.

Take versions and options from the official docs, never from memory. In CI pin
actions to a commit SHA and images to a digest, and make the job fail on the
severities agreed with the user.

## 2. Code

Read the project's code, starting from what handles external input, authentication,
data, money and files. Look for bugs (wrong logic, unhandled errors and edge cases,
race conditions, resource leaks) and security problems (injection, missing
permission checks, secrets in the code, unsafe use of cryptography or files).

Check each finding by following the code, and drop those you can't explain with a
concrete case where it goes wrong. Leave out style. If the project is too big to read
whole, say which parts you didn't read.

## 3. Report

Write it in chat, in the user's language. Don't save it in the repository, where
attackers could read which problems are still open. Never print a secret you found:
give only its place, and say to change it.

1. **Checks**: a table with vulnerability checks and tests as rows, CI and local as
   columns: present, missing or not working, and where.
2. **Problems in the code**, most serious first: file and line, when it goes wrong,
   the fix.
3. **Proposals**: the checks to add, with the files that change and what gets
   installed.
4. **Not checked**: what you couldn't run or didn't read.

Then ask which proposals and fixes to apply, and apply only those: for a bug, first a
test that fails because of it. Run the added checks locally and report what they
find. Commit nothing: the user commits.
