---
title: Every OS calculation type, with method and fresh drills
course: Operating Systems
type: practice
up: "[[00 OpSys Plan]]"
tags:
  - os
  - practice
---

# OS Calculations — every calculation type in one place

> [!abstract] How to use this page
> Each section has: **the formula or method** (copy it onto the A4 sheet if it's not obvious), **where the worked example lives** in the notes, and **one fresh drill with new numbers** (answer hidden).
> Exam routine: write the method line first, then the numbers. Most lost points come from **skipped steps** (rounding up in buddy, counting first loads as hits, forgetting arrival times).

| # | Type | Slide set / note |
|---|---|---|
| 1 | Units and powers of two | all |
| 2 | Address bus, data bus, transfer rate | [[OS 03 Computer Architecture, IO and Storage]] |
| 3 | HDD: rotational latency, access time, CHS capacity | [[OS 04 HDD, SSD and RAID]] |
| 4 | RAID net capacity and XOR parity | [[OS 04 HDD, SSD and RAID]] |
| 5 | First / next / best fit | [[OS 05 Memory Management]] |
| 6 | Buddy allocation trace | [[OS 05 Memory Management]] |
| 7 | Real-mode address | [[OS 05 Memory Management]] |
| 8 | Paging: translation, page-table size, multi-level split | [[OS 05 Memory Management]] |
| 9 | Page replacement tables (OPT, LRU, LFU, FIFO), Belady | [[OS 05 Memory Management]] |
| 10 | File systems: cluster waste, block groups, FAT limits, extents, little-endian | [[OS 06 File Systems]] |
| 11 | Scheduling Gantt charts (RR, FCFS, priority, EDF) | [[OS 08 Scheduling]] |
| 12 | EEVDF lag | [[OS 08 Scheduling]] |
| 13 | Deadlock detection with matrices | [[OS 09 Synchronization, Deadlocks and IPC]] |
| 14 | Semaphore placement (producer/consumer pattern) | [[OS 09 Synchronization, Deadlocks and IPC]] |

---

## 1. Units and powers of two
| Power | Value | Name |
|---|---|---|
| $2^{10}$ | 1024 | K (kibi) |
| $2^{20}$ | $1\,048\,576$ | M |
| $2^{30}$ | $\approx 1.07 \cdot 10^9$ | G |
| $2^{40}$ | | T |
| $2^{50}$ | | P |
| $2^{60}$ | | E |

- **Bytes from bits:** $\div 8$.
- **One hex digit = 4 bits**, two hex digits = 1 byte.
- **Number of addresses with $n$ bits $= 2^n$.** So 16-bit → 64 KB, 20-bit → 1 MB, 24-bit → 16 MB, 32-bit → 4 GB, 48-bit → 256 TB, 64-bit → 16 EB.
- **$\log_2$ of a size:** $4\,\text{KB} = 2^{12}$ → 12 offset bits; 8 KB → 13; 16 KB → 14.

---

## 2. Address bus, data bus, transfer rate
> [!definition] Method
> - **Addressable memory** $= 2^{\text{address lines}}$ bytes. To go the other way, **$\text{lines needed} = \log_2(\text{bytes})$**.
> - **Bytes per transfer** $= \text{data-bus lines} / 8$.
> - **Transfer rate** $= \text{bytes per transfer} \times \text{clock rate}$.

> [!question]- Drill: (a) 40 address lines → max memory? (b) 8 GB byte-wise → how many lines? (c) 32-bit data bus at 133 MHz → max rate?
> (a) $2^{40}\,\text{B} =$ **1 TB**. (b) $8\,\text{GB} = 2^{33}$ → **33 lines**. (c) $4\,\text{B} \times 133 \cdot 10^6\,/\text{s} = \mathbf{532}\,\textbf{MB/s}$.

---

## 3. HDD timing and CHS
> [!definition] Method
> - **Average rotational latency [ms]** $= \dfrac{30\,000}{\text{RPM}}$, i.e. half a rotation: $\dfrac{60\,000\,\text{ms/min} \times 0.5}{\text{RPM}}$.
> - **Access time** $= \text{average seek time} + \text{average rotational latency}$.
> - **CHS capacity** $= \text{cylinders} \times \text{heads} \times \text{sectors per track} \times 512\,\text{B}$.
>   - One track $= \text{spt} \times 512$.
>   - One surface $= \text{cylinders} \times \text{spt} \times 512$.

> [!question]- Drill: (a) 10 000 RPM, 4 ms seek → latency and access time? (b) 1024 cylinders, 16 heads, 63 sectors/track → capacity?
> (a) $30\,000 / 10\,000 = \mathbf{3}\,\textbf{ms}$; access $= 4 + 3 = \mathbf{7}\,\textbf{ms}$.
> (b) $1024 \times 16 \times 63 \times 512 = \mathbf{528\,482\,304}\,\textbf{B} \approx \mathbf{504}\,\textbf{MB}$. That's the classic old BIOS/IDE limit.

---

## 4. RAID
> [!definition] Method
> | Level | Net capacity ($n$ equal drives of size $S$) | Failures survived |
> |---|---|---|
> | 0 | $n \cdot S$ | 0 |
> | 1 | $S$ (the smallest drive) | $n - 1$ |
> | 5 | $(n - 1) \cdot S$ | 1 |
> | 6 | $(n - 2) \cdot S$ | 2 |
>
> **Parity** $P = D_1 \oplus D_2 \oplus \dots \oplus D_k$ (bitwise XOR; the result is 1 if the number of 1s is odd). **A lost block = XOR of all remaining blocks including P.**

> [!question]- Drill: (a) 5 drives × 4 TB → net capacity for RAID 0, 1, 5, 6? (b) $D_1 = 1101$, $D_2 = 0011$, $D_3 = 1000$ → parity? Then $D_3$'s drive fails: rebuild it.
> (a) RAID 0 **20 TB** · RAID 1 **4 TB** · RAID 5 **16 TB** · RAID 6 **12 TB**.
> (b) $1101 \oplus 0011 = 1110$; $1110 \oplus 1000 = \mathbf{P = 0110}$. Rebuild: $D_1 \oplus D_2 \oplus P = 1101 \oplus 0011 \oplus 0110 = \mathbf{1000}$ ✓.

---

## 5. First / next / best fit
> [!definition] Method
> - Write the free blocks with their index; mark the **last allocated** block.
> - **First fit:** the first free block $\geq$ request, **from the start**.
> - **Next fit:** the first free block $\geq$ request, **after the last allocation** (wrap around if needed).
> - **Best fit:** the **smallest** free block $\geq$ request (scans everything).

> [!question]- Drill: blocks 0–7 = 8 free · 12 occupied · 25 free · 5 occupied (**last assigned**) · 18 free · 30 free · 10 occupied · 20 free. Request **19 MB**.
> First fit → **block 2 (25)** · Next fit → after block 3: 18 is too small → **block 5 (30)** · Best fit → candidates 25, 30, 20 → **block 7 (20)**.

---

## 6. Buddy allocation
> [!definition] Method
> 1. **Round the request up to a power of two** (65 → 128, 130 → 256).
> 2. Take the **leftmost** free block of that size. If there is none, split the smallest larger free block **in halves repeatedly**; the left half is used.
> 3. **Free:** if the freed block's **buddy (the other half of the same split)** is free, merge them; repeat upwards.
> 4. If there is no free block big enough → **the request is impossible**. Say so explicitly. Neighbours that aren't buddies don't merge.
> Draw one line per operation (see the 1024 KB table in [[OS 05 Memory Management]]).

> [!question]- Drill: 512 KB memory. 100 KB → A · 60 KB → B · 200 KB → C · free A · 120 KB → D. Draw the memory after each step.
> | Operation | Memory (left → right) |
> |---|---|
> | start | 512 |
> | A 100 → 128 | **A 128** · 128 · 256 |
> | B 60 → 64 | A 128 · **B 64** · 64 · 256 |
> | C 200 → 256 | A 128 · B 64 · 64 · **C 256** |
> | free A | **128** · B 64 · 64 · C 256 (no merge: A's buddy, the 128 at offset 128, is split and B is in it) |
> | D 120 → 128 | **D 128** · B 64 · 64 · C 256 |

---

## 7. Real-mode address
> [!definition] Method
> $$\text{physical address} = \text{segment} \times 16 + \text{offset}$$
> In hex, $\times 16$ means **append a 0**, then add the offset.

> [!question]- Drill: segment 0xB800, offset 0x0020? And segment 0x1000, offset 0xFFFF?
> $\texttt{0xB8000} + \texttt{0x20} = \mathbf{\texttt{0xB8020}}$. $\texttt{0x10000} + \texttt{0xFFFF} = \mathbf{\texttt{0x1FFFF}}$.

---

## 8. Paging
> [!definition] Method
> - **Offset bits** $= \log_2(\text{page size})$. The remaining high bits are the page number.
> - **Translation:** look up the page number in the page table → **replace the page-number bits by the physical page number, keep the offset**.
> - **Page-table size** $= \dfrac{\text{virtual address space}}{\text{page size}} \times \text{entry size}$.
> - **IA-32 two-level split 10 / 10 / 12:**
>   - top 10 bits → page directory index;
>   - next 10 bits → page table index;
>   - last 12 bits → offset.

> [!question]- Drill: (a) 32-bit addresses, 8 KB pages, 4-byte entries → page-table size? (b) 16-bit virtual addresses, 4 KB pages, page table maps page 3 → frame 9. Translate 0x3A7F. (c) Split 0x00C02ABC into 10/10/12.
> (a) $2^{32} / 2^{13} = 2^{19}$ entries $\times\ 4\,\text{B} =$ **2 MB**.
> (b) 12 offset bits → page = 0x3, offset = 0xA7F → **0x9A7F**.
> (c) 0x00C02ABC = `0000000011 0000000010 101010111100` → directory index **3**, table index **2**, offset **$\texttt{0xABC} = 2748$**.

---

## 9. Page replacement tables
> [!definition] Method (one table per strategy)
> 1. Columns = requests; rows = frames. **The first loads are misses.**
> 2. Hit → mark ✓.
>    - FIFO: nothing changes.
>    - **LRU:** the page becomes the most recent.
>    - **LFU:** its counter +1.
> 3. Miss with full frames → evict the victim **in the frame where it sits**:
>    - **FIFO:** the page loaded earliest;
>    - **LRU:** the page used longest ago;
>    - **LFU:** the lowest counter, ties broken by FIFO; the counter starts at 1 on load and resets on eviction;
>    - **OPT:** the page used **furthest in the future** (never again = best victim; tie → FIFO).
> 4. **$\text{Hit rate} = \dfrac{\text{hits}}{\text{requests}}$, $\text{miss rate} = 1 - \text{hit rate}$.**
> 5. **Belady:** with FIFO, more frames can produce **more** misses (sequence 3 2 1 0 3 2 4 3 2 1 0 4: 3 frames 25 %, 4 frames 16.7 %).

> [!question]- Drill: 3 frames, requests **7 0 1 2 0 3 0 4 2 3 0 3 2**. Hits with FIFO, LRU, OPT?
> **FIFO: $3$ hits $/\ 13$** (23.1 %)
> ```
> F1  7 7 7 2 2 2 2 4 4 4 0 0 0
> F2  - 0 0 0 0 3 3 3 2 2 2 2 2
> F3  - - 1 1 1 1 0 0 0 3 3 3 3
> ```
> Hits: 0 (5th), 3 (12th), 2 (13th).
>
> **LRU: $4$ hits $/\ 13$** (30.8 %)
> ```
> F1  7 7 7 2 2 2 2 4 4 4 0 0 0
> F2  - 0 0 0 0 0 0 0 0 3 3 3 3
> F3  - - 1 1 1 3 3 3 2 2 2 2 2
> ```
> Hits: 0, 0, 3, 2.
>
> **OPT: $6$ hits $/\ 13$** (46.2 %)
> ```
> F1  7 7 7 2 2 2 2 2 2 2 2 2 2
> F2  - 0 0 0 0 0 0 4 4 4 0 0 0
> F3  - - 1 1 1 3 3 3 3 3 3 3 3
> ```
> $\text{OPT} \geq \text{LRU} \geq \text{FIFO}$ here, as expected.

---

## 10. File-system numbers
> [!definition] Method
> - **Clusters needed** $= \left\lceil \dfrac{\text{file size}}{\text{cluster size}} \right\rceil$; **waste** $= \text{clusters} \times \text{cluster size} - \text{file size}$.
> - **ext block group** $= 8 \times \text{cluster size (bytes)}$ clusters; size $= \text{that} \times \text{cluster size}$.
> - **FAT max file-system size** $= \text{number of clusters} \times \text{cluster size}$. FAT12: $2^{12} \times 4\,\text{KB} = 16\,\text{MB}$. FAT16: $65\,524 \times \text{cluster size}$. FAT32: $2^{28}$ clusters, but files max 4 GB (4-byte size field).
> - **ext2/3 direct reach** $= 12 \times \text{cluster size}$. **ext4** reaches $4$ extents $\times\ 128\,\text{MB} =$ **512 MB** with 4 KB clusters.
> - **Little-endian:** reverse the byte order, then convert. `14 00` → $\texttt{0x0014} = 20$.

> [!question]- Drill: (a) 13 KB file, 4 KB clusters → clusters and waste? (b) 1 KB clusters → block group size? (c) FAT16 with 32 KB clusters → max size? (d) `34 12 00 00` little-endian = ?
> (a) $\lceil 13/4 \rceil = 4$ **clusters = 16 KB → 3 KB waste**. (b) $8 \times 1024 = 8192$ clusters $\times$ 1 KB = **8 MB**. (c) $65\,524 \times 32\,\text{KB} \approx$ **2 GB**. (d) $\texttt{0x00001234} = \mathbf{4660}$.

---

## 11. Scheduling Gantt charts
> [!definition] Method
> 1. Write the order:
>    - **FCFS** = by arrival;
>    - **priority** = highest priority first (check whether a high value means high priority);
>    - **EDF** = earliest deadline first;
>    - **RR** = cycle through the queue, one quantum each, and **drop finished processes**.
> 2. Draw 1-ms boxes and note each **finish time**.
> 3. **$\text{Runtime} = \text{finish} - \text{arrival}$. $\text{Waiting time} = \text{runtime} - \text{CPU time}$.**
> 4. Averages; check that $\overline{\text{runtime}} - \overline{\text{waiting time}} = \overline{\text{CPU time}}$.

> [!question]- Drill: A 3 ms, B 6 ms, C 2 ms, D 4 ms, all ready at 0. Priorities A 2, B 4, C 1, D 3 (high value = high). RR ($q = 1$), FCFS and priority?
> **RR $q = 1$:** `ABCD ABCD AB D B D BB` → finish C 7, A 9, D 13, B 15.
> Runtimes A 9, B 15, C 7, D 13 → avg **11 ms**. Waits 6, 9, 5, 9 → avg **7.25 ms**.
>
> **FCFS:** `AAA BBBBBB CC DDDD` → finish 3, 9, 11, 15 → avg runtime **9.5 ms**. Waits 0, 3, 9, 11 → avg **5.75 ms**.
>
> **Priority (B D A C):** `BBBBBB DDDD AAA CC` → finish B 6, D 10, A 13, C 15 → avg runtime **11 ms**. Waits A 10, B 0, C 13, D 6 → avg **7.25 ms**.
>
> (Check: avg CPU time $= 15/4 = 3.75 = 11 - 7.25$ ✓.)

---

## 12. EEVDF lag
> [!definition] Method
> With $n$ processes and slice $T$, each process **earns $T/n$** per slice, and the one that ran **pays $T$**.
> - **$\text{lag} \geq 0$ → eligible**; $\text{lag} < 0$ → not eligible.
> - The sum of all lags $= 0$.

> [!question]- Drill: 2 processes A, B, slice 20 ms, both lag 0. A runs one slice, then B runs one slice, then A again. Lags after each step?
> Fair share per slice = 10 ms each.
> - After A: $A = 10 - 20 = \mathbf{-10}$, $B = \mathbf{+10}$ → only B eligible.
> - After B: $A = -10 + 10 = \mathbf{0}$, $B = 10 + 10 - 20 = \mathbf{0}$ → both eligible.
> - After A: **A −10, B +10.**

---

## 13. Deadlock detection with matrices
> [!definition] Method
> 1. **$A = E - (\text{column sums of } C)$.**
> 2. Find a process with **$R$ row $\leq A$ in every column** → it can finish → **$A \mathrel{+}= \text{its } C \text{ row}$**, cross it out.
> 3. Repeat. **All crossed out → no deadlock.** Otherwise the remaining processes are **deadlocked**.
> Write A after every step; that's where the marks are.

> [!question]- Drill 1: E = (5 3 4). C = [1 1 0 / 2 0 1 / 0 1 2]. R = [2 1 1 / 1 1 2 / 3 0 1]. Deadlock?
> $\sum C = (3\ 2\ 3)$ → **$A = (2\ 1\ 1)$**.
> - **P1 (2 1 1) fits** → $A = (3\ 2\ 1)$.
> - P2 (1 1 2) no (class 3). **P3 (3 0 1) fits** → $A = (3\ 3\ 3)$.
> - **P2 fits** → $A = (5\ 3\ 4)$ → **no deadlock**. Order: P1, P3, P2.

> [!question]- Drill 2: same E and C, but R = [2 2 1 / 1 1 2 / 3 0 3]. Deadlock?
> $A = (2\ 1\ 1)$: P1 needs 2 of class 2 (1 free) ✗; P2 needs 2 of class 3 (1 free) ✗; P3 needs 3 of class 1 (2 free) ✗ → **deadlock of P1, P2, P3**.

---

## 14. Semaphore placement
> [!definition] Pattern
> - **Count free capacity** with a semaphore initialized to the **capacity**; **count items** with one initialized to **0**; use a **binary semaphore (1)** for exclusive access.
> - Producer: **P(free) → P(mutex) → work → V(mutex) → V(items)**.
> - Consumer: **P(items) → P(mutex) → work → V(mutex) → V(free)**.
> - Taking $k$ items means **$k \times P$**; putting $k$ means **$k \times V$**.
> - **Never wait on a counting semaphore while holding the mutex.**

> [!question]- Drill: a parking lot with 20 spaces and a single-lane entrance that only one car can use at a time. Semaphores and operations for a car?
> `spaces = 20`, `entrance = 1`.
> Car: **P(spaces)** (wait for a free space) → **P(entrance)** → drive in → **V(entrance)** → park … leave: **P(entrance)** → drive out → **V(entrance)** → **V(spaces)**.
> Waiting for a space *before* taking the entrance prevents blocking the lane while the lot is full.

## 🔗 Links
[[00 OpSys Plan]] · [[OS Shell Reference]] · [[OS A4 Sheet Draft]]
