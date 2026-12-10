---
title: Fundamentals and Generations (explained from zero)
aliases:
  - OS 01 Clueless
course: Operating Systems
code: OS 01
type: clueless
companion-to: "[[OS 01 Fundamentals and Generations]]"
assumes: nothing (first note of the course)
up: "[[00 OpSys Plan]]"
prev:
next: "[[OS 02 Classifications, Kernels and Booting - Clueless]]"
tags:
  - os
  - clueless
---

# OS 01 — Fundamentals and Generations, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 01 Fundamentals and Generations]] · **Assumes:** nothing at all. This is where the Operating Systems course starts.
> 1. Read **[[#0. Before you start what's inside a computer|§0]]** first: the basic parts of a computer and what "software", "program" and "process" mean.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Next: [[OS 02 Classifications, Kernels and Booting - Clueless]]

---

## 0. Before you start: what's inside a computer

### 0.1 Hardware: the physical parts
- **CPU** (*central processing unit*, the **processor**): the "brain" that carries out instructions, one after another, extremely fast.
- **Main memory** (RAM): fast working storage for whatever the CPU is working on **right now**. It **forgets** everything when the power goes off.
- **Background memory / storage**: hard disks (**HDDs**) and solid-state drives (**SSDs**): slower, but they **keep** data without power.
- **Devices** (also **peripherals**, **I/O devices**): keyboard, mouse, screen, printer, network card. **I/O** = *input/output*: data coming in (keyboard) or going out (printer, screen).
- **Bus**: the wiring that connects all these parts so data can travel between them.

### 0.2 Software: programs and processes
- **Software** = programs; **hardware** = the physical machine.
- A **program** is a list of instructions (a browser, an editor, a game). When a program is **running**, it's called a **process** (a "job" in older language). Ten open browser tabs can mean several processes.
- **Interactive** = you work with the program while it runs (typing, clicking). **Non-interactive** = it runs on its own from start to finish.

### 0.3 So what's an operating system?
- An **operating system (OS)** is the special software that **manages the computer** for all other programs: Windows, macOS, Linux, Android, iOS.
- **Picture a hotel manager:** guests (programs) want rooms (memory), the restaurant (the CPU's time), the laundry (the printer). The manager decides who gets what and when, keeps guests from barging into each other's rooms, and hides the boring details ("which washing machine?") from them.
- Without an OS, every program would have to control the hardware itself, and two programs at once would constantly collide.

### 0.4 How to read the original's boxes

| You see | Read it as |
|---|---|
| `[!definition]` box | a definition to learn word for word (the OS exam asks for them) |
| `[!example]-` / `[!question]-` box | folded example / practice question: click to open |
| `[!warning]` box | a common trap |
| `[!tip]` box | a memory aid |
| the lines between `---` at the very top | file info: **course**, **lecture** number, **source** = the professor's slide set, **sheet** = the exercise sheet |
| `→ OS 05` | "explained in detail in note OS 05" |
| text in `code font` / grey code blocks | commands typed into a computer (§ Practice) |

---

## The two opening boxes, decoded
- **Big picture:** the OS is **system software** ([[#3. Basic structure of an operating system|§3]]) sitting **between the hardware and the programs**. This first lecture answers: where OSs belong in computer science ([[#2. Where operating systems belong in computer science|§2]]), how an OS is built ([[#3. Basic structure of an operating system|§3]]), and how OSs grew up together with the hardware, in "generations" 0 to 6 ([[#4. Generations the hardware and OS timeline|§4–5]]). The history matters because each generation **invented one key idea** that the rest of the course explains: batch processing, spooling, multitasking, time-sharing, memory protection, swapping, scheduling.
- **Exam focus:** exercise sheet 1 asks you to describe those seven ideas in one or two sentences each ([[#5. The generations in detail|§5]]); the 4-layer structure diagram can appear as a fill-in figure ([[#3. Basic structure of an operating system|§3]]); past exams have a "Basics" task (about 6 points) of short definitions. **Don't** memorise the lists of historical machines; learn **which generation brought which idea** (the table in [[#4. Generations the hardware and OS timeline|§4]]).

---

## 1. Organisation, decoded
- The lecturer is **Prof. Dr. Christian Baun**. His website has the slides (English and German), the exercise sheets, **sample solutions** (model answers) and **old exams with solutions**, all without a password.
- Learn from the **English slides**, so you know the exact technical words the exam uses.
- His two textbooks follow the slides and are free via the library of **FRA-UAS** (Frankfurt University of Applied Sciences).
- Goals of the course: understand the **core jobs** of an OS and the main **hardware parts**, and gain basic skills in **Linux** (an operating system) and **shell scripting** (writing little command programs for the text-based **shell**, see Practice). **The shell tasks are part of the exam.**

---

## 2. Where operating systems belong in computer science
- Computer science is often divided into four branches:
  - **theoretical** (mathematics of computing: what can be computed at all),
  - **practical** (algorithms, programming, software),
  - **technical** (hardware: processors, memory, circuits),
  - **applied** (using computers in other fields: medicine, business…).
- **OSs belong to practical and technical computer science.** Practical because an OS is **software** (algorithms, data structures, programming); technical because it's **tightly bound to the hardware** it controls (processor, memory, buses, devices).

---

## 3. Basic structure of an operating system
Four layers, from top to bottom:

| Layer | Plain meaning | Example |
|---|---|---|
| **User processes** | the programs **you** run to do your work | browser, text editor, a **compiler** (a program that translates program text into machine instructions) |
| **System processes** | programs that belong to the **OS** and provide its **services** in the background | **daemons** (background helpers, Unix's name for them): the printing service, the logging service (which records events), the networking service |
| **Kernel** (OS core) | the **heart of the OS**: **everything of the OS that is not a system process** | the parts that control memory, the CPU, devices |
| **Hardware** | the physical machine | CPU, memory, devices |

- **Kernel**, as the definition box says: the OS core contains **all OS components that are not implemented as system processes**. (Different ways of building kernels, "monolithic, micro, hybrid", come in OS 02.)
- **System software**: software that **runs the computer itself**: it controls its operation, helps users and their programs use the hardware, and decides **who gets which hardware resources**. The OS is part of the system software. (The opposite: **application software**, like a game or a word processor, which does the user's actual tasks.)
- **The "How it's asked" box:** exercise sheet 1 shows the layer diagram with arrows and empty lines; you fill in user processes, system processes, kernel, hardware.

**The core jobs of an OS**, each the topic of a later lecture:

| Job | Plain meaning | Note |
|---|---|---|
| **Memory management** | deciding which program gets which part of main memory | OS 05 |
| **File systems** | organising data on disks into files and folders | OS 06 |
| **System calls** | the official "request desk" through which programs ask the OS to use hardware | OS 07 |
| **Process management** | starting, pausing, stopping running programs | OS 07 |
| **Scheduling** | deciding which process gets the CPU next | OS 08 |
| **Interprocess communication and synchronisation** | letting processes exchange data and coordinate without chaos | OS 09 |

---

## 4. Generations: the hardware and OS timeline
Each time hardware got faster, smaller and cheaper, a new OS idea became possible or necessary. The technologies in the table, explained:
- **(Electro-)mechanical calculators**: gears and levers, later with electric motors.
- **Electron tubes** (vacuum tubes): glass bulbs that act as **electronic switches**. Big, hot, they burn out like light bulbs.
- **Relays**: switches flipped by an electromagnet, with a click.
- **Jack panels / patch bays**: boards full of sockets; the "program" was made by **plugging cables** between sockets, like an old telephone switchboard.
- **Transistors**: tiny, reliable electronic switches that replaced tubes.
- **Integrated circuits (ICs)**: many transistors on one small **chip**. **Very large-scale integration (VLSI)**: millions to billions per chip.
- **Microprocessor**: a whole CPU on one chip. **PC** = personal computer; **workstation** = a powerful desktop computer for professionals.
- **Distributed systems**: many computers working together over a network. **Virtualization**: running simulated computers inside a real one (OS 10).
- **Generative AI / LLMs** (*large language models*, like ChatGPT); **AI accelerators** = special chips for AI; **AI agents** = AI programs that carry out tasks on their own.

The table's key ideas (from the memory hook): **0** mechanics, no OS → **1** tubes, still no OS → **2** transistors + **batch processing** → **3** integrated circuits + **time-sharing** → **4** PCs + **easy user interfaces** → **5** networks and **virtualization** → **6** **AI**.

---

## 5. The generations in detail

### 5.1 First generation (1940–1955)
- Built during World War II by people like **Konrad Zuse** (German engineer) and **John von Neumann** (mathematician).
- A **universal computer** (one that can compute anything computable, given the right program) needs three things:
  1. **stored program**: the program is kept **in memory**, like data, so you change it by loading a new one, not by rewiring;
  2. **conditional jump** (GOTO): the ability to **decide**: "if this result is negative, continue at instruction 50 instead of the next one";
  3. **separation of memory and CPU**: the store and the calculator are separate parts.
- Machines with over 10 000 tubes or relays: **slow and error-prone** (parts failed constantly).
- **No OS, no programming languages.** Programs were **wired** on patch bays; one person started **one** program that controlled the hardware **directly**.
- **Zuse Z3** (1941): the first working programmable digital computer; relays; already **binary** (0s and 1s). **ENIAC** (1944): the first electronic general-purpose computer; tubes; still calculated in **decimal** (0–9).

### 5.2 Second generation (1955–1965): batch processing
- **Punch cards** replaced patch bays: cardboard cards where the **position of punched holes** encodes characters. **Transistors** made computers reliable.
- **The workflow:** a programmer wrote a program in **FORTRAN** or **COBOL** (early programming languages, for science and business) on paper forms → typists ("coders") punched it into cards → an **operator** (the person running the machine room) queued the jobs, loaded the cards, loaded the compiler from **magnetic tape**, and handed back the printed results. Slow, so later many jobs were collected on tape and processed together.

**Batch processing**, decoded:
- **Objective:** **keep the CPU as busy as possible** ("maximise CPU utilisation"). The expensive CPU shouldn't sit around while humans change cards.
- **Precondition:** each program must be **handed in completely, with all its input data**, before it starts. Nobody can type anything in later.
- It's **non-interactive**: once started, a job runs without any human involvement until it finishes or crashes.
- Good for **routine tasks** (payroll every month).
- **Why it's faster:** **automation**: no time is lost switching between users and jobs.
- **Drawback:** while a job waits for **input/output** (reading cards, printing), the CPU **sits idle**.
- **Still used:** **batch files and shell scripts** (lists of commands run one after another), and long calculations on big computer clusters ("**number crunching**").
- Early batch systems were **singletasking**: one program at a time; the next starts only when the previous one has finished.
- Examples of batch OSs: Atlas Supervisor, GM-NAA I/O, IBSYS.

**Spooling**, decoded:
- **Spooling takes input/output work away from the CPU by using additional hardware.** The I/O then happens **at the same time** as the CPU works on other jobs. (The name is often read as *Simultaneous Peripheral Operations On-Line*.)
- **Back then:** separate small computers copied card decks onto tape and printed from tape, because the main computer could read tape far faster than cards.
- **Today:** helper chips use **DMA** (*Direct Memory Access*: devices copy data straight into main memory without the CPU doing the copying; OS 03). Everyday example: the **print spooler**: you click "print", the document goes into a waiting area, and you keep working while it prints.

**Punch cards:** one card = one line of **80 characters** (that's why old text files and emails stick to 80 characters per line). Each column has **12 hole positions**: a digit = **one** hole in its row; letters and symbols = **several** holes in the same column. (You'll encode a word on a punch card in OS 03.)

### 5.3 Third generation (1965–1980): multitasking and time-sharing
- **Integrated circuits** made computers more powerful, smaller and cheaper.
- 1960s: batch systems learned to keep **several jobs in progress in the same period** → **multitasking**. The first memory management split memory into **fixed partitions** (fixed-size pieces, one job per piece; OS 05).
- Early 1970s: **microprocessors** (Intel 4004, 1971).
- 1970s: **time-sharing**: one central computer and many **terminals** (a screen and keyboard with no computing power of their own, connected to the central computer). Each user who logs in gets their own user process.
- Late 1970s: home computers and PCs (Apple II 1977, IBM PC 1981 with an Intel 80x86 processor). Also the **ARPANET** (the first big decentralised network, ancestor of the Internet) and company networks like **DECnet**.
- OS examples: CTSS, OS/360, Multics, **Unix** (first called Unics; the ancestor of Linux and macOS), CP/M, VMS.

**The six definitions of this generation:**
- **Time-sharing:** several users use one computer **at the same time and competing** for it, by **sharing the CPU's time**. **Objective: fair distribution of computing time.** The CPU time is cut into **time slices** (short turns of a few milliseconds), handed out by some strategy. Users work **interactively** at terminals → **multi-user operation**.
- **Multitasking:** the **quasi-parallel** execution of programs. "Quasi" = "as if": the CPU switches between programs so quickly that they **seem** to run at once, like a juggler who only ever touches one ball at a time but keeps all of them in the air. **Objective: the shortest possible response time** (the computer reacts quickly to you).
- **Memory protection** (OS 05): memory is **divided** and running programs are **walled off** from each other. **Purpose:** a bug or crash in one program can't damage other programs or the whole system.
- **File systems for quasi-simultaneous access** (OS 06): several users/processes can use files **seemingly at the same time** without corrupting them.
- **Swapping** (OS 05/07): moving data **out of main memory onto disk** (to free space) and **back in** when needed.
- **Scheduling** (OS 08): **automatically making a timetable** (the **schedule**) that hands out limited resources (above all CPU time) to users or their processes.

### 5.4 Fourth generation (1980–2000)
- Chips with **exponentially growing integration density** (the number of transistors per chip doubled again and again): faster, cheaper CPUs, more memory, computing power on every desk. Workstations at work, home computers and PCs at home.
- **Main goal of OSs: intuitive user interfaces** (windows, icons, a mouse: a **GUI**, *graphical user interface*) for people who **don't want to know anything about the hardware**.
- Networks with **open standards** (anyone may build compatible devices): Ethernet, Token Ring, WLAN.
- OS examples: MS-DOS, classic MacOS, AmigaOS, Windows, MINIX, OS/2, FreeBSD, **Linux**, BeOS.

### 5.5 Fifth generation (2000–2022)
- "**The network is the computer**": computing happens across many networked machines: **clusters** (many computers in one room acting as one), **cloud** (renting computing power over the Internet), **grid** (computers of many organisations pooled), **P2P** (peer-to-peer: equal computers sharing directly).
- **Multicore processors**: several CPU **cores** (complete processors) on one chip, so programs can really run in parallel.
- **Virtualization**: VMware, Xen, KVM, Docker (OS 10).
- **Open-source software** (program code anyone may read and change): Linux, Android, BSD. Mobile devices everywhere. **Web services** (programs offering functions over the web, using formats like **REST**, **SOAP**, **JSON**). Resources **on demand** (rent exactly what you need, when you need it).
- "**Personal vs. parental computing**": on some systems (e.g. iOS) the **vendor** decides what you may install, like a parent, instead of you.
- OS examples: Windows XP to 11, macOS, Android, iOS, Chrome OS, modern Linux.

### 5.6 Sixth generation (2022 onwards)
- The public launch of **ChatGPT** (2022) made generative AI available to everyone.
- New hardware: **GPUs** (graphics processors, great at many simple calculations at once), **TPUs** (Google's tensor processing units for AI), **NPUs** (neural processing units, AI chips in phones and laptops); huge distributed systems for **training** AI models.
- **Natural language** (plain speech) becomes a new user interface.
- New demands on the OS: scheduling (who gets the AI chips), memory management, **energy efficiency**, security, privacy. A possible 7th generation: **quantum computers**.

**The common mistakes, explained:** each of the three ideas has its **own objective**. Learn them as a trio:

| Idea | Objective |
|---|---|
| Batch processing | maximise **CPU utilisation** |
| Time-sharing | **fair** distribution of computing time |
| Multitasking | **minimal response time** |

Also: batch processing is **non-interactive**; spooling = **additional hardware** taking I/O off the CPU (not just "a queue of print jobs").

---

## ✍️ The practice questions, decoded
**Questions 1–14** are the definitions above: 1 → [[#3. Basic structure of an operating system|§3]] · 2–7 → batch processing in [[#5.2 Second generation (1955–1965) batch processing|§5.2]] · 8 → spooling in [[#5.2 Second generation (1955–1965) batch processing|§5.2]] · 9–14 → [[#5.3 Third generation (1965–1980) multitasking and time-sharing|§5.3]].

**Questions 15–19: the shell tasks.** The **shell** is a program where you **type commands** instead of clicking (on Linux usually "bash"). The commands, explained:
- **15.** `mkdir ~/BTS` = **m**a**k**e a **dir**ectory (folder) named BTS in your **home folder** (`~` is short for your personal home folder). `cd ~/BTS && touch File1.txt` = **c**hange **d**irectory into it, **and then** (`&&` = "only if the first command worked") `touch` creates an **empty file** File1.txt.
- **16.** `ls -lh File1.txt` = **l**i**s**t the file with **l**ong details (size, date, permissions), sizes in **h**uman-readable units (K, M, G). `touch -t YYYYMMDDhhmm File1.txt` = set the file's "last modified" time to a given moment: year, month, day, hour, minute (e.g. `200301151200` = 15 Jan 2003, 12:00).
- **17.** `echo -e "Line1\nLine2" > File2.txt` = `echo` prints text; `\n` means "new line" (`-e` tells echo to understand such codes); `>` sends the output **into a file** instead of the screen (creating or **overwriting** it). `head -n 1 File2.txt` = show the first **1** line of the file.
- **18.** `cat File2.txt >> File1.txt` = `cat` prints a file's content; `>>` **appends** it to the end of File1.txt. (A single `>` would **overwrite** File1.txt instead.)
- **19.** `cp ~/BTS/* ~/BTS_new_semester` = **c**o**p**y all files (`*` = "everything") from BTS into the new folder. `rm -rf ~/BTS` = **r**e**m**ove the folder **r**ecursively (with everything inside) and **f**orce it without asking. Careful: there's no recycle bin.

## ✅ The "Can I…?" list, decoded
Two branches → [[#2. Where operating systems belong in computer science|§2]] · 4 layers, kernel, system software → [[#3. Basic structure of an operating system|§3]] · generations and key ideas → [[#4. Generations the hardware and OS timeline|§4]] · universal computer → [[#5.1 First generation (1940–1955)|§5.1]] · batch, spooling, time-sharing, multitasking with objectives → [[#5.2 Second generation (1955–1965) batch processing|§5.2–5.3]] · memory protection, swapping, scheduling → [[#5.3 Third generation (1965–1980) multitasking and time-sharing|§5.3]] · shell tasks → Practice 15–19.

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Application software | programs doing the user's tasks (games, editors) |
| Background memory | HDDs/SSDs: slow, permanent storage |
| Batch processing | running complete jobs one after another without interaction; goal: CPU utilisation |
| Bus | wiring connecting the computer's parts |
| Cluster / cloud / grid / P2P | many computers in one room / rented over the Internet / pooled across organisations / equals sharing directly |
| COBOL, FORTRAN | early programming languages |
| Compiler | translates program text into machine instructions |
| Conditional jump (GOTO) | "if …, continue somewhere else" |
| CPU | the processor: carries out instructions |
| Daemon | a background system process (Unix) |
| DMA | Direct Memory Access: devices copy data to memory without the CPU |
| Electron tube, relay, transistor | early switches: glass bulb / electromagnet / tiny electronic part |
| Generation | era of computer and OS technology |
| GPU, TPU, NPU | graphics / tensor / neural processing unit (AI chips) |
| GUI | graphical user interface |
| HDD / SSD | hard disk drive / solid-state drive |
| I/O | input/output |
| Integrated circuit (IC), VLSI | chip with many transistors / with very many |
| Interactive / non-interactive | you work with it while it runs / it runs on its own |
| Kernel | OS core: all OS parts that aren't system processes |
| LLM | large language model (like ChatGPT) |
| Main memory (RAM) | fast working storage, forgets without power |
| Memory protection | walling programs off from each other in memory |
| Microprocessor | a whole CPU on one chip |
| Multicore | several processor cores on one chip |
| Multitasking | quasi-parallel execution; goal: minimal response time |
| Open source | program code anyone may read and change |
| Operating system | software managing the computer for all programs |
| Operator | person running an old machine room |
| Patch bay (jack panel) | socket board "programmed" with plug cables |
| Process | a running program |
| Punch card | card storing one 80-character line as holes |
| Quasi-parallel | taking turns so fast it looks simultaneous |
| Response time | how quickly the computer reacts |
| Scheduling / schedule | making a timetable for resources / the timetable |
| Shell / shell script | text command window / a file of shell commands |
| Singletasking | one program at a time |
| Spooling | extra hardware does I/O while the CPU keeps working |
| Swapping | moving memory contents to disk and back |
| System process | OS service running in the background |
| System software | software that runs the computer itself (incl. the OS) |
| Terminal | screen + keyboard connected to a central computer |
| Time slice | a short turn of CPU time |
| Time-sharing | many users sharing one computer's CPU time; goal: fairness |
| Universal computer | can compute anything, given the right program |
| Virtualization | simulated computers inside a real one |
| Workstation | powerful professional desktop computer |

---
➡️ Now open [[OS 01 Fundamentals and Generations]] and read it from the top. Next companion: [[OS 02 Classifications, Kernels and Booting - Clueless]]
