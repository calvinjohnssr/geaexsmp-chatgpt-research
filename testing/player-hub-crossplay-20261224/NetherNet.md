# Can GEAEX run its own NetherNet service?

**Yes.** Start with Geyser’s built-in signaling for the Paper world. We already ran that service privately and a Windows Bedrock client reached Paper’s allowlist through it. That is stronger evidence than a server-list ping. It does not establish remote reachability, trading, or session reliability. For three worlds, consider a shared signaling service only after confirming which servers accept it.

This review covers the December 24, 2026 lab. It assumes unmodified licensed game clients and separate test worlds. The first external milestone is an approved, invited Java test. An external Bedrock test can follow independently.

## What the network does

| Stage | Who handles it | Evidence to collect |
| --- | --- | --- |
| Discover server | A Bedrock client requests metadata from the chosen endpoint over TCP | Correct version, player count and server name |
| Negotiate | The client sends a WebRTC offer and gets an answer via HTTP or HTTPS | Successful exchange followed by a viable network path |
| Carry gameplay | The client and server negotiate connectivity using ICE and open WebRTC data channels over UDP | Actual movement, world load, repeated joins and reconnects |
| Identify player | Microsoft and Xbox authentication, then Floodgate identity on Paper with the lab allowlist | A distinct player record and no operator privileges |
| Translate game actions | Geyser translates Bedrock behavior into a Java session | A valid inventory change and a correctly settled test trade |

Mojang documents the metadata request at `GET /v1/join` and the subsequent offer and answer exchange. The client creates two channels, one ordered and reliable, the other unordered without retries. The reliable channel handles fragmentation for large messages. The two channels share a WebRTC connection. Reimplementing only the web endpoint would leave the game transport and edition translation unfinished. See [Mojang’s protocol guide](https://github.com/Mojang/bedrock-protocol-docs/blob/main/additional_docs/NetherNetOnboardingGuide.md) and the [WebRTC data channel standard](https://www.rfc-editor.org/rfc/rfc8831.html).

A server listing confirms the first step. The private test returned HTTP 200 and server metadata. We then observed Geyser connect the client, Floodgate give it a separate identity, and Paper enforce the allowlist. A preceding Windows socket warning did not prevent that attempt from reaching Paper. The allowlist was updated only for the identified lab player. Do not disable authentication to resolve a whitelist rejection.

## Four ways to host it

1. **Built-in signaling on Geyser.** The shortest path for the Java world. Reserve TCP for signaling and UDP for game traffic. These may use the same number if available. Keep Java’s TCP listener separate. For a shared host, confirm both protocols actually reach the game process. Serve HTTPS with a valid domain certificate before external tests to avoid a first-use trust prompt. [Geyser deployment notes](https://geysermc.org/blog/preparing-for-nethernet/)
2. **Self-host NetherNet External Signaling (NXS).** This is the part worth considering as original GEAEX infrastructure. A compatible game server registers, reports capacity and reachability in heartbeats, and handles admission. A central HTTPS service chooses a healthy server and handles signaling. Gameplay still travels directly to a reachable UDP endpoint. A central service could support planned maintenance, a single certificate policy and routing by hostname. It introduces an additional outage risk, so first test stale registrations, restarts, capacity limits and maintenance with two disposable backends. The provider must never receive website passwords, inventory keys or Minecraft account secrets. [Open Collaboration’s NXS design](https://opencollaboration.dev/articles/nethernet) and [Cloudburst Network](https://github.com/CloudburstMC/Network)
3. **External signaling provider.** Geyser documents Warden as an option when the game host cannot allocate a separate TCP listener. Evaluate the operator’s data handling, availability and acceptable use before registering a lab. This still requires reachable UDP. We did not register this lab with a provider. [Geyser setup](https://geysermc.org/wiki/geyser/setup/)
4. **An independent transport implementation.** Technically feasible with the public guide and existing WebRTC libraries. It adds protocol compatibility work, native dependency maintenance, client-version testing and operational support. An implementation alone provides no Java translation, world hosting or Microsoft identity service. Keep it as a separate experiment. [Go implementation](https://pkg.go.dev/github.com/df-mc/go-nethernet) and [Go NXS host library](https://github.com/df-mc/go-nxs) are starting points for a review. Neither was installed or validated here.

## How to handle three worlds

| Proposed destination | First approach | Open question |
| --- | --- | --- |
| Java survival | Java client connects to Paper. Windows Bedrock connects through Geyser and Floodgate into that Paper world. | Confirm version and plugin compatibility on the proposed test host. |
| Native Bedrock hub or portals | Preserve the native runtime and test its existing packs on a fresh world. | Confirm the backend name, protocol, host routing and the target of each transfer. |
| Native Bedrock SkyGen | Keep player data and pack behavior separate until independently tested. | Determine whether its runtime supports the chosen external signaling mode. |

This is a working topology. A single advertised proxy port is insufficient evidence to identify three backend processes. Get the listener protocol, upstream type and supported transfer destinations from the owner before designing a shared gateway. A Bedrock client joining Paper through Geyser cannot load a native behavior pack into Paper. A cross-server inventory cannot safely follow a transfer without explicit account mapping, item compatibility rules and one authoritative inventory ledger.

[Cloudflare Spectrum’s limitations](https://developers.cloudflare.com/spectrum/reference/limitations/) list support for Java Minecraft and exclude Bedrock Minecraft. An existing Cloudflare hostname could still provide DNS, an HTTP endpoint or front another service. No inference about the owner’s actual routing follows from the hostname alone. Web hosting and a Java TCP proxy cannot demonstrate Bedrock UDP delivery. [GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages) can host the static demonstration. It cannot run the game process or the private inventory service.

## Joining from outside

This lab has no public game address. Loopback identifies the connecting computer itself. The private virtual adapter used for the same-PC test is not an internet address. No router, firewall, DNS or production proxy changes were made. A friend on another network cannot use the local addresses as supplied.

After owner approval, prefer a small isolated staging host with a separate world and game-only network exposure. A private overlay between two approved machines is another option for an invitation-only test. If a tunnel is needed, verify that it carries the required TCP and UDP traffic and that the advertised endpoint matches the assigned address and ports. Do not publish the administrative panel, local website, sync API, raw player coordinates or local command controls. Test from a second network before announcing availability. [Geyser’s network guide](https://geysermc.org/wiki/geyser/port-forwarding/)

STUN helps discover an external address. TURN can relay traffic in a general WebRTC design. Mojang’s HTTP signaling guide describes gathering candidates before the offer and cautions against introducing extra delay with STUN or TURN. Geyser’s own server address discovery is a separate setting. Turning it off in the private lab does not disable ICE connectivity checks. An HTTPS proxy or external signaling provider alone cannot fix an unreachable UDP path. No general-purpose TURN capability is assumed for the stock client.

## Identity, money and privacy

- [Minecraft’s multiplayer requirements](https://help.minecraft.net/hc/en-us/articles/35930809028749-Minecraft-Requirements-to-Play-Minecraft-Multiplayer-Games) associate paid online multiplayer subscriptions with consoles. An owned Windows copy, a Microsoft account and multiplayer permission are sufficient for this PC test. No Realms subscription is required to use this dedicated server.
- [Geyser’s version matrix](https://geysermc.org/wiki/geyser/supported-versions/) lists Bedrock 26.40 through 26.71 and Java 26.3 at review time. Automatic updates mean the matrix should be checked again on release day. Record the actual build tested.
- [Floodgate linking](https://geysermc.org/wiki/floodgate/linking/) can make a Bedrock player use Java player data. Keep linking disabled in this particular two-identity test. Use [Floodgate allowlisting](https://geysermc.org/wiki/floodgate/features/) for the authenticated identity. This proves edition separation with one tester. A second human should independently verify the public workflow.
- Keep the local test credit balance isolated from real money. No paid advantage, cash-out, order fulfillment, donation recipient or checkout is configured in this playtest. Before adding any payment flow, check [Minecraft’s usage guidelines](https://www.minecraft.net/en-us/usage-guidelines) and [Cash App’s terms](https://cash.app/us/en/legal/tos), confirm the owner and destination privately, and agree on disclosures, receipts, support and refunds.
- Keep the private map separate. Show terrain and approved landmarks first. Suppress player coordinates by default on public maps. Publish player positions only under an explicit policy with opt-in, hiding and stale-data handling. Server-side filtering must happen before any data reaches a public browser.
