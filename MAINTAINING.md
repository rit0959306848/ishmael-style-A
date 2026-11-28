# Maintaining ishmael-style-A

## One source of truth
Edit the skill in this repository (`skills/ishmael-style-A`), never in `~/.claude/skills`. Then run `bash tools/sync_to_local.sh` to refresh the copy Claude Code uses on your PC (the old copy is moved to `~/.claude/skills-backup/`). Your personal paths live in `~/.ishmael-style-A.env`.

## Release checklist
1. `bash tools/check_links.sh --hash`: every download link answers and the RVM hash still matches.
2. `bash skills/ishmael-style-A/scripts/doctor.sh` and `bash skills/ishmael-style-A/scripts/install_deps.sh --dry-run` on your PC.
3. Make a short test clip with the new version.
4. Raise `version` in `.claude-plugin/plugin.json` (users only receive an update when it changes).
5. Update `THIRD-PARTY-NOTICES.md` if you added or changed any third-party file.
6. Commit, tag, push (ask first; publishing is outward-facing).

## What breaks over time
- Download links (model release pages): run `check_links.sh` before every release and now and then.
- HyperFrames, onnxruntime, numpy, Node, winget package ids, the Claude Code plugin format: re-test after they change.
- The installer was tested on Windows 11 only; macOS/Linux branches are untested.

## Users
Public users report problems in the repository issues. Answer or document them; fixes go through the checklist above.
