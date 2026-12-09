# Streaming devices over the debugging bridge — behavioural specification

Status: draft, written on 2026-12-09 with the `brick-clean-room-spec` skill by an observer session that wrote no code, and completed the same day after the owner allowed reading the Apache-2.0 platform source for the facts the documents leave out. It refines milestone M8 of `brick-remote-mvp.md` (W10, B13). Every protocol fact comes from the first-party pages in Sources: the Android Open Source Project's adb developer documents (Apache-2.0, checked on 2026-12-09 through the module's NOTICE and licence marker), Android's public developer pages and Amazon's public Fire TV developer page. No remote app, community protocol note or third-party adb client was read, run or inspected. With the owner's leave (2026-12-09), the Apache-2.0 platform source files listed in Sources were read for wire facts only; no code from them is to be copied, and the implementer works from this spec.

MUST, SHOULD and MAY are used as in RFC 2119. Fire TV, Android TV and Google TV appear only as device families in "works with" text. Section 8 lists what must still be checked on a real device.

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

1. On the device the user opens wireless debugging and chooses to pair with a code. The device shows a six-digit code, its address and a pairing port.
2. The app finds the device's pairing service by discovery (`_adb-tls-pairing._tcp`) or the user types the address and port, then the user types the code.
3. The app pairs (B8). Success: the device now knows the app's key. Wrong code: "the code was not accepted", and the user can retry with a new code.
4. Later connections use the device's connect service (`_adb-tls-connect._tcp`, found by discovery each time, since its port changes) and the TLS start of B2.6. No approval prompt appears on the TV after pairing.

## 4. Behaviours

### B1. Messages

1. Every message is a 24-byte header of six unsigned 32-bit little-endian words, followed by a payload of the stated length: command, first argument, second argument, payload length, payload checksum, and a check word equal to the command with every bit inverted.
2. The payload checksum is the CRC-32 of the payload. The app always sends a correct checksum. Newer devices may send zero in this field; the app checks incoming checksums only when the field is not zero.
3. The command words are the four ASCII letters of the command read as a little-endian word: connect `CNXN`, authenticate `AUTH`, open `OPEN`, ready `OKAY`, write `WRTE`, close `CLSE`, and start TLS `STLS`.
4. A header with a wrong check word, a payload whose checksum or length is wrong, or an unknown command MUST close the connection and report "protocol error".
5. A payload MUST NOT exceed the peer's maximum. Before the device's connect message arrives, the app's messages MUST NOT exceed 4096 bytes. The app announces version 0x01000000 and a maximum of 262144 bytes, and MUST refuse any incoming payload larger than its own announced maximum. A device MAY announce a higher version (for example 0x01000001); the app accepts any version from 0x01000000 to 0x01FFFFFF.

### B2. Connecting and authentication

1. The app sends its connect message: version, maximum payload size, and the identity string `host::` with nothing after it. The app advertises no optional features, so the device uses only the plain services of B4.
2. Messages received before the device's connect message, other than authentication, are ignored.
3. When the device sends an authentication challenge (type 1, token), the app answers with a signature (type 2) of the token made with its private key. If the device sends a new challenge, the signature was not accepted; the app then sends its public key (type 3), and the device may ask the user to approve it.
3a. The key pair is RSA with a 2048-bit modulus and public exponent 65537, generated on the phone.
3b. The token MUST be exactly 20 bytes; any other length closes the connection with "protocol error". The signature is RSASSA-PKCS1-v1_5 over the 20 token bytes taken as a SHA-1 digest value: the token is not hashed again, and the DigestInfo prefix for SHA-1 is applied. The signature is 256 bytes.
3c. The public-key payload is: the base64 encoding (standard alphabet, with padding) of the 524-byte key record below, then one space, then a comment, then one zero byte. The comment is `brick@remote`, never the user's or phone's name.
3d. The key record is little-endian with no padding: a 32-bit word count of the modulus (64); a 32-bit value n0inv, equal to the negative of the inverse of the modulus modulo 2^32; the modulus as 256 bytes, least significant byte first; R squared modulo the modulus, where R is 2^2048, as 256 bytes, least significant byte first; and the 32-bit public exponent.
4. The app MUST answer at most one signature per challenge and send its public key at most once per connection attempt.
5. The device's connect message carries its version, maximum payload and an identity string `<kind>:<serial>:<banner>`. A device version or maximum the app does not support closes the connection with "unsupported device". The serial is the device's stable identity (MVP B1.3); it MUST NOT be logged or exported.
6. If the device answers with a start-TLS message (version 0x01000000), the app answers with its own start-TLS message and runs a TLS 1.3 handshake on the same connection, with no other TLS version. When the device asks for a client certificate and its accepted-issuer list names the SHA-256 fingerprint of the app's public key, the app presents a self-signed X.509 certificate made from its RSA key; otherwise it presents none. All later messages travel inside TLS. A device that closes the connection after TLS has not paired with this phone: "pair with a code first" (W3).
7. The app accepts the device's TLS certificate without a chain, as the platform does, and SHOULD remember its fingerprint per device, warning the user if it changes.

### B3. Streams

1. To run a command, the app opens a stream with a non-zero local id and the service name as payload. The device answers ready (accepted, with its own id) or close (refused).
2. The app MUST NOT write to a stream before ready arrives, and MUST NOT send another write until the next ready.
3. Ids are always relative to the sender. A ready or close for an unknown id is ignored.
4. The app closes each stream when the command's output ends, and never answers a close.
5. Only one command stream per device is open at a time; presses wait in order as in MVP B3.6.

### B4. Services used

1. The only service used is `shell:` followed by one command line from B5, which the device runs with its shell. Arguments are separated by spaces.
2. The plain shell service returns output but no exit status. For keys and text, success means the stream opened and closed with no output; any output is "rejected". For lists, the output is parsed as B6 says.

### B5. Commands sent

1. Starting an app: `am start` with a component given as `package/activity` that came from the device's own app list (B6). Nothing else is passed.
2. Keys: `input keyevent <code>`, one key code per press, from the table below. The codes are the platform's published key event codes and MUST be checked against Android's `KeyEvent` reference before release.
3. Text: `input text '<text>'`. The text is limited to MVP B4, then further to printable ASCII (codes 32 to 126) without the single quote and the percent sign, because the command turns the two characters `%s` into a space and the shell gives the single quote meaning. Each space is written as `%s`. Any other character, including line breaks, is refused with "unsupported character" before anything is sent. Text longer than 200 characters is sent as several commands in order.
4. Holding a key sends single presses at a fixed interval (MVP B3.4, single-press protocols).
5. App launch: `am start -a android.intent.action.MAIN -n <package>/<activity>`, with the component from B6.
6. No other command is ever sent, and every value placed in a command line has been checked against the character set of its kind: key codes are decimal numbers from the table, components match `[A-Za-z0-9_.]+/[A-Za-z0-9_.$]+`.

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

1. The app list comes from `cmd package query-activities --components -a android.intent.action.MAIN -c android.intent.category.LEANBACK_LAUNCHER`, which prints one component per line (`package/activity`) for each app the TV's home screen can start. Lines that do not match the component pattern of B5.6 are ignored. At most 500 apps are kept.
2. If the device answers that the command is unknown (older systems), the apps sheet is not offered for that device; keys and text still work.
3. The shell gives package names, not app titles. The app shows the package name, with a name the user may set per app; it never guesses titles.

### B7. Failures

| Situation | User-visible state or failure |
| --- | --- |
| Connection refused or no answer within 5 seconds | unreachable |
| Connection accepted then closed before the device's connect message, with debugging off | debugging turned off on the device (MVP W10.4) |
| Key not approved within 60 seconds | not approved on the device |
| Device closes a stream on open | rejected |
| Malformed message | protocol error, connection closed |

| Pairing code wrong | the code was not accepted |
| TLS device without pairing | pair with a code first |
| Text with a character outside B5.3 | unsupported character, nothing sent |

Telling "debugging turned off" apart from "unreachable" needs a real device (section 8 item 1); until then both show as unreachable with a hint that debugging may be off.

### B8. Pairing with a code

1. The app opens a TCP connection to the pairing port and runs a TLS 1.3 handshake. Both sides present a self-signed certificate; the app presents one made from its RSA key and accepts the device's without a chain.
2. Both sides export 64 bytes of keying material from the TLS session with the label `adb-label` and no context. The password is the six code digits as ASCII bytes followed by those 64 bytes.
3. Both sides run SPAKE2 with that password: the app in the first role with the identity `adb pair client`, the device in the second with `adb pair server`, each identity including one trailing zero byte (16 bytes). The platform uses the SPAKE2 of the BoringSSL library, which works over the Edwards25519 group; the implementation MUST interoperate with it, which is checked against a real device.
4. Messages inside TLS have a 6-byte header: version (1 byte, value 1), type (1 byte: 0 for the SPAKE2 message, 1 for peer information), and payload length (32-bit big-endian). A length of 0 or above 16384, or another version, fails with "protocol error".
5. Each side sends its SPAKE2 message, then reads the other's. From the shared key both derive a 16-byte key with HKDF-SHA256, no salt, and the info text `adb pairing_auth aes-128-gcm key`.
6. Each side then sends its peer information encrypted with AES-128-GCM under that key, with a 16-byte tag, no associated data, and a 12-byte nonce that is all zero apart from a per-direction counter in its first bytes, starting at 0 and increasing by one after each message. Peer information is 8192 bytes: a type byte (0 for an RSA public key, 1 for a device id) and 8191 data bytes. The app sends type 0 with its public-key text of B2.3c (without the trailing zero byte) followed by zero bytes. The device sends type 1 with its id.
7. A failed decryption means the code was wrong: "the code was not accepted". The device id is not shown or exported.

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

Answered by the owner on 2026-12-09: the observer may read Apache-2.0 platform source for facts the documents leave out. B2.3, B2.6, B5, B6 and B8 come from that reading.

Still to check on a real device in M8, none of which blocks building:

1. Whether a device with debugging off refuses the connection or closes it, and whether the two can be told apart.
2. That the SPAKE2 implementation chosen interoperates with the device (B8.3); the platform's group was inferred from the library it uses, not read in a pairing file. If no allowed-licence Rust crate interoperates, code pairing waits and legacy mode still works.
3. The peer-information content of B8.6 was not stated in the files read; check that the device accepts it.
4. The `KeyEvent` code values in B5 came from a summary of Android's reference page and MUST be checked against it.
5. That the home-screen category of B6.1 lists Fire TV apps; if it does not, also query the general launcher category.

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
| AOSP source, Apache-2.0, read with the owner's leave: public-key record | https://android.googlesource.com/platform/system/core/+/refs/heads/main/libcrypto_utils/android_pubkey.cpp | 2026-12-09 |
| AOSP source: client authentication, key creation, constants | https://android.googlesource.com/platform/packages/modules/adb/+/refs/heads/main/client/auth.cpp, `crypto/rsa_2048_key.cpp`, `adb_auth.h`, `adb.h`, `adb.cpp` | 2026-12-09 |
| AOSP source: code pairing and TLS | https://android.googlesource.com/platform/packages/modules/adb/+/refs/heads/main/pairing_auth/pairing_auth.cpp, `pairing_auth/aes_128_gcm.cpp`, `pairing_connection/pairing_connection.cpp`, `tls/tls_connection.cpp` | 2026-12-09 |
| AOSP source: input and package shell commands | https://android.googlesource.com/platform/frameworks/base/+/refs/heads/main/services/core/java/com/android/server/input/InputShellCommand.java, `services/core/java/com/android/server/pm/PackageManagerShellCommand.java` | 2026-12-09 |
