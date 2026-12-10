---
title: 'Network Layer: Internet Protocol (logical addressing, ARP/NDP, IPv4 netmasks, classes, CIDR, subnetting, private addresses, NAT, fragmentation, IPv6 addresses and types, IPv4/IPv6 headers, ICMP, traceroute, RARP, DHCP, link-local, SLAAC)'
aliases:
  - CN 05
course: Computer Networks
code: CN 05
type: note
lecture: 6
source: WS2627/CompNet/Lect/compnet-ws26-06.pdf
sheet: '4, exercises 3–9 (ex. 1–2 are error control → CN 04; checked 8 Dec 2026 against the official answers in WS25 exercise session 08, same sheet: all match)'
status:
up: "[[00 CompNet Plan]]"
prev: "[[CN 04 Data Link MAC and Error Control]]"
next: "[[CN 06 Network Layer Routing]]"
clueless: "[[CN 05 Network Layer IP - Clueless]]"
cards:
  - "[[CN-05 Network Layer IP]]"
tags:
  - cn
  - note
---

# CN 05 — Network Layer: Internet Protocol (IPv4 and IPv6)

> [!nav] ↑ [[00 CompNet Plan|Plan]] · ← [[CN 04 Data Link MAC and Error Control|CN 04]] · → [[CN 06 Network Layer Routing|CN 06]] · 🐣 [[CN 05 Network Layer IP - Clueless|Clueless version]] · 🃏 [[CN-05 Network Layer IP|Cards CN-05]]

> [!abstract] The big picture
> The data link layer only connects devices **on the same link**, using **MAC addresses** that are burned into hardware. The **network layer** connects **many networks into one internet** (inter-networking). For that it needs:
> - **logical addresses** (IP addresses) that describe *where* a host sits in the network, independent of its hardware;
> - **address resolution** (IP → MAC) to hand a packet to the next device: **ARP** (IPv4) / **NDP** (IPv6);
> - **forwarding** of packets by **routers** (and finding the best path = **routing**, next lecture).
>
> IP is the **narrow waist** of the Internet: many link technologies below, many transport protocols and applications above, **one** network protocol in the middle. IPv4 (32-bit addresses) is **exhausted**, which is why we have **CIDR, private addresses and NAT**, and finally **IPv6** (128-bit). **ICMP** carries error and diagnostic messages (ping, traceroute); **DHCP** and **SLAAC** configure addresses automatically.

> [!info] Exam focus
> - ==Subnet calculation:== given IP + mask (or /prefix), compute ==network address, broadcast, first/last host, number of hosts== ($2^{h} - 2$). Do it in binary with ==AND==. (Sheet 4 ex. 4, the most likely calculation task.)
> - ==CIDR table== /24–/32, ==address classes== A–E, ==private ranges== (10/8, 172.16/12, 192.168/16), link-local ==169.254/16== and ==fe80::/10==.
> - ==ARP vs. NDP== (broadcast vs. solicited-node ==multicast==), neighbor/ARP cache, effect of MAC spoofing.
> - ==NAT==: fill in the source/destination IP:port of the four messages (sheet 4 ex. 6).
> - ==IPv6 notation==: shorten (leading zeros, ==one== `::`) and expand addresses; ==address types== by prefix; IPv4-mapped addresses.
> - ==Header fields== of IPv4 vs. IPv6 (what IPv6 removed and why), TTL / hop limit, fragmentation fields, Protocol ID 1/6/17.
> - ==ICMP== types 0/3/8/11, how ==traceroute== works.
> - ==DHCP== (DISCOVER/OFFER, lease, relay), ==link-local + DAD==, ==SLAAC== steps.
> - The script's closing questions (in ✍️ Practice).

---

## 1. Tasks of the network layer

> [!definition] Network layer (layer 3)
> - **Inter-networking:** connect different networks into one.
> - Provide **logical addresses**.
> - **Forward packets** from network to network.
> - Find the **best path** → **routing**.
> - **Devices:** router. **Protocols:** **IPv4** (RFC 791) and **IPv6** (RFC 2460, today RFC 8200).

^def-network-layer-layer-3

> [!tip] "Narrow waist"
> Draw the protocol stack as an hourglass: many link layers (Ethernet, WLAN, DSL…) at the bottom, many applications at the top, and **only IP** at the narrowest point. Everything runs **over IP**, and IP runs **over everything**. That's why the Internet could grow without changing every layer at once.

---

## 2. Addressing

### 2.1 Why logical addresses?

- **Physical addresses (MAC)** are **bound to a device**. If you used them for the whole Internet, you couldn't build a **logical hierarchy** ("all hosts of network X start with …") and you couldn't **replace a host** transparently (new NIC = new address).
- **Logical addresses** are **independent of the hardware**: they separate the **logical position in the network** from the **physical device**. Routers only need to know where **networks** are, not every single host.
- Manually assigning addresses in a LAN is not wanted → **address autoconfiguration** (§9).

### 2.2 Format and address space

| | **IPv4** | **IPv6** |
|---|---|---|
| Length | **32 bit** (4 bytes) | **128 bit** (16 bytes) |
| Address space | $2^{32} = 4{,}294{,}967{,}296$ | $2^{128} \approx 3.4 \cdot 10^{38}$ |
| Notation | **dot-decimal**, 4 decimal bytes: `198.51.100.23` | **8 hexadectets** (groups of 4 hex digits = 16 bit), separated by colons: `2001:0db8:0000:0000:0000:ff00:0042:8329` |

> [!definition] Address space
> The number of **all valid identifiers** (addresses) a scheme can express.

^def-address-space

(`198.51.100.0/24` and `2001:db8::/32` are reserved **documentation** addresses, RFC 5737 / RFC 3849, so they're used in examples.)

---

## 3. Address resolution: ARP and NDP

To send a packet to the next hop on the local link, the sender needs that device's **MAC address**. So the network layer needs a **mapping logical → physical address**.

### 3.1 ARP (IPv4)

> [!definition] Address Resolution Protocol (ARP)
> Resolves an **IPv4 address → MAC address** within the LAN, using **broadcast**.

^def-address-resolution-protocol-arp

```mermaid
sequenceDiagram
  participant A as Host A (knows IP of B)
  participant LAN as all hosts in the LAN
  participant B as Host B
  A->>LAN: ARP request (MAC broadcast ff:ff:ff:ff:ff:ff): "Who has IP of B?"
  Note over LAN: every host compares the IP with its own
  B-->>A: ARP reply (unicast): "IP of B is at MAC of B"
  Note over A: A stores IP of B → MAC of B in its cache
```

1. A sends a **MAC broadcast frame** containing the IP address it's looking for.
2. **Every** device receives it and compares the IP with its own.
3. The device with that IP sends an **ARP reply via unicast** to the sender.
4. The sender maps the **source MAC of the reply** to the requested IP.

(ARP, RFC 826, was written for IPv4 + Ethernet, but the mechanism is not bound to them.)

### 3.2 NDP (IPv6)

> [!definition] Neighbor Discovery Protocol (NDP)
> Does the same job for **IPv6**, but with **multicast** (ICMPv6 messages) instead of broadcast. Routers and nodes can also send **advertisements proactively** or be asked via **router / neighbor solicitations**.

^def-neighbor-discovery-protocol-ndp

- Each node joins the **solicited-node multicast group** for every unicast address it has: prefix **`ff02::1:ff00:0/104`** + the **last 24 bits** of the unicast address.
- A **Neighbor Solicitation (NS)** goes to that group → **only** nodes whose address ends in those 24 bits receive it, not the whole LAN.
- The owner answers with a **Neighbor Advertisement (NA)**.

> [!example]- Solicited-node address
> Unicast `fd04:2342:815:1:6770:37ca:7a5c:f408` → last 24 bits `5c:f408` → solicited-node address **`ff02::1:ff5c:f408`**.

### 3.3 Neighbor cache (ARP cache)

> [!definition] Neighbor cache
> A table that **speeds up** address resolution, so not every packet needs a new request. Per entry: **layer-3 protocol** (e.g. IPv4), **layer-3 address**, **layer-2 address (MAC)**, **lifetime**.
> - The lifetime is set by the **OS**; if the entry is **in use**, it is **extended**.
> - Show it with **`arp -n`** or **`ip neighbour`** (`ip neigh`).

^def-neighbor-cache

| | **ARP** | **NDP** |
|---|---|---|
| IP version | IPv4 | IPv6 |
| Sent as | **broadcast** request, unicast reply | **multicast** to the solicited-node group, unicast reply |
| Protocol | own protocol directly on layer 2 (EtherType 0x0806) | part of **ICMPv6** (runs over IPv6) |
| Extra functions | none (also used for duplicate detection in IPv4) | also **router discovery** (RS/RA), **prefix** info for SLAAC, **DAD**, redirects |
| Load on other hosts | **every** host processes every request | only hosts in the matching multicast group |

---

## 4. IPv4 networks

### 4.1 Network ID and host ID

> [!definition] Network ID / host ID
> The 32 bits of an IPv4 address are split into a **network identifier** (front part) and a **host identifier** (rest). All hosts with the **same network ID** are in the **same network**. The shorter the network ID, the more bits for the host ID → the **more hosts** the network can have.

^def-network-id-host-id

### 4.2 Netmask

> [!definition] (Sub)netmask
> A 32-bit mask that says where the split is: **1-bits = network part**, **0-bits = host part**. All hosts in a network have the same mask. A network can be divided further by using the **first host bits as a subnet ID**.

^def-sub-netmask

`255.255.0.0` = `11111111.11111111.00000000.00000000` → 16 network bits, 16 host bits.
`255.255.255.240` = `…11111111.11110000` → 28 network bits, 4 host bits.

> [!definition] Two reserved host IDs in every network
> - **Network address:** all host bits **0** → identifies the network itself.
> - **Broadcast address:** all host bits **1** → reaches all hosts of the network.
>
> So a network with $h$ host bits has $2^h$ addresses but only **$2^h - 2$ usable hosts**.

^def-two-reserved-host-ids-in-every-network

### 4.3 Address classes (historic)

| Class | Leading bits | Range | Network ID | Host ID | Number of networks | Addresses per network |
|---|---|---|---|---|---|---|
| **A** | `0` | 0.0.0.0 – 127.255.255.255 | 7 bit | 24 bit | $2^7 = 128$ | $2^{24} = 16{,}777{,}216$ |
| **B** | `10` | 128.0.0.0 – 191.255.255.255 | 14 bit | 16 bit | $2^{14} = 16{,}384$ | $2^{16} = 65{,}536$ |
| **C** | `110` | 192.0.0.0 – 223.255.255.255 | 21 bit | 8 bit | $2^{21} = 2{,}097{,}152$ | $2^8 = 256$ |
| **D** | `1110` | 224.0.0.0 – 239.255.255.255 | — | — | **multicast** | |
| **E** | `1111` | 240.0.0.0 – 255.255.255.255 | — | — | **reserved** (future, experiments) | |

> [!tip] Recognize the class from the first byte
> 0–127 A · 128–191 B · 192–223 C · **224–239 D (multicast)** · 240–255 E. (Class A really has 126 usable networks: 0.x and 127.x (loopback) are reserved. The slide counts $2^7 = 128$.)

**Drawbacks of classes:**
- They **can't be adjusted** dynamically.
- **Many addresses are wasted:** class C with 2 devices wastes 253 addresses; class B with 256 devices wastes > 64,000; class C is quite small; only 128 class A networks exist.
- **Migrating** devices to another class is complex.

### 4.4 CIDR

> [!definition] Classless Inter-Domain Routing (CIDR), 1993
> No more fixed classes: the network/host split can be at **any bit**. Notation: **`network address/prefix length`**, where the prefix length is the **number of 1-bits** in the mask. Example: `192.168.178.0/24` = mask 255.255.255.0.

^def-classless-inter-domain-routing-cidr-1993

Splitting a class C (/24) network into subnets:

| Prefix | /24 | /25 | /26 | /27 | /28 | /29 | /30 | /31 | /32 |
|---|---|---|---|---|---|---|---|---|---|
| Last mask byte | 0 | 128 | 192 | 224 | 240 | 248 | 252 | 254 | 255 |
| Subnet bits | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| Number of subnets | 1 | 2 | 4 | 8 | 16 | 32 | 64 | 128 | 256 |
| Host bits | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
| Addresses per subnet | 256 | 128 | 64 | 32 | 16 | 8 | 4 | 2 | — |
| **Usable hosts** $2^h - 2$ | **254** | **126** | **62** | **30** | **14** | **6** | **2** | 0 | — |

> [!tip] Remember the mask bytes
> 128, 192, 224, 240, 248, 252, 254, 255: each step adds the next lower power of two ($128 + 64 + 32 + \dots$). Block size (addresses per subnet) $= 256 - \text{mask byte}$.

Slide example: a **class B** address with mask **255.255.248.0** (/21) → the first **5** bits of the old 16-bit host part become the **subnet ID**, 11 bits remain for hosts.

### 4.5 Subnets and routing: the AND test

> [!definition] Direct or via router?
> A host that wants to send a packet computes **own subnet mask AND destination IP**.
> - Result = **own subnet address** → destination is in the **same subnet** → send **directly** (ARP for the destination's MAC).
> - Otherwise → send the packet to the **router** (default gateway), which forwards it to another network (ARP for the **router's** MAC).

^def-direct-or-via-router

> [!example]- Slide example: 192.168.178.12/24 sends to 192.168.42.123
> $192.168.42.123 \text{ AND } 255.255.255.0 = 192.168.42.0 \neq 192.168.178.0$ → different subnet → via the **router**. To 192.168.178.23: AND gives 192.168.178.0 = own subnet → **direct**.

### 4.6 Subnet calculation method (the exam task)

> [!definition] Recipe
> 1. Write IP and mask in **binary** (only the "interesting" byte, where the mask is neither 255 nor 0, needs real work).
> 2. **Network address** = IP **AND** mask (host bits → 0).
> 3. **Broadcast** = network address with all host bits → **1**.
> 4. **First host** = network address **+ 1**. **Last host** = broadcast **− 1**.
> 5. **Hosts** = $2^{h} - 2$, with $h$ = number of 0-bits in the mask.

^def-recipe

> [!example]- Sheet 4, ex. 4: 151.175.31.100 with three masks (matches the official answer, also checked with Python `ipaddress`)
> Interesting bytes: 31 = `00011111`, 100 = `01100100`.
>
> **a) 255.255.254.0 (/23)**: 3rd byte mask `11111110` → $31 \text{ AND } 254 = 30$, host bits = last bit of byte 3 + all of byte 4.
>
> | | Address | Binary (bytes 3–4) |
> |---|---|---|
> | Network | **151.175.30.0** | `0001111 0.00000000` |
> | First host | **151.175.30.1** | |
> | Last host | **151.175.31.254** | |
> | Broadcast | **151.175.31.255** | `0001111 1.11111111` |
>
> Hosts: $2^9 - 2 = 510$.
>
> **b) 255.255.255.240 (/28)**: 4th byte: $100 \text{ AND } 240$ = `0110 0100` AND `1111 0000` = `0110 0000` = **96**. Block size 16.
>
> | Network | First host | Last host | Broadcast |
> |---|---|---|---|
> | **151.175.31.96** | **151.175.31.97** | **151.175.31.110** | **151.175.31.111** |
>
> Hosts: $2^4 - 2 = 14$.
>
> **c) 255.255.255.128 (/25)**: $100 \text{ AND } 128 = 0$ (100 < 128). Block size 128.
>
> | Network | First host | Last host | Broadcast |
> |---|---|---|---|
> | **151.175.31.0** | **151.175.31.1** | **151.175.31.126** | **151.175.31.127** |
>
> Hosts: $2^7 - 2 = 126$.

> [!warning] Typical mistakes
> - Taking the **network address** or **broadcast** as a host. They are never assignable.
> - In /23 (and any mask with the split **inside the 3rd byte**), the broadcast is **x.y.31.255**, not x.y.30.255: the host part covers **two** third-byte values.
> - Forgetting the **−2** for the number of hosts.

### 4.7 Private networks

> [!definition] Private IPv4 address spaces (RFC 1918)
> Defined by the IETF for **private networks**. Packets **from or to** a private address **must not be routed in the Internet**.
>
> | Range | CIDR | Addresses |
> |---|---|---|
> | 10.0.0.0 – 10.255.255.255 | **10.0.0.0/8** | $2^{24} = 16{,}777{,}216$ |
> | 172.16.0.0 – 172.31.255.255 | **172.16.0.0/12** | $2^{20} = 1{,}048{,}576$ |
> | 192.168.0.0 – 192.168.255.255 | **192.168.0.0/16** | $2^{16} = 65{,}536$ |

^def-private-ipv4-address-spaces-rfc-1918

> [!warning] 172.16/12 ends at 172.**31**
> /12 covers the **2nd** octet values 16–31 (the mask's second byte is 240 = `11110000`, so 16 = `0001 0000` to 31 = `0001 1111`). 172.32.0.1 is **public**.

### 4.8 Network Address Translation (NAT)

**Problem:** not enough **public** (globally routable) IPv4 addresses for all devices → LANs use **private** addresses. How do they talk to the Internet?

> [!definition] NAT
> The local **router** replaces the **private source IP** (and **source port**) of outgoing packets with its **own public IP** and a port of its own, and stores the mapping in a **NAT table**. Replies come back to the router's public IP:port; the router looks up the table and forwards them to the internal host. The **transport-layer ports** are the **key** of the table.
> To the outside, the whole LAN looks like **one device with one public IP**, not like a router.

^def-nat

```mermaid
sequenceDiagram
  participant A as Client A (192.168.0.10:5000)
  participant R as NAT router (public 203.0.113.7)
  participant S as Web server (198.51.100.80:443)
  A->>R: 1) src 192.168.0.10:5000 → dst 198.51.100.80:443
  Note over R: NAT table: 192.168.0.10:5000 ↔ 203.0.113.7:61000
  R->>S: 2) src 203.0.113.7:61000 → dst 198.51.100.80:443
  S-->>R: 3) src 198.51.100.80:443 → dst 203.0.113.7:61000
  R-->>A: 4) src 198.51.100.80:443 → dst 192.168.0.10:5000
```

- **CGNAT (Carrier-Grade NAT):** some ISPs NAT their **whole backbone** → customers get **no public IP** at all.
- NAT can happen **several times** along a path.
- **IPv6** makes NAT **unnecessary** (enough addresses for everyone). NAT does have a **security side effect**: hosts, services and the internal structure are **not exposed** to the Internet.

> [!warning] NAT rule of thumb for fill-in tasks
> On the **LAN side** the private IP:port appear, on the **WAN side** the router's public IP and the **translated port** from the NAT table. The **server's** IP:port never change. Replies simply **swap** source and destination.

### 4.9 Fragmentation

> [!definition] Packet fragmentation and MTU
> - **Fragmentation:** splitting an IP packet into **smaller packets (fragments)** and putting them back together.
> - Reason: each network technology has a **Maximum Transmission Unit (MTU)** = max. **payload of a frame** = max. size of an IP packet on that link.
>
> | Technology | MTU |
> |---|---|
> | Ethernet | **1,500 bytes** |
> | WLAN (802.11) | 2,312 bytes |
> | PPPoE (DSL) | ≤ 1,492 bytes |
> | ISDN | 576 bytes |
> | FDDI | 4,352 bytes |

^def-packet-fragmentation-and-mtu

Rules:
- **Routers** (or already the sender) may fragment if the MTU requires it **and** fragmentation is **not prohibited**.
- IPv4 has a **"Don't Fragment" flag**. If a router must fragment but DF is set → it **discards** the packet (and sends ICMP type 3 code 4, [[#7. ICMP|§7]]).
- **Only the receiver reassembles**, never a router on the path.
- If not all fragments arrive within a few seconds → the receiver **discards all** fragments of that packet.
- **IPv6 routers never fragment** (only the sender may, with an extension header).

> [!example]- Fragmentation example (mine; standard numbers)
> A 4,000-byte IPv4 packet (20-byte header + 3,980 bytes data) must cross an Ethernet link (MTU 1,500). Each fragment has its own 20-byte header → at most 1,480 data bytes (a multiple of 8, because the **fragment offset counts in 8-byte units**).
>
> | Fragment | Data bytes | Total length | Offset field | MF flag |
> |---|---|---|---|---|
> | 1 | 1,480 | 1,500 | 0 | 1 |
> | 2 | 1,480 | 1,500 | 1480 / 8 = **185** | 1 |
> | 3 | 1,020 | 1,040 | 2960 / 8 = **370** | **0** (last) |
>
> All three keep the **same Identification** value. (The 8-byte unit and MF flag are not on the slide; they're standard IPv4 and explain the field sizes in [[#6.1 IPv4 header|§6.1]].)

---

## 5. IPv6

### 5.1 Why a new IP?

- IPv4's **packet format** has drawbacks; newer hardware makes some design choices obsolete; the **address space is exhausted**.
- History: 1992 IETF group **IPng** collects proposals · **1995** IPv6 specified (RFC 1883) · **2011** all major OSs production-ready · **2023** about **40 %** of Google users use IPv6.

**Improvements:**

| Area | IPv6 |
|---|---|
| **Addressing** | $3.4 \cdot 10^{38}$ addresses; simpler hierarchies; **several addresses per interface** are normal |
| **Administration** | **auto-configuration without extra protocols** (no DHCP needed: SLAAC); renumbering whole networks is easier |
| **Security** | **IPsec** extension header: authentication, integrity, confidentiality |
| **Format** | lean **fixed-size header** + optional, standardized **extension headers**; **no checksum, no fragmentation** by routers |
| **Mobility** | better **multicast** and **anycast**, support for mobile devices |

### 5.2 Writing IPv6 addresses (RFC 5952)

> [!definition] Shortening rules
> 1. **Leading zeros** inside a block may be omitted (`0db8` → `db8`, `0000` → `0`).
> 2. **One** run of consecutive all-zero blocks may be replaced by **`::`**, **only once** per address (otherwise you couldn't tell how many zeros each `::` stands for).
> 3. If there are several zero runs, shorten the **longest** one (tie → the first).
>
> `2a01:04f9:001a:9508:0000:0000:0000:0001` → **`2a01:4f9:1a:9508::1`**

^def-shortening-rules

> [!definition] Expanding
> Count the blocks that are written, the `::` stands for **8 − that number** blocks of `0000`. Then pad each block to 4 digits.

^def-expanding

> [!definition] IPv6 in URLs
> Put the address in **square brackets** and the port **outside**: `http://[2001:500:1::803f:235]:8080/`. Otherwise the port would look like another block of the address.

^def-ipv6-in-urls

> [!question] Slide questions: "What is the port in 123.456.789.1:80?" and "in abcd::1:80?"
> - `123.456.789.1` is **not a valid IPv4 address** (bytes go only to 255), so the question is a trap. (The port written would be 80.)
> - `abcd::1:80` is a **valid IPv6 address by itself** (`abcd:0:0:0:0:0:1:80`) → there is **no port**, or you can't tell. That's exactly why brackets are needed: `[abcd::1]:80`.

(IP address or domain name + port = the address of a **network service**: `http://127.0.0.1:80`; well-known ports like 80 can be omitted.)

### 5.3 Structure of an IPv6 address

> [!definition] Prefix + interface ID
> 1. **Prefix (network prefix):** identifies the network (usually the first 64 bits).
> 2. **Interface identifier:** identifies the device in the network. Can be **computed automatically**, **set manually**, or assigned by **DHCPv6**. If computed from the MAC: the 48-bit MAC (EUI-48) is converted to 64 bits → **modified EUI-64** format.

^def-prefix-interface-id

> [!warning] Privacy problem of EUI-64
> If the MAC is part of the IP address, the host is **globally trackable** (same interface ID in every network). Fixes:
> - **RFC 4941 privacy extensions:** the interface ID **changes over time** (temporary addresses);
> - **RFC 7217:** interface ID derived from a **stable secret** (stable per network, but not linkable across networks).

### 5.4 IPv6 address types (RFC 4291)

| Type | Prefix | Meaning |
|---|---|---|
| **Unique local** (ULA) | **`fc00::/7`** (in practice `fd…`) | like private IPv4: routed **only in private networks** |
| **Link-local** | **`fe80::/10`** | valid on the **local link** only, **never routed** |
| **Loopback** | **`::1/128`** | this host (IPv4: 127.0.0.1) |
| **Unspecified** | **`::/128`** | "no address yet" |
| **Global unicast** (GUA) | everything else, currently **`2000::/3`** (2000… – 3fff…) | globally routable |
| **Multicast** | **`ff00::/8`** | groups: **all nodes `ff01::1`, `ff02::1`**; **all routers `ff01::2`, `ff02::2`, `ff05::2`** |
| **Anycast** | taken **from the unicast range** | one address on several devices, the nearest one answers |

> [!warning] No broadcast in IPv6
> IPv6 has **no broadcast** addresses. "Everyone on the link" = the **all-nodes multicast group `ff02::1`**. (To ping all stations in the LAN: `ping ff02::1%eth0`.)

### 5.5 IPv6 networks and IPv4 embedding

- IPv6 networks use **CIDR** notation too. A single device sometimes gets **/128** (e.g. loopback `::1/128`).
- **RIRs** (Regional Internet Registries) give ISPs / large operators a **/32 or /48**; they split it into subnets; **end users** usually get a **/64 or /56**.

> [!definition] IPv4-mapped IPv6 address
> An IPv4 address written inside the IPv6 space: prefix **`0:0:0:0:0:FFFF::/96`** (80 zero bits + 16 one bits = **96 bits**; the slide says "96 bytes", a typo) + the 32-bit IPv4 address, in hex or decimal.
> `131.246.107.35` → 131 = 0x83, 246 = 0xF6, 107 = 0x6B, 35 = 0x23 → **`::FFFF:83F6:6B23`** (= `::ffff:131.246.107.35`).

^def-ipv4-mapped-ipv6-address

> [!definition] NAT64 (+ DNS64)
> Lets **IPv6-only** hosts reach **IPv4-only** servers: a **DNS64** server answers an AAAA (IPv6) query for a host that only has an A (IPv4) record with a **synthesized IPv6 address that embeds the IPv4 address**; the **NAT64 gateway** translates between that IPv6 address and the real IPv4 address.

^def-nat64-dns64

---

## 6. Packet structure

### 6.1 IPv4 header

```
 0               8              16              24             31
+-------+-------+---------------+-------------------------------+
|Version|  IHL  | DiffServ      |         Total length          |
+-------+-------+---------------+-----+-------------------------+
|        Identification         |Flags|     Fragment offset     |
+---------------+---------------+-----+-------------------------+
|  Time To Live |  Protocol ID  |        Header checksum        |
+---------------+---------------+-------------------------------+
|                        Source address                         |
+---------------------------------------------------------------+
|                      Destination address                      |
+---------------------------------------------------------------+
|                   Options / Padding                           |
+---------------------------------------------------------------+
|                          Payload                              |
```

| Field | Bits | Meaning |
|---|---|---|
| **Version** | 4 | 4 = IPv4, 6 = IPv6 |
| **IHL** (IP header length) | 4 | header length in **4-byte words**; IHL = 5 → $5 \cdot 4 = 20$ bytes (minimum). Tells where the payload starts |
| **DiffServ** | 8 | priority / **QoS** (changed over the years: RFC 791, 2474, 3168) |
| **Total length** | 16 | **header + payload** → max. packet size $2^{16} - 1 = 65{,}535$ bytes |
| **Identification** | 16 | unique ID of the packet; all fragments keep it |
| **Flags** | 3 | may it be fragmented (**DF**)? do more fragments follow (**MF**)? |
| **Fragment offset** | 13 | where in the original packet this fragment starts (in 8-byte units) |
| **Time To Live** | 8 | originally seconds, in practice **max. number of hops**: each router **decrements by 1**, at **0 the packet is discarded** → no endless loops |
| **Protocol ID** | 8 | payload protocol: **1 = ICMP, 6 = TCP, 17 = UDP** |
| **Header checksum** | 16 | over the **header only**; because TTL changes, **every router** checks, recomputes and inserts it |
| **Source / destination address** | 32 + 32 | sender and **final** receiver |
| **Options / padding** | var. | e.g. timestamp; padding with 0-bits so the header is a multiple of 32 bits |
| **Payload** | | data from the transport layer |

### 6.2 IPv6 header

> [!definition] Fixed 40-byte header (320 bits)
> Simpler structure, but new features can be added with a **chain of extension headers**. **Removed:** IHL, fragmentation fields, **checksum**, options, padding.

^def-fixed-40-byte-header-320-bits

| Field | Bits | Meaning |
|---|---|---|
| **Version** | 4 | 6 |
| **Traffic class** | 8 | DiffServ + congestion control (like IPv4 DiffServ) |
| **Flow label** | 20 | groups packets of one **flow/stream** |
| **Payload length** | 16 | size of the payload **including extension headers** (0 with a Jumbo Payload option) |
| **Next header** | 8 | type of the next **extension header** or the **transport protocol** (TCP 6, UDP 17) |
| **Hop limit** | 8 | replaces **TTL** |
| **Source / destination address** | 128 + 128 | |

| | **IPv4** | **IPv6** |
|---|---|---|
| Header size | **variable**, 20–60 bytes (IHL) | **fixed 40 bytes** |
| Checksum | yes, recomputed at every hop | **none** (link and transport layer check anyway) → faster routers |
| Fragmentation | by routers and sender | **only the sender** (extension header); routers drop + ICMPv6 "packet too big" |
| Options | in the header | **extension headers** |
| Lifetime | TTL | hop limit |
| Payload protocol | Protocol ID | Next header |

---

## 7. ICMP

> [!definition] Internet Control Message Protocol (ICMP)
> Exchanges **diagnostic, control and error messages**. It's a **component of IP** but treated as a separate protocol (it travels **inside IP packets**, Protocol ID 1). **ICMPv4** for IPv4, **ICMPv6** for IPv6 (which also carries NDP).
> - All routers and end devices can handle ICMP, but for "perceived security" many devices **don't process all ICMP messages** as intended (blocked pings).
> - If an ICMP message itself can't be delivered, **nothing further** happens (no ICMP about ICMP).

^def-internet-control-message-protocol-icmp

**Typical uses:** a router discards a packet because it doesn't know where to forward it · not all fragments arrived · TTL expired before the destination. **ping** uses ICMP echo.

| Type | Name | Code | Meaning |
|---|---|---|---|
| **0** | Echo reply | 0 | answer to ping |
| **3** | Destination unreachable | 0 | network unreachable |
| | | 1 | host unreachable |
| | | 2 | protocol unreachable |
| | | **3** | **port unreachable** |
| | | **4** | **fragmentation required but DF set** |
| | | 13 | firewall at destination rejects the packet |
| **5** | Redirect | 0 / 1 | redirect for the network / for the host |
| **8** | Echo request | 0 | ping |
| **11** | Time exceeded | **0** | **TTL expired** |
| | | 1 | fragment reassembly time exceeded |

(Field **Type** = message type, **Code** = subtype. Original list RFC 792; several deprecated in RFC 6633 and 6918; full list at IANA.)

### 7.1 traceroute

> [!definition] How traceroute finds the path
> 1. Send a packet to the destination with **TTL = 1**. Router A decrements to 0, discards it and sends **ICMP type 11, code 0** (TTL expired) → the sender learns **router A**.
> 2. Send with **TTL = 2** → router A forwards, router B discards and reports → **router B**.
> 3. Increase TTL until the packet **reaches the destination**. The destination answers with **ICMP type 3, code 3** (port unreachable, because traceroute sends to an unused UDP port) → done.
>
> traceroute can use UDP, TCP, or ICMP echo itself for the probes. Output: one line per hop with name, IP and round-trip time.

^def-how-traceroute-finds-the-path

---

## 8. Address autoconfiguration

### 8.1 RARP (obsolete)

- After booting, an interface has **no IP address**; manual configuration isn't wanted.
- **Reverse ARP:** MAC → IP mappings are recorded on a **RARP server**; the host asks it for its IP.
- **Problem:** RARP requests are **not forwarded by routers** → a RARP server is needed **in every LAN**. **Replaced by DHCP.**

### 8.2 DHCP

> [!definition] Dynamic Host Configuration Protocol (DHCP)
> - A host needing an IPv4 address sends **DHCP DISCOVER** (broadcast).
> - A DHCP server answers with **DHCP OFFER** containing an IPv4 address, and possibly **subnet mask, default router, DNS server …** → **full host configuration**.
> - Addresses have a **lease time** → must be **renewed** when it runs out.
> - A **DHCP relay agent** in each subnet passes the messages on to a central DHCP server (solves RARP's router problem).

^def-dynamic-host-configuration-protocol-dhcp

(The full exchange is **DISCOVER → OFFER → REQUEST → ACK**, "DORA"; the slide shows the first two steps.)

### 8.3 Link-local addresses

> [!definition] Link-local address
> - Valid only **inside the local physical network**, **not routable**, not guaranteed unique beyond the segment.
> - **IPv4: `169.254.0.0/16`**, **IPv6: `fe80::/10`**.
> - IPv4: host ID initially **random**; IPv6: can be derived from the **MAC**.
> - **Duplicate Address Detection (DAD)** is **mandatory** (IPv4 uses ARP for it).
> - Serves as a **temporary** solution until a routable or private address is available. (Seeing 169.254.x.x on Windows usually means "DHCP didn't answer".)

^def-link-local-address

### 8.4 SLAAC (IPv6)

> [!definition] Stateless Address Autoconfiguration (SLAAC), RFC 2462 (today RFC 4862)
> 1. The host generates a **tentative link-local address** (fe80:: + interface ID).
> 2. **DAD:** it sends a **Neighbor Solicitation (NS)** with that address as the target.
> 3. If **no Neighbor Advertisement (NA)** answers → the address is unique → keep it.
> 4. **Router Solicitation (RS)** / **Router Advertisement (RA)** find the router of the network.
> 5. The **RA contains the network prefix** → host combines prefix + interface ID → **routable (global) address**.
>
> "Stateless": no server keeps track of who has which address (unlike DHCP).

^def-stateless-address-autoconfiguration-slaa

---

## ✍️ Practice (sheet 4 ex. 3–9 + script summary, answers hidden)

### Script summary questions

> [!question]- 1. Why do we need logical addresses?
> MAC addresses are bound to hardware: no **hierarchy** (routers would need every host), hosts can't be **replaced transparently**. Logical addresses separate the **position in the network** from the **device**, so routers only store **networks**.

> [!question]- 2. What does an IPv4 address look like and what information does it contain?
> 32 bits, dot-decimal (4 bytes 0–255). Contains the **network ID** and the **host ID**; the split is given by the **netmask / prefix length**.

> [!question]- 3. What is a subnet?
> A part of a network formed by using the first **host bits as subnet ID** (longer mask). All hosts of a subnet share the **mask** and the **subnet address** (IP AND mask); traffic between subnets goes through a **router**.

> [!question]- 4. Why do we need a new Internet Protocol?
> IPv4 **address space exhausted**, header format with drawbacks (variable length, checksum at every hop, router fragmentation), poor support for auto-configuration, security, mobility. IPv6: 128-bit, fixed header, SLAAC, IPsec, no NAT needed.

> [!question]- 5. What happens in a NAT network?
> Router rewrites the **private source IP:port** to its **public IP + own port**, stores the mapping in the **NAT table**, and rewrites replies back. The LAN appears as **one public address**.

> [!question]- 6. What is the purpose of ICMP?
> **Diagnostic, control and error messages** for IP: destination unreachable, TTL expired, redirect, echo (ping), traceroute.

> [!question]- 7. How can IP addresses be configured automatically?
> IPv4: **DHCP** (DISCOVER/OFFER…, lease, relay agent), fallback **link-local 169.254/16** with DAD; (RARP obsolete). IPv6: **SLAAC** (link-local + DAD + RA prefix), or DHCPv6.

### Sheet 4 (checked against the official answers, WS25 exercise session 08: all match)

> [!question]- Ex. 3.1: What is the function of ARP?
> Map a known **IPv4 address** to the **MAC address** of the device on the **same LAN**, so a frame can be addressed to it. Request by **broadcast**, reply by **unicast**, result kept in the **ARP cache**.

> [!question]- Ex. 3.2: Main differences between ARP and NDP?
> ARP: IPv4, **broadcast** request, own protocol on layer 2, only address resolution. NDP: IPv6, part of **ICMPv6**, **solicited-node multicast** (only matching hosts are disturbed), and **more functions**: router discovery (RS/RA), prefix announcement for SLAAC, **DAD**, redirects, neighbor unreachability detection.

> [!question]- Ex. 3.3: What effect does MAC spoofing have on ARP and NDP?
> Neither protocol **authenticates** its answers: a device can claim any IP ↔ MAC mapping. An attacker with a spoofed MAC (or forged ARP replies / NAs, "**ARP spoofing / cache poisoning**") makes other hosts store the **wrong MAC** → traffic goes to the attacker (**man-in-the-middle**, sniffing) or nowhere (**denial of service**). If the real host changes its MAC, others keep sending to the **old MAC** until their cache entry expires or is updated. NDP has the same weakness; **SEND** (Secure Neighbor Discovery) can secure it, but is rarely used.
>
> Official short answer (session 08): "a requesting node may get **the same MAC address for multiple IP addresses**."

> [!question]- Ex. 3.4: What is the ARP cache?
> The **neighbor cache** for IPv4: table of IP → MAC (+ protocol, lifetime) so not every packet needs an ARP request. Entries expire after a lifetime set by the OS; used entries are refreshed. Show with `arp -n` / `ip neigh`.

> [!question]- Ex. 4: Network, first host, last host, broadcast of 151.175.31.100 with /23, /28, /25.
> /23 (255.255.254.0): **151.175.30.0**, 151.175.30.1, 151.175.31.254, **151.175.31.255** (510 hosts).
> /28 (255.255.255.240): **151.175.31.96**, .97, .110, **.111** (14 hosts).
> /25 (255.255.255.128): **151.175.31.0**, .1, .126, **.127** (126 hosts).
> Worked binary in [[#4.6 Subnet calculation method (the exam task)|§4.6]].

> [!question]- Ex. 5.1: The three private IPv4 address spaces?
> **10.0.0.0/8**, **172.16.0.0/12**, **192.168.0.0/16**.

> [!question]- Ex. 5.2: Link-local prefix in IPv4 and IPv6?
> IPv4 **169.254.0.0/16**, IPv6 **fe80::/10**.

> [!question]- Ex. 5.3: Which are multicast: 222.1.2.3, 224.1.2.3, 242.0.0.0, 234.23.23.23?
> Multicast = class D = **224–239** → **224.1.2.3** and **234.23.23.23**. 222.1.2.3 is class C (unicast), 242.0.0.0 is class E (reserved).

> [!question]- Ex. 5.4: How can an IPv6 anycast address be distinguished from unicast or multicast?
> From **multicast**: yes, by the prefix **ff00::/8**. From **unicast**: **not at all** by looking at it: anycast addresses are taken **from the unicast range**; an address is anycast only because it is **configured on several devices**.

> [!question]- Ex. 5.5: Which IPv6 address pings all stations in the local network?
> The **all-nodes link-local multicast** address **ff02::1** (with the interface, e.g. `ping ff02::1%eno2`).

> [!question]- Ex. 5.6: What type is fd04:2342:0815:1:6770:37ca:7a5c:f408/64? Purpose?
> Prefix **fd** → **unique local address** (fc00::/7, with the "locally assigned" bit = fd00::/8). IPv6 counterpart of **private** addresses: used **inside a site / private network**, not routed in the Internet. /64 = prefix fd04:2342:815:1, interface ID 6770:37ca:7a5c:f408.

> [!question]- Ex. 5.7: What type is ff02::1:ff5c:f408? Purpose?
> **Solicited-node multicast** address (ff02::1:ff00:0/104 + last 24 bits **5c:f408**) of the address from 5.6. Used by **NDP**: neighbor solicitations (address resolution and **DAD**) for that address go to this group, so only hosts whose address ends in 5c:f408 get them.

> [!question]- Ex. 6: NAT: device Y (192.168.178.115) requests the web server A (65.108.193.50:443). Fill messages 1–4.
> The NAT table row for Y is **192.168.178.115:57463 ↔ 77.182.8.252:60789**.
>
> | Msg | Source IP:port | Destination IP:port |
> |---|---|---|
> | 1 (Y → router, LAN) | 192.168.178.115:**57463** | 65.108.193.50:**443** |
> | 2 (router → A, WAN) | 77.182.8.252:**60789** | 65.108.193.50:**443** |
> | 3 (A → router) | 65.108.193.50:**443** | 77.182.8.252:**60789** |
> | 4 (router → Y) | 65.108.193.50:**443** | 192.168.178.115:**57463** |
>
> (Matches the official table, WS25 session 08.)

> [!question]- Ex. 7.1: Simplify 1080:0000:0000:0000:0007:0700:0003:316b · 2001:0db8:0000:0000:f065:00ff:0000:03ec · 2001:0db8:3c4d:0016:0000:0000:2a3f:2a4d · 2001:0c60:f0a1:0000:0000:0000:0000:0001 · 2111:00ab:0000:0004:0000:0000:0000:1234
> - **1080::7:700:3:316b**
> - **2001:db8::f065:ff:0:3ec** (the longer zero run gets `::`, the single 0 stays)
> - **2001:db8:3c4d:16::2a3f:2a4d**
> - **2001:c60:f0a1::1**
> - **2111:ab:0:4::1234** (the run of three zeros, not the single one)
> (Checked with Python `ipaddress`.)

> [!question]- Ex. 7.2: Expand 2001::2:0:0:1 · 2001:db8:0:c::1c · 1080::9956:0:0:234 · 2001:638:208:ef34::91ff:0:5424 · 2001:0:85a4::4a1e:370:7112
> - 2001:**0000:0000:0000**:0002:0000:0000:0001
> - 2001:0db8:0000:000c:**0000:0000:0000**:001c
> - 1080:**0000:0000:0000**:9956:0000:0000:0234
> - 2001:0638:0208:ef34:**0000**:91ff:0000:5424
> - 2001:0000:85a4:**0000:0000**:4a1e:0370:7112
> Method: 8 − (written blocks) = number of zero blocks for `::`.

> [!question]- Ex. 8.1: Why can't CRC be used for digital signatures?
> CRC is a **linear**, **public**, keyless function: anyone can **recompute** it after changing the data, and it's easy to construct **different data with the same CRC**. It protects against **random** errors, not against **intentional** manipulation. Signatures need a **cryptographic hash** (collision-resistant) plus a **secret/private key**.

> [!question]- Ex. 8.2: Why does a host sometimes send an ARP request for its own IPv4 address?
> **Gratuitous ARP / ARP probe:** (a) **duplicate address detection**: if someone answers, the address is already in use; (b) **announce** a new or changed IP ↔ MAC mapping so other hosts **update their caches** (after boot, after a MAC change, or on failover of a virtual IP).

> [!question]- Ex. 8.3: What happened to IPv5?
> Version number **5** was given to the experimental **Internet Stream Protocol (ST, ST-II)** for real-time streams (1979/1990, RFC 1190/1819). It was never widely deployed, so the successor of IPv4 became **IPv6** to avoid a clash.

> [!question]- Ex. 8.4: Which originally defined IPv6 scope was deprecated, and why?
> **Site-local** addresses (**fec0::/10**), deprecated in **RFC 3879** (2004): the term "site" was **ambiguous**, the same addresses were reused in many sites (**not unique**, problems when networks merge, leaking routes). Replaced by **unique local addresses fc00::/7** (RFC 4193).

> [!question]- Ex. 9: Lab: what do you observe with ping, `watch ip neigh` and Wireshark, and after the neighbour changes its MAC?
> (Lab, my expected observations.)
> 1. First ping: Wireshark shows an **ARP request (broadcast)** "Who has 10.0.T.N? Tell 10.0.T.C", then the **ARP reply (unicast)**, then **ICMP echo request/reply**. `ip neigh` shows the neighbour's entry appear as **REACHABLE**, later **STALE** when unused, refreshed while pinging.
> 2. After the neighbour changes its MAC: your cache still holds the **old MAC** → your echo requests go to a MAC nobody has → **no replies** for a while. When the entry is re-checked (**DELAY/PROBE** state, unicast ARP to the old MAC fails) it becomes **FAILED/INCOMPLETE**, a new **broadcast ARP** request is sent, the reply brings the **new MAC**, and pings work again. If the neighbour's system sends a **gratuitous ARP** after the change, the update is immediate.
> 3. Lesson: ARP trusts whatever it hears → this is the basis of **ARP spoofing** (ex. 3.3).

## ✅ Can I…?
- [ ] list the tasks of the network layer and explain "narrow waist"
- [ ] explain why logical addresses are needed
- [ ] explain **ARP** step by step and how **NDP** differs (solicited-node multicast); build a solicited-node address
- [ ] recognize address **classes** A–E from the first byte, list the drawbacks of classes
- [ ] reproduce the **CIDR table** /24–/32 (mask byte, subnets, hosts)
- [ ] compute **network, first/last host, broadcast, number of hosts** for any IP/mask in binary
- [ ] decide **direct vs. via router** with the AND test
- [ ] name the three **private ranges** and both **link-local** prefixes
- [ ] fill in a **NAT** message table; explain CGNAT and why IPv6 doesn't need NAT
- [ ] explain **MTU** and fragmentation rules (DF, only receiver reassembles)
- [ ] **shorten and expand** IPv6 addresses; write IPv6 + port in a URL
- [ ] classify IPv6 addresses by prefix (ULA, link-local, loopback, unspecified, GUA, multicast, anycast)
- [ ] build an **IPv4-mapped** IPv6 address
- [ ] name the IPv4 header fields with sizes; say what IPv6 removed and why
- [ ] explain **ICMP** types 0, 3, 8, 11 and how **traceroute** uses TTL
- [ ] explain **DHCP**, **link-local + DAD** and **SLAAC** step by step

## 🔗 Sources
Script: [compnet-ws26-06.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-06.pdf) (Network Layer – Internet Protocol, 1 Dec 2026) · Sheet 4 ex. 3–9 (official answers in [compnet-ws25-exercise-08.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-08.pdf), same sheet; subnet and IPv6 results also checked with Python `ipaddress`) · Sheet 4 ex. 1–2 → [[CN 04 Data Link MAC and Error Control]] · Previous: [[CN 04 Data Link MAC and Error Control]] · [[CN Formula Sheet]] · Cards: [[CN-05 Network Layer IP]] · Plan: [[00 CompNet Plan]]
