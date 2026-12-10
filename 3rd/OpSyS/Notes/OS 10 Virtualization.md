---
title: Virtualization, Emulation, Partitioning, Full/Para/Hardware Virtualization, Containers, Storage and Network Virtualization
aliases:
  - OS 10
course: Operating Systems
code: OS 10
type: note
lecture: 10
source: WS2627/OpSys/Slides/bts_WS2627_slideset_10_en.pdf
sheet: 10
status:
up: "[[00 OpSys Plan]]"
prev: "[[OS 09 Synchronization, Deadlocks and IPC]]"
next:
clueless: "[[OS 10 Virtualization - Clueless]]"
tags:
  - os
  - note
---

# OS 10 — Virtualization

> [!nav] ↑ [[00 OpSys Plan|Plan]] · ← [[OS 09 Synchronization, Deadlocks and IPC|OS 09]] · 🐣 [[OS 10 Virtualization - Clueless|Clueless version]]

> [!abstract] The big picture
> **Virtualization** splits one computer's resources among **several independent OS instances**.
> - Each **virtual machine (VM)** behaves like a separate computer in an **isolated environment**.
> - The software inside **doesn't notice** it is in a VM. Its requests are **transparently intercepted** and converted for the real or emulated hardware.
>
> The concepts differ mainly in **who distributes the hardware, and in which ring it runs**:
> - **partitioning** (the firmware);
> - **emulation** (simulates foreign hardware; slow, and *not* virtualization);
> - **application virtualization** (JVM);
> - **full virtualization** (a VMM / type-2 hypervisor as an app in ring 3);
> - **paravirtualization** (a type-1 hypervisor bare-metal in ring 0, with modified guests);
> - **hardware virtualization** (a new ring −1);
> - **containers** (one kernel, many isolated environments);
> - **storage virtualization** and **VLANs**.

> [!warning] Not in the exam
> Prof. Baun's FAQ says **slide set 10 is not part of the exam** (see [[00 OpSys Plan]]). This note is here so the course is complete and for the sheet 10 practice. Read it once and **don't put it on the A4 sheet**.
> The **ring numbers** below still help with OS 07 (user mode vs. kernel mode). The **nested-loop shell scripts** of sheet 10 are good shell practice.

> [!info] If it ever comes up
> Sheet 10 is almost entirely **definitions plus "which ring / where does it run"**:
> - emulation vs. virtualization;
> - partitioning (firmware, mainframes);
> - VMM **hosted in ring 3**, VMs in **ring 1**;
> - paravirtualization: hypervisor **bare metal, ring 0**, hypercalls, Dom0 / DomU;
> - hardware virtualization: **ring −1**;
> - containers: one kernel;
> - VLAN 802.1Q tag.

---

## 1. Fundamentals
- Each **VM**:
  - **behaves like any other computer** with its own components;
  - runs **isolated** on a physical machine;
  - can run an OS plus applications exactly like a physical PC.
- **Transparency:** applications don't notice they're in a VM. The guest OS's requests are **transparently intercepted** by the virtualization software, and **the VM is not aware of the layer** between it and the hardware.
- **History:** introduced on **mainframes in the 1960s**.
  - **1972: IBM VM/370 (Virtual Machine Facility/370).** Multi-user operation was built from **several single-user instances in VMs**, and each VM was a complete replica of the hardware.

**Concepts:**
1. partitioning
2. hardware emulation
3. application virtualization
4. full virtualization (VMM = **type-2** hypervisor)
5. paravirtualization (**type-1** hypervisor)
6. hardware virtualization
7. OS-level virtualization / containers / jails
8. storage virtualization (SAN)
9. network virtualization (VLAN)

---

## 2. Partitioning
- The total resources are **split into subsystems**. Each can hold an OS instance and is **used like an independent computer**.
- **The resources (CPU, RAM, storage…) are managed by the computer's firmware** and assigned to the VMs.
- Used in **IBM mainframes (zSeries)** and midrange systems (pSeries, Power5/6/7).
  - Resources can be **reallocated during operation** without a restart.
  - Hundreds to thousands of Linux instances can run on one mainframe.
  - **Not used for desktops.** Modern desktop CPUs can only partition the CPU itself (Intel Vanderpool, AMD Pacifica).
- **Example: IBM Watson** (won Jeopardy! in 2011): 90 Power 750 servers, 2880 Power7 cores, 16 TB RAM.
  - Each node can be partitioned (AIX, Linux, IBM i), with a **POWER Hypervisor** per node.
  - **Live Partition Mobility:** move a running partition to another server.
  - **Active Memory Sharing:** partitions share RAM.
  - **Active Memory Expansion:** compresses pages, which can be faster than swapping.

---

## 3. Hardware emulation
> [!definition] Emulation
> **Simulates the entire hardware** of a computer system, so an **unmodified OS designed for a different hardware architecture (CPU)** can run.
> **Emulation ≠ virtualization.**
> **Drawbacks:** **development is very expensive and challenging**, and **performance is low** compared with virtualization.

^def-emulation

- Examples: **QEMU**, Bochs, PearPC, Wabi, **DOSBox**, M.A.M.E., Hercules (IBM mainframes); JSNES and **JSLinux** (a PC emulated in JavaScript in the browser).
- **Exception: Wine** doesn't emulate hardware, only the **interfaces of Windows**.

---

## 4. Application virtualization
- Applications run in a **virtual environment that uses local resources and provides all the components the application needs**.
- **Java Virtual Machine (JVM)**, part of the JRE:
  - `javac` compiles source code into architecture-independent **bytecode (`.class`)**;
  - `java` runs it in the JVM, which is the program's interface to the system.
  - **Advantage: platform independence. Drawback: lower performance** than native execution.
- **VMware ThinApp** (formerly Thinstall):
  - It packs a Windows application into **one `.exe`**, which is **portable without installation** (e.g. run from a USB stick).
  - It creates no registry entries, environment variables or DLLs; preferences and documents go into a **sandbox**.
  - **Windows only.**
- The boundary to containers is not sharp.

---

## 5. Full virtualization (VMM = type-2 hypervisor)
- Each VM gets a **complete virtual PC including its own BIOS**, with virtual CPU, RAM, storage and network adapters.
- The **Virtual Machine Monitor (VMM)**, also called the **type-2 hypervisor**:
  - **runs hosted as an application in the host OS**;
  - **distributes the hardware resources to the VMs**.
- **Not everything can be virtualized.** Some components, e.g. **network adapters**, are **emulated**, because they're **not designed for concurrent access by several OSs**. Emulating popular hardware also **avoids driver problems**.

> [!definition] Rings in full virtualization
> Recall: x86 has **4 rings**, but unmodified OSs use only **ring 0 (kernel)** and **ring 3 (applications)**. Full virtualization **exploits the two unused rings**:
>
> | Ring | Who |
> |---|---|
> | 0 | host OS kernel |
> | **1** | **the VMs (guest OSs)**, less privileged |
> | 2 | — |
> | **3** | **the VMM, together with the applications** |
>
> The VMM has a **handler for every exception**, which **catches, interprets and executes the privileged operations** of the guests. → **VMs can access hardware only via the VMM**, which keeps access to shared resources controlled.

^def-rings-in-full-virtualization

| Advantages | Drawbacks |
|---|---|
| **few modifications** to host and guest OS | every **ring switch is a process/context switch** → **CPU time** |
| main resources are **passed through** → guests run at **almost native performance** | a privileged instruction in a guest → the VMM runs a **replacement function via the host kernel API** → **speed loss** |
| **each guest has its own kernel** → very flexible | |

- **Examples:** **VirtualBox**, VMware Server / Workstation / Fusion, Parallels Desktop / Workstation, **KVM**.

### 5.1 KVM (Kernel-based Virtual Machine)
- A **module in the Linux kernel**: `kvm.ko`, plus `kvm-intel.ko` or `kvm-amd.ko`. Once loaded, **the kernel itself is the hypervisor**.
- It **requires hardware-assisted virtualization** (Intel VT / AMD-V).
- KVM provides **no virtual hardware; QEMU does**.
  - The CPU is virtualized by the CPU's extensions.
  - **RAM and storage** are virtualized by KVM.
  - **I/O** is handled by **one QEMU process per guest**.

---

## 6. Paravirtualization (type-1 hypervisor)
- **No hardware is virtualized or emulated.** The guests get **only an application interface**, not an emulated hardware layer, and use an abstract management layer, the **hypervisor**, to reach the hardware.
- The **hypervisor** is a **meta operating system reduced to a minimum**. It **distributes hardware among the guests the way an OS distributes it among processes**.
  - It is a **type-1 hypervisor** and runs **bare metal**, i.e. it **replaces the host OS**.
  - It runs in **ring 0**; the guest OSs are moved to **ring 1**.
  - It **must include all device drivers**, or else a **guest instance with the drivers is mandatory** (→ Dom0).
- **Hypercalls:** guest kernels **can't execute privileged instructions**, so the hypervisor offers **hypercalls**, which are **like system calls but with different interrupt numbers**.
  - A system call from an application runs a **replacement function in the hypervisor**, which has it executed via the kernel API.
  - **Guest kernels must be modified** so that every system call for hardware access is replaced by a hypercall.
  - Catching and checking them costs **only little performance**.
- **Examples:** **Xen**, Citrix XenServer, Virtual Iron, **VMware ESX Server**.

> [!definition] Xen: Dom0 and DomU
> - **DomU (unprivileged domain):** the **VMs**.
> - **Dom0 (Domain 0):** the hypervisor replaces the host OS, but its developers **can't write and maintain all drivers themselves**. So the hypervisor **starts a (Linux) instance and borrows its drivers**. That instance is Dom0.
> - **Drawback:** **guest kernels must be modified**. Owners of proprietary OSs often **refuse** for strategic reasons, so it often **only works with open-source OSs**.
> - **Advantage:** **better performance than VMM solutions.**

^def-xen-dom0-and-domu

> [!example]- Full virtualization vs. paravirtualization
> | | Full virtualization | Paravirtualization |
> |---|---|---|
> | Guests | **unmodified** | **modified** |
> | Layer | VMM = **type-2** hypervisor, **hosted** as an app in the host OS | **type-1** hypervisor, **bare metal** (replaces the host OS) |
> | Ring of the layer | **3** (with the applications) | **0** (full hardware access) |
> | Guest ring | 1 | 1 |
> | Examples | VMware Workstation, **KVM**, **VirtualBox**, Parallels | **Xen**, VMware ESX(i), **Microsoft Hyper-V** |

---

## 7. Hardware-assisted virtualization
- Modern Intel and AMD CPUs have **virtualization extensions**. **Advantage: unmodified OSs can be guests.** The two solutions are **similar but incompatible**.
  - **AMD-V** (formerly **Pacifica**): the **SVM (Secure Virtual Machine)** instruction set, since 2006.
  - **Intel VT-x** (IA-32) / **VT-i** (Itanium), formerly **Vanderpool**.
- Used by Xen ≥ 3, Hyper-V (Windows Server 2008) and VirtualBox. **KVM requires it.**
- **Ring change:** a **new ring −1 ("root mode")** is added for the hypervisor/VMM. It is **more privileged than ring 0**, so it always has full control.
  - The guests run in **ring 0** and are called **HVM (Hardware Virtual Machine)**.
  - **Advantages:** **guests need no modification**, so **even proprietary OSs (Windows)** can be guests.

---

## 8. OS-level virtualization: containers and jails
- **Under one kernel, several identical, isolated system environments run.** **No additional OS is started**; all applications **use the same kernel**.
  - Called **containers** in Solaris and **jails** in BSD.
  - Applications only see applications in the same environment.
- **Advantage:** **low overhead**, since the kernel manages the hardware as usual, and high security.
- **Drawback:** **all environments share the same kernel**, so only instances of the **same OS**. **Different OSs at the same time are impossible.**
- Used by ISPs for **virtual root servers** and for web services on multi-core machines.
- **Examples:**
  - **chroot** (1982)
  - **FreeBSD Jails** (1998)
  - Linux-VServer (2001)
  - Parallels Virtuozzo (2001)
  - OpenVZ (2005)
  - Solaris Containers (2005)
  - FreeVPS
  - **Docker** (2013)

---

## 9. Storage and network virtualization
### 9.1 Storage virtualization
- **Storage is provided as virtual drives (volumes)**, so **logical storage is separated from physical storage**.
- **Advantages:**
  - users are independent of the physical limits of the drives;
  - reorganizing or expanding storage doesn't disturb them;
  - **redundancy happens transparently**;
  - better utilization.
- **Drawback: professional solutions are expensive** (EMC, HP, IBM, LSI, Oracle).

### 9.2 Network virtualization: VLAN
- **Distributed devices are combined into one virtual (logical) network.**
  - VLANs **split physical networks into logical subnets (overlay networks)**.
  - **VLAN-capable switches don't forward packets of one VLAN into other VLANs.**
  - A VLAN is a network on top of existing networks, **isolated from the outside**.
  - **Advantage:** other networks are not affected → **better security**.
- **Types:**
  1. **Static VLAN** (oldest): **switch ports are permanently assigned** to logical switches. Hard to automate.
  2. **Packet-based dynamic VLAN, IEEE 802.1Q** (latest): frames carry a **VLAN tag**. VLANs can be created, changed and removed **purely in software**.
- **802.1Q tag = 32 bits:**
  - **Protocol ID** (16 bits) = **0x8100**;
  - **Priority / QoS** (3 bits), e.g. to prioritize VoIP;
  - **Canonical format** (1 bit): 0 = Ethernet, 1 = Token Ring;
  - **VLAN ID** (**12 bits**) → up to 4096 IDs.
- **Uses:**
  - **Telekom Entertain**: internet via PPPoE on VLAN 7, IPTV with higher priority on VLAN 8;
  - **Eucalyptus** private cloud: one VLAN per security group;
  - data centres or a home office: separate production, experiments, kids' games.

---

## 10. Reasons for virtualization
1. **Better hardware utilization:** **server consolidation** onto fewer physical servers → lower costs for hardware, energy, cooling and space.
2. **Simplified administration:** fewer physical servers, good management tools. VMs can be **relocated, duplicated and backed up during operation**; **snapshots** can be taken and restored.
3. **Simplified deployment:** servers can be started (automatically) **within minutes**.
4. **Increased security:** VMs are **isolated** from each other and from the host; critical applications can be encapsulated; **a failing VM doesn't affect others**.
5. **Legacy support:** old OSs and applications keep running, independent of **end-of-life hardware**.

---

## ✍️ Practice (exercise sheet 10, answers hidden)
> [!question]- 1. Emulation vs. virtualization? A drawback of emulation?
> Emulation **simulates the entire hardware** so an unmodified OS **for a different architecture (CPU)** can run. Drawbacks: **very expensive and challenging to develop; low performance** compared with virtualization.

> [!question]- 2. How does partitioning work? Which component distributes the resources? Which systems use it (mobile phones, desktop PCs, mainframes, workstations)?
> The total resources are **split into subsystems**, each with an OS and used like an independent computer. The **firmware** manages and assigns the resources. **Mainframes.**

> [!question]- 3. How does application virtualization work? An example?
> Apps run in a **virtual environment that uses local resources and provides all the components they need**. **JVM** or **VMware ThinApp**.

> [!question]- 4. How does full virtualization work? What does the VMM do, and where does it run (hosted or bare metal)?
> Each VM gets a **complete virtual PC including its own BIOS** with virtual resources. The **VMM distributes the hardware resources to the VMs**. It runs **hosted as an application in the host OS**.

> [!question]- 5. Can all hardware be virtualized with full virtualization?
> **No.** Some components, e.g. **network adapters**, are **emulated**, because they aren't designed for **concurrent access by several OSs**.

> [!question]- 6. How many rings does x86 have? In which ring does the VMM run, and the VMs? How do VMs reach the hardware? Name an example.
> **4.** VMM: **ring 3**. VMs: **ring 1**. **Only via the VMM.** Examples: VirtualBox, VMware Workstation/Server/Fusion, Parallels, KVM.

> [!question]- 7. How does paravirtualization work? Where and in which ring does the hypervisor run? Why is a host/driver OS instance needed?
> **Nothing is virtualized or emulated.** Guests use a **hypervisor**, a minimal **meta OS** that distributes hardware like an OS distributes it among processes. It runs **bare metal (replacing the host OS) in ring 0**. It must contain **all device drivers**, or else **a guest instance with the drivers is mandatory**.

> [!question]- 8. In Xen, what are DomU and Dom0? A drawback of paravirtualization?
> **DomU = the VMs (unprivileged domains).** **Dom0 =** a (Linux) instance that the hypervisor starts in order to **borrow its drivers**. Drawback: **guest kernels must be modified**, so it often works only with open-source OSs.

> [!question]- 9. How were the x86 rings modified for hardware virtualization? An advantage?
> A **new ring −1 ("root mode")** for the hypervisor, above ring 0; the guests (HVM) run in ring 0. Advantage: **unmodified guest OSs** (even Windows). Intel and AMD solutions are similar but incompatible.

> [!question]- 10. How do containers/jails work? A drawback? Examples?
> **One kernel, several identical isolated environments**; no extra OS is started; **all apps share the kernel**. Drawback: **only the same OS**; you can't run different OSs at the same time. Examples: **Docker, chroot, FreeBSD Jails, OpenVZ, Linux-VServer, Solaris containers, Virtuozzo, FreeVPS**.

> [!question]- 11. How do storage virtualization and VLANs work?
> **Storage:** virtual drives (volumes); **logical storage is separated from physical storage**. **VLAN:** combines distributed devices into **one logical network**; splits physical networks into **logical subnets (overlay)**; switches **don't forward a VLAN's packets into other VLANs**; isolated from the outside.

> [!question]- 12. Shell: with nested loops and `$1 = 5`, print `1 / 22 / 333 / 4444 / 55555`, then `1 / 12 / 123 / …`, then `*` triangles.
> ```bash
> i=0
> while [ $i -lt $1 ]; do          # rows
>   i=`expr $i + 1`
>   j=0
>   while [ $j -lt $i ]; do        # columns
>     j=`expr $j + 1`
>     echo -n "$i"                 # "$j" → 1 12 123 … ; "*" → star triangle ; "| " then echo "_" → |_ stairs
>   done
>   echo ""                        # newline
> done
> ```
> For the **diamond half** (`*` up to 5, then 5 down to 1), add a second loop with ``i=$1; while [ $i -gt 0 ]; … i=`expr $i - 1` ``.
> For the **centred pyramid** (1, 3, 5, 7, 9 stars), each row i prints `*` where `$1 − i + 1 ≤ j ≤ $1 + i − 1`, otherwise a space, over a width of `2 × $1`.

## ✅ Can I…?
- [ ] define virtualization and VM transparency; know VM/370 (1972)
- [ ] list the 9 concepts
- [ ] explain partitioning (firmware, mainframes, Watson features)
- [ ] separate **emulation from virtualization** (examples, drawbacks, why Wine is the exception)
- [ ] explain application virtualization (JVM bytecode, ThinApp)
- [ ] **draw the rings** for full virtualization (VMM 3, VMs 1), paravirtualization (hypervisor 0, guests 1) and hardware virtualization (hypervisor −1, HVM 0)
- [ ] give the pros and cons of full and paravirtualization and their examples; explain hypercalls, Dom0/DomU, KVM + QEMU
- [ ] explain AMD-V / VT-x and why KVM needs them
- [ ] explain containers (one kernel; drawback; examples)
- [ ] explain storage virtualization; VLAN types and the **802.1Q tag fields** (0x8100, 3-bit priority, 12-bit VLAN ID)
- [ ] list the 5 reasons for virtualization
- [ ] write the nested-loop pattern scripts

## 🔗 Sources
Slides: [bts_WS2627_slideset_10_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_10_en.pdf) · Sheet 10 + solution · Previous: [[OS 09 Synchronization, Deadlocks and IPC]] · [[OS Shell Reference]] · [[OS A4 Sheet Draft]]
