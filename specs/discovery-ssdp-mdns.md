# Finding devices on the local network — behavioural specification

Status: draft, updated on 2026-12-09 with the owner's answers to the first draft's open questions. Written on 2026-12-08 with the `brick-clean-room-spec` skill by an observer session that wrote no code. Behaviour comes only from the UPnP Device Architecture, RFC 6762, RFC 6763 and the Android and Apple platform documents listed in Sources. No discovery library or other app was read, run or inspected.

MUST, SHOULD and MAY are used as in RFC 2119. This spec refines W1 and the `remote.discovery.*` commands of `brick-remote-mvp.md`.

## 1. Scope

In: searching the current Wi-Fi network with SSDP (the search part of UPnP), browsing DNS-SD service types over multicast DNS through the platform's own browser, turning answers into candidates, de-duplicating them, ending the search, and the failures a user can meet.

Out: listening for unsolicited announcements (the app searches actively only), answering searches, advertising the phone, UPnP eventing and control actions, wide-area DNS-SD, and any search beyond the local link. Identifying which protocol family a candidate speaks belongs to each protocol spec.

## 2. Principles

1. A search runs only when the user starts it, and only on the local link. Nothing is sent to an internet address.
2. Answers are untrusted input. Every size, count and duration is bounded, and a malformed answer is dropped without affecting the others.
3. Only devices the app can control are offered. Candidates that no approved family recognises are not listed one by one; the result shows only how many there were, as "N other devices found".
4. Candidates are not stored. A search leaves nothing behind except devices the user chose to save.
5. A denied permission or missing capability leaves the app usable: manual add by address always works.

## 3. Workflows

### W1. Search

1. The user starts a search. If this is the first time, the app explains first, then the platform permission prompt appears where the platform has one.
2. The app sends its searches (B1, B3) and shows candidates as they arrive.
3. The search finishes by itself (B4). The user MAY stop it earlier; candidates already shown stay on screen.
4. The user picks a candidate, which goes to the identify step of the MVP spec. A candidate is never saved without that step.

Branches and failures, each with a distinct user-visible outcome:

- Not on Wi-Fi or Ethernet: "no local network", with the manual address path.
- Local-network permission denied: "permission denied", with a link to system settings and the manual address path.
- Multicast not available to this app (for example, the platform withholds it): "search unavailable on this phone", with the manual address path.
- Search completed with nothing found: an empty state that suggests checking the device is on and on the same network, and offers manual add.

## 4. Behaviours

### B1. SSDP search

1. The app sends an M-SEARCH request over UDP to the multicast group 239.255.255.250, port 1900, with the headers HOST (`239.255.255.250:1900`), MAN (`"ssdp:discover"`, quoted), MX and ST, as the UPnP Device Architecture defines.
2. MX MUST be at least 1 and SHOULD be at most 5. The app uses 2.
3. ST is `upnp:rootdevice` unless a protocol spec asks for a narrower search target, in which case those targets are also searched.
4. Because UDP may lose packets, each M-SEARCH MUST be sent more than once: three times, about 500 milliseconds apart.
5. The app sends a unicast M-SEARCH to port 1900 of an address the user typed when a protocol spec needs that device's description (for example, `protocol-sony-ip.md` B4.2); a unicast search carries the device's address in HOST and no MX. A unicast search does not need multicast, so it is also allowed on iOS without the multicast entitlement.
6. The app sends from an ephemeral port and reads unicast answers on that same socket. It does not bind port 1900.

### B2. SSDP answers

1. A valid answer is a UDP datagram of at most 8 KiB beginning with the status line `HTTP/1.1 200 OK`, followed by header lines ending in a blank line. Header names are compared without regard to case; header values are trimmed.
2. An answer MUST carry LOCATION, ST and USN to become a candidate. CACHE-CONTROL, SERVER, EXT, BOOTID.UPNP.ORG and CONFIGID.UPNP.ORG MAY be present and are kept only for the life of the search.
3. Answers whose ST does not match a target the app searched for are dropped.
4. LOCATION MUST be an `http` URL whose host is the same IPv4 address the datagram came from. Answers that point elsewhere are dropped, so the app never fetches from a third host because an answer said so.
5. The candidate's stable identity is the device UUID taken from USN (the part before `::`, after `uuid:`). If USN has no UUID, the identity is the source address.
6. For a candidate, the app MAY fetch the device description at LOCATION once, with a 2 second timeout and a 64 KiB limit, and read from it the friendly name, manufacturer, model name and UDN as UPnP defines them. A description larger than the limit, not XML, or slow is ignored and the candidate keeps what the answer gave.
7. A friendly name is shown as text only, trimmed and cut to 60 characters. When no friendly name is known, the candidate is labelled by its address.

### B3. DNS-SD over multicast DNS

1. Browsing for DNS-SD service types goes through the platform's own service browser, not a socket owned by the app. The platform does the multicast DNS work on 224.0.0.251 and FF02::FB, port 5353, as RFC 6762 defines.
2. The app browses only service types that a protocol spec names. In the MVP no approved family names one, so this browser is built only when a protocol spec adds a service type. Each service type the app browses MUST also be declared to iOS in the app's list of Bonjour services.
3. A found service instance becomes a candidate after the platform resolves it to a host, port and TXT record. The stable identity is the full service instance name.
4. TXT records are read as RFC 6763 defines: each string is `key=value` or a bare `key`; keys are compared without regard to case; when a key appears more than once, only the first is used; a record over 8 KiB in total is ignored.
5. On Android versions that offer a system-run picker for multicast DNS discovery, the app SHOULD prefer it to asking for broad local-network access, since connections to an address chosen in that picker need no further permission.

### B4. Ending a search

1. A search ends on its own 6 seconds after the last M-SEARCH is sent, or when the user stops it, whichever comes first.
2. At most 64 candidates are kept in one search; later new candidates are dropped and the finished event says the limit was reached.
3. At most 512 datagrams are read in one search; the rest are ignored.
4. Starting a search while one is running restarts it and clears the earlier candidates.
5. Leaving the screen or sending the app to the background stops the search.

### B5. De-duplication

1. Two answers with the same stable identity are one candidate, whatever their ST, and whether they came from SSDP, multicast DNS or both.
2. A later answer for a known candidate MAY add a name or family it lacked; it never creates a second row.
3. Two candidates with different identities at the same address are both shown only if their families differ; otherwise the first one wins.
4. A candidate whose identity matches a saved device is shown as already saved and cannot be added again.

### B6. Permissions and platform capabilities

1. Android: the app declares INTERNET and CHANGE_WIFI_MULTICAST_STATE, and holds a Wi-Fi multicast lock only while a search runs. On Android versions that enforce local-network protection for the app's target level, the app asks for the local-network permission at the moment of the first search, after its own explanation. A denial maps to "permission denied". Since the platform may report a blocked UDP send as a permission error and a blocked TCP connection as a timeout, the app MUST check the permission state before reporting "unreachable" so that a denial is never shown as a dead device.
2. iOS: the app declares a local-network usage description and its Bonjour service types. Sending SSDP multicast needs Apple's multicast networking entitlement. Until it is granted, iOS builds do not offer an SSDP search: SSDP families are added by address only, and a search started on iOS maps to "search unavailable on this phone".
3. On both platforms the denial outcome is a usable screen with the manual address path.

## 5. Commands

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `remote.discovery.start` | none | stream: found(candidate), updated(candidate), finished(count, other devices count, limit reached) | no local network, local network denied, multicast unavailable |
| `remote.discovery.stop` | none | none | none |

Only recognised candidates are emitted; unrecognised ones are counted. A candidate carries: stable identity, source (SSDP, multicast DNS, or both), address, port when known, display name, manufacturer and model when known, family when a protocol spec recognises it, and whether it matches a saved device.

## 6. Data

Proposal, human-locked: none. Candidates live only in memory for the life of one search.

## 7. Acceptance checks

Run against simulated responders on the loopback address or a test network namespace, using answers produced by a committed script.

1. A responder that answers all three M-SEARCH sends yields one candidate.
2. Two responders with different UUIDs yield two candidates; the same UUID from two STs yields one.
3. An answer whose LOCATION host differs from its source address yields no candidate and causes no request to that host.
4. An answer missing USN, or larger than the datagram limit, is dropped and does not stop other answers from being accepted.
5. A search with no responder finishes within the search window plus one second and reports zero.
6. A search flooded with distinct answers keeps no more than the candidate limit and reports that the limit was reached.
7. Stopping a search emits finished and nothing after it.
8. A device description larger than its limit does not change the candidate's name.
9. With local-network permission denied, start reports "local network denied", not "no local network" or an empty result.
10. Responders that no approved family recognises produce no candidate rows, and the finished event counts them.

## 8. Open questions for the owner

1. The header rules and MX limits in B1 and B2 still need checking against section 1.3 of the UPnP Device Architecture PDF, which this session could not open.

Answered by the owner on 2026-12-08: active search only, no passive listening; unrecognised devices appear only as a count; iOS stays manual-add only for SSDP families until the multicast entitlement is granted.

## 9. Sources

| Source | URL | Date read |
| --- | --- | --- |
| UPnP Device Architecture 2.0, section 1 (discovery) and section 2 (description), Open Connectivity Foundation | https://openconnectivity.org/upnp-specs/UPnP-arch-DeviceArchitecture-v2.0-20200417.pdf | 2026-12-08; the implementer MUST check header rules and MX limits against section 1.3 before relying on them |
| RFC 6762, Multicast DNS | https://www.rfc-editor.org/rfc/rfc6762 | 2026-12-08 |
| RFC 6763, DNS-Based Service Discovery | https://www.rfc-editor.org/rfc/rfc6763 | 2026-12-08 |
| Android, Local network permission | https://developer.android.com/privacy-and-security/local-network-permission | 2026-12-08 |
| Apple, multicast networking entitlement | https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.networking.multicast | 2026-12-08, as cited in the plan |
| Brick apps plan, section C | https://claude.ai/artifact/6DmQF7QGLac4MLbJnsWeMZ | 2026-12-08 |
| Owner answers to the first draft's open questions | owner interview, relayed 2026-12-08 | 2026-12-09 |
