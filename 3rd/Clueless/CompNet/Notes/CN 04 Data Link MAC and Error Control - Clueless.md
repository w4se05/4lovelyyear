---
title: Data Link MAC and Error Control (explained from zero)
aliases:
  - CN 04 Clueless
course: Computer Networks
code: CN 04
type: clueless
companion-to: "[[CN 04 Data Link MAC and Error Control]]"
assumes: CN 01–03, original and Clueless versions
up: "[[00 CompNet Plan]]"
prev: "[[CN 03 Data Link Framing and Switching - Clueless]]"
next: "[[CN 05 Network Layer IP - Clueless]]"
tags:
  - cn
  - clueless
---

# CN 04 — Media Access Control and Error Control, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[CN 04 Data Link MAC and Error Control]] · **Assumes you know:** CN 01–03 (bits, binary and hex, frames, Ethernet, hidden and exposed terminals from [[CN 02 Physical Layer#4.5 Wireless communication|CN 02 §4.5]]).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: this lecture uses **probability**, the **XOR** operation and **polynomials**. All three are explained there from scratch.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[CN 03 Data Link Framing and Switching - Clueless]] · Next: [[CN 05 Network Layer IP - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Probability in three rules
- A **probability** is a number between **0** (never happens) and **1** (always happens). $p = 0.3$ means a 30 % chance.
- **Rule 1, "and":** if several things happen independently, the chance that **all** of them happen is their probabilities **multiplied**. A coin lands heads with 0.5; heads twice in a row: $0.5 \times 0.5 = 0.25$. Sixteen frames each arriving with 0.75: $0.75 \times 0.75 \times \dots$ (16 times) $= 0.75^{16}$.
- **Rule 2, "not":** the chance something does **not** happen is $1 - p$.
- **Rule 3, "average number of tries":** if each try succeeds with probability $P$, you need on average $\dfrac{1}{P}$ tries. A die shows a six with $P = \frac{1}{6}$, so you roll on average 6 times to get one. (Mathematicians call this the **geometric distribution**; the average is the **expected value**.)

### 0.2 XOR: the "are they different?" operation
**XOR** (*exclusive or*, written $\oplus$) compares two bits: the result is **1 if they are different**, **0 if they are the same**.

| $a$ | $b$ | $a \oplus b$ |
|---|---|---|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

- XOR two whole bit rows position by position: `10110` ⊕ `10011` = `00101`. The 1s in the result mark exactly the positions where the two rows **differ**.
- Two handy facts: XOR-ing a row with itself gives all 0s; XOR-ing twice with the same row undoes the first XOR.
- XOR is also "adding without carrying": $1 + 1$ gives 0 and you just forget the carry.

### 0.3 Polynomials, just as bookkeeping
- A **polynomial** is a sum of powers of a placeholder letter $x$, like $x^7 + x^4 + x^3 + x^1$.
- CRC ([[#4.5 Cyclic Redundancy Check (CRC)|§4.5]]) uses this only as a **way to write a row of bits**: number the positions from the right starting at 0, and write $x^{\text{position}}$ for every position holding a 1. `10011010` has 1s at positions 7, 4, 3 and 1, so it's $x^7 + x^4 + x^3 + x^1$. ($x^0 = 1$, so a 1 in the last position is written "+ 1".)
- The **degree** = the highest power present. For a row of $k$ bits starting with 1, the degree is $k - 1$.
- You never put a number in for $x$. All the real work happens on the bits, with XOR.

### 0.4 Two small symbols
- $e \approx 2.718$ is a fixed mathematical constant (like $\pi$) that keeps turning up in probability.
- $\lfloor \dots \rfloor$ means "**round down** to a whole number": $\lfloor 2.5 \rfloor = 2$, $\lfloor 1.5 \rfloor = 1$.

---

## The two opening boxes, decoded
- **Big picture, part 1: media access control.** When several network cards share one medium (one cable, one radio channel), two sending at the same time produces a **collision**: both signals mix into garbage. Two families of rules decide who may send:
  - **contention-based** ("contention" = competition): everyone competes; collisions happen and get cleaned up afterwards ([[#2. Contention-based protocols|§2]]);
  - **contention-free**: turns are handed out in advance, so collisions never happen ([[#3. Contention-free protocols|§3]]).
- **Big picture, part 2: error control.** The physical layer sometimes flips bits (noise, crosstalk; CN 02). Layer 2 adds a few **extra bits** computed from the data (**redundancy**), so the receiver can **detect** damage (parity, CRC) or even **repair** it (Hamming code, FEC). How much it can do is measured by the **Hamming distance** ([[#4.3 Hamming distance|§4.3]]).
- **Exam focus:** compare the two families; ALOHA numbers; CSMA's $p$; the CSMA/CA and MACA procedures; the Hamming-distance rules; parity and CRC by hand.
- Front matter: "**my solution**" means the official solutions weren't published yet, so these answers are the note-writer's own.

---

## 1. Why media access control?

**Picture a group discussion.** If everyone talks at once, nobody understands anything. Either people **compete** for the floor and sometimes talk over each other (contention-based), or a moderator **hands out turns** (contention-free).

| | **Contention-based** | **Contention-free** |
|---|---|---|
| Access | stations **compete** for the medium | turns are **allocated in advance** |
| Collisions | **possible**; must be handled | **impossible** |
| Behaviour | **non-deterministic**: whether you get to send soon depends on chance | **deterministic**: you can predict exactly when you'll get your turn |
| Works well for | **low to medium utilization** (the network isn't busy most of the time) and **bursty traffic** (data comes in sudden bursts with silence in between, like web browsing) | **high utilization**; can **guarantee everyone a fair share** |
| Examples | ALOHA, CSMA, CSMA/CD (old Ethernet), CSMA/CA (Wi-Fi), MACA | token passing, TDMA, FDMA, CDMA |

**The tip box, explained:** in a quiet discussion, you can just speak immediately; waiting for a moderator to give you a turn would only slow you down. In a packed, heated discussion, competing means constant interruptions, and a moderator's fixed turns waste nothing. Same for networks: **low load → competing wins; high load → fixed turns win.**

---

## 2. Contention-based protocols

### 2.1 ALOHA
- The first radio network (Hawaii, 1970s). The original spells the name out as *Additive Links On-line Hawaii Area*.
- Rule: **send whenever you like**. No control, no coordination. Collisions happen; **no fairness**; but **dead simple**.

**Slotted ALOHA:** time is cut into **fixed slots**, like the ticks of a clock; every frame has the same length and may only **start at the beginning of a slot**.
- All stations need the **same clock** (a common time base).
- Frames now either collide **completely** (same slot) or **not at all**; no half-overlaps.
- **Better throughput**, but **more delay** (you wait for the next slot). Still no fairness. The first **GSM** mobile networks used it.

**The performance box, explained:**
- **Throughput** here = the share of time the channel carries frames that arrive successfully.
- At the best possible load (on average **one sending attempt per frame length**), queuing theory (the mathematics of waiting lines) gives: pure ALOHA ≈ **18 %** (exactly $\frac{1}{2e} \approx 18.4\,\%$), slotted ALOHA ≈ **37 %** (exactly $\frac{1}{e} \approx 36.8\,\%$). Everything else is lost to collisions or silence.
- **Why slotted is twice as good: the "vulnerable period".** Say a frame takes time $T$ to send.
  - Pure ALOHA: my frame is destroyed by any other frame that **starts up to $T$ before me** (it's still running when I begin) or **starts while I'm sending** (up to $T$ after my start). That's a danger window of **$2T$**.
  - Slotted: only a frame in **my own slot** can hit me: a window of **$T$**. Half the danger window → twice the throughput.

### 2.2 CSMA (Carrier Sense Multiple Access)
- **Carrier sense** = **listen before you talk**: check whether someone is already sending. **Multiple access** = several stations share the medium.

| Variant | If the medium is busy | If the medium is free |
|---|---|---|
| **p-persistent** | keep listening until it's free | send with probability $p$; with probability $1 - p$ wait for the next time slot and check again |
| **non-persistent** | go away for a **random time**, then check again | send immediately |

- **1-persistent** = $p = 1$: send the very moment the medium becomes free.
- **The effect of $p$, with a picture:** a shop door opens and a crowd is waiting. If everyone rushes in at once ($p = 1$), they jam in the doorway (collision). If each person only steps forward with a small chance at each moment (small $p$), there are fewer jams, but the first person may hesitate even when nobody else is there.
  - **Low $p$** → fewer collisions → **better throughput at high load**, but **more delay**.
  - **High $p$** → better at **low load**: few competitors, so you might as well go immediately.

**The CSMA/CD box (classic Ethernet), explained:**
- **CD** = *Collision Detection*. Old Ethernet on a shared cable **listened while sending**. If it noticed a collision, it stopped, sent a short **jam signal** ("collision, everybody!"), waited a **random time (backoff)** and tried again.
- **Why the minimum frame size ([[CN 03 Data Link Framing and Switching#3. The Ethernet (IEEE 802.3) frame|CN 03 §3]]):** a collision at the far end of the cable needs time to travel back to the sender. The sender only notices it if it's **still sending** when that news arrives. So a frame must last at least that long: **64 bytes** (72 with preamble and SFD).
- **Today** every computer has its own cable to a switch port, with separate wire pairs for each direction (**full-duplex point-to-point**, [[CN 01 Basics#1.8 Direction (anisotropy)|CN 01 §1.8]]). Nothing is shared, so **collisions can't happen** and the access rule hardly matters any more.

### 2.3 CSMA/CA (Collision Avoidance), used by Wi-Fi
**Why can't Wi-Fi just detect collisions like old Ethernet?**
- A radio **can't really listen while it sends**: its own signal is far louder than anything arriving, like trying to hear a whisper while you shout.
- **Hidden terminals** ([[CN 02 Physical Layer#4.5 Wireless communication|CN 02 §4.5]]): the sender may not even be able to hear the station it collides with.
- So the goal becomes: **avoid** collisions as much as possible, and use **ACKs** (*acknowledgements*, "got it!" messages) to learn whether a frame arrived.

**The procedure, as a polite group conversation:**
1. **Listen.** The medium must be quiet for a set pause called **DIFS** (*Distributed Interframe Spacing*, about 50 µs). If it was quiet all along, you may send.
2. **If it was busy:** wait until it has been quiet for a DIFS again, then pick a **random backoff**: a random number of "beats" to wait. The number is picked from a range called the **contention window**, and one beat is a **slot time**:
$$\text{backoff time} = \text{random number from the contention window} \times \text{slot time}$$
   Count the beats down; at zero, send. Because everyone picks a different random number, they rarely start at the same moment.
3. **Someone else starts talking during your countdown?** **Freeze** your counter (don't reset it). Once the medium has been quiet for a DIFS again, continue from where you stopped. That way, stations that have waited long get their turn eventually.
4. **The receiver** checks the frame's CRC ([[#4.5 Cyclic Redundancy Check (CRC)|§4.5]]). If it's fine, it waits a **shorter** pause, **SIFS** (*Short Interframe Spacing*, about 10 µs), and sends an **ACK**.
5. **The sender:** no ACK → assume it was lost → send again.

- **Why SIFS < DIFS matters:** the receiver only waits 10 µs before its ACK, while everyone else must wait 50 µs before starting something new. So the ACK **always gets in first**.
- CSMA/CA **reduces** collisions but can't prevent them all: hidden terminals still collide. [[#2.4 MACA / MACAW|§2.4]] handles that.

### 2.4 MACA / MACAW
*Multiple Access with Collision Avoidance (for Wireless)*.
**Idea:** before the actual data, sender and receiver exchange two tiny messages, so that **everyone nearby** learns a transmission is coming and **how long** it will take. Like a speaker saying "I'll need the floor for two minutes" and the chair announcing "Everyone, she has the floor for two minutes".
- **RTS** (*Request To Send*): sender → receiver: "may I send? It will take this long".
- **CTS** (*Clear To Send*): the receiver answers, and **everyone in the receiver's range** hears it: "go ahead; the air is busy for this long".

**The sequence:** DIFS → RTS → SIFS → CTS → SIFS → DATA → SIFS → ACK.
- Every station that overhears an RTS or a CTS sets its **NAV** (*Network Allocation Vector*): a **personal countdown timer** set to the announced busy time. It counts down and the station **doesn't even try to send until it reaches 0**.
- **How this fixes the hidden terminal:** station Y can't hear X's RTS (too far away), but it **does** hear the access point's CTS, so it knows to stay quiet.
- Collisions can still happen, but **only between RTS/CTS messages**. Those are tiny, so losing one costs little.

| Advantages | Drawbacks |
|---|---|
| **fewer collisions**: the hidden terminal problem is solved | the reservation takes time: **delay** |
| **saves energy**: stations sleep during their NAV instead of trying | RTS and CTS are extra messages: **overhead** |

**The worked example, explained:** laptops X and Y sit on opposite sides of an access point (AP) and can't hear each other.
- **With CSMA/CA only:** X listens, hears nothing, sends. Y listens, hears nothing (it can't hear X), sends. **Both signals crash at the AP.** Neither notices until the ACK fails to come; both send again after a backoff.
- **With MACA:** X sends RTS; Y doesn't hear it. The AP answers CTS "busy for 2 ms"; **Y hears that**, sets its NAV to 2 ms and stays quiet. X sends its data safely, and the AP confirms with an ACK.

---

## 3. Contention-free protocols

| Scheme | Everyday picture | How it divides the medium |
|---|---|---|
| **Token passing** | a **talking stick** in a group: only whoever holds it may speak | a special frame, the **token**, travels around the stations; **only the holder may send**, then passes it on. Works on a ring, but also without one (**token bus**: a bus that passes a token in a fixed order) |
| **TDMA** (*Time Division Multiple Access*) | a **timetable**: Monday is yours, Tuesday is mine | time is cut into **slots**, each given to **one station**, which then has the **whole channel** during its slot. The schedule can be fixed (**static**) or change with demand (**dynamic**); some slots can be reserved for broadcasts; can be **mixed** with contention-based methods |
| **FDMA** (*Frequency Division Multiple Access*) | **radio stations** each on their own frequency | the frequency range is split into **sub-channels**, each given to one station or link. Control messages and **beacons** (regular "I'm here" announcements) use fixed channels. Choosing who gets which channel is a **graph colouring problem** (below) |
| **CDMA** (*Code Division Multiple Access*) | a party where pairs talk **at the same time in different languages**: each listener understands only their own language and hears the rest as background noise | everyone sends **at the same time on the same frequency**, each with their own **code**. The codes are **orthogonal**: mathematically chosen so they don't disturb each other at all, so the receiver can pick out its own sender. **FEC** ([[#4.6 Error correction (FEC)\|§4.6]]) can repair damaged frames |

**The TSCH box:** **IEEE 802.15.4** is a standard for small, low-power wireless networks (the radio below **Zigbee**, CN 03). Its add-on **802.15.4e** brings **TSCH** (*Time-Slotted Channel Hopping*): devices take turns in **time slots** (TDMA) **and** switch frequency from slot to slot (FDMA). A combination of both.

**Graph colouring, explained:** draw every link as a dot, and connect two dots with a line if those links would disturb each other. Now give each dot a "colour" (a channel) so that no two connected dots share a colour. The smallest number of colours that works is the graph's **chromatic number** = the minimum number of channels you need. Wi-Fi's channel plan 1/6/11 ([[CN 02 Physical Layer#5.3 WLAN (IEEE 802.11)|CN 02 §5.3]]) is exactly this puzzle with three colours.

---

## 4. Error control

### 4.1 Failure causes
Why bits flip on the physical layer:
- **signal deformation**: the medium weakens and bends the signal shape (attenuation, [[CN 02 Physical Layer#1.6 Attenuation, noise and the bit error rate|CN 02 §1.6]]);
- **noise**: thermal or electronic (CN 02);
- **crosstalk**: neighbouring wires or channels leaking into each other. "**Capacitive coupling** grows with frequency": two nearby wires act a little like a tiny electrical component (a capacitor) that lets high-frequency signals jump across;
- **short disturbances**: **cosmic radiation** (particles from space flipping a bit), damaged or thin **insulation**.

The BER values are the same as in [[CN 02 Physical Layer#1.6 Attenuation, noise and the bit error rate|CN 02 §1.6]]. **Burst errors** = several bits in a row damaged together (a lightning spike doesn't hit just one bit). They're **more common** than single flipped bits, so good checks must catch bursts.

### 4.2 Checksums
- A **checksum** is a short value computed from a block of data by a fixed recipe. It checks **integrity** (that the data is undamaged).
- The sender **attaches** it to each frame. The receiver recomputes it; if the values don't match, the frame is **damaged** and gets **thrown away**.
- Two families: **parity-check codes** ([[#4.4 Parity-check codes|§4.4]]) and **polynomial codes = CRC** ([[#4.5 Cyclic Redundancy Check (CRC)|§4.5]]).

### 4.3 Hamming distance
**The words in the definition box:**
- A **codeword** = the data bits **plus** the check bits, as sent: **$n = m + r$** bits, where $m$ = data bits and $r$ = check bits.
- With $m$ data bits there are $2^m$ possible messages, and each gets **one** codeword. But $n$ bits could form $2^n$ patterns. So most patterns are **not** valid codewords. If you receive one of those, you know something went wrong.
- **Hamming distance of two words** = the number of positions where they differ. Easy recipe: XOR them ([[#0.2 XOR the "are they different?" operation|§0.2]]) and count the 1s. `10110` vs. `10011` → `00101` → distance **2**.
- **Hamming distance $d$ of a code** = the **smallest** distance between any two of its valid codewords: how many bits must flip, at minimum, to turn one valid codeword into another.

**The two rules, with a picture.** Think of valid codewords as towns, and each bit flip as one step along a road.
- **Detecting $k$ errors needs $d = k + 1$.** If towns are at least $k + 1$ steps apart, then $k$ steps from any town can never land you **in** another town. You end up "in the middle of nowhere", which you notice.
- **Correcting $k$ errors needs $d = 2k + 1$.** If towns are $2k + 1$ steps apart, then after $k$ steps you're still **closer to where you started** than to any other town. So the receiver can confidently walk you back to the nearest town.
- Turned around: a code with distance $d$ **detects $d - 1$** errors and **corrects $\left\lfloor \frac{d-1}{2} \right\rfloor$** (round down, [[#0.4 Two small symbols|§0.4]]).

**The script's example**, explained. Four codewords: $w_1 = 0000000000$, $w_2 = 0000011111$, $w_3 = 1111100000$, $w_4 = 1111111111$.
- Any two differ in at least 5 positions → $d = 5$ → detects 4 errors, corrects $\lfloor 4/2 \rfloor = 2$.
- Received `0000000111`. It differs from $w_2$ in 2 positions and from $w_1$ in 3 → the nearest is $w_2$ → "corrected" to $w_2$. Right, **if** $w_2$ was sent and 2 bits flipped.
- But if **$w_1$** was sent and **3** bits flipped, the receiver also lands on `0000000111` and "corrects" it to $w_2$: **wrong**. More errors than the code can handle lead to a **miscorrection**.

### 4.4 Parity-check codes
**One-dimensional parity:**
- Take 7 data bits and add **1 parity bit** that makes the number of 1s come out a certain way:
  - **even parity**: the total number of 1s (in all 8 bits) must be **even**;
  - **odd parity**: it must be **odd**.
- $n = 8$, $m = 7$, $r = 1$. Changing any one data bit also changes the required parity bit, so two valid codewords always differ in at least 2 places: **$d = 2$** → **detects 1 error, corrects none**. Two flipped bits cancel out and go unnoticed (any **even** number of errors is missed).
- Fits **short blocks**, like the 7-bit characters of **US-ASCII** (ASCII, CN 01).

**Two-dimensional parity:**
- Write the bytes as rows of a table. Add a parity bit to every **row**, and a whole parity **row** at the bottom for every **column**.
- Catches **all 1-, 2- and 3-bit errors** and **most 4-bit errors**. A **single** error can even be **located**: its row check fails **and** its column check fails, and the crossing point is the broken bit. Flip it back = corrected.

**The worked examples, explained:**
- `1011001` has four 1s (already even). Even parity → add **0** → `10110010`. Odd parity → add **1** → `10110011`.
- Received `10100010` under even parity: it has three 1s, which is odd → **error detected**.
- 2-D table: if byte 2's bit b3 flips, row 2's check fails and column b3's check fails → the error sits at row 2, column b3 → flip it back.

### 4.5 Cyclic Redundancy Check (CRC)
The CRC is the checksum in Ethernet's trailer ([[CN 03 Data Link Framing and Switching#3. The Ethernet (IEEE 802.3) frame|CN 03 §3]]). It's computed by a kind of **division**, using XOR instead of normal subtraction.

**Bits as polynomials** ([[#0.3 Polynomials, just as bookkeeping|§0.3]]): `10011010` = $x^7 + x^4 + x^3 + x^1$. "MSB first" = the leftmost bit is the highest power.

**The generator polynomial $C(x)$** is a fixed bit pattern that each CRC standard prescribes; everyone using that standard divides by it.
- Its **degree** $r$ = its number of bits minus 1 = the number of **check bits** the CRC produces.
- Example: $C(x) = x^3 + x^2 + x^0$ = `1101` (1s at positions 3, 2, 0) → degree **3** → 3 check bits.
- **Short notation:** every generator starts with a 1, so it's often left out: `1101` → `101` → written as hex 0x05.

The table of standard CRCs just says which generator which technology uses: CRC-5 in **USB**, CRC-8 in **Bluetooth**, CRC-16-IBM in **BISYNC** (CN 03) and **Modbus** (a protocol for factory machines), CRC-16-CCITT in **HDLC** (CN 03), CRC-32 in **Ethernet**. (**CCITT** = the old name of the international telecom standards body.)

**The CRC recipe, in plain steps:**

*Sender:*
1. The generator has $r + 1$ bits. Append **$r$ zeros** to the end of the data.
2. **Divide**: put the generator under the **leftmost 1**, XOR the bits above it, and write down the result. Repeat: find the new leftmost 1, put the generator under it, XOR. Continue until no 1 is left early enough for the generator to fit.
3. The last $r$ bits are the **remainder** = the checksum. Always write it with **exactly $r$ bits** (keep leading zeros: `1011` with $r = 5$ becomes `01011`).
4. Send **data + checksum** (replacing the appended zeros). This whole frame now divides by the generator with remainder 0.

*Receiver:* divide the **whole received frame** (nothing appended) by the generator. **Remainder 0 → no error detected.** Anything else → damaged.

**The script's example, followed line by line.** Data `10101`, generator `100101` (6 bits → $r = 5$).
- Append 5 zeros: `1010100000`.
- Line 1: the generator goes under the first 6 bits: `101010` ⊕ `100101` = `001111`. Copy the rest down: `0011110000`.
- Line 2: the leftmost 1 is now at position 3. Under the 6 bits from there, `111100` ⊕ `100101` = `011001` → `0001100100`.
- Line 3: `110010` ⊕ `100101` = `010111` → `0000101110`.
- Line 4: `101110` ⊕ `100101` = `001011` → `0000001011`.
- No 1 sits early enough for another step. The last 5 bits, **01011**, are the remainder.
- Frame sent: `10101` + `01011` = `1010101011`. The receiver divides it by `100101`, gets remainder 0 → OK. If bits got damaged (e.g. it arrives as `1110101011`), the remainder comes out as `01101` → not 0 → error detected.

**The second example, fully written** (data `101110`, generator `1001`, so $r = 3$):
- Append 3 zeros: `101110000`.
- Line 1: `1011` ⊕ `1001` = `0010` → `001010000`.
- Line 2: the leftmost 1 is now at position 3: `1010` ⊕ `1001` = `0011` → `000011000`.
- Line 3: leftmost 1 at position 5: `1100` ⊕ `1001` = `0101` → `000001010`.
- Line 4: leftmost 1 at position 6: `1010` ⊕ `1001` = `0011` → `000000011`.
- The last 3 bits, **011**, are the remainder → send `101110` + `011` = **`101110011`**. The receiver divides `101110011` by `1001` and gets `000` ✓.

**The properties box, explained:**
- **Most important:** a CRC with $r$ check bits catches **every burst error of length up to $r$**. Ethernet's CRC-32 catches every burst up to 32 bits.
- An error pattern that happens to be a **multiple of the generator** (in the XOR-division sense) slips through. So no CRC catches absolutely everything, but such patterns are very rare.
- CRC-16-CCITT catches: every 1-, 2- and 3-bit error; every error with an odd number of flipped bits; every burst up to 16 bits; 99.997 % of 17-bit bursts; 99.998 % of longer bursts.
- It's cheap to build into hardware with a **shift register** (a row of tiny memory cells that the bits slide through one by one, computing the CRC as the data passes).

### 4.6 Error correction (FEC)
- Normally, after **detecting** an error, the frame is **sent again** (retransmission).
- **FEC** (*Forward Error Correction*) instead sends enough extra bits for the receiver to **repair** the error itself. Correcting needs **more extra bits** than detecting ([[#4.3 Hamming distance|§4.3]]: $2k + 1$ vs. $k + 1$).
- So: on **reliable cables**, detecting and occasionally resending is cheaper. On **error-prone radio**, FEC can be cheaper because it **saves many resends**.
- A classic FEC method is the **Hamming code**, by Richard W. Hamming (1915–1998).

**Hamming(7,4), explained** (7 bits sent, 4 of them data):
- Number the positions 1 to 7. The **parity bits** sit at the positions that are powers of 2: **1, 2, 4**. The data bits fill 3, 5, 6, 7. Layout: `p1 p2 d1 p3 d2 d3 d4`.
- Each parity bit watches a fixed group of positions and makes that group's number of 1s even:
  - p1 watches 1, 3, 5, 7 · p2 watches 2, 3, 6, 7 · p3 (at position 4) watches 4, 5, 6, 7.
  - The trick: every position is watched by a **unique combination** of checkers. Position 5 = 4 + 1 is watched by p1 and p3; position 6 = 4 + 2 by p2 and p3; and so on.
- **Encoding 1011:** $d_1 = 1, d_2 = 0, d_3 = 1, d_4 = 1$.
  - $p_1 = d_1 \oplus d_2 \oplus d_4 = 1 \oplus 0 \oplus 1 = 0$ (XOR of a group = 1 exactly when it has an odd number of 1s, so this makes each group even)
  - $p_2 = d_1 \oplus d_3 \oplus d_4 = 1$, $p_3 = d_2 \oplus d_3 \oplus d_4 = 0$
  - Codeword: `0 1 1 0 0 1 1` = **0110011**.
- **Correcting 0110111** (bit 5 flipped). Recheck each group:
  - group of p1 (1, 3, 5, 7): bits 0, 1, 1, 1 → three 1s, odd → this check **fails → 1**;
  - group of p2 (2, 3, 6, 7): 1, 1, 1, 1 → even → OK → **0**;
  - group of p3 (4, 5, 6, 7): 0, 1, 1, 1 → odd → **fails → 1**.
  - Read the results as a binary number in the order p3-p2-p1: `101` = 4 + 1 = **5**. That number, the **syndrome**, is the position of the broken bit. Flip bit 5 → 0110011 ✓.
- Hamming(7,4) has $d = 3$, so it corrects 1 error (or detects 2).

---

## ✍️ The practice questions, decoded
Questions 2–5 come from sheet 3, ex. 6.3–6.9; the "S4" questions at the end from sheet 4, ex. 1–2. The original was checked against the **official answers** (sheet 3: this year's exercise session 06; sheet 4: last year's exercise session 08, same sheet). Everything matches except one detail in S4 1.6 (below).

1. **Why MAC, and the two families** → [[#1. Why media access control?|§1]].
2. **Ethernet CSMA/CD vs. Wi-Fi CSMA/CA** → [[#2.2 CSMA (Carrier Sense Multiple Access)|§2.2]] (CD box) and [[#2.3 CSMA/CA (Collision Avoidance), used by Wi-Fi|§2.3]]: Wi-Fi can't listen while sending and suffers from hidden terminals, so it **avoids** instead of **detects**.
3. **Why MAC hardly matters in modern Ethernet** → end of the CD box in [[#2.2 CSMA (Carrier Sense Multiple Access)|§2.2]]: one device per cable, separate pairs per direction, nothing shared.
4. **CSMA's prerequisite, and when a higher $p$ is better** → all stations must be able to **hear each other's transmissions**, and quickly compared with the length of a frame (otherwise "listening" tells you nothing). Higher $p$ at **low load** ([[#2.2 CSMA (Carrier Sense Multiple Access)|§2.2]]).
5. **The extra frame type in CSMA/CA** → the **ACK** ([[#2.3 CSMA/CA (Collision Avoidance), used by Wi-Fi|§2.3]]), because the sender can't detect collisions itself.
6. **ALOHA's 18 % and 37 %** → [[#2.1 ALOHA|§2.1]] (vulnerable period).
7. **CSMA/CA in steps** → [[#2.3 CSMA/CA (Collision Avoidance), used by Wi-Fi|§2.3]].
8. **MACA and the NAV** → [[#2.4 MACA / MACAW|§2.4]].
9. **Four contention-free schemes** → [[#3. Contention-free protocols|§3]].
10. **Distance 4: detect $4 - 1 = 3$, correct $\lfloor 3/2 \rfloor = 1$; to correct 3 you need $d = 2 \cdot 3 + 1 = 7$** → [[#4.3 Hamming distance|§4.3]].
11. **Parity of 1100101** → it has four 1s: even parity adds 0 → `11001010`, odd parity adds 1 → `11001011`; 1-D parity has $d = 2$ → [[#4.4 Parity-check codes|§4.4]].
12. **CRC divisions, questions 12–14** (the recipe in [[#4.5 Cyclic Redundancy Check (CRC)|§4.5]]):
    - Q12: generator `10011` has 5 bits → append 4 zeros → remainder **1110** → send `11010110111110`. Dividing that whole frame again gives `0000` ✓.
    - Q13: generator `1011` → append 3 zeros → remainder **100** → frame `11010011101100100`.
    - Q14: the received `11010111011110` leaves remainder **1010 ≠ 0** → error detected. Compared with Q12's frame, bits 8 and 9 (two neighbouring bits) are flipped. ⚠️ The original says "one bit differs"; it's actually two, and the conclusion is the same.
15. **Which bursts a CRC always catches** → [[#4.5 Cyclic Redundancy Check (CRC)|§4.5]] properties.
16. **When FEC beats resending** → [[#4.6 Error correction (FEC)|§4.6]].
17. **Hamming(7,4)** → [[#4.6 Error correction (FEC)|§4.6]]: encoding `1011` gives `0110011`; the received `0110111` has syndrome `101` = 5 → flip bit 5 → `0110011`.
18. **Script summary** → the whole note.

**Sheet 4, decoded:**
- **1.1 (no error control):** a packet is 16 frames, each arriving intact with probability 0.75. Without error control, the packet is only usable if **all 16** are intact: $0.75^{16} \approx 0.01002$ (rule 1, [[#0.1 Probability in three rules|§0.1]]). So on average you need $\frac{1}{0.01002} \approx 99.8$ attempts at the whole packet (rule 3), i.e. $\frac{16}{0.75^{16}} \approx 1596$ frames.
- **1.2 (detection + resending single frames):** now only the damaged **frame** is resent. Each frame needs on average $\frac{1}{0.75} = \frac{4}{3}$ tries, so $16 \times \frac{4}{3} \approx 21.3$ frames. Huge saving.
- **1.3 (FEC):** each frame repairs itself on arrival, so exactly **16** frames (each a bit longer because of the extra bits), assuming the errors stay within what the code can fix.
- **1.4 (minimum distance of a code):** compare every pair of codewords with XOR and count the 1s. No pair differs in just one bit, but some differ in two → $d = 2$ → detects 1 error, corrects 0.
- **1.5 (why the CRC sits at the end):** the sender can compute it **while the bits stream out** (with the shift register) and simply tack it on at the end. In the header it would have to know the result before sending anything, so it would need to read and store the whole frame first. The receiver also checks it on the fly, as the frame streams in.
- **1.6 (which changed data certainly gives a different CRC):** XOR each changed version with the original to get the **error pattern** (which bits changed), then ask whether the CRC always catches that pattern:
  - `FF` instead of `EF`: one bit changed → always caught.
  - `E8` instead of `EF`: three bits next to each other → a short burst, and an odd number → caught.
  - `FF FD` instead of `DE AD`: four bits inside two neighbouring bytes → a burst shorter than 16 bits → caught.
  - `9E … ED`: two single bits far apart → CCITT catches every 2-bit error in frames this short → caught.
  - `D0` instead of `EF`: six neighbouring bits → burst → caught.
  - So all five certainly give a different CRC. (There are several slightly different ways to compute "CRC-16-CCITT"; **KERMIT**, named after an old file-transfer program, is the variant whose result matches the given 0x1915.)
  - Computed, the five CRCs are 0x0994, 0x6DAA, 0x091E, 0x2CB0 and 0xD061: all different from 0x1915.
  - ⚠️ **The official answer differs in one point.** It counts only the **number** of flipped bits: 1, 2 and 3 flipped bits and short bursts are certain, but the **4 flipped bits** of `FF FD` "may not be detected", because an even number isn't covered by the "odd number of errors" rule. So officially only **four of five** are certain. Mathematically those 4 bits lie inside a **10-bit burst**, which every 16-bit CRC catches, and the computed CRC really is different. **In the exam:** give the official reasoning, then add the burst argument.
- **2.1–2.3:** CRC divisions with generator `100101` (6 bits → append 5 zeros), the recipe of [[#4.5 Cyclic Redundancy Check (CRC)|§4.5]]:
  - 2.1: `11010011` + `00000` → remainder **11100** → send **`1101001111100`**;
  - 2.2: the received `1101001110100` leaves remainder **01000 ≠ 0** → error. It differs from 2.1's frame in one bit (bit 10);
  - 2.3: `1101001111100` is exactly 2.1's frame → remainder **00000** → no error detected.

## ✅ The "Can I…?" list, decoded
Two families → [[#1. Why media access control?|§1]] · ALOHA and CSMA → [[#2.1 ALOHA|§2.1–2.2]] · CSMA/CA, MACA → [[#2.3 CSMA/CA (Collision Avoidance), used by Wi-Fi|§2.3–2.4]] · contention-free schemes → [[#3. Contention-free protocols|§3]] · error causes, bursts → [[#4.1 Failure causes|§4.1]] · distance rules → [[#4.3 Hamming distance|§4.3]] · parity → [[#4.4 Parity-check codes|§4.4]] · CRC → [[#4.5 Cyclic Redundancy Check (CRC)|§4.5]] · Hamming(7,4) → [[#4.6 Error correction (FEC)|§4.6]] · sheet 4 frame counts → the decoded sheet 4 above.

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| ACK | acknowledgement: "got it" message |
| ALOHA / slotted ALOHA | send anytime / send only at slot starts |
| Backoff | random waiting time before (re)trying |
| Beacon | regular "I'm here" announcement |
| Burst error | several neighbouring bits damaged together |
| Bursty traffic | data arriving in sudden bursts with silence between |
| Capacitive coupling | high-frequency signals leaking between nearby wires |
| Carrier sense | listening whether the medium is busy |
| CDMA | everyone sends at once, separated by orthogonal codes |
| Checksum | short value computed from data to detect damage |
| Chromatic number | minimum number of colours (channels) needed in graph colouring |
| Codeword | data bits + check bits as sent |
| Collision | two transmissions at once on a shared medium |
| Contention-based / -free | competing for the medium / turns given in advance |
| Contention window | range from which the random backoff is drawn |
| CRC | Cyclic Redundancy Check: checksum by XOR division |
| CSMA, p-persistent, non-persistent | listen-before-talk variants |
| CSMA/CD / CSMA/CA | with collision detection (old Ethernet) / avoidance (Wi-Fi) |
| CTS / RTS | Clear To Send / Request To Send |
| Degree (of a polynomial) | the highest power; = number of CRC check bits |
| Deterministic | predictable, not depending on chance |
| DIFS / SIFS | the long (≈ 50 µs) / short (≈ 10 µs) pauses in Wi-Fi |
| $e$ | mathematical constant ≈ 2.718 |
| Even / odd parity | parity bit makes the number of 1s even / odd |
| Expected value | the long-run average |
| FDMA | splitting the frequency range into sub-channels |
| FEC | Forward Error Correction: receiver repairs errors itself |
| Generator polynomial | the fixed divisor of a CRC standard |
| Hamming code, Hamming(7,4) | error-correcting code; 7 bits carry 4 data bits |
| Hamming distance | number of positions where two words differ |
| Jam signal | short signal announcing a collision |
| MACA / MACAW | RTS/CTS reservation scheme for wireless |
| Miscorrection | "correcting" to the wrong codeword after too many errors |
| Modbus | protocol for factory machines |
| NAV | Network Allocation Vector: personal busy-countdown |
| Orthogonal codes | codes that don't disturb each other |
| Parity bit | one bit making the count of 1s even/odd |
| Polynomial | sum of powers of $x$; here just a way to write bits |
| Probability | chance, from 0 (never) to 1 (always) |
| Queuing theory | mathematics of waiting lines |
| Redundancy | extra bits added only for checking |
| Shift register | hardware row of cells bits slide through; computes CRCs |
| Slot time | one "beat" of the backoff countdown |
| Syndrome | the check results read as a number = position of the error |
| TDMA | taking turns in time slots |
| Throughput (ALOHA) | share of time carrying successful frames |
| Token / token passing / token bus | the "talking stick" frame / sending only while holding it |
| TSCH | Time-Slotted Channel Hopping (802.15.4e) |
| Utilization | how busy the network is |
| Vulnerable period | time window in which another frame can destroy yours |
| XOR ($\oplus$) | 1 if two bits differ, 0 if equal |

---
➡️ Now open [[CN 04 Data Link MAC and Error Control]] and read it from the top. Next companion: [[CN 05 Network Layer IP - Clueless]]
