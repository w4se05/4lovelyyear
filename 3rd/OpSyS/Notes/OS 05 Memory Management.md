---
title: Memory Management, Real/Protected Mode, Virtual Memory, Page Replacement
aliases:
  - OS 05
course: Operating Systems
code: OS 05
type: note
lecture: 5
source: WS2627/OpSys/Slides/bts_WS2627_slideset_05_en.pdf
sheet: 5
status:
up: "[[00 OpSys Plan]]"
prev: "[[OS 04 HDD, SSD and RAID]]"
next: "[[OS 06 File Systems]]"
clueless: "[[OS 05 Memory Management - Clueless]]"
cards:
  - "[[OS-05 Memory Management]]"
tags:
  - os
  - note
---

# OS 05 — Memory Management, Real Mode, Protected Mode, Paging, Page Replacement

> [!nav] ↑ [[00 OpSys Plan|Plan]] · ← [[OS 04 HDD, SSD and RAID|OS 04]] · → [[OS 06 File Systems|OS 06]] · 🐣 [[OS 05 Memory Management - Clueless|Clueless version]] · 🃏 [[OS-05 Memory Management|Cards OS-05]]

> [!abstract] The big picture
> The OS must hand out main memory to processes and take it back. Three old **allocation concepts**: **static partitioning** (internal fragmentation), **dynamic partitioning** (external fragmentation; first/next/best fit) and the **buddy method** (powers of two).
> Then: how processes **address** memory. In **real mode** every process sees all physical memory, with no protection, so it is useless for multitasking. **Protected mode** gives each process its own **virtual address space**; the CPU's **MMU** translates virtual to physical addresses using **page tables** (**paging**). If a page isn't in RAM → **page fault** → the OS loads it from swap. When RAM (or a cache) is full, a **replacement strategy** (OPT, LRU, LFU, FIFO, Clock…) decides which page goes.

> [!info] Exam focus
> This is the most ==calculation-heavy== slide set. Expect at least one of these:
> - ==Buddy allocation trace== (draw the memory after each request/free; show where a request is impossible).
> - ==First / next / best fit==: which free block does each pick?
> - ==Page replacement table== (FIFO, LRU, LFU, OPT) with ==hit and miss rate==; ==Belady's anomaly== with FIFO.
> - ==Paging address translation== (copy the page-table entry's physical page number, keep the offset), ==page-table size==, multi-level split (10/10/12).
> - ==Real mode== address $= \text{segment} \times 16 + \text{offset}$.
> - Definitions / true-false: fragmentation types, virtual memory, MMU, PTBR/PTLR, page fault steps, access violation, kernelspace/userspace, page-table bits.
> Segmentation (as a memory-management method) is ==struck through== on the slides → not required.

---

## 1. Memory management and the three concepts
> [!definition] Memory management
> An essential OS function: **allocating portions of memory to programs at their request**, and **freeing** portions that are no longer needed. Three (older) concepts: **static partitioning**, **dynamic partitioning**, **buddy memory allocation**.

^def-memory-management

> [!definition] Internal vs. external fragmentation
> - **Internal fragmentation:** memory **inside an allocated block** stays unused (the block is bigger than needed).
> - **External fragmentation:** free memory is split into **many small gaps between blocks**, none big enough for a request, although the total would be.

^def-internal-vs-external-fragmentation

### 1.1 Static partitioning
- Main memory is split into partitions of **equal or different sizes** (IBM OS/360 **MFT**).
- **Drawbacks:** **internal fragmentation occurs in any case** → inefficient (different sizes **moderate** the problem but don't solve it); **the number of partitions limits the number of processes**.
- If a process needs more than a partition, only **part of its code** can be in memory → **overlay**: modules loaded later may **overwrite** modules and data.
- **Equal sizes:** doesn't matter which free partition a process gets; if none is free, a process must be swapped out (decided by the scheduler → OS 08).
- **Different sizes:** a process should get a partition that **fits as precisely as possible** (little internal fragmentation). Two options:
  1. **one queue per partition**: drawback, **some partitions may never be used**;
  2. **one queue for all partitions**: flexible, reacts quickly to changing requirements.

### 1.2 Dynamic partitioning
- Each process gets a **gapless partition of exactly the required size** (IBM OS/360 **MVT**).
- **External fragmentation occurs in any case** → inefficient. Fix: **defragmentation**, which requires that **blocks can be relocated** without making references in processes invalid.

| Algorithm | How it searches | Property |
|---|---|---|
| **First Fit** | first free block that fits, **from the beginning** of the address space | **quick** |
| **Next Fit** | first free block that fits, **starting from the latest allocation** | **quickly fragments the large free area at the end** of the address space |
| **Best Fit** | the free block that **fits best** (searches the **entire** address space) | produces **many mini-fragments** and is **slow** |
| **Random** | picks a random fitting free block | |

> [!example]- Worked example: first / next / best fit (sheet 5, ex. 1.11)
> Partitions 0–9: 10 MB (free) · 22 MB (occupied) · 30 MB (free) · 2 MB (occupied, **last assigned**) · 7 MB (occ.) · 17 MB (free) · 12 MB (occ.) · 45 MB (free) · 21 MB (free) · 39 MB (occ.). Request: **21 MB**.
> - **First Fit:** from the top, first free $\geq 21$ → 10 no, **30 MB = partition 2**.
> - **Next Fit:** start after the last assignment (3): 17 no, **45 MB = partition 7**.
> - **Best Fit:** smallest free $\geq 21$: candidates 30, 45, 21 → **21 MB = partition 8**.

### 1.3 Buddy memory allocation (Donald Knuth)
1. Initially **one block covers the whole memory**.
2. A request is **rounded up to the next power of two**, and a free block of that size is searched.
3. If none exists, a block of **double size** is searched and **split into two halves ("buddies")**; the **first half** is allocated. If no double-size block exists, search $4\times$ size, and so on.
4. When memory is freed, check whether **two buddies of the same size** are both free → **recombine** into a larger block (repeat upwards). **Only previously made splits are reversed.**
- **Drawback:** **both internal and external fragmentation.**
- Linux uses a buddy variant for **page allocation**: `cat /proc/buddyinfo` shows per zone the number of free chunks of size $2^0 \dots 2^{10}$ pages (4 KB … 4 MB). Zones: **DMA** (first 16 MB, the 80286 limit $2^{24}$), **DMA32** (16 MB–4 GB, the $2^{32}$ limit), **Normal** ($>$ 4 GB). Page size: `getconf PAGESIZE` → 4096.

> [!example]- Worked example: buddy trace, 1024 KB (sheet 5, ex. 2)
> | Operation | Memory afterwards (left → right) |
> |---|---|
> | start | 1024 |
> | 65 KB → A (128) | **A 128** · 128 · 256 · 512 |
> | 30 KB → B (32) | A 128 · **B 32** · 32 · 64 · 256 · 512 |
> | 90 KB → C (128) | A · B · 32 · 64 · **C 128** · 128 · 512 |
> | 34 KB → D (64) | A · B · 32 · **D 64** · C · 128 · 512 |
> | 130 KB → E (256) | A · B · 32 · D · C · 128 · **E 256** · 256 |
> | free C | C's 128 + its buddy 128 → **256**: A · B · 32 · D · 256 · E · 256 |
> | free B | B 32 + buddy 32 → **64**: A · 64 · D · 256 · E · 256 |
> | 275 KB → F (512) | **impossible**: no free 512 block (free: 64, 256, 256, and the two 256s are not buddies) |
> | 145 KB → G (256) | A · 64 · D · **G 256** · E · 256 |
> | free D | D 64 + buddy 64 → **128**: A · 128 · G · E · 256 |
> | free A | A 128 + buddy 128 → **256**: 256 · G · E · 256 |
> | free G | 256 + G's 256 → **512**: 512 · E · 256 |
> | free E | E + buddy 256 → 512; 512 + 512 → **1024** |
>
> Rules that cost points: always **round up** (65 → 128, 130 → 256), take the **leftmost** fitting block, merge **only buddies** (the two halves of the same split).

> [!example]- Worked example: buddy trace, second version (sheet 5, ex. 3)
> 1024 KB: 284 KB → A (512, left half) · 65 KB → B (128) at 512 · 131 KB → C (256) at 768 · **164 KB → D (256): fails** (no free 256) · 64 KB → E (64) at 640 · free A → 512 · free C → 256 · free E → 128 · free B → $128 + 128$ → 256 → 512 → **1024**.

## 2. Accessing memory: real mode
- 16-bit architectures: $2^{16} =$ **65,536 bytes**; 32-bit: $2^{32} =$ **4 GB**; 64-bit: $2^{64}$ bytes $=$ **16 exabytes**.
- The most obvious idea is to let processes **access memory directly** → **real mode**.

> [!definition] Real mode (real address mode)
> An operating mode of x86-compatible CPUs. **No memory protection**: **each process can access the entire addressable memory**. → **Unacceptable for multitasking OSs** (sheet: "it provides no memory protection").
> - Max **1 MB** (the 8086 has **20 address lines**, $2^{20}$). Only the first **640 KB (lower memory)** are for the OS (MS-DOS) and applications; the other **384 KB (upper memory)** hold the graphics-card BIOS, the graphics-memory window and the mainboard BIOS ROM.
> - The term "real mode" came with the **80286**; in real mode a CPU accesses memory **like an 8086**. **Every x86 CPU starts in real mode.** With BIOS, the boot loader/OS switches to protected mode; with **UEFI**, the firmware does it.
> - Default mode of MS-DOS (PC-DOS, DR-DOS, FreeDOS). Windows 2.0 only real mode; 2.1/3.0 either; **3.1+ only protected mode**.

^def-real-mode-real-address-mode

> [!definition] Real-mode addressing: segment and offset
> Memory is split into **segments of 64 KB**. An address is two 16-bit values in the **segment register** and the **offset register**:
> $$\text{physical address} = \text{segment} \times 16 + \text{offset}$$
> (offset $0 \dots 2^{16} - 1 = 65{,}535$). Segment registers of the 8086: **CS** (code), **DS** (global data), **SS** (stack, local data), **ES** (extra); since the 80386 also **FS, GS**. Real-mode segmentation **organises addresses but gives no protection**.

^def-real-mode-addressing-segment-and-offset

> [!example]- Worked example: real-mode address
> Segment = 0x1234, offset = 0x0010 → $\texttt{0x1234} \times 16 = \texttt{0x12340}$; $+\ \texttt{0x0010} = \mathbf{\texttt{0x12350}}$.
> Decimal: segment 1000, offset 500 → $16{,}000 + 500 = \mathbf{16{,}500}$.
> Multiplying by 16 in hex = **append a 0**.

## 3. Demands on memory management → protected mode
| Demand | Finding |
|---|---|
| **Relocation:** a swapped-out process may come back at any address | processes **must not refer to physical addresses** |
| **Protection:** areas must be protected from other processes | **every access must be checked (by the CPU)** |
| **Shared use:** processes must still be able to cooperate | shared memory (→ OS 09) |
| **Increased capacity:** 1 MB isn't enough; use more than physically present | **swap** parts out when RAM is full |

**Solution: protected mode and virtual memory.**

> [!definition] Protected mode
> Operating mode of x86 CPUs, introduced with the **80286**. Increases addressable memory (16-bit protected mode on 80286 → **16 MB**; 32-bit on 80386 → **4 GB**; later CPUs → depends on the address-bus lines) and **implements virtual memory**: **each process can only access its own virtual memory**; the CPU translates virtual addresses into physical ones with the **MMU**.

^def-protected-mode

> [!definition] Virtual memory
> **Each process has a separate address space**, an **abstraction of the physical memory**. It consists of **logical addresses numbered from 0 upwards** and is **independent of the storage technology and expansion options**. Address spaces can be created and erased as needed and are **protected**: no process can access another's without agreement.
> **Why it uses RAM better:** processes **don't need to be in one piece** in main memory → **external fragmentation is not a problem**. And **more memory can be used than physically exists**; **swapping** happens transparently.

^def-virtual-memory

> [!definition] Mapping / swapping / MMU
> **Mapping:** the virtual memory is **mapped to the physical memory**. **Swapping:** relocating data **from main memory to SSD/HDD and back**. **MMU (Memory Management Unit):** the CPU component that **translates virtual addresses into physical addresses**.

^def-mapping-swapping-mmu

In protected mode the CPU supports **segmentation** (since 80286) and **paging** (since 80386). **Modern x86 OSs run in protected mode and use only paging.**

## 4. Paging
> [!definition] Paging (paged memory management)
> **Virtual pages** of processes are mapped onto **physical pages** in main memory. **All pages have the same length** (usually **4 KB**; 8 KB Alpha/UltraSPARC; 16 KB Apple Silicon). The OS keeps **one page table per process**, recording where each page is. Processes work only with **virtual addresses**, which have two parts: the **more significant part = page number**, the **less significant part = offset** (address inside the page). Address length: 16, 32 or 64 bits.
> **Benefits:** **external fragmentation is irrelevant**; **internal fragmentation only in the last, partially used page** of a process.

^def-paging-paged-memory-management

### 4.1 Address translation by the MMU
1. The CPU issues a **virtual address**. The MMU uses the **page number** as an index into the page table.
2. If the page is present, the entry gives the **physical page address**, which is **concatenated with the offset** → physical address.
3. If the page is not present → **page-fault exception** → the OS loads the page from SSD/HDD (swapping out another page if RAM is full).

> [!definition] PTBR and PTLR
> **Page-Table Base Register:** the address **where the page table of the current process starts**. **Page-Table Length Register:** the **length of the page table** of the current process. They let the MMU find the page table.

^def-ptbr-and-ptlr

> [!example]- Worked example: single-level translation (sheet 5, ex. 4.16)
> 16-bit virtual address `000101 1101110101`: **6 bits page number = 000101 (5)**, **10 bits offset = 1101110101**.
> Page table entry for page 000101 → physical page **111010**.
> Physical address = **111010** $\Vert$ **1101110101** = `1110101101110101`.
> Rule: **replace the page-number bits by the physical-page bits; copy the offset unchanged.** The offset width $= \log_2(\text{page size})$.

### 4.2 Page size and page-table size
- **Short pages:** less internal fragmentation, **bigger page table**. **Long pages:** shorter page table, **more internal fragmentation**.
$$\text{max. page-table size} = \frac{\text{virtual address space}}{\text{page size}} \times \text{entry size}$$
- 32-bit OS, 4 KB pages, 4-byte entries: $2^{32} / 2^{12} \times 2^2 = 2^{22}\,\text{B} =$ **4 MB per process**. Every process in a multitasking OS needs one. (64-bit tables can be much larger, but everyday processes use little memory, so the overhead stays low.)

### 4.3 Page-table entry
| Field | Meaning |
|---|---|
| **Present bit** | is the page **in main memory**? |
| **Dirty (modified) bit** | has the page **been modified**? |
| **Reference bit** | was the page **referenced (read too!)**? Used by replacement strategies (Clock) |
| Read/write bit | user-mode processes may only read, or also write |
| User/supervisor bit | may user-mode processes access the page at all |
| Write-through bit | write-through or write-back for this page |
| Cache-disable bit | may the page be cached |
| **Physical page address** | **concatenated with the offset** of the virtual address |

### 4.4 Multi-level paging
- **Why?** Single-level tables are big (4 MB per process on 32 bit, much more on 64 bit). **Multi-level paging reduces main-memory usage**: the MMU walks the levels step by step, and **pages of the different levels can be swapped out** to free RAM. Single-level is enough for 16-bit.

| Architecture | Levels | Virtual address | Split (last = offset) |
|---|---|---|---|
| **IA32 (x86-32)** | 2 | 32 bit | **10 + 10 + 12** |
| IA32 with PAE | 3 | 32 bit | 2 + 9 + 9 + 12 |
| PPC64 | 3 | 41 bit | 10 + 10 + 9 + 12 |
| **AMD64 (x86-64)** | 4 | 48 bit | **9 + 9 + 9 + 9 + 12** |
| Intel Ice Lake Xeon | 5 | 57 bit | 9 + 9 + 9 + 9 + 9 + 12 |

PAE (Pentium Pro) lets the OS use $>$ 4 GB RAM, but each process is still limited to 4 GB.

> [!example]- Worked example: 10/10/12 split
> Virtual address 0x00403004 = `0000000001 0000000011 000000000100`.
> - Level-1 index (top 10 bits) = **1** → entry 1 of the page directory points to a page table.
> - Level-2 index (next 10 bits) = **3** → entry 3 of that table gives the physical page.
> - Offset (last 12 bits) = **4** → byte 4 inside the 4 KB page ($2^{12} = 4096$).
> Each level has $2^{10} = 1024$ entries.

### 4.5 Page fault
> [!definition] Page-fault exception
> Caused when **a process tries to access a page that is not in physical main memory** (the **present bit** is 0).
> **Steps:** (1) the process requests a page that isn't in RAM → (2) the **MMU triggers a page-fault exception**; the CPU switches to **kernel mode** and runs the kernel's page-fault handler → (3) the OS **locates the page** on the swap (SSD/HDD) via controller and driver → (4) **copies it into a free page** of main memory → (5) **updates the page table** → (6) **returns control** to the process, which **re-executes the instruction** that caused the fault.

^def-page-fault-exception

> [!definition] Access violation / general protection fault
> Also called **segmentation fault / violation**, but it's a **paging** issue, unrelated to segmentation. A process tries to access a **virtual address it is not allowed to access** (e.g. **write to a read-only page**). Result: legacy Windows **crashed (blue screen)**; **Linux sends the signal SIGSEGV**.

^def-access-violation-general-protection-faul

> [!definition] Kernelspace and userspace
> **Kernelspace:** the **OS kernel and kernel extensions (drivers)**. **Userspace:** the **currently running process**, extended by **swap memory** (Windows: page file).

^def-kernelspace-and-userspace

## 5. Hit, miss and page replacement
> [!definition] Hit / miss, hit rate / miss rate
> A request either finds the data (**hit**) or not (**miss**).
> $$\text{hit rate} = \frac{\#\text{hits}}{\#\text{requests}} \in [0,1], \qquad \text{miss rate} = \frac{\#\text{misses}}{\#\text{requests}} = 1 - \text{hit rate}$$
> A good strategy keeps **frequently requested** pages and replaces those **unlikely to be needed soon**.

^def-hit-miss-hit-rate-miss-rate

| Strategy | Replaces… | Notes |
|---|---|---|
| **OPT** (optimal) | the page **not requested for the longest time in the future** | **impossible to implement** (nobody can predict the future); used as a **benchmark**. If the future doesn't decide → FIFO |
| **LRU** (least recently used) | the page **not requested for the longest time** | queue: a loaded or referenced page moves to the **front**; on a miss with full memory the page **at the end** goes. **Drawback: ignores the number of requests** |
| **LFU** (least frequently used) | the page **requested least often** | **reference counter** per page in the page table. **+** counts requests · **−** pages requested often in the past **may block the memory**. Tie → FIFO |
| **FIFO** | the page **in memory for the longest time** | suffers from **Belady's anomaly** |
| **Clock / second chance** | first page with **reference bit 0**, searching from the pointer | loaded → $R = 0$; requested → $R = 1$; pages with $R = 1$ passed during the scan get $R = 0$. Used by **Linux, BSD, VAX/VMS, Windows** |
| **TTL** | page whose **time to live** has expired | not used in OSs, but for **web caching** |
| **Random** | a random page | **simple, resource-saving** (no request info stored); IBM OS/390, Windows NT 4 on SMP, Intel i860 cache |

> [!definition] Belady's anomaly (1969)
> The common assumption: more memory → fewer (or equal) misses. **Laszlo Belady showed that for certain request patterns, FIFO causes *more* misses with *more* memory.** (Sheet: "FIFO produces worse results for certain access patterns with increased memory.") Until then FIFO was considered good.

^def-belady-s-anomaly-1969

> [!example]- Worked example: Belady's anomaly (sheet 5, ex. 6.4)
> Requests: **3 2 1 0 3 2 4 3 2 1 0 4**, FIFO.
> **3 frames:**
>
> | Req | 3 | 2 | 1 | 0 | 3 | 2 | 4 | 3 | 2 | 1 | 0 | 4 |
> |---|---|---|---|---|---|---|---|---|---|---|---|---|
> | F1 | **3** | 3 | 3 | **0** | 0 | 0 | **4** | 4 | 4 | 4 | 4 | 4✓ |
> | F2 | | **2** | 2 | 2 | **3** | 3 | 3 | 3✓ | 3 | **1** | 1 | 1 |
> | F3 | | | **1** | 1 | 1 | **2** | 2 | 2 | 2✓ | 2 | **0** | 0 |
>
> Hits: 3 (the 3, the 2, the 4) → hit rate **$3/12 = 25\,\%$**, miss rate **75 %**.
> **4 frames:** misses on 3, 2, 1, 0, then 3 ✓, 2 ✓, 4 (evicts 3), 3 (evicts 2), 2 (evicts 1), 1 (evicts 0), 0 (evicts 4), 4 (evicts 3) → **2 hits** → **$2/12 = 16.7\,\%$**, miss rate **83.3 %**.
> **More frames, more misses** → Belady's anomaly.

> [!example]- Worked example: the 24-request sequence (sheet 5, ex. 6.2)
> Requests: **1 3 5 4 2 4 3 2 1 0 5 3 5 0 4 3 5 4 3 2 1 3 4 5**
>
> | Strategy | 4 frames: hits / hit rate | 5 frames: hits / hit rate |
> |---|---|---|
> | **OPT** | $15/24 =$ **0.625** | $17/24 =$ **0.708** |
> | **LRU** | $11/24 =$ **0.458** | $14/24 =$ **0.583** |
> | **LFU** | $12/24 =$ **0.5** | $15/24 =$ **0.625** |
> | **FIFO** | $11/24 =$ **0.458** | $15/24 =$ **0.625** |
>
> $\text{Miss rate} = 1 - \text{hit rate}$. The first **4 (or 5) distinct pages are always misses** (cold start).
> **How to do the LRU table on paper:** keep a small "queue" column under each request, most recently used on top. On a hit, move that page to the top. On a miss with full frames, replace the **bottom** page *in the frame where it sits* (pages never move between frames).
> **LFU detail used in the solution:** the counter of a page **starts at 1 when it is loaded** and is **reset when the page is evicted**; ties are broken by **FIFO**.

> [!warning] Common mistakes
> - Counting the **first loads** as hits. They are **misses**. (Your Error Log example.)
> - In **LRU**, a hit **updates** the page's position; in **FIFO** a hit changes **nothing**.
> - Moving pages between rows: a page **stays in its frame** until evicted.
> - Buddy: forgetting to **round up to a power of two**, or merging two neighbours that **are not buddies**.
> - Real mode: $\text{segment} \times \mathbf{16}$, not $\times$ 16 KB or $\times$ 64 KB.
> - Static partitioning → **internal** fragmentation · dynamic → **external** · buddy → **both**.
> - Long pages have **more** internal fragmentation (sheet true/false).

---

## ✍️ Practice (exercise sheet 5, answers hidden)

> [!question]- 1. Which methods cause internal fragmentation? Which external?
> Internal: **static partitioning, buddy**. External: **dynamic partitioning, buddy**.

> [!question]- 2. How can external fragmentation be fixed?
> By **defragmentation**. (For virtual memory, external fragmentation is irrelevant.)

> [!question]- 3. Which concept searches the entire address space for the best-fitting block? Which starts from the beginning? Which from the latest allocation? Which picks randomly? Which fragments the end quickly? Which is slow with many mini-fragments?
> Best Fit · First Fit · Next Fit · Random · Next Fit · Best Fit.

> [!question]- 4. "Static partitioning can only be implemented with partitions of equal size." True or false?
> **False.** Different sizes are possible.

> [!question]- 5. Describe real mode, and why it can't be used for multitasking.
> **Each process can access the entire addressable memory.** It provides **no memory protection**.

> [!question]- 6. Describe protected mode and virtual memory.
> **Each process can only access its own virtual memory**; the CPU translates virtual addresses into physical ones with the **MMU**. Virtual memory: each process has a **separate address space**, an abstraction of physical memory, with **logical addresses from 0 upwards**, independent of the storage technology and expansion options.

> [!question]- 7. Why does virtual memory use main memory better?
> Processes **don't need to be in one piece** in main memory, so **external fragmentation is not a problem**.

> [!question]- 8. Describe mapping, swapping, the MMU and its function.
> Mapping: virtual memory is **mapped to physical memory**. Swapping: relocating data **from main memory to SSD/HDD and back**. **MMU** = Memory Management Unit; it **translates virtual into physical addresses**.

> [!question]- 9. Describe paging.
> **Virtual pages are mapped onto physical pages; all pages have the same length** (usually 4 KB). The OS keeps a **page table per process**. Virtual addresses = **page number** (high part) + **offset** (low part). Address length 16, 32 or 64 bit.

> [!question]- 10. Where does internal fragmentation occur in paging?
> **Only in the last page** of a process.

> [!question]- 11. Max. number of addresses for a 16-, 32- and 64-bit system?
> $2^{16}$ · $2^{32}$ · depends on the **address bus**: modern CPUs have **48 lines** → **$2^{48}$**.

> [!question]- 12. Why multi-level paging instead of single-level?
> With 4 KB pages, **each process's page table can be 4 MB on 32-bit** (much more on 64-bit). Multi-level paging **reduces main-memory usage**, since pages of the different levels **can be swapped out**.

> [!question]- 13. Purpose of PTBR and PTLR?
> **PTBR:** address where the **current process's page table starts**. **PTLR:** **length** of that page table.

> [!question]- 14. What causes a page fault, and what are the 6 stages?
> A process accesses a page **not in physical main memory**. (1) request → (2) **exception**, switch user → kernel mode → (3) **locate the page on swap** via controller and driver → (4) **copy it into a free page** of RAM → (5) **update the page table** → (6) **return control** to the process.

> [!question]- 15. What causes an access violation (general protection fault), and what is the effect?
> A process accesses a **virtual address it is not allowed to access**. Effect: legacy Windows → crash / blue screen; **Linux → signal SIGSEGV**.

> [!question]- 16. Content of kernelspace and userspace?
> Kernelspace: **kernel and kernel extensions (drivers)**. Userspace: **the running process, extended by swap** (Windows: page file).

> [!question]- 17. True or false: (a) real mode suits multitasking (b) in protected mode each process runs in its own copy of the physical address space (c) static partitioning → internal fragmentation (d) dynamic partitioning → no external fragmentation (e) all pages same length (f) long pages → little internal fragmentation (g) short pages → bigger page table (h) MMU translates logical to physical (i) modern x86 OSs use protected mode and only paging
> (a) **F** (b) **T** (c) **T** (d) **F** (e) **T** (f) **F** (g) **T** (h) **T** (i) **T**

> [!question]- 18. Dynamic partitioning: 10 free · 22 occ · 30 free · 2 occ (last assigned) · 7 occ · 17 free · 12 occ · 45 free · 21 free · 39 occ. Where does a 21 MB process go with First / Next / Best Fit?
> First Fit **2** (30 MB) · Next Fit **7** (45 MB) · Best Fit **8** (21 MB).

> [!question]- 19. Buddy, 1024 KB: requests 65 (A), 30 (B), 90 (C), 34 (D), 130 (E); free C; free B; request 275 (F). What happens with F?
> After the frees: A 128 · 64 free · D 64 · 256 free · E 256 · 256 free. **F needs 512 → impossible**, no free 512 block (the free 256s are not buddies of each other).

> [!question]- 20. Real mode: segment 0x2000, offset 0x0100. Physical address?
> $\texttt{0x2000} \times 16 = \texttt{0x20000}$; $+\ \texttt{0x0100} = \mathbf{\texttt{0x20100}}$.

> [!question]- 21. Why can't OPT be implemented?
> **Nobody can predict the future**; the future request sequence is unknown.

> [!question]- 22. Key message of Belady's anomaly?
> **FIFO produces worse results (more misses) for certain access patterns when the memory is increased.**

> [!question]- 23. FIFO, 3 then 4 frames, requests 3 2 1 0 3 2 4 3 2 1 0 4. Hit rates?
> 3 frames: **$3/12 = 25\,\%$**. 4 frames: **$2/12 = 16.67\,\%$**. → Belady.

> [!question]- 24. Page table size: 32-bit addresses, 4 KB pages, 4-byte entries?
> $2^{32} / 2^{12} = 2^{20}$ entries $\times\ 4\,\text{B} =$ **4 MB**.

> [!question]- 25. Shell: cron job that empties `~/NotImportant` every Tuesday at 1:25 am and appends the output to `~/EraseLog.txt`.
> `crontab -e`, then: `25 1 * * 2 rm -rfv /home/USERNAME/NotImportant/* >> /home/USERNAME/EraseLog.txt`
> Fields: **minute hour day-of-month month weekday command** (weekday 0 = Sunday, 2 = Tuesday).

> [!question]- 26. Shell: cron job every 3 minutes between 14:00 and 15:00 on Tuesdays in November that appends date and time to `Datum.txt`.
> `*/3 14 * 11 2 date +"Heute ist der \%x\%nDie Uhrzeit ist \%H:\%M:\%S Uhr\%n****" >> Datum.txt` (`%` must be escaped as `\%` in crontab).

> [!question]- 27. Shell: an at job for 17:23 today that lists running processes; one for 24 Dec 8:15 printing "It's christmas!".
> `at 1723 today` → `ps -r` · `at 0815 DEC 24` → `echo "It's christmas!"` (end input with Ctrl+D).

> [!question]- 28. Shell: sort `Kanzler.txt` (lines "Firstname Lastname Year") by first name; by the 3rd letter of the last name; by year; by year descending into `Kanzlerdaten.txt`.
> `sort Kanzler.txt` · `sort -k2.3 Kanzler.txt` (the sheet writes `-k+2.4`) · `sort -k3 Kanzler.txt` · `sort -k3 -nr Kanzler.txt > Kanzlerdaten.txt`

> [!question]- 29. Shell: create environment variable `VAR1=Testvariable`, print it, delete it.
> `export VAR1=Testvariable` · `printenv VAR1` (or `echo $VAR1`) · `unset VAR1`

## ✅ Can I…?
- [ ] define memory management, internal vs. external fragmentation, and say which method causes which
- [ ] explain static partitioning (overlay, one queue vs. many) and dynamic partitioning
- [ ] pick the block for **first / next / best fit** in a given layout
- [ ] run a **buddy trace** with requests, an impossible request and frees with merging
- [ ] explain **real mode** (1 MB, 640/384 KB, segment registers) and compute **$\text{segment} \times 16 + \text{offset}$**
- [ ] list the 4 demands (relocation, protection, shared use, capacity) and explain **protected mode, virtual memory, mapping, swapping, MMU**
- [ ] explain **paging**, translate a virtual address with a page table, and compute a **page-table size**
- [ ] name the page-table bits (present, dirty, reference, …), PTBR/PTLR, and explain **10/10/12** multi-level paging and why it exists
- [ ] list the **6 page-fault steps**; explain access violation / SIGSEGV; kernelspace vs. userspace
- [ ] fill **OPT, LRU, LFU, FIFO** tables with hit/miss rates, explain **Clock**, and demonstrate **Belady's anomaly**

## 🔗 Sources
Slides: [bts_WS2627_slideset_05_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_05_en.pdf) · Sheet 5 + solution (the tables are on pp. 9–12 of the solution) · Previous: [[OS 04 HDD, SSD and RAID]] · Next: [[OS 06 File Systems]] · [[OS Calculations]] · [[OS Shell Reference]]
