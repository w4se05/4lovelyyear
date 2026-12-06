---
course: Computer Networks
type: practice
title: Every formula and calculation type, with method, traps and fresh drills
tags: [cn, practice, formulas]
---

# CN Formula Sheet

> [!info] How to use this
> - Every calculation type from scripts 02–05 and sheets 1–3, in one place.
> - Each block: **formula → method → trap → a fresh drill** (answer hidden, checked with a script).
> - Do the drills closed-book with a calculator. Wrong answer → write it in the Error Log.
> - New chapters (network layer: subnetting etc.) will be added here when they are taught.

---

## 1. Units first
| Rule | Value |
|---|---|
| Data rates are **decimal** | 1 kbps = 10³, 1 Mbps = 10⁶, 1 Gbps = 10⁹ bit/s |
| File sizes: decimal or binary? | **KB/MB/GB/PB = 10³ⁿ B**; **KiB/MiB/GiB/PiB = 2¹⁰ⁿ B** |
| Bytes ↔ bits | × 8 / ÷ 8 |
| Speed of light | c = 299 792 458 m/s (≈ 3·10⁸) |
| Velocity factor | vacuum 1 · twisted pair 0.6 · fiber 0.67 · coax 0.77 |
| Light in fiber (Hahm's tasks) | ≈ 200 000 km/s = 2·10⁸ m/s |

---

## 2. Latency and the bandwidth-delay product ([[CN 01 Basics]] §1.9)
> [!definition] Formulas
> - **Latency = propagation + transmission + waiting**
> - **Propagation = distance / (c × velocity factor)**
> - **Transmission = size [bit] / rate [bit/s]** (= 0 for a single bit)
> - **Waiting** = buffering in devices (0 on a direct line; per forwarding station otherwise)
> - **Bits on the line = rate × propagation delay**

> [!warning] Traps
> - n stations in a chain → **n − 1 forwarding steps**.
> - Doubling the rate halves only the **transmission** part.
> - At high rates **propagation dominates**.

> [!question]- Drill 1: 1500-byte frame, 100 Mbps, 2 km of twisted pair, direct line. Latency?
> Propagation = 2000 / (0.6 · 299 792 458) ≈ **11.1 µs**. Transmission = 12 000 bit / 10⁸ = **120 µs**. Latency ≈ **131.1 µs**.

> [!question]- Drill 2: 1 Gbps link, 10 ms propagation delay. Bits on the line?
> 10⁹ · 0.01 = **10⁷ bit = 1.25 MB**.

> [!question]- Drill 3: 5000 km fiber (2·10⁸ m/s), 1 kB message at 1 Mbps. Which part dominates?
> Propagation **25 ms**, transmission 8000 / 10⁶ = **8 ms** → **propagation dominates**; latency **33 ms**.

---

## 3. Transfer time ([[CN 01 Basics]] §1.9)
> [!definition] Formula
> **t = size [bit] / rate [bit/s]**

> [!question]- Drill 4: a 4 GiB file over 50 Mbit/s?
> 4 · 2³⁰ · 8 = 34 359 738 368 bit / 5·10⁷ ≈ **687.2 s ≈ 11 min 27 s**.

---

## 4. Bit rate, symbol rate, Hartley, Shannon ([[CN 02 Physical Layer]] §1.4–1.7)
> [!definition] Formulas
> - **bit rate = symbol rate × log₂V** (V = number of symbol values)
> - **Hartley** (noiseless): **R = 2 · H · log₂V**
> - **Shannon-Hartley** (noisy): **R = H · log₂(1 + S/N)**
> - **dB:** SNR_dB = 10 · log₁₀(S/N) ⇔ **S/N = 10^(dB/10)**
> - Reverse Shannon: **S/N = 2^(R/H) − 1**
> - Power: **P_signal = S/N × P_noise**

> [!warning] Traps
> - **Never put dB into Shannon.** Convert first. 10 dB = 10×, 20 dB = 100×, 30 dB = 1000×, 3 dB ≈ 2×.
> - **log₂x = ln x / ln 2** (or log₁₀x / 0.301) on a calculator without log₂.
> - Bits per symbol must be a whole number in practice → round **up** (33 600 / 3429 ≈ 9.8 → 10).
> - Manchester: **baud = 2 × bit rate**.

> [!question]- Drill 5: 16-QAM (16 symbol values) at 2400 baud. Bit rate?
> log₂16 = 4 → **9600 bit/s**.

> [!question]- Drill 6: noiseless 3 kHz channel with 4 levels; then the same channel with 20 dB SNR.
> Hartley: 2 · 3000 · 2 = **12 kbit/s**. Shannon: S/N = 100 → 3000 · log₂101 ≈ **19.97 kbit/s**.

> [!question]- Drill 7: 1 MHz channel, 20 dB. Max. rate?
> 10⁶ · log₂(101) ≈ **6.66 Mbit/s**.

> [!question]- Drill 8: S/N = 500. In dB?
> 10 · log₁₀500 ≈ **27 dB**.

> [!question]- Drill 9 (gold): 33.6k modem, 3429 baud, H = 3100 Hz, noise 0.1 kW.
> **≈ 10 bit/symbol**; S/N = 2^(33 600/3100) − 1 ≈ **1830 ≈ 32.6 dB**; P_signal = **183 kW**.

---

## 5. Ethernet numbers ([[CN 03 Data Link Framing and Switching]] §3)
> [!definition] Formulas and sizes
> - Frame: preamble 7 + SFD 1 + dst 6 + src 6 + (VLAN 4) + type 2 + payload 46–1500 + FCS 4.
> - **Min. 72 B** (64 B without preamble/SFD) · **max. 1526 B** (1530 with VLAN) · **MTU 1500 B**.
> - **Interframe gap = 96 bit times = 96 / rate.**
> - MAC address: 48 bit, OUI 24 bit → 2²⁴ = 16 777 216 devices per OUI.

> [!question]- Drill 10: interframe gap at 10 Gbps?
> 96 / 10¹⁰ s = **9.6 ns**.

> [!question]- Drill 11: payload of 20 bytes in an Ethernet frame. How many pad bytes?
> Minimum payload 46 → **26 pad bytes**.

---

## 6. Framing: stuffing ([[CN 03 Data Link Framing and Switching]] §2)
> [!definition] Rules
> - **BISYNC:** in the payload, ETX → `10 03`, DLE → `10 10`. A bare `03` ends the payload.
> - **HDLC:** flag `01111110`. After **five 1s** insert a **0**; the counter restarts after the stuffed 0.

> [!question]- Drill 12: bit-stuff `1111 1111 1111 1111` (16 ones).
> `11111 0 11111 0 11111 0 1` → **1111101111101111101** (19 bits, 3 stuffed).

> [!question]- Drill 13: payload area `10 10 41 10 03 42` before the final `03`. Payload?
> `10 10` → 10, `41`, `10 03` → 03, `42` → **10 41 03 42**.

---

## 7. Error control ([[CN 04 Data Link MAC and Error Control]] §4)
> [!definition] Formulas
> - **Hamming distance** of two words = number of 1s in their XOR. Of a code = the minimum over all pairs.
> - **Detect k: d = k + 1. Correct k: d = 2k + 1.** (d detects d − 1, corrects ⌊(d − 1)/2⌋.)
> - **Parity:** even → total number of 1s even.
> - **CRC:** degree r = generator bits − 1 → append r zeros → XOR-divide → remainder (r bits, pad with 0s) → append. Receiver: remainder 0 = OK. Detects **all bursts ≤ r**.
> - **ALOHA max. throughput:** pure 1/(2e) ≈ **18.4 %**, slotted 1/e ≈ **36.8 %**.

> [!question]- Drill 14: Hamming distance of 10110110 and 11100011?
> XOR = 01010101 → **4**.

> [!question]- Drill 15: CRC, payload 101110, generator 1001.
> Remainder **011** → send **101110011**.

> [!question]- Drill 16: CRC, payload 1101011011, generator 10011.
> Remainder **1110** → send **11010110111110**.

> [!question]- Drill 17: which d is needed to correct 2 errors? What can d = 6 do?
> **d = 5.** d = 6 detects **5**, corrects **2**.

---

## 🔗 Links
[[CN 01 Basics]] · [[CN 02 Physical Layer]] · [[CN 03 Data Link Framing and Switching]] · [[CN 04 Data Link MAC and Error Control]] · [[00 CompNet Plan]]
