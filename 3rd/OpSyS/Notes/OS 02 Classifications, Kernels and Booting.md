---
title: Classifications, Kernel Architectures, Layers and Booting
aliases:
  - OS 02
course: Operating Systems
code: OS 02
type: note
lecture: 2
source: WS2627/OpSys/Slides/bts_WS2627_slideset_02_en.pdf
sheet: 2
status:
up: "[[00 OpSys Plan]]"
prev: "[[OS 01 Fundamentals and Generations]]"
next: "[[OS 03 Computer Architecture, IO and Storage]]"
clueless: "[[OS 02 Classifications, Kernels and Booting - Clueless]]"
cards:
  - "[[OS-02 Classifications and Boot]]"
tags:
  - os
  - note
---

# OS 02 — Classifications, Kernel Architectures, Layers and Booting

> [!nav] ↑ [[00 OpSys Plan|Plan]] · ← [[OS 01 Fundamentals and Generations|OS 01]] · → [[OS 03 Computer Architecture, IO and Storage|OS 03]] · 🐣 [[OS 02 Classifications, Kernels and Booting - Clueless|Clueless version]] · 🃏 [[OS-02 Classifications and Boot|Cards OS-02]]

> [!abstract] The big picture
> Operating systems differ along a few **classification criteria**: one or many programs at once (singletasking / multitasking), one or many users (single-user / multi-user), the **address length** (8/16/32/64 bit), whether they guarantee **time limits** (real-time OS) and whether they span several computers (distributed OS).
> Inside every OS is a **kernel**. The kernel architecture (**monolithic**, **microkernel**, **hybrid**) decides which functions run with full hardware access in **kernel mode** and which run as normal processes in **user mode**. The OS is structured in **layers**, and it starts through a fixed **boot process** of seven steps.

> [!info] Exam focus
> - Past exams: ==kernel architectures ≈ 6 points==, ==firmware / boot ≈ 10 points==, and boot shows up again in "boot, processes, scheduling" (≈ 10). This slide set is worth a lot.
> - Typical tasks: *name one advantage and one drawback of monolithic / micro / hybrid kernels*, *which kernel does Linux / HURD / macOS / Windows use*, *put the boot steps in order*, *what does the firmware / boot loader / initramfs / getty do*, *your colleague wants to move server daemons into kernel mode: good idea?*
> - Sheet 2 also tests ==basic commands== (`man`, `pwd`, `chmod`, `kill`, `nice`…) and ==permissions== (`chmod` octal ↔ `rwx`).
> - You can skip the details of the distributed OSs (Amoeba, Inferno, Rainbow, Sprite) and the Mac boot chain; know only the ==Single System Image== idea and that distributed OSs ==never left research==.

---

## 1. Singletasking and multitasking

> [!definition] Singletasking
> At any given moment **only a single program is executed**. Several started programs are executed **one after the other**.

^def-singletasking

> [!definition] Multitasking
> **Several programs can be executed at the same time** (with several CPUs/cores) **or quasi-parallel**. The processes are activated **alternately at short intervals**, so the execution *appears* simultaneous. On one CPU core without simultaneous multithreading (Hyper-Threading), **only one process runs at a time**.

^def-multitasking

- *Task*, *process* and (from the user's view) *job* mean the same thing.
- **Why multitasking?** Processes often **wait for external events**: user input, I/O of peripheral devices, a message from another program. With multitasking, waiting processes go into the background and **other processes run sooner**.
- **Drawback:** switching between processes causes **overhead**. The overhead is **small compared with the speed-up**.

## 2. Single-user and multi-user

> [!definition] Single-user / multi-user
> **Single-user:** the computer can be used by **only one user at any point in time**.
> **Multi-user:** **several users can work simultaneously** with the computer. Users share the system resources (as fairly as possible), must be **identified (passwords)**, and access to other users' data and processes **must be prevented**.

^def-single-user-multi-user

| | Single-user | Multi-user |
|---|---|---|
| **Singletasking** | MS-DOS, PC-DOS, CP/M, Palm OS, FreeDOS | **impossible** |
| **Multitasking** | OS/2, Windows 3.x/95/98, BeOS, MacOS 8/9, AmigaOS, iOS | **Linux/UNIX**, macOS (MacOS X), **server editions of Windows NT**, Android, FreeBSD, Solaris |

> [!definition] Half multi-user operating system
> Different users can work with the system **only one after the other**, but the **data and processes of the different users are protected** from each other. Example: **desktop/workstation versions of Windows NT/XP/Vista/7/8/10/11**.

^def-half-multi-user-operating-system

> [!warning] Why is "singletasking + multi-user" impossible?
> If several users work at the same time, their programs must run at the same time, which needs multitasking.

## 3. 8 / 16 / 32 / 64-bit operating systems

> [!definition] Bit number of an OS
> The bit number indicates the **memory address length with which the OS works internally**. An $n$-bit OS can address **$2^n$ memory units**. The real limit is the **address space**, which is limited by the **address bus** (→ [[OS 03 Computer Architecture, IO and Storage|OS 03]]).

^def-bit-number-of-an-os

| Bits | Addressable units | Examples |
|---|---|---|
| 8 | $2^8 = 256$ | GEOS, Atari DOS, Contiki |
| 16 | $2^{16} = 65{,}536$ | MS-DOS, Windows 3.x, OS/2 1.x |
| 32 | $2^{32} \approx 4.3$ billion (4 GiB with byte addressing) | Windows 95/98/NT/…/10 (32 bit), Linux, MacOS X until 10.7 |
| 64 | $2^{64}$ | Linux 64 bit, Windows 7–11 64 bit, macOS 64 bit |

## 4. Real-time operating systems

> [!definition] Real-time operating system
> A **multitasking OS with additional real-time functions** for complying with **time conditions**. **Essential criteria:** **response time** (short latency) and **meeting deadlines**. Different priorities are taken into account so that important processes are executed within certain time limits.

^def-real-time-operating-system

| | Hard real-time | Soft real-time |
|---|---|---|
| Deadlines | **must be strictly met**, no delay accepted | **certain tolerances** allowed |
| Consequence of a delay | **disastrous**, high cost; late results are **useless** | **acceptable** costs |
| Examples | **welding robot, reactor control, ABS, aircraft flight control, intensive-care monitoring** | **telephone system, parking-ticket machine, ticket machine, audio/video on demand** |

- **Modern desktop OSs** can guarantee **soft** real-time for high-priority processes, but **not hard** real-time, because **swapping, hardware interrupts, etc.** make the timing unpredictable.
- Application areas: embedded systems and IoT, industrial monitoring, robots. Examples of RTOSs: **QNX, VxWorks, LynxOS, RTLinux, FreeRTOS, Zephyr**, Apache NuttX, RTEMS.

### Kernel architectures of real-time OSs
> [!definition] Thin kernel (similar to a microkernel)
> The **OS kernel itself runs as a process with the lowest priority** in the background. The **real-time kernel does the scheduling** and is an abstraction layer between hardware and (e.g.) the Linux kernel. **Real-time processes have the highest priority** → minimum reaction time (latency).

^def-thin-kernel-similar-to-a-microkernel

> [!definition] Nano kernel (also similar to a microkernel)
> In addition to the real-time kernel, **any number of kernels of other OSs** may be executed. Similar to a **Type-1 hypervisor** (→ slide set 10).

^def-nano-kernel-also-similar-to-a-microkerne

Pico, femto and atto kernels are **marketing buzzwords** for very small RT kernels.

## 5. Distributed operating systems

> [!definition] Distributed operating system / Single System Image
> Controls processes on **several computers of a cluster**. The individual computers stay **transparently hidden** from users and applications: the system appears as **one single large computer**. This is the **Single System Image** principle: *users and their applications do not know that the services they use run on several computers*.

^def-distributed-operating-system-single-syst

- Research examples: **Amoeba** (Tanenbaum; Python was developed for it), **Inferno** (based on Plan 9, Limbo bytecode on a VM, 1 MB RAM), **Rainbow** (Uni Ulm, one uniform address space for all objects in the cluster), **Sprite** (Berkeley, `pmake`).
- **Today:** the concept **did not gain acceptance**, distributed OSs **never left the research stage**. Cluster applications use **message-passing libraries** instead: **MPI** (Message Passing Interface, the standard) and PVM (Parallel Virtual Machine, outdated).

## 6. Kernel architectures

> [!definition] Kernel
> The kernel **contains the essential functions of the OS** and is **the interface to the hardware**. Kernel architectures differ in **which functions are inside the kernel** and which run **outside as services (servers)**.
> - Functions **in the kernel** have **full hardware access** → **kernel mode**.
> - Functions **outside the kernel** can only access **their own virtual memory** → **user mode** (→ [[OS 05 Memory Management|OS 05]]).

^def-kernel

### 6.1 Monolithic kernel
Contains functions for **memory management, process management, interprocess communication, hardware management (drivers) and file systems**. Outside the kernel are only the user processes.

| Advantages | Drawbacks |
|---|---|
| **fewer context switches** than microkernels → **better performance** | **crashed kernel components cannot be restarted separately** and may **crash the whole system** |
| **grown stability** (microkernels are usually *not* more stable) | **kernel extensions need high development effort**: for each compilation of the extension, **the complete kernel must be recompiled** |

Examples: **Linux**, BSD, MS-DOS, FreeDOS, Windows 95/98/ME, MacOS up to 8.6, OS/2.

> [!warning] Linux modules
> Linux can outsource drivers into **modules**, but the modules run **in kernel mode**, not in user mode. **So Linux is still a monolithic kernel.**

### 6.2 Microkernel
The kernel contains **only**: essential functions for **memory and process management**, functions for **process synchronisation and interprocess communication**, and **essential drivers** (e.g. for system start). **Device drivers, file systems and services (servers) run outside the kernel in user mode**, like normal applications.

| Advantages | Drawbacks |
|---|---|
| components can be **exchanged easily** | **slower** because of **more context switches** |
| **best stability and security in theory**, because **fewer functions run in kernel mode** | developing a new (micro)kernel is a **complex task** |

Examples: AmigaOS, MorphOS, Tru64, **QNX Neutrino**, Symbian OS, **GNU HURD**. The success forecast in the early 1990s **did not happen**.

### 6.3 Hybrid kernel (macrokernel)
A **trade-off between monolithic kernels and microkernels**. It contains **some components for performance reasons that are never inside microkernels**. **It is not specified which additional components** are inside.

| Advantages | Drawbacks |
|---|---|
| **better performance than microkernels** (fewer context switches) | developing a new (hybrid) kernel is a **complex task** |
| stability **(theoretically) better than monolithic kernels** | |

Examples: **Windows NT family since NT 3.1**, ReactOS, **macOS (MacOS X, XNU kernel)**, BeOS, Haiku, Plan 9, DragonFly BSD.
**Windows NT 4** shows both sides: its kernel contains the **Graphics Device Interface** → more performance, but **buggy graphics drivers cause frequent crashes**.

### 6.4 Which kernel? (tick-box classic)
| OS | Kernel |
|---|---|
| **Linux** | monolithic |
| **GNU HURD** | microkernel (GNU Mach) |
| **macOS / MacOS X** | hybrid |
| **Windows NT 4 / XP / Vista / 7 / 8 / 10** | hybrid |

### 6.5 Stories you should be able to use as arguments
- **Torvalds vs. Tanenbaum (1992):** Linux announced Aug 1991 (0.01 Sept, 0.02 Oct 1991). Tanenbaum posted **"LINUX is obsolete"**: a monolithic kernel is a step backwards, and Linux isn't portable (wrongly predicted that RISC would replace 80386). Lesson: *the future can't be predicted*.
- **GNU HURD:** GNU project (Stallman, 1984) aims at a free Unix. GNU software (Emacs, GCC, GDB, Bash) was nearly complete in the early 1990s, but **the microkernel is the hardest part** and HURD is still not finished.
- **kHTTPd (1999):** a web server **inside the Linux kernel** (2.4). Advantage: faster delivery of **static** pages, fewer user/kernel mode switches. Drawback: **security risk**: complex software must not run in kernel mode; bugs can crash the system or let attackers take control. Removed in Linux $\geq$ 2.6.

> [!question] How it's asked (sheet 2, ex. 1.23)
> *"Your colleague recommends relocating frequently used server daemons (web, e-mail, SSH, FTP) from user mode to kernel mode. How do you feel about this idea? Explain one benefit and one drawback."*
> **Benefit:** better performance, because **fewer context switches** between user mode and kernel mode are needed. **Drawback (more serious):** **security risk**. Complex software like server daemons should not run in kernel mode; **bugs can crash the system or let attackers gain complete control**. (This is exactly the kHTTPd story.)

## 7. Structure (layers) of operating systems
- OSs can be **logically structured in layers** that **surround each other**, with **more and more abstract functions from the inside out**.
- **Minimum: 3 layers.**
  1. **Innermost:** the **hardware-dependent** parts of the OS. This makes it (theoretically!) easy to **port** the OS to other architectures.
  2. **Central:** **basic input/output services** (libraries and interfaces) for devices and data.
  3. **Outermost:** **applications and the user interface**.
- **Each layer is like an abstract machine.** Layers communicate with **neighbouring layers via well-defined interfaces**: a layer **calls functions of the next inner layer** and **provides functions to the next outer layer**.

> [!definition] Protocol (in the layer model)
> **All functions (services) offered by a layer, and the rules that must be observed**, are called the **protocol** of that layer.

^def-protocol-in-the-layer-model

**Layers of Linux/UNIX** and where the course covers them:

| Layer | Content | Slide sets |
|---|---|---|
| 0 | Hardware | 3 + 4 |
| 1 | Kernel (architecture) | 2 |
| 2 | Kernel functions (memory, files, processes, scheduling, IPC) | 5–9 |
| 3 | Standard library (glibc) | 7 + 9 |
| 4 | Shell | exercise sheets |
| 5 | User | you |

In practice the concept is **not strictly followed**: applications may call wrapper functions of glibc **or call system calls directly** (→ [[OS 07 Processes and Process Management|OS 07]]).

## 8. Booting the operating system
> [!definition] Boot process (bootstrapping)
> The process of **starting a computer and its OS**: from **initialising the hardware** to **passing control to the OS and its users** and providing a user interface.

^def-boot-process-bootstrapping

**The 7 steps (Linux on BIOS/UEFI PCs). Learn the order.**
1. **Switch on** the computer
2. **Start the firmware and perform a self-test** (POST)
3. **Start the boot loader**
4. **Start the kernel and the temporary root file system** (initrd / initramfs)
5. **Mount the real root file system**
6. **Start init / systemd and the system processes**
7. **Pass control to the users** (getty, shell, login manager)

> [!tip] Memory hook
> **Power → POST → Loader → Kernel + initramfs → real root → init → login.**

### (1) Switch on
- Older computers: mainboard powers up, the CPU starts the **von Neumann fetch-decode-execute cycle** (→ OS 03).
- Newer computers: an **autonomous subsystem** runs continuously: **Intel Management Engine** (since 2008), **AMD Platform Security Processor** (since 2013). Independent microcontrollers (on the mainboard / chipset) or special cores in the CPU with **their own OS**. They run whenever there is a charged battery or power.

> [!question]- Autonomous subsystems: one advantage, one drawback (sheet 2, ex. 2.1)
> **Advantage:** the computer can be **monitored and woken over the network (Wake-on-LAN)** and administered remotely (**remote management**).
> **Drawback:** they are **not fully documented (quasi-secret)**, **always run** when power is available, and can **access all hardware** (main memory, I/O, buses, network). An uncontrollable computer inside the computer → **major potential security risk**.

### (2) Firmware and self-test
> [!definition] Firmware
> Started when the computer is switched on. Old x86 computers (early 1980s to late 2000s): **BIOS** (Basic Input/Output System). Newer computers: **UEFI** (Unified Extensible Firmware Interface).
> The firmware performs the **POST (power-on self-test)**: **CPU, cache and main memory** are checked; the presence of graphics output, I/O devices and drives is checked. Status/errors are shown on screen or by **beeps**; **POST cards** can display the progress. After the self-test, the firmware **searches for the first boot device and starts the boot loader**.

^def-firmware

### (3) Boot loader
- The firmware searches the **first boot device** in the order set in the firmware (or the default order): SSD, HDD, USB stick, or the network (**PXE**, Preboot Execution Environment).

> [!definition] Boot loader
> A **program that loads the OS**: it loads the **kernel into main memory** and also loads the **initrd / initramfs**. Examples: **GRUB**, Windows Boot Manager, Clover. Modern boot loaders let you boot with different parameters, choose between several OSs, and GRUB even has a command-line interpreter (**GRUB shell**) for repairs.

^def-boot-loader

> [!definition] Where the boot loader is stored
> **Classic PC partition table:** in the **512-byte Master Boot Record (MBR)** at the very beginning of the drive (not visible as a partition).
> **GUID partition table (GPT):** in the **ESP (EFI System Partition)** (a visible partition).

^def-where-the-boot-loader-is-stored

### (4) Kernel and temporary root file system
- The selected kernel is **unpacked and written into main memory**. Linux: compressed file `vmlinuz-<version>-<arch>` in `/boot`. Windows NT: `Ntoskrnl.exe` in `\Windows\System32`.
- Then the boot loader loads the **initrd / initramfs** (`initrd.img-<version>-<arch>` in `/boot`).

> [!definition] initrd / initramfs: why?
> A **temporary root file system** in main memory implementing a **minimal Linux environment**. **Primary purpose:** to provide the kernel with **additional device drivers, file-system drivers and programs** so it can **mount the real root file system**. (The root file system is written `/`.)

^def-initrd-initramfs-why

### (5) Mount the real root file system
From the temporary root, the kernel accesses the drive with the real root file system, **checks its consistency** and repairs errors (userspace tools like `e2fsck`, `xfs_repair`, `btrfs check`), **replays committed journal transactions** if needed (→ [[OS 06 File Systems|OS 06]]), then **mounts the real root file system in place of the temporary one** and mounts further file systems (e.g. `/home`).

### (6) init / systemd and system processes
- The kernel starts **init as the first user-mode process, with PID 1**. **All other user-mode processes descend from init** (→ OS 07).
- Many system processes and services start now (cron daemon, SSH server, web server…).
- Until the late 2000s: **sysvinit** (System V-style init). Since the early 2010s most distributions use **systemd**: **faster boot by starting services in parallel**, integrated logging (**journald**), **automatic restart of failed services**.

### (7) Pass control to the users
- The kernel keeps running in **kernel mode**, managing the hardware and system calls.
> [!definition] getty
> A **getty process** provides a **text-based login** via a (virtual) console. The OS starts **a separate getty instance for each virtual console, TTY1 to TTY6** (Ctrl+Alt+F1…F6). TTY = teletypewriter.

^def-getty

- After login a **shell** starts (bash, fish, ksh, csh, tcsh, zsh). A **graphical login manager** (GDM, LightDM, XDM), usually on **TTY7**, then loads a **desktop environment** (XFCE, GNOME, KDE…).
- macOS: Intel Macs: UEFI → `boot.efi` → **XNU** hybrid kernel; Apple Silicon: Boot ROM → LLB → iBoot → XNU. XNU starts **launchd (PID 1)**.

> [!warning] Common mistakes
> - The **boot loader** loads the kernel **and** the initramfs. The **firmware** only does POST and starts the boot loader.
> - **init is the first *user-mode* process** (PID 1), it is not the kernel.
> - **6 getty processes** (TTY1–6), not one.
> - MBR = **512 bytes**, at the **start of the drive**. GPT → **ESP**.

---

## 9. Permissions (`chmod`), from sheet 2
`ls -l` shows: **type · user (owner) · group · other · links · owner · group · size · date · name**, e.g. `drwxrwxr-x 3 bnc bnc 4096 Feb 25 09:49 directory`.

| Letter | Permission | Value |
|---|---|---|
| r | read | 4 |
| w | write | 2 |
| x | execute | 1 |
| - | none | 0 |

Add the values per column: `rwx`=7, `rw-`=6, `r-x`=5, `r--`=4, `-wx`=3, `-w-`=2, `--x`=1.

| Permissions | Octal | Meaning |
|---|---|---|
| `-rw-------` | 600 | only the owner reads/writes |
| `-rw-r--r--` | 644 | owner rw, everyone else read |
| `-rw-rw-rw-` | 666 | everyone rw (dangerous) |
| `-rwx------` | 700 | owner everything |
| `-rwxr-xr-x` | 755 | owner everything, others read + execute (typical for programs, web pages) |
| `-rwx--x--x` | 711 | others may only execute |
| `drwx------` | 700 | only the owner can access the directory |
| `drwxr-xr-x` | 755 | everyone can see the directory |
| `drwx--x--x` | 711 | others can enter, but must know the file name (can't list) |
- **Directories need `x`** to be entered.
- Symbolic form: `chmod u+w file`, `chmod u-r file`, `chmod go-rwx file` (u = user, g = group, o = other, a = all).
- The **owner can always change the permissions**, even with no write permission on the file (`chmod 444` then `chmod 644` works).
- `/etc/shadow` (password hashes) can't be read by normal users; `sudo less /etc/shadow` runs the command with root rights.

---

## ✍️ Practice (exercise sheet 2, answers hidden)

> [!question]- 1. Only one program can run at any moment. Technical term? Name such an OS.
> **Singletasking.** Example: **MS-DOS**, Palm OS.

> [!question]- 2. Name one multitasking OS, one single-user OS and one multi-user OS.
> Multitasking: Linux/UNIX, macOS, Windows NT server editions, Windows 95/98, OS/2… · Single-user: MS-DOS, Palm OS · Multi-user: Linux/UNIX, macOS, server editions of the Windows NT family.

> [!question]- 3. Describe what half multi-user operating systems are.
> Different users can use the system **only one after the other**, but their **data and processes are protected** from each other.

> [!question]- 4. Describe the difference between 8, 16, 32 and 64-bit OSs.
> The bit number indicates the **memory address length with which the OS works internally** ($2^n$ addressable memory units).

> [!question]- 5. Two essential criteria of real-time OSs? The two types?
> **Response time (short latency)** and **meeting deadlines**. Types: **hard** and **soft** real-time OSs.

> [!question]- 6. Four typical application areas of real-time OSs, each assigned to hard or soft.
> Hard: welding robot, reactor control, ABS, aircraft flight control, intensive-care monitoring. Soft: telephone system, parking-ticket machine, ticket machine, audio/video on demand.

> [!question]- 7. Describe a thin kernel and a nano kernel.
> **Thin kernel:** the OS kernel runs as a **process with lowest priority**; the **real-time kernel does the scheduling**; real-time processes have the highest priority → minimum latency. **Nano kernel:** besides the real-time kernel, **any number of kernels of other OSs** may run.

> [!question]- 8. Describe the structure of a monolithic kernel and a microkernel.
> **Monolithic:** contains memory management, process management, IPC, hardware management (drivers) and file systems; only user processes are outside. **Microkernel:** contains only essential memory and process management, synchronisation and IPC, and essential drivers; **device drivers, file systems and services run outside in user mode**.

> [!question]- 9. Describe a hybrid kernel.
> A **trade-off** between monolithic and microkernel: it contains **some components for performance reasons that are never in microkernels**; **which** additional components is **not specified**.

> [!question]- 10. GNU HURD, Linux, MacOS X, Windows NT4/XP/7/10 implement which kernel?
> HURD: **microkernel** · Linux: **monolithic** · MacOS X: **hybrid** · Windows NT family: **hybrid**.

> [!question]- 11. One advantage and one drawback each of monolithic, micro and hybrid kernels.
> **Monolithic:** + fewer context switches → better performance, grown stability · − a crashed component can't be restarted separately and may crash the system; extensions need the whole kernel recompiled.
> **Micro:** + components easily exchanged, best stability/security in theory (fewer functions in kernel mode) · − slower (more context switches), new kernel is complex to develop.
> **Hybrid:** + better performance than microkernels, (theoretically) better stability than monolithic · − new kernel is complex to develop.

> [!question]- 12. Move web, mail, SSH and FTP daemons into kernel mode: your opinion?
> **Benefit:** better performance through **fewer context switches** between user and kernel mode. **Drawback (more serious):** **security risk**: bugs in complex daemons can **crash the system** or let **attackers gain full control**. So: bad idea.

> [!question]- 13. Describe what Single System Image means.
> **Users and their applications do not know that the services they use run on several computers.**

> [!question]- 14. Purpose of the firmware? Its name in classic and in modern computers?
> It performs the **POST** (checks CPU, cache, main memory…), then **searches the first boot device and starts the boot loader**. Classic: **BIOS**. Modern: **UEFI**.

> [!question]- 15. What is the boot loader, and where is it stored?
> A program that **loads the OS kernel into main memory**, and also the **initrd/initramfs**. Classic partition table: in the **512-byte MBR** at the start of the drive. GPT: in the **ESP (EFI System Partition)**.

> [!question]- 16. Why are an initrd or initramfs used?
> They provide a **temporary root file system** with a **minimal Linux environment** in main memory, giving the kernel **additional device drivers, file-system drivers and programs** to load/mount the **real root file system**.

> [!question]- 17. Task of a getty process? How many are started?
> **Text-based user login via a (virtual) console.** One instance **per virtual console, TTY1 to TTY6** → 6.

> [!question]- 18. Put the boot steps in order.
> Switch on → firmware + POST → boot loader → kernel + temporary root file system (initramfs) → mount real root file system → init/systemd + system processes → pass control to the users (getty / login manager).

> [!question]- 19. Commands: man pages · current directory · new directory · change directory · list directory · empty file · guess file content · print/concatenate · last lines · first lines
> `man` · `pwd` · `mkdir` · `cd` · `ls` · `touch` · `file` · `cat` · `tail` · `head`

> [!question]- 20. Commands: copy · move · delete · delete empty directory · print a string · change permissions · change password · end session with return value · reboot · shut down
> `cp` · `mv` · `rm` · `rmdir` · `echo` · `chmod` · `passwd` · `exit` · `reboot` (or `shutdown`) · `halt` (or `shutdown`)

> [!question]- 21. Commands: new user · delete user · modify user · groups of a user · new group · delete group · change group · change owner · change file's group · create link · search lines
> `adduser`/`useradd` · `deluser`/`userdel` · `usermod` · `groups` · `groupadd` · `groupdel` · `groupmod` · `chown` · `chgrp` · `ln` · `grep`

> [!question]- 22. Commands: list processes · background process to foreground · process to background · kill a process · kill a group of processes · priority of a new process · change priority · process tree
> `ps` · `fg` · `bg` · `kill` · `killall` · `nice` · `renice` · `pstree`

> [!question]- 23. `echo "test file" > working.txt; chmod 444 working.txt`: what does `ls -l` show, and can the owner still make it writable?
> `-r--r--r--`. Yes: the **owner can always change the permissions**: `chmod 644 working.txt` or `chmod u+w working.txt`.

> [!question]- 24. What does `chmod u-r working.txt` (equivalently `chmod 344`) do, and how do you fix it?
> The owner loses read permission (`-wxr--r--` for 344), so `cat working.txt` fails. Fix: `chmod u+r working.txt` (or `chmod 644`).

> [!question]- 25. Convert: `rwxr-x---` · `rw-r-----` · 751 · 640
> `rwxr-x---` = **750** · `rw-r-----` = **640** · 751 = `rwxr-x--x` · 640 = `rw-r-----`

## ✅ Can I…?
- [ ] define singletasking, multitasking, single-user, multi-user, half multi-user, and explain why multitasking pays off despite overhead
- [ ] explain what the bit number of an OS means
- [ ] define real-time OSs, the two criteria, hard vs. soft with 2 examples each, and why desktop OSs can't do hard real-time
- [ ] describe thin and nano kernels and the Single System Image idea
- [ ] describe monolithic, micro and hybrid kernels with **one advantage and one drawback each**, and classify Linux, HURD, macOS, Windows
- [ ] argue the "daemons into kernel mode" question both ways
- [ ] explain the 3-layer minimum, the layer interfaces and the term *protocol*
- [ ] list the **7 boot steps in order** and explain firmware/POST, boot loader (MBR/ESP), initramfs, init (PID 1), systemd, getty (TTY1–6)
- [ ] convert permissions between `rwx` and octal in both directions

## 🔗 Sources
Slides: [bts_WS2627_slideset_02_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_02_en.pdf) · Sheet 2 + solution · Previous: [[OS 01 Fundamentals and Generations]] · Next: [[OS 03 Computer Architecture, IO and Storage]] · Commands: [[OS Shell Reference]] · Plan: [[00 OpSys Plan]]
