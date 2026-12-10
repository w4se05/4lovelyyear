---
title: Computer Architecture, Input/Output Devices and Computer Data Storage
aliases:
  - OS 03
course: Operating Systems
code: OS 03
type: note
lecture: 3
source: WS2627/OpSys/Slides/bts_WS2627_slideset_03_en.pdf
sheet: 3
status:
up: "[[00 OpSys Plan]]"
prev: "[[OS 02 Classifications, Kernels and Booting]]"
next: "[[OS 04 HDD, SSD and RAID]]"
clueless: "[[OS 03 Computer Architecture, IO and Storage - Clueless]]"
cards:
  - "[[OS-03 Architecture and Storage]]"
tags:
  - os
  - note
---

# OS 03 — Computer Architecture, I/O Devices and Data Storage

> [!nav] ↑ [[00 OpSys Plan|Plan]] · ← [[OS 02 Classifications, Kernels and Booting|OS 02]] · → [[OS 04 HDD, SSD and RAID|OS 04]] · 🐣 [[OS 03 Computer Architecture, IO and Storage - Clueless|Clueless version]] · 🃏 [[OS-03 Architecture and Storage|Cards OS-03]]

> [!abstract] The big picture
> The OS exists to help processes **use the hardware**, so you need to know the hardware it manages. This slide set covers the **von Neumann architecture** (CPU = control unit + ALU + registers, connected by **data, address and control buses**), the **fetch-decode-execute cycle**, how buses evolved (northbridge/southbridge → everything moved into the CPU), the two kinds of **I/O devices** (character / block) and the **three ways to read data** from them (busy waiting, interrupts, DMA). It ends with **data storage**: technologies, the **memory hierarchy** (primary / secondary / tertiary) and the two **cache write policies** (write-through / write-back).

> [!info] Exam focus
> - "==Architecture and I/O==" was the ==biggest task (≈ 16 points)== in WS24/25. Expect: name the CPU components and the 3 buses with their tasks, explain the 6 steps of the von Neumann cycle, character vs. block devices, the three I/O methods ==with one benefit and one drawback each==, primary/secondary/tertiary storage, near-line vs. off-line, write-through vs. write-back and dirty bits.
> - Small calculations: ==address-bus lines → addressable memory== ($2^n$) and ==data-bus lines → bytes per clock==.
> - Sheet 3 also has the ==punch card== encoding task and shell tasks on **permissions, `umask`, hard and symbolic links, wildcards and `grep`**.
> - You can skip: CPU model tables, chiplet / Apple M5 details (just know the trend: chipset functions moved into the CPU), magneto-optical details.

---

## 1. Why hardware in an OS course?
Operating systems **assist users and their processes in using the hardware**. Without understanding the CPU, memory, storage and buses you can't understand how an OS works. (Dijkstra: *"Computer Science is no more about computers than astronomy is about telescopes."*)

## 2. The von Neumann architecture
> [!definition] Von Neumann architecture (1946)
> The idea and structure of a **general-purpose computer** that is **not limited to a fixed program** and has **input and output devices**. In a von Neumann computer:
> - **data and programs are binary coded**,
> - **data and programs are stored in the same memory**.
> Essential concepts were already developed by **Konrad Zuse (1936)** and implemented in the **Z1 (1937)**. Von Neumann's merit: he developed and built computers in a **scientific, mathematical way**.

^def-von-neumann-architecture-1946

### 2.1 The CPU and its components
- According to von Neumann, the memory is **outside** the CPU. In modern systems **parts of the memory (registers, cache levels) are inside** the CPU.
- Most components are **passive and controlled by the CPU**. Programs are **sequences of machine instructions** at **successive memory addresses**; the CPU executes them step by step.

> [!definition] The three components of the CPU (as asked in sheet 3)
> 1. **Control unit**: **interprets instructions**, **coordinates** the other CPU components, controls the **I/O devices and the control bus**.
> 2. **Arithmetic logic unit (ALU)**: **manipulates data and addresses**; carries out **logical** (NOT, AND, OR, XOR…) and **mathematical** (ADD, SUB…) operations.
> 3. **Memory**: **registers** for short-term storage of operands and addresses, running at **CPU speed**. (Cache and main memory store programs and data.)
> The slides also phrase it as "a CPU consists of **ALU and control unit**", with I/O devices and memory required too. The sheet's answer is **ALU, control unit, memory**.

^def-the-three-components-of-the-cpu-as-asked

### 2.2 Instruction cycle (fetch-decode-execute cycle)
Repeated from boot-up to shutdown; each phase can take several clock cycles. **Learn the 6 steps in order.**

| # | Step | What happens |
|---|---|---|
| 1 | **FETCH** | fetch the next instruction from memory into the **instruction register** |
| 2 | **DECODE** | the **control unit** resolves the instruction into **switching instructions for the ALU** |
| 3 | **FETCH OPERANDS** | fetch any **operands** (parameters) from memory |
| 4 | **EXECUTE** | the **ALU** carries out the instruction |
| 5 | **UPDATE PROGRAM COUNTER** | the **program counter** is set to the **next instruction** |
| 6 | **WRITE BACK** | the result is stored in a **register, main memory**, or sent to an **output device** |

Modern CPUs still implement this cycle and the von Neumann idea. The only differences: **I/O devices can't be on one single bus with the CPU** any more, and **registers and L1/L2/L3 cache are inside the CPU**.

## 3. Bus systems

> [!definition] The three buses
> - **Data bus**: transmits **data** between CPU, main memory and I/O devices. The **number of lines = how much data per clock cycle**; usually equal to the **register size of the ALU**. Modern CPUs: **64 lines** → **64 bits = 8 bytes per clock**.
> - **Address bus**: transmits **memory addresses**; memory and I/O devices are addressed via this bus. **Number of lines = maximum number of memory addresses**: $n$ lines → **$2^n$ addresses**.
> - **Control bus**: transmits **commands** (e.g. read/write requests) **from the CPU** and returns **status signals from the I/O devices**. Also carries the **interrupt request** lines. Typically **$\leq 10$ lines**.
> **Address bus vs. control bus:** components are **addressed** via the address bus and **told what to do** via the control bus.

^def-the-three-buses

| CPU | Address lines | Max. addressable |
|---|---|---|
| 4004 | 4 | $2^4 = 16$ bytes |
| 8008 | 8 | $2^8 = 256$ bytes |
| 8080 | 16 | $2^{16} =$ 64 KB |
| 8086 / 8088 | 20 | $2^{20} =$ **1 MB** |
| 80286, 386SX | 24 | $2^{24} =$ 16 MB |
| 386DX … Pentium 4 | 32 | $2^{32} =$ **4 GB** |
| Pentium Pro, Core i7 | 36 | $2^{36} =$ 64 GB |
| AMD64 (modern x86-64) | 48 | $2^{48} =$ **256 TB** |

> [!example]- Worked example: bus calculations
> **a) How many address lines are needed to address 16 GB byte-wise?** $16\,\text{GB} = 2^4 \cdot 2^{30} = 2^{34}$ bytes → **34 lines**.
> **b) A CPU has 36 address lines. How much memory can it address?** $2^{36}\,\text{bytes} = 2^6 \cdot 2^{30} = \mathbf{64}\,\textbf{GB}$.
> **c) A data bus has 32 lines. How many bytes per clock cycle?** $32\,\text{bits} / 8 = \mathbf{4}\,\textbf{bytes}$.
> **d) A 64-bit data bus runs at 100 MHz. Maximum transfer rate?** $8\,\text{bytes} \cdot 100 \cdot 10^6\,/\text{s} = \mathbf{800}\,\textbf{MB/s}$.
> Powers of two to know: $2^{10} = 1\,\text{K}$, $2^{20} = 1\,\text{M}$, $2^{30} = 1\,\text{G}$, $2^{40} = 1\,\text{T}$.

### 3.1 Chipset: northbridge, southbridge, FSB (until ≈ 2008/9)
> [!definition] Chipset, northbridge, southbridge, FSB
> The **chipset** connects the CPU with the rest of the system. It consists of:
> - **Northbridge**: **close to the CPU** for rapid transfer; connects **main memory and graphics card(s)** with the CPU.
> - **Southbridge**: for **"slow" connections** like **Ethernet, SATA, USB**.
> The bus between CPU and chipset is the **Front Side Bus (FSB)**. It **contains the address bus, data bus and control bus**.

^def-chipset-northbridge-southbridge-fsb

### 3.2 Bus systems today
- Unlike von Neumann's design, **I/O devices are not directly connected to the CPU**; **controllers** sit between the devices and the CPU. Many **serial and parallel buses**, more and more **point-to-point** connections.

| | Internal | External |
|---|---|---|
| **Parallel** | PATA (IDE), PCI, ISA, SCSI | PCMCIA, SCSI |
| **Serial** | SATA, PCI Express | Ethernet, FireWire, USB, eSATA |
- **Trend:** for performance and cost reasons, **more and more of the chipset moves into the CPU**: ≈ 2008 the **memory controller**, ≈ 2009 the **PCIe interface**, then the whole **northbridge**. Benefit: **reduced cost**. Since then the southbridge is called **Platform Controller Hub (PCH)**.
- Modern x86: **chiplets** (CPU dies + an I/O die with memory controller, PCIe, USB, GPU) and an external chipset for extra I/O. Apple silicon: a **system-on-a-chip** with **unified memory** shared by CPU, GPU and NPU, avoiding copies between CPU and GPU memory.

## 4. Input/output devices

> [!definition] Character devices vs. block devices
> Distinguished by their **minimum transfer unit**:
> - **Character devices**: communication with the CPU takes place **on arrival/request of every single character**. Examples: **mouse, keyboard, printer, terminal, magnetic tape**.
> - **Block devices**: data transfer takes place **only when an entire block (e.g. 1–4 KB)** is present. Examples: **HDD, SSD, CD/DVD drive, floppy drive**.

^def-character-devices-vs-block-devices

**Reading a record from an HDD:** (1) the CPU receives the read request from a process → (2) the CPU sends an I/O command **via the driver to the controller** → (3) the controller locates the record → (4) the process receives the record.

### 4.1 The three ways to read data
> [!definition] Busy waiting
> The driver sends the request to the device and **waits in an infinite loop** until the controller reports that the data is available; then the data is written into memory and the process continues. Example: **Programmed I/O (PIO)**: the CPU copies data between devices and memory using read/write commands.
> **Benefit:** **no additional hardware** needed. **Drawback:** **causes CPU workload** and **slows down the simultaneous execution of several processes** (the CPU must check periodically).
> Used by: PATA drives in PIO mode, legacy serial/parallel ports, PS/2 keyboard and mouse.

^def-busy-waiting

> [!definition] Interrupt-driven I/O
> Precondition: an **interrupt controller** and a **control-bus line** for interrupts. The driver starts the I/O operation and **sleeps until an interrupt** arrives. **The CPU is not blocked** meanwhile and the OS can give it to other processes. On the interrupt, the driver wakes up, the CPU fetches the data from the controller into memory, and the interrupted process continues.
> **Benefits:** **CPU not blocked**, **several processes can run simultaneously**. **Drawback:** **additional hardware (interrupt controller)** required.

^def-interrupt-driven-i-o

> [!definition] Direct Memory Access (DMA)
> Precondition: a **DMA controller**, which **transfers data directly between main memory and the I/O device** and **triggers an interrupt when the transfer is done**. Examples: HDD/SSD, sound card, network adapter, TV tuner. Protocol example: **Ultra-DMA (UDMA)**, successor of PIO.
> **Benefit:** **relieves the CPU** of copying individual data words → reading causes **no CPU workload**, other processes aren't slowed down. **Drawback:** **additional hardware (DMA controller)** required (integrated in the chipset since the late 1980s).

^def-direct-memory-access-dma

| Method | CPU busy? | Extra hardware | Benefit | Drawback |
|---|---|---|---|---|
| Busy waiting | **yes**, polls | none | no extra hardware | CPU load, slows other processes |
| Interrupt-driven | no, driver sleeps | **interrupt controller** | CPU free, multitasking | extra hardware |
| DMA | no, not even for copying | **DMA controller** | no CPU load for the transfer | extra hardware |

## 5. Computer data storage
- Stores **data and executables**. Different storage is attached via different buses → the **memory hierarchy**.
- **Why a hierarchy? The price-performance ratio:** the **faster** a storage is, the **more expensive** it is and the **smaller its capacity**.

### 5.1 Storage technologies
| Storage | Write | Read | Access | Moving parts | Persistent |
|---|---|---|---|---|---|
| Punched tape, **punch card** | mechanical | | sequential | yes | yes |
| **Magnetic tape**, magnetic stripe card, Datasette | magnetic | | sequential | yes | yes |
| Drum memory, floppy, **HDD** | magnetic | | random | yes | yes |
| Magnetic-core memory, bubble memory | magnetic | | random | no | yes |
| **Cache and registers (SRAM)** | electric | | random | no | **no** |
| **Main memory (DRAM)** | electric | | random | no | **no** |
| **Flash** (USB stick, SSD, SD card) | electric | | random | no | yes |
| CD/DVD-ROM | mechanical (pressing) | optical | random | yes | yes |
| CD-R/RW, DVD±R/RW | optical | optical | random | yes | yes |
| MiniDisc, MO disk | magneto-optical | optical | random | yes | yes |

> [!definition] Random access
> The medium **does not need to be searched sequentially from the start** (like a magnetic tape) to find a record; heads or a laser can **jump to any point within a known maximum time**.

^def-random-access

- **Mechanical:** punch card (one line of **80 characters**), punched tape (8 data holes per row → **1 byte per row**), **pressed** CDs/DVDs (pits and lands, injection moulding with a stamper).
- **Magnetic:** read/write heads detect and change the magnetisation (except magnetic-core memory). **Rotating:** HDD, floppy, drum memory. **Non-rotating:** magnetic-core memory, magnetic tape, stripe card, Datasette, bubble memory.
- **Magneto-optical** (obsolete, ≈ 1990–2005): written magnetically after **laser heating to the Curie point** (insensitive to magnetic fields), read optically.
- **Electric, volatile (RAM):**
  - **SRAM**: information in **flip-flops**, kept while voltage is present; **faster and more expensive than DRAM** → **cache and registers**.
  - **DRAM**: information in **capacitors**, needs **periodic refreshing** (leakage currents); data lost without voltage or if refreshed too late → **main memory**.
- **Electric, non-volatile:** ROM (e.g. EEPROM), **flash** (→ [[OS 04 HDD, SSD and RAID|OS 04]]).

> [!definition] Benefits of storage without moving parts (sheet 3)
> **Lower power consumption, less waste heat, mechanical robustness, no noise.**

^def-benefits-of-storage-without-moving-parts

### 5.2 The memory hierarchy
From fast/small/expensive (top) to slow/big/cheap (bottom): **registers → cache (L1, L2, L3) → main memory → SSD/HDD → tape / optical / near-line and off-line storage**.

> [!definition] Primary, secondary, tertiary storage
> - **Primary storage:** the **CPU has direct access**: **registers, cache, main memory**.
> - **Secondary storage:** accessed **via a controller**: **HDD, SSD, flash cards**.
> - **Tertiary storage:** **not permanently connected**; main purpose is **archiving**: **tape, CD/DVD**. Also accessed via a controller.
> Primary and secondary storage are **permanently connected** → data can be accessed quickly.

^def-primary-secondary-tertiary-storage

> [!definition] Near-line vs. off-line storage (the two kinds of tertiary storage)
> - **Near-line:** connected to the system **automatically, without human intervention** (e.g. **tape library**).
> - **Off-line:** media stored in cabinets or storage rooms and **connected manually**. Strictly, removable HDDs are off-line storage too.

^def-near-line-vs-off-line-storage-the-two-ki

**How the hierarchy works:** when a record is accessed the first time, **a copy travels up** the hierarchy to the top layer. If it is modified, the change must be **passed down (written back)** at some point, and **all copies on all layers must be updated** to avoid inconsistencies. **Modifications can't be passed directly to the lowest layer (the original).**

### 5.3 Cache write policies
> [!definition] Write-through
> Modifications are **immediately propagated to the lower storage layers**. The process writes into the cache, the controller writes into the storage, and **only then** reports success.
> **Advantage:** **consistency is ensured.** **Drawback:** **lower performance.**

^def-write-through

> [!definition] Write-back
> Modifications are propagated **only when the page is removed from the cache**. The controller reports success **immediately**; writing to storage happens **asynchronously**.
> **Advantage:** **better performance.** **Drawback:** **modifications are lost on a system failure** (inconsistency possible).
> For each page in the cache a **dirty bit** says **whether the page has been modified**. Only dirty pages need writing back.

^def-write-back

> [!example]- Worked example: write-back trace
> Cache with 2 pages, write-back. Sequence: read A, write A, read B, read C (cache full → evict).
> - read A → A loaded, $\text{dirty} = 0$
> - write A → A modified in cache, **$\text{dirty} = 1$**, nothing written to disk yet
> - read B → B loaded, $\text{dirty} = 0$
> - read C → evict A (e.g. LRU): **A is dirty → write A back to disk**, then load C.
> If instead B had been evicted, **nothing** would be written ($\text{dirty} = 0$). With **write-through**, A would have been written to disk **at the moment of "write A"**, and there is no dirty bit.

> [!warning] Common mistakes
> - Write-**back** uses dirty bits and can be **inconsistent**; write-**through** is consistent but **slower**. Sheet 3 asks exactly these four tick boxes.
> - **Secondary and tertiary** storage are both accessed **via a controller**; only **primary** is accessed directly.
> - SRAM → cache/registers, DRAM → main memory, not the other way round.

### 5.4 Registers, cache and main memory
- **Registers**: accessed **immediately**, run at **CPU clock speed**.
  - **Data registers (accumulators)**: operands and results of the ALU (EAX, EBX… 32 bit; RAX… 64 bit).
  - **Address registers**: memory addresses of operands and instructions, e.g. **base (segment) register** and **index register** (offset) (→ OS 05).
  - **Program counter (instruction pointer)**: address of the **next instruction**.
  - **Instruction register**: the instruction **currently executed**.
  - **Stack pointer**: address of the **current end of the stack** (→ OS 07).
- **Cache**: stores **copies of parts of main memory** to speed up access. **L1** inside the CPU; **L2** bigger and slower, originally external, inside the CPU since ≈ 1999/2000; **L3** then external, now also inside. In multi-core CPUs **each core has its own L1 and L2, all cores share L3**. Some CPUs have L4 (Itanium 2: 64 MB, some Haswell: 128 MB).
  - Typical sizes: **L1 4–256 KB · L2 256 KB–4 MB · L3 1–16 MB**.
- **Main memory (RAM)**: a few hundred MB to several GB; gets **every request the cache can't answer**. **ROM** (read-only memory) is **non-volatile**, unlike RAM.
- Because the upper levels are always nearly full, records must be **replaced** (→ replacement strategies in OS 05).

---

## 6. Shell: permissions, links, wildcards (from sheet 3)
- **`umask`** sets the permissions **removed** from new files. Files start from 666, so `umask 222` → new files `r--r--r--` (444).
- **Hard link** `ln Original HardLink`: another **directory entry pointing to the same inode** (same inode number in `ls -li`). Can be copied inside a file system, but **can't point to another file system/partition**.
- **Symbolic link** `ln -s Original SymbLink`: a small **file containing a path**, with its **own inode**. Copying it creates a new file with a new inode.
- **Link count of a directory:** starts at **2** (its name + its own `.` entry); **each subdirectory adds 1** (the subdirectory's `..`). So **$\text{number of subdirectories} = \text{link count} - 2$**.
- **Wildcards:** `*` any string, `?` one character, `[2-5]` one character from a range, `[!34]` (or `[^34]` in grep) none of these. With `grep -e`: `^` start, `$` end, `.` any char, `.*` anything, `\{2\}` exactly 2 times.

---

## ✍️ Practice (exercise sheet 3, answers hidden)

> [!question]- 1. Name the three components of the CPU.
> **Arithmetic logic unit, control unit, memory** (registers).

> [!question]- 2. Name the three buses of the von Neumann architecture and their tasks.
> **Control bus:** transmits commands (read/write requests) from the CPU and returns status signals from I/O devices. **Address bus:** transmits memory addresses. **Data bus:** transmits data between CPU, main memory and I/O devices.

> [!question]- 3. Explain what the Front Side Bus is.
> The bus **between CPU and chipset**; it contains the **address bus, data bus and control bus**.

> [!question]- 4. The two components of the chipset and their tasks?
> **Northbridge:** connects **main memory and graphics card(s)** with the CPU, located close to the CPU for rapid transfer. **Southbridge:** "slow" connections like **Ethernet, SATA, USB**.

> [!question]- 5. Explain the six steps of the von Neumann cycle.
> **FETCH** instruction into the instruction register → **DECODE** (control unit → switching instructions for the ALU) → **FETCH OPERANDS** → **EXECUTE** (ALU) → **UPDATE PROGRAM COUNTER** → **WRITE BACK** result to register, memory or output device.

> [!question]- 6. Two groups of I/O devices by minimum transfer unit, how they work, two examples each.
> **Character devices:** communication with the CPU for **each single character** (mouse, keyboard, printer, terminal, magnetic tape). **Block devices:** transfer only when **an entire block** (e.g. 1–4 KB) exists (HDD, SSD, CD/DVD drive, floppy).

> [!question]- 7. Three ways for processes to read data from I/O devices, with one benefit and one drawback each.
> **Busy waiting:** + no extra hardware · − CPU workload, slows simultaneous processes. **Interrupt-driven:** + CPU not blocked, allows multitasking · − needs an interrupt controller. **DMA:** + no CPU workload for reading, other processes not slowed · − needs a DMA controller.

> [!question]- 8. Name one mechanical, two rotating magnetic and two non-rotating magnetic storages.
> Mechanical: **punched tape, punch card, pressed CDs/DVDs**. Rotating magnetic: **HDD, drum memory, floppy disk**. Non-rotating magnetic: **magnetic-core memory, magnetic tape, magnetic stripe card, Datasette, bubble memory**.

> [!question]- 9. Four benefits of storage without moving parts.
> **Lower power consumption, less waste heat, mechanical robustness, no noise.**

> [!question]- 10. Explain random access. Name one non-persistent storage.
> The medium **doesn't need to be searched sequentially** from the start (like tape) to find a record. Non-persistent: **cache and registers (SRAM), main memory (DRAM)**.

> [!question]- 11. Which storage category can the CPU access directly, which only via a controller? Two examples each.
> **Directly: primary** (registers, cache, main memory). **Via controller: secondary** (HDD, SSD, flash cards) **and tertiary** (CD/DVD, magnetic tape).

> [!question]- 12. The two categories of tertiary storage?
> **Near-line:** connected automatically without human intervention (tape library). **Off-line:** media in cabinets/storage rooms, connected manually.

> [!question]- 13. Encode `OPERATING SYSTEMS` on a punch card (rules: A–I = zone 12 + digit 1–9, J–R = zone 11 + digit 1–9, S–Z = zone 0 + digit 2–9).
> O = 11+6 · P = 11+7 · E = 12+5 · R = 11+9 · A = 12+1 · T = 0+3 · I = 12+9 · N = 11+5 · G = 12+7 · (space = no hole) · S = 0+2 · Y = 0+8 · S = 0+2 · T = 0+3 · E = 12+5 · M = 11+4 · S = 0+2.
> Check: S is the **first** letter of the S–Z group → digit **2**; Z → 9.

> [!question]- 14. Two basic write policies? Which may cause inconsistencies, which is slower, which uses dirty bits, and why dirty bits?
> **Write-through** and **write-back**. Inconsistencies: **write-back**. Lower performance: **write-through**. Dirty bits: **write-back**. A dirty bit says for each cached page **whether it was modified** (and so must be written back).

> [!question]- 15. `./script.sh` → "permission denied". One command that lets a normal user run it?
> `chmod u+x script.sh` (or `chmod u+rx`, `chmod 700`, `chmod 755`…).

> [!question]- 16. Command so that all new files get `-r--r--r--`?
> `umask 222` (then fix it again, e.g. `umask 022`).

> [!question]- 17. Create `~/BTS_Links`, cd into it and try to delete `.`. What happens?
> `mkdir ~/BTS_Links && cd ~/BTS_Links` then `rm .` → **refused**: `.` is the directory's own entry and can't be removed.

> [!question]- 18. Create an empty file `Original`, a hard link and a symbolic link to it, and compare inodes.
> `touch Original` · `ln Original HardLink` · `ln -s Original SymbLink` · `ls -li` → **HardLink has the same inode number** as Original; **SymbLink has its own inode**.

> [!question]- 19. Can hard links be copied? Symbolic links? What does `ls -li` show afterwards?
> **Hard links:** can be copied **inside one file system** (a new directory entry referring to an inode), but **not to another file system/partition**, since they're just entries referring to an inode. **Symbolic links:** can be copied, they're just files with a path; the **copy gets a new inode number**.

> [!question]- 20. What does the link count of a directory show?
> Every new directory has **2** (its name and `.`); **each subdirectory adds 1**. So **$\text{number of subdirectories} = \text{link count} - 2$**.

> [!question]- 21. In a folder with `abcdefg.bat, abcxyz.bat, cdata1–7.sav, datei1–10.txt, xyzabc.bat`: list files starting with `datei` · containing `cd` · `cdata2.sav`…`cdata5.sav`
> `ls datei*` (or `ls -1 | grep -e "^datei"`) · `ls *cd*` (`grep -e "cd"`) · `ls cdata[2-5].sav`

> [!question]- 22. Same folder: files with `c` or `z` at position 3 · starting with `a`, ending with `t`, containing `c` · `datei1`…`datei9.txt` without 3 and 4
> `ls ??[cz]*` (`grep -e "^.\{2\}[cz]"`) · `ls a*c*t` (`grep -e "^a.*c.*t$"`) · `ls datei[!34][!0]*` (`grep -e "datei[^3-4]\.txt"`)

> [!question]- 23. A CPU has 20 address lines and a 16-bit data bus. Max memory and bytes per transfer?
> $2^{20} =$ **1 MB**; $16\,\text{bits} =$ **2 bytes** per clock cycle. (That's the 8086.)

## ✅ Can I…?
- [ ] state the two key properties of a von Neumann computer and name the 3 CPU components with their tasks
- [ ] explain the **6 steps** of the fetch-decode-execute cycle in order
- [ ] name the **3 buses**, their tasks, and calculate addressable memory / bytes per transfer from the number of lines
- [ ] explain chipset, northbridge, southbridge, FSB, and the trend of moving chipset parts into the CPU
- [ ] distinguish character and block devices with examples
- [ ] explain **busy waiting, interrupts, DMA** with one benefit and one drawback each
- [ ] place storage technologies by write method, access, moving parts and persistence; define random access
- [ ] explain the memory hierarchy, **primary/secondary/tertiary**, **near-line/off-line**, and why the hierarchy exists
- [ ] explain **write-through vs. write-back** and **dirty bits**, and trace an example
- [ ] list the register types; SRAM vs. DRAM; typical cache sizes
- [ ] use `umask`, `ln`, `ln -s`, `ls -li`, wildcards and `grep -e` patterns

## 🔗 Sources
Slides: [bts_WS2627_slideset_03_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_03_en.pdf) · Sheet 3 + solution · Previous: [[OS 02 Classifications, Kernels and Booting]] · Next: [[OS 04 HDD, SSD and RAID]] · Calculations: [[OS Calculations]] · Shell: [[OS Shell Reference]]
