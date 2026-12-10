---
title: Hard Disk Drives, Solid State Drives and RAID
aliases:
  - OS 04
course: Operating Systems
code: OS 04
type: note
lecture: 4
source: WS2627/OpSys/Slides/bts_WS2627_slideset_04_en.pdf
sheet: 4
status:
up: "[[00 OpSys Plan]]"
prev: "[[OS 03 Computer Architecture, IO and Storage]]"
next: "[[OS 05 Memory Management]]"
clueless: "[[OS 04 HDD, SSD and RAID - Clueless]]"
cards:
  - "[[OS-04 HDD SSD RAID]]"
tags:
  - os
  - note
---

# OS 04 — Hard Disk Drives, Solid State Drives and RAID

> [!nav] ↑ [[00 OpSys Plan|Plan]] · ← [[OS 03 Computer Architecture, IO and Storage|OS 03]] · → [[OS 05 Memory Management|OS 05]] · 🐣 [[OS 04 HDD, SSD and RAID - Clueless|Clueless version]] · 🃏 [[OS-04 HDD SSD RAID|Cards OS-04]]

> [!abstract] The big picture
> Secondary storage comes in two technologies. **HDDs** are mechanical (rotating platters, moving heads): cheap and big, but slow, because the arm must **seek** and the disk must **rotate** to the right sector. **SSDs** store data as **charges in flash cells**: fast and robust, but cells survive only a limited number of **program/erase cycles**, and writes/erases work only on whole **pages/blocks**.
> Single drives are limited in speed, capacity and reliability, so several drives are combined into a **RAID**, which looks like one big drive to the OS. The **RAID level** decides how data (and parity) is distributed.

> [!info] Exam focus
> - ==Storage ≈ 7 points== in WS24/25. Typical: define sector / track / cylinder / cluster; ==CHS capacity== calculations; ==average rotational latency== from the RPM; why HDD latency can't be improved indefinitely; SSD advantages/drawbacks; ==NOR vs. NAND==; SLC/MLC/TLC; wear levelling; ==RAID 0/1/5== tick boxes, net capacity, drives allowed to fail, parity by ==XOR==, "RAID replaces backup?", hardware vs. software RAID.
> - Calculations: ==CHS capacity== (sheet 4 ex. 2), **$30{,}000 / \text{RPM}$==, ==RAID net capacity==, ==XOR parity recovery**. All on the [[OS Calculations]] page too.
> - You can skip: transistor voltages (but know the idea: floating gate, tunnelling, insulator wears out), RAID 2 details, latency history tables, `mdadm` syntax.

---

## 1. Hard disk drives (HDD)
- Compared with main memory, HDDs are about **100× cheaper per bit** and offer about **100× more capacity**, but access is about **1000× slower**.
- **Why slow? HDDs are mechanical.** One or more **platters** rotate at **4200, 5400, 7200, 10,800 or 15,000 RPM**. For **each side of each platter** there is an **arm with a read/write head**, which detects and changes the magnetisation; the head flies about **20 nm** above the disk.
- HDDs have a **cache** (usually $\leq$ 32 MB) that buffers reads and writes.

### 1.1 Logical structure
> [!definition] Track, cylinder, sector, cluster
> - **Track:** the platter surfaces are magnetised in **circular tracks** by the heads.
> - **Cylinder:** **all tracks on all disks at one arm position**.
> - **Sector (= block):** tracks are divided into logical units (**segments of a circle**). Typically **512 bytes payload**. Sectors are **the smallest addressable units of HDDs**. To modify data, the **whole sector is read and rewritten**.
> - **Cluster:** a **group of sectors with a fixed size**, e.g. 4 or 8 KB. In modern OSs' file systems, **clusters are the smallest addressable unit** (→ [[OS 06 File Systems|OS 06]]).

^def-track-cylinder-sector-cluster

> [!tip] Hierarchy to draw
> platter → surface (one head each) → **track** (ring) → **sector** (piece of the ring) · same track number on all surfaces = **cylinder** · several sectors together = **cluster**.

### 1.2 Addressing: CHS and LBA
> [!definition] Cylinder-Head-Sector (CHS) addressing
> Used by HDDs with **$\leq 8$ GB**. The PATA interface and the BIOS offer only:
> - **10 bits for cylinders** → up to **1024** (cylinder 0 is used),
> - **8 bits for heads** → up to **255** (head 0 is used),
> - **6 bits for sectors per track** → up to **63** (**sector 0 is not used**).
> Maximum: **$1024 \times 255 \times 63 \times 512\,\text{B} = 8{,}422{,}686{,}720\,\text{B} = 7.844\,\text{GB}$** ($\div 1024^3$).
> **No 2.5" or 3.5" HDD has more than 16 heads**, so these were **logical heads**: the geometry the drive reports is not the physical one.

^def-cylinder-head-sector-chs-addressing

> [!definition] Logical Block Addressing (LBA)
> Used by HDDs **$>$ 7.844 GB**. **All sectors are numbered consecutively, starting at 0.**
> Why it's better: with CHS **every track has the same number of sectors**, so capacity is **wasted**, because the outer tracks are longer and could hold more sectors. LBA doesn't have this drawback.

^def-logical-block-addressing-lba

### 1.3 Access time
> [!definition] Access time = average seek time + average rotational latency
> - **Average seek time:** the time the **arm needs to reach the desired track**. Modern HDDs: **5–15 ms**.
> - **Average rotational latency:** the delay until the **required sector rotates under the head**. Depends **only on the rotational speed**. Modern HDDs: **2–7.1 ms**.

^def-access-time-average-seek-time-average-ro

$$\text{Average rotational latency [ms]} = \frac{1000\,\tfrac{\text{ms}}{\text{s}} \cdot 60\,\tfrac{\text{s}}{\text{min}} \cdot 0.5}{\text{RPM}} = \frac{30{,}000}{\text{RPM}}$$

**Why 0.5?** Once the head is on the right track, you wait **on average half a rotation** for the sector.

> [!example]- Worked example: rotational latency and access time
> - 7200 RPM → $30{,}000 / 7200 = \mathbf{4.17}\,\textbf{ms}$. 5400 RPM → **5.56 ms**. 15,000 RPM → **2 ms**. 4200 RPM → **7.14 ms** (the slide's 7.1 ms upper bound).
> - A 7200-RPM drive with 9 ms average seek time: access time $\approx 9 + 4.17 = \mathbf{13.17}\,\textbf{ms}$.

> [!example]- Worked example: CHS geometry (sheet 4, ex. 2)
> Label: *WD Caviar 64AA, 13,328 cyl, 15 heads, 63 spt, 6448.6 MB*. Sector = 512 bytes. Cylinders = tracks per surface.
> - **One surface:** $13{,}328 \times 63 \times 512 = \mathbf{429{,}907{,}968}\,\textbf{B}$. (Both sides of one platter: 859,815,936 B.)
> - **One track:** $63 \times 512 = \mathbf{32{,}256}\,\textbf{B}$.
> - **Total:** $\text{surface capacity} \times \text{heads} = 429{,}907{,}968 \times 15 = \mathbf{6{,}448{,}619{,}520}\,\textbf{B}$ ✓ matches the label.
> - **Is this the physical geometry?** **No.** 15 heads make no sense physically (it would mean 7 platters with both sides used and one with only one side). It's a **logical geometry**, caused by the **limitations of the BIOS**.

> [!question]- Why can't HDD performance (especially latency) be improved indefinitely?
> HDDs contain **moving parts**; physical limits must be accepted.

## 2. Solid State Drives (SSD)
> [!warning] Name
> Calling them *Solid State **Disks*** is **wrong**: they contain **no moving parts**, so **no disks**.

| Benefits | Drawbacks |
|---|---|
| **fast access time** | **higher price** than HDDs of the same capacity |
| **low power consumption** | **secure delete / overwrite is hard** to implement |
| **no noise** | **limited number of program/erase cycles** |
| **mechanical robustness** | |
| **low weight** | |
| **data location doesn't matter** → **defragmenting makes no sense** | |

SSD latency $\leq$ 20–100 µs, about **100× better than HDDs**.

### 2.1 How a flash cell works
- Data is stored as **electrical charges**. Unlike main memory, **no power is needed to keep the data**.
- Each cell is a **transistor** with three connectors: **gate** (control electrode), **drain** and **source**. The **floating gate** stores electrons; it is **completely surrounded by an insulator**, so the charge stays stable **for years**.
- **Read:** above a certain gate voltage (threshold) a channel forms and current flows between source and drain. If the floating gate holds electrons, the **threshold is higher** → that's how the stored value is read.
- **Write:** a **high positive voltage** (6–20 V) at the control gate makes electrons **tunnel through the insulator into the floating gate** (**Fowler-Nordheim tunnelling**).
- **Erase:** a **negative voltage** (−6 to −20 V) tunnels the electrons **back out**.
- **Why limited cycles?** The **insulating layer suffers with every erase cycle**; eventually it can't hold the charge any more.

### 2.2 Pages and blocks: why writes are complex
- Cells are grouped into **blocks**, and (depending on the type) blocks into **pages**. A block always has a fixed number of pages.
- **Write/erase operations work only on whole pages or blocks** → **writes and erases are more complex than reads**.
- To modify data in a page, **the whole block must be erased**:
  1. copy the block into a **buffer (cache)**,
  2. modify the data in the cache,
  3. **erase** the block in the flash,
  4. **write** the modified block back.

### 2.3 NOR vs. NAND
| | **NOR** | **NAND** |
|---|---|---|
| Structure | **each cell has its own data line**; **only blocks**, no pages (64/128/256 KB) | cells grouped into **pages** (512–8192 B), **each page has its own data line**; blocks of 32–256 pages |
| Benefit | **random access for reads and writes** → **better latency** than NAND | **fewer data lines** → **< 50 % of the area** of NOR; **lower manufacturing cost** |
| Drawback | **complex (expensive)** construction, **higher power consumption**, **small capacities ($\leq$ 32 MB)**; erase only per block | **no random access** → **poorer latency**; read/write only **per page**; erase only **per block** |
| Used for | industrial (automotive), **firmware storage** | **USB sticks, SSDs, memory cards** |

### 2.4 SLC, MLC, TLC, QLC
| Type | Bits per cell | P/E cycles (approx.) |
|---|---|---|
| **SLC** (single-level) | **1** | 100,000–300,000 |
| **MLC** (multi-level) | **2** | 10,000 |
| **TLC** (triple-level) | **3** | 1,000 |
| **QLC** (quad-level) | **4** | 1,000 |

**SLC** is the **most expensive**, has the **best write speed** and survives the **most** P/E cycles.

> [!definition] Wear levelling
> Wear-levelling algorithms **distribute write operations evenly** across the cells so no cells wear out early. Flash file systems that minimise writes: **JFFS, JFFS2, YAFFS, LogFS** (JFFS has its own wear levelling; needed in embedded systems where flash is connected directly).

^def-wear-levelling

## 3. The latency gap
CPU, cache and RAM performance grows **much faster** than HDD latency (1973: 30 ms → 2025: ≈ 4 ms, while CPUs went from 740 kHz to 96 cores at 2.5 GHz). The gap keeps growing (interface limits, many cores). And drives can **fail** → risk of data loss. **Answer: RAID.**

## 4. RAID (Redundant Array of Independent Disks)
> [!definition] RAID
> HDD performance can't be improved indefinitely (moving parts, physical limits). One way around the limits of **speed, capacity and reliability** is to **use several components in parallel**. A RAID consists of **several drives (HDDs or SSDs)** that **behave like one single large drive** for users and processes. Data is **distributed across the drives**; the **RAID level** specifies how. Most common: **RAID 0, 1 and 5**. (Patterson, Gibson, Katz 1988.)

^def-raid

### 4.1 The levels
- **RAID 0, striping:** **no redundancy**, **only increases the data rate**. Drives are split into equal blocks; large reads/writes ($>$ 4–8 KB) run **in parallel**. **If one drive fails, the data can't be fully reconstructed** (in theory only small files lying entirely on the remaining drives). Use only when **security doesn't matter** or **regular backups** exist.
- **RAID 1, mirroring:** **$\geq 2$ drives store identical data**. Different sizes → capacity of the **smallest** drive. **One drive failing loses no data**; total loss only if **all** fail. Every change is written to all drives. **Read performance** can improve by distributing requests. **Not a backup replacement**: **wrong file operations or virus attacks happen on all drives**.
- **RAID 2:** **bit-level** striping with **Hamming code**; bits at power-of-2 positions are parity bits. Mainframes only, **no longer relevant**.
- **RAID 3:** **byte-level** striping with parity on a **dedicated parity drive** → every write also writes the parity drive → **bottleneck**. Replaced by RAID 5.
- **RAID 4:** **block-level** striping with a **dedicated parity drive**. Drawbacks: **bottleneck**, and the **parity drive fails more often**. Rare (NetApp uses it).
- **RAID 5:** **block-level** striping with **distributed parity**: payload and parity are spread over **all** drives. **Benefits:** **high throughput**, **high security against data loss**. The overhead of **small writes remains**.
- **RAID 6:** like RAID 5 but with **double distributed parity**: survives **2 simultaneous drive failures**. Better availability, **lower write performance**, more parity effort.

> [!definition] Parity with XOR
> $$P(16\text{–}19) = \text{block } 16 \oplus \text{block } 17 \oplus \text{block } 18 \oplus \text{block } 19$$
> XOR per bit: the parity bit is 1 if the number of 1s is odd, 0 if even.
> **Recovery:** any one missing block = **XOR of all the others including the parity**.

^def-parity-with-xor

> [!example]- Worked example: XOR parity and recovery
> Data blocks (4 bits each): $D_1 = 1010$, $D_2 = 0110$, $D_3 = 1100$.
> $P = 1010 \oplus 0110 = 1100$; $1100 \oplus 1100 = \mathbf{0000}$. So $P = 0000$.
> The drive with $D_2$ fails. $D_2 = D_1 \oplus D_3 \oplus P = 1010 \oplus 1100 \oplus 0000 = \mathbf{0110}$ ✓.

> [!question]- Why distribute the parity over all drives instead of using one parity drive?
> With a **dedicated parity drive, every write operation also writes to that drive** → **bottleneck** (and it wears out faster). RAID 5 spreads the parity, so there's no single bottleneck.

### 4.2 Summary table: learn this one
| RAID | Min. drives | Net capacity | Drives allowed to fail | Read | Write |
|---|---|---|---|---|---|
| **0** | 2 | **$n$** | **0** | $n \cdot X$ | $n \cdot X$ |
| **1** | 2 | **1** (smallest drive) | **$n - 1$** | $n \cdot X$ | $X$ |
| 2 | 3 | $n - \lfloor \log_2 n \rfloor$ | 1 | variable | variable |
| 3 | 3 | $n - 1$ | 1 | $(n-1) \cdot X$ | $(n-1) \cdot X$ |
| 4 | 3 | $n - 1$ | 1 | $(n-1) \cdot X$ | $(n-1) \cdot X$ |
| **5** | **3** | **$n - 1$** | **1** | $(n-1) \cdot X$ | $(n-1) \cdot X$ |
| **6** | **4** | **$n - 2$** | **2** | $(n-2) \cdot X$ | $(n-2) \cdot X$ |

$X$ = performance of one drive. In practice the controller and CPU often limit the theoretical maximum.
**Choose:** best performance, availability irrelevant → **RAID 0** · best availability, performance irrelevant → **RAID 1** · both → **RAID 5 or 6**.

> [!example]- Worked example: net capacity
> 4 drives × 2 TB: RAID 0 = **8 TB** · RAID 1 = **2 TB** · RAID 5 = $3 \times 2 =$ **6 TB** · RAID 6 = $2 \times 2 =$ **4 TB**.
> RAID 1 with 1 TB + 2 TB drives = **1 TB** (smallest drive).

### 4.3 RAID combinations
At least two RAIDs combined into a bigger one; the **first digit is the inner level**, the second the outer: **RAID 10** = several RAID 1 joined as a RAID 0; **RAID 01** = several RAID 0 joined as a RAID 1; likewise 00, 05, 15, 50, 51.

### 4.4 Hardware, host and software RAID
| | Hardware RAID | Host RAID (firmware / FakeRAID) | Software RAID |
|---|---|---|---|
| Who computes | **RAID controller with its own processor** (parity, monitoring) | cheap controller or **mainboard firmware**, but the **CPU does the work** | the **OS** (Linux `mdadm`, Windows, macOS), no controller |
| Benefit | **OS-independent**, **no extra CPU load** | **lower price** (≈ €50) | **no cost for extra hardware** |
| Drawback | **high price** (≈ €200) | **OS-dependent** (drivers), **extra CPU load**, depends on rare hardware; usually only RAID 0/1 | **OS-dependent**, **extra CPU load** |

Linux example: `mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/sda1 /dev/sdb1`; status in `cat /proc/mdstat`.

> [!warning] Common mistakes
> - RAID 1 tolerates **n − 1** failures (the sheet's answer: "at least one drive must keep working"). RAID 5 tolerates **exactly one**.
> - **RAID 0 has no redundancy at all**, so it doesn't improve reliability.
> - Write speed improves with **RAID 0 and RAID 5**, not with RAID 1 (every drive gets every write).
> - **RAID is never a backup.**
> - CHS: **sector numbers start at 1** (0 unused), so 63 sectors per track, not 64.

---

## 5. Shell (sheet 4): counting, date, aliases, find
- `wc -m` characters · `wc -w` words · `wc -l` lines.
- `cal 1999 > Calendar.txt` (overwrite) · `… >> Calendar.txt` (append).
- `date +"Heute ist %A, der %d. %B %Y.%nEs ist %H:%M Uhr und %S Sekunden.%nIn UNIX-Zeit ist es genau: %s"` (`%A` weekday, `%d` day, `%B` month name, `%Y` year, `%H:%M` time, `%S` seconds, `%s` Unix time, `%n` newline).
- `time ls -l /dev | wc -l` → number of entries in /dev, with timing.
- `alias` lists aliases · `alias zeit="time ls -l /dev | wc -l"` creates one · `unalias zeit` removes it.
- `find . -iname "*bts*" -user USERNAME -atime -1 -mtime +3 -type f -size +10k -exec wc -l "{}" ";"`: files only (`-type f`), name contains BTS case-insensitive (`-iname`), owned by you (`-user`), modified more than 3 days ago (`-mtime +3`), at least 10 KB (`-size +10k`), and run `wc -l` on each.

---

## ✍️ Practice (exercise sheet 4, answers hidden)

> [!question]- 1. Explain sectors, tracks, cylinders and clusters.
> **Sectors (blocks):** logical units (segments of a circle) of the tracks; the **smallest addressable units of HDDs**. **Tracks:** circular magnetised rings on the surfaces. **Cylinder:** **all tracks on all disks at one arm position**. **Cluster:** **group of sectors of fixed size** (4 or 8 KB); the **smallest addressable unit** in modern OSs.

> [!question]- 2. Why can't HDD latency be improved infinitely?
> HDDs contain **moving parts**; physical limits must be accepted.

> [!question]- 3. Which two factors influence the access time? Describe them.
> **Average seek time:** time for the **arm to reach the desired track**. **Average rotational latency:** delay until the **required sector is under the head**; depends **only on the rotational speed**.

> [!question]- 4. HDD label: 13,328 cyl, 15 heads, 63 spt. Capacity of one disk surface, one track, the whole drive? Physical geometry?
> Surface: $13{,}328 \times 63 \times 512 = \mathbf{429{,}907{,}968}\,\textbf{B}$ · Track: $63 \times 512 = \mathbf{32{,}256}\,\textbf{B}$ · Total: $\times\,15$ heads $= \mathbf{6{,}448{,}619{,}520}\,\textbf{B}$. **Not physical**: 15 heads make no sense; it's a **logical geometry** due to **BIOS limitations**.

> [!question]- 5. Maximum capacity with CHS, and why?
> $\underbrace{1024}_{\text{10 bits cyl.}} \times \underbrace{255}_{\text{8 bits heads}} \times \underbrace{63}_{\text{6 bits sectors, 0 unused}} \times 512\,\text{B} = \mathbf{8{,}422{,}686{,}720}\,\textbf{B} = \mathbf{7.844}\,\textbf{GB}$.

> [!question]- 6. Average rotational latency of a 10,800-RPM drive?
> $30{,}000 / 10{,}800 = \mathbf{2.78}\,\textbf{ms}$.

> [!question]- 7. Why is it wrong to say "Solid State Disk"?
> SSDs **contain no moving parts**, so they contain **no disks**.

> [!question]- 8. Four advantages and two drawbacks of SSDs vs. HDDs.
> **+** fast access, low power, no noise, mechanical robustness, low weight, data location irrelevant (no defragmenting). **−** higher price, secure delete hard, limited P/E cycles.

> [!question]- 9. Why are erase operations on flash more complex than reads?
> Cells are grouped into **pages and blocks**; **writes and erases only work on complete pages or blocks**.

> [!question]- 10. One advantage and one drawback of NOR and of NAND.
> **NOR:** + **random access** for reads and writes → better latency · − complex/expensive, higher power, small capacities. **NAND:** + fewer data lines → **less area**, **cheaper** · − **no random access** → poorer latency; read/write only per page, erase only per block.

> [!question]- 11. Difference between SLC, MLC and TLC?
> Bits per cell: **SLC 1, MLC 2, TLC 3** (QLC 4).

> [!question]- 12. Objective of wear levelling?
> **Evenly distribute write operations.**

> [!question]- 13. Which RAID levels improve the write transfer rate? Which improve reliability?
> Write rate: **RAID 0 and RAID 5**. Reliability: **RAID 1 and RAID 5**.

> [!question]- 14. How many drives may fail in RAID 0, RAID 1, RAID 5 without data loss?
> RAID 0: **none** · RAID 1: all but one (**at least one must work**) · RAID 5: **one**.

> [!question]- 15. "A RAID can replace the regular backup." Comment.
> **Wrong.** **Wrong file operations or virus attacks take place on all drives.**

> [!question]- 16. Why distribute parity on all drives?
> A dedicated parity drive gets **every write** → **bottleneck**.

> [!question]- 17. Net capacity of RAID 0, 1, 5 with n drives?
> RAID 0: **$n$** · RAID 1: **smallest drive** · RAID 5: **$n - 1$**.

> [!question]- 18. How is RAID 5 parity calculated?
> **P(16–19) = Block 16 XOR Block 17 XOR Block 18 XOR Block 19.**

> [!question]- 19. One advantage and one drawback of software RAID vs. hardware RAID.
> **+** no cost for extra hardware · **−** OS-dependent, additional CPU load.

> [!question]- 20. Shell: create `Quote.txt` with several lines via `echo`, count its characters and its words.
> ```bash
> echo -e "Was man nicht weiß,\ndas eben brauchte man,\nund was man weiß,\nkann man nicht brauchen.\n\nGoethe (Faust)" > Quote.txt
> wc -m Quote.txt     # characters
> wc -w Quote.txt     # words
> ```

> [!question]- 21. Shell: create, list and remove an alias `zeit` that counts the entries of /dev and measures the time.
> ```bash
> alias zeit="time ls -l /dev | wc -l"
> alias            # list all
> unalias zeit
> ```

## ✅ Can I…?
- [ ] explain why HDDs are slow and define **track, cylinder, sector, cluster**
- [ ] derive the **7.844 GB CHS limit** and say why LBA replaced CHS
- [ ] compute **CHS capacities** from a drive label and spot a logical geometry
- [ ] compute **average rotational latency $= 30{,}000 / \text{RPM}$** and explain the 0.5
- [ ] list SSD benefits/drawbacks and explain the floating gate, tunnelling, and why P/E cycles are limited
- [ ] explain why flash writes need **erase whole block → rewrite**
- [ ] compare **NOR vs. NAND**; SLC/MLC/TLC/QLC; define wear levelling
- [ ] describe **RAID 0, 1, 5, 6** (and 3/4 briefly), fill the **summary table**, compute net capacities, recover a block by **XOR**
- [ ] compare hardware, host and software RAID

## 🔗 Sources
Slides: [bts_WS2627_slideset_04_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_04_en.pdf) · Sheet 4 + solution · Previous: [[OS 03 Computer Architecture, IO and Storage]] · Next: [[OS 05 Memory Management]] · [[OS Calculations]]
