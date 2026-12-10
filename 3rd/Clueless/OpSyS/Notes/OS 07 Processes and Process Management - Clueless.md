---
title: Processes and Process Management (explained from zero)
aliases:
  - OS 07 Clueless
course: Operating Systems
code: OS 07
type: clueless
companion-to: "[[OS 07 Processes and Process Management]]"
assumes: OS 01–06, original and Clueless versions
up: "[[00 OpSys Plan]]"
prev: "[[OS 06 File Systems - Clueless]]"
next: "[[OS 08 Scheduling - Clueless]]"
tags:
  - os
  - clueless
---

# OS 07 — Processes and Process Management, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 07 Processes and Process Management]] · **Assumes you know:** OS 01–06 (processes, kernel/user mode, registers and the stack pointer from OS 03, virtual memory and page tables from OS 05, PID and init from OS 02, signals, the shell).
> 1. Read **[[#0. A tiny bit of C|§0]]** first: a mini-introduction to the C language (variables, functions, pointers), because the lecture's examples are written in C.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[OS 06 File Systems - Clueless]] · Next: [[OS 08 Scheduling - Clueless]]

---

## 0. A tiny bit of C

### 0.1 Variables and types
- A **variable** is a named box in memory that holds a value. `int sum = 0;` = "make a box called `sum` for a whole number (**int**eger) and put 0 in it". The `;` ends each statement.
- `int i;` makes the box **without** putting a value in (**uninitialized**).
- `const int MAX = 100;` = a **constant**: a box whose value can never change.

### 0.2 Functions and where variables live
- A **function** is a named piece of code you can **call** (run); it may take **parameters** (inputs) and gives back a **return value**. `void f(int p) { … }` = a function `f` with one parameter `p`, returning nothing (`void`).
- **When a function finishes**, the program must know where to continue: that spot is the **return address**.
- **Global** variable = declared **outside** all functions: exists for the program's whole life, usable everywhere.
- **Local** variable = declared **inside** a function: exists only **while that function runs**.
- **Local static** variable (`static int c = 5;` inside a function) = local in visibility, but it **keeps its value** between calls (it isn't thrown away when the function ends).

### 0.3 Pointers and dynamic memory
- A **pointer** is a variable that holds a **memory address** (where something else is stored). `int *a` = "a is a pointer to an int".
- `malloc(40)` (*memory allocate*) asks the system for **40 bytes** of memory **while the program runs**, and returns their address. `free(a)` gives them back.
- `printf("…")` prints text.

### 0.4 The stack: last in, first out
- A **stack** is like a pile of plates: you put new plates **on top** and take them **from the top**. **LIFO** = *last in, first out*.
- Programs use a stack area in memory to remember, for every function call in progress, its parameters, local variables and the return address. A finished call's "plate" is removed.

---

## The two opening boxes, decoded
- **Big picture:** a **process** = a **program that's running**: its code **plus its context** (everything describing its current situation). The context has three parts: the **user context** (its virtual memory), the **hardware context** (the CPU registers' contents) and the **system context** (what the OS knows about it). The OS keeps a **process table** with one **PCB** (*process control block*) per process; when switching processes, the registers are saved into and restored from the PCBs. Each process is always in some **state** (running, ready, blocked…); the state models grow from 2 to 7 states, and Linux splits "running" in two. In UNIX, new processes come **only** from **`fork()`** (which makes an identical copy); **`exec()`** **replaces** a process's program. A process's memory has a fixed **layout** (text, data, BSS, heap, memory mapping, stack, arguments). Programs reach the kernel only through **system calls**, switching from **user mode (ring 3)** to **kernel mode (ring 0)**, usually through a **library** (glibc).
- **Exam focus:** drawing the state models with transition names; which context isn't in the PCB and why; dispatcher vs. scheduler; zombies, orphans; fork's return values; the memory layout with C examples; the columns of `ps -eFw`; rings, system calls and the 11 steps of `read()`; and shell scripts.

---

## 1. Process and process context
- **Process** (Latin *procedere* = "to proceed") = **a program instance that is running**. A program on disk is a recipe; a process is someone **cooking** it right now. The same program can run as several processes at once (three open terminals = three processes).
- Processes are **dynamic** (they change constantly) and **sequential** (each does one step after another). In multitasking the CPU switches between them.

**The three contexts, with a picture: a chef interrupted mid-recipe**

| Context | Picture | What it is | In the PCB? |
|---|---|---|---|
| **User context** | the ingredients and half-finished dishes on the counter | the content of the process's **virtual memory** (OS 05) | **No**: it can be **gigabytes**, far too big to copy |
| **Hardware context** | what the chef holds in their hands and is thinking about this second | the **contents of the CPU registers** | **Yes** |
| **System context** | the note the restaurant manager keeps about this chef | the **OS's records** about the process | **Yes** |

### 1.1 The hardware context: registers saved at a switch
(Registers were introduced in [[OS 03 Computer Architecture, IO and Storage#5.4 Registers, cache and main memory|OS 03 §5.4]].)
- **Program counter**: where the **next instruction** is.
- **Stack pointer**: where the **top of the stack** currently is ([[#0.4 The stack last in, first out|§0.4]]). **Base pointer**: points to a fixed spot inside the current function's stack area.
- **Instruction register**: the instruction being executed.
- **Accumulator**: inputs and results of the ALU.
- **PTBR / PTLR**: where this process's **page table** starts and how long it is ([[OS 05 Memory Management#4.1 Address translation by the MMU|OS 05 §4.1]]). These must be swapped too, because each process has its own page table.

### 1.2 The system context (examples)
- The process's entry in the process table: its **PID**, its **state**, its **PPID** (*parent's* PID, [[#3. Creating and erasing processes|§3]]), its **priority**.
- **Identifiers** (which user it belongs to, so what it may access) and **quotas** (how much of a resource it may use).
- Its **runtime** so far, its **opened files**, the **devices** assigned to it.

### 1.3 Process table, PCB, process switch
- **Process table** = the OS's **list of all processes**, one entry per process = the **PCB** (*process control block*).
- **Process switch** from A to B: (1) **save** A's register contents into A's PCB; (2) **load** B's register contents from B's PCB. B then continues exactly where it was stopped, like the chef picking up their notes.

---

## 2. Process state models
- **Dispatcher** = the part of the OS that **carries out** state changes (actually moves a process from "ready" to "running", etc.).
- **Scheduler** = the part that **decides the order** (who runs next), with a scheduling algorithm (OS 08).
- Picture a doctor's waiting room: the **scheduler** decides who's next; the **dispatcher** is the nurse who actually calls them in.

### 2.1 Two states
- **running** (has the CPU) and **idle** (waits for it). Idle processes wait in a **queue**, sorted by **priority** or **waiting time**.
- **Linux priorities ("nice" values):** from **−20 (highest priority)** to **+19 (lowest)**; default **0**. Normal users may only make their processes **nicer** (0 to 19 = lower priority); only **root** (the administrator) may set negative values. ("Nice" because a high nice value means the process is being nice to others and lets them go first.)

**Why 2 states aren't enough:** the model assumes every waiting process **could run immediately**. In reality many are **blocked**: waiting for the disk, for another process, or for you to type. So "idle" is split into **ready** and **blocked**.

### 2.2 Three states

| State | Meaning | Waiting-room picture |
|---|---|---|
| **running** | has the CPU, its instructions are executing | with the doctor now |
| **ready** | could run **right now**; only waits for the CPU | in the waiting room, ready to go in |
| **blocked** | can't run until some **event** happens (data arrives, a message, a key press) | waiting for the lab results; no point calling them in yet |

**The transitions, named:**
- ready → running: **dispatch** (the dispatcher hands over the CPU);
- running → ready: **timeout** (its time slice is used up, OS 01);
- running → blocked: **wait for event**;
- blocked → ready: **event has occurred**.
- (blocked → running directly is impossible: a woken process first goes back to the waiting room.)

**How it's implemented:** each state is a **list (queue) of PCBs**. A state change = **move the PCB** from one list to another. There's **one blocked queue per event type** (one for "waiting for the disk", one for "waiting for the keyboard"…), so when an event happens the OS knows exactly whom to wake. There's **no list for "running"**: per CPU core only one process runs, so the OS just remembers which one.

### 2.3 Five states: + new, exit
- **new**: the PCB has been created, but the process **isn't in the ready queue yet**. **Why:** some systems **limit how many processes may compete at once**, to save memory and to control the degree of multitasking. New processes wait at the door.
- **exit**: the process has **finished or been ended**, but its **PCB still exists**: resources aren't released yet, or the **parent hasn't collected its return value** ([[#2.6 Linux/UNIX (simplified)|§2.6]], zombies).
- Transitions: creation → **add** → new → **enter** → ready … running → **exit** → exit → **retire** → gone.

### 2.4 Six states: + suspended
- When RAM is too small, parts of processes are **swapped out** to disk (OS 05). The OS picks **blocked** processes for that (they can't use their memory anyway), giving running and ready processes more room.
- **suspended** = swapped out. blocked → suspended (**suspend**); suspended → blocked or ready (**activate**).

### 2.5 Seven states
- When memory frees up, it's smarter to bring back a swapped-out process that **can actually run** (its event already happened) than one that's still waiting.
- The 6-state model can't tell these apart, so "suspended" is split into **blocked suspended** (swapped out **and** still waiting) and **ready suspended** (swapped out, but would be ready).
- The original's table lists all 14 arrows. The new ones: blocked suspended → ready suspended when the event happens while it's on disk; ready → ready suspended (**suspend**) if memory is badly needed; ready suspended → ready (**activate**); even running → ready suspended (**suspend**).

### 2.6 Linux/UNIX (simplified)
- **running** is split in two:
  - **user running**: running its own code in **user mode**;
  - **kernel running**: the kernel works **on its behalf** in kernel mode (during a **system call**, [[#5. User mode, kernel mode, system calls|§5]], or an **interrupt**, OS 03).
  - user → kernel: **system call** or **interrupt**; kernel → user: **return**; kernel → ready: **preempt** (the OS takes the CPU away); kernel → blocked: wait for event.
- **exit** is called **exit, zombie** here.

**Zombie process:** a process that has **finished** (system call **`exit`**) but whose **process-table entry stays** until its **parent** collects the **exit status** (its return code: a number saying whether it ended OK) with the system call **`wait`**. Until then, its **PID can't be reused**. Dead, but not yet buried: hence "zombie".

---

## 3. Creating and erasing processes

### 3.1 `fork()`
- **`fork()` is the only way to create a new process** on Linux/UNIX. The calling process gets an **identical copy** of itself, started as a new process.
- The caller is the **parent**, the copy the **child**. The child has the **same code** and even the **same program counter** (it continues from the same line); its **opened files and memory are copies**, independent from then on.
- **Picture:** a photocopier for running programs. Both copies continue from the same point. How does each know which one it is? By **fork's return value**:

| Return value | Meaning |
|---|---|
| **−1** (negative) | **error**: no room (memory or process table full); no child was made |
| **positive** | **you're the parent**; the number is the **child's PID** (so the parent can keep track of its child) |
| **0** | **you're the child** |

**The sheet's table, decoded:** parent PID 75 (its own parent is 72, user ID 18) forks a child that gets PID 198.
- Child: **PPID = 75** (its parent), **PID = 198**, **UID = 18** (same user), fork returned **0**.
- Parent: fork returned **198** (the child's PID).
- Right after the fork, parent and child differ only in **PID, PPID and their (copied) memory areas**.

- **vfork** = a fork that **doesn't copy the memory** (less work); fine if the child immediately calls exec (§3.2).
- **The independence demo:** after a fork, parent and child both print numbers in a loop. The output **interleaves** (the CPU switches between them), each has its **own** counter variable (separate memory), and the result differs every run (**not reproducible**). `taskset --cpu-list 1 …` forces the program onto one CPU core to watch the switching.
- **Process tree:** forks of forks form a family tree; `pstree` draws it.

**init and orphans:**
- **init** ([[OS 02 Classifications, Kernels and Booting#8. Booting the operating system|OS 02 §8]]) is the **first process, PID 1**: the **ancestor of all** processes.
- If a **parent dies before its child**, the child is an **orphan**; **init adopts it** → its **PPID becomes 1**. (That's why a demo sometimes prints "Child: PPID: 1".) Newer Linux versions also allow another chosen process (a "**subreaper**") to adopt orphans.
- If **no PIDs are free**, **no new process** can be created.

### 3.2 `exec()`
- **`exec()` replaces the program running in a process** by a different program. The new program **keeps the PID** of the old one. Picture an actor changing costume and role mid-play, but keeping the same name on the cast list.
- To start a **new** program **and keep the original**, first **fork**, then **exec in the child**. Exec alone means the caller is **gone** (replaced).
- **How a shell runs a command** (e.g. you type `date`): the shell **forks** a copy of itself, and that copy **execs** `date`. The shell itself stays.
- There are several exec variants; e.g. `execl("/bin/date", "date", "-u", NULL)` = replace me with the program `/bin/date`, called with the option `-u`. If it succeeds, **nothing after it in the child's code ever runs** (the code is gone), so the "Program abort" message only appears if exec **failed**.

**`exec ps -f` in bash, decoded:** typing `exec ps -f` in a bash with PID 12751 replaces that bash by `ps`. The listing shows `ps -f` with **PID 12751** and the bash's old parent (PPID 1772): ps took over the bash's identity. When ps ends, that bash is gone.

### 3.3 Three ways to create a process
- **Process forking:** `fork()`: a new, identical process.
- **Process chaining:** `exec()`: a process **replaces itself** by another program.
- **Process creation:** `fork()` + `exec()`: copy, then the copy replaces itself → a genuinely **new program** runs alongside the old one.

### 3.4 Fork bomb
A program that forks **endlessly** (e.g. `while True: os.fork()`): every copy forks again, the number of processes **explodes**, memory and the process table fill up, and the system becomes unusable. **The only protection:** **limit the number of processes and the memory per user**.

### 3.5 The `ps -eFw` columns
`ps` lists processes; `-e` = every process, `-F` = full details, `-w` = wide output.

| Column | Plain meaning |
|---|---|
| **UID** | which user owns it |
| **PID** / **PPID** | its ID / its parent's ID |
| **C** | how much **CPU** it's using (%) |
| **SZ** | its **virtual** size (code + heap + stack) |
| **RSS** | *resident set size*: how much **real RAM** it occupies right now (swap not counted), in KB |
| **PSR** | which **CPU core** it's on |
| **STIME** | when it **started** |
| **TTY** | which **terminal** it belongs to (usually `pts/…`, a "pseudo terminal" = a terminal window); `?` = none (a background service) |
| **TIME** | total **CPU time** it has used so far |
| **CMD** | the command that started it |

**"Who printed the list?"** The `ps -eFw` line has PPID 3568, and the process with PID 3568 is `bash` → the bash shell is ps's parent (it forked and exec'd ps, §3.2).

---

## 4. A UNIX process's memory layout
- On 32-bit Linux, each process's virtual memory (OS 05) is 4 GB: the lower **3 GB = user space** (the process's own area = its **user context**) and the upper **1 GB = kernel space** (the OS, mapped into every process but only usable in kernel mode). 64-bit is the same, just bigger.

**The areas, from the top (high addresses) down**, with what goes where:

| Area | Contents | Notes |
|---|---|---|
| **Kernel** | the OS | not accessible in user mode |
| **argv, env** | the **command-line arguments** (what you typed after the program name) and the **environment variables** (OS 05 Practice 29) | |
| **Stack** ↓ | **local variables**, and for each function call in progress: its **parameters**, its **return address**, a pointer to the calling function's area | LIFO ([[#0.4 The stack last in, first out\|§0.4]]); **grows downwards**; a call's part disappears when it returns |
| **Memory mapping segment** ↓ | **shared memory** (OS 09), **dynamic libraries** (shared code like glibc, loaded at start), **files mapped into memory** | grows as needed |
| *free space* | | stack and heap grow towards each other |
| **Heap** ↑ | memory requested **while running** with `malloc()`, returned with `free()` | **grows upwards** |
| **BSS** | **uninitialized** global and local-static variables (`int i;`) | when the program starts, `exec` fills this area **with zeros** |
| **Data segment** | **initialized** global and local-static variables (`int sum = 0;`) | copied from the program file |
| **Text (code) segment** | the program's **machine code** and **constants** (`const int MAX = 100;`) | **read-only**, so it can be **shared** by several processes running the same program; copied from the program file |
| *unused* | | below address 0x08048000 |

- **BSS** stands for "*block started by symbol*", an old assembler term. Its values aren't stored in the program file (they're all zero anyway); data's and text's values are.
- `size /bin/c*` shows how many bytes of text, data and BSS each program file (here: all whose names start with c) has. `/proc/<pid>/maps` lists a running process's memory areas, with permissions.
- Remember: thanks to virtual memory (OS 05), this tidy layout is only how the process **sees** it; physically the pieces are scattered, and some may be on disk.

**The C example, decoded line by line** ([[#0. A tiny bit of C|§0]]):
- `const int MAX = 100;` → a constant → **text segment**.
- `int sum = 0;` → global, with a starting value → **data segment**.
- `int i;` → global, no starting value → **BSS**.
- `void f(int p)` → the parameter `p` → **stack** (exists during the call).
- `int x;` inside f → local → **stack**.
- `static int c = 5;` inside f → local static with a starting value → **data segment**.
- `static int d;` → local static without → **BSS**.
- `int *a = malloc(40);` → the pointer `a` itself is local → **stack**; the 40 bytes it points to → **heap**.

---

## 5. User mode, kernel mode, system calls

### 5.1 Privilege levels (rings)
- x86 processors have **4 privilege levels**, drawn as **rings 0–3** (an onion: the innermost is the most powerful). They exist for **stability and security**.
- Every process is **permanently assigned** to a ring and can't escape it. The current ring (**CPL**, *current privilege level*) is recorded in the **CS** register ([[OS 05 Memory Management#2. Accessing memory real mode|OS 05 §2]]).
- **Ring 0 = kernel mode**: the **kernel**, with **full hardware access**; it controls the page tables (who may access what).
- **Ring 3 = user mode**: **applications**, limited to their own virtual memory.
- **Only these two rings are used** by modern OSs, because some other processor families only have two.

### 5.2 System calls
- When a user-mode program needs something privileged (reading a file, network, starting a process), it **asks the kernel** with a **system call**: a function call **into the OS** that **switches from user mode to kernel mode**.
- System calls are **the official interface** the OS offers to programs. In short: **a user process's request to use a kernel service**. Picture a bank counter (OS 02 [[#0.3 Pointers and dynamic memory|§0.3]]): customers can't enter the vault; they fill in a request at the counter.
- **The switch, as the sheet describes it:** the process **hands the CPU to the kernel** and **waits** until the request is completely done; then the kernel **gives control back**, and the process **continues where it left off**. The system call's code lives **inside the kernel**, not in the process's memory.
- **System call vs. interrupt:** an **interrupt** comes from **outside** the process (a device, a timer); a **system call** is **requested by the process itself**.
- **Example `ioctl`** (*input/output control*): a system call for device-specific commands, on character and block devices ([[OS 03 Computer Architecture, IO and Storage#4. Input/output devices|OS 03 §4]]): format a floppy track, set up a modem or sound card, **eject a CD**, read Wi-Fi status, talk to sensors.

### 5.3 Why a library in between
- Calling system calls **directly** is **unsafe** and **not portable** (the details differ between systems and processor types).
- So OSs put a **library** between programs and the kernel: the **C standard library** (UNIX), **glibc** (Linux; [[OS 02 Classifications, Kernels and Booting#7. Structure (layers) of operating systems|OS 02 §7]]), **ntdll.dll** (Windows' "Native API").
- The library handles talking to the kernel and the mode switch. **Benefits:** **portability** (programs call the same library function everywhere) and **security** (programs don't trigger the mode switch themselves).
- In C there's no visible difference: `syscall(SYS_getpid)` (raw system call) and `getpid()` (glibc's **wrapper function**, a convenient packaging) both return the process's PID.

### 5.4 `read(fd, buffer, nbytes)` in 11 steps
(`read` = "read up to `nbytes` bytes from the open file `fd` into the memory area `buffer`". **fd** = *file descriptor*: the number a program uses for a file it has opened.)
1–3. The program **puts the three parameters on the stack** ([[#0.4 The stack last in, first out|§0.4]]).
4. It **calls the library's `read` wrapper**.
5. The wrapper puts the **system call's number into register EAX** (RAX on 64-bit) and the **parameters into the registers EBX, ECX, EDX** (64-bit: RDI, RSI, RDX). (Each system call has a number, like a ticket number at the counter.)
6. It triggers the **software interrupt `0x80`** (= 128): an interrupt caused deliberately by software. The CPU **switches to kernel mode** and jumps to the kernel's **exception handler**.
7. The handler reads EAX, looks up that number in the **system call table** (the list "number → kernel function") and calls the matching kernel function with the register values.
8. The kernel function **does the work** (reads the data).
9. The handler **returns to the library** (back in user mode).
10. The library **returns to the program** like any normal function.
11. The program **cleans the parameters off the stack** and continues.
- On 64-bit systems, `int 0x80` is **outdated and slow**; the modern way is the **`syscall` instruction** (same idea, number in RAX, parameters in RDI, RSI, RDX).
- Linux's table lives in the source file `syscall_32.tbl` / `syscall_64.tbl` (in the 32-bit one: 1 = exit, 2 = fork, 3 = read, 4 = write, 5 = open, 6 = close).

### 5.5 A selection of system calls
- **Processes:** `fork` (new child) · `waitpid` (wait for a child to end) · `execve` (replace the program; **PID kept**) · `exit` (end).
- **Files:** `open` · `close` · `read` (file → memory) · `write` (memory → file) · `lseek` (jump to a position in a file) · `stat` (get a file's metadata).
- **Directories:** `mkdir` · `rmdir` · `link` (new name for a file; a hard link, [[OS 03 Computer Architecture, IO and Storage#6. Shell permissions, links, wildcards (from sheet 3)|OS 03 §6]]) · `unlink` (remove a name) · `mount` · `umount` · `chdir` (change folder).
- **Other:** `chmod` · `kill` (send a **signal** to a process, [[OS 05 Memory Management#4.5 Page fault|OS 05 §4.5]]) · `time` (seconds since 1 January 1970, **UNIX time**).

---

## ✍️ The practice questions, decoded
**1–16** are the material above: 1 → [[#5.1 Privilege levels (rings)|§5.1]] · 2 → [[#5.2 System calls|§5.2]] · 3 → [[#5.3 Why a library in between|§5.3]] · 4 → [[#1. Process and process context|§1]] · 5 → [[#2. Process state models|§2]] · 6 → [[#2.1 Two states|§2.1]] · 7 → [[#2.3 Five states + new, exit|§2.3]] · 8 → [[#2.4 Six states + suspended|§2.4–2.5]] · 9 → [[#2.6 Linux/UNIX (simplified)|§2.6]] · 10 → [[#1.3 Process table, PCB, process switch|§1.3]], [[#2.2 Three states|§2.2]], §3.1 · 11 → §3.1–3.3 · 12–13 → the fork table in §3.1 · 14 → §3.1 · 15 → [[#4. A UNIX process's memory layout|§4]] · 16 → §3.5.

**17–23: the shell scripts, decoded.** A **script** is a text file of shell commands. The first line `#!/bin/bash` says "run me with bash".
- **17 (compare two numbers):** `read -p "Zahl1: " zahl1` shows a prompt and stores what you type in the variable `zahl1` ("Zahl" = German for number). `$zahl1` = its value. `if [ … ]; then … elif [ … ]; then … else … fi` = if / else-if / otherwise / end. Inside `[ ]`: `-eq` = **eq**ual, `-gt` = **g**reater **t**han (for numbers).
- **18 (backup):** a **backtick** command `` `whoami` `` is replaced by its **output** (your username); `` `date +"%Y_%m_%d"` `` by today's date ([[OS 04 HDD, SSD and RAID#5. Shell (sheet 4) counting, date, aliases, find|OS 04 §5]]) → a file name like `Backup_anna_2026_12_08.tar.bz2`. `tar -cjvf name folder` packs a folder into one archive file: **c**reate, compress with bzip2 (**j**), **v**erbose (list files), **f**ile name follows. `mv` moves it to /tmp. The check script: `[ ! -f $DATEI ]` = "the file does **not** (`!`) exist as a regular **f**ile".
- **19 (cron on weekdays):** cron as in OS 05 Practice 25; **`1-5` in the weekday field = Monday to Friday**. `export EDITOR=/usr/bin/nano` chooses the text editor crontab opens. `crontab -l` lists, `-e` edits, `-r` removes your cron jobs. Inside crontab, `%` must be escaped as `\%`.
- **20 (test a file):** `$1` = the **first argument** given to the script. `test -e $1` = does it **e**xist? The other test letters are listed in the original: `-f` normal file, `-d` directory, `-L` symlink, `-S` socket, `-p` **named pipe** (a FIFO, OS 09), `-x` executable, `-w` writable, `-r` readable.
- **21 (uppercase until END):** `while [ true ]; do … done` = repeat forever; `read EINGABE` reads a line into the variable EINGABE ("input"); `exit` leaves when it's "END"; otherwise `echo … | tr '[:lower:]' '[:upper:]'` **tr**anslates lowercase characters into uppercase.
- **22 (processes per user):** `who` lists logged-in users; `awk '{print $1}'` takes the first column (the name; OS 06 Practice 25); `sort -u` sorts and removes duplicates; for each user, `ps -u $user --no-headers | wc -l` counts their processes; the final `sort -nr` sorts numerically, biggest first. The short version: `ps -eo user=` prints just the owner of every process; `uniq -c` counts identical neighbouring lines.
- **23 (wait for a file):** loop forever; if `/tmp/lock.txt` exists, print a message and `exit 0` (end successfully); otherwise print another message and `sleep 10` (pause 10 seconds).

## ✅ The "Can I…?" list, decoded
Process and contexts → [[#1. Process and process context|§1]] · registers and system context → [[#1.1 The hardware context registers saved at a switch|§1.1–1.2]] · process table, PCB, switch, dispatcher vs. scheduler → [[#1.3 Process table, PCB, process switch|§1.3]], [[#2. Process state models|§2]] · all state models → [[#2.1 Two states|§2.1–2.6]] · zombie, orphan, init, nice → [[#2.1 Two states|§2.1]], [[#2.6 Linux/UNIX (simplified)|§2.6]], §3.1 · fork/exec → [[#3. Creating and erasing processes|§3]] · memory layout → [[#4. A UNIX process's memory layout|§4]] · `ps -eFw` → §3.5 · rings, system calls, library, `read()` → [[#5. User mode, kernel mode, system calls|§5]] · scripts → Practice 17–23.

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Accumulator, base pointer, stack pointer, program counter | CPU registers saved at a switch |
| argv / env | command-line arguments / environment variables |
| Blocked / ready / running | waiting for an event / waiting only for the CPU / using the CPU |
| BSS | memory area for uninitialized globals and statics (zeroed at start) |
| Child / parent | process created by fork / the process that called fork |
| Context (user, hardware, system) | virtual memory / register contents / OS records |
| Data segment | memory area for initialized globals and statics |
| Dispatch / timeout / preempt | hand over the CPU / time slice over / OS takes the CPU away |
| Dispatcher / scheduler | carries out state changes / decides the order |
| `exec()` | replace a process's program (PID kept) |
| Exit status / return code | number telling how a process ended |
| File descriptor (fd) | a program's number for an opened file |
| `fork()` | create an identical copy of the calling process |
| Fork bomb | endless forking that cripples the system |
| Heap / stack | memory for `malloc` (grows up) / for calls and locals (grows down) |
| init (PID 1) | ancestor of all processes; adopts orphans |
| `ioctl` | system call for device-specific commands |
| LIFO | last in, first out (stack) |
| Library (glibc, ntdll.dll) | layer between programs and system calls |
| Local / global / static variable | lives in a function / everywhere / keeps its value between calls |
| `malloc` / `free` | ask for / give back heap memory |
| Nice value | Linux priority: −20 highest … +19 lowest |
| Orphan | child whose parent died; adopted by init |
| PCB, process table | one record per process / the list of all records |
| PID / PPID / UID | process ID / parent's ID / owner's user ID |
| Pointer | variable holding a memory address |
| Process | a running program instance |
| Process forking / chaining / creation | fork / exec / fork + exec |
| Process switch | saving one process's registers and loading another's |
| `ps -eFw` | list all processes with full details |
| Rings 0–3, CPL | privilege levels; ring 0 kernel, ring 3 user |
| Software interrupt `0x80` / `syscall` | old / modern way to enter the kernel |
| Suspended (blocked / ready) | swapped out (still waiting / could run) |
| System call | a program's request to a kernel service |
| System call table | list "call number → kernel function" |
| Text segment | read-only memory area for code and constants |
| `wait` / `waitpid` | parent collects a child's exit status |
| Wrapper function | library function packaging a system call |
| Zombie | finished process whose exit status hasn't been collected |

---
➡️ Now open [[OS 07 Processes and Process Management]] and read it from the top. Next companion: [[OS 08 Scheduling - Clueless]]
