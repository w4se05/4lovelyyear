---
title: 'Data Link Layer: Framing, Ethernet Frames, MAC Addresses, Bridges and Switches, Loops and STP'
aliases:
  - CN 03
course: Computer Networks
code: CN 03
type: note
lecture: 4
source: WS2627/CompNet/Lect/compnet-ws26-04.pdf
sheet: '3, exercises 1–5 and 7 (checked 8 Dec 2026 against the official answers in WS26 exercise session 06: all match; ex. 7 research has no official answer)'
status:
up: "[[00 CompNet Plan]]"
prev: "[[CN 02 Physical Layer]]"
next: "[[CN 04 Data Link MAC and Error Control]]"
clueless: "[[CN 03 Data Link Framing and Switching - Clueless]]"
cards:
  - "[[CN-03 Framing and Switching]]"
tags:
  - cn
  - note
---

# CN 03 — Data Link Layer: Framing and Switching

> [!nav] ↑ [[00 CompNet Plan|Plan]] · ← [[CN 02 Physical Layer|CN 02]] · → [[CN 04 Data Link MAC and Error Control|CN 04]] · 🐣 [[CN 03 Data Link Framing and Switching - Clueless|Clueless version]] · 🃏 [[CN-03 Framing and Switching|Cards CN-03]]

> [!abstract] The big picture
> The physical layer delivers a raw **bit stream**. The data link layer turns it into **frames** and moves them between **directly connected** devices (the same link or LAN). Its five tasks:
> 1. **Framing**: encapsulate network-layer packets into frames; find where each frame starts and ends.
> 2. **Addressing**: physical (**MAC**) addresses.
> 3. **Media access**: coordinate who may send on a shared medium → [[CN 04 Data Link MAC and Error Control]].
> 4. **Error control**: detect and maybe correct errors → CN 04.
> 5. **Flow control**: don't send faster than the receiver can take.
>
> This note covers framing, the Ethernet frame, MAC addresses, and how **bridges/switches** learn, forward and avoid **loops** with the **Spanning Tree Protocol (STP)**.

> [!info] Exam focus
> - ==Byte stuffing (BISYNC)==: mark the payload in a hex frame; un-stuff DLE sequences.
> - ==Bit stuffing (HDLC)==: stuff a 0 after every five 1s, and destuff.
> - ==Ethernet frame==: fields with sizes, min. and max. size, why a minimum size, interframe gap (96 bit times).
> - ==MAC address==: 48 bit, OUI, I/G bit, broadcast `FF-FF-FF-FF-FF-FF`, MAC spoofing.
> - ==Learning bridge==: what is in the table, what happens on an unknown destination; forwarding strategies.
> - ==Loops and STP==: why loops are fatal in Ethernet, ==root bridge election==, ==designated bridges==, and the =="which ports/bridges are unused"== figure task.
> - The script's closing questions (in ✍️ Practice below).

---

## 1. The data link layer

| | |
|---|---|
| **Tasks** | framing · addressing · media access · error control · flow control |
| **Devices** | **bridge, switch**, modem |
| **Protocols** | **Ethernet, WLAN, Bluetooth, PPP** |
| **PDU** | **frame** |

> [!definition] Two sublayers
> - **MAC** (Media Access Control) sublayer: lower half; addressing and access to the medium.
> - **LLC** (Logical Link Control) sublayer: upper half; interface to the network layer (e.g. PPP runs on the LLC).

^def-two-sublayers

---

## 2. Framing

- **Sender:** encapsulates network-layer **packets** into **frames**.
- **Receiver:** must **split the bit stream** from the physical layer back into frames.
- Problem: frames have **varying length**, so the receiver must know **where each frame starts and ends**.

### 2.1 Four ways to mark frame borders

| Method | Idea | Advantage | Drawback / example |
|---|---|---|---|
| **Character count** | a **length field** in the header says how many bytes follow | simple | if the **count is corrupted**, the receiver **loses track** of all following frames. Example: DEC's **DDCMP** (1974, DECnet), field *Count* |
| **Byte / character stuffing** | **control characters** mark start and end; such characters inside the payload are **escaped** | frames are self-delimiting | **tied to a character encoding** (e.g. ASCII). Example: IBM **BISYNC** (1960s) |
| **Bit stuffing** | a **flag bit pattern** marks start and end; the sender **inserts extra bits** so the flag never appears in the payload | **works with any character encoding**; guarantees the flag never occurs in the payload | small overhead. Example: **HDLC**, used by **PPP** |
| **Line code violations** | use **illegal signals** of the physical layer's line code as borders | no overhead in the data | depends on the line code. Example: **Token Ring** (Differential Manchester) |

### 2.2 Byte / character stuffing (BISYNC)
**Problem with sentinel characters:** an upper layer may want to send exactly those bytes in its payload.
**Solution:** the **sender stuffs** an escape character before them; the **receiver removes** the stuffed characters before passing the payload up.

BISYNC frame layout:
`SYN SYN | SOH | header | STX | payload | ETX | CRC`

| Character | Meaning | Hex |
|---|---|---|
| **SYN** | marks the start of a frame (synchronization) | 16 |
| **SOH** | Start Of Header | 01 |
| **STX** | Start Of Text = start of payload | 02 |
| **ETX** | End Of Text = end of payload | 03 |
| **DLE** | Data Link Escape | 10 |

> [!definition] Stuffing rule
> Inside the payload: an **ETX** byte is sent as **DLE ETX** (`10 03`); a **DLE** byte is sent as **DLE DLE** (`10 10`).
> **Receiver:** after STX, read bytes. `10` means "the next byte is data, whatever it is". A **bare** `03` (not preceded by an escaping `10`) ends the payload.

^def-stuffing-rule

**Drawback:** strongly tied to the character encoding. Newer link-layer protocols are **bit-oriented** so that any encoding can be used.

> [!example]- Worked example: mark the payload (sheet 3, ex. 1, matches the official answer, WS26 session 06)
> Each frame starts `16 16 01 99 98 97 96 95 02`: two SYN, SOH, header `99 98 97 96 95`, STX. The payload ends at the first unescaped `03`; the 2 bytes after it are the checksum.
>
> | Frame | Payload on the wire | Payload after destuffing | Checksum |
> |---|---|---|---|
> | 1. …02 **A1 A2 A3 A4 A5** 03 A0 B7 | A1 A2 A3 A4 A5 | A1 A2 A3 A4 A5 | A0 B7 |
> | 2. …02 **05 04 10 03 02 01** 03 76 35 | 05 04 10 03 02 01 | 05 04 **03** 02 01 | 76 35 |
> | 3. …02 **10 03 10 10 10 03** 03 92 55 | 10 03 10 10 10 03 | **03 10 03** | 92 55 |
> | 4. …02 **10 10 10 10 10 03 01 02 A1** 03 99 B2 | 10 10 10 10 10 03 01 02 A1 | **10 10 03** 01 02 A1 | 99 B2 |
>
> Trap in frame 4: read in **pairs**: `10 10` → 10, `10 10` → 10, `10 03` → 03 (escaped, **not** the end), then `01 02 A1`, then the bare `03` ends it. Note that `01` and `02` inside the payload need no escaping; only ETX and DLE do.

### 2.3 Bit stuffing (HDLC / PPP)
- Each frame **begins and ends** with the flag **01111110** (six 1s).
- **Sender:** after **five consecutive 1s** in the data, insert a **0**.
- **Receiver:** after **five 1s followed by a 0**, remove the 0. (Five 1s followed by a 1 = flag or error.)
- So the payload can never contain six 1s in a row → the flag can't appear inside.

> [!warning] Counting rules that cost points
> - Count 1s **across byte borders**; the spaces in the task are only for reading.
> - After a stuffed 0 the counter **restarts at 0**. So 10 ones in a row become `11111 0 11111 0`.
> - Stuff even if the next data bit is already a 0 (`111110` → `1111100`). The receiver always removes the 0 after five 1s, so the sender must always insert it.

> [!example]- Worked example: stuff these sequences (sheet 3, ex. 2, matches the official answer, WS26 session 06, and a script)
> Stuffed bits shown as **(0)**:
> 1. `01111110 10100111 11111000 11110010 10011111 10111111 11100101`
>    → `011111(0)10 10100111 11(0)111000 11110010 10011111(0) 1011111(0)1 11100101` (56 → 60 bits)
> 2. `00111111 01110001 11110011 11111100 10101010 11001111 11100001`
>    → `0011111(0)1 01110001 1111(0)0011 111(0)11100 10101010 11001111 1(0)1100001` (56 → 60 bits)
> 3. 56 ones → a **0 after every five 1s**: `11111(0)11111(0)…` → 11 stuffed bits, **56 → 67 bits**.

### 2.4 Line code violations
- Use **signals the line code never produces** as frame borders.
- **Token Ring** uses **Differential Manchester**, where a level change happens inside **every** bit cell. Its **starting delimiter** byte contains **4 line code violations** (cells without that change); the **ending delimiter** (second-last byte) contains the same 4 violations.

---

## 3. The Ethernet (IEEE 802.3) frame

| Field                                        | Size          | Purpose                                                                                                     |
| -------------------------------------------- | ------------- | ----------------------------------------------------------------------------------------------------------- |
| **Preamble**                                 | 7 B           | `10101010` $\times\ 7$ (0x55, LSb first). **Synchronizes the receiver's clock**, helps find the frame start |
| **SFD** (start frame delimiter)              | 1 B           | `10101011` (0xD5): "the frame starts now"                                                                   |
| **Destination MAC**                          | 6 B           | receiver                                                                                                    |
| **Source MAC**                               | 6 B           | sender                                                                                                      |
| *VLAN tag* (optional, IEEE 802.1Q / 802.1ad) | 4 B           | includes a **12-bit VLAN ID** and a **3-bit priority**                                                      |
| **Type**                                     | 2 B           | network-layer protocol: **0x0800 IPv4**, **0x86DD IPv6**, **0x0806 ARP**                                    |
| **Payload**                                  | **46–1500 B** | the packet; max. 1500 B = **MTU**                                                                           |
| **Pad**                                      | 0–46 B        | fills up to the minimum frame size                                                                          |
| **Checksum (FCS)**                           | 4 B           | **32-bit CRC** over all fields **except preamble and SFD**                                                  |

> [!definition] Sizes (as in the script)
> - **Minimum frame: 72 bytes** (8 B preamble+SFD + 64 B frame). The pad field is used to reach it.
> - **Maximum frame: 1526 bytes** incl. preamble and SFD (8 + 6 + 6 + 2 + 1500 + 4), **1530 bytes** with VLAN tag.
> - Max. payload **1500 bytes** = the **MTU** (Maximum Transfer Unit).
> - **Why a minimum size?** It is required for **collision detection** (CSMA/CD): a sender must still be sending when a collision signal returns. See [[CN 04 Data Link MAC and Error Control]].

^def-sizes-as-in-the-script

> [!example]- Check: where do 72 and 1526 come from?
> - Min: $\underbrace{7 + 1}_{\text{preamble, SFD}} + \underbrace{6 + 6 + 2}_{\text{header}} + \underbrace{\mathbf{46}}_{\text{min. payload incl. pad}} + \underbrace{4}_{\text{FCS}} = \mathbf{72}\,\textbf{B}$. Without preamble/SFD = **64 B** (the number in fragment-free switching).
> - Max: 7 + 1 + 6 + 6 + 2 + **1500** + 4 = **1526 B**; +4 VLAN tag = **1530 B**.

### 3.1 Interframe spacing (interframe gap)
- The **minimum idle time** between two frames: **96 bit times (12 bytes)**.
  - 10 Mbps: **9.6 µs** · 100 Mbps: **0.96 µs** · 1 Gbps: **96 ns**.
- Formula: $\text{gap} = \dfrac{96\,\text{bit}}{\text{data rate}}$.
- Some devices allow a **reduced gap**: **higher data rate**, but the receiver may **fail to detect frame borders** → more errors.

---

## 4. MAC addresses

> [!definition] MAC address
> - The **physical network address**, whose format is defined by the data link protocol. (Logical addresses such as IP are defined by the network layer.)
> - IEEE 802 MAC addresses are **48 bits (6 bytes)**, written in hex with dashes or colons: `00-16-41-52-DF-D7`.
> - Formed from IEEE's **EUI** numbering spaces: **EUI-48** (Ethernet, WLAN, Bluetooth) and **EUI-64** (FireWire, 6LoWPAN, Zigbee). The format is shared by other IEEE 802 standards (WLAN, FDDI).

^def-mac-address

### 4.1 Structure
| Part | Bits | Meaning |
|---|---|---|
| **OUI** (Organizationally Unique Identifier) | first **24** | the **manufacturer** (e.g. `00-00-0C` Cisco, `00-03-93` Apple, `00-02-B3` Intel, `08-00-2B` DEC) |
| Device part | last 24 | chosen by the vendor → **$2^{24} = 16\,777\,216$** addresses per OUI |

- **I/G bit** (Individual/Group) = the **least significant bit of the first byte**:
  - 0 → **unicast** (one receiver);
  - 1 → **multicast / broadcast** (a group).
- **Broadcast address:** all 48 bits = 1 → **`FF-FF-FF-FF-FF-FF`**. **Every device in the LAN (broadcast domain)** receives it.
- Group frames are **sent once** but the switch **forwards them on several (maybe all) ports**.

> [!example]- Is it unicast or multicast?
> Look at the **first byte**, last bit: `01-00-5E-…` → 0x01 = 0000 000**1** → **multicast**. `00-16-41-…` → 0x00 → **unicast**. `33-33-…` → 0x33 = 0011 001**1** → multicast (IPv6). `FF-…` → broadcast.

### 4.2 Uniqueness and security
- Each address is meant to be **permanently assigned** and (in theory) **unique**, but it can usually be **changed by software**.
- WLAN access points often use **MAC filters**, but their security is **low**: anyone can change their address to an allowed one = **MAC spoofing**.
- Linux:
  - `ip link` (or `ifconfig`): own MAC address(es);
  - `ip neigh`: neighbours' MAC addresses (mostly routers);
  - `ip link set dev <if> address <MAC>`: set a MAC address.

---

## 5. Bridges and switches

### 5.1 Devices
- Physical-layer devices (repeater, hub) only **extend** a physical network.
- **Bridge**: connects **different physical networks**, often of different technologies. Has **$\geq 2$ ports**.
- **Switch** = a bridge with **more than 2 ports**.
- Bridges and switches **check frames via the checksum**, and they work **transparently** (hosts don't notice them).
- **Virtual bridges** exist in software (connecting VMs or several NICs of one host).
- Example: a **WLAN bridge** connects devices with RJ45 jacks (printers, desktops, consoles) to a WLAN.

### 5.2 Learning bridges
A "dumb" bridge forwards **every** frame to **all** other ports. A **learning bridge** only forwards where needed.

> [!definition] How learning works
> 1. At boot the **forwarding table is empty**.
> 2. For every received frame, store **(source MAC → port it arrived on)**, with an **expiry time (TTL)**.
> 3. To forward, look up the **destination MAC**:
>    - entry found on **another port** → send **only there**;
>    - entry found on **the same port** → **drop** (the receiver already got it on that segment);
>    - **no entry** (or broadcast) → **send on all ports except the incoming one** (flooding).
> 4. The table is **never guaranteed complete**. That's fine: it is only an **optimization**.

^def-how-learning-works

Admins could maintain tables by hand, but usually don't need to. **Managed switches** allow advanced configuration.

> [!example]- Worked example: learning step by step
> A bridge with port 1 (hosts A, B, C) and port 2 (hosts X, Y, Z). Table empty.
> 1. A → X: learn **A = 1**. X unknown → flood to port 2.
> 2. X → A: learn **X = 2**. A known on port 1 → forward to port 1 only.
> 3. B → A: learn **B = 1**. A is on port 1, the same port the frame came from → **don't forward**.
> 4. Y → FF-FF-FF-FF-FF-FF: learn **Y = 2**. Broadcast → forward to port 1.

### 5.3 Forwarding strategies
| Strategy | Forwards when… | Trade-off |
|---|---|---|
| **Store-and-forward** | the **whole frame** is received, buffered and its **checksum checked** | no broken frames; highest latency |
| **Cut-through** | the **destination address** has been received | lowest latency; broken frames are forwarded |
| **Adaptive cut-through** | cut-through, until an **error threshold** is reached → switches to store-and-forward | adapts to the line quality |
| **Fragment-free cut-through** | the **first 64 bytes** arrived without error | filters collision fragments (< 64 B), still fast |

---

## 6. Loops and the Spanning Tree Protocol

### 6.1 Why loops are a problem
- Redundant links are built on purpose (**backup** for cable failures), but they create **loops**.
- On the data link layer **only one path per destination** may exist at a time. Otherwise:
  - frames are **duplicated** and arrive several times;
  - performance drops, up to **total network failure**.
- **Ethernet has no TTL / hop limit**, so a looping frame **circulates forever** (until the tables learn the destination). Broadcasts are never "learned", so a broadcast in a loop never stops: a **broadcast storm**.

> [!example]- The script's 3-switch loop
> Switches 1, 2, 3 are connected in a triangle; tables empty. A (on switch 1, port 1) sends to B.
> 1. Switch 1 learns A = port 1; B unknown → copies to ports 2 and 3.
> 2. Switches 2 and 3 learn A, don't know B → each floods, including to each other.
> 3. Two copies return to switch 1, on ports 2 and 3. Switch 1 **re-learns A twice** (wrong ports now) and forwards each copy again.
> 4. Each frame of A causes **2 copies circulating forever**. More frames → the network floods and collapses.

### 6.2 Spanning tree
> [!definition] Spanning tree
> A network of several physical networks is a **graph** that may contain cycles. A **spanning tree** is a **subgraph that covers all nodes but has no cycles**, because some edges have been removed.
> **STP** (Spanning Tree Protocol) computes it: bridges **disable single ports** until the network is a cycle-free tree.
> - Developed in the **1980s by Radia Perlman at DEC**; standard **IEEE 802.1D**.
> - **Dynamic**: if a bridge fails, a new spanning tree is computed.

^def-spanning-tree

### 6.3 Bridge ID
- **8 bytes**, unique per bridge.
- **IEEE version:** **bridge priority (2 B)** + **MAC address (6 B)** of the bridge's port with the lowest port ID.
  - Priority: **0–65 535**, set by the admin, **default 32 768**.
- **Cisco extension (Extended System ID)**: one spanning tree **per VLAN**. The 2 priority bytes are split:
  - **4 bits priority** → only 16 values: **0 or a multiple of 4096** (0, 4096, …, 57 344, 61 440);
  - **12 bits Extended System ID = the VLAN ID** (same as the VLAN tag) → **4096 VLANs**.

### 6.4 How STP works
Bridges exchange **BPDUs** (Bridge Protocol Data Units) with bridge IDs and path costs, sent in the payload of Ethernet frames to neighbouring bridges.

> [!definition] The algorithm, step by step
> 1. **Root bridge** = the bridge with the **lowest bridge priority**. Tie → **lowest MAC address**. (In short: the **lowest bridge ID** wins.)
> 2. **Root port** of every other bridge = its port with the **lowest path cost to the root**. Path cost = **sum of the costs of the networks** on the way (count hops if no costs are given).
> 3. **Designated bridge** of every network = the attached bridge with the **lowest path cost to the root**. It forwards that network's frames towards the root. Tie → **lower bridge ID**.
>    - The root bridge is designated for **all networks attached to it**.
> 4. **Ports used**: every root port and every port to a network the bridge is designated for. **All other ports are blocked.** A bridge with no designated network carries no traffic: it is **unused**.

^def-the-algorithm-step-by-step

> [!example]- Worked example: STP figure (sheet 3, ex. 5, matches the official answer, WS26 session 06 p. 50: B4 and B6 unused, B3 port to H blocked)
> Connections read from the figure (bridge → networks):
> - **B1**: A, B, D, G · **B2**: G, H · **B3**: B, I, H · **B4**: B, G, I, H · **B5**: C, D, E, F · **B6**: A, B, C, D
>
> Assumption: all priorities equal, so the **smaller number = smaller ID**.
> 1. **Root bridge = B1** (smallest ID). B1 is designated for **A, B, D, G**; all its ports are used.
> 2. Every other bridge touches one of A, B, D, G → every root path cost = **1 hop**.
> 3. Remaining networks:
>    - **C** (B5 or B6, both cost 1) → tie → **B5**.
>    - **E, F** → only **B5**.
>    - **H** (B2, B3, B4, all cost 1) → **B2**.
>    - **I** (B3 or B4, both cost 1) → **B3**.
> 4. Root ports: **B2 → G**, **B3 → B**, **B5 → D**.
>
> **Not used:**
> - **Bridge B4** (designated for nothing): all its ports (B, G, H, I) blocked.
> - **Bridge B6** (designated for nothing): all its ports (A, B, C, D) blocked.
> - **B3's port to H** (B2 is designated for H).
>
> **Resulting tree:** B1–{A, B, D, G}; B5 (via D)–{C, E, F}; B2 (via G)–H; B3 (via B)–I. All 9 networks reached, no cycle.

---

## ✍️ Practice (exercise sheet 3, ex. 1–5 and 7 + script summary, answers hidden)
Ex. 6 (media access control) is in [[CN 04 Data Link MAC and Error Control]].

> [!question]- 1. Mark the payload: `16 16 01 99 98 97 96 95 02 10 03 10 10 10 03 03 92 55`
> Payload on the wire `10 03 10 10 10 03` → after destuffing **03 10 03**. Checksum `92 55`.

> [!question]- 2. Stuff: `0111 1111 1111 0110` (spaces only for reading)
> `0111110 111110 10110`: after the first five 1s insert 0, after the next five 1s insert 0 → **011111011111010110** (16 → 18 bits).

> [!question]- 3. Destuff the received stream `0111110111110010` (HDLC).
> Remove each 0 that follows five 1s: 011111**0**11111**0**010 → **01111111111010**.

> [!question]- 4. Which addresses does the data link layer define, and what are they called? Who receives `FF-FF-FF-FF-FF-FF`? What is MAC spoofing?
> **Physical** network addresses = **MAC addresses**. **All devices in the LAN** (broadcast domain). MAC spoofing = **changing your MAC address by software**, e.g. to pass a MAC filter.

> [!question]- 5. Purpose of bridges? Bridge vs. switch? Learning vs. dumb bridge?
> Bridges **connect physical networks** (often of different technologies) at layer 2. A switch is a bridge with **$>2$ ports**. Learning bridges forward frames **only to the port where the receiver is**, a dumb bridge floods everything → less load.

> [!question]- 6. What is stored in a forwarding table, and what happens without an entry?
> **MAC address → port** (with an expiry time). Without an entry the frame is **sent on all ports except the incoming one**.

> [!question]- 7. Why avoid loops? Which protocol? What is a spanning tree? How is the root bridge chosen?
> Loops **duplicate frames that circulate forever** (no TTL in Ethernet) → overload and failure. **STP** (IEEE 802.1D). A spanning tree is a **cycle-free subgraph that covers all nodes**. Root = **lowest bridge ID**: lowest **priority**, tie → lowest **MAC**.

> [!question]- 8. Root bridge drill: B1 priority 32 768, MAC …01 · B2 priority 4096, MAC …09 · B3 priority 4096, MAC …02. Which is root?
> B2 and B3 tie on priority 4096 (lower than 32 768) → lower MAC → **B3**.

> [!question]- 9. Ethernet: sizes of preamble, SFD, addresses, type, payload, FCS? Min. and max. frame size and why a minimum? Interframe gap at 100 Mbps?
> $7 + 1 + 6 + 6 + 2 + (46\text{–}1500) + 4$ (+ 4 VLAN tag). **72 B min.** (for **collision detection**), **1526 B max.** (1530 with VLAN). Gap **96 bit times $= 0.96\,\mu\text{s}$**.

> [!question]- 10. Name the 4 forwarding strategies.
> **Store-and-forward** (whole frame, check CRC) · **cut-through** (after the destination address) · **adaptive cut-through** (switches to store-and-forward above an error threshold) · **fragment-free** (after the first 64 bytes).

> [!question]- 11. Research (sheet 3, ex. 7, my answers): 802.11ad? RFC 7668 builds on? Four bonded 100BASE-T NICs? MTU > 1500 bytes?
> **802.11ad ("WiGig")**: **60 GHz** band, up to about **7 Gbit/s**, **very short range** (one room), **beamforming**. **RFC 7668** reuses the **6LoWPAN** RFCs: **RFC 4944** (IPv6 over 802.15.4), **RFC 6282** (header compression), **RFC 6775** (neighbour discovery optimization), plus IPv6 basics like **RFC 4862** (address autoconfiguration). **Bonding**: up to **400 Mbit/s** combined; a single connection often still gets only 100 Mbit/s (depends on the bonding mode). **MTU > 1500 B**: **jumbo frames**.

> [!question]- 12. Script summary: tasks and sublayers? How are frames marked? What does a frame contain? MAC address properties? How does switching work? Loops and their fix?
> Framing, addressing, media access, error control, flow control; **MAC + LLC**. **Character count, byte stuffing, bit stuffing, line code violations.** Preamble, SFD, dest/src MAC, (VLAN), type, payload, pad, CRC. **48 bit, OUI + device part, I/G bit, broadcast FF…FF, changeable.** **Learning table** (source MAC → port), forward / filter / flood. **Duplicated, endlessly circulating frames** → **STP** builds a loop-free tree.

## ✅ Can I…?
- [ ] list the 5 data link tasks, the devices, protocols and the MAC/LLC sublayers
- [ ] explain the 4 framing methods with one example protocol and one drawback each
- [ ] **mark the payload in a BISYNC frame** and **bit-stuff / destuff an HDLC stream** without mistakes
- [ ] draw the **Ethernet frame** with field sizes; derive **72 / 1526 / 1530**; compute the interframe gap
- [ ] read a MAC address: OUI, I/G bit, broadcast; explain MAC spoofing and why MAC filters are weak
- [ ] simulate a **learning bridge** and name the 4 forwarding strategies
- [ ] explain why loops are fatal, and run **STP** on a figure: root, root ports, designated bridges, blocked ports
- [ ] build a Cisco bridge ID (priority multiple of 4096 + VLAN ID)

## 🔗 Sources
Script: [compnet-ws26-04.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-04.pdf) · Sheet 3 (solutions not published yet; answers here are my own and were checked with a script where computable) · Previous: [[CN 02 Physical Layer]] · Next: [[CN 04 Data Link MAC and Error Control]] · [[CN Formula Sheet]] · Plan: [[00 CompNet Plan]]
