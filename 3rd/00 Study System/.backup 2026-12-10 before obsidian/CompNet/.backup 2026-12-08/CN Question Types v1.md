---
course: Computer Networks
type: practice
title: Every exam question type, with recipe and hidden worked example
tags: [cn, practice, question-types]
---

# CN Question Types — the whole exam on one page

> [!info] How to use this
> - **Part A** = the 18 calculation / fill-in types from [[00 CompNet Plan]] (same numbers as the tracker) + a few small extras. **Part B** = the explain-style question formats.
> - Each type: **how it's asked → recipe → trap → one worked example (solution hidden, click to open) → where to read more.**
> - Solve the example **before** you open it. All solutions come from the official exercise-session answers or the checked drills in [[CN Formula Sheet]].
> - 🔒 = the mock exam has this type. The mock's own questions are **not** in here, so [[CN Mock Exam]] stays fresh for your timed Mock 1.
> - Printed on the exam (WS25): Hartley, Shannon, latency formulas, line codes, IPv4/IPv6 special ranges, binary and units tables. Know how to **use** them.

---

# Part A — Calculation and fill-in types

## 1 · Transfer time and latency — Floor 🔒 (mock Q2a, 3 P)
**Asked as:** "How long does it take to transmit X over Y?" · "Latency over Z km?" · "How many bits are on the line?"
**Recipe:** size in **bits** (×8, check KB vs KiB) → $t_{trans} = \frac{size}{rate}$ → $t_{prop} = \frac{distance}{c \cdot v_f}$ → latency = prop + trans + waiting → bits on the line = rate × $t_{prop}$.
**Trap:** rates are decimal ($1\,\text{Mbps} = 10^6$); KiB/GiB are binary; $n$ stations in a chain = $n-1$ forwarding steps.

> [!question]- Example (sheet 1 ex. 6): an MP3 of $30 \cdot 10^6$ bit is sent over 5000 km of fiber ($v = 200\,000$ km/s) at 1 Mbps. Latency? Bits on the line?
> $t_{prop} = \frac{5 \cdot 10^6\,\text{m}}{2 \cdot 10^8\,\text{m/s}} = 25\,\text{ms}$ · $t_{trans} = \frac{30 \cdot 10^6}{10^6} = 30\,\text{s}$ · waiting 0
> → latency **≈ 30.025 s** · bits on the line $= 10^6 \cdot 0.025 =$ **25 kbit**.
> (At 100 Mbps: 0.3 s + 25 ms = **325 ms**, 2.5 Mbit on the line.)

**Read:** [[CN 01 Basics#1.9 Bandwidth, throughput, goodput, latency|CN 01 §1.9]] · **More:** sheet 1 ex. 3–4 · [[CN Formula Sheet]] §2–3

## 2 · Should the router forward this packet? — Floor 🔒 (mock Q4a, 7 P)
**Asked as:** a list of source → destination pairs (IPv4 and IPv6): forward or not, and why?
**Recipe:** check **both** addresses against the printed ranges. Not forwarded in the Internet if either is **private** (10/8, 172.16/12, 192.168/16), **link-local** (169.254/16, fe80::/10), **loopback** (127/8, ::1) or **ULA** (fc00::/7, i.e. fc… / fd…). Answer = verdict + which address + which range.
**Trap:** 172.16/12 is only **172.16 – 172.31**; 172.32.x.x is public.

> [!question]- Example: forward or not? (a) 172.20.4.1 → 85.13.1.1 · (b) 172.32.1.1 → 85.13.1.1 · (c) 169.254.10.3 → 85.13.1.1 · (d) 85.13.1.1 → 192.168.0.20 · (e) fd04:2342:815:1::5 → 2a00:1450:400f:804::200e
> (a) **No**: source private (172.16/12) · (b) **Yes**: 172.32 is outside 172.16–172.31, both public · (c) **No**: source link-local (169.254/16) · (d) **No**: destination private (192.168/16) · (e) **No**: source is a ULA (fd… ∈ fc00::/7); the destination is global unicast.

**Read:** [[CN 05 Network Layer IP#4.7 Private networks|CN 05 §4.7]] · [[CN 05 Network Layer IP#5.4 IPv6 address types (RFC 4291)|CN 05 §5.4]] · **More:** [[CN Formula Sheet]] drill 21

## 3 · Subnet calculation (+ same subnet?) — Floor 🔒 (mock Q4b + Q5b, 11 P)
**Asked as:** "Network address, first host, last host, broadcast (number of hosts) for IP / mask" · "Does the packet leave the subnet?"
**Recipe:** find the interesting byte (mask neither 255 nor 0) → write IP byte and mask byte in binary → **AND** = network → host bits to 1 = broadcast → first = network + 1, last = broadcast − 1 → hosts $= 2^h - 2$. Same subnet? → own mask AND both addresses, compare.
**Trap:** split inside the 3rd byte (/17–/23) → broadcast ends in **.255** of the **last** 3rd-byte value of the block. Network and broadcast are never hosts.

> [!question]- Example (sheet 4 ex. 4): 151.175.31.100 with (a) /23, (b) /28, (c) /25
> 31 = `00011111`, 100 = `01100100`.
> - **(a) /23** (254 in byte 3): 31 AND 254 = 30 → network **151.175.30.0** · first **151.175.30.1** · last **151.175.31.254** · broadcast **151.175.31.255** · $2^9 - 2 =$ **510** hosts
> - **(b) /28** (240 in byte 4): 100 AND 240 = 96 → **151.175.31.96** · **.97** · **.110** · **.111** · **14** hosts
> - **(c) /25** (128 in byte 4): 100 AND 128 = 0 → **151.175.31.0** · **.1** · **.126** · **.127** · **126** hosts

> [!question]- Example (sheet 5 ex. 2.1a): sender 201.20.222.13, receiver 201.20.222.17, mask 255.255.255.240. Does the packet leave the subnet?
> /28: 13 AND 240 = 0 → **201.20.222.0** · 17 AND 240 = 16 → **201.20.222.16** → different → **yes, it leaves the subnet** (goes via the router).

**Read:** [[CN 05 Network Layer IP#4.6 Subnet calculation method (the exam task)|CN 05 §4.6]] (and §4.5, the AND test) · **More:** [[CN Formula Sheet]] §8 drills 18–20

## 4 · NAT table — Floor 🔒 (mock Q5a, 8 P)
**Asked as:** a host in a private LAN contacts a server; NAT table given; fill in source and destination IP:port of messages 1–4.
**Recipe:** 1 (host → router): private IP:port → server · 2 (router → server): **public IP + mapped port** from the host's table row → server · 3: reverse of 2 · 4: reverse of 1. The server side **never changes**.
**Trap:** take the mapped port from the **right row** (the requesting host's), not the first row.

> [!question]- Example (sheet 4 ex. 6): Y (192.168.178.115) requests web server A (65.108.193.50:443). NAT row: 192.168.178.115:57463 ↔ 77.182.8.252:60789. Messages 1–4?
> | Msg | Source | Destination |
> |---|---|---|
> | 1 Y → router | **192.168.178.115:57463** | **65.108.193.50:443** |
> | 2 router → A | **77.182.8.252:60789** | **65.108.193.50:443** |
> | 3 A → router | **65.108.193.50:443** | **77.182.8.252:60789** |
> | 4 router → Y | **65.108.193.50:443** | **192.168.178.115:57463** |

**Read:** [[CN 05 Network Layer IP#4.8 Network Address Translation (NAT)|CN 05 §4.8]]

## 5 · TCP table: flags, payload, Seq, Ack — Floor 🔒 (mock Q6, 14 P) ⏳ after the lecture
**Asked as:** a table of messages with columns ACK, SYN, FIN, payload, Seq, Ack; some rows given; fill in the rest for handshake, data transfer, termination.
**Recipe:** next Seq = own last Seq + payload (**SYN and FIN count 1**, a pure ACK counts 0) · Ack = the other side's Seq + its payload (+1 for SYN/FIN) · a side that sends no payload keeps the **same Seq**.
**Trap:** a pure ACK does **not** move your Seq; your next data segment reuses it.

> [!question]- Example (sheet 6 ex. 3.1): handshake. Message 1: SYN, Seq 500. Message 2 has Seq 1000. Fill in 1–3.
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 1 | 0 | 1 | 0 | 0 | 500 | 0 |
> | 2 | **1** | **1** | 0 | 0 | 1000 | **501** |
> | 3 | **1** | 0 | 0 | 0 | **501** | **1001** |

> [!question]- Example (sheet 6 ex. 3.2): data. Message 4: payload 50, Seq 501, Ack 1001. Message 5 ACK, message 6 payload 100, message 7 ACK.
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 4 | 0 | 0 | 0 | 50 | 501 | 1001 |
> | 5 | 1 | 0 | 0 | 0 | **1001** | **551** |
> | 6 | 0 | 0 | 0 | 100 | **551** | **1001** |
> | 7 | 1 | 0 | 0 | 0 | **1001** | **651** |

> [!question]- Example (sheet 6 ex. 3.3): termination. Message 8: FIN, Seq 2000, Ack 3000. Fill in 9–11.
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 8 | 0 | 0 | 1 | 0 | 2000 | 3000 |
> | 9 | **1** | 0 | 0 | 0 | **3000** | **2001** |
> | 10 | 0 | 0 | **1** | 0 | **3000** | **2001** |
> | 11 | **1** | 0 | 0 | 0 | **2001** | **3001** |

**Read:** [[CN 07 Transport Layer#4.1 Three-way handshake|CN 07 §4.1]] · §4.2 (Seq/ACK rules) · [[CN 07 Transport Layer#4.3 Connection termination|§4.3]] · **More:** [[CN Formula Sheet]] drill 32

## 6 · Dijkstra step table — Floor 🔒 (mock Q7, 9 P) ⏳ after the lecture
**Asked as:** a weighted graph; shortest paths from one node; give cost and predecessor of every node.
**Recipe:** step table, one row per visited node, cells `distance, predecessor`. Each step: visit the **unvisited node with the smallest distance**, relax its unvisited neighbours (keep the smaller value). Visited = final. End with the list "node: cost, predecessor".
**Trap:** the direct edge is often **not** the shortest path.

> [!question]- Example (drill 25): from S. Edges S–A 4, S–B 1, B–A 2, A–C 1, B–C 5, C–T 3, B–T 8
> | Visit | A | B | C | T |
> |---|---|---|---|---|
> | S (0) | 4, S | 1, S | ∞ | ∞ |
> | B (1) | **3, B** | ✔ | 6, B | 9, B |
> | A (3) | ✔ | | **4, A** | 9, B |
> | C (4) | | | ✔ | **7, C** |
> | T (7) | | | | ✔ |
> Result: **A 3, B · B 1, S · C 4, A · T 7, C**.

**Read:** [[CN 06 Network Layer Routing#6.2 Dijkstra's algorithm|CN 06 §6.2]] · **More:** sheet 5 ex. 4.1–4.2 (in the note's Practice)

## 7 · Prussian semaphore: data rate and latency — Solid
**Asked as:** a historic signalling chain: states per setting → bits → data rate → latency over many stations.
**Recipe:** states = positions^arms → bits = $\log_2$(states) → rate = bits / time per setting → latency = prop + bits/rate + (stations − 1) × forwarding time.

> [!question]- Example (sheet 1 ex. 1): 6 arms × 4 positions, a new setting every 10 s, 62 stations over 550 km, 1 min forwarding per station. Data rate? Latency for 24 bits? What changes with 5 s settings, or 5 min forwarding?
> $4^6 = 4096 = 2^{12}$ → 12 bit per setting → **1.2 bit/s**.
> 24 bit: $t_{prop} \approx 1.8$ ms, $t_{trans} = 24 / 1.2 = 20$ s, waiting $61 \cdot 60 = 3660$ s → **≈ 3680 s ≈ 1 h 01 min 20 s**.
> 5 s settings → rate **doubles to 2.4 bit/s**, latency −10 s. 5 min forwarding → rate **unchanged**, latency **+61 × 4 min = 4 h 04 min**.

**Read:** [[CN 01 Basics#1.9 Bandwidth, throughput, goodput, latency|CN 01 §1.9]]

## 8 · Bit rate, Hartley, Shannon (33.6k modem) — Solid
**Asked as:** bits per symbol from baud · max rate of a noiseless (Hartley) or noisy (Shannon) channel · required SNR · signal power.
**Recipe:** bit rate = baud × $\log_2 V$ · Hartley $R = 2H\log_2 V$ · Shannon $R = H\log_2(1 + S/N)$ · reverse: $S/N = 2^{R/H} - 1$ · dB ↔ ratio: $S/N = 10^{dB/10}$ · $P_{signal} = S/N \times P_{noise}$.
**Trap:** **never put dB into Shannon**, convert first. Bits per symbol: round **up**.

> [!question]- Example (sheet 2 ex. 4): 33.6 kbit/s modem, 3429 baud, H = 3100 Hz, noise 0.1 kW. Bits per symbol? Required SNR? Signal power?
> $33\,600 / 3429 \approx 9.8$ → **10 bit/symbol** · $S/N = 2^{33\,600/3100} - 1 \approx$ **1830 ≈ 32.6 dB** · $P_{signal} = 1830 \cdot 0.1\,\text{kW} =$ **183 kW**.

> [!question]- Example (drill 6): noiseless 3 kHz channel with 4 levels; then the same channel with 20 dB SNR.
> Hartley $2 \cdot 3000 \cdot \log_2 4 =$ **12 kbit/s** · Shannon: 20 dB → S/N = 100 → $3000 \cdot \log_2 101 \approx$ **19.97 kbit/s**.

**Read:** [[CN 02 Physical Layer#1.4 Symbols, bit rate and symbol rate|CN 02 §1.4]] · §1.5 Hartley · §1.7 Shannon · **More:** [[CN Formula Sheet]] §4

## 9 · Draw NRZ and Manchester — Solid
**Asked as:** "Draw NRZ and Manchester for this bit string. What's the problem with NRZ?"
**Recipe:** NRZ: 1 = high, 0 = low for the whole cell. Manchester (course convention): **0 = falling edge (H|L), 1 = rising edge (L|H)**, transition in the middle of every cell; extra transition at the cell border only between **equal** bits.
**Trap:** use the course's convention (it's printed on the exam).

> [!question]- Example (CN 02 Practice 5): NRZ and Manchester for 1100 1010. Problem of NRZ?
> | Bit | 1 | 1 | 0 | 0 | 1 | 0 | 1 | 0 |
> |---|---|---|---|---|---|---|---|---|
> | NRZ | H | H | L | L | H | L | H | L |
> | Manchester | L\|H | L\|H | H\|L | H\|L | L\|H | H\|L | L\|H | H\|L |
> NRZ: long runs of equal bits give **no transitions** → **clock recovery** fails, and **baseline wander**. Manchester always has a mid-cell transition (but needs baud = 2 × bit rate).

**Read:** [[CN 02 Physical Layer#2.2 Non-Return-to-Zero (NRZ)|CN 02 §2.2]] · [[CN 02 Physical Layer#2.3 Manchester code|§2.3]]

## 10 · Byte stuffing and bit stuffing — Solid
**Asked as:** "Mark the payload / destuff this BISYNC frame" · "Bit-stuff this sequence (HDLC)".
**Recipe:** BISYNC: inside the payload ETX → `10 03`, DLE → `10 10`; read in **pairs**; the first bare `03` ends the payload. HDLC: after **five 1s** insert a **0**; the counter restarts after the stuffed 0.
**Trap:** count 1s across the spaces/byte borders; stuff even if the next bit is already 0.

> [!question]- Example (drill 12): bit-stuff `1111 1111 1111 1111` (16 ones)
> `11111 0 11111 0 11111 0 1` → **1111101111101111101** (19 bits, 3 stuffed 0s).

> [!question]- Example (drill 13): payload area `10 10 41 10 03 42` before the final `03`. Real payload?
> `10 10` → 10 · `41` · `10 03` → 03 · `42` → **10 41 03 42**.

**Read:** [[CN 03 Data Link Framing and Switching#2.2 Byte / character stuffing (BISYNC)|CN 03 §2.2]] · [[CN 03 Data Link Framing and Switching#2.3 Bit stuffing (HDLC / PPP)|§2.3]] · **More:** sheet 3 ex. 1–2

## 11 · Switch loop and STP root election — Solid
**Asked as:** "Which bridge is root?" · "Which ports/bridges are unused in this figure?" · "What happens with loops?"
**Recipe:** root = **lowest bridge ID** (priority first, then MAC) → every network picks a **designated bridge** (lowest path cost to root, tie → lower ID) → every non-root bridge has one **root port** → all other ports **blocked**; a bridge designated for nothing is unused.

> [!question]- Example (CN 03 Practice 8): B1 priority 32 768, MAC …01 · B2 priority 4096, MAC …09 · B3 priority 4096, MAC …02. Root?
> B2 and B3 tie on the lower priority 4096 → lower MAC wins → **B3**.

> [!question]- Example (sheet 3 ex. 5): B1: A, B, D, G · B2: G, H · B3: B, I, H · B4: B, G, I, H · B5: C, D, E, F · B6: A, B, C, D (equal priorities). Which bridges/ports are unused?
> Root **B1** (smallest ID), designated for A, B, D, G. Every other bridge is 1 hop from root. C → B5 (tie with B6, lower ID) · E, F → B5 · H → B2 (tie with B3, B4) · I → B3 (tie with B4). Root ports: B2 → G, B3 → B, B5 → D.
> **Unused: bridge B4 and bridge B6 (all ports blocked), and B3's port to H.**

**Read:** [[CN 03 Data Link Framing and Switching#6.4 How STP works|CN 03 §6.4]] · [[CN 03 Data Link Framing and Switching#6.1 Why loops are a problem|§6.1]]

## 12 · CRC: compute and check — Solid
**Asked as:** "Checksum and frame to send for payload P with generator G" · "Received frame R: error?"
**Recipe:** $r$ = generator bits − 1 → append $r$ zeros → XOR long division by the generator → remainder ($r$ bits) replaces the zeros. Receiver: divide the whole frame; remainder 0 = no error detected.

> [!question]- Example (drill 15): payload 101110, generator 1001
> r = 3 → divide 101110**000** by 1001 → remainder **011** → send **101110011**. (Full division written out in the note.)

**Read:** [[CN 04 Data Link MAC and Error Control#4.5 Cyclic Redundancy Check (CRC)|CN 04 §4.5]] · **More:** [[CN Formula Sheet]] drill 16 · sheet 4 ex. 2

## 13 · Hamming distance — Solid
**Asked as:** distance of two words / of a code · how many errors can it detect / correct · which distance is needed.
**Recipe:** distance = number of 1s in the XOR; of a code = minimum over all pairs. **Detect k: d = k + 1. Correct k: d = 2k + 1.**

> [!question]- Example (drills 14 + 17): distance of 10110110 and 11100011? Which d corrects 2 errors? What can d = 6 do?
> XOR = 01010101 → **4** · correct 2 → **d = 5** · d = 6 detects **5**, corrects **2**.

> [!question]- Example (CN 04 Practice 17): Hamming(7,4): correct the received word 0110111.
> Syndrome **101 = 5** → flip bit 5 → **0110011**.

**Read:** [[CN 04 Data Link MAC and Error Control#4.3 Hamming distance|CN 04 §4.3]] · [[CN 04 Data Link MAC and Error Control#4.6 Error correction (FEC)|§4.6]]

## 14 · CSMA/CA vs. MACA, hidden terminal — Solid
**Asked as:** "Describe CSMA/CA" · "How does MACA solve the hidden terminal problem? What is the NAV?" · a timeline with two hidden stations.
**Recipe:** CSMA/CA: sense → idle for DIFS → send; busy → random backoff, count down (frozen while busy) → receiver waits SIFS → ACK; no ACK → retransmit. MACA: **RTS → CTS**; stations hearing the CTS set their **NAV** and stay silent.

> [!question]- Example: laptops X and Y on opposite sides of an AP can't hear each other. What happens with CSMA/CA only, and with RTS/CTS?
> **CSMA/CA only:** both sense idle, both send → **collision at the AP**; noticed only by the missing ACK → backoff and retransmit.
> **MACA:** X sends RTS (Y doesn't hear it) → AP answers **CTS "busy for 2 ms"** → **Y hears the CTS**, sets NAV = 2 ms and waits → X's data arrives safely → ACK. Pro: fewer collisions, less energy. Con: RTS/CTS overhead and delay.

**Read:** [[CN 04 Data Link MAC and Error Control#2.3 CSMA/CA (Collision Avoidance), used by WLAN|CN 04 §2.3]] · §2.4 MACA

## 15 · IPv6 shorten, expand, classify — Solid
**Asked as:** simplify / expand addresses · which type is this address and what's it for?
**Recipe:** drop leading zeros per block → replace the **longest** run of zero blocks with `::` (only once) · expand: `::` = 8 − (written blocks) zero blocks · classify by prefix: ::1 loopback, fe80::/10 link-local, fc00::/7 ULA, ff00::/8 multicast, 2000::/3 global unicast.
**Trap:** never drop **trailing** zeros (`0700` → `700`); a single zero block stays `0`.

> [!question]- Example (sheet 4 ex. 7.1 / 7.2): simplify 2001:0db8:0000:0000:f065:00ff:0000:03ec and 2111:00ab:0000:0004:0000:0000:0000:1234; expand 2001:db8:0:c::1c
> **2001:db8::f065:ff:0:3ec** · **2111:ab:0:4::1234** (`::` replaces the run of three, not the single zero) · **2001:0db8:0000:000c:0000:0000:0000:001c**

**Read:** [[CN 05 Network Layer IP#5.2 Writing IPv6 addresses (RFC 5952)|CN 05 §5.2]] · [[CN 05 Network Layer IP#5.4 IPv6 address types (RFC 4291)|§5.4]]

## 16 · Bellman-Ford / RIP tables, count-to-infinity — Solid ⏳ after the lecture
**Asked as:** routing tables (next hop / cost) per exchange round · what goes wrong when a link fails.
**Recipe:** round 0: only yourself · round 1: direct neighbours · each exchange: if neighbour's cost + link cost < yours, take it (next hop = that neighbour). Good news spreads **one hop per round**.

> [!question]- Example (sheet 5 ex. 3): links A–B, A–C, B–D, C–D, B–E, D–F (all cost 1). A's final table?
> B: B/1 · C: C/1 · D: **B or C / 2** · E: **B / 2** · F: **B or C / 3** (appears only in the 2nd exchange). Ties may go either way.

> [!question]- Example (drill B): chain A – B – C (cost 1), link A–B fails. Without split horizon, what does B store for A after round 1? With split horizon?
> **Without:** B stores **A = 3 via C**, because C still advertises "A in 2" → **count-to-infinity** (stops at ∞ = 16, up to 15 × 30 s = 7:30 min in RIP). **With split horizon:** C never advertised A back to B → B marks A **unreachable**.

**Read:** [[CN 06 Network Layer Routing#5.1 Bellman-Ford algorithm|CN 06 §5.1]] · [[CN 06 Network Layer Routing#5.3 The count-to-infinity problem|§5.3]]

## 17 · Slow start, timeout, throughput = window ÷ RTT — Solid ⏳ after the lecture
**Asked as:** "When can the first full window be sent?" · "Window after a timeout and n successful transmissions?" · "Max throughput / efficiency with a fixed window?"
**Recipe:** slow start doubles per RTT (1, 2, 4 … MSS) up to the threshold / receive window · timeout: threshold = cwnd / 2, cwnd = 1 MSS · sender uses min(rwnd, cwnd) · throughput = window / RTT, RTT = 2 × one-way delay.

> [!question]- Example (sheet 6 ex. 4.1): RTT 10 ms, MSS 2 kB, receive window 24 kB. When can the first full window be sent?
> 2, 4, 8, 16 kB at 0, 10, 20, 30 ms → next would be 32, capped at **24 kB at 40 ms**.

> [!question]- Example (sheet 6 ex. 4.2): MSS 1 kB, cwnd 18 kB at a timeout. Window after four successful transmissions?
> Threshold 9 kB, cwnd 1 → windows used: 1, 2, 4, 8 → official answer **8 kB** (window of the 4th transmission). Counting the window *after* it: 16 capped at the threshold → 9 kB. **Write down which reading you use.**

> [!question]- Example (drill 30): window 32,000 B, RTT 40 ms, link 100 Mbit/s. Throughput, efficiency, window needed to fill the link?
> $\frac{32\,000 \cdot 8}{0.04} =$ **6.4 Mbit/s** → **6.4 %** · needed: $10^8 \cdot 0.04 = 4$ Mbit = **500 kB**.

**Read:** [[CN 07 Transport Layer#6.2 Slow start|CN 07 §6.2]] · [[CN 07 Transport Layer#6.3 Congestion avoidance and the timeout reaction|§6.3]] · **More:** [[CN Formula Sheet]] §10

## 18 · "What happens when you …" — all protocols and their jobs — Solid ⏳ after the lecture
**Asked as:** boot a PC and open a web page / send webmail: which protocols, what purpose, which are application layer?
**Recipe:** walk the timeline: **get an address** (DHCP / SLAAC, ARP/NDP for the gateway) → **name** (DNS over UDP) → **connection** (TCP handshake, TLS) → **request** (HTTP) → for mail: **IMAP** (read), **SMTP** (send). One purpose per protocol.

> [!question]- Example (sheet 6 ex. 8): boot your PC, open https://webmail…, log in, send a mail.
> Boot: **DHCP** (UDP, IPv4, Ethernet/WLAN) or **SLAAC**; ARP/NDP for the gateway · Open page: **DNS** for the IP, **TCP** handshake, **TLS**, **HTTP GET** · Log in: **HTTP POST**; webmail talks **IMAP** to the mail server · Send: **HTTP POST** → **SMTP** to the MTA (MX lookup via DNS).
> Purposes: DHCP address config · HTTP web front end · IMAP read mail · SMTP send mail · UDP transport for DHCP/DNS · TCP reliable transport for the rest · IP addressing and path · Ethernet/WLAN link to the gateway. **Application layer: DHCP, DNS, HTTP, IMAP, SMTP.**

**Read:** [[CN 08 Application Layer#Sheet 6 ex. 7–8 (official answers from WS25 exercise session 11)|CN 08 Sheet 6 ex. 7–8]] · §7 Being online · §2.3 DNS resolution

## ➕ Small extras (can appear as a sub-question)
> [!question]- Fragmentation (drill 24): 2,400-byte IPv4 packet (20-byte header), MTU 1,000. Fragments?
> Data per fragment ≤ 1000 − 20 = 980 → multiple of 8 → **976**. Data 2,380 → **976 / 976 / 428** B · total lengths 996 / 996 / 448 · offsets **0 / 122 / 244** (bytes ÷ 8) · MF 1 / 1 / 0.

> [!question]- Longest prefix match (drill 26): table 0.0.0.0/0 eth0 · 10.0.0.0/8 eth1 · 10.1.0.0/16 eth2 · 10.1.2.0/24 eth3 · 10.1.2.128/25 wlan0. Interface for 10.1.2.200, 10.1.2.5, 10.200.0.1, 11.0.0.1?
> **wlan0** (/25) · **eth3** (/24) · **eth1** (/8) · **eth0** (default).

> [!question]- Ethernet numbers (drills 10–11): interframe gap at 10 Gbps? Pad bytes for a 20-byte payload?
> $96 / 10^{10}$ s = **9.6 ns** · minimum payload 46 → **26 pad bytes**.

> [!question]- Header overhead (drill 31): 1,460 B payload in TCP over IPv6. Payload share?
> $\frac{1460}{1460 + 20 + 40} =$ **96.1 %**.

> [!question]- Expected transmissions (drill 23): 10 frames, each arrives with p = 0.9. Expected frames sent without error control / with detection + retransmission?
> $\frac{10}{0.9^{10}} \approx$ **28.7** · $\frac{10}{0.9} \approx$ **11.1**.

**Read:** [[CN 05 Network Layer IP#4.9 Fragmentation|CN 05 §4.9]] · CN 06 §3.1 (longest prefix match) · [[CN 03 Data Link Framing and Switching#3.1 Interframe spacing (interframe gap)|CN 03 §3.1]] · [[CN Formula Sheet]]

---

# Part B — Explain-style formats
**Answer format for all of them:** verdict / claim + **key term** + one "because". Points go to the key term, not to length.

## B1 · True or wrong, with a reason 🔒 (mock Q1, 10 P)
**Recipe:** decide → name the concept that decides it → one sentence why. Give a reason for **true** statements too. Watch for absolute words ("always", "never", "obsolete").

> [!question]- Example (CN 07 drill E): "A segment with only an ACK and no payload increases the sender's sequence number by 1."
> **Wrong.** Only **payload bytes, SYN and FIN** consume sequence numbers; a pure ACK doesn't.

> [!question]- Example (CN 06 drill D): "A link state router only knows its neighbours' distance tables."
> **Wrong.** That's **distance vector**. A link state router knows the **complete topology** (flooded link states) and runs Dijkstra.

**More:** the true/false drills in each note's Practice section

## B2 · OSI layer: technology, PDU, function 🔒 (mock Q3, 6 P)
**Recipe:** for the named layer give one protocol/technology, the PDU, one function.

> [!question]- Example: network layer and physical layer
> **Network:** IP (IPv4/IPv6) · **packet** · routing / forwarding with logical addresses.
> **Physical:** twisted pair / radio (802.11 PHY) · **bits (signals)** · line coding, turning bits into signals.
> (Data link: Ethernet · frame · framing / MAC addressing / error control. Transport: TCP · segment · reliability / flow and congestion control.)

**Read:** [[CN 01 Basics#3.2 ISO/OSI model|CN 01 §3.2]]

## B3 · Compare X and Y 🔒 (mock Q8, 10 P)
**Recipe:** 3–4 contrasting pairs, same criteria on both sides.

> [!question]- Example (sheet 6 ex. 2.1): explain the differences between TCP and UDP.
> **TCP:** connection-oriented · reliable · keeps order · removes duplicates · flow and congestion control · more overhead.
> **UDP:** connectionless · lightweight, low complexity · best effort, no guarantees · lower latency.

**Read:** [[CN 07 Transport Layer#9.1 TCP vs. UDP|CN 07 §9.1]] · [[CN 06 Network Layer Routing#6.3 Distance vector vs. link state|CN 06 §6.3]] (distance vector vs. link state)

## B4 · Choose a suitable solution
**Recipe:** pick → name the **requirement** that decides it (latency, reliability, order, complexity, collisions …).

> [!question]- Example (sheet 6 ex. 1.1): TCP or UDP? File transfer · video conferencing · instant messaging · sensor readings · web page
> File transfer **TCP** (every byte, throughput) · video conferencing **UDP** (latency) · instant messaging **TCP** (reliability) · sensor readings **UDP** (low complexity) · web page **TCP** (order).

> [!question]- Example: which MAC protocol for a busy WLAN, and why not the Ethernet approach?
> **CSMA/CA**, with **RTS/CTS** against hidden terminals: a wireless sender **can't detect collisions while sending**, so it avoids them (backoff, ACK). Modern switched full-duplex Ethernet has no shared medium, so its MAC hardly matters.

**Read:** [[CN 07 Transport Layer#9.1 TCP vs. UDP|CN 07 §9.1]] · [[CN 04 Data Link MAC and Error Control#2.3 CSMA/CA (Collision Avoidance), used by WLAN|CN 04 §2.3]]

## B5 · Analyse a given setup: "What happens if …?" 🔒 (mock Q9, 7 P)
**Recipe:** follow the packet/frame step by step → name the **mechanism** that breaks or saves it → consequence.

> [!question]- Example: a colleague builds a switched network with redundant links and no STP. What happens?
> Broadcast frames are flooded around the **loop forever** (Ethernet frames have no TTL) → **broadcast storm**, duplicate frames, switches' MAC tables keep changing → the network becomes unusable. Fix: **STP** blocks ports until only a tree remains.

> [!question]- Example (CN 06 drill C): why is RIP's ∞ defined as 16, and what follows?
> A small ∞ makes **count-to-infinity stop** after at most 15 steps; consequence: a RIP network can be at most **15 hops** across.

**Read:** [[CN 03 Data Link Framing and Switching#6.1 Why loops are a problem|CN 03 §6.1]] · [[CN 06 Network Layer Routing#5.3 The count-to-infinity problem|CN 06 §5.3]]

## B6 · Classify examples
**Recipe:** match each example to a term, one word each; add the deciding property only if asked.

> [!question]- Example (sheet 1 ex. 8): unicast, broadcast, multicast or anycast? WhatsApp to a classmate · shouting to a friend in the yard · a ticket at the CIT service desk · fire alarm siren · Telegram group · radio programme
> **Unicast · unicast · anycast · broadcast · multicast · multicast.**

**Read:** [[CN 01 Basics#1.6 Cast schemes|CN 01 §1.6]]

---
🔗 [[00 CompNet Plan]] · [[CN Formula Sheet]] · [[CN Mock Exam]] · [[Error Log]]
