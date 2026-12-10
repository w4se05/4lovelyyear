---
title: Synchronization, Deadlocks and IPC (explained from zero)
aliases:
  - OS 09 Clueless
course: Operating Systems
code: OS 09
type: clueless
companion-to: "[[OS 09 Synchronization, Deadlocks and IPC]]"
assumes: OS 01–08, original and Clueless versions
up: "[[00 OpSys Plan]]"
prev: "[[OS 08 Scheduling - Clueless]]"
next: "[[OS 10 Virtualization - Clueless]]"
tags:
  - os
  - clueless
---

# OS 09 — Synchronization, Deadlocks, Communication and Cooperation, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 09 Synchronization, Deadlocks and IPC]] · **Assumes you know:** OS 01–08 (processes and their states, blocked/ready, fork, PIDs, signals and `kill`, virtual memory, file descriptors, inodes, the shell, a little C from OS 07 [[#0. New tools for this lecture|§0]]).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: threads, vectors/matrices, and two families of programming interfaces (System V vs. POSIX).
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[OS 08 Scheduling - Clueless]] · Next: [[OS 10 Virtualization - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Threads
- A **thread** is a "lightweight process" **inside** a process. A process can have several threads that run in parallel but **share the same memory** (the same address space). Like several cooks in one kitchen, versus separate kitchens (separate processes).
- Because they share memory, threads can exchange data easily; but they then face **exactly the same coordination problems** as processes sharing memory.

### 0.2 Vectors and matrices
- A **vector** is just a **row of numbers**: $(4\ 2\ 3\ 1)$ = "4 of resource type 1, 2 of type 2, 3 of type 3, 1 of type 4".
- A **matrix** is a **table of numbers** (rows and columns). Here: **one row per process, one column per resource type**.
- "Row $\leq$ vector **in every column**" means: each number in the row is at most the number in the same position of the vector.

### 0.3 System V vs. POSIX
- The same ideas (shared memory, queues, semaphores) come in **two families of programming functions**:
  - **System V**: the older interface, from AT&T's Unix version "System V";
  - **POSIX** (*Portable Operating System Interface*): a later standard meant to work the same on all Unix-like systems.
- You don't need to program them, just recognise the names (e.g. `shmget` vs. `shm_open`).

### 0.4 Atomic
- An **atomic** operation can't be **interrupted halfway**: it happens completely or not at all, and nobody can sneak in between its steps.

---

## The two opening boxes, decoded
- **Big picture:** processes must **work together**: wait for each other, exchange data, coordinate. **Interprocess communication (IPC)** has two sides:
  - the **timing side = synchronization**: who does what **when** (the most basic form, and needed for everything else to give correct results);
  - the **content side = communication and cooperation**: actually exchanging data and sharing resources.
  **Synchronization:** code that reads **and** writes shared data (**critical sections**) must never run at the same time in two processes, or a **race condition** happens ([[#1. Critical sections and race conditions|§1]]). **Signaling** fixes an **order** ("X before Y"); **locking** only prevents overlap ([[#2. Synchronization signaling and locking|§2]]). Locking can cause **starvation** and **deadlocks** ([[#3. Problems caused by blocking starvation and deadlock|§3]]).
  **Communication:** **shared memory** (memory-based), **message queues, pipes, sockets** (message-based) ([[#4. Communication between processes|§4]]). **Cooperation:** **semaphores** (Dijkstra's counting lock with operations P and V) and **mutexes** ([[#5. Cooperation semaphores and mutexes|§5]]).
- **Exam focus:** **deadlock detection with matrices** (practise until mechanical, [[#3.2 Deadlock detection with matrices|§3.2]]); **producer/consumer** and the **warehouse** task with semaphores ([[#5.2 Producer/consumer|§5.2]], Practice 13); the **IPC comparison table** ([[#4.5 The comparison table, decoded|§4.5]]); and definitions.

---

## 1. Critical sections and race conditions
- **Uncritical section**: code that touches no shared data, or **only reads** it. Harmless.
- **Critical section**: code that **reads and writes** shared data. **Two processes must never be inside their critical sections for the same data at the same time.** The rule that enforces this is called **mutual exclusion**. When processes share memory, the OS must provide a way to guarantee it.

**The print spooler example, decoded.** A printing queue has numbered slots; a shared variable `in` says which slot is the next free one (here 16).
1. Process X reads `in` → 16, and then gets **interrupted** (the scheduler switches; OS 08).
2. Process Y reads `in` → still 16, puts **its** document into slot 16, sets `in` to 17.
3. X continues: it still believes slot 16 is free, puts **its** document into slot 16 (**overwriting Y's**), and sets `in` to 17.
- The queue looks tidy, but **Y's print job is gone**. Neither process did anything wrong on its own; the **timing** of the switch caused it.

**Race condition:** two processes **racing** to change the same data, where the **result depends on the timing** of events.
- **Why so hard to find:** the error only appears with **unlucky timing**. Every test run behaves differently; the bug may **vanish** while you look for it.
- **The cure:** semaphores ([[#5. Cooperation semaphores and mutexes|§5]]).
- **Therac-25** (1980s): a radiation-therapy machine whose software had a race between the control program and the user-interface program. It only struck when an operator **corrected an input very fast** (within 8 seconds), which testers never did. Patients received **up to 100 times** the intended radiation dose.

---

## 2. Synchronization: signaling and locking

### 2.1 Signaling: fixing an order
- Sometimes order matters: part X of process A **must happen before** part Y of process B. A **signals** "X done"; B **waits** for that signal.

**Two ways to wait:**

| | **Busy waiting** (spinlock, polling) | **Signal and wait** (passive waiting) |
|---|---|---|
| How | B **keeps checking** a shared "flag" (a signal variable, even a file) in a loop until A sets it | B is **blocked** ([[OS 07 Processes and Process Management#2.2 Three states\|OS 07 §2.2]]) and woken when A signals |
| Picture | asking "are we there yet?" every second | sleeping until someone wakes you |
| Pro | simple | **no CPU time wasted** |
| Con | **wastes CPU time** | only **one** process can wait this way |
| Linux | | `sigsuspend` sleeps until a **signal** arrives (usually the free-to-use signals **SIGUSR1** / **SIGUSR2**), sent with `kill` ([[OS 07 Processes and Process Management#5.5 Selection of system calls\|OS 07 §5.5]]); alternatives `pause`, `sleep` |

### 2.2 Locking: just don't overlap
- If order doesn't matter and critical sections only must **not overlap**, use **lock / unlock**.
- Linux options:
  1. **Stop** the other process with the signal **SIGSTOP** (number 19) and **resume** it with **SIGCONT** (18).
  2. Use a **lock file**: before its critical section, a process tries to **open a certain file exclusively** (only one can succeed). If it fails, it either **sleeps and retries** (busy waiting) or **pauses** until the holder wakes it with a signal (passive waiting).

**Signaling vs. locking (classic question):** **signaling decides the order**; **locking only prevents overlap** and leaves the order open.

---

## 3. Problems caused by blocking: starvation and deadlock
- **Starvation**: a process **never releases** its lock, so others **wait forever**.
- **Deadlock**: several processes each **wait for something another one holds**. Since **all** are waiting, nobody can ever release anything. Picture two people at a dinner with one pair of chopsticks: each grabbed **one** chopstick and waits for the other's. Both starve politely forever.

**The 4 Coffman conditions** (1971): a deadlock can only happen if **all four** hold:
1. **Mutual exclusion**: at least one resource **can't be shared**; it's held by exactly one process (or free).
2. **Hold and wait**: a process **keeps** what it has while **waiting** for more.
3. **No preemption**: resources **can't be taken away** by force; only the holder can give them back.
4. **Circular wait**: there's a **circle** of processes, each waiting for the next one's resource.
- **Break any one** of them and deadlocks are impossible.
- The sheet's distractors (recursion, "more than 128 blocked processes", nested loops, queues…) are all **wrong**.

### 3.1 Resource graphs
- Draw **processes as circles** and **resources as rectangles**.
  - Arrow **process → resource**: the process **waits for** it.
  - Arrow **resource → process**: the process **holds** it.
- A **cycle** (a closed loop of arrows) = a **deadlock**.
- **Limit:** only works with **one copy** of each resource. With several copies of a resource type, use matrices.

### 3.2 Deadlock detection with matrices
**The four ingredients:**
- **E** (*existing*): how many of each resource type **exist** in total.
- **C** (*current allocation*): one row per process: what it **holds** now.
- **R** (*request*): one row per process: what it **still wants**.
- **A** (*available*): what's **free** now = **E minus the column sums of C** (everything that exists minus everything held).

**The algorithm, like a banker deciding who to serve:**
1. Compute $A = E - (\text{sum of all rows of } C)$.
2. Look for a process whose **request row fits into A** (≤ in every column, [[#0.2 Vectors and matrices|§0.2]]). That one **can** get everything, **finishes**, and **gives back** all it held: $A = A + \text{its row of } C$. Cross it out.
3. Repeat. **Everyone crossed out → no deadlock.** If you get stuck with processes left whose requests don't fit → **those processes are deadlocked**.

**The slide example, step by step:** $E = (4\ 2\ 3\ 1)$.
- Held: P1 (0 0 1 0), P2 (2 0 0 1), P3 (0 1 2 0). Column sums: (2 1 3 1). So $A = (4\ 2\ 3\ 1) - (2\ 1\ 3\ 1) = (2\ 1\ 0\ 0)$.
- Requests: P1 wants (2 0 0 1): needs 1 of type 4, but 0 are free → no. P2 wants (1 0 1 0): needs 1 of type 3, 0 free → no. **P3 wants (2 1 0 0)**: fits exactly → P3 runs and returns (0 1 2 0) → $A = (2\ 2\ 2\ 0)$.
- **P2's (1 0 1 0)** now fits → it returns (2 0 0 1) → $A = (4\ 2\ 2\ 1)$.
- **P1's (2 0 0 1)** fits → everyone finishes → **no deadlock**.

### 3.3 The verdict on deadlocks
- Sometimes deadlocks are simply **tolerated**: one every 5 years doesn't matter on a system that crashes weekly for other reasons.
- Detecting them is **complicated** and costs **overhead**.
- **Every OS can deadlock**: e.g. if the **process table is full** (no new processes, OS 07) or **all inodes are used** (no new files, OS 06). Unlikely but possible, and accepted, because the alternatives (allow only one process, only one open file…) would be far worse.

---

## 4. Communication between processes

### 4.1 Shared memory (memory-based)
- A **shared memory segment** is a piece of memory that appears **in the address space of several processes** (OS 05: normally each has its own private memory; this is a deliberate shared window). What one writes, the others can read immediately: the **fastest** way to exchange data.
- **The catch:** the **processes must coordinate themselves** (mutual exclusion; a reader mustn't read half-written data). **The OS does not synchronize** shared memory, unlike all the other methods. Without care → inconsistent data.
- The kernel keeps a **shared memory table** with, per segment: **start address, size, owner (user and group), permissions**. A segment is identified by its **position in that table**.
- **Lifetime:** a segment that no process is attached to **stays** (it isn't deleted automatically, which is useful); **a reboot wipes it**.
- **System V functions:** `shmget` (create or find a segment) · `shmat` (**at**tach it into your memory) · `shmdt` (**d**e**t**ach) · `shmctl` (status, change, **delete** with `IPC_RMID`). `ipcs -m` lists segments; the `nattch` column counts how many processes are attached.
- **POSIX functions:** `shm_open` · `ftruncate` (set size) · `mmap` (attach) · `munmap` (detach) · `close` · `shm_unlink` (delete). They show up as files in **`/dev/shm`**.
- **The example** `shmget(12345, 20, IPC_CREAT | 0600)` = "get the segment with key 12345, 20 bytes, **create** it if it doesn't exist, permissions 600" (owner read/write; OS 02 §9). `ipcs` shows the key in hex: 12345 = `0x00003039`.

### 4.2 Message queues
- A **message queue** = a list of messages, processed **first in, first out** (like letters in a letterbox). The order can be adjusted: System V lets a receiver pick by **message type**, POSIX by **priority**.
- **Plus:** messages **stay** even after the sending process has ended.
- **System V:** `msgget` (create/find) · `msgsnd` (**s**e**nd**) · `msgrcv` (**r**e**c**ei**v**e) · `msgctl` (status, change, delete). `ipcs -q` lists them.
  - A message is a small record `{ long mtype; char mtext[80]; }` = a **type number** (positive, your choice) plus up to 80 characters of text.
  - Flags: `MSG_NOERROR` = cut messages that are too long instead of failing; `IPC_NOWAIT` = return immediately instead of waiting if there's no message.
- **POSIX:** `mq_open`, `mq_send`, `mq_receive` (and "timed" versions that give up after a while), `mq_getattr`/`mq_setattr`, `mq_notify` (get told when a message arrives), `mq_close`, `mq_unlink`. They appear in **`/dev/mqueue`**.

### 4.3 Pipes
A **pipe** is a **one-way** channel between **two** processes: one writes into one end, the other reads from the other end, in **FIFO** order, like a tube you drop notes into. (The shell's `|` from [[OS 04 HDD, SSD and RAID#5. Shell (sheet 4) counting, date, aliases, find|OS 04 §5]] is exactly this.)

| | **Anonymous pipe** | **Named pipe (FIFO)** |
|---|---|---|
| Created by | the system call `pipe()`: the kernel makes an inode and **two file descriptors** (OS 07 [[#5.4 Mutex\|§5.4]]), one for each end | `mkfifo("<path>", permissions)`: it appears **as a file** in the folder tree (`ls -l` shows type `p`) |
| Who can use it | only **related** processes: children made by `fork()` **inherit** the parent's file descriptors (OS 07 [[#3.1 Resource graphs\|§3.1]]) | **any** process that knows its name |
| Lifetime | **disappears** when the last process using it ends | **stays** until deleted |
| Size (Linux) | 65 536 bytes by default, adjustable | fixed by the kernel |

- **Both:** **one-way** (two-way talk needs **two** pipes), FIFO, limited capacity. **Pipe full → the writer is blocked; pipe empty → the reader is blocked.** The **OS** ensures mutual exclusion. `PIPE_BUF` = the largest write that's guaranteed atomic ([[#0.4 Atomic|§0.4]]), usually 4096 bytes.
- Watching them: `lsof` (*list open files*) `| grep pipe`, or `/proc/<PID>/fd` (a process's open file descriptors).

### 4.4 Sockets
- A **socket** is a communication endpoint that works **in both directions at once** (**full duplex**) and, unlike everything above, **across the network** between different computers. (The CompNet notes cover networks; you only need the basics here.)
- The OS manages the sockets. They're addressed by **port numbers** (a number identifying a program on a computer, like a flat number in a building): mostly picked **randomly by the OS**, except **well-known** ones for standard services: web (HTTP) 80, email (SMTP) 25, Telnet 23, SSH 22, FTP 21.
- Sockets can be **blocking** (wait until data is there) or **non-blocking**. Almost every OS supports them → **portable**.

**Two kinds:**

| | **Datagram socket** (connectionless) | **Stream socket** (connection-oriented) |
|---|---|---|
| Protocol | **UDP** | **TCP** |
| Picture | postcards: just send | a phone call: connect first |
| Pro | **faster** (less overhead) | **reliable**: nothing lost, everything in order |
| Con | messages can **arrive in the wrong order or get lost** | **slower** |
| Client's steps | `socket` → `sendto` / `recvfrom` → `close` | `socket` → **`connect`** → `send` / `recv` → `close` |
| Server's steps | `socket` → **`bind`** (claim a port) → `sendto` / `recvfrom` → `close` | `socket` → `bind` → **`listen`** (open a waiting line for callers) → **`accept`** (pick up the first caller) → `send` / `recv` → `close` |

- `shutdown()` closes **one or both directions** of a connection but keeps the socket's file descriptor; `close()` releases it. `netstat -n` and `lsof | grep socket` list sockets.

### 4.5 The comparison table, decoded

| | Shared memory | Message queues | Anonymous pipes | Named pipes | Sockets |
|---|---|---|---|---|---|
| Memory- or message-based | **memory** | message | message | message | message |
| Both directions? | yes | yes | no (one-way) | no (one-way) | yes |
| Only for related processes? | no | no | **yes** (inherited via fork) | no | no |
| Between different computers? | no | no | no | no | **yes** |
| Survives with no process attached? | **yes** | **yes** | no | **yes** | no |
| OS synchronizes automatically? | **no** | yes | yes | yes | yes |

- **Why message-based is often nicer:** the **OS handles synchronization**; it works **between computers** that share no memory; and it's more **portable**.
- (Storage can also be shared across a network with **NFS** or **SMB**, the protocols behind network drives, but then the synchronization problem is back.)

---

## 5. Cooperation: semaphores and mutexes

### 5.1 Semaphores (Dijkstra, 1965)
**Picture a car park with a counter at the entrance showing the free spaces:**
- A car arriving looks at the counter: if it's **0**, the car **waits** in a queue; if it's **above 0**, the counter goes **down by 1** and the car drives in.
- A car leaving makes the counter go **up by 1**; if cars are waiting, **one of them** is let in (and its arrival then counts the counter down again).

That's a **semaphore**: a **counter lock S** for **managing limited resources** and **protecting critical sections**, with two **atomic** operations ([[#0.4 Atomic|§0.4]]):
- **P(S)** (Dutch *proberen*, "to try"): if COUNT = 0 → the process is **blocked**; if COUNT > 0 → **COUNT − 1** and it continues.
- **V(S)** (Dutch *verhogen*, "to raise"): **COUNT + 1**; if processes are waiting, **one is woken** (it then completes its P, decrementing again).
- Its data: **COUNT** (a non-negative whole number: how many may pass right now) and a **waiting room** of blocked processes.
- **Initialisation:** create the semaphore and set a starting COUNT (≥ 0).
- **Semaphore vs. lock:** a semaphore may let **several** processes through (up to COUNT); a lock lets **only one**.
- **Binary semaphore** = a semaphore **started at 1** → at most **one** process at a time (a lock).

### 5.2 Producer/consumer
**The situation:** a **producer** creates data and puts it into a **buffer with limited space** (say 10 slots); a **consumer** takes data out. Like a bakery shelf: the baker fills it, customers empty it.
- Rules: only one may touch the shelf at a time (**mutual exclusion**); shelf **full** → the baker waits; shelf **empty** → the customer waits.

**Three semaphores:**
- **`empty`** = number of **free** slots, starts at **10** (the capacity). The producer **P**s it before inserting (takes a free slot; waits if 0 = full). The consumer **V**s it after removing (one more free slot).
- **`filled`** = number of **occupied** slots, starts at **0**. The producer **V**s it after inserting; the consumer **P**s it before removing (waits if 0 = empty).
- **`mutex`** = a **binary semaphore** (starts at 1) guarding the buffer itself.
- Note that `empty` and `filled` are used **in mirror image**.

**The code, line by line** (producer left, consumer right):
- Producer: make a data packet → `P(empty)` (wait for a free slot) → `P(mutex)` (enter the buffer) → insert → `V(mutex)` (leave) → `V(filled)` (announce one more packet).
- Consumer: `P(filled)` (wait for a packet) → `P(mutex)` (enter) → remove → `V(mutex)` (leave) → `V(empty)` (announce a free slot) → use the packet.

**Why the order matters:** always **P(empty)/P(filled) first, then P(mutex)**. If the producer grabbed the mutex first and **then** found the buffer full, it would sleep **while holding the mutex**. The consumer could then never get in to free a slot → **deadlock** ([[#3. Problems caused by blocking starvation and deadlock|§3]]: hold and wait, circular wait).

### 5.3 Semaphores in Linux
- **System V** semaphores extend Dijkstra's: P and V may change the counter by **more than 1**; several operations on **different** semaphores can be done **atomically together**; semaphores come in **groups (arrays)** listed in a semaphore table. Functions: `semget` (create/open a group) · `semctl` (read/change/delete) · `semop` (do P and V). `ipcs -s` lists them.
- **POSIX:** `sem_init` (unnamed) or `sem_open` (named), with a starting value · **`sem_post` = V** · **`sem_wait` = P** (blocking); `sem_trywait` (don't wait), `sem_timedwait` (wait at most a while) · `sem_getvalue` · `sem_destroy`, `sem_close`, `sem_unlink`. Named ones appear as `/dev/shm/sem.<name>`.
- **The demo:** a parent and child each print a letter (A and B) one at a time. **With** semaphores they alternate perfectly: `ABABABABAB`. Without them, the order depends on the scheduler: something like `ABBABABABA`, or `AAAAABBBBB`.

### 5.4 Mutex
- A **mutex** (*mutual exclusion*) = a **simplified semaphore without counting**: only **two states, locked and unlocked**. Same function as a **binary semaphore**.
- Implementations: the C standard library (`mtx_lock` ≈ P, `mtx_unlock` ≈ V, `mtx_trylock`), **POSIX threads** (`pthread_mutex_lock`, `_unlock`, `_trylock`), Solaris (`mutex_lock`).
- Mainly for **threads within one process** ([[#0.1 Threads|§0.1]]); between processes only if the mutex lives in shared memory.

### 5.5 Seeing and deleting IPC objects
- **`ipcs`** lists System V shared memory (`-m`), message queues (`-q`) and semaphores (`-s`).
- **`ipcrm`** deletes them, by ID or by key (the options are listed in the original).
- POSIX objects are simply files in **`/dev/shm`** and **`/dev/mqueue`**.

---

## ✍️ The practice questions, decoded
**1–12** are the material above: 1 → [[#1. Critical sections and race conditions|§1]] · 2 → [[#2. Synchronization signaling and locking|§2–3]] · 3 → [[#3. Problems caused by blocking starvation and deadlock|§3]] · 5 → [[#4.1 Shared memory (memory-based)|§4.1]] · 6 → [[#4.2 Message queues|§4.2–4.3]] · 7 → [[#4.4 Sockets|§4.4]] · 8–9 → [[#4.5 The comparison table, decoded|§4.5]] · 10 → [[#5. Cooperation semaphores and mutexes|§5]] · 11 → [[#5.5 Seeing and deleting IPC objects|§5.5]] · 12 → [[#5.2 Producer/consumer|§5.2]].

**4. The matrix task, step by step:** $E = (8\ 6\ 7\ 5)$.
- Held: P1 (2 1 0 0), P2 (3 1 0 4), P3 (0 2 1 1) → column sums (5 4 1 5) → $A = (3\ 2\ 6\ 0)$.
- P1 wants (3 2 4 5): needs 5 of type 4, 0 free → no. P3 wants (4 3 5 4): too much of types 1, 2, 4 → no. **P2 wants (1 1 2 0)** → fits → returns (3 1 0 4) → $A = (6\ 3\ 6\ 4)$.
- **P3's (4 3 5 4)** now fits → returns (0 2 1 1) → $A = (6\ 5\ 7\ 5)$.
- **P1's (3 2 4 5)** fits → all done → **no deadlock**. (At the end, A = E: everything is free again, a good check.)

**13. The warehouse, decoded.** A **supplier** brings 3 packages at a time; deliverer **X** picks up 2, deliverer **Y** 1. Rules: one person at a time through the **gate**; one deliverer at a time in the **outgoing** section; supplier and a deliverer may work simultaneously; capacity 10; starts empty; no deadlocks.
- **Semaphores:** `gate = 1` (a lock for the gate), `outgoing = 1` (a lock for the outgoing section), `empty = 10` (free places), `occupied = 0` (packages present). (`empty`/`occupied` are the producer/consumer pair of [[#5.2 Producer/consumer|§5.2]].)
- **Supplier:** pass the gate (P(gate), walk through, V(gate)) → `P(empty)` three times (reserve 3 places, waiting if the store is too full) → unload → `V(occupied)` three times → leave through the gate.
- **Deliverer X:** gate → `P(outgoing)` (enter the outgoing section alone) → `P(occupied)` twice (take 2 packages, waiting if fewer are there) → `V(empty)` twice → `V(outgoing)` → gate. **Y:** the same with once.
- **No deadlock:** nobody **holds the gate while waiting** inside (it's released right after passing), and the supplier doesn't need `outgoing`, so it can work alongside a deliverer.

**14–16: the shell scripts, decoded.**
- **14:** `/dev/zero` is a special file that produces **endless zero bytes**. The `awk` one-liner makes a random whole number between 128 and 512 (`srand()` seeds the random generator, `rand()` gives a fraction between 0 and 1, `int()` cuts off decimals). `dd if=/dev/zero of=… bs=N count=1K` copies 1024 blocks of N bytes from the zero source into the file = N KB of zeros ([[OS 06 File Systems#5.4 Reading a FAT32 boot sector (slide example, 35 MB image)|OS 06 §5.4]]). The shorter alternative: `$((RANDOM % 385 + 128))` (OS 08 [[#0.3 System V vs. POSIX|§0.3]]).
- **15:** first check whether `$1` exists, and whether it's a directory (`-d`), a symlink (`-L`) or a normal file (`-f`) (OS 07 Practice 20). `select auswahl in ZIP ARJ … Beenden` shows a **numbered menu** and puts the choice into `auswahl` ("selection"); `case` then runs the matching compression program: **zip, arj, rar, gzip, bzip2** are different compression formats (making files smaller). `ls -lh $1* | awk '{print $9, $5}' | column -t` lists the original and compressed files with their sizes in neat columns. A file of zeros compresses to almost nothing.
- **16 (file browser):** a loop shows a `select` menu of `..` (the folder above) and every entry (`*`); choosing a folder `cd`s into it, choosing a file leaves the loop. For the file, it prints the name, then `wc -m/-l/-w` (characters, lines, words; [[OS 04 HDD, SSD and RAID#5. Shell (sheet 4) counting, date, aliases, find|OS 04 §5]]) and `file -b` (a guess of the content type).

## ✅ The "Can I…?" list, decoded
Critical sections, race conditions → [[#1. Critical sections and race conditions|§1]] · busy waiting vs. signal/wait, signaling vs. locking → [[#2. Synchronization signaling and locking|§2]] · starvation, deadlock, Coffman → [[#3. Problems caused by blocking starvation and deadlock|§3]] · resource graphs, matrix detection → [[#3.1 Resource graphs|§3.1–3.2]] · shared memory, queues, pipes, sockets → [[#4. Communication between processes|§4]] · comparison table → [[#4.5 The comparison table, decoded|§4.5]] · semaphores, binary, mutex, System V vs. POSIX, `ipcs` → [[#5. Cooperation semaphores and mutexes|§5]] · producer/consumer and warehouse → [[#5.2 Producer/consumer|§5.2]], Practice 13.

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Atomic | can't be interrupted halfway |
| Binary semaphore | semaphore starting at 1: one at a time |
| Busy waiting (spinlock, polling) | checking again and again in a loop |
| Coffman conditions | mutual exclusion, hold and wait, no preemption, circular wait |
| Critical / uncritical section | code reading and writing shared data / only reading or not touching it |
| Datagram / stream socket | UDP (fast, unreliable) / TCP (reliable, slower) |
| Deadlock | everyone waiting for something another holds |
| E, A, C, R | existing, available, current allocation, request |
| FIFO (named pipe) | pipe that exists as a file |
| IPC | interprocess communication |
| `ipcs` / `ipcrm` | list / delete System V IPC objects |
| Lock / lock file | let only one in / a file used as a lock |
| `lsof` | list open files |
| Matrix / vector | table of numbers / row of numbers |
| Message queue | FIFO list of messages |
| Mutex | lock with two states (= binary semaphore) |
| Mutual exclusion | never two in the critical section at once |
| P / V | semaphore: try to decrement (may block) / increment (may wake) |
| Pipe (anonymous) | one-way channel between related processes |
| Port, well-known port | number identifying a program on a computer; standard ones (80 web…) |
| POSIX / System V | two families of IPC functions |
| Producer/consumer | filling and emptying a limited buffer safely |
| Race condition | result depends on unlucky timing |
| Resource graph | circles (processes), rectangles (resources), arrows |
| Semaphore | counter lock with P and V |
| Shared memory segment | memory visible to several processes |
| SIGSTOP / SIGCONT, SIGUSR1/2 | stop / resume signals; free-to-use signals |
| Signal and wait | sleeping until woken by a signal |
| Signaling vs. locking | fixing an order vs. only preventing overlap |
| Socket | network-capable, two-way communication endpoint |
| Starvation | waiting forever because a lock is never released |
| Therac-25 | radiation machine harmed by a race condition |
| Thread | lightweight process sharing its process's memory |

---
➡️ Now open [[OS 09 Synchronization, Deadlocks and IPC]] and read it from the top. Next companion: [[OS 10 Virtualization - Clueless]]
