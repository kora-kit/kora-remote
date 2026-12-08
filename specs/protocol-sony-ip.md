# Sony BRAVIA over IP — behavioural specification

Status: draft, updated on 2026-12-09 with the owner's answers to the first draft's open questions. Written with the `brick-clean-room-spec` skill by an observer session that wrote no code. Every protocol fact below comes from Sony's public BRAVIA Professional Displays developer pages and the UPnP Device Architecture, listed in Sources. No Sony app, other remote app, archived page, community protocol note or third-party implementation was read, run or inspected.

MUST, SHOULD and MAY are used as in RFC 2119. This spec refines `brick-remote-mvp.md` for the Sony BRAVIA family. "Sony BRAVIA" appears only as a device family in "works with" text.

## 1. Scope

In: identifying a Sony display at an address, pairing with the pre-shared key the user sets on the display, power status, power off and on, waking from sleep, volume and mute, choosing an input, keys for navigation and playback, text entry, listing and starting apps, and every failure the documents describe.

Out for the MVP: encrypted text entry (`setTextForm` version 1.1, post-MVP), displays that accept only HTTPS (some EU models; not supported for now), firmware and app installation, picture and sound settings, and the long-polling notification APIs.

The app MUST NOT use Sony's TCP control protocol on port 20060, which has no authentication.

Sony documents three interfaces. This spec uses two:

| Interface | Used for | Transport |
| --- | --- | --- |
| JSON-RPC API (Sony calls it the REST API) | identity, pairing check, capabilities, power, volume, mute, input, text, apps | HTTP POST to `/sony/<service>` on port 80 |
| Infrared-compatible control over IP | arrows, select, back, home, play, pause | HTTP POST of a SOAP message to `/sony/ircc` on port 80 |

## 2. Principles

1. Sony states that these interfaces are meant for a trusted local network. The app talks to them only at a private, link-local or loopback address (MVP B1.4).
2. The pre-shared key is a secret (MVP B6). It is sent only in the `X-Auth-PSK` header to the paired display and nowhere else.
3. The app offers only what the display says it supports. Capabilities come from the display at pairing and on each connection, never from a model list built into the app.
4. Store and "works with" text name only models that have been tested on real hardware.
5. Clean room: key names shown to the user are our own (MVP B3.1); Sony's button names are internal mapping data only.

## 3. Workflows

### W1. Add and identify

1. The user enters an address or picks a candidate (`discovery-ssdp-mdns.md`). Sony's pages do not say whether displays answer SSDP searches, so manual address entry is the primary path; a candidate is checked the same way.
2. The app calls `getInterfaceInformation` (version 1.0, service `system`, no authentication). An answer in the documented shape identifies the family as Sony BRAVIA. The proposed name is built from the returned model name; when it is empty (Sony documents that some EU models return empty strings), the proposed name is a neutral default the user can change.
3. No answer, a non-JSON answer, or a JSON-RPC error means "not identified", and nothing is saved. A display that accepts only HTTPS does not answer over HTTP and is therefore not identified; the message says such displays are not supported yet.

### W2. Pair

1. The pairing sheet tells the user, in our own words, to turn on remote control and IP control on the display, set its authentication to use a pre-shared key, and choose a key. Sony notes that some EU models require 16 to 20 characters.
2. The user enters the key. The app calls `getSystemInformation` (version 1.0, service `system`, authentication level private), which changes nothing on the display, with the key in `X-Auth-PSK`.
3. A result means the key is accepted. From it the app keeps only the model name and the MAC address (`macAddr`), the latter solely for waking the display (B7). Serial number and every other identifier MUST NOT be stored. The MAC address MUST NOT be logged, shown or exported.
4. The app then learns capabilities (B2) and resolves the key-sending argument (B4.2), and shows only what the display supports.
5. Failures map as in B6. When the display's authentication is set to none, any key is accepted; the app cannot tell, and that is not an error.

### W3. Control

1. Connecting calls `getPowerStatus` (no authentication). "active" gives ready; "standby" gives device asleep, with a wake action (B7). No answer gives unreachable; if a MAC address is stored, the wake action is offered there too, since Sony notes some displays do not answer at all while off.
2. On ready, the app refreshes capabilities (B2) and shows only supported controls.
3. Keys, volume, input, text and apps then work as in B3 to B5.

## 4. Behaviours

### B1. JSON-RPC requests

1. Each request is an HTTP POST to `http://<address>/sony/<service>` with no trailing slash after the service name, `Content-Type: application/json; charset=UTF-8`, and a body with `method`, `params` (an array), `id` and `version`.
2. `id` MUST be an integer from 1 to 2147483647 and MUST differ between requests still awaiting an answer on the same connection.
3. A successful answer has `result` (an array) and the same `id`. A failed answer has `error` as `[code, message]`. The message is for debugging only and MUST NOT drive behaviour or be shown to the user.
4. Every request that needs authentication carries `X-Auth-PSK` with the stored key. Requests at level none MAY omit it.
5. Answers larger than 256 KiB, not JSON, or with an `id` that does not match are treated as "rejected".
6. Each request times out after 3 seconds (MVP B3.7). Sony's error 40003 says a client must wait for the previous answer, which MVP B3.6 already ensures.

### B2. Capabilities

1. Capabilities come from `getSupportedApiInfo` (service `guide`, no authentication): a control is offered only if the API it needs is listed, with the version this spec uses.
2. For key-sending controls (B4), the display must also list the matching button in `getRemoteControllerInfo` (service `system`, no authentication), and the key-sending argument must have been resolved (B4.2).
3. A control whose requirement is missing is not shown. If pressed through any other path, it returns "unsupported" and sends nothing (MVP B3.2).
4. Capabilities are learned at pairing and refreshed on each connection, and stored with the device so the screen can draw before the refresh finishes.

### B3. Power, volume, mute and input over the JSON-RPC API

| Our control | Method (service, version, level) | Parameters |
| --- | --- | --- |
| power status | `getPowerStatus` (system, 1.0, none) | none; "active" or "standby" |
| power off | `setPowerStatus` (system, 1.0, generic) | status false |
| power on | `setPowerStatus` (system, 1.0, generic) | status true |
| power toggle | `getPowerStatus`, then `setPowerStatus` with the opposite | as above |
| volume up, volume down | `setAudioVolume` (audio, 1.0, generic) | target `""`, volume `"+1"` or `"-1"` |
| mute | `getVolumeInformation` (audio, 1.0, none), then `setAudioMute` (audio, 1.0, generic) | status set to the opposite of the current mute |
| input list | `getCurrentExternalInputsStatus` (avContent, 1.0, none) | none; each input has a URI, title and user label |
| input choose | `setPlayContent` (avContent, 1.0, generic) | URI taken from the input list |

1. Holding volume up or down repeats the request every 200 milliseconds as in MVP B3.4.
2. The input sheet shows each input by its user label when set, otherwise by its title, as the display reports them. The app passes back only URIs from the list.
3. Sony's 40800 (target not supported) maps to "unsupported", 40801 (volume out of range) to "rejected" with no message beyond a light haptic, and 41001 (content does not exist) to "rejected".
4. Sony states that power on works only from the display's sleep state and fails when remote start is turned off in the display's network settings. That failure maps to "rejected", with a hint to turn on remote start.
5. Sony documents that a display in its normal mode needs `setPowerStatus` true after it comes back on to turn the screen on. After a wake, the app sends it once when `getPowerStatus` first reports "active".

### B4. Keys over the infrared-compatible interface

1. Only these keys use this interface: up, down, left, right, select, back, home, play, pause. Our play-pause key is unsupported. Other keys in MVP B3.1 that have no row in B3 are unsupported for this family in the MVP.
2. The key-sending argument name is not given on Sony's pages, so it is read from the display, following the UPnP Device Architecture:
   - The app finds the display's device description: from the LOCATION of an SSDP answer when the display was found by search, otherwise by a unicast search to the display's address (`discovery-ssdp-mdns.md` B1.5). The LOCATION host MUST be the display's address.
   - In the description's service list, it finds the service whose type is `urn:schemas-sony-com:service:IRCC:1` and fetches that service's description (SCPD) from its SCPD URL, on the same host.
   - In the SCPD, it finds the action `X_SendIRCC` and takes the name of its single argument whose direction is `in`.
   - Each fetch has a 2 second timeout and a 64 KiB limit. If any step fails, the service or action is absent, or the action has other than one input argument, the infrared-compatible keys are unsupported on this display: they are not shown, and if invoked return a typed "unsupported" failure and send nothing.
   - The resolved name is stored with the device's capabilities and resolved again at the next pairing.
   - Whether displays publish this SCPD is unverified (Open question 1).
3. A key is sent as a SOAP POST to `http://<address>/sony/ircc` with `Content-Type: text/xml; charset=UTF-8`, `SOAPACTION: "urn:schemas-sony-com:service:IRCC:1#X_SendIRCC"`, `X-Auth-PSK`, and a SOAP body, as the UPnP Device Architecture defines for action invocation, that invokes `X_SendIRCC` with the resolved argument set to the button's code.
4. The code is the Base64 value the display gave for the matching button name in `getRemoteControllerInfo`. A key the display does not list is unsupported.
5. The interface has single presses only, with no separate down and up. A tap sends one request; a hold of an arrow repeats as in MVP B3.4, every 200 milliseconds. Select, back, home, play and pause do not repeat.
6. HTTP 200 means accepted. Any other status maps as in B6.

| Our key | Sony button name |
| --- | --- |
| up, down, left, right | Up, Down, Left, Right |
| select | Confirm |
| back | Return, or Back where the display lists that instead |
| home | Home |
| play, pause | Play, Pause |

### B5. Text and apps

1. Text is sent with `setTextForm` version 1.0 (service `appControl`, level generic), whose single parameter is the UTF-8 string. Sony's error 7 on this call maps to "no text field" (MVP B4.3).
2. Version 1.0 sends the text unencrypted across the local network. The text sheet MUST say so before the first send, and SHOULD advise against typing passwords that matter. Encrypted entry is post-MVP.
3. The app list comes from `getApplicationList` (service `appControl`, level private): each entry has a title, a launch URI and an optional icon URL.
4. Launch uses `setActiveApp` (level generic) with the entry's URI. The app passes back only URIs that came from the list.
5. Sony's 41401 maps to "failed to launch", 41400 to "busy", and 41402 to "requested" (MVP B5.3).
6. Icons MAY be fetched only when their URL's host is the display's own address (MVP B5.2), within 2 seconds and 512 KiB each.

### B6. Failure mapping

| What happens | Outcome |
| --- | --- |
| Connection refused, or no answer in time | unreachable |
| HTTP 403, or error 403, at any time | control turned off on the device |
| HTTP 401, or error 401, during pairing | wrong secret |
| HTTP 401, or error 401, after pairing | control turned off on the device, with a hint to check the key and settings on the display |
| HTTP 404, 501, or error 12, 14, 15 | unsupported |
| HTTP 503, or error 40003, 41400 | busy; retried once after 500 milliseconds, then "rejected" |
| error 7 | depends on the call: no text field (B5), device asleep (power), otherwise rejected |
| error 40005 | device asleep |
| error 2 | timeout |
| any other error | rejected, keeping the numeric code for diagnostics |

"Control turned off" and "unreachable" MUST stay distinct (MVP B2.2).

### B7. Wake from sleep

1. Wake is offered when the display is asleep or unreachable and a MAC address is stored.
2. If `getPowerStatus` answers "standby", the app first sends `setPowerStatus` true.
3. Otherwise, or if that fails, the app sends a wake-on-LAN magic packet: a UDP datagram of six bytes of `FF` followed by the MAC address repeated 16 times, to the broadcast address of the phone's current IPv4 network, on port 9 and on port 7. It sends the pair three times, 300 milliseconds apart, as Sony advises sending several.
4. The app then polls `getPowerStatus` once a second for up to 20 seconds. On "active" it sends `setPowerStatus` true once (B3.5) and the device becomes ready. If nothing answers in time, the outcome is unreachable, with a hint that wake from network must be enabled on the display.
5. The magic packet is sent only on the local network the phone is on, and only on the user's action.

## 5. Commands

No new commands. This family implements `remote.device.identify`, `remote.pairing.*`, `remote.connection.*`, `remote.key.*`, `remote.text.send`, `remote.app.*` and `remote.device.wake` from the MVP spec. `remote.pairing.begin` returns "pre-shared key" as the challenge kind. Input selection uses `remote.input.list` and `remote.input.choose` from the MVP spec.

## 6. Data

Proposal, human-locked; the first schema is not yet approved. The device row keeps family "sony-bravia", the address, the model name, the MAC address for waking, and the capabilities learned in B2, including button codes and the resolved key-sending argument name.

## 7. Acceptance checks

Run against a simulated display written by us from Sony's pages and the UPnP Device Architecture, served on the loopback address.

1. A display that answers `getInterfaceInformation` is identified; one that answers with a JSON-RPC error is not saved.
2. A wrong key leaves pairing unfinished and the stored key unchanged; the right key completes it.
3. After pairing, no stored data, log or export holds the serial number, and no log or export holds the MAC address.
4. A control whose API the display does not list in `getSupportedApiInfo` is not offered, and invoking it sends nothing.
5. A simulated display whose description has no IRCC service, or whose SCPD lacks `X_SendIRCC`, offers no infrared-compatible keys, and invoking one sends nothing and returns "unsupported".
6. With a resolved argument, a tap on select produces exactly one request to the infrared-compatible endpoint, and its body names the resolved argument and carries the code the display listed.
7. A hold on an arrow produces repeated requests that stop at release and never exceed the hold cap.
8. Volume up sends a relative increase and never an absolute level.
9. Text sent while the simulator reports no active keyboard returns "no text field".
10. A launch answered with 41402 reports "requested", and one answered with 41401 reports "failed to launch".
11. A simulator answering 403 yields "control turned off"; a closed port and a silent port both yield "unreachable".
12. Wake on a silent simulator with a stored MAC sends magic packets whose payload is six `FF` bytes and sixteen copies of that MAC, to ports 9 and 7, and sends nothing to any other port.
13. No request ever goes to port 20060 or to any host other than the display, apart from the broadcast magic packet.

## 8. Open questions for the owner

1. Whether displays publish the IRCC service and its SCPD in their UPnP device description is unverified. It needs a real display (plan milestone M4). If they do not, infrared-compatible keys stay unsupported and only the JSON-RPC controls work.
2. Which consumer BRAVIA models expose these interfaces is unverified; the store lists only tested models.
3. The 401-after-pairing mapping in B6 treats a changed key as control turned off. Confirm on real hardware whether a separate "key changed, pair again" outcome is worth adding.

## 9. Sources

| Source | URL | Date read |
| --- | --- | --- |
| Sony, Interface for control (overview of IP interfaces) | https://pro-bravia.sony.net/remote-display-control/ | 2026-12-08 |
| Sony, REST API basic structure and specifications | https://pro-bravia.sony.net/remote-display-control/rest-api/structure/ | 2026-12-08 |
| Sony, REST API configuration and usage (including wake-on-LAN) | https://pro-bravia.sony.net/remote-display-control/rest-api/guide/ | 2026-12-08 |
| Sony, REST API reference (guide, appControl, audio, avContent, system, error codes) | https://pro-bravia.sony.net/remote-display-control/rest-api/reference/ | 2026-12-08 and 2026-12-09 |
| Sony, IRCC-IP | https://pro-bravia.sony.net/remote-display-control/ircc-ip/ | 2026-12-08 |
| Sony, IRCC-IP (Japanese edition, same content) | https://pro-bravia.sony.net/ja/remote-display-control/ircc-ip/ | 2026-12-08 |
| Sony, Simple IP control (read to exclude it) | https://pro-bravia.sony.net/remote-display-control/simple-ip-control/ | 2026-12-08 |
| Sony, Benefits of using an IP network (interface comparison) | https://pro-bravia.sony.net/remote-display-control/ip-control-comparison/ | 2026-12-08 |
| Sony, EU model IP control specifications | https://pro-bravia.sony.net/setup/device-settings/red-da/ | 2026-12-08 |
| UPnP Device Architecture 2.0, sections 1 to 3 (discovery, description, control), Open Connectivity Foundation | https://openconnectivity.org/upnp-specs/UPnP-arch-DeviceArchitecture-v2.0-20200417.pdf | located 2026-12-08; not opened from this session, so the implementer MUST check the description, SCPD and SOAP rules against it |
| Owner answers to the first draft's open questions | owner interview, relayed 2026-12-08 | 2026-12-09 |
