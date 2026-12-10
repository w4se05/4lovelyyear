---
title: Every formula and calculation type, with method, traps and fresh drills
course: Computer Networks
type: practice
up: "[[00 CompNet Plan]]"
tags:
  - cn
  - practice
  - formulas
---

# CN Formula Sheet

> [!info] How to use this
> - Every calculation type from scripts 02–06 and sheets 1–4 (WS26) and the WS25 scripts 07–08 and sheets 5–6, in one place.
> - Each block: **formula → method → trap → a fresh drill** (answer hidden, checked with a script).
> - Do the drills closed-book with a calculator. Wrong answer → write it in the Error Log.
> - Network layer (subnetting, IPv6 notation, fragmentation) is §8, routing §9, TCP §10 (from the WS25 material).

---

## 1. Units first
| Rule | Value |
|---|---|
| Data rates are **decimal** | $1\,\text{kbps} = 10^3$, $1\,\text{Mbps} = 10^6$, $1\,\text{Gbps} = 10^9\,\text{bit/s}$ |
| File sizes: decimal or binary? | **KB/MB/GB/PB $= 10^{3n}\,\text{B}$**; **KiB/MiB/GiB/PiB $= 2^{10n}\,\text{B}$** |
| Bytes ↔ bits | $\times 8$ / $\div 8$ |
| Speed of light | $c = 299\,792\,458\,\text{m/s}$ ($\approx 3 \cdot 10^8$) |
| Velocity factor | vacuum 1 · twisted pair 0.6 · fiber 0.67 · coax 0.77 |
| Light in fiber (Hahm's tasks) | $\approx 200\,000\,\text{km/s} = 2 \cdot 10^8\,\text{m/s}$ |

---

## 2. Latency and the bandwidth-delay product ([[CN 01 Basics]] §1.9)
> [!definition] Formulas
> - $\text{Latency} = \text{propagation} + \text{transmission} + \text{waiting}$
> - $\text{Propagation} = \dfrac{\text{distance}}{c \times \text{velocity factor}}$
> - $\text{Transmission} = \dfrac{\text{size [bit]}}{\text{rate [bit/s]}}$ ($= 0$ for a single bit)
> - **Waiting** = buffering in devices (0 on a direct line; per forwarding station otherwise)
> - $\text{Bits on the line} = \text{rate} \times \text{propagation delay}$

> [!warning] Traps
> - $n$ stations in a chain → **$n - 1$ forwarding steps**.
> - Doubling the rate halves only the **transmission** part.
> - At high rates **propagation dominates**.

> [!question]- Drill 1: 1500-byte frame, 100 Mbps, 2 km of twisted pair, direct line. Latency?
> Propagation $= \dfrac{2000}{0.6 \cdot 299\,792\,458} \approx \mathbf{11.1}\,\boldsymbol{\mu}\textbf{s}$. Transmission $= \dfrac{12\,000\,\text{bit}}{10^8} = \mathbf{120}\,\boldsymbol{\mu}\textbf{s}$. Latency $\approx \mathbf{131.1}\,\boldsymbol{\mu}\textbf{s}$.

> [!question]- Drill 2: 1 Gbps link, 10 ms propagation delay. Bits on the line?
> $10^9 \cdot 0.01 = \mathbf{10^7}\,\textbf{bit} = \mathbf{1.25}\,\textbf{MB}$.

> [!question]- Drill 3: 5000 km fiber ($2 \cdot 10^8\,\text{m/s}$), 1 kB message at 1 Mbps. Which part dominates?
> Propagation **25 ms**, transmission $8000 / 10^6 = \mathbf{8}\,\textbf{ms}$ → **propagation dominates**; latency **33 ms**.

---

## 3. Transfer time ([[CN 01 Basics]] §1.9)
> [!definition] Formula
> $$t = \frac{\text{size [bit]}}{\text{rate [bit/s]}}$$

> [!question]- Drill 4: a 4 GiB file over 50 Mbit/s?
> $4 \cdot 2^{30} \cdot 8 = 34\,359\,738\,368\,\text{bit}$, and $\dfrac{34\,359\,738\,368\,\text{bit}}{5 \cdot 10^7\,\text{bit/s}} \approx \mathbf{687.2}\,\textbf{s} \approx$ **11 min 27 s**.

---

## 4. Bit rate, symbol rate, Hartley, Shannon ([[CN 02 Physical Layer]] §1.4–1.7)
> [!definition] Formulas
> - $\text{bit rate} = \text{symbol rate} \times \log_2 V$ ($V$ = number of symbol values)
> - **Hartley** (noiseless): $R = 2 \cdot H \cdot \log_2 V$
> - **Shannon-Hartley** (noisy): $R = H \cdot \log_2\left(1 + \dfrac{S}{N}\right)$
> - **dB:** $\text{SNR}_{\text{dB}} = 10 \cdot \log_{10}(S/N) \iff S/N = 10^{\text{dB}/10}$
> - Reverse Shannon: $S/N = 2^{R/H} - 1$
> - Power: $P_{\text{signal}} = S/N \times P_{\text{noise}}$

> [!warning] Traps
> - **Never put dB into Shannon.** Convert first. 10 dB = 10×, 20 dB = 100×, 30 dB = 1000×, 3 dB $\approx$ 2×.
> - $\log_2 x = \dfrac{\ln x}{\ln 2}$ (or $\dfrac{\log_{10} x}{0.301}$) on a calculator without $\log_2$.
> - Bits per symbol must be a whole number in practice → round **up** ($33\,600 / 3429 \approx 9.8 \to 10$).
> - Manchester: **$\text{baud} = 2 \times \text{bit rate}$**.

> [!question]- Drill 5: 16-QAM (16 symbol values) at 2400 baud. Bit rate?
> $\log_2 16 = 4$ → **9600 bit/s**.

> [!question]- Drill 6: noiseless 3 kHz channel with 4 levels; then the same channel with 20 dB SNR.
> Hartley: $2 \cdot 3000 \cdot 2 = \mathbf{12}\,\textbf{kbit/s}$. Shannon: $S/N = 100$ → $3000 \cdot \log_2 101 \approx \mathbf{19.97}\,\textbf{kbit/s}$.

> [!question]- Drill 7: 1 MHz channel, 20 dB. Max. rate?
> $10^6 \cdot \log_2(101) \approx \mathbf{6.66}\,\textbf{Mbit/s}$.

> [!question]- Drill 8: $S/N = 500$. In dB?
> $10 \cdot \log_{10} 500 \approx \mathbf{27}\,\textbf{dB}$.

> [!question]- Drill 9 (gold): 33.6k modem, 3429 baud, $H = 3100\,\text{Hz}$, noise 0.1 kW.
> **$\approx 10$ bit/symbol**; $S/N = 2^{33\,600/3100} - 1 \approx \mathbf{1830} \approx \mathbf{32.6}\,\textbf{dB}$; $P_{\text{signal}} = \mathbf{183}\,\textbf{kW}$.

---

## 5. Ethernet numbers ([[CN 03 Data Link Framing and Switching]] §3)
> [!definition] Formulas and sizes
> - Frame: $\text{preamble } 7 + \text{SFD } 1 + \text{dst } 6 + \text{src } 6 + (\text{VLAN } 4) + \text{type } 2 + \text{payload } 46\text{–}1500 + \text{FCS } 4$.
> - **Min. 72 B** (64 B without preamble/SFD) · **max. 1526 B** (1530 with VLAN) · **MTU 1500 B**.
> - **Interframe gap** $= 96\ \text{bit times} = \dfrac{96}{\text{rate}}$.
> - MAC address: 48 bit, OUI 24 bit → $2^{24} = 16\,777\,216$ devices per OUI.

> [!question]- Drill 10: interframe gap at 10 Gbps?
> $96 / 10^{10}\,\text{s} = \mathbf{9.6}\,\textbf{ns}$.

> [!question]- Drill 11: payload of 20 bytes in an Ethernet frame. How many pad bytes?
> Minimum payload 46 → **26 pad bytes**.

---

## 6. Framing: stuffing ([[CN 03 Data Link Framing and Switching]] §2)
> [!definition] Rules
> - **BISYNC:** in the payload, ETX → `10 03`, DLE → `10 10`. A bare `03` ends the payload.
> - **HDLC:** flag `01111110`. After **five 1s** insert a **0**; the counter restarts after the stuffed 0.

> [!question]- Drill 12: bit-stuff `1111 1111 1111 1111` (16 ones).
> `11111 0 11111 0 11111 0 1` → **1111101111101111101** (19 bits, 3 stuffed).

> [!question]- Drill 13: payload area `10 10 41 10 03 42` before the final `03`. Payload?
> `10 10` → 10, `41`, `10 03` → 03, `42` → **10 41 03 42**.

---

## 7. Error control ([[CN 04 Data Link MAC and Error Control]] §4)
> [!definition] Formulas
> - **Hamming distance** of two words = number of 1s in their XOR. Of a code = the minimum over all pairs.
> - **Detect $k$: $d = k + 1$. Correct $k$: $d = 2k + 1$.** ($d$ detects $d - 1$, corrects $\left\lfloor \frac{d-1}{2} \right\rfloor$.)
> - **Parity:** even → total number of 1s even.
> - **CRC:** degree $r = \text{generator bits} - 1$ → append $r$ zeros → XOR-divide → remainder ($r$ bits, pad with 0s) → append. Receiver: remainder 0 = OK. Detects **all bursts $\leq r$**.
> - **ALOHA max. throughput:** pure $\frac{1}{2e} \approx$ **18.4 %**, slotted $\frac{1}{e} \approx$ **36.8 %**.

> [!question]- Drill 14: Hamming distance of 10110110 and 11100011?
> XOR = 01010101 → **4**.

> [!question]- Drill 15: CRC, payload 101110, generator 1001.
> Remainder **011** → send **101110011**.

> [!question]- Drill 16: CRC, payload 1101011011, generator 10011.
> Remainder **1110** → send **11010110111110**.

> [!question]- Drill 17: which $d$ is needed to correct 2 errors? What can $d = 6$ do?
> **$d = 5$.** $d = 6$ detects **5**, corrects **2**.

---

## 8. Network layer: IPv4 subnetting, IPv6 notation, fragmentation ([[CN 05 Network Layer IP]] §4–§5)
> [!definition] Formulas
> - **Prefix /p** → mask has $p$ ones; host bits $h = 32 - p$.
> - **Addresses** per network $= 2^h$, **usable hosts $= 2^h - 2$** (network + broadcast reserved).
> - **Network address** = IP **AND** mask · **broadcast** = network with all host bits 1 · **first host** = network + 1 · **last host** = broadcast − 1.
> - **Block size** in the interesting byte $= 256 - \text{mask byte}$; the network address is the largest multiple of the block size $\leq$ the IP byte.
> - Mask bytes: 128, 192, 224, 240, 248, 252, 254, 255 (/25 … /32 inside one byte).
> - Splitting a /24 into $2^s$ subnets → prefix $/24{+}s$, hosts $2^{8-s} - 2$.
> - **Same subnet?** own mask AND destination = own network → direct, else router.
> - **Expected transmissions** with success probability $p$ per try: $\frac{1}{p}$ (geometric). $n$ frames, no error control: $\frac{n}{p^n}$; with detection + retransmission: $\frac{n}{p}$.
> - **Fragmentation (IPv4):** data per fragment $\leq \text{MTU} - 20$, rounded **down to a multiple of 8**; offset field $= \frac{\text{byte position}}{8}$; MF = 1 except on the last fragment.
> - **IPv6 expand:** `::` = $8 - (\text{written blocks})$ zero blocks. **IPv4-mapped:** `::ffff:` + IPv4 in hex.

> [!warning] Traps
> - Network address and broadcast are **not** hosts (the −2).
> - When the mask splits the **3rd** byte (/17–/23), the broadcast ends in **.255** of the **last** 3rd-byte value of the block, e.g. /23 → x.y.31.255.
> - `::` only **once**; shorten the **longest** zero run; `0db8` → `db8`, but never drop **trailing** zeros (`03ec` → `3ec`, `0700` → `700`).
> - 172.16/12 is 172.**16**–172.**31** only.

> [!question]- Drill 18: 10.37.200.77/20: mask, network, first/last host, broadcast, hosts?
> Mask **255.255.240.0**; 3rd byte 200 AND 240 = 192 → network **10.37.192.0**, first **10.37.192.1**, last **10.37.207.254**, broadcast **10.37.207.255**, hosts $2^{12} - 2 =$ **4,094**.

> [!question]- Drill 19: 192.168.5.130/26?
> Block 64 → 128 ≤ 130 < 192 → network **192.168.5.128**, hosts **.129 – .190**, broadcast **.191**, **62** hosts.

> [!question]- Drill 20: A /24 is split into 8 equal subnets. Prefix and hosts per subnet?
> $8 = 2^3$ → **/27**, $2^5 - 2 =$ **30** hosts each.

> [!question]- Drill 21: Private or public: 172.20.4.1, 172.32.1.1, 192.169.0.1, 10.255.0.3?
> 172.20.4.1 **private** · 172.32.1.1 **public** · 192.169.0.1 **public** · 10.255.0.3 **private**.

> [!question]- Drill 22: Shorten 2001:0db8:0000:0000:0000:0000:1428:57ab. Expand fe80::1:2.
> **2001:db8::1428:57ab** · **fe80:0000:0000:0000:0000:0000:0001:0002**.

> [!question]- Drill 23: 10 frames, each arrives with $p = 0.9$. Expected frames sent without error control and with detection + retransmission?
> $\frac{10}{0.9^{10}} \approx$ **28.7** · $\frac{10}{0.9} \approx$ **11.1**.

> [!question]- Drill 24: A 2,400-byte IPv4 packet (20-byte header) crosses a link with MTU 1,000. Fragments?
> Max data $1000 - 20 = 980$ → round down to multiple of 8 → **976**. Data 2,380 → **976 / 976 / 428** bytes; total lengths 996 / 996 / 448; offsets **0 / 122 / 244**; MF 1 / 1 / 0.

---

## 9. Routing: Dijkstra, Bellman-Ford, longest prefix match ([[CN 06 Network Layer Routing]])
| What | Rule |
|---|---|
| Path cost | sum of the link metrics on the path |
| Bellman-Ford update | if $\text{Metric}_{ij} + \text{Metric}_{jk} < \text{Metric}_{ik}$: next hop to $k$ := $j$, cost := $\text{Metric}_{ij} + \text{Metric}_{jk}$ |
| Dijkstra | visit the unvisited node with the smallest distance; relax its unvisited neighbours; record `distance, predecessor` |
| RIP failure detection (no triggered updates) | $15 \cdot 30\ \text{s} = 450\ \text{s} = 7{:}30$ min ($\infty = 16$) |
| Longest prefix match | of all entries with `dest AND mask = network`, take the **longest** mask; default `/0` last |

> [!tip] Method for Dijkstra in the exam
> Step table: one row per visited node, one column per node, cells `distance, predecessor`. Once visited, a node's value is **final**. Ties: either order, same distances. Finish with the list "node: cost, predecessor" (that's what the mock exam asks).

> [!warning] Traps
> - The **direct** edge is often **not** the shortest path. Always relax.
> - In Bellman-Ford, good news spreads **one hop per round**: a 3-hop route appears only in the 3rd exchange.
> - Longest prefix match: a `/32` host route beats everything; check that the destination is really **inside** the range (e.g. /28 from .0 covers only .0–.15).

> [!question]- Drill 25: Dijkstra from S: S–A 4, S–B 1, B–A 2, A–C 1, B–C 5, C–T 3, B–T 8. Cost and predecessor of every node?
> Visit order S, B (1), A (3, via B), C (4, via A), T (7, via C).
> **A 3, B** · **B 1, S** · **C 4, A** · **T 7, C**. (B–T 8 gives 9, C–T gives 7.)

> [!question]- Drill 26: Routing table: 0.0.0.0/0 eth0 · 10.0.0.0/8 eth1 · 10.1.0.0/16 eth2 · 10.1.2.0/24 eth3 · 10.1.2.128/25 wlan0. Interface for 10.1.2.200, 10.1.2.5, 10.1.9.9, 10.200.0.1, 11.0.0.1?
> **wlan0** (/25) · **eth3** (/24) · **eth2** (/16) · **eth1** (/8) · **eth0** (default).

> [!question]- Drill 27: A distance vector protocol sends updates every 20 s, ∞ = 16. Worst-case time to detect a failure without triggered updates?
> $15 \cdot 20\ \text{s} = 300\ \text{s} =$ **5 min**.

---

## 10. Transport layer: TCP numbers and windows ([[CN 07 Transport Layer]])
| What | Formula |
|---|---|
| MSS (IPv4) | $\text{MSS} = \text{MTU} - 40$ (Ethernet: 1460) · IPv6: $\text{MTU} - 60$ |
| Next Seq | last Seq + payload length (**SYN, FIN count 1**, pure ACK counts 0) |
| ACK number | Seq of the received segment + its payload length (+1 for SYN/FIN) |
| Window the sender may use | $\min(\text{rwnd}, \text{cwnd})$, rwnd max $2^{16} - 1 = 65{,}535$ B |
| Slow start | cwnd $= 1, 2, 4, 8, \dots$ MSS per RTT until threshold / rwnd / timeout |
| Timeout (Tahoe) | threshold $:= \text{cwnd}/2$, cwnd $:= 1$ MSS |
| 3 duplicate ACKs (Reno) | fast retransmit; fast recovery: cwnd $:=$ threshold, then linear |
| Throughput with fixed window | $\text{throughput} = \dfrac{\text{window}}{\text{RTT}}$, $\text{RTT} = 2 \cdot$ one-way delay |
| Efficiency | throughput / link rate |
| Window for a full link | $\ge$ bandwidth · RTT (bandwidth-delay product) |
| Header overhead | $\dfrac{\text{headers}}{\text{headers} + \text{payload}}$; TCP 20, UDP 8, IPv4 20, IPv6 40 B |
| Silly window avoidance | announce only when $\ge 25\,\%$ of the buffer or $\ge 1$ MSS is free |

> [!warning] Traps
> - RTT = **two** one-way delays.
> - The pure ACK does **not** move the sender's Seq: the next data segment reuses the same Seq.
> - "Window after $n$ successful transmissions" after a timeout: list the windows (1, 2, 4, 8 …) and stop at the threshold; say whether you mean the window **used** in the $n$-th transmission or the one **after** it (sheet 6 ex. 4.2).

> [!question]- Drill 28: MSS 1 kB, RTT 50 ms, receive window 16 kB, no losses. When can the first full window be sent?
> Bursts 1, 2, 4, 8 kB at 0, 50, 100, 150 ms → **16 kB at 200 ms**.

> [!question]- Drill 29: MSS 1 kB, cwnd 40 kB when a timeout occurs. Windows of the next 8 transmissions (no losses, receive window large)?
> threshold 20 kB → **1, 2, 4, 8, 16, 20, 21, 22** kB (16 → 32 is capped at the threshold 20, then +1 per RTT).

> [!question]- Drill 30: Window 32,000 B, RTT 40 ms, link 100 Mbit/s. Throughput, efficiency, and window needed to fill the link?
> $\frac{32{,}000 \cdot 8}{0.04} =$ **6.4 Mbit/s** → **6.4 %**. Needed: $100 \cdot 10^6 \cdot 0.04 = 4\ \text{Mbit} =$ **500 kB**.

> [!question]- Drill 31: 1,460 B payload in TCP over IPv6. Share of payload?
> $\frac{1460}{1460 + 20 + 40} = $ **96.1 %**.

> [!question]- Drill 32: Client ISN 1000, server ISN 5000. Handshake, then the client sends 300 B, the server ACKs, the client sends 200 B, the server ACKs. All Seq/Ack values?
> SYN Seq 1000 · SYN-ACK Seq 5000, Ack 1001 · ACK Seq 1001, Ack 5001 · data Seq **1001** (300 B), Ack 5001 · ACK Seq **5001**, Ack **1301** · data Seq **1301** (200 B), Ack 5001 · ACK Seq **5001**, Ack **1501**.

---

## 🔗 Links
[[CN 01 Basics]] · [[CN 02 Physical Layer]] · [[CN 03 Data Link Framing and Switching]] · [[CN 04 Data Link MAC and Error Control]] · [[CN 05 Network Layer IP]] · [[CN 06 Network Layer Routing]] · [[CN 07 Transport Layer]] · [[CN 08 Application Layer]] · [[CN Mock Exam]] · [[00 CompNet Plan]]
