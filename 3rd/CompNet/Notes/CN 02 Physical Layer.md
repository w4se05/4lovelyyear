---
title: 'Physical Layer: Signals, Data Rate Limits, Line Codes, Modulation, Media, Last Mile, Ethernet and WLAN'
aliases:
  - CN 02
course: Computer Networks
code: CN 02
type: note
lecture: 3
source: WS2627/CompNet/Lect/compnet-ws26-03.pdf
sheet: 2 (solutions in exercise session 04)
status:
up: "[[00 CompNet Plan]]"
prev: "[[CN 01 Basics]]"
next: "[[CN 03 Data Link Framing and Switching]]"
clueless: "[[CN 02 Physical Layer - Clueless]]"
cards:
  - "[[CN-02 Physical Layer]]"
tags:
  - cn
  - note
---

# CN 02 — Physical Layer

> [!nav] ↑ [[00 CompNet Plan|Plan]] · ← [[CN 01 Basics|CN 01]] · → [[CN 03 Data Link Framing and Switching|CN 03]] · 🐣 [[CN 02 Physical Layer - Clueless|Clueless version]] · 🃏 [[CN-02 Physical Layer|Cards CN-02]]

> [!abstract] The big picture
> The physical layer **transmits the ones and zeros**. It turns bits into **signals** on a medium and back. Its specifications cover:
> - how data is **encoded** on the medium (line code or modulation);
> - the **direction** of transmission (simplex, half-duplex, full-duplex);
> - the **mechanical and electrical** details (plugs, pin usage, voltages).
>
> The chapter answers four questions:
> 1. **How much data can a channel carry?** Hartley (no noise) and Shannon-Hartley (with noise).
> 2. **How do bits become a signal?** In **baseband** with a **line code** (NRZ, Manchester), or in **broadband** with **modulation** (ASK, FSK, PSK).
> 3. **Over which medium?** Coax, twisted pair, fiber, or wireless (with its own problems), plus the **last mile** (modem, DSL, cable, cellular).
> 4. **Which technologies?** **Ethernet (IEEE 802.3)** and **WLAN (IEEE 802.11)**.

> [!info] Exam focus
> - ==Bit rate vs. symbol rate (baud)==: $\text{bit rate} = \text{symbol rate} \times \text{bits per symbol}$. When are they equal? When is the bit rate *smaller*? (Manchester.)
> - ==Calculations==: Hartley $2 \cdot H \cdot \log_2 V$, Shannon $H \cdot \log_2(1 + S/N)$, ==dB ↔ ratio==, and the ==33.6k modem== task (bits per symbol, required SNR, signal power).
> - ==NRZ and Manchester==: draw the signal for a bit string; name NRZ's ==two problems== (baseline wander, clock recovery).
> - ==ASK / FSK / PSK==: one advantage and one drawback each; why use modulation instead of a line code.
> - ==Media==: coax vs. twisted pair vs. fiber; cable categories; ==wireless challenges== (hidden / exposed terminal, multipath, fading, interference).
> - ==WLAN channel planning==: only ==1, 6, 11== (and 14 in Japan) do not overlap in 802.11b. Expect a channel-scan picture to judge.
> - The script's closing questions (in ✍️ Practice below).

---

## 1. Fundamentals of data signals

### 1.1 Signals
> [!definition] Signal
> A **signal** is the **physical representation of data**: a chronological sequence of physical values measured on the medium (voltage, light intensity, field strength).
> - **Analog signal** → a sequence of **continuous** values.
> - **Digital signal** → a sequence of **discrete** values.

^def-signal

- The sending **NIC** (network interface controller) works as **coder and decoder → CODEC**.
- **Telephone example:** data is converted into a signal and sent over a **transmission channel**. The channel = the **access points** + the **physical medium** that carries the signal.

### 1.2 Periodic signals
The simplest signals are **periodic**. Their parameters:

| Parameter | Symbol | Meaning |
|---|---|---|
| Period | $T$ | duration of one oscillation [s] |
| Frequency | $f = 1/T$ | oscillations per second [Hz] |
| Amplitude | $A$ or $S(t)$ | the signal's strength (height) |
| Phase | $\varphi$ | the shift of the wave in time |

Examples: **sine** (period $2\pi$), **square** wave, **triangle** wave, **sawtooth** wave.
General form of an electromagnetic signal:

$$s(t) = A \cdot \sin(2\pi \cdot f \cdot t + \varphi)$$

Modulation changes **$A$, $f$ or $\varphi$** ([[#3. Data encoding in broadband modulation|§3]]).

### 1.3 Quantization, sampling and coding
Computers work with **discrete values at discrete times**; physical media are **continuous in value and time**. So two conversions are needed:

| Step | Problem it solves | What it does |
|---|---|---|
| **Sampling** | the medium changes continuously in **time** | **measure the medium periodically** (discrete time) |
| **Quantization** | the medium has continuous **values** | divide the signal range into **quantization intervals** (discrete values) |
| **Coding** | the intervals must become bits | assign each interval a **binary code** |

> [!example]- Example: a 3-bit quantizer
> A signal between 0 V and 8 V is divided into $2^3 = 8$ intervals of 1 V. At each sampling instant the measured value falls into one interval, e.g. 5.3 V → interval 5 → code **101**. More bits per sample = finer intervals = less quantization error.

### 1.4 Symbols, bit rate and symbol rate
- A **symbol** is one distinct signal state sent in one time step. The number of different values **V** (or n) a symbol can take is named:
  - $n = 2$ → **binary**, 3 → **ternary**, 4 → **quaternary**, 8 → **octonary**, 10 → **denary**.
- **Bit rate** = bits transferred per second (**bit/s**), bps.
- **Symbol rate** = symbols transferred per second (**baud**).
- The ratio between them depends on the **line encoding scheme**.

> [!definition] The key relation
> $$\text{bit rate} = \text{symbol rate} \times \text{bits per symbol}, \qquad \text{bits per symbol} = \log_2 V$$
> - Equal **if one symbol carries exactly one bit** (binary, no overhead).
> - **Bit rate $>$ symbol rate** if a symbol has more than 2 states (e.g. 16 states → 4 bits per symbol).
> - **Bit rate $<$ symbol rate** if the line code needs more than one symbol per bit (efficiency below 100 %), e.g. **Manchester**: 2 signal levels per bit → 10 Mbit/s Ethernet runs at **20 Mbaud**.
> - A symbol **cannot carry an arbitrary number of bits** because of **noise**: more levels lie closer together and become indistinguishable. The upper bound is the **Shannon-Hartley theorem**.

^def-the-key-relation

> [!info] Line code (script INFO box)
> The line code specifies the maximum number of signals that can be transmitted via the medium. It is defined by the protocol of the layer used.

### 1.5 Data rate on a noiseless channel: Hartley's law (1924)
> [!definition] Hartley
> $$\text{max. data rate [bit/s]} = 2 \cdot H \cdot \log_2(V)$$
> - **$H$** = channel bandwidth in Hz; **$V$** = number of different symbol values.
> - Valid for a **finite-bandwidth, noiseless** channel.
> - Consequence: with unlimited symbol levels you would get unlimited data rate. Real channels have noise, so Shannon gives the real limit.

^def-hartley

> [!example]- Worked example: Hartley on a phone line
> POTS bandwidth $H = 3100\,\text{Hz}$.
> - Binary ($V = 2$): $2 \cdot 3100 \cdot 1 = \mathbf{6200}\,\textbf{bit/s}$.
> - 16 levels ($V = 16$): $2 \cdot 3100 \cdot 4 = \mathbf{24\,800}\,\textbf{bit/s}$.
> - Levels needed for 56 000 bit/s: $\log_2 V = \dfrac{56\,000}{6200} \approx 9.03$ → $V \approx \mathbf{524}$ levels. Possible without noise; in reality noise forbids it.

### 1.6 Attenuation, noise and the bit error rate
**Attenuation** = signal weakening over distance, on **all** media.
- When the amplitude drops below a threshold, the signal can no longer be interpreted. So attenuation **limits the bridgeable distance**.
- **The higher the frequency, the higher the attenuation.**

**Noise sources:**

| Noise | Cause |
|---|---|
| **Thermal noise** (Nyquist noise) | random motion of electrons; always present |
| **Intermodulation noise** | signals of different frequencies on the same medium produce sums and differences of frequencies |
| **Crosstalk** | mutual interference of **parallel lines** |
| **Impulse noise** | short spikes, e.g. switching, lightning |

Other distortions: **echoes**, **extreme low frequency** (e.g. AC mains), **delay distortion**, plus refraction and reflection.
**Typical noise model: AWGN** = **A**dditive **W**hite **G**aussian **N**oise (also called a Gaussian channel).

**Effects:** noise degrades an analog signal and causes **bit errors** in a digital one. Boosting the amplitude helps but **costs energy** and can **interfere** with others on a shared medium (wireless).

> [!definition] Bit error rate
> $$\text{BER} = \frac{\text{number of erroneous bits}}{\text{number of transmitted bits}}$$

^def-bit-error-rate

| Link type | Typical BER |
|---|---|
| POTS (Plain Old Telephone System) | $2 \cdot 10^{-4}$ |
| Radio link | $10^{-3}$ – $10^{-4}$ |
| Ethernet | $10^{-9}$ – $10^{-10}$ |
| Fiber | $10^{-10}$ – $10^{-12}$ |

Memory hook: **the more "air" in the path, the worse**; fiber is best, radio worst.

### 1.7 Data rate on a noisy channel: Shannon-Hartley
> [!definition] Shannon-Hartley theorem
> $$\text{max. data rate [bit/s]} = H \cdot \log_2\left(1 + \frac{S}{N}\right)$$
> - **$S$** = signal strength (power), **$N$** = noise level (power), **$H$** = bandwidth in Hz.
> - **$S/N$** is the **signal-to-noise ratio (SNR)**, a plain ratio *inside the formula*.
> - SNR is usually quoted in **decibel**, and back:
> $$\text{SNR}_{\text{dB}} = 10 \cdot \log_{10}\left(\frac{S}{N}\right) \qquad \Longleftrightarrow \qquad \frac{S}{N} = 10^{\text{dB}/10}$$
> - It is the basis of **information theory** (Shannon 1948: "reproducing on one side exactly or approximately a message selected on the other side").

^def-shannon-hartley-theorem

> [!warning] The classic trap
> Never put the dB value into Shannon's formula. Convert first: 30 dB → $S/N = 10^3 = 1000$. Useful anchors: **10 dB = 10×, 20 dB = 100×, 30 dB = 1000×, 3 dB $\approx$ 2×**.

> [!example]- Worked example: Shannon on a phone line
> $H = 3000\,\text{Hz}$, $\text{SNR} = 30\,\text{dB}$ → $S/N = 1000$.
> Max rate $= 3000 \cdot \log_2(1001) \approx 3000 \cdot 9.97 \approx \mathbf{29.9}\,\textbf{kbit/s}$.

> [!example]- Worked example: the 33.6k modem (sheet 2, ex. 4, official solution)
> A 33.6k modem uses **trellis coded modulation (TCM)** at **3429 baud**. POTS bandwidth = **3100 Hz**.
> 1. **Bits per symbol** $= \dfrac{33\,600}{3429} \approx 9.8$ → **$\approx 10$ bits per symbol**.
> 2. **Why modulation instead of a line code?** **Broadband transmission is more robust against noise**, and the phone line only passes the voice band (≈ 300–3400 Hz), so a baseband square wave would not get through.
> 3. **Required SNR** (rearrange Shannon):
>    $33\,600 = 3100 \cdot \log_2(1 + S/N)$ → $\log_2(1 + S/N) = \dfrac{33\,600}{3100} \approx 10.84$
>    → $S/N = 2^{10.84} - 1 \approx \mathbf{1830}$ → $\text{SNR} = 10 \cdot \log_{10}(1830) \approx \mathbf{32.6}\,\textbf{dB}$.
> 4. **Signal power** for noise of 0.1 kW: $P_{\text{signal}} = 1830 \cdot 0.1\,\text{kW} = \mathbf{183}\,\textbf{kW}$.

### 1.8 Fourier series and bandwidth
- By **Fourier**, a square wave is a **sum of sine waves**: the **fundamental frequency** plus **harmonics** (integer multiples), here the **3rd, 5th, 7th… order** (odd ones).
- The more harmonics are added, the closer the sum gets to a square wave.
- To transmit a square wave clearly, **at least the fundamental and the 3rd and 5th harmonics** must pass the medium. Without them the edges become rounded.
- In practice the harmonics are **attenuated more** than the fundamental (higher frequency → more attenuation).
- **Bandwidth** (from the medium's point of view) = the **range of frequencies the medium can transmit without interference**.

> [!example]- Why this matters
> Fast square edges need high frequencies. A medium with little bandwidth cuts the harmonics, the square wave turns into a smooth wave, and the receiver may misread bits. This is one reason why bandwidth limits the data rate.

---

## 2. Data encoding in baseband: line codes

> [!definition] Baseband vs. broadband
> | | **Baseband** | **Broadband** |
> |---|---|---|
> | How | data is transmitted **as is** (square-wave levels) on the medium | data is **modulated** onto an analog **carrier** |
> | Needs | a **line code** (which symbol = 0, which = 1) | a **modulation** scheme |
> | Used in | **LANs**, inside a computer | **optical** networks, **radio**, **cable TV** distribution |
> | Notes | needs **high frequencies** to send square waves | several carriers → **several transmissions at once**; better over **long distances** |

^def-baseband-vs-broadband

### 2.1 Requirements on an encoding
An encoding must be:
1. **Robust**: tolerate as much distortion as possible.
2. **Efficient**: achieve the highest possible data rate (more states per symbol = more data).
3. **Synchronized**: keep the receiver in sync. Ways to do that:
   - send an **explicit clock signal**;
   - synchronize at **certain points** (e.g. start of a character);
   - use a **self-synchronizing signal** (e.g. Manchester).

**Why do networks need line codes at all?** Computers are digital; the medium is analog. The line code defines how **binary data is converted into signals** (encoding) and back.

### 2.2 Non-Return-to-Zero (NRZ)
- Logical **0 → low level** (e.g. −5 V), logical **1 → high level** (e.g. +5 V).
- Used by the **CAN bus** (Bosch, 1980s, connects control devices in cars).
- **Advantage:** very **simple and efficient** ($1\ \text{bit} = 1\ \text{symbol}$).
- **Disadvantage:** a long run of identical bits gives a **constant level**, which causes **two problems**:

| Problem | What goes wrong |
|---|---|
| **Baseline wander** | the receiver decides 0/1 by comparing with the **average** of recent signal levels. A long run of equal bits shifts that average, so bits are misread. |
| **Clock recovery** | the receiver derives its clock from **signal transitions**. Without transitions the sender's and receiver's clocks drift apart, so the receiver miscounts how many bits it has seen. |

### 2.3 Manchester code
- Uses **2 signal levels**, but encodes each bit as a **transition in the middle of the bit cell**:
  - logical **1 = rising edge** (low → high);
  - logical **0 = falling edge** (high → low).
- If **two identical bits** follow each other, the signal **changes back to the starting level at the end of the bit cell**.
- **Bit cell** = the time reserved for one bit.
- **Every bit has a level change** → self-clocking, no baseline wander. This is the answer to "which line code guarantees a signal change for each bit?"
- **Cost:** two signal elements per bit → efficiency **50 %**, **$\text{symbol rate} = 2 \times \text{bit rate}$**.
- Used by **10 Mbps Ethernet** (10BASE2, 10BASE-T). **Differential Manchester** was used by early **floppy disks** (sheet 2, ex. 7.2).

> [!example]- Worked example: draw NRZ and Manchester for 0111 0010
> Write each bit cell as (first half | second half). L = low, H = high.
>
> | Bit | 0 | 1 | 1 | 1 | 0 | 0 | 1 | 0 |
> |---|---|---|---|---|---|---|---|---|
> | NRZ | L | H | H | H | L | L | H | L |
> | Manchester | H\|L | L\|H | L\|H | L\|H | H\|L | H\|L | L\|H | H\|L |
>
> NRZ: the three 1s give a long flat high level (no transitions).
> Manchester: a transition **in the middle of every cell**. Between two equal bits (e.g. bits 2→3: …H \| L…) there is an **extra transition at the cell boundary** to get back to the starting level. Between different bits (0→1: …L \| L…) there is none.

---

## 3. Data encoding in broadband: modulation
- The data is put onto a **carrier** $s(t) = A \cdot \sin(2\pi f t + \varphi)$. **Modem = modulator–demodulator.**
- Different carrier frequencies allow **several transmissions at the same time**.

| Scheme | What changes | Advantages | Drawbacks | Typical use |
|---|---|---|---|---|
| **ASK** (amplitude shift keying) | **amplitude A** | technically **easy**; needs **little bandwidth** | **not robust** against distortion | **optical** transmission (low noise) |
| **FSK** (frequency shift keying) | **frequency f** | simple | **wastes frequencies**, needs **a lot of bandwidth** | the **original** method for data on **phone lines** |
| **PSK** (phase shift keying) | **phase φ** | **robust** against distortion | **complex demodulation** | **best generic solution** |

> [!tip] Combining them
> Real modems combine amplitude and phase: **QAM** (quadrature amplitude modulation). Example (sheet 2, ex. 7.1): the late-1980s **V.32** modem ran at **2400 baud** with QAM and **4 bits per symbol** → **9.6 kbit/s**.

---

## 4. Transmission media

### 4.1 Classification
- **Guided** (wired): coaxial, twisted pair (copper), fiber optic (glass).
- **Unguided** (wireless): radio, microwave, infrared, laser; **directed** or **undirected**.

### 4.2 Coaxial cable
- **Concentric** structure: the **inner conductor (core)** carries the signal; the **outer conductor (shield)** is at **ground potential** and fully surrounds it.
- The grounded shield **reduces electromagnetic interference**.
- Sheet 2 solution: coax is essentially **one conductor pair**, so it supports **half-duplex** only; **twisted pair** has several pairs and allows **full-duplex**. This is the "main difference" asked in the exam.

### 4.3 Twisted pair
- Wires are **twisted in pairs**. This protects better against **alternating magnetic fields** and **electrostatic interference** than parallel wires.
- All twisted-pair Ethernet uses **8P8C** plugs and jacks, usually called **RJ45**.
- **Shielding**: the pairs and/or the whole cable can have a **braid (S)** or **foil (F)** shield. Shielding only works if **both ends share the same ground potential**.

| Name | Overall shield | Pair shield |
|---|---|---|
| **UTP** | none | none |
| **F/UTP** (FTP) | foil | none |
| **S/FTP** | braid | foil per pair |

**Categories** (the **weakest component** decides the link's performance):

| Category | Use |
|---|---|
| Cat 1–4 | telephone cables only |
| **Cat 5 / 5e** | most current LANs; **1–2 twists per cm** |
| **Cat 6 / 6A** | up to **10 Gbps over 100 m**; **$\geq 2$ twists per cm** |
| Cat 7 / 7A | **no benefit** over Cat 6A |
| **Cat 8** | data centres, **≈ 30 m** |

- **More twists per cm → less interference (noise).**
- **Thicker cladding → less crosstalk.**

> [!info] Lab (sheet 2, ex. 8): building an S/FTP cable
> Strip 2–3 cm of jacket (do not cut the foil), separate the 4 pairs and untwist **as little as possible** (less crosstalk). Wire both ends with **T568B** for a **straight-through** cable:
> **1 white/orange · 2 orange · 3 white/green · 4 blue · 5 white/blue · 6 green · 7 white/brown · 8 brown.**
> Test with the cable tester (all 8 LEDs on both sides), plug it in, run `sudo dhclient`, open teaching.dahahm.de. One swapped pair = wiremap error.

### 4.4 Fiber-optic cable
- Transfers data with **light** from an **LED or laser**, at wavelengths **850, 1300 or 1550 nm**.
- Light in glass travels at about **200 000 km/s** (the value used in latency tasks).

| Advantages | Drawbacks |
|---|---|
| **high data rates over long distances** | **higher cost** for cabling and active components |
| **no electromagnetic emission** | existing twisted-pair infrastructure **cannot be reused** |
| **insensitive to electromagnetic interference** → lower BER | used only where copper does not give enough bandwidth |

### 4.5 Wireless communication
- The medium is an **electromagnetic wave**; data is **modulated**. Range depends on **signal power and environment**. Can be **directed or undirected**.
- It is a **shared medium**: frequencies must be **allocated**.

**Five challenges of wireless networks:**

| Challenge | Explanation |
|---|---|
| **1. Fading over distance** | signal strength drops in free space and through **walls** and other barriers |
| **2. Exposed terminal** | a node is **prevented from sending** because it is in the transmission range of a **neighbouring transmitter**, although its own transmission would not disturb anyone |
| **3. Hidden terminal** | two devices talking to the **same receiver** (e.g. an AP) **cannot hear each other**, so they send at the same time and collide at the receiver |
| **4. Multipath propagation** | waves are **reflected** and arrive over paths of different lengths; the delayed copies disturb later symbols. Moving objects change the paths. |
| **5. External interference** | **WLAN and Bluetooth** share a spectrum; **motors and microwave ovens** produce noise |

> [!example]- Hidden vs. exposed terminal, in one picture
> Line them up: **A — B — C — D**, each node reaches only its neighbours.
> - **Hidden:** A and C both send to B. A cannot hear C, so carrier sensing says "free" → **collision at B**.
> - **Exposed:** B sends to A. C wants to send to D, hears B and **waits needlessly**, although D is out of B's range.
> CN 04 shows how **MACA (RTS/CTS)** handles both.

**Transmission range vs. interference range** (sheet 2):
- Inside the **transmission range**, a receiver can **decode** the signal correctly.
- Inside the larger **interference range**, the signal cannot be decoded, but it still **disturbs** other transmissions (it is indistinguishable from background noise but adds to it).

**Why attenuation hurts wireless more than wired:** radio energy is **absorbed by different materials** along the way, so the weakening is **less predictable**. A cable has a known, constant attenuation per metre.

**Why still undirected (omnidirectional) antennas?** An AP serves **many users at once**, and users want to **move freely**. Directed links have longer range and fewer problems but only connect fixed points.

### 4.6 The last mile
How do we connect many users cost-efficiently? Mostly by **reusing existing infrastructure**:
- **DSL** over **phone lines**; **cable** over the **TV network**; **3G/4G/5G** cellular networks.
- Others: **powerline** (AC wiring), **satellite**, **wireless** (WiMAX, directed WiFi), **fiber** (needs new infrastructure).

| Technology | Medium | Key facts | Max. rate |
|---|---|---|---|
| **Classical modem** | phone line, as audio | modulates digital data onto the analog voice channel; modem handles signalling; **high error rate** | **56 kbps** |
| **DSL** | phone copper | uses the **whole spectrum** of the copper pair; customer side **DSL modem**, provider side **DSLAM** (DSL Access Multiplexer); modulation **DMT** or **CAP**; rate depends on **distance and cable quality** | **VDSL2: 100 Mbps at 500 m** (up to 30 MHz) |
| **DOCSIS** | TV coax | customer side **cable modem**, provider side **CMTS** (Cable Modem Termination System); channels of 6–8 MHz; **shared medium**; HFC (hybrid fiber/coax) raises rates | **160 down / 20 up** Mbps |
| **3GPP** | radio | GPRS **114 kbps** · UMTS **42 Mbps** · LTE **168 Mbps** · 5G **10 Gbps** (focus on IoT, M2M) | |

> [!example]- Why ISDN (64 kbit/s) beat a 56k modem (sheet 2, ex. 7.3)
> ISDN was **purely digital** (no analog conversion, fewer errors), allowed **channel bundling** ($2 \times 64\,\text{kbit/s}$) and had a **much faster connection setup**.

> [!example]- Captain Crunch (sheet 2, ex. 7.4)
> A toy whistle in Cap'n Crunch cereal boxes produced **2600 Hz**, exactly the **in-band control tone** of AT&T's long-distance network. Whistling into the phone sent control signals → free calls. Physical-layer lesson: **control signals sent in the same band as user data** can be faked by the user.

---

## 5. Technologies

### 5.1 Standardization: IEEE 802
- **IEEE SA** (Standards Association) writes engineering standards; it is a neutral community, not governed by any government.
- The **IEEE 802** family covers **PANs, LANs and MANs**. Important working groups:
  - **802.1** higher-layer LAN protocols (e.g. bridging, STP, VLANs);
  - **802.3 Ethernet**;
  - **802.11 WLAN**;
  - **802.15 WPAN** (e.g. Bluetooth).

### 5.2 Ethernet (IEEE 802.3)
- The Ethernet specification covers the **physical layer and parts of the data link layer**.
- History:
  - **1973**: developed at **Xerox PARC** by **Robert Metcalfe** and others; **2.94 Mbps** over **coax**. Metcalfe showed the principle in a drawing in **June 1976**.
  - **1983**: IEEE draft of **10BASE5** ("thick Ethernet"), standard **1985** as **IEEE 802.3**, **10 Mbps**.
  - **1988**: AT&T **StarLAN 10** → basis of **10BASE-T** (twisted pair).
  - Since the **1990s** the most used wired LAN technology. Today **$>1$ Tbps**, over twisted pair, coax or fiber.
- Cable types for Ethernet: **coaxial, twisted pair, fiber optic**.

### 5.3 WLAN (IEEE 802.11)
- The most used wireless LAN technology; **Wi-Fi** is a **marketing brand**. Current specs allow up to **7 Gbps**.
- **Communication models:**
  - **Infrastructure mode**: clients connect to an **access point (AP)**. Eduroam at the university works this way.
  - **Ad-hoc mode**: clients form a **mesh** network.
- Frequencies: **2.4 GHz** (ISM band, released by the US FCC in **1985**), **5 GHz** (802.11a, n…), also **6 GHz** and **60 GHz** in newer standards.
- **1997**: first standard **802.11**; **1999**: **802.11b** with up to 11 Mbps.

| Standard | Max. (gross) rate | Realistic (net) rate |
|---|---|---|
| 802.11 | 2 Mbps | 1 Mbps |
| 802.11a | 54 Mbps | 20–22 Mbps |
| 802.11b | 11 Mbps | 5–6 Mbps |
| 802.11g | 54 Mbps | 20–22 Mbps |
| 802.11n | 600 Mbps | 200–250 Mbps |
| 802.11ac | 1733 Mbps | 800–850 Mbps |

Rule of thumb: **net ≈ 40–50 % of gross**.

**Non-overlapping channels in 802.11b:**
- **DSSS** modulation, channels **22 MHz wide**, **5 MHz** channel spacing.
- So only **3 (EU, US)** or **4 (Japan)** channels do not overlap: **1, 6, 11** (and **14**, Japan only).
- Good channel planning is crucial in **dense** places: hotels, conference centres, apartment buildings.

**Bluetooth vs. WLAN power:** both use 2.4 GHz, but **WLAN transmits with more power** because it targets **longer ranges** and its devices usually have **fewer energy limits** (Bluetooth is for small battery devices).

**Security:**

| Standard | Facts |
|---|---|
| **WEP** (Wired Equivalent Privacy) | static keys of **40 or 104 bit**; **crackable** in reasonable time because of **predictable protocol headers** |
| **WPA** (1) | based on **RC4**; no longer secure |
| **WPA2** | uses **AES**; secure with a sufficiently long password |
| WPA3 | current generation |

Key distribution: **PSK** (pre-shared key), a **RADIUS** server (**WPA-Enterprise**), or **WPS**.

> [!example]- Worked example: the hotel WLAN scan (sheet 2, ex. 6)
> The scan shows: **Network 1** on ≈ ch. 1–2, **Network 2** on ch. 2, **Network 3** on ch. 3, **Network 4** alone on **ch. 6**, **Networks 5 and 6** both on **ch. 11**.
> 1. **Which one to join?** **Network 4**: good signal level and **no overlap** with other networks → least interference. Networks 5 or 6 are acceptable too.
> 2. **What could stop you?** You **don't have the credentials** (password).
> 3. **Data rate of 802.11b networks 5 and 6?** Net 5–6 Mbps, and the two share channel 11 → about **50 % each → 2.5–3 Mbps**.
> 4. **Badly configured?** **Networks 1, 2 and 3** use **overlapping channels** (1/2/3 interfere with each other). Use only **1, 6, 11 (14)**.

---

## ✍️ Practice (exercise sheet 2 + script summary, answers hidden)

> [!question]- 1. Name the OSI and TCP/IP layers and assign frames, packets, segments and signals. Why are the presentation and session layers rarely used?
> Signals → **physical**, frames → **data link**, packets → **network**, segments → **transport**. Session and presentation functions are usually **built into transport- or application-layer protocols** (e.g. TLS, HTTP), so separate layers are not needed. Layer list: see [[CN 01 Basics#3. Reference models|CN 01 §3]].

> [!question]- 2. How are bit/s and baud related? When are they equal? Can the bit rate be smaller? Why can a symbol not carry arbitrarily many bits?
> **$\text{bit rate} = \text{symbol rate} \times \text{bits per symbol}$.** Equal when **one symbol = one bit**. Smaller when the line code's efficiency is below 100 %, e.g. **Manchester** (2 symbols per bit). Not arbitrarily many bits because of **noise**; the limit is **Shannon-Hartley**.

> [!question]- 3. Why do networks need line codes? How does NRZ work, what are its two problems, and which code changes level for every bit?
> Computers are digital, media are analog: the line code converts **bits into signals**. **NRZ**: 0 = low level, 1 = high level. Problems: **baseline wander** and **clock recovery**. **Manchester** changes level in every bit.

> [!question]- 4. 33.6k modem, 3429 baud, 3100 Hz: bits per symbol? Why modulation? Required SNR? Signal power with 0.1 kW noise?
> **$\approx 10$ bits/symbol** ($33\,600 / 3429 \approx 9.8$). Modulation (broadband) is **more robust against noise**. $S/N = 2^{33\,600/3100} - 1 \approx \mathbf{1830} \approx \mathbf{32.6}\,\textbf{dB}$. $P_{\text{signal}} = 1830 \times 0.1\,\text{kW} = \mathbf{183}\,\textbf{kW}$.

> [!question]- 5. Draw NRZ and Manchester for 1100 1010.
> | Bit | 1 | 1 | 0 | 0 | 1 | 0 | 1 | 0 |
> |---|---|---|---|---|---|---|---|---|
> | NRZ | H | H | L | L | H | L | H | L |
> | Manchester | L\|H | L\|H | H\|L | H\|L | L\|H | H\|L | L\|H | H\|L |
>
> Extra boundary transitions only between **equal** neighbours (1→1 and 0→0).

> [!question]- 6. Shannon drill: a 20 MHz channel with 25 dB SNR. Max. data rate?
> $S/N = 10^{2.5} \approx 316.2$ → $20\,\text{MHz} \cdot \log_2(317.2) \approx 20 \cdot 8.31 \approx \mathbf{166}\,\textbf{Mbit/s}$.

> [!question]- 7. Reverse Shannon: what SNR (ratio and dB) do you need for 100 Mbit/s over 30 MHz?
> $\log_2(1 + S/N) = 100/30 \approx 3.33$ → $S/N = 2^{3.33} - 1 \approx \mathbf{9.08}$ → **$\approx 9.6\,\text{dB}$**.

> [!question]- 8. Hartley drill: 4 kHz noiseless channel, 8 signal levels. Max. rate?
> $2 \cdot 4000 \cdot \log_2 8 = 2 \cdot 4000 \cdot 3 = \mathbf{24}\,\textbf{kbit/s}$.

> [!question]- 9. Compare ASK, FSK and PSK (one pro, one con, a use).
> **ASK**: easy, little bandwidth / not robust / optical. **FSK**: simple / wastes frequencies, much bandwidth / early phone-line modems. **PSK**: robust / complex demodulation / best generic choice.

> [!question]- 10. Which cables can carry Ethernet? Coax vs. twisted pair? Advantages of fiber?
> **Coax, twisted pair, fiber.** Coax = one conductor pair, **half-duplex**; twisted pair allows **full-duplex**. Fiber: **higher bandwidth / data rate over long distances**, **no EM emission, immune to EM interference → lower BER**.

> [!question]- 11. Transmission vs. interference range? Two wireless-only challenges? Why are omnidirectional antennas still used? Why does attenuation hurt wireless more?
> Transmission range: signal **decodable**; interference range: not decodable but **disturbs**. Challenges: **hidden terminal, multipath/fading** (also exposed terminal, interference). Omni: an AP serves **many moving users**. Radio energy is **absorbed by materials** → weakening is **less predictable**.

> [!question]- 12. Two popular LAN technologies? Eduroam's communication model? WLAN frequencies? Bluetooth vs. WLAN power?
> **Ethernet (802.3), WLAN (802.11).** **Infrastructure mode.** **2.4, 5, 6, 60 GHz.** **WLAN** has more power: longer range, fewer energy limits.

> [!question]- 13. Hotel scan: which network, what can block you, rate of the 802.11b networks, which are misconfigured?
> **Network 4** (good signal, no overlap; 5/6 also OK). **Missing credentials.** **2.5–3 Mbps** (5–6 Mbps net shared by two). **Networks 1, 2, 3** overlap; use only **1, 6, 11 (14)**.

> [!question]- 14. Research: V.32 modem scheme? Differential Manchester storage? ISDN vs. 56k? Captain Crunch?
> **QAM, 4 bits/symbol at 2400 baud.** **Early floppy disks.** ISDN: **purely digital, channel bundling, faster connection setup.** A cereal-box whistle at **2600 Hz** = AT&T's in-band control tone.

> [!question]- 15. Script summary: how can data be transmitted over different media? Common media and their properties? Wireless challenges? Bridging the last mile? Common physical-layer technologies?
> Baseband with **line codes** (NRZ, Manchester) or broadband with **modulation** (ASK/FSK/PSK, QAM). Media: **coax** (shielded, half-duplex), **twisted pair** (cheap, categories, RJ45), **fiber** (fast, far, immune, expensive), **wireless** (shared, allocated spectrum). Wireless: **fading, exposed/hidden terminal, multipath, interference**. Last mile: **modem, DSL (DSLAM), DOCSIS (CMTS), 3GPP**. Technologies: **Ethernet (802.3)**, **WLAN (802.11)**.

## ✅ Can I…?
- [ ] define signal, period, frequency, amplitude, phase; explain sampling, quantization and coding
- [ ] relate **bit rate and baud** and answer the three "when" questions
- [ ] compute **Hartley** and **Shannon** rates, convert **dB ↔ ratio**, and solve the **33.6k modem** task backwards
- [ ] list noise types, explain **AWGN** and the **BER** values per link type
- [ ] explain why a square wave needs the 3rd and 5th harmonics
- [ ] draw **NRZ** and **Manchester** for any bit string, and explain **baseline wander** and **clock recovery**
- [ ] compare **ASK / FSK / PSK** and baseband vs. broadband
- [ ] compare **coax, twisted pair, fiber**; name cable categories and shield types
- [ ] explain the **5 wireless challenges**, especially **hidden vs. exposed terminal**
- [ ] describe the last-mile technologies with their devices (**DSLAM, CMTS**) and rates
- [ ] state Ethernet and WLAN history, the **802.11 rate table**, **channels 1/6/11**, WEP vs. WPA2

## 🔗 Sources
Script: [compnet-ws26-03.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-03.pdf) · Sheet 2 · Solutions: [compnet-ws26-exercise-04.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-04.pdf) · Previous: [[CN 01 Basics]] · Next: [[CN 03 Data Link Framing and Switching]] · [[CN Formula Sheet]] · Plan: [[00 CompNet Plan]]
