---
title: Every exam question type, explained, with exam-style tasks and hidden solutions
course: Computer Networks
type: practice
up: "[[00 CompNet Plan]]"
tags:
  - cn
  - practice
  - question-types
---

# CN Question Types — what the exam asks, and how to answer it

This page is your exam in miniature. It covers every kind of task Prof. Hahm used in the WS25 mock exam and on the exercise sheets. For each type you get:

- **What the examiner is really checking**, so you know what earns the points.
- **A method** you can follow under time pressure, even when you're nervous.
- **An exam-style task** with point values, written the way it would appear on the paper.
- **A full solution, hidden.** Click to open it. It shows the working *and* a model answer: what you would actually write down.
- **Where students lose points**, and a link to the part of your notes that explains the topic.

> [!info] How to get the most out of it
> - **Cover, solve, compare.** Do the task on paper first, with a calculator, before you open the solution. Reading a solution you haven't tried teaches you very little.
> - **Points:** values marked like *(4 P)* follow the WS25 mock's scale. Values marked *(~4 P)* are estimates for types the mock didn't include.
> - 🔒 = this type was on the WS25 mock. The mock's own questions are deliberately **not** on this page, so [[CN Mock Exam]] stays fresh for your timed Mock 1.
> - **What the exam prints for you (WS25):** Hartley, Shannon, the latency formulas, line-code definitions, IPv4/IPv6 special ranges, and the binary and units tables. You don't memorise these, but you must be fast at *using* them.
> - The lecturer's own warning: *"Expect different questions!"* Learn the **method** behind each task, not the numbers.

---

# Part A — Calculation and fill-in tasks
These are the safest points in the exam: once you know the method, the answer is either right or wrong, and you get partial credit for each correct step. In the WS25 mock they were worth 52 of 90 points.

## 1 · Transfer time and latency 🔒
**What the examiner checks:** that you can separate the three parts of latency and keep your units straight. Most lost points here are unit mistakes (bytes vs. bits, KB vs. KiB), not misunderstandings.

**Method**
1. Convert the size to **bits** (× 8). Watch for binary units: 1 GiB = 2³⁰ B, but 1 GB = 10⁹ B.
2. **Transmission delay** = size ÷ data rate. This is how long it takes to push all the bits onto the wire.
3. **Propagation delay** = distance ÷ signal speed. This is how long one bit takes to travel. Signal speed = c × velocity factor (or a given speed, e.g. 200,000 km/s in fibre).
4. **Waiting time** = time spent in intermediate stations (0 on a direct link).
5. **Latency = propagation + transmission + waiting.** Bits on the line = data rate × propagation delay.

> [!question] Task 1 (~6 P)
> A song file of 30 · 10⁶ bit is sent over a 5000 km fibre link (signal speed 200,000 km/s). There are no intermediate stations.
> a) (3 P) Compute the end-to-end latency at a data rate of 1 Mbit/s and of 100 Mbit/s.
> b) (1 P) How many bits are "on the line" at each of these rates?
> c) (2 P) Compute the latency at 10 Gbit/s. Would upgrading the link further reduce the latency noticeably? Explain.

> [!success]- Solution
> **a)** Propagation delay is the same for every rate:
> $t_{prop} = \dfrac{5 \cdot 10^6\ \text{m}}{2 \cdot 10^8\ \text{m/s}} = 0.025\ \text{s} = 25\ \text{ms}$
>
> | Rate | Transmission $= \frac{30 \cdot 10^6\ \text{bit}}{\text{rate}}$ | Latency = 25 ms + transmission |
> |---|---|---|
> | 1 Mbit/s | 30 s | **≈ 30.025 s** |
> | 100 Mbit/s | 0.3 s | **325 ms** |
>
> **b)** Bits on the line = rate × propagation delay: $10^6 \cdot 0.025 =$ **25 kbit** at 1 Mbit/s, and $10^8 \cdot 0.025 =$ **2.5 Mbit** at 100 Mbit/s.
>
> **c)** Transmission $= \frac{30 \cdot 10^6}{10^{10}} = 3\ \text{ms}$, so the latency is **25 ms + 3 ms = 28 ms**.
> **Model answer:** *"At 10 Gbit/s the propagation delay (25 ms) dominates the latency. A faster link only shrinks the transmission delay, which is already just 3 ms. The propagation delay depends on distance and signal speed, which a faster link cannot change, so further upgrades would barely reduce the latency."*

**Where students lose points**
- Forgetting × 8 when the size is given in bytes.
- Thinking a faster link halves the *whole* latency. Only the transmission part shrinks.
- With *n* stations in a chain there are only **n − 1** forwarding steps.

**Read more:** [[CN 01 Basics#1.9 Bandwidth, throughput, goodput, latency|CN 01 §1.9 — bandwidth, throughput, latency]] · drills in [[CN Formula Sheet]] §2–3

---

## 2 · Should a router forward this packet? 🔒
**What the examiner checks:** that you recognise the special address ranges (private, link-local, loopback, unique local) and know they are **not routed in the Internet**. The ranges are printed on the exam, so this task is about *applying* them quickly and giving the right reason.

**Method**
1. Look at **both** addresses, source and destination. Students often check only the destination.
2. Compare each one with the printed ranges:
   - IPv4 private: 10.0.0.0/8, 172.16.0.0/12 (172.16–172.31 only), 192.168.0.0/16
   - IPv4 link-local: 169.254.0.0/16 · loopback: 127.0.0.0/8
   - IPv6 unique local (ULA): fc00::/7 (in practice starts with fd) · link-local: fe80::/10 · loopback: ::1
3. If either address is in one of these ranges, the packet is **not forwarded**. Write down *which* address and *which* range.

> [!question] Task 2 (5 P)
> Should a router in the Internet forward the following packets (source → destination)? If not, give the reason.
> 1. 172.20.4.1 → 85.13.1.1
> 2. 172.32.1.1 → 85.13.1.1
> 3. 169.254.10.3 → 85.13.1.1
> 4. 85.13.1.1 → 192.168.0.20
> 5. fd04:2342:815:1::5 → 2a00:1450:400f:804::200e

> [!success]- Solution
> 1. **Not forwarded.** The source 172.20.4.1 is a **private address** (172.16.0.0/12 covers 172.16–172.31), so replies could never be routed back to it.
> 2. **Forwarded.** 172.32.1.1 lies just *outside* 172.16.0.0/12, so it is a public address. The destination is public too.
> 3. **Not forwarded.** The source is a **link-local address** (169.254.0.0/16). Link-local addresses are only valid on the local link.
> 4. **Not forwarded.** The destination 192.168.0.20 is **private** (192.168.0.0/16) and is not reachable through the Internet.
> 5. **Not forwarded.** The source starts with fd, so it is a **unique local address** (fc00::/7), the IPv6 counterpart of a private address. The destination (2a00:…) is a normal global unicast address, but that doesn't help.

**Where students lose points**
- Calling 172.32.x.x private. The /12 range ends at 172.31.255.255.
- Writing only "no" without naming the range. The reason is usually where half the points are.

**Read more:** [[CN 05 Network Layer IP#4.7 Private networks|CN 05 §4.7 — private networks]] · [[CN 05 Network Layer IP#5.4 IPv6 address types (RFC 4291)|CN 05 §5.4 — IPv6 address types]]

---

## 3 · Subnet calculation and "same subnet?" 🔒
**What the examiner checks:** that you can do the AND with the mask in binary, and that you know the network and broadcast addresses can't be given to a host. Expect one point per value: network, first host, last host, broadcast.

**Method**
1. Find the **interesting byte**: the one where the mask is neither 255 nor 0. Only that byte needs real work.
2. Write the IP byte and the mask byte in **binary** (the conversion table is printed).
3. **Network address** = IP AND mask (all host bits become 0).
4. **Broadcast** = network address with all host bits set to 1.
5. **First host** = network + 1. **Last host** = broadcast − 1. **Number of hosts** = 2^h − 2, where h = number of host bits.
6. **Same subnet?** AND *both* addresses with the sender's mask. Same result → delivered directly. Different → the packet goes to the router (default gateway).

> [!question] Task 3 (~11 P)
> a) (4 P) A host has the address 151.175.31.100 with the mask 255.255.254.0. Give the network address, the first and last usable host address, and the broadcast address. How many hosts fit in this network?
> b) (4 P) Same address, but with the mask 255.255.255.240.
> c) (3 P) A host 201.20.222.13 with mask 255.255.255.240 sends a packet to 201.20.222.17. Compute both network addresses. Does the packet leave the subnet? What does the sender do as a consequence?

> [!success]- Solution
> **a) Mask 255.255.254.0 = /23.** The interesting byte is the 3rd: 31 = `00011111`, mask = `11111110`.
> AND → `00011110` = 30. The host part is the last bit of byte 3 plus all 8 bits of byte 4, so h = 9.
>
> | | Address | Bytes 3–4 in binary |
> |---|---|---|
> | Network | **151.175.30.0** | `0001111 0 . 00000000` |
> | First host | **151.175.30.1** | |
> | Last host | **151.175.31.254** | |
> | Broadcast | **151.175.31.255** | `0001111 1 . 11111111` |
>
> Hosts: $2^9 - 2 =$ **510**.
>
> **b) Mask 255.255.255.240 = /28.** Interesting byte is the 4th: 100 = `01100100`, mask = `11110000`.
> AND → `01100000` = 96. Host bits h = 4, block size 16.
> Network **151.175.31.96**, first host **151.175.31.97**, last host **151.175.31.110**, broadcast **151.175.31.111** (`01101111`). Hosts: $2^4 - 2 =$ **14**.
>
> **c)** Mask /28, 4th byte AND `11110000`:
> - Sender: 13 = `00001101` → `00000000` → network **201.20.222.0**
> - Receiver: 17 = `00010001` → `00010000` → network **201.20.222.16**
>
> **Model answer:** *"The network addresses differ (201.20.222.0 vs. 201.20.222.16), so the packet leaves the subnet. The sender does not deliver it directly: it sends the frame to its default gateway (router), using ARP to find the router's MAC address, and the router forwards the packet."*

**Where students lose points**
- In /23 (or any mask that splits the 3rd byte) the broadcast ends in **.31.255**, not .30.255: the host part spans two values of the 3rd byte.
- Forgetting the − 2 for network and broadcast.
- Using the receiver's mask in c). The sender decides with **its own** mask.

**Read more:** [[CN 05 Network Layer IP#4.6 Subnet calculation method (the exam task)|CN 05 §4.6 — subnet calculation method]] · [[CN 05 Network Layer IP#4.5 Subnets and routing the AND test|CN 05 §4.5]] (the AND test) · drills 18–20 in [[CN Formula Sheet]]

---

## 4 · NAT table 🔒
**What the examiner checks:** that you understand *which* addresses the NAT router rewrites and in which direction. Usually 2 points per message.

**Method**
1. Find the requesting host's row in the NAT table: private IP:port ↔ public IP:port.
2. **Message 1** (host → router, inside the LAN): source = host's private IP:port, destination = server IP:port.
3. **Message 2** (router → server, in the Internet): the router replaces the **source** with its **public IP and the mapped port**. The destination stays the same.
4. **Message 3** (server → router) is message 2 with source and destination swapped.
5. **Message 4** (router → host): the router translates the destination back to the private IP:port. The server's address never changes in any message.

> [!question] Task 4 (~10 P)
> Host Y (192.168.178.115) in a home network requests a web page over HTTPS from server A (65.108.193.50). The home router performs NAT; its public address is 77.182.8.252. Its NAT table contains:
>
> | Private IP:port | Public IP:port |
> |---|---|
> | 192.168.178.20:51000 | 77.182.8.252:60001 |
> | 192.168.178.115:57463 | 77.182.8.252:60789 |
> | 192.168.178.31:40122 | 77.182.8.252:60310 |
>
> a) (8 P) Give source and destination (IP:port) of message 1 (Y → router), 2 (router → A), 3 (A → router) and 4 (router → Y).
> b) (2 P) Why can't a host in the Internet simply open a new connection to Y?

> [!success]- Solution
> **a)** Y's row is 192.168.178.115:57463 ↔ 77.182.8.252:60789. HTTPS uses port 443.
>
> | Msg | Source | Destination |
> |---|---|---|
> | 1 Y → router | **192.168.178.115:57463** | **65.108.193.50:443** |
> | 2 router → A | **77.182.8.252:60789** | **65.108.193.50:443** |
> | 3 A → router | **65.108.193.50:443** | **77.182.8.252:60789** |
> | 4 router → Y | **65.108.193.50:443** | **192.168.178.115:57463** |
>
> **b) Model answer:** *"Y's private address 192.168.178.115 is not routed in the Internet, so nobody outside can address it. Packets can only reach the router's public address, and for a new incoming connection the router has no NAT table entry telling it which internal host to forward to. Entries are only created by outgoing connections (unless port forwarding is configured)."*

**Where students lose points**
- Taking the mapped port from the wrong row (the first row is often a distractor).
- Changing the server's address or port. Only the private side is translated.

**Read more:** [[CN 05 Network Layer IP#4.8 Network Address Translation (NAT)|CN 05 §4.8 — NAT]]

---

## 5 · TCP table: flags, payload, Seq and Ack 🔒 ⏳ after the lecture
**What the examiner checks:** that you know the two Seq/Ack rules and the special cases (SYN and FIN count as one byte; a pure ACK counts as zero). This is the biggest single task on the mock, so it's worth drilling until it's automatic.

**Method — the two rules**
1. **Next Seq of a side** = its previous Seq + the payload it sent. **SYN and FIN count as 1.** A segment without payload (pure ACK) does **not** advance the Seq.
2. **Ack** = the other side's Seq + its payload (+1 for SYN/FIN). In words: *"the next byte I expect from you."*

Fill the table row by row and write the calculation next to it in small print. That earns partial points even if you slip once.

> [!question] Task 5 (~14 P)
> A client opens a TCP connection to a server, exchanges data and closes the connection. Fill in the missing values (? = to fill in).
>
> **a) (4 P) Connection setup.** The server's initial sequence number is 1000.
> 
> | # | Direction | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|---|
> | 1 | C → S | 0 | 1 | 0 | 0 | 500 | 0 |
> | 2 | S → C | ? | ? | 0 | 0 | 1000 | ? |
> | 3 | C → S | ? | 0 | 0 | 0 | ? | ? |
>
> **b) (5 P) Data transfer.**
> 
> | # | Direction | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|---|
> | 4 | C → S | 0 | 0 | 0 | 50 | 501 | 1001 |
> | 5 | S → C | 1 | 0 | 0 | 0 | ? | ? |
> | 6 | C → S | 0 | 0 | 0 | 100 | ? | ? |
> | 7 | S → C | 1 | 0 | 0 | 0 | ? | ? |
>
> **c) (5 P) Termination** (new numbers).
> 
> | # | Direction | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|---|
> | 8 | C → S | 0 | 0 | 1 | 0 | 2000 | 3000 |
> | 9 | S → C | ? | 0 | ? | 0 | ? | ? |
> | 10 | S → C | ? | 0 | ? | 0 | ? | ? |
> | 11 | C → S | ? | 0 | ? | 0 | ? | ? |

> [!success]- Solution
> **a)**
>
> | # | ACK | SYN | FIN | Payload | Seq | Ack | Why |
> |---|---|---|---|---|---|---|---|
> | 1 | 0 | 1 | 0 | 0 | 500 | 0 | given |
> | 2 | **1** | **1** | 0 | 0 | 1000 | **501** | SYN-ACK; the client's SYN counts 1 → 500 + 1 |
> | 3 | **1** | 0 | 0 | 0 | **501** | **1001** | client's Seq moved by its SYN; server's SYN counts 1 |
>
> **b)**
>
> | # | ACK | SYN | FIN | Payload | Seq | Ack | Why |
> |---|---|---|---|---|---|---|---|
> | 4 | 0 | 0 | 0 | 50 | 501 | 1001 | given |
> | 5 | 1 | 0 | 0 | 0 | **1001** | **551** | server hasn't sent payload yet; 501 + 50 |
> | 6 | 0 | 0 | 0 | 100 | **551** | **1001** | client continues after its 50 bytes |
> | 7 | 1 | 0 | 0 | 0 | **1001** | **651** | server Seq still 1001 (pure ACKs); 551 + 100 |
>
> **c)**
>
> | # | ACK | SYN | FIN | Payload | Seq | Ack | Why |
> |---|---|---|---|---|---|---|---|
> | 8 | 0 | 0 | 1 | 0 | 2000 | 3000 | given |
> | 9 | **1** | 0 | 0 | 0 | **3000** | **2001** | server acknowledges the FIN (counts 1) |
> | 10 | 0 | 0 | **1** | 0 | **3000** | **2001** | server closes its own direction; the pure ACK didn't move its Seq |
> | 11 | **1** | 0 | 0 | 0 | **2001** | **3001** | client acknowledges the server's FIN |

**Where students lose points**
- Increasing the Seq after a pure ACK. Only payload, SYN and FIN consume sequence numbers.
- Forgetting the +1 for SYN and FIN.
- Mixing up whose Seq goes into the Ack. The Ack always refers to the *other* side's bytes.

**Read more:** [[CN 07 Transport Layer#4.1 Three-way handshake|CN 07 §4.1 — handshake]] · [[CN 07 Transport Layer#4.2 Data transfer the Seq/ACK rules|CN 07 §4.2]] (the Seq/Ack rules) · [[CN 07 Transport Layer#4.3 Connection termination|CN 07 §4.3 — termination]] · drill 32 in [[CN Formula Sheet]]

---

## 6 · Dijkstra 🔒 ⏳ after the lecture
**What the examiner checks:** that you run the algorithm correctly step by step, not that you spot the shortest paths by eye. Show the step table: it earns points even if one value goes wrong.

**Method**
1. Draw a table: one row per step, one column per node. Every cell holds `distance, predecessor`.
2. Start: the start node has distance 0, all others ∞.
3. In each step, **visit the unvisited node with the smallest distance** and mark it. Its value is now final.
4. For each **unvisited neighbour** of that node: if *distance(current) + edge weight* is smaller than the neighbour's current distance, update the distance and set the current node as predecessor.
5. When all nodes are visited, list the result as **node: cost, predecessor**.

> [!question] Task 6 (~10 P)
> Edges: A–B 3, A–C 5, B–C 1, B–D 8, B–E 4, C–D 8, C–E 4, D–E 2, D–F 1, E–F 4.
> a) (9 P) Use Dijkstra's algorithm to compute the shortest paths from A to all other nodes. Show your steps and give the cost and predecessor of every node.
> b) (1 P) Why is the direct edge A–C not part of the shortest-path tree?

> [!success]- Solution
> **a)**
>
> | Step | Visit | B | C | D | E | F |
> |---|---|---|---|---|---|---|
> | 1 | **A** (0) | 3, A | 5, A | ∞ | ∞ | ∞ |
> | 2 | **B** (3) | ✔ | **4, B** (3+1 < 5) | 11, B | 7, B | ∞ |
> | 3 | **C** (4) | | ✔ | 11, B (4+8 not smaller) | 7, B (4+4 not smaller) | ∞ |
> | 4 | **E** (7) | | | **9, E** (7+2 < 11) | ✔ | 11, E |
> | 5 | **D** (9) | | | ✔ | | **10, D** (9+1 < 11) |
> | 6 | **F** (10) | | | | | ✔ |
>
> **Result:** B: 3, A · C: 4, B · D: 9, E · E: 7, B · F: 10, D.
> Shortest-path tree: A–B, B–C, B–E, E–D, D–F.
>
> **b) Model answer:** *"The path A–B–C costs 3 + 1 = 4, which is cheaper than the direct edge A–C with cost 5. Dijkstra keeps the cheaper path, so C's predecessor is B."*

**Where students lose points**
- Visiting nodes in alphabetical order instead of by smallest distance.
- Updating a node that was already visited. Visited values are final.
- Giving only the costs. The task asks for the **predecessor** too.

**Read more:** [[CN 06 Network Layer Routing#6.2 Dijkstra's algorithm|CN 06 §6.2 — Dijkstra]] · sheet 5 ex. 4.1 in the note's Practice section

---

## 7 · Data rate and latency of a signalling chain (Prussian semaphore)
**What the examiner checks:** that you can get from "number of states" to "bits", and that you see how data rate and latency react differently when a parameter changes. The *explain* parts are where most of the points are.

**Method**
1. States per setting = positions ^ arms. Bits per setting = log₂(states).
2. Data rate = bits per setting ÷ time per setting.
3. Latency = propagation + transmission (message bits ÷ data rate) + waiting (number of forwarding steps × forwarding time).
4. For "what changes if…": decide for each part separately whether it changes.

> [!question] Task 7 (~8 P)
> The Prussian optical telegraph had 62 stations over about 550 km. Each station had 6 arms with 4 positions each. A new setting was shown every 10 seconds, and forwarding a setting to the next station took 1 minute. Assume the signal travels at the speed of light.
> a) (2 P) What data rate does the system achieve?
> b) (3 P) What is the latency for a message of 24 bits?
> c) (2 P) What happens to the data rate and the latency if a new setting is shown every 5 seconds? And if forwarding takes 5 minutes instead?
> d) (1 P) Why did the designers use only 4 positions per arm?

> [!success]- Solution
> **a)** $4^6 = 4096 = 2^{12}$ states → **12 bits per setting**. Data rate $= \frac{12\ \text{bit}}{10\ \text{s}} =$ **1.2 bit/s**.
>
> **b)**
> - Propagation: $\frac{550\,000\ \text{m}}{3 \cdot 10^8\ \text{m/s}} \approx 1.8\ \text{ms}$ (negligible)
> - Transmission: $\frac{24\ \text{bit}}{1.2\ \text{bit/s}} = 20\ \text{s}$
> - Waiting: 62 stations → **61** forwarding steps × 60 s = 3660 s
> - Latency ≈ 0.0018 + 20 + 3660 ≈ **3680 s ≈ 1 h 1 min 20 s**
>
> **c) Model answer:** *"A setting every 5 s doubles the data rate to 2.4 bit/s. The latency only drops by 10 s (transmission 10 s instead of 20 s), because it is dominated by the forwarding time. With 5 minutes of forwarding, the data rate stays at 1.2 bit/s, but the latency increases by 61 × 4 min = 4 h 4 min."*
>
> **d) Model answer:** *"More positions would be harder for the operator to tell apart, especially in rain or fog. That would increase the error probability."*

**Where students lose points**
- 62 forwarding steps instead of 61. The last station doesn't forward.
- Saying that faster settings make the message arrive much sooner. The waiting time dominates.

**Read more:** [[CN 01 Basics#1.9 Bandwidth, throughput, goodput, latency|CN 01 §1.9]] · sheet 1 ex. 1

---

## 8 · Bit rate, Hartley and Shannon (33.6k modem)
**What the examiner checks:** whether you choose the right formula (noiseless → Hartley, noisy → Shannon), convert dB correctly, and can run Shannon *backwards* to get the required SNR. The formulas are printed, so the points are for using them correctly.

**Method**
- Bit rate = symbol rate (baud) × log₂(V), where V = number of distinct symbols.
- **Hartley** (noiseless channel): R = 2 · H · log₂(V)
- **Shannon** (noisy channel): R = H · log₂(1 + S/N), with S/N as a **ratio**, never in dB
- dB → ratio: S/N = 10^(dB/10). Ratio → dB: 10 · log₁₀(S/N)
- Shannon backwards: S/N = 2^(R/H) − 1. Signal power = S/N × noise power.
- No log₂ on your calculator? log₂(x) = ln(x) ÷ ln(2).

> [!question] Task 8 (~8 P)
> A 33.6 kbit/s modem transmits 3429 symbols per second over a telephone line with a usable bandwidth of 3100 Hz.
> a) (2 P) How many bits must each symbol carry?
> b) (1 P) Why does the modem modulate a carrier instead of putting the bits directly on the line?
> c) (3 P) What signal-to-noise ratio does the line need at least? Give it as a ratio and in dB.
> d) (2 P) The noise power is 0.1 kW. What signal power is required?

> [!success]- Solution
> **a)** $\frac{33\,600}{3429} \approx 9.8$ → bits per symbol must be a whole number, so round **up**: **10 bits per symbol** (V = 2¹⁰ = 1024 symbols).
>
> **b) Model answer:** *"The telephone line only passes a limited frequency band, and modulating a carrier (broadband transmission) is more robust against noise than baseband signals."*
>
> **c)** Solve Shannon for S/N:
> $S/N = 2^{R/H} - 1 = 2^{33\,600/3100} - 1 = 2^{10.84} - 1 \approx$ **1830**
> In dB: $10 \cdot \log_{10}(1830) \approx$ **32.6 dB**.
>
> **d)** $P_{signal} = S/N \times P_{noise} = 1830 \times 0.1\ \text{kW} =$ **183 kW**.

> [!question] Task 8b (~3 P)
> A channel has a bandwidth of 3 kHz.
> a) (1 P) What is the maximum data rate if it is noiseless and uses 4 signal levels?
> b) (2 P) What is the maximum data rate if it has a signal-to-noise ratio of 20 dB?

> [!success]- Solution
> **a)** Hartley: $2 \cdot 3000 \cdot \log_2 4 = 2 \cdot 3000 \cdot 2 =$ **12 kbit/s**.
> **b)** First convert: 20 dB → $S/N = 10^{20/10} = 100$. Shannon: $3000 \cdot \log_2(101) \approx 3000 \cdot 6.66 \approx$ **19.97 kbit/s**.

**Where students lose points**
- Putting 20 (dB) into Shannon instead of 100. Always convert first.
- Rounding bits per symbol down. 9 bits per symbol would only give 30.9 kbit/s.

**Read more:** [[CN 02 Physical Layer#1.4 Symbols, bit rate and symbol rate|CN 02 §1.4 — bit rate and symbol rate]] · [[CN 02 Physical Layer#1.5 Data rate on a noiseless channel Hartley's law (1924)|CN 02 §1.5]] (Hartley) and §1.7 (Shannon) · [[CN Formula Sheet]] §4

---

## 9 · Line codes: draw NRZ and Manchester
**What the examiner checks:** a clean drawing that follows the course's convention, and that you can name NRZ's two problems. The line-code definitions are printed on the exam, so read them carefully before drawing.

**Method**
- **NRZ:** 1 = high level, 0 = low level for the whole bit cell.
- **Manchester (course convention):** every cell has a transition in the **middle**. **0 = falling edge (high → low)**, **1 = rising edge (low → high)**.
- Between two **equal** bits, Manchester needs an extra transition at the **cell border** to get back to the starting level. Between different bits there is none.

> [!question] Task 9 (~6 P)
> a) (4 P) Draw the signal for the bit sequence 1100 1010 in NRZ and in Manchester encoding.
> b) (2 P) Which problems does NRZ have with long runs of equal bits, and what does Manchester encoding cost in return for solving them?

> [!success]- Solution
> **a)** Each cell is written as (first half | second half), L = low, H = high:
>
> | Bit | 1 | 1 | 0 | 0 | 1 | 0 | 1 | 0 |
> |---|---|---|---|---|---|---|---|---|
> | NRZ | H | H | L | L | H | L | H | L |
> | Manchester | L\|H | L\|H | H\|L | H\|L | L\|H | H\|L | L\|H | H\|L |
>
> As a sketch (one block = one bit cell; ‾ = high, _ = low):
> ```
> Bit:         1    1    0    0    1    0    1    0
> NRZ:        ‾‾‾‾|‾‾‾‾|____|____|‾‾‾‾|____|‾‾‾‾|____
> Manchester: __‾‾|__‾‾|‾‾__|‾‾__|__‾‾|‾‾__|__‾‾|‾‾__
> ```
> Extra transitions at the cell border appear only between equal bits (1→1, 0→0).
>
> **b) Model answer:** *"A long run of equal bits gives NRZ a constant level. This causes **baseline wander** (the receiver compares against the average level, which drifts) and loss of **clock recovery** (without transitions the receiver's clock drifts away from the sender's). Manchester has a transition in every bit cell, which solves both, but it needs **twice the symbol rate** (baud = 2 × bit rate), so it uses more bandwidth."*

**Where students lose points**
- Using the opposite Manchester convention. Check the printed definition.
- Forgetting the border transition between equal bits, which makes the drawing impossible to follow.

**Read more:** [[CN 02 Physical Layer#2.2 Non-Return-to-Zero (NRZ)|CN 02 §2.2 — NRZ]] · [[CN 02 Physical Layer#2.3 Manchester code|CN 02 §2.3 — Manchester]] · sheet 2 ex. 3

---

## 10 · Framing: byte stuffing and bit stuffing
**What the examiner checks:** careful, mechanical work. The method is easy; the points are lost through miscounting. Work slowly and mark each stuffed bit or escaped byte.

**Method**
- **Byte stuffing (BISYNC):** the payload starts after STX (`02`) and ends at the first **unescaped** ETX (`03`). Inside the payload, ETX is sent as `10 03` and DLE as `10 10`. Read the payload in **pairs** whenever you meet `10`.
- **Bit stuffing (HDLC):** the flag is `01111110`. The sender inserts a **0 after every five 1s** in the data. The counter restarts after the stuffed 0. The receiver removes every 0 that follows five 1s.

> [!question] Task 10 (~6 P)
> a) (2 P) A BISYNC frame arrives as: `16 16 01 99 98 97 96 95 02 10 10 10 10 10 03 01 02 A1 03 99 B2`. The header is `99 98 97 96 95`. Which bytes are the payload after destuffing, and which bytes are the checksum?
> b) (2 P) Apply HDLC bit stuffing to `0111 1111 1111 0110` (spaces are only for readability).
> c) (2 P) An HDLC receiver gets `0111110111110010`. What is the original data?

> [!success]- Solution
> **a)** After `02` (STX), read in pairs: `10 10` → 10, `10 10` → 10, `10 03` → 03 (escaped, so **not** the end), then `01 02 A1`. The next bare `03` ends the payload.
> **Payload: 10 10 03 01 02 A1. Checksum: 99 B2.**
> (`01` and `02` inside the payload need no escaping. Only ETX and DLE are escaped.)
>
> **b)** Count across the spaces: `0 11111` → insert 0 → `11111` → insert 0 → `10110`.
> Result: **011111011111010110** (16 bits → 18 bits).
>
> **c)** Remove each 0 that follows five 1s: `0 11111 [0] 11111 [0] 010` → **01111111111010**.

**Where students lose points**
- Treating the escaped `10 03` as the end of the payload.
- Restarting the 1-count at the spaces. Spaces are only for readability.
- Not stuffing when the next data bit is already 0. The receiver always removes the 0 after five 1s, so the sender must always insert it.

**Read more:** [[CN 03 Data Link Framing and Switching#2.2 Byte / character stuffing (BISYNC)|CN 03 §2.2 — byte stuffing]] · [[CN 03 Data Link Framing and Switching#2.3 Bit stuffing (HDLC / PPP)|CN 03 §2.3 — bit stuffing]] · sheet 3 ex. 1–2

---

## 11 · Loops and the Spanning Tree Protocol
**What the examiner checks:** that you can run STP's election rules in the right order and say which bridges or ports end up blocked. Write down your assumption about ties. That alone can save points.

**Method**
1. **Root bridge** = lowest bridge ID: lowest **priority** first, then lowest **MAC address**.
2. Every other bridge picks one **root port**: its port with the lowest path cost to the root.
3. Every network picks a **designated bridge**: the attached bridge with the lowest path cost to the root (tie → lower bridge ID). The root is designated for all networks attached to it.
4. Ports that are neither root ports nor designated ports are **blocked**. A bridge that is designated for no network carries no traffic.

> [!question] Task 11 (~7 P)
> a) (2 P) Three bridges have these IDs: B1 priority 32 768, MAC …:01 · B2 priority 4096, MAC …:09 · B3 priority 4096, MAC …:02. Which bridge becomes the root bridge? Explain.
> b) (5 P) Six bridges connect nine networks A–I as follows (all priorities equal, so the lower bridge number has the lower ID; every network costs 1):
> B1: A, B, D, G · B2: G, H · B3: B, I, H · B4: B, G, I, H · B5: C, D, E, F · B6: A, B, C, D.
> Determine the root bridge and the designated bridge of each network. Which bridges and ports are not used?

> [!success]- Solution
> **a) Model answer:** *"The bridge ID is compared by priority first. B2 and B3 both have the lowest priority (4096), so the MAC address decides: …:02 < …:09, so **B3** becomes the root bridge."*
>
> **b)**
> 1. **Root: B1** (lowest ID). B1 is designated for **A, B, D and G**.
> 2. Every other bridge touches one of these networks, so every root path costs 1.
> 3. Remaining networks:
>    - **C:** B5 or B6, both cost 1 → tie → lower ID → **B5**
>    - **E, F:** only B5 → **B5**
>    - **H:** B2, B3 or B4, all cost 1 → **B2**
>    - **I:** B3 or B4 → **B3**
> 4. Root ports: B2 → G, B3 → B, B5 → D.
>
> **Not used:** **B4** and **B6** (designated for no network, so all their ports are blocked), and **B3's port to H** (B2 is designated for H).
> Resulting tree: B1 – {A, B, D, G}; B5 via D – {C, E, F}; B2 via G – H; B3 via B – I. All nine networks are reachable and there is no loop.

**Where students lose points**
- Choosing the root by MAC address before comparing priorities.
- Not stating the tie-break, so the examiner can't follow your choices.

**Read more:** [[CN 03 Data Link Framing and Switching#6.4 How STP works|CN 03 §6.4 — how STP works]] · [[CN 03 Data Link Framing and Switching#6.1 Why loops are a problem|CN 03 §6.1 — why loops are a problem]] · sheet 3 ex. 4–5

---

## 12 · CRC: compute and check
**What the examiner checks:** a correct XOR division written out clearly, and that you know what a CRC can and cannot detect.

**Method**
1. Degree r = number of generator bits − 1. Append **r zeros** to the payload.
2. Divide by the generator using **XOR** (no carries, no borrows). Write the generator under every leading 1.
3. The remainder (r bits, pad with leading zeros) replaces the appended zeros. That is the frame you send.
4. The receiver divides the whole frame by the generator. Remainder 0 → no error detected.

> [!question] Task 12 (~7 P)
> a) (4 P) Compute the CRC checksum for the payload 101110 with the generator 1001 (x³ + 1). Which frame is sent?
> b) (1 P) Show that the receiver accepts this frame.
> c) (2 P) Which errors does a CRC with r check bits always detect? Which errors can it miss?

> [!success]- Solution
> **a)** r = 3 → divide `101110000`:
> ```
> 101110000
> 1001
> ----
> 001010000
>   1001
>   ----
> 000011000
>     1001
>     ----
> 000001010
>      1001
>      ----
> 000000011
> ```
> Remainder **011** → sent frame **101110011**.
>
> **b)** $101110011 \div 1001$ leaves remainder **000**, so the receiver accepts the frame.
>
> **c) Model answer:** *"A CRC with r check bits detects all burst errors of length ≤ r. It misses error patterns that are a multiple of the generator polynomial, so it cannot detect every possible error."*

**Where students lose points**
- Appending the wrong number of zeros (it's r, the *degree*, not the generator length).
- Dropping leading zeros of the remainder: with r = 3 the checksum always has 3 bits.

**Read more:** [[CN 04 Data Link MAC and Error Control#4.5 Cyclic Redundancy Check (CRC)|CN 04 §4.5 — CRC]] · drill 16 in [[CN Formula Sheet]] · sheet 4 ex. 2

---

## 13 · Hamming distance and error correction
**What the examiner checks:** the two rules (detect k errors: d = k + 1; correct k errors: d = 2k + 1), and that you can apply them in both directions.

**Method**
- Distance of two words = number of positions where they differ = number of 1s in their XOR.
- Distance of a **code** = the smallest distance between any two of its codewords.
- A code with distance d **detects d − 1** errors and **corrects ⌊(d − 1)/2⌋** errors.

> [!question] Task 13 (~6 P)
> a) (1 P) What is the Hamming distance between 10110110 and 11100011?
> b) (2 P) A code has a Hamming distance of 4. How many bit errors can it detect, and how many can it correct?
> c) (1 P) Which Hamming distance does a code need to correct 3 bit errors?
> d) (2 P) A Hamming(7,4) codeword (parity bits at positions 1, 2, 4, even parity) arrives as 0110111. Find and correct the error.

> [!success]- Solution
> **a)** XOR = `01010101` → four 1s → distance **4**.
> **b)** Detect d − 1 = **3** errors; correct ⌊3/2⌋ = **1** error.
> **c)** d = 2k + 1 = 2 · 3 + 1 = **7**.
> **d)** Recompute each parity check over its positions:
> - Check 1 (positions 1, 3, 5, 7): 0, 1, 1, 1 → odd → **1**
> - Check 2 (positions 2, 3, 6, 7): 1, 1, 1, 1 → even → **0**
> - Check 4 (positions 4, 5, 6, 7): 0, 1, 1, 1 → odd → **1**
>
> Syndrome (read 4-2-1) = **101 = 5** → bit 5 is wrong. Corrected codeword: **0110011** (data bits 1011).

**Where students lose points**
- Mixing up the two rules. Remember: *correcting* needs the extra margin on both sides, hence 2k + 1.
- Reading the syndrome in the wrong order.

**Read more:** [[CN 04 Data Link MAC and Error Control#4.3 Hamming distance|CN 04 §4.3 — Hamming distance]] · [[CN 04 Data Link MAC and Error Control#4.6 Error correction (FEC)|CN 04 §4.6 — error correction]]

---

## 14 · Media access: CSMA/CA, MACA and the hidden terminal
**What the examiner checks:** that you can describe the protocol in the right order with the right terms (DIFS, backoff, SIFS, ACK, RTS, CTS, NAV), and explain **why** wireless needs collision *avoidance*.

**Method:** tell it as a story in time order: who listens, who waits how long, who sends what, who stays quiet, and why.

> [!question] Task 14 (~8 P)
> a) (3 P) Describe how a station sends a frame with CSMA/CA. Use the terms DIFS, backoff, SIFS and ACK.
> b) (2 P) Ethernet originally used CSMA/CD. Why does a WLAN use CSMA/CA instead?
> c) (3 P) Two laptops X and Y are on opposite sides of an access point and cannot hear each other. Explain what goes wrong with plain CSMA/CA, and how MACA (RTS/CTS) solves it. What is the NAV?

> [!success]- Solution
> **a) Model answer:** *"The station senses the medium. If it is idle for a DIFS, the station sends. If it is busy, the station waits until it becomes free, waits a DIFS, and then counts down a random backoff (random number × slot time). The countdown is frozen while the medium is busy. When it reaches zero, the station sends. The receiver checks the CRC, waits a SIFS and sends an ACK. If no ACK arrives, the sender retransmits."*
>
> **b) Model answer:** *"A wireless station cannot listen while it is sending, and because of hidden terminals a collision at the receiver may not even be audible to the sender. So collisions cannot be detected; they must be avoided, and success must be confirmed with ACK frames."*
>
> **c) Model answer:** *"With plain CSMA/CA, X and Y both sense the medium as idle, because they can't hear each other, and both send. Their frames collide at the access point, and they only notice because the ACK is missing. With MACA, X first sends a short RTS. The access point answers with a CTS that contains the reservation time. Y can't hear the RTS, but it hears the CTS. It sets its NAV (network allocation vector: a timer saying how long the medium is reserved) and stays silent, so X's data arrives safely. The cost is the extra RTS/CTS overhead and delay."*

**Where students lose points**
- Saying the *sender's* RTS silences the hidden station. It's the receiver's **CTS** that the hidden station hears.
- Forgetting the ACK, which is the extra frame type CSMA/CA needs.

**Read more:** [[CN 04 Data Link MAC and Error Control#2.3 CSMA/CA (Collision Avoidance), used by WLAN|CN 04 §2.3 — CSMA/CA]] · [[CN 04 Data Link MAC and Error Control#2.4 MACA / MACAW (Multiple Access with Collision Avoidance for Wireless )|CN 04 §2.4]] (MACA) · sheet 3 ex. 6

---

## 15 · IPv6: shorten, expand and classify addresses
**What the examiner checks:** the two shortening rules applied precisely, and that you know what the special prefixes mean. The ranges are printed on the exam.

**Method**
- **Shorten:** drop leading zeros in each block (`0db8` → `db8`), then replace the **longest** run of all-zero blocks with `::`. You may use `::` only **once**.
- **Expand:** `::` stands for 8 − (number of written blocks) zero blocks. Then pad every block to 4 hex digits.
- **Classify by prefix:** ::1 loopback · fe80::/10 link-local · fc00::/7 (fd…) unique local · ff00::/8 multicast · 2000::/3 global unicast.

> [!question] Task 15 (~8 P)
> a) (2 P) Write in the shortest form: 2001:0db8:0000:0000:f065:00ff:0000:03ec and 2111:00ab:0000:0004:0000:0000:0000:1234
> b) (2 P) Write in full: 2001::2:0:0:1 and 2001:db8:0:c::1c
> c) (3 P) What type of address is fd04:2342:0815:1:6770:37ca:7a5c:f408/64, and what is it used for? What type is ff02::1:ff5c:f408, and what is it used for?
> d) (1 P) Which IPv6 address do you ping to reach all stations in the local network?

> [!success]- Solution
> **a)** **2001:db8::f065:ff:0:3ec** — the run of two zero blocks gets `::`, and the single zero stays as 0.
> **2111:ab:0:4::1234** — the run of three zero blocks gets `::`, not the single zero block.
>
> **b)** 2001::2:0:0:1 has 5 written blocks → `::` = 3 zero blocks → **2001:0000:0000:0000:0002:0000:0000:0001**.
> 2001:db8:0:c::1c has 5 written blocks → `::` = 3 zero blocks → **2001:0db8:0000:000c:0000:0000:0000:001c**.
>
> **c) Model answer:** *"fd04:… is a **unique local address** (fc00::/7). It is the IPv6 counterpart of a private IPv4 address: used inside a site or private network and not routed in the Internet. ff02::1:ff5c:f408 is a **solicited-node multicast** address (ff02::1:ff00:0/104 + the last 24 bits of the unicast address, here 5c:f408). NDP uses it for neighbor solicitations (address resolution and duplicate address detection), so only hosts whose address ends in 5c:f408 receive them."*
>
> **d)** The all-nodes link-local multicast address **ff02::1**.

**Where students lose points**
- Using `::` twice, or for a shorter zero run than the longest.
- Dropping *trailing* zeros: `0700` → `700`, never `07`.

**Read more:** [[CN 05 Network Layer IP#5.2 Writing IPv6 addresses (RFC 5952)|CN 05 §5.2 — writing IPv6 addresses]] · [[CN 05 Network Layer IP#5.4 IPv6 address types (RFC 4291)|CN 05 §5.4 — address types]] · sheet 4 ex. 5 and 7

---

## 16 · Distance vector routing (Bellman-Ford, RIP) and count-to-infinity ⏳ after the lecture
**What the examiner checks:** that you understand routers learn **one hop further per exchange**, and that you can explain why bad news spreads slowly (count-to-infinity).

**Method**
1. Round 0: each router knows only itself (cost 0).
2. Round 1: each router knows its direct neighbours (cost = link cost).
3. Each exchange: a router receives its neighbours' tables. If *link cost to neighbour + neighbour's cost to X* is smaller than its own cost to X, it takes that route, with that neighbour as next hop.
4. Stop when no table changes any more (converged).

> [!question] Task 16 (~8 P)
> Six routers are connected by the links A–B, A–C, B–D, C–D, B–E, D–F. Every link has cost 1 (hop count, as in RIP).
> a) (2 P) Give router A's routing table (destination: next hop / cost) after the routers have learned their direct neighbours.
> b) (3 P) Give A's table after it has converged. In which exchange does A learn its route to F?
> c) (3 P) In a chain A – B – C (cost 1 each), the link A–B fails. What does B believe about A after the next exchange with C, if no split horizon is used? What is this problem called, how does split horizon prevent it, and why is RIP's ∞ defined as 16?

> [!success]- Solution
> **a)** B: B / 1 · C: C / 1 · D, E, F: ∞ (unknown).
>
> **b)** B: B / 1 · C: C / 1 · D: B or C / 2 · E: B / 2 · F: B or C / 3.
> D and E (2 hops) appear after the first exchange. F (3 hops) only appears after the **second** exchange, because good news spreads one hop per exchange. Ties (two equally good next hops) may be resolved either way.
>
> **c) Model answer:** *"C still advertises 'A in 2 hops', and B can't see that this route runs through B itself. So B stores **A = 3 via C**. Then C updates to 4 via B, B to 5, and so on: this is the **count-to-infinity** problem. With **split horizon** a router does not advertise a route back to the neighbour it learned it from, so C never tells B about A, and B correctly marks A as unreachable. RIP defines ∞ = 16 so that counting to infinity stops after at most 15 steps. As a consequence, a RIP network can be at most 15 hops across."*

**Where students lose points**
- Filling in 3-hop routes already after the first exchange.
- Describing count-to-infinity without the key idea that the router can't see the route leads back through itself.

**Read more:** [[CN 06 Network Layer Routing#5.1 Bellman-Ford algorithm|CN 06 §5.1 — Bellman-Ford]] · [[CN 06 Network Layer Routing#5.3 The count-to-infinity problem|CN 06 §5.3 — count-to-infinity]] · sheet 5 ex. 3

---

## 17 · TCP windows: slow start, timeout, throughput ⏳ after the lecture
**What the examiner checks:** the slow-start sequence and the timeout reaction, and the formula throughput = window ÷ RTT. There is often a reading ambiguity, so **state your reading**.

**Method**
- The sender may send **min(receive window, congestion window)**.
- **Slow start:** cwnd starts at 1 MSS and doubles every RTT (1, 2, 4, 8 …) until it reaches the threshold or the receive window.
- **Timeout (Tahoe):** threshold := cwnd ÷ 2, cwnd := 1 MSS, then slow start again; above the threshold cwnd grows linearly (+1 MSS per RTT, congestion avoidance).
- **Throughput** with a fixed window = window ÷ RTT, where RTT = 2 × one-way delay. Efficiency = throughput ÷ link rate.

> [!question] Task 17 (~9 P)
> a) (2 P) RTT 10 ms, MSS 2 kB, receive window 24 kB, no congestion. How long does it take until the sender can send a full window for the first time?
> b) (3 P) MSS 1 kB. The congestion window is 18 kB when a timeout occurs. What is the window after four consecutive successful transmissions (no fast recovery)?
> c) (3 P) A sender uses a fixed window of 32,000 bytes, the RTT is 40 ms, the link runs at 100 Mbit/s. What throughput and efficiency are achieved? How large would the window need to be to use the link fully?
> d) (1 P) cwnd = 20 MSS, receive window = 12 MSS. How much may the sender send?

> [!success]- Solution
> **a)** The window doubles per RTT: 2, 4, 8, 16 kB at 0, 10, 20 and 30 ms. The next would be 32 kB, but the receive window limits it to **24 kB, sent at 40 ms**.
>
> **b)** Timeout → threshold = 18 ÷ 2 = 9 kB, cwnd = 1 kB. Slow start: the four transmissions use 1, 2, 4 and 8 kB.
> **Model answer:** *"The window used in the 4th transmission is **8 kB** (official answer). If you count the window after the 4th success: doubling 8 → 16 is capped at the threshold, giving 9 kB."* Always write down which reading you use.
>
> **c)** Throughput $= \frac{32\,000 \cdot 8\ \text{bit}}{0.04\ \text{s}} =$ **6.4 Mbit/s**. Efficiency $= \frac{6.4}{100} =$ **6.4 %**.
> To fill the link, the window must be at least the bandwidth-delay product: $10^8\ \text{bit/s} \cdot 0.04\ \text{s} = 4\ \text{Mbit} =$ **500 kB**.
>
> **d)** min(12, 20) = **12 MSS**. The receiver is the bottleneck.

**Where students lose points**
- Using the one-way delay as RTT.
- Letting slow start jump past the threshold or the receive window.

**Read more:** [[CN 07 Transport Layer#6.1 Two windows|CN 07 §6.1 — two windows]] · [[CN 07 Transport Layer#6.2 Slow start|CN 07 §6.2 — slow start]] · [[CN 07 Transport Layer#6.3 Congestion avoidance and the timeout reaction|CN 07 §6.3 — timeout reaction]] · [[CN Formula Sheet]] §10

---

## 18 · "What happens when you open a web page / send a mail?" ⏳ after the lecture
**What the examiner checks:** whether you can connect the whole course into one story, naming each protocol with its **purpose** and its **layer**.

**Method:** walk through the timeline and ask at each step: *what does the computer need now, and which protocol provides it?*
1. An address → DHCP (IPv4) or SLAAC (IPv6); ARP/NDP to reach the gateway.
2. The server's IP address → DNS (over UDP).
3. A reliable connection → TCP handshake, then TLS for https.
4. The actual request → HTTP. For mail: IMAP to read, SMTP to send.

> [!question] Task 18 (~10 P)
> You switch on your PC, open https://webmail.frankfurt-university.de in the browser, log in and send an e-mail.
> a) (5 P) Which protocols are used along the way, and what is the purpose of each?
> b) (2 P) Which of these protocols belong to the application layer?
> c) (1 P) How does the browser know whether you typed a domain name or an IP address?
> d) (2 P) https://176.9.70.110/index.html returns 404, but https://teaching.dahahm.de/index.html (which resolves to the same IP) returns 200. What do the status codes mean, and why is the result different?

> [!success]- Solution
> **a)**
>
> | Step | Protocols and purpose |
> |---|---|
> | Boot | **DHCP** (over UDP, IPv4, Ethernet/WLAN) or **SLAAC** (IPv6) to get an IP address, gateway and DNS server; **ARP/NDP** to find the gateway's MAC address |
> | Open the page | **DNS** (over UDP) to resolve the server name to an IP address; **TCP** handshake for a reliable connection; **TLS** for encryption; **HTTP GET** to fetch the page |
> | Log in | **HTTP POST** with the login data; the webmail server uses **IMAP** to access the mailbox on the mail server |
> | Send the mail | **HTTP POST** to the webmail; it hands the mail to the mail server with **SMTP**, which delivers it with SMTP (finding the target via a DNS MX lookup) |
>
> Purposes in one line each: DHCP = address configuration · DNS = name → IP · HTTP = talk to the web server · IMAP = read mail · SMTP = send mail · UDP = lightweight transport for DHCP and DNS · TCP = reliable transport for the others · IP = addressing and routing · Ethernet/WLAN = connection to the local gateway.
>
> **b)** **DHCP, DNS, HTTP, IMAP and SMTP.**
>
> **c) Model answer:** *"A DNS label may not be all-numeric. 176.9.70.110 consists only of numeric labels, so it must be an IP address; anything with a non-numeric label is treated as a name and resolved."*
>
> **d) Model answer:** *"200 OK means the request was processed and the result is in the response. 404 Not Found means the server couldn't find the resource. The server hosts several virtual hosts on the same IP and picks the website by the Host header. With the bare IP there is no matching host name, so a default configuration is used that doesn't have this page."*

**Where students lose points**
- Listing protocols without a purpose. The task asks for both.
- Forgetting DNS or DHCP at the start. The story begins before the browser does anything.

**Read more:** [[CN 08 Application Layer#Sheet 6 ex. 7–8 (official answers from WS25 exercise session 11)|CN 08 — sheet 6 ex. 7–8]] · [[CN 08 Application Layer#7. Putting it all together being online|CN 08 §7]] (being online) · [[CN 08 Application Layer#2.3 How a name is resolved|CN 08 §2.3]] (DNS resolution)

---

## ➕ Smaller sub-questions that can appear
These rarely make up a whole task, but they show up as a part (b) or (c).

> [!question] Task E1 (~3 P) — Fragmentation
> An IPv4 packet of 2400 bytes (20-byte header) has to cross a link with an MTU of 1000 bytes. Into which fragments is it split? Give the data length, the offset field and the MF flag of each fragment.

> [!success]- Solution
> Maximum data per fragment: 1000 − 20 = 980 bytes, rounded **down to a multiple of 8** → **976**. The packet carries 2400 − 20 = 2380 bytes of data.
>
> | Fragment | Data | Total length | Offset field (bytes ÷ 8) | MF |
> |---|---|---|---|---|
> | 1 | 976 | 996 | **0** | 1 |
> | 2 | 976 | 996 | **122** | 1 |
> | 3 | 428 | 448 | **244** | 0 |

> [!question] Task E2 (~3 P) — Longest prefix match
> A router's forwarding table: 0.0.0.0/0 → eth0 · 10.0.0.0/8 → eth1 · 10.1.0.0/16 → eth2 · 10.1.2.0/24 → eth3 · 10.1.2.128/25 → wlan0. Which interface does it use for 10.1.2.200, 10.1.2.5, 10.200.0.1 and 11.0.0.1? State the rule you apply.

> [!success]- Solution
> Rule: of all entries that match the destination, the one with the **longest prefix** wins; the default route /0 is used only if nothing else matches.
> 10.1.2.200 → **wlan0** (/25) · 10.1.2.5 → **eth3** (/24; .5 is not in .128–.255) · 10.200.0.1 → **eth1** (/8) · 11.0.0.1 → **eth0** (default).

> [!question] Task E3 (~3 P) — Ethernet numbers
> a) Why does Ethernet define a minimum frame size? b) A frame carries only 20 bytes of payload. How many pad bytes are added? c) How long is the interframe gap at 10 Gbit/s?

> [!success]- Solution
> a) *"So that a sender is still transmitting when a collision from the far end of the segment reaches it. Only then can CSMA/CD detect the collision."*
> b) Minimum payload 46 bytes → **26 pad bytes**.
> c) 96 bit times: $96 / 10^{10}\ \text{s} =$ **9.6 ns**.

> [!question] Task E4 (~2 P) — Header overhead
> A TCP segment over IPv6 carries 1460 bytes of payload. What share of the packet is payload?

> [!success]- Solution
> TCP header 20 B, IPv6 header 40 B: $\frac{1460}{1460 + 20 + 40} \approx$ **96.1 %**.

> [!question] Task E5 (~3 P) — Expected number of transmissions
> A packet is split into 10 frames; each arrives undamaged with probability 0.9. How many frames must be sent on average (a) without any error control, where the whole packet is resent if any frame is damaged, and (b) with error detection, where only damaged frames are resent?

> [!success]- Solution
> a) The whole packet succeeds with probability $0.9^{10}$: $\frac{10}{0.9^{10}} \approx$ **28.7 frames**.
> b) Each frame needs on average $\frac{1}{0.9}$ tries: $\frac{10}{0.9} \approx$ **11.1 frames**.

**Read more:** [[CN 05 Network Layer IP#4.9 Fragmentation|CN 05 §4.9 — fragmentation]] · [[CN 06 Network Layer Routing#3.1 How a forwarding table is used longest prefix match|CN 06 §3.1]] (longest prefix match) · [[CN 03 Data Link Framing and Switching#3.1 Interframe spacing (interframe gap)|CN 03 §3.1 — interframe gap]] · [[CN Formula Sheet]]

---

# Part B — Explain-style questions
These are worth more than you might think (around 38 of 90 points in the mock), and they reward precise wording more than length. One good sentence with the right technical term beats a paragraph without it.

> [!tip] How to write an explanation the examiner can tick off
> 1. **Start with the answer**: *True / Wrong / TCP / B3 / the packet is dropped.*
> 2. **Name the mechanism** with its exact term: *ARP cache lifetime, congestion window, split horizon.* The marking scheme looks for these words.
> 3. **Add one "because"** that links the term to the question.
> Two or three sentences are usually enough. If a question is worth 2 points, the examiner expects two separate facts.

## B1 · True or wrong, with a reason 🔒
**What the examiner checks:** whether you spot the *one* word that makes a statement wrong ("always", "never", "only", "obsolete"). You need a reason for **true** statements as well, or you only get half the points.

> [!question] Task B1 (~8 P, ~2 P each)
> True or wrong? Give a short reason in each case.
> a) A segment that carries only an ACK and no payload increases the sender's sequence number by 1.
> b) A link-state router only knows the distance tables of its neighbours.
> c) A CRC detects every possible transmission error.
> d) Doubling the data rate of a link halves the latency of a message.

> [!success]- Solution
> a) **Wrong.** Only payload bytes, SYN and FIN consume sequence numbers; a pure ACK does not.
> b) **Wrong.** That describes **distance vector** routing. A link-state router knows the **complete topology** (all routers flood their link states) and computes routes with Dijkstra.
> c) **Wrong.** A CRC with r check bits detects all bursts up to length r, but it misses error patterns that are **multiples of the generator polynomial**.
> d) **Wrong.** Only the **transmission delay** halves. Propagation delay and waiting time stay the same.

## B2 · OSI layers: technology, PDU, function 🔒
**What the examiner checks:** that you know the layer model well enough to give one concrete example per column. One point per column.

> [!question] Task B2 (6 P)
> For each layer, name one technology or protocol, the name of its data unit (PDU), and one function: a) network layer, b) physical layer.

> [!success]- Solution
> | Layer | Technology / protocol | PDU | Function |
> |---|---|---|---|
> | Network | IP (IPv4 / IPv6) | **packet** | routing and forwarding between networks using logical addresses |
> | Physical | twisted pair, fibre, the 802.11 radio | **bits (signals)** | turning bits into signals on the medium (line coding, modulation) |
>
> For practice, also learn the other two: **data link** — Ethernet · frame · framing / MAC addressing / error control; **transport** — TCP · segment · reliable delivery / flow and congestion control.

**Read more:** [[CN 01 Basics#3.2 ISO/OSI model|CN 01 §3.2 — ISO/OSI model]]

## B3 · Compare two things 🔒
**What the examiner checks:** that you compare using the **same criteria** on both sides. A list of facts about A and an unrelated list about B scores poorly.

> [!question] Task B3 (~8 P)
> a) (4 P) Explain the differences between TCP and UDP.
> b) (4 P) Compare distance vector routing and link state routing.

> [!success]- Solution
> **a)**
>
> | Criterion | TCP | UDP |
> |---|---|---|
> | Connection | connection-oriented (handshake) | connectionless |
> | Reliability | reliable: lost segments are retransmitted | best effort, no guarantees |
> | Order and duplicates | keeps order, removes duplicates | neither |
> | Control | flow and congestion control | none |
> | Cost | more overhead and latency | lightweight, low complexity |
>
> **b)**
>
> | Criterion | Distance vector (e.g. RIP) | Link state (e.g. OSPF) |
> |---|---|---|
> | Who talks to whom | only with direct neighbours | all routers (flooding) |
> | What is exchanged | the router's distance table | its link states |
> | Knowledge | no router knows the whole topology | every router has the complete topology |
> | Algorithm | Bellman-Ford | Dijkstra |
> | Convergence | slow, count-to-infinity possible | fast |
> | Overhead | little traffic, little memory | flooding traffic, more memory and CPU |

**Read more:** [[CN 07 Transport Layer#9.1 TCP vs. UDP|CN 07 §9.1 — TCP vs. UDP]] · [[CN 06 Network Layer Routing#6.3 Distance vector vs. link state|CN 06 §6.3 — distance vector vs. link state]]

## B4 · Choose a suitable solution
**What the examiner checks:** that you justify your choice with the **requirement** that decides it, such as latency, reliability, order, complexity or collisions. The choice without a reason gets little.

> [!question] Task B4 (~7 P)
> a) (5 P) Which transport protocol would you choose for each application? Give a reason. File transfer · video conferencing · instant messaging · sensor readings in a sensor network · loading a web page.
> b) (2 P) Which media access method is suitable for a busy WLAN? Why can't it simply work like classic Ethernet?

> [!success]- Solution
> **a)**
>
> | Application | Protocol | Deciding requirement |
> |---|---|---|
> | File transfer | **TCP** | every byte must arrive; throughput |
> | Video conferencing | **UDP** | low latency matters more than lost frames |
> | Instant messaging | **TCP** | reliability |
> | Sensor readings | **UDP** | low complexity, small messages |
> | Web page | **TCP** | order and completeness |
>
> **b) Model answer:** *"**CSMA/CA**, with RTS/CTS against hidden terminals. A wireless station can't listen while sending and may not hear a collision at the receiver, so collisions can't be detected as in CSMA/CD; they must be avoided (backoff), and every frame is confirmed with an ACK."*

**Read more:** [[CN 07 Transport Layer#9.1 TCP vs. UDP|CN 07 §9.1]] · [[CN 04 Data Link MAC and Error Control#2.3 CSMA/CA (Collision Avoidance), used by WLAN|CN 04 §2.3]]

## B5 · Analyse a situation: "What happens if …?" 🔒
**What the examiner checks:** whether you can follow a frame or packet through the network and spot where it goes wrong. Structure: **what happens → which mechanism causes it → consequence (→ fix).**

> [!question] Task B5 (~6 P)
> a) (3 P) A colleague connects several switches with redundant links "for safety" and switches off the Spanning Tree Protocol. What happens as soon as a host sends a broadcast?
> b) (3 P) A PC has a working Internet connection, but its configured DNS server is unreachable. What still works, and what doesn't?

> [!success]- Solution
> **a) Model answer:** *"The broadcast is flooded on every port and keeps circulating around the loop, because Ethernet frames have no TTL or hop limit. Broadcasts are never learned, so they never stop: a **broadcast storm**. Frames are duplicated, and the switches' forwarding tables keep changing because they see the same source address on different ports. The network becomes unusable. STP would prevent this by blocking ports until only a loop-free tree remains."*
>
> **b) Model answer:** *"Everything that uses IP addresses directly still works, e.g. pinging 8.8.8.8, because routing doesn't depend on DNS. Names can't be resolved any more, so opening www.example.com fails, except for names that are still in a cache and whose TTL hasn't expired."*

**Read more:** [[CN 03 Data Link Framing and Switching#6.1 Why loops are a problem|CN 03 §6.1 — loops]] · [[CN 08 Application Layer#2.3 How a name is resolved|CN 08 §2.3 — name resolution]]

## B6 · Classify examples
**What the examiner checks:** that you can apply a definition to everyday situations. One word per example is usually enough, unless the task asks for a reason.

> [!question] Task B6 (~6 P)
> Is each of the following unicast, broadcast, multicast or anycast? A WhatsApp message to a classmate · shouting to a friend in the schoolyard · taking a ticket at the IT service desk (any free employee will help you) · a fire alarm siren · a message in a Telegram group · a radio programme.

> [!success]- Solution
> **Unicast** (one specific receiver) · **unicast** (aimed at one friend, even if others hear it) · **anycast** (any one of a group serves you) · **broadcast** (everyone in range) · **multicast** (the group members) · **multicast** (only those tuned in).

**Read more:** [[CN 01 Basics#1.6 Cast schemes|CN 01 §1.6 — cast schemes]]

---
🔗 [[00 CompNet Plan]] · [[CN Formula Sheet]] · [[CN Mock Exam]] · [[Error Log]]
