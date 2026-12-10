---
title: Fundamentals and Generations of Operating Systems
aliases:
  - OS 01
course: Operating Systems
code: OS 01
type: note
lecture: 1
source: WS2627/OpSys/Slides/bts_WS2627_slideset_01_en.pdf
sheet: 1
status:
up: "[[00 OpSys Plan]]"
prev:
next: "[[OS 02 Classifications, Kernels and Booting]]"
clueless: "[[OS 01 Fundamentals and Generations - Clueless]]"
cards:
  - "[[OS-01 Fundamentals]]"
tags:
  - os
  - note
---

# OS 01 — Fundamentals and Generations of Operating Systems

> [!nav] ↑ [[00 OpSys Plan|Plan]] · → [[OS 02 Classifications, Kernels and Booting|OS 02]] · 🐣 [[OS 01 Fundamentals and Generations - Clueless|Clueless version]] · 🃏 [[OS-01 Fundamentals|Cards OS-01]]

> [!abstract] The big picture
> An operating system (OS) is the **system software** that sits between the hardware and the programs. This first slide set answers three questions: *where do OSs belong in computer science*, *what is the basic structure of an OS*, and *how did the OS evolve together with the hardware* (generations 0 to 6).
> The history is not there for trivia: each generation introduced one of the ideas the rest of the course explains in detail, such as **batch processing**, **spooling**, **multitasking**, **time-sharing**, **memory protection**, **swapping** and **scheduling**.

> [!info] Exam focus
> - Sheet 1 asks you to ==describe== batch processing, spooling, time-sharing, multitasking, scheduling, swapping and memory protection, each in one or two sentences. Learn the definitions in [[#5. The generations in detail|§5]]–§6 word for word.
> - The ==OS structure diagram== (user processes, system processes, kernel, hardware) can come as a fill-in-the-blanks figure.
> - Past exams have a "Basics" task worth about ==6 points==: short definitions, often in multiple-choice or "name / describe" form.
> - ==Don't memorise== the tables of historical machines (Z1, ENIAC, CDC 6600…) or OS name lists. Know the ==generation → key idea== mapping (table in [[#4. Generations of computer systems and operating systems|§4]]) instead.

---

## 1. Organisation and how this course works
- Lecturer: **Prof. Dr. Christian Baun**. The course page (christianbaun.de) has the slides in English and German, the exercise sheets, the **sample solutions**, and **old exams with sample solutions**. There is no password.
- Use the **English slides** for exam preparation so you know the technical terms the exam uses.
- His two books are based on these slides and are free through the FRA-UAS library (the bilingual one has a useful English/German two-column layout).
- By the end of the semester you should understand the **core functionalities** of an OS, understand the most important **hardware components**, and have basic **Linux** and **shell scripting** skills. The shell tasks on the sheets **are part of the exam**.

## 2. Where operating systems belong in computer science
Computer science is often split into theoretical, practical, technical and applied computer science.

> [!definition] Operating systems in computer science
> Operating systems belong to **practical computer science** *and* **technical computer science**.

^def-operating-systems-in-computer-science

Why both? An OS is software (practical: algorithms, data structures, programming), but it is tightly bound to the hardware it controls (technical: processor, memory, buses, devices).

## 3. Basic structure of an operating system
The OS sits on top of the hardware. From top to bottom:

| Layer | What runs there |
|---|---|
| **User processes** | process the **users' jobs** (your programs: browser, editor, compiler…) |
| **System processes** | provide **services of the OS** (e.g. daemons for printing, logging, networking) |
| **Operating system core = kernel** | contains **all OS components that are not implemented as system processes** |
| **Hardware** | CPU, memory, devices |

> [!definition] Kernel
> The operating system **core (kernel)** contains all components of the operating system that are **not implemented as system processes**. Kernel architectures (monolithic, micro, hybrid) follow in [[OS 02 Classifications, Kernels and Booting|OS 02]].

^def-kernel

> [!definition] System software
> **System software** controls the operation of a computer, assists users and their applications in making use of the hardware, and controls the use and allocation of the available hardware resources. **Operating systems are part of the system software.**

^def-system-software

> [!question] How it's asked
> Sheet 1, ex. 1: *"The diagram shows the basic structure of an operating system. Fill in the lines the names of the components marked by the arrows."* → user processes, system processes, kernel (operating system core), hardware.

### Core functionalities of an OS (the topics of the whole course)
| Functionality | Slide set |
|---|---|
| Memory management | 5 |
| File systems | 6 |
| System calls to manage access to the hardware | 7 |
| Process management | 7 |
| Scheduling | 8 |
| Interprocess communication and synchronisation of processes | 9 |

## 4. Generations of computer systems and operating systems
The hardware got faster, smaller and cheaper, and each step made a new OS concept possible or necessary.

| Gen. | Period | Technological progress | Key OS idea to remember |
|---|---|---|---|
| **0** | until 1940 | (electro-)mechanical calculating machines | no OS |
| **1** | 1940–1955 | electron tubes, relays, jack panels (patch bays) | no OS, no programming languages |
| **2** | 1955–1965 | transistors, **batch processing** | batch OSs, **spooling**, singletasking |
| **3** | 1965–1980 | integrated circuits, **time-sharing** | **multitasking**, time-sharing, memory protection, swapping, scheduling, file systems for shared access |
| **4** | 1980–2000 | very large-scale integration, microprocessors, PCs/workstations | **intuitive user interfaces** for users who know nothing about the hardware |
| **5** | 2000–2022 | distributed systems, "the network is the computer", **virtualization** | cluster / cloud / grid / P2P, multicore, open source, mobile |
| **6** | 2022–? | generative AI, LLMs, AI accelerators, AI agents | new demands on scheduling, memory management, energy efficiency, security, privacy |

> [!tip] Memory hook
> **0** mechanics → **1** tubes, no OS → **2** transistors + **batch** → **3** ICs + **time-sharing** → **4** PCs + **GUIs** → **5** **network/virtualisation** → **6** **AI**.

## 5. The generations in detail

### 5.1 First generation (1940–1955)
- Built during World War II (**Konrad Zuse**, **John von Neumann**).
- A **universal computer** must satisfy three requirements:
  1. **stored program**,
  2. **conditional jump** (GOTO),
  3. **separation of memory and CPU**.
- Machines with sometimes more than 10,000 tubes or relays: **slow and error-prone**.
- **No operating systems and no programming languages.** Programs were implemented as **circuits in patch bays**. The user/programmer starts **one program that directly accesses the hardware**.
- Examples: **Zuse Z3 (1941)**, the world's first working programmable digital computer (relays, binary system); **ENIAC (1944)**, the first electronic general-purpose computer (electron tubes, still decimal).

### 5.2 Second generation (1955–1965): batch processing
- Early 1950s: **punch cards** replace the patch bays. Mid-1950s: **transistors** make computers more reliable.
- Workflow: the programmer wrote FORTRAN/COBOL on form sheets → coders punched them into cards → an **operator** (administrator) scheduled the jobs, loaded the cards, loaded the compiler from tape and handed back the printout. This was **inefficient**, so later the jobs were collected on magnetic tape and processed together in the machine room.

> [!definition] Batch processing
> **Objective:** **maximise CPU utilisation.**
> Each program must be provided **completely, with all input data**, before its execution may begin. Batch processing is well suited for **routine tasks**. It is **non-interactive**: a started process runs without any user interaction until it terminates or an error occurs.

^def-batch-processing

- Why it speeds things up: **acceleration through automation**, because no time is wasted when changing users or jobs.
- **Drawback:** the CPU is still not used optimally. **During input/output operations the CPU is idle.**
- Still in use today: **batch files and shell scripts**, and compute-intensive non-interactive jobs in distributed systems ("number crunching").
- Early batch OSs were **singletasking**: only one program at a time; the second can start only after the first has finished.
- OS examples: Atlas Supervisor, GM-NAA I/O, IBSYS.

> [!definition] Spooling
> **Spooling removes I/O workload from the CPU by using additional hardware.** I/O is carried out **concurrently with the processing of other jobs**.
> Historically: front-end/back-end computers read cards to tape and printed from tape, because tape is much faster than cards or printers. Today: I/O processors with **DMA** write data directly into main memory. Spooling is still used, e.g. for **printing** (print spooler).

^def-spooling

**Punch cards:** each card is usually one line of **80 characters** (that's where the 80-character line limit in e-mails and text files comes from). There are **12 hole positions** per column: digits use **one hole** in the matching row, letters and special characters use **several holes** in the column. (You encode a string on a punch card in [[OS 03 Computer Architecture, IO and Storage|OS 03]], sheet 3.)

### 5.3 Third generation (1965–1980): multitasking and time-sharing
- Early 1960s: **integrated circuits** → more powerful, smaller, cheaper computers.
- 1960s: batch systems improved to run **several jobs in the same period of time** → **multitasking**. First simple memory management with **fixed partitions** (→ [[OS 05 Memory Management|OS 05]]).
- Early 1970s: microprocessors (Intel 4004, 1971). 1970s: **time-sharing** (interactive mode): one central computer, many terminals; each user gets a user process when logging in.
- Mid-to-late 1970s: home computers / PCs (Apple II 1977, IBM PC 1981 with Intel 80x86).
- Also: ARPANET (first decentralised network), terminal networks, proprietary networks (DECnet).
- OS examples: CTSS, OS/360, Multics, **Unics → Unix**, CP/M, VMS.

> [!definition] Time-sharing
> Several users work with one computer **simultaneously and competitively** by sharing the CPU's computing time.
> **Objective:** a **fair distribution of the computing time** among the users. The computing time is distributed using **time slices**, according to different strategies. Several users can work interactively via terminals → **multi-user operation**.

^def-time-sharing

> [!definition] Multitasking
> The **quasi-parallel execution of programs/processes** is called **multitasking**.
> **Objective:** **minimising the response time.**

^def-multitasking

Time-sharing made four new concepts necessary. Each gets its own slide set later:

> [!definition] Memory protection (→ OS 05)
> The memory is **split** and running programs are **separated from each other**. **Purpose:** a bug or crash of one program does not affect the stability of other programs or of the whole system.

^def-memory-protection-os-05

> [!definition] File systems for quasi-simultaneous access (→ OS 06)
> File systems that allow several users/processes to access files **quasi-simultaneously**.

^def-file-systems-for-quasi-simultaneous-acce

> [!definition] Swapping (→ OS 05/07)
> The process of **storing and removing data to/from main memory from/into background memory** (HDDs/SSDs).

^def-swapping-os-05-07

> [!definition] Scheduling (→ OS 08)
> The **automatic creation of an execution plan (schedule)**, which is used to **allocate time-limited resources to users or their processes**.

^def-scheduling-os-08

### 5.4 Fourth generation (1980–2000)
- Highly integrated circuits with **exponentially growing integration density**: CPUs get more powerful and cheaper, main memory grows; high computing power at every workplace. Workstations standard in professional use, home computers and PCs popular.
- **Main objective of OSs:** **intuitive user interfaces** for users who don't want to know anything about the hardware.
- Networks with **open standards** (Ethernet, Token Ring, WLAN).
- OS examples: MS-DOS, MacOS 1–9, AmigaOS, Windows, MINIX, OS/2, FreeBSD, **Linux**, BeOS.

### 5.5 Fifth generation (2000–2022)
- "**The network is the computer**": distributed systems → cluster, cloud, grid, P2P computing.
- **Multicore processors** and parallel applications. **Virtualization** (VMware, Xen, KVM, Docker).
- Free/open-source software (Linux, Android, BSD); mobile systems everywhere; web services (REST, SOAP, JSON); resources **on demand**; "personal computing vs. parental computing" (e.g. iOS, where the vendor decides).
- OS examples: Windows XP–11, macOS, Android, iOS, Chrome OS, modern Linux distributions.

### 5.6 Sixth generation (2022–?)
- Public release of **ChatGPT (2022)** made generative AI directly accessible → transformation of many fields.
- Keywords: AI, additional compute resources (**GPUs, TPUs, NPUs**), very large distributed systems for training, **natural language as a new user interface**, new requirements for **scheduling, memory management, energy efficiency, security and privacy**.
- Maybe a 7th generation: quantum computers.

> [!warning] Common mistakes
> - **Batch processing** aims to maximise **CPU utilisation**. **Time-sharing** aims at **fair distribution** of computing time. **Multitasking** aims at **minimal response time**. Don't swap these three objectives; they are the classic 1-point questions.
> - Batch processing is **non-interactive** (sheet 1 has exactly this tick box).
> - **Spooling** = **additional hardware** takes I/O off the CPU. It is not "a queue of print jobs" alone.

---

## ✍️ Practice (exercise sheet 1, answers hidden)
Answer out loud or on paper first, then open.

> [!question]- 1. Fill in the structure diagram of an OS (top to bottom).
> User processes → system processes → operating system core (kernel) → hardware.

> [!question]- 2. Describe the objective of batch processing.
> To **maximise the CPU utilisation**.

> [!question]- 3. Why does batch processing speed things up when several tasks are executed?
> Because of the **automation**: no time is wasted when changing users.

> [!question]- 4. Which precondition must be met before a batch task can start?
> Each program must be provided **completely (with all input data!)** before execution begins.

> [!question]- 5. For which tasks is batch processing well suited?
> For **routine tasks**.

> [!question]- 6. Batch processing is always… interactive / non-interactive?
> **Non-interactive.**

> [!question]- 7. Name an application of batch mode that is still popular today.
> **Batch files, shell scripts**, …

> [!question]- 8. Describe what spooling is.
> Spooling **removes I/O workload from the CPU by using additional hardware**.

> [!question]- 9. Describe the objective of time-sharing.
> A **fair distribution of the computing time** among the users.

> [!question]- 10. How does time-sharing distribute the computing time among the processes?
> By using **time slices**.

> [!question]- 11. What is the quasi-parallel execution of programs called, and what is its objective?
> **Multitasking.** Objective: **minimising the response time**.

> [!question]- 12. Describe what scheduling is.
> The **automatic creation of an execution plan (schedule)**, used to allocate time-limited resources to users or their processes.

> [!question]- 13. Describe what swapping is.
> Storing and removing data **to/from main memory from/into background memory** (HDDs/SSDs).

> [!question]- 14. How does memory protection work, and what is its purpose?
> The memory is **split** and running programs are **separated** from each other. Purpose: a bug or crash of one program does not affect other programs or the stability of the whole system.

> [!question]- 15. Shell (sheet 1, ex. 4): create `~/BTS`, then an empty file `File1.txt` in it without an editor.
> ```bash
> mkdir ~/BTS
> cd ~/BTS && touch File1.txt
> ```

> [!question]- 16. Check the size of `File1.txt`, then set its modification time to your birth date.
> ```bash
> ls -lh File1.txt
> touch -t YYYYMMDDhhmm File1.txt   # e.g. touch -t 200301151200 File1.txt
> ```

> [!question]- 17. Create `File2.txt` with more than one line of text, without an editor, and print its first line.
> ```bash
> echo -e "Line1\nLine2" > File2.txt
> head -n 1 File2.txt
> ```

> [!question]- 18. Append `File2.txt` to `File1.txt`.
> ```bash
> cat File2.txt >> File1.txt     # >> appends, > would overwrite
> ```

> [!question]- 19. Create `~/BTS_new_semester`, copy both files into it, then delete `~/BTS`.
> ```bash
> mkdir ~/BTS_new_semester
> cp ~/BTS/* ~/BTS_new_semester
> rm -rf ~/BTS
> ```

## ✅ Can I…?
- [ ] say to which two branches of computer science OSs belong
- [ ] draw the 4-layer OS structure and define **kernel** and **system software**
- [ ] list the 7 generations with their period and **one key idea** each
- [ ] state the **three requirements of a universal computer**
- [ ] define **batch processing, spooling, time-sharing, multitasking** with their **objectives**
- [ ] define **memory protection, swapping, scheduling** and say which slide set covers each
- [ ] do sheet 1 ex. 4 in a shell without help (`mkdir`, `touch`, `ls -lh`, `echo -e`, `head`, `>>`, `cp`, `rm -rf`)

## 🔗 Sources
Slides: [bts_WS2627_slideset_01_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_01_en.pdf) · Sheet 1 + solution: `WS2627/OpSys/Ex/` · Next: [[OS 02 Classifications, Kernels and Booting]] · Shell commands collected: [[OS Shell Reference]] · Plan: [[00 OpSys Plan]]
