---
title: Basics (explained from zero)
aliases:
  - CN 01 Clueless
course: Computer Networks
code: CN 01
type: clueless
companion-to: "[[CN 01 Basics]]"
assumes: nothing (first note of the course)
up: "[[00 CompNet Plan]]"
prev:
next: "[[CN 02 Physical Layer - Clueless]]"
tags:
  - cn
  - clueless
---

# CN 01 — Basics, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[CN 01 Basics]] · **Assumes:** nothing at all. This is where the course starts.
> 1. Read **[[#0. Before you start seven ideas everything else rests on|§0]]** first. It gives you the handful of everyday ideas (bits, big numbers, rates) that everything else is built on.
> 2. Then go section by section. The section numbers here are **the same as in the original**, so after each section here, the same section there should read easily.
> 3. Unknown word or abbreviation in the original? It's in the **📖 Mini-dictionary** at the bottom.
>
> Next: [[CN 02 Physical Layer - Clueless]]

---

## 0. Before you start: seven ideas everything else rests on

### 0.1 Bits: the only thing a computer understands
- Inside a computer, everything is stored and sent as a long row of tiny on/off signals. We write "on" as **1** and "off" as **0**.
- One single 0-or-1 is a **bit** (short for *binary digit*; "binary" = "two possible values").
- Text, photos, songs, videos: all of them are turned into long rows of bits before a computer can store or send them.

### 0.2 How many things can a group of bits tell apart?
- 1 bit has 2 values (0, 1), so it can tell **2** things apart (yes / no).
- 2 bits: 00, 01, 10, 11 → **4** things. 3 bits → **8** things. Every extra bit **doubles** the count.
- Rule: $n$ bits can tell apart $2^n$ things. ($2^n$ = "2 multiplied by itself $n$ times": $2^3 = 2 \times 2 \times 2 = 8$.)
- Turned around: to tell apart **4096** different things you need **12 bits**, because $2^{12} = 4096$. You'll use exactly this in the semaphore example ([[#1.9 Bandwidth, throughput, goodput, latency (the most important section)|§1.9]]).

### 0.3 Bytes: bits in packs of eight
- **8 bits = 1 byte.** One byte holds one letter of text.
- Small **b** = bit, capital **B** = byte. "10 Mb" and "10 MB" differ by a factor of 8.
- Bytes → bits: **× 8**. Bits → bytes: **÷ 8**.

### 0.4 Big numbers: powers of ten and the prefixes k, M, G, T, P
- $10^3 = 10 \times 10 \times 10 = 1000$. The small raised number (the *exponent*) counts the zeros: $10^6$ = 1 000 000 (a million), $10^9$ = a billion.
- $5 \cdot 10^9$ means $5 \times 1\,000\,000\,000$ = 5 billion. The dot $\cdot$ just means "times".
- Prefixes are short names for these powers:

| Prefix | Name | Decimal value | Binary cousin | Binary value |
|---|---|---|---|---|
| k | kilo | $10^3$ = 1000 | Ki (kibi) | $2^{10}$ = 1024 |
| M | mega | $10^6$ | Mi (mebi) | $2^{20}$ = 1 048 576 |
| G | giga | $10^9$ | Gi (gibi) | $2^{30}$ |
| T | tera | $10^{12}$ | Ti (tebi) | $2^{40}$ |
| P | peta | $10^{15}$ | Pi (pebi) | $2^{50}$ |

- **Why two versions?** Computers count in powers of 2, so $2^{10} = 1024$ is the "computer thousand". Disk makers sell with the decimal version (the numbers look bigger); operating systems often show the binary one. That's why a "1 TB" disk shows up as about 0.91 "TB" on a PC. The gap grows with each step: 1 PiB is about 12.6 % more than 1 PB.

### 0.5 Rates, and the formula you'll use all the time
- A **rate** is "how much per second". Data rates are counted in **bits per second**: **bit/s**, also written **bps**.
- $1\,\text{Mbit/s}$ = $1\,\text{Mbps}$ = one million bits every second. In data rates, k/M/G are **always decimal**.
- A tap gives 2 litres per minute; a 10-litre bucket takes $10 \div 2 = 5$ minutes. Data works exactly the same way:
$$\text{time} = \frac{\text{amount of data}}{\text{rate}}$$
- A car at 100 km/h needs $300 \div 100 = 3$ h for 300 km:
$$\text{time} = \frac{\text{distance}}{\text{speed}}$$
These two "time = amount ÷ speed" formulas are almost all of the math in this note.

### 0.6 Small units of time
- **ms** = millisecond = $\frac{1}{1000}$ s = 0.001 s. **µs** = microsecond = 0.000 001 s.
- 1 min = 60 s · 1 h = 3600 s · 1 day = 86 400 s · 1 year ≈ 31 536 000 s.

### 0.7 How to read the original's symbols and boxes

| You see | Read it as |
|---|---|
| $\geq$ | "at least" ($\geq 2$ = two or more) |
| $\neq$ | "is not equal to" |
| $\approx$ | "is approximately" |
| $\times$ or $\cdot$ | "times" |
| $\dfrac{a}{b}$ | $a$ divided by $b$ |
| → | "so / leads to" |
| `[!definition]` box | a definition to learn in exactly those words |
| `[!example]-` box | a worked example, folded: click it to open |
| `[!warning]` box | a common trap |
| `[!question]-` box | a practice question; click to see the answer |
| the lines between `---` at the very top | file info: **course**, **lecture** number, **source** = the professor's slide file (the "script"), **sheet** = the exercise sheet (homework) for this lecture |

- "WS26/27" = winter semester 2026/27. "Script 01, 02…" = the professor's numbered lecture documents.

---

## The two opening boxes, in plain words
The original opens with **"The big picture"** and **"Exam focus"**. They pack the whole note into jargon; every term is explained below. In plain words:
- **Big picture:** a network needs (a) at least two computers that offer or use services, (b) something that carries the signal, and (c) agreed rules. Networks are then described by their size, by who receives a message, by whether a "call" is set up first, by which directions data can flow, by speed, and by the shape of the wiring. To describe *all* networks in the same way, people use **layer models** ([[#3. Reference models splitting the work into layers|§3]]).
- **Exam focus:** the exam wants you to *explain in your own words*, *pick a suitable solution*, *find the problems in a given solution*, and *justify your answer*. The most common calculations are delay ("latency") and transfer time, which makes [[#1.9 Bandwidth, throughput, goodput, latency (the most important section)|§1.9]] the most important section here.

---

## 1. Components and terms

### What a network needs (the three components)
Think of a phone conversation. It needs:
1. **At least two people with something to say or offer.** In networks: **at least two computers running network services**. Any computer attached to a network is a **host** (laptop, phone, printer, a big machine in a data centre). A **network service** is a program that offers something over the network: a website, email, file storage, a printer accepting print jobs.
2. **Something that carries the voice** (air, a phone line). In networks: the **transmission medium**, which is a cable, a glass fibre, or radio waves through the air ("none for wireless" = no cable at all).
3. **Shared rules**: the same language, who talks when, how to say hello and goodbye. In networks: **network protocols**.

### 1.1 Server, client, peer
- **Restaurant picture:** the kitchen **provides** food, the guest **uses** it.
  - A **server** is a program that **provides** a service (the website's program, waiting for visitors).
  - A **client** is a program that **uses (consumes)** a service (your web browser asking for a page).
- **Peer** = "equal". If every partner both provides and uses, like friends swapping files with each other, they are **peers**, and the setup is called **peer-to-peer (P2P)**.
- **Trap:** "server" and "client" are **roles of programs (software)**, not kinds of machines. Your laptop becomes a server as soon as it runs a program that offers something. And a powerful "server machine" still runs client programs, for example when it downloads its own updates.

### 1.2 Transmission media: the "road" for the data
**Guided (wired):** the signal is guided along a cable.
- **Copper** cable: data travels as **electrical impulses** (short bursts of electricity).
- **Fibre-optic** cable: hair-thin glass strands; data travels as **light impulses** (flashes of light).

**Wireless, directed:** aimed at one receiver, like a torch beam.
- **Radio** with aimed antennas: a directed WLAN link between two buildings, a satellite dish for satellite Internet.
- **Infrared**: invisible light, like a TV remote. **IrDA** is the old standard laptops and phones used for it.
- **Laser**: a **laser bridge** points a laser beam from one rooftop to another.

**Wireless, undirected:** spreads in all directions, like a light bulb.
- Mostly **radio**: **WLAN** (wireless LAN = Wi-Fi), **cellular** networks (mobile phone networks: **GSM** = the 2G phone standard, **LTE** = 4G), and **broadcasting** (TV and radio stations; *terrestrial* = from towers on the ground, *satellite* = from space).
- Or **sonar**: sound waves, used underwater.

So **LTE uses an unguided (wireless) medium: radio waves through the air.**

### 1.3 Protocols: the rulebook
A **protocol** is the **set of all agreements made in advance** between partners. Compare a phone call:

| Protocol rule | Phone-call version |
|---|---|
| **connection establishment and termination** | "Hello, it's Anna" … "Bye!" |
| **synchronization** of sender and receiver | both keep the same rhythm, like two people clapping to one beat, so the listener knows where one signal ends and the next starts |
| **detecting and handling transmission errors** | "Sorry, the line was bad, can you repeat that?" |
| **valid messages (vocabulary)** | the words both of you know |
| **format and encoding** of messages | a letter always goes: address → greeting → text → signature |

Two words the original uses:
- **Syntax** = the **form** of a valid message (its grammar, its layout).
- **Semantics** = the **meaning** (what a message means, and what you must do when you get it).

Example: `GET /index.html` has correct syntax (a command word, a space, a file name); its semantics are "please send me the page index.html".

### 1.4 Why build networks at all?
- **Resource sharing:** give different tasks to different computers, so no single one becomes a **bottleneck** (the narrowest point that slows everything down, like the neck of a bottle).
- **Resource pooling:** combine the power of several machines so they act like one bigger machine.
- **Resource balancing:** keep spare copies, so that if one machine breaks another takes over. That's **"availability through redundancy"**: *redundancy* = having extra, duplicate parts; *availability* = the service is up and usable.

### 1.5 Size classes
Networks are named by how far they reach. "AN" always stands for "area network".

| Type | Stands for | Reach | Everyday picture | Technologies named in the original |
|---|---|---|---|---|
| **PAN / BAN** | Personal / Body Area Network | a few metres | your phone + earbuds + smartwatch | **USB** (the common plug-in cable), **FireWire** (an older cable standard for cameras and disks), WLAN, **Bluetooth** (short-range radio), IrDA |
| **LAN** | Local Area Network | a flat, a building, a campus: **500–1000 m** | the network at home or in an office | **Ethernet** (the standard for wired network cables), WLAN |
| **MAN** | Metropolitan Area Network | a city, **~100 km**; connects LANs | all buildings of a city's university linked together | **fibre** (*low attenuation* = the signal barely weakens with distance; and high rates), **WiMAX** (city-wide wireless internet, standard **IEEE 802.16**) |
| **WAN** | Wide Area Network | a country or continent, **~1000 km**; connects networks | links between cities and countries | Ethernet at 10 Gbit/s, **ATM** |

- **IEEE** (say "I-triple-E") is an engineering organisation that writes technical standards. Its network standards are numbered **802.something** (Ethernet = 802.3, Wi-Fi = 802.11).
- **ATM** here = *Asynchronous Transfer Mode*, an older long-distance telecom technology. Nothing to do with cash machines.

### 1.6 Cast schemes: who receives the message?
"Cast" as in "broadcast". The question is simply: **who receives** a message?

| Scheme | Who receives | Everyday picture |
|---|---|---|
| **Unicast** | **one-to-one**: exactly one host | calling one person by name. Others in the room may *overhear* it, but it's addressed to one |
| **Broadcast** | **one-to-all**: every host in the network | a loudspeaker announcement to the whole school |
| **Multicast** | **one-to-many**: everyone **in a group** | a message in a group chat: only members get it |
| **Anycast** | **one-to-any**: **one** (any) member of a group | calling a hotline: *some* free agent answers, you don't care which |

- Multicast and anycast **need the notion of a group**: someone must first define who belongs to it.

### 1.7 Connection-oriented vs. connectionless
- **Connection-oriented = a phone call.** You dial (**establishment**), talk (**data transfer**), hang up (**termination**): **3 phases**. During the call, both sides *remember* that a call is going on. That memory is called **state**, so this kind is **stateful**. A **virtual path** is set up: no wire is physically reserved for you, but all your data goes between the same two hosts as one ongoing "conversation".
- **Connectionless = sending postcards.** No setup; each card is handled on its own, and nobody keeps track of a "conversation": **stateless**.
- Typical uses:
  - **TCP** (*Transmission Control Protocol*): connection-oriented and **reliable**. It checks that everything arrives, complete and in the right order, and re-sends what got lost. Used for web pages, email, files.
  - **UDP** (*User Datagram Protocol*) and **IP** (*Internet Protocol*): connectionless. No setup, no guarantee, but **low latency** (little delay). UDP is used for video calls and online games, where speed matters more than a perfect copy.

### 1.8 Direction (the original's word: "anisotropy")
"Anisotropy" is a fancy word for "behaving differently in different directions". Here it just means: **in which directions can data flow?**

| Mode | Road picture | Meaning | The original's examples, explained |
|---|---|---|---|
| **Simplex** | a one-way street | **only one side can send** | radio and TV (stations send, you only receive) · **pager** (an old pocket device that only *receives* short messages) · satellite TV · **GPS** (satellites send time signals; your phone only listens) · **radio clock** (a clock that sets itself from a time-signal transmitter) |
| **Half-duplex** | a one-lane bridge: both directions, but **taking turns** | both can send, **not at the same time** | **walkie-talkie** (press to talk, release to listen) · a fibre or **coax** cable (the round TV-antenna cable) with a single line · wireless on a single channel |
| **Full-duplex** | a two-lane road | **both directions at the same time** | **telephone** (both can talk at once) · **twisted-pair Ethernet** (a network cable with pairs of twisted copper wires, separate pairs for sending and for receiving) |

- A **channel** is one separate path for signals: one wire, or one radio frequency.
- **Pros and cons:** simplex needs only **one channel** (wireless) or **less cabling**, but information flows **one way only**. Full-duplex works **both ways at once**, but needs **several channels** or **more cabling**.
- **The walkie-talkie question:** only one person can talk because both share **one single channel** → **half-duplex**.

### 1.9 Bandwidth, throughput, goodput, latency (the most important section)

**The water-pipe picture.** Imagine the data as water in a pipe:

| Term | Pipe picture | Plain meaning |
|---|---|---|
| **Bandwidth** | the **width (diameter) of the pipe** | the **maximum** number of bits that **can** pass per second. It's the **upper bound**: you never get more |
| **Throughput** | the water that **really flows** | the rate you **actually achieve** (usually less: other users, disturbances, overhead) |
| **Goodput** | only the **useful** water | the rate of the data **you actually wanted**: the file itself, without the "packaging" and without re-sent pieces |
| **Latency** (delay) | how long one drop needs from the tap to the far end | the time a message needs **from one end of the network to the farthest other end** |

Two words from the goodput line:
- **Headers**: every piece of data sent over a network carries extra information in front of it, like an envelope with an address. The envelope costs bits but isn't your data.
- **Retransmissions**: pieces that got lost and were sent again. They count as throughput, not as goodput.

"$1\,\text{Gbit/s} = 10^9\,\text{bit/s}$" = one billion bits per second ([[#0.4 Big numbers powers of ten and the prefixes k, M, G, T, P|§0.4]]).

#### Latency = three delays added together
Picture a **parcel travelling through a chain of post offices**:
$$\text{Latency} = \text{propagation delay} + \text{transmission delay} + \text{waiting time}$$

**1. Propagation delay = travel time.** How long the signal needs to *travel* the distance. It's "time = distance ÷ speed" ([[#0.5 Rates, and the formula you'll use all the time|§0.5]]):
$$\text{Propagation delay} = \frac{\text{distance}}{\text{speed of light} \times \text{velocity factor}}$$
- Signals travel at (almost) the **speed of light**: $c = 299\,792\,458\,\text{m/s}$, about 300 000 km every second.
- Inside a cable they are slower. The **velocity factor** says *what fraction* of light speed you get: vacuum **1** (100 %), twisted-pair copper **0.6**, optical fibre **0.67**, coax **0.77**.
- Example: in fibre, $299\,792\,458 \times 0.67 \approx 200\,000\,000\,\text{m/s}$ = 200 000 km/s. That's why exercises often simply say "200 000 km/s".

**2. Transmission delay = "loading" time.** How long it takes to push **all** the bits of the message onto the line, one after another:
$$\text{Transmission delay} = \frac{\text{message size}}{\text{bandwidth}}$$
- Picture a long train entering a tunnel: the time from the front going in until the last carriage is inside. A longer train (bigger message) or a slower entry (smaller bandwidth) takes longer.
- Course rule: a message of **a single bit** has transmission delay **0**; we then count only its travel time.

**3. Waiting time = time spent waiting inside devices on the way.** Some devices (e.g. a **switch**, a box that connects several computers and passes data on) must **store the whole message first** before sending it on, in a **buffer** (a small temporary memory), like a post office that sorts each parcel before forwarding it. On **one direct cable** there's nothing in between, so the waiting time is **0**.

#### The bandwidth-delay product: how many bits are "on the wire" at once
$$\text{Bits on the line} = \text{bandwidth} \times \text{propagation delay}$$
- Motorway picture: if 10 cars enter per second and the drive takes 60 s, then about $10 \times 60 = 600$ cars are on the road at any moment.
- Same here: bits enter at "bandwidth" per second, and each bit stays "propagation delay" seconds on the way. The product is the **"volume of the line"**: how many bits fit "inside" the cable at once.
- Only the **propagation delay** counts here, because we only want what's travelling *on the wire*, not loading or waiting times.

#### The unit traps from the original's warning box
- **k, M, G in data rates are decimal**: 1 kbps = 1000 bit/s (not 1024).
- **Bytes ≠ bits**: file sizes are usually in bytes, line speeds in bits. Convert (× 8 or ÷ 8) **before** dividing.
- **PB vs. PiB**: $1\,\text{PB} = 10^{15}$ bytes (the manufacturers' way), $1\,\text{PiB} = 2^{50}$ bytes (the operating systems' way). The exercise sheet wants **both** answers.
- **62 stations → 61 forwarding steps**: like fence posts. Between 62 posts there are only 61 gaps. The last station receives the message and doesn't pass it on.

#### The four worked examples, step by step

**Example 1: the Prussian semaphore** (sheet 1, ex. 1)
*What it was:* in the 1830s–40s, Prussia sent messages from Berlin to Koblenz along a chain of **62 towers**, about **550 km** long. Each tower had a mast with **6 movable arms**, and each arm could point in **4 positions**. An operator watched the previous tower through a telescope and copied its arms. One complete arrangement of the arms is one **setting**.
1. **Information per setting.** Each of the 6 arms has 4 choices independently: $4 \times 4 \times 4 \times 4 \times 4 \times 4 = 4^6 = 4096$ different settings. Since $2^{12} = 4096$ ([[#0.2 How many things can a group of bits tell apart?|§0.2]]), one setting carries **12 bits**.
2. **Data rate.** A new setting every 10 s: $\dfrac{12\,\text{bit}}{10\,\text{s}} = 1.2\,\text{bit/s}$.
3. **Propagation.** Light crossing 550 km in total: $\dfrac{550\,000\,\text{m}}{299\,792\,458\,\text{m/s}} \approx 0.0018\,\text{s} = 1.8\,\text{ms}$. Practically nothing.
4. **Waiting.** Each tower needs 1 min (60 s) to read and copy a setting, and there are 61 forwarding steps (fence posts): $61 \times 60\,\text{s} = 3660\,\text{s}$.
5. **A 24-bit message.** Transmission $= \dfrac{24}{1.2} = 20\,\text{s}$ (2 settings of 10 s). Latency $= 0.0018 + 20 + 3660 \approx 3680\,\text{s}$. Since 3600 s = 1 h, that's **1 h 01 min 20 s**.
6. **A 512-bit message.** $\dfrac{512}{1.2} \approx 426.7\,\text{s}$ → latency $\approx 4086.7\,\text{s}$ = **1 h 08 min 07 s**.
7. **A new setting every 5 s.** $\dfrac{12}{5} = 2.4\,\text{bit/s}$: the **rate doubles**, so transmission takes half as long. 24 bits save 10 s; 512 bits save about 213 s.
8. **Forwarding takes 5 min instead of 1.** The **rate doesn't change** (the arms still change every 10 s), but every step now waits 4 min longer: $61 \times 4\,\text{min} = 244\,\text{min}$ = **4 h 04 min** more latency.
9. **Why only 4 positions per arm?** More positions would be **harder to tell apart** from far away. Rain or fog (**noise** = anything that disturbs a signal) would cause more misreadings, i.e. a higher **error probability**.

**Example 2: a Full-HD photo** (sheet 1, ex. 3)
- **Full HD** = a picture made of $1920 \times 1080$ tiny dots (**pixels**) = 2 073 600 pixels.
- **True colour** = each pixel stores its red, green and blue with 1 byte each = **3 bytes** per pixel.
- Size: $2\,073\,600 \times 3 = 6\,220\,800\,\text{B}$, times 8 = **49 766 400 bits**.
- Time = size ÷ rate ([[#0.5 Rates, and the formula you'll use all the time|§0.5]]). At **56 kbps** (an old dial-up modem, 56 000 bit/s): $49\,766\,400 \div 56\,000 \approx 888.7\,\text{s} \approx$ **14 min 49 s**. The same division with 16 Mbps, 100 Mbps and 1 Gbps gives the rest of the table.
- **"Compressed by 85 %"**: *compression* stores the same picture with fewer bits. "By 85 %" means 85 % is **removed**, so **15 % remains**: $49\,766\,400 \times 0.15 = 7\,464\,960$ bits. Then divide by each rate again.

**Example 3: storing and sending 15 petabytes** (sheet 1, ex. 4)
- $15\,\text{PB} = 15 \cdot 10^{15}$ bytes; $15\,\text{PiB} = 15 \cdot 2^{50}$ bytes (about 12.6 % more).
- **A stack of CDs.** A CD holds $600 \cdot 10^6$ bytes and is 1.2 mm thick. Number of CDs $= \dfrac{15 \cdot 10^{15}}{600 \cdot 10^{6}} = 25\,000\,000$. Height $= 25\,000\,000 \times 1.2\,\text{mm} = 30\,000\,000\,\text{mm}$ = **30 km**. (For PiB you get 28 147 497.7 CDs, rounded **up** to 28 147 498, because a partly filled CD is still a whole CD.)
- **A stack of hard disks (HDDs)** of $2 \cdot 10^{12}$ bytes (2 TB) and 2.5 cm each: 7500 disks → **187.5 m**.
- **Sending it.** First turn the line speed into bytes: $40\,\text{Gbit/s} \div 8 = 5 \cdot 10^9\,\text{B/s}$. Time $= \dfrac{15 \cdot 10^{15}}{5 \cdot 10^9} = 3 \cdot 10^6\,\text{s}$; divided by 86 400 s per day = **34.7 days**. At 100 Mbit/s (= $12.5 \cdot 10^6$ B/s): $1.2 \cdot 10^9$ s ≈ **38 years**.
- **Lesson:** for really huge data, both storing and sending are hard.

**Example 4: an MP3 sent 5000 km** (sheet 1, ex. 6)
- **MP3** = a compressed music file; here $30 \cdot 10^6$ bits. Distance 5000 km = $5 \cdot 10^6$ m. Signal speed 200 000 km/s = $2 \cdot 10^8$ m/s.
- Propagation $= \dfrac{5 \cdot 10^6}{2 \cdot 10^8} = 0.025\,\text{s} = 25\,\text{ms}$. Waiting = 0 (one direct line).
- At **56 kbps**: transmission $= \dfrac{30 \cdot 10^6}{56 \cdot 10^3} \approx 535.714\,\text{s}$ → latency $\approx 535.739$ s ≈ 8 min 56 s. Bits on the line $= 56\,000 \times 0.025 = 1400$.
- At **100 Mbps**: transmission only 0.3 s → latency 0.325 s = 325 ms. Bits on the line $= 10^8 \times 0.025 = 2.5$ million.
- **"At high rates the propagation delay starts to dominate"**: the faster the line, the shorter the loading time, so the fixed 25 ms of travel becomes a bigger and bigger share of the total. A faster line can't beat the speed of light.

---

## 2. Topologies: the shape of the network
- **Topology** = the pattern in which devices are connected, like a map of the roads between towns. It strongly affects **reliability** (what still works when something breaks). Big networks often **mix** several shapes.
- **Physical topology** = how the cables actually run. **Logical topology** = the path the data actually takes. They can differ: in **Token Ring**, each computer has a cable to one central box (physically a star), but inside the box the data is handed from computer to computer in a circle (logically a ring).

Words you need for the table:
- **Node** = any device in the network (computer, printer, switch).
- **Single point of failure (SPOF)** = one part whose breakdown takes everything down.
- **Bottleneck** = a point all traffic must squeeze through, so it limits the speed.
- **Collision** = two devices send on a shared medium at the same moment, and their signals mix into garbage.

| Topology | Everyday picture | How it works, and what the original's points mean |
|---|---|---|
| **Bus** | one corridor that every room opens onto | all devices hang on **one shared cable**, with no powered boxes in between ("no active components"). **Cheap**, and a dead computer doesn't matter. But the **cable is the single point of failure**, and **only one device may talk at a time**, otherwise collisions; so a rule must decide who talks (**bus arbitration**). Examples: the first Ethernet (**10BASE2 / 10BASE5**: "10" = 10 Mbit/s; nicknamed *thin* and *thick* Ethernet after their coax cables), **CAN** (connects the control units inside a car), **I²C** and **SPI** (connect chips on a circuit board) |
| **Ring** | children in a circle passing a note | each node is wired to the next one; data goes around until it reaches the addressee. **Every node is a repeater** (it receives the signal and sends it on at full strength), so rings can be large (Token Ring: up to 800 m). But **one broken link → the whole ring fails**. Examples: **Token Ring** (IBM, 4–16 Mbps), **FDDI** (a ring over fibre, 100–1000 Mbps), **Profinet** (factory networks) |
| **Star** | an airline hub: every flight goes through the central airport | every node has its own cable to a **central box**: a **hub** (a simple box that copies everything to everyone) or a **switch** (a smarter box that sends data only out of the right socket). **Easy to extend** (plug in another cable), **stable**, a dead node doesn't matter. But if the **centre fails, everything fails** (unless you add a backup centre = make it *redundant*). Examples: **modern Ethernet**, Token Ring (physically), **Fibre Channel** (connects storage systems in data centres), **InfiniBand** (super-fast network inside supercomputers) |
| **Mesh** | a road map with many routes between cities | each node is linked to one or more others; **fully meshed** = everyone directly to everyone. **Failure-safe**: data is sent around a broken link. The price: lots of **cabling** and **energy**, and it's **complicated to find the best path**. Examples: the **links between routers** (the backbone of the Internet), **ad-hoc WLAN** (devices talking directly to each other, without a central Wi-Fi box) |
| **Tree** | a family tree or a company org chart | a **root** at the top, branches down to **leaves** = **stars connected in levels**. A dead leaf doesn't matter, and it's expandable. But a dead node in the middle **cuts off everything below it**, and **the root can become a bottleneck** (traffic between branches passes through it). Example: switches linked through their **uplink ports** (the socket that connects a switch "upwards" to the next switch) |
| **Cellular** | a radio tower and the area it covers | wireless. A **cell** = the area in which devices can reach the central antenna, the **base station**. A dead phone doesn't matter. But the size depends on how many base stations there are and where, and **only one device may send at a time**, so it needs **CSMA/CA** (a "listen before you talk, and avoid talking at the same time" rule, explained in CN 04). Examples: **WLAN with an access point** (the Wi-Fi box), **GSM** mobile networks |

**What's used today:** wired networks = Ethernet cables to **switches** (a star); several switches linked without loops = a **tree**; wireless = **cellular**; **mesh** between routers and in ad-hoc wireless networks. **Bus and ring are no longer built**: 10BASE2/5 have been outdated since the 1990s, and IBM sold its Token Ring business in 2004.

**The topology table from the sheet, with the reasoning:**
- *A cable failure can split the network into two working parts* → **mesh, tree, bus**: cut one link and you can end up with two separate halves that each still work inside.
- *Contains a single point of failure* → **bus** (the shared cable), **ring** (the ring cable), **star** (the centre), **cellular** (the base station).
- *Contains a performance bottleneck* → **star** (centre), **tree** (root), **cellular** (base station): all traffic passes one point.
- *WLAN without an access point* → **mesh**; *with an access point* → **cellular**; *GSM* → **cellular**.
- *One cable failure → total failure* → **ring, bus**. Bus shows up in this row *and* in the "split" row: the official answers count both things that can happen when the shared cable is cut.
- *No central component* → **bus, ring, mesh**.
- *Modern Ethernet* → **star** · *thin / thick Ethernet* → **bus** · *Token Ring* → logically **ring**, physically **star**.

---

## 3. Reference models: splitting the work into layers

### The idea
Sending data is a big job, so it's split into **layers**, like the departments of a company. Each layer does **one part of the job** and only deals with the layer directly above and below it, through an **interface** (an agreed hand-over point).

**The philosopher–translator–secretary picture** (the original's analogy):
- Two philosophers in different countries want to discuss an idea, but they don't share a language.
- Each hands their thoughts to **their own translator**, who translates into a language both translators know.
- Each translator hands the text to **their own secretary**, who sends it (letter, fax, email).
- On the other side it goes back up: the secretary receives it, the translator translates it back, the philosopher reads it.
- Each philosopher *feels* they are talking directly to the other: that's "**virtual**" communication on the same level. In reality the message goes **down** one side and **up** the other.
- You could swap a translator or send by email instead of fax, and the philosophers wouldn't notice. That's why layers are **self-contained**: **one protocol can be replaced without affecting the rest**. (You switch from Wi-Fi to a cable, and your browser doesn't care.)

### Headers, trailers, encapsulation
- Each layer adds its own **header**: control information put *in front of* the data, like writing on an envelope. Some also add a **trailer**: information put *at the end*.
- **Encapsulation** = each layer puts the whole package it got from the layer above **inside its own envelope**. An envelope in an envelope in an envelope.
- The receiver opens the envelopes in reverse order, and **each layer reads only the header written by its partner layer** on the sending side.
- Each layer has **its own protocols**; they define the syntax and semantics ([[#1.3 Protocols the rulebook|§1.3]]) of that layer's header.

### 3.1 The TCP/IP model (also called the DoD model)
- **DoD** = the US **Department of Defense**. It developed this model from **1970** in the **ARPANET** project (the first big computer network, the ancestor of the Internet). It's written down in **RFC 1122**. An **RFC** (*Request for Comments*) is the name of the official documents that define Internet standards.
- **4 layers.** For each layer the model only says **what** it must achieve. **How** is left to protocols, so there are many protocols per layer.

| # | Layer | Its job in plain words | The original's protocols, explained |
|---|---|---|---|
| 4 | **Application** | the actual services people use | **HTTP** (web pages) · **FTP** (file transfer) · **SMTP** (sending email) · **POP3** (fetching email from the mail server) · **DNS** (turns names like `example.com` into numeric addresses, like a phone book) · **SSH** (secure remote control of another computer) · **Telnet** (the old, unencrypted version of that) |
| 3 | **Transport** | delivers data to the **right program** on the target computer, either reliably (TCP) or quickly (UDP) | **TCP, UDP** ([[#1.7 Connection-oriented vs. connectionless\|§1.7]]) |
| 2 | **Internet** | gets data across **many networks** to the right computer, using IP addresses (like postal addresses) | **IPv4, IPv6** (versions 4 and 6 of the Internet Protocol) · **IPX** (an old competitor) |
| 1 | **Link** | gets data across **one** local link: one cable, one Wi-Fi network | **Ethernet** (wired) · **WLAN** (Wi-Fi) · **ATM** · **FDDI** · **PPP** (*Point-to-Point Protocol*, for a direct line between two devices, e.g. old dial-up) · **Token Ring** |

- **Encapsulation in action:** your browser's request (application) gets a TCP header (transport), then an IP header (internet), then an Ethernet header *and* trailer (link), and then leaves as bits. The receiver unwraps it in reverse.

### 3.2 The ISO/OSI model
- **ISO** = *International Organization for Standardization*; **OSI** = *Open Systems Interconnection*. Developed from **1979**, standardized in **1983**, **7 layers**.
- "Compared with the **hybrid model**": textbooks often teach a 5-layer mixture (physical, data link, network, transport, application). OSI has two extra layers, **session** and **presentation**, between transport and application.
- Three central words:
  - **Service** = **what** a layer does for the layer above ("deliver this to address X").
  - **Interface** = **how** the layer above asks for that service (the hand-over point).
  - **Protocol** = **how** the layer actually does the job (the rules it follows with its partner layer on the other side).
- **PDU** (*Protocol Data Unit*) = the name of the "package" on each layer. Each layer has its own name for it.

The 7 layers, bottom to top:

| # | Layer | Job in plain words | The original's words, explained |
|---|---|---|---|
| 1 | **Physical** | turn 0s and 1s into signals on the wire (or radio) and back. PDU: **bit** | **modulate** = turn bits into a signal (a wave) at the sender; **demodulate** = turn the signal back into bits at the receiver; **encoding** = the scheme for how bits look as signals (CN 02); **duplex** = [[#1.8 Direction (the original's word "anisotropy")\|§1.8]]. Devices: **repeater** (amplifies a weak signal and sends it on) and **hub** (a *multiport repeater*: a repeater with many sockets). They understand nothing about the data; they only copy signals |
| 2 | **Data link** | deliver packages **without errors** between devices **on the same physical network**. PDU: **frame** | **checksum** (a short number computed from the data, so the receiver can spot damage) · **media access** (rules for who may use a shared cable or radio channel right now: **CSMA/CD** for old wired Ethernet, **CSMA/CA** for Wi-Fi; CN 04) · **MAC address** (the fixed hardware address of a network card, like a serial number). It packs packets into frames and finds where each frame starts and ends in the stream of bits. Devices: **bridge**, **layer-2 switch**, **WLAN AP** (access point), **modem** (*MOdulator-DEModulator*) |
| 3 | **Network** | forward packages **between different networks** (**internetworking**) until they reach the target. PDU: **packet** | **logical address** = the **IP address**: handed out by the network and changes when you move, like a postal address (unlike the MAC address, which stays with the device). Each packet is routed on its own (**connectionless**). Devices: **router** (picks the next network to send a packet to), **layer-3 switch** |
| 4 | **Transport** | carry data **between programs** on the two end devices. **End-to-end** = from the first sender to the final receiver, ignoring the stations in between. PDU: **segment** | **port numbers** identify the program on a computer, like flat numbers in a building (the IP address is the building). **UDP** = connectionless, **TCP** = connection-oriented ([[#1.7 Connection-oriented vs. connectionless\|§1.7]]) |
| 5 | **Session** | manage the **dialogue** (the "conversation") between two programs | **checkpointing / recovery** = save progress points so a broken session can resume from the last one · **authentication** = checking who you are (login) · **authorization** = checking what you're allowed to do. Protocols: **H.245** (control messages in video calls), **L2TP** (builds "tunnels" for VPNs), **PAP** (a simple password login), **SOCKS** (passes connections through a middleman, a *proxy*); used for **RPC** (*Remote Procedure Call*: a program runs a function on another computer as if it were local) |
| 6 | **Presentation** | agree on the **format** of the data | **character sets** like **ASCII** (a table giving every letter a number, e.g. "A" = 65), records and data types, **compression** (make it smaller), **encryption** (scramble it so only the receiver can read it). In practice usually **part of the application** |
| 7 | **Application** | the protocols that programs (browser, mail program) use directly; carries the actual **payload** (the useful content). PDU: **data** | HTTP, FTP, SMTP, POP3, DNS, SSH, Telnet ([[#3.1 The TCP/IP model (also called the DoD model)\|§3.1]]) |

- **OSI → TCP/IP:** OSI 5, 6, 7 → application · 4 → transport · 3 → internet · 1 and 2 → link.
- **"TCP/IP is the de facto standard"**: *de facto* = "in practice". Everyone actually uses TCP/IP, even though OSI is the official ISO standard.
- "Many applications need **no dedicated session-layer protocol**": in real life, programs handle their own "conversation" and formats, so layers 5 and 6 often don't exist as separate protocols.
- **Memory trick, bottom to top:** **P**lease **D**o **N**ot **T**hrow **S**ausage **P**izza **A**way = Physical, Data link, Network, Transport, Session, Presentation, Application.
- **The jokes:** "layer 0" = the wire itself; "layer 8" = the **user**. A "layer-8 problem" means the user made the mistake.

---

## 4. Historical background, decoded

| Year | What happened, in plain words |
|---|---|
| 1957 | The Soviet Union launches **Sputnik**, the first satellite. The US answers by creating **ARPA** (*Advanced Research Projects Agency*) inside the Department of Defense. (The script dates it 1957, the Sputnik year; ARPA formally started in early 1958. Use the script's year in the exam.) |
| 1962 | **Licklider** and **Taylor** (US researchers) imagine connected computers as a way to pool researchers' knowledge: a "critical mass of intellectual resources" |
| 1967 | The ARPANET plan is published. **Vinton Cerf** and **Bob Kahn** are the names to know; they're called the "fathers of the Internet" |
| 1969 | The **first RFC** is written and the first network runs: rented 50 kbit/s phone lines, plus **IMPs** (*Interface Message Processors*, the first routers) built by the company **BBN** |
| 1972 | First public demo, using **NCP** (*Network Control Program*, ARPANET's protocol before TCP/IP): remote login, file transfer, email |
| 1974 | Cerf and Kahn write down **TCP/IP** |
| 1982 | Switch to **IPv4** |
| from 1983 | TCP/IP spreads with **Berkeley UNIX 4.2 BSD**, an operating system from the University of California, Berkeley, whose **source code** (the program text) was public |
| 1986 | The **IETF** (*Internet Engineering Task Force*) is founded: an open group, anyone can join, that writes Internet standards |
| 1989 | **RIPE** is founded: the European body that coordinates IP addresses |
| 1990 | **Tim Berners-Lee** and **Robert Cailliau** propose the **WWW** (*World Wide Web*) at **CERN**, the physics lab in Geneva. The **Internet** is the network; the **Web** (websites) is one service running on top of it |
| 1995 | **IPv6** is specified |
| 1996–2008 | search engines (**Google**) · the **dot-com boom** (an investment bubble in Internet companies around 1998–2000) · **Web 2.0** (users create the content: blogs, social media) · **iPhone and Android** (smartphones) · **IoT** (*Internet of Things*: everyday objects like fridges and sensors going online) |

- **Growth:** the Internet is made of about **120 000 autonomous systems**. An **autonomous system (AS)** is a network run by one organisation (an Internet provider, a university, a big company) that decides for itself how traffic is routed inside it. Their number has doubled since 2015, mostly through new small networks at the **edge**, while the big **core** networks stay stable. Traffic grows about 20 % a year; in 2026 about ¾ of the world's people are online.
- **The biggest success factor: freedom and openness.** **Open standards** (anyone may read and use them) and **open source** (program code anyone may read and change). These support diversity, security, sustainability, privacy and **digital sovereignty** (a country or a person keeping control over their own digital infrastructure).
- **IETF vs. IEEE:** the IETF works "**above the wire and below the application**": it doesn't make cables or radio technology, and it doesn't write the programs themselves; it writes the protocols in between (IP, TCP, and application protocols like HTTP). **Wi-Fi and Ethernet** are layer 1–2 technologies, so they're **IEEE** standards. **DNS**, **QUIC** (a newer, faster transport protocol used by modern browsers), **ARP** (finds the MAC address that belongs to an IP address; CN 05) and **HTTP** are IETF standards.

---

## 5. The lab section, decoded
These lines are commands for **Linux**, an operating system (like Windows or macOS), typed into a **terminal**: a window where you type commands instead of clicking.
- `sudo` = "do this as administrator". Many commands below need it.
- `sudo dhclient` = ask the network to **give this computer an address**. (**DHCP** is the service that hands out addresses automatically, like a hotel reception giving out room numbers; `dhclient` is the program that asks for one.)
- `ip -4 address show eno2` = show the **IPv4 address** (`-4`) of the network socket named `eno2`. The address is on the line starting with `inet`.
- **iperf3** measures **throughput** ([[#1.9 Bandwidth, throughput, goodput, latency (the most important section)|§1.9]]) between two computers. One runs as server, the other as client and sends data to it:
  - `iperf3 -s` = start the **server** (it waits for clients).
  - `iperf3 -c localhost -b 3M -t 10` = start a **client** (`-c`) that sends to `localhost` (= "this same computer"), aiming at a **bitrate** of 3 Mbit/s (`-b 3M`) for 10 seconds (`-t 10`).
  - `iperf3 -c <host> -n 10G` = send exactly 10 GB (`-n`) to the computer `<host>` (fill in its name or address).

Sheet 0, basic Linux commands:

| Command | What it does |
|---|---|
| `pwd` | **p**rint **w**orking **d**irectory: shows which folder you're in |
| `cd /` · `cd ~` | go to the top folder of the whole system · go to your home folder |
| `man` | opens the **man**ual (help page) of a command |
| `mkdir` · `touch` | make a folder · create an empty file |
| `ls -l` | list the files here, with details |
| `chmod -w` · `chmod +x` | take away write permission · make a file runnable (e**x**ecutable) |
| `cp` · `rm -r` | copy · delete a folder and everything inside it |
| `history > my1stday.txt` | save the list of commands you've typed into a file (`>` sends the output into a file) |
| `chmod +x script.sh && ./script.sh` | make the script runnable, **and then** (`&&`) run it |
| `sudo fdisk -l` · `lsblk` | list the disks and their sections (*partitions*) |
| `/proc/sys` · `sysctl -a` | the folder / the command that show the system's internal settings |
| `systemctl status` · `start` · `stop` | check, start or stop a background service |
| `apt search` · `apt install` | search for / install software (like an app store) |
| `dmesg` | show the system's internal log messages |
| `mount /dev/sdb1 /mnt` · `umount` | make the first section (`sdb1`) of a second disk readable under the folder `/mnt` · detach it again |

---

## ✍️ The practice questions, decoded
What each question in the original's Practice section is really asking, and where its answer comes from:
1. **"What is a computer network…?"** → [[#1. Components and terms|§1]]: computers connected so they can communicate and share. Objectives = [[#1.4 Why build networks at all?|§1.4]]. Components = the three things at the top of [[#1. Components and terms|§1]].
2. **"Bandwidth vs. throughput vs. goodput vs. latency?"** → the pipe table in [[#1.9 Bandwidth, throughput, goodput, latency (the most important section)|§1.9]].
3. **"What is a reference model?"** → [[#3. Reference models splitting the work into layers|§3]]: a technology-independent description in layers; each layer = one job, its own protocols and headers, interfaces to its neighbours, so it can be replaced on its own.
4. **Semaphore** → example 1 in [[#1.9 Bandwidth, throughput, goodput, latency (the most important section)|§1.9]].
5. **Media / LTE** → [[#1.2 Transmission media the "road" for the data|§1.2]].
6. **Full-HD image** → example 2.
7. **15 PB vs. 15 PiB** → example 3.
8. **Which cast scheme?** ([[#1.6 Cast schemes who receives the message?|§1.6]]) WhatsApp to one classmate = unicast · shouting to one friend in the yard = unicast (others overhear, but it's meant for one) · a ticket at the **CIT** service desk (the university's IT service) = anycast (any free staff member takes it) · fire-alarm siren = broadcast (everyone) · a Telegram group = multicast · a radio programme = multicast (only those tuned in) · an email to the Linux kernel **mailing list** = multicast (only the subscribers).
9. **MP3** → example 4.
10. **Walkie-talkie** → [[#1.8 Direction (the original's word "anisotropy")|§1.8]].
11. **Topologies** → the table at the end of [[#2. Topologies the shape of the network|§2]].
12. **"Layer 0 / layer 8"** → the jokes at the end of [[#3.2 The ISO/OSI model|§3.2]]. **"YouTube via broadcast?"** No: sending every video to *everyone* when only one person asked would flood the network with useless traffic. **"Which are not IETF?"** → end of [[#4. Historical background, decoded|§4]].
13. **OSI layers** → the table in [[#3.2 The ISO/OSI model|§3.2]].

## ✅ The "Can I…?" list, decoded
Each line of the original's checklist matches a section here: components and roles → [[#1. Components and terms|§1–1.4]] · size classes → [[#1.5 Size classes|§1.5]] · cast schemes and connections → [[#1.6 Cast schemes who receives the message?|§1.6–1.7]] · duplex → [[#1.8 Direction (the original's word "anisotropy")|§1.8]] · performance and calculations → [[#1.9 Bandwidth, throughput, goodput, latency (the most important section)|§1.9]] · topologies → [[#2. Topologies the shape of the network|§2]] · models and layers → [[#3. Reference models splitting the work into layers|§3]] · history → [[#4. Historical background, decoded|§4]].

---

## 📖 Mini-dictionary (every abbreviation and term in the original)

| Term | Plain meaning |
|---|---|
| Access point (AP) | the Wi-Fi box devices connect to |
| Anycast | message to any one member of a group |
| ARP | Address Resolution Protocol: finds the MAC address for an IP address |
| ARPA / ARPANET | US military research agency / the first big computer network (1969) |
| ASCII | table giving each character a number |
| ATM | Asynchronous Transfer Mode: old long-distance telecom technology |
| Attenuation | a signal getting weaker over distance |
| Autonomous system | a network run by one organisation, one building block of the Internet |
| Bandwidth | maximum possible data rate |
| BBN | the company that built the first ARPANET routers (IMPs) |
| Bit / byte | one 0 or 1 / 8 bits |
| Bluetooth | short-range radio for gadgets |
| bps, kbps, Mbps, Gbps | bits per second, × 1000, × 1 000 000, × 10⁹ |
| Bridge | layer-2 device joining two parts of a network |
| Broadcast | message to everyone |
| BSD | Berkeley Software Distribution, a UNIX version |
| Buffer | small temporary memory for data waiting to be sent on |
| CAN | Controller Area Network: the network inside a car |
| CERN | European physics lab, birthplace of the Web |
| Checksum | short number used to detect damaged data |
| Client | program that uses a service |
| Coax | coaxial cable: round cable like a TV-antenna cable |
| Collision | two senders at once on a shared medium |
| CSMA/CD, CSMA/CA | rules for sharing a medium: listen first, then detect / avoid collisions (CN 04) |
| DHCP / dhclient | automatic address handout / the program that asks for an address |
| DNS | Domain Name System: turns names into IP addresses |
| DoD | US Department of Defense |
| Encapsulation | each layer wraps the package from above in its own envelope |
| Ethernet | the standard for wired networks (IEEE 802.3) |
| FDDI | Fiber Distributed Data Interface: a ring network over fibre |
| Fibre Channel | network for storage systems in data centres |
| FireWire | older cable standard for cameras and disks |
| Frame | the package on layer 2 |
| FTP | File Transfer Protocol |
| GSM | 2G mobile phone standard |
| Goodput | rate of useful data only |
| H.245 | control protocol for video calls |
| Header / trailer | control info in front of / behind the data |
| Host | any computer in a network |
| HTTP | HyperText Transfer Protocol: the protocol of the Web |
| Hub | repeater with many sockets (layer 1) |
| I²C, SPI | small buses connecting chips on a circuit board |
| IEEE | organisation writing layer 1–2 standards (802.x) |
| IETF | open group writing Internet standards (RFCs) |
| IMP | Interface Message Processor: the first routers |
| InfiniBand | very fast network for supercomputers |
| IoT | Internet of Things |
| IP, IPv4, IPv6 | Internet Protocol, versions 4 and 6 |
| iperf3 | tool that measures throughput |
| IPX | old competitor of IP |
| IrDA | infrared data standard |
| ISO / OSI | the standards organisation / its 7-layer model |
| L2TP | Layer 2 Tunneling Protocol (VPN tunnels) |
| LAN, MAN, WAN, PAN, BAN | local, metropolitan, wide, personal, body area network |
| Latency | delay from one end to the other |
| LTE | 4G mobile standard |
| MAC address | fixed hardware address of a network card |
| Modem | modulator-demodulator: turns bits into signals and back |
| Multicast | message to all members of a group |
| NCP | ARPANET's first protocol |
| Node | any device in a network |
| PAP | Password Authentication Protocol |
| Payload | the useful content of a package |
| PB / PiB | $10^{15}$ / $2^{50}$ bytes |
| PDU | Protocol Data Unit: a layer's name for its package |
| Peer / P2P | equal partner / every partner both serves and uses |
| POP3 | Post Office Protocol 3: fetching email |
| Port number | number identifying a program on a computer |
| PPP | Point-to-Point Protocol |
| Profinet | factory network |
| Propagation delay | travel time of the signal |
| Protocol | the agreed rules of communication |
| Redundancy | duplicate parts for safety |
| Repeater | device that refreshes and re-sends a signal |
| RFC | Request for Comments: an Internet standard document |
| RIPE | European IP address registry |
| Router | layer-3 device forwarding packets between networks |
| RPC | Remote Procedure Call |
| Segment | the package on layer 4 |
| Semantics / syntax | meaning / form of messages |
| Server | program that provides a service |
| SMTP | Simple Mail Transfer Protocol: sending email |
| SOCKS | protocol for passing connections through a proxy |
| SPOF | single point of failure |
| SSH / Telnet | secure / old insecure remote login |
| Stateful / stateless | remembers the ongoing conversation / doesn't |
| Switch | box connecting devices, forwarding frames to the right socket |
| TCP | Transmission Control Protocol: reliable, connection-oriented |
| Throughput | data rate actually achieved |
| Token Ring | IBM's ring network |
| Topology (physical / logical) | shape of the wiring / of the data flow |
| Transmission delay | time to push all bits onto the line |
| UDP | User Datagram Protocol: fast, connectionless |
| Unicast | message to exactly one receiver |
| Velocity factor | fraction of light speed a signal reaches in a medium |
| Waiting time | time spent stored inside devices on the way |
| WiMAX | city-wide wireless internet (IEEE 802.16) |
| WLAN | wireless LAN = Wi-Fi |
| WWW | World Wide Web |

---
➡️ Now open [[CN 01 Basics]] and read it from the top. Next companion: [[CN 02 Physical Layer - Clueless]]
