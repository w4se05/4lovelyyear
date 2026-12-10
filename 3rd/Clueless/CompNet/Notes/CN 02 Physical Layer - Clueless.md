---
title: Physical Layer (explained from zero)
aliases:
  - CN 02 Clueless
course: Computer Networks
code: CN 02
type: clueless
companion-to: "[[CN 02 Physical Layer]]"
assumes: "[[CN 01 Basics - Clueless]] and [[CN 01 Basics]]"
up: "[[00 CompNet Plan]]"
prev: "[[CN 01 Basics - Clueless]]"
next: "[[CN 03 Data Link Framing and Switching - Clueless]]"
tags:
  - cn
  - clueless
---

# CN 02 — Physical Layer, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[CN 02 Physical Layer]] · **Assumes you know:** [[CN 01 Basics - Clueless]] and [[CN 01 Basics]] (bits, bytes, powers of ten, rates, latency, the OSI layers).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: it adds the new tools this lecture uses (waves, binary numbers, logarithms, decibels, a bit of electricity).
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word in the original? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[CN 01 Basics - Clueless]] · Next: [[CN 03 Data Link Framing and Switching - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Waves: period, frequency, amplitude
- Shake one end of a rope up and down at a steady pace: a **wave** runs along it. Sound, radio and light are waves too, just invisible.
- A wave that repeats the same shape over and over is **periodic**. The smooth, round up-and-down wave is the **sine wave**, the most basic wave there is.
- Three numbers describe it:
  - **Period** $T$: how long one full up-and-down takes, in seconds.
  - **Frequency** $f$: how many full up-and-downs happen **per second**. Unit: **hertz (Hz)**; 1 Hz = once per second. $f$ and $T$ are each other's flip side: $f = 1/T$. If one wave takes 0.001 s, there are 1000 per second = 1000 Hz = 1 kHz. (kHz, MHz, GHz use the decimal prefixes from CN 01.)
  - **Amplitude** $A$: how **high** the wave swings, i.e. how strong it is.
- A fourth one, the **phase** $\varphi$ (Greek letter "phi"), says **where in its cycle** the wave starts, i.e. how far it's shifted in time. Two identical waves, one starting half a cycle later, differ only in phase.
- Everyday link: a high-pitched sound is a high frequency; a loud sound is a big amplitude.

### 0.2 Counting in binary (bits as numbers)
In CN 01 you saw that $n$ bits give $2^n$ patterns. Each pattern can also be read as a **number**. In binary, the positions from the right are worth **1, 2, 4, 8, 16…** (each one double the previous). Add up the positions holding a 1:

| Binary | Calculation | Number |
|---|---|---|
| 000 | 0 | 0 |
| 001 | 1 | 1 |
| 010 | 2 | 2 |
| 011 | 2 + 1 | 3 |
| 100 | 4 | 4 |
| 101 | 4 + 1 | **5** |
| 110 | 4 + 2 | 6 |
| 111 | 4 + 2 + 1 | 7 |

With 3 bits you get exactly the $2^3 = 8$ numbers 0 to 7.

### 0.3 Logarithms: undoing a power
- A **power** asks: "2 multiplied by itself 4 times gives?" → $2^4 = 16$.
- A **logarithm** asks the reverse: "2 to the power of **what** gives 16?" → $\log_2 16 = 4$.
- So $\log_2 V$ answers: **"how many bits do I need to tell apart $V$ different things?"** Exactly the question from CN 01's semaphore: $\log_2 4096 = 12$.

| $V$ | 2 | 4 | 8 | 16 | 1024 | 4096 |
|---|---|---|---|---|---|---|
| $\log_2 V$ | 1 | 2 | 3 | 4 | 10 | 12 |

- $\log_{10}$ is the same with base 10: $\log_{10} 1000 = 3$, because $10^3 = 1000$. It basically counts zeros.
- A logarithm can be a decimal number: $\log_2 1001 \approx 9.97$, because 1001 is a bit less than $1024 = 2^{10}$.
- **Calculator tip:** many calculators have no $\log_2$ key. Use
$$\log_2(x) = \frac{\log_{10}(x)}{\log_{10}(2)}$$
  Example: $\log_2(1001) = \dfrac{3.0004}{0.3010} \approx 9.97$.
- "Undoing" works both ways: if $\log_2(y) = 10.84$, then $y = 2^{10.84}$.

### 0.4 Tiny numbers: negative powers of ten
- $10^{-1} = 0.1$, $10^{-3} = 0.001$, $10^{-9}$ = 0.000 000 001. The minus sign means "**one divided by**": $10^{-4} = \frac{1}{10\,000}$.
- So "$2 \cdot 10^{-4}$" = 2 in 10 000.

### 0.5 Decibels (dB): comparing two strengths
- To compare a strong thing with a weak one, engineers often use **decibels** instead of a plain ratio, because the ratios get huge (1000×, 1 000 000×).
- Rule: $\text{dB} = 10 \cdot \log_{10}(\text{ratio})$. So 10× = 10 dB, 100× = 20 dB, 1000× = 30 dB. **Every +10 dB = another ×10.** Also: +3 dB ≈ ×2.
- Going back: $\text{ratio} = 10^{\text{dB}/10}$. Example: 25 dB → $10^{2.5} \approx 316$.

### 0.6 A little electricity
- **Voltage** (unit **volt, V**): the electrical "pressure" on a wire. Data can be sent as high and low voltages, e.g. +5 V and −5 V.
- **Power** (unit **watt, W**; 1 kW = 1000 W): how much energy per second a signal carries.
- **Ground**: the reference level of 0 V, normally connected to the earth. "At ground potential" = sitting at that 0 V level.
- **Electromagnetic interference (EMI)**: electrical devices and wires give off invisible fields that can disturb the signals in nearby wires.

### 0.7 Watch out: "bandwidth" has two meanings
- In CN 01, **bandwidth** meant the **maximum data rate**, in **bit/s**.
- In this lecture it mostly means the **range of frequencies** a medium or channel can carry, in **Hz**. Example: a phone line passes sounds from about 300 Hz to 3400 Hz, so its bandwidth is about 3100 Hz.
- The two are linked (more Hz allows more bit/s; that's what Hartley and Shannon calculate), but they're not the same thing. Check the unit to know which one is meant.

---

## The two opening boxes, decoded
- **Big picture:** the physical layer is the bottom layer; its only job is turning bits into **signals** (voltages, light, radio) and back. It also fixes the **direction** (simplex/half/full duplex, [[CN 01 Basics#1.8 Direction (anisotropy)|CN 01 §1.8]]) and the **mechanics** (plug shapes, which pin does what, which voltages). The lecture answers four questions: how much data a channel can carry ([[#1.5 Hartley's law the limit without noise (1924)|§1.5]], [[#1.7 Shannon-Hartley the real limit, with noise|§1.7]]), how bits become a signal ([[#2. Data encoding in baseband line codes|§2]], [[#3. Data encoding in broadband modulation|§3]]), over which cable or radio ([[#4. Transmission media|§4]]), and which technologies are used ([[#5. Technologies|§5]]).
- **Exam focus:** the calculations are bit rate vs. baud ([[#1.4 Symbols, bit rate and symbol rate|§1.4]]), Hartley ([[#1.5 Hartley's law the limit without noise (1924)|§1.5]]), Shannon and decibels ([[#1.7 Shannon-Hartley the real limit, with noise|§1.7]]), and the modem task ([[#1.7 Shannon-Hartley the real limit, with noise|§1.7]]). Drawing questions are NRZ and Manchester ([[#2. Data encoding in baseband line codes|§2]]). Explanation questions cover ASK/FSK/PSK ([[#3. Data encoding in broadband modulation|§3]]), media and wireless problems ([[#4. Transmission media|§4]]), and Wi-Fi channels 1/6/11 ([[#5.3 WLAN (IEEE 802.11)|§5.3]]).

---

## 1. Fundamentals of data signals

### 1.1 Signals
- A **signal** is data turned into something **physical** you can measure on the medium: a **voltage** on a copper wire, the **brightness** of light in a fibre, the **field strength** of a radio wave. "Chronological sequence of physical values" just means: the value measured moment after moment.
- **Analog** signal: the value can be **anything in a range** (smooth, *continuous*), like a dimmer switch.
- **Digital** signal: the value jumps between a **few fixed steps** (*discrete*), like an on/off switch.
- **NIC** = *network interface controller* (network card): the part of a computer the cable plugs into. When sending it **codes** bits into signals; when receiving it **decodes** signals into bits. Coder + decoder = **CODEC**.
- **Transmission channel** = the whole path a signal takes: the **access points** (the sockets and electronics where the signal enters and leaves) plus the **physical medium** in between. The phone example: your voice becomes a signal, crosses the phone line (the channel), and is turned back into sound.

### 1.2 Periodic signals
The table in the original is [[#0.1 Waves period, frequency, amplitude|§0.1]] written formally: period $T$ in seconds, frequency $f = 1/T$ in Hz, amplitude $A$ (also written $S(t)$, "the signal's value at time $t$"), phase $\varphi$.

The four wave shapes named in the original:
- **Sine**: smooth and round. Its "period $2\pi$": mathematicians measure one full cycle of the sine as $2\pi$ (about 6.28), the way you'd say 360° for a full turn.
- **Square**: jumps straight between high and low, like switching a light on and off.
- **Triangle**: goes up in a straight line, then down in a straight line.
- **Sawtooth**: goes up in a straight line, then drops straight down.

**The formula, piece by piece:**
$$s(t) = A \cdot \sin(2\pi \cdot f \cdot t + \varphi)$$
- $s(t)$ = the signal's value at moment $t$ (time in seconds).
- $\sin(\dots)$ = produces the basic up-and-down between −1 and +1.
- $A \cdot$ = stretches it: the wave now swings between $-A$ and $+A$ (strength).
- $2\pi \cdot f \cdot t$ = how far through its cycles the wave is after $t$ seconds; a bigger $f$ means faster cycling.
- $+\,\varphi$ = shifts the starting point (phase).

"Modulation changes $A$, $f$ or $\varphi$": to send data with a wave, you deliberately change one of these three knobs. That's [[#3. Data encoding in broadband modulation|§3]].

### 1.3 Quantization, sampling and coding
A computer can only store **a few fixed values at fixed moments**, but a physical signal changes smoothly all the time. Picture writing down the outdoor temperature:

| Step | Temperature picture | What it means for signals |
|---|---|---|
| **Sampling** | you read the thermometer **once every hour**, not continuously | measure the signal at **regular moments** (discrete time) |
| **Quantization** | you round each reading to a **whole degree** | sort each measured value into one of a fixed set of **boxes** (*quantization intervals*) (discrete values) |
| **Coding** | you write each rounded value down as a number | give each box a **binary code** ([[#0.2 Counting in binary (bits as numbers)\|§0.2]]) |

**The 3-bit quantizer example:** the signal lies between 0 V and 8 V. With 3 bits there are $2^3 = 8$ boxes, each 1 V wide: box 0 = 0–1 V, box 1 = 1–2 V, …, box 5 = 5–6 V, … box 7 = 7–8 V. A measured 5.3 V falls into box 5, and 5 in binary is **101**. More bits → more, narrower boxes → each value is rounded less → smaller **quantization error** (the rounding mistake).

### 1.4 Symbols, bit rate and symbol rate
- A **symbol** = one signal state sent during one time step (e.g. "the voltage held at +5 V for one tick").
- $V$ (sometimes $n$) = how many **different** states a symbol can have. Names: 2 = **binary**, 3 = **ternary**, 4 = **quaternary**, 8 = **octonary**, 10 = **denary**.
- **Bit rate** = bits per second (**bit/s**, bps). **Symbol rate** = symbols per second, unit **baud** (Bd; "Mbaud" = a million symbols per second).

**How many bits does one symbol carry?** With $V$ possible states, one symbol can tell apart $V$ things, so it carries $\log_2 V$ bits ([[#0.3 Logarithms undoing a power|§0.3]]): 2 states → 1 bit, 4 → 2 bits, 16 → 4 bits. Hence the key relation:
$$\text{bit rate} = \text{symbol rate} \times \text{bits per symbol}, \qquad \text{bits per symbol} = \log_2 V$$

The three cases in the original, explained:
- **Equal:** each symbol carries exactly 1 bit (2 states) and nothing is wasted.
- **Bit rate bigger:** each symbol has more than 2 states. Example: 16 states = 4 bits per symbol, so 1000 baud carries 4000 bit/s.
- **Bit rate smaller:** the line code spends **more than one signal step per bit** (efficiency below 100 %). **Manchester** ([[#2.3 Manchester code|§2.3]]) uses two signal halves per bit, so **10 Mbit/s Ethernet needs 20 Mbaud**.
- **Why not pack unlimited bits into one symbol?** More states means the levels sit closer together. Noise ([[#1.6 Attenuation, noise and the bit error rate|§1.6]]) jiggles the signal, so close levels get confused. The real limit is **Shannon-Hartley** ([[#1.7 Shannon-Hartley the real limit, with noise|§1.7]]).

**The script's INFO box about line codes**, in plain words: the **line code** is the rule for how bits are drawn as signal steps, so it decides how many signal steps go out per bit. Which line code is used isn't your choice; it's fixed by the protocol (e.g. the Ethernet standard says "Manchester").

### 1.5 Hartley's law: the limit without noise (1924)
$$\text{max. data rate [bit/s]} = 2 \cdot H \cdot \log_2(V)$$
- $H$ = the channel's bandwidth **in Hz** (meaning 2 of [[#0.7 Watch out "bandwidth" has two meanings|§0.7]]). $V$ = number of symbol states.
- Read it as "**maximum symbols per second × bits per symbol**": a channel $H$ Hz wide can carry at most $2H$ separate symbols per second, and each carries $\log_2 V$ bits. That's the key relation from [[#1.4 Symbols, bit rate and symbol rate|§1.4]] again.
- It assumes a **noiseless** channel. If there were no noise, you could add more and more levels and get unlimited speed. Real channels have noise, so [[#1.7 Shannon-Hartley the real limit, with noise|§1.7]] gives the real limit.

**The phone-line example**, step by step. **POTS** = *Plain Old Telephone Service*, the classic landline; it passes about $H = 3100$ Hz.
- 2 states: $2 \cdot 3100 \cdot \log_2 2 = 2 \cdot 3100 \cdot 1 = 6200$ bit/s.
- 16 states: $2 \cdot 3100 \cdot 4 = 24\,800$ bit/s.
- How many states would 56 000 bit/s need? $2 \cdot 3100 = 6200$ symbols/s, so each symbol must carry $\dfrac{56\,000}{6200} \approx 9.03$ bits. Then $V = 2^{9.03} \approx 524$ states. Fine in theory; with real noise, 524 levels can't be told apart.

### 1.6 Attenuation, noise and the bit error rate
**Attenuation** = the signal getting **weaker** the further it travels, on every medium (like a voice fading with distance). Once it's too weak the receiver can't read it, so attenuation **limits the distance**. **Higher frequencies fade faster.**

**Noise** = random disturbance added to the signal (like crackling on a radio):

| Noise | Plain explanation |
|---|---|
| **Thermal noise** (Nyquist noise) | electrons in every material jiggle randomly because of heat. It's always there |
| **Intermodulation noise** | several signals of different frequencies on the same wire mix and create extra, unwanted frequencies (their sums and differences) |
| **Crosstalk** | wires running side by side "overhear" each other, like hearing another conversation faintly on a phone line |
| **Impulse noise** | short, sharp spikes: a switch flipping, a lightning strike |

Other distortions named: **echoes** (the signal bounces back), **extreme low frequency** (the 50 Hz hum of mains power), **delay distortion** (different frequencies arrive at slightly different times), **refraction** (the wave bends) and **reflection** (the wave bounces).

**AWGN** = *Additive White Gaussian Noise*, the standard way to model noise:
- **additive**: it is simply *added* on top of the signal;
- **white**: equally strong at all frequencies (like white light, which contains all colours);
- **Gaussian**: its random values follow the bell curve: mostly small, rarely large.

**Effects:** noise makes an analog signal worse and makes a digital receiver misread bits (**bit errors**). Sending stronger helps but **costs energy** and **disturbs others** sharing the same air.

**Bit error rate (BER)** = the share of bits that arrive wrong:
$$\text{BER} = \frac{\text{number of erroneous bits}}{\text{number of transmitted bits}}$$
Reading the table with [[#0.4 Tiny numbers negative powers of ten|§0.4]]: the phone line's $2 \cdot 10^{-4}$ = 2 wrong bits in 10 000; Ethernet's $10^{-9}$ = 1 in a billion; fibre's $10^{-12}$ = 1 in a million million. The original's memory hook: **the more "air" in the path, the worse** (radio worst, fibre best).

### 1.7 Shannon-Hartley: the real limit, with noise
$$\text{max. data rate [bit/s]} = H \cdot \log_2\left(1 + \frac{S}{N}\right)$$
- $H$ = bandwidth in Hz; $S$ = signal power; $N$ = noise power.
- $S/N$ = **signal-to-noise ratio (SNR)**: how many times stronger the signal is than the noise. The more the signal stands out, the more levels you can tell apart, so the faster you can go.
- SNR is usually quoted in **dB** ([[#0.5 Decibels (dB) comparing two strengths|§0.5]]):
$$\text{SNR}_{\text{dB}} = 10 \cdot \log_{10}\left(\frac{S}{N}\right) \qquad \Longleftrightarrow \qquad \frac{S}{N} = 10^{\text{dB}/10}$$
  ($\Longleftrightarrow$ = "is the same statement as"; the right side is the left side solved for $S/N$.)
- **Information theory** = the mathematical study of how much information can be sent; Shannon founded it in 1948. His quoted sentence describes communication as reproducing, on one side, the message chosen on the other side.

**The classic trap:** the formula needs the **plain ratio**, never the dB number. 30 dB must first become $10^{30/10} = 10^3 = 1000$.

**Example: a phone line.** $H = 3000$ Hz, SNR = 30 dB → $S/N = 1000$ → $3000 \cdot \log_2(1 + 1000) = 3000 \cdot 9.97 \approx 29\,900$ bit/s ≈ **29.9 kbit/s**.

**Example: the 33.6k modem** (sheet 2, ex. 4). A **modem** (CN 01) sends data over a phone line as sound. "33.6k" = 33 600 bit/s. It sends **3429 symbols per second** (3429 baud) using **trellis coded modulation (TCM)**, a clever modulation method whose details you don't need. The line passes **3100 Hz**.
1. **Bits per symbol** = bit rate ÷ symbol rate ([[#1.4 Symbols, bit rate and symbol rate|§1.4]]) $= \dfrac{33\,600}{3429} \approx 9.8$, so about **10 bits per symbol**.
2. **Why modulation ([[#3. Data encoding in broadband modulation|§3]]) instead of a line code ([[#2. Data encoding in baseband line codes|§2]])?** A phone line only lets through **voice frequencies (about 300–3400 Hz)**. A line code's square wave needs very low and very high frequencies, which the line would cut off. Modulating a wave inside the voice band gets through and is **more robust against noise**.
3. **Required SNR:** solve Shannon backwards.
   - $33\,600 = 3100 \cdot \log_2(1 + S/N)$
   - divide by 3100: $\log_2(1 + S/N) = 10.84$
   - undo the log ([[#0.3 Logarithms undoing a power|§0.3]]): $1 + S/N = 2^{10.84} \approx 1831$, so $S/N \approx 1830$
   - in dB: $10 \cdot \log_{10}(1830) \approx 32.6$ dB.
4. **Signal power** if the noise is 0.1 kW: $S/N$ is "signal ÷ noise", so signal = $1830 \times 0.1\,\text{kW} = 183$ kW. (The numbers are only practice: real phone lines use tiny powers.)

### 1.8 Fourier series and bandwidth
- **Fourier** (a French mathematician) showed that **any repeating shape, even a square wave, can be built by adding sine waves**.
- A square wave = a sine at the basic rate (the **fundamental frequency**) + smaller sines at **3×, 5×, 7×…** that rate (the **odd harmonics**; "order" = which multiple). Like a musical note: one main pitch plus fainter overtones.
- The more harmonics you add, the sharper the corners of the square get. With **at least the fundamental + 3rd + 5th**, the receiver still sees a usable square. Without them the corners round off.
- Harmonics are high frequencies, and high frequencies fade more ([[#1.6 Attenuation, noise and the bit error rate|§1.6]]), so a long cable rounds off squares.
- **Bandwidth** of a medium (meaning 2) = the **range of frequencies it carries without trouble**. If it can't carry the harmonics, fast squares turn into smooth bumps and bits get misread. That's one reason bandwidth limits the data rate.

---

## 2. Data encoding in baseband: line codes

### Baseband vs. broadband
- **Baseband:** the bits go onto the wire **directly**, as square-wave levels (high = 1, low = 0, or similar). You need a **line code**: the rule saying which signal shape means 0 and which means 1. Used in **LANs** and **inside computers**. It needs **high frequencies** (the harmonics of [[#1.8 Fourier series and bandwidth|§1.8]]).
- **Broadband:** the bits are put onto a **carrier**, a steady wave of one frequency, by changing its amplitude, frequency or phase (**modulation**, [[#3. Data encoding in broadband modulation|§3]]). Several carriers of different frequencies can share one medium, so **several transmissions run at once** (like radio stations on different frequencies). Better over **long distances**. Used in **fibre**, **radio**, **cable TV**.

### 2.1 Requirements on an encoding
1. **Robust:** still readable when the signal gets distorted.
2. **Efficient:** as much data as possible per signal step.
3. **Synchronized:** the receiver must know **when** each bit starts. Three ways:
   - send a separate **clock signal** (a tick on its own wire, like a metronome);
   - re-synchronize at **certain points** (e.g. at the start of each character);
   - use a **self-synchronizing** code whose own changes give the rhythm (Manchester, [[#2.3 Manchester code|§2.3]]).

**Why line codes at all?** Computers think in 0s and 1s; a wire carries voltages. Something has to define the translation: that's the line code.

### 2.2 Non-Return-to-Zero (NRZ)
- The simplest rule: **0 → low voltage** (e.g. −5 V), **1 → high voltage** (e.g. +5 V). It never "returns to zero" volts in between, hence the name.
- Used by the **CAN bus** (CN 01: the network inside cars, invented by the company Bosch in the 1980s).
- **Advantage:** simple and efficient: 1 bit = 1 symbol.
- **Drawback:** a long run of equal bits (e.g. 0000000) gives a **flat line**, which causes two problems:

| Problem | Everyday picture | What goes wrong |
|---|---|---|
| **Baseline wander** | you judge whether someone is "tall" by comparing with the average height of the last people you saw. After 20 basketball players, an average person looks "short" | the receiver decides 0 or 1 by comparing with the **average** of the recent signal. A long flat run drags that average, and bits get misread |
| **Clock recovery** | counting how long a singer holds one note, without a metronome: after a while you lose count | the receiver keeps its rhythm by watching the signal **change**. No changes → its clock drifts from the sender's, and it miscounts how many bits went by |

### 2.3 Manchester code
- Each bit gets one fixed time slot, the **bit cell**. Manchester puts a **jump in the middle of every bit cell**:
  - **1 = rising edge**: low in the first half, high in the second;
  - **0 = falling edge**: high in the first half, low in the second.
- If two equal bits follow each other, the signal must first **jump back at the border between the cells** so it can make the same middle jump again.
- Since **every bit has a jump in the middle**, the receiver always gets its rhythm (**self-clocking**) and the average stays in the middle (no baseline wander). That's the answer to "which line code changes level for every bit?".
- **Cost:** two signal halves per bit, so **efficiency 50 %** and **symbol rate = 2 × bit rate**.
- Used by **10 Mbit/s Ethernet** (10BASE2, 10BASE-T). A variant, **Differential Manchester**, was used on early **floppy disks** (old removable storage disks).

**Reading the original's worked example (0111 0010).** "H\|L" means "**high** in the first half, **low** in the second half" of the bit cell. Here is the same thing drawn: a █ block on the "high" row = the signal is high during that part.

NRZ (one block per bit):
```
bit     | 0  | 1  | 1  | 1  | 0  | 0  | 1  | 0  |
high    |    |████|████|████|    |    |████|    |
low     |████|    |    |    |████|████|    |████|
```
The three 1s in a row form one long flat high stretch: no changes there.

Manchester (each bit cell split into two halves):
```
bit     |   0    |   1    |   1    |   1    |   0    |   0    |   1    |   0    |
high    |████    |    ████|    ████|    ████|████    |████    |    ████|████    |
low     |    ████|████    |████    |████    |    ████|    ████|████    |    ████|
```
- Every cell switches rows in its middle.
- Between two equal bits (e.g. the 2nd and 3rd: high at the end of one, low at the start of the next) there's an **extra jump at the border**.
- Between different bits (e.g. the 1st and 2nd: low at the end, low at the start) there's **no** border jump.

---

## 3. Data encoding in broadband: modulation
- The data rides on a **carrier**, the wave $s(t) = A \cdot \sin(2\pi f t + \varphi)$ from [[#1.2 Periodic signals|§1.2]]. To send bits, you change one of its knobs. A **modem** (*modulator–demodulator*) does exactly this: modulate when sending, demodulate when receiving.
- Different carrier frequencies can be used at the same time, so **several transmissions run in parallel**.

| Scheme | Knob changed | Everyday picture | Pro | Con | Typical use |
|---|---|---|---|---|---|
| **ASK** (*amplitude shift keying*) | amplitude $A$ | a lamp switching between **bright and dim** | **easy** to build, needs **little bandwidth** | **not robust**: any disturbance that changes the strength gets misread | **fibre** (light is hardly disturbed there) |
| **FSK** (*frequency shift keying*) | frequency $f$ | whistling a **high** tone for 1 and a **low** tone for 0 | simple | **wastes frequencies**: needs a **wide** frequency range | the **first** way of sending data over **phone lines** |
| **PSK** (*phase shift keying*) | phase $\varphi$ | the wave **skips ahead** a bit in its rhythm to signal a change | **robust** against disturbance | the receiver needs **complicated electronics** to detect the shifts | the **best all-round solution** |

**Combining them:** real modems change amplitude **and** phase at the same time. That's **QAM** (*quadrature amplitude modulation*). It gives many distinct states per symbol, so more bits per symbol. Example: the **V.32** modem of the late 1980s sent **2400 baud** with **4 bits per symbol** → $2400 \times 4 = 9600$ bit/s = 9.6 kbit/s.

---

## 4. Transmission media

### 4.1 Classification
Same split as [[CN 01 Basics#1.2 Transmission media|CN 01 §1.2]]: **guided** (coax, twisted pair, fibre) vs. **unguided** (radio, microwave, infrared, laser), and wireless can be **directed** (aimed) or **undirected** (everywhere). **Microwave** = high-frequency radio, used for example in point-to-point links between towers.

### 4.2 Coaxial cable
- Built like rings around a centre ("**concentric**"): a copper **core** in the middle carries the signal; around it, separated by insulation, a metal **shield** (the outer conductor) wraps it completely.
- The shield sits at **ground** (0 V, [[#0.6 A little electricity|§0.6]]). It catches outside interference before it reaches the core, so it **reduces electromagnetic interference**.
- **The exam's "main difference":** coax is basically **one pair of conductors** (core + shield), so it can carry **one direction at a time = half-duplex**. Twisted pair has **several pairs**, so one pair can send while another receives = **full-duplex**.

### 4.3 Twisted pair
- Copper wires **twisted around each other in pairs**. Twisting makes outside disturbances hit both wires of a pair about equally, so they cancel out. That protects better against **alternating magnetic fields** and **electrostatic interference** (disturbance from nearby electric charges) than straight parallel wires.
- The plug is the **8P8C** connector ("8 positions, 8 contacts"), commonly called **RJ45**: the clear plastic plug on every network cable.
- **Shielding:** an extra metal layer, either a woven mesh (**braid, S**) or a thin metal **foil (F)**, around each pair and/or around the whole cable. Name format: *overall shield / pair shield + TP*:
  - **UTP** = *Unshielded Twisted Pair*: no shield at all.
  - **F/UTP** (also FTP) = foil around the whole cable, pairs unshielded.
  - **S/FTP** = braid around the whole cable **and** foil around each pair.
- A shield only works if **both ends sit at the same ground level**. Otherwise a current flows along the shield itself and it starts causing interference instead of blocking it.
- **Categories** ("Cat") rate how good a cable is. **The weakest part decides**: one cheap plug or socket drags the whole link down to its level.

| Category | Use |
|---|---|
| Cat 1–4 | old telephone cables only |
| **Cat 5 / 5e** | most current LANs; about 1–2 twists per cm |
| **Cat 6 / 6A** | up to **10 Gbit/s over 100 m**; at least 2 twists per cm |
| Cat 7 / 7A | no practical gain over 6A |
| **Cat 8** | data centres, short links of about 30 m |

- **More twists per cm → less noise. Thicker insulation (cladding) → less crosstalk** ([[#1.6 Attenuation, noise and the bit error rate|§1.6]]).

**The lab (sheet 2, ex. 8)**: you build your own S/FTP cable.
- Strip 2–3 cm of the outer jacket without cutting the foil. Untwist the 4 pairs **as little as possible** (untwisted wire = more crosstalk).
- Put the 8 wires into the plug in the **T568B** colour order (a standard order): 1 white/orange · 2 orange · 3 white/green · 4 blue · 5 white/blue · 6 green · 7 white/brown · 8 brown. Same order on both ends = a **straight-through** cable (pin 1 to pin 1, and so on).
- A **cable tester** lights 8 LEDs on both sides when all wires connect correctly. Two wires swapped = a **wiremap error** (the "map" of which pin goes where is wrong).
- Then plug it in, get an address with `sudo dhclient` ([[CN 01 Basics#5. Lab measuring throughput (sheet 1, ex. 10; sheet 0 basics)|CN 01 §5]]) and open the course website teaching.dahahm.de.

### 4.4 Fibre-optic cable
- Sends **light** from an **LED** (a small light source) or a **laser** through glass. The light's "colour" is given as a **wavelength** in **nm** (nanometres, billionths of a metre): **850, 1300 or 1550 nm** are all invisible infrared.
- Light in glass travels at about **200 000 km/s** (CN 01: velocity factor 0.67).

| Advantages | Drawbacks |
|---|---|
| **high data rates over long distances** | **more expensive** cables and devices |
| **gives off no electromagnetic radiation** (doesn't disturb or leak to its surroundings) | the existing copper cabling **can't be reused** |
| **not disturbed by electromagnetic interference** → fewer bit errors (lower BER) | so it's used only where copper isn't fast enough |

### 4.5 Wireless communication
- The medium is an **electromagnetic wave** (radio), and the data is **modulated** onto it ([[#3. Data encoding in broadband modulation|§3]]). How far it reaches depends on the **transmit power** and the **surroundings** (walls, trees).
- The air is a **shared medium**: everyone nearby uses the same space. So frequencies are **allocated**: authorities decide who may use which frequency range.

**The five challenges:**

| Challenge | Plain explanation |
|---|---|
| **1. Fading** | the signal gets weaker with distance and through **walls** and obstacles |
| **2. Exposed terminal** | a device **holds back** because it hears a neighbour sending, although its own transmission wouldn't actually disturb anyone. Wasted chance |
| **3. Hidden terminal** | two devices send to the **same receiver** but **can't hear each other**, so both think the air is free, send at once, and their signals crash at the receiver |
| **4. Multipath propagation** | the wave **bounces** off walls and arrives several times over paths of different lengths. The late copies overlap the next symbols (like an echo in a big hall). Moving people and objects keep changing these paths |
| **5. External interference** | **Wi-Fi and Bluetooth** share the same frequencies; **motors** and **microwave ovens** give off noise in that range too |

**The A—B—C—D picture**, explained: four devices in a row; each can only hear its direct neighbours.
- **Hidden:** A and C both send to B. A can't hear C (too far), so when A "listens before talking" (*carrier sensing* = checking whether someone is already sending) it hears nothing and sends. C does the same. Both signals reach B at once: **collision at B**.
- **Exposed:** B is sending to A. C wants to send to D. C hears B and waits, but D is out of B's reach, so C's message to D would have been fine. **Needless waiting.**
- CN 04 shows the fix, **MACA** with **RTS/CTS** messages.

**Transmission range vs. interference range:**
- Within the **transmission range**, the receiver can **decode** (read) the signal.
- Within the larger **interference range**, the signal is too weak to read, but it still adds to the background noise and **disturbs** other transmissions.

**Why attenuation hurts wireless more than cables:** each material on the way (wood, concrete, water, people) swallows a different amount of radio energy, so the weakening is **unpredictable**. A cable loses a known, fixed amount per metre.

**Why still undirected (omnidirectional = "all directions") antennas?** An access point must serve **many users at once**, and users **walk around**. Aimed links reach further with fewer problems, but only between fixed points.

### 4.6 The last mile
- The **last mile** = the final stretch from the provider's network to each home. Digging new cables to every home is hugely expensive, so providers **reuse what's already there**: **phone lines** (DSL), **TV cables** (cable internet), and **mobile networks** (3G/4G/5G). Other options: **powerline** (data over the home's electrical wiring), **satellite**, **wireless** (WiMAX, aimed Wi-Fi), and **fibre** (fastest, but needs new cables).

| Technology | Over | What the original's words mean | Max. rate |
|---|---|---|---|
| **Classical modem** | the phone line, as **sound** | turns bits into tones inside the voice range and back; the modem also does the dialling ("signalling"); many errors | **56 kbit/s** |
| **DSL** (*Digital Subscriber Line*) | the phone's copper wires | uses **all** the frequencies the copper can carry, not only the voice range. At home: a **DSL modem**; at the provider: a **DSLAM** (*DSL Access Multiplexer*, a box that bundles many customers' lines). Modulation **DMT** (*Discrete Multi-Tone*: splits the line into many small frequency channels) or **CAP** (*Carrierless Amplitude Phase*). The speed drops with **distance** and poor **cable quality** | **VDSL2** (a modern DSL version): 100 Mbit/s at 500 m, using frequencies up to 30 MHz |
| **DOCSIS** (*Data Over Cable Service Interface Specification*) | the TV coax cable | at home: a **cable modem**; at the provider: a **CMTS** (*Cable Modem Termination System*). Data travels in TV-sized channels of 6–8 MHz. A **shared medium**: neighbours share the capacity. **HFC** (*hybrid fibre/coax*: fibre most of the way, coax only at the end) raises the speed | 160 Mbit/s down, 20 up |
| **3GPP** (*3rd Generation Partnership Project*, the body that writes mobile standards) | radio | **GPRS** (2.5G) 114 kbit/s · **UMTS** (3G) 42 Mbit/s · **LTE** (4G) 168 Mbit/s · **5G** 10 Gbit/s, designed also for **IoT** and **M2M** (*machine-to-machine*: devices talking to devices) | |

- "**Down**" = from the Internet to you (downloading); "**up**" = from you to the Internet (uploading).
- **ISDN vs. the 56k modem** (sheet 2, ex. 7.3): **ISDN** (*Integrated Services Digital Network*) was a **fully digital** phone line, so no conversion into sound and fewer errors. It also allowed **channel bundling** (using its two 64 kbit/s channels together = 128 kbit/s) and set up connections **much faster** than a modem's dial-up.
- **Captain Crunch** (sheet 2, ex. 7.4): a toy whistle from a cereal box (*Cap'n Crunch*) produced a **2600 Hz** tone. The US phone company **AT&T** used exactly that tone, sent on the **same line as the voice** ("**in-band**"), as a **control signal** for its long-distance network. Whistling into the phone gave control over the network → free calls. Lesson: if control signals travel in the same band as user data, users can fake them.

---

## 5. Technologies

### 5.1 Standardization: IEEE 802
- **IEEE SA** = the IEEE's *Standards Association*: the group that writes its standards. It's a neutral community, not run by any government.
- The **802** family covers **PANs, LANs and MANs** ([[CN 01 Basics#1.5 Size classes|CN 01 §1.5]]). Working groups to know:
  - **802.1**: protocols above the basic LAN, e.g. **bridging** (connecting LAN segments), **STP** (*Spanning Tree Protocol*) and **VLANs** (*virtual LANs*: splitting one physical network into separate logical ones). Bridging and STP come in CN 03.
  - **802.3**: Ethernet.
  - **802.11**: WLAN (Wi-Fi).
  - **802.15**: **WPAN** = *wireless PAN*, e.g. Bluetooth.

### 5.2 Ethernet (IEEE 802.3)
- The Ethernet standard covers the **physical layer and part of the data link layer** (layers 1 and 2).
- History, decoded:
  - **1973**: invented at **Xerox PARC** (the research lab of the copier company Xerox, in Palo Alto) by **Robert Metcalfe** and others; 2.94 Mbit/s over coax. Metcalfe's famous **sketch** of the idea dates from June 1976.
  - **1983**: IEEE draft of **10BASE5** ("thick Ethernet"); official standard **802.3** in **1985**, 10 Mbit/s.
  - **1988**: **StarLAN 10** from AT&T, the basis for **10BASE-T** (Ethernet over twisted pair; "T" = twisted).
  - Since the **1990s**: the most used wired LAN technology. Today it reaches more than **1 Tbit/s** (terabit = $10^{12}$ bit/s) over twisted pair, coax or fibre.

### 5.3 WLAN (IEEE 802.11)
- The most used wireless LAN technology. **Wi-Fi** is just its **brand name**. Current versions reach up to 7 Gbit/s.
- **Two ways to organise it:**
  - **Infrastructure mode**: every device talks to an **access point (AP)**. **Eduroam** (the Wi-Fi network shared by universities worldwide) works like this.
  - **Ad-hoc mode**: devices talk directly to each other, forming a **mesh** ([[CN 01 Basics#2. Topologies|CN 01 §2]]).
- **Frequencies:** **2.4 GHz**, inside the **ISM band** (*Industrial, Scientific and Medical*: frequencies anyone may use without a licence, released in the US by the **FCC**, the US radio regulator, in 1985); **5 GHz** (802.11a, n, …); newer versions also use **6 GHz** and **60 GHz**.
- **1997**: first standard 802.11; **1999**: 802.11b with up to 11 Mbit/s. The letters (a, b, g, n, ac) are successive versions.
- **Gross vs. net rate:** **gross** = the raw speed printed on the box (including all control overhead and ideal conditions); **net** = what you actually get. Rule of thumb: **net ≈ 40–50 % of gross**.

**Why only channels 1, 6 and 11 (802.11b)?**
- 802.11b uses **DSSS** (*Direct Sequence Spread Spectrum*), a method that spreads each transmission over a **22 MHz** wide slice of frequencies.
- But the channel numbers are only **5 MHz** apart. So a transmission on channel 3 spills over channels 1–5: neighbouring channels **overlap** and disturb each other.
- Channels **1, 6 and 11** are $5 \times 5 = 25$ MHz apart, more than 22 MHz, so they **don't touch**. That gives **3** clean channels in the EU and US, plus channel **14** in Japan (4 there).
- Choosing channels well matters most where many networks are crammed together: hotels, conference centres, apartment blocks.

**Bluetooth vs. Wi-Fi power:** both use 2.4 GHz. Wi-Fi sends with **more power** because it must reach **further**, and its devices (laptops, routers) usually have **more energy** available. Bluetooth is made for small battery gadgets.

**Security, decoded:**

| Standard | Plain explanation |
|---|---|
| **WEP** (*Wired Equivalent Privacy*) | the first Wi-Fi encryption, with fixed keys of 40 or 104 bits. **Breakable** in reasonable time, because parts of every message (the protocol headers) are predictable, and that gives attackers a foothold |
| **WPA** (*Wi-Fi Protected Access*) | the stopgap successor, built on the cipher **RC4**. No longer secure |
| **WPA2** | uses **AES** (the modern standard encryption method). Secure if the password is long enough |
| **WPA3** | the current generation |

How devices get the key: **PSK** (*pre-shared key*: one Wi-Fi password everyone types in) · a **RADIUS server** (a central login server where each user has their own account = **WPA-Enterprise**, as Eduroam does) · **WPS** (*Wi-Fi Protected Setup*: connect by pressing a button on the router).

**The hotel scan (sheet 2, ex. 6)**, explained. A **channel scan** is a picture from a Wi-Fi analyser app: each network appears as a hill over the channels it occupies; a taller hill = a stronger signal.
1. **Join which network?** **Network 4**: strong enough, and **alone on channel 6**, so nobody overlaps it. Networks 5 and 6 are acceptable too.
2. **What could stop you?** You don't have the **password** ("credentials").
3. **Speed of the 802.11b networks 5 and 6?** 802.11b gives 5–6 Mbit/s net, and these two **share channel 11**, so they take turns: about half each, **2.5–3 Mbit/s**.
4. **Who set up badly?** **Networks 1, 2 and 3** sit on channels 1–3, which overlap each other. They should use 1, 6 or 11 only.

---

## ✍️ The practice questions, decoded
1. **Layers and package names:** signals → physical; frames → data link; packets → network; segments → transport ([[CN 01 Basics#3.2 ISO/OSI model|CN 01 §3.2]]). Session and presentation are rarely separate because their jobs are usually **built into** other protocols, e.g. **TLS** (*Transport Layer Security*, the encryption behind the padlock in your browser) or HTTP itself.
2. **bit/s and baud** → [[#1.4 Symbols, bit rate and symbol rate|§1.4]].
3. **Line codes, NRZ, Manchester** → [[#2. Data encoding in baseband line codes|§2]].
4. **33.6k modem** → the worked example in [[#1.7 Shannon-Hartley the real limit, with noise|§1.7]].
5. **Draw NRZ and Manchester for 1100 1010** → same method as [[#2.3 Manchester code|§2.3]]: NRZ = high for 1, low for 0; Manchester = 1 is low|high, 0 is high|low; extra border jumps only between equal neighbours.
6. **Shannon drill** (20 MHz, 25 dB): first dB → ratio: $10^{25/10} = 10^{2.5} \approx 316.2$. Then $20\,\text{MHz} \cdot \log_2(1 + 316.2) = 20 \cdot 8.31 \approx 166$ Mbit/s.
7. **Reverse Shannon** (100 Mbit/s over 30 MHz): $\log_2(1 + S/N) = 100 / 30 \approx 3.33$ → $1 + S/N = 2^{3.33} \approx 10.08$ → $S/N \approx 9.08$ → $10 \cdot \log_{10}(9.08) \approx 9.6$ dB.
8. **Hartley drill** (4 kHz, 8 levels): $2 \cdot 4000 \cdot \log_2 8 = 2 \cdot 4000 \cdot 3 = 24\,000$ bit/s.
9. **ASK / FSK / PSK** → table in [[#3. Data encoding in broadband modulation|§3]].
10. **Ethernet cables, coax vs. twisted pair, fibre** → [[#4.2 Coaxial cable|§4.2–4.4]].
11. **Ranges, wireless challenges, omni antennas, attenuation** → [[#4.5 Wireless communication|§4.5]].
12. **LAN technologies, Eduroam, frequencies, power** → [[#5.3 WLAN (IEEE 802.11)|§5.3]].
13. **Hotel scan** → end of [[#5.3 WLAN (IEEE 802.11)|§5.3]].
14. **Research questions** → V.32 and QAM in [[#3. Data encoding in broadband modulation|§3]]; Differential Manchester in [[#2.3 Manchester code|§2.3]]; ISDN and Captain Crunch in [[#4.6 The last mile|§4.6]].
15. **Script summary** → the whole note in one answer: line codes or modulation ([[#2. Data encoding in baseband line codes|§2–3]]), media ([[#4. Transmission media|§4]]), wireless problems ([[#4.5 Wireless communication|§4.5]]), last mile ([[#4.6 The last mile|§4.6]]), Ethernet and WLAN ([[#5. Technologies|§5]]).

## ✅ The "Can I…?" list, decoded
Signal words → [[#1.1 Signals|§1.1–1.3]] · bit rate vs. baud → [[#1.4 Symbols, bit rate and symbol rate|§1.4]] · Hartley, Shannon, dB, modem → [[#1.5 Hartley's law the limit without noise (1924)|§1.5–1.7]] · noise, AWGN, BER → [[#1.6 Attenuation, noise and the bit error rate|§1.6]] · harmonics → [[#1.8 Fourier series and bandwidth|§1.8]] · NRZ, Manchester → [[#2. Data encoding in baseband line codes|§2]] · ASK/FSK/PSK, baseband vs. broadband → [[#2. Data encoding in baseband line codes|§2–3]] · cables and shields → [[#4.2 Coaxial cable|§4.2–4.4]] · wireless problems → [[#4.5 Wireless communication|§4.5]] · last mile → [[#4.6 The last mile|§4.6]] · Ethernet, Wi-Fi, channels, security → [[#5. Technologies|§5]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| 3GPP | the body that writes mobile phone standards |
| 8P8C / RJ45 | the standard network-cable plug |
| AES | the modern standard encryption method |
| Ad-hoc mode | Wi-Fi devices talking directly to each other |
| Amplitude | how high a wave swings (its strength) |
| Analog / digital | any value in a range / only a few fixed steps |
| ASK / FSK / PSK | sending bits by changing a wave's amplitude / frequency / phase |
| Attenuation | signal getting weaker over distance |
| AWGN | Additive White Gaussian Noise: the standard noise model |
| Baseband / broadband | bits sent directly as levels / bits put onto a carrier wave |
| Baseline wander | the receiver's reference average drifting during long runs of equal bits |
| Baud | symbols per second |
| BER | bit error rate: wrong bits ÷ all bits |
| Bit cell | the time slot reserved for one bit |
| Braid (S) / foil (F) | woven-metal / thin-metal-sheet shield |
| Cable modem / CMTS | the cable-internet box at home / at the provider |
| CAP, DMT | two modulation methods used by DSL |
| Carrier | the steady wave that data is modulated onto |
| Category (Cat) | quality class of twisted-pair cable |
| Clock recovery | the receiver keeping in step with the sender's rhythm |
| CODEC | coder + decoder |
| Concentric | rings around one centre |
| Crosstalk | neighbouring wires disturbing each other |
| dB (decibel) | ratio on a log scale: 10 dB = ×10, 20 dB = ×100 |
| Differential Manchester | a variant of Manchester, used on old floppy disks |
| DOCSIS | the standard for Internet over TV cable |
| DSL / DSLAM | Internet over phone wires / the provider's box bundling DSL lines |
| DSSS | Direct Sequence Spread Spectrum: 802.11b's modulation |
| Eduroam | the worldwide university Wi-Fi |
| EMI | electromagnetic interference |
| Exposed terminal | a device waiting needlessly because it hears a neighbour |
| FCC | the US radio regulator |
| Fourier series | building any repeating shape from sine waves |
| Frequency (Hz) | cycles per second |
| Fundamental / harmonics | the base frequency / its multiples (3rd, 5th…) |
| GPRS, UMTS, LTE, 5G | mobile generations 2.5G, 3G, 4G, 5G |
| Gross / net rate | advertised raw speed / speed you really get |
| Ground | the 0 V reference level |
| Hartley's law | max rate without noise: $2 H \log_2 V$ |
| HFC | hybrid fibre/coax cable network |
| Hidden terminal | two senders who can't hear each other colliding at a receiver |
| Impulse noise | short spikes (switching, lightning) |
| In-band signalling | control signals sent on the same channel as user data |
| Infrastructure mode | Wi-Fi devices all talking via an access point |
| Interference range | area where a signal can't be read but still disturbs |
| Intermodulation noise | unwanted frequencies created when signals mix |
| ISDN | old fully digital phone line (64 kbit/s channels) |
| ISM band | licence-free frequencies (2.4 GHz) |
| Line code | rule for drawing bits as signal levels |
| Logarithm ($\log_2$, $\log_{10}$) | "which power gives this number?" |
| M2M | machine-to-machine communication |
| MACA, RTS/CTS | the fix for hidden/exposed terminals (CN 04) |
| Manchester code | a jump in the middle of every bit: 1 = up, 0 = down |
| Modulation / modem | changing a carrier to carry bits / the device doing it |
| Multipath propagation | the same signal arriving several times via reflections |
| NIC | network interface controller (network card) |
| nm | nanometre, a billionth of a metre |
| NRZ | Non-Return-to-Zero: 1 = high, 0 = low |
| Period | duration of one cycle |
| Phase ($\varphi$) | where in its cycle a wave is; a shift in time |
| POTS | Plain Old Telephone Service: the classic landline |
| PSK (Wi-Fi) | pre-shared key: one shared Wi-Fi password |
| QAM | changing amplitude and phase together |
| Quantization / sampling / coding | rounding into boxes / measuring at fixed moments / giving boxes binary codes |
| RADIUS / WPA-Enterprise | central login server / Wi-Fi with individual accounts |
| RC4 | an old cipher used by WPA |
| Shannon-Hartley | max rate with noise: $H \log_2(1 + S/N)$ |
| Signal | data as a measurable physical value |
| SNR ($S/N$) | signal-to-noise ratio |
| Straight-through cable | same wiring order on both ends |
| Symbol | one signal state during one time step |
| T568B | a standard colour order for network-cable wiring |
| TCM | trellis coded modulation (used by the 33.6k modem) |
| Thermal noise | random electron movement caused by heat |
| TLS | the encryption behind HTTPS |
| Transmission range | area where a signal can be read |
| UTP, F/UTP, S/FTP | unshielded / foil-around-cable / braid-around-cable plus foil-per-pair |
| V.32 | late-1980s modem standard (QAM, 9.6 kbit/s) |
| VDSL2 | fast modern DSL |
| Velocity factor | fraction of light speed in a medium (CN 01) |
| VLAN | virtual LAN |
| Voltage (V) | electrical "pressure" |
| WEP, WPA, WPA2, WPA3 | Wi-Fi security generations, oldest to newest |
| Wiremap error | wires connected to the wrong pins |
| WPAN | wireless personal area network (802.15) |
| WPS | push-button Wi-Fi setup |

---
➡️ Now open [[CN 02 Physical Layer]] and read it from the top. Next companion: [[CN 03 Data Link Framing and Switching - Clueless]]
