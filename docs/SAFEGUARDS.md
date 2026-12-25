# Safeguards for GitHub

GitHub once suspended the original NOOP account automatically and restored it after an appeal. It also switched off
all workflows on NOOP Forge in November 2026. These rules keep that from happening here.

## Automation

1. **No bulk posts.** No repeated comments, issues or pull requests with the same text, and no advertising.
2. **Few, meaningful writes.** One grouped commit or release instead of many tiny ones.
3. **Workflows stay small.** The checks in `.github/workflows/` run on pushes and pull requests. App builds and
   releases start only by hand.
4. **Least rights.** Only workflows that create a release or update a file in the repository may write to it.
5. **Review automation like code.** That goes for new actions, versions and permissions.
6. **Never work around a restriction.** If GitHub limits the account, stop all automation and write to GitHub
   Support. No second account.

GitHub switches the workflows off on every new fork. Until you turn them on in the **Actions** tab, nothing is
checked online. Check with `gh run list -R myUdav4iik/noop_forge_ios` before you call a push green, and rely on
`Tools/local-tests.sh` until then.

## Before a release

- The version is in `project.yml` and the notes are in `docs/fork/releases/v<VERSION>.md`.
- `Tools/local-tests.sh` passed on exactly this code.
- After the workflow: both iPhone files and the Mac zip are attached, and `altstore-source.json` names the new
  version first.
- The files belong to this repository. `altstore-source.json` still lists NOOP Forge's downloads until the first
  release here.

How a release is made: [Build](BUILD.md#releases). What runs when: [Fork guide](FORK_GUIDE.md#checks-on-github).
