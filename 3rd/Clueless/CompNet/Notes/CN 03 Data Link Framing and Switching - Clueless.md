---
title: Data Link Framing and Switching (explained from zero)
aliases:
  - CN 03 Clueless
course: Computer Networks
code: CN 03
type: clueless
companion-to: "[[CN 03 Data Link Framing and Switching]]"
assumes: CN 01–02, original and Clueless versions
up: "[[00 CompNet Plan]]"
prev: "[[CN 02 Physical Layer - Clueless]]"
next: "[[CN 04 Data Link MAC and Error Control - Clueless]]"
tags:
  - cn
  - clueless
---

# CN 03 — Data Link Layer: Framing and Switching, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[CN 03 Data Link Framing and Switching]] · **Assumes you know:** CN 01 and CN 02 (bits and bytes, binary numbers, layers, Manchester code, switches as "boxes that connect devices").
> 1. Read **[[#0. New tools for this lecture|§0]]** first: this lecture writes bytes in **hexadecimal**, and you need that to follow every example.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[CN 02 Physical Layer - Clueless]] · Next: [[CN 04 Data Link MAC and Error Control - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Hexadecimal ("hex"): a short way to write bytes
- A byte is 8 bits, e.g. `00010110`. Long rows of 0s and 1s are hard to read, so people write each **group of 4 bits as one symbol**.
- 4 bits give $2^4 = 16$ patterns, so we need 16 symbols: the digits **0–9**, then the letters **A–F** for the values 10–15. That's **hexadecimal** (base 16).

| Hex | 4 bits | Value | | Hex | 4 bits | Value |
|---|---|---|---|---|---|---|
| 0 | 0000 | 0 | | 8 | 1000 | 8 |
| 1 | 0001 | 1 | | 9 | 1001 | 9 |
| 2 | 0010 | 2 | | A | 1010 | 10 |
| 3 | 0011 | 3 | | B | 1011 | 11 |
| 4 | 0100 | 4 | | C | 1100 | 12 |
| 5 | 0101 | 5 | | D | 1101 | 13 |
| 6 | 0110 | 6 | | E | 1110 | 14 |
| 7 | 0111 | 7 | | F | 1111 | 15 |

- **One byte = exactly two hex symbols.** Example: `00010110` → split `0001 0110` → `1` and `6` → **16** (hex). `11111111` → `F F` → **FF**.
- To make clear a number is hex, it's often written with **0x** in front: `0x16`, `0xFF`. In the original's byte lists (like `16 16 01 99`), every pair is one byte in hex.
- Careful: hex `16` is **not** sixteen. It's $1 \times 16 + 6 = 22$. You'll rarely need the decimal value; you mostly need to recognise bytes and turn them into bits.

### 0.2 "Most" and "least" significant
- In a binary number, the bit on the **right end** is worth the least (1), so it's the **least significant bit (LSb)**. The bit on the **left end** is the **most significant bit (MSb)**.
- "**LSb first**" means a device sends the rightmost bit of each byte first, so on the wire the byte appears **mirrored**. That's why the original says the preamble byte 0x55 (`01010101`) appears on the wire as `10101010`.

### 0.3 Control characters
- Text is stored as bytes using a table like **ASCII** (CN 01): every letter has a number. The first few numbers of ASCII aren't letters but **control characters**: special "commands" that were meant to steer old teleprinters and data links: "start of text", "end of text", and so on. BISYNC ([[#2.2 Byte / character stuffing (BISYNC)|§2.2]]) uses five of them.

### 0.4 Graphs, cycles and trees (needed for §6)
- In maths, a **graph** is a set of **nodes** (dots) connected by **edges** (lines). A network drawing is a graph: devices are nodes, links are edges.
- A **cycle** (or **loop**) = a path along edges that comes back to where it started without reusing an edge.
- A **tree** = a connected graph with **no cycles**: there's exactly one route between any two nodes (like a family tree).
- A **subgraph** = what's left after you remove some edges or nodes.

---

## The two opening boxes, decoded
- **Big picture:** the physical layer (CN 02) only delivers a long, unbroken stream of bits. The **data link layer** (layer 2) cuts that stream into packages called **frames** and moves them between devices that are **directly connected** (on the same cable or the same LAN). It has five jobs: **framing** ([[#2. Framing|§2]]), **addressing** with MAC addresses ([[#4. MAC addresses|§4]]), **media access** (who may send now; CN 04), **error control** (spot damaged frames; CN 04) and **flow control** (don't send faster than the receiver can take in, like not pouring water faster than a funnel drains). This note covers framing, the Ethernet frame, MAC addresses, switches, and loops.
- **Exam focus:** hands-on tasks: decode a BISYNC frame ([[#2.2 Byte / character stuffing (BISYNC)|§2.2]]), stuff and unstuff bits ([[#2.3 Bit stuffing (HDLC / PPP)|§2.3]]), know the Ethernet frame fields and sizes ([[#3. The Ethernet (IEEE 802.3) frame|§3]]), read a MAC address ([[#4. MAC addresses|§4]]), simulate a switch learning ([[#5.2 Learning bridges|§5.2]]), and find which ports the Spanning Tree Protocol switches off ([[#6.4 How STP works|§6.4]]).

---

## 1. The data link layer
The original's table, decoded:
- **Tasks:** the five jobs above.
- **Devices:** **bridge** and **switch** ([[#5. Bridges and switches|§5]]), and the modem (CN 02).
- **Protocols:** **Ethernet**, **WLAN**, **Bluetooth**, **PPP** (*Point-to-Point Protocol*, for a direct line between exactly two devices).
- **PDU** (the name of the package on this layer, [[CN 01 Basics#3.2 ISO/OSI model|CN 01 §3.2]]): the **frame**.

**Two sublayers.** Layer 2 is itself split into two halves:
- **MAC** (*Media Access Control*), the **lower** half: deals with the medium: **addresses** and **who may send** on a shared cable or radio channel.
- **LLC** (*Logical Link Control*), the **upper** half: the **hand-over point to the network layer** above (layer 3). The original's example: PPP runs on the LLC.

---

## 2. Framing
- **Sender:** wraps each network-layer **packet** (CN 01's encapsulation) into a **frame**.
- **Receiver:** gets one endless stream of bits and must cut it back into frames.
- **The problem:** frames have **different lengths**, so the receiver needs a way to see **where each frame starts and ends**. Picture a text with no spaces, full stops or paragraphs: you need markers to find the sentences.

### 2.1 Four ways to mark frame borders

| Method | Everyday picture | What the original says, decoded |
|---|---|---|
| **Character count** | a parcel label saying "this parcel is 300 g" | a **length field** in the header says how many bytes follow. Simple. But if that number gets **damaged**, the receiver cuts in the wrong place and then **loses track of every frame after it**. Example: **DDCMP** (1974), a protocol of the computer maker **DEC** (*Digital Equipment Corporation*) for its network **DECnet**; the field is called *Count* |
| **Byte / character stuffing** | "quote … unquote" in speech | special **control characters** mark the start and end. If those characters also occur inside the data, they get a warning marker in front (**escaped**). Frames mark themselves. But it's **tied to one character table** (e.g. ASCII). Example: IBM's **BISYNC** (1960s) |
| **Bit stuffing** | the same idea, but at the level of single bits | a fixed **flag** bit pattern marks start and end; the sender **inserts extra bits** so the flag can never appear inside the data. **Works with any kind of data.** Costs a few extra bits. Example: **HDLC**, which **PPP** uses |
| **Line code violations** | a signal that is "impossible" in normal text, like a red page in a book | use a signal shape the line code ([[CN 02 Physical Layer#2. Data encoding in baseband line codes\|CN 02 §2]]) **never** produces in normal data as the border. **No extra data** needed, but it only works with a suitable line code. Example: **Token Ring** (which uses Differential Manchester) |

### 2.2 Byte / character stuffing (BISYNC)
**The idea with a story.** You and a friend agree that the word **END** means "message over". But what if the message itself contains the word END ("the END of the film")? Your friend would stop reading too early. Fix: you agree on a warning word, **ESC**: "ESC END" means "this END is just part of the message". And if the message contains ESC itself, you write "ESC ESC". The receiver removes each warning word and keeps the word after it. That's **escaping**, and adding the warning words is **stuffing**.

**The BISYNC frame layout:**
`SYN SYN | SOH | header | STX | payload | ETX | CRC`
- **SYN** (hex 16): "a frame is coming; synchronise" (sent twice).
- **SOH** (01): *Start Of Header*.
- **header**: addressing and control info.
- **STX** (02): *Start Of Text* = the payload (the actual data) starts.
- **payload**: the data.
- **ETX** (03): *End Of Text* = the payload is over.
- **CRC**: a 2-byte checksum (a number computed from the data to spot damage; explained in CN 04).
- **DLE** (10): *Data Link Escape*: BISYNC's warning byte (the "ESC" of the story).

**The stuffing rule:** inside the payload, a data byte `03` (which looks like ETX) is sent as `10 03`, and a data byte `10` (which looks like DLE) is sent as `10 10`.
**The receiver's rule:** after STX, read byte by byte. A `10` means "**the next byte is data, whatever it looks like**": drop the `10`, keep the next byte. A `03` **without** a `10` in front ends the payload.

**Drawback:** this only works if the data consists of characters from that table. Newer protocols therefore work with bits ([[#2.3 Bit stuffing (HDLC / PPP)|§2.3]]), so they can carry anything.

**The worked example (sheet 3, ex. 1), step by step.** Every frame starts with `16 16 01 99 98 97 96 95 02` = SYN, SYN, SOH, a 5-byte header (`99 98 97 96 95`), STX. After that comes the payload, and the 2 bytes after the payload's end are the checksum.
- **Frame 1:** `A1 A2 A3 A4 A5 03 A0 B7`. No `10` anywhere; the first `03` ends the payload. Payload `A1 A2 A3 A4 A5`; checksum `A0 B7`.
- **Frame 2:** `05 04 10 03 02 01 03 76 35`. Read: `05`, `04`, then `10` → the next byte (`03`) is data, keep `03`; then `02`, `01`; then a bare `03` → end. Payload after removing the escape: `05 04 03 02 01`. Checksum `76 35`.
- **Frame 3:** `10 03 10 10 10 03 03 92 55`. Read in pairs: `10 03` → data `03`; `10 10` → data `10`; `10 03` → data `03`; then a bare `03` → end. Payload: `03 10 03`. Checksum `92 55`.
- **Frame 4:** `10 10 10 10 10 03 01 02 A1 03 99 B2`. Pairs: `10 10` → `10`; `10 10` → `10`; `10 03` → `03` (escaped, so **not** the end!); then `01 02 A1`; then a bare `03` → end. Payload: `10 10 03 01 02 A1`. Checksum `99 B2`.
- **Why don't `01` and `02` need escaping?** Inside the payload, the receiver only watches for ETX (the end) and DLE (the warning). SOH and STX mean nothing there, so they can stand as they are.

### 2.3 Bit stuffing (HDLC / PPP)
- **HDLC** (*High-Level Data Link Control*) marks the start and end of each frame with the **flag** `01111110`: a 0, **six 1s**, a 0.
- **Sender's rule:** whenever the data has **five 1s in a row**, insert a **0** right after them.
- **Receiver's rule:** whenever it sees **five 1s followed by a 0**, it deletes that 0. (Five 1s followed by another 1 can only be a flag, or an error.)
- Result: the data on the wire **never** contains six 1s in a row, so a flag can never appear by accident inside a frame.

**The three counting traps, explained:**
- **Count across byte borders.** The spaces in a task (`0111 1111 …`) are only there to help you read. The wire has no spaces.
- **After a stuffed 0, start counting again from zero.** So ten 1s in a row become `11111 0 11111 0`: one 0 after the first five, and another after the next five.
- **Stuff even if a 0 comes next anyway.** `111110` becomes `1111100`. The receiver *always* deletes the bit after five 1s, so the sender must *always* put one there; otherwise the receiver would delete a real data bit.

**The worked example, first line, done slowly.** Data: `01111110 10100111 11111000 …`
- `0` then five `1`s → insert **(0)** → `011111(0)`; then the remaining `1` and `0` of the byte → first byte becomes `011111(0)10`.
- Next byte `10100111` ends with three 1s. The following byte starts `11…`: that's 3 + 2 = five 1s across the border → insert **(0)** → `11(0)111000`.
- And so on. Each **(0)** marks an inserted bit; 4 of them turn 56 bits into 60.
- **Second line**, watching the byte borders: `00111111` has five 1s after its two 0s → `0011111(0)1`. `01110001` ends with one 1 and `11110011` starts with four: 1 + 4 = five → `1111(0)0011`. That byte ends with two 1s and `11111100` starts with six: 2 + 3 = five → `111(0)11100` (the count restarts after the stuffed 0, so the remaining three 1s are fine). `11001111` ends with four 1s and `11100001` starts with a 1: 4 + 1 = five → `1(0)1100001`. Again 4 stuffed bits: 56 → 60.
- **Third line:** 56 ones in a row get a 0 after every five: after the 5th, 10th, …, 55th one = **11** extra zeros → 56 + 11 = **67 bits**.

### 2.4 Line code violations
- Idea: use a signal shape the line code **never** produces for normal data as the frame border, so it can't be confused with data.
- **Token Ring** uses **Differential Manchester** (a Manchester variant, [[CN 02 Physical Layer#2.3 Manchester code|CN 02 §2.3]]), where every bit cell normally contains a level change. Its **starting delimiter** (the first byte of a frame) contains **4 deliberate violations**: cells **without** that change, which ordinary data can never contain. The **ending delimiter** (the second-last byte) has the same 4 violations.

---

## 3. The Ethernet (IEEE 802.3) frame
An Ethernet frame is a fixed sequence of fields, like the boxes on a form. "B" = bytes.

| Field | Size | What it's for, in plain words |
|---|---|---|
| **Preamble** | 7 B | seven times `10101010`: a steady "tick-tock" so the receiver can **tune its clock** to the sender (CN 02's clock recovery) and notice a frame is coming. (Stored as 0x55 = `01010101`, but sent LSb first, so it shows on the wire as `10101010`, [[#0.2 "Most" and "least" significant\|§0.2]]) |
| **SFD** (*Start Frame Delimiter*) | 1 B | `10101011` (0xD5): the last two bits break the pattern: "**the frame starts now**" |
| **Destination MAC** | 6 B | the receiver's address ([[#4. MAC addresses\|§4]]) |
| **Source MAC** | 6 B | the sender's address |
| *VLAN tag* (optional) | 4 B | only present on networks split into **VLANs** (*virtual LANs*: one physical network divided into separate logical networks, standards 802.1Q / 802.1ad). Contains a **12-bit VLAN ID** (which virtual network) and a **3-bit priority** (how urgent) |
| **Type** | 2 B | which layer-3 protocol is inside: **0x0800 = IPv4**, **0x86DD = IPv6**, **0x0806 = ARP** (CN 05) |
| **Payload** | 46–1500 B | the packet from layer 3. Maximum 1500 B = the **MTU** |
| **Pad** | 0–46 B | filler bytes, used only when the payload is too short to reach the minimum frame size |
| **Checksum (FCS)** | 4 B | *Frame Check Sequence*: a **32-bit CRC** (CN 04) computed over all fields **except preamble and SFD**. The receiver recomputes it to detect damage |

**The sizes, decoded:**
- **MTU** = *Maximum Transfer Unit* (also called *Maximum Transmission Unit*): the biggest payload one frame can carry, **1500 bytes** in Ethernet.
- **Minimum frame: 72 bytes** including preamble and SFD; that's 64 bytes from the destination address to the FCS. If the payload is smaller than 46 bytes, the **pad** fills it up.
- **Maximum frame: 1526 bytes** including preamble and SFD; **1530** with a VLAN tag.
- **Why a minimum?** Old Ethernet needed it to **detect collisions** (two senders at once on a shared cable): a sender must still be busy sending when the "collision!" news comes back to it. CN 04 explains this.

**Reading the "check" box with the underbraces.** $\underbrace{7 + 1}_{\text{preamble, SFD}}$ is just a label: the brace says what that group of numbers is.
- Minimum: $7 + 1$ (preamble, SFD) $+ 6 + 6 + 2$ (addresses and type) $+ 46$ (smallest payload, incl. pad) $+ 4$ (FCS) $= 72$ B. Without the 8 B of preamble and SFD: **64 B**, the number you'll meet again in "fragment-free" switching ([[#5.3 Forwarding strategies when does a switch start passing a frame on?|§5.3]]).
- Maximum: $7 + 1 + 6 + 6 + 2 + 1500 + 4 = 1526$ B; plus 4 for a VLAN tag = 1530 B.

### 3.1 Interframe spacing (interframe gap)
- Between two frames the line must stay **quiet for at least 96 bit times** (= 12 bytes' worth of time). It gives receivers a moment to finish one frame and get ready for the next, like the pause between two sentences.
- A **bit time** = how long one bit takes at that speed. So the gap in seconds is:
$$\text{gap} = \frac{96\,\text{bit}}{\text{data rate}}$$
  - 10 Mbit/s: $96 / 10\,000\,000 = 0.0000096$ s = **9.6 µs**
  - 100 Mbit/s: **0.96 µs**
  - 1 Gbit/s: **96 ns** (**ns** = nanosecond = a billionth of a second)
- Some devices let you **shrink the gap**: slightly more data per second, but receivers may **miss frame borders**, so more errors.

---

## 4. MAC addresses
- A **MAC address** is the **physical address** of a network card. Its format is defined by the layer-2 protocol. (The **logical** addresses, like IP addresses, belong to layer 3; CN 05.)
- IEEE 802 MAC addresses are **48 bits = 6 bytes**, written as 6 hex pairs separated by dashes or colons: `00-16-41-52-DF-D7` or `00:16:41:52:DF:D7`.
- They come from IEEE's numbering systems called **EUI** (*Extended Unique Identifier*): **EUI-48** (48 bits; used by Ethernet, WLAN, Bluetooth) and **EUI-64** (64 bits; used by FireWire, **6LoWPAN** = IPv6 for tiny low-power sensors, and **Zigbee** = low-power wireless for smart-home devices).

### 4.1 Structure
- The **first 24 bits (3 bytes)** = the **OUI** (*Organizationally Unique Identifier*): a number IEEE gives to each **manufacturer**. E.g. `00-00-0C` = Cisco, `00-03-93` = Apple, `00-02-B3` = Intel, `08-00-2B` = DEC. So from a MAC address you can often tell who made the card.
- The **last 24 bits** are numbered by the manufacturer itself: $2^{24} = 16\,777\,216$ addresses per OUI.
- **The I/G bit** (*Individual / Group*) = the **least significant (rightmost) bit of the first byte** ([[#0.2 "Most" and "least" significant|§0.2]]):
  - **0** → **unicast**: the frame is for **one** device;
  - **1** → **multicast / broadcast**: the frame is for a **group**.
- **Broadcast address**: all 48 bits set to 1 = **`FF-FF-FF-FF-FF-FF`**. Every device in the **broadcast domain** receives it. (*Broadcast domain* = all devices a broadcast reaches: the whole LAN, up to the next router.)
- A group frame is **sent once**, but the switch **copies it out of several (maybe all) of its sockets**.

**The unicast-or-multicast example, decoded:** look only at the **first byte**, turn it into bits ([[#0.1 Hexadecimal ("hex") a short way to write bytes|§0.1]]), check the **last** bit.
- `01-00-5E-…`: `01` = `0000 0001` → last bit **1** → multicast.
- `00-16-41-…`: `00` = `0000 0000` → last bit **0** → unicast.
- `33-33-…`: `33` = `0011 0011` → last bit **1** → multicast (this prefix is used by IPv6).
- `FF-…` (all FF): broadcast.
- Shortcut: the first byte is a group address exactly when its **second hex symbol is odd** (1, 3, 5, 7, 9, B, D, F).

### 4.2 Uniqueness and security
- A MAC address is meant to be fixed and unique worldwide, but most systems let **software change it**.
- Some Wi-Fi access points only let in devices from a list of allowed MAC addresses (a **MAC filter**). That's **weak security**: an attacker just copies an allowed address. Faking a MAC address = **MAC spoofing**.
- Linux commands ([[CN 01 Basics#5. Lab measuring throughput (sheet 1, ex. 10; sheet 0 basics)|CN 01 §5]]):
  - `ip link` (older: `ifconfig`): show your own MAC address(es);
  - `ip neigh`: show the MAC addresses of your neighbours (devices your computer has talked to recently, mostly the router);
  - `ip link set dev <if> address <MAC>`: set a new MAC address on the network socket `<if>` (fill in its name, e.g. `eth0`).

---

## 5. Bridges and switches

### 5.1 Devices
- Layer-1 devices (repeater, hub; CN 01) only **lengthen** one network: they copy signals and understand nothing.
- A **bridge** works on layer 2: it reads frames and **connects different physical networks**, often of different kinds (e.g. Wi-Fi and cable). Each connection socket is a **port**; a bridge has **at least 2**.
- A **switch** is simply a **bridge with more than 2 ports**.
- Bridges and switches **check each frame's checksum** ([[#3. The Ethernet (IEEE 802.3) frame|§3]]) and drop damaged ones. They're **transparent**: the computers don't even notice they're there.
- **Virtual bridges** exist as software, e.g. to connect **virtual machines** (simulated computers running inside a real one) or several network cards of one computer.
- Example: a **WLAN bridge** gives devices that only have a cable socket (RJ45, CN 02) — a printer, a desktop, a game console — access to a Wi-Fi network.

### 5.2 Learning bridges
- A **dumb** bridge copies every frame out of **all** other ports: simple, but it floods everyone with traffic that isn't theirs.
- A **learning** bridge works like a smart receptionist who learns which room each person sits in by watching where they come from.

**How learning works:**
1. When the bridge starts, its **forwarding table** (the list "address → port") is **empty**.
2. For every frame that arrives, it notes **(the sender's MAC address → the port it came in on)**: "this sender can be reached through that port". Each entry has an **expiry time** (**TTL**, *time to live*), so stale entries vanish, e.g. after someone moves their laptop.
3. To pass a frame on, it looks up the **destination** address:
   - found, on **another port** → send it **only there**;
   - found, on the **same port** it came in on → **drop** it: the receiver sits on that same cable segment and already got it;
   - **not found**, or a broadcast → send it out of **every port except the one it came in on**. That's called **flooding**.
4. The table is **never guaranteed complete**, and that's fine: flooding still gets every frame delivered; the table only **saves traffic**.

Admins could type in table entries by hand, but normally don't need to. **Managed switches** are switches with a settings interface (web page or command line) for advanced configuration (VLANs, STP settings…).

**The worked example**, explained: one bridge; port 1 leads to hosts A, B, C; port 2 leads to X, Y, Z. The table starts empty.
1. **A → X.** The frame came in on port 1, so the bridge learns **A = port 1**. It doesn't know X yet → floods (here: port 2, the only other port).
2. **X → A.** Learns **X = port 2**. It knows A is on port 1 → sends only to port 1.
3. **B → A.** Learns **B = port 1**. A is on port 1 — the same port the frame came from. A already heard it on its own cable → **drop**.
4. **Y → FF-FF-FF-FF-FF-FF** (broadcast). Learns **Y = port 2**. Broadcasts go everywhere except the incoming port → port 1.

### 5.3 Forwarding strategies: when does a switch start passing a frame on?

| Strategy | Starts forwarding once… | Trade-off |
|---|---|---|
| **Store-and-forward** | the **whole frame** has arrived, been stored, and its **checksum checked** | never forwards a damaged frame; slowest, because it waits for the full frame (this is CN 01's "waiting time") |
| **Cut-through** | the **destination address** has arrived (the first bytes) | fastest; but damaged frames get forwarded, because the checksum at the end hasn't arrived yet |
| **Adaptive cut-through** | it works cut-through, but if too many damaged frames show up (an **error threshold**), it switches to store-and-forward | adapts to the quality of the line |
| **Fragment-free cut-through** | the **first 64 bytes** have arrived without problems | **collision fragments** (the broken leftovers of a collision, always shorter than 64 bytes; [[#3. The Ethernet (IEEE 802.3) frame\|§3]]'s minimum) are filtered out, and it's still fast |

---

## 6. Loops and the Spanning Tree Protocol

### 6.1 Why loops are a problem
- Admins often add **extra cables** between switches on purpose, as a **backup** in case one breaks. But extra cables create **loops** ([[#0.4 Graphs, cycles and trees (needed for §6)|§0.4]]): circular paths.
- On layer 2 there may be **only one active path** to each destination. With a loop:
  - frames get **copied** and arrive several times;
  - the network slows down, up to **total failure**.
- **Ethernet frames have no "time to live" / hop limit**: nothing counts how many times a frame was passed on, so a frame in a loop **goes round forever**. (IP packets do have such a counter; CN 05.) Broadcasts are never "learned" ([[#5.2 Learning bridges|§5.2]]), so a broadcast in a loop never stops and keeps multiplying: a **broadcast storm**.

**The script's 3-switch loop, explained:** three switches wired in a triangle, tables empty. Computer A (on switch 1, port 1) sends to B.
1. Switch 1 learns "A = port 1". B is unknown → it floods to its ports 2 and 3 (towards switches 2 and 3).
2. Switches 2 and 3 learn where A is, don't know B → each floods too, **including to each other**.
3. Two copies come back to switch 1, on ports 2 and 3. Switch 1 now "learns" A is on port 2, then on port 3 (both wrong) and floods each copy again.
4. So every frame A sends leaves **2 copies circling forever**. More frames → the network drowns.

### 6.2 Spanning tree
- Draw the network as a **graph** ([[#0.4 Graphs, cycles and trees (needed for §6)|§0.4]]): switches and network segments are nodes, links are edges. With backup links, the graph has **cycles**.
- A **spanning tree** = a **subgraph that still reaches all nodes ("spans" them) but has no cycles**: some edges are switched off until exactly one path remains between any two points.
- **STP** (*Spanning Tree Protocol*) computes such a tree: the bridges **block single ports** until the network is cycle-free. The cables stay plugged in; the blocked ports just don't pass frames.
  - Invented in the **1980s** by **Radia Perlman** at **DEC**; standard **IEEE 802.1D**.
  - **Dynamic**: if a bridge or cable fails, STP computes a new tree and may re-open a blocked port. That's how the backup cable becomes useful.

### 6.3 Bridge ID
Every bridge needs a unique ID so they can agree on who's "the boss" ([[#6.4 How STP works|§6.4]]).
- **8 bytes** = **priority (2 bytes) + MAC address (6 bytes)**. The MAC is the one of the bridge's port with the lowest port number.
- **Priority:** a number **0–65 535**, chosen by the admin; **default 32 768**. **Lower = more important.**
- **Comparing two IDs:** compare the priorities first; only if they're equal, compare the MAC addresses. The **lowest ID wins**.
- **Cisco's extension (Extended System ID):** Cisco runs **one spanning tree per VLAN** ([[#3. The Ethernet (IEEE 802.3) frame|§3]]), so the ID must also say which VLAN it's about. The 2 priority bytes (16 bits) are split:
  - the first **4 bits** = the priority. Those 4 bits are the "big" bits of a 16-bit number, worth 32 768, 16 384, 8192 and 4096. Any combination of them is a **multiple of 4096**, so only 16 priorities are possible: 0, 4096, 8192, …, 57 344, 61 440;
  - the other **12 bits** = the **VLAN ID** (the same number as in the VLAN tag). 12 bits allow $2^{12} = 4096$ VLANs.

### 6.4 How STP works
Bridges talk to their neighbours with small messages called **BPDUs** (*Bridge Protocol Data Units*), carried inside Ethernet frames. They contain bridge IDs and **path costs**.
- **Path cost** = how "expensive" the way to the root is: the **sum of the costs of the networks** crossed. If no costs are given, just **count the hops** (how many networks you cross).

**The algorithm, in four steps:**
1. **Elect a root bridge** = the boss and centre of the tree: the bridge with the **lowest bridge ID** (lowest priority; on a tie, lowest MAC).
2. **Each other bridge picks its root port** = its port with the **cheapest path to the root**: the "door" it uses to reach the boss.
3. **Each network segment picks a designated bridge** = among the bridges attached to it, the one with the **cheapest path to the root**; on a tie, the lower bridge ID. Only this bridge carries that network's traffic towards the root. The root bridge is automatically designated for **every network attached to it** (its cost is 0).
4. **Which ports stay open?** Every **root port** and every port leading to a network the bridge is **designated** for. **All other ports are blocked.** A bridge that is designated for no network and ends up carrying nothing is **unused**.

**The worked example (sheet 3, ex. 5)**, explained. Six bridges B1–B6 connect nine networks A–I. Which networks each bridge touches:
- B1: A, B, D, G · B2: G, H · B3: B, I, H · B4: B, G, I, H · B5: C, D, E, F · B6: A, B, C, D
- All priorities equal, so the bridge with the smaller number is taken to have the smaller ID.
1. **Root = B1** (smallest ID). B1 is designated for every network it touches: **A, B, D, G**.
2. Every other bridge touches at least one of A, B, D, G, so each is **1 hop** from the root.
3. Networks still without a designated bridge:
   - **C**: touched by B5 and B6, both 1 hop → tie → lower ID → **B5**.
   - **E, F**: only B5 touches them → **B5**.
   - **H**: B2, B3, B4, all 1 hop → lowest ID → **B2**.
   - **I**: B3 or B4 → **B3**.
4. **Root ports:** B2 reaches the root through G, B3 through B, B5 through D.
5. **Unused:**
   - **B4**: designated for nothing → all its ports blocked → unused.
   - **B6**: designated for nothing → all its ports blocked → unused.
   - **B3's port to H**: B2 is H's designated bridge, so B3 must not also carry H's traffic.
6. **Result:** B1 serves A, B, D, G; B5 (reached via D) serves C, E, F; B2 (via G) serves H; B3 (via B) serves I. All nine networks are reached, with no cycle.

---

## ✍️ The practice questions, decoded
The original's practice covers sheet 3, ex. 1–5 and 7; ex. 6 (media access control) is in CN 04. Its worked answers to ex. 1, 2 and 5 are marked as matching the **official answers** (published in this year's exercise session 06).

1. **Mark the payload** → same steps as frame 3 in [[#2.2 Byte / character stuffing (BISYNC)|§2.2]]: pairs `10 03` → `03`, `10 10` → `10`, `10 03` → `03`, then the bare `03` ends it.
2. **Stuff `0111 1111 1111 0110`** → there are eleven 1s in a row after the first 0. A 0 goes after the first five and after the next five; the eleventh 1 follows; then `0110`. Result: `011111 0 11111 0 1 0110` = 18 bits.
3. **Destuff `0111110111110010`** → find each "five 1s then 0" and delete that 0: `011111[0]11111[0]010` → `01111111111010`.
4. **Addresses, broadcast, spoofing** → [[#4. MAC addresses|§4]].
5. **Bridges vs. switches, learning vs. dumb** → [[#5.1 Devices|§5.1–5.2]].
6. **Forwarding table** → [[#5.2 Learning bridges|§5.2]].
7. **Loops, STP, spanning tree, root** → [[#6. Loops and the Spanning Tree Protocol|§6]].
8. **Root bridge drill:** B1 has priority 32 768; B2 and B3 both have 4096, which is lower, so B1 is out. B2 and B3 tie on priority → compare MACs: …02 is lower than …09 → **B3** is root.
9. **Ethernet sizes and gap** → [[#3. The Ethernet (IEEE 802.3) frame|§3]] and [[#3.1 Interframe spacing (interframe gap)|§3.1]].
10. **Forwarding strategies** → [[#5.3 Forwarding strategies when does a switch start passing a frame on?|§5.3]].
11. **Research questions:**
    - **802.11ad ("WiGig")**: a Wi-Fi version in the **60 GHz** band; up to about 7 Gbit/s, but only reaches across **one room**; uses **beamforming** (aiming the radio signal at the receiver instead of spreading it everywhere).
    - **RFC 7668** (IPv6 over Bluetooth Low Energy) builds on the **6LoWPAN** documents: RFC 4944 (IPv6 over small sensor radios, IEEE 802.15.4), RFC 6282 (squeezing the headers smaller = *header compression*), RFC 6775 (a lighter way for devices to find their neighbours), plus RFC 4862 (devices giving themselves IPv6 addresses automatically).
    - **Bonding** = combining several network cards into one logical link (also *link aggregation*). Four 100 Mbit/s cards give up to 400 Mbit/s in total, but a single connection often still only gets 100 Mbit/s, depending on the bonding mode.
    - **MTU above 1500 bytes** = **jumbo frames**.
12. **Script summary** → this whole note in one answer.

## ✅ The "Can I…?" list, decoded
Tasks, devices, sublayers → [[#1. The data link layer|§1]] · four framing methods → [[#2.1 Four ways to mark frame borders|§2.1]] · BISYNC and bit stuffing → [[#2.2 Byte / character stuffing (BISYNC)|§2.2–2.3]] · Ethernet frame and sizes → [[#3. The Ethernet (IEEE 802.3) frame|§3]] · MAC addresses → [[#4. MAC addresses|§4]] · learning bridge and strategies → [[#5. Bridges and switches|§5]] · loops and STP → [[#6. Loops and the Spanning Tree Protocol|§6]] · Cisco bridge ID → [[#6.3 Bridge ID|§6.3]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| 6LoWPAN | IPv6 for tiny low-power sensor radios |
| Beamforming | aiming a radio signal at the receiver |
| BISYNC | IBM's old byte-stuffing protocol |
| Bit stuffing | inserting a 0 after five 1s so the flag never appears in data |
| Bit time | time one bit takes at a given speed |
| Bonding | combining several network cards into one link |
| BPDU | Bridge Protocol Data Unit: STP's messages |
| Bridge | layer-2 device connecting physical networks (≥ 2 ports) |
| Bridge ID | priority (2 B) + MAC (6 B); the lowest becomes root |
| Broadcast domain | all devices a broadcast reaches |
| Broadcast storm | broadcasts multiplying endlessly in a loop |
| Byte / character stuffing | escaping special bytes inside the data |
| Character count | framing by a length field |
| Collision fragment | broken leftover of a collision (< 64 B) |
| Control character | a non-printing "command" byte (SOH, STX, ETX, DLE, SYN) |
| CRC / FCS | checksum at the end of a frame (CN 04) |
| Cut-through / store-and-forward | forward after the address / after the whole frame |
| DDCMP, DECnet, DEC | an old character-count protocol / DEC's network / the company |
| Designated bridge | the bridge that carries a network's traffic to the root |
| DLE | Data Link Escape (hex 10): BISYNC's warning byte |
| Escaping | marking a special character as "just data" |
| ETX, STX, SOH, SYN | End of Text (03), Start of Text (02), Start of Header (01), Sync (16) |
| EUI-48 / EUI-64 | IEEE's 48- and 64-bit address formats |
| Expiry time / TTL (table) | how long a learned entry stays valid |
| Flag | the frame border pattern `01111110` |
| Flooding | sending a frame out of all ports but the incoming one |
| Flow control | not sending faster than the receiver can take |
| Forwarding table | the list "MAC address → port" |
| Fragment-free | forward after the first 64 bytes |
| Graph, node, edge, cycle, tree | dots, lines, a round trip, a graph without round trips |
| HDLC | High-Level Data Link Control, uses bit stuffing |
| Hex (0x…) | base-16 writing: 0–9, A–F; 2 symbols = 1 byte |
| I/G bit | last bit of the first MAC byte: 0 = individual, 1 = group |
| Interframe gap | the forced pause of 96 bit times between frames |
| Jumbo frames | Ethernet frames with an MTU above 1500 B |
| Learning bridge | bridge that learns which port leads to which address |
| Line code violation | an "impossible" signal used as a border |
| LLC | Logical Link Control: upper half of layer 2 |
| LSb / MSb | least / most significant bit (rightmost / leftmost) |
| MAC (sublayer) | Media Access Control: lower half of layer 2 |
| MAC address | 48-bit hardware address |
| MAC filter / spoofing | allow-list of addresses / faking an address |
| Managed switch | switch with a settings interface |
| MTU | largest payload per frame (1500 B in Ethernet) |
| OUI | first 24 bits of a MAC: the manufacturer |
| Pad | filler bytes to reach the minimum frame size |
| Path cost | sum of network costs (or hops) to the root |
| Port | a connection socket on a bridge/switch |
| PPP | Point-to-Point Protocol |
| Preamble / SFD | clock-tuning pattern / "frame starts now" byte |
| Root bridge / root port | the tree's centre / a bridge's door towards it |
| Spanning tree / STP | cycle-free subgraph reaching all nodes / the protocol computing it |
| Switch | bridge with more than 2 ports |
| Transparent | working without the computers noticing |
| Type field | which layer-3 protocol is inside (IPv4, IPv6, ARP) |
| Virtual machine | a simulated computer running inside a real one |
| VLAN / VLAN tag / VLAN ID | virtual LAN / its 4-byte marker / its 12-bit number |
| WiGig (802.11ad) | 60 GHz short-range Wi-Fi |
| Zigbee | low-power wireless for smart-home devices |

---
➡️ Now open [[CN 03 Data Link Framing and Switching]] and read it from the top. Next companion: [[CN 04 Data Link MAC and Error Control - Clueless]]
