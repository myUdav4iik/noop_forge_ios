# Other heart rate devices

How the app reads live data from devices other than a WHOOP, and how to add one. For what each brand can deliver, see
[Device support](DEVICE_SUPPORT_ROADMAP.md).

**The first rule:** the WHOOP connection must never suffer. It has its own code in `Strand/BLE/BLEManager.swift`.
Everything on this page runs beside it and does nothing for a person who only has a WHOOP.

## The parts

| Part | File | Job |
|---|---|---|
| `LiveHRSource` | `Strand/BLE/LiveHRSource.swift` | What every source can do: `scan()`, `connect(_:)`, `stop()` |
| `SourceCoordinator` | `Strand/BLE/SourceCoordinator.swift` | Starts and stops the one active source |
| `DeviceBrandCatalog` | `Packages/WhoopStore` | Which advertised name belongs to which brand and kind |
| `SourceKind` | `Packages/WhoopStore`, `PairedDevice.swift` | The kind stored with every paired device |

There are four sources:

| Source | For |
|---|---|
| `StandardHRSource` | Every device with the standard heart rate service, such as Polar, Wahoo or a Garmin that shares its heart rate |
| `FTMSSource` | Treadmills, bikes and rowers |
| `HuamiHRSource` | Amazfit, Zepp and Mi Band *(experimental)* |
| `OuraLiveSource` | Oura rings *(experimental)* |

An Apple Watch is not in this list. Its data comes through Apple Health.

## How a switch works

1. The person makes a device active.
2. `SourceCoordinator` stops the old source. If a WHOOP was active, it pauses that connection.
3. `makeSource` looks at the device's kind and builds the matching source.
4. The source connects by its stored identifier, or scans if there is none.
5. Its values are stored under its own device id, so they never mix with another device's.

Only one source runs at a time. Choosing the device that is already active changes nothing.

The Oura source is also published separately, because the page that takes over a ring has to follow its progress.

## Adding a device

1. **Look at the catalogue first.** A device with the standard heart rate service needs no code, only an entry in
   `DeviceBrandCatalog`.
2. **If it needs its own code,** write the decoder as a pure package or file, with tests on recorded bytes.
3. **Write a source** that follows `LiveHRSource`, and add one line to `makeSource`.
4. **Mark it as experimental** until it was tried on real hardware.
5. **Be honest.** If a device has no open live connection, offer a file import instead. Never invent a value.

Only facts about a protocol may come from other projects. Do not copy their code, and do not add a manufacturer's
firmware.

## Test on real devices

No automatic test covers Bluetooth. After a change, try this and write down what you used:

1. **Only a WHOOP:** it connects and streams as before.
2. **WHOOP to belt:** the WHOOP stops, the belt streams under its own name, its battery appears.
3. **Back to the WHOOP:** the belt stops and the WHOOP continues.
4. **Choose the active device again:** nothing happens.
