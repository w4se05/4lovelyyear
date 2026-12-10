---
title: Network Layer IP (explained from zero)
aliases:
  - CN 05 Clueless
course: Computer Networks
code: CN 05
type: clueless
companion-to: "[[CN 05 Network Layer IP]]"
assumes: CN 01–04, original and Clueless versions
up: "[[00 CompNet Plan]]"
prev: "[[CN 04 Data Link MAC and Error Control - Clueless]]"
next: "[[CN 06 Network Layer Routing - Clueless]]"
tags:
  - cn
  - clueless
---

# CN 05 — Network Layer: Internet Protocol, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[CN 05 Network Layer IP]] · **Assumes you know:** CN 01–04 (layers, ports, bits/bytes/hex, MAC addresses, broadcast/multicast, frames, XOR, CRC).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: subnet calculations need **byte ↔ binary conversion** and the **AND** operation, and IPv6 needs hex. All explained there.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[CN 04 Data Link MAC and Error Control - Clueless]] · Next: [[CN 06 Network Layer Routing - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Turning a byte (0–255) into 8 bits and back
A byte's 8 positions are worth, from left to right: **128, 64, 32, 16, 8, 4, 2, 1**.
- **Binary → number:** add the values where there's a 1. `01100100` = 64 + 32 + 4 = **100**.
- **Number → binary:** walk through 128, 64, 32 … 1. If what's left is at least that big, write **1** and subtract it; otherwise write **0**.
  - Example 100: 128? no → 0 · 64? yes → 1 (36 left) · 32? yes → 1 (4 left) · 16? no → 0 · 8? no → 0 · 4? yes → 1 (0 left) · 2? no → 0 · 1? no → 0 → **`01100100`**.
  - Example 31: 0, 0, 0, then 16, 8, 4, 2, 1 all fit → **`00011111`**.
- The largest byte is `11111111` = 255. That's why each part of an IPv4 address goes from 0 to 255.

### 0.2 AND: keep only where both are 1
**AND** compares two bits: the result is **1 only if both are 1**.

| $a$ | $b$ | $a$ AND $b$ |
|---|---|---|
| 0 | 0 | 0 |
| 0 | 1 | 0 |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

- Applied to two bit rows position by position: `01100100` AND `11110000` = `01100000`.
- **Why it's useful ("masking"):** where the second row (the **mask**) has a **1**, the bit of the first row is **kept**; where the mask has a **0**, the bit is **forced to 0**. Like a stencil: only the holes let paint through.

### 0.3 Hex ↔ number for one byte
- Hex → number: **first symbol × 16 + second symbol** (A = 10 … F = 15). `83` = 8 × 16 + 3 = 131. `F6` = 15 × 16 + 6 = 246.
- Number → hex: divide by 16. The result is the first symbol, the remainder the second. 107 ÷ 16 = 6 remainder 11 → `6B`.

### 0.4 The slash notation "/n"
- "/24", "/10", "/64" after an address = "**the first $n$ bits are the fixed network part**". You'll meet it all over this lecture ([[#4.4 CIDR|§4.4]], [[#5. IPv6|§5]]).

### 0.5 Reading the sequence diagrams
The original contains `mermaid` diagrams; Obsidian draws them as **sequence diagrams**:
- each **participant** (a computer, a router) is a **column**;
- each **arrow** is a message, and time runs **from top to bottom**;
- a solid arrow = a request or a message; a **dashed** arrow = a reply;
- the boxes labelled "Note" are comments.

---

## The two opening boxes, decoded
- **Big picture:** layer 2 (CN 03–04) only connects devices **on the same link**, using MAC addresses fixed to the hardware. The **network layer** (layer 3) joins **many separate networks into one big internet** ("inter-networking"). It needs three things:
  - **logical addresses** (IP addresses) that say *where* a device sits in the network, independent of its hardware ([[#2. Addressing|§2]]);
  - **address resolution**: finding the MAC address that belongs to an IP address on the local link, so the frame can be addressed (**ARP** for IPv4, **NDP** for IPv6; [[#3. Address resolution ARP and NDP|§3]]);
  - **forwarding** by **routers**, plus **routing** (choosing the best path; next lecture).
- **"Narrow waist"** → [[#1. Tasks of the network layer|§1]]. **IPv4 is "exhausted"**: there are no unused addresses left to hand out. The workarounds are **CIDR** ([[#4.4 CIDR|§4.4]]), **private addresses** ([[#4.7 Private networks|§4.7]]) and **NAT** ([[#4.8 Network Address Translation (NAT)|§4.8]]); the real fix is **IPv6** ([[#5. IPv6|§5]]). **ICMP** ([[#7. ICMP|§7]]) carries error and test messages; **DHCP** and **SLAAC** ([[#8. Address autoconfiguration|§8]]) set up addresses automatically.
- **Exam focus:** the **subnet calculation** ([[#4.6 Subnet calculation (the exam task)|§4.6]]) is the most likely calculation. Also: CIDR table and classes ([[#4.3 Address classes (historic)|§4.3–4.4]]), private and link-local ranges ([[#4.7 Private networks|§4.7]], [[#8.3 Link-local addresses|§8.3]]), ARP vs. NDP ([[#3. Address resolution ARP and NDP|§3]]), NAT tables ([[#4.8 Network Address Translation (NAT)|§4.8]]), IPv6 writing rules and types ([[#5. IPv6|§5]]), header fields ([[#6. Packet structure|§6]], including the protocol numbers 1 = ICMP, 6 = TCP, 17 = UDP), ICMP (especially types 0, 3, 8 and 11) and traceroute ([[#7. ICMP|§7]]), DHCP and SLAAC ([[#8. Address autoconfiguration|§8]]).

---

## 1. Tasks of the network layer
- **Inter-networking:** connect different networks into one.
- **Logical addresses:** give every device an IP address.
- **Forward packets** from network to network, and find the **best path** (**routing**).
- Device: the **router**. Protocols: **IPv4** and **IPv6** (the RFC numbers are just the IDs of their official documents; CN 01).

**The "narrow waist", explained:** draw all protocols as an hourglass. At the bottom many link technologies (Ethernet, Wi-Fi, DSL…); at the top many applications; in the narrow middle **only IP**. Every application runs *over IP*, and IP runs *over every link technology*. So new apps and new cables can be invented independently, as long as both speak IP. That's why the Internet could grow so fast.

---

## 2. Addressing

### 2.1 Why logical addresses?
**Picture:** a **MAC address** is like a **passport number**: it stays with the person forever, wherever they go. An **IP address** is like a **postal address**: it says *where* someone lives, it's organised in a **hierarchy** (country → city → street → house), and it changes when they move.
- If the Internet used MAC addresses, a router would need a list of **every single device in the world**, because MAC numbers say nothing about location. With IP addresses, a router only needs to know where **networks** are ("all addresses starting with … are that way"), like a postal sorting centre that only looks at the city.
- With logical addresses you can also **swap a device** (new network card = new MAC) and keep the same IP address.
- Typing addresses into every device by hand isn't wanted → **automatic configuration** ([[#8. Address autoconfiguration|§8]]).

### 2.2 Format and address space
- **Address space** = how many different addresses a scheme can express at all.
- **IPv4:** 32 bits = 4 bytes → $2^{32}$ ≈ 4.3 billion addresses. Fewer than there are people (and devices) on Earth: hence "exhausted". Written in **dot-decimal**: each byte as a number 0–255 ([[#0.1 Turning a byte (0–255) into 8 bits and back|§0.1]]), separated by dots: `198.51.100.23`.
- **IPv6:** 128 bits = 16 bytes → $2^{128} \approx 3.4 \cdot 10^{38}$ (a number with 39 digits: practically unlimited). Written as **8 blocks of 4 hex symbols** (each block = 16 bits, a "**hexadectet**"), separated by colons: `2001:0db8:0000:0000:0000:ff00:0042:8329`.
- `198.51.100.0/24` and `2001:db8::/32` are reserved **for documentation**: they never belong to a real device, so books and slides use them in examples.

---

## 3. Address resolution: ARP and NDP
**The problem:** your computer wants to send a packet to an IP address on the same local network. But on the cable, frames are addressed by **MAC address** (CN 03). So it must first find out: **which MAC address belongs to this IP address?**

### 3.1 ARP (IPv4)
**ARP** (*Address Resolution Protocol*) asks the whole room. Picture someone shouting in an office: "Who is Anna? Please tell Ben!", and only Anna answers Ben directly.
1. Host A sends a **broadcast frame** (to `ff:ff:ff:ff:ff:ff`, [[CN 03 Data Link Framing and Switching#4.1 Structure|CN 03 §4.1]]): "Who has IP address X?"
2. **Every** device on the LAN receives it and compares X with its own IP address.
3. Only the device that owns X answers, by **unicast** (directly to A): "X is at my MAC address."
4. A notes the pair (IP X → that MAC) in its **cache** ([[#3.3 Neighbor cache (ARP cache)|§3.3]]), so it doesn't have to ask again next time.

(ARP was written for IPv4 over Ethernet, but the idea works on other technologies too.)

### 3.2 NDP (IPv6)
**NDP** (*Neighbor Discovery Protocol*) does the same job for IPv6, but more politely: instead of shouting to **everyone** (broadcast), it calls a **small group** (multicast) that contains the owner. It's part of **ICMPv6** ([[#7. ICMP|§7]]).
- **The trick, the solicited-node group:** each device automatically joins a multicast group built from the **last 24 bits** (last 6 hex symbols) of its own address. The group address = the fixed prefix `ff02::1:ff` + those last 6 hex symbols. (The original writes the fixed part as `ff02::1:ff00:0/104`: "/104" = the first 104 of the 128 bits are fixed, [[#0.4 The slash notation "/n"|§0.4]]; the last 24 come from the device's address.)
- A device looking for someone sends a **Neighbor Solicitation (NS)** ("who has this address?") to that group. Only the few devices whose address ends with the same 24 bits receive it, not the whole LAN.
- The owner answers with a **Neighbor Advertisement (NA)** ("that's me, here's my MAC").
- **Example:** address `fd04:2342:815:1:6770:37ca:7a5c:f408` → last 24 bits = last 6 hex symbols = `5c f408` → group **`ff02::1:ff5c:f408`**.
- "Routers and nodes can also send advertisements **proactively**" = without being asked, like announcing yourself when you enter a room.

### 3.3 Neighbor cache (ARP cache)
- A small table in every computer that **remembers** recent answers, so not every packet needs a new question.
- Each entry: which **layer-3 protocol** (e.g. IPv4), the **IP address**, the **MAC address**, and a **lifetime** (how long the entry stays valid). The operating system sets the lifetime and **extends** it while the entry is in use.
- Show it in Linux with `arp -n` or `ip neighbour` (short `ip neigh`).

**The ARP vs. NDP table, decoded:**
- **Sent as:** ARP asks by broadcast; NDP by solicited-node multicast. Both answer by unicast.
- **Protocol:** ARP is its own protocol sitting directly on layer 2 (its frames carry the type value **0x0806**, [[CN 03 Data Link Framing and Switching#3. The Ethernet (IEEE 802.3) frame|CN 03 §3]]). NDP is part of **ICMPv6** and travels inside IPv6.
- **Extra functions of NDP:** finding routers (**RS/RA** = Router Solicitation / Router Advertisement), announcing the network **prefix** for SLAAC ([[#8.4 SLAAC (IPv6)|§8.4]]), **DAD** (Duplicate Address Detection: checking nobody else already uses your address, [[#8.3 Link-local addresses|§8.3]]), and **redirects** (a router telling a host "use that other router instead").
- **Load:** with ARP every host must look at every question; with NDP only the matching group does.

---

## 4. IPv4 networks

### 4.1 Network ID and host ID
- Every IPv4 address has two parts: a **network ID** at the front ("which network?") and a **host ID** at the back ("which device in it?"). Like a phone number: **area code** + **personal number**.
- All devices with the **same network ID** are in the **same network**.
- Shorter network part → more bits left for the host part → **more devices** fit into the network.

### 4.2 Netmask
- The **netmask** (subnet mask) is 32 bits that show **where the split is**: **1s mark the network part**, **0s mark the host part**. It's written like an IP address.
  - `255.255.0.0` = `11111111.11111111.00000000.00000000` → 16 network bits, 16 host bits.
  - `255.255.255.240` = `…11111111.11110000` → 28 network bits, 4 host bits (240 = 128 + 64 + 32 + 16 = `11110000`).
- A network can be split further (**subnetted**) by taking the first host bits as a **subnet ID** ([[#4.4 CIDR|§4.4]]).

**Two addresses in every network are reserved:**
- **Network address:** all host bits **0**. It names the network itself, not a device.
- **Broadcast address:** all host bits **1**. A packet to it reaches **all** devices in the network.
- So with $h$ host bits there are $2^h$ addresses, but only **$2^h - 2$** can be given to devices.

### 4.3 Address classes (historic)
Before 1993, the split point was fixed by the **first bits** of the address:

| Class | First bits | First byte | Network / host bits | Meaning |
|---|---|---|---|---|
| **A** | `0` | 0–127 | 7 (+ the leading 0) / 24 | 128 huge networks of ~16.7 million addresses each |
| **B** | `10` | 128–191 | 14 / 16 | 16 384 medium networks of 65 536 |
| **C** | `110` | 192–223 | 21 / 8 | 2 million small networks of 256 |
| **D** | `1110` | 224–239 | — | **multicast** (CN 01) |
| **E** | `1111` | 240–255 | — | **reserved** for experiments |

- **Recognise the class from the first byte:** 0–127 A · 128–191 B · 192–223 C · 224–239 D · 240–255 E.
- Class A really has only 126 usable networks: `0.x` and `127.x` are reserved. **127.x.x.x** is **loopback**: an address meaning "**this computer itself**" (used to talk to yourself, like `localhost` in [[CN 01 Basics#5. Lab measuring throughput (sheet 1, ex. 10; sheet 0 basics)|CN 01 §5]]).
- **Why classes were dropped:** they're rigid; they **waste addresses** (a class C network for 2 devices wastes 253 addresses; a class B for 256 devices wastes more than 64 000); class C is too small for many organisations while only 128 class A networks exist; moving devices to another class is a lot of work.

### 4.4 CIDR
**CIDR** (*Classless Inter-Domain Routing*, 1993): the split can be at **any** bit. You write the address plus a slash and the **number of network bits** (= the number of 1s in the mask): `192.168.178.0/24` means mask `255.255.255.0`.

**The /24–/32 table, explained.** Start with a /24 (one last byte free for hosts) and move the split to the right, bit by bit, inside that last byte:
- **Last mask byte:** the mask byte made of the 1s so far: `10000000` = 128, `11000000` = 192, `11100000` = 224, then 240, 248, 252, 254, 255.
- **Subnet bits:** how many bits of the old host byte now belong to the network.
- **Number of subnets:** $2^{\text{subnet bits}}$.
- **Host bits:** what's left (8 − subnet bits).
- **Addresses per subnet:** $2^{\text{host bits}}$.
- **Usable hosts:** $2^{\text{host bits}} - 2$ (minus network and broadcast address).

**The two tricks in the tip box:**
- The mask bytes grow by adding the next smaller power of two: 128, 128 + 64 = 192, + 32 = 224, + 16 = 240, + 8 = 248, + 4 = 252, + 2 = 254, + 1 = 255.
- **Block size** (addresses per subnet) $= 256 - \text{mask byte}$. /28 → mask byte 240 → blocks of 16. Subnets then start at 0, 16, 32, 48, …

**The slide example:** a class B network (16 host bits) with mask `255.255.248.0` = /21. The third byte 248 = `11111000`: the first **5** bits of the old host part become the **subnet ID**; **11** bits (3 + 8) remain for hosts.

### 4.5 Subnets and routing: the AND test
Before sending, a device decides: **"is the destination in my own network, or must the packet go through the router?"**
- It computes **its own mask AND the destination address** ([[#0.2 AND keep only where both are 1|§0.2]]). The mask wipes out the host bits, leaving only the destination's network address.
- **Same as my own network address** → same subnet → send **directly** (use ARP to get the destination's MAC).
- **Different** → send to the **router** (the **default gateway** = the router your device sends everything to that isn't local), which passes it on. Then you use ARP for the **router's** MAC.

**The slide example:** you are `192.168.178.12/24`.
- To `192.168.42.123`: AND `255.255.255.0` → `192.168.42.0`. That's not your `192.168.178.0` → **via the router**.
- To `192.168.178.23`: AND → `192.168.178.0` = yours → **direct**.

### 4.6 Subnet calculation (the exam task)
**The recipe, in plain steps:**
1. Write the IP address and mask in binary. Only the **"interesting" byte** needs real work: the one where the mask is neither 255 (copy the IP byte unchanged) nor 0 (the result is 0).
2. **Network address** = IP AND mask: the host bits become 0.
3. **Broadcast address** = the network address with all host bits set to 1.
4. **First host** = network address + 1. **Last host** = broadcast − 1.
5. **Number of hosts** = $2^h - 2$, where $h$ = the number of 0s in the mask.

**The three worked examples (151.175.31.100), slowly.** In binary: 31 = `00011111`, 100 = `01100100` ([[#0.1 Turning a byte (0–255) into 8 bits and back|§0.1]]).
- **a) mask 255.255.254.0 (/23).** The interesting byte is the 3rd: 254 = `11111110`.
  - Network: 31 AND 254 = `00011111` AND `11111110` = `00011110` = **30**, and the 4th byte becomes 0 → **151.175.30.0**.
  - Host bits: the **last bit of the 3rd byte** plus **all 8 of the 4th byte** = 9 bits. Setting all of them to 1: 3rd byte `00011111` = 31, 4th byte 255 → broadcast **151.175.31.255**.
  - First host 151.175.30.**1**, last host 151.175.31.**254**. Hosts: $2^9 - 2 = 510$.
- **b) mask 255.255.255.240 (/28).** The interesting byte is the 4th: 100 AND 240 = `01100100` AND `11110000` = `01100000` = **96**. Block size $256 - 240 = 16$, so this subnet covers 96 to 111.
  - Network .96, first host .97, last host .110, broadcast .111. Hosts $2^4 - 2 = 14$.
- **c) mask 255.255.255.128 (/25).** 100 AND 128 = 0 (100 is below 128, so its first bit is 0). Block size 128: the subnet covers 0 to 127.
  - Network .0, first .1, last .126, broadcast .127. Hosts $2^7 - 2 = 126$.

**The three typical mistakes, explained:**
- The network and broadcast addresses are **never** given to a device.
- When the split falls **inside the 3rd byte** (like /23), the subnet spans **two** values of the 3rd byte (30 and 31), so the broadcast is x.y.**31**.255, not x.y.30.255.
- Don't forget the **−2** when counting hosts.

### 4.7 Private networks
- Three address ranges are set aside (by the IETF, in RFC 1918) for **private networks**: homes, offices, schools. **The Internet never routes them**: a packet from or to such an address is not passed on in the public Internet. So everyone can reuse them inside their own network.

| Range | Short (CIDR) | Addresses |
|---|---|---|
| 10.0.0.0 – 10.255.255.255 | 10.0.0.0/8 | about 16.7 million |
| 172.16.0.0 – 172.31.255.255 | 172.16.0.0/12 | about 1 million |
| 192.168.0.0 – 192.168.255.255 | 192.168.0.0/16 | 65 536 |

- Your home router almost certainly gives out `192.168.x.x` addresses.
- **The 172 trap:** /12 means the first 12 bits are fixed: the whole first byte (8 bits) plus 4 bits of the second byte. The second byte's mask is `11110000` (240), so it runs from 16 (`00010000`) to 31 (`00011111`). **172.32.0.1 is already public.**

### 4.8 Network Address Translation (NAT)
**The problem:** there aren't enough **public** IPv4 addresses (addresses that work on the Internet) for every device, so homes use **private** ones. But private addresses aren't routed on the Internet. How do those devices reach websites?

**Picture a company switchboard:** the company has **one public phone number**. Inside, every employee has an **extension**. When an employee calls out, the receptionist notes "the call on line 61000 belongs to extension 5000". When the answer comes back on line 61000, she puts it through to extension 5000.

**NAT does exactly that:**
- For each **outgoing** packet, the router swaps the **private source address and port** for **its own public address** and a port it picks. (Ports identify programs; [[CN 01 Basics#3.2 ISO/OSI model|CN 01 §3.2]].)
- It writes the pair into its **NAT table**: "private 192.168.0.10:5000 ↔ public 203.0.113.7:61000".
- **Replies** come back to the public address and port. The router looks them up in the table and passes them to the right private device. The **ports are the key** of the table: they tell the replies apart.
- From outside, the whole home network looks like **one single device** with one public address.

**The diagram's four messages:**
1. Client → router (inside): source `192.168.0.10:5000`, destination `198.51.100.80:443` (a web server; port 443 = HTTPS).
2. Router → server (outside): source swapped to `203.0.113.7:61000`; destination unchanged.
3. Server → router: a reply simply **swaps** source and destination: from `198.51.100.80:443` to `203.0.113.7:61000`.
4. Router → client: destination swapped back to `192.168.0.10:5000`.

- **CGNAT** (*Carrier-Grade NAT*): some **ISPs** (*Internet Service Providers*, the companies that sell Internet access) put NAT on their **whole** network, so customers don't even get one public address.
- NAT can happen **several times** along one path.
- **IPv6** has enough addresses for everyone, so NAT isn't needed. NAT has one **security side effect**: devices inside aren't directly visible or reachable from the Internet.
- **The fill-in rule:** inside (LAN side) you see private address:port; outside (WAN side, *wide area network* = the Internet side) you see the router's public address and its translated port; the **server's** address and port never change; replies swap source and destination.

### 4.9 Fragmentation
- Every link technology has an **MTU** (*Maximum Transmission Unit*, [[CN 03 Data Link Framing and Switching#3. The Ethernet (IEEE 802.3) frame|CN 03 §3]]): the largest payload one frame can carry = the largest IP packet that link accepts. Ethernet 1500 bytes; Wi-Fi 2312; **PPPoE** (*PPP over Ethernet*, used for DSL) at most 1492; ISDN (CN 02) 576; FDDI (CN 01) 4352.
- **Fragmentation** = cutting a packet that's too big into smaller pieces (**fragments**), and gluing them back together later. Like splitting a big parcel into several boxes that fit the post's size limit.

**The rules:**
- A **router** (or the sender itself) may cut a packet if the next link's MTU is too small **and** cutting isn't forbidden.
- IPv4 has a **"Don't Fragment" (DF) flag**. If a router would need to cut but DF is set, it **throws the packet away** and reports back with an ICMP message (type 3, code 4; [[#7. ICMP|§7]]).
- **Only the final receiver** glues the pieces together; routers on the way never do.
- If not all pieces arrive within a few seconds, the receiver **throws all of them away**.
- **IPv6 routers never cut packets.** Only the sender may, using an extension header ([[#6.2 The IPv6 header|§6.2]]).

**The fragmentation example**, explained. A 4000-byte packet = 20-byte header + 3980 bytes of data must cross Ethernet (MTU 1500).
- Each fragment needs its **own** 20-byte header, so at most $1500 - 20 = 1480$ data bytes fit. That's also a multiple of 8 ($1480 = 185 \times 8$), which matters because the **offset field counts in 8-byte steps** (it has only 13 bits, [[#6.1 The IPv4 header|§6.1]]).
- Fragment 1: data bytes 0–1479, offset 0, **MF = 1** (*More Fragments*: "more pieces follow").
- Fragment 2: data bytes 1480–2959, offset $1480 / 8 = 185$, MF = 1.
- Fragment 3: the remaining $3980 - 2960 = 1020$ bytes, offset $2960 / 8 = 370$, **MF = 0** (last piece).
- All three carry the **same Identification** number, so the receiver knows they belong together.

---

## 5. IPv6

### 5.1 Why a new IP?
- IPv4's packet format has weaknesses, modern hardware made some of its design choices pointless, and the **addresses are used up**.
- History: 1992 the IETF group **IPng** ("IP next generation") collects proposals · 1995 IPv6 specified · 2011 all major operating systems ready · 2023 about 40 % of Google's users reach it over IPv6.

**The improvements table, decoded:**
- **Addressing:** practically unlimited addresses; simpler hierarchies; one network socket ("interface") normally has **several addresses** at once (e.g. a link-local and a global one).
- **Administration:** devices **configure themselves** (SLAAC, [[#8.4 SLAAC (IPv6)|§8.4]]) without extra servers; renumbering a whole network is easier.
- **Security:** **IPsec** as a built-in extension: **authentication** (proof of who sent it), **integrity** (proof it wasn't changed), **confidentiality** (encryption).
- **Format:** a lean header of **fixed size**, plus optional **extension headers** chained behind it; **no checksum** and **no fragmentation by routers** → routers work faster.
- **Mobility:** better **multicast** and **anycast** ([[CN 01 Basics#1.6 Cast schemes|CN 01 §1.6]]) and support for devices that move between networks.

### 5.2 Writing IPv6 addresses
**Shortening (rules from RFC 5952):**
1. Drop **leading zeros** inside each block: `0db8` → `db8`, `0000` → `0`.
2. Replace **one** stretch of consecutive all-zero blocks by **`::`**. Only **once** per address: with two `::`, nobody could tell how many zero blocks each one stands for.
3. If there are several zero stretches, shorten the **longest** (tie → the first one).

Example: `2a01:04f9:001a:9508:0000:0000:0000:0001` → drop leading zeros → `2a01:4f9:1a:9508:0:0:0:1` → three zero blocks become `::` → **`2a01:4f9:1a:9508::1`**.

**Expanding:** an address always has 8 blocks. Count the blocks you see; the `::` stands for **8 minus that number** of `0000` blocks. Then pad every block to 4 symbols.
Example: `2001:db8::1` shows 3 blocks → `::` = 5 zero blocks → `2001:0db8:0000:0000:0000:0000:0000:0001`.

**IPv6 in web addresses:** a web address can carry a **port** after a colon (`…:8080`). But IPv6 addresses are full of colons, so the address goes in **square brackets** and the port outside: `http://[2001:500:1::803f:235]:8080/`.

**The two slide questions:**
- "Port in `123.456.789.1:80`?" — a trap: 456 and 789 are above 255, so this isn't a valid IPv4 address at all.
- "Port in `abcd::1:80`?" — that string is **itself a complete IPv6 address** (`abcd:0:0:0:0:0:1:80`), so you **can't tell** whether 80 is a port. That's exactly why the brackets exist: `[abcd::1]:80`.

"IP address or domain name + port = the address of a **network service**": e.g. `http://127.0.0.1:80` = the web server on this computer, port 80. Well-known ports like 80 (web) can be left out.

### 5.3 Structure of an IPv6 address
- **Prefix** (usually the first 64 bits): **which network**.
- **Interface identifier** (the rest): **which device** in that network. It can be computed automatically, typed in by hand, or handed out by **DHCPv6** ([[#8.2 DHCP|§8.2]]'s IPv6 version).
- **Modified EUI-64:** one automatic method turns the device's 48-bit MAC address (EUI-48, [[CN 03 Data Link Framing and Switching#4. MAC addresses|CN 03 §4]]) into a 64-bit interface ID.

**The privacy problem:** if the MAC is built into the IP address, your device carries the **same interface ID into every network** it joins (home, café, university). Websites could **track** it everywhere. Two fixes:
- **RFC 4941 "privacy extensions":** the interface ID is **random and changes over time** (temporary addresses).
- **RFC 7217:** the interface ID is computed from a **secret** plus the network: **stable** inside one network, but **different in every network**, so it can't be linked across them.

### 5.4 IPv6 address types
Recognised by the **prefix** (the first bits; [[#0.4 The slash notation "/n"|§0.4]]):

| Type | Prefix | Plain meaning |
|---|---|---|
| **Unique local (ULA)** | `fc00::/7`, in practice starting with **fd** | the IPv6 version of **private** addresses ([[#4.7 Private networks\|§4.7]]): only used inside private networks |
| **Link-local** | `fe80::/10` | valid only **on the local link** (the local cable or Wi-Fi), **never routed**. Every IPv6 device has one |
| **Loopback** | `::1/128` | "this computer itself" (IPv4: 127.0.0.1) |
| **Unspecified** | `::/128` | "I have no address yet" (all zeros) |
| **Global unicast (GUA)** | everything else; currently `2000::/3` (addresses starting with 2 or 3) | normal public addresses, routed worldwide |
| **Multicast** | `ff00::/8` (starting with **ff**) | groups. `ff02::1` = **all devices** on the link, `ff02::2` = **all routers** on the link (`ff01::` = this device only, `ff05::` = the whole site) |
| **Anycast** | taken **from the unicast range** | one address placed on several devices; the **nearest** one answers |

- How to read the prefixes: `/7` = the first 7 bits are fixed. `fc` = `1111 1100` and `fd` = `1111 1101` share their first 7 bits, so `fc00::/7` covers both. `fe80::/10` covers addresses from `fe80` to `febf`.
- **No broadcast in IPv6.** "Everyone on the link" is the multicast group **`ff02::1`**. `ping ff02::1%eth0` pings everyone; the `%eth0` says **which network socket** to use, because link-local and link-scoped addresses exist separately on every socket.

### 5.5 IPv6 networks and IPv4 inside IPv6
- IPv6 uses the same `/n` notation. A single device can be written as `/128` (all 128 bits fixed).
- **RIRs** (*Regional Internet Registries*: the bodies handing out address blocks per world region, e.g. RIPE NCC for Europe, [[CN 01 Basics#4. Historical background|CN 01 §4]]) give ISPs and big operators a **/32 or /48**; they split it up; **end customers** usually get a **/64** or **/56**.

**IPv4-mapped IPv6 address** = an IPv4 address written inside IPv6:
- the prefix is 80 zero bits followed by 16 one bits (`::ffff`) = **96 bits** (the slide writes "bytes"; it means bits), then the 32-bit IPv4 address.
- Example `131.246.107.35`: convert each byte to hex ([[#0.3 Hex ↔ number for one byte|§0.3]]): 131 = `83`, 246 = `F6`, 107 = `6B`, 35 = `23` → **`::FFFF:83F6:6B23`**, also allowed as `::ffff:131.246.107.35`.

**NAT64 + DNS64** lets an **IPv6-only** device reach an **IPv4-only** server:
- **DNS** ([[CN 01 Basics#3.1 TCP/IP (DoD) model|CN 01 §3.1]]) stores two kinds of records: an **A record** (name → IPv4 address) and an **AAAA record** (name → IPv6 address).
- The device asks for the server's IPv6 address (AAAA). The server only has an IPv4 address (A). The **DNS64** server then **invents** an IPv6 address that has the IPv4 address built into it and returns that.
- The device sends to that invented address; the **NAT64 gateway** recognises it, pulls out the IPv4 address, and translates the traffic between IPv6 and IPv4.

---

## 6. Packet structure

### 6.1 The IPv4 header
**Reading the drawing:** each row is 32 bits wide (the numbers 0, 8, 16, 24, 31 along the top are bit positions). A field's width shows how many bits it takes. The header is read row by row, left to right.

| Field | Bits | Plain explanation |
|---|---|---|
| **Version** | 4 | 4 for IPv4, 6 for IPv6 |
| **IHL** (*IP Header Length*) | 4 | how long the header is, counted in **4-byte words**. IHL 5 → $5 \times 4 = 20$ bytes (the minimum). It tells the receiver where the payload starts |
| **DiffServ** | 8 | **priority**, for **QoS** (*Quality of Service*: treating urgent traffic like video calls better). Its exact meaning was redefined several times (the RFC numbers) |
| **Total length** | 16 | header + payload in bytes. 16 bits can count up to $2^{16} - 1 = 65\,535$, the largest possible packet |
| **Identification** | 16 | a number for this packet; all its fragments keep it ([[#4.9 Fragmentation\|§4.9]]) |
| **Flags** | 3 | **DF** (don't fragment) and **MF** (more fragments follow) |
| **Fragment offset** | 13 | where this fragment belongs in the original, in 8-byte steps |
| **Time To Live (TTL)** | 8 | originally meant seconds; in practice a **hop counter**: each router **subtracts 1**, and at **0** the packet is **thrown away**. That stops packets from circling forever (exactly what Ethernet lacks, [[CN 03 Data Link Framing and Switching#6.1 Why loops are a problem\|CN 03 §6.1]]) |
| **Protocol ID** | 8 | what's inside: **1 = ICMP**, **6 = TCP**, **17 = UDP** |
| **Header checksum** | 16 | a checksum over the **header only**. Since every router changes the TTL, **every router** must check it, recompute it and write it back |
| **Source / destination address** | 32 + 32 | the original sender and the **final** receiver (they don't change on the way, except with NAT) |
| **Options / padding** | variable | rarely used extras (e.g. a timestamp); **padding** = filler zeros so the header length is a multiple of 32 bits |
| **Payload** | | the data from the transport layer (a TCP or UDP segment) |

### 6.2 The IPv6 header
- Always exactly **40 bytes** (320 bits). New features are added as a **chain of extension headers** behind it. **Removed** compared with IPv4: IHL (not needed, the size is fixed), the fragmentation fields, the **checksum**, options and padding.

| Field | Bits | Plain explanation |
|---|---|---|
| **Version** | 4 | 6 |
| **Traffic class** | 8 | priority (like DiffServ) and congestion signals (*congestion* = traffic jams in the network) |
| **Flow label** | 20 | marks packets that belong to the same **flow** (e.g. one video call), so routers can treat them alike |
| **Payload length** | 16 | size of everything after the fixed header, extension headers included (0 if a special "jumbo" option is used for huge packets) |
| **Next header** | 8 | what comes next: an extension header, or the transport protocol (TCP 6, UDP 17). Replaces IPv4's Protocol ID |
| **Hop limit** | 8 | replaces TTL, same idea |
| **Source / destination address** | 128 + 128 | |

**The comparison table, in one line each:** IPv4's header size varies (20–60 bytes), IPv6's is fixed at 40 · IPv4 checks a checksum at every hop; IPv6 has none (layer 2 and the transport layer check anyway), so routers are faster · IPv4 routers may fragment; in IPv6 only the sender may, and routers drop too-big packets and report "packet too big" · options → extension headers · TTL → hop limit · Protocol ID → Next header.

---

## 7. ICMP
- **ICMP** (*Internet Control Message Protocol*) carries **test, control and error messages** for IP. It's part of IP's family but travels **inside IP packets** (Protocol ID 1). **ICMPv4** goes with IPv4, **ICMPv6** with IPv6 (and NDP is part of ICMPv6, [[#3.2 NDP (IPv6)|§3.2]]).
- Every router and computer can handle ICMP, but many are configured to **ignore some ICMP** (e.g. not answer pings) for "**perceived security**": it feels safer, even if it doesn't help much.
- If an ICMP message itself gets lost, **nothing** is reported (no error messages about error messages, which could snowball).
- Typical moments: a router throws away a packet because it doesn't know where to send it; fragments went missing; the TTL ran out. **ping** (a command that checks whether a device answers) uses ICMP **echo request / echo reply**.

**The type/code table:** **Type** = the kind of message, **Code** = the precise reason.
- **0** echo reply = the answer to a ping.
- **3** destination unreachable, with codes: 0 network unreachable · 1 host unreachable · 2 protocol unreachable · **3 port unreachable** (no program listens on that port) · **4 fragmentation needed but DF set** ([[#4.9 Fragmentation|§4.9]]) · 13 blocked by a **firewall** (a filter that blocks unwanted traffic) at the destination.
- **5** redirect = "use a different router" (code 0 for a whole network, 1 for one host).
- **8** echo request = the ping itself.
- **11** time exceeded: code **0 = TTL ran out**; code 1 = not all fragments arrived in time.
- The numbers were defined in RFC 792; some were retired later. **IANA** (*Internet Assigned Numbers Authority*) keeps the official lists of all such numbers.

### 7.1 traceroute
**traceroute** shows the list of routers between you and a destination, using the TTL as a trick:
1. Send a packet with **TTL = 1**. The first router subtracts 1, gets 0, throws it away, and sends back "**time exceeded**" (type 11, code 0). That message comes **from** router 1, so now you know router 1's address.
2. Send with **TTL = 2**: router 1 passes it on, router 2 throws it away and reports → you learn router 2.
3. Keep increasing the TTL until the packet **reaches the destination**. traceroute aims at a port nobody uses, so the destination answers "**port unreachable**" (type 3, code 3): that's the signal you've arrived.
- The test packets can be UDP, TCP or ICMP echo. Each output line shows one router: its name, address, and the **round-trip time** (how long the answer took).

---

## 8. Address autoconfiguration

### 8.1 RARP (obsolete)
- A freshly started device has **no IP address**, and nobody wants to type addresses in by hand.
- **RARP** (*Reverse ARP*): a **RARP server** keeps a list "MAC → IP", and the device asks it "here's my MAC, what's my IP?"
- **Problem:** routers don't pass RARP questions on, so **every LAN needed its own RARP server**. Replaced by **DHCP**.

### 8.2 DHCP
**DHCP** (*Dynamic Host Configuration Protocol*), CN 01's "hotel reception handing out room numbers":
- The new device shouts **DHCP DISCOVER** (broadcast): "I need an address!"
- A DHCP server answers **DHCP OFFER**: an IPv4 address, plus usually the **subnet mask**, the **default router** and the **DNS server**, i.e. everything needed to get online.
- The full exchange is **DISCOVER → OFFER → REQUEST → ACK** ("**DORA**"): the device then formally requests the offered address, and the server confirms.
- The address is only **lent** for a **lease time** and must be **renewed** before it runs out (like renewing a library book).
- A **DHCP relay agent** in each subnet forwards the requests to one central DHCP server. That solves RARP's "one server per LAN" problem.

### 8.3 Link-local addresses
- An address that only works **inside the local network segment**: **not routed**, and only unique there.
- **IPv4: `169.254.0.0/16`**, **IPv6: `fe80::/10`**.
- IPv4 picks the host part **at random**; IPv6 can derive it from the MAC.
- **Duplicate Address Detection (DAD)** is **mandatory**: before using the address, the device checks nobody else on the link already has it (IPv4 uses ARP for that check).
- It's a **stopgap** until a real address arrives. If a Windows PC shows `169.254.x.x`, that almost always means "**DHCP didn't answer**".

### 8.4 SLAAC (IPv6)
**SLAAC** (*Stateless Address Autoconfiguration*): an IPv6 device builds its own address in five steps:
1. It makes a **trial link-local address**: `fe80::` + its interface ID ([[#5.3 Structure of an IPv6 address|§5.3]]). "Tentative" = not yet confirmed.
2. **DAD:** it sends a **Neighbor Solicitation** asking "does anyone have this address?"
3. **No answer** (no Neighbor Advertisement) → nobody has it → keep it.
4. It looks for the router: **Router Solicitation (RS)** ("any routers here?") → **Router Advertisement (RA)** ("I'm the router").
5. The RA contains the network's **prefix**. The device glues **prefix + interface ID** together → a **global, routable address**.
- **"Stateless"** = no server keeps a list of who has which address (unlike DHCP, which is "stateful").

---

## ✍️ The practice questions, decoded

**Script summary questions:**
1. **Why logical addresses** → [[#2.1 Why logical addresses?|§2.1]] (passport vs. postal address).
2. **What an IPv4 address looks like and contains** → [[#2.2 Format and address space|§2.2]] and [[#4.1 Network ID and host ID|§4.1–4.2]].
3. **What a subnet is** → [[#4.2 Netmask|§4.2]] and [[#4.5 Subnets and routing the AND test|§4.5]]: a piece of a network made by a longer mask; traffic between subnets goes through a router.
4. **Why a new IP** → [[#5.1 Why a new IP?|§5.1]].
5. **What NAT does** → [[#4.8 Network Address Translation (NAT)|§4.8]].
6. **ICMP's purpose** → [[#7. ICMP|§7]].
7. **Automatic configuration** → [[#8. Address autoconfiguration|§8]].

**Sheet 4** (the original checked every answer against the official solution, last year's exercise session 08, same sheet: all match):
- **3.1 ARP** → [[#3.1 ARP (IPv4)|§3.1]]. **3.2 ARP vs. NDP** → the decoded table in [[#3.3 Neighbor cache (ARP cache)|§3.3]]. **3.4 ARP cache** → [[#3.3 Neighbor cache (ARP cache)|§3.3]].
- **3.3 MAC spoofing and ARP/NDP:** neither ARP nor NDP checks whether an answer is **genuine**. An attacker can send fake answers ("that IP is at **my** MAC"). Other devices store the lie (**ARP spoofing**, also called **cache poisoning**) and send their traffic to the attacker, who can read it (**sniffing**) and pass it on unnoticed (**man-in-the-middle**: secretly sitting between two parties), or let it vanish (**denial of service**: making a service unusable). And if a device really changes its MAC, others keep using the old one until their cache entry expires. **SEND** (*Secure Neighbor Discovery*) could protect NDP, but is rarely used. The official short answer: "a requesting node may get **the same MAC address for multiple IP addresses**": the attacker's one MAC answers for several IPs (say, the router's and a colleague's), so all that traffic flows to the attacker.
- **4 Subnets** → [[#4.6 Subnet calculation (the exam task)|§4.6]], with these results for 151.175.31.100: /23 → network 151.175.30.0, hosts 151.175.30.1 to 151.175.31.254, broadcast 151.175.31.255 (510 hosts); /28 → network 151.175.31.96, hosts .97 to .110, broadcast .111 (14 hosts); /25 → network 151.175.31.0, hosts .1 to .126, broadcast .127 (126 hosts).
- **5.1 Private ranges** → [[#4.7 Private networks|§4.7]]. **5.2 Link-local prefixes** → [[#8.3 Link-local addresses|§8.3]].
- **5.3 Which are multicast?** Multicast = class D = first byte 224–239 → 224.1.2.3 and 234.23.23.23. (222 is class C, 242 class E.)
- **5.4 Spotting anycast:** from multicast, yes (prefix `ff`); from unicast, **not at all**: anycast addresses come from the unicast range and are anycast only because several devices are set up with them.
- **5.5 Ping everyone** → `ff02::1` ([[#5.4 IPv6 address types|§5.4]]), typed with the socket name: `ping ff02::1%eno2` (`eno2` is the name of one network socket on the lab computer).
- **5.6 `fd04:2342:0815:1:6770:37ca:7a5c:f408/64`** → starts with `fd` → a **unique local** (private) address: `fc00::/7` with its "locally assigned" bit set gives `fd00::/8`. Used inside one site or private network, never routed on the Internet. /64: the first 4 blocks are the prefix (`fd04:2342:815:1`; the leading 0 of `0815` may be dropped), the last 4 the interface ID (`6770:37ca:7a5c:f408`).
- **5.7 `ff02::1:ff5c:f408`** → the **solicited-node multicast** group of the address in 5.6 ([[#3.2 NDP (IPv6)|§3.2]]): the fixed prefix `ff02::1:ff00:0/104` plus the address's **last 24 bits**, `5c:f408`. NDP sends its neighbour solicitations (address lookups and duplicate checks) for that address to this group, so only devices whose address ends in `5c:f408` are disturbed.
- **6 NAT table:** the router's table row for Y is `192.168.178.115:57463 ↔ 77.182.8.252:60789`. The four messages:
  1. Y → router (inside the LAN): from `192.168.178.115:57463` to `65.108.193.50:443`;
  2. router → server A (the Internet): from `77.182.8.252:60789` to `65.108.193.50:443`: the router put in its public address and its own port;
  3. A → router: from `65.108.193.50:443` to `77.182.8.252:60789`: the reply swaps source and destination;
  4. router → Y: from `65.108.193.50:443` to `192.168.178.115:57463`: the router looked up its table and swapped back.
  - This matches the official table.
- **7.1 Shorten** ([[#5.2 Writing IPv6 addresses|§5.2]]: drop leading zeros in each block; replace the **longest** run of zero blocks with `::`, once):
  - `1080:0000:0000:0000:0007:0700:0003:316b` → **`1080::7:700:3:316b`**;
  - `2001:0db8:0000:0000:f065:00ff:0000:03ec` → **`2001:db8::f065:ff:0:3ec`**: only the **longer** zero run becomes `::`, the single zero block stays `0`;
  - `2001:0db8:3c4d:0016:0000:0000:2a3f:2a4d` → **`2001:db8:3c4d:16::2a3f:2a4d`**;
  - `2001:0c60:f0a1:0000:0000:0000:0000:0001` → **`2001:c60:f0a1::1`**;
  - `2111:00ab:0000:0004:0000:0000:0000:1234` → **`2111:ab:0:4::1234`**: the run of **three** zero blocks gets `::`, not the single one.
- **7.2 Expand:** count the written blocks; `::` stands for **8 minus that number** of zero blocks; then pad every block to 4 digits:
  - `2001::2:0:0:1` (5 written → 3 zero blocks) → `2001:0000:0000:0000:0002:0000:0000:0001`;
  - `2001:db8:0:c::1c` (5 written) → `2001:0db8:0000:000c:0000:0000:0000:001c`;
  - `1080::9956:0:0:234` (5 written) → `1080:0000:0000:0000:9956:0000:0000:0234`;
  - `2001:638:208:ef34::91ff:0:5424` (7 written → 1 zero block) → `2001:0638:0208:ef34:0000:91ff:0000:5424`;
  - `2001:0:85a4::4a1e:370:7112` (6 written → 2 zero blocks) → `2001:0000:85a4:0000:0000:4a1e:0370:7112`.
  - The original checked all ten with Python's `ipaddress` module (a built-in tool for handling IP addresses).
- **8.1 Why CRC can't be a digital signature:** a **digital signature** proves *who* made a document and that nobody changed it. A CRC (CN 04) uses no secret: anyone who changes the data can simply recompute a matching CRC, and it's easy to make different data with the same CRC. CRC protects against **accidents**, not **attackers**. Signatures need a **cryptographic hash** (a fingerprint function for which it's practically impossible to find two inputs with the same result) plus a **private key** (a secret only the signer has).
- **8.2 ARP for your own address:** a **gratuitous ARP** (or ARP probe): (a) if anyone answers, someone else already uses the address (duplicate detection); (b) it **announces** a new or changed IP ↔ MAC pair so everyone updates their caches.
- **8.3 What happened to IPv5?** Version number 5 was taken by an experimental protocol for real-time streams (**ST**, *Internet Stream Protocol*, 1979, and its 1990 version ST-II; RFC 1190 and 1819). It never caught on, and IPv4's successor got number 6 to avoid a clash.
- **8.4 The retired IPv6 scope:** **site-local** addresses (`fec0::/10`), dropped in 2004 (RFC 3879): "site" was too vague, and the same addresses were reused at many sites, causing clashes when networks merged. Replaced by unique local addresses (`fc00::/7`, RFC 4193).
- **9 The lab:** **Wireshark** is a program that shows every packet passing through your network socket; `watch ip neigh` re-runs `ip neigh` every 2 seconds so you can see the cache change live. (`10.0.T.N` etc. are placeholders for the lab's addresses.)
  - First ping: you see the ARP broadcast question, the unicast answer, then the ping messages. The cache entry appears as **REACHABLE** (recently confirmed), later turns **STALE** (old, needs re-checking before trusting it), and is refreshed while pinging.
  - When the neighbour changes its MAC: your cache still points at the **old** MAC → pings get no answer. The entry goes through **DELAY / PROBE** (re-checking) → **FAILED / INCOMPLETE** → a new broadcast question → the new MAC is learned → pings work again. A **gratuitous ARP** from the neighbour would fix it at once.
  - Lesson: ARP believes whatever it hears → the basis of ARP spoofing (3.3).

## ✅ The "Can I…?" list, decoded
Network layer tasks, narrow waist → [[#1. Tasks of the network layer|§1]] · logical addresses → [[#2. Addressing|§2]] · ARP, NDP, solicited-node → [[#3. Address resolution ARP and NDP|§3]] · classes → [[#4.3 Address classes (historic)|§4.3]] · CIDR table → [[#4.4 CIDR|§4.4]] · subnet calculation, AND test → [[#4.5 Subnets and routing the AND test|§4.5–4.6]] · private and link-local → [[#4.7 Private networks|§4.7]], [[#8.3 Link-local addresses|§8.3]] · NAT → [[#4.8 Network Address Translation (NAT)|§4.8]] · MTU, fragmentation → [[#4.9 Fragmentation|§4.9]] · IPv6 writing and types → [[#5.2 Writing IPv6 addresses|§5.2–5.4]] · IPv4-mapped → [[#5.5 IPv6 networks and IPv4 inside IPv6|§5.5]] · headers → [[#6. Packet structure|§6]] · ICMP, traceroute → [[#7. ICMP|§7]] · DHCP, DAD, SLAAC → [[#8. Address autoconfiguration|§8]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| A / AAAA record | DNS entry: name → IPv4 / name → IPv6 address |
| Address space | how many addresses a scheme can express |
| AND | 1 only if both bits are 1; used for masking |
| Anycast | one address on several devices; the nearest answers |
| ARP / ARP cache | IPv4 → MAC lookup by broadcast / its memory table |
| ARP spoofing / cache poisoning | faking ARP answers to redirect traffic |
| Broadcast address | all host bits 1: reaches every device in the network |
| CGNAT | NAT run by the ISP for all its customers |
| CIDR | classless addressing with "/prefix length" |
| Class A–E | the old fixed address classes |
| DAD | Duplicate Address Detection |
| Default gateway | the router a device sends all non-local traffic to |
| DF / MF flags | Don't Fragment / More Fragments |
| DHCP, DORA, lease, relay agent | automatic address handout; Discover-Offer-Request-Ack; loan period; forwarder to a central server |
| DiffServ / QoS | priority field / Quality of Service |
| DNS64 / NAT64 | helpers letting IPv6-only devices reach IPv4-only servers |
| Dot-decimal | IPv4 writing: 4 numbers 0–255 with dots |
| Extension header | optional extra header behind the IPv6 header |
| Firewall | filter that blocks unwanted traffic |
| Flow label | IPv6 field marking packets of one stream |
| Fragment / fragmentation | piece of a cut packet / cutting packets to fit the MTU |
| Fragment offset | where a piece belongs, in 8-byte steps |
| Global unicast (GUA) | public IPv6 address (`2000::/3`) |
| Gratuitous ARP | ARP for your own address: duplicate check or announcement |
| Hexadectet | one block of an IPv6 address (16 bits, 4 hex symbols) |
| Hop limit | IPv6's TTL |
| IANA | keeper of the Internet's official number lists |
| ICMP, ICMPv6 | test, control and error messages for IP |
| IHL | IPv4 header length in 4-byte words |
| Interface identifier | the device part of an IPv6 address |
| IPsec | IPv6 security extension |
| IPv4-mapped address | IPv4 address written as `::ffff:…` |
| ISP | Internet Service Provider |
| Link-local | valid only on the local link (169.254/16, fe80::/10) |
| Loopback | "this computer" (127.0.0.1, ::1) |
| Man-in-the-middle | attacker secretly sitting between two parties |
| Modified EUI-64 | interface ID built from the MAC address |
| MTU | largest packet a link accepts |
| Multicast (IPv6) | addresses starting `ff`; ff02::1 all nodes, ff02::2 all routers |
| NAT / NAT table | swapping private for public addresses / its record of the swaps |
| Narrow waist | IP as the single protocol in the middle of the stack |
| NDP, NS, NA, RS, RA | IPv6 neighbour discovery and its four messages |
| Neighbor cache | table of IP → MAC with lifetimes |
| Netmask | 1s = network part, 0s = host part |
| Network address | all host bits 0: names the network |
| Network ID / host ID | which network / which device |
| ping / traceroute | test whether a device answers / list the routers on the way |
| PPPoE | PPP over Ethernet (DSL) |
| Prefix | the network part of an address ("/n") |
| Private addresses | 10/8, 172.16/12, 192.168/16; not routed on the Internet |
| Privacy extensions | changing random IPv6 interface IDs |
| Protocol ID / Next header | which protocol is inside (1 ICMP, 6 TCP, 17 UDP) |
| RARP | obsolete "MAC → which IP?" protocol |
| RIR | Regional Internet Registry |
| SEND | Secure Neighbor Discovery |
| Site-local | retired IPv6 scope (fec0::/10) |
| SLAAC | IPv6 devices building their own address |
| Solicited-node multicast | small IPv6 group from the last 24 bits of an address |
| Subnet | part of a network with a longer mask |
| TTL | hop counter; packet dropped at 0 |
| Unique local (ULA) | private IPv6 (fc00::/7, mostly fd…) |
| Unspecified address | `::`, "no address yet" |
| Wireshark | tool that shows all network packets |

---
➡️ Now open [[CN 05 Network Layer IP]] and read it from the top. Next companion: [[CN 06 Network Layer Routing - Clueless]]
