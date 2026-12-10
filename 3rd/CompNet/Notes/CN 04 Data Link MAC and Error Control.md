---
title: 'Data Link Layer: Media Access Control (ALOHA, CSMA, CSMA/CA, MACA, Token, TDMA, FDMA, CDMA) and Error Control (Parity, CRC, Hamming)'
aliases:
  - CN 04
course: Computer Networks
code: CN 04
type: note
lecture: 5
source: WS2627/CompNet/Lect/compnet-ws26-05.pdf
sheet: '3, exercise 6 · 4, exercises 1–2 (checked 8 Dec 2026 against the official answers: sheet 3 in WS26 exercise session 06, sheet 4 in WS25 exercise session 08 (same sheet); all match except one detail in S4 1.6)'
status:
up: "[[00 CompNet Plan]]"
prev: "[[CN 03 Data Link Framing and Switching]]"
next: "[[CN 05 Network Layer IP]]"
clueless: "[[CN 04 Data Link MAC and Error Control - Clueless]]"
cards:
  - "[[CN-04 MAC and Error Control]]"
tags:
  - cn
  - note
---

# CN 04 — Data Link Layer: Media Access Control and Error Control

> [!nav] ↑ [[00 CompNet Plan|Plan]] · ← [[CN 03 Data Link Framing and Switching|CN 03]] · → [[CN 05 Network Layer IP|CN 05]] · 🐣 [[CN 04 Data Link MAC and Error Control - Clueless|Clueless version]] · 🃏 [[CN-04 MAC and Error Control|Cards CN-04]]

> [!abstract] The big picture
> **Media access control (MAC):** when several NICs share one medium, two sending at once = a **collision**. Two families of rules:
> - **Contention-based**: stations **compete**, collisions happen and are handled. ALOHA → CSMA → CSMA/CA → MACA.
> - **Contention-free**: access is **allocated in advance**, no collisions. Token passing, TDMA, FDMA, CDMA.
>
> **Error control:** the physical layer flips bits (noise, crosstalk…). The data link layer adds **redundancy** so the receiver can **detect** errors (parity, **CRC**) or even **correct** them (**Hamming code**, FEC). How much it can do depends on the **Hamming distance**.

> [!info] Exam focus
> - ==Contention-based vs. contention-free==: properties and when each performs well.
> - ==ALOHA== vs. ==slotted ALOHA== (max. throughput **$\approx 18\,\%$ vs. $\approx 37\,\%$==); ==$p$-persistent vs. non-persistent CSMA**; effect of $p$.
> - ==CSMA/CA== step by step (==DIFS, SIFS, ACK, backoff==) and ==MACA== (==RTS/CTS, NAV==), with advantages and drawbacks; why WLAN can't use collision *detection*.
> - ==Hamming distance==: detect $k$ errors needs **$d = k + 1$**, correct $k$ errors needs **$d = 2k + 1$**.
> - ==Parity== (even/odd, 1-D and 2-D) and ==CRC long division with XOR==: compute the checksum and verify a received frame.
> - The script's closing questions and sheet 3, ex. 6 (in ✍️ Practice below).

---

## 1. Why media access control?
- If **several NICs share a medium**, access must be **coordinated**, otherwise **collisions** (simultaneous transmissions) destroy frames.

| | **Contention-based** | **Contention-free** |
|---|---|---|
| Access | participants **compete** for the medium | access is **allocated in advance** |
| Collisions | **possible**, must be handled | **completely avoided** |
| Behaviour | **non-deterministic** | **deterministic** |
| Performs well for | **low to medium utilization** and **bursty traffic** | **high utilization**; can **guarantee fair use** of capacity |
| Examples | ALOHA, CSMA, CSMA/CD (Ethernet), CSMA/CA (WLAN), MACA | token passing, TDMA, FDMA, CDMA |

> [!tip] Why "contention-based works well at low load"
> At low load a station usually finds the medium free and sends **immediately**. A contention-free scheme would make it **wait for its slot or the token** even when nobody else wants to send. At high load the picture flips: contention-based wastes time in collisions, contention-free uses every slot.

---

## 2. Contention-based protocols

### 2.1 ALOHA (Additive Links On-line Hawaii Area)
- **No central control, no coordination.** Stations **send whenever they want**.
- Collisions may occur · **no fairness** · **very simple, no requirements**.

**Slotted ALOHA:**
- Packets of **fixed length** sent only at the **start of fixed time slots**.
- Requires a **common time base** (synchronization).
- Only **complete collisions** can occur (two frames in the same slot), no partial overlaps.
- **Improved throughput**, but **increased delay** (wait for the next slot). Still **no fairness**. Used in the **first GSM** networks.

> [!definition] Performance (queuing-theory result)
> With **1 attempted transmission per packet time**, throughput peaks at:
> - **pure ALOHA $\approx 18\,\%$** (exactly $\frac{1}{2e} \approx 18.4\,\%$);
> - **slotted ALOHA $\approx 37\,\%$** (exactly $\frac{1}{e} \approx 36.8\,\%$) of the channel capacity.
>
> Why slotted is twice as good: in pure ALOHA a frame is hit by any frame starting up to **one frame time before or after** it (vulnerable period **$2T$**); with slots only frames in the **same slot** collide (vulnerable period **$T$**).

^def-performance-queuing-theory-result

### 2.2 CSMA (Carrier Sense Multiple Access)
- **Carrier sense** = **listen before talk**. **Multiple access** = several stations compete.

| Variant | Medium busy | Medium idle |
|---|---|---|
| **p-persistent** | **keep listening** until idle | send with **probability p**; with probability **1 − p** wait for the **next time slot** and sense again |
| **non-persistent** | wait a **random time**, then sense again | **send immediately** |

(1-persistent CSMA = $p$-persistent with $p = 1$: send as soon as the medium is idle.)

> [!definition] Effect of p
> - **The lower p, the better the throughput**, especially at **high load**: fewer stations jump in at the same moment after the medium becomes idle.
> - **But latency suffers** for low p: stations hesitate even when nobody else wants to send.
> - So a **higher p** is better at **low load** (few competing stations → fast access with little collision risk).

^def-effect-of-p

> [!info] CSMA/CD in classic Ethernet (context; the script mentions it in CN 03)
> Shared-medium Ethernet added **collision detection**: listen **while** sending; on a collision, stop, send a jam signal, wait a random **backoff** and retry. To notice a collision, the sender must **still be sending when the collision signal comes back**. That is why Ethernet has a **minimum frame size of 64 bytes** (72 with preamble and SFD; see [[CN 03 Data Link Framing and Switching]]).
> **Modern switched Ethernet** is **full-duplex point-to-point** (separate pairs per direction, one device per switch port), so collisions **cannot happen** and the MAC protocol hardly matters any more.

### 2.3 CSMA/CA (Collision Avoidance), used by WLAN
**Why not collision detection in wireless?**
- **Sending and receiving at the same time is difficult**: your own signal drowns everything else.
- **Hidden terminal problem**: the sender may not hear the station it collides with (see [[CN 02 Physical Layer#4.5 Wireless communication|CN 02 §4.5]]).
- → Goal: **avoid** collisions, and use **ACKs** to learn about success.

> [!definition] CSMA/CA step by step
> 1. **Carrier sense:** the sender listens; the medium must be idle for **DIFS** (Distributed Interframe Spacing, **≈ 50 µs**). Then it may send.
> 2. If the medium was busy: after it has been idle for another DIFS, compute a **backoff time** $= \text{random value between min. and max. contention window} \times \text{slot time}$. Count it down; when it expires, **send**.
> 3. If another station occupies the medium during the backoff, the **counter is frozen** until the medium is idle again for at least one DIFS (then it continues; it doesn't restart).
> 4. **Receiver:** if the frame passes the **CRC check**, wait **SIFS** (Short Interframe Spacing, **≈ 10 µs**) and send an **ACK**.
> 5. **Sender:** **no ACK → retransmit**.
>
> DIFS and SIFS guarantee minimum spacing. Since **SIFS < DIFS**, the ACK always wins against new transmissions.

^def-csma-ca-step-by-step

CSMA/CA **reduces** collisions but **cannot fully avoid** them (hidden terminals).

### 2.4 MACA / MACAW (Multiple Access with Collision Avoidance [for Wireless])
**Idea:** before the data, sender and receiver exchange short **control frames**, so **all stations** learn that a transmission will start and **how long** it takes.
- **RTS** (Request To Send): sender → receiver, includes the reservation time.
- **CTS** (Clear To Send): receiver → everyone in **its** range, includes the reservation time.

> [!definition] MACA sequence
> **DIFS → RTS → SIFS → CTS → SIFS → DATA → SIFS → ACK**
> - Every station that hears RTS or CTS sets its **NAV** (Network Allocation Vector): its **own counter** of the expected occupation time. It is **decremented** over time; the station does **not try to send until it reaches 0**.
> - The hidden-terminal fix: station Y **can't hear X's RTS**, but it **does hear the AP's CTS** → Y stays quiet.
> - **Collisions can only happen during RTS/CTS** (short frames, so cheap to lose).

^def-maca-sequence

| Advantages | Drawbacks |
|---|---|
| **fewer collisions**: solves the **hidden terminal** problem | the **reservation causes delays** |
| **less energy**: no transmission attempts during the NAV | **RTS and CTS are overhead** |

> [!example]- Worked example: hidden terminal with and without RTS/CTS
> Laptops X and Y are on opposite sides of an AP; they can't hear each other.
> - **CSMA/CA only:** X senses idle, sends. Y senses idle too (it can't hear X), sends → **collision at the AP**. Neither notices until the ACK is missing → both retransmit after backoff.
> - **MACA:** X sends RTS (Y doesn't hear it). AP answers CTS "busy for 2 ms" → **Y hears the CTS**, sets $\text{NAV} = 2\,\text{ms}$ and waits. X sends data safely; AP sends ACK.

---

## 3. Contention-free protocols

| Scheme | How it divides the medium | Notes |
|---|---|---|
| **Token passing** | a **token frame** circulates around the ring and defines the **sending order**; **only the token holder may send** | also without a ring, e.g. **token bus** |
| **TDMA** (Time Division) | **time slots**; each slot assigned to **one host** (scheduling), which then has the **full channel capacity** | schedule **static or dynamic**; some slots for **broadcast**; can be **combined with contention-based** MAC |
| **FDMA** (Frequency Division) | **spectrum split into sub-channels**, each assigned to a host or link | control traffic and beacons on **fixed channels**; static or dynamic assignment = a **graph colouring problem** |
| **CDMA** (Code Division) | all hosts send **at the same time on the same frequency** with **different codes** | codes must be **orthogonal**; **FEC** can restore damaged frames |

> [!example]- Combination: IEEE 802.15.4e TSCH
> IEEE 802.15.4 is a PAN specification (cf. **Zigbee**). Its amendment **802.15.4e** adds **Time-Slotted Channel Hopping (TSCH)** = **TDMA + FDMA** combined.

> [!example]- Graph colouring in FDMA
> Treat each link as a node; connect two nodes if the links interfere. Give each node a channel ("colour") so that no two connected nodes share one. Minimum channels = the graph's chromatic number. The 802.11b channel plan 1/6/11 ([[CN 02 Physical Layer]]) is the same problem with 3 colours.

---

## 4. Error control

### 4.1 Failure causes
Bits can flip on the physical layer because of:
- **signal deformation**: attenuation of the medium;
- **noise**: thermal or electronic;
- **crosstalk**: interference from neighbouring channels (capacitive coupling grows with frequency);
- **short-time disturbances**: cosmic radiation, defective or insufficient insulation.

BER: POTS $2 \cdot 10^{-4}$ · radio $10^{-3}$–$10^{-4}$ · Ethernet $10^{-9}$–$10^{-10}$ · fiber $10^{-10}$–$10^{-12}$.
**Burst errors** (several consecutive bits wrong) are **more common** than single-bit errors.

### 4.2 Checksums
- A **checksum** is computed by a fixed algorithm over a block of data, to verify **integrity**.
- The sender **attaches** a checksum to every frame; the receiver **detects** wrong frames and **discards** them.
- Types: **parity-check codes** and **polynomial codes (CRC)**.

### 4.3 Hamming distance
> [!definition] Codewords and distance
> - A **codeword** has **$n = m + r$** bits: **$m$ data bits** and **$r$ check bits** ($r > 0$).
> - All **$2^m$** data messages are allowed, but only $2^m$ of the **$2^n$** possible words are **valid** codewords.
> - **Hamming distance of two words** = number of bit positions in which they differ (XOR them, count the 1s).
> - **Hamming distance $d$ of a code** = the **minimum** distance between any two valid codewords.
>
> | Goal | Needed distance | Why |
> |---|---|---|
> | **detect $k$ errors** | **$d = k + 1$** | $k$ flipped bits can't turn one valid codeword into another |
> | **correct $k$ errors** | **$d = 2k + 1$** | after $k$ flips, the word is still **closer** to the original than to any other codeword |
>
> Turned around: a code with distance $d$ **detects $d - 1$** and **corrects $\left\lfloor \frac{d-1}{2} \right\rfloor$** errors.

^def-codewords-and-distance

> [!example]- The script's example: 4 codewords, $d = 5$
> $w_1 = 0000000000$, $w_2 = 0000011111$, $w_3 = 1111100000$, $w_4 = 1111111111$.
> - Minimum distance between any two = **5** → detects **4**, corrects **2** errors.
> - Received **0000000111**: distance 2 to $w_2$, 3 to $w_1$ → corrected to **$w_2 = 0000011111$**. Correct if $w_2$ was sent with 2 errors.
> - But if **$w_1$** was sent and **3** bits flipped into 0000000111, it is "corrected" to $w_2$: **wrong**. More errors than the code can correct → miscorrection.

### 4.4 Parity-check codes
**One-dimensional parity:**
- For each **7-bit** block, add **1 parity bit**.
  - **Even parity**: make the number of 1s in the byte **even**.
  - **Odd parity**: make it **odd**.
- $n = 8$, $m = 7$, $r = 1$ → **$d = 2$** (changing one data bit also changes the parity bit) → **detects 1 error**, corrects none. Misses any even number of errors.
- Suits **short blocks**, e.g. 7-bit **US-ASCII** characters.

**Two-dimensional parity:**
- One parity bit per byte (row) **plus a parity byte** over all bytes (columns).
- Detects **all 1-, 2- and 3-bit errors** and **most 4-bit errors**. (A single error can even be **located** = corrected: its row and column parity both fail.)

> [!example]- Worked example: parity
> Data `1011001` has four 1s.
> - Even parity → parity bit **0** → `10110010`.
> - Odd parity → parity bit **1** → `10110011`.
> Received `10100010` with even parity: three 1s → odd → **error detected**.

> [!example]- Worked example: 2-D parity (even)
> | | b1 | b2 | b3 | b4 | row parity |
> |---|---|---|---|---|---|
> | byte 1 | 1 | 0 | 1 | 1 | **1** |
> | byte 2 | 0 | 1 | 1 | 0 | **0** |
> | byte 3 | 1 | 1 | 0 | 0 | **0** |
> | column parity | **0** | **0** | **0** | **1** | **1** |
>
> If byte 2, b3 flips to 0: row 2 parity fails **and** column b3 parity fails → the error is at **(row 2, b3)** and can be flipped back.

### 4.5 Cyclic Redundancy Check (CRC)
**Bits as polynomials:** a frame of k bits = a polynomial of degree **$k - 1$**, MSB first.
Example: `10011010` $= x^7 + x^4 + x^3 + x^1$.

**Generator polynomial C(x):** fixed by the CRC standard.
- **Degree** of C(x) = **number of bits − 1** = number of **check bits** r.
- Example: $C(x) = x^3 + x^2 + x^0$ = `1101` → degree **3**.
- Short notation: drop the leading 1 → `101` = 0x05.

| Name | Polynomial | Short | Used in |
|---|---|---|---|
| CRC-5 | $x^5 + x^2 + 1$ | 0x05 | **USB** |
| CRC-8 | $x^8 + x^7 + x^5 + x^2 + x + 1$ | 0xA7 | **Bluetooth** |
| CRC-16-IBM | $x^{16} + x^{15} + x^2 + 1$ | 0x8005 | **BISYNC**, Modbus |
| CRC-16-CCITT | $x^{16} + x^{12} + x^5 + 1$ | 0x1021 | **HDLC** |
| CRC-32 | $x^{32} + x^{26} + \dots + x + 1$ | 0x04C11DB7 | **Ethernet** |

> [!definition] The CRC recipe
> **Sender:**
> 1. Generator has **$r + 1$** bits (degree $r$) → append **$r$ zeros** to the payload.
> 2. Divide by the generator using **XOR only** (no borrowing): put the generator under the **first 1** from the left, XOR, bring down the next bits, repeat.
> 3. The **remainder** (last r bits) is the checksum. **Pad it with leading zeros to r bits.**
> 4. Send **payload + checksum** (the code polynomial). It is now exactly divisible by the generator.
>
> **Receiver:** divide the **whole received frame** by the generator. **Remainder 0 → no error detected**; remainder $\neq 0$ → error.
>
> XOR: $1 \oplus 1 = 0$, $1 \oplus 0 = 1$, $0 \oplus 1 = 1$, $0 \oplus 0 = 0$.

^def-the-crc-recipe

> [!example]- The script's example: payload 10101, generator 100101 ($x^5 + x^2 + 1$)
> Degree 5 → append 5 zeros: `1010100000`.
> ```
> 1010100000
> 100101
> ------
> 0011110000
>   100101
>   ------
> 0001100100
>    100101
>    ------
> 0000101110
>     100101
>     ------
> 0000001011
> ```
> Remainder = last 5 bits = **01011** (the script writes 1011 and pads it to 01011).
> Sent frame: `10101` + `01011` = **1010101011**.
> **Check at the receiver:** $1010101011 \div 100101$ → remainder **0** → OK.
> **With an error** (first bits arrive as 111…): $1110101011 \div 100101$ → remainder **$01101 \neq 0$** → error detected.

> [!example]- Practice division, fully written: payload 101110, generator 1001 ($x^3 + 1$)
> Degree 3 → append 3 zeros: `101110000`.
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
> Remainder **011** → sent frame **101110011**. Receiver: $101110011 \div 1001$ → remainder **000** ✓.

> [!definition] Properties of CRCs
> - **Most important:** a CRC with **r check bits detects all burst errors of length $\leq r$**.
> - An error pattern that is a **multiple of the generator polynomial** is **not** detected → CRC can't detect all errors.
> - CRC-16-CCITT detects: all **1-, 2- and 3-bit errors**; all errors with an **odd number** of bits; all bursts **$\leq 16$ bits**; **99.997 %** of 17-bit bursts; **99.998 %** of bursts $\geq 18$ bits.
> - Easy to compute in hardware with a **shift register**.

^def-properties-of-crcs

### 4.6 Error correction (FEC)
- After **error detection**, the frame normally has to be **retransmitted**.
- **Correction needs more redundancy** than detection. So:
  - **fairly reliable channels** (cable): **detection + retransmission is cheaper**;
  - **error-prone channels** (**wireless**): **correction (FEC)** can be cheaper because it **saves retransmissions**.
- FEC can be done with the **Hamming code** (Richard W. Hamming, 1915–1998).

> [!example]- Hamming(7,4), the standard construction (beyond the script's slides, good to know)
> 4 data bits, 3 parity bits at positions **1, 2, 4** (powers of 2). Layout: `p1 p2 d1 p3 d2 d3 d4`. Even parity:
> - p1 covers positions 1, 3, 5, 7; p2 covers 2, 3, 6, 7; p3 (position 4) covers 4, 5, 6, 7.
>
> **Encode 1011** ($d_1 = 1$, $d_2 = 0$, $d_3 = 1$, $d_4 = 1$):
> - $p_1 = d_1 \oplus d_2 \oplus d_4 = 1 \oplus 0 \oplus 1 = \mathbf{0}$
> - $p_2 = d_1 \oplus d_3 \oplus d_4 = 1 \oplus 1 \oplus 1 = \mathbf{1}$
> - $p_3 = d_2 \oplus d_3 \oplus d_4 = 0 \oplus 1 \oplus 1 = \mathbf{0}$
> - Codeword **0110011**.
>
> **Received 0110111** (bit 5 flipped). Recompute each check over its positions:
> - check 1 (1, 3, 5, 7): 0, 1, 1, 1 → odd → **1**
> - check 2 (2, 3, 6, 7): 1, 1, 1, 1 → even → **0**
> - check 4 (4, 5, 6, 7): 0, 1, 1, 1 → odd → **1**
> - Syndrome (read 4-2-1) = **101 = 5** → flip bit 5 → 0110011 ✓.
>
> Hamming(7,4) has **$d = 3$** → corrects **1** error or detects **2**.

---

## ✍️ Practice (sheet 3, ex. 6 + sheet 4, ex. 1–2 + script summary + drills, answers hidden)

> [!question]- 1. Why do networks need media access control? Contention-based vs. contention-free?
> On a **shared medium**, simultaneous sending causes **collisions**; MAC **coordinates** access. Contention-based: **compete**, collisions possible, **non-deterministic**, good for **low/medium, bursty** load. Contention-free: **allocated in advance**, **no collisions**, **deterministic**, good for **high load**, fair.

> [!question]- 2. Which MAC does Ethernet use, which does WLAN use, and why do they differ? (sheet 3, ex. 6.3–6.5, matches the official answer)
> Both **non-deterministic**: Ethernet **CSMA/CD**, WLAN **CSMA/CA**. In wireless, a station **can't listen while sending** and suffers from **hidden terminals**, so collisions can't be detected; they must be **avoided** and success confirmed with **ACKs**.

> [!question]- 3. Why is the MAC protocol less relevant in modern Ethernet? (ex. 6.6)
> **Switched, full-duplex, point-to-point** links: each cable connects one device to one switch port with separate pairs per direction → **no shared medium, no collisions**.

> [!question]- 4. Prerequisite for CSMA? When is a higher p better? (ex. 6.7, 6.8)
> All stations must be able to **sense the carrier**, i.e. **hear each other's transmissions** on a shared medium (with a propagation delay that is short compared to a frame). Higher **p** at **low load**: few competitors → fewer collisions anyway, and **lower latency**. Low p is better at high load.

> [!question]- 5. CSMA/CA needs an additional frame type. Which and why? (ex. 6.9)
> The **ACK** frame. The sender **can't detect collisions**, so it only knows a frame arrived if the receiver **acknowledges** it; no ACK → retransmit. (MACA adds **RTS/CTS**.)

> [!question]- 6. Max. throughput of pure and slotted ALOHA, and why the difference?
> **$\approx 18\,\%$** ($\frac{1}{2e}$) and **$\approx 37\,\%$** ($\frac{1}{e}$). Slots halve the **vulnerable period** ($2T \to T$) and allow only complete collisions.

> [!question]- 7. Describe CSMA/CA with DIFS, SIFS, backoff and ACK.
> Sense; idle for **DIFS (≈ 50 µs)** → send. If busy: after the next DIFS pick **$\text{backoff} = \text{random}(\text{CW}) \times \text{slot time}$**, count down (freeze while busy), then send. Receiver checks CRC, waits **SIFS (≈ 10 µs)**, sends **ACK**. No ACK → retransmit.

> [!question]- 8. How does MACA solve the hidden terminal problem? What is the NAV? Pros and cons?
> **RTS → CTS**: the hidden station hears the receiver's **CTS** with the reservation time and sets its **NAV** (own countdown of the busy time) → stays silent. Collisions only on RTS/CTS. **Pro:** fewer collisions, less energy. **Con:** reservation **delay**, RTS/CTS **overhead**.

> [!question]- 9. Name four contention-free schemes and what each divides.
> **Token passing** (order by token) · **TDMA** (time slots) · **FDMA** (frequency sub-channels; graph colouring) · **CDMA** (orthogonal codes, same time and frequency).

> [!question]- 10. A code has Hamming distance 4. How many errors can it detect and correct? What distance do you need to correct 3 errors?
> Detect **3** ($d - 1$), correct **1** ($\lfloor 3/2 \rfloor$). Correct 3 → **$d = 2 \cdot 3 + 1 = 7$**.

> [!question]- 11. Even parity for 7-bit data 1100101? Odd parity? What is the Hamming distance of 1-D parity?
> Four 1s → even parity bit **0** (`11001010`), odd parity bit **1** (`11001011`). **$d = 2$**: detects 1 error, corrects none.

> [!question]- 12. CRC: payload 1101011011, generator 10011 ($x^4 + x + 1$). Checksum and sent frame? Verify.
> Append 4 zeros, divide → remainder **1110** → send **11010110111110**. Receiver: $11010110111110 \div 10011$ → remainder **0000** ✓.

> [!question]- 13. CRC: payload 11010011101100, generator 1011 ($x^3 + x + 1$). Checksum?
> Append 3 zeros, divide → remainder **100** → sent frame **11010011101100100**.

> [!question]- 14. Received 11010111011110 with generator 10011. Error?
> Remainder **$1010 \neq 0$** → **error detected** (compare with Q12: one bit differs).

> [!question]- 15. Which burst errors does a CRC with r check bits always detect? Which errors does it miss?
> **All bursts of length $\leq r$.** It misses error patterns that are a **multiple of the generator polynomial**.

> [!question]- 16. When is FEC better than detection + retransmission?
> On **error-prone media (wireless)**: the extra redundancy costs less than many retransmissions. On reliable cables, detection is cheaper.

> [!question]- 17. Hamming(7,4): encode 1011; correct the received word 0110111.
> **0110011**. Syndrome **101 = 5** → flip bit 5 → **0110011**.

> [!question]- 18. Script summary: why MAC? contention-based vs. free? performance of ALOHA, CSMA, contention-free? requirements for detection and correction? what is a CRC?
> See [[#1. Why media access control?|§1]]–[[#4. Error control|§4]]: shared medium → collisions; compete vs. allocate; ALOHA 18 %/37 %, CSMA better (lower p = better at high load), contention-free best at high load; detection needs **$d = k + 1$**, correction **$d = 2k + 1$**; CRC = polynomial division with XOR, remainder appended, receiver checks for remainder 0.

### Sheet 4, ex. 1–2 (error control, checked against the official WS25 session 08 answers and a script)

> [!question]- S4 1.1: A packet is split into 16 frames, each arrives undamaged with probability 0.75. No error control: how many frames must be sent on average?
> Without error control the receiver can only use the packet if **all 16** frames are fine; otherwise the **whole packet** is sent again.
> $$P(\text{all OK}) = 0.75^{16} \approx 0.01002$$
> Expected number of attempts (geometric distribution) $= \frac{1}{P} \approx 99.8$ packets, so
> $$\text{frames} = \frac{16}{0.75^{16}} \approx 1{,}596 \text{ frames}$$

> [!question]- S4 1.2: Same, but the data link layer does error detection (and retransmits damaged frames). How many frames?
> Each frame is repeated until it arrives: expected $\frac{1}{0.75} = \frac{4}{3}$ transmissions per frame.
> $$\text{frames} = \frac{16}{0.75} \approx 21.3 \text{ frames}$$

> [!question]- S4 1.3: Same with forward error correction. How many frames?
> If FEC can correct the errors, **every frame is usable on arrival** → **16 frames** (each a bit longer because of the redundancy). Assumption (mine): the errors are within what the code can correct.

> [!question]- S4 1.4: Codewords 0001 1111, 0111 1111, 1100 1111, 1011 1111, 0001 0000, 0111 0000, 1100 0000, 1011 0000. Minimum Hamming distance? Detect? Correct?
> Compare all pairs (XOR, count 1s). E.g. $w_1 = 0001\,1111$ vs. $w_2 = 0111\,1111$ → XOR $0110\,0000$ → **2**. No pair differs in only 1 bit → $d_{\min} = 2$.
> - Detect $d - 1 =$ **1** flipped bit.
> - Correct $\lfloor (d - 1)/2 \rfloor =$ **0** bits.

> [!question]- S4 1.5: Why is the CRC usually in the trailer, not the header?
> The CRC can be computed **on the fly** while the bits are sent (shift register in hardware) and **appended at the end**; in the header the sender would have to **process the whole frame first** and buffer it. The receiver likewise runs the division over the incoming stream and checks the remainder when the trailer arrives.

> [!question]- S4 1.6: CRC16-CCITT of DE AD BE EF is 19 15. Which of these certainly give a different CRC? DE AD BE FF · DE AD BE E8 · FF FD BE EF · 9E AD BE ED · DE AD BE D0
> Look at the **error pattern** = XOR with the original. A CRC with a 16-bit generator always detects **all bursts ≤ 16 bits**, and CRC-CCITT ($x^{16} + x^{12} + x^5 + 1$, which contains the factor $x + 1$) detects **every odd number of bit errors** and **all 2-bit errors** in frames this short.
>
> | Data | Error pattern | Why certainly different |
> |---|---|---|
> | DE AD BE **FF** | 1 bit (0x10) | single bit / odd |
> | DE AD BE **E8** | 3 bits (0x07) | burst of 3 / odd |
> | **FF FD** BE EF | 0x21 0x50: 4 bits within 2 adjacent bytes | burst ≤ 16 |
> | **9E** AD BE **ED** | 2 bits, 30 positions apart | 2-bit error (generator detects all double-bit errors for short frames) |
> | DE AD BE **D0** | 6 bits (0x3F) | burst of 6 |
>
> → **All five** certainly give a different checksum. (Checked: the given value 0x1915 matches the **CRC-16/KERMIT** variant of CCITT; the five CRCs are 0x0994, 0x6DAA, 0x091E, 0x2CB0, 0xD061, all ≠ 0x1915.) **Official answer (WS25 session 08):** 1-bit (FF) ✓ detected · 3-bit (E8) ✓ · **4-bit (FF FD) "may not be detected"** · 2-bit (9E…ED) ✓ · burst < 16 bits (D0) ✓. So officially **four** of five are certain. The official solution only looks at the **number** of flipped bits (an even count like 4 isn't covered by the "odd number of errors" rule). Mathematically the 4 flipped bits lie inside a **10-bit burst** (≤ 16), which every 16-bit CRC detects, and the computed CRC really differs. **In the exam:** give the official reasoning (1, 2, 3 bits and short bursts certain; 4 bit errors not guaranteed in general) and add the burst argument.

> [!question]- S4 2.1: CRC: generator 100101, payload 11010011. Frame to send?
> Generator has 6 bits → degree $r = 5$ → append **5 zeros**: 11010011**00000**. XOR-divide by 100101 → remainder **11100** → send **1101001111100**.

> [!question]- S4 2.2: Received 1101001110100, generator 100101. Correct?
> Divide the whole frame (no zeros appended) → remainder **01000 ≠ 0** → **error detected**. (Compared with 2.1, one bit differs.)

> [!question]- S4 2.3: Received 1101001111100, generator 100101. Correct?
> Remainder **00000** → **no error detected**. It is exactly the frame from 2.1.

## ✅ Can I…?
- [ ] contrast contention-based and contention-free MAC and say when each performs well
- [ ] explain pure vs. slotted ALOHA with their max. throughput, and p-persistent vs. non-persistent CSMA
- [ ] explain why WLAN uses **CSMA/CA**, step through **DIFS/backoff/SIFS/ACK**, and explain **RTS/CTS + NAV**
- [ ] explain token passing, TDMA, FDMA, CDMA in one sentence each
- [ ] list error causes and why **burst errors** matter
- [ ] state **$d = k + 1$ / $d = 2k + 1$** and apply them both ways
- [ ] compute **even/odd parity** and locate an error with 2-D parity
- [ ] do a **CRC long division** (send side and check side) without mistakes, padding the remainder
- [ ] encode and correct with **Hamming(7,4)**
- [ ] compute the expected number of frames without error control, with detection + retransmission, and with FEC (sheet 4, 1.1–1.3)

## 🔗 Sources
Script: [compnet-ws26-05.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-05.pdf) · Sheet 3 ex. 6 and sheet 4 ex. 1–2 (official answers: WS26 exercise session 06 for sheet 3, WS25 exercise session 08 for sheet 4; CRC and Hamming results also checked with a script) · Previous: [[CN 03 Data Link Framing and Switching]] · Next: [[CN 05 Network Layer IP]] · [[CN Formula Sheet]] · Plan: [[00 CompNet Plan]]
