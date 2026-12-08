# Sony BRAVIA over IP — behavioural specification

Status: draft for owner review. Written on 2026-12-08 with the `brick-clean-room-spec` skill by an observer session that wrote no code. Every protocol fact below comes from Sony's public BRAVIA Professional Displays developer pages listed in Sources. No Sony app, other remote app, community protocol note or third-party implementation was read, run or inspected.

MUST, SHOULD and MAY are used as in RFC 2119. This spec refines `brick-remote-mvp.md` for the Sony BRAVIA family. "Sony BRAVIA" appears only as a device family in "works with" text.

## 1. Scope

In: identifying a Sony display at an address, pairing with the pre-shared key the user sets on the display, power state and power on and off, keys, text entry, listing and starting apps, and every failure the documents describe.

Out for the MVP: the encrypted variants of text entry, firmware and app installation, picture and sound settings, inputs other than through the input key, the long-polling notification APIs, and the TCP control protocol on port 20060 (see Open questions).

Sony documents three interfaces. This spec uses two:

| Interface | Used for | Transport |
| --- | --- | --- |
| JSON-RPC API (Sony calls it the REST API) | identity, pairing check, power, text, apps | HTTP POST to `/sony/<service>` on port 80 |
| Infrared-compatible control over IP | keys | HTTP POST of a SOAP message to `/sony/ircc` on port 80 |

## 2. Principles

1. Sony states that these interfaces are meant for a trusted local network. The app talks to them only at a private, link-local or loopback address (MVP B1.4).
2. The pre-shared key is a secret (MVP B6). It is sent only in the `X-Auth-PSK` header to the paired display, over the same local connection, and nowhere else.
3. Codes for keys come from the display itself when it can tell us; Sony's published table is the fallback.
4. Clean room: key names shown to the user are our own (MVP B3.1); Sony's button names are internal mapping data only.

## 3. Workflows

### W1. Add and identify

1. The user enters an address or picks a candidate (`discovery-ssdp-mdns.md`). Sony's pages do not say whether displays answer SSDP searches, so manual address entry is the primary path; a candidate is checked the same way.
2. The app calls `getInterfaceInformation` (version 1.0, service `system`, no authentication). An answer in the documented shape identifies the family as Sony BRAVIA. The proposed name is built from the returned model name; when it is empty (Sony documents that some EU models return empty strings), the proposed name is a neutral default the user can change.
3. No answer, a non-JSON answer, or a JSON-RPC error means "not identified", and nothing is saved.

### W2. Pair

1. The pairing sheet tells the user, in our own words, to turn on remote control and IP control on the display, set its authentication to use a pre-shared key, and choose a key. Sony notes that some EU models require 16 to 20 characters.
2. The user enters the key. The app calls `getSystemInformation` (version 1.0, service `system`, authentication level private), which changes nothing on the display, with the key in `X-Auth-PSK`.
3. A result means the key is accepted. The app keeps only the model name from it; serial number, MAC address and other identifiers in the result MUST NOT be stored or logged.
4. Failures map as in B5. When the display's authentication is set to none, any key is accepted; the app cannot tell, and that is not an error.

### W3. Control

1. Connecting calls `getPowerStatus` (no authentication). "active" gives ready; "standby" gives device asleep. Sony notes some displays do not answer at all while off, which shows as unreachable with a hint that the display may be off.
2. On ready, the app calls `getRemoteControllerInfo` (no authentication) to learn which buttons the display has, and `getSupportedApiInfo` (service `guide`, no authentication) to learn which of the APIs below it offers. Capabilities come from these two answers.
3. Keys, text and apps then work as in B2 to B4.

## 4. Behaviours

### B1. JSON-RPC requests

1. Each request is an HTTP POST to `http://<address>/sony/<service>` with no trailing slash after the service name, `Content-Type: application/json; charset=UTF-8`, and a body with `method`, `params` (an array), `id` and `version`.
2. `id` MUST be an integer from 1 to 2147483647 and MUST differ between requests still awaiting an answer on the same connection.
3. A successful answer has `result` (an array) and the same `id`. A failed answer has `error` as `[code, message]`. The message is for debugging only and MUST NOT drive behaviour or be shown to the user.
4. Every request that needs authentication carries `X-Auth-PSK` with the stored key. Requests at level none MAY omit it.
5. Answers larger than 256 KiB, not JSON, or with an `id` that does not match are treated as "rejected".
6. Each request times out after 3 seconds (MVP B3.7). Sony's error 40003 says a client must wait for the previous answer, which MVP B3.6 already ensures.

### B2. Keys

1. A key is sent as a SOAP POST to `http://<address>/sony/ircc` with `Content-Type: text/xml; charset=UTF-8`, `SOAPACTION: "urn:schemas-sony-com:service:IRCC:1#X_SendIRCC"`, `X-Auth-PSK`, and a SOAP body that invokes the `X_SendIRCC` action of that service with the button's code. The name of the action's argument element is an open question (see Open questions); the implementer MUST NOT guess it.
2. The code for a key is the Base64 value the display gave for the matching button name in `getRemoteControllerInfo`. If the display did not answer that call, the app uses Sony's published key and code table. A key with no code from either source is unsupported (MVP B3.2).
3. The interface has single presses only, with no separate down and up. A tap sends one request; a hold repeats as in MVP B3.4, every 200 milliseconds.
4. HTTP 200 means accepted. Any other status maps as in B5.
5. Our key set maps to Sony's button names as follows. A row only applies when the display lists that name.

| Our key | Sony button name |
| --- | --- |
| power toggle | Power |
| power on, power off | not a button; see B6 |
| volume up, volume down, mute | VolumeUp, VolumeDown, Mute |
| channel up, channel down | ChannelUp, ChannelDown |
| up, down, left, right, select | Up, Down, Left, Right, Confirm |
| back | Return, or Back where the display lists that instead |
| home, menu, info | Home, Options, Display |
| input | Input |
| play, pause, stop | Play, Pause, Stop |
| previous, next | Prev, Next |
| rewind, fast forward | Rewind, Forward, where listed |
| digits 0 to 9 | Num0 to Num9 |
| red, green, yellow, blue | Red, Green, Yellow, Blue |
| captions | CC, or Subtitle where listed |
| play-pause | none: unsupported |

### B3. Text

1. Text is sent with `setTextForm` version 1.0 (service `appControl`, level generic), whose single parameter is the UTF-8 string.
2. Sony's error 7 on this call means no on-screen keyboard is active, which maps to "no text field" (MVP B4.3).
3. Version 1.0 sends the text unencrypted across the local network. The text sheet MUST say so before the first send, and SHOULD advise against typing passwords that matter until encrypted entry exists.
4. Sony documents this API on its professional pages as available in Japan and the EU only, for some models. When `getSupportedApiInfo` does not list it, text entry is unsupported for that display.

### B4. Apps

1. The list comes from `getApplicationList` (service `appControl`, level private): each entry has a title, a launch URI and an optional icon URL.
2. Launch uses `setActiveApp` (level generic) with the entry's URI. The app passes back only URIs that came from the list, never one typed or built by the app.
3. Sony's 41401 maps to "failed to launch", 41400 to "busy", and 41402 to "requested" (MVP B5.3).
4. Icons MAY be fetched only when their URL's host is the display's own address (MVP B5.2), within 2 seconds and 512 KiB each.

### B5. Failure mapping

| What the display returns | Outcome |
| --- | --- |
| No TCP connection, or no answer in time | unreachable; "may be off" hint if it was asleep before |
| HTTP 401, or error 401 | wrong secret (pairing) or needs pairing (control) |
| HTTP 403, or error 403 | control turned off on the device |
| HTTP 404, 501, or error 12, 14, 15 | unsupported |
| HTTP 503, or error 40003, 41400 | busy; retried once after 500 milliseconds, then "rejected" |
| error 7 | depends on the call: no text field (B3), device asleep (power), otherwise rejected |
| error 40005 | device asleep |
| error 2 | timeout |
| any other error | rejected, keeping the numeric code for diagnostics |

"Control turned off" and "unreachable" MUST stay distinct (MVP B2.2). Whether a display with remote control turned off answers 403 or refuses the connection is not stated in Sony's pages; see Open questions.

### B6. Power

1. Power off uses `setPowerStatus` (level generic) with status false; power on uses it with status true.
2. Sony states that power on over the API works only from the display's sleep state and fails when remote start is turned off in the display's network settings. That failure maps to "rejected", with a hint to turn on remote start.
3. Sony documents that a display in its normal mode needs `setPowerStatus` true after it comes back on to turn the screen on. After a wake, the app sends it once when `getPowerStatus` first reports "active".
4. Waking a fully suspended display needs a wake-on-LAN packet to its hardware address, which the MVP does not store (MVP Open question 2).

## 5. Commands

No new commands. This family implements `remote.device.identify`, `remote.pairing.*`, `remote.connection.*`, `remote.key.*`, `remote.text.send` and `remote.app.*` from the MVP spec. `remote.pairing.begin` returns "pre-shared key" as the challenge kind.

## 6. Data

Proposal, human-locked: no new entities. The device row keeps family "sony-bravia", the address, the model name, and capabilities learned from `getRemoteControllerInfo` and `getSupportedApiInfo`. The button codes MAY be kept with the capabilities so keys work before the next refresh.

## 7. Acceptance checks

Run against a simulated display written by us from Sony's pages and served on the loopback address.

1. A display that answers `getInterfaceInformation` is identified; one that answers with a JSON-RPC error is not saved.
2. A wrong key leaves pairing unfinished and the stored key unchanged; the right key completes it.
3. No stored data, log or export holds the serial number or MAC address that `getSystemInformation` returned.
4. A tap on a key produces exactly one request to the infrared-compatible endpoint carrying the code the display listed for that button.
5. A key the display did not list sends nothing and returns "unsupported key".
6. A hold produces repeated requests that stop at release and never exceed the hold cap.
7. Text sent while the simulator reports no active keyboard returns "no text field".
8. A launch answered with 41402 reports "requested", and one answered with 41401 reports "failed to launch".
9. A simulator set to refuse control yields "control turned off"; a closed port yields "unreachable".
10. Every request that needs authentication carries the key header, and no request goes to any host other than the display.

## 8. Open questions for the owner

1. The argument element name inside the `X_SendIRCC` SOAP body is not on Sony's current English or Japanese page. An earlier version of Sony's own page appeared in search results with an element named `IRCCCode`. Can the owner confirm it from a Sony document, or ask Sony, before keys are implemented?
2. Sony's pages describe BRAVIA Professional Displays. Which consumer BRAVIA models expose the same interfaces is unverified; the "works with" text should stay narrow until a real consumer set has been tested (plan milestone M4).
3. Whether a display with remote control turned off answers HTTP 403 or refuses the connection needs a real display. Until then the simulator follows B5.
4. The TCP control protocol on port 20060 has no authentication at all. Should the app ever use it? This spec recommends not, except perhaps for its power-change notifications, and only after the owner agrees.
5. Encrypted text entry (`setTextForm` version 1.1) needs RSA and AES. Add it after the MVP, with the extra dependencies justified then?
6. Some EU models fix the connection to HTTPS with a certificate the user exports from the display by USB. Support that later, or list those models as not supported?

## 9. Sources

| Source | URL | Date read |
| --- | --- | --- |
| Sony, Interface for control (overview of IP interfaces) | https://pro-bravia.sony.net/remote-display-control/ | 2026-12-08 |
| Sony, REST API basic structure and specifications | https://pro-bravia.sony.net/remote-display-control/rest-api/structure/ | 2026-12-08 |
| Sony, REST API configuration and usage | https://pro-bravia.sony.net/remote-display-control/rest-api/guide/ | 2026-12-08 |
| Sony, REST API reference (guide, appControl, audio, system, error codes) | https://pro-bravia.sony.net/remote-display-control/rest-api/reference/ | 2026-12-08 |
| Sony, IRCC-IP | https://pro-bravia.sony.net/remote-display-control/ircc-ip/ | 2026-12-08 |
| Sony, IRCC-IP (Japanese edition, same content) | https://pro-bravia.sony.net/ja/remote-display-control/ircc-ip/ | 2026-12-08 |
| Sony, Simple IP control | https://pro-bravia.sony.net/remote-display-control/simple-ip-control/ | 2026-12-08 |
| Sony, Benefits of using an IP network (interface comparison) | https://pro-bravia.sony.net/remote-display-control/ip-control-comparison/ | 2026-12-08 |
| Sony, EU model IP control specifications | https://pro-bravia.sony.net/setup/device-settings/red-da/ | 2026-12-08 |
