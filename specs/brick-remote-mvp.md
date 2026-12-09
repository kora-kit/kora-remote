# Brick Remote MVP — behavioural specification

Status: draft, updated on 2026-12-09 with the owner's answers to the first draft's open questions, and again on 2026-12-09 with the eight owner-approved decisions of the feature audit (added features in milestone order, new milestone M8), and the owner's ruling of the same day that everything is free for now. Written on 2026-12-08 with the `brick-clean-room-spec` skill by an observer session that wrote no code. It describes behaviour only: no code, no algorithm taken from another implementation, and no wording, artwork, key maps or names from another product. No remote-control app was installed, operated, unpacked or inspected to write it. The feature audit read only public store listings, help pages and reviews, as the owner allowed on 2026-12-09; no product names from it appear here. Device protocols come only from the first-party documents and standards listed in Sources.

MUST, SHOULD and MAY are used as in RFC 2119.

This is the umbrella spec. Detailed behaviour lives in companion specs, which win where they are more specific:

| Spec | Covers |
| --- | --- |
| `discovery-ssdp-mdns.md` | Finding devices on the local network, answer parsing, de-duplication, timeouts, permissions |
| `protocol-sony-ip.md` | Sony BRAVIA control over IP, from Sony's public pages only |
| `infrared.md` | Infrared code sets, encodings, timing limits, sending on Android, number-code import, the bundled code subset and the code finder |
| `protocol-adb.md` | Fire TV, Android TV and Google TV over the debugging bridge (M8) |

A companion spec still to be written in M0 from first-party public documents only: `wake-on-lan.md`, for waking families other than Sony (Sony's waking is in `protocol-sony-ip.md` B7). Until a companion spec exists, its feature MUST NOT be implemented, and parts a spec marks as open MUST NOT be built.

There is no Roku spec. Roku support waits for the owner's ruling on Roku's wording about third-party control. Samsung, Vizio, Hisense's own system, newer Philips sets and Panasonic stay blocked because their remote-control protocols have no first-party public documentation; infrared on Android is their fallback. Samsung's documented route needs the maker's cloud and stays out (principle 1). Android TV, Google TV and Fire TV are blocked for their usual remote protocols, but come in at M8 through the debugging bridge their makers document publicly (B13). LG webOS is milestone M7 with its own spec.

## 1. Scope

In scope: saved devices, adding a device by address, finding devices on the local network, pairing with a secret the user sets on the device, sending keys (power, volume, direction pad, select, back, home, media, digits, colour keys), sending text, listing and starting apps where the protocol offers it, sending infrared from codes the user imports on Android phones with an emitter, and export and import of the user's data.

Also in scope, added on 2026-12-09 and placed by milestone in section 1a: input switching, a touchpad, a number pad with channel keys, automatic reconnection, custom layouts, waking over the local network, number-code (Pronto hex) infrared import, a small bundled infrared code subset with a code finder, home-screen, lock-screen and quick-settings controls, and Fire TV, Android TV and Google TV control through the debugging bridge.

Later, after 1.0 and each with its own spec: voice search recognised on the phone only, and sending the phone's own photos and videos to media renderers on the local network that follow the public UPnP standard.

Out of scope: accounts, ads, cloud sync, any cloud service of a device maker, cloud speech recognition, screen mirroring, listening to the TV's sound through the phone, waking a device over the internet, macros, a watch app for 1.0, learning infrared codes, infrared for air conditioners, a downloaded infrared code database, importing code files in formats that have no non-copyleft public description, device certification programmes, and any device family not listed in a protocol spec. HDMI-CEC cannot be reached from a phone. iPhones have no infrared emitter, so infrared is Android only.

### 1a. Milestones

Plan milestones with the additions approved on 2026-12-09. A feature ships in its milestone only when its spec, or its section of this spec, is complete.

| Milestone | Ships | Added on 2026-12-09 |
| --- | --- | --- |
| M0 | Decisions, entitlement request, specs | Specs for the debugging bridge, waking over the network and number-code import; the licence checks in section 9 |
| M1 | Repository, codec and simulator | None |
| M2 | Devices, manual add, remote screen | Number pad and channel keys (W8), input switching (W4.3), touchpad (W7), automatic reconnection (B11), custom layouts (B12) |
| M3 | Discovery with permissions | Compatibility check before setup (W11, B15) |
| M4 | Sony pairing, text, app launch | Waking over the network for Sony and any family whose spec describes it (B9) |
| M5 | Infrared | Number-code import; the code finder, once the bundled subset passes its licence check (`infrared.md`) |
| M6 | Export, privacy screen, end-to-end tests; no purchase flow (B8) | Home-screen, lock-screen and quick-settings controls (W9), sleep timer (W12, B16) |
| M7 | LG webOS | None |
| M8 (new) | Fire TV, Android TV and Google TV through the debugging bridge (W10, B13) | New milestone |
| Later | After 1.0 | Voice search on the phone, sending the phone's own media to UPnP renderers; both free (B8) |

## 2. Principles

1. Offline first. The app talks only to devices on the user's own local network or by infrared. It MUST NOT contact any internet host, and no feature needs an account. Local-network traffic to the user's own device is the owner-recorded reading of rule 21 (plan decision 8).
2. Nothing leaves the phone except commands to the device the user chose. No analytics, no crash upload, no ads.
3. Pairing secrets (pre-shared keys, the debugging-bridge key of B13 and any later tokens) are stored only inside the encrypted database, are never shown again after entry, never logged and never exported.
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
- J6. When I scroll through menus, I want to swipe on my phone instead of tapping arrows many times.
- J7. When I pick up my phone, I want it to be talking to my TV already, without reconnecting by hand.
- J8. When I only want to pause or change the volume, I want to do it without opening the app.
- J9. When my TV runs a streaming platform with no other public control route, I want to control it anyway, knowing exactly what I had to turn on for that.
- J10. When I don't have a code file for my TV, I want the app to find codes that work with it.
- J11. Before I spend time on setup, I want to know whether and how my TV will work with this phone.
- J12. When I fall asleep watching, I want the TV to turn itself off after a time I choose.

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

### W4. Type text, start apps and switch inputs

1. Text: the user opens the text sheet, types, and sends. The device receives the whole string. If the device has no active text field, the app says so and keeps the typed text in the sheet.
2. Apps: the user opens the apps sheet. The app lists the device's launchable apps by their names as the device reports them. Tapping one asks the device to start it. If the protocol has no app list, the sheet is not offered.
3. Inputs: where the device's protocol lists inputs, the user opens the inputs sheet, sees the inputs by the names the device reports, and picks one (B5). Without an input list the sheet is not offered; an input key (B3.1) may still exist.

### W5. Set up an infrared device

1. Offered only on Android phones that report an infrared emitter. Elsewhere the infrared option does not appear.
2. The user imports a code-set file they own (see `infrared.md`) and picks the device kind and name.
3. The app checks every code against the emitter's carrier ranges and timing limits, and reports codes it cannot send. A set with no sendable codes is refused.
4. The remote screen for an infrared device works as in W3, with "sent" meaning the emitter finished transmitting, since infrared has no acknowledgement.

### W6. Export and import

1. Export writes one versioned file with saved devices, layouts, settings of the controls outside the app (W9) and the user's own infrared code sets, and offers to share or save it. Pairing secrets are never included.
2. Import reads such a file, refuses a file written by a newer app version with a message naming that version, and adds devices without duplicating ones already saved. Imported network devices need pairing again.

### W7. Touchpad

1. On the remote screen the user can switch between the key layout and a touchpad area.
2. Swiping on the touchpad moves the focus on the device; tapping selects (B14).
3. The touchpad works for every family, infrared included, because it is built from the direction and select keys. It never offers a gesture the device cannot receive.
4. The direction and select keys stay reachable as buttons, so swiping is never the only way to move.

### W8. Number pad and channels

1. Where the device supports digit keys, the remote screen offers a number pad and channel up and down. Digits are sent one press per digit, in order.

### W9. Controls outside the app (M6)

1. The user can add a home-screen control, and on platforms that offer them a lock-screen control and a quick-settings control, for one saved device: by default the last-used device.
2. These controls offer power toggle, volume up, volume down, mute and play-pause, and only the ones that device supports.
3. A press from such a control sends through the same commands as the remote screen, with the same failures. A failure is shown in the control or as a short notice, never as success.
4. On the lock screen, the device's name is replaced by a neutral label unless the user turns names on. The control never shows pairing state, addresses or app lists.
5. Removing the device removes or disables its controls; they then say so and open the app when tapped.
6. Platform check, 2026-12-09, from Apple's and Android's public documentation (Sources):
   - Android home-screen control: a button can run the app's code without opening it. The work must finish within about 10 seconds and the app MUST NOT start a foreground service from it; one press fits.
   - Android quick-settings control: tapping runs the app's code. While the phone is locked, the control sends only power toggle, volume up, volume down, mute and play-pause; any other action asks the user to unlock first through the platform's unlock-and-run.
   - Android lock-screen control: not offered. The platform documents read do not describe lock-screen widgets for phones.
   - iOS home-screen and lock-screen widgets (iOS 17 or later): a button's action runs in the widget's own process without opening the app. Buttons do nothing while the phone is locked, so lock-screen widgets work only after unlock; the control says so.
   - iOS Control Center, Lock Screen and Action button controls (iOS 18 or later): they act without opening the app. Where their action runs is not stated in the pages read; M6 MUST confirm it on a real phone before shipping them.
   - iOS local network: app extensions share the app's local-network permission, and the permission text belongs in the app, not the extension. A control used before the user has answered the app's permission prompt fails with "local network permission needed" and opens the app.
   - Infrared from a control: Android only, as everywhere.
   - The engine and the encrypted database must be reachable from the control's process (a shared app container and keystore access on iOS). If the database cannot be opened while the phone is locked, the control asks the user to unlock.

### W10. Set up a streaming device through the debugging bridge (M8)

1. Offered for Fire TV, Android TV and Google TV devices, found by discovery or entered by address.
2. Before anything is sent, the app explains in plain words: control works through a debugging setting meant for developers; the user must turn on developer options and network debugging on the device; while it is on, other apps on the same network could also ask to connect; the device will show a prompt to accept this phone's key; and how to turn the setting off again. The user must confirm before the app continues.
3. The app shows the steps for the family in our own words, without copying the maker's menu text.
4. The app connects and the device shows its own prompt. The user accepts it on the TV. Accepted: the device becomes ready. Refused or not answered within 60 seconds: the app says so and offers to try again. Debugging turned off: its own state, distinct from unreachable.
5. The device's settings page in the app always shows how to turn network debugging off, and forgetting pairing deletes the phone's stored key for that device (B13).

### W11. Compatibility check (M3)

1. From Add device, and from the empty device list, the user can open a compatibility check before any setup.
2. The user picks a device family from a list of families named only as "works with" text, or picks "not listed".
3. The app answers with what will work on this phone, in plain words: which route (network, debugging bridge, infrared), which features that route gives (keys, text, apps, inputs, wake), what the user must do on the device first, and what will not work. The answer comes from the same capability tables the protocol specs define, never from a separate list.
4. For a family with no supported route, the app says so plainly. If the phone has an infrared emitter it offers infrared; otherwise it says the app cannot control that device.
5. Candidates found by discovery (W1) show the same answer for their family.
6. The check contacts nothing. It is a lookup on the phone.

### W12. Sleep timer (M6)

1. On a ready device's remote screen, the user can set a sleep timer: 15, 30, 45, 60 or 90 minutes, or a custom time from 1 to 240 minutes.
2. When the time is up, the app sends power off, or power toggle when the device has no separate power off and its state shows it is on. It sends nothing if the device's state shows it is already off.
3. The timer shows the time left on the remote screen and can be cancelled or changed at any time.
4. A timer belongs to one device. Removing the device cancels it. Setting a new one replaces the old one.
5. Platform check, 2026-12-09, from Apple's and Android's public documentation (Sources):
   - Android: the timer uses an exact alarm. That needs the user's permission under "Alarms & reminders", which is off by default on Android 13 or later. The app explains why and opens that setting when the user sets their first timer. Without it, the timer runs only while the remote screen stays open, and setting it says so. Inexact alarms MUST NOT be used, since they may fire up to an hour late or not at all in deep sleep.
   - iOS: no public way exists to run code at a chosen time while the app is in the background or the phone is locked. The timer runs only while the remote screen is open in the foreground. While a timer runs, the app keeps the screen awake and says so; if the user leaves the app, the timer ends without sending and the app reports that when reopened.
   - Either platform: the result is reported honestly: sent, failed, or not sent because the app could not run.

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

### B8. Everything free

Owner ruling on 2026-12-09: everything that exists is free. The lifetime unlock is deferred to a much later release and is not built now.

1. Every feature in this spec and its companion specs is free, with no limit on use and no limit on the number of saved devices. That includes the later voice search recognised on the phone and sending the phone's own photos and videos to UPnP renderers.
2. There are no ads, no account, no subscription, no trial and no purchase flow. M6 ships no purchase screen, no "Restore purchase" entry and no locked state.
3. No command returns a locked failure. When a paid tier is planned later, it gets its own spec and owner decision, and features that are free now stay free (volume keys, text entry, export and removing the user's own devices above all).

### B9. Wake

1. Waking is offered only for families whose protocol spec describes it, and only on the user's action.
2. Some families need the device's hardware address to wake it. That address is learned only from the device itself at pairing, stored with the device, and MUST NOT be logged, shown or exported.
3. Wake traffic stays on the phone's current local network.

### B10. Last-used device

1. Opening a device's remote screen records it as last used.
2. Removing the last-used device clears the record.

### B11. Automatic reconnection (M2)

1. At launch, and when the app returns to the foreground, the app opens a connection to the last-used device by itself when the remote screen is shown.
2. When a ready connection drops, the app tries again by itself at most 3 times, about 1, 2 and 4 seconds after the drop, then shows unreachable with a retry action. When the phone joins a Wi-Fi network again, it tries once more.
3. This replaces the single-retry rule of B2.3 for these cases only; the app still never retries in an endless loop, and never in the background.
4. Each attempt shows as connecting. Keys pressed while reconnecting are not queued (W3.5).
5. A device that needs pairing, has control turned off or refuses the debugging key is not retried automatically.

### B12. Custom layouts (M2)

1. For each device the user can reorder keys, hide and show keys, and choose between a few layouts of our own design (for example: full, compact, media).
2. Only keys the device supports can be shown. Hiding a key never changes what the device supports.
3. A layout can be reset to the default for its family.
4. Colours and type come only from the app's design tokens; layouts change arrangement, not colours.
5. Layouts travel in exports.

### B13. Debugging bridge (M8)

1. The behaviour, messages and limits come from `protocol-adb.md`. Parts that spec marks as open MUST NOT be built.
2. The route offers keys, text and app launch where the protocol spec describes them; nothing else is sent to the device.
3. The phone uses one key pair per install for this route. The private key is a pairing secret (B6): stored only in the encrypted database, never shown, logged or exported. Forgetting pairing for the last device that uses it deletes it.
4. The app MUST NOT install, uninstall or change anything on the device, and MUST NOT run any command other than those the protocol spec lists for keys, text and app launch.

### B14. Touchpad

1. A swipe is a movement of at least a set distance in one main direction, and sends one press of that direction key.
2. A tap sends select.
3. Holding after a swipe repeats that direction as a hold (B3.4) until the finger lifts.
4. Short movements below the distance send nothing.

### B15. Compatibility check

1. The answer for a family MUST match what the app actually supports in the installed version: a feature the check lists works for that family, and a feature it does not list is unsupported.
2. Families whose route waits on a ruling or spec (for example Roku) are listed as not supported yet, never as supported.
3. Infrared is offered only on phones that report an emitter.

### B16. Sleep timer

1. At most one timer per device. Timers are not exported.
2. A timer does not survive the app being closed by the user or the phone restarting; the next launch shows that it ended without sending.
3. The power command at the end is a normal press (B3) with its normal failures. A failure is shown when the app is next opened, and as a notice where the user allowed notifications.
4. The timer never wakes or turns on a device.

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
| `remote.touchpad.gesture` | device id, gesture (swipe up, down, left, right, tap, hold start, hold end) | accepted | not connected, unsupported key, rejected, timeout |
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
| `remote.layout.reset` | device id | layout | not found |
| `remote.control.list` | none | controls outside the app (device id, kind) | none |
| `remote.control.set` | kind, device id | control | not found, unsupported on this platform |
| `remote.ircodeset.candidates` | device kind | bundled code sets to try, in order | no emitter, none for this kind |
| `remote.compat.check` | device family | route, features, steps on the device, what will not work | unknown family |
| `remote.sleep.set` | device id, minutes | timer with end time | not found, not connected, invalid time, unsupported key |
| `remote.sleep.cancel` | device id | none | not found, no timer |
| `remote.data.export` | none | file bytes | none |
| `remote.data.import` | file bytes | summary of what was added | invalid file, newer version |

## 7. Data

Proposal, human-locked. Only the owner writes migrations and schema locks.

- device: id (UUIDv7), name, family, address, stable identity when known, hardware address for waking when the family needs it (never exported), capabilities learned, last opened time, created and updated times (UTC integers).
- pairing: device id, secret, created time. Kept only in the encrypted database; never exported or logged.
- layout: device id, chosen base layout, ordered list of keys shown, hidden keys, version.
- outside_control: kind (home screen, lock screen, quick settings), device id, show name on lock screen.
- bridge_key: the phone's debugging-bridge key pair, created time. A pairing secret; never exported or logged.
- sleep_timer: device id, end time (UTC integer). At most one per device; deleted when it ends, is cancelled or its device is removed; never exported.
- ir_code_set: id, name, device kind, source text, licence text, imported time, file schema version, and for a bundled set its bundled id and version (bundled sets themselves ship with the app and are not stored as rows).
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
15. No command returns a locked failure, and the app can save more than three devices.
16. After a simulated connection drop, the app makes no more than 3 automatic attempts before showing unreachable, and none while in the background.
17. A swipe on the touchpad sends exactly one press of the matching direction key; a movement below the distance sends nothing.
18. A hidden key in a layout is still supported by the device, and showing it again restores it.
19. A control outside the app for a removed device sends nothing.
20. The debugging-bridge route sends nothing to a simulated device until the user has confirmed the risk explanation, and no export or log contains its private key.
21. For every family, each feature the compatibility check lists is supported by that family's capabilities, and the check makes no network traffic.
22. A sleep timer that ends sends exactly one power command; a cancelled timer, or one whose device was removed, sends nothing.

## 9. Open questions for the owner

1. The first schema (section 7) is not yet approved. The new entities (outside_control, bridge_key, and the layout fields) are proposals too.
2. Debugging bridge: the AOSP adb pages are Apache-2.0 and were read on 2026-12-09; `protocol-adb.md` is written. Three facts the pages do not give (the signature scheme and key encoding, code pairing, and the key and text commands) need the owner's leave to read Apache-2.0 platform source; see `protocol-adb.md` section 8.
3. Bundled infrared subset: no library passed the CC0 check on 2026-12-09. The owner is asked to approve building our own CC0 set from makers' published codes; see `infrared.md` section 8 item 2.

Answered on 2026-12-09: number-code import is unblocked (`infrared.md` B8); the platform checks for controls outside the app (W9.6) and the sleep timer (W12.5) are done. The compatibility check (W11) and the sleep timer (W12) are added, as the owner asked for all features and the top-ranked new ideas. Everything is free for now and M6 ships no purchase flow (B8).

Answered by the owner on 2026-12-08: wake from sleep is in the MVP (B9); IPv6 is later; the last-used device opens at launch (B10). The free and paid proposal of that date was replaced by the owner on 2026-12-09 (B8).

## 10. Sources

| Source | URL | Date read |
| --- | --- | --- |
| Brick apps plan, section C (owner-approved) | https://claude.ai/artifact/6DmQF7QGLac4MLbJnsWeMZ | 2026-12-08 |
| Owner decisions recorded with the plan approval | owner interview | 2026-12-08 |
| Owner answers to the first draft's open questions | owner interview, relayed 2026-12-08 | 2026-12-09 |
| Companion specs | `discovery-ssdp-mdns.md`, `protocol-sony-ip.md`, `infrared.md` | 2026-12-08 |
| Brick rival feature audit, sections C and E (eight decisions approved by the owner) | https://claude.ai/artifact/SSta4n8AnKSvnkefDQsaYP | 2026-12-09 |
| Owner approval of all eight audit decisions | owner message in the project thread | 2026-12-09 |
| Owner ruling that everything is free for now | owner message in the project chat | 2026-12-09 |
| Amazon, Connect to Fire TV through ADB | https://developer.amazon.com/docs/fire-tv/connecting-adb-to-device.html | 2026-12-09 |
| Android, app widgets overview and app widgets | https://developer.android.com/develop/ui/views/appwidgets/overview, https://developer.android.com/develop/ui/views/appwidgets | 2026-12-09 |
| Android, broadcasts | https://developer.android.com/guide/components/broadcasts | 2026-12-09 |
| Android, TileService reference | https://developer.android.com/reference/android/service/quicksettings/TileService | 2026-12-09 |
| Android, exact alarm changes and scheduling alarms | https://developer.android.com/about/versions/14/changes/schedule-exact-alarms, https://developer.android.com/develop/background-work/services/alarms/schedule | 2026-12-09 |
| Android, foreground service types and background start limits | https://developer.android.com/develop/background-work/services/fgs/service-types, https://developer.android.com/develop/background-work/services/fgs/restrictions-bg-start | 2026-12-09 |
| Apple, adding interactivity to widgets | https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities | 2026-12-09 |
| Apple, ControlWidget | https://developer.apple.com/documentation/swiftui/controlwidget | 2026-12-09 |
| Apple, TN3179 Understanding local network privacy | https://developer.apple.com/documentation/technotes/tn3179-understanding-local-network-privacy | 2026-12-09 |
| Apple, choosing background strategies, and BGTaskScheduler | https://developer.apple.com/documentation/backgroundtasks/choosing-background-strategies-for-your-app, https://developer.apple.com/documentation/backgroundtasks/bgtaskscheduler | 2026-12-09 |
| Apple, AppIntent and OpenIntent | https://developer.apple.com/documentation/appintents/appintent, https://developer.apple.com/documentation/appintents/openintent | 2026-12-09 |
