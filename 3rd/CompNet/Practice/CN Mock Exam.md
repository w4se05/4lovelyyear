---
title: 'WS25 mock exam (24 Dec 2025): 9 tasks, 90 points, official solutions hidden'
course: Computer Networks
type: practice
source: WS2627/CompNet/WS25 reference/Exam/compnet-ws25-mockexam.pdf + compnet-ws25-mockexam-with-solutions.pdf
up: "[[00 CompNet Plan]]"
tags:
  - cn
  - practice
  - exam
---

# CN Mock Exam (WS25)

> [!info] How to use this
> - This is the lecturer's **official WS25 mock exam** with the **official solutions** hidden in each `[!question]-`. Same lecturer and same scripts 01–06 as your WS26 course, so it's the best picture of the exam you have.
> - Do it **in one sitting, 90 minutes**, closed-book, on paper, with a **calculator** and **one single-sided cheat sheet** (the real exam's aids in WS25). Print the [blank PDF](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Exam/compnet-ws25-mockexam.pdf) or work from this page without opening the answers.
> - The exam provides formulas and tables (back pages, summarised at the end of this file). You don't need to memorise them, but you must know **how to use** them.
> - Mark with the hidden solutions, count points, put every mistake in the [[Error Log]]. Grading key below.
> - The lecturer's warning for the real exam: **"Expect different questions!"** Use this to learn the **task types**, not the answers.

| Task | Topic | Points | Note to revise |
|---|---|---|---|
| 1 | True/false with reason (all layers) | 10 | all |
| 2 | Transfer time, goodput, delays, topologies | 8 | [[CN 01 Basics]] |
| 3 | OSI layers: technology, PDU, function | 6 | [[CN 01 Basics]] |
| 4 | Forward or not? Subnet calculation | 15 | [[CN 05 Network Layer IP]] |
| 5 | NAT table, same subnet? | 11 | [[CN 05 Network Layer IP]], [[CN 06 Network Layer Routing]] |
| 6 | TCP handshake / data / teardown table | 14 | [[CN 07 Transport Layer]] |
| 7 | Dijkstra | 9 | [[CN 06 Network Layer Routing]] |
| 8 | TCP vs. UDP, Seq/ACK, silly window, two windows | 10 | [[CN 07 Transport Layer]] |
| 9 | MAC vs. IP address assignment, misconfiguration | 7 | [[CN 03 Data Link Framing and Switching]], [[CN 05 Network Layer IP]] |
| | **Total** | **90** | |

**Grading key (WS25):** 1.0: 90–85.5 · 1.3: 85–81 · 1.7: 80.5–76.5 · 2.0: 76–72 · 2.3: 71.5–67.5 · 2.7: 67–63 · 3.0: 62.5–58.5 · 3.3: 58–54 · 3.7: 53.5–49.5 · 4.0: 49–45 · 5.0: < 45. So **45 points (50 %) pass**.

> [!tip] Where the points are
> Calculation and fill-in tasks (subnetting, NAT, TCP table, Dijkstra, transfer time) are **52 of 90 points**. They're the safest points if you drill them: [[CN Formula Sheet]] §3, §8, §9, §10.

---

## Question 1 (10 points): true or wrong, with a short reason (2 each)

*Give a reason for true statements as well.*

> [!question]- (a) If all stations are connected to the same switch, they can exchange messages directly via the data link layer.
> **True.** They communicate using their **MAC addresses**; a switch forwards frames on layer 2.

> [!question]- (b) Using UDP as transport protocol typically achieves a higher data rate.
> **Wrong.** UDP has **no congestion control**, which usually results in **packet loss**, so the useful data rate isn't higher.

> [!question]- (c) The data rate of a communication channel affects the end-to-end latency of a message exchange.
> **True.** The **transmission delay** = message size / data rate is part of the latency.

> [!question]- (d) To implement a protocol on an upper layer, you have to know all details of the protocol on the layer below.
> **Wrong.** The upper layer only needs the **services and interfaces** of the lower layer (that's the point of layering).

> [!question]- (e) When the host ID of an IPv4 address is 1 (e.g. 192.168.178.1), this address always refers to the router.
> **Wrong.** The router may have **any valid address** of the subnet; .1 is only a convention.

> [!question]- (f) In IPv6 networks it is common to assign multiple IP addresses to a single interface.
> **True.** The huge address space allows **several addresses for different purposes** (link-local, global, privacy/temporary, ULA).

> [!question]- (g) Once a computer has learned the MAC address of a neighbour, it will never send ARP requests for this neighbour again.
> **Wrong.** Entries in the **neighbour (ARP) cache have a lifetime**; they expire and are refreshed.

> [!question]- (h) Since the invention of DNS the use of IP addresses has become obsolete.
> **Wrong.** DNS **resolves names into IP addresses**; packets are still addressed by IP.

> [!question]- (i) In some cases a multicast message is sent to exactly one receiver.
> **True.** The **multicast group may consist of only one host**.

> [!question]- (j) Making local routing decisions is usually more efficient than distributed algorithms because less communication is required.
> **Wrong.** Local routing algorithms typically perform **very badly** because of their **limited knowledge of the topology**.

---

## Question 2 (8 points): delays and topologies

> [!question]- (a) (3 P) A 6K bitmap image has 6144 × 3456 pixels, 3 colour channels of 16 bit = 48 bit per pixel. How long does it take to transmit it uncompressed over 10 Gb/s ($10 \cdot 10^9$ bit/s) Ethernet?
> (1 P each step, official scheme; numbers computed here.)
> - Bytes: $6144 \cdot 3456 = 21{,}233{,}664$ pixels $\cdot\ 6\ \text{B} = 127{,}401{,}984\ \text{B}$
> - Bits: $127{,}401{,}984 \cdot 8 = 1{,}019{,}215{,}872\ \text{bit}$
> - Time: $\dfrac{1{,}019{,}215{,}872\ \text{bit}}{10^{10}\ \text{bit/s}} \approx$ **0.102 s** (about 102 ms)

> [!question]- (b) (1 P) Why is goodput always smaller than the bandwidth of a channel?
> Every communication needs **protocol metadata** (headers, ACKs, retransmissions…), which adds **overhead**; goodput counts only the useful payload.

> [!question]- (c) (2 P) When is propagation delay more relevant for latency, and when transmission delay?
> **Propagation delay** dominates over **very long distances** or at **very high data rates**. Over **short distances** the **transmission delay** is usually dominant.

> [!question]- (d) (1 P) Example of a network with a star topology?
> **Switched Ethernet** (all hosts on one switch).

> [!question]- (e) (1 P) Example of a network with a tree topology?
> A network of **several switches using the Spanning Tree Protocol**.

---

## Question 3 (6 points): OSI layers

*For each layer name one technology or protocol, the PDU, and one function.*

> [!question]- (a) (3 P) Data link layer
> Technology **Ethernet** (or WLAN) · PDU **frame** · function **error control** (or framing, MAC addressing, medium access).

> [!question]- (b) (3 P) Transport layer
> Protocol **TCP** (or UDP) · PDU **segment** (UDP: datagram) · function **congestion control** (or flow control, reliable delivery, multiplexing with ports).

---

## Question 4 (15 points): IP addresses

> [!question]- (a) (7 P) Should a router in the Internet forward these packets? If not, why?
> 1. 160.45.170.10 → 160.45.114.11
> 2. 10.51.0.23 → 35.163.72.93
> 3. 192.109.234.218 → 193.99.144.80
> 4. 172.18.42.23 → 172.20.8.15
> 5. fd41:9312::beef:ea:ff:1927 → 2001:67c:254:b0b0::1
> 6. 2a01:4f8:151:64::10 → 2a00:1450:400f:804::200e
> 7. 2a02:2e0:3fe:1001:302:: → fe80::3772:d265:966c:95e6
>
> 1. **forward** (both public)
> 2. **not**: source **10.51.0.23 is private** (10/8)
> 3. **forward**
> 4. **not**: source and destination are **private** (172.16/12 = 172.16–172.31)
> 5. **not**: source is a **ULA** (fc00::/7, fd… = unique local)
> 6. **forward** (both global unicast 2000::/3)
> 7. **not**: destination is **link-local** (fe80::/10)

> [!question]- (b) (8 P) Network address, first host, last host, broadcast: 193.120.250.90 / 255.255.224.0 and 87.177.106.165 / 255.255.255.192
> **193.120.250.90 / 255.255.224.0 (/19):** 3rd byte 250 = `11111010` AND 224 = `11100000` → `11100000` = 224.
> Network **193.120.224.0** · first **193.120.224.1** · last **193.120.255.254** · broadcast **193.120.255.255**.
>
> **87.177.106.165 / 255.255.255.192 (/26):** 165 = `10100101` AND 192 = `11000000` → `10000000` = 128.
> Network **87.177.106.128** · first **87.177.106.129** · last **87.177.106.190** · broadcast **87.177.106.191**.

---

## Question 5 (11 points): NAT and subnets

> [!question]- (a) (8 P) NAT: device C (10.0.0.4) sends an HTTP request to a web server on device Z (193.104.220.7, port 443). Router/NAT: LAN 10.0.0.1, public 194.95.83.45. NAT table: 10.0.0.3:32123 ↔ 194.95.83.45:19287 · 10.0.0.4:44455 ↔ 194.95.83.45:56478 · 10.0.0.5:12121 ↔ 194.95.83.45:15263. Fill in source and destination (IP:port) of messages 1 (C → router), 2 (router → Z), 3 (Z → router), 4 (router → C).
> | Msg | Source | Destination |
> |---|---|---|
> | 1 | **10.0.0.4:44455** | **193.104.220.7:443** |
> | 2 | **194.95.83.45:56478** | **193.104.220.7:443** |
> | 3 | **193.104.220.7:443** | **194.95.83.45:56478** |
> | 4 | **193.104.220.7:443** | **10.0.0.4:44455** |
>
> The NAT replaces the **private source** IP:port with its **public IP + mapped port** (from the table row of 10.0.0.4) and reverses it for the reply. The server side never changes.

> [!question]- (b) (3 P) Sender 145.34.111.25, receiver 145.34.109.200, mask 255.255.248.0 (binary given for both as /21). Network addresses? Does the packet leave the subnet?
> /21: 3rd byte AND `11111000`: 111 = `01101111` → `01101000` = 104; 109 = `01101101` → `01101000` = 104.
> Sender **145.34.104.0**, receiver **145.34.104.0** → **no**, it stays in the subnet.
>
> ⚠️ The task sheet prints the receiver's mask in decimal as 255.255.**252**.0 but in binary as /21. The official solution uses /21. (With /22, the receiver's network would be 145.34.108.0.) If an exam task looks inconsistent, write down which value you use.

---

## Question 6 (14 points): TCP

> [!question]- (a) (4 P) Handshake. Message 1: SYN, Seq 3247, Ack 0. The server's initial sequence number is 7. Fill in messages 1–3 (ACK, SYN, FIN, payload, Seq, Ack).
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 1 | 0 | 1 | 0 | 0 | 3247 | 0 |
> | 2 | 1 | 1 | 0 | 0 | 7 | **3248** |
> | 3 | 1 | 0 | 0 | 0 | **3248** | **8** |

> [!question]- (b) (5 P) Data transfer. Message 4: payload 130, Seq 50, Ack 500. Message 5: ACK, payload 200, Seq 500, Ack 180. Message 6 carries 130 bytes, message 7 carries 20 bytes. Fill in 6 and 7.
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 4 | 0 | 0 | 0 | 130 | 50 | 500 |
> | 5 | 1 | 0 | 0 | 200 | 500 | 180 |
> | 6 | **1** | 0 | 0 | **130** | **180** | **700** |
> | 7 | **1** | 0 | 0 | **20** | **700** | **310** |

> [!question]- (c) (5 P) Termination. Message 8: FIN, Seq 1, Ack 2342. Fill in 9–11.
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 8 | 0 | 0 | 1 | 0 | 1 | 2342 |
> | 9 | **1** | 0 | 0 | 0 | **2342** | **2** |
> | 10 | 0 | 0 | **1** | 0 | **2342** | **2** |
> | 11 | **1** | 0 | 0 | 0 | **2** | **2343** |

---

## Question 7 (9 points): Dijkstra

> [!question]- Shortest paths from A; give cost and predecessor of every node. Edges: A–B 2, A–C 15, A–D 3, A–E 7, B–E 3, C–D 4, C–G 6, D–E 1, D–F 10, D–G 9, E–F 2, F–G 1.
> ```mermaid
> flowchart LR
>   A ---|2| B
>   A ---|15| C
>   A ---|3| D
>   A ---|7| E
>   B ---|3| E
>   C ---|4| D
>   C ---|6| G
>   D ---|1| E
>   D ---|10| F
>   D ---|9| G
>   E ---|2| F
>   F ---|1| G
> ```
> **B 2, A** · **C 7, D** · **D 3, A** · **E 4, D** · **F 6, E** · **G 7, F**.
> Step table in [[CN 06 Network Layer Routing]] (Practice, Drill A).

---

## Question 8 (10 points): TCP and UDP

> [!question]- (a) Explain the differences between TCP and UDP.
> **UDP:** connectionless · less complex / more lightweight · best effort, no guarantees. **TCP:** connection-oriented · reliable · guarantees order · eliminates duplicates (+ flow and congestion control).

> [!question]- (b) What does the Seq number in a TCP segment specify?
> The **position of the segment's first byte** in the data stream.

> [!question]- (c) What does the ACK number specify?
> The **sequence number of the next expected segment** (byte).

> [!question]- (d) How does silly window syndrome avoidance work?
> The receiver announces free space in the receive window **only when 25 % of the receive buffer is free or a segment of size MSS** can be received.

> [!question]- (e) Why does the sender keep two windows instead of one?
> The **receive window** (sent by the receiver) avoids congestion of the **receiver**; the **congestion window** (kept by the sender) avoids congestion of the **network**.

---

## Question 9 (7 points): MAC and IP addresses

> [!question]- (a) (1 P) How is a MAC address usually assigned to a host?
> By the **vendor** to the **NIC** (burned in).

> [!question]- (b) (1 P) How is an IP address usually assigned to a host?
> Via **DHCP** or **SLAAC** during network initialisation of the host.

> [!question]- (c) (2 P) Why does a host need both a MAC address and an IP address to communicate in the Internet?
> The **MAC** address is needed for **local** communication, without depending on any address assignment. The **IP** address is needed for **global** communication in a **structured, hierarchical** way (routing).

> [!question]- (d) (1 P) What likely happens if you set your computer's MAC address to that of a web server somewhere in a datacenter?
> Most likely **nothing**: you and the server are in **different networks**, and MAC addresses are only used **locally**.

> [!question]- (e) (2 P) What likely happens if you set your computer's IP address to that of a web server in a datacenter?
> You will most likely **receive no packets** for that address, because **no router** in the Internet forwards packets for it to **your network**. If you send a request from that address, you'll **never get a response**.

---

## Provided on the exam: formulas and tables (back pages)

> [!info] What the WS25 exam handed out
> - **WKS sampling theorem:** $f_S = 2 \cdot f_{max}$
> - **Hartley:** $C = 2 \cdot H \cdot \log_2(V)$ · **Shannon-Hartley:** $C = H \cdot \log_2(1 + S/N)$
> - **Latency** = propagation delay + transmission delay + waiting time; propagation delay = distance / (speed of light · velocity factor)
> - Change of base: $\log_b(x) = \frac{\log_d(x)}{\log_d(b)}$
> - **Line codes** (definitions of NRZ, NRZI, MLT-3, RZ, unipolar RZ, Manchester, differential Manchester; note the course's convention: **Manchester 0 = falling edge, 1 = rising edge**; differential Manchester: 0 = level change at the start and the middle, 1 = change only in the middle)
> - **IPv4 ranges:** 127.0.0.1 loopback · class A /8 prefix `0` · B /16 prefix `10` · C /24 prefix `110` · D multicast prefix `1110` · private 10/8, 172.16/12, 192.168/16 · link-local 169.254/16
> - **IPv6 ranges:** ::1 loopback · fc00::/7 unique local · fe80::/10 link-local · ff00::/8 multicast · ff02::1:ff00:0/104 solicited-node multicast
> - **Decimal ↔ binary table** 0–255 and a **units table** (1 kB = 1,000 B, decimal!)
>
> Not provided (as far as the mock shows): TCP rules, Dijkstra, CRC method, Hamming rules, subnet method, port numbers, header sizes. Those go on your **cheat sheet** or in your head.

## 🔗 Sources
Blank: [compnet-ws25-mockexam.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Exam/compnet-ws25-mockexam.pdf) · Solutions: [compnet-ws25-mockexam-with-solutions.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Exam/compnet-ws25-mockexam-with-solutions.pdf) · Exam rules: WS25 script 10 → [[CN 08 Application Layer]] §8 · [[CN Formula Sheet]] · [[00 CompNet Plan]]
