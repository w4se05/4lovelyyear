---
title: Classifications, Kernels and Booting (explained from zero)
aliases:
  - OS 02 Clueless
course: Operating Systems
code: OS 02
type: clueless
companion-to: "[[OS 02 Classifications, Kernels and Booting]]"
assumes: "[[OS 01 Fundamentals and Generations - Clueless]] and [[OS 01 Fundamentals and Generations]]"
up: "[[00 OpSys Plan]]"
prev: "[[OS 01 Fundamentals and Generations - Clueless]]"
next: "[[OS 03 Computer Architecture, IO and Storage - Clueless]]"
tags:
  - os
  - clueless
---

# OS 02 — Classifications, Kernels and Booting, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 02 Classifications, Kernels and Booting]] · **Assumes you know:** OS 01 (CPU, main memory, disks, processes, kernel, system processes, multitasking, the shell).
> 1. Read **[[#0. New basics for this lecture|§0]]** first: a few new basics (memory addresses, CPU cores, "modes", disks and partitions, files and folders in Linux).
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[OS 01 Fundamentals and Generations - Clueless]] · Next: [[OS 03 Computer Architecture, IO and Storage - Clueless]]

---

## 0. New basics for this lecture

### 0.1 Memory addresses
- Main memory is like a very long street of numbered mailboxes. Each box holds a small piece of data (usually one **byte** = 8 bits), and each has a number: its **address**.
- To read or write data, the CPU names the address. The **length of the address** (how many bits it has) decides how many boxes can be numbered: with $n$ bits you can number $2^n$ boxes (each extra bit doubles it).

### 0.2 Cores and "Hyper-Threading"
- A modern processor contains several **cores**: each core is a complete processor that can run one program at a time. 8 cores = 8 programs truly at the same moment.
- **Simultaneous multithreading** (Intel calls it **Hyper-Threading**) lets one core juggle two programs at once in a limited way. Without it, one core runs exactly one process at any instant.

### 0.3 Kernel mode and user mode
- The CPU can run in two **modes** (levels of permission):
  - **kernel mode**: **full access** to all hardware and all memory. Only the kernel runs like this.
  - **user mode**: **restricted**: a program may only touch **its own** memory and must **ask the kernel** for anything else (reading a file, using the network).
- Picture a bank: customers (user mode) can't walk into the vault; only staff (kernel mode) can. Customers ask at the counter.
- **Context switch**: whenever the CPU changes from one process to another, or between user and kernel mode, it must save and restore a lot of state. That takes time: **overhead**.

### 0.4 Drivers, disks, partitions, file systems
- A **driver** = a small piece of software that knows how to control **one specific device** (a particular graphics card, printer, disk).
- A disk can be divided into **partitions** (separate sections, like rooms in a flat). A **partition table** at the start of the disk lists them.
- A **file system** = the scheme that organises a partition into **files and folders** (OS 06).
- In Linux, all folders form one big tree that starts at the **root folder `/`**. Other disks are attached into that tree at some folder; attaching = **mounting** (e.g. a USB stick appears at `/media/usb`).

### 0.5 Priorities and deadlines
- A **priority** is a ranking: higher-priority processes get the CPU first.
- A **deadline** is the latest moment a result is still useful.
- **Latency** = delay: the time between an event and the reaction to it.

---

## The two opening boxes, decoded
- **Big picture:** operating systems can be sorted by a few questions: one program or many at a time? one user or many? how long are its memory addresses (8/16/32/64 bit)? does it guarantee **time limits** (real-time)? does it span several computers (distributed)? Inside every OS is a **kernel**, and how it's built (**monolithic**, **micro**, **hybrid**) decides which functions run with full rights in **kernel mode** and which run as normal processes in **user mode** ([[#0.3 Kernel mode and user mode|§0.3]]). An OS is organised in **layers** and starts up in **seven fixed steps**.
- **Exam focus:** this lecture is worth a lot of points: kernel architectures (~6), firmware and booting (~10), and booting again in a mixed task (~10). Typical: one advantage and drawback per kernel type; which OS uses which kernel; put the boot steps in order; what the firmware, boot loader, initramfs and getty do; "should server programs move into kernel mode?". Sheet 2 also tests basic **commands** and file **permissions**. You can skip the details of the distributed-OS research projects and the Mac boot chain.

---

## 1. Singletasking and multitasking
- **Singletasking:** only **one program runs at a time**; several are run **one after another**.
- **Multitasking:** several programs run **at the same time** (on several cores) or **quasi-parallel** (taking turns so fast it looks simultaneous; [[OS 01 Fundamentals and Generations#5.3 Third generation (1965–1980) multitasking and time-sharing|OS 01 §5.3]]). On **one** core without Hyper-Threading, only **one** process runs at any instant.
- *Task*, *process* and *job* all mean the same thing here.
- **Why multitasking is worth it:** programs often **wait**: for you to type, for the disk, for a network message. While one waits, another can use the CPU.
- **Drawback:** every switch costs a little time (**overhead**, [[#0.3 Kernel mode and user mode|§0.3]]), but far less than what's gained.

---

## 2. Single-user and multi-user
- **Single-user:** only **one person** can use the computer at a time.
- **Multi-user:** **several people at once** (e.g. logged in over the network). They share the resources fairly, each must be **identified** (username and password), and nobody may access others' data or processes.

**The table, decoded:**
- *Singletasking + single-user:* MS-DOS and other old systems: one person, one program.
- *Multitasking + single-user:* Windows 95/98, classic MacOS, iOS: one person, many programs.
- *Multitasking + multi-user:* Linux/UNIX, macOS, the **server** editions of Windows, Android, FreeBSD, Solaris.
- *Singletasking + multi-user* is **impossible**: if several people work at the same moment, their programs must run at the same moment, which already **is** multitasking.

**Half multi-user:** several users can use the system, but **only one after another** (you log out, she logs in), and each user's data and processes are **protected** from the others. Example: the normal **desktop** versions of Windows (NT, XP, 7, 10, 11).

---

## 3. 8 / 16 / 32 / 64-bit operating systems
- The **bit number** of an OS = the **length of the memory addresses** it uses internally ([[#0.1 Memory addresses|§0.1]]). An $n$-bit OS can number $2^n$ memory units.
- 8 bit → 256; 16 bit → 65 536; 32 bit → about 4.3 billion (= **4 GiB** if each address is one byte); 64 bit → $2^{64}$ (astronomically many).
- That's why a 32-bit Windows can't use more than about 4 GB of RAM.
- The **real** limit also depends on the **address bus** (the wires carrying addresses from the CPU to memory, OS 03): the computer can't use more addresses than its wires can carry.

---

## 4. Real-time operating systems
- A **real-time OS (RTOS)** is a multitasking OS that also **guarantees timing**: it **reacts quickly** (short latency) and **meets deadlines** ([[#0.5 Priorities and deadlines|§0.5]]). It respects **priorities** so important processes always finish in time.

**Hard vs. soft real-time:**

| | Hard | Soft |
|---|---|---|
| Deadlines | must **always** be met | may be **missed a little** |
| If late | **disaster**; a late result is **useless** | annoying but **acceptable** |
| Examples | welding robot, nuclear reactor control, **ABS** (the car's *anti-lock braking system*), aircraft flight control, intensive-care monitors | telephone system, parking-ticket machine, ticket machine, video streaming |

- **Desktop OSs** (Windows, normal Linux, macOS) can do **soft** real-time for high-priority programs, but **not hard**, because things like **swapping** (OS 01: moving memory to disk) and **hardware interrupts** (devices suddenly demanding the CPU's attention; OS 03) make timing unpredictable.
- Used in **embedded systems** (computers built into devices: cars, washing machines) and **IoT** (*Internet of Things*), factory monitoring, robots. Examples: QNX, VxWorks, LynxOS, RTLinux, FreeRTOS, Zephyr.

**Two kernel designs for real-time:**
- **Thin kernel:** a tiny **real-time kernel** sits directly on the hardware and does the scheduling. The normal OS kernel (e.g. Linux) runs **on top of it as a process with the lowest priority**; real-time processes get the **highest** priority → minimal delay.
- **Nano kernel:** like the thin kernel, but **any number of other OS kernels** can run on top at once. That's similar to a **type-1 hypervisor** (software that runs several OSs on one machine; OS 10).
- **Pico, femto, atto kernels** are just **marketing names** ("even smaller!") for tiny real-time kernels.

---

## 5. Distributed operating systems
- A **distributed OS** runs one system across **many computers of a cluster** ([[OS 01 Fundamentals and Generations#5.5 Fifth generation (2000–2022)|OS 01 §5.5]]) and **hides** that fact: users and programs see **one single big computer**.
- **Single System Image:** "users and their applications don't know that the services they use run on several computers".
- Research systems: Amoeba (from Tanenbaum; the programming language Python was first developed for it), Inferno, Rainbow, Sprite.
- **Reality:** the idea **never caught on**; distributed OSs **never left research**. Cluster programs instead use **message-passing libraries**: ready-made program code that lets processes on different computers send each other messages: **MPI** (*Message Passing Interface*, the standard) and the outdated **PVM**.

---

## 6. Kernel architectures
- The **kernel** holds the OS's essential functions and is **the interface to the hardware**. Kernel designs differ in **which functions sit inside the kernel** (kernel mode, full hardware access) and which run **outside as separate services** (also called **servers**) in **user mode**, limited to their own memory ([[#0.3 Kernel mode and user mode|§0.3]]; "virtual memory" is OS 05).

### 6.1 Monolithic kernel ("one big block")
- **Everything** important is inside: memory management, process management, **interprocess communication** (IPC: processes exchanging data), **drivers**, file systems. Outside: only user programs.
- **Pros:** **fewer context switches** (everything talks inside the kernel, no mode changes) → **faster**; and **proven stability** over the years (microkernels aren't usually more stable in practice).
- **Cons:** if one part (e.g. a bad driver) crashes, it **can't be restarted on its own** and may take the **whole system** down; and extending the kernel is **laborious**: every time you **compile** (translate into machine code) the extension, **the whole kernel must be recompiled**.
- Examples: **Linux**, BSD, MS-DOS, Windows 95/98/ME, old MacOS, OS/2.
- **Linux modules warning:** Linux can load drivers as separate **modules**, but they still run **in kernel mode**. So Linux stays **monolithic**.

### 6.2 Microkernel ("as little as possible inside")
- Inside: **only** the essentials of memory and process management, synchronisation and IPC, and the drivers needed to start up. **Drivers, file systems and services run outside in user mode**, like ordinary programs.
- **Pros:** parts can be **swapped** easily; in **theory** the **most stable and secure**, because so little runs with full rights (a crashed driver is just a crashed program).
- **Cons:** **slower**: the parts must constantly message each other across the kernel/user boundary → **more context switches**; and writing a microkernel is **hard**.
- Examples: AmigaOS, QNX Neutrino, Symbian, **GNU HURD**. In the early 1990s experts predicted microkernels would win; **they didn't**.

### 6.3 Hybrid kernel (also "macrokernel")
- A **compromise**: basically micro, but with **some extra parts inside for speed** that a pure microkernel would keep outside. **Which** extra parts isn't fixed.
- **Pros:** faster than micro; in theory more stable than monolithic. **Con:** hard to develop.
- Examples: **Windows NT family** (all modern Windows), **macOS** (its kernel is called **XNU**), BeOS, Haiku, Plan 9, DragonFly BSD.
- **Windows NT 4** shows both sides: it moved the **Graphics Device Interface** (the drawing system) **into** the kernel → faster graphics, but **buggy graphics drivers then crashed the whole system** often.

### 6.4 Which kernel? (the tick-box classic)
Linux → monolithic · GNU HURD → micro · macOS → hybrid · Windows NT/XP/7/10 → hybrid.

### 6.5 The three stories, decoded
- **Torvalds vs. Tanenbaum (1992):** Linus Torvalds announced Linux in August 1991. Professor Andrew Tanenbaum (a microkernel fan) posted "**LINUX is obsolete**" in an online discussion: a monolithic kernel was a step backwards, and Linux only ran on Intel's **80386** processor (not **portable**) while, he predicted, simpler **RISC** processors (*Reduced Instruction Set Computer*) would take over. Linux won anyway. Lesson: **nobody can predict the future**.
- **GNU HURD:** the **GNU project** (started 1984 by **Richard Stallman**) aimed to build a completely **free** Unix-like system. By the early 1990s its tools were nearly done: **Emacs** (an editor), **GCC** (a compiler), **GDB** (a **debugger**, a tool for finding program errors), **Bash** (a shell). But the **microkernel**, HURD, turned out to be the hardest part, and it's **still not finished**.
- **kHTTPd (1999):** a **web server** (the program that delivers web pages) placed **inside** the Linux kernel. **Pro:** **static** pages (fixed files, not generated on the fly) were delivered faster, with fewer mode switches. **Con:** a **security risk**: complex software in kernel mode means any bug can **crash** the system or let **attackers take full control**. It was removed from Linux 2.6 onwards.

**The "How it's asked" box:** "your colleague wants to move server programs (**daemons**, [[OS 01 Fundamentals and Generations#3. Basic structure of an operating system|OS 01 §3]]: web, e-mail, **SSH** = secure remote login, **FTP** = file transfer) into kernel mode." **Benefit:** speed (fewer context switches). **Drawback, the stronger one:** security: bugs can crash everything or hand attackers full control. That's exactly the kHTTPd story.

---

## 7. Layers of an operating system
- An OS is organised in **layers wrapped around each other**, like an onion: the further **out**, the more **abstract** (further from the hardware, closer to the user).
- **At least 3 layers:**
  1. **Innermost:** the **hardware-dependent** parts. Keeping them together means moving the OS to a different kind of computer (**porting**) only requires rewriting this layer (in theory).
  2. **Middle:** basic **input/output services**: **libraries** (collections of ready-made program functions) and interfaces for devices and data.
  3. **Outermost:** **applications and the user interface**.
- **Each layer works like an "abstract machine":** it **uses** functions of the next inner layer and **offers** functions to the next outer layer, through **well-defined interfaces**.
- **Protocol** (here): all the services a layer offers **plus the rules** for using them.

**The Linux layers, decoded:** 0 hardware · 1 the kernel · 2 the kernel's functions (memory, files, processes, scheduling, IPC) · 3 the **standard library glibc** (the GNU C library: the ready-made functions almost every Linux program uses) · 4 the **shell** · 5 the **user**. In practice the layering isn't strict: programs can call glibc's **wrapper functions** (convenient packagings) or ask the kernel **directly** through **system calls** (OS 07).

---

## 8. Booting the operating system
**Booting** (from "bootstrapping", pulling yourself up by your own bootstraps) = everything from **power on** to "**the computer is ready for you**".

**The 7 steps, with a theatre picture:**
1. **Switch on** (the lights go on in the theatre).
2. **Firmware + self-test** (the stage manager checks the stage and equipment).
3. **Boot loader** (the stage manager calls the director).
4. **Kernel + temporary root file system** (the director arrives with a small toolbox).
5. **Mount the real root file system** (the director opens the main storeroom).
6. **init/systemd and system processes** (the crew and actors are called in).
7. **Hand over to the users** (the doors open for the audience).

### (1) Switch on
- On older computers, the mainboard powers up and the CPU starts its basic loop of **fetching, decoding and executing** instructions (OS 03).
- Newer computers contain a **hidden second computer** that's always running: Intel's **Management Engine** (since 2008), AMD's **Platform Security Processor** (since 2013). It's a tiny separate processor with **its own OS** that runs whenever there's power or a battery.
- **The sheet question, decoded:** *advantage:* the computer can be **woken up over the network** (**Wake-on-LAN**) and administered remotely (**remote management**). *Drawback:* it's **barely documented**, **always on**, and can reach **all** hardware (memory, network, everything): an uncontrollable computer inside your computer → a **big security risk**.

### (2) Firmware and self-test
- **Firmware** = software stored on a chip on the mainboard, the first thing that runs. Old PCs: **BIOS** (*Basic Input/Output System*); new PCs: **UEFI** (*Unified Extensible Firmware Interface*).
- It runs the **POST** (*power-on self-test*): checks the CPU, the **cache** (a small, very fast memory inside the CPU; OS 03) and main memory, then looks for graphics, input devices and drives. Problems are shown on screen or signalled by **beep codes**; repair shops plug in **POST cards** that display the progress as numbers.
- Then it looks for the **first boot device** and starts the **boot loader** found there.

### (3) Boot loader
- Boot devices are tried in the order set in the firmware: SSD, HDD, USB stick, or the **network** (**PXE**, *Preboot Execution Environment*: booting from a server).
- The **boot loader** is a small program that **loads the OS**: it copies the **kernel** into main memory and also loads the **initramfs** (step 4). Examples: **GRUB** (Linux), Windows Boot Manager, Clover. Modern ones offer a menu (choose an OS or start options), and GRUB even has a little **command line** (the GRUB shell) for repairs.
- **Where it's stored:** with the classic partition table, in the **Master Boot Record (MBR)**: the first **512 bytes** of the disk (not a visible partition). With the modern **GPT** (*GUID Partition Table*), in a small visible partition called the **ESP** (*EFI System Partition*).

### (4) Kernel and the temporary root file system
- The kernel file is **unpacked** into main memory. Linux: the compressed file `vmlinuz-<version>-<architecture>` in the folder `/boot`. Windows: `Ntoskrnl.exe`.
- Then comes the **initrd / initramfs** (*initial RAM disk / initial RAM file system*).
- **Why it exists (exam question):** the kernel must read the real system disk, but the **drivers** for that disk (and its file system) may not be built into the kernel. The initramfs is a **tiny temporary file system in main memory** with a **minimal Linux** containing exactly those **extra drivers and programs**, so the kernel can then **mount the real root file system**.

### (5) Mount the real root file system
- Using the tools from the initramfs, the kernel reaches the real system disk, **checks it for consistency** (are all the file system's records intact?) and repairs errors with tools like `e2fsck`, `xfs_repair` or `btrfs check` (one per file-system type), replays the **journal** (a log of unfinished changes; OS 06) if needed, then **swaps** the real root file system in for the temporary one and mounts the others (e.g. `/home`, where users' files live).

### (6) init / systemd and system processes
- The kernel starts **init**, the **first user-mode process**, with **PID 1** (**PID** = *process ID*, every process's number). **Every other user process descends from init** (OS 07: processes create child processes).
- init starts the background services: the **cron** daemon (runs tasks at scheduled times), the SSH server, a web server…
- Older systems used **sysvinit**; since the 2010s most Linux systems use **systemd**: it starts services **in parallel** (faster boot), has built-in logging (**journald**), and **restarts crashed services** automatically.

### (7) Hand over to the users
- The kernel keeps running in kernel mode in the background, managing hardware and answering system calls.
- **getty** provides a **text-based login** on a **virtual console**: a full-screen text terminal you reach with **Ctrl+Alt+F1 … F6**. One getty runs **per console, TTY1 to TTY6**, so **six** gettys. (**TTY** = *teletypewriter*, the old typewriter-like terminals; the name stuck.)
- After logging in you get a **shell** (bash, fish, zsh…). Or a **graphical login manager** (GDM, LightDM, XDM; usually on TTY7) starts a **desktop environment** (GNOME, KDE, XFCE: the windows, menus and icons).
- **macOS:** Intel Macs boot UEFI → `boot.efi` → the XNU kernel; Apple-chip Macs go Boot ROM → LLB (*Low-Level Bootloader*) → iBoot → XNU. XNU's first process is **launchd** (PID 1), the Mac's init.

**The common mistakes, explained:**
- The **firmware** only tests and starts the boot loader; the **boot loader** loads both the kernel **and** the initramfs.
- **init** is the first **user-mode process** (PID 1). It is **not** the kernel itself.
- **Six** gettys (TTY1–6), not one.
- MBR = **512 bytes** at the **start** of the disk; with GPT, the boot loader lives in the **ESP**.

---

## 9. Permissions (`chmod`), decoded
`ls -l` (list files with details) prints lines like:
`drwxrwxr-x 3 bnc bnc 4096 Feb 25 09:49 directory`
- 1st character: **type**: `d` = directory (folder), `-` = normal file.
- Then **three groups of three letters**: the permissions of the **user** (the owner), the **group** (a set of users the file is shared with), and **other** (everyone else).
- Then: number of links, owner name, group name, size in bytes, date, file name.

**Each group of three** is read / write / execute:
- **r** (read: view the content) = **4**, **w** (write: change it) = **2**, **x** (execute: run it as a program; for folders: **enter** the folder) = **1**, **-** = not allowed = 0.
- Add them up per group to get one digit 0–7. That three-digit number is the **octal** form (octal = counting with digits 0–7; each digit stands for 3 bits). `rwx` = 4 + 2 + 1 = 7; `r-x` = 4 + 1 = 5; `rw-` = 6; `r--` = 4.
- So `-rwxr-xr-x` = 7, 5, 5 → **755**: owner can do everything; group and others can read and run it (typical for programs and web pages).

**The table's other rows:** 600 = only the owner can read and write (private) · 644 = owner writes, everyone reads · 666 = **everyone** can change it (dangerous) · 700 = owner only, everything · 711 = others may only run it.
**For directories:** `drwx------` (700) = only the owner can get in · 755 = everyone can look inside · 711 = others can **enter** but not **list** the folder: they must already know a file's name.

- **Folders need `x`** to be entered at all.
- **Symbolic form:** `chmod u+w file` = give the **u**ser **w**rite permission; `chmod go-rwx file` = take everything away from **g**roup and **o**thers. (u = user, g = group, o = other, a = all.)
- The **owner can always change the permissions**, even if they've just removed their own write permission (`chmod 444`, then `chmod 644` works).
- `/etc/shadow` holds the **password hashes** (scrambled forms of passwords); normal users can't read it. `sudo less /etc/shadow` runs the viewer `less` with administrator (**root**) rights.

---

## ✍️ The practice questions, decoded
**1–18** are the definitions and stories above: 1–3 → [[#1. Singletasking and multitasking|§1–2]] · 4 → [[#3. 8 / 16 / 32 / 64-bit operating systems|§3]] · 5–7 → [[#4. Real-time operating systems|§4]] · 8–11 → [[#6. Kernel architectures|§6]] · 12 → [[#6.5 The three stories, decoded|§6.5]] · 13 → [[#5. Distributed operating systems|§5]] · 14–18 → [[#8. Booting the operating system|§8]].

**19–22: the command lists, each command in plain words:**
- **19:** `man` show a command's manual · `pwd` show the current folder · `mkdir` make a folder · `cd` change folder · `ls` list the folder · `touch` create an empty file · `file` guess what kind of content a file has · `cat` print (and join) files · `tail` show the last lines · `head` show the first lines.
- **20:** `cp` copy · `mv` move or rename · `rm` delete · `rmdir` delete an **empty** folder · `echo` print a text · `chmod` change permissions · `passwd` change your password · `exit` end the session (with a **return value**: a number telling whether it ended OK) · `reboot` restart · `halt` / `shutdown` switch off.
- **21:** `adduser`/`useradd` create a user · `deluser`/`userdel` delete one · `usermod` change one · `groups` show a user's groups · `groupadd` / `groupdel` / `groupmod` create / delete / change a group · `chown` change a file's owner · `chgrp` change a file's group · `ln` create a **link** (a shortcut to a file) · `grep` search for lines containing a pattern.
- **22:** `ps` list running processes · `fg` bring a background process to the **f**ore**g**round · `bg` send it to the **b**ack**g**round · `kill` stop a process (by PID) · `killall` stop all processes with a given name · `nice` start a process with a chosen priority · `renice` change a running process's priority · `pstree` show processes as a family tree.

**23–25: permissions** → §9. 444 = `r--r--r--` (read-only for all; the owner can still change it back). `chmod u-r` removes the owner's read right, so `cat` fails; `chmod u+r` fixes it. Conversions: `rwxr-x---` = 7, 5, 0 = 750; `rw-r-----` = 640; 751 = `rwxr-x--x`.

## ✅ The "Can I…?" list, decoded
Task and user classes → [[#1. Singletasking and multitasking|§1–2]] · bit number → [[#3. 8 / 16 / 32 / 64-bit operating systems|§3]] · real-time → [[#4. Real-time operating systems|§4]] · thin/nano kernels, Single System Image → [[#4. Real-time operating systems|§4–5]] · kernel types → [[#6. Kernel architectures|§6]] · kernel-mode daemons → [[#6.5 The three stories, decoded|§6.5]] · layers → [[#7. Layers of an operating system|§7]] · boot steps → [[#8. Booting the operating system|§8]] · permissions → §9.

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| ABS | anti-lock braking system (hard real-time) |
| Address / address length | number of a memory cell / how many bits that number has |
| Address bus | wires carrying addresses from the CPU to memory |
| BIOS / UEFI | old / new PC firmware |
| Boot loader (GRUB) | program that loads the kernel and initramfs |
| Booting | starting the computer and its OS |
| Cache | small, very fast memory inside the CPU |
| Compile | translate program text into machine code |
| Context switch | changing processes or modes; costs time |
| Core | one complete processor on a chip |
| cron | daemon running tasks at set times |
| Deadline | latest time a result is still useful |
| Debugger | tool for finding program errors |
| Desktop environment | the graphical surface (GNOME, KDE, XFCE) |
| Distributed OS | one OS across many computers |
| Driver | software controlling one specific device |
| Embedded system | computer built into a device |
| ESP | EFI System Partition (boot loader's home with GPT) |
| Firmware | first software to run, stored on the mainboard |
| getty | text login on a virtual console (one per TTY1–6) |
| glibc | the standard C library of Linux |
| GNU, HURD | the free-software project / its unfinished microkernel |
| GPT / MBR | modern / classic partition table (MBR = first 512 bytes) |
| Half multi-user | users one after another, but protected from each other |
| Hard / soft real-time | deadlines must / should be met |
| Hybrid kernel | micro + some extra parts inside for speed |
| Hyper-Threading | one core juggling two programs (simultaneous multithreading) |
| init / systemd / PID 1 | first user-mode process; ancestor of all others |
| initrd / initramfs | temporary mini file system with extra drivers |
| Intel ME / AMD PSP | always-on hidden computer in the computer |
| Interrupt | a device demanding the CPU's attention (OS 03) |
| IPC | interprocess communication |
| journald | systemd's logging service |
| Kernel / user mode | full hardware access / restricted to own memory |
| Latency | delay |
| launchd | macOS's init |
| Library | collection of ready-made functions |
| Login manager | graphical login screen |
| Microkernel | minimal kernel; drivers and services as user processes |
| Module (Linux) | loadable kernel part; still runs in kernel mode |
| Monolithic kernel | everything inside the kernel |
| Mount | attach a file system into the folder tree |
| MPI / PVM | message-passing libraries for clusters |
| Multi-user / single-user | several / one person at a time |
| Nano / thin kernel | real-time kernel designs |
| Octal | digits 0–7; used for permission numbers |
| Overhead | extra work that isn't the actual task |
| Partition / partition table | section of a disk / list of sections |
| Permissions r/w/x | read 4, write 2, execute 1 |
| PID | process ID number |
| Porting | moving an OS to another kind of computer |
| POST / POST card | power-on self-test / display card for its progress |
| Protocol (layer) | a layer's services plus rules |
| PXE | booting over the network |
| Real-time OS (RTOS) | OS guaranteeing reaction times and deadlines |
| RISC | simpler processor design |
| Root (`/`) / root user | top of the folder tree / the administrator |
| Root file system | the file system mounted at `/` |
| Single System Image | many computers appearing as one |
| sudo | run a command with administrator rights |
| sysvinit | the older init system |
| System call | a program's request to the kernel (OS 07) |
| TTY / virtual console | text terminal reachable with Ctrl+Alt+F1–F6 |
| Wake-on-LAN | waking a computer over the network |
| XNU | the macOS kernel (hybrid) |

---
➡️ Now open [[OS 02 Classifications, Kernels and Booting]] and read it from the top. Next companion: [[OS 03 Computer Architecture, IO and Storage - Clueless]]
