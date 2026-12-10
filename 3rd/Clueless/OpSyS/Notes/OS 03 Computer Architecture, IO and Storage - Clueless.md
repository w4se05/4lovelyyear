---
title: Computer Architecture, IO and Storage (explained from zero)
aliases:
  - OS 03 Clueless
course: Operating Systems
code: OS 03
type: clueless
companion-to: "[[OS 03 Computer Architecture, IO and Storage]]"
assumes: OS 01–02, original and Clueless versions
up: "[[00 OpSys Plan]]"
prev: "[[OS 02 Classifications, Kernels and Booting - Clueless]]"
next: "[[OS 04 HDD, SSD and RAID - Clueless]]"
tags:
  - os
  - clueless
---

# OS 03 — Computer Architecture, I/O and Storage, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 03 Computer Architecture, IO and Storage]] · **Assumes you know:** OS 01–02 (CPU, main memory, disks, devices, drivers, memory addresses and $2^n$, the shell, `chmod`).
> 1. Read **[[#0. New basics for this lecture|§0]]** first: the clock, binary prefixes for memory, and "serial vs. parallel".
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[OS 02 Classifications, Kernels and Booting - Clueless]] · Next: [[OS 04 HDD, SSD and RAID - Clueless]]

---

## 0. New basics for this lecture

### 0.1 The clock
- A computer's parts work in step with a **clock**: an electronic metronome ticking extremely fast. One tick = one **clock cycle**.
- **Clock frequency** = ticks per second, in hertz: **MHz** = a million per second, **GHz** = a billion. A 3 GHz CPU ticks 3 billion times a second.

### 0.2 KB, MB, GB for memory
- For **memory sizes**, this course counts in **powers of two**: 1 KB = $2^{10}$ = 1024 bytes, 1 MB = $2^{20}$, 1 GB = $2^{30}$, 1 TB = $2^{40}$ (strictly these are KiB, MiB, GiB, TiB, but the slides write KB, MB, GB).
- Handy: $2^{34} = 2^4 \cdot 2^{30} = 16 \cdot 1\,\text{GB} = 16\,\text{GB}$. Split the exponent into "something + 10/20/30/40" and read off the prefix.

### 0.3 Serial vs. parallel connections
- **Parallel**: many wires side by side, each carrying one bit at the same moment (like an 8-lane motorway).
- **Serial**: bits travel **one after another** over one line (a single lane, but very fast). Modern connections (USB, SATA, PCI Express) are mostly serial.
- **Point-to-point**: a connection between exactly two parts, instead of one shared line for everyone.

### 0.4 Controllers
- A **controller** is a small chip that operates a device (a disk controller, a USB controller). The CPU talks to the controller; the controller does the device's detailed work.

---

## The two opening boxes, decoded
- **Big picture:** an OS helps programs **use the hardware**, so you need to know that hardware. This lecture covers: the **von Neumann architecture** (how a computer is built: a CPU made of control unit + ALU + registers, connected by three **buses**), the CPU's basic **fetch-decode-execute loop**, how the connections inside a PC changed over time (more and more moved **into the CPU**), the two kinds of **I/O devices** and **three ways of reading from them** (busy waiting, interrupts, DMA), and **storage**: technologies, the **memory hierarchy**, and two **cache write policies**.
- **Exam focus:** "architecture and I/O" was the **biggest task** (~16 points) in one past exam: CPU parts, the 3 buses, the 6 steps of the cycle, character vs. block devices, the three I/O methods with a pro and con each, primary/secondary/tertiary storage, near-line vs. off-line, write-through vs. write-back with dirty bits. Small calculations: **address lines → memory size**, **data lines → bytes per tick**. Sheet 3 adds a **punch card** task and shell tasks (permissions, `umask`, links, wildcards, `grep`). Skip CPU model tables and chip details.

---

## 1. Why hardware in an OS course?
The OS's job is to help programs **use the hardware**, so you can't understand the OS without knowing the CPU, memory, storage and buses. The quote from the famous computer scientist **Edsger Dijkstra** ("computer science is no more about computers than astronomy is about telescopes") is the counterpoint: computers are the tool, not the whole subject.

---

## 2. The von Neumann architecture
- **The idea (1946):** a **general-purpose** computer, **not wired for one fixed program**, with **input and output devices**. Two key properties:
  - **everything is binary** (both data and programs are 0s and 1s);
  - **data and programs share the same memory** (the "stored program" of [[OS 01 Fundamentals and Generations#5.1 First generation (1940–1955)|OS 01 §5.1]]).
- Konrad Zuse had the essential ideas earlier (1936) and built them in the **Z1** (1937). Von Neumann's contribution was developing computers in a **scientific, mathematical** way.

### 2.1 The CPU and its parts
- In von Neumann's plan, memory sits **outside** the CPU. Today, **some** memory is **inside** it: the **registers** and the **caches** ([[#5.4 Registers, cache and main memory|§5.4]]).
- Most other parts are **passive**: they wait for the CPU's commands.
- A **program** is a list of **machine instructions** (tiny commands like "add these two numbers") stored at **consecutive memory addresses**. The CPU works through them one by one.

**The three CPU components** (sheet 3 wants these):
1. **Control unit**: the **conductor**. It **reads and interprets** each instruction, **coordinates** the other parts, and controls the devices and the **control bus** ([[#3. Bus systems|§3]]).
2. **ALU** (*arithmetic logic unit*): the **calculator**. It does **maths** (ADD, SUB) and **logic** (NOT, AND, OR, XOR; the bit operations from the CompNet notes, if you've read them: AND = 1 only if both are 1; XOR = 1 if different).
3. **Memory: the registers**: a handful of tiny storage slots **inside** the CPU for the numbers being worked on right now (**operands** = the inputs of an operation) and addresses. They run at full CPU speed.

### 2.2 The instruction cycle (fetch-decode-execute)
From power-on to shutdown, the CPU repeats these six steps, over and over. Picture a cook following a recipe book:

| # | Step | Cook picture | What really happens |
|---|---|---|---|
| 1 | **FETCH** | read the next line of the recipe | load the next instruction from memory into the **instruction register** (the CPU's "current instruction" slot) |
| 2 | **DECODE** | understand what it asks | the **control unit** turns it into concrete commands for the ALU |
| 3 | **FETCH OPERANDS** | get the ingredients | load any numbers the instruction needs from memory |
| 4 | **EXECUTE** | do the cooking step | the **ALU** carries it out |
| 5 | **UPDATE PROGRAM COUNTER** | move the bookmark to the next line | the **program counter** (the register holding the **address of the next instruction**) moves on |
| 6 | **WRITE BACK** | put the result on the plate | store the result in a register or memory, or send it to an output device |

Each step can take several clock ticks. Modern CPUs still follow this cycle; the differences from 1946 are that devices **aren't all on one bus** with the CPU any more, and **registers and caches live inside** the CPU.

---

## 3. Bus systems

### The three buses
A **bus** = a bundle of wires (**lines**) connecting the parts. There are three kinds, with a **library** picture:
- **Address bus**: carries **addresses**: *which* memory cell or device is meant. ("Shelf 4, box 17.")
  - **$n$ address lines → $2^n$ different addresses.** More lines = more memory reachable.
- **Data bus**: carries the **data** itself between CPU, memory and devices. ("Here's the book.")
  - **Number of lines = bits per tick.** Usually equal to the ALU's register size. Modern CPUs: **64 lines** = 64 bits = **8 bytes per tick**.
- **Control bus**: carries **commands** from the CPU ("read!", "write!") and **status reports** back from devices; also the **interrupt request** lines ([[#4.1 Three ways to read data from a device|§4.1]]). Usually **no more than ~10 lines**. ("Please *fetch* it" vs. "please *put it away*".)
- **Address vs. control bus:** the address bus says **who/where**; the control bus says **what to do**.

**The CPU table** shows how address lines grew: 20 lines (8086) → $2^{20}$ = 1 MB; 32 lines → $2^{32}$ = 4 GB; 48 lines (modern x86-64 / AMD64) → $2^{48}$ = 256 TB.

**The four worked calculations, decoded** (with [[#0.2 KB, MB, GB for memory|§0.2]]):
- **a) Lines for 16 GB:** $16\,\text{GB} = 2^4 \cdot 2^{30} = 2^{34}$ bytes → **34 lines**.
- **b) 36 lines:** $2^{36} = 2^6 \cdot 2^{30} = 64 \cdot 1\,\text{GB}$ = **64 GB**.
- **c) 32 data lines:** 32 bits ÷ 8 = **4 bytes** per tick.
- **d) 64-bit data bus at 100 MHz:** 8 bytes per tick × 100 million ticks per second = **800 MB/s**.
$$\text{transfer rate} = \frac{\text{data lines}}{8}\,\text{bytes} \times \text{clock frequency}$$

### 3.1 The chipset (until about 2008/9)
- The **chipset** = the chips on the mainboard that connect the CPU to everything else. It had two halves:
  - **Northbridge**: sits **close to the CPU** for speed; connects **main memory** and the **graphics card**.
  - **Southbridge**: handles the "**slow**" connections: **Ethernet** (network), **SATA** (disks), **USB**.
- The **Front Side Bus (FSB)** = the bus between CPU and chipset; it **contains all three buses** (address, data, control).

### 3.2 Buses today
- Devices are **no longer wired straight to the CPU**; **controllers** ([[#0.4 Controllers|§0.4]]) sit in between. There are many buses, serial and parallel ([[#0.3 Serial vs. parallel connections|§0.3]]), more and more **point-to-point**.
- **The table's names:** *internal parallel*: PATA (also IDE; old disk cable), PCI and ISA (old slots for expansion cards), SCSI · *internal serial*: **SATA** (disks), **PCI Express** (graphics cards, fast SSDs) · *external*: PCMCIA (old laptop cards), Ethernet, FireWire, USB, eSATA (external SATA).
- **The trend:** for speed and cost, the chipset keeps moving **into the CPU**: the **memory controller** (~2008), the **PCIe** connection (~2009), then the whole northbridge. What's left of the southbridge is now called the **Platform Controller Hub (PCH)**.
- **Chiplets**: modern x86 processors are several small chips (**dies**) in one package: CPU dies plus an **I/O die** (memory controller, PCIe, USB, graphics). Apple's chips are a **system-on-a-chip** (SoC: nearly the whole computer on one chip) with **unified memory**: CPU, GPU and NPU ([[OS 01 Fundamentals and Generations#5.6 Sixth generation (2022–?)|OS 01 §5.6]]) share the same memory, so nothing must be copied between them.

---

## 4. Input/output devices

**Character vs. block devices**, by the **smallest unit** they transfer:
- **Character devices** talk to the CPU **character by character** (byte by byte), as each one arrives or is requested: **mouse, keyboard, printer, terminal, magnetic tape**.
- **Block devices** transfer only **whole blocks** (e.g. 1–4 KB at once): **HDD, SSD, CD/DVD drive, floppy drive**.

**Reading a record from a hard disk**, step by step: a process asks for data → the CPU sends the command **through the driver to the disk controller** → the controller finds the data on the disk → the process receives it.

### 4.1 Three ways to read data from a device
**Picture waiting for a parcel:**
- **Busy waiting:** you stand at the window and **keep looking** until it arrives. You get nothing else done.
- **Interrupt-driven:** you do other things; the **doorbell rings** when it arrives.
- **DMA:** a **neighbour** takes the parcel in, unpacks it into your cupboard, and only then rings to say "done".

**Busy waiting**, decoded:
- The driver sends the request and then checks **in an endless loop** ("ready yet? ready yet?", also called **polling**) until the controller says the data is there, then copies it into memory.
- Example: **Programmed I/O (PIO)**: the CPU itself copies every piece of data between device and memory.
- **Pro:** **no extra hardware**. **Con:** it **keeps the CPU busy** and **slows down other processes**.
- Used by old disks in PIO mode, old serial/parallel ports, old PS/2 keyboards and mice.

**Interrupt-driven I/O**, decoded:
- Needs an **interrupt controller** (a chip that collects devices' "attention!" signals) and an interrupt line on the control bus.
- The driver starts the operation and **goes to sleep**. The CPU is **free** and the OS gives it to other processes. When the device is done, it sends an **interrupt**: a signal that makes the CPU drop what it's doing for a moment. The driver wakes up, the CPU copies the data into memory, and the waiting process continues.
- **Pro:** the CPU **isn't blocked**; several processes can run. **Con:** needs **extra hardware** (the interrupt controller).

**DMA** (*Direct Memory Access*), decoded:
- Needs a **DMA controller**, a chip that **copies data directly between the device and main memory** on its own, and sends an **interrupt when the copy is finished**. Used by disks, sound cards, network cards, TV tuners. **Ultra-DMA (UDMA)** replaced PIO for disks.
- **Pro:** the CPU doesn't even do the copying → **no CPU load** for the transfer; other processes aren't slowed down. **Con:** **extra hardware** (built into chipsets since the late 1980s).

The summary table in the original says exactly this: busy waiting keeps the CPU busy but needs nothing extra; interrupts and DMA free the CPU but need extra hardware.

---

## 5. Computer data storage
- Storage holds **data and programs**. Different kinds hang on different buses and form the **memory hierarchy** ([[#5.2 The memory hierarchy|§5.2]]).
- **Why a hierarchy? Price vs. performance:** the **faster** a storage type, the **more expensive** per byte and the **smaller** it is. So computers combine a little very fast memory with lots of slow, cheap storage.

### 5.1 Storage technologies
**Two words first:**
- **Sequential access**: to reach a record you must go through everything before it, like winding a cassette tape.
- **Random access**: you can **jump straight to any spot** within a known maximum time (the heads of a disk or a laser move there directly). Nothing to do with "randomness".

**The technologies, decoded by how they write:**
- **Mechanical:** **punch cards** (one 80-character line per card), **punched tape** (8 data holes per row = **1 byte per row**), and **pressed** CDs/DVDs: a stamper presses tiny **pits** (dents) and **lands** (flat spots) into plastic, which a laser reads.
- **Magnetic:** a **read/write head** detects or changes tiny magnetised spots.
  - *Rotating:* **HDD** (spinning platters), **floppy disk**, **drum memory** (an old rotating cylinder).
  - *Not rotating:* **magnetic tape**, the **magnetic stripe** on bank cards, **Datasette** (cassette tapes for old home computers), **magnetic-core memory** (tiny magnetised rings, 1950s–70s), **bubble memory**.
- **Magneto-optical** (MiniDisc, MO disks, ~1990–2005): written magnetically after a **laser heats** the spot to its **Curie point** (the temperature at which a material's magnetism can be changed; once cool, it's immune to magnets), read with a laser.
- **Electric, volatile** (loses data without power; **RAM**):
  - **SRAM** (*static RAM*): each bit is held in a **flip-flop** (a tiny circuit that stays in its state while powered). **Fast and expensive** → used for **cache and registers**.
  - **DRAM** (*dynamic RAM*): each bit is a charge in a **capacitor** (a tiny charge "bucket") that slowly **leaks**, so it must be **refreshed** (re-filled) constantly; without power or a timely refresh, the data is gone. **Cheaper** → used for **main memory**.
- **Electric, non-volatile:** **ROM** (*read-only memory*; e.g. **EEPROM**, which can be erased electrically and rewritten) and **flash** (USB sticks, SSDs, SD cards; OS 04).

**Benefits of storage without moving parts** (sheet 3): **less power**, **less heat**, **robust** (can be dropped), **silent**.

### 5.2 The memory hierarchy
From top (fast, small, expensive) to bottom (slow, huge, cheap): **registers → cache (L1, L2, L3) → main memory → SSD/HDD → tape, optical discs, near-line and off-line storage**.

**Three categories:**
- **Primary storage**: the CPU reaches it **directly**: registers, cache, main memory.
- **Secondary storage**: reached **through a controller**: HDD, SSD, flash cards.
- **Tertiary storage**: **not permanently connected**; mainly for **archiving**: tapes, CDs/DVDs. Also through a controller.
- Primary and secondary are **permanently connected**, so their data is quickly available.

**The two kinds of tertiary storage:**
- **Near-line**: connected **automatically** when needed, without a human: e.g. a **tape library** (a cabinet where a robot arm fetches tapes and loads them into a drive).
- **Off-line**: media sit on a **shelf**; a **person** must fetch and insert them. (An unplugged removable hard disk is strictly also off-line.)

**How the hierarchy works:** when data is used for the first time, a **copy travels up** the levels to the top. If the program changes it, the change must eventually be **written back down**, and **all copies on all levels updated**, otherwise the levels disagree (**inconsistency**). A change can't jump straight to the bottom level (where the original lives); it goes down level by level.

### 5.3 Cache write policies
When a program writes to data that sits in the cache, **when** does the change reach the level below?

**Write-through ("write it everywhere immediately"):**
- Every change goes **immediately** down to the lower level; success is reported **only after** that.
- **Pro:** always **consistent**. **Con:** **slower** (every write waits for the slow level).

**Write-back ("write it down later"):**
- The change stays in the cache; it's written down **only when that page is thrown out of the cache** (**evicted**). Success is reported **immediately**; the actual writing happens later (**asynchronously**).
- **Pro:** **faster**. **Con:** a **crash** before the write-back **loses** the change (inconsistency possible).
- Each cached page has a **dirty bit**: 1 = "**changed** since it was loaded" (must be written back before eviction), 0 = "unchanged" (can simply be dropped).

**The trace, decoded** (a cache with room for 2 pages, write-back):
- read A → A comes in, dirty = 0.
- write A → A changed **only in the cache**, dirty = **1**; the disk still has the old A.
- read B → B comes in, dirty = 0. Cache full.
- read C → something must go. If A is evicted (e.g. by **LRU**, "least recently used", OS 05): A is dirty → **write A to disk first**, then load C. If B had been evicted instead: dirty = 0 → just drop it, no writing.
- With **write-through**, A would have gone to disk right at "write A", and there'd be no dirty bits at all.

**The common mistakes:** write-**back** = dirty bits, fast, may be inconsistent; write-**through** = consistent, slow · secondary **and** tertiary go through a controller; only primary is direct · **SRAM** = cache/registers, **DRAM** = main memory.

### 5.4 Registers, cache and main memory
**Registers** (inside the CPU, full speed):
- **Data registers** (also **accumulators**): hold the ALU's inputs and results. Their names on Intel/AMD: EAX, EBX… (32 bit), RAX… (64 bit).
- **Address registers**: hold memory addresses, e.g. a **base (segment) register** (where an area starts) and an **index register** (a distance, the **offset**, from that start); OS 05.
- **Program counter** (also *instruction pointer*): the address of the **next** instruction ([[#2.2 The instruction cycle (fetch-decode-execute)|§2.2]]).
- **Instruction register**: the instruction being executed **now**.
- **Stack pointer**: points to the current top of the **stack** (a memory area used like a pile of plates: last on, first off; OS 07).

**Cache:**
- Holds **copies of parts of main memory** so the CPU needn't wait for slow RAM.
- **L1** (level 1): smallest, fastest, inside the CPU. **L2**: bigger, slower, inside the CPU since about 2000. **L3**: bigger still, now also inside. On multi-core CPUs **each core has its own L1 and L2**; **all cores share the L3**. A few CPUs even have an L4.
- Typical sizes: L1 4–256 KB · L2 256 KB–4 MB · L3 1–16 MB.

**Main memory (RAM):** hundreds of MB to many GB; answers every request the caches can't. (**ROM**, unlike RAM, keeps its content without power.) Since the upper levels are always nearly full, something must be **replaced** whenever something new comes in. Which one is chosen is a **replacement strategy** (OS 05).

---

## 6. Shell: permissions, links, wildcards (sheet 3), decoded
- **`umask`** = a "**mask**" of permissions **taken away** from every new file. New files start from 666 (`rw-rw-rw-`; OS 02 §9), so `umask 222` removes write (2) for everyone → new files get `r--r--r--` (444).
- **Inode** (OS 06 explains it fully): the file system's **record card** for a file: where its data is, its size, permissions… Each inode has a number. A file's **name** is just an entry in a folder pointing to an inode.
- **Hard link** (`ln Original HardLink`): a **second name** pointing to the **same inode**. Both names are equal partners for the same file (`ls -li` shows the same inode number). Because it's just a pointer to an inode, it **can't point into another file system** (another partition has its own inode numbers).
- **Symbolic link** (`ln -s Original SymbLink`, a "**symlink**"): a small separate file (with its **own inode**) that just contains the **path** (the address in the folder tree) of the original, like a desktop shortcut.
- **Link count of a folder:** every folder contains two special entries: `.` (= "this folder") and `..` (= "the folder above"). A new folder is pointed to by its **name** and its own **`.`** → count **2**. Each **subfolder** adds one more (its `..` points back up). So: **number of subfolders = link count − 2**.
- **Wildcards** (patterns for file names): `*` = any text (even none) · `?` = exactly one character · `[2-5]` = one character from 2 to 5 · `[!34]` = one character that is **not** 3 or 4.
- **`grep -e` patterns** (*regular expressions*, a pattern language for text): `^` = start of the line · `$` = end of the line · `.` = any one character · `.*` = anything · `\{2\}` = exactly 2 times the thing before · `[^34]` = not 3 or 4.

---

## ✍️ The practice questions, decoded
**1–12, 14** are the definitions above: 1 → [[#2.1 The CPU and its parts|§2.1]] · 2 → [[#3. Bus systems|§3]] · 3–4 → [[#3.1 The chipset (until about 2008/9)|§3.1]] · 5 → [[#2.2 The instruction cycle (fetch-decode-execute)|§2.2]] · 6 → [[#4. Input/output devices|§4]] · 7 → [[#4.1 Three ways to read data from a device|§4.1]] · 8–10 → [[#5.1 Storage technologies|§5.1]] · 11–12 → [[#5.2 The memory hierarchy|§5.2]] · 14 → [[#5.3 Cache write policies|§5.3]].

**13. The punch card.** Each column has hole rows called 12, 11, 0, 1, 2, … 9. Letters use **two** holes: a **zone** hole (row 12, 11 or 0) plus a **digit** hole:
- A–I = zone **12** + digit 1–9 (A = 1, B = 2, … I = 9);
- J–R = zone **11** + digit 1–9 (J = 1 … R = 9);
- S–Z = zone **0** + digit **2**–9 (S = 2, T = 3, … Z = 9). The S group starts at **2**, not 1: that's the trap.
- So O (6th letter of J–R) = 11 + 6; E (5th of A–I) = 12 + 5; T = 0 + 3; a space = no hole.

**15–22: the shell tasks.**
- **15.** "permission denied" when running `./script.sh` → the file isn't executable → `chmod u+x script.sh` (OS 02 §9).
- **16.** all new files read-only → `umask 222` ([[#6. Shell permissions, links, wildcards (sheet 3), decoded|§6]]).
- **17.** `rm .` is refused: you can't delete a folder's own `.` entry.
- **18–19.** hard link = same inode; symlink = own inode; copying a symlink gives a new file with a new inode ([[#6. Shell permissions, links, wildcards (sheet 3), decoded|§6]]).
- **20.** link count − 2 = number of subfolders ([[#6. Shell permissions, links, wildcards (sheet 3), decoded|§6]]).
- **21.** `ls datei*` = names starting with "datei" · `ls *cd*` = names containing "cd" · `ls cdata[2-5].sav` = cdata2 to cdata5.
- **22.** `ls ??[cz]*` = any two characters, then c or z, then anything (= c or z at position 3) · `ls a*c*t` = starts with a, contains c, ends with t · `ls datei[!34][!0]*` = "datei" + a character that isn't 3 or 4 + a character that isn't 0 + anything (this excludes datei3, datei4, and datei10). The `grep -e` versions express the same with regular expressions.

**23.** 20 address lines → $2^{20}$ = 1 MB; 16 data lines → 2 bytes per tick (the Intel 8086).

## ✅ The "Can I…?" list, decoded
Von Neumann, CPU parts → [[#2. The von Neumann architecture|§2]] · the 6 steps → [[#2.2 The instruction cycle (fetch-decode-execute)|§2.2]] · buses and calculations → [[#3. Bus systems|§3]] · chipset → [[#3.1 The chipset (until about 2008/9)|§3.1–3.2]] · character vs. block → [[#4. Input/output devices|§4]] · three I/O methods → [[#4.1 Three ways to read data from a device|§4.1]] · storage technologies, random access → [[#5.1 Storage technologies|§5.1]] · hierarchy categories → [[#5.2 The memory hierarchy|§5.2]] · write policies → [[#5.3 Cache write policies|§5.3]] · registers, SRAM/DRAM, cache sizes → [[#5.1 Storage technologies|§5.1]], [[#5.4 Registers, cache and main memory|§5.4]] · shell tools → [[#6. Shell permissions, links, wildcards (sheet 3), decoded|§6]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Accumulator / data register | register for ALU inputs and results |
| Address bus | wires carrying addresses; $n$ lines → $2^n$ addresses |
| ALU | arithmetic logic unit: the CPU's calculator |
| Block / character device | transfers whole blocks / single characters |
| Busy waiting (polling, PIO) | CPU checks again and again until the device is ready |
| Cache (L1, L2, L3) | small fast copies of main-memory parts inside the CPU |
| Chipset, northbridge, southbridge | mainboard chips connecting the CPU: fast side / slow side |
| Chiplet, die | several small chips in one processor package |
| Clock cycle, MHz, GHz | one tick; millions / billions of ticks per second |
| Control bus | wires for commands, status and interrupts |
| Control unit | the CPU's conductor: interprets instructions |
| Controller | chip operating a device |
| Curie point | temperature at which magnetisation can be changed |
| Data bus | wires carrying data; lines ÷ 8 = bytes per tick |
| Dirty bit | "this cached page was changed" |
| DMA / DMA controller | device copies data to memory itself; the chip doing it |
| DRAM / SRAM | capacitor memory (main memory) / flip-flop memory (cache) |
| EEPROM, ROM | non-volatile read-only memory (EEPROM erasable) |
| Fetch-decode-execute cycle | the CPU's 6-step loop |
| Flash | non-volatile chip storage (SSD, USB stick) |
| FSB | Front Side Bus between CPU and chipset |
| Hard link / symbolic link | second name for the same inode / shortcut file holding a path |
| Inode | the file system's record card for a file |
| Instruction register / program counter | current instruction / address of the next |
| Interrupt, interrupt controller | device's "attention!" signal / chip collecting them |
| Memory hierarchy | registers → cache → RAM → disks → archives |
| Near-line / off-line | archive connected by robot / by a person |
| Operand | an input value of an operation |
| PCH | Platform Controller Hub (today's southbridge) |
| Primary / secondary / tertiary storage | direct CPU access / via controller / archive, not always connected |
| Random / sequential access | jump anywhere / go through in order |
| Regular expression | pattern language for text (`^`, `$`, `.`, `*`) |
| Register | tiny storage slot inside the CPU |
| SATA, PCIe, USB, PATA, SCSI | names of connection standards |
| Serial / parallel / point-to-point | one bit after another / many at once / exactly two partners |
| SoC, unified memory | whole system on one chip; memory shared by CPU/GPU/NPU |
| Stack pointer | register pointing to the top of the stack |
| `umask` | permissions removed from new files |
| Von Neumann architecture | binary data and programs in the same memory |
| Wildcards `*`, `?`, `[ ]` | any text / one character / one from a set |
| Write-through / write-back | write down immediately / when evicted |

---
➡️ Now open [[OS 03 Computer Architecture, IO and Storage]] and read it from the top. Next companion: [[OS 04 HDD, SSD and RAID - Clueless]]
