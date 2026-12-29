# Fork guide

How this fork relates to the projects it comes from, and how to keep it up to date.

```
ryanbr/noop                the original NOOP
   └─ DX23876/noop_forge   NOOP Forge: new design, coach, food, training, watch app
         └─ myUdav4iik/noop_forge_ios   this fork
```

- [What is different here](#what-is-different-here)
- [Remotes](#remotes)
- [Commits](#commits)
- [Taking changes from the other projects](#taking-changes-from-the-other-projects)
- [Checks before a push](#checks-before-a-push)
- [Checks on GitHub](#checks-on-github)
- [Versions](#versions)
- [Localization](#localization)
- [Documentation](#documentation)

The rules for anyone, person or AI agent, who works in this repository are in
[`fork/AGENT_RULES.md`](fork/AGENT_RULES.md). They come before [`AGENTS.md`](../AGENTS.md), which is the original
project's guide and stays unchanged, so that a pull request back to it carries none of our text.

## What is different here

Compared with NOOP Forge ([with pictures](CHANGES.md)):

| Topic | Here |
|---|---|
| Android | Removed. Only iPhone, iPad, Mac and Watch ([Android](ANDROID.md)) |
| Today screen | Own header, drawn skies, heart rate chart with visible gaps |
| Sleep score | Stricter, and marked as a rough estimate when the night is not certain |
| Speed | Less work while scrolling and while a day is recalculated |
| App icon | Two more: White and ASCII |
| Downloads | None. You build the app yourself ([iPhone](IOS.md), [Mac](BUILD.md#mac)) |

Compared with the original NOOP, everything NOOP Forge added is here too: the coach, the food log, the journal with
fixed entries, native training, the Watch app and the new design. The rule that Swift and Android must give identical
results does not apply here.

[`fork/decisions.md`](fork/decisions.md) records why things are the way they are. Most entries before 25 December 2026
were written by DX23876 for NOOP Forge.

Some parts still use DX23876's servers and files: the update check, the Project page, food packs and the coach's
memory model. [Privacy](PRIVACY_SECURITY.md#1-when-the-app-goes-online) lists them.

## Remotes

| Name | Repository | Use |
|---|---|---|
| `origin` | `myUdav4iik/noop_forge_ios` | This fork. Pushes go here |
| `forge` | `DX23876/noop_forge` | NOOP Forge. Read only |
| `upstream` | `ryanbr/noop` | The original NOOP. Read only |

```bash
git clone https://github.com/myUdav4iik/noop_forge_ios.git && cd noop_forge
git remote add forge https://github.com/DX23876/noop_forge.git
git remote add upstream https://github.com/ryanbr/noop.git
git config core.hooksPath .githooks
```

The `gh` command can pick the wrong repository when there are several remotes. Always add
`-R myUdav4iik/noop_forge_ios`.

## Commits

- The owner's commits use `myUdav4iik` and GitHub's private address,
  `63876858+myUdav4iik@users.noreply.github.com`. No real name and no private e-mail address. `.githooks/pre-commit`
  checks it.
- No commit message names an AI assistant as author. `.githooks/commit-msg` and `source-hygiene.yml` check it.
- Commits taken from other people keep their author. Work that is copied by hand names its source and is added to
  [ATTRIBUTION.md](../ATTRIBUTION.md).
- Never force-push `main`.

If you fork this fork, put your own name into `.githooks/pre-commit`, `.githooks/pre-push` and
`.github/workflows/source-hygiene.yml`.

## Taking changes from the other projects

NOOP Forge already contains most of what NOOP adds, so it is the first source.

```bash
git fetch forge
git log --oneline main..forge/main          # what is new
git merge forge/main
Tools/resolve-upstream-merge.py             # shows what it would remove
Tools/resolve-upstream-merge.py --apply     # keeps Android out
```

Use `upstream/main` in the same way for something that NOOP Forge does not have yet.

Then, in this order:

1. **Solve the conflicts.** Where both sides changed the same thing, this fork's version stays, and new functions from
   the other side are added to it. Changes without a conflict are taken over.
2. **Merge the translation files by key,** never by line.
3. **Check the database migrations.** NOOP Forge numbers some of NOOP's migrations differently. Each such pair must be
   in `UpstreamMigrationBridge.equivalents`, or a backup from the other app does not open. Compare the contents of both
   before you add one. This lists NOOP's names:

   ```bash
   for f in $(git ls-tree -r --name-only upstream/main Packages/WhoopStore/Sources/WhoopStore/); do
     git show upstream/main:$f; done | grep -o 'registerMigration("[^"]*"' | sort -u
   ```

4. **Decide whether old days must be calculated again** and write `Analysis migration required: yes` or `no` into the
   commit ([rule](fork/AGENT_RULES.md#analysis-changes-and-upstream-updates)).
5. **Generate the project again** with `xcodegen generate`, build both apps and run the tests.

The paths that stay removed are listed in `Tools/fork_removed_paths.txt`. The workflow `sync-upstream.yml` can prepare a
merge from `ryanbr/noop` as a pull request once a week.

To give something back, start a branch from `forge/main` or `upstream/main` and open the pull request there.

## Checks before a push

`Tools/local-tests.sh` runs everything that a push to `main` needs and records the result for exactly that state.
`.githooks/pre-push` refuses a push to `main` without that record, or while the checks on GitHub are not green.

A deliberate exception leaves its reason in the commit:

```bash
git commit --amend --trailer "Local-tests: skipped (<reason>)"
git commit --amend --trailer "Main-CI: overridden (<reason>)"
```

## Checks on GitHub

**GitHub switches Actions off in every new fork.** The owner has to press the button in the **Actions** tab once. Until
then nothing below runs, and the push hook needs the `Main-CI` line above. No runs does not mean that all is well:

```bash
gh run list -R myUdav4iik/noop_forge_ios --commit <sha>
```

| Workflow | Checks or does | Starts |
|---|---|---|
| `tools-python.yml` | Tests of the tools | Every pull request and push to `main` |
| `source-hygiene.yml` | Comments, authorship | Every pull request and push to `main` |
| `i18n-coverage.yml` | Every text in every language | Every pull request and push to `main` |
| `core-linux.yml` | Package tests on Linux | When packages change |
| `app-build.yml` | Builds both apps, tests the Mac app | Pull requests with app code; by hand |
| `swift-packages.yml` | Package tests on macOS | By hand; before a release |
| `tools-python-windows.yml` | Capture tools on Windows | When they change |
| `sync-upstream.yml` | Prepares a merge from `ryanbr/noop` | Mondays; by hand |
| `prune-stale-branches.yml` | Deletes branches of closed pull requests | Mondays; by hand |
| `app-feed.yml` | Rewrites the data of the Project page | Daily; when an issue changes; skipped while Issues are off |
| `food-packs.yml` | Builds the food files for countries | Monthly; by hand |
| `watch-screenshots.yml` | Takes pictures of the Watch app | By hand |
| `publish-ios-release.yml`, `fork-testing-build.yml`, `fork-release.yml` | [Releases](BUILD.md#releases) | By hand |

A push to `main` does **not** build the apps. Only a pull request or a start by hand does.

## Versions

`MARKETING_VERSION` in `project.yml` is the version, `CURRENT_PROJECT_VERSION` the build number. Tags end in `-dx`, for
example `v13.2.0-dx`, because NOOP uses plain `v13.2.0` and both sets of tags end up in the same clone. The ending
comes from NOOP Forge, and the update check removes it.

The release notes for a version are in `fork/releases/v<VERSION>.md`. The app's "What's New" is made from them.

## Localization

The app is offered in ten languages: English, German, Spanish, French, Italian, Polish, Portuguese, Russian, and
Simplified and Traditional Chinese. `AppLanguageCatalog` in `StrandCore` holds the list, and the checks read it there.

`python3 Tools/i18n_audit.py --ci origin/main` fails when

- a text is missing in a language, including plural forms,
- a translation is still English, unless [`fork/i18n/glossary.json`](fork/i18n/glossary.json) or
  `Tools/i18n_allow.json` allows it,
- a text in a package has no entry in the catalogue,
- an entry is no longer used.

New texts are translated in the same commit. To get a list for a translator, and to put the answers back:

```bash
python3 Tools/i18n_audit.py --backlog-export pl --out pl.json
python3 Tools/i18n_apply.py pl.json
```

More in [`fork/i18n/README.md`](fork/i18n/README.md).

## Documentation

[`docs/README.md`](README.md) lists every page.

- **If a page and the code disagree, the code is right.** Fix the page in the same change.
- Write each fact down once and link to it.
- A change that people notice goes into [Features](FEATURES.md). A new connection goes into
  [Privacy](PRIVACY_SECURITY.md). A decision goes into [`fork/decisions.md`](fork/decisions.md).
- [`fork/STATE.md`](fork/STATE.md) says where the work stands. Update it when you stop.
- Release notes, decisions and finished plans are records. Add to them, but do not rewrite them.
- [`fork/TEST_MATRIX.md`](fork/TEST_MATRIX.md) is generated by `Tools/test_inventory.py`.
- Some tests read pages: `AGENT_BRIDGE.md`, `FOOD_BLOCK_FORMAT.md` and the protocol pages. Run the tests after you
  change those.
