# Privacy and security

What the app stores, when it goes online and how it protects itself against bad input. This page was checked
against the source code on 2026-12-25. If the code and this page disagree, that is a bug: please report it.

**In short:** everything about you stays in one database on your device. There is no NOOP server, no account, no
advertising, no analytics and no crash reporting. The app goes online only in the cases listed below.

## 1. When the app goes online

Reading the strap, calculating your scores and storing them need no network at all. These are the only exceptions.
In the app, **Settings → Data & Backup → Your data** shows most of these and whether each is open right now.

| What | Runs | Goes to | What is sent |
|---|---|---|---|
| [Update check](#11c-update-check) | Once a day, **on by default** | GitHub | Nothing about you |
| [Project page](#11f-project-page) | While the page is open | GitHub | Nothing about you |
| [Votes, wishes, reports, motion recordings](#11g-what-you-send-from-the-project-page) | Only when you press send | DX23876's project service | What you wrote or recorded |
| [AI coach](#11a-ai-coach) | Off until you connect it | The provider you choose | Your question and a summary of your data |
| [Coach memory model](#11k-coach-memory-model) | When you download it | GitHub | Nothing about you |
| [Hevy](#11d-hevy) | Off until you connect it | Hevy | Your key; workouts or routines only after you press send |
| [intervals.icu](#11l-intervalsicu) | Off until you connect it | intervals.icu | The values and workouts you chose |
| [Food lookups and packs](#11h-food) | Off until you choose them | Open Food Facts, GitHub | A search word, a barcode or a country |
| [Weather](#11j-weather) | Off until you say yes | Open-Meteo | A place rounded to about 10 km, and dates |
| [Exercise pictures and sources](#11e-exercise-pictures-and-sources) | When you start them | GitHub, or the source you enter | Nothing about you |
| [Push to your own server](#11i-push-to-your-own-server) | Off until you set it up | The address you enter | The kinds of data your server accepts |
| [Oura history](#11b-oura-history) | Not in a normal build | Oura | Your sign-in with Oura |

As with any connection, the other side sees your IP address.

To keep the app offline, leave the optional features off, switch off **Check automatically** (Settings →
About) and **Send things from this device** (Settings → Project), and do not open the Project page.

### 1.1a AI coach

Off until you turn it on and connect a provider: OpenAI, Anthropic, Google Gemini, OpenRouter, your own ChatGPT
plan, or any compatible server, which can run on your own computer.

- **Sent:** your question, the conversation so far and a text summary of the data it needs, such as recent scores,
  workouts or meals. Pictures and voice notes go along if you add them.
- **Not sent:** raw sensor data, Bluetooth data or device identifiers.
- **You decide what it may read.** "Let the coach use my data" is the main switch, with ten kinds of data below
  it. A kind that is off is not even offered to the coach. Private journal entries always need their own yes.
- **Scheduled messages,** such as a morning letter, contact the provider on their own. Each has its own switch.
- **Your key** is kept in the Keychain. The request goes straight from your device to the provider.

**Signing in with ChatGPT** happens on OpenAI's page in the system browser, so the app never sees your password. For
the length of that sign-in the app listens on `127.0.0.1`, an address that only your own device can reach, to
receive the answer. This is why the Mac app has the permission to accept connections. It listens at no other time.

### 1.1b Oura history

A one-time import of your own Oura data. The code is left out of a normal build. It is included only if you
create `Strand/Oura/OuraSecrets.xcconfig` with your own Oura developer account. You sign in on Oura's page, data
flows only into the app, and **Forget Oura access** deletes the sign-in and everything it imported.

### 1.1c Update check

Reads the newest public version number from GitHub, at most once a day after setup, or when you press **Check for
updates**. It never downloads or installs anything. Switch it off under Settings → About.

> In this fork the check still reads the releases of
> [DX23876/noop_forge](https://github.com/DX23876/noop_forge), the project it is based on. A version it offers is
> that app, not this one.

### 1.1d Hevy

With your own Hevy API key, the app reads your workouts, exercises and routines. It writes only one thing: a
routine or workout that the coach drafted, and only after you saw it on a review screen and pressed send. The key
stays in the Keychain on this device and is not part of a backup.

### 1.1e Exercise pictures and sources

No exercise pictures are built in. If you ask for them, the app shows their source, size and rights, then downloads
one fixed public archive and checks it. You can also enter an exercise source of your own; the request then
carries only its key.

### 1.1f Project page

Settings → Project shows the plan and known problems. It reads two public files from DX23876's repository,
`docs/roadmap.json` and `docs/app-feed.json`, only while the page is open.

### 1.1g What you send from the Project page

You can vote, send a wish, report a problem or donate a recording of wrist movement.

- Nothing is sent until you press send. **Send things from this device** switches all of it off.
- It carries what you wrote, the app language and a random key that prevents double votes. There is no name and
  no account.
- A problem report can include a log and a picture. You see the log before it goes out.
- A movement recording contains the sport, the strap type and the movement. It contains no heart rate and no
  device identifier.
- If you sent a report, the app looks for an answer at most every six hours. Switch that off under Alerts.

> In this fork, all of this still goes to **DX23876's project**, not to this fork. For problems with this fork,
> open an [issue here](https://github.com/myUdav4iik/noop_forge_ios/issues).

### 1.1h Food

The food database is built in. For branded products you choose one of three: nothing, searching online at Open Food
Facts, or downloading a country file from DX23876's GitHub release. A search sends the word or barcode, never your
diary. The Mac has no food log.

### 1.1i Push to your own server

*(Experimental, iPhone.)* Sends new data to an address you enter, for example a computer at home. The access key is
kept in the Keychain. Plain HTTP is allowed only inside your own network.

It is one way, with one exception that has its own switch: the **agent inbox** fetches food entries from the same
address and shows them for you to confirm. Everything else it finds there is thrown away.
[Push protocol](PUSH_PROTOCOL.md) and [agent bridge](AGENT_BRIDGE.md) describe the format.

### 1.1j Weather

The page for a race asks once. If you agree, the app gets the forecast from Open-Meteo for a place rounded to about
10 km. It needs no account. Switch it off under Settings → Your data → Weather.

### 1.1k Coach memory model

On the iPhone, the coach can search what you told it by meaning. The search runs on the phone. The model for it, about
340 MB, is a separate download from DX23876's GitHub release and is checked before use. Without it, the coach
searches by keywords.

### 1.1l intervals.icu

With your own API key, the app can send your morning values and workouts, fetch your activities and planned
workouts, and put planned sessions in your calendar. By default nothing is sent until you press the button and see a
preview. You can let it run on its own. Journal, mood and cycle data are never sent.

### 1.2 What the Mac enforces

A signed Mac app runs in Apple's sandbox. It may use Bluetooth, open files you pick, make outgoing connections and
accept the ChatGPT sign-in described above. It may not look around on your disk. A build made without signing,
such as the zip from the release workflow, does not have this protection.

### 1.3 Apple Health

Apple Health is on your phone, so nothing goes online here. Both directions are off until you allow them, and each
kind of data has its own permission.

- The app writes new data after a sync and about once an hour in the background.
- What you write to Apple Health is then under Apple's rules, including iCloud if you sync Health.
- **Shortcuts Export** writes a text file with heart rate, HRV and steps that a Shortcut of yours can read.

Details: [Apple Health](fork/health-sync.md).

### 1.4 Command line access on the Mac

`Packages/NoopLocalAccess` is a separate program that you start yourself. It opens the database read-only and gives
short health summaries to the program you connect it to. It uses no network. What that other program does with the
data is up to that program.

## 2. What is stored

Everything is in one SQLite database inside the app's own folder: `Application Support/OpenWhoop/whoop.sqlite`. It
holds sensor data, calculated values, imports and what you entered. [Data model](DATA_MODEL.md) lists every table.
Keys and sign-ins are in the Keychain. Photos you add stay in the app's folder and are not part of a backup.

### Encryption

The app does **not** encrypt the database itself.

- **iPhone:** iOS encrypts it. It becomes readable after you unlock the phone for the first time after a restart, so
  the strap can sync while the phone is locked.
- **Mac:** turn on FileVault. Otherwise anyone with the disk can read the file.
- **Backups:** a `.noopbak` file is a plain ZIP without a password. Anyone who has the file can read it.

Anyone who can use your unlocked device can also open the app.

### Deleting

You can delete single entries, everything from one device or everything an import brought in. **Delete everything
on this phone** removes all of it in two steps. Deleting the app also deletes its database. Backups and values in
Apple Health are not touched.

### The strap log

The app keeps a log of the connection for finding faults. It masks the strap's serial number and Bluetooth
addresses. It leaves your device only when you share it. Lines about a night can contain values such as resting
heart rate, so read it before you post it.

## 3. Protection against bad input

The app treats Bluetooth messages and imported files as untrusted.

| Input | Risk | What the app does | Code |
|---|---|---|---|
| Bluetooth message | Damaged or forged | Checks length and checksums, and drops what does not fit | `WhoopProtocol/Framing.swift`, `Strand/BLE/FrameRouter.swift` |
| Bluetooth message | Wrong length, reading past the end | Every read checks the limit first | `WhoopProtocol/Interpreter.swift` |
| Bluetooth message | Impossible values | Ignores a heart rate outside 30 to 220 | `Strand/BLE/FrameRouter.swift` |
| Apple Health export | Huge or malicious file | Reads it piece by piece and stops at 8 GB unpacked | `StrandImport/AppleHealthImporter.swift` |
| WHOOP and other exports | Zip bomb, unexpected files | At most 256 MB per file; reads only the files it knows | `StrandImport/WhoopExportImporter.swift`, `WearableExportImporter.swift` |
| CSV files | Broken rows | Skips and counts them | `StrandImport/CSVParsing.swift` |

A checksum shows that a message is complete, not who sent it. The app relies on Bluetooth pairing for that.

The app never sends the strap a command that could erase it or change its firmware
([rules](CONTRIBUTING.md)).

## 4. Reporting a problem

See [SECURITY.md](../SECURITY.md). This is a hobby project without any warranty, as the
[disclaimer](../DISCLAIMER.md) and the [terms](../TERMS.md) say.
