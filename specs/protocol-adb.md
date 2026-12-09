# Streaming devices over the debugging bridge — behavioural specification

Status: draft, written on 2026-12-09 with the `brick-clean-room-spec` skill by an observer session that wrote no code. It refines milestone M8 of `brick-remote-mvp.md` (W10, B13). Every protocol fact comes from the first-party pages in Sources: the Android Open Source Project's adb developer documents (Apache-2.0, checked on 2026-12-09 through the module's NOTICE and licence marker), Android's public developer pages and Amazon's public Fire TV developer page. No remote app, community protocol note or third-party adb client was read, run or inspected. The module's source code was not read.

MUST, SHOULD and MAY are used as in RFC 2119. Fire TV, Android TV and Google TV appear only as device families in "works with" text. Section 8 lists what the documents leave open; the parts it names MUST NOT be built until it is answered.

## 1. Scope

In: connecting to a device on the local network on which the user has turned on network debugging, the key approval on the device, sending keys, sending text, listing and starting apps, and every failure below.

Out: installing, uninstalling or changing anything on the device, file transfer, port forwarding, root, reading logs or screenshots, any command not listed in B5, USB, devices reached through a computer, and the adb server that runs on a computer (the app is a client that talks to the device directly).

## 2. Principles

1. This route uses a developer setting. The app explains the risk before first use (MVP W10.2) and never hides that the setting is on.
2. The app runs only the fixed commands in B5, built from validated values. No user text is ever placed in a command line except as one quoted text argument checked by B5.3.
3. The phone's key pair is a pairing secret (MVP B6, B13.3).
4. The app talks only to private, link-local or loopback addresses (MVP B1.4).

## 3. Workflows

### W1. Turn on network debugging (user, on the device)

1. Fire TV: in the device's settings, under the device or "My Fire TV" section, open developer options and turn on debugging. The address is shown under the device's network details. The app tells the user this in our own words.
2. Android TV and Google TV on Android 13 or later: turn on developer options, then wireless debugging. Older versions need a computer and a cable to switch the device to network mode, which the app does not support; the compatibility check (MVP W11) says so.

### W2. Connect and approve (legacy network mode, Fire TV)

1. The user enters or picks the device's address. The app connects to port 5555 unless the user gives another port from 5555 to 5585.
2. The device sends a challenge (B2). The first time, the app's key is unknown, so the app sends its public key and the device shows its own approval prompt. The app tells the user to accept it on the TV and to tick the option that remembers this phone.
3. Accepted: the device sends its connection message and becomes ready. Not accepted within 60 seconds, or refused: "not approved on the device", with a retry.

### W3. Pair with a code (wireless debugging, Android 13 or later)

1. Blocked until section 8 item 2 is answered. The flow will be: the device shows a six-digit pairing code with an address and port; the user types them into the app; the app pairs once; later connections use the device's connect service found by discovery.

## 4. Behaviours

### B1. Messages

1. Every message is a 24-byte header of six unsigned 32-bit little-endian words, followed by a payload of the stated length: command, first argument, second argument, payload length, payload checksum, and a check word equal to the command with every bit inverted.
2. The payload checksum is the CRC-32 of the payload.
3. The command words are the four ASCII letters of the command read as a little-endian word: connect `CNXN`, authenticate `AUTH`, open `OPEN`, ready `OKAY`, write `WRTE`, close `CLSE`, and start TLS `STLS`.
4. A header with a wrong check word, a payload whose checksum or length is wrong, or an unknown command MUST close the connection and report "protocol error".
5. A payload MUST NOT exceed the peer's maximum. Before the device's connect message arrives, the app's messages MUST NOT exceed 4096 bytes. The app announces version 0x01000000 and a maximum of 262144 bytes, and MUST refuse any incoming payload larger than its own announced maximum.

### B2. Connecting and authentication

1. The app sends its connect message: version, maximum payload size, and an identity string of the form `host::` followed by a banner of our own that names the app but no user or phone detail.
2. Messages received before the device's connect message, other than authentication, are ignored.
3. When the device sends an authentication challenge (type 1, token), the app answers with a signature (type 2) of the token made with its private key. If the device sends a new challenge, the signature was not accepted; the app then sends its public key (type 3), and the device may ask the user to approve it.
4. The app MUST answer at most one signature per challenge and send its public key at most once per connection attempt.
5. The device's connect message carries its version, maximum payload and an identity string `<kind>:<serial>:<banner>`. A device version or maximum the app does not support closes the connection with "unsupported device". The serial is the device's stable identity (MVP B1.3); it MUST NOT be logged or exported.
6. If the device answers with a start-TLS message, the device uses the wireless debugging service, which needs W3; until section 8 item 2 is answered the app reports "pairing with a code is not supported yet".
7. The signature scheme and the public-key encoding are open (section 8 item 1).

### B3. Streams

1. To run a command, the app opens a stream with a non-zero local id and the service name as payload. The device answers ready (accepted, with its own id) or close (refused).
2. The app MUST NOT write to a stream before ready arrives, and MUST NOT send another write until the next ready.
3. Ids are always relative to the sender. A ready or close for an unknown id is ignored.
4. The app closes each stream when the command's output ends, and never answers a close.
5. Only one command stream per device is open at a time; presses wait in order as in MVP B3.6.

### B4. Services used

1. The only service used is `shell:` followed by one command line from B5. Arguments are separated by spaces; an argument with a space is enclosed in double quotes, and no argument may contain a double quote.
2. The plain shell service returns output but no exit status. Success therefore means the stream opened and closed with no output that B5 treats as an error.

### B5. Commands sent

1. Starting an app: `am start` with a component given as `package/activity` that came from the device's own app list (B6). Nothing else is passed.
2. Keys: open (section 8 item 3). The key codes are the platform's published key event codes; the mapping from our key names (MVP B3.1) is in the table below and MUST be checked against Android's `KeyEvent` reference before release.
3. Text: open (section 8 item 3). When answered, text is limited to MVP B4 and to the characters the command accepts, and any other character is refused with "unsupported character" before anything is sent.
4. Holding a key sends single presses at a fixed interval (MVP B3.4, single-press protocols).

| Our key | Platform key code | Our key | Platform key code |
| --- | --- | --- | --- |
| up | 19 | play-pause | 85 |
| down | 20 | play | 126 |
| left | 21 | pause | 127 |
| right | 22 | stop | 86 |
| select | 23 | rewind | 89 |
| back | 4 | fast forward | 90 |
| home | 3 | previous | 88 |
| menu | 82 | next | 87 |
| volume up | 24 | channel up | 166 |
| volume down | 25 | channel down | 167 |
| mute | 164 | digits 0 to 9 | 7 to 16 |
| power toggle | 26 | red, green, yellow, blue | 183, 184, 185, 186 |
| power off | 223 | info | 165 |
| power on | 224 | input | 178 |
| captions | 175 | | |

### B6. App list

1. The app list comes from the device's package manager list of installed packages, filtered to apps that can be launched from the TV's home screen. How to find each package's launchable activity is open (section 8 item 3); until then the apps sheet is not offered for this family.
2. App names shown are the device's own; when the device gives only a package name, the package name is shown.

### B7. Failures

| Situation | User-visible state or failure |
| --- | --- |
| Connection refused or no answer within 5 seconds | unreachable |
| Connection accepted then closed before the device's connect message, with debugging off | debugging turned off on the device (MVP W10.4) |
| Key not approved within 60 seconds | not approved on the device |
| Device closes a stream on open | rejected |
| Malformed message | protocol error, connection closed |
| Device needs code pairing | pairing with a code is not supported yet |

Telling "debugging turned off" apart from "unreachable" is open (section 8 item 4); until answered, both show as unreachable with a hint that debugging may be off.

## 5. Commands

No new commands. This family uses the MVP's `remote.device.identify`, `remote.pairing.begin`, `remote.pairing.complete`, `remote.pairing.forget`, `remote.connection.open`, `remote.key.press`, `remote.key.hold`, `remote.key.release`, `remote.text.send`, `remote.app.list` and `remote.app.launch`. `remote.pairing.begin` returns "accept the prompt on the TV" for this family.

## 6. Data

Proposal, human-locked: the MVP's `bridge_key` entity. The device row stores the port and the serial as stable identity. Nothing else.

## 7. Acceptance checks

Against a simulated device written by us from these documents, on the loopback address:

1. Every message the app sends has a check word equal to its command inverted and a checksum equal to the CRC-32 of its payload.
2. No message before the device's connect message is larger than 4096 bytes.
3. A message with a wrong check word or checksum closes the connection and reports a protocol error.
4. The app never writes to a stream twice without a ready in between.
5. A device that challenges twice receives exactly one signature and then exactly one public key.
6. No command line sent contains a double quote, and every command line starts with one of the commands in B5.
7. Text with a refused character sends nothing.
8. No log line or export contains the private key, the serial or a pairing code.

## 8. Open questions for the owner

1. Signature scheme and public-key encoding. The protocol document says the host signs the device's token with its private key and may send its public key, but not the algorithm, the padding, the key size or how the public key is encoded. The module's source code is Apache-2.0, so reading it is allowed by the licence allowlist, but the approved decision named only the documentation pages. Allow an observer to read the module's authentication source files for these facts only?
2. Wireless debugging pairing (Android 13 or later TVs). The documents name the discovery services (`_adb-tls-pairing._tcp` for pairing, `_adb-tls-connect._tcp` for connecting, `_adb._tcp` for the legacy mode) and say pairing uses a six-digit code and an RSA 2048-bit certificate, then TLS, but not the pairing exchange. Same question as item 1, for the pairing source files. Until then, Android TV and Google TV are supported only when already in legacy network mode, and Fire TV is the main family.
3. Key, text and app-launch commands. The developer pages document `am start` and the package manager's list, but the pages read do not document the shell tools that inject a key event or type text, or how to find an app's launchable activity. Their usage text is in Apache-2.0 platform source. Allow reading that usage text, or treat keys and text as blocked?
4. Whether a device with debugging off refuses the connection or closes it, and whether the two can be told apart, needs a real device (M8).
5. The `KeyEvent` code values in B5 came from a summary of Android's reference page and MUST be checked against it.

## 9. Sources

| Source | URL | Date read |
| --- | --- | --- |
| AOSP adb module, NOTICE and licence marker (Apache-2.0) | https://android.googlesource.com/platform/packages/modules/adb/+/refs/heads/main/NOTICE | 2026-12-09 |
| AOSP adb developer documents: protocol | https://android.googlesource.com/platform/packages/modules/adb/+/refs/heads/main/docs/dev/protocol.md | 2026-12-09 |
| AOSP adb developer documents: services | https://android.googlesource.com/platform/packages/modules/adb/+/refs/heads/main/docs/dev/services.md | 2026-12-09 |
| AOSP adb developer documents: wireless debugging (first third read in full) | https://android.googlesource.com/platform/packages/modules/adb/+/refs/heads/main/docs/dev/adb_wifi.md | 2026-12-09 |
| Android Debug Bridge, Android developers | https://developer.android.com/tools/adb | 2026-12-09 |
| KeyEvent reference, Android developers | https://developer.android.com/reference/android/view/KeyEvent | 2026-12-09 |
| Connect to Fire TV through ADB, Amazon | https://developer.amazon.com/docs/fire-tv/connecting-adb-to-device.html | 2026-12-09 |
| Brick rival feature audit, decision 5 (approved by the owner) | https://claude.ai/artifact/SSta4n8AnKSvnkefDQsaYP | 2026-12-09 |
