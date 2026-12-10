---
title: Critical Sections, Race Conditions, Signaling, Locking, Deadlocks, IPC (Shared Memory, Message Queues, Pipes, Sockets), Semaphores, Mutexes
aliases:
  - OS 09
course: Operating Systems
code: OS 09
type: note
lecture: 9
source: WS2627/OpSys/Slides/bts_WS2627_slideset_09_en.pdf
sheet: 9
status:
up: "[[00 OpSys Plan]]"
prev: "[[OS 08 Scheduling]]"
next: "[[OS 10 Virtualization]]"
clueless: "[[OS 09 Synchronization, Deadlocks and IPC - Clueless]]"
tags:
  - os
  - note
---

# OS 09 — Synchronization, Deadlocks, Communication and Cooperation

> [!nav] ↑ [[00 OpSys Plan|Plan]] · ← [[OS 08 Scheduling|OS 08]] · → [[OS 10 Virtualization|OS 10]] · 🐣 [[OS 09 Synchronization, Deadlocks and IPC - Clueless|Clueless version]]

> [!abstract] The big picture
> Processes must **interact**: call each other, wait for each other, coordinate. Interprocess communication (IPC) has two aspects:
> - **Temporal aspect = synchronization**, the most elementary form. Communication and cooperation **need** it to get correct results.
> - **Functional aspect = communication and cooperation.**
>
> **Synchronization:**
> - **Critical sections** (read **and write** on shared data) must not overlap, or a **race condition** occurs.
> - **Signaling** fixes an **execution order**.
> - **Locking (blocking)** only makes sure critical sections **don't overlap**.
> - Blocking can cause **starvation** and **deadlocks** (4 Coffman conditions). Deadlocks are detected with **resource graphs** or **matrices**.
>
> **Communication:** **shared memory** (memory-based), **message queues, pipes (anonymous / named) and sockets** (message-based).
> **Cooperation:** **semaphores** (Dijkstra's counter lock with **P** and **V**) and **mutexes** (= binary semaphores).

> [!info] Exam focus
> - ==Deadlock detection with matrices==: compute the ==available vector==, then repeatedly find a process whose request fits, free its allocation, and so on. Practise until it is mechanical.
> - ==Producer/consumer with semaphores== (empty / filled / mutex, initial values, the order of P and V), and the ==warehouse== semaphore task.
> - The ==IPC comparison table== (bidirectional? related? across systems? persistent? automatic sync?), memory- vs. message-based.
> - Definitions: critical section, race condition (why hard to find), busy waiting vs. signal/wait, signaling vs. blocking, starvation, the 4 deadlock conditions, semaphore vs. lock, binary semaphore, mutex; `ipcs` / `ipcrm`.

---

## 1. Critical sections and race conditions
- **Threads:** they have the same problems and solutions. Only the communication *between threads of one process* is easy, because they **share an address space**.

> [!definition] Critical vs. uncritical section
> - **Uncritical section:** no access to shared data, or **only reads**.
> - **Critical section:** **read and write** operations on **shared data**. **Critical sections must not be processed by several processes at the same time.**
> - → For shared memory the OS must provide **mutual exclusion**.

^def-critical-vs-uncritical-section

> [!example]- Print spooler (shared variable `in` = next free slot)
> | Process X | Process Y |
> |---|---|
> | `next_free_slot = in;` → 16 | |
> | *process switch* | |
> | | `next_free_slot = in;` → 16 |
> | | store record in slot 16 |
> | | `in = next_free_slot + 1;` → 17 |
> | | *process switch* |
> | store record in slot **16** (overwrites Y!) | |
> | `in = 17` | |
>
> The spooler directory is **consistent**, but **Y's entry was overwritten by X and is lost**. This is a **race condition**.

> [!definition] Race condition
> An **unintended race of 2 processes that want to modify the same record**. The **result depends on the order or timing of other events**.
> - **Why hard to locate and fix:** the symptoms depend on different events. They can **differ or disappear with each test run**.
> - **How to avoid:** the **semaphore concept** (§6).
> - Real case, **Therac-25** (mid-1980s, a radiation therapy device): a race between the control process and the UI process. It happened only with a **fast input correction within an 8-second window**, which testers weren't fast enough to trigger. Patients received **up to 100× the radiation dose**.

^def-race-condition

---

## 2. Synchronization: signaling and locking
### 2.1 Signaling = specifying an execution order
- Example: section X of P_A **must run before** section Y of P_B. `signal` announces "P_A finished X"; P_B may have to `wait` for it.

| | **Busy waiting** (spinlock, polling) | **Signal and wait** (passive waiting) |
|---|---|---|
| How | P_B **repeatedly checks** a signal variable `s` (it could even be a local file); `signal` sets `s`, and `wait` loops until `s` is set, then resets it | P_B is **blocked** until P_A has finished X |
| Advantage | simple | **no CPU time wasted** |
| Drawback | **wastes CPU resources**: the waiting occupies the CPU at regular intervals | **only a single process can wait** |
| Linux | | **`sigsuspend`** blocks until another process sends a signal (usually **SIGUSR1/SIGUSR2**) with **`kill`**; alternatives are `pause` and `sleep` |

### 2.2 Locking (blocking) = protecting critical sections
- When the order doesn't matter, only that critical sections **don't overlap**, use **lock / unlock**.
- Linux options:
  1. Use the signals **SIGSTOP (No. 19)** to stop another process and **SIGCONT (No. 18)** to reactivate it.
  2. Use a **local file as the lock**. Before its critical section, a process tries to **open the file exclusively** (`open`/`fopen`).
     - If that fails, it either **sleeps and retries** (busy waiting)
     - or **pauses** itself and waits to be woken by a signal from the holder (passive waiting).

> [!warning] Signaling vs. blocking (classic question)
> - **Signaling specifies the execution order** (X of P_A before Y of P_B).
> - **Blocking secures critical sections.** The **order is not specified**; it is only ensured that the critical sections **don't overlap**.

---

## 3. Problems caused by blocking: starvation and deadlock
> [!definition] Starvation and deadlock
> - **Starvation:** a process **never removes its lock**, so the others **wait infinitely long**.
> - **Deadlock:** several processes **wait for resources locked by each other**. Since all of them wait forever, **no one can trigger the event that would resolve it**.

^def-starvation-and-deadlock

> [!definition] The 4 conditions (Coffman et al., 1971): a deadlock can only arise if all hold
> 1. **Mutual exclusion:** at least one resource is **non-sharable**; it is either held by exactly 1 process or free.
> 2. **Hold and wait:** a process holding at least 1 resource **requests additional resources** held by others.
> 3. **No preemption:** the OS **can't take resources away**; only the holder releases them voluntarily.
> 4. **Circular wait:** a **cyclic chain** of processes where each requests a resource held by the next.
>
> **If one condition is not fulfilled, no deadlock can occur.**
> Distractors on the sheet (all wrong): recursive calls, more than 128 blocked processes, frequent calls, iterative programming, nested loops, queues.

^def-the-4-conditions-coffman-et-al-1971-a-de

### 3.1 Resource graphs
- **Processes = circles**, **resources = rectangles**.
  - **Process → resource:** the process is **blocked, waiting for** the resource.
  - **Resource → process:** the process **occupies** the resource.
- A **cycle** means a deadlock.
- **Drawback:** only **single instances** of resources can be represented. With several copies of a resource class, use **matrices**.

### 3.2 Deadlock detection with matrices
- **Existing resource vector E:** how many resources of each class exist.
- **Available resource vector $A$:** how many are **free**. **$A = E - (\text{column sums of } C)$.**
- **Current allocation matrix $C$:** row $i$ = what process $i$ **holds**.
- **Request matrix $R$:** row $i$ = what process $i$ **still wants**.

> [!definition] Algorithm
> 1. Compute **$A = E - \sum \text{rows of } C$**.
> 2. Find a process whose **request row $\leq A$ in every column**. That process **is not blocked**: it runs, finishes and **releases its allocation**, so **$A = A + \text{its row of } C$**. Cross it out.
> 3. Repeat. If **all processes** can be crossed out → **no deadlock**. If at some point **no remaining process fits** → **those remaining processes are deadlocked**.

^def-algorithm

> [!example]- Slide example (Tanenbaum)
> $E = (4\ 2\ 3\ 1)$, $C = \begin{pmatrix} 0 & 0 & 1 & 0 \\ 2 & 0 & 0 & 1 \\ 0 & 1 & 2 & 0 \end{pmatrix}$, $R = \begin{pmatrix} 2 & 0 & 0 & 1 \\ 1 & 0 & 1 & 0 \\ 2 & 1 & 0 & 0 \end{pmatrix}$.
> - $\sum C = (2\ 1\ 3\ 1)$ → **$A = (2\ 1\ 0\ 0)$**.
> - P1 needs class 4 (0 free) → blocked. P2 needs class 3 (0 free) → blocked. **P3 (2 1 0 0) fits** → runs.
> - P3 releases (0 1 2 0) → **$A = (2\ 2\ 2\ 0)$** → **P2 (1 0 1 0) fits**.
> - P2 releases (2 0 0 1) → **$A = (4\ 2\ 2\ 1)$** → **P1 (2 0 0 1) fits** → **no deadlock**.

### 3.3 Conclusion about deadlocks
- Sometimes deadlocks are **tolerated**. It depends on how important the system is: one deadlock in 5 years doesn't matter in a system that crashes weekly for other reasons.
- Detection is **complicated and causes overhead**.
- **Every OS can deadlock**, e.g. with a **full process table** (no new processes) or **all inodes allocated** (no new files or directories). The probability is low but $\neq 0$. This is accepted because the alternative restrictions (only 1 process, only 1 open file, more overhead) would be worse.

---

## 4. Communication of processes
### 4.1 Shared memory (memory-based communication)
- **Shared memory segments** are memory areas **in the address space of several processes**.
- **The processes must coordinate their accesses themselves** and ensure mutual exclusion. A receiver must not read before the sender's current write is finished. Without careful coordination → **inconsistencies**.
- **In all other IPC forms the OS synchronizes the accesses**; here it **doesn't**.
- **Shared memory table** (Linux/UNIX kernel): information about every segment, namely **start address, size, owner (user and group) and privileges**. A segment is addressed by its **index in this table**.
- **Persistence:**
  - A segment that **no process has attached** is **not erased automatically**. That is an advantage.
  - **After a reboot, the segments and their contents are lost.**
- **System V calls:** **`shmget`** (create or access) · **`shmat`** (attach) · **`shmdt`** (detach) · **`shmctl`** (status, modify, **erase** with `IPC_RMID`). Shown by `ipcs -m`; the `nattch` column counts the attached processes.
- **POSIX:** `shm_open` · `ftruncate` (size) · `mmap` (attach) · `munmap` (detach) · `close` · `shm_unlink` (erase). The segments appear in **`/dev/shm`**.
- Example: `shmget(12345, 20, IPC_CREAT | 0600)`. Key 12345 shows up as `0x00003039` in `ipcs`.

### 4.2 Message queues
- **Linked lists of messages**, working by **FIFO**. The retrieval order can be controlled: **System V selects by message type**, **POSIX uses message priorities**.
- **Benefit:** messages **stay available after the creating process terminates**.
- **System V:** **`msgget`** (create or access) · **`msgsnd`** (send) · **`msgrcv`** (receive) · **`msgctl`** (status, modify, erase). Shown by `ipcs -q`.
  - The message struct is `{ long mtype; char mtext[80]; }`. **mtype is a positive integer** chosen by the user.
  - Flags for `msgrcv`: **`MSG_NOERROR`** truncates messages that are too long; **`IPC_NOWAIT`** returns instead of blocking when no message exists.
- **POSIX** (`mqueue.h`):
  - `mq_open`; `mq_send` / `mq_timedsend` (blocking); `mq_receive` / `mq_timedreceive` (blocking);
  - `mq_getattr` / `mq_setattr`; `mq_notify`; `mq_close`; `mq_unlink`.
  - The queues appear in **`/dev/mqueue`**.

### 4.3 Pipes
| | **Anonymous pipe** | **Named pipe (FIFO)** |
|---|---|---|
| Created by | system call **`pipe()`**: the kernel creates an **inode and 2 file descriptors**; access with `read()` / `write()` | **`mkfifo("<path>", perms)`** creates a file-system entry (`ls -l` shows type **`p`**) |
| Who can use it | **only closely related processes** (via `fork()`, since children **inherit the file descriptors**) | **any process that knows the name** |
| Lifetime | **erased when the last process using it terminates** | **not erased automatically** |
| Size (Linux) | default **65 536 B**, changeable with `fcntl(F_SETPIPE_SZ)`; max in `/proc/sys/fs/pipe-max-size` (usually 1 MB) | set by the kernel (usually 65 536 B), **not changeable**; `PIPE_BUF` = atomic write size, usually 4096 B (page size) |

- Common to both:
  - A pipe is a **buffered, unidirectional** channel **between 2 processes**. Two-way communication needs **2 pipes**.
  - It works by **FIFO** and has **limited capacity**.
  - **Pipe full → the writer is blocked. Pipe empty → the reader is blocked.**
  - The **OS ensures mutual exclusion**.
- Monitor them with `lsof | grep pipe`, `lsof -n -P | grep <PID>`, or `/proc/<PID>/fd`.

### 4.4 Sockets
- A **full-duplex** alternative to pipes and shared memory, which **allows IPC in distributed systems** (across computer boundaries).
  - The OS manages all sockets and their connection information.
  - Communication goes through **ports**. These are assigned **randomly by the OS**, except the well-known ones: HTTP 80, SMTP 25, Telnet 23, SSH 22, FTP 21.
  - Sockets can be used **blocking (synchronous) or non-blocking (asynchronous)**.
  - Supported by almost all OSs → **better portability**.

| | **Connectionless = datagram socket** | **Connection-oriented = stream socket** |
|---|---|---|
| Protocol | **UDP** | **TCP** |
| Advantage | **higher data rate** (less protocol overhead) | **reliable**: segments can't get lost and arrive **in order** |
| Drawback | segments may **arrive out of order or get lost** | **lower data rate** (more overhead) |
| Client | `socket` → `sendto`/`recvfrom` → `close` | `socket` → **`connect`** → `send`/`recv` → `close` |
| Server | `socket` → **`bind`** → `sendto`/`recvfrom` → `close` | `socket` → **`bind`** → **`listen`** (queue for connection requests) → **`accept`** (takes the first request) → `send`/`recv` → `close` |

- `shutdown()` ends one or both directions (`SHUT_RD`, `SHUT_WR`, `SHUT_RDWR`) but, unlike `close()`, **doesn't release the file descriptor**. Overview: `netstat -n`, `lsof | grep socket`.

### 4.5 Comparison (learn this table)
| | Shared memory | Message queues | Anonymous pipes | Named pipes | Sockets |
|---|---|---|---|---|---|
| Memory- or message-based | **memory** | message | message | message | message |
| Bidirectional | **yes** | **yes** | no | no | **yes** |
| Processes must be related | no | no | **yes** | no | no |
| Across system boundaries | no | no | no | no | **yes** |
| Remain intact without a bound process | **yes** | **yes** | no | **yes** | no |
| Automatic synchronization | **no** | yes | yes | yes | yes |

- **Advantages of message-based over memory-based communication:**
  - the **OS synchronizes** the accesses, which is comfortable;
  - it **works in distributed systems without shared memory**;
  - **better portability**.
- Storage can also be shared over the network (NFS, SMB), which allows memory-based communication between separate systems. The synchronization problem exists there too.

---

## 5. Cooperation: semaphores and mutexes
### 5.1 Semaphore (Dijkstra, 1965)
> [!definition] Semaphore
> A **counter lock S** for **managing limited resources and protecting critical sections**. It has two **atomic (indivisible, uninterruptible)** operations:
> - **P(S)**, from Dutch *proberen* = try (to reduce): if **$\text{COUNT} = 0$ → the process is blocked**; if **$\text{COUNT} > 0$ → $\text{COUNT} - 1$** and the process passes.
> - **V(S)**, from *verhogen* = raise: **COUNT + 1**. If processes are in the waiting room, **one is unblocked**; it then continues its P operation, which first decrements the counter again.
>
> Data structures:
> - **COUNT**, a non-negative integer = how many processes can pass now without blocking;
> - a **waiting room** of blocked processes, which the OS moves to ready when they may pass.
>
> **Initialization:** create a new semaphore (or open an existing one) and set **a non-negative initial value**.

^def-semaphore

> [!warning] Semaphore vs. lock
> A semaphore **may allow several processes** into the critical section, up to the counter value. **A lock lets only one process** in at a time.

- **Binary semaphore:** **initialized with 1**, so **at most one process** is in the critical section (e.g. `mutex` in producer/consumer).

### 5.2 Producer/consumer
- A producer puts data into a **buffer of limited capacity**, which reduces the consumer's waiting; the consumer removes it.
  - **Mutual exclusion is mandatory.**
  - **Buffer full → the producer blocks. Buffer empty → the consumer blocks.**
- Three semaphores:
  - **`empty`** = number of **empty slots**, initially the **capacity** (e.g. 10). The producer **P**s it, the consumer **V**s it. $\text{empty} = 0$ → buffer full → producer blocked.
  - **`filled`** = number of **occupied slots**, initially **0**. The producer **V**s it, the consumer **P**s it. $\text{filled} = 0$ → buffer empty → consumer blocked.
  - **`mutex`** = binary semaphore, initially **1**, for mutual exclusion on the buffer.
- `empty` and `filled` are used **in opposite directions**.

```c
semaphore filled = 0;   // occupied slots
semaphore empty  = 10;  // free slots (= capacity)
semaphore mutex  = 1;   // access to the buffer

void producer(void) {               void consumer(void) {
  while (TRUE) {                      while (TRUE) {
    createDatapacket(data);             P(filled);   // wait for data
    P(empty);    // wait for space      P(mutex);    // enter CS
    P(mutex);    // enter CS            removeDatapacket(data);
    insertDatapacket(data);             V(mutex);    // leave CS
    V(mutex);    // leave CS            V(empty);    // one more free slot
    V(filled);   // one more packet     consumeDatapacket(data);
  }                                   }
}                                   }
```

> [!warning] Order matters
> **Always P(empty) / P(filled) first, then P(mutex).** If the producer did `P(mutex)` before `P(empty)` on a full buffer, it would block **while holding the mutex**, so the consumer could never enter → **deadlock**.

### 5.3 Semaphores in Linux
- **System V** semaphores differ from Dijkstra's:
  - **P and V can change the counter by more than 1**;
  - **several operations on different semaphores can be done atomically**;
  - there is a **semaphore table** with references to **arrays (groups) of semaphores**, addressed by table index + position in the group.
- System V calls: **`semget`** (create or open a semaphore or group) · **`semctl`** (read or modify the value, erase) · **`semop`** (do P and V). Shown by `ipcs -s`.
- **POSIX** (`semaphore.h`):
  - `sem_init` (unnamed) / `sem_open` (named) with an initial value;
  - **`sem_post` = V**;
  - **`sem_wait` = P** (blocking), `sem_trywait` (non-blocking), `sem_timedwait` (timeout);
  - `sem_getvalue`; `sem_destroy` (unnamed); `sem_close` / `sem_unlink` (named).
  - Named semaphores appear in **`/dev/shm/sem.<name>`**.
- Demo: parent and child print A and B, one character at a time.
  - With semaphores: **`ABABABABAB`**.
  - Without them, but with sleep: e.g. `ABBABABABA`.
  - Without semaphores and without sleep: usually `AAAAABBBBB`.

### 5.4 Mutex
- A **simplified semaphore without counting**, for critical sections that **only one process may enter at a time**.
  - **Only 2 states: occupied and not occupied.**
  - **Same functionality as a binary semaphore.**
- Implementations:
  - C standard library: `mtx_lock` ("P"), `mtx_unlock` ("V"), `mtx_trylock`, …
  - **POSIX threads:** `pthread_mutex_lock` / `unlock` / `trylock` / …
  - Solaris: `mutex_lock`, …
- **Focus: threads of one process** (intra-process). Between processes only via a shared memory segment.

### 5.5 Monitoring and erasing IPC objects
- **`ipcs`** shows System V shared memory (`-m`), message queues (`-q`) and semaphores (`-s`).
- **`ipcrm`** erases them: `ipcrm [-m shmid] [-q msqid] [-s semid] [-M shmkey] [-Q msgkey] [-S semkey]`.
- POSIX objects are inspected and erased in **`/dev/shm`** (segments, semaphores) and **`/dev/mqueue`** (queues).

---

## ✍️ Practice (exercise sheet 9, answers hidden)
> [!question]- 1. What is a critical section? A race condition? Why are race conditions hard to find, and how are they avoided?
> **Critical section:** read **and write** on shared data; it must not be processed by several processes at the same time. **Race condition:** an unintended race of 2 processes modifying the same record; the result depends on order or timing. **Hard to find:** the symptoms depend on events and **differ or vanish per test run**. **Avoid:** **semaphores**.

> [!question]- 2. Advantage of signal and wait over busy waiting? Two problems caused by blocking? Signaling vs. blocking?
> Busy waiting **wastes CPU time** by checking repeatedly; with signal/wait the waiter is **blocked**, which means less CPU load. Problems: **starvation and deadlock**. **Signaling specifies the execution order; blocking only ensures critical sections don't overlap** (the order is unspecified).

> [!question]- 3. Mark the four deadlock conditions: recursive calls, hold and wait, mutual exclusion, > 128 blocked processes, frequent calls, iterative programming, nested for loops, circular wait, no preemption, queues.
> **Mutual exclusion, hold and wait, no preemption, circular wait.**

> [!question]- 4. Deadlock detection: E = (8 6 7 5). C = [2 1 0 0 / 3 1 0 4 / 0 2 1 1]. R = [3 2 4 5 / 1 1 2 0 / 4 3 5 4]. Deadlock?
> $\sum C = (5\ 4\ 1\ 5)$ → **$A = (3\ 2\ 6\ 0)$**.
> - P1 needs 5 of class 4 → no. P3 needs 3 of class 2 and 4 of class 4 → no. **P2 (1 1 2 0) fits** → $A = (3\ 2\ 6\ 0) + (3\ 1\ 0\ 4) = \mathbf{(6\ 3\ 6\ 4)}$.
> - **P3 (4 3 5 4) fits** → $A = (6\ 3\ 6\ 4) + (0\ 2\ 1\ 1) = \mathbf{(6\ 5\ 7\ 5)}$.
> - **P1 (3 2 4 5) fits** → **no deadlock**. (Final $A = E = (8\ 6\ 7\ 5)$.)

> [!question]- 5. What must be considered with shared memory? What does the shared memory table hold? What happens to segments on reboot?
> The processes must **coordinate accesses themselves** (mutual exclusion; don't read before the write is finished), or inconsistencies follow. The table holds **start address, size, owner (user and group) and privileges**. On reboot **the segments and their contents are lost**.

> [!question]- 6. Working principle of message queues? How many processes per pipe? Writing to a full pipe / reading from an empty one? The two kinds of pipes?
> **FIFO.** **2** processes. The writer, respectively the reader, **is blocked**. **Anonymous and named pipes.**

> [!question]- 7. Which IPC method works over ports and networks? Two benefits? Bidirectional? The two socket types?
> **Sockets.** Benefits: **full duplex**, addressed via **port numbers and managed by the OS**, **usable over the network / across OS boundaries**. **Bidirectional: true.** Types: **connectionless (datagram, UDP)** and **connection-oriented (stream, TCP)**.

> [!question]- 8. Memory- or message-based: pipes, message queues, shared memory, sockets?
> Pipes **message**, queues **message**, shared memory **memory**, sockets **message**.

> [!question]- 9. Which IPC forms are bidirectional? Only for closely related processes? Across computer boundaries? Remain intact without a bound process? Without OS-guaranteed synchronization?
> Bidirectional: **shared memory, message queues, sockets**. Related only: **anonymous pipes**. Across computers: **sockets**. Persistent: **shared memory, message queues, named pipes**. No OS synchronization: **shared memory**.

> [!question]- 10. What is a semaphore and its purpose? The two operations? Semaphore vs. lock? Binary semaphore? Mutex, its states, and which semaphore matches it?
> A **counter lock for managing limited resources and protecting critical sections**. **P(S)** tries to decrement (blocks at 0); **V(S)** increments (and wakes one waiter). A semaphore can let **several** processes in; **a lock only one**. **Binary semaphore:** initialized with **1**, so at most one process is in the critical section. **Mutex:** a semaphore without counting, for critical sections with a single process; **2 states: occupied / not occupied**; same as a **binary semaphore**.

> [!question]- 11. Command to list shared memory segments, message queues and semaphores? To erase them?
> **`ipcs`** · **`ipcrm`**

> [!question]- 12. Producer/consumer with a buffer of 10: create the semaphores with initial values and insert the P/V operations.
> `filled = 0`, `empty = 10`, `mutex = 1`.
> Producer: create → **P(empty) → P(mutex)** → insert → **V(mutex) → V(filled)**.
> Consumer: **P(filled) → P(mutex)** → remove → **V(mutex) → V(empty)** → consume.

> [!question]- 13. Warehouse: a supplier brings 3 packages, deliverer X picks 2 and deliverer Y picks 1. Only one person at a time in the gate; only one deliverer in the outgoing section; supplier and a deliverer may work at the same time; capacity 10; empty at the start; no deadlocks. Semaphores and operations?
> Semaphores: **gate = 1, outgoing = 1, empty = 10, occupied = 0**.
> - **Supplier:** P(gate) pass V(gate) · enter incoming section · **P(empty) ×3** · unload 3 · **V(occupied) ×3** · leave · P(gate) pass V(gate).
> - **Deliverer X:** P(gate) pass V(gate) · **P(outgoing)** enter · **P(occupied) ×2** · pick 2 · **V(empty) ×2** · leave **V(outgoing)** · P(gate) pass V(gate).
> - **Deliverer Y:** the same with **P(occupied) ×1 / V(empty) ×1**.
>
> The gate is released right after passing, so nobody holds it while waiting inside → no deadlock. The supplier doesn't need `outgoing`, so it can work at the same time as a deliverer.

> [!question]- 14. Shell: create `/tmp/testdaten/testdata.txt` filled with zeros from `/dev/zero`, random size 128–512 KB.
> ```bash
> VERZEICHNIS=/tmp/testdaten; DATEINAME=testdata.txt
> if [ ! -d $VERZEICHNIS ]; then mkdir $VERZEICHNIS; else echo "existiert schon"; exit 1; fi
> ZUFALLSZAHL=`awk -vmin=128 -vmax=512 'BEGIN{srand(); print int(min+rand()*(max-min+1))}'`
> dd if=/dev/zero of=$VERZEICHNIS/$DATEINAME bs=$ZUFALLSZAHL count=1K
> ```
> `bs=N count=1K` writes $N \times 1024$ bytes $= N$ KB. You could also use `$((RANDOM % 385 + 128))`.

> [!question]- 15. Shell: given a file name, check file / link / directory; for a regular file, offer a `select` menu (ZIP ARJ RAR GZ BZ2 All Exit), compress, and print the original and compressed sizes.
> ```bash
> if [ ! -e $1 ]; then echo "existiert nicht"; exit 1; fi
> if [ -d $1 ]; then echo "Verzeichnis"; exit
> elif [ -L $1 ]; then echo "symbolischer Link"; exit
> elif [ -f $1 ]; then
>   select auswahl in ZIP ARJ RAR GZ BZ2 Alle Beenden; do
>     case $auswahl in
>       ZIP) zip -r $1.zip $1 ;;   ARJ) arj a $1.arj $1 ;;   RAR) rar a $1.rar $1 ;;
>       GZ)  gzip -c $1 > $1.gz ;; BZ2) bzip2 -zk $1 ;;
>       Alle) zip -r $1.zip $1; arj a $1.arj $1; rar a $1.rar $1; gzip -c $1 > $1.gz; bzip2 -zk $1 ;;
>       Beenden) exit ;;
>     esac
>     ls -lh $1* | awk '{print $9, $5}' | column -t; exit
>   done
> fi
> ```
> The sheet uses one function per format (`zip_packen` …) and an `if/elif` on `$auswahl`. The result on a file of zeros: **every compressed file is tiny**, because zeros compress extremely well.

> [!question]- 16. Shell: a file browser with `select`. List `..` and all entries, enter directories (including `..`), and for a file print the name, characters, lines, words and content.
> ```bash
> file=""
> while true; do
>   if [ "$file" == ".." ]; then cd ..
>   elif [ -d $file ]; then cd $file
>   else break; fi
>   select file in ".." *; do break; done
> done
> if [ -f $file ]; then
>   echo $file
>   echo "Zeichen: `wc -m $file | awk '{print $1}'`"
>   echo "Zeilen:  `wc -l $file | awk '{print $1}'`"
>   echo "Wörter:  `wc -w $file | awk '{print $1}'`"
>   echo "Inhalt:  `file -b $file`"
> fi
> ```

## ✅ Can I…?
- [ ] define critical / uncritical sections, mutual exclusion and race conditions (spooler, Therac-25)
- [ ] compare busy waiting vs. signal/wait, and signaling vs. locking; name the Linux tools (sigsuspend, kill, SIGSTOP 19 / SIGCONT 18, lock file)
- [ ] define starvation and deadlock and list the **4 Coffman conditions**
- [ ] read and draw a resource graph; run **matrix deadlock detection** quickly and correctly
- [ ] explain shared memory (table, persistence, shmget/at/dt/ctl, POSIX), message queues (msgget/snd/rcv/ctl, mtype), anonymous vs. named pipes, and UDP vs. TCP sockets with the call sequences
- [ ] reproduce the **IPC comparison table**
- [ ] explain semaphores (P, V, COUNT, waiting room), binary semaphores and mutexes; System V vs. POSIX calls; `ipcs` / `ipcrm`
- [ ] write **producer/consumer** and the **warehouse** solution with correct initial values and P/V order

## 🔗 Sources
Slides: [bts_WS2627_slideset_09_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_09_en.pdf) · Sheet 9 + solution · Previous: [[OS 08 Scheduling]] · Next: [[OS 10 Virtualization]] · [[OS Calculations]] · [[OS Shell Reference]] · [[OS A4 Sheet Draft]]
