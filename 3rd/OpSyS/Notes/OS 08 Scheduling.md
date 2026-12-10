---
title: Process Switching (Dispatcher), Scheduling Methods, CFS, EEVDF
aliases:
  - OS 08
course: Operating Systems
code: OS 08
type: note
lecture: 8
source: WS2627/OpSys/Slides/bts_WS2627_slideset_08_en.pdf
sheet: 8
status:
up: "[[00 OpSys Plan]]"
prev: "[[OS 07 Processes and Process Management]]"
next: "[[OS 09 Synchronization, Deadlocks and IPC]]"
clueless: "[[OS 08 Scheduling - Clueless]]"
tags:
  - os
  - note
---

# OS 08 — Process Switching and Scheduling

> [!nav] ↑ [[00 OpSys Plan|Plan]] · ← [[OS 07 Processes and Process Management|OS 07]] · → [[OS 09 Synchronization, Deadlocks and IPC|OS 09]] · 🐣 [[OS 08 Scheduling - Clueless|Clueless version]]

> [!abstract] The big picture
> In multitasking the OS keeps doing two jobs:
> - **Dispatching:** actually **switching the CPU** between processes (save context → assign CPU → load context).
> - **Scheduling:** deciding **when** to switch and **in which order** processes run.
>
> Scheduling is either **non-preemptive** (a process keeps the CPU until it finishes or gives it up) or **preemptive** (the OS can take the CPU away).
> Classic methods are **priority-driven, FCFS, Round Robin, EDF, fair-share and multilevel feedback**. Modern Linux uses **CFS** (fair share via `vruntime` in a red-black tree), and since kernel 6.6 **EEVDF** (CFS fairness + deadlines via **lag** and **virtual deadlines**).
> Methods that need to **know the CPU time in advance** (SJF, SRTF, LJF, LRTF, HRRN) were **removed** from the course as unrealistic.

> [!info] Exam focus
> - ==The Gantt-chart task (almost guaranteed):== RR with $q = 1$ ms, FCFS, priority-driven (sometimes EDF) → ==runtime and waiting time per process and on average==.
> - Preemptive vs. non-preemptive with a drawback of each; system idle process.
> - Which methods are ==fair / preemptive==; how ==multilevel feedback== and ==CFS== work (draw the red-black tree idea); EEVDF lag.
> - Shell part: `case`, `expr`, function libraries (`. file`), `$RANDOM`, `for ((…))`, `printf %04u`, renaming with `sed` (see [[OS Shell Reference]]).

---

## 1. Process switching: the dispatcher
> [!definition] Dispatching vs. scheduling
> - **Dispatching:** switching the CPU during a process switch. The **dispatcher carries out the state transitions**.
> - **Scheduling:** determining **the point in time of the switch** and **the execution order** of the processes.

^def-dispatching-vs-scheduling

- **ready ⇄ blocked** transitions: the dispatcher just **moves PCBs between the status lists**.
- **Any transition to or from running** means a real **process switch**. The dispatcher must:
  1. **back up the context** (register contents) of the running process **into its PCB**;
  2. **assign the CPU** to another process (the first one in the queue);
  3. **import the context** of the next process **from its PCB**.

> [!definition] System idle process
> - Windows since **NT** makes sure **the CPU is always assigned to some process**. If nothing is ready, the **system idle process** gets the CPU.
> - It is **always active** and has the **lowest priority**.
> - Thanks to it, **the scheduler never has to handle the case "no active process"**.
> - Since Windows 2000 it **puts the CPU into a power-saving mode**.
> - There is **one per CPU core** (per logical CPU with hyperthreading). Linux likewise has **one idle task per CPU**, which shows up as "idle" in `top`.

^def-system-idle-process

---

## 2. Criteria and the two classes
- **Scheduling criteria:** CPU load, **response time (latency)**, **turnaround time**, **throughput**, efficiency, **real-time behaviour (deadlines)**, **waiting time**, overhead, **fairness**, priorities, even resource utilization.
- **No strategy is optimal for every system or every criterion** → it is always a **compromise**.

| | **Non-preemptive (cooperative)** | **Preemptive** |
|---|---|---|
| Rule | the process **keeps the CPU until it finishes or gives it back voluntarily** | the CPU **may be removed before the process finishes**; the process is **paused** until it gets the CPU again |
| Drawback | **a process can occupy the CPU as long as it wants**; others (maybe more important) wait | **higher overhead** (frequent process switches) |
| Note | | the benefits, especially **respecting priorities**, **outweigh** the drawback |
| Examples | Windows 3.x, MacOS 8/9, Windows 95/98/Me (16-bit processes) | **Linux**, MacOS X, Win 95/98/Me (32-bit), **Windows NT…11**, FreeBSD |

> [!example]- Order matters: $A = 24$ ms, $B = 2$ ms, run one after the other
> | Order | Runtime A | Runtime B | Avg. runtime | Wait A | Wait B | Avg. wait |
> |---|---|---|---|---|---|---|
> | A, B | 24 | 26 | **25 ms** | 0 | 24 | **12 ms** |
> | B, A | 26 | 2 | **14 ms** | 2 | 0 | **1 ms** |
> - **Short before long:** the long process gets only *slightly* worse.
> - **Long before short:** the short process gets *much* worse.

> [!definition] The two numbers every task asks for
> - **CPU time:** the time a process needs on the CPU to complete.
> - **Runtime ("lifetime")** = time from **creation to termination** = **CPU time + waiting time** = finish time − arrival time.
> - **Waiting time** = time spent in state **ready** = **runtime − CPU time**.

^def-the-two-numbers-every-task-asks-for

---

## 3. The scheduling methods
**In the course:** priority-driven, FCFS (= FIFO), Round Robin, EDF, fair-share, multilevel feedback, CFS, EEVDF.
**Struck through (not required):** LCFS, HRRN, static multilevel, O(1).

### 3.1 Priority-driven scheduling
- The **ready process with the highest priority** gets the CPU. Priority may depend on a static level, needed resources, the user's rank, real-time demands…
- **Can be preemptive or non-preemptive.**
- **Static priorities:** unchanged for the whole life (often in real-time systems). **Dynamic priorities:** adjusted over time (→ multilevel feedback).
- **Risk:** low-priority processes may **starve** → **not fair**.
- Suitable for **interactive** systems.

### 3.2 First Come First Served (FCFS) = FIFO
- Runs processes in **arrival order** without interrupting them → **non-preemptive**.
- **Fair**: all processes get executed.
- The **average waiting time can be very high**, because short processes wait behind long ones.
- Used for **batch processing**, and in **Linux for non-preemptive "real-time" processes** (SCHED_FIFO).

### 3.3 Round Robin (RR)
- **Time slices (quantum) of fixed length.** Processes wait in a **cyclic FIFO queue**:
  - the first gets the CPU for one slice;
  - when the slice expires, it goes to the **end of the queue**;
  - finished processes leave the queue;
  - **new processes are inserted at the end**.
- **CPU time is distributed fairly.** **RR with an infinite slice = FCFS.**
- Slice size:
  - **too short** → many switches → **overhead**;
  - **too long** → simultaneity is lost → the system feels **jerky**;
  - typically **single- or double-digit ms**.
- **Prefers short processes.** **Preemptive.** Suitable for **interactive** systems; used in **Linux for preemptive real-time** processes (SCHED_RR).

### 3.4 Earliest Deadline First (EDF)
- Goal: **meet deadlines** when possible. The ready queue is ordered by deadline; the **closest deadline runs next**.
- The queue is re-sorted when **a new process becomes ready** or **an active process terminates**.
- **Preemptive or non-preemptive.** Preemptive EDF suits **real-time OSs**, non-preemptive EDF suits **batch processing**. Linux: **SCHED_DEADLINE**.

### 3.5 Fair-share
- Distributes resources fairly **among groups of processes**. The special feature: **computing time is allocated to users, not processes**, so a user's share is **independent of how many processes they have**.
- Used in **cluster and grid** systems and job schedulers (e.g. Grid Engine).

### 3.6 Multilevel feedback scheduling
- Execution time **can't be predicted** → instead, **processes that used much CPU time in the past are sanctioned**.
- **How it works:**
  - **Several queues**, each with a different **priority or time share** (e.g. 70 % : 15 % : 10 % : 5 %).
  - **Every new process enters the top queue**, which has the highest priority.
  - **Each queue uses Round Robin.**
  - A process that **gives up the CPU voluntarily** goes back into **the same queue**.
  - A process that **uses its whole time slice** drops to the **next lower queue**.
- → **Dynamic priorities, preemptive.**
- **Benefits:** no complicated estimates; new processes are classified quickly.
  - It **prefers new processes** over long-running ones.
  - It **prefers I/O-heavy processes**: they give up the CPU voluntarily, so they **keep their priority**.
  - Older, long-running processes are delayed.
- **Used by the Windows NT family**, Mac OS X, FreeBSD, NetBSD, and Linux up to kernel 2.4.

### 3.7 Linux scheduling classes
| Class | For | Method |
|---|---|---|
| **SCHED_FIFO** | real-time | FIFO within the same static priority; preemptive for higher-priority tasks; no time quantum |
| **SCHED_RR** | real-time | Round Robin, preemptive |
| **SCHED_DEADLINE** | real-time | **EDF**, preemptive (runtime / deadline / period) |
| **SCHED_OTHER** | **normal processes (default)** | multilevel feedback (≤ 2.4) → O(1) (2.6.0–2.6.22) → **CFS (2.6.23–6.5.13)** → **EEVDF (since 6.6)** |

- `chrt -p PID` shows a process's policy and priority.
- To set one: `chrt -o|-f|-r -p PRIO PID` for OTHER, FIFO or RR, and `chrt -d --sched-runtime … --sched-deadline … --sched-period … 0 PID` for DEADLINE.

### 3.8 Completely Fair Scheduler (CFS, Linux 2.6.23 – 6.5.13)
- **One CFS per CPU core.** Every SCHED_OTHER process has a **`vruntime`** (virtual runtime, in ns) = **how long it has already used the core**.
- **The process with the lowest vruntime runs next.**
- Processes are kept in a **red-black tree** (a self-balancing binary search tree) **sorted by vruntime**.
  - The values are the keys of the **inner nodes**; the **leaves are NIL nodes** (no key, no data).
  - The **leftmost node** (smallest vruntime) gets the core next.
  - When a process is taken off the core, **its vruntime increases by the time it ran** and it is re-inserted further right. → **The nodes move continuously from right to left** → fair distribution.
- **Goal:** with **$n$ processes, each gets $1/n$ of the CPU time**. A process may run until its vruntime reaches its $1/n$ share; the scheduler aims for **equal vruntimes**.
- **Nice values are respected:** vruntime is **weighted** by the nice value, so **"the virtual clock runs at different speeds"**.
- Only handles **SCHED_OTHER** (not real-time).

### 3.9 Earliest Eligible Virtual Deadline First (EEVDF, Linux since 6.6)
- **CFS's fairness + EDF-style deadlines.** Like CFS, it aims at a fair share and weights vruntime by the nice value.
- **New per-process values:** **lag**, **eligibility**, **eligible time**, **virtual deadline**.
- **Lag** = the **ideal CPU time it should have received − the CPU time it actually received**. Formally:

  $$\text{lag} = \text{weighted average vruntime of all processes} - \text{the process's own weighted vruntime}$$

  - **$\text{lag} < 0$** → it **got too much** → **not eligible**.
  - **$\text{lag} \geq 0$** → it hasn't had its fair share → **eligible**.
  - **The sum of all lags on a core is always 0:** $\sum \text{lag} = 0$.
- **Eligible time:** when an ineligible process will become eligible again.
- **Virtual deadline:** computed from the eligible time and the time-slice length, which depends on the nice value. **The eligible process with the earliest virtual deadline runs next.** The purpose is **better latency** for real-time and interactive processes.

> [!example]- EEVDF lag example (3 processes, same nice value, 30 ms slices, so the fair share per slice is 10 ms each)
> | After… | lag A | lag B | lag C | Eligible |
> |---|---|---|---|---|
> | start | 0 | 0 | 0 | A, B, C |
> | A ran 30 ms | 10 − 30 = **−20** | **+10** | **+10** | B, C |
> | B ran 30 ms | −20 + 10 = **−10** | 10 + 10 − 30 = **−10** | **+20** | **only C** |
>
> Every slice, each process "earns" 10 ms and the runner "pays" 30 ms. The sums are 0 each time.

### 3.10 Summary table
| Method | NP | P | Fair | CPU time must be known | Priorities |
|---|---|---|---|---|---|
| Priority-driven | X | X | **no** | no | **yes** |
| FCFS = FIFO | X | | yes | no | no |
| Round Robin | | X | yes | no | no |
| EDF | X | X | yes | no | no |
| Fair-share | | X | yes | no | no |
| Multilevel feedback | | X | yes | no | **yes (dynamic)** |
| CFS | | X | yes | no | yes |
| EEVDF | | X | yes | no | yes |

- **"Fair"** = **every process gets the CPU at some point**. Only priority-driven is unfair, because of starvation.
- It is **impossible to calculate the execution time precisely in advance** → that's why SJF/SRTF/HRRN were dropped.

---

## 4. Gantt-chart method (do it the same way every time)
1. Write the **order** the method produces:
   - FCFS: by arrival.
   - Priority: highest value first, unless the task says otherwise; **read which direction counts as "high"**.
   - EDF: earliest deadline first.
   - RR: cycle A, B, C… and **drop each process when it finishes**.
2. Draw the timeline in 1 ms boxes and mark the **finish time** of each process.
3. **$\text{Runtime} = \text{finish} - \text{arrival}$** (arrival is 0 if all are ready at 0).
4. **$\text{Waiting time} = \text{runtime} - \text{CPU time}$.**
5. $\text{Average} = \dfrac{\text{sum}}{\text{number of processes}}$. Check: $\overline{\text{runtime}} - \overline{\text{waiting time}} = \overline{\text{CPU time}}$.

> [!example]- Slide examples: $A = 8$, $B = 4$, $C = 7$, $D = 13$ ms
> **Priority** (A 3, B 15, C 8, D 4; high value = high priority): order **B C D A**
> `BBBB CCCCCCC DDDDDDDDDDDDD AAAAAAAA`
> Finish: B 4, C 11, D 24, A 32. Runtime **A 32, B 4, C 11, D 24** → avg **17.75 ms**. Wait **24, 0, 4, 11** → avg **9.75 ms**.
>
> **FCFS** (arrivals A 0, B 1, C 3, D 5): `AAAAAAAA BBBB CCCCCCC DDDDDDDDDDDDD`
> Finish: 8, 12, 19, 32. $\text{Runtime} = \text{finish} - \text{arrival} =$ **8, 11, 16, 27** → avg **15.5 ms**. Wait **0, 7, 9, 14** → avg **7.5 ms**.
>
> **RR, $q = 1$** (all at 0): `ABCD ABCD ABCD ABCD ACD ACD ACD AD DDDDDD`
> Finish: B 14, C 24, A 26, D 32. Runtime **26, 14, 24, 32** → avg **24 ms**. Wait **18, 10, 17, 19** → avg **16 ms**.
>
> **EDF** (deadlines A 25, B 18, C 9, D 34): order **C B A D**
> `CCCCCCC BBBB AAAAAAAA DDDDDDDDDDDDD`
> Runtime **19, 11, 7, 32** → avg **17.25 ms**. Wait **11, 7, 0, 19** → avg **9.25 ms**.

---

## ✍️ Practice (exercise sheet 8, answers hidden)
> [!question]- 1. Why do some OSs have one or more system idle processes?
> If no process is ready, **the idle process gets the CPU**. It's always active with the **lowest priority**, so **the scheduler never has to handle "no active process"**. There is **one per CPU core**.

> [!question]- 2. Preemptive vs. non-preemptive scheduling, with one drawback each?
> **Preemptive:** the CPU **may be removed before the process finishes**. Drawback: **higher overhead** from frequent switches. **Non-preemptive:** the process **keeps the CPU until it finishes or gives it back voluntarily**. Drawback: **it may occupy the CPU as long as it wants**, and more important processes wait.

> [!question]- 3. Which scheduling method does Windows use? Name one modern Linux method.
> Windows: **multilevel feedback scheduling**. Linux: **CFS (until 6.5)**, **EEVDF (since 6.6)**; earlier multilevel feedback and O(1).

> [!question]- 4. Explain how CFS works. (A diagram helps.)
> One CFS per core. Each SCHED_OTHER process has a **vruntime** (ns of CPU used). Processes sit in a **red-black tree sorted by vruntime**; the **leftmost (lowest vruntime) runs next**. After running, its **vruntime grows by the time it ran** and it moves right → nodes drift **right to left**. Goal: **each of $n$ processes gets $1/n$**, with equal vruntimes. **Nice values weight vruntime** ("the virtual clock runs at different speeds"). Inner nodes hold the keys; leaves are NIL.

> [!question]- 5. Explain multilevel feedback scheduling.
> **Several queues** with different priority or time share. **New processes enter the top queue.** **Each queue uses RR.** A process that **gives up the CPU voluntarily stays in its queue**; one that **uses its whole slice drops one queue**.

> [!question]- 6. What does "fair" mean? Mark the fair methods: priority-driven, FCFS, RR, multilevel feedback, EDF, fair-share, CFS, EEVDF.
> Fair = **every process gets the CPU at some point**. **All are fair except priority-driven.**

> [!question]- 7. Mark the preemptive methods: FCFS, RR, CFS, fair-share, multilevel feedback, EEVDF.
> **All except FCFS.**

> [!question]- 8. A 5 ms (prio 15), B 10 ms (5), C 3 ms (4), D 6 ms (12), E 8 ms (7), all ready at 0; high value = high priority. Draw RR ($q = 1$ ms), FCFS and priority-driven, and compute runtimes, waiting times and averages.
> **RR:** `ABCDE ABCDE ABCDE ABDE ABDE BDE BE BE BB` → finish C 13, A 20, D 25, E 30, B 32.
> **FCFS:** `AAAAA BBBBBBBBBB CCC DDDDDD EEEEEEEE`.
> **Priority (A D E B C):** `AAAAA DDDDDD EEEEEEEE BBBBBBBBBB CCC`.
>
> | Runtime | A | B | C | D | E | Avg |
> |---|---|---|---|---|---|---|
> | RR | 20 | 32 | 13 | 25 | 30 | **24 ms** |
> | FCFS | 5 | 15 | 18 | 24 | 32 | **18.8 ms** |
> | Priority | 5 | 29 | 32 | 11 | 19 | **19.2 ms** |
>
> | Waiting | A | B | C | D | E | Avg |
> |---|---|---|---|---|---|---|
> | RR | 15 | 22 | 10 | 19 | 22 | **17.6 ms** |
> | FCFS | 0 | 5 | 15 | 18 | 24 | **12.4 ms** |
> | Priority | 0 | 19 | 29 | 5 | 11 | **12.8 ms** |

> [!question]- 9. Same idea, slide data A 8, B 4, C 7, D 13 with deadlines 25, 18, 9, 34: EDF order, average runtime and waiting time?
> **C B A D**. Runtimes 19, 11, 7, 32 → **17.25 ms**. Waits 11, 7, 0, 19 → **9.25 ms**.

> [!question]- 10. Shell: a calculator script. Choose + − * /, read two operands, print `<Op1> <Operator> <Op2> = <Result>`. Then move each operation into a function in an external library.
> ```bash
> read OPERATOR; read OPERAND1; read OPERAND2
> case $OPERATOR in
>   +)  ERGEBNIS=`expr $OPERAND1 + $OPERAND2` ;;
>   -)  ERGEBNIS=`expr $OPERAND1 - $OPERAND2` ;;
>   \*) ERGEBNIS=`expr $OPERAND1 \* $OPERAND2` ;;
>   /)  ERGEBNIS=`expr $OPERAND1 / $OPERAND2` ;;
>   *)  echo "Falsche Eingabe: $OPERATOR" >&2; exit 1 ;;
> esac
> echo "$OPERAND1 $OPERATOR $OPERAND2 = $ERGEBNIS"
> ```
> Library `funktionen.bib` holds ``add() { ERGEBNIS=`expr $OPERAND1 + $OPERAND2`; }`` and likewise sub, mul, div. The script loads it with **`. funktionen.bib`** and calls `+) add $OPERAND1 $OPERAND2 ;;`.
> **`*` must be escaped** (`\*`) both in `case` and in `expr`.

> [!question]- 11. Shell: ask for a maximum (10–32767, otherwise exit) and a count, then print that many random numbers.
> ```bash
> read MAX
> if [[ $MAX -ge 10 && $MAX -le 32767 ]]; then echo "OK"; else echo "außerhalb"; exit 1; fi
> read ANZAHL
> for (( i=1; i<=${ANZAHL}; i+=1 )); do
>   echo "Zufallszahl Nr. $i hat den Wert `expr $RANDOM % $MAX`"
> done
> ```
> `$RANDOM` gives 0–32767, which is why the maximum is capped there.

> [!question]- 12. Shell: create empty files `image0000.jpg` … `image9999.jpg`, then rename them to `BTS_Exercise_<YEAR>_<MONTH>_<DAY>_NNNN.jpg`.
> ```bash
> for i in {0..9999}; do touch "image$(printf "%04u" $i).jpg"; done
> ```
> ```bash
> YEAR=$(date +%Y); MONTH=$(date +%m); DAY=$(date +%d)
> for file in image[0-9][0-9][0-9][0-9].jpg; do
>   num=$(echo $file | sed -e 's/^image\([0-9]\{4\}\)\.jpg$/\1/')
>   mv "$file" "$(printf "BTS_Exercise_%s_%s_%s_%s.jpg" "$YEAR" "$MONTH" "$DAY" "$num")"
> done
> ```
> The sed `\( … \)` captures the 4 digits and `\1` returns them.

## ✅ Can I…?
- [ ] distinguish dispatching from scheduling and list the dispatcher's 3 steps on a switch
- [ ] explain the system idle process
- [ ] list scheduling criteria and explain why every strategy is a compromise
- [ ] compare preemptive and non-preemptive (definition, drawback, examples)
- [ ] explain priority-driven, FCFS, RR (slice-size trade-off), EDF, fair-share and multilevel feedback
- [ ] name the Linux classes (FIFO, RR, DEADLINE, OTHER) and the history of SCHED_OTHER
- [ ] explain **CFS** (vruntime, red-black tree, leftmost, $1/n$, nice weighting) and **EEVDF** (lag, eligibility, virtual deadline; compute a lag table)
- [ ] reproduce the summary table: fair / preemptive / priorities
- [ ] draw **Gantt charts** for RR ($q = 1$), FCFS (with arrivals), priority and EDF, and compute all runtimes and waiting times **without mistakes**
- [ ] write the `case`/`expr` calculator, the function library, the `$RANDOM` loop and the file create/rename scripts

## 🔗 Sources
Slides: [bts_WS2627_slideset_08_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_08_en.pdf) · Sheet 8 + solution · Previous: [[OS 07 Processes and Process Management]] · Next: [[OS 09 Synchronization, Deadlocks and IPC]] · [[OS Calculations]] · [[OS Shell Reference]]
