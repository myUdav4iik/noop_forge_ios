# Homebrew

You cannot install this app with Homebrew. There is no tap for this fork, and the old `noopapp/noop` tap that
some early release notes mention no longer exists.

To get the Mac app, build it yourself: [Build](BUILD.md#mac). It takes a Mac with Xcode and three commands.

## If a tap is ever added

`Tools/update-homebrew-cask.sh` can write a cask file and push it to a tap repository. It comes from the
original project and needs two changes first:

- **The repository.** Set `FORGE_ORG` and `FORGE_REPO`; the defaults point to the tap that is gone.
- **The file names.** It expects the tag `v<version>` and the file `NOOP-v<version>-macos.zip`. The release
  workflow here uses `v<version>-dx` and `NOOP-macos-v<version>-dx.zip`.

It reads its GitHub token from a local file. Keep that token out of the repository and limit it to the tap.
The app is not notarized by Apple, so macOS blocks its first start even when Homebrew installed it. Allow it once
under System Settings → Privacy & Security → Open Anyway.
