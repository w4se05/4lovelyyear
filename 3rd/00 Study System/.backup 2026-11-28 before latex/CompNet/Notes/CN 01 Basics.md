---
course: Computer Networks
lecture: 2
title: Basics: Components, Terms, Cast Schemes, Duplex, Bandwidth and Latency, Topologies, Reference Models, History
source: WS2627/CompNet/Lect/compnet-ws26-02.pdf
sheet: 1 (solutions in exercise session 02)
tags: [cn, note]
---

# CN 01 — Basics

> [!abstract] The big picture
> A computer network needs **≥ 2 hosts running network services**, a **transmission medium** and **protocols**.
> Networks are described by:
> - their **size** (PAN, LAN, MAN, WAN);
> - **who receives** a message (unicast, broadcast, multicast, anycast);
> - **connection-orientation**;
> - **direction** (simplex, half-duplex, full-duplex);
> - **performance** (bandwidth, throughput, goodput, latency);
> - **topology** (bus, ring, star, mesh, tree, cellular).
>
> To describe networks independently of technology we use **layered reference models**: **TCP/IP (4 layers)** and **ISO/OSI (7 layers)**. The script "About" (script 01) says what the exam wants: **explain in your own words, select a suitable solution, analyze a given solution and find problems, and justify your answers.**

> [!info] Exam focus
> - **Latency calculation** = propagation + transmission + waiting time, e.g. the **Prussian semaphore** and the **MP3 over 5000 km** tasks.
> - **Transfer time** = size / rate. Know **bits vs. bytes** and **10ⁿ vs. 2ⁿ** (PB vs. PiB).
> - **Bandwidth-delay product** ("volume of the line").
> - **Topology properties table** (single point of failure, bottleneck, which technology uses which).
> - **Cast schemes** with everyday analogies; simplex / half / full duplex with examples, pros and cons.
> - **OSI layers**: name, task, PDU, devices, protocols; TCP/IP layers with example protocols.
> - The script's closing questions: what is a computer network and its objectives? bandwidth vs. throughput vs. latency? what is a reference model and what do its layers represent?

---

## 1. Components and terms
> [!definition] The three required components
> 1. **≥ 2 computers with network services running.** Computers in a network are called **hosts**. A **network service** provides communication or shared resources.
> 2. **A transmission medium** to send and receive data: copper or fiber cables, or none for wireless.
> 3. **Network protocols**: rules for how computers communicate.

### 1.1 Network services: server, client, peer
- **Server:** **provides** a network service. **Client:** **uses (consumes)** it.
- If every partner is both server and client, they are **peers** (→ **peer-to-peer**).
- The terms describe **services (software roles), not hardware**. Almost every server also runs client applications.

### 1.2 Transmission media
| Guided (wired) | Wireless, directed | Wireless, undirected |
|---|---|---|
| **Copper:** data as **electrical impulses** | **radio** (directed WLAN, satellite Internet) | mostly **radio**: WLAN, **cellular (LTE, GSM)**, terrestrial and satellite broadcasting |
| **Fiber optic:** data as **light impulses** | **infrared** (IrDA) | or **sonar** |
| | **laser** (laser bridge) | |

- **Cellular networks like LTE** use an **unguided medium: radio waves through the air**.

### 1.3 Protocols
> [!definition] Protocol
> The **set of all agreements made in advance between communication partners**, e.g.:
> - rules for **connection establishment and termination**;
> - **synchronization** between sender and receiver (if any);
> - **detecting and handling transmission errors**;
> - the **valid messages (vocabulary)**;
> - the **format and encoding** of messages.
>
> A protocol specifies the **syntax** (format of valid messages) and the **semantics** (vocabulary and meaning).

### 1.4 Purpose of computer networks
- **Resource sharing:** give different tasks to different computers → avoid bottlenecks.
- **Resource pooling:** combine the resources and functions of several machines.
- **Resource balancing:** increase **availability through redundancy**.

### 1.5 Size classes
| Type | Range | Technologies |
|---|---|---|
| **PAN / BAN** (personal / body) | a few metres | USB, FireWire, WLAN, Bluetooth, IrDA |
| **LAN** (local) | apartment, building, campus; **500–1000 m** | Ethernet, WLAN |
| **MAN** (metropolitan) | a city, connects LANs; **~100 km** | fiber (low attenuation, high rates), WiMAX (IEEE 802.16) |
| **WAN** (wide) | country or continent, connects networks; **~1000 km** | Ethernet (10 Gbit/s), ATM |

### 1.6 Cast schemes
| Scheme | Who receives | Analogy |
|---|---|---|
| **Unicast** | **one-to-one**: exactly one host | calling one person by name (others may overhear) |
| **Broadcast** | **one-to-all** hosts in the network | an announcement to the whole room |
| **Multicast** | **one-to-many**: all hosts **in a group** | talking to everyone living in Frankfurt |
| **Anycast** | **one-to-any**: **one (arbitrary) host of a group** | talking to any one of the Frankfurt people |

- Multicast and anycast **need the notion of a group**.

### 1.7 Connection-oriented vs. connectionless
| Connection-oriented | Connectionless |
|---|---|
| **stateful**; **3 phases: establishment, data transfer, termination** | **stateless**; no path is set up |
| a **virtual path** is established, and the following data goes between the same hosts | each message is handled on its own |
| typically for **reliable** services (TCP) | typically for **low-latency** services (UDP, IP) |

### 1.8 Direction (anisotropy)
| Mode | Meaning | Examples | Advantage | Drawback |
|---|---|---|---|---|
| **Simplex** | **only one side can send**, one direction only | radio, TV, pager, satellite, GPS, radio clock | only **one channel** (wireless) or **less cabling** | information flows **in one direction only** |
| **Half-duplex** | both can send, **but not at the same time** | **walkie-talkie**, fiber or coax with a single line, wireless with a single channel | — | one direction at a time |
| **Full-duplex** | **both directions simultaneously** | **telephone**, **twisted-pair Ethernet** (separate wires for send and receive) | **both directions at once** | **several channels** (wireless) or **more cabling** |

- **Why can only one person talk on a walkie-talkie?** Because **only a single channel** is used → half-duplex.

### 1.9 Bandwidth, throughput, goodput, latency
> [!definition] Performance terms (tube analogy)
> - **Bandwidth:** how many bits **can** be transmitted per time unit (1 Gbit/s = 10⁹ bit/s). It is the **diameter of the tube** and the **upper bound** of throughput.
> - **Throughput:** the **actually achieved** data rate (the water that really flows).
> - **Goodput:** the rate of **data the user actually benefits from** (the desired particles in the water), i.e. without headers and retransmissions.
> - **Latency (delay):** the time a message needs **from one end of the network to the most distant end**.

$$\text{Latency} = \text{propagation delay} + \text{transmission delay} + \text{waiting time}$$

$$\text{Propagation delay} = \frac{\text{distance}}{\text{speed of light} \times \text{velocity factor}} \qquad \text{Transmission delay} = \frac{\text{message size}}{\text{bandwidth}}$$

- Speed of light c = **299 792 458 m/s**.
- **Velocity factor:** vacuum **1** · **twisted pair 0.6** · **optical fiber 0.67** · **coax 0.77**.
- **Transmission delay = 0** if the message is a **single bit**.
- **Waiting time** comes from devices (e.g. switches) that **must buffer before forwarding**. It is **0 on a single direct line**.

> [!definition] Bandwidth-delay product ("volume of the line")
> **Bits on the line = bandwidth × propagation delay.** Only the propagation delay counts here (transmission and waiting time = 0).

> [!warning] Units: where the points get lost
> - **k, M, G in data rates are decimal:** 1 kbps = 10³ bit/s, 1 Mbps = 10⁶, 1 Gbps = 10⁹.
> - **Bytes ≠ bits:** × 8 or ÷ 8.
> - **PB = 10¹⁵ B** (how manufacturers count), **PiB = 2⁵⁰ B** (how operating systems count). The sheet wants **both**.
> - In the Prussian semaphore, the **last station doesn't forward** → 62 stations give **61 forwarding steps**.

> [!example]- Worked example: Prussian semaphore (sheet 1, ex. 1)
> 62 stations over ≈ 550 km, **6 arms × 4 positions**, a new setting every **10 s**, forwarding takes **1 min** per station, velocity factor 1.
> - **States per setting:** 4⁶ = **4096** = 2¹² → **12 bits per setting**. (2 states = 1 bit, 4 = 2 bits, … 4096 = 12 bits.)
> - **Data rate:** 12 bit / 10 s = **1.2 bit/s**.
> - **Propagation:** 550 000 m / 299 792 458 m/s ≈ **1.8 ms**.
> - **Waiting:** 61 × 60 s = **3660 s**.
> - **24 bits:** transmission 24 / 1.2 = 20 s → latency ≈ 0.0018 + 20 + 3660 = **3680 s ≈ 1 h 01 min 20 s**.
> - **512 bits:** 512 / 1.2 ≈ 426.7 s → latency ≈ **4086.7 s ≈ 1 h 08 min 07 s**.
> - **Setting every 5 s:** the **rate doubles (2.4 bit/s)**; latency falls by 10 s (24 bit) or ≈ 213 s (512 bit).
> - **Forwarding 5 min:** the **rate is unchanged**; latency **rises by 61 × 4 min = 244 min = 4 h 04 min**.
> - **Why only 4 positions?** More positions are **harder to tell apart**; noise (rain, fog) would **increase the error probability**.

> [!example]- Worked example: Full-HD image transfer (sheet 1, ex. 3)
> 1920 × 1080 = 2 073 600 px × 3 B = 6 220 800 B × 8 = **49 766 400 bit**.
>
> | Link | Uncompressed | Compressed by 85 % (× 0.15 = 7 464 960 bit) |
> |---|---|---|
> | 56 kbps | **888.7 s ≈ 14 min 49 s** | **133.3 s ≈ 2 min 13 s** |
> | 16 Mbps | **3.11 s** | **466.6 ms** |
> | 100 Mbps | **497.7 ms** | **74.6 ms** |
> | 1 Gbps | **49.8 ms** | **7.46 ms** |

> [!example]- Worked example: storing and transmitting 15 PB (sheet 1, ex. 4)
> | | 15 PB = 15·10¹⁵ B | 15 PiB = 15·2⁵⁰ B |
> |---|---|---|
> | CDs (600·10⁶ B, 1.2 mm) | 25 000 000 CDs → **30 km** stack | 28 147 498 CDs → **≈ 33.78 km** |
> | HDDs (2·10¹² B, 2.5 cm) | 7500 HDDs → **187.5 m** | 8445 HDDs → **≈ 211 m** |
> | 40 Gbit/s = 5·10⁹ B/s | 3·10⁶ s ≈ **34.7 days** | ≈ **39.1 days** |
> | 100 Mbit/s = 12.5·10⁶ B/s | 1.2·10⁹ s ≈ **38 years** | ≈ **42.8 years** |
> **Conclusion:** neither "storing is easy" nor "transmitting is easy" holds for really big data.

> [!example]- Worked example: MP3 over 5000 km (sheet 1, ex. 6)
> 30·10⁶ bit, 5000 km, v = 200 000 km/s → **propagation = 5·10⁶ m / 2·10⁸ m/s = 25 ms**, waiting time 0.
>
> | Rate | Transmission | Latency | Bits on the line (rate × 25 ms) |
> |---|---|---|---|
> | 56 kbps | 535.714 s | **≈ 535.739 s ≈ 8 min 56 s** | **1400 bit** |
> | 1 Mbps | 30 s | **≈ 30.025 s** | **25 kbit** |
> | 100 Mbps | 0.3 s | **325 ms** | **2.5 Mbit** |
> At high rates the **propagation delay starts to dominate**.

---

## 2. Topologies
- The **topology** determines **how the partners are connected** and strongly affects **reliability**. Large networks often **combine** topologies.
- **Physical topology = the wiring. Logical topology = the flow of data.** They may differ, e.g. Token Ring is a logical ring but a physical star.

| Topology | How | Advantage | Drawback | Examples |
|---|---|---|---|---|
| **Bus** | all devices on **one shared medium**; no active components in between | **cheap**; a failing node doesn't affect the network | the **cable is a single point of failure**; **only one sender at a time** → collisions → **bus arbitration** needed | original Ethernet (10BASE2/5), CAN, I²C, SPI |
| **Ring** | node to node, data passed on until it reaches the destination; **every node is a repeater** (so large rings are possible; Token Ring max 800 m) | long distances | **one broken link → network failure** | Token Ring (logical, 4–16 Mbps), FDDI (100–1000 Mbps), Profinet |
| **Star** | all nodes connected to a **central component (hub or switch)** | **expandable, stable**; a failing node doesn't matter | **the central component fails → the network fails** (it can be made redundant) | **modern Ethernet**, Token Ring (physical), Fibre Channel, InfiniBand |
| **Mesh** | each node connected to one or more others (fully meshed = all to all) | **failure-safe**: frames are redirected around failures | **cabling effort, energy**, and the complexity of finding the best path | **logical topology between routers**, **ad-hoc WLAN** |
| **Tree** | a root, with edges to leaves or sub-tree roots = **hierarchically connected stars** | a failing leaf doesn't matter; expandable, long distances | a failing node cuts off **the whole sub-tree behind it**; **the root can become a bottleneck** | switches connected via uplink ports |
| **Cellular** | wireless; a **cell** = the area where nodes reach the **base station** | a failing node doesn't affect the network | size limited by the number and position of base stations; **only one sender at a time** → needs **CSMA/CA** | **WLAN with an access point**, **GSM** |

- **Today:**
  - wired LAN = **Ethernet with switches (star)**; connected switches without loops = **tree**;
  - wireless = **cellular**;
  - **mesh** = between routers and in ad-hoc wireless networks;
  - **bus and ring are no longer used** for new networks (10BASE2/5 outdated since the 1990s; IBM sold its Token Ring line in 2004).

> [!example] Topology table (sheet 1, ex. 8, official answers)
> | Statement | Topologies |
> |---|---|
> | a cable failure can split the network into two working parts | **Mesh, Tree, Bus** |
> | contains a single point of failure | **Bus (medium), Ring (medium), Star, Cellular** |
> | contains a performance bottleneck | **Star, Tree (root), Cellular** |
> | WLAN **without** an access point | **Mesh** |
> | WLAN **with** an access point | **Cellular** |
> | mobile phones (GSM) | **Cellular** |
> | a cable failure → complete network failure | **Ring, Bus** |
> | no central component | **Bus, Ring, Mesh** |
> | modern Ethernet | **Star** |
> | Thin / Thick Ethernet | **Bus** |
> | Token Ring logical / physical | **Ring / Star** |

---

## 3. Reference models
> [!definition] Reference model
> It describes networks **independently of concrete technologies**, as a **stack of layers**:
> - **each layer handles one aspect** of communication and offers **interfaces to the neighbouring layers**;
> - each layer has **its own protocols**, which define the syntax and semantics of its part of the message (**header**, sometimes a **trailer**);
> - the parts are **encapsulated**;
> - layers are **self-contained**, so a protocol can be **replaced without affecting the rest**.
>
> Analogy: the **philosopher–translator–secretary** architecture. Each pair talks "virtually" at its own level, while the real data passes down and up the stack.

### 3.1 TCP/IP (DoD) model
- Developed from **1970** by the US **Department of Defense** in the **ARPANET** project (RFC 1122). There are **4 layers**. For each layer it says **what** it provides; the **how** is left to protocols, so there are many per layer.

| # | Layer | Example protocols |
|---|---|---|
| 4 | **Application** | HTTP, FTP, SMTP, POP3, DNS, SSH, Telnet |
| 3 | **Transport** | **TCP, UDP** |
| 2 | **Internet** | **IPv4, IPv6**, IPX |
| 1 | **Link** | Ethernet, WLAN, ATM, FDDI, PPP, Token Ring |

- **Encapsulation:** each layer **adds a header**; some link-layer protocols (Ethernet) also add a **trailer**. The receiver reads each header **on the same layer**.

### 3.2 ISO/OSI model
- Developed **from 1979** and **standardized by ISO in 1983**. It has **7 layers**: compared with the hybrid model, **session and presentation** sit between transport and application.
- **Central concepts:**
  - **services** = **what** a layer does (its semantics);
  - **interfaces** = **how** to access it;
  - **protocols** = **how** the layer is implemented.

| # | Layer | Task | PDU | Devices | Protocols / examples |
|---|---|---|---|---|---|
| 7 | **Application** | protocols that interact with applications (browser, mail); the actual **payload** | data | | HTTP, FTP, SMTP, POP3, DNS, SSH, Telnet |
| 6 | **Presentation** | **format** of messages: character sets (ASCII), records, data types; **compression, encryption** | data | | often part of the application |
| 5 | **Session** | controls the **dialogues (connections)** between processes: **checkpointing/recovery, authentication, authorization** | data | | H.245, L2TP, PAP, SOCKS; used for RPC |
| 4 | **Transport** | **segments between processes** on different devices (**end-to-end**); addresses **processes by port numbers**; connectionless (**UDP**) or connection-oriented (**TCP**) | **segment** | | TCP, UDP |
| 3 | **Network** | **forwards packets between logical networks** (internetworking); **logical addresses (IP)**; each packet routed independently (**connectionless**) | **packet** | **router, layer-3 switch** | IP (IPX replaced) |
| 2 | **Data link** | **error-free exchange of frames** within a physical network: **checksums**, **media access** (CSMA/CD, CSMA/CA), **physical (MAC) addresses**; packs packets into frames and finds frames in the bit stream | **frame** | **bridge, layer-2 switch, WLAN AP, modem** | Ethernet, WLAN |
| 1 | **Physical** | transmits **ones and zeros**: physical connection, **converting data into signals** (modulate at the sender, demodulate at the receiver); encoding, duplex | **bit** | **repeater, hub (multiport repeater)** | |

- TCP/IP mapping: OSI 5–7 → application · 4 → transport · 3 → internet · 1–2 → link.
- **TCP/IP is the de facto standard.**
- Many applications need **no dedicated session-layer** protocol, and the presentation layer is usually part of the application.
- Mnemonic, bottom to top: **P**lease **D**o **N**ot **T**hrow **S**ausage **P**izza **A**way.
- **"Layer 0" = the wire, "layer 8" = the user.**

---

## 4. Historical background
| Year | Event |
|---|---|
| 1957 | **ARPA** founded by the US DoD in response to **Sputnik** |
| 1962 | the idea of the Internet as a "tool to create critical mass of intellectual resources" (Licklider, Taylor) |
| 1967 | ARPANET plan published; architects **Vinton Cerf, Bob Kahn** |
| 1969 | **first RFC**, first working network: rented 50 kbit/s lines, IMPs by BBN |
| 1972 | first public demo (remote login) with **NCP**: terminal sessions, file transfer, email |
| 1974 | **TCP/IP** written down by Cerf and Kahn |
| 1982 | transition to **IPv4** |
| from 1983 | TCP/IP spreads with **Berkeley UNIX 4.2 BSD** (source code public) |
| 1986 | **IETF** founded (open standardization) |
| 1989 | **RIPE** founded |
| 1990 | **WWW** proposal at **CERN** (Berners-Lee, Cailliau) |
| 1995 | **IPv6** specified |
| 1996 / 1998 / 2004 / 2007 / 2008 | search engines (Google) · dot-com boom · Web 2.0 · iPhone and Android · IoT |

- **Growth:**
  - ~120 000 **autonomous systems** (doubled since 2015; stable core, growth at the edge);
  - traffic about **+20 % per year**;
  - in 2026 about **¾ of the world (≈ 6 billion people)** are online.
- **Biggest success factor: freedom and openness**: free and open systems, standards and source. These support diversity, security, sustainability, digital sovereignty, privacy and freedom.
- The **IETF works "above the wire and below the application"**, so **WiFi and Ethernet** (physical and link layer) are **IEEE** standards, not IETF ones. DNS, QUIC, ARP and HTTP **are** IETF.

---

## 5. Lab: measuring throughput (sheet 1, ex. 10; sheet 0 basics)
- Get a network address with `sudo dhclient`; show the IPv4 address with `ip -4 address show eno2` (the `inet` line).
- **iperf3:**
  - start a server with `iperf3 -s`;
  - client with a target rate of 3 Mbit/s for 10 s: `iperf3 -c localhost -b 3M -t 10`;
  - transfer a fixed amount: `iperf3 -c <host> -n 10G`.
- Sheet 0 (Linux basics):
  - `pwd`, `cd /`, `cd ~`, `man`, `mkdir`, `touch`, `ls -l`, `chmod -w`, `cp`, `rm -r`;
  - `history > my1stday.txt`;
  - `chmod +x script.sh && ./script.sh`;
  - `sudo fdisk -l`, `/proc/sys`, `sysctl -a`, `systemctl status|start|stop`, `apt search|install`;
  - `lsblk`, `dmesg`, `mount /dev/sdb1 /mnt`, `umount`.

---

## ✍️ Practice (exercise sheet 1 + script summary, answers hidden)
> [!question]- 1. What is a computer network, what are its objectives, and which three components are required?
> Several hosts connected so they can **communicate** and use **shared resources**. Objectives: **resource sharing, pooling, balancing (availability through redundancy)**. Components: **≥ 2 hosts with network services, a transmission medium, protocols**.

> [!question]- 2. Difference between bandwidth, throughput, goodput and latency?
> **Bandwidth:** the maximum bits per time (upper bound). **Throughput:** the rate actually achieved. **Goodput:** the useful rate the user gets. **Latency:** the time from one end to the farthest end = propagation + transmission + waiting.

> [!question]- 3. What is a reference model, and what do its layers represent?
> A **technology-independent description** of networks as **layers**. Each layer covers **one aspect of communication**, has its own protocols (headers/trailers, encapsulation) and **interfaces to its neighbours**, so protocols can be replaced independently.

> [!question]- 4. Prussian semaphore: 6 arms × 4 positions, a new setting every 10 s. Data rate? With 62 stations, 550 km, 1 min forwarding: latency for 24 and 512 bits? Effect of 5 s settings, or 5 min forwarding? Why only 4 positions?
> 4⁶ = 4096 = 2¹² → 12 bit / 10 s = **1.2 bit/s**. Latency = 1.8 ms + 24/1.2 s + 61 × 60 s ≈ **3680 s**; for 512 bit ≈ **4086.7 s**. 5 s → **rate 2.4 bit/s**, latency −10 s / −213 s. 5 min → **rate unchanged**, latency **+4 h 04 min**. More positions are harder to distinguish → errors.

> [!question]- 5. Which transmission media are used, and which medium does LTE use?
> **Guided:** copper (electrical impulses), fiber (light). **Wireless:** radio, infrared, laser. LTE: **radio waves through the air (unguided)**.

> [!question]- 6. Full-HD true-colour image: transfer time over 56 kbps, 16 Mbps, 100 Mbps, 1 Gbps, uncompressed and compressed by 85 %?
> 49 766 400 bit → **888.7 s, 3.11 s, 497.7 ms, 49.8 ms**. Compressed (7 464 960 bit) → **133.3 s, 466.6 ms, 74.6 ms, 7.46 ms**.

> [!question]- 7. 15 PB vs. 15 PiB: CD and HDD stack heights; transfer over 40 Gbit/s and 100 Mbit/s?
> CDs **30 km / 33.78 km** · HDDs **187.5 m / 211 m** · 40 Gbit/s **34.7 d / 39.1 d** · 100 Mbit/s **≈ 38 y / ≈ 42.8 y**.

> [!question]- 8. Unicast, broadcast, multicast or anycast: WhatsApp to a classmate · shouting to a friend in the yard · a ticket at the CIT service desk · fire alarm siren · Telegram group · radio program · email to the Linux kernel mailing list?
> **Unicast · unicast · anycast · broadcast · multicast · multicast · multicast.**

> [!question]- 9. MP3 of 30·10⁶ bit over 5000 km at 200 000 km/s: latency at 56 kbps, 1 Mbps, 100 Mbps? Bits on the line?
> Propagation 25 ms. Latency **≈ 535.74 s, ≈ 30.03 s, 325 ms**. Bits on the line **1400 bit, 25 kbit, 2.5 Mbit**.

> [!question]- 10. Why can only one person talk on a walkie-talkie, and which principle is that? Two simplex systems, two full-duplex systems, with a pro and a con of each.
> **A single channel → half-duplex.** Simplex: radio, TV (pager, GPS…); pro: one channel / less cabling; con: one direction only. Full-duplex: phone, twisted-pair Ethernet; pro: both directions at once; con: several channels / more cabling.

> [!question]- 11. Topologies: which can split into two working parts, which have a single point of failure or a bottleneck, which fail completely on one cable failure, which have no central component, and what do WLAN (with and without AP), GSM and modern Ethernet use?
> See the table in §2: split → mesh, tree, bus · SPOF → bus, ring, star, cellular · bottleneck → star, tree, cellular · total failure → ring, bus · no centre → bus, ring, mesh · WLAN without AP → mesh, with AP → cellular · GSM → cellular · Ethernet → star.

> [!question]- 12. Layer 0 / layer 8? YouTube via broadcast? Which of DNS, WiFi, QUIC, ARP, Ethernet, HTTP are not IETF standards, and why?
> Layer 0 = **the wire**, layer 8 = **the user**. Broadcast for YouTube: **no**, a huge amount of unnecessary traffic. **WiFi and Ethernet** are not IETF (IEEE, physical/link layer); the IETF works "above the wire and below the application".

> [!question]- 13. Name the 7 OSI layers with the task, PDU and a device for each; map them to TCP/IP.
> 1 physical (bits; repeater, hub) · 2 data link (frames, MAC, error detection, media access; bridge, switch, AP) · 3 network (packets, IP, routing; router) · 4 transport (segments, ports, TCP/UDP) · 5 session (dialogues, checkpointing, auth) · 6 presentation (format, compression, encryption) · 7 application (HTTP, DNS…). TCP/IP: link (1–2), internet (3), transport (4), application (5–7).

## ✅ Can I…?
- [ ] name the three components, server / client / peer, protocol (syntax vs. semantics), and the purposes of networks
- [ ] place PAN / LAN / MAN / WAN with range and technology
- [ ] define the 4 cast schemes with analogies, and connection-oriented vs. connectionless
- [ ] give simplex / half / full duplex with examples, pros and cons
- [ ] define bandwidth / throughput / goodput / latency, and compute **latency** and the **bandwidth-delay product** with correct units
- [ ] fill in the **topology table** and name today's topologies
- [ ] explain reference models; list the TCP/IP and **OSI layers** with tasks, PDUs, devices and protocols
- [ ] tell the key history dates and why openness mattered

## 🔗 Sources
Script: `WS2627/CompNet/Lect/compnet-ws26-02.pdf` (+ 01 "About") · Sheets 0 and 1 · Solutions: `compnet-ws26-exercise-02.pdf` · Next: [[CN 02 Physical Layer]] · [[CN Formula Sheet]] · Plan: [[00 CompNet Plan]]
