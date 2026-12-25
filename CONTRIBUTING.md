# Contributing

Bug reports, ideas and code are welcome. This page is the short version. The full rules are in
[docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).

## Before you write code

Open an [issue](https://github.com/myUdav4iik/noop_forge_ios/issues) and wait for a yes, so that you do not work for
nothing. [Scope](docs/SCOPE.md) says what does not belong in this app: no server, no accounts, no medical claims.

If your change would also help [NOOP Forge](https://github.com/DX23876/noop_forge) or
[NOOP](https://github.com/ryanbr/noop), consider offering it there. More people use those.

## Try it out

```bash
# One package, without Xcode and without a strap:
cd Packages/WhoopProtocol && swift test

# The apps:
brew install xcodegen
Tools/bootstrap-nomic.sh
xcodegen generate
open Strand.xcodeproj
```

More in [Build](docs/BUILD.md).

## Open a pull request

1. One topic per pull request.
2. Test the packages you changed, and build both apps (`Strand` and `NOOPiOS`) if you changed app code.
3. For anything that talks to a strap, say which strap you tried it on. A green build proves nothing there.
4. For a changed score, add a test, name the method and follow the
   [validation protocol](docs/VALIDATION_PROTOCOL.md).
5. For screens, use only colours, fonts and spacing from `StrandDesign`, and add a picture.
6. Never commit `Strand.xcodeproj`, keys, signing files or your own health data.

By opening a pull request you agree that your change is under the project's [license](LICENSE).

Please follow the [code of conduct](CODE_OF_CONDUCT.md). Report security problems as [SECURITY.md](SECURITY.md)
says, not in a public issue.
