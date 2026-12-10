---
title: Memory Management (explained from zero)
aliases:
  - OS 05 Clueless
course: Operating Systems
code: OS 05
type: clueless
companion-to: "[[OS 05 Memory Management]]"
assumes: OS 01–04, original and Clueless versions
up: "[[00 OpSys Plan]]"
prev: "[[OS 04 HDD, SSD and RAID - Clueless]]"
next: "[[OS 06 File Systems - Clueless]]"
tags:
  - os
  - clueless
---

# OS 05 — Memory Management, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 05 Memory Management]] · **Assumes you know:** OS 01–04 (main memory, addresses and $2^n$, address lines, kernel/user mode, swapping, cache, dirty bits, hex from OS 03 [[#0.2 Powers of two you'll keep using|§0.2]] and the CompNet notes if you've read them).
> 1. Read **[[#0. Tools for the calculations|§0]]** first: hex numbers and powers of two, quickly, because this lecture is full of calculations.
> 2. Then go section by section; the numbers match the original. Every worked example is redone step by step.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[OS 04 HDD, SSD and RAID - Clueless]] · Next: [[OS 06 File Systems - Clueless]]

---

## 0. Tools for the calculations

### 0.1 Hexadecimal in one minute
- Hex writes numbers with 16 symbols: 0–9, then A = 10, B = 11, C = 12, D = 13, E = 14, F = 15. `0x` in front marks a hex number.
- Each hex symbol = exactly **4 bits**: `0` = 0000, `1` = 0001, `2` = 0010, `3` = 0011, `4` = 0100 … `F` = 1111. So `0x00403004` = `0000 0000 0100 0000 0011 0000 0000 0100`.
- **Multiplying by 16 in hex = appending a 0** (like ×10 in normal numbers): `0x1234` × 16 = `0x12340`.

### 0.2 Powers of two you'll keep using

| $2^{10}$ | $2^{12}$ | $2^{16}$ | $2^{20}$ | $2^{24}$ | $2^{30}$ | $2^{32}$ |
|---|---|---|---|---|---|---|
| 1 K (1024) | 4 K (4096) | 64 K (65 536) | 1 M | 16 M | 1 G | 4 G |

- Dividing powers of two = subtracting exponents: $2^{32} / 2^{12} = 2^{20}$.
- An **exabyte (EB)** = $2^{60}$ bytes; $2^{64}$ bytes = 16 EB.

### 0.3 Rounding up to a power of two
"Next power of two" for a size: 65 → 128 (64 is too small), 30 → 32, 90 → 128, 130 → 256, 275 → 512.

---

## The two opening boxes, decoded
- **Big picture:** the OS must **hand out main memory** to processes and **take it back** later. Three old methods: **static partitioning** (fixed slices; wastes space **inside** slices), **dynamic partitioning** (slices cut to size; leaves useless **gaps between** them), the **buddy method** (slice sizes are powers of two). Then: **how processes reach memory**. In **real mode** every process sees **all** physical memory, with no protection at all, so it's useless for multitasking. **Protected mode** gives each process its **own virtual memory**; the CPU's **MMU** translates the process's addresses into real ones using **page tables** (**paging**). If a needed page isn't in RAM → **page fault** → the OS fetches it from disk. When memory (or a cache) is full, a **replacement strategy** decides what to throw out.
- **Exam focus:** the most **calculation-heavy** lecture: a buddy trace; first/next/best fit; a page-replacement table with hit and miss rates (and Belady's anomaly); paging address translation and page-table size; real-mode addresses; plus definitions and true/false. **Segmentation** as a memory method is struck through → not required.

---

## 1. Memory management and the three classic methods
**Memory management** = giving pieces of memory to programs when they ask, and taking them back when they're done.

**The two kinds of waste, with a restaurant picture:**
- **Internal fragmentation**: a group of 2 gets a table for 4 → 2 seats wasted **inside** what was handed out.
- **External fragmentation**: the restaurant has 10 free seats, but they're single seats **scattered between** occupied tables → a group of 3 can't sit together although there's enough room in total.

### 1.1 Static partitioning
- Memory is divided **once, in advance** into fixed **partitions** (equal or different sizes). (IBM's OS/360 did this, a variant called **MFT**, *Multiprogramming with a Fixed number of Tasks*.)
- **Drawbacks:** a process rarely fits a partition exactly → **internal fragmentation always happens**; and the **number of partitions caps the number of processes**.
- If a program is **bigger** than a partition, only part of it can be loaded at a time → **overlay**: parts loaded later **overwrite** parts that are no longer needed.
- **Equal sizes:** any free partition will do; if none is free, a process must be **swapped out** (the scheduler decides, OS 08).
- **Different sizes:** give each process the partition that **fits best**. Two queue designs:
  1. **one waiting line per partition**: simple, but some partitions may **never** get used (nobody of that size comes);
  2. **one waiting line for all**: flexible.

### 1.2 Dynamic partitioning
- Each process gets **exactly as much as it needs**, cut out of the free memory (OS/360 variant **MVT**, *Multiprogramming with a Variable number of Tasks*).
- Processes come and go, leaving **gaps** → **external fragmentation always happens**. The fix is **defragmentation**: sliding blocks together to merge the gaps. That only works if blocks can be **moved** (**relocated**) without breaking the addresses the programs use.

**Which free gap does a new process get?**

| Method | How it searches | Character |
|---|---|---|
| **First Fit** | from the **start** of memory, take the **first** gap big enough | **quick** |
| **Next Fit** | like First Fit, but start **where the last allocation happened** | **chews up the big free area at the end** fast |
| **Best Fit** | look at **all** gaps, take the **smallest one that fits** | **slow** (searches everything), and leaves **tiny useless leftovers** |
| **Random** | any fitting gap at random | |

**The worked example (sheet 5, ex. 1.11)**: ten partitions; free ones: #0 (10 MB), #2 (30), #5 (17), #7 (45), #8 (21). Partition #3 was **assigned last**. A process needs **21 MB**.
- **First Fit:** from the top: #0 is too small (10); **#2 (30 MB)** fits → take it.
- **Next Fit:** start after #3: #5 (17) too small; **#7 (45 MB)** fits.
- **Best Fit:** fitting gaps are 30, 45 and 21; the smallest is **#8 (21 MB)**: a perfect fit.

### 1.3 The buddy method (Donald Knuth)
**The rules:**
1. At the start, **one block = all of memory**.
2. Round each request **up to a power of two** ([[#0.3 Rounding up to a power of two|§0.3]]) and look for a free block of exactly that size.
3. None? Take a free block **twice as big** and **cut it in half**; the two halves are **buddies** (twins born from the same cut). Use the **left** half. If there's no block twice as big, try 4× as big, and so on, cutting repeatedly.
4. When a block is freed: if **its buddy** is also free, **merge** them back into the bigger block, and repeat upwards. **Only blocks that came from the same cut** may merge.
- **Drawback:** **both** kinds of fragmentation: rounding up wastes space inside blocks (internal), and free blocks that aren't buddies can't merge (external).
- **Linux** uses a buddy variant for its memory pages: `cat /proc/buddyinfo` shows, for each memory **zone**, how many free chunks of 1, 2, 4 … 1024 pages exist. The zones: **DMA** (the first 16 MB = $2^{24}$, all that 80286-era devices could reach), **DMA32** (up to 4 GB = $2^{32}$), **Normal** (above). `getconf PAGESIZE` → 4096 (pages are 4 KB).

**Buddy trace 1 (sheet 5, ex. 2), step by step** (1024 KB; positions in KB in brackets):
1. **65 KB → A** needs 128. Cut 1024 → 512 + 512; cut the left 512 → 256 + 256; cut the left 256 → 128 + 128. A = the first 128 [0]. Memory: **A128** · 128 · 256 · 512.
2. **30 KB → B** needs 32. No free 32 or 64; the free 128 [128] is cut → 64 + 64, then 64 → 32 + 32. B = the first 32 [128]. Memory: A · **B32** · 32 · 64 · 256 · 512.
3. **90 KB → C** needs 128. No free 128; cut the free 256 [256] → 128 + 128. C [256]. Memory: A · B · 32 · 64 · **C128** · 128 · 512.
4. **34 KB → D** needs 64. A free 64 exists [192]. Memory: A · B · 32 · **D64** · C · 128 · 512.
5. **130 KB → E** needs 256. None free; cut the 512 [512] → 256 + 256. E [512]. Memory: A · B · 32 · D · C · 128 · **E256** · 256.
6. **Free C** [256]: its buddy, the 128 at [384], is free → merge into a 256 at [256]. That 256's buddy is [0–255] (holds A, B, D) → stop.
7. **Free B** [128]: buddy 32 at [160] is free → merge into 64 at [128]. Its buddy is D [192] → occupied → stop. Memory: A · 64 · D · 256 · E · 256.
8. **275 KB → F** needs 512. Free blocks: 64, 256 [256], 256 [768]. No 512, and the two free 256s are **not buddies** ([256]'s buddy is [0], [768]'s buddy is E at [512]) → **impossible**.
9. **145 KB → G** needs 256 → the free 256 at [256].
10. **Free D** [192] + buddy 64 [128] → 128 [128]; its buddy is A → stop.
11. **Free A** [0] + buddy 128 [128] → 256 [0]; its buddy is G → stop.
12. **Free G** [256] + buddy 256 [0] → 512 [0]; its buddy [512–1023] holds E → stop.
13. **Free E** [512] + buddy 256 [768] → 512 [512]; + buddy 512 [0] → **1024**. Back to the start.

**Buddy trace 2 (ex. 3)** follows the same rules: A (284 → 512) takes the left half; B (65 → 128) at [512]; C (131 → 256) at [768]; **D (164 → 256) fails**: the only free block left is a 128 at [640]; E (64) takes half of that 128; then freeing A, C, E, B merges everything back to 1024.

**The point-losing rules:** always **round up**; take the **leftmost** fitting block; merge **only buddies**.

---

## 2. Accessing memory: real mode
- Address lengths: 16 bit → $2^{16}$ = 65 536 bytes; 32 bit → 4 GB; 64 bit → $2^{64}$ bytes = 16 exabytes.
- The simplest idea: let each process use **physical memory addresses directly** = **real mode**.

**Real mode**, decoded:
- A mode of x86 processors with **no memory protection**: **every process can read and write all of memory**, including the OS and other programs. → **Unusable for multitasking**.
- Limited to **1 MB**: the original 8086 had **20 address lines** ($2^{20}$, OS 03). Of that, the first **640 KB** ("**lower memory**") were for the OS (MS-DOS) and programs; the other **384 KB** ("**upper memory**") were reserved for the graphics card's BIOS, the window into graphics memory, and the mainboard's BIOS.
- The name came with the 80286, whose new protected mode needed a name for "the old way". **Every x86 processor still starts in real mode** today; the boot loader/OS (with BIOS) or the firmware itself (with UEFI) switches to protected mode.
- MS-DOS ran in real mode; Windows 3.1 and later only use protected mode.

**Real-mode addresses: segment and offset.**
- Memory is seen as **segments** of 64 KB. An address is given as two 16-bit numbers: a **segment** (which area) and an **offset** (the distance from the area's start). They sit in two registers ([[OS 03 Computer Architecture, IO and Storage#5.4 Registers, cache and main memory|OS 03 §5.4]]).
$$\text{physical address} = \text{segment} \times 16 + \text{offset}$$
- Why ×16? Two 16-bit numbers must produce a **20-bit** address (for 1 MB); shifting the segment one hex place to the left (×16) and adding the offset does that.
- **Segment registers** of the 8086: **CS** (where the **c**ode is), **DS** (**d**ata), **SS** (**s**tack), **ES** (**e**xtra); from the 80386 also **FS** and **GS**. They organise memory but **protect nothing**.
- **Example:** segment `0x1234`, offset `0x0010`: `0x1234` × 16 = `0x12340` (append a 0, [[#0.1 Hexadecimal in one minute|§0.1]]); + `0x0010` = **`0x12350`**. In decimal: 1000 × 16 + 500 = **16 500**.

---

## 3. What memory management must provide → protected mode

| Demand | Plain meaning | Consequence |
|---|---|---|
| **Relocation** | a swapped-out process may come back into a **different** place in RAM | processes must **not** use physical addresses |
| **Protection** | no process may touch another's memory | **every** memory access must be **checked** by the CPU |
| **Shared use** | processes that want to cooperate must still be able to share some memory | shared memory (OS 09) |
| **Increased capacity** | 1 MB is far too little; ideally use even more than physically exists | **swap** parts out to disk when RAM is full |

**The solution: protected mode + virtual memory.**
- **Protected mode** (since the 80286): more memory (80286: 16 MB; 80386: 4 GB; later: as many as the address lines allow), and **virtual memory**: **each process can only access its own virtual memory**, and the CPU translates its addresses into physical ones with the **MMU**.
- **Virtual memory**, with a picture: every process gets its **own private "map" of memory** that starts at address 0 and looks like one clean, continuous space, as if it had the computer to itself. Behind the scenes, the OS scatters the actual pieces wherever there's room in RAM (or on disk). The process never sees real addresses, so it **can't reach anyone else's** memory.
  - Address spaces are **created and deleted** as needed, and **protected** from each other.
  - **Why it uses RAM better:** a process **doesn't need to sit in one piece** in RAM, so **external fragmentation doesn't matter** any more. And processes can use **more memory than physically exists**; the OS **swaps** pieces to disk without the process noticing.
- **Mapping** = the assignment "this piece of virtual memory is really at that place in physical memory". **Swapping** = moving data between RAM and disk (OS 01). **MMU** (*Memory Management Unit*) = the part of the CPU that **translates virtual into physical addresses**, on every single memory access.
- The CPU supports two schemes for this: **segmentation** (since 80286) and **paging** (since 80386). **Modern x86 OSs use only paging.**

---

## 4. Paging
**The idea, with a book picture:** a process's virtual memory is cut into equal **pages**; physical memory into equal **page frames** ("physical pages"). Any page can sit in any free frame. A **page table** per process records "virtual page 5 → physical frame 58", like a book's index telling you which shelf each chapter is on.
- All pages have the **same size**, usually **4 KB** (8 KB on some systems, 16 KB on Apple's chips).
- Processes use only **virtual addresses**. Each one has two parts:
  - the **high part = page number** (which page),
  - the **low part = offset** (which byte inside the page).
- **Benefits:** **no external fragmentation** (any frame fits any page); **internal fragmentation only in the last page** of a process (it's rarely completely full).

### 4.1 How the MMU translates
1. The CPU produces a virtual address. The MMU takes its **page number** and looks it up in the page table.
2. If the page is **in RAM**, the entry gives the **physical page (frame) number**. The MMU writes it **in front of the unchanged offset** → the physical address. (Writing bit rows one after the other is called **concatenation**, written $\Vert$.)
3. If the page is **not in RAM** → a **page fault** ([[#4.5 Page fault|§4.5]]).
- **PTBR** (*Page-Table Base Register*) holds **where the current process's page table starts** in memory; **PTLR** (*Page-Table Length Register*) holds **how long** it is. With these two, the MMU can find the right table.

**The single-level example (sheet 5, ex. 4.16), decoded:**
- Virtual address (16 bits): `000101 1101110101`. The first **6 bits** are the page number: `000101` = 5. The last **10 bits** are the offset (so pages are $2^{10}$ = 1024 bytes).
- The page table says page 5 is in physical page `111010`.
- Physical address: replace the page number, **keep the offset**: `111010` + `1101110101` = `1110101101110101`.
- Rule: offset width $= \log_2(\text{page size})$ (4 KB pages → 12 offset bits, since $2^{12} = 4096$).

### 4.2 Page size and page-table size
- **Small pages:** less waste in the last page, but **more pages → a bigger page table**. **Big pages:** smaller table, more waste.
$$\text{page-table size} = \frac{\text{virtual address space}}{\text{page size}} \times \text{entry size}$$
- 32-bit addresses, 4 KB pages, 4-byte entries: $2^{32} / 2^{12} = 2^{20}$ pages (about a million entries) × 4 bytes = $2^{22}$ bytes = **4 MB per process**. Every process needs its own.

### 4.3 What's in a page-table entry
- **Present bit:** is the page **in RAM** right now (1) or on disk (0)?
- **Dirty (modified) bit:** has it been **changed** since it was loaded? (Then it must be written to disk before eviction; like the cache dirty bit of OS 03.)
- **Reference bit:** has it been **used** recently, **reading included**? (Used by the Clock strategy, [[#5. Hits, misses and page replacement|§5]].)
- **Read/write bit:** may user-mode code write to it, or only read?
- **User/supervisor bit:** may user-mode code access it at all, or only the kernel?
- **Write-through bit / cache-disable bit:** cache rules for this page ([[OS 03 Computer Architecture, IO and Storage#5.3 Cache write policies|OS 03 §5.3]]).
- **Physical page address:** the frame number that gets glued to the offset.

### 4.4 Multi-level paging
- **Why:** a 4 MB table per process is a lot (and on 64 bit, single-level tables would be gigantic). With **several levels**, only the parts of the table that are actually used must exist, and those parts can themselves be **swapped out**. That **saves RAM**. (For 16-bit systems one level is enough.)
- **Picture a library:** the first part of the address picks a **floor** (level 1), the next part a **shelf** on that floor (level 2), the last part the **page** in the book (offset). You only build shelves for floors that are in use.
- **IA32** (32-bit x86): 2 levels, the 32 bits split **10 + 10 + 12**. **AMD64** (64-bit x86): 4 levels on a 48-bit address, **9 + 9 + 9 + 9 + 12**. Other rows of the table are variants (PAE lets a 32-bit OS use more than 4 GB of RAM in total, but each process still gets at most 4 GB).

**The 10/10/12 example, decoded:** `0x00403004` in bits ([[#0.1 Hexadecimal in one minute|§0.1]]) is `0000000001 0000000011 000000000100`:
- top 10 bits `0000000001` = **1** → entry 1 of the first-level table (the **page directory**) points to a second-level table;
- next 10 bits `0000000011` = **3** → entry 3 of that table gives the physical page;
- last 12 bits = **4** → byte 4 inside the 4 KB page.
- 10 bits per level → $2^{10}$ = 1024 entries per table.

### 4.5 Page fault
A **page fault** happens when a process uses a page that **isn't in RAM** (present bit = 0). It isn't an error; it's the normal way pages get loaded. The **6 steps**:
1. The process accesses a page that isn't in RAM.
2. The **MMU raises a page-fault exception** (an "alarm" generated by the CPU itself); the CPU switches to **kernel mode** and runs the kernel's **page-fault handler**.
3. The OS **finds the page** in the swap area on disk (via controller and driver).
4. It **copies the page into a free frame** in RAM (if none is free, it first evicts a page, [[#5. Hits, misses and page replacement|§5]]).
5. It **updates the page table** (frame number, present bit = 1).
6. It **gives control back** to the process, which **repeats** the instruction that failed, and this time it works.

**Access violation** (also *general protection fault*, misleadingly called *segmentation fault*): a process touches a virtual address it's **not allowed** to (e.g. **writes to a read-only page**, or an address that was never given to it). That **is** an error. Old Windows crashed with a "**blue screen**"; **Linux sends the signal SIGSEGV** to the process (a **signal** = a message from the OS to a process; SIGSEGV usually ends it).

**Kernelspace and userspace:** **kernelspace** = the memory of the **kernel and its extensions** (drivers); **userspace** = the memory of the **running user process**, extended by the **swap** area on disk (on Windows: the **page file**).

---

## 5. Hits, misses and page replacement
- Whenever something is requested from a limited store (RAM, a cache), it's either there (**hit**) or not (**miss**).
$$\text{hit rate} = \frac{\text{hits}}{\text{requests}}, \qquad \text{miss rate} = \frac{\text{misses}}{\text{requests}} = 1 - \text{hit rate}$$
- When the store is full and a miss happens, one page must be **thrown out**. A **replacement strategy** decides which one. A good one keeps the pages that will be needed again soon.

**The strategies, with a picture: a desk with room for 4 books:**

| Strategy | Throws out… | Plain explanation |
|---|---|---|
| **OPT** (optimal) | the page that will be needed again **furthest in the future** | the perfect choice, but it needs to **know the future** → **impossible** in reality; used only as a **yardstick**. If several are never needed again → throw out the oldest (FIFO) |
| **LRU** (*least recently used*) | the page **unused for the longest time** | "the book you haven't opened for longest". Keep a queue: whenever a page is **loaded or used**, it moves to the **front**; evict from the **back**. Drawback: ignores **how often** a page was used |
| **LFU** (*least frequently used*) | the page **used least often** | a **counter** per page. Drawback: a page used heavily long ago keeps a high count and **clogs** the memory. Ties → FIFO |
| **FIFO** (*first in, first out*) | the page **loaded longest ago** | "the book that's been on the desk longest", regardless of use. Suffers from **Belady's anomaly** |
| **Clock / second chance** | the first page with **reference bit 0**, searching from a "clock hand" | loading a page sets R = 0; using it sets R = 1. When searching, a page with R = 1 gets a **second chance**: its R is set to 0 and the hand moves on. Used by **Linux, BSD, VMS, Windows** |
| **TTL** (*time to live*) | the page whose **lifetime ran out** | not used in OSs; used in **web caches** |
| **Random** | a random page | **simple and cheap** (no bookkeeping). Used e.g. in Windows NT 4 on **SMP** systems (*symmetric multiprocessing*: several equal processors) |

**Belady's anomaly:** you'd expect that **more** memory never causes **more** misses. **Laszlo Belady** (1969) showed that with **FIFO**, for certain request orders, **adding memory increases the misses**.

**The Belady example, step by step** (requests 3 2 1 0 3 2 4 3 2 1 0 4, FIFO):
- **3 frames:** 3, 2, 1 → three misses (frames now 3, 2, 1). 0 → miss, evict the oldest (3). 3 → miss, evict 2. 2 → miss, evict 1. 4 → miss, evict 0. 3 → **hit**. 2 → **hit**. 1 → miss, evict 3. 0 → miss, evict 2. 4 → **hit**. → **3 hits** of 12 = 25 %.
- **4 frames:** 3, 2, 1, 0 → four misses. 3 → hit, 2 → hit. 4 → miss (evict 3), 3 → miss (evict 2), 2 → miss (evict 1), 1 → miss (evict 0), 0 → miss (evict 4), 4 → miss (evict 3). → **2 hits** = 16.7 %.
- **More frames, fewer hits** → the anomaly.

**The 24-request table (ex. 6.2)**, how to read and redo it:
- Each strategy is simulated with 4 and with 5 frames; the table gives hits and hit rate. Miss rate = 1 − hit rate.
- The **first 4 (or 5) different pages are always misses**: the desk starts empty ("**cold start**").
- **Doing LRU on paper:** under each request, keep a small queue column with the most recently used page on top. On a hit, move that page to the top. On a miss with full frames, the page at the **bottom** gets replaced, **in the frame where it sits**: pages never wander between frames.
- **LFU as the solution counts it:** a page's counter **starts at 1** when loaded, goes up on each hit, and is **reset** when it's evicted; ties → FIFO.

**The common mistakes, explained:**
- The first loads are **misses**, never hits.
- In **LRU** a hit **moves** the page to the front; in **FIFO** a hit changes **nothing**.
- Pages stay in their row (frame) until evicted.
- Buddy: forgetting to round up, or merging neighbours that aren't buddies.
- Real mode: × **16**, not × 16 KB.
- Static → internal fragmentation; dynamic → external; buddy → both.
- Long pages → **more** internal fragmentation.

---

## ✍️ The practice questions, decoded
**1–24** are the material above: 1–4 → [[#1. Memory management and the three classic methods|§1]] · 5–8 → [[#2. Accessing memory real mode|§2–3]] · 9–13 → [[#4. Paging|§4]] · 14–16 → [[#4.5 Page fault|§4.5]] · 17 (true/false): (a) false: no protection; (b) true: each process sees its own address space as if it had the whole memory; (c) true; (d) false; (e) true; (f) false: long pages waste more; (g) true; (h) true; (i) true · 18 → [[#1.2 Dynamic partitioning|§1.2]] · 19 → buddy trace step 8 · 20: `0x2000` × 16 = `0x20000`; + `0x0100` = `0x20100` · 21–23 → [[#5. Hits, misses and page replacement|§5]] · 24 → [[#4.2 Page size and page-table size|§4.2]].
- **11:** 64-bit systems: in practice limited by the **address lines**: today's CPUs have 48 → $2^{48}$ addresses.

**25–29: the shell tasks.**
- **25–26: cron.** `crontab -e` opens your list of scheduled jobs. Each line: **minute hour day-of-month month weekday command** (weekday 0 = Sunday, 2 = Tuesday; `*` = "every"; `*/3` = "every 3rd").
  - `25 1 * * 2 rm -rfv …/NotImportant/* >> …/EraseLog.txt` = at 01:25 every Tuesday, delete everything in NotImportant (`-v` = verbose: list what's deleted) and append that list to the log.
  - `*/3 14 * 11 2 date … >> Datum.txt` = every 3 minutes during the 14:00 hour, on Tuesdays in November. Inside crontab a `%` must be written `\%`.
- **27: at.** `at 1723 today` schedules a **one-off** job for 17:23; you then type the command (`ps -r` = list the processes currently running) and finish with Ctrl+D. `at 0815 DEC 24` → 08:15 on 24 December.
- **28: sort.** `sort file` sorts lines alphabetically. `-k2.3` = sort by the **2nd field** (words separated by spaces), starting at its **3rd character**. `-k3` = by the 3rd field (the year). `-n` = compare as **numbers**, `-r` = **reverse** (descending). `> Kanzlerdaten.txt` saves the result.
- **29: environment variables** (named values the shell keeps, which programs can read): `export VAR1=Testvariable` creates one; `printenv VAR1` or `echo $VAR1` prints it (`$` = "the value of"); `unset VAR1` deletes it.

## ✅ The "Can I…?" list, decoded
Fragmentation types → [[#1. Memory management and the three classic methods|§1]] · static and dynamic partitioning → [[#1.1 Static partitioning|§1.1–1.2]] · fit strategies → [[#1.2 Dynamic partitioning|§1.2]] · buddy traces → [[#1.3 The buddy method (Donald Knuth)|§1.3]] · real mode → [[#2. Accessing memory real mode|§2]] · the four demands, protected mode, virtual memory, MMU → [[#3. What memory management must provide → protected mode|§3]] · paging, translation, table size → [[#4. Paging|§4–4.2]] · entry bits, PTBR/PTLR, 10/10/12 → [[#4.1 How the MMU translates|§4.1–4.4]] · page fault, SIGSEGV, kernelspace/userspace → [[#4.5 Page fault|§4.5]] · replacement tables, Belady → [[#5. Hits, misses and page replacement|§5]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Access violation (general protection fault, "segfault") | process touching memory it may not; Linux sends SIGSEGV |
| `at` / `cron` | run a command once at a set time / on a repeating schedule |
| Belady's anomaly | FIFO can get more misses with more memory |
| Best / First / Next / Random Fit | ways to choose a free gap |
| Buddy method, buddies | power-of-two blocks; the two halves of one cut |
| Clock (second chance) | evict the first page with reference bit 0 |
| Concatenation ($\Vert$) | writing bit rows one after the other |
| Defragmentation | sliding blocks together to merge gaps |
| Dirty / present / reference bit | changed? / in RAM? / used recently? |
| Dynamic / static partitioning | slices cut to size / fixed in advance |
| Environment variable | named value kept by the shell |
| Exception | an alarm raised by the CPU itself |
| External / internal fragmentation | gaps between blocks / waste inside a block |
| FIFO / LRU / LFU / OPT | oldest / longest unused / least used / needed furthest in future |
| Hit / miss, hit rate / miss rate | found / not found; their shares |
| Kernelspace / userspace | kernel's memory / running process's memory + swap |
| Mapping | which virtual piece lies where physically |
| MMU | Memory Management Unit: translates virtual → physical |
| Multi-level paging (10/10/12) | page tables in levels, to save memory |
| Offset | position inside a segment or page |
| Overlay | loading program parts that overwrite unneeded ones |
| Page / page frame | piece of virtual memory / piece of physical memory |
| Page fault | page not in RAM → OS loads it (6 steps) |
| Page table, PTBR, PTLR | per-process index of pages / its start / its length |
| Page file | Windows's name for swap |
| Protected mode | each process only sees its own virtual memory |
| Real mode | every process sees all memory, no protection, 1 MB |
| Relocation | a process coming back to a different place in RAM |
| Replacement strategy | rule for which page to evict |
| Segment, segment register (CS, DS, SS, ES) | 64 KB area / register naming it (real mode) |
| SIGSEGV | Linux's "invalid memory access" signal |
| Signal | message from the OS to a process |
| SMP | symmetric multiprocessing (several equal CPUs) |
| Swapping | moving memory contents to disk and back |
| TTL | time to live (web caching strategy) |
| Virtual memory | each process's private, gap-free view of memory |

---
➡️ Now open [[OS 05 Memory Management]] and read it from the top. Next companion: [[OS 06 File Systems - Clueless]]
