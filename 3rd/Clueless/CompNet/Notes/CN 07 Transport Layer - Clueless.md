---
title: Transport Layer (explained from zero)
aliases:
  - CN 07 Clueless
course: Computer Networks
code: CN 07
type: clueless
companion-to: "[[CN 07 Transport Layer]]"
assumes: CN 01–06, original and Clueless versions
up: "[[00 CompNet Plan]]"
prev: "[[CN 06 Network Layer Routing - Clueless]]"
next: "[[CN 08 Application Layer - Clueless]]"
tags:
  - cn
  - clueless
---

# CN 07 — Transport Layer: TCP and UDP, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[CN 07 Transport Layer]]
> **Assumes you know:** CN 01–06, especially CN 05 (IP addresses, the IPv4/IPv6 headers, MTU, NAT) and CN 04 (checksums, acknowledgements).
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first: processes, buffers, timers and round trips, what "flags" are, and how to read the header picture and the code.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[CN 06 Network Layer Routing - Clueless]] · Next: [[CN 08 Application Layer - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Processes and end-to-end
- A **process** is a **running program**: your browser, your mail program, a web server. One computer runs many processes at once.
- IP (CN 05) delivers data to a **computer**. But which **program** on it should get the data? That's the transport layer's job.
- **End-to-end:** only the two end computers run the transport layer. Routers in between only look at the IP header (CN 06) and pass everything inside it on untouched.

### 0.2 Buffers, timers and round trips
- A **buffer** is a waiting area in memory: data that has arrived but hasn't been read yet, or data waiting to be sent.
- A **timeout** is a timer running out: "if no answer arrives within this time, assume something was lost".
- **RTT** (*round-trip time*) = the time from sending something until the answer comes back: there and back again.
- An **acknowledgement (ACK)** is a "got it" message (CN 04).
- Sizes: here **kB** means 1024 bytes, so $2^{16}$ bytes = 64 kB (CN 01 [[#0. New tools for this lecture|§0]] explained kB vs. KiB).

### 0.3 Flags
- A **flag** is a single bit used as a yes/no switch: **1 = set** ("yes, this applies"), **0 = not set**.
- TCP's header has six of them ([[#3.2 The TCP header, decoded|§3.2]]). "SYN=1" means "the SYN flag is set in this message".

### 0.4 Reading the header picture
- The original draws the TCP header as a box diagram. Each row is **32 bits** (4 bytes) wide; the numbers along the top (0, 8, 16, 24, 31) are **bit positions**.
- A field's width shows its size: the source port takes half a row = 16 bits.

### 0.5 Words from other topics
- **State machine:** a list of the **situations (states)** something can be in, plus the **events** that move it from one to the next. A traffic light is one: red → red-amber → green → amber → red.
- **API** (*application programming interface*): the set of commands a program can call to use a service, here the operating system's networking.
- **Firewall:** a filter that inspects traffic and blocks what looks suspicious.
- **DoS** (*denial of service*): an attack that makes a service unusable for everyone (CN 05).
- **TLS** (*Transport Layer Security*): the encryption behind HTTPS (CN 08).
- **Tools for looking at ports:** `ss`, `netstat`, `lsof` (list open files and sockets) and `nmap` (scan another computer for open ports) on Linux; `netstat` on Windows.

---

## The opening boxes, decoded
- **The source warning:** like CN 06, this is built from **last year's** script 08 and sheet 6, with last year's **official answers** (exercise session 11), because this year's course hasn't reached the chapter yet. Check it against this year's script when it appears.
- **Big picture:**
  - IP delivers packets from **computer to computer**, **connectionless** and **best effort** (CN 05): packets can be **lost**, arrive in the **wrong order**, or arrive **twice**.
  - Applications want more: reach **one program** on that computer; get **all** the data, **in order**; without flooding the receiver or the network. That's the **transport layer**, the first **end-to-end** layer ([[#0.1 Processes and end-to-end|§0.1]]).
  - **Ports** address the programs; a **socket** (IP address + port) is how a program uses the network ([[#2. Addressing ports and sockets|§2]]).
  - **TCP**: **connection-oriented**, **reliable**, delivers an **ordered** stream of bytes. Its tools: sequence and ACK numbers, the **three-way handshake**, **flow control** ([[#5. Flow control don't overload the receiver|§5]]) and **congestion control** ([[#6. Congestion control don't overload the network|§6]]).
  - **UDP**: **connectionless**, best effort, a tiny header, **low delay**, can send to groups (multicast/broadcast) ([[#9. UDP, decoded|§9]]).
  - Newer protocols fix TCP's limits: **SCTP**, **DCCP** and **QUIC**, which is the base of HTTP/3 ([[#10. Other transport protocols, decoded|§10]]).
- **Exam focus:**
  - the **TCP table fill-in**: flags, payload length, Seq and ACK numbers for setup, data and teardown. Mock exam question 6 is worth **14 of 90 points**; sheet 6 ex. 3 practises it ([[#4. How TCP works connection setup, data, teardown|§4]]). The most likely task from this chapter;
  - **TCP vs. UDP**, and which protocol suits which application, with a reason ([[#9.1 TCP vs. UDP, decoded|§9.1]]);
  - the definitions in exam wording: Seq number, ACK number, socket, silly window syndrome and its avoidance, why two windows ([[#3. TCP basics and segment structure|§3]], [[#5. Flow control don't overload the receiver|§5]], [[#6. Congestion control don't overload the network|§6]]);
  - **congestion control**: slow start, congestion avoidance, threshold, timeout reaction, fast retransmit, fast recovery, AIMD; marking the phases in a plot ([[#6. Congestion control don't overload the network|§6]]);
  - **calculations**: slow-start ramp-up time, window after a timeout, throughput = window / RTT, efficiency, header overhead (practice ex. 4–5);
  - port ranges and well-known ports; MSS = MTU − 40; header sizes (TCP 20, IPv4 20, IPv6 40, UDP 8 bytes); protocol numbers 6 (TCP) and 17 (UDP);
  - the **SYN flood** attack.
  - **Skip:** the Python code line by line (but know the order of the calls), the URG/PSH/RST flags, the urgent pointer and the options.

---

## 1. Tasks of the transport layer
- **Layer 4** holds the **end-to-end** protocols that let **processes** on different computers talk ("inter-process communication").
- Processes are addressed by **port numbers** ([[#2. Addressing ports and sockets|§2]]).
- Application data is cut into smaller pieces: **segments** (in TCP) or **datagrams** (in UDP).
- Its device is the **gateway** (a box that connects networks up to this layer). Its protocols: **TCP**, **UDP**, **QUIC** (plus SCTP and DCCP).

### 1.1 Why it's needed: IP's weaknesses, decoded
- IP works **connectionless** and **best effort**: every packet is routed **on its own** (CN 06). That's simple and cheap, but from an application's point of view:
  - packets get **lost**: thrown away by an overloaded router, or because their **TTL ran out** ([[CN 05 Network Layer IP#6.1 IPv4 header|CN 05 §6.1]]);
  - packets arrive in the **wrong order** (different packets may take different routes);
  - packets arrive **several times** (duplicates).
- **Why:** large networks keep changing (equipment and routes change), cables and radio links fail, and the load varies, so the delays vary. Depending on the application, a transport protocol has to **make up for** these problems.

**What a transport protocol should offer, decoded:**
- **multiplexing / demultiplexing**: many programs share one network connection, and incoming data is sorted to the right program (like one post box for a whole family, with the letters sorted by name);
- **guaranteed delivery**: end-to-end **reliability**;
- delivery in the **correct order**;
- support for data of **any size**;
- not flooding the **receiver**: **flow control** ([[#5. Flow control don't overload the receiver|§5]]);
- not flooding the **network**: **congestion control** ([[#6. Congestion control don't overload the network|§6]]).

TCP offers **all** of them. UDP offers only multiplexing (ports) and a checksum.

---

## 2. Addressing: ports and sockets
- A **port number** says **which program** on a computer is meant. Every program that uses the transport layer gets one. TCP and UDP ports are **16 bits** long, so they run from **0 to 65 535**.
- If the IP address is a block of flats, the port is the flat number.

**The three port ranges, decoded:**

| Range | Name | Meaning |
|---|---|---|
| 0–1023 | **well-known** (system) ports | permanently assigned to common services |
| 1024–49151 | **registered** (user) ports | developers can **register** a port for their own program |
| 49152–65535 | **ephemeral** (private, dynamic) ports | free for anyone, unregistered. A client takes its own (temporary) port from here |

- **IANA** (CN 06 [[#0.4 Reading the header picture|§0.4]]) assigns the well-known and registered ports. Every computer keeps a local copy of the list: the file `/etc/services` on Linux, and a file called `services` in a Windows system folder.
- **The well-known ports to know:** 21 FTP (file transfer), 22 **SSH** (secure remote login), 23 Telnet (the old, unencrypted remote login), 25 **SMTP** (sending e-mail), 53 **DNS**, 67/68 **DHCP** (server/client, [[CN 05 Network Layer IP#8.2 DHCP|CN 05 §8.2]]), 80 **HTTP** (the web), 110 POP3 and 143 IMAP (fetching e-mail), 443 **HTTPS** (the encrypted web), 993 IMAPS and 995 POP3S (the encrypted versions). CN 08 explains these services.

**A socket, decoded:**
- A **socket** is the **standard interface** ([[#0.5 Words from other topics|§0.5]]: an API) between the operating system's implementation of TCP/UDP and the programs that want to use them. It's the same on every platform.
- A socket is identified by an **IP address and a port number**.
- **Stream sockets** use **TCP** (connection-oriented); **datagram sockets** use **UDP** (connectionless).
- The tools `ss`, `netstat`, `lsof` and `nmap` ([[#0.5 Words from other topics|§0.5]]) show the open ports and sockets.

**The tip, decoded:** one TCP connection is identified by **four numbers**: source IP, source port, destination IP, destination port (plus the protocol). That's why one web server can serve thousands of clients on the **same** port 443: each client brings a different IP/port pair, so each connection's four numbers are different.

---

## 3. TCP: basics and segment structure
**TCP** (*Transmission Control Protocol*, RFC 793, 1981):
- a **connection-oriented** protocol that makes communication over IP **reliable**;
- it guarantees that the data arrives **completely** and **in the correct order**; lost or unacknowledged segments are **sent again**;
- connections are **opened and closed like files**, and, like in a file, the exact **position** in the data stream is always known.

### 3.1 Sequence numbers, decoded
- TCP sees the data as one long, ordered **stream of bytes**, and **numbers every byte**.
- The **sequence number (Seq)** of a segment = the number of its **first byte** in the stream.
- The **ACK number** = the sequence number of the **next byte expected**. It means "I've received everything **before** this number" (a **cumulative** acknowledgement: one number acknowledges everything up to it).

**MTU vs. MSS, decoded:**
- **MTU** (*Maximum Transmission Unit*, [[CN 05 Network Layer IP#4.9 Fragmentation|CN 05 §4.9]]): the biggest **IP packet** a link carries. Ethernet 1500 bytes; PPPoE (DSL) 1492 bytes.
- **MSS** (*Maximum Segment Size*): the biggest **payload** one TCP segment may carry. The IPv4 header (20 bytes) and the TCP header (20 bytes) must also fit inside the MTU, so
$$\text{MSS} = \text{MTU} - 40\ \text{bytes}$$
  For Ethernet: 1500 − 40 = **1460 bytes**.

**The script's example (5000 bytes, MSS 1460), decoded:** the bytes are numbered 0 to 4999 and cut into 1460-byte pieces:
- segment 1: bytes 0–1459 → Seq **0**;
- segment 2: bytes 1460–2919 → Seq **1460**;
- segment 3: bytes 2920–4379 → Seq **2920**;
- segment 4: the remaining 620 bytes, 4380–4999 → Seq **4380**.
- In reality, every number is shifted by a random starting value ([[#4.1 The three-way handshake, decoded|§4.1]]); counting from 0 is "relative numbering".

### 3.2 The TCP header, decoded
Field by field (using [[#0.4 Reading the header picture|§0.4]]):
- **Source / destination port** (16 bits each): the sending and the receiving **program**.
- **Sequence number** (32 bits): the number of the segment's first byte ([[#3.1 Sequence numbers, decoded|§3.1]]).
- **Acknowledgement number** (32 bits): the next byte expected. Only valid if the ACK flag is set.
- **Length**, also called the "data offset" (4 bits): the **header's length in 32-bit words**, so the receiver knows where the payload starts. It's needed because the options make the header's length vary.
- **Reserved** (6 bits): unused, always `000000`.
- **Control bits** (6 flags, [[#0.3 Flags|§0.3]]): URG, **ACK**, PSH, RST, **SYN**, **FIN**.
- **Receive window** (16 bits): how many bytes are **free in the receive buffer** of whoever sends this segment. This is **flow control** ([[#5. Flow control don't overload the receiver|§5]]).
- **Checksum** (16 bits): a check over the header, the payload **and a pseudo-header** (below).
- **Urgent pointer, options, padding:** not covered in this course.

**The three flags used in this course:**
- **ACK**: "the ACK number is valid"; it acknowledges received data. After the very first SYN, it should always be set.
- **SYN** (*synchronise*): "let's agree on starting sequence numbers" → **opens** a connection.
- **FIN** (*finish*): "I'll send **no more payload**" → **closes** a connection.
- URG, PSH and RST aren't discussed.

**The pseudo-header, decoded:**
- It's a small header that is **built but never sent**: the **source and destination IP addresses**, a zero byte, the **protocol number** (TCP = **6**) and the segment's length.
- Both sides include it when computing the checksum. So a segment that arrives at the **wrong IP address** fails the check.
- The consequence: a **NAT** router ([[CN 05 Network Layer IP#4.8 Network Address Translation (NAT)|CN 05 §4.8]]), which changes IP addresses, must also **recompute the TCP (and UDP) checksum**.

**The overhead box, decoded:** the TCP header is 20 bytes, the IPv4 header 20 bytes, the IPv6 header 40 bytes (without options). A TCP segment can carry up to 64 kB of payload, but on Ethernet it's usually at most 1500 bytes. For big packets the headers are a small share; for tiny payloads they're a huge share (practice ex. 5).

---

## 4. How TCP works: connection setup, data, teardown
**What sequence numbers let the receiver do:**
- put the segments back in the **right order**;
- spot and drop **duplicates**;
- notice **missing bytes** (it knows each segment's length from the IP header), and ask for them again.

### 4.1 The three-way handshake, decoded
Before any data flows, the two sides introduce themselves in three messages (the original's diagram shows them):
1. **SYN:** the client sends SYN=1 with its **initial sequence number** $x$: "let's synchronise; my numbering starts at $x$".
2. **SYN-ACK:** the server answers with ACK=1 and Ack $= x + 1$ ("got your SYN"), **and** its own SYN=1 with its initial sequence number $y$.
3. **ACK:** the client confirms with ACK=1 and Ack $= y + 1$. The connection is open (**ESTABLISHED**).

Like a phone call: "Hello, can you hear me?" – "Yes, I can hear you; can you hear me?" – "Yes." Now the real talk begins.

**The handshake rules, decoded:**
- The starting numbers $x$ and $y$ are chosen **at random**. That makes them hard for an attacker to guess, and stops stray old segments from a previous connection fitting into the new one.
- **No payload** is sent during the handshake.
- **A SYN counts as one byte.** So the answer acknowledges $x + 1$, and the client's first real data byte gets sequence number $x + 1$.
- **The purpose:** make sure the partner **exists** and **accepts** the connection, and agree on both starting numbers.

### 4.2 Data transfer: the Seq/ACK rules, decoded
**The two rules for every table:**
1. **My next Seq** = my last Seq + the payload length I sent with it. A SYN or a FIN counts as **1**.
2. **My ACK number** = the other side's Seq + its payload length (+1 for a SYN or FIN) from the last segment I received = "the next byte I expect from you".
- A segment **without payload** (a pure ACK) does **not** move the sender's Seq forward.

**The script's example ($x$ = 100, $y$ = 500), decoded.** After the handshake, the client continues at Seq 101 and the server at Seq 501.
1. The client sends 1000 bytes: Seq **101** (its first data byte), Ack 501.
2. The server sends 400 bytes: Seq **501**, Ack **1101** = 101 + 1000, "I've got your bytes up to 1100".
3. The client sends 1000 more: Seq **1101**, Ack **901** = 501 + 400.
4. The server sends only an ACK (no payload): Seq **901**, Ack **2101** = 1101 + 1000. Because it carried no payload, the server's Seq stays at 901 afterwards.

### 4.3 Connection termination, decoded
It works like the setup, but with **FIN** instead of SYN, and **each direction is closed separately**, so it takes **4 messages**:
1. Client: **FIN=1**, "I won't send any more payload".
2. Server: **ACK=1**, with Ack = the client's Seq + 1 (the FIN counts as one byte).
3. Server: **FIN=1**, once it has finished too.
4. Client: **ACK=1**, with Ack = the server's Seq + 1.

- **No payload** is sent during termination.
- Between steps 2 and 3, the server may still send data: the connection is **half-closed** (one direction closed, the other still open). Like hanging up only your end of a call while still listening.

**Mock exam Q6c (the official solution), decoded:**
- message 8: the client's FIN, with Seq 1 and Ack 2342;
- message 9: the server acknowledges the FIN: Seq **2342** (its own position), Ack = 1 + 1 = **2**;
- message 10: the server's own FIN: still Seq **2342**, because message 9 carried no payload; Ack still **2**;
- message 11: the client acknowledges that FIN: Seq **2**, Ack = 2342 + 1 = **2343**.

**The warning about the ACK flag, decoded:** real TCP sets ACK=1 on **every** segment after the first SYN. But the course's diagrams and official solutions sometimes show pure data segments, and FIN segments, with **ACK=0** (sheet 6 ex. 3, mock question 6). **In the exam, copy the convention of the diagram you're given:** if it doesn't mark ACK on a data segment, write 0. The **numbers** follow the rules of [[#4.2 Data transfer the Seq/ACK rules, decoded|§4.2]] either way.

### 4.4 The simplified TCP state machine, decoded
The states ([[#0.5 Words from other topics|§0.5]]) a connection passes through:
- **CLOSED**: no connection.
- **LISTEN** (server): waiting for a SYN.
- **SYN-SENT** (client): SYN sent, waiting for the SYN-ACK.
- **SYN-RECEIVED** (server): a SYN arrived and the SYN-ACK was sent; waiting for the final ACK.
- **ESTABLISHED**: open; payload can flow.
- **FIN-WAIT-1** (the side that closes first): FIN sent, waiting for its ACK.
- **FIN-WAIT-2**: the FIN was acknowledged; now waiting for the partner's FIN.
- **CLOSE-WAIT** (the other side): the partner's FIN arrived; its own program must now close too.
- **LAST-ACK**: its own FIN sent after CLOSE-WAIT; waiting for the last ACK.
- **CLOSING**: both sides sent a FIN at the same moment.
- **TIME-WAIT**: finished, but wait **2 × MSL** before CLOSED. The **MSL** (*maximum segment lifetime*) is the longest a stray segment can survive in the network, so this wait lets late segments die out instead of confusing a new connection.

**The two typical paths:**
- **client:** CLOSED → SYN-SENT → ESTABLISHED → FIN-WAIT-1 → FIN-WAIT-2 → TIME-WAIT → CLOSED;
- **server:** CLOSED → LISTEN → SYN-RECEIVED → ESTABLISHED → CLOSE-WAIT → LAST-ACK → CLOSED.

---

## 5. Flow control: don't overload the receiver
- **The problem:** a receiver must not be flooded with data **faster than it can process** it.
- **The solution:** the **receiver controls the sender's speed**, and adjusts it continuously. This also keeps the transfer **complete**: no data is lost because a full buffer overflowed.
- The basic tools are **acknowledgements** (feedback) and **timeouts**. The two concepts are **stop-and-wait** and the **sliding window**.

### 5.1 Stop-and-wait, decoded
- After **every** segment, the sender **waits for its ACK**. No ACK within the timeout → send it again.
- **Drawback:** the line sits **idle** for a whole round trip after every segment, so the throughput stays far **below what the line could carry**.
- Example: **TFTP** (*Trivial File Transfer Protocol*, RFC 783), a very simple file-transfer protocol.

### 5.2 The sliding window, decoded
- **The goal:** keep the receiver and the line well used.
- The sender gets a **window**: an amount of data it may send **before** it must wait for an acknowledgement.
- When an ACK arrives, the window **slides** forward, and more data may be sent. Picture a frame sliding along the numbered byte stream: everything inside the frame may be "in flight" at once.
- The receiver can acknowledge several segments with one ACK (**cumulative** acknowledgement, [[#3.1 Sequence numbers, decoded|§3.1]]).
- On a **timeout**, the sender sends **everything from the last unacknowledged byte** onwards again ("go-back-N").

**The two buffers ([[#0.2 Buffers, timers and round trips|§0.2]]), decoded:**
- **The sender's transmit buffer** holds data **sent but not yet acknowledged** (it may be needed again), plus data **ready but not yet sent**.
- **The receiver's receive buffer** holds data that arrived **in order but hasn't been read** by the program yet, plus data that arrived **out of order** (waiting for the gap to be filled).

**The receive window, decoded:**
- In **every** segment, the receiver announces how much space is free in its buffer: the **receive window**. It's a 16-bit field, so the maximum is $2^{16} - 1 = 65\,535$ bytes.
- If it's **0**, the sender is **blocked**.
- Once the program has read some data, the receiver sends a segment announcing the new free space.

### 5.3 The silly window syndrome, decoded
- **What happens:**
  1. a receiver's buffer is **full**;
  2. the program reads only a **few bytes** (say 1);
  3. the receiver immediately announces "1 byte free";
  4. the sender sends a segment with **1 byte** of payload.
- **The result:** **many tiny segments**, each carrying at least 40 bytes of TCP/IP headers (plus an ACK, plus another window update). The overhead is enormous, and capacity is wasted.
- **The avoidance rule:** the receiver only announces free space once **at least 25 % of its buffer is free**, **or** a full segment (one **MSS**) fits.
- Like a lift that sets off only when it's reasonably full, instead of carrying one person per trip.

---

## 6. Congestion control: don't overload the network
**There are two possible reasons for congestion:**
1. the **receiver** can't process data fast enough and its buffer fills up → already solved by **flow control** ([[#5. Flow control don't overload the receiver|§5]]);
2. the **network** gets more traffic than it can carry → **congestion control**. The only useful reaction is to **send more slowly**, which TCP does by changing its window size continuously.

**The signs of network congestion:**
- **lost packets**, because routers' buffers overflow;
- **long delays**, because routers' queues are full;
- **frequent retransmissions** (timeouts, lost segments).

### 6.1 Two windows, decoded
- **The receive window** is announced by the **receiver** → it protects the **receiver** ([[#5.2 The sliding window, decoded|§5.2]]).
- **The congestion window (cwnd)** is worked out by the **sender** itself → it protects the **network**.
- The sender may send at most the **smaller** of the two:
$$\text{window} = \min(\text{receive window},\ \text{congestion window})$$
- Example: the receiver has 20 kB free, but the network starts to congest above 12 kB → send only **12 kB**.
- The sender **never knows** the network's capacity for sure, and the capacity **changes** with the load and with failures. So the sender must **feel its way**, step by step.

### 6.2 Slow start, decoded
- When a connection opens, **cwnd = 1 MSS** (one full segment).
- Send 1 segment. If it's acknowledged before the timeout, **double** cwnd: send 2 segments; when both are acknowledged, double again (4, 8, …).
- So cwnd grows **exponentially** (it doubles every RTT) until:
  - it reaches the **receive window** (then it stops growing), or
  - it reaches the **threshold** (below), or
  - a **timeout** expires.
- Why "slow" start? Because the sender **starts** at a **low** rate. The growth itself is fast.
- The starting **threshold** is $2^{16}$ bytes = **64 kB**, so at first it plays no role: the receive window can be at most $2^{16} - 1$ bytes anyway.

### 6.3 Congestion avoidance and the timeout reaction, decoded
**After a timeout (the original TCP version "Tahoe", 1988):**
1. **threshold := cwnd / 2**: remember half the window at which trouble began;
2. **cwnd := 1 MSS**: start again from the bottom;
3. **slow start** again (doubling), until cwnd reaches the threshold;
4. from there, grow only **linearly**: +1 MSS per RTT, until the receive window is reached or the next timeout.

The careful **linear** phase is called **congestion avoidance**.

**The script's figure (MSS = 1 kB), decoded:**
- **First climb:** slow start 1, 2, 4, 8, 16, 32, **64 kB**. It stays flat there for a few rounds (64 kB is the limit), then a **timeout**.
- **After that timeout:** threshold = 64 / 2 = 32 kB, cwnd = 1. Slow start 1, 2, 4, 8, 16, **32** (threshold reached), then **congestion avoidance**: 33, 34, … up to **48**, then a timeout.
- **After that timeout:** threshold = 48 / 2 = 24 kB, cwnd = 1. Slow start 1, 2, 4, 8, 16, then **24** (capped at the threshold), then linear up to about **40**, then a timeout. The threshold becomes 20 kB, and so on.
- **The shape:** each timeout is a sharp drop to 1 MSS (**multiplicative decrease**), followed by a fast doubling climb back to half the previous peak, then a slow straight climb (**additive increase**). The curve looks like the teeth of a saw: a **saw-tooth**.

**What a timeout can mean:** congestion (delay), a lost segment, or a lost ACK. Tahoe treats **every** loss as congestion and drops to 1 MSS. Modern versions tell the difference between a **timeout** (probably congestion) and **duplicate ACKs** ([[#6.5 TCP enhancements, decoded|§6.5]]: a single loss, while the network still delivers).

### 6.4 AIMD, decoded
**AIMD** = *Additive Increase, Multiplicative Decrease*: TCP's rule of thumb.
- After a timeout or loss, **cut the window drastically** (halve the threshold, drop cwnd): multiplicative decrease.
- Otherwise, **grow it slowly**, step by step: additive increase.

**Why cut hard but grow gently?** A window that's **too large** does more harm than one that's too small:
- too **small** → some bandwidth goes **unused**: harmless;
- too **large** → segments get **lost** and must be **resent**, which makes the congestion **even worse**.
- So the congested state must be left **as quickly as possible**, which means cutting the window significantly. Like driving in fog: brake hard at the first sign of danger, accelerate gently afterwards.

### 6.5 TCP enhancements, decoded
**The robustness principle** (Jon Postel, one of the Internet's founders, RFC 793): "Be conservative in what you do, be liberal in what you accept from others." TCP has **no version number**; it has been extended again and again (for efficiency, wireless links, faster devices), and the main challenge has always been staying **compatible** with older implementations.

**Fast retransmit** (TCP version "Reno", 1990):
- a lost segment leaves a **gap** in the stream;
- for every later segment that arrives, the receiver acknowledges the byte **before the gap** again: **duplicate ACKs** (the same ACK number again and again);
- loss isn't always caused by congestion, so dropping to 1 MSS isn't always needed;
- after **3 duplicate ACKs**, the sender **resends the missing segment immediately**, without waiting for the timeout.

**Fast recovery** (also Reno): after 3 duplicate ACKs, **skip slow start**. Set cwnd **directly to the threshold** (half the old window), and continue with **linear** growth.

**Selective acknowledgement (SACK**, RFC 2018):
- plain TCP can only acknowledge **continuous** data, so one lost segment in the middle of the window can cause the **whole window** to be resent;
- with SACK, the receiver can also acknowledge the **separate pieces** that did arrive after a gap, so the sender resends **only what's missing**;
- after a timeout, the sender still falls back to resending everything since the last continuous ACK, and stops once a new continuous ACK arrives;
- it's **backward compatible**: both sides agree to use it during the connection setup, it travels in the TCP **options** field, and the sender keeps a separate **SACK table** of what was acknowledged.

### 6.6 Flow control vs. congestion control, decoded

| | **Flow control** | **Congestion control** |
|---|---|---|
| Protects | the **receiver** | the **network** |
| Its window | the **receive window** (announced by the receiver) | the **congestion window** (worked out by the sender) |
| Its tools | the sliding window, the receive window in every segment, the silly-window rule | slow start, the threshold, congestion avoidance, AIMD, fast retransmit and fast recovery |

In both cases, the window actually used is min(receive window, congestion window).

---

## 7. Sockets with TCP, decoded
The order of the socket calls ([[#2. Addressing ports and sockets|§2]]):
- **Server:** `socket()` (create one) → `bind()` (attach it to a port) → `listen()` (start waiting for connection requests, which queue up) → `accept()` (take one request; this returns a **new** socket just for that client) → `send()` / `recv()` (exchange data) → `close()`.
- **Client:** `socket()` → `connect()` (to the server's socket; this triggers the three-way handshake, [[#4.1 The three-way handshake, decoded|§4.1]]) → `send()` / `recv()` → `close()`.

**The Python echo example, decoded** (an "echo" server sends back whatever it receives):
- `socket.socket(socket.AF_INET, socket.SOCK_STREAM)` creates a socket for **IPv4** (`AF_INET`) using **TCP** (`SOCK_STREAM`, a stream socket);
- `bind(('', 50007))`: listen on port 50007 on all of this computer's addresses (`''`); `listen(1)`: a waiting queue of 1;
- `conn, addr = sd.accept()` waits for a client and returns the new socket `conn` plus the client's address `addr`;
- the loop: `conn.recv(1024)` receives up to 1024 bytes; when nothing comes back, the client has closed, so stop; otherwise `conn.send(data)` sends the same bytes back;
- the client: `connect(('localhost', 50007))` (`localhost` = this same computer, CN 01), sends the bytes `b'Hello, world'` (`b` = raw bytes, not text), prints the echo, closes.
- The server prints the client's address, e.g. `('127.0.0.1', 49898)`: 127.0.0.1 is the loopback address ([[CN 05 Network Layer IP#4.3 Address classes (historic)|CN 05 §4.3]]), and 49898 is an **ephemeral** port ([[#2. Addressing ports and sockets|§2]]) the client was given automatically.

## 8. Denial of service via SYN flood, decoded
- **The goal:** make a server or service **unreachable** (a DoS, [[#0.5 Words from other topics|§0.5]]).
- **How:**
  - the attacker sends **lots of SYNs** ([[#4.1 The three-way handshake, decoded|§4.1]]), but **never** answers the server's SYN-ACKs with the final ACK;
  - the server **waits** for each ACK (it could just be a slow network), keeping the client's address and the **half-open connection** in its memory;
  - the table of connections fills up, so the server **can't accept any new connections**, including real ones. Memory use can grow until the server stops responding or crashes.
- **Like** someone ringing every doorbell in a building and running off: the residents keep waiting at their doors, and real visitors can't get through.
- **The countermeasures:** the script names **real-time analysis** of the traffic by **intelligent firewalls** ([[#0.5 Words from other topics|§0.5]]). Others: **SYN cookies** (the server encodes the half-open connection's details into its own starting sequence number, so it needn't store anything until the final ACK arrives) and shorter timeouts.

---

## 9. UDP, decoded
**UDP** (*User Datagram Protocol*, RFC 768, 1980):
- **connectionless**: no setup before sending; just send;
- **simpler and lighter** than TCP: it only **addresses** datagrams to ports and gives **no guarantees** (best effort). Datagrams can be **lost, duplicated or reordered**, which some applications accept (e.g. video streaming);
- **less delay** than TCP: no handshake, and no waiting for resends;
- supports **multicast and broadcast** (sending to a group or to everyone; CN 01). TCP can't, because a TCP connection is always one-to-one;
- a datagram can be at most **65 535 bytes** (the length field has 16 bits); IP fragments big datagrams ([[CN 05 Network Layer IP#4.9 Fragmentation|CN 05 §4.9]]).
- Like sending postcards (UDP) versus registered letters with a delivery receipt (TCP).

**The UDP header** (4 fields of 16 bits = **8 bytes**):
- **source port**: may be **0** if no answer is needed;
- **destination port**;
- **length**: of the whole datagram (header + data, without the pseudo-header);
- **checksum**: over the whole datagram **plus the pseudo-header** ([[#3.2 The TCP header, decoded|§3.2]]), with the protocol number **17**. So, as with TCP, NAT routers must recompute it.

**Sockets with UDP:**
- the client calls `socket()` → `sendto()` / `recvfrom()` → `close()`;
- the server calls `socket()` → `bind()` → `sendto()` / `recvfrom()` → `close()`;
- there's no `listen`, `accept` or `connect`, because there's no connection.

### 9.1 TCP vs. UDP, decoded

| | **TCP** | **UDP** |
|---|---|---|
| Connection | **connection-oriented** (handshake, teardown) | **connectionless** |
| Reliability | **reliable**: ACKs and resends | **best effort**: no ACKs, losses possible |
| Order | **guaranteed**; duplicates removed | not guaranteed |
| Flow and congestion control | **yes** | **no** |
| Data unit | a byte stream, cut into **segments** | separate messages: **datagrams** |
| Header | **20 bytes** (+ options) | **8 bytes** |
| Delay | higher: the handshake, waiting for resends, and **head-of-line blocking** ([[#10. Other transport protocols, decoded\|§10]]) | **low** |
| Multicast / broadcast | no | **yes** |
| Protocol number | **6** | **17** |
| Typical uses | the web (HTTP/1.1, HTTP/2), e-mail (SMTP, IMAP), file transfer, SSH | DNS, DHCP, NTP (clock synchronisation), VoIP (Internet telephony), video conferencing, live streaming, gaming, IoT (CoAP, CN 08), QUIC |

⚠️ **Mock exam Q1(b):** "using UDP typically achieves a higher data rate" → **wrong**. Without congestion control, a UDP sender overloads the network, which usually ends in **packet loss**; the useful data rate doesn't go up.

---

## 10. Other transport protocols, decoded
- **SCTP** (*Stream Control Transmission Protocol*; RFC 4960 and later ones):
  - connection-oriented, but **message-oriented**: it keeps the application's messages separate, instead of one byte stream;
  - messages of any size (it fragments them); small messages are bundled together;
  - **several independent streams in one connection**, each with its own reliability, order, flow and congestion control, and priority;
  - SACK ([[#6.5 TCP enhancements, decoded|§6.5]]); **mobility**: one connection can use several addresses (**multi-homing**);
  - used in **WebRTC** (real-time audio, video and data directly between two browsers).
- **DCCP** (*Datagram Congestion Control Protocol*, RFC 4340):
  - connection-oriented, with a reliable connection setup;
  - **unreliable** one-to-one delivery **with congestion control**: it notices losses but **doesn't resend**;
  - for **real-time** applications, which would rather skip lost data than wait for it.
- **QUIC** (*Quick UDP Internet Connections*, RFC 8999 and 9000):
  - runs **on top of UDP**, with its own connection management;
  - its goal is **low delay**: fast connection setup, **fully independent streams** (no head-of-line blocking), better handling of losses and congestion, **built-in TLS** encryption ([[#0.5 Words from other topics|§0.5]]), and using several network paths at once (**multipath**);
  - it's the base of **HTTP/3** (CN 08).

**Head-of-line blocking, decoded (why QUIC exists):**
- A modern web page consists of **many separate downloads**: text, pictures, scripts.
- Over one TCP connection, a single lost segment **stops the whole stream** until it has been resent, so every object queued behind it waits too. It's like a single-lane road where one stalled car blocks everyone behind it.
- QUIC = UDP + its own connection management, with **independent streams**: a loss only delays **its own** stream, like a multi-lane road.

---

## ✍️ The practice questions, decoded

**The script's summary questions:**
1. **Characteristics of a transport protocol** → [[#1. Tasks of the transport layer|§1]]: end-to-end communication between processes addressed by ports, multiplexing; optionally reliability, order, any data size, flow control, congestion control.
2. **What a socket is** → [[#2. Addressing ports and sockets|§2]].
3. **Why several transport protocols?** Applications need different things:
   - file transfer, the web and e-mail need **reliability and order** → TCP;
   - real-time audio and video, DNS and IoT need **low delay and little overhead**, and can live with losses → UDP;
   - special needs (several streams, no head-of-line blocking, congestion control without reliability) → SCTP, QUIC, DCCP.
4. **TCP vs. UDP** → [[#9.1 TCP vs. UDP, decoded|§9.1]].
5. **Flow control and congestion control in TCP** → [[#5. Flow control don't overload the receiver|§5]] and [[#6. Congestion control don't overload the network|§6]]; the sender uses min(receive window, congestion window).

**Sheet 6** (the original's answers come from last year's official solution, exercise session 11):
- **1.1 Which protocol for which application, and why** (the official keyword in brackets):
  - file transfer → **TCP** (throughput, and every byte must arrive);
  - video conferencing → **UDP** (latency: a late picture is useless);
  - instant messaging → **TCP** (reliability);
  - sensor readings from a sensor network → **UDP** (low complexity);
  - a web page → **TCP** (order);
  - clock synchronisation → **UDP**, as NTP does: low, predictable delay, and a resent time stamp would arrive outdated (the original's own answer);
  - video streaming → **UDP** for live streams; on-demand streaming over HTTP uses **TCP**, because buffering hides the delays (the original's own answer).
- **1.2 Why IoT uses UDP:** it needs **fewer resources**: less memory and code on tiny devices, and less from the network (no handshake, a small header, no ACK traffic). Both are often scarce in IoT.
- **2.1 TCP vs. UDP** → [[#9.1 TCP vs. UDP, decoded|§9.1]], in the official wording: UDP is connectionless, only addresses, doesn't secure the transmission, and the receiver doesn't acknowledge; TCP is connection-oriented, makes IP reliable, and guarantees complete delivery in order.
- **2.2–2.3 Two examples each:**
  - TCP: **SMTP** (it needs reliable transport, because the protocol is a strict sequence of steps, a state machine) and **file transfer** (order, reliability, throughput);
  - UDP: **video conferencing** and **live streaming**: a lost segment only costs one picture, while waiting for a resend would be worse.
- **2.4–2.6 Socket, Seq number, ACK number** → [[#2. Addressing ports and sockets|§2]] and [[#3.1 Sequence numbers, decoded|§3.1]].
- **2.7–2.8 The silly window syndrome and its avoidance** → [[#5.3 The silly window syndrome, decoded|§5.3]].
- **2.9–2.10 The two causes of congestion, and why two windows** → [[#6. Congestion control don't overload the network|§6]] and [[#6.1 Two windows, decoded|§6.1]].
- **2.11 / 6.1–6.2 Slow start and congestion avoidance** → [[#6.2 Slow start, decoded|§6.2–6.3]]: the exponential start phase, and the linear phase after the threshold.
- **3.1 The handshake:**
  1. message 1: SYN, Seq 500;
  2. message 2: SYN and ACK, Seq 1000 (the server's own start), Ack **501** (500 + 1 for the SYN);
  3. message 3: ACK, Seq **501**, Ack **1001** (1000 + 1).
- **3.2 Data transfer:**
  - message 4: the client sends 50 bytes, Seq 501, Ack 1001;
  - message 5: the server's ACK: Seq **1001**, Ack 501 + 50 = **551**;
  - message 6: the client sends 100 bytes, Seq **551**, Ack still **1001**;
  - message 7: the server's ACK: Seq **1001** (it never sent payload, so its Seq never moved), Ack 551 + 100 = **651**.
- **3.3 Termination:**
  - message 8: FIN, Seq 2000, Ack 3000;
  - message 9: ACK, Seq **3000**, Ack **2001** (the FIN counts as one byte);
  - message 10: the other side's FIN, Seq **3000**, Ack **2001**;
  - message 11: ACK, Seq **2001**, Ack **3001**.
- **4.1 Slow-start time** (RTT 10 ms, MSS 2 kB, receive window 24 kB):
  - the windows double every RTT: **2, 4, 8, 16 kB**, sent at 0, 10, 20 and 30 ms;
  - the next would be 32 kB, but the receive window caps it at **24 kB**, sent at **40 ms**. So the first full window goes out after 40 ms.
- **4.2 The window after a timeout** (MSS 1 kB, cwnd 18 kB just before the timeout):
  - after the timeout, threshold = 18 / 2 = 9 kB and cwnd = 1 MSS = 1 kB;
  - the next four transmissions use windows of **1, 2, 4, 8** kB;
  - the official answer is **8 kB** (it counts the window of the 4th transmission). If you count the window **after** the 4th success, doubling 8 → 16 is capped at the threshold → **9 kB**. Write down which reading you use.
- **4.3 Throughput and efficiency** (full windows of 65 535 bytes, a 1 Gbit/s line, one-way delay 10 ms):
  - after each window, the sender must wait one round trip, **RTT = 2 × 10 ms = 20 ms**, for the ACK. That allows $\frac{1}{0.02\ \text{s}} = 50$ windows per second;
  - throughput:
$$\text{throughput} = \frac{\text{window}}{\text{RTT}} = \frac{65\,535 \cdot 8\ \text{bit}}{0.02\ \text{s}} \approx 26.2\ \text{Mbit/s}\ (\approx 3.3\ \text{MB/s})$$
  - efficiency = the share of the line's capacity actually used:
$$\text{efficiency} = \frac{26.2\ \text{Mbit/s}}{1000\ \text{Mbit/s}} \approx 2.6\,\%$$
  - the 16-bit window is far too small for this line. To keep the line full, the window would need to be at least the **bandwidth-delay product** = capacity × RTT = $10^9\ \text{bit/s} \cdot 0.02\ \text{s}$ = 20 Mbit = 2.5 MB;
  - the original notes that the official slide's text is garbled here, so it recomputed these numbers.
- **4.4 The bandwidth-delay product's impact:** it's the amount of data that is "on the line" (travelling) at any moment. The bigger it is, the longer the sender waits for an ACK with a fixed window, and the lower the efficiency. The window must be at least this big to use the line fully. Like a long conveyor belt: you need many items on it to keep the far end busy.
- **5 Header overhead** (40 bytes of payload in one TCP segment, in one IPv4 packet):
  - headers: TCP 20 + IPv4 20 = 40 bytes, so the packet is 80 bytes;
  - **50 % header, 50 % payload**. With IPv6: 60 bytes of header in 100 bytes → 60 % / 40 %.
- **6.3 Marking the phases in the figure:** **slow start** = the steep, curved (doubling) parts right after each drop to 1 MSS; **congestion avoidance** = the straight, rising parts after the threshold (the dashed line) is reached; the **vertical drops** are the timeouts.
- **6.4–6.5 Fast retransmit and fast recovery** → [[#6.5 TCP enhancements, decoded|§6.5]].
- **6.6 Why AIMD cuts hard and grows gently** → [[#6.4 AIMD, decoded|§6.4]].
- **6.7 SYN flood** → [[#8. Denial of service via SYN flood, decoded|§8]].

**The extra drills, decoded:**
- **Drill A (mock Q6a):**
  1. SYN, Seq 3247;
  2. SYN-ACK, Seq 7 (the server's start), Ack **3248**;
  3. ACK, Seq **3248**, Ack **8**.
- **Drill B (mock Q6b):**
  - message 4: 130 bytes, Seq 50, Ack 500;
  - message 5: 200 bytes back, Seq 500, Ack 50 + 130 = 180;
  - message 6: 130 bytes, Seq **180**, Ack 500 + 200 = **700**;
  - message 7: 20 bytes, Seq **700**, Ack 180 + 130 = **310**.
- **Drill C:** with IPv6 the IP header is 40 bytes, so MSS = 1500 − 40 − 20 = **1440 bytes**. ("MTU − 40" only works for IPv4.)
- **Drill D:** min(12, 20) = **12 MSS**: here the receiver is the bottleneck. (The threshold doesn't limit what may be sent; it only decides when slow start turns linear.)
- **Drill E:** **wrong**: only **payload bytes**, a **SYN** and a **FIN** use up sequence numbers. A pure ACK doesn't.

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| the transport layer's tasks; IP's three weaknesses | [[#1. Tasks of the transport layer\|§1]] |
| port ranges and well-known ports | [[#2. Addressing ports and sockets\|§2]] |
| sockets (stream vs. datagram); the four numbers of a connection | [[#2. Addressing ports and sockets\|§2]] |
| Seq number, ACK number, MSS = MTU − 40 | [[#3.1 Sequence numbers, decoded\|§3.1]] |
| the TCP header; the pseudo-header; why NAT recomputes checksums | [[#3.2 The TCP header, decoded\|§3.2]] |
| handshake and termination with all the numbers | [[#4.1 The three-way handshake, decoded\|§4.1]], [[#4.3 Connection termination, decoded\|§4.3]] |
| filling in a TCP table | [[#4.2 Data transfer the Seq/ACK rules, decoded\|§4.2]], practice ex. 3, drills A–B |
| the TCP states and paths | [[#4.4 The simplified TCP state machine, decoded\|§4.4]] |
| stop-and-wait, sliding window, cumulative ACKs, window = 0 | [[#5. Flow control don't overload the receiver\|§5]] |
| the silly window syndrome and its avoidance | [[#5.3 The silly window syndrome, decoded\|§5.3]] |
| two windows, slow start, threshold, congestion avoidance, the saw-tooth | [[#6.1 Two windows, decoded\|§6.1–6.3]] |
| AIMD; fast retransmit, fast recovery, SACK | [[#6.4 AIMD, decoded\|§6.4–6.5]] |
| the calculations | practice ex. 4–5 |
| SYN flood | [[#8. Denial of service via SYN flood, decoded\|§8]] |
| UDP; TCP vs. UDP; choosing a protocol | [[#9. UDP, decoded\|§9]] |
| the socket calls | [[#7. Sockets with TCP, decoded\|§7]], [[#9. UDP, decoded\|§9]] |
| SCTP, DCCP, QUIC; head-of-line blocking | [[#10. Other transport protocols, decoded\|§10]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| ACK number | the next byte expected: "I've got everything before this" |
| AIMD | grow the window slowly, cut it hard |
| Bandwidth-delay product | the amount of data travelling on the line at any moment |
| Buffer | a waiting area in memory |
| Congestion avoidance | the linear growth phase after the threshold |
| Congestion window (cwnd) | the sender's own limit, protecting the network |
| Cumulative acknowledgement | one ACK number confirming everything up to it |
| Datagram | a UDP message |
| DCCP | unreliable transport with congestion control |
| Duplicate ACK | the same ACK number repeated: a sign of a gap |
| Ephemeral port | a temporary port from 49152–65535, used by clients |
| Fast recovery | after 3 duplicate ACKs, continue at the threshold, linearly |
| Fast retransmit | after 3 duplicate ACKs, resend the missing segment at once |
| FIN / SYN / ACK flags | finish / synchronise / acknowledgement valid |
| Flow control | protecting the receiver from too much data |
| Half-closed | one direction closed, the other still open |
| Head-of-line blocking | one lost segment holding up everything behind it |
| MSL | maximum segment lifetime: how long a stray segment can survive |
| MSS | the largest payload per TCP segment (MTU − 40 with IPv4) |
| Multiplexing | many programs sharing one network connection |
| Port | the number of a program on a computer |
| Process | a running program |
| Pseudo-header | IP addresses + protocol number, included in the checksum but never sent |
| QUIC | fast, encrypted transport on top of UDP; the base of HTTP/3 |
| Receive window | the free space in the receiver's buffer |
| RTT | round-trip time: there and back again |
| SACK | acknowledging separate pieces, so only the gaps are resent |
| SCTP | message-oriented transport with several streams |
| Segment | a TCP piece of data |
| Sequence number (Seq) | the number of a segment's first byte |
| Silly window syndrome | tiny windows causing tiny, wasteful segments |
| Sliding window | sending a whole window of data before waiting for ACKs |
| Slow start | doubling the window every RTT from 1 MSS |
| Socket | the programming interface: IP address + port |
| Stop-and-wait | one segment, then wait for its ACK |
| SYN flood | half-open connections filling a server's memory |
| TCP | reliable, ordered, connection-oriented transport |
| Three-way handshake | SYN, SYN-ACK, ACK |
| Threshold | where slow start turns into linear growth |
| Timeout | a timer running out |
| UDP | connectionless, best-effort transport with an 8-byte header |

---
➡️ Now open [[CN 07 Transport Layer]] and read it from the top. Next companion: [[CN 08 Application Layer - Clueless]]
