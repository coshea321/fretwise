# Fretwise

Beginner guitar PWA: 12 lessons, chord diagrams, one-minute chord changes, strumming patterns, a tuner (microphone) and
a metronome. Served as-is by GitHub Pages from `main` (repo root, no build step). The repo is public: every file here is public.
Live app: https://coshea321.github.io/fretwise/
Cathal is a **non-coder**: he reviews and merges every PR. Lead with the answer, be concise, flag honest trade-offs.

## Layout (no build step)
- `index.html`: the whole app as one file with inline CSS and script. Tabs (`data-v`): `learn`, `chords`, `train`
  (one-minute changes, strumming), `tune`, `beat`. The data block comes first in the script: `CH` (chords), `OPEN`
  (open-string MIDI notes), `PATS` (strum patterns), `L` (lessons); audio is synthesised with Web Audio, no sound files.
  Grep for the function or text you need and read only those lines.
- `sw.js`: **cache-first** service worker. `C` is the cache name, `F` the precached files; add any new file to `F`.
- `manifest.json`, `icon-192.png`, `icon-512.png`: install support.
- `.github/checks.sh`: mechanical checks (scripts parse, page whole, lesson/chord data, cached files exist, cache bumped,
  nothing loaded from other sites but Google Fonts, no network calls, no recordings committed). `.github/data.js` is the
  data part. Run `bash .github/checks.sh` before committing; CI runs it on every PR.

## Data format
- `CH` chord: `f` frets and `g` fingers, six entries each from low E (string 6) to high e (string 1); `-1` muted,
  `0` open; fingers `1`–`4` (index to little), `0` for open or muted strings. `lv` 1–3 sets its level filter, `n` the name.
- `L` lesson: `t` title, `s` subtitle, `steps`, optional `chords` (keys of `CH`), `pats` (indexes into `PATS`) and
  `go` (a tab to open). `PATS` pattern `p` uses `D`, `U` and `-`, one character per half-beat.

## Versions
- The version is the cache name `C='fretwise-vN'` in `sw.js`. Bump it (+1) once per PR that changes anything the app
  serves (`index.html`, `sw.js`, `manifest.json`, icons), compared against `main`. The service worker is cache-first,
  so without a bump installed copies never see the change. `checks.sh` fails if it didn't move.

## Rules
- **Saved progress stays on the device**, in localStorage under `fw.` keys: `done` (completed lessons, **by position
  in `L`**), `best` (one-minute-change scores by chord pair), `cA`/`cB` (last pair). Add new lessons at the end of `L`;
  inserting, removing or reordering lessons shifts everyone's ticks unless the saved `done` is migrated. Renaming a key,
  or changing a saved shape without reading the old one, loses progress.
- **Teaching content must be right.** Chord shapes are standard open voicings with the usual fingering; a lesson's steps
  must match the diagram it shows (string numbers 6 = thick low E to 1 = thin high e). Keep the tone short and encouraging.
- The microphone is used only while the tuner is on, never recorded, saved or sent anywhere.
- Network calls: none. Nothing loads from other sites except Google Fonts. Never add analytics, accounts or third-party scripts.
- Confirm the design of anything non-trivial before building it, then build the confirmed scope: no wider, no narrower.
- Check UI changes at phone width as well as desktop (Playwright and Chromium are preinstalled in Claude Code web sessions).

## Changes and pull requests
- Never push to `main`. Every change goes through a PR into `main`; after a PR is merged, restart the working branch from
  `origin/main` before new work. One PR per change.
- `/release` (`.claude/skills/release/SKILL.md`) runs the version → checks → commit → push → test link → PR tail.
- PR bodies follow `.github/pull_request_template.md` (the API doesn't apply it): a "Try this version" link first (this
  branch's `index.html` published as a separate claude.ai test artifact; GitHub Pages has no branch previews), then the
  live app link, then plain-English boxes for what to tap.
- Merging is the release: GitHub Pages redeploys from `main`.


## Codex preview

When Claude artifacts are unavailable, use the public branch preview at `https://raw.githack.com/coshea321/fretwise/<commit-sha>/index.html`. Use the pushed commit and refresh the link after each push. Check the preview opens before sharing it. This preview is for public files only. Keep the live link separate.
