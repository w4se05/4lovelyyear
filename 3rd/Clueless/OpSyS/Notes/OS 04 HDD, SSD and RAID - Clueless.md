---
title: HDD, SSD and RAID (explained from zero)
aliases:
  - OS 04 Clueless
course: Operating Systems
code: OS 04
type: clueless
companion-to: "[[OS 04 HDD, SSD and RAID]]"
assumes: OS 01–03, original and Clueless versions
up: "[[00 OpSys Plan]]"
prev: "[[OS 03 Computer Architecture, IO and Storage - Clueless]]"
next: "[[OS 05 Memory Management - Clueless]]"
tags:
  - os
  - clueless
---

# OS 04 — HDD, SSD and RAID, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 04 HDD, SSD and RAID]] · **Assumes you know:** OS 01–03 (disks as secondary storage, block devices, bits/bytes, $2^n$, controllers, cache, the shell).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: rotation speed, the XOR operation, and a few size words.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[OS 03 Computer Architecture, IO and Storage - Clueless]] · Next: [[OS 05 Memory Management - Clueless]]

---

## 0. New tools for this lecture

### 0.1 RPM and time units
- **RPM** = *revolutions per minute*: how many full turns a disk makes per minute. 7200 RPM = 7200 turns per minute = 120 per second.
- **ms** = millisecond (1/1000 s), **µs** = microsecond (1/1 000 000 s), **nm** = nanometre (a billionth of a metre; a human hair is about 80 000 nm thick).

### 0.2 XOR: the "odd number of 1s?" operation
- **XOR** (written $\oplus$) compares bits: **1 if they differ, 0 if they're the same**: $0 \oplus 0 = 0$, $0 \oplus 1 = 1$, $1 \oplus 0 = 1$, $1 \oplus 1 = 0$.
- For several bits in a row: the result is **1 if the number of 1s is odd**, 0 if even. $1 \oplus 1 \oplus 1 = 1$ (three 1s).
- On whole bit rows, apply it position by position: `1010` ⊕ `0110` = `1100`.
- **The magic property:** XOR-ing something twice cancels it out ($a \oplus b \oplus b = a$). That's what lets RAID **rebuild lost data** ([[#4.1 The levels, decoded|§4.1]]).

### 0.3 "Floor" and logarithm (only for one table row)
- $\lfloor x \rfloor$ = round **down**; $\log_2 n$ = "2 to the power of what gives $n$" ($\log_2 8 = 3$). They only appear in the RAID 2 row.

---

## The two opening boxes, decoded
- **Big picture:** secondary storage (OS 03) comes in two technologies. **HDDs** are **mechanical**: spinning platters and a moving arm. Cheap and big, but **slow**, because the arm must **move** to the right ring (**seek**) and the disk must **turn** until the right spot comes by (**rotation**). **SSDs** store data as **electric charges in flash cells**: fast and robust, but each cell survives only a limited number of **write/erase cycles**, and they can only erase **whole blocks**. One drive alone is limited in speed, size and reliability, so several are combined into a **RAID**, which the OS sees as **one big drive**; the **RAID level** decides how data (and backup information, **parity**) is spread out.
- **Exam focus:** storage was ~7 points in one past exam: define sector/track/cylinder/cluster; **CHS capacity** calculations; **rotational latency** from RPM; why HDDs can't get infinitely faster; SSD pros/cons; NOR vs. NAND; SLC/MLC/TLC; wear levelling; RAID 0/1/5 facts, capacity, failures, XOR parity, "RAID replaces backup?", hardware vs. software RAID. Skip: transistor voltages (but know the idea), RAID 2 details, history tables, `mdadm` syntax.

---

## 1. Hard disk drives (HDD)
- Compared with main memory: about **100× cheaper per bit** and **100× more capacity**, but about **1000× slower** to access.
- **Why slow? Because it's mechanical**, like a record player:
  - one or more **platters** (metal or glass disks with a magnetic coating) **spin** at 4200 to 15 000 RPM;
  - for **each side of each platter** there's an **arm** with a **read/write head** that reads and changes the magnetisation; it hovers about **20 nm** above the surface (far thinner than a hair).
- An HDD has its own small **cache** (usually ≤ 32 MB) to buffer reads and writes.

### 1.1 How the surface is organised
**Picture a record or a running track seen from above:**
- **Track**: one **ring** on a platter surface (like the lanes of a running track).
- **Sector** (also **block**): a **piece of a ring**, like a slice of pie cut out of one lane. Typically **512 bytes** of data. It's the **smallest unit an HDD can address**: to change one byte, the drive **reads and rewrites the whole sector**.
- **Cylinder**: **all tracks at the same arm position, on all platters and sides**. The arms move together, so stacked rings with the same number form an imaginary cylinder.
- **Cluster**: a **fixed-size group of sectors** (e.g. 4 or 8 KB). For the **file system** (OS 06), a cluster is the smallest unit it hands out.
- The tip box's chain: platter → surface (one head each) → track (ring) → sector (piece of the ring); same track number on all surfaces = cylinder; several sectors = cluster.

### 1.2 Addressing: CHS and LBA
**CHS** (*Cylinder-Head-Sector*), used for drives up to about 8 GB: a sector's address is three numbers: which **cylinder** (= which ring), which **head** (= which surface), which **sector** on that ring.
- The old interface and BIOS (OS 02) reserved only **10 bits for the cylinder** (max 1024), **8 bits for the head** (max 255), **6 bits for the sector** (max 63, because sector numbering **starts at 1**; sector 0 is unused).
- Maximum capacity:
$$1024 \times 255 \times 63 \times 512\,\text{B} = 8\,422\,686\,720\,\text{B} \approx 7.844\,\text{GB}$$
  (dividing by $1024^3$ to get binary GB, OS 03 [[#0.2 XOR the "odd number of 1s?" operation|§0.2]]).
- **No real 2.5" or 3.5" drive has more than 16 heads.** So the "255 heads" were a **logical** (pretend) geometry: the drive reports numbers that fit the BIOS, not its real build.

**LBA** (*Logical Block Addressing*), for bigger drives: simply **number all sectors 0, 1, 2, 3 …**. Better, because with CHS **every ring had to have the same number of sectors**, which **wastes space**: the outer rings are longer and could hold more. With LBA the drive itself decides where sector number 1 000 000 physically is.

### 1.3 Access time
$$\text{access time} = \text{average seek time} + \text{average rotational latency}$$
- **Seek time**: how long the **arm takes to move** to the right track. Modern drives: 5–15 ms.
- **Rotational latency**: once the arm is on the right track, how long you wait until the right **sector spins under the head**. Depends **only on the rotation speed**. Modern drives: 2–7.1 ms.

**The rotational latency formula, derived:**
1. One minute = 60 s = 60 000 ms.
2. One full turn takes $\dfrac{60\,000}{\text{RPM}}$ ms.
3. **On average you wait half a turn** (sometimes the sector is just arriving, sometimes it just passed; on average, half). So:
$$\text{average rotational latency [ms]} = \frac{60\,000 \times 0.5}{\text{RPM}} = \frac{30\,000}{\text{RPM}}$$
- Examples: 7200 RPM → $30\,000 / 7200 \approx 4.17$ ms; 5400 → 5.56 ms; 15 000 → 2 ms; 4200 → 7.14 ms.
- A 7200 RPM drive with 9 ms seek time: access ≈ 9 + 4.17 = **13.17 ms**.

**The CHS worked example (sheet 4, ex. 2), decoded.** A drive label says 13 328 cylinders, 15 heads, 63 sectors per track, 512 bytes per sector.
- **One track** = 63 sectors × 512 B = **32 256 B**.
- **One surface** = one track per cylinder, so 13 328 tracks × 32 256 B = **429 907 968 B**.
- **Whole drive** = one surface per head: × 15 = **6 448 619 520 B**, which matches the label's 6448.6 MB.
- **Physical?** **No.** 15 heads would mean 7½ platters (each platter has two sides, one head per side). It's a **logical geometry** forced by **BIOS limits**.

**Why can't HDDs get infinitely faster?** **Moving parts**: a spinning disk and a swinging arm hit **physical limits** (speed, heat, vibration).

---

## 2. Solid State Drives (SSD)
- **Name trap:** "Solid State **Disk**" is wrong: an SSD has **no moving parts**, so **no disks** inside. It's a **Drive**.

**Benefits and drawbacks, decoded:**

| Benefit | Why |
|---|---|
| **fast access** | no arm to move, no waiting for rotation |
| **low power, silent, robust, light** | no motor, no moving mechanics |
| **data location doesn't matter → defragmenting is pointless** | on an HDD, **defragmenting** rearranges the scattered pieces of each file so they sit together and the arm moves less. An SSD reaches every spot equally fast |

| Drawback | Why |
|---|---|
| **more expensive** per GB | |
| **secure deletion is hard** | the SSD's internal bookkeeping ([[#2.2 Pages and blocks why writing is complicated\|§2.2]], wear levelling [[#2.4 SLC, MLC, TLC, QLC\|§2.4]]) may keep old copies of data where you can't reach them to overwrite |
| **limited program/erase (P/E) cycles** | each write/erase slowly damages the cells ([[#2.1 How a flash cell works\|§2.1]]) |

SSD latency: ≤ 20–100 µs, about **100× better** than an HDD.

### 2.1 How a flash cell works
- Data is stored as **electric charge** (trapped electrons). Unlike RAM, it stays **without power**.
- Each cell is a **transistor** (an electronic switch, OS 01) with three connections: the **gate** (the control "handle"), the **source** and the **drain** (current flows from one to the other when the switch is on).
- Inside sits a **floating gate**: a tiny trap for electrons, **completely wrapped in insulating material**, so trapped electrons stay put **for years**.
- **Reading:** the switch turns on (current flows) only above a certain **threshold voltage** on the gate. Trapped electrons **raise** that threshold. So by testing whether current flows at a given voltage, the chip reads whether electrons are trapped: 0 or 1.
- **Writing:** a **high positive voltage** (6–20 V) pulls electrons **through the insulator** into the floating gate. Passing through a barrier like that is called **tunnelling** (a quantum effect; the specific kind is **Fowler-Nordheim tunnelling**).
- **Erasing:** a **negative voltage** pushes them back out.
- **Why limited cycles?** Every erase **damages the insulating layer** a little. Eventually it leaks and can't hold the charge.

### 2.2 Pages and blocks: why writing is complicated
- Cells are grouped into **pages**, and pages into **blocks** (a fixed number of pages per block).
- **Writing and erasing only work on whole pages or blocks**, so they're more complex than reading.
- **To change data inside a page, the whole block must be erased first.** Picture a whiteboard you can only wipe **completely**:
  1. copy the whole block into a **buffer** (a cache inside the SSD),
  2. change the data there,
  3. **erase** the block in the flash,
  4. **write** the changed block back.

### 2.3 NOR vs. NAND flash
Two ways of wiring the cells (the names come from logic circuits; just treat them as labels):
- **NOR**: **every cell has its own data line** → you can read and write **any single cell directly** (**random access**, [[OS 03 Computer Architecture, IO and Storage#5.1 Storage technologies|OS 03 §5.1]]) → **better latency**. But it's **complex and expensive**, uses more power, and only small capacities (≤ 32 MB). Used for **firmware** (OS 02) and in cars.
- **NAND**: cells are grouped into **pages**, and **each page shares one data line** → **far fewer lines** → less than half the chip area → **cheap and big**. But **no random access**: you read/write whole **pages** and erase whole **blocks** → slower latency. Used in **USB sticks, SSDs, memory cards**.

### 2.4 SLC, MLC, TLC, QLC
- A cell can store more than one bit by distinguishing **more charge levels**: SLC (*single-level cell*) **1 bit**, MLC (*multi-level*) **2**, TLC (*triple-level*) **3**, QLC (*quad-level*) **4**.
- More bits per cell = cheaper storage, but the levels lie closer together, so the cell tolerates **less wear**: SLC survives ~100 000–300 000 P/E cycles, MLC ~10 000, TLC and QLC ~1000.
- **SLC** is the most expensive, the fastest at writing, and the longest-lived.

**Wear levelling:** the SSD's controller **spreads writes evenly over all cells**, so no cells wear out early while others stay fresh. (Like rotating the tyres of a car.) Special **flash file systems** (JFFS, JFFS2, YAFFS, LogFS) reduce writes for devices where flash chips are connected directly (embedded systems).

---

## 3. The latency gap
CPUs, caches and RAM have become faster **much faster** than HDDs: HDD latency went from about 30 ms (1973) to about 4 ms (2025), while CPUs went from a single 740 kHz processor to 96 cores at 2.5 GHz. That gap keeps growing. On top of that, drives can **fail** and lose data. The answer to both: **RAID**.

---

## 4. RAID (Redundant Array of Independent Disks)
- **Idea:** since one drive can't be made infinitely fast, big or reliable, **use several in parallel**. A RAID is a group of drives (HDDs or SSDs) that **looks like one single big drive** to users and programs. The **RAID level** says how data is distributed. Most common: **RAID 0, 1 and 5**. (Invented by Patterson, Gibson and Katz in 1988.)

### 4.1 The levels, decoded
- **Striping** = cutting the data into pieces (**stripes**/blocks) and putting consecutive pieces on **different** drives, so several drives work at once.
- **Mirroring** = writing **identical copies** to several drives.
- **Parity** = extra **check information** computed with XOR ([[#0.2 XOR the "odd number of 1s?" operation|§0.2]]), from which **one** missing piece can be rebuilt.

| Level | Plain meaning |
|---|---|
| **RAID 0** (striping) | data spread over all drives, **no copies, no parity**. **Faster only.** If **one** drive dies, the data is (practically) **lost**. Only for data that doesn't matter or that's backed up |
| **RAID 1** (mirroring) | **every drive holds the same data**. Survives losing all drives but one. Capacity = the **smallest** drive. Every write goes to all drives; reads can be shared out (faster reading) |
| **RAID 2** | striping **bit by bit**, with **Hamming code** (an error-correcting code: check bits at positions 1, 2, 4, 8…). Only on old mainframes; **irrelevant** today |
| **RAID 3** | striping **byte by byte**, parity on **one dedicated parity drive**. Every write also hits the parity drive → **bottleneck**. Replaced by RAID 5 |
| **RAID 4** | like 3, but in **blocks**. Same bottleneck, and the overworked parity drive **fails more often**. Rare (the company NetApp uses it) |
| **RAID 5** | striping in **blocks**, with the parity **spread over all drives**. **Fast** and **safe** (survives one failure). Small writes still cost extra (parity must be updated each time) |
| **RAID 6** | like 5, but with **two** sets of parity → survives **two** failures at once. Safer, slower writes |

**Parity with XOR**, decoded: in RAID 5, for each row of blocks across the drives, one drive stores
$$P = \text{block}_{16} \oplus \text{block}_{17} \oplus \text{block}_{18} \oplus \text{block}_{19}$$
- **Rebuilding:** if one block is lost, XOR **everything that's left** (the other blocks and the parity). Because each surviving value appears twice in that calculation (once directly, once inside P), it cancels out ([[#0.2 XOR the "odd number of 1s?" operation|§0.2]]), and the missing block remains.

**The worked example, step by step:** data blocks $D_1 = 1010$, $D_2 = 0110$, $D_3 = 1100$.
- Parity: $1010 \oplus 0110 = 1100$; then $1100 \oplus 1100 = 0000$. So $P = 0000$.
- The drive with $D_2$ dies. Rebuild: $D_1 \oplus D_3 \oplus P = 1010 \oplus 1100 \oplus 0000 = 0110$ = $D_2$ ✓.

**Why spread parity over all drives?** With one dedicated parity drive, **every single write** must also write to that drive → it becomes the **bottleneck** (and wears out first). RAID 5 spreads the parity, so the work is shared.

### 4.2 The summary table, decoded
- $n$ = number of drives; $X$ = speed of one drive.
- **RAID 0**: min 2 drives · capacity $n$ (all of it) · **0** failures allowed · reads and writes up to $n \cdot X$.
- **RAID 1**: min 2 · capacity **1** drive's worth (the smallest) · **$n - 1$** failures allowed · reads up to $n \cdot X$, writes only $X$ (every drive must write everything).
- **RAID 5**: min **3** · capacity **$n - 1$** (one drive's worth goes to parity) · **1** failure · reads/writes up to $(n - 1) \cdot X$.
- **RAID 6**: min **4** · capacity **$n - 2$** · **2** failures.
- (RAID 2–4 rows are for completeness; RAID 2's capacity formula $n - \lfloor \log_2 n \rfloor$ just counts the Hamming check drives.)
- In practice the **controller or CPU** often limits the theoretical speeds.
- **Choosing:** speed only → RAID 0 · safety only → RAID 1 · both → RAID 5 or 6.

**Capacity example:** 4 drives of 2 TB: RAID 0 = 8 TB · RAID 1 = 2 TB · RAID 5 = 3 × 2 = 6 TB · RAID 6 = 2 × 2 = 4 TB. A RAID 1 of a 1 TB and a 2 TB drive = 1 TB (the smallest).

### 4.3 Combinations
Several RAIDs can be built into a bigger one. **The first digit is the inner level**: **RAID 10** = several RAID 1 mirrors, combined by striping (RAID 0) · **RAID 01** = several RAID 0 stripes, combined by mirroring (RAID 1). Likewise 00, 05, 15, 50, 51.

### 4.4 Who does the RAID work?

| | Hardware RAID | Host RAID (FakeRAID) | Software RAID |
|---|---|---|---|
| Who computes | a **RAID controller card with its own processor** | a cheap controller or the mainboard's firmware, but the **main CPU** really does the work | the **operating system** itself (Linux's `mdadm`, Windows, macOS) |
| Pro | **independent of the OS**, **no load on the main CPU** | cheap (~€50) | **no extra hardware cost** |
| Con | **expensive** (~€200) | needs special drivers (OS-dependent), CPU load, usually only RAID 0/1 | **OS-dependent**, **CPU load** |

The Linux example: `mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/sda1 /dev/sdb1` = "create a new RAID device md0, level 1 (mirror), from these two partitions"; `cat /proc/mdstat` shows its status.

**The common mistakes, explained:**
- RAID 1 survives $n - 1$ failures ("at least one drive must keep working"); RAID 5 exactly **one**.
- **RAID 0 has no redundancy**: it makes things **less** reliable (any single failure loses data).
- Writes get faster with **RAID 0 and 5**, not RAID 1.
- **RAID is never a backup** (§ Practice 15).
- CHS sector numbers **start at 1**, hence 63, not 64.

---

## 5. Shell (sheet 4), decoded
- `wc` = **w**ord **c**ount: `-m` counts characters, `-w` words, `-l` lines.
- `cal 1999 > Calendar.txt` writes a calendar of 1999 into a file (overwriting); `>>` appends instead (OS 01).
- `date +"…"` prints the date in your own format: `%A` weekday, `%d` day, `%B` month name, `%Y` year, `%H:%M` hours:minutes, `%S` seconds, `%s` **Unix time** (seconds since 1 January 1970, how computers count time), `%n` a new line.
- `time ls -l /dev | wc -l`: `ls -l /dev` lists the device files in `/dev` (in Linux, devices appear as special files there); the **pipe** `|` feeds that list into `wc -l` (count lines); `time` measures how long it took.
- `alias zeit="…"` creates a **short name** for a long command; `alias` lists all; `unalias zeit` removes it.
- `find . -iname "*bts*" -user USERNAME -atime -1 -mtime +3 -type f -size +10k -exec wc -l "{}" ";"` searches from the current folder (`.`) for: names containing "bts" ignoring upper/lower case (`-iname`), owned by you (`-user`), **accessed** within the last day (`-atime -1`), **modified** more than 3 days ago (`-mtime +3`), normal files only (`-type f`), bigger than 10 KB (`-size +10k`); and for each hit runs `wc -l` (`-exec … "{}" ";"`; `{}` stands for the found file).

---

## ✍️ The practice questions, decoded
**1–19** are the explanations above: 1 → [[#1.1 How the surface is organised|§1.1]] · 2 → end of [[#1.3 Access time|§1.3]] · 3 → [[#1.3 Access time|§1.3]] · 4 → the CHS worked example in [[#1.3 Access time|§1.3]] · 5 → [[#1.2 Addressing CHS and LBA|§1.2]] · 6 → $30\,000 / 10\,800 \approx 2.78$ ms ([[#1.3 Access time|§1.3]]) · 7–8 → [[#2. Solid State Drives (SSD)|§2]] · 9 → [[#2.2 Pages and blocks why writing is complicated|§2.2]] · 10 → [[#2.3 NOR vs. NAND flash|§2.3]] · 11–12 → [[#2.4 SLC, MLC, TLC, QLC|§2.4]] · 13–14 → [[#4.1 The levels, decoded|§4.1–4.2]] · 16–18 → [[#4.1 The levels, decoded|§4.1–4.2]] · 19 → [[#4.4 Who does the RAID work?|§4.4]].

**15. "A RAID can replace backups"**: **wrong**. RAID protects against a **broken drive**, nothing else. If you **delete the wrong file** or a **virus** encrypts your data, RAID faithfully does the same thing on **all** drives at once. A backup is a separate copy from **before** the mistake.

**20–21: shell** → [[#5. Shell (sheet 4), decoded|§5]]. `echo -e` with `\n` creates the multi-line file (OS 01), then `wc -m` and `wc -w` count.

## ✅ The "Can I…?" list, decoded
HDD structure → [[#1. Hard disk drives (HDD)|§1–1.1]] · CHS limit, LBA → [[#1.2 Addressing CHS and LBA|§1.2]] · CHS calculations → [[#1.3 Access time|§1.3]] · rotational latency → [[#1.3 Access time|§1.3]] · SSD, floating gate, tunnelling → [[#2. Solid State Drives (SSD)|§2–2.1]] · erase-before-write → [[#2.2 Pages and blocks why writing is complicated|§2.2]] · NOR/NAND, SLC…QLC, wear levelling → [[#2.3 NOR vs. NAND flash|§2.3–2.4]] · RAID levels, table, capacity, XOR → [[#4.1 The levels, decoded|§4.1–4.2]] · hardware vs. software RAID → [[#4.4 Who does the RAID work?|§4.4]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Access time | seek time + rotational latency |
| Alias | a short name for a long command |
| Cluster | fixed group of sectors; the file system's smallest unit |
| CHS | Cylinder-Head-Sector addressing (max ~7.844 GB) |
| Cylinder | all tracks at one arm position on all surfaces |
| Defragmenting | gathering a file's scattered pieces (useful only on HDDs) |
| Floating gate | the insulated electron trap in a flash cell |
| Flash cell, transistor, gate/source/drain | the storage switch and its connections |
| Hardware / host / software RAID | own controller CPU / main CPU via firmware / the OS |
| HDD, platter, head, arm | spinning-disk drive and its parts |
| LBA | Logical Block Addressing: sectors numbered 0, 1, 2… |
| Logical geometry | numbers a drive reports, not its real build |
| `mdadm` | Linux tool for software RAID |
| Mirroring | identical copies on several drives (RAID 1) |
| NOR / NAND | flash wiring styles: own line per cell / per page |
| Page / block (flash) | read/write unit / erase unit |
| Parity | XOR check data that can rebuild one lost block |
| P/E cycles | program/erase cycles a cell survives |
| Pipe `\|` | feed one command's output into the next |
| RAID 0, 1, 5, 6 | striping / mirroring / striping + distributed parity / + double parity |
| RAID 10, 01 | mirrors striped / stripes mirrored |
| Rotational latency | waiting for the sector to spin under the head ($30\,000/\text{RPM}$ ms) |
| RPM | revolutions per minute |
| Sector | piece of a track, usually 512 B; the HDD's smallest unit |
| Seek time | arm moving to the right track |
| SLC, MLC, TLC, QLC | 1, 2, 3, 4 bits per flash cell |
| SSD | Solid State Drive (flash, no moving parts) |
| Striping | spreading consecutive blocks across drives |
| Threshold voltage | gate voltage at which a cell starts conducting |
| Track | one ring on a platter surface |
| Tunnelling | electrons passing through an insulating barrier |
| Unix time | seconds since 1 Jan 1970 |
| Wear levelling | spreading writes evenly over all flash cells |
| XOR ($\oplus$) | 1 if bits differ; for many bits: 1 if the count of 1s is odd |

---
➡️ Now open [[OS 04 HDD, SSD and RAID]] and read it from the top. Next companion: [[OS 05 Memory Management - Clueless]]
