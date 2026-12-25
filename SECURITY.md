# Security

## Reporting a vulnerability

**Do not put details in a public issue.** Open the **Security** tab of
[this repository](https://github.com/myUdav4iik/noop_forge_ios/security) and choose **Report a vulnerability**. If that
button is missing, open an [issue](https://github.com/myUdav4iik/noop_forge_ios/issues) that only says you found a
security problem, without how it works, and wait for an answer.

Please include:

- what goes wrong and what someone could do with it
- the steps to reproduce it
- the version, or the commit you built
- a fix, if you have one

This is a spare-time project, so there is no guaranteed response time. If the problem is also in
[NOOP Forge](https://github.com/DX23876/noop_forge) or [NOOP](https://github.com/ryanbr/noop), please tell them too.

## What counts

Most of all, reports that break what the app promises:

- data leaves the device without the switch or the button for it
- a strap, another Bluetooth device or an imported file can damage the database or run code
- a key, a sign-in or health data ends up in a log, a backup or a file where it does not belong

[Privacy and security](docs/PRIVACY_SECURITY.md) lists every connection the app makes and how it checks input.

## What does not

- Attacks that need your unlocked device
- Faults in a library that this project only uses; please report those to the library ([NOTICE](NOTICE))
- The strap's own firmware
- A backup file you gave to someone; it is not encrypted, and the app says so

## Supported version

Only the current `main` branch gets fixes. Update with `git pull` and build again.
