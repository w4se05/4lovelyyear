---
title: Draft of the handwritten A4 sheet (one side)
course: Operating Systems
type: summary
up: "[[00 OpSys Plan]]"
tags:
  - os
  - summary
  - exam
---

# OS A4 Sheet Draft

> [!info] Rules and how to use this
> The exam allows **one handwritten A4 sheet, one side**. Everything below is a **draft to copy by hand**. Writing it out is itself revision, so don't print it.
> - It holds only things that are **hard to remember under pressure**: formulas, tables, orders, flags.
> - Definitions you can explain in your own words stay out; they live in the notes.
> - Layout tip: **4 columns**, small but readable. The blocks are ordered so that related ones sit next to each other.
> - Cut anything you already know by heart in the last week (E−3). Add anything you got wrong in mock exams.

---

### Block 1 — Numbers (OS 01–04)
- $2^{10}$ K · $2^{20}$ M · $2^{30}$ G · $2^{40}$ T. $\text{Addresses} = 2^{\text{lines}}$. $\text{Bytes per transfer} = \text{bus bits} / 8$. $\text{Rate} = \text{bytes} \times \text{clock}$.
- 16 bit → 64 KB · 20 → 1 MB · 24 → 16 MB · 32 → 4 GB · 36 → 64 GB · 48 → 256 TB · 64 → 16 EB.
- **Rotational latency $= 30\,000 / \text{RPM}$ [ms]**; $\text{access} = \text{seek} + \text{latency}$. 7200 → 4.17 ms; 5400 → 5.56 ms.
- **$\text{CHS} = \text{cyl} \times \text{heads} \times \text{spt} \times 512\,\text{B}$.**
- **RAID:**

| Level | Net | Failures | Min. drives |
|---|---|---|---|
| 0 | n | 0 | 2 |
| 1 | 1 | n−1 | 2 |
| 5 | n−1 | 1 | 3 |
| 6 | n−2 | 2 | 4 |

  $P$ = XOR of the blocks; a lost block = XOR of the rest + P. RAID 10 = RAID 0 over RAID 1s.
- Write-back = dirty bit, fast, can be inconsistent. Write-through = consistent, slow.

### Block 2 — Memory (OS 05)
- Static partitioning → **internal** fragmentation · dynamic → **external** · buddy → **both**.
- First fit = from the start; next fit = from the last allocation; best fit = smallest that fits (slow, mini-fragments).
- **Buddy:** round up to $2^k$ → leftmost → split in halves → merge **only buddies**.
- **Real mode $= \text{segment} \times 16 + \text{offset}$** (hex: append a 0). 1 MB, $640 + 384$ KB.
- **Paging:** $\text{offset bits} = \log_2(\text{page size})$; replace the page number, keep the offset.
  - **$\text{Table size} = \text{space} / \text{page} \times \text{entry}$** (32 bit, 4 KB, 4 B → 4 MB).
  - IA-32 split **10/10/12**; AMD64 9/9/9/9/12.
- PTE bits: present, dirty, reference, R/W, U/S, write-through, cache-disable, frame.
- **Page fault, 6 steps:** request → MMU exception (kernel mode) → find the page in swap → copy into a free frame → update the table → re-run the instruction.
- **Replacement victims:** OPT = furthest future · LRU = longest unused · LFU = lowest counter (tie → FIFO) · FIFO = oldest · Clock = first $R = 0$.
  - **First loads = misses.** Belady: FIFO, more frames → more misses.

### Block 3 — File systems (OS 06)
- Inode = all metadata **except the name**; directory = name + inode number. `df -i`.
- ext2/3: **12 direct** + single, double and triple indirect (4 KB clusters → 48 KB direct).
- **ext4: 12 B header + $4$ extents $\times$ 12 B → 512 MB.**
- **Block group $= 8 \times \text{cluster size}$ clusters** (4 KB → 32 768 → 128 MB).
- Minix: boot · super · inode bitmap · cluster bitmap · inodes · data.
- FAT12 $2^{12}$ clusters, 16 MB · FAT16 65 524 · FAT32 $2^{28}$ clusters, **4 GB file limit (4-byte size field)** · exFAT $2^{32}$, 16 EB.
- 8.3 name: strip specials and dots, uppercase, first 6 + `~1` + 3 after the dot.
- **Journaling:**
  - metadata (NTFS, XFS): data loss possible;
  - full: all writes twice;
  - **ordered** (ext3/4 default, JFS only): data first, then metadata.
- **Extent = (start in file, length, first cluster on disk).** NTFS data runs = VCN, length, LCN; files $\leq$ 900 B inside the MFT; MFT reserves 12.5 %.
- COW: old clusters preserved + changes in new clusters; snapshots (ZFS, btrfs, ReFS).
- Write-through: `O_DIRECT|O_SYNC`, `-o sync`, `dax`.
- Defragmentation helps only forward reading with huge seeks; a bigger cache beats it.

### Block 4 — Processes (OS 07)
- Context = **user** (virtual memory, NOT in the PCB, too big) + **hardware** (PC, SP, BP, IR, accumulator, PTBR, PTLR) + **system** (PID, PPID, state, priority, files…).
- Dispatcher = does the transitions · scheduler = picks the order.
- **7-state labels:**
  - add → new → enter → ready;
  - ready → running: dispatch; running → ready: timeout;
  - running → blocked: wait for event; blocked → ready: event occurred;
  - blocked ⇄ blocked susp. (suspend / activate) → ready susp. (event occurred);
  - ready ⇄ ready susp. (suspend / activate); running → ready susp. (suspend);
  - running → exit → retire.
  - Linux: user running ⇄ kernel running (syscall/interrupt, return), kernel running → ready (preempt).
- **fork:** −1 error · 0 child · >0 parent (= child's PID). Forking = fork, chaining = exec, creation = fork + exec. Orphan → init (PPID 1). Zombie = exited, waiting for `wait`.
- **Layout, top → bottom:** kernel · argv/env · stack ↓ · mmap ↓ · heap ↑ · BSS (uninit., zeroed) · data (init.) · text (code, constants, read-only).
- **read() steps:** params on the stack → library wrapper → EAX = number, EBX/ECX/EDX = params (64-bit: RAX; RDI/RSI/RDX) → **int 0x80** → handler → syscall table → execute → back to the library → back to the user → clean the stack.
- Ring 0 kernel, ring 3 user.
- `ps` columns: C % CPU · SZ virtual size · RSS physical KB · PSR core · TTY terminal · TIME CPU time.

### Block 5 — Scheduling (OS 08)
- **$\text{Runtime} = \text{finish} - \text{arrival} = \text{CPU} + \text{wait}$. $\text{Wait} = \text{runtime} - \text{CPU}$.**
- Non-preemptive: FCFS (and priority/EDF can be either). Preemptive: RR, fair-share, MLFQ, CFS, EEVDF. **Unfair: priority only (starvation).**
- RR: queue, one quantum, back to the end; $q = \infty$ is FCFS.
- **MLFQ:** new → top queue; RR in each; used the full slice → one queue lower; gave it up → stays.
- **CFS:** red-black tree by vruntime, the leftmost runs, nice values weight the clock, $1/n$ share. Linux 2.6.23–6.5.
- **EEVDF (6.6+):** $\text{lag} = \text{deserved} - \text{received}$; eligible if $\text{lag} \geq 0$; earliest virtual deadline runs; $\sum \text{lag} = 0$.
- Linux classes: FIFO and RR (real-time), DEADLINE = EDF, OTHER = CFS/EEVDF.

### Block 6 — Synchronization and IPC (OS 09)
- **Coffman:** mutual exclusion · hold and wait · no preemption · circular wait.
- **Matrices:** $A = E - \sum C$; find $R$ row $\leq A$ → $A \mathrel{+}= C$ row; repeat. Stuck → deadlock.
- Signaling = order; locking = no overlap. Busy waiting wastes CPU; signal/wait lets only 1 waiter.
- **IPC table** (SHM · MQ · anonymous pipe · named pipe · socket):

| Property | SHM | MQ | anon. pipe | named pipe | socket |
|---|---|---|---|---|---|
| Message-based | ✗ | ✓ | ✓ | ✓ | ✓ |
| Bidirectional | ✓ | ✓ | ✗ | ✗ | ✓ |
| Processes must be related | | | ✓ | | |
| Across systems | | | | | ✓ |
| Persistent without a process | ✓ | ✓ | ✗ | ✓ | ✗ |
| OS synchronizes | ✗ | ✓ | ✓ | ✓ | ✓ |

- System V calls: shmget / shmat / shmdt / shmctl · msgget / msgsnd / msgrcv / msgctl · semget / semctl / semop. `ipcs` / `ipcrm`.
- Pipe full → writer blocks; pipe empty → reader blocks. UDP = datagram, TCP = stream.
- TCP server: socket → bind → listen → accept → send/recv → close.
- **P = try to decrement (block at 0), V = increment and wake one waiter.** Binary semaphore = 1 = mutex.
- **Producer:** P(empty) P(mutex) put V(mutex) V(filled). **Consumer:** P(filled) P(mutex) take V(mutex) V(empty). $\text{empty} = N$, $\text{filled} = 0$, $\text{mutex} = 1$.

### Block 7 — Virtualization: leave it off
Slide set 10 is **not examined** (FAQ). Use the space for your Error Log items instead.

### Block 8 — Shell (sheets 1–10)
- `chmod` r4 w2 x1 · `umask 222`.
- **cron:** `min hour dom month dow cmd`, `1-5` = Mon–Fri, `*/3`, `\%`.
- `at 0815 DEC 24`.
- `sort -k3 -nr` · `sed "s/a/b/g"`, `-n "2,5p"`, `"n;d;"`, `"s/<[^>]*>//g"` · `awk '$7>35000'`, `END{}`.
- `tar -cjvf` · test flags `-e -f -d -L -S -p -x -w` · `[ $a -eq $b ]` · `` `expr $a \* $b` `` · `case … esac` · `select` · `. lib` · `$RANDOM` · `printf "%04u"`.

## 🔗 Links
[[00 OpSys Plan]] · [[OS Calculations]] · [[OS Shell Reference]]
