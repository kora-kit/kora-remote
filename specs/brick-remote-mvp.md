# Brick Remote MVP — behavioural specification

Status: draft, updated on 2026-12-09 with the owner's answers to the first draft's open questions. Written on 2026-12-08 with the `brick-clean-room-spec` skill by an observer session that wrote no code. It describes behaviour only: no code, no algorithm taken from another implementation, and no wording, artwork, key maps or names from another product. No remote-control app was installed, operated, unpacked or inspected to write it. Device protocols come only from the first-party documents and standards listed in Sources.

MUST, SHOULD and MAY are used as in RFC 2119.

This is the umbrella spec. Detailed behaviour lives in companion specs, which win where they are more specific:

| Spec | Covers |
| --- | --- |
| `discovery-ssdp-mdns.md` | Finding devices on the local network, answer parsing, de-duplication, timeouts, permissions |
| `protocol-sony-ip.md` | Sony BRAVIA control over IP, from Sony's public pages only |
| `infrared.md` | Infrared code sets, encodings, timing limits and sending on Android |

There is no Roku spec. Roku support waits for the owner's ruling on Roku's wording about third-party control. Samsung, Android TV and Google TV, Fire TV and Vizio stay blocked for the MVP because their remote-control protocols have no first-party public documentation. LG webOS is a later milestone with its own spec.

## 1. Scope

In scope: saved devices, adding a device by address, finding devices on the local network, pairing with a secret the user sets on the device, sending keys (power, volume, direction pad, select, back, home, media, digits, colour keys), sending text, listing and starting apps where the protocol offers it, sending infrared from codes the user imports on Android phones with an emitter, and export and import of the user's data.

Out of scope: accounts, cloud sync, casting or screen mirroring, voice, waking a device over the internet, macros, home-screen widgets, learning infrared codes, a bundled infrared code database, and any device family not listed in a protocol spec. HDMI-CEC cannot be reached from a phone. iPhones have no infrared emitter, so infrared is Android only.

## 2. Principles

1. Offline first. The app talks only to devices on the user's own local network or by infrared. It MUST NOT contact any internet host. Local-network traffic to the user's own device is the owner-recorded reading of rule 21 (plan decision 8).
2. Nothing leaves the phone except commands to the device the user chose. No analytics, no crash upload.
3. Pairing secrets (pre-shared keys and any later tokens) are stored only inside the encrypted database, are never shown again after entry, never logged and never exported.
4. Every state change is a command on the Command Bus, so each workflow can be driven and tested without the UI and against a simulated device.
5. Honest capability. A key, text entry or app launch that a device does not support is shown as unavailable before the user presses it, and if pressed anyway returns a typed failure. Nothing is reported as sent unless the device accepted it or the protocol gives no acknowledgement and the send itself succeeded.
6. Every screen works with a screen reader, at double text size, in light and dark themes and right to left. Every key has a spoken label and a tap target of at least 48 logical pixels; holding is never the only way to reach a function.
7. Clean room. Key names, layouts and wording are our own. Brand names appear only as device families in "works with" text, never as feature names or logos.

## 3. Jobs

- J1. When I have lost the remote or its batteries are dead, I want to control the TV from my phone, so that I can keep watching.
- J2. When I need to type a search or a password on the TV, I want to type on my phone keyboard, so that I avoid the on-screen keyboard.
- J3. When I want to watch something, I want to start an app on the TV from my phone.
- J4. When my device has no network control, I want my Android phone's infrared emitter to work as its remote, using codes I provide.
- J5. When I change phones, I want to take my devices and layouts with me, without my pairing secrets travelling in a file.

## 4. Workflows

### W1. Find and add a device

1. The user opens Add device. The app offers two paths: search the network, and enter an address.
2. Search: before the first search the app explains in plain words that it will look for devices on this Wi-Fi network only, then triggers the platform's local-network permission prompt where one exists.
3. Candidates appear as they answer, each with a name, a family when known, and its address. A device that answers more than once appears once.
4. The search ends by itself after a bounded time (see `discovery-ssdp-mdns.md`) and says how many were found. The user MAY search again.
5. Enter an address: the user types an IPv4 address or a host name on the local network. The app checks the form before contacting anything.
6. The user picks a candidate or confirms an address. The app identifies the device by asking it the protocol's no-secret questions (see the protocol spec). If it identifies as a supported family, the app proposes a name and the user saves it, optionally renaming it.
7. If the device does not identify as any supported family, the app says so plainly and does not save it. The infrared path (W5) is offered when the phone has an emitter.

Failures: permission denied, no Wi-Fi, multicast unavailable on this phone, no device found, address malformed, device unreachable, device already saved. Each has its own message and a next step; "permission denied" offers the system settings and the address path, and never blocks the rest of the app.

### W2. Pair

1. When a saved device needs a secret, the app shows a pairing sheet that tells the user where on the device the secret is set, in our own words and without copying the maker's menu text.
2. The user enters the secret. The app verifies it with a request that changes nothing on the device.
3. Correct: the secret is stored and the device becomes ready. Wrong: the sheet stays open and says the secret was not accepted. Control turned off on the device: the sheet says so, distinct from a wrong secret and from unreachable.
4. The user MAY forget pairing for a device at any time. Forgetting deletes the stored secret; the device stays saved.

### W3. Control

1. The user opens a saved device. The app connects and shows a status: connecting, needs pairing, ready, control turned off on the device, unreachable, or closed.
2. When ready, the remote screen shows only the keys the device supports. Unsupported keys are hidden or shown disabled with a reason.
3. A tap sends one press. Holding a key that repeats (volume, channel, direction) keeps sending until release, as defined in B3.
4. Each accepted press gives light haptic feedback where the phone supports it; a rejected press shows a short non-blocking message.
5. If the connection drops, the screen shows unreachable and offers to retry. Keys pressed while not connected are not queued.
6. When the device is asleep, or unreachable and its family supports waking, the screen offers a wake action (B9).
7. At launch, the app opens the last-used device's remote screen directly when that device is still saved; otherwise it opens the device list.

### W4. Type text and start apps

1. Text: the user opens the text sheet, types, and sends. The device receives the whole string. If the device has no active text field, the app says so and keeps the typed text in the sheet.
2. Apps: the user opens the apps sheet. The app lists the device's launchable apps by their names as the device reports them. Tapping one asks the device to start it. If the protocol has no app list, the sheet is not offered.

### W5. Set up an infrared device

1. Offered only on Android phones that report an infrared emitter. Elsewhere the infrared option does not appear.
2. The user imports a code-set file they own (see `infrared.md`) and picks the device kind and name.
3. The app checks every code against the emitter's carrier ranges and timing limits, and reports codes it cannot send. A set with no sendable codes is refused.
4. The remote screen for an infrared device works as in W3, with "sent" meaning the emitter finished transmitting, since infrared has no acknowledgement.

### W6. Export and import

1. Export writes one versioned file with saved devices, layouts and the user's own infrared code sets, and offers to share or save it. Pairing secrets are never included.
2. Import reads such a file, refuses a file written by a newer app version with a message naming that version, and adds devices without duplicating ones already saved. Imported network devices need pairing again.

## 5. Behaviours

### B1. Devices

1. A device has an id, a user-visible name, a family (network family or infrared), a transport address for network devices, and the capabilities last learned from it.
2. Names MUST be 1 to 60 characters after trimming. Names need not be unique.
3. A network device is a duplicate when its family and its stable device identity match a saved one; when the protocol gives no stable identity, when its family and address match. Adding a duplicate returns a typed failure naming the existing device.
4. Addresses MUST be an IPv4 address in a private, link-local or loopback range, or a host name ending in `.local`, or a single-label host name. Public addresses MUST be refused, since the app never contacts the internet. IPv6 is out of the MVP and MAY be added later.
5. Removing a device removes its pairing secret, layout and, for infrared, its link to a code set; it never removes an imported code set that another device uses.

### B2. Connection

1. Connecting MUST time out within 5 seconds for the first answer and report unreachable.
2. The connection states are: connecting, needs pairing, ready (with capabilities), control turned off on the device, device asleep (when the protocol can tell), unreachable, closed. "Control turned off" and "unreachable" MUST be different states with different messages.
3. The app MUST NOT retry in a loop on its own. It retries once on user action or when the screen returns to the foreground.
4. Closing the remote screen closes the connection and releases any held key (B3.4).

### B3. Keys

1. The app's key set, in our own words: power toggle, power on, power off, volume up, volume down, mute, channel up, channel down, up, down, left, right, select, back, home, menu, info, input, play, pause, play-pause, stop, rewind, fast forward, previous, next, digits 0 to 9, red, green, yellow, blue, captions. Each protocol spec maps these to its own codes; a key with no mapping is unsupported for that family.
2. Pressing an unsupported key MUST return a typed failure and MUST send nothing.
3. A press is one down and one up. For protocols with separate down and up messages, a press sends exactly one of each. For protocols with only single presses, a press sends exactly one.
4. Holding: for protocols with down and up messages, a hold sends one down at the start and exactly one up at release. For protocols with only single presses, a hold sends one press at once, then repeats at a fixed interval while held. Release MUST be acted on even if the screen closes, the app goes to the background or the connection drops: for down-and-up protocols the up is attempted, and for repeating protocols no further press is sent after release.
5. A hold MUST stop by itself after 15 seconds without release, as if released.
6. Presses to one device are sent in the order made. A press is not sent while the previous one to the same device is still awaiting its answer; presses made meanwhile are kept in order, at most 8, and further presses are dropped with feedback.
7. A press answered with a rejection returns "rejected"; one with no answer within 3 seconds returns "timeout".

### B4. Text

1. Text MUST be 1 to 1,000 characters of Unicode text. Control characters other than line breaks are removed before sending.
2. The whole string is sent as one request where the protocol allows it.
3. "No text field active on the device" is its own failure, distinct from rejected and unreachable.

### B5. Inputs

1. Where the protocol offers it, the user can list the device's inputs and choose one. Inputs are listed by the names the device reports and are not stored.
2. Choosing an input passes back only a reference that came from the device's own list.

### B5a. Apps

1. The app list comes from the device each time the sheet opens and MAY be cached for the session only. It is not stored.
2. App names and icons are shown as the device reports them. Icons MAY be loaded only from the device's own address.
3. "Launch accepted but the device cannot confirm it started" is reported as requested, not as failure.

### B6. Pairing secrets

1. A secret MUST be 1 to 128 characters. It is stored only in the encrypted database and is never displayed after entry.
2. Secrets MUST NOT appear in logs, error messages, exports or crash reports.
3. A verify request with a wrong secret MUST leave any previously stored secret unchanged.

### B7. Export and import

1. The export is a JSON document with `format` set to `brick-remote-export` and an integer `schema_version`, starting at 1.
2. It contains devices (name, family, address, layout) and the user's infrared code sets with their source and licence fields. It MUST NOT contain pairing secrets, device serial numbers or MAC addresses.
3. Import MUST refuse a newer `schema_version` with a failure naming the version, and MUST validate every field before changing anything. A file that fails validation changes nothing.
4. Export then import into an empty app restores the same devices, layouts and code sets.

### B8. Unlock

1. Proposal, kept as written at the owner's request: controlling devices by network, saved devices, and export are free; infrared, text entry, app launch and more than three saved devices need the lifetime unlock.
2. Export and removing the user's own devices are never locked.

### B9. Wake

1. Waking is offered only for families whose protocol spec describes it, and only on the user's action.
2. Some families need the device's hardware address to wake it. That address is learned only from the device itself at pairing, stored with the device, and MUST NOT be logged, shown or exported.
3. Wake traffic stays on the phone's current local network.

### B10. Last-used device

1. Opening a device's remote screen records it as last used.
2. Removing the last-used device clears the record.

## 6. Commands

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `remote.device.add` | name, family, address | device | invalid address, duplicate, not identified, unreachable |
| `remote.device.list` | none | devices | none |
| `remote.device.rename` | device id, name | device | not found, invalid name |
| `remote.device.remove` | device id | none | not found |
| `remote.device.identify` | address | family, proposed name, stable identity | invalid address, unreachable, not identified |
| `remote.discovery.start` | none | stream of found candidates, then finished with a count | local network denied, multicast unavailable, no Wi-Fi |
| `remote.discovery.stop` | none | none | none |
| `remote.connection.open` | device id | stream of connection states | not found |
| `remote.connection.close` | device id | none | not found |
| `remote.key.press` | device id, key | accepted | not connected, unsupported key, rejected, timeout |
| `remote.key.hold` | device id, key | hold started | not connected, unsupported key, rejected |
| `remote.key.release` | device id, key | released | not held |
| `remote.text.send` | device id, text | accepted | not connected, unsupported, no text field, invalid text, rejected, timeout |
| `remote.pairing.begin` | device id | what the user must provide | not found, unsupported |
| `remote.pairing.complete` | device id, secret | ready | wrong secret, control turned off, unreachable |
| `remote.pairing.forget` | device id | none | not found |
| `remote.app.list` | device id | apps (name, launch reference, icon available) | not connected, unsupported |
| `remote.app.launch` | device id, launch reference | launched or requested | not connected, unsupported, failed to launch, busy |
| `remote.input.list` | device id | inputs (name, reference) | not connected, unsupported |
| `remote.input.choose` | device id, input reference | accepted | not connected, unsupported, rejected |
| `remote.device.wake` | device id | stream: waking, ready, or gave up | not found, unsupported, no hardware address |
| `remote.device.last_used` | none | device id or none | none |
| `remote.ircodeset.import` | file bytes | code set with per-code sendability | invalid file, newer version, no sendable codes, no emitter |
| `remote.ir.encode` | code | carrier and pattern | unsupported protocol, pattern too long, carrier out of range |
| `remote.layout.save` | device id, layout | layout | not found, invalid layout |
| `remote.data.export` | none | file bytes | none |
| `remote.data.import` | file bytes | summary of what was added | invalid file, newer version |

## 7. Data

Proposal, human-locked. Only the owner writes migrations and schema locks.

- device: id (UUIDv7), name, family, address, stable identity when known, hardware address for waking when the family needs it (never exported), capabilities learned, last opened time, created and updated times (UTC integers).
- pairing: device id, secret, created time. Kept only in the encrypted database; never exported or logged.
- layout: device id, ordered list of keys shown, version.
- ir_code_set: id, name, device kind, source text, licence text, imported time, file schema version.
- ir_code: id, code set id, key, protocol, address, command, carrier in hertz, raw pattern when the protocol is raw.

Nothing about discovery is stored: candidates exist only for the life of a search.

## 8. Acceptance checks

Run against a simulated device per protocol, written by us from the public documents and served on the loopback address, with fixtures produced by a committed script.

1. A simulated device that answers a search twice yields one candidate.
2. A press sends exactly one message for single-press protocols, and exactly one down and one up for down-and-up protocols.
3. A hold followed by closing the screen produces no further press after the close, and for down-and-up protocols exactly one up.
4. A hold with no release stops sending within the hold cap.
5. Pressing an unsupported key sends nothing and returns "unsupported key".
6. A simulated device with control turned off yields "control turned off", and a closed port yields "unreachable"; the two never coincide.
7. A wrong secret leaves a previously stored secret unchanged.
8. No log line, error message or export file produced in any test contains a pairing secret.
9. Export then import into an empty store yields the same devices, layouts and code sets, and no pairing.
10. An export with a higher `schema_version` than the reader's is refused and changes nothing.
11. Adding a public internet address is refused without any network traffic.
12. Every emitted infrared pattern is shorter than 2 seconds and uses a carrier inside a range the emitter reports.
13. After opening a device and restarting the app, the app opens that device; after removing it, the app opens the device list.
14. No log line or export contains a stored hardware address.

## 9. Open questions for the owner

1. The first schema (section 7) is not yet approved.

Answered by the owner on 2026-12-08: wake from sleep is in the MVP (B9); IPv6 is later; the last-used device opens at launch (B10); the free and paid proposal (B8) stays as written.

## 10. Sources

| Source | URL | Date read |
| --- | --- | --- |
| Brick apps plan, section C (owner-approved) | https://claude.ai/artifact/6DmQF7QGLac4MLbJnsWeMZ | 2026-12-08 |
| Owner decisions recorded with the plan approval | owner interview | 2026-12-08 |
| Owner answers to the first draft's open questions | owner interview, relayed 2026-12-08 | 2026-12-09 |
| Companion specs | `discovery-ssdp-mdns.md`, `protocol-sony-ip.md`, `infrared.md` | 2026-12-08 |
