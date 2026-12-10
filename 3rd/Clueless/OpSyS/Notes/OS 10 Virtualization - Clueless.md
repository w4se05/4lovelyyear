---
title: Virtualization (explained from zero)
aliases:
  - OS 10 Clueless
course: Operating Systems
code: OS 10
type: clueless
companion-to: "[[OS 10 Virtualization]]"
assumes: OS 01–09, original and Clueless versions
up: "[[00 OpSys Plan]]"
prev: "[[OS 09 Synchronization, Deadlocks and IPC - Clueless]]"
next:
tags:
  - os
  - clueless
---

# OS 10 — Virtualization, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 10 Virtualization]] · **Assumes you know:** OS 01–09 (kernel, firmware, rings 0–3 and system calls from OS 07, drivers, exceptions/interrupts, the shell).
> 1. Read **[[#0. The basic words|§0]]** first: what "host", "guest" and "hypervisor" mean.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[OS 09 Synchronization, Deadlocks and IPC - Clueless]]

> [!note] Exam status
> As the original says, this slide set is **not part of the OS exam**. Read it once for understanding; the ring diagrams also deepen OS 07's user/kernel mode.

---

## 0. The basic words

### 0.1 Host, guest, VM
- A **virtual machine (VM)** = a **pretend computer** made of software, running on a real one. It has (virtual) CPU, memory, disk and network card, and you can install an operating system in it.
- The **host** = the real computer (and, if there is one, the OS running directly on it).
- A **guest** = an OS running inside a VM.
- Picture a **flat-share**: one real building (the host), several sealed flats (VMs), each with its own tenant (guest OS) who thinks they have a whole house.

### 0.2 Hypervisor
- The **hypervisor** (also **VMM**, *virtual machine monitor*) is the software that **creates the VMs and shares the real hardware among them**, like a landlord dividing the building.
- **Type 1** ("bare metal"): runs **directly on the hardware**, instead of a normal OS.
- **Type 2** ("hosted"): runs **as an ordinary program** on a normal host OS (like VirtualBox on Windows).

### 0.3 Mainframes
- A **mainframe** = a huge, extremely reliable central computer (IBM's machines) used by banks, airlines and governments.

---

## The opening boxes, decoded
- **Big picture:** **virtualization** splits one computer's resources among **several independent OS instances**. Each VM behaves like its own computer, **isolated** from the others, and the software inside **doesn't notice** it's in a VM: its hardware requests are secretly **intercepted** and handled by the virtualization layer. The concepts differ in **who hands out the hardware and in which ring** ([[OS 07 Processes and Process Management#5.1 Privilege levels (rings)|OS 07 §5.1]]) that software runs: partitioning (the firmware), emulation (imitating foreign hardware; **not** virtualization), application virtualization (Java's JVM), full virtualization (type-2 hypervisor in ring 3), paravirtualization (type-1 hypervisor in ring 0 with modified guests), hardware virtualization (a new ring −1), containers (one kernel, many sealed environments), and storage and network virtualization.
- **Not in the exam** (Prof. Baun's FAQ). If it ever comes up: definitions plus "which ring / where does it run".

---

## 1. Fundamentals
- A VM behaves like a normal computer, runs **isolated**, and can run an OS and programs exactly like a real PC.
- **Transparency:** programs don't notice the VM; the guest OS's hardware requests are intercepted without its knowledge.
- **History:** virtualization started on **mainframes in the 1960s**. **IBM VM/370** (1972) built multi-user operation out of many **single-user** systems, each in its own VM that was a complete copy of the hardware.
- The nine concepts are listed in the original and explained below.

---

## 2. Partitioning
- The machine's total resources are **cut into sub-systems**, each running its own OS like a separate computer.
- The cutting is done by the **firmware** ([[OS 02 Classifications, Kernels and Booting#8. Booting the operating system|OS 02 §8]]), not by an OS.
- Used in **IBM mainframes** and similar big servers: resources can be **moved between partitions while running**, and one mainframe can host hundreds to thousands of Linux systems. **Not used on desktops** (desktop CPUs only offer CPU partitioning, Intel's "Vanderpool" and AMD's "Pacifica" features).
- **IBM Watson** (the computer that won the quiz show *Jeopardy!* in 2011): 90 servers, partitioned with a "POWER Hypervisor". Its features: **Live Partition Mobility** (move a running partition to another server), **Active Memory Sharing** (partitions share RAM), **Active Memory Expansion** (compress memory pages, which can beat swapping; OS 05).

---

## 3. Hardware emulation
- **Emulation** = **imitating an entire different kind of computer in software**, so an unchanged OS built for **another processor type** can run. Example: running an old game console's software on a PC.
- **Emulation is not virtualization:** virtualization shares **the same kind** of hardware; emulation **pretends to be different** hardware, translating every instruction.
- **Drawbacks:** very **hard and expensive to build**, and **slow** (every instruction is translated).
- Examples: **QEMU**, Bochs, DOSBox (old MS-DOS games), M.A.M.E. (arcade machines), JSLinux (a whole PC emulated in JavaScript inside a web browser).
- **Wine** is the exception: it doesn't emulate hardware, only the **programming interfaces of Windows**, so Windows programs can run on Linux.

---

## 4. Application virtualization
- A **single program** runs inside a small virtual environment that provides everything it needs, using the computer's resources.
- **The JVM** (*Java Virtual Machine*, part of the Java Runtime Environment, JRE): the Java compiler `javac` turns program text into **bytecode** (`.class` files): instructions for an imaginary machine, the same on every computer. The command `java` runs that bytecode in the JVM, which translates it for the real system. **Pro:** runs anywhere ("platform independent"). **Con:** slower than programs built directly for the processor.
- **VMware ThinApp:** packs a Windows program into **one `.exe` file** that runs **without installation** (even from a USB stick). It leaves no traces in Windows' central settings (the **registry**), adds no shared libraries (**DLLs**), and keeps its settings in a **sandbox** (a sealed play area). Windows only.

---

## 5. Full virtualization (type-2 hypervisor)
- Each VM gets a **complete virtual PC**, even its **own virtual BIOS**, with virtual CPU, RAM, disk and network card.
- The **VMM** (type-2 hypervisor) runs **as an application on the host OS** and hands out the hardware to the VMs.
- **Not everything can be shared directly:** e.g. **network cards** weren't designed to be used by several OSs at once, so the VMM **emulates** a common model of network card. That also avoids driver problems in the guests.

**The rings, decoded.** x86 has 4 rings ([[OS 07 Processes and Process Management#5.1 Privilege levels (rings)|OS 07 §5.1]]), but normal OSs only use ring 0 (kernel) and ring 3 (programs). Full virtualization uses the spare ones:

| Ring | Who runs there |
|---|---|
| 0 | the **host** OS's kernel |
| **1** | the **guest OSs** (the VMs) |
| 2 | unused |
| **3** | the **VMM**, alongside ordinary programs |

- A guest kernel in ring 1 thinks it's in ring 0. Whenever it tries a privileged operation, the CPU raises an **exception** ([[OS 05 Memory Management#4.5 Page fault|OS 05 §4.5]]); the VMM has a **handler** for each, which **catches the operation, interprets it, and carries it out** safely. So **VMs reach the hardware only through the VMM**.

| Pros | Cons |
|---|---|
| host and guest OSs need **few changes** | every **ring change** is a context switch → **CPU time** |
| main resources are **passed through** → guests run **almost at native speed** | each privileged guest instruction becomes a **replacement function** run through the host kernel → **slower** |
| each guest has **its own kernel** → flexible | |

- Examples: **VirtualBox**, VMware Workstation/Fusion, Parallels, **KVM**.

### 5.1 KVM
- **KVM** (*Kernel-based Virtual Machine*) is a **module** of the Linux kernel ([[OS 02 Classifications, Kernels and Booting#6.1 Monolithic kernel|OS 02 §6.1]]); once loaded, **Linux itself becomes the hypervisor**.
- It **requires** the CPU's virtualization features ([[#7. Hardware-assisted virtualization|§7]]).
- KVM itself provides **no virtual hardware**: **QEMU** ([[#3. Hardware emulation|§3]]) does. The CPU is virtualized by the processor's extensions, memory and disks by KVM, and devices by **one QEMU process per guest**.

---

## 6. Paravirtualization (type-1 hypervisor)
- **Nothing** is virtualized or emulated. Instead, the guests talk to a **hypervisor** through an **interface**, a kind of "front desk", like programs talking to an OS through system calls.
- The **hypervisor** is a **minimal "meta operating system"**: it shares the hardware among **guest OSs** the way an OS shares it among **processes**.
  - It's **type 1**: runs **bare metal** (directly on the hardware, **replacing** the host OS), in **ring 0**; the guests move to **ring 1**.
  - It **must contain all device drivers**, or else it needs a **special guest that holds them** (Dom0, below).
- **Hypercalls:** guest kernels can't run privileged instructions, so the hypervisor offers **hypercalls**: **like system calls**, just one level up (with different interrupt numbers). The guest kernels must be **modified** to use hypercalls wherever they'd touch hardware. Checking them costs **little** performance.
- Examples: **Xen**, Citrix XenServer, **VMware ESX**.

**Xen's Dom0 and DomU:**
- **DomU** (*unprivileged domain*) = the normal **VMs**.
- **Dom0** (*Domain 0*) = the Xen team can't write and maintain drivers for every device in the world, so the hypervisor starts **one Linux instance** first and **borrows its drivers**. That privileged instance is Dom0.
- **Drawback:** guest kernels must be **changed**. Makers of closed (**proprietary**) OSs like Windows often refuse, so it mostly works with **open-source** OSs. **Advantage:** **faster** than full virtualization.

**The comparison, in one line each:** full virtualization: **unmodified** guests, a **type-2** VMM **hosted** in ring **3** (VMware Workstation, KVM, VirtualBox) · paravirtualization: **modified** guests, a **type-1** hypervisor **bare metal** in ring **0** (Xen, VMware ESX, Microsoft Hyper-V) · guests in ring 1 in both.

---

## 7. Hardware-assisted virtualization
- Modern Intel and AMD processors have **built-in virtualization features**: AMD's **AMD-V** (formerly "Pacifica", instruction set **SVM**, *Secure Virtual Machine*) and Intel's **VT-x** (formerly "Vanderpool"). Similar ideas, but **incompatible** with each other.
- **The trick: a new ring −1** ("**root mode**"), **even more privileged than ring 0**, for the hypervisor. Guests can now run in **ring 0**, as they expect, and are called **HVM** (*Hardware Virtual Machine*).
- **Advantage:** guests need **no modification** → even **Windows** can be a guest. Used by Xen 3+, Hyper-V, VirtualBox; **KVM requires it**.

---

## 8. OS-level virtualization: containers and jails
- **One kernel, several sealed environments.** No extra OS is started: all programs share the **same** kernel, but each environment sees only its own programs and files. Picture **rooms in one flat** sharing the same kitchen (kernel), versus **separate flats** (VMs).
- Called **containers** (Solaris) or **jails** (BSD).
- **Pro:** very **little overhead** (the kernel manages the hardware as usual), good security. **Con:** since they share one kernel, all environments must use the **same OS**; you can't mix Linux and Windows.
- Used by hosting companies for "**virtual root servers**" (rented servers where you're administrator of your own container).
- Examples: **chroot** (1982: makes a folder look like the entire file system to a process, OS 02 §0.4), FreeBSD Jails, OpenVZ, Solaris Containers, **Docker** (2013, today's most famous).

---

## 9. Storage and network virtualization

### 9.1 Storage virtualization
- Storage is offered as **virtual drives** (**volumes**), **separated** from the physical disks behind them (like RAID in OS 04, but bigger).
- **Pros:** users are independent of physical disk sizes; storage can be reorganised or extended **without disturbing** them; **redundancy** happens invisibly; better use of the disks. **Con:** professional systems are **expensive**.

### 9.2 Network virtualization: VLANs
- A **VLAN** (*virtual LAN*) groups devices into a **logical network**, regardless of where they're plugged in, and splits one physical network into separate **logical sub-networks** (an "**overlay**": a network on top of a network). **VLAN-capable switches never pass frames from one VLAN into another**, so each is **isolated** → **better security**. (CompNet CN 03 covers switches and the VLAN tag in the Ethernet frame.)
- **Two kinds:**
  1. **Static VLAN** (the oldest): fixed **switch sockets** belong to a VLAN. Hard to automate.
  2. **Dynamic, packet-based VLAN** (standard **IEEE 802.1Q**): each frame carries a **VLAN tag** saying which VLAN it belongs to. VLANs can be created and changed **purely in software**.
- **The 32-bit 802.1Q tag:** a 16-bit **protocol ID** (always `0x8100`, meaning "a VLAN tag follows") · a 3-bit **priority** (e.g. to prefer **VoIP**, internet phone calls) · a 1-bit "canonical format" flag (0 = Ethernet, 1 = Token Ring) · the 12-bit **VLAN ID** → up to $2^{12}$ = 4096 VLANs.
- **Uses:** the German provider Telekom's "Entertain" product sends internet on VLAN 7 and **IPTV** (TV over the internet) with higher priority on VLAN 8 · the **Eucalyptus** private cloud gives each security group its own VLAN · a home office can separate work, experiments and the kids' games.

---

## 10. Why virtualize?
1. **Better use of hardware:** many lightly used servers can be packed onto a few real ones (**server consolidation**) → less money for hardware, power, cooling and space.
2. **Easier administration:** VMs can be **moved, copied and backed up while running**; **snapshots** ([[OS 06 File Systems#8. Copy-on-write (COW), the most advanced concept|OS 06 §8]]) can be taken and restored.
3. **Faster deployment:** a new server is up **in minutes**.
4. **More security:** VMs are **isolated**; one crashing doesn't affect the others.
5. **Legacy support:** old OSs and programs keep running even when their old hardware is long gone (**end-of-life**).

---

## ✍️ The practice questions, decoded
**1–11** are the explanations above: 1 → [[#3. Hardware emulation|§3]] · 2 → [[#2. Partitioning|§2]] (firmware; mainframes) · 3 → [[#4. Application virtualization|§4]] · 4–6 → [[#5. Full virtualization (type-2 hypervisor)|§5]] (VMM hosted in ring 3, VMs in ring 1, access only via the VMM) · 7–8 → [[#6. Paravirtualization (type-1 hypervisor)|§6]] · 9 → [[#7. Hardware-assisted virtualization|§7]] · 10 → [[#8. OS-level virtualization containers and jails|§8]] · 11 → [[#9. Storage and network virtualization|§9]].

**12. The nested-loop scripts, decoded:**
- `i=0` sets a counter; `while [ $i -lt $1 ]; do … done` repeats while `i` is **l**ess **t**han the script's first argument (e.g. 5). `` i=`expr $i + 1` `` adds 1 (OS 08 Practice 10).
- Inside, a **second loop** (`j`) runs `i` times. `echo -n "$i"` prints without a line break (`-n`), so the row builds up; after the inner loop, `echo ""` ends the line.
- Printing `$i` gives 1 / 22 / 333…; printing `$j` gives 1 / 12 / 123…; printing `*` gives a star triangle.
- The other shapes (a half diamond, a centred pyramid) just add a counting-down loop or print spaces before the stars, as the original describes.

## ✅ The "Can I…?" list, decoded
Virtualization basics → [[#0. The basic words|§0–1]] · partitioning → [[#2. Partitioning|§2]] · emulation vs. virtualization → [[#3. Hardware emulation|§3]] · JVM, ThinApp → [[#4. Application virtualization|§4]] · rings in full, para and hardware virtualization → [[#5. Full virtualization (type-2 hypervisor)|§5–7]] · hypercalls, Dom0/DomU, KVM + QEMU → [[#5.1 KVM|§5.1]], [[#6. Paravirtualization (type-1 hypervisor)|§6]] · containers → [[#8. OS-level virtualization containers and jails|§8]] · storage, VLAN tag → [[#9. Storage and network virtualization|§9]] · reasons → [[#10. Why virtualize?|§10]] · loops → Practice 12.

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| AMD-V / Intel VT-x | processors' built-in virtualization features |
| Application virtualization | a single program in its own virtual environment |
| Bare metal / hosted | directly on the hardware / as a program on a host OS |
| Bytecode, JVM | instructions for an imaginary machine; the program that runs them |
| chroot | make a folder look like the whole file system to a process |
| Container / jail | sealed environment sharing one kernel |
| Docker | the most popular container system |
| Dom0 / DomU | Xen's driver-holding Linux instance / the normal VMs |
| Emulation | imitating different hardware in software |
| Full virtualization | complete virtual PCs; unmodified guests; type-2 VMM |
| Guest / host | OS inside a VM / the real machine |
| HVM | guest running with hardware virtualization |
| Hypercall | a guest kernel's "system call" to the hypervisor |
| Hypervisor (type 1 / type 2) | software running VMs: on bare metal / as an application |
| IPTV / VoIP | TV / phone calls over the internet |
| KVM, QEMU | Linux-kernel hypervisor / emulator providing its virtual devices |
| Mainframe | huge, reliable central computer |
| Paravirtualization | modified guests talking to a type-1 hypervisor |
| Partitioning | firmware cutting the machine into sub-systems |
| Proprietary | closed software owned by a company |
| Registry, DLL, sandbox | Windows settings database, shared library, sealed play area |
| Ring −1 (root mode) | extra privilege level for the hypervisor |
| Server consolidation | packing many servers onto fewer machines |
| Storage virtualization, volume | virtual drives separated from physical disks |
| VLAN, 802.1Q tag | virtual LAN; its 32-bit marker in each frame |
| VM | virtual machine |
| VM/370 | IBM's 1972 virtualization system |
| VMM | virtual machine monitor (type-2 hypervisor) |
| Wine | runs Windows programs on Linux via Windows' interfaces |

---
➡️ Now open [[OS 10 Virtualization]] and read it from the top. This is the last OS companion.
