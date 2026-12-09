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
2. The checksum field is not a CRC, whatever the protocol document calls it: it is the sum of the payload's bytes, each taken as an unsigned value from 0 to 255, added into an unsigned 32-bit total (an empty payload gives 0). For allowed payload sizes the total cannot overflow.
2a. Versions: 0x01000000 is the original version, in which every message carries the sum; 0x01000001 and later skip it, and the sender writes 0. Each side uses the lower of its own version and the version in the other side's connect message. Until the device's connect message arrives, the version in use is 0x01000000, so the app's connect and authentication messages always carry the sum.
2b. The app announces 0x01000001. Once the device's connect message gives a version of 0x01000001 or higher, the app writes 0 in the field; if the device gives 0x01000000, the app keeps writing the sum.
2c. The platform never verifies the field on receipt. The app MUST NOT close a connection because of it: it ignores the field on incoming messages, so a device that writes 0, or a sum, is accepted either way.
3. The command words are the four ASCII letters of the command read as a little-endian word: connect `CNXN`, authenticate `AUTH`, open `OPEN`, ready `OKAY`, write `WRTE`, close `CLSE`, and start TLS `STLS`.
4. A header with a wrong check word, a payload length above the maximum in use, or an unknown command MUST close the connection and report "protocol error".
5. A payload MUST NOT exceed the peer's maximum. Before the device's connect message arrives, the app's messages MUST NOT exceed 4096 bytes. The app announces a maximum of 262144 bytes, and MUST refuse any incoming payload larger than its own announced maximum. The maximum in use is the lower of the two announced. The app accepts any device version from 0x01000000 to 0x01FFFFFF.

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
6. If the device answers with a start-TLS message (version 0x01000000), the app answers with its own start-TLS message and runs a TLS 1.3 handshake on the same connection, with no other TLS version. When the device asks for a client certificate, its accepted-issuer list holds one name per key it trusts, each with organisation `AdbKey-0` and a common name of 64 hexadecimal digits: the SHA-256 of that key's DER SubjectPublicKeyInfo (the device writes upper case; the app accepts either case). The app compares each with the SHA-256 of its own key's DER SubjectPublicKeyInfo and, on a match, presents its certificate (B8.1a); otherwise it presents none. All later messages travel inside TLS. A device that closes the connection after TLS has not paired with this phone: "pair with a code first" (W3).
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

Steps in order. Every constant below is from the platform source read with the owner's leave.

1. The app opens a TCP connection to the pairing address and port (connect timeout 10 seconds, small-packet delay off) and runs a TLS 1.3 handshake as the client; no other TLS version is allowed. The device is the server.
1a. The app's certificate, used here and in B2.6: X.509 version 3, serial number 1, valid from now for 315,360,000 seconds (10 years), subject equal to issuer (self-signed) with names of our own, signed with SHA-256 and RSA by the app's key (B2.3a), with the extensions basic constraints (critical, CA true), key usage (critical: certificate signing, CRL signing, digital signature) and a subject key identifier made by hashing. It is made once per key and kept with it.
1b. The app accepts any certificate from the device in this handshake; trust comes from the code, not from TLS.
2. After the handshake, each side exports 64 bytes of keying material with the label `adb-label` given as 10 bytes, that is with its terminating zero byte, and no context. The SPAKE2 password is the code exactly as the user typed it, one byte per ASCII digit, followed by those 64 bytes (70 bytes for a six-digit code). The app accepts only six decimal digits.
3. SPAKE2, as defined by draft-irtf-cfrg-spake2-02 and implemented by the BoringSSL library, with the app in the first role (alice) and the device in the second (bob). The app's own name is `adb pair client` and the device's is `adb pair server`, each passed as 16 bytes including the terminating zero byte. A SPAKE2 message is 32 bytes and the resulting key material is 64 bytes. The implementation MUST produce the same messages and key as BoringSSL's for the same inputs; this is checked with test vectors made by running BoringSSL in a test-only tool, and on a real device.
4. Every message inside TLS has a 6-byte header followed by its payload: version (1 byte, value 1; any other value fails), type (1 byte: 0 for a SPAKE2 message, 1 for peer information; any other value fails), payload length (unsigned 32-bit, big-endian; 0 or more than 16,384 fails). Failures report "protocol error".
5. Exchange 1: the app writes its SPAKE2 message (type 0, 32 bytes), then reads the device's. Neither side waits for the other before writing. A device message longer than 32 bytes fails.
6. Key: HKDF with SHA-256 over the full 64 bytes of SPAKE2 key material, no salt, info `adb pairing_auth aes-128-gcm key` as 32 bytes without a terminating zero, output 16 bytes. That is the AES-128 key for both directions.
7. Encryption: AES-128-GCM with a 16-byte tag appended after the ciphertext and no associated data. The 12-byte nonce is zero except for its first 8 bytes, which hold a 64-bit message counter in little-endian order. The app keeps one counter for sending and one for receiving, each starting at 0 and increased by one after each successful operation.
8. Peer information is exactly 8,192 bytes before encryption (8,208 after): one type byte, then 8,191 data bytes. The app sends type 0 (its public key) with the public-key text of B2.3c (base64 record, space, comment) without the trailing zero byte, then zero bytes to fill. That text MUST be at most 8,190 bytes, so at least one zero byte follows it.
9. Exchange 2: the app writes its encrypted peer information (type 1 header), then reads the device's. The device's must decrypt to exactly 8,192 bytes with type 1 (device id); its data is a zero-terminated text, the device id.
10. A failed decryption, or a connection closed during exchange 2, means the code was wrong: "the code was not accepted".
11. On success the app stores the device id with the device (as its stable identity, MVP B1.3). It is not shown or exported. The device stores the app's key, so later connections need no prompt.

### B9. Finding a paired device

1. Paired devices advertise `_adb-tls-connect._tcp`. The app connects to the instance whose name equals the stored device id, at the address and port that discovery gives, and runs B2 with the TLS start of B2.6.
2. Instances named for an emulator (starting `adb-EMULATOR`) are ignored.
3. If no instance matches, the device shows as unreachable with a hint to turn wireless debugging on. The app never connects to an unpaired instance by itself.

## 5. Commands

No new commands. This family uses the MVP's `remote.device.identify`, `remote.pairing.begin`, `remote.pairing.complete`, `remote.pairing.forget`, `remote.connection.open`, `remote.key.press`, `remote.key.hold`, `remote.key.release`, `remote.text.send`, `remote.app.list` and `remote.app.launch`. `remote.pairing.begin` returns "accept the prompt on the TV" for this family.

## 6. Data

Proposal, human-locked: the MVP's `bridge_key` entity. The device row stores the port and the serial as stable identity. Nothing else.

## 7. Acceptance checks

Against a simulated device written by us from these documents, on the loopback address:

1. Every message the app sends has a check word equal to its command inverted. Its checksum field is the byte sum of its payload while the version in use is 0x01000000, and 0 once the device has announced 0x01000001 or higher.
2. No message before the device's connect message is larger than 4096 bytes.
3. A message with a wrong check word closes the connection and reports a protocol error; a message whose checksum field is 0 or any other value is still accepted.
4. The app never writes to a stream twice without a ready in between.
5. A device that challenges twice receives exactly one signature and then exactly one public key.
6. No command line sent contains a double quote, and every command line starts with one of the commands in B5.
7. Text with a refused character sends nothing.
8. No log line or export contains the private key, the serial or a pairing code.
9. Against test vectors made with BoringSSL in a test-only tool, the app's SPAKE2 messages, shared key, derived AES key and first two encrypted peer-information messages match byte for byte.
10. A pairing peer that sends a header with version 2, type 5 or length 0 makes pairing fail with a protocol error and stores nothing.
11. Peer information from a simulated device that fails to decrypt reports "the code was not accepted" and stores nothing.

## 8. Open questions for the owner

Answered by the owner on 2026-12-09: the observer may read Apache-2.0 platform source for facts the documents leave out. B2.3, B2.6, B5, B6 and B8 come from that reading.

Still to check on a real device in M8, none of which blocks building:

1. Whether a device with debugging off refuses the connection or closes it, and whether the two can be told apart.
2. That the SPAKE2 implementation chosen matches BoringSSL's (B8.3). BoringSSL is Apache-2.0, so a test-only tool may link it to make test vectors. If no allowed-licence Rust implementation matches, code pairing waits and legacy mode still works.
3. That the device's connect-service instance name equals the device id it sent in pairing (B9.1); the platform's host code matches them exactly, but the device side was not read.
4a. That the device does not check the names in the app's certificate (B8.1a); the platform accepts any peer certificate during pairing.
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
| BoringSSL, curve25519.h (Apache-2.0): SPAKE2 sizes | https://boringssl.googlesource.com/boringssl/+/refs/heads/main/include/openssl/curve25519.h | 2026-12-09 |
| AOSP source: checksum, versions, discovery, certificate issuer list | `adb.h`, `adb.cpp`, `transport.h`, `transport.cpp`, `types.h`, `adb_mdns.h`, `client/transport_mdns.cpp`, `daemon/auth.cpp`, `tls/adb_ca_list.cpp`, `crypto/x509_generator.cpp`, `proto/pairing.proto`, `pairing_auth/include/adb/pairing/aes_128_gcm.h`, `pairing_connection/pairing_server.cpp`, `client/adb_wifi.cpp` under https://android.googlesource.com/platform/packages/modules/adb/+/refs/heads/main/ | 2026-12-09 |
| AOSP source: code pairing and TLS | https://android.googlesource.com/platform/packages/modules/adb/+/refs/heads/main/pairing_auth/pairing_auth.cpp, `pairing_auth/aes_128_gcm.cpp`, `pairing_connection/pairing_connection.cpp`, `tls/tls_connection.cpp` | 2026-12-09 |
| AOSP source: input and package shell commands | https://android.googlesource.com/platform/frameworks/base/+/refs/heads/main/services/core/java/com/android/server/input/InputShellCommand.java, `services/core/java/com/android/server/pm/PackageManagerShellCommand.java` | 2026-12-09 |
