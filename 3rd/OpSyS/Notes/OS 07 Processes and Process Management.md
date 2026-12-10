---
title: Process Management, Process State Models, fork/exec, Process Memory Layout, System Calls
aliases:
  - OS 07
course: Operating Systems
code: OS 07
type: note
lecture: 7
source: WS2627/OpSys/Slides/bts_WS2627_slideset_07_en.pdf
sheet: 7
status:
up: "[[00 OpSys Plan]]"
prev: "[[OS 06 File Systems]]"
next: "[[OS 08 Scheduling]]"
clueless: "[[OS 07 Processes and Process Management - Clueless]]"
tags:
  - os
  - note
---

# OS 07 — Processes and Process Management

> [!nav] ↑ [[00 OpSys Plan|Plan]] · ← [[OS 06 File Systems|OS 06]] · → [[OS 08 Scheduling|OS 08]] · 🐣 [[OS 07 Processes and Process Management - Clueless|Clueless version]]

> [!abstract] The big picture
> A **process** is a program **in execution**: its code **plus its context**. The context has three parts:
> - the **user context** (its virtual memory);
> - the **hardware context** (CPU registers);
> - the **system context** (what the OS knows about it).
>
> The OS keeps a **process table** with one **process control block (PCB)** per process. On a **process switch**, the registers are saved into and restored from the PCB.
> Every process is always in one **state**. The models grow from 2 → 3 → 5 → 6 → 7 states, and Linux splits "running" further.
> In UNIX, new processes come **only from `fork()`** (an identical copy); `exec()` **replaces** a process.
> A process's memory is laid out as **text, data, BSS, heap, memory mapping, stack, argv/env**.
> Programs reach the kernel only through **system calls**, which switch from **user mode (ring 3)** to **kernel mode (ring 0)**, usually via a **library** (glibc).

> [!info] Exam focus
> - ==Draw / label== the process state models (2, 3, 5, 6, 7 states, plus Linux) with the transition names.
> - Hardware / system / user context: ==which part is not in the PCB, and why==.
> - Dispatcher vs. scheduler; zombie; orphan → init; one blocked queue ==per event==.
> - ==fork return values== (the PID/PPID/UID/return-value table); forking vs. chaining vs. creation.
> - ==Process memory layout==: what goes into text / data / BSS / heap / stack, with C examples.
> - ==ps -eFw columns==.
> - Rings, system calls, why to use a library, and the **11 steps of `read()`**.
> - Shell part: if/elif scripts, `tar -cjvf`, `test -e/-d/-L/-S/-p/-x/-w`, while/read/tr, cron with `1-5` (see [[OS Shell Reference]]).

---

## 1. Process and process context
> [!definition] Process
> An **instance of a program that is running** (Latin *procedere* = proceed). Processes are **dynamic objects** and represent **sequential activities**. In multitasking the CPU switches back and forth between them.
> A process = **program code + context**.

^def-process

| Context | What it is | Stored in the PCB? |
|---|---|---|
| **User context** | the content of the allocated **address space (virtual memory)**, see [[OS 05 Memory Management]] | **No.** It can be **several GB**, far too big to store twice |
| **Hardware context** | the **content of the CPU registers** during execution | **Yes** |
| **System context** | the **information the OS stores about the process** | **Yes** |

### 1.1 Hardware context: the registers saved on a process switch
- **Program counter (instruction pointer):** address of the **next instruction**.
- **Stack pointer:** address of the **current end of the stack**.
- **Base pointer:** points to an address in the stack.
- **Instruction register:** the instruction **currently executed**.
- **Accumulator:** operands for the ALU and their results.
- **Page-table base register (PTBR):** address of the running process's page table.
- **Page-table length register (PTLR):** length of that page table.

### 1.2 System context (examples)
- Its **record in the process table**: **PID**, **process state**, **PPID**, **priority**.
- **Identifiers** (access credentials to resources), **quotas** (allowed usage of resources).
- **Runtime**, **opened files**, **assigned devices**.

### 1.3 Process table, PCB and process switching
- **Process table:** the OS's **list of all existing processes**, with **one record per process = the process control block (PCB)**.
- **Process switch:** when the CPU goes from process A to B:
  1. A's context (**the register contents**) is **stored in A's PCB**;
  2. B's context is **restored from B's PCB**.

---

## 2. Process state models
> [!definition] Dispatcher vs. scheduler
> - **Dispatcher:** **carries out the state transitions** of the processes.
> - **Scheduler:** **specifies the execution order** of the processes, using a scheduling algorithm (see [[OS 08 Scheduling]]).

^def-dispatcher-vs-scheduler

### 2.1 Two states (the minimum)
- **running:** the CPU is allocated to the process.
- **idle:** the process waits for the CPU.
- The idle processes wait in a **queue**, sorted by **priority or waiting time**.
- **Linux priority (nice value):** −20 to +19, where **−20 is the highest** and the default is **0**. Normal users may set **0 to 19**; only **root** may set negative values.

> [!warning] Why the 2-state model doesn't make sense
> It assumes **all processes are ready to run at any time**, which is unrealistic. There are almost always **blocked** processes: they wait for I/O, for another process's result, or for user interaction.
> → Split idle into **ready** and **blocked** → the **3-state model**.

### 2.2 Three states
| State | Meaning |
|---|---|
| **running** | the CPU is assigned and executes the process's instructions |
| **ready** | could run **immediately**, waiting only for the CPU |
| **blocked** | cannot run now; **waits for an event or a condition** (a message, I/O, a synchronization event) |

- Transitions:
  - ready → running (**dispatch**)
  - running → ready (**timeout**)
  - running → blocked (**wait for event**)
  - blocked → ready (**event has occurred**)
- **Implementation:**
  - The OS has **several blocked queues: one separate queue per event**.
  - On a transition, the PCB is **removed from the old status list and inserted into the new one**.
  - **There is no list for "running".**

### 2.3 Five states: + new, exit
- **new:** the process (its PCB) **has been created**, but it is **not yet in the ready queue**.
- **exit:** execution **has finished or was terminated**, but **the PCB still exists**. Typically resources are not yet released, or the **parent hasn't fetched the return value** yet.
- **Why they exist:** some systems **limit the number of executable processes** to **save memory** and to **set the degree of multitasking**.
- Transitions: Creation → **add** → new → **enter** → ready; running → **exit** → exit → **retire** → Termination.

### 2.4 Six states: + suspended
- When RAM is too small, parts of processes must be swapped out (**swapping**). The OS swaps out **blocked** processes, so that **running and ready** processes have more RAM.
- **suspended**:
  - blocked → suspended (**suspend**)
  - suspended → blocked (**activate**)
  - suspended → ready (**activate**)

### 2.5 Seven states: suspended split into blocked suspended / ready suspended
- After suspending a process, it is better to use the freed RAM to **activate an already swapped-out process** than to start a new one. That only makes sense if that process is **no longer blocked**.
- The 6-state model can't tell these apart → split **suspended** into **blocked suspended** and **ready suspended**.

> [!example]- Transitions of the 7-state model (from the slide diagram)
> | From → To | Label |
> |---|---|
> | Creation → new | add |
> | new → ready | enter |
> | ready → running | dispatch |
> | running → ready | timeout |
> | running → blocked | wait for event |
> | blocked → ready | event has occurred |
> | blocked → blocked suspended | suspend |
> | blocked suspended → blocked | activate |
> | blocked suspended → ready suspended | event has occurred |
> | ready → ready suspended | suspend |
> | ready suspended → ready | activate |
> | running → ready suspended | suspend |
> | running → exit | exit |
> | exit → Termination | retire |

### 2.6 Linux/UNIX (simplified)
- **running is split** into **user running** (user mode) and **kernel running** (kernel mode).
  - user running → kernel running: **system call, interrupt**.
  - kernel running → user running: **return**.
  - kernel running → ready: **preempt**.
  - kernel running → blocked: **wait for event**.
  - user running ⇄ ready: dispatch / timeout.
- **exit** is called **exit, zombie** here.

> [!definition] Zombie process
> It has **completed execution** (system call **`exit`**), but its **entry in the process table remains until the parent fetches the exit status (return code)** with the system call **`wait`**. Its **PID can't be reused** yet.

^def-zombie-process

---

## 3. Creating and erasing processes
### 3.1 `fork()`
- **`fork()` is the only way to create a new process** in Linux/UNIX. The caller gets an **identical copy** started as a new process.
  - The caller is the **parent**, the new one the **child**.
  - The child has the **same code**, and even the **same program counter value** (same code line).
  - **Opened files and memory areas are copied** and are **independent** of the parent. Each process has **its own context**.
- Parent and child **differ only in the return value of `fork()`**:

| Return value | Meaning |
|---|---|
| **< 0 (−1)** | **error**: memory or process table has no free capacity; no child created |
| **> 0** | we are in the **parent**; the value is the **PID of the new child**, which lets the parent **identify** its child |
| **= 0** | we are in the **child** |

> [!example]- Sheet 7 table: parent PID 75 forks child PID 198
> | | Parent | Child |
> |---|---|---|
> | PPID | 72 | **75** |
> | PID | 75 | **198** |
> | UID | 18 | **18** |
> | Return value of fork() | **198** | **0** |
>
> Shortly after creation the child differs from the parent in **PID, PPID and memory areas**. The UID, code and program counter are the same.

- **vfork:** does **not copy the address space** → less overhead. Useful when the child calls exec right away (not examined further).
- **Independence demo:** parent and child both loop `for (i…) printf(i)`. The output interleaves (the CPU switches), the `i` values are separate (separate memory), and **the result isn't reproducible**. Run on one core with `taskset --cpu-list 1 …`.
- **Process tree:** repeated forks form a **process hierarchy**, shown by **`pstree`**.

> [!definition] init and orphans
> - **init** is the **first process** in Linux/UNIX with **PID 1**, the **father of all processes**. All running processes originate from it.
> - If a **parent terminates before its child**, the child is **orphaned** and **adopted by init**, so its **PPID becomes 1**. That's why a demo sometimes prints `Child: PPID: 1`.
> - Since Linux 3.4 (2012) and DragonFly BSD 4.2 (2015), other processes than PID 1 can become the new parent ("subreaper").
> - If the OS has **no free PIDs** left, **no new process can be created**.

^def-init-and-orphans

### 3.2 `exec()`
- **`exec()` replaces a process with another one** ("concatenation"). The **new program gets the PID of the calling process**.
- To start a *new* program **and keep the caller**, **fork first, then exec in the child**. exec without fork means **the parent is lost** (replaced).
- **A shell runs a program** like this:
  1. the shell **forks** an identical copy of itself;
  2. the copy **execs** the program.
- `exec` is not a single wrapper function. There are several variants, e.g. **`execl("/bin/date", "date", "-u", NULL)`**. After a successful exec, the following code (`printf("Program abort")`) **never runs in the child**.

> [!example]- `exec ps -f` in bash
> Bash with PID 12751 runs `exec ps -f`. The listing then shows **`ps -f` with PID 12751 and PPID 1772**: ps replaced the bash and took over its PID and PPID. After ps ends, that bash is gone.

### 3.3 Three ways to create a process
| Way | System call(s) | What happens |
|---|---|---|
| **Process forking** | `fork()` | a running process creates a **new, identical** process |
| **Process chaining** | `exec()` | a running process **is replaced** by a new one (it terminates itself this way) |
| **Process creation** | `fork()` + `exec()` | fork an identical copy, which then **replaces itself** via exec |

### 3.4 Fork bomb
- A program that calls **fork in an infinite loop** (e.g. `while True: os.fork()`) until memory is exhausted, so the system becomes unusable.
- **Only protection:** **limit the maximum number of processes and the memory per user.**

### 3.5 `ps -eFw` columns
| Column | Meaning |
|---|---|
| **UID** | user ID of the process **owner** |
| **PID** | the unique **process ID** |
| **PPID** | the **parent's** PID |
| **C** | **CPU utilization** in % |
| **SZ** | **virtual process size** = text segment + heap + stack |
| **RSS** | **resident set size** = occupied **physical** memory (without swap) in KB |
| **PSR** | the **CPU core** assigned |
| **STIME** | **start time** |
| **TTY** | **control terminal**, usually a virtual device **pts** (pseudo terminal slave); `?` = none |
| **TIME** | **consumed CPU time** (HH:MM:SS) |
| **CMD** | the command |

> [!example]- Who printed the list?
> The `ps -eFw` line has **PPID 3568**, and PID 3568 is **bash** → **bash (PID 3568) is the parent of ps (PID 94414)**.

---

## 4. Structure of a UNIX process in memory
- Shown for 32-bit Linux: **3 GB user space** (0x00000000 – 0xBFFFFFFF) and **1 GB kernel space** (0xC0000000 – 0xFFFFFFFF). 64-bit looks the same, only bigger.
- The **user space** is the **user context**.
- Listed **from high to low addresses**:

| Area (high → low) | Contains | Notes |
|---|---|---|
| **Kernel** (kernel space) | the operating system | |
| **argv, env** | **command-line arguments and environment variables** | at the very end of user space |
| **Stack** ↓ | **local variables**, and per function call: **call parameters, return address, pointer to the calling function** | **LIFO**; grows **downwards**; a call's frame is removed on return |
| **Memory mapping segment** ↓ | **shared memory segments, dynamic libraries, file mappings** | grows dynamically |
| *(free)* | | |
| **Heap** ↑ | **dynamically allocated memory**: `malloc()` allocates, `free()` frees | grows **upwards** |
| **BSS** (block started by symbol) | **uninitialized** global and local-static variables, e.g. `int i;` | **exec sets them all to 0** |
| **Data segment** | **initialized** global and local-static variables, e.g. `int sum = 0;` | **exec reads it from the program file** |
| **Text / code segment** | **program (machine) code and constants**, e.g. `const int MAX = 100;` | **read-only**, can be **shared** by several processes; exec reads it from the program file; starts at 0x08048000 |
| *(unused)* | | below 0x08048000 |

- "Global" = declared **outside functions**. "Local static" = keeps its value after the function returns.
- **`size /bin/c*`** shows the bytes of **text, data, bss** of program files. Text and data are **in the file**; BSS is not (it's zeroed at creation).
- **`/proc/<pid>/maps`** lists a process's virtual address ranges, permissions and use (heap, stack, files, libraries).
- Reminder: through virtual memory, a process is **not stored contiguously** and **not always in RAM**.

> [!example]- Classify these C variables
> ```c
> const int MAX = 100;   // text segment (constant)
> int sum = 0;           // data segment (initialized global)
> int i;                 // BSS (uninitialized global)
> void f(int p) {        // p → stack (parameter)
>   int x;               // stack (local)
>   static int c = 5;    // data segment (initialized local static)
>   static int d;        // BSS (uninitialized local static)
>   int *a = malloc(40); // a → stack; the 40 bytes → heap
> }
> ```

---

## 5. User mode, kernel mode, system calls
### 5.1 Privilege levels (rings)
- x86 CPUs implement **4 privilege levels (rings 0–3)** to **improve stability and security**.
  - Each process is **assigned to a ring permanently** and can't free itself from it.
  - The **CPL (current privilege level)** is stored in the **CS (code segment) register**.
- **Ring 0 = kernel mode:** the **kernel** runs here with **full access to the hardware**. It uses the page tables to control the virtual → physical mapping and the page permissions.
- **Ring 3 = user mode:** the **applications** run here and can **only access their own virtual memory**.
- **Modern OSs use only 2 rings**, because some architectures (Alpha, PowerPC, MIPS) only have 2.

### 5.2 System calls
> [!definition] System call
> When a user-mode process must do something **higher-privileged** (e.g. access hardware), it asks the kernel through a **system call**: a **function call into the OS that switches from user mode to kernel mode**.
> System calls are **the interface the OS provides to user-mode processes**. Through them, programs create and manage processes and files and access hardware. In short: **a request from a user-mode process to use a kernel service.**

^def-system-call

> [!definition] Mode switch / context switch (as the sheet asks it)
> The process **passes control of the CPU to the kernel** and is **suspended until the request is completely processed**. Then the kernel **returns control** to the process, which **continues where the switch was requested**. The system call's functionality lives **in the kernel**, outside the caller's address space.

^def-mode-switch-context-switch-as-the-sheet

- **System call vs. interrupt:** **interrupts** are triggered by events **outside** the user-mode process; a **system call is requested by the process itself**.
- **Example `ioctl(fd, request code, int or pointer)`:** device-specific instructions for **character devices** (mouse, keyboard, printer, terminals) and **block devices** (HDD/SSD, CD/DVD). For example: format a floppy track, initialize a modem or sound card, **eject a CD**, read WLAN status, access sensors over I²C.

### 5.3 Why use a library in between
- **Working directly with system calls is unsafe and the portability is poor.**
- So modern OSs put a **library between user processes and the kernel**: the C standard library (UNIX), **glibc** (Linux), the BSD C libraries, or **ntdll.dll, the Native API** (Windows).
- The library handles the **communication with the kernel** and the **switch between user and kernel mode**.
- Advantages:
  - **portability**, because processes need not talk to the kernel directly;
  - **security**, because processes **cannot trigger the switch to kernel mode themselves**.
- In C there's no visible difference: `syscall(SYS_getpid)` and the glibc wrapper `getpid()` return the same PID.

### 5.4 Step by step: `read(fd, buffer, nbytes)` (Tanenbaum)
| Step | What happens |
|---|---|
| 1–3 | the user process **pushes the parameters onto the stack** |
| 4 | it **calls the library wrapper function** `read` |
| 5 | the wrapper puts the **system call number into EAX** (RAX on 64-bit) and the **parameters into EBX, ECX, EDX** (64-bit: RDI, RSI, RDX) |
| 6 | **software interrupt (exception) `0x80` (= 128)** → **switch to kernel mode**; an **exception handler** runs |
| 7 | the handler reads **EAX** and calls the matching kernel function from the **system call table** (each number maps to a kernel function) with the register arguments |
| 8 | the **system call executes** |
| 9 | the handler **returns control to the library** |
| 10 | the library **returns to the user process** like a normal function |
| 11 | the user process **cleans up the stack**, as after any call, and continues |

- On 64-bit, `int 0x80` is considered **outdated and slow**. The modern way is the **`syscall` instruction** (RAX = number; RDI, RSI, RDX = parameters).
- The Linux system call table is in `arch/x86/entry/syscalls/syscall_[32|64].tbl` (e.g. 1 exit, 2 fork, 3 read, 4 write, 5 open, 6 close).

### 5.5 Selection of system calls
| Group | Calls |
|---|---|
| **Process management** | **fork** (new child) · **waitpid** (wait for a child to terminate) · **execve** (replace a process; **the PID is kept**) · **exit** (terminate) |
| **File management** | **open** · **close** · **read** (file → buffer) · **write** (buffer → file) · **lseek** (reposition offset) · **stat** (file status) |
| **Directory management** | **mkdir** · **rmdir** (empty dir) · **link** (new entry to a file) · **unlink** (erase an entry) · **mount** · **umount** · **chdir** |
| **Miscellaneous** | **chmod** · **kill** (send a signal) · **time** (seconds since 1 Jan 1970, "UNIX time") |

---

## ✍️ Practice (exercise sheet 7, answers hidden)
> [!question]- 1. On the ring diagram: which ring is kernel mode and which is user mode? Where does the OS run, where do applications run, who has full hardware access, and why separate them?
> **Ring 0 = kernel mode**: the kernel, with **full hardware access**. **Ring 3 = user mode**: the applications. Reason: **stability and security**.

> [!question]- 2. What is a system call? What is the (mode/context) switch it causes?
> A function call into the OS that **switches from user mode to kernel mode**, so a user process can have a privileged task done. The process **gives the CPU to the kernel and is suspended until the request is done**; then the kernel **returns control** and the process **continues where it left off**.

> [!question]- 3. Two reasons why user processes shouldn't call system calls directly, and the alternative?
> **Unsafe** and **poor portability**. Alternative: a **library between processes and kernel** (glibc, ntdll.dll…).

> [!question]- 4. The three kinds of process context? Which one is not in the PCB, and why?
> **User, hardware and system context.** The **user context** (virtual memory) isn't in the PCB: it can be **several GB**, too big to store twice.

> [!question]- 5. Task of the dispatcher? Of the scheduler?
> Dispatcher: **carries out the state transitions**. Scheduler: **specifies the execution order**.

> [!question]- 6. Name the states of the 2-state model. Does it make sense?
> **running, idle.** **No**: it assumes all processes are always ready to run, but there are almost always **blocked** processes. Idle must be split into **ready** and **blocked**.

> [!question]- 7. Why were new and exit added to the 3-state model?
> **new:** the PCB exists but the process isn't in the ready queue yet; some systems **limit the number of executable processes** to save memory and set the degree of multitasking. **exit:** finished or terminated, but the **PCB still exists** (resources not released, or the parent hasn't fetched the return value).

> [!question]- 8. Name the states of the 6-state model, then the 7-state model with all transition labels.
> 6: **new, ready, running, blocked, suspended, exit**. 7: suspended → **blocked suspended + ready suspended**. Labels: add, enter, dispatch, timeout, wait for event, event has occurred, suspend, activate, exit, retire (see the table in [[#2.5 Seven states suspended split into blocked suspended / ready suspended|§2.5]]).

> [!question]- 9. What is a zombie process?
> It has **finished (exit)**, but its **process-table entry remains until the parent fetches the exit status with `wait`**. Its PID can't be reassigned yet.

> [!question]- 10. Task of the process table? How many queues for "blocked"? What if no PIDs are free?
> It's the list of all processes, **one PCB per process**. There is **one separate queue per event**. With no free PIDs, **no new process can be created**.

> [!question]- 11. Effect of `fork()` and of `exec()`? Which calls implement process forking, chaining and creation?
> fork: **an identical copy is started as a new process**. exec: **replaces a process with another one**. Forking = **fork()**; chaining = **exec()**; creation = **fork() + exec()**.

> [!question]- 12. Parent PID 75 (PPID 72, UID 18) forks child PID 198. Fill in the child's PPID, PID, UID and both return values.
> Child: **PPID 75, PID 198, UID 18, return 0**. Parent: **return 198**.

> [!question]- 13. Value of `returnvalue = fork()` in child and parent? Why does the parent's value matter?
> Child: **0**. Parent: **positive = the child's PID**, which lets the parent **identify its child**. (−1 = error.)

> [!question]- 14. What is init? How does a child differ from its parent right after creation? What happens if the parent dies first?
> init = **first process, PID 1, father of all processes**. Differences: **PID, PPID, memory areas**. Orphans are **adopted by init → PPID becomes 1**.

> [!question]- 15. What do the text segment, data segment, BSS and stack contain? Label the memory layout from top to bottom.
> **Text:** program machine code (and constants). **Data:** **initialized** global and local static variables. **BSS:** **uninitialized** global and local static variables. **Stack:** **call parameters, return addresses, local variables**.
> Top → bottom: kernel · argv/env · stack ↓ · memory mapping ↓ · … · heap ↑ · BSS · data · text.

> [!question]- 16. Explain the `ps -eFw` columns UID, PID, PPID, C, SZ, RSS, PSR, STIME, TTY, TIME. Which process is the parent of `ps -eFw` (PID 94414, PPID 3568)?
> See the table in §3.5. Parent: **bash with PID 3568**.

> [!question]- 17. Shell: a script that reads two numbers and says whether they're equal; extend it to say which is larger.
> ```bash
> #!/bin/bash
> read -p "Zahl1: " zahl1
> read -p "Zahl2: " zahl2
> if [ $zahl1 -eq $zahl2 ]; then
>   echo "Die beiden Zahlen sind gleich groß."
> elif [ $zahl1 -gt $zahl2 ]; then
>   echo "Zahl 1 mit Wert $zahl1 ist größer."
> else
>   echo "Zahl 2 mit Wert $zahl2 ist größer."
> fi
> ```

> [!question]- 18. Shell: back up a directory to `/tmp/Backup_<USER>_<YYYY>_<MM>_<DD>.tar.bz2`; a second script checks whether today's archive exists.
> ```bash
> ARCHIVNAME="Backup_`whoami`_`date +"%Y_%m_%d"`.tar.bz2"
> tar -cjvf $ARCHIVNAME /tmp/testverzeichnis   # c=create j=bzip2 v=verbose f=file
> mv $ARCHIVNAME /tmp
> ```
> ```bash
> DATEI="/tmp/Backup_`whoami`_`date +"%Y_%m_%d"`.tar.bz2"
> if [ ! -f $DATEI ]; then echo "Die Datei $DATEI existiert nicht."; else echo "Die Datei $DATEI existiert."; fi
> ```

> [!question]- 19. Shell: cron jobs at 6:15 (backup) and 11:45 (check) on weekdays only, appending to `/tmp/Backup-Log.txt` with a `*****` line and the date/time before each entry.
> `crontab -e` (the editor comes from `export EDITOR=/usr/bin/nano`):
> ```
> 15 6 * * 1-5 echo -e "*****\n`date +\%d.\%m.\%Y\ ---\ \%X`" >> /tmp/Backup-Log.txt && /pfad/zu/archiv_erstellen.bat >> /tmp/Backup-Log.txt
> 45 11 * * 1-5 echo -e "*****\n`date +\%d.\%m.\%Y\ ---\ \%X`" >> /tmp/Backup-Log.txt && /pfad/zu/archiv_untersuchen.bat >> /tmp/Backup-Log.txt
> ```
> Fields: minute, hour, day (1–31), month (1–12), weekday (0–6, 0 = Sunday), command. **`1-5` = Monday–Friday.** Several values are separated by commas; comments start with `#`; one line, at most 1024 characters. `crontab -l` lists, `-e` edits, `-r` deletes the crontab. The sheet writes `%` unescaped; in a real crontab escape it as `\%`.

> [!question]- 20. Shell: check whether the file given as argument exists, and whether it is a directory, symlink, socket or named pipe; extend it with executable and writable checks.
> ```bash
> if test -e $1; then
>   echo "Die Datei existiert."
>   if test -x $1; then echo "ausführbar"; else echo "nicht ausführbar"; fi
>   if test -w $1; then echo "schreibbar"; else echo "nicht schreibbar"; fi
>   if test -d $1; then echo "Verzeichnis"
>   elif test -L $1; then echo "symbolischer Link"
>   elif test -S $1; then echo "Socket"
>   elif test -p $1; then echo "benannte Pipe (FIFO)"
>   fi
> fi
> ```
> `-e` exists · `-f` regular file · `-d` directory · `-L` symlink · `-S` socket · `-p` named pipe · `-x` executable · `-w` writable · `-r` readable.

> [!question]- 21. Shell: read lines until `END` and print each in uppercase.
> ```bash
> while [ true ]; do
>   read EINGABE
>   if [ "$EINGABE" == "END" ]; then exit
>   else echo $EINGABE | tr '[:lower:]' '[:upper:]'
>   fi
> done
> ```
> The sheet's version checks `"ENDE"`. Use whatever word the task names.

> [!question]- 22. Shell: print the number of running processes per logged-in user, sorted with the most first.
> *My solution; the sheet gives no printed answer.*
> ```bash
> #!/bin/bash
> for user in $(who | awk '{print $1}' | sort -u); do
>   echo "$(ps -u $user --no-headers | wc -l) $user"
> done | sort -nr
> ```
> Short version for all users: `ps -eo user= | sort | uniq -c | sort -nr`.

> [!question]- 23. Shell: check every 10 seconds whether `/tmp/lock.txt` exists, print a message each time, and stop once it exists.
> ```bash
> while [ true ]; do
>   if test -f "/tmp/lock.txt"; then echo "lock.txt ist vorhanden."; exit 0
>   else echo "lock.txt ist nicht vorhanden."
>   fi
>   sleep 10
> done
> ```

## ✅ Can I…?
- [ ] define a process; list the three contexts and say which isn't in the PCB and why
- [ ] list the hardware-context registers and system-context examples
- [ ] explain the process table, PCB, process switch, dispatcher vs. scheduler
- [ ] **draw** the 2/3/5/6/7-state models and the Linux model with every transition label, and justify each extension
- [ ] define zombie, orphan, init; nice values −20…19
- [ ] state fork's three return values and fill the PID/PPID/UID table; explain exec and forking / chaining / creation
- [ ] label the **process memory layout** and classify C variables into text, data, BSS, heap, stack
- [ ] explain every **ps -eFw** column
- [ ] explain rings 0/3, system calls, the library, and the **11 steps of read()** (EAX, int 0x80, system call table)
- [ ] write the sheet's if/elif, tar, test, while/read and cron scripts from memory

## 🔗 Sources
Slides: [bts_WS2627_slideset_07_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_07_en.pdf) · Sheet 7 + solution · Previous: [[OS 06 File Systems]] · Next: [[OS 08 Scheduling]] · [[OS Shell Reference]]
