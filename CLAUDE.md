# CLAUDE.md

This repo is a library of agent skills, not an application. Each skill is `skills/<name>/SKILL.md` (Agent Skills format) with optional `references/` and `assets/`.

- Conventions for writing/editing skills: see "Adding or editing a skill" in `README.md`. Start new skills from `templates/SKILL.template.md`.
- After any change under `skills/`, run `python3 scripts/validate.py` and fix all errors.
- Keep the skill tables in `README.md` in sync with the `skills/` folder.
- Skills are written in English; conversation with the user is in Italian.
- `CLAUDE.template.md` is a template for *other* projects, not instructions for this repo.
