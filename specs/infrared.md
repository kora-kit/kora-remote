# Infrared sending — behavioural specification

Status: draft, updated on 2026-12-09 with the owner's answers to the first draft's open questions, and again on 2026-12-09 with the owner's approval of audit decision 8 (number-code import now, a vetted CC0 code subset after a licence check, other foreign formats stay blocked). Written on 2026-12-08 with the `brick-clean-room-spec` skill by an observer session that wrote no code. Platform behaviour comes from Android's public API reference; encodings come from the public component maker's description listed in Sources. No infrared code database, remote app, community protocol list or GPL, LGPL or AGPL infrared software was read, run or inspected, and none may be used to write or test this feature.

MUST, SHOULD and MAY are used as in RFC 2119. This spec refines W5 and the `remote.ircodeset.import` and `remote.ir.encode` commands of `brick-remote-mvp.md`.

## 1. Scope

In: detecting an emitter, importing code sets the user provides in our own open format, turning a code into a carrier frequency and a mark and space pattern, checking it against the emitter, sending it, and holding a key.

Also in, added on 2026-12-09 for milestone M5:

- Number-code import: codes written in the widely published Pronto hex form, inside our own file format (B2.2) or pasted one key at a time (W4). The format's rules are in B8, written on 2026-12-09 from public, non-copyleft descriptions (section 8).
- A bundled code subset: a small set of code sets released under CC0, each checked file by file (section 8). It replaces plan decision 12's "no bundled database" for these files only. The check on 2026-12-09 found no library that passes, so nothing is bundled until the owner answers section 8 item 2.
- A code finder that walks the user through the bundled sets for a device kind with test presses (W3). It exists only once the bundled subset does.

Out: learning codes from a remote (phones have no receiver), a downloaded or full-size code database, codes for air conditioners, file formats with no non-copyleft public description (including the file format of a widely sold infrared and radio multitool, which stays blocked), other foreign file formats, encodings other than those below (Sony's own infrared format and RC-6 wait for a public first-party description; devices that use them work through raw codes until then), and iPhones, which have no emitter.

## 2. Principles

1. Infrared has no acknowledgement. "Sent" means the platform finished transmitting, never that the device obeyed. The UI MUST NOT suggest otherwise.
2. The user owns the codes. Every imported set keeps the source and licence the user gives, and travels in exports.
3. Imports are untrusted files: size, count and every number are bounded before use.
4. No pattern the emitter would refuse is ever passed to it: limits are checked first and reported as typed failures.

## 3. Workflows

### W1. Set up

1. The infrared option appears only when the phone reports an infrared emitter. On phones without one, and on iOS, it is not shown at all.
2. The user imports a code-set file from files. The app validates it (B2) and shows how many codes it can send on this phone, and which keys it cannot send and why.
3. The app offers a test press: the user picks a key, the app sends it once, and asks whether the device responded. A "no" keeps the user in setup with the option to try another key or import another file; it never deletes the file.
4. The user names the device and saves it. The remote screen shows keys that have a sendable code.

### W2. Press and hold

1. A tap sends one frame for the key (B4).
2. Holding sends the key's repeat form while held (B5) and stops at release, at the hold cap, or when the screen closes.

### W3. Find codes (M5, once the bundled subset exists)

1. Offered in setup when the phone has an emitter and the bundled subset has sets for the chosen device kind.
2. The app proposes the bundled sets for that kind, one at a time, in a fixed order. For each, the user sends a test press of power or volume and says whether the device responded.
3. "Yes" proposes the set; the user can test more keys, then save the device with that set. "No" moves to the next set. The user may stop at any time; nothing is saved until they save.
4. When every set has been tried, the app says no bundled set matched and offers import (W1) and number-code entry (W4).
5. A bundled set keeps its source and licence, shown on the device's details. Bundled sets are not copied into exports; an export refers to them by their bundled id and version, and import restores the link when the same set is bundled.

### W4. Enter number codes (M5)

1. In setup or on an infrared device's details, the user can paste one number code for one key.
2. The app checks it (B8) and shows whether this phone can send it (B3). An invalid code is refused with the first problem; nothing is stored.
3. Pasted codes form the user's own code set for that device, with source "entered by the user" unless the user writes another source and licence.

Failures: no emitter (option hidden), file invalid or too large, file from a newer version, no sendable codes, carrier out of the emitter's range, pattern too long, emitter busy or failed.

## 4. Behaviours

### B1. Emitter

1. The app checks for the consumer infrared system feature and that the emitter reports itself present. Both must hold.
2. The app reads the emitter's carrier frequency ranges (inclusive). If the platform returns no ranges, every code is treated as not sendable and the user sees "emitter not available".
3. Sending passes a carrier in hertz and a list of alternating on and off durations in microseconds, beginning with on. The platform transmits synchronously and transmits only patterns shorter than 2 seconds.
4. Sends run off the UI thread and one at a time per phone.
5. The app declares the transmit permission and marks the infrared feature as not required, so the app installs on phones without an emitter.

### B2. Code-set file

1. A code set is a UTF-8 JSON file of at most 1 MiB with:
   - `format`: `brick-remote-ircodes`
   - `schema_version`: integer, starting at 1
   - `name`: 1 to 60 characters
   - `device_kind`: one of tv, projector, sound, set-top, media-player, other
   - `source`: free text up to 500 characters saying where the codes came from
   - `licence`: free text up to 200 characters
   - `codes`: 1 to 256 entries
2. Each code has `key` (one of the MVP key names, B3.1), `protocol`, and the fields that protocol needs:
   - `nec`: `address` 0 to 255, `command` 0 to 255
   - `nec-extended`: `address` 0 to 65535, `command` 0 to 255
   - `rc5`: `address` 0 to 31, `command` 0 to 127
   - `raw`: `carrier_hz` 20000 to 60000 and `pattern`, 1 to 512 positive integers in microseconds, each at most 100000, starting with on, with a total under 2 seconds
   - `pronto` (added 2026-12-09): `pronto`, a string of four-hex-digit words separated by single spaces, at most 516 words, read as in B8. Its result must meet the `raw` limits above
   A file that uses `pronto` is still `schema_version` 1, since no release has shipped the format without it.
3. A key may appear once per set. Unknown keys, unknown protocols, out-of-range numbers or extra fields MUST make the whole file fail with a message naming the first problem; nothing is imported from a failed file.
4. A file with a higher `schema_version` than the app knows is refused with a message naming that version.
5. The same file imported twice is one code set; the second import is reported as already present.

### B3. Sendability

1. A code is sendable when its carrier lies inside one of the emitter's ranges and its pattern, including any lead-in, totals less than 2 seconds.
2. Unsendable codes are kept, shown as unavailable with their reason, and pressing their key sends nothing and returns the reason as a typed failure.

### B4. Encodings

All durations are in microseconds. Each encoder MUST produce a pattern whose decoding (B6) gives back the same protocol, address and command. The figures below are from the component maker's public description in Sources and MUST be checked against it before release.

**NEC, standard and extended**

1. Carrier 38 kHz.
2. A frame is: a leader of 9000 on and 4500 off; 32 data bits; a final 560 on.
3. Each bit is 560 on, then 560 off for a 0 or 1690 off for a 1.
4. Data bits are sent least significant bit first, in this order: address, then the bitwise inverse of the address, then command, then the inverse of the command. In the extended form, the 16-bit address takes the place of the address and its inverse, low byte first.
5. The repeat form, sent while a key is held, is 9000 on, 2250 off, 560 on.
6. Frames and repeat forms start 108 milliseconds apart.

**RC-5**

1. Carrier 36 kHz.
2. A frame is 14 bits, each 1778 long and split into two halves of 889, sent most significant first: two start bits, one toggle bit, 5 address bits, 6 command bits.
3. Bits are bi-phase: a 1 is off then on within its bit time, a 0 is on then off. The pattern therefore starts at the first on half; leading off time is not sent, and adjacent halves of the same level merge into one duration.
4. Commands 64 to 127 are sent by inverting the second start bit and sending the lower six bits as the command.
5. The toggle bit flips for each new press and stays the same for every frame sent during one hold.
6. While a key is held, the whole frame is resent with frames starting 113778 apart.

**Raw**

1. The pattern and carrier are sent as given. A raw code has no repeat form: holding resends the whole pattern with a gap of at least 40 milliseconds of silence between the end of one and the start of the next.

### B5. Hold

1. A hold sends one frame, then the protocol's repeat form at the protocol's interval, until release or the hold cap of MVP B3.5.
2. Each call to the platform carries less than 2 seconds of pattern. Longer holds are a series of calls, each starting on the protocol's interval.
3. After release, no further call is started. A call already under way finishes, since the platform cannot stop it.

### B6. Decoding, for tests only

1. A decoder turns a pattern and carrier back into protocol, address and command, allowing each duration to differ from the nominal value by up to 25 percent.
2. It exists so that tests can check encoders as relations. The app never receives infrared, and the decoder is not reachable from the UI.

### B7. Bundled subset

1. Every bundled file is listed in `ATTRIBUTION.md` with path, author, source, version and licence in the commit that adds it, and every licence is CC0 (rules 13 and 66).
2. Bundled sets are read-only. The user can copy one into their own set and edit the copy.
3. Bundled sets carry a bundled id and a version. A newer app version may update a bundled set; a device keeps using it unless the new version drops a key the device's layout shows, in which case the device keeps the older copy.
4. Our own sets (owner decision, 2026-12-09). The bundled subset is written by us and released as CC0 under the project's name. A code enters it only when a device maker states its protocol, address and command in a document the maker hosts itself; community databases, other apps and remote-control forums are never used. Each code records the maker document's title, URL and the date it was read.
5. A set whose codes have not yet worked on a real device is marked unverified. The code finder (W3) offers verified sets first. A set is marked verified only after a test press on a real device of that maker, recorded in the commit that changes the mark.
6. The source documents' prose is never copied; only the code values and key meanings are restated.

### B7a. First bundled sets

Codes as the makers' documents state them, read on 2026-12-09. Device kind and protocol use B2's names. All are unverified.

**Set `projector-set-1`, projector, `nec`, address 0x32.** Source: Optoma W501 user manual, IR code section, hosted by the maker (Sources). The document gives the customer code as `32CD`, read here as address 0x32 followed by its inverse, and lists each key's code as one byte, used here as the NEC command.

| Key | Command | Key | Command |
| --- | --- | --- | --- |
| power toggle | 0x81 | volume up | 0x8C |
| power on | 0x80 | volume down | 0x8F |
| power off | 0x82 | menu | 0x88 |
| up | 0xC6 | input | 0xC3 |
| down | 0xC7 | digits 1 to 9 | 0x87, 0x88, 0x89, 0x86, 0x8B, 0x8A, 0x83, 0x8E, 0x8D |
| left | 0xC8 | | |
| right | 0xC9 | | |
| select | 0xC5 | | |

The document marks part of the table as meant for a user-defined remote; which rows that covers is unclear, so the whole set stays unverified until tested. Digit keys share codes with other functions on the maker's remote, so digits are offered only when the user asks for them.

**Pending, not bundled: an LG display set.** The maker's signage manual (Sources) lists key commands, including power on 0xC4, power off 0xC5, input 0x0B, digits 0 to 9 as 0x10 to 0x19, mute 0x09, menu 0x43, up 0x40, down 0x41, right 0x06, left 0x07, select 0x44, back 0x28, home 0x7C, red 0x72, green 0x71, yellow 0x63 and blue 0x61, but states neither protocol nor address. It is bundled only once a maker-hosted document gives both.

Device makers' names appear here only to identify the source document; the set's id and the user-visible name use our own words ("projector set 1"), with the maker shown only as "works with" text.

### B8. Number codes

Written on 2026-12-09 from two public descriptions of the form (Sources); neither is copyleft source code, and no code from them was used.

1. A number code is a list of 16-bit words, each written as exactly four hexadecimal digits, separated by single spaces. Leading and trailing spaces are ignored; anything else fails with "invalid code" and the position of the first bad word.
2. Word 0 is the kind. Word 1 is the carrier divider. Word 2 is the number of on and off pairs in the once part, word 3 the number in the repeat part. Pairs follow, once part first, each as an on count then an off count.
3. Accepted kinds:
   - `0000`, a modulated raw code: accepted.
   - `5000`, the short form of RC-5: words 1 to 3 are `0000 0000 0001`, word 4 is the address (0 to 31) and word 5 the command (0 to 127). It becomes an `rc5` code (B2.2, B4 RC-5) and follows its sendability rules.
   - `0100` (unmodulated), `5001`, `6000`, `6001` and every other kind fail with "unsupported protocol", since the emitter needs a carrier and the other encodings have no first-party description yet.
4. For kind `0000`: the carrier in hertz is 4,145,146 divided by word 1, rounded to the nearest hertz. Word 1 MUST be non-zero. Each on or off count is a number of carrier periods; its duration in microseconds is the count times word 1 times 0.241246, rounded to the nearest microsecond. Every count MUST be non-zero.
5. The number of words MUST equal 4 plus twice the sum of words 2 and 3, and words 2 and 3 MUST each be at most 256 and not both zero. A code has at most 516 words.
6. Press: the once part is sent. If the once part is empty, the repeat part is sent once.
7. Hold: the once part is sent, then the repeat part repeatedly, each repeat starting when the previous one ends, until release or the hold cap (B5). If the repeat part is empty, holding behaves like a `raw` code (B4 Raw).
8. The result of each send MUST meet the `raw` limits of B2.2 (carrier 20,000 to 60,000 hertz, at most 512 durations, total under 2 seconds) and the emitter's ranges (B3); otherwise the code is kept and shown as unsendable with its reason.
9. Both descriptions give the time base as a measured value (about 0.241246 microseconds); B6's 25 percent tolerance covers the rounding.

## 5. Commands

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `remote.ircodeset.import` | file bytes | code set, with each code's sendability and reason | no emitter, invalid file (first problem), too large, newer version, no sendable codes, already present |
| `remote.ir.encode` | code | carrier in hertz, pattern | unsupported protocol, pattern too long, carrier out of range |
| `remote.ir.pronto_parse` | text | code, with sendability and reason | invalid code (first problem), unsupported protocol, no emitter |
| `remote.ircodeset.candidates` | device kind | bundled code sets to try, in order | no emitter, none for this kind |

Sending goes through the MVP's `remote.key.press`, `remote.key.hold` and `remote.key.release` for an infrared device; their "accepted" means transmitted.

## 6. Data

Proposal, human-locked: the `ir_code_set` and `ir_code` entities of the MVP spec. The device row of an infrared device references its code set. Emitter ranges are read from the phone each time and not stored.

## 7. Acceptance checks

Run against a simulated emitter that records each call and reports ranges set by the test.

1. For every NEC, extended NEC and RC-5 address and command in range, encoding then decoding returns the same protocol, address and command.
2. Every pattern the encoders produce starts with on, has only positive durations, and totals less than 2 seconds.
3. No call reaches the emitter with a carrier outside the ranges it reported or a pattern of 2 seconds or more.
4. Two separate presses of an RC-5 key carry different toggle bits; the frames within one hold carry the same toggle bit.
5. An NEC hold produces one full frame followed only by repeat forms, and nothing after release.
6. A file with one invalid code imports nothing and names the problem.
7. A file larger than the size limit is refused before it is parsed.
8. Export then import of a code set returns the same codes, source and licence.
9. On a phone that reports no emitter, the infrared option is absent and the import command returns "no emitter".
10. A test press during setup sends exactly one frame and stores nothing until the user saves.
11. A number code and the `raw` code it converts to produce the same carrier and pattern, within the B6 tolerance.
12. A pasted number code with one bad word stores nothing and names the problem.
13. The code finder never proposes a set whose codes this phone cannot send, and stopping it stores nothing.
14. Every bundled file has a CC0 entry in `ATTRIBUTION.md`.

## 8. Open questions for the owner

1. The NEC and RC-5 figures in B4 still need checking against the Vishay document, which this session could not open.
2. Bundled subset, checked on 2026-12-09: no public code library passes a file-by-file CC0 check. The largest library that states CC0 covers only contributions after a certain commit, does not say where codes came from, and stores codes in a format whose only public description lives in a GPL-3.0 project, so a file's CC0 status cannot be proven. The most widely used other library has its own licence with notice, permission and free-copy conditions, which is not on the allowlist. Others found state no licence. Answered by the owner on 2026-12-09: we build our own CC0 sets from makers' published codes (B7.4 to B7.6). W3 and B7 are unblocked with the first set in B7a. Few maker documents state protocol and address together, so the set will grow slowly; each new maker document is a spec change.
3. Number codes, checked on 2026-12-09: two public descriptions were found and read (Sources). One page states no licence; the other is "all rights reserved". Both are prose descriptions, not code, and B8 restates the format in our own words, so the owner's condition (a public, non-copyleft description) is met. B8 and W4 are unblocked. Kinds other than those in B8.3 stay unsupported.

Answered by the owner on 2026-12-08: setup offers a test press (W1.3); Sony's infrared format and RC-6 wait for a public first-party source, with raw codes until then; no archived or unofficial sources. Changed by the owner on 2026-12-09: number-code (Pronto hex) import is allowed now, from a public non-copyleft description (B8), and a vetted CC0 subset may be bundled after its licence check.

## 9. Sources

| Source | URL | Date read |
| --- | --- | --- |
| Android API reference, ConsumerIrManager | https://developer.android.com/reference/android/hardware/ConsumerIrManager | 2026-12-08 |
| Vishay Semiconductors, Data Formats for IR Remote Control, document 80071 | https://www.vishay.com/docs/80071/dataform.pdf | located 2026-12-08; the PDF could not be opened from this session, so every figure in B4 MUST be checked against it by the implementer before release |
| Brick apps plan, section C (decision 12: no bundled database) | https://claude.ai/artifact/6DmQF7QGLac4MLbJnsWeMZ | 2026-12-08 |
| Owner answers to the first draft's open questions | owner interview, relayed 2026-12-08 | 2026-12-09 |
| Brick rival feature audit, decision 8 (approved by the owner) | https://claude.ai/artifact/SSta4n8AnKSvnkefDQsaYP | 2026-12-09 |
| JP1 Remotes wiki, Pronto IR Formats (no licence stated) | https://hifi-remote.com/wiki/index.php/Pronto_IR_Formats | 2026-12-09 |
| Barry Gordon, Pronto IR format, Remote Central (all rights reserved; facts only restated) | https://www.remotecentral.com/features/irdisp1.htm | 2026-12-09 |
| Optoma, W501 user manual, IR code section (maker-hosted) | https://www.optoma.co.uk/uploads/manuals/W501-M-en-GB.pdf | 2026-12-09 |
| LG, digital signage owner's manual, IR codes section (maker-hosted) | https://www.lg.com/us/support/products/documents/English(US).pdf | 2026-12-09 |
| Licence pages checked for the bundled subset, not used for codes | https://github.com/UberGuidoZ/Flipper-IRDB and https://github.com/probonopd/irdb | 2026-12-09 |
