---
title: Transport Layer (tasks, ports and port ranges, sockets, TCP segment structure, sequence and ACK numbers, MSS, three-way handshake, data transfer, termination, TCP state machine, flow control, stop-and-wait, sliding window, silly window syndrome, congestion control, slow start, congestion avoidance, AIMD, fast retransmit, fast recovery, SACK, SYN flood, UDP, socket API, SCTP, DCCP, QUIC)
aliases:
  - CN 07
course: Computer Networks
code: CN 07
type: note
lecture: 8
source: WS2627/CompNet/WS25 reference/Lect/compnet-ws25-08.pdf (WS25 edition; WS26 script 08 not out yet)
sheet: WS25 sheet 6, exercises 1–6 (ex. 7–8 → CN 08; official answers in WS25 exercise session 11)
status:
up: "[[00 CompNet Plan]]"
prev: "[[CN 06 Network Layer Routing]]"
next: "[[CN 08 Application Layer]]"
clueless: "[[CN 07 Transport Layer - Clueless]]"
cards:
  - "[[CN-07 Transport Layer]]"
tags:
  - cn
  - note
---

# CN 07 — Transport Layer: TCP and UDP

> [!nav] ↑ [[00 CompNet Plan|Plan]] · ← [[CN 06 Network Layer Routing|CN 06]] · → [[CN 08 Application Layer|CN 08]] · 🐣 [[CN 07 Transport Layer - Clueless|Clueless version]] · 🃏 [[CN-07 Transport Layer|Cards CN-07]]

> [!warning] Source: WS25 edition
> Built from the **WS25 script 08** and **WS25 sheet 6** with the **official answers from WS25 exercise session 11**, because WS26 hasn't reached this chapter yet. Check against the WS26 script when it appears.

> [!abstract] The big picture
> IP (CN 05/06) delivers packets **host to host**, **connectionless** and **best effort**: packets can be **lost**, **reordered** or **duplicated**. Applications want more: talk to **one process** on the host, get **all** data, **in order**, without overloading the receiver or the network. That's the **transport layer**, the first **end-to-end** layer.
> - **Ports** address processes; a **socket** (IP address + port) is the programming interface.
> - **TCP**: **connection-oriented**, **reliable**, **ordered** byte stream. Tools: **sequence/ACK numbers**, **three-way handshake**, **flow control** (sliding window, receive window) and **congestion control** (congestion window, **slow start**, **congestion avoidance**, **AIMD**, fast retransmit/recovery).
> - **UDP**: **connectionless**, **best effort**, tiny header, **low delay**, multicast/broadcast.
> - Newer protocols fix TCP's limits: **SCTP**, **DCCP**, **QUIC** (the base of HTTP/3).

> [!info] Exam focus
> - ==TCP table fill-in==: ACK/SYN/FIN flags, payload length, ==Seq== and ==ACK numbers== for handshake, data transfer and termination (mock exam Q6, ==14 of 90 points==; sheet 6 ex. 3). The most likely task from this chapter.
> - ==TCP vs. UDP==: differences, and ==which protocol for which application== with a reason (mock Q8a, sheet 6 ex. 1–2).
> - Definitions in exam wording: ==Seq number==, ==ACK number==, ==socket==, ==silly window syndrome== and its ==avoidance== (25 % / MSS), ==why two windows== (mock Q8, sheet 6 ex. 2).
> - ==Congestion control==: slow start, congestion avoidance, threshold, timeout reaction, ==fast retransmit==, ==fast recovery==, ==AIMD== reasoning; mark phases in a cwnd plot (sheet 6 ex. 6).
> - ==Calculations==: slow-start ramp-up time, window after timeout, ==throughput = window / RTT== and channel efficiency, ==header overhead== (sheet 6 ex. 4–5).
> - Port ranges and well-known ports, ==MSS = MTU − 40==, header sizes (TCP 20, IPv4 20, IPv6 40, UDP 8), protocol IDs ==6== and ==17==.
> - ==SYN flood== attack. ==Skip:== the Python socket code line by line (know the call sequence), URG/PSH/RST, urgent pointer, options.

---

## 1. Tasks of the transport layer

> [!definition] Transport layer (layer 4)
> - Contains **end-to-end protocols for inter-process communication**.
> - Processes are addressed by **port numbers**.
> - Application data is split into smaller parts: **segments** (TCP) / **datagrams** (UDP).
> - **Devices:** gateway. **Protocols:** **TCP, UDP, QUIC** (and SCTP, DCCP).

^def-transport-layer-layer-4

### 1.1 Why we need it: IP's weaknesses

IP works **connectionless** and **best effort**: every packet is routed **independently**. Simple and low overhead, but from the application's point of view:
- packets get **lost** (discarded, **TTL expired**),
- packets arrive in the **wrong order**,
- packets arrive **several times** (duplicates).

Reasons: large networks are **not static** (infrastructure changes, routes change), transmission media **fail**, and the **load varies**, so the delay varies. Depending on the application, a transport protocol has to **compensate** for these problems.

> [!definition] Desired properties of a transport protocol
> - **Multiplexing/demultiplexing** of several services (processes) on one host
> - **Guaranteed delivery** → end-to-end **reliability** control
> - **Correct order** of delivery
> - Support for data of **any size**
> - The sender must not overload the **receiver** → end-to-end **flow control**
> - The sender must not overload the **network** → **congestion control**
>
> TCP provides **all** of them. UDP provides only **multiplexing** (ports) and a checksum.

^def-desired-properties-of-a-transport-protoc

---

## 2. Addressing: ports and sockets

> [!definition] Port number
> Every application that uses a transport service gets a **port number**; the port says **which service/process** is meant. TCP and UDP ports are **16 bit** → **0 to 65,535**.

^def-port-number

| Range | Name | Meaning |
|---|---|---|
| **0 – 1023** | **well-known** / system ports | permanently assigned to common services |
| **1024 – 49151** | **registered** / user ports | developers can **register** a port for their application |
| **49152 – 65535** | **ephemeral** / private / dynamic ports | not registered, **free to use**; clients take their source port from here |

Well-known and registered ports are assigned by **IANA**. Local list: `/etc/services` (Linux/UNIX), `%WINDIR%\system32\drivers\etc\services` (Windows).

| Port | Service | Port | Service |
|---|---|---|---|
| 21 | FTP | 80 | **HTTP** |
| 22 | **SSH** | 110 | POP3 |
| 23 | Telnet | 143 | IMAP |
| 25 | **SMTP** | 443 | **HTTPS** |
| 53 | **DNS** | 993 | IMAPS |
| 67 | **DHCP** (server; client 68) | 995 | POP3S |

> [!definition] Socket
> The **platform-independent, standardised interface** between the implementation of the network (transport) protocols in the **operating system** and the **applications**. A socket consists of an **IP address and a port number**.
> - **Stream sockets** use **TCP** (connection-oriented).
> - **Datagram sockets** use **UDP** (connectionless).
>
> Tools to see open ports/sockets: `ss`, `netstat`, `lsof`, `nmap` (Linux), `netstat` (Windows).

^def-socket

> [!tip] One connection = 4 numbers
> A TCP connection is identified by **(source IP, source port, destination IP, destination port)** (+ protocol). That's why a web server can serve thousands of clients on the **same** port 443: each client has a different IP/port pair.

---

## 3. TCP: basics and segment structure

> [!definition] TCP (Transmission Control Protocol, RFC 793, 1981)
> - **Connection-oriented** transport protocol that makes connections over IP **reliable**.
> - Guarantees that segments reach the destination **completely** and **in the correct order**. Lost or unacknowledged segments are **requested again** / **retransmitted**.
> - Connections are **opened and closed like files**, and like in a file, the **position** in the data stream is exactly known.

^def-tcp-transmission-control-protocol-rfc-79

### 3.1 Sequence numbers

> [!definition] Sequence number (Seq)
> TCP treats the payload as an **unstructured but ordered byte stream** and numbers the **bytes**. The **sequence number of a segment** is the **position of its first byte** in the data stream.

^def-sequence-number-seq

> [!definition] ACK number
> The **sequence number of the next expected byte/segment**, i.e. "I have received everything **before** this number." (Cumulative acknowledgement.)

^def-ack-number

> [!definition] MTU vs. MSS
> - **MTU** (Maximum Transmission Unit): maximum size of an **IP packet** on a link. Ethernet **1,500 bytes**, PPPoE (DSL) **1,492 bytes**.
> - **MSS** (Maximum Segment Size): maximum **payload** of a TCP segment.
> $$\text{MSS} = \text{MTU} - 40\ \text{bytes} \quad (20\ \text{IPv4 header} + 20\ \text{TCP header})$$
> Ethernet: $1500 - 40 = 1460$ bytes.

^def-mtu-vs-mss

> [!example]- Script example: 5,000 bytes with MSS 1,460
> | Segment | Bytes | Seq number |
> |---|---|---|
> | 1 | 0 … 1,459 | **0** |
> | 2 | 1,460 … 2,919 | **1,460** |
> | 3 | 2,920 … 4,379 | **2,920** |
> | 4 | 4,380 … 4,999 (620 bytes) | **4,380** |
>
> (Relative numbering. In reality everything is shifted by the random initial sequence number.)

### 3.2 The TCP header

```
 0               8               16              24             31
+---------------+---------------+---------------+---------------+
|      Source port (16)         |    Destination port (16)      |
+---------------------------------------------------------------+
|                    Sequence number (32)                       |
+---------------------------------------------------------------+
|                 Acknowledgement number (32)                   |
+-------+------+-+-+-+-+-+-+----+-------------------------------+
|Length | Res. |U|A|P|R|S|F|    |     Receive window (16)       |
|  (4)  | (6)  |R|C|S|S|Y|I|    |                               |
|       |      |G|K|H|T|N|N|    |                               |
+-------+------+-+-+-+-+-+-+----+-------------------------------+
|        Checksum (16)          |     Urgent pointer (16)       |
+-------------------------------+-------------------------------+
|              Options and padding (multiple of 32 bit)         |
+---------------------------------------------------------------+
|                    Payload (application data)                 |
+---------------------------------------------------------------+
```

| Field | Size | Meaning |
|---|---|---|
| **Source / destination port** | 16 bit each | sending / receiving **process** |
| **Seq number** | 32 bit | position of the segment's **first byte** |
| **ACK number** | 32 bit | **next expected** sequence number (valid if ACK flag set) |
| **Length** (data offset) | 4 bit | **header length in 32-bit words**, so the receiver knows where the payload starts (needed because options vary) |
| Reserved | 6 bit | must be `000000` |
| **Control bits** | 6 × 1 bit | URG, **ACK**, PSH, RST, **SYN**, **FIN** |
| **Receive window** | 16 bit | number of **free bytes in the sender's receive buffer** → **flow control** |
| **Checksum** | 16 bit | over header, payload **and a pseudo-header** |
| Urgent pointer, options, padding | | not covered |

> [!definition] Control bits used in this course
> - **ACK**: the ACK number is **valid**; acknowledges received data. Should always be set after the SYN.
> - **SYN**: request to **synchronise sequence numbers** → connection **establishment**.
> - **FIN**: request to **terminate**; "I will send **no more payload**".
> - URG, PSH, RST: not discussed.

^def-control-bits-used-in-this-course

> [!definition] Pseudo-header
> A header that is **built but not transmitted**: **source and destination IP address**, a zero byte, the **protocol ID** (TCP = **6**) and the segment length. It's included in the **checksum** calculation, so a segment delivered to the **wrong IP address** is detected.
> Consequence: a **NAT** router that changes IP addresses must **recalculate the TCP (and UDP) checksum** too.

^def-pseudo-header

> [!info] Overhead
> TCP header **20 bytes**, IPv4 header **20 bytes**, IPv6 header **40 bytes** (without options/extensions). A TCP segment can carry up to **64 kB** payload, but is usually ≤ 1,500 bytes on Ethernet. For packets of several kB the overhead is small; for tiny payloads it's huge ([[#6.2 Slow start|§6.2]], sheet 6 ex. 5).

---

## 4. How TCP works: connection setup, data, teardown

What sequence numbers give the receiver:
- **correct the order** of segments,
- **sort out duplicates** (duplicate detection),
- detect **missing bytes** (the segment length is known from the IP header) and request them again.

### 4.1 Three-way handshake

```mermaid
sequenceDiagram
  participant C as Client
  participant S as Server
  C->>S: SYN=1, Seq=x
  S->>C: SYN=1, ACK=1, Seq=y, Ack=x+1
  C->>S: ACK=1, Seq=x+1, Ack=y+1
  Note over C,S: ESTABLISHED, payload can flow
```

1. **SYN**: client sends SYN=1 with its initial sequence number $x$ → "let's synchronise".
2. **SYN-ACK**: server confirms with ACK=1, Ack $= x + 1$, and sends its own SYN=1 with initial sequence number $y$.
3. **ACK**: client confirms with ACK=1, Ack $= y + 1$. Connection established.

> [!definition] Rules for the handshake
> - The initial sequence numbers $x$ and $y$ are chosen **randomly** (security: hard to guess, and old segments from a previous connection don't fit).
> - **No payload** is exchanged during the handshake.
> - A **SYN counts as one byte**: the answer acknowledges $x + 1$, and the first data byte has sequence number $x + 1$.
> - Purpose: make sure the partner **exists** and **accepts** the connection, and agree on both starting sequence numbers.

^def-rules-for-the-handshake

### 4.2 Data transfer: the Seq/ACK rules

> [!tip] The two rules you need for every table
> 1. **Next Seq** of a side = its **last Seq + payload length** of what it sent (SYN and FIN count as **1**).
> 2. **ACK number** = the **other side's Seq + its payload length** (+1 for SYN/FIN) of the last segment received = "next byte I expect from you".
> A segment **without payload** (pure ACK) does **not** advance the sender's Seq.

> [!example]- Script example: x = 100, y = 500
> After the handshake: client Seq = 101, server Seq = 501.
>
> | # | From | Flags | Payload | Seq | Ack | Why |
> |---|---|---|---|---|---|---|
> | 1 | client | ACK | 1,000 | **101** | 501 | first data byte of the client |
> | 2 | server | ACK | 400 | **501** | **1,101** | $101 + 1000$ = next byte expected from client |
> | 3 | client | ACK | 1,000 | **1,101** | **901** | $501 + 400$ |
> | 4 | server | ACK | 0 | **901** | **2,101** | $1101 + 1000$; server sent no payload, so its Seq stays 901 afterwards |

### 4.3 Connection termination

Like the setup, but with **FIN** instead of SYN, and each direction is closed **separately** (4 messages):
1. Client: **FIN=1** ("I won't send more payload").
2. Server: **ACK=1** (Ack = client's Seq + 1).
3. Server: **FIN=1** (when it's done too).
4. Client: **ACK=1** (Ack = server's Seq + 1).

**No payload** during termination. Between steps 2 and 3 the server may still send data (**half-closed** connection).

> [!example]- Mock exam Q6c (official solution)
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 8 | 0 | 0 | 1 | 0 | 1 | 2342 |
> | 9 | 1 | 0 | 0 | 0 | **2342** | **2** |
> | 10 | 0 | 0 | 1 | 0 | **2342** | **2** |
> | 11 | 1 | 0 | 0 | 0 | **2** | **2343** |
>
> Message 9 acknowledges the FIN: $1 + 1 = 2$. Message 10 doesn't advance Seq (message 9 had no payload). Message 11 acknowledges FIN 2342 → $2343$.

> [!warning] The ACK flag in the course's tables
> Real TCP sets ACK=1 on **every** segment after the first SYN. The course's diagrams and official solutions sometimes show **pure data segments with ACK=0** and FIN segments with ACK=0 (sheet 6 ex. 3, mock Q6). In the exam, **copy the convention of the given diagram**: if the diagram doesn't mark ACK on a data segment, write 0. The **numbers** follow the rules above either way.

### 4.4 Simplified TCP state machine

| State | Meaning |
|---|---|
| **CLOSED** | default, no connection |
| **LISTEN** | (server) waiting for a SYN |
| **SYN-SENT** | (client) SYN sent, waiting for SYN + ACK |
| **SYN-RECEIVED** | replied SYN + ACK to a SYN, waiting for ACK |
| **ESTABLISHED** | connection up, payload can be exchanged |
| **FIN-WAIT-1** | (active closer) FIN sent, waiting for ACK |
| **FIN-WAIT-2** | ACK for own FIN received, waiting for the partner's FIN |
| **CLOSE-WAIT** | (passive closer) FIN received; local application must close |
| **LAST-ACK** | own FIN sent after CLOSE-WAIT, waiting for the last ACK |
| **CLOSING** | both sent FIN at the same time: FIN received and ACK sent |
| **TIME-WAIT** | connection terminated; wait $2 \cdot$ MSL so late segments die out, then CLOSED |

Client path: CLOSED → SYN-SENT → ESTABLISHED → FIN-WAIT-1 → FIN-WAIT-2 → TIME-WAIT → CLOSED.
Server path: CLOSED → LISTEN → SYN-RECEIVED → ESTABLISHED → CLOSE-WAIT → LAST-ACK → CLOSED.

---

## 5. Flow control: don't overload the receiver

> [!definition] Flow control
> Problem: a receiver must not be flooded with data **faster than it can process** it. Solution: the **receiver controls the sending rate** of the sender **dynamically**. This also helps to make the transfer **complete** (no data lost to buffer overflow).
> Basic tools: **acknowledgements** (feedback) and **timeouts**. Concepts: **stop-and-wait** and **sliding window**.

^def-flow-control

### 5.1 Stop-and-wait

After every segment the sender **waits for the ACK**. No ACK within the timeout → **send again**.
**Drawback:** throughput far **below the line capacity** (the line is idle while waiting a full RTT). Example: **TFTP** (Trivial File Transfer Protocol, RFC 783).

### 5.2 Sliding window

> [!definition] Sliding window
> - Goal: **good utilisation** of the receiver and the line.
> - The sender gets a **transmit window**: a number of segments/bytes it may send **before** an acknowledgement is expected.
> - When an ACK arrives, the window **slides** forward and further segments can be sent.
> - The receiver can acknowledge several segments at once → **cumulative acknowledgements**.
> - On a **timeout** the sender retransmits **all segments from the last unacknowledged sequence number** on (go-back-N behaviour).

^def-sliding-window

| Buffer | Contains |
|---|---|
| **Transmit buffer** (sender) | data **sent but not yet acknowledged** + data **ready to send but not sent yet** |
| **Receive buffer** (receiver) | data **in order but not yet read** by the application + data received **out of order** |

The receiver tells the sender the size of its **receive window** (free buffer space) in **every segment** (16-bit field, max $2^{16} - 1 = 65{,}535$ bytes). If it's **0**, the sender is **blocked**; once the application has read data, the receiver sends a segment with the new free space.

### 5.3 Silly window syndrome

> [!definition] Silly window syndrome
> A receiver's buffer is **full**. The application reads only a **few bytes** (e.g. 1 byte); the receiver immediately announces "1 byte free"; the sender sends a segment with **1 byte payload**. Result: **many tiny segments**, each with **≥ 40 bytes** TCP/IP headers (plus the ACK, plus another window update) → huge **protocol overhead**, wasted capacity.

^def-silly-window-syndrome

> [!definition] Silly window syndrome avoidance
> The receiver announces free space in the receive window **only when at least 25 % of the receive buffer is free, or a full segment of size MSS can be received**.

^def-silly-window-syndrome-avoidance

---

## 6. Congestion control: don't overload the network

Two possible reasons for congestion:
1. **Receiver capacity**: the receiver can't process data fast enough, its buffer fills up → already solved by **flow control**.
2. **Network capacity**: the load on the network exceeds its capacity → **congestion control**. The only useful reaction: **reduce the data rate**. TCP does this by changing its window size **dynamically** (dynamic sliding window).

> [!warning] Signs of network congestion
> **Packet loss** due to buffer overflows in routers · **long delays** due to full router queues · **frequent retransmissions** (timeouts, lost segments).

### 6.1 Two windows

> [!definition] Why the sender keeps two windows
> 1. **(Advertised) receive window**: offered by the **receiver** → avoids overloading the **receiver**.
> 2. **Congestion window (cwnd)**: determined by the **sender** → avoids overloading the **network**.
>
> The sender may send at most
> $$\text{window} = \min(\text{receive window},\ \text{congestion window})$$
> Example: receiver has 20 kB free, but congestion starts above 12 kB → send only **12 kB**.

^def-why-the-sender-keeps-two-windows

The sender **never knows** the network capacity for sure, and it **changes** (load, failures). So it must **probe** for it step by step.

### 6.2 Slow start

- At connection setup: **cwnd = 1 MSS**.
- Send 1 segment. Acknowledged before timeout → **double** cwnd. Send 2 segments, both acknowledged → double again (4, 8, …).
- cwnd grows **exponentially** (doubles every RTT) until
  - it reaches the **receive window** (then it stops growing), or
  - it reaches the **threshold**, or
  - a **timeout** expires.
- Called **slow start** because the sender **starts** with a **low** rate (the growth itself is fast).
- Initial threshold: $2^{16}$ bytes = **64 kB**, so it plays no role at the start (the receive window can be at most $2^{16} - 1$ bytes).

### 6.3 Congestion avoidance and the timeout reaction

> [!definition] Reaction to a timeout (TCP Tahoe, 1988)
> - **threshold := cwnd / 2**
> - **cwnd := 1 MSS**
> - then **slow start** again; when cwnd reaches the threshold, it grows **linearly** (+1 MSS per RTT) until the receive window is reached or a timeout expires.
>
> The **linear** phase is called **congestion avoidance**.

^def-reaction-to-a-timeout-tcp-tahoe-1988

> [!example]- Script figure: cwnd over time (MSS = 1 kB)
> - Slow start: 1, 2, 4, 8, 16, 32, **64 kB**. There it stays flat for a few rounds (the 64 kB receive window/threshold is reached) → **timeout**.
> - threshold := 32 kB, cwnd := 1 → slow start 1, 2, 4, 8, 16, **32** (threshold reached) → **congestion avoidance**: 33, 34, … up to **48** → **timeout**.
> - threshold := 24 kB, cwnd := 1 → slow start 1, 2, 4, 8, 16, then **24** (capped at the threshold) → linear up to about **40** → timeout → threshold := 20 kB, and so on.
>
> Each timeout: a sharp drop to 1 MSS (**multiplicative decrease**), then a fast exponential climb back to half the previous peak, then a slow linear climb (**additive increase**). The plot looks like a **saw-tooth**.

A timeout can mean **congestion** (delay), **loss of a segment**, or **loss of an ACK**. Tahoe treats **every** loss as congestion and drops to 1 MSS. Modern variants distinguish between a **timeout** (likely congestion) and **duplicate ACKs** (a single loss, the network still delivers).

### 6.4 AIMD

> [!definition] AIMD (Additive Increase / Multiplicative Decrease)
> TCP's congestion control concept: **reduce the window quickly** (halve threshold, drop cwnd) after a timeout/loss, and **increase it slowly** (linearly) otherwise.
>
> **Why aggressive reduction and conservative increase?** The consequences of a window that is **too large** are **worse** than of one that is too small:
> - window too **small** → some bandwidth stays **unused** (harmless);
> - window too **large** → segments get **lost** and must be **retransmitted**, which **increases the congestion even more**.
> So the congestion state must be left **as quickly as possible** → cut the window significantly.

^def-aimd-additive-increase-multiplicative-de

### 6.5 TCP enhancements

> [!info] Robustness principle (Jon Postel, RFC 793)
> "Be conservative in what you do, be liberal in what you accept from others." TCP has **no version number**; it was extended continuously (efficiency, wireless media, faster devices), and the main challenge is to stay **compatible**.

> [!definition] Fast retransmit (TCP Reno, 1990)
> A lost segment leaves a **gap**. For every further segment that arrives, the receiver sends an ACK for the segment **before the gap** again → **duplicate ACKs**. Loss is not always caused by congestion, so a drop to 1 MSS isn't necessary. After **3 duplicate ACKs** the sender **retransmits the lost segment immediately**, without waiting for the timeout.

^def-fast-retransmit-tcp-reno-1990

> [!definition] Fast recovery (TCP Reno)
> After **3 duplicate ACKs**, **skip slow start**: set cwnd **directly to the threshold** (half the old window) and continue with **linear** growth (until the receive window is reached or a timeout occurs).

^def-fast-recovery-tcp-reno

> [!definition] Selective acknowledgement (SACK, RFC 2018)
> Plain TCP only acknowledges **continuous** data, so one lost segment inside the window can cause retransmission of the **whole window**. SACK lets the receiver acknowledge **non-continuous ranges** inside the window, so the sender retransmits **only the missing** segments.
> - On a timeout the sender falls back to resending everything since the last cumulative ACK; when a cumulative ACK arrives, it stops retransmitting.
> - **Backward compatible**: negotiated during **connection setup**, carried in the **TCP options**; the sender keeps a separate **SACK table**.

^def-selective-acknowledgement-sack-rfc-2018

### 6.6 Summary: flow control vs. congestion control

| | **Flow control** | **Congestion control** |
|---|---|---|
| Protects | the **receiver** | the **network** |
| Window | **receive window** (advertised by the receiver) | **congestion window** (computed by the sender) |
| Mechanism | sliding window, receive window in each segment, silly window avoidance | slow start, threshold, congestion avoidance, AIMD, fast retransmit/recovery |
| Effective window | $\min(\text{rwnd}, \text{cwnd})$ | |

---

## 7. Sockets with TCP

| Client | Server |
|---|---|
| `socket()` create | `socket()` create |
| | `bind()` to a port |
| | `listen()` wait for connection requests (queue) |
| `connect()` to the server socket (→ three-way handshake) | `accept()` a connection (returns a **new** socket for this client) |
| `send()` / `recv()` | `send()` / `recv()` |
| `close()` | `close()` |

> [!example]- Python echo server/client (script, short version)
> ```python
> # server
> sd = socket.socket(socket.AF_INET, socket.SOCK_STREAM)   # TCP
> sd.bind(('', 50007)); sd.listen(1)
> conn, addr = sd.accept()
> while True:
>     data = conn.recv(1024)
>     if not data: break
>     conn.send(data)          # echo back
> sd.close()
> # client
> sd = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
> sd.connect(('localhost', 50007))
> sd.send(b'Hello, world'); print(sd.recv(1024)); sd.close()
> ```
> The server prints the client's address, e.g. `('127.0.0.1', 49898)`: the client got an **ephemeral** port.

## 8. Denial of service via SYN flood

> [!definition] SYN flood
> - Goal: make a server/service **unreachable**.
> - The attacker sends **many SYNs** but **never answers** the server's SYN-ACK with the final ACK.
> - The server **waits** for each ACK (the delay could be a network problem) and keeps the client's address and the **half-open connection** in the memory of its network stack.
> - The table of connections fills up → the server **can't accept new connections**. Memory use can grow until the server becomes **unresponsive** (crashes).
> - Countermeasure (script): **real-time analysis** of traffic by **intelligent firewalls**. (Also: SYN cookies, shorter timeouts.)

^def-syn-flood

---

## 9. UDP

> [!definition] UDP (User Datagram Protocol, RFC 768, 1980)
> - **Connectionless**: no connection setup before sending.
> - **Simpler** and **more lightweight** than TCP: only **addressing** (ports) of datagrams, **no guarantees** → **best effort**. Datagrams can be **lost, duplicated, reordered**. Accepted by some applications (e.g. video streaming).
> - **Less delay** than TCP (no handshake, no retransmission waits).
> - Supports **multicast and broadcast** (TCP can't: it's one-to-one).
> - Max datagram size **65,535 bytes** (16-bit length field); large datagrams are **fragmented by IP**.

^def-udp-user-datagram-protocol-rfc-768-1980

| Header field (4 × 16 bit = **8 bytes**) | Meaning |
|---|---|
| **Source port** | may be **0** if no answer is needed |
| **Destination port** | |
| **Length** | of the whole datagram (header + data, without pseudo-header) |
| **Checksum** | over the whole datagram **including the pseudo-header** (protocol ID **17**) |

Like TCP: NAT routers must recalculate the UDP checksum.

**Sockets with UDP:** client `socket()` → `sendto()` / `recvfrom()` → `close()`; server `socket()` → `bind()` → `sendto()` / `recvfrom()` → `close()`. No `listen`, `accept` or `connect`.

### 9.1 TCP vs. UDP

| | **TCP** | **UDP** |
|---|---|---|
| Connection | **connection-oriented** (handshake, teardown) | **connectionless** |
| Reliability | **reliable**: ACKs, retransmissions | **best effort**, no ACKs, losses possible |
| Order | **guaranteed**, duplicates removed | not guaranteed |
| Flow/congestion control | **yes** | **no** |
| Data unit | byte stream → **segments** | messages → **datagrams** |
| Header | **20 bytes** (+ options) | **8 bytes** |
| Delay | higher (handshake, waiting for retransmissions, head-of-line blocking) | **low** |
| Multicast/broadcast | no | **yes** |
| Protocol ID | **6** | **17** |
| Typical use | web (HTTP/1.1, 2), e-mail (SMTP, IMAP), file transfer, SSH | DNS, DHCP, NTP, VoIP, video conferencing, live streaming, gaming, IoT (CoAP), QUIC |

> [!warning] Mock exam Q1(b)
> "Using UDP typically achieves a **higher data rate**" → **wrong**. Without congestion control, a UDP sender overloads the network, which usually results in **packet loss**; the useful data rate doesn't go up.

---

## 10. Other transport protocols

| Protocol | Type | Key points |
|---|---|---|
| **SCTP** (Stream Control Transmission Protocol, RFC 4960, 6096, 6335, 8260) | connection-oriented, **message-oriented** | messages of any size (fragmentation), small messages bundled; **multiple streams per connection**, each with its own reliability/order/flow and congestion control/priority; **SACK**; **mobility** (multi-homing); used in **WebRTC** (browser-to-browser real time) |
| **DCCP** (Datagram Congestion Control Protocol, RFC 4340) | connection-oriented | **unreliable** unicast **with congestion control**; reliable connection setup; for **real-time** applications; detects loss but **doesn't retransmit** |
| **QUIC** (Quick UDP Internet Connections, RFC 8999, 9000) | runs **on top of UDP** | goal **low latency**: fast connection setup, **full multiplexing of streams** (no head-of-line blocking), better loss and congestion handling, **integrated TLS** (security), **multipath**; base of **HTTP/3** |

> [!definition] Head-of-line blocking (why QUIC exists)
> Modern web pages consist of **many individual downloads**. Over one TCP connection, a single lost segment **stops the whole stream** until it's retransmitted, so every object behind it waits. QUIC: **UDP + its own connection management**, with independent streams, so a loss only delays **its own** stream.

^def-head-of-line-blocking-why-quic-exists

---

## ✍️ Practice (WS25 sheet 6 ex. 1–6 + script summary, answers hidden)

### Script summary questions

> [!question]- 1. What are characteristics of a transport layer protocol?
> End-to-end communication between **processes**, addressed by **ports**; multiplexing/demultiplexing; optionally: reliable delivery, correct order, any data size, flow control, congestion control.

> [!question]- 2. What is a socket?
> The platform-independent, standardised **interface** between the transport protocol implementation in the OS and the application; consists of **IP address + port**. Stream sockets (TCP) and datagram sockets (UDP).

> [!question]- 3. Why do we need multiple transport layer protocols on top of IP?
> Applications have **different needs**: file transfer, web, e-mail need **reliability and order** (TCP); real-time audio/video, DNS, IoT need **low delay and low overhead** and can live with losses (UDP); special needs (multiple streams, no head-of-line blocking, congestion control without reliability) → SCTP, QUIC, DCCP.

> [!question]- 4. What is the difference between TCP and UDP?
> TCP: connection-oriented, reliable, ordered, duplicates removed, flow and congestion control, 20-byte header. UDP: connectionless, best effort, no guarantees, lightweight (8-byte header), lower delay, multicast/broadcast.

> [!question]- 5. How do flow control and congestion control work in TCP?
> **Flow control:** sliding window; the receiver announces its free buffer (**receive window**) in every segment; 0 blocks the sender; silly window avoidance. **Congestion control:** the sender keeps a **congestion window**: slow start (from 1 MSS, doubling per RTT) up to the threshold, then congestion avoidance (linear); on timeout threshold = cwnd/2, cwnd = 1 MSS; fast retransmit/recovery on 3 duplicate ACKs; AIMD. Sender uses min(rwnd, cwnd).

### Sheet 6 (official answers from WS25 exercise session 11)

> [!question]- Ex. 1.1: Best transport protocol for: file transfer, video conferencing, instant messaging, sensor readings, web page, clock synchronisation, video streaming?
> | Application | Protocol | Reason (official keyword) |
> |---|---|---|
> | File transfer | **TCP** | throughput (and every byte must arrive) |
> | Video conferencing | **UDP** | latency |
> | Instant messaging | **TCP** | reliability |
> | Sensor information from a sensor network | **UDP** | low complexity |
> | Accessing a web page | **TCP** | order |
> | Clock synchronisation | **UDP** (NTP) | low, predictable delay; a retransmitted time stamp is useless (my answer, not on the slide) |
> | Video streaming | **UDP** for live streaming; on-demand streaming over HTTP uses **TCP** (buffering hides delays) (my answer, not on the slide) |

> [!question]- Ex. 1.2: Why do many IoT applications use UDP?
> UDP needs **fewer resources**, both for the **implementation** (memory, code size on tiny devices) and from the **network** (no handshake, small header, no ACK traffic). Both are often **constrained** in IoT.

> [!question]- Ex. 2.1: Explain the differences between TCP and UDP.
> **UDP:** connectionless, no connection setup; simple, only **addressing**, doesn't secure the transmission; the receiver doesn't acknowledge; segments can get lost. **TCP:** connection-oriented; makes IP connections reliable; guarantees **complete** delivery in the **correct order**; lost or unacknowledged segments are requested again.

> [!question]- Ex. 2.2–2.3: Two examples where TCP makes sense, two where UDP makes sense.
> **TCP:** **SMTP** (reliable transport needed, protocol is a state machine); **file transfer** (order, reliability, throughput). **UDP:** **video conferencing** and **live streaming**: losing a segment only loses an image (frame), waiting for a retransmission would be worse.

> [!question]- Ex. 2.4–2.6: What is a socket? What does the Seq number specify? The ACK number?
> **Socket:** platform-independent, standardised interface between the transport protocol implementation in the OS and the applications. **Seq number:** the **position of the segment's first byte** in the data stream. **ACK number:** the **sequence number of the next expected segment** (byte).

> [!question]- Ex. 2.7–2.8: Silly window syndrome, its effect, and how avoidance works.
> The receiver frequently announces a **very small** free window (e.g. 1 byte) → the sender sends tiny segments → **lots of overhead** (≥ 40 header bytes per few payload bytes). **Avoidance:** announce free space only when **25 % of the receive buffer** is free **or a full MSS** fits.

> [!question]- Ex. 2.9–2.10: Two reasons for congestion? Why does the sender keep two windows?
> Reasons: (1) the **receiver** can't process data fast enough and its buffer fills; (2) the **network** is congested. Two windows: the **receive window** (from the receiver) avoids overloading the **receiver**, the **congestion window** (kept by the sender) avoids overloading the **network**.

> [!question]- Ex. 2.11 / 6.1–6.2: What are slow start and congestion avoidance?
> **Slow start:** the (initial) **exponential growth** phase: cwnd starts at 1 MSS and doubles with every successful round until the threshold, the receive window, or a timeout. **Congestion avoidance:** the **linear growth** phase after the threshold has been reached.

> [!question]- Ex. 3.1: Handshake. Message 1: ACK 0, SYN 1, FIN 0, payload 0, Seq 500. Message 2 has Seq 1000. Fill in messages 1–3.
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 1 | 0 | 1 | 0 | 0 | 500 | 0 |
> | 2 | **1** | **1** | 0 | 0 | 1000 | **501** |
> | 3 | **1** | 0 | 0 | 0 | **501** | **1001** |

> [!question]- Ex. 3.2: Data transfer. Message 4: payload 50, Seq 501, Ack 1001. Message 5 ACK, message 6 payload 100, message 7 ACK. Fill in.
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 4 | 0 | 0 | 0 | 50 | 501 | 1001 |
> | 5 | 1 | 0 | 0 | 0 | **1001** | **551** |
> | 6 | 0 | 0 | 0 | 100 | **551** | **1001** |
> | 7 | 1 | 0 | 0 | 0 | **1001** | **651** |
>
> $501 + 50 = 551$; $551 + 100 = 651$. The server sends no payload, so its Seq stays **1001**.

> [!question]- Ex. 3.3: Termination. Message 8: FIN, Seq 2000, Ack 3000. Fill in 9–11.
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 8 | 0 | 0 | 1 | 0 | 2000 | 3000 |
> | 9 | **1** | 0 | 0 | 0 | **3000** | **2001** |
> | 10 | 0 | 0 | **1** | 0 | **3000** | **2001** |
> | 11 | **1** | 0 | 0 | 0 | **2001** | **3001** |
>
> The FIN counts as one byte: $2000 + 1 = 2001$, $3000 + 1 = 3001$.

> [!question]- Ex. 4.1: Slow start, RTT 10 ms, MSS 2 kB, receive window 24 kB. How long until the first full window can be sent (no congestion)?
> Bursts per RTT: **2, 4, 8, 16 kB** (at 0, 10, 20, 30 ms). The next would be 32 kB, capped by the receive window → **24 kB** at **40 ms**.

> [!question]- Ex. 4.2: MSS 1 kB, cwnd = 18 kB just before a timeout. Window after four consecutive successful transmissions, without fast recovery?
> Timeout → threshold = 9 kB, cwnd = 1 MSS. Transmissions use **1, 2, 4, 8** kB. Official answer: after four successes the window is **8 kB** (they count the window of the 4th transmission). If you count the window *after* the 4th success: doubling 8 → 16 is capped at the threshold → **9 kB**. Write down which reading you use.

> [!question]- Ex. 4.3: Full windows of 65,535 bytes over 1 Gb/s, one-way delay 10 ms. Max throughput and efficiency?
> The sender must wait one **RTT = 20 ms** for the ACK before the next window → $\frac{1}{0.02\ \text{s}} = 50$ windows/s.
> $$\text{throughput} = \frac{65{,}535 \cdot 8\ \text{bit}}{0.02\ \text{s}} \approx 26.2\ \text{Mbit/s} \;(\approx 3.3\ \text{MB/s})$$
> $$\text{efficiency} = \frac{26.2\ \text{Mbit/s}}{1000\ \text{Mbit/s}} \approx 2.6\,\%$$
> The 16-bit window is far too small for this **bandwidth-delay product** ($10^9 \cdot 0.02 = 20$ Mbit = 2.5 MB would be needed). (The official slide's text is garbled here; these numbers are recomputed.)

> [!question]- Ex. 4.4 (session only): What is the impact of the bandwidth-delay product on flow control?
> The higher the bandwidth-delay product, the **more data is "stored" on the line**. The more data on the line, the **longer the sender waits for an ACK** (with a fixed window). The longer it waits, the **lower the efficiency**. The window must be at least the bandwidth-delay product to use the line fully.

> [!question]- Ex. 5: 40 bytes payload, one TCP segment, one IPv4 packet. Percentage of header and payload?
> TCP header 20 B + IPv4 header 20 B = 40 B header; packet = 80 B → **50 % header, 50 % payload**. (With IPv6: 60 B header of 100 B → 60 % / 40 %.)

> [!question]- Ex. 6.3: Mark slow start and congestion avoidance in the cwnd figure.
> **Slow start** = the **steep, curved (doubling)** parts right after each drop to 1 MSS. **Congestion avoidance** = the **straight, linear** rising parts after the threshold (dashed line) is reached. The **vertical drops** are the timeouts.

> [!question]- Ex. 6.4–6.5: Fast retransmit and fast recovery?
> **Fast retransmit:** after **three duplicate ACKs** the lost segment is **sent again** immediately (no waiting for the timeout). **Fast recovery:** after three duplicate ACKs the **slow-start phase is skipped**; the congestion window is set **directly to the threshold** and grows linearly.

> [!question]- Ex. 6.6: Why does AIMD reduce aggressively and increase conservatively?
> A window that is **too large** is worse than one that is too small: too small only leaves bandwidth **unused**; too large makes segments **get lost** and be **retransmitted**, which **increases congestion further**. The congestion state must be left as fast as possible → reduce the window significantly.

> [!question]- Ex. 6.7: How does a SYN flood DoS attack work?
> The client sends many **SYNs** but never answers the **SYN-ACKs** with ACK. The server waits for each ACK (could be a network delay) and stores the client address and the **half-open connection** in its network stack. Flooding fills the connection table → **no new connections** possible; memory may fill completely and the server crashes.

### Extra drills (exam style, incl. mock exam)

> [!question]- Drill A: Mock exam Q6a. Message 1: SYN, Seq 3247. Server's initial sequence number is 7. Messages 1–3?
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 1 | 0 | 1 | 0 | 0 | 3247 | 0 |
> | 2 | 1 | 1 | 0 | 0 | 7 | **3248** |
> | 3 | 1 | 0 | 0 | 0 | **3248** | **8** |

> [!question]- Drill B: Mock exam Q6b. Message 4: payload 130, Seq 50, Ack 500. Message 5: ACK, payload 200, Seq 500, Ack 180. Messages 6 (payload 130) and 7 (payload 20)?
> | # | ACK | SYN | FIN | Payload | Seq | Ack |
> |---|---|---|---|---|---|---|
> | 4 | 0 | 0 | 0 | 130 | 50 | 500 |
> | 5 | 1 | 0 | 0 | 200 | 500 | 180 |
> | 6 | **1** | 0 | 0 | 130 | **180** | **700** |
> | 7 | **1** | 0 | 0 | 20 | **700** | **310** |
>
> $50 + 130 = 180$; $500 + 200 = 700$; $180 + 130 = 310$.

> [!question]- Drill C: Ethernet MTU 1,500, IPv6 instead of IPv4. MSS?
> $1500 - 40\ (\text{IPv6}) - 20\ (\text{TCP}) = $ **1,440 bytes**. (The script's MSS = MTU − 40 is for **IPv4**.)

> [!question]- Drill D: cwnd = 20 MSS, threshold 64 kB, receive window 12 MSS. How much may the sender send?
> $\min(12, 20) =$ **12 MSS**: the receiver is the bottleneck.

> [!question]- Drill E: True or wrong? "A segment with only an ACK and no payload increases the sender's sequence number by 1."
> **Wrong.** Only **payload bytes**, **SYN** and **FIN** consume sequence numbers. A pure ACK doesn't.

## ✅ Can I…?
- [ ] list the tasks of the transport layer and IP's three weaknesses it compensates
- [ ] name the **port ranges** and 10 well-known ports
- [ ] define **socket** (stream vs. datagram) and say what identifies a TCP connection
- [ ] define **Seq number**, **ACK number**, **MSS** (MSS = MTU − 40)
- [ ] draw the **TCP header** with field sizes; explain the pseudo-header and why NAT must recompute checksums
- [ ] draw the **three-way handshake** and the **4-way termination** with all numbers
- [ ] fill in a **TCP table** (flags, payload, Seq, Ack) for setup, transfer and teardown
- [ ] name the states of the TCP state machine and the client/server paths
- [ ] explain **stop-and-wait**, **sliding window**, cumulative ACKs, receive window = 0
- [ ] explain **silly window syndrome** and its **avoidance** (25 % / MSS)
- [ ] explain **two windows**, slow start, threshold, congestion avoidance, timeout reaction; sketch the saw-tooth
- [ ] explain **AIMD** and why; **fast retransmit**, **fast recovery**, **SACK**
- [ ] compute slow-start ramp-up time, window after a timeout, **throughput = window / RTT**, efficiency, header overhead
- [ ] explain a **SYN flood**
- [ ] describe **UDP** (header, 8 bytes, max size) and compare **TCP vs. UDP**; choose a protocol for an application with a reason
- [ ] list the socket calls for TCP and UDP
- [ ] say what **SCTP**, **DCCP**, **QUIC** add, and what head-of-line blocking is

## 🔗 Sources
Script: [compnet-ws25-08.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Lect/compnet-ws25-08.pdf) (Transport Layer, WS25, 6 Jan 2026) · Sheet: [compnet-ws25-exercise-sheet-06.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Ex/compnet-ws25-exercise-sheet-06.pdf) ex. 1–6 · Official answers: [compnet-ws25-exercise-11.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-11.pdf) · Mock exam Q1b, Q6, Q8: [[CN Mock Exam]] · Ex. 7–8 → [[CN 08 Application Layer]] · Previous: [[CN 06 Network Layer Routing]] · [[CN Formula Sheet]] · Cards: [[CN-07 Transport Layer]] · Plan: [[00 CompNet Plan]]
