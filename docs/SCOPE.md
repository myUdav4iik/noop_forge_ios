# Scope

What belongs in this app and what does not. Read it before you propose a feature that the WHOOP app has.

## The limits

1. **No NOOP server and no account.** The app works on your device, from your own data.
2. **No tracking.** No analytics, no advertising, no crash reports that send themselves.
3. **Nothing leaves the device without a switch or a button.**
4. **Not a medical device.** The app never tells anyone that they may be ill or healthy.
5. **Nothing destructive on the strap.** No firmware changes, no erasing.
6. **Nothing of WHOOP's.** No code, firmware, logos or pictures. Facts about the protocol are fine.

## When the app may go online

A feature may use the network if **all** of these are true:

- It is off until the person turns it on, or it runs only when they press a button.
- It uses their own account or key, or a public source that needs none.
- It sends as little as possible, and the app says what.
- No copy of their health data ends up on a server of this project.

The daily update check is the one exception to the first point. It is on by default, sends nothing about the person
and can be switched off.

The features that go online today are listed in [Privacy](PRIVACY_SECURITY.md#1-when-the-app-goes-online). Each new
one needs a decision in [`fork/decisions.md`](fork/decisions.md) and an entry in that list.

### Sending data to your own server

The push sends data **one way**, to an address the person owns. There is one way back, the
[agent inbox](AGENT_BRIDGE.md): it may fetch food entries, only from that same address, only with its own switch, and
only into a preview that the person confirms. Everything else it finds is thrown away. This was decided on
2026-12-16 and is not a precedent for a general sync.

## Out of scope

| Feature | Why |
|---|---|
| Alerts about possible heart rhythm problems or other illnesses | A medical claim |
| Friends, teams, leaderboards, chat | Needs accounts and a server |
| Coaching that needs a NOOP account | The coach uses the person's own key |
| Cloud sync of health data | Needs a server; use a backup in a folder you choose |
| An Android app | Removed here; see [Android](ANDROID.md) |

## Welcome instead

- **Heart rhythm as a picture,** off by default, with neutral words. Never an alert, and never part of a score.
- **Reminders from the app's own numbers,** worked out on the device.
- **Export and import** that the person starts.
- **Explanations** that work offline.

A new way to read something from the sensors starts as an experiment that is off by default. It becomes a normal
feature only after it was shown to follow real changes, as the [validation protocol](VALIDATION_PROTOCOL.md) describes.

## Changing the scope

Open an issue that names the limit and says how your idea respects it. "The WHOOP app has it" is not a reason on its
own.
