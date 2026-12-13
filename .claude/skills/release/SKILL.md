---
name: release
description: >
  Run Fretwise's release sequence: bump the cache version, run the checks,
  commit, push, publish the test link, and open the pull request. Use only
  when explicitly invoked.
disable-model-invocation: true
---

# Release

Release the change currently in the working tree. If the invoking message has
a summary after `/release`, use it; otherwise derive one from the diff.

Run these steps in order. Stop at the first failure and report it; don't commit.

1. **Base.** `git fetch origin main`. If this branch's previous PR is merged
   and the branch isn't based on the latest `origin/main`, stop: the branch
   must be restarted from `origin/main` first (AGENTS.md).
2. **Version.** If anything the app serves changed and this PR hasn't bumped
   yet, bump `C='fretwise-vN'` in `sw.js` once (AGENTS.md § Versions).
3. **Checks.** `bash .github/checks.sh` must exit 0. If lessons or chords
   changed, read them against AGENTS.md § Data format and § Rules: lessons
   only added at the end of `L`, steps match the diagrams.
4. **Docs.** Update `README.md` / `AGENTS.md` only when a file or rule changed.
5. **Commit** with a short summary message.
6. **Push** with `git push -u origin <branch>`; on network errors retry up to
   4 times (2s/4s/8s/16s). Never push to `main`.
7. **Test link.** Publish `index.html` as a *separate* artifact titled
   "Fretwise (test)" (reuse this session's test artifact on later pushes).
8. **PR.** Open it straight away (or update the open one), base `main`. The API
   doesn't apply `.github/pull_request_template.md`, so fill it in section by section:
   - **Try this version** on the first line: the test artifact link. Then the
     **Live app** link, unchanged.
   - **What changed / Why** in plain English.
   - **Before you merge:** copy the "Always check" boxes unchanged, then write
     2–4 "Check for this change" boxes naming the tab or lesson, the tap and the result.
   - **Checks:** the `checks.sh` output and the new cache name.
