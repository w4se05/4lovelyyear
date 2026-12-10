---
title: Scheduling (explained from zero)
aliases:
  - OS 08 Clueless
course: Operating Systems
code: OS 08
type: clueless
companion-to: "[[OS 08 Scheduling]]"
assumes: OS 01–07, original and Clueless versions
up: "[[00 OpSys Plan]]"
prev: "[[OS 07 Processes and Process Management - Clueless]]"
next: "[[OS 09 Synchronization, Deadlocks and IPC - Clueless]]"
tags:
  - os
  - clueless
---

# OS 08 — Process Switching and Scheduling, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 08 Scheduling]] · **Assumes you know:** OS 01–07 (processes, the PCB, the states running/ready/blocked, dispatcher vs. scheduler, time slices, nice values, the shell and scripts).
> 1. Read **[[#0. Tools for this lecture|§0]]** first: Gantt charts and the "average" calculation, which every scheduling task uses.
> 2. Then go section by section; the numbers match the original. All the worked examples are redone step by step.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[OS 07 Processes and Process Management - Clueless]] · Next: [[OS 09 Synchronization, Deadlocks and IPC - Clueless]]

---

## 0. Tools for this lecture

### 0.1 Gantt charts
- A **Gantt chart** is a timeline that shows **who uses the CPU when**: one box per millisecond, labelled with the process using it.
- `AAAB` = A runs for 3 ms, then B for 1 ms. Reading off when each process's **last** box ends gives its **finish time**.

### 0.2 Averages
- **Average** (mean) = add up the values and divide by how many there are: the average of 4, 11, 24, 32 is $(4 + 11 + 24 + 32) / 4 = 71 / 4 = 17.75$.

### 0.3 Modulo
- `a % b` = the **remainder** after dividing a by b: $17 \% 5 = 2$ (17 = 3 × 5 + 2). Used in one shell task.

---

## The two opening boxes, decoded
- **Big picture:** in multitasking the OS keeps doing two jobs:
  - **dispatching**: actually **swapping** which process has the CPU (save one's registers, load another's; [[OS 07 Processes and Process Management#1.3 Process table, PCB and process switching|OS 07 §1.3]]);
  - **scheduling**: deciding **when** to swap and **who's next**.
  Scheduling is either **non-preemptive** (a process keeps the CPU until it's done or gives it up) or **preemptive** (the OS may take the CPU away). The classic methods: **priority-driven, FCFS, Round Robin, EDF, fair-share, multilevel feedback**. Modern Linux used **CFS** (fairness via a "virtual runtime" kept in a special tree) and since kernel 6.6 uses **EEVDF** (CFS's fairness plus deadlines). Methods that need to **know in advance how long each process will run** were dropped from the course as unrealistic.
- **Exam focus:** the **Gantt-chart task** (almost certain): draw Round Robin with 1 ms slices, FCFS, priority (sometimes EDF), and compute **runtime and waiting time** per process and on average ([[#4. The Gantt-chart method|§4]]). Also: preemptive vs. non-preemptive, the idle process, which methods are fair/preemptive, how multilevel feedback and CFS work, EEVDF's lag, and shell scripts.

---

## 1. Process switching: the dispatcher
- **Dispatching** = the act of switching the CPU; the **dispatcher** carries out state changes. **Scheduling** = deciding **when** to switch and **in what order** ([[OS 07 Processes and Process Management#2. Process state models|OS 07 §2]]).
- Changes **between ready and blocked** are cheap: the dispatcher just **moves PCBs between lists** ([[OS 07 Processes and Process Management#2.2 Three states|OS 07 §2.2]]).
- Any change **to or from running** is a real **process switch**, in three steps:
  1. **save** the running process's registers into its PCB;
  2. **give the CPU** to the next process (the first in the queue);
  3. **load** that process's registers from its PCB.

**The system idle process:**
- Windows (since NT) makes sure **some** process **always** has the CPU. If nobody is ready, the **system idle process** gets it: it's **always ready** and has the **lowest priority**.
- Why: the scheduler then **never** has to deal with the special case "nobody to run".
- Since Windows 2000 it puts the CPU into a **power-saving** state. There's **one per CPU core**. Linux has an **idle task per CPU** too ("idle" in the `top` program, which shows running processes live).

---

## 2. Criteria and the two classes
**What can a schedule be judged by?** CPU load (keep it busy) · **response time** (how fast the system reacts) · **turnaround time** (from submitting a job to its completion) · **throughput** (jobs finished per hour) · efficiency · **real-time behaviour** (meeting deadlines; [[OS 02 Classifications, Kernels and Booting#4. Real-time operating systems|OS 02 §4]]) · **waiting time** · overhead (time wasted on switching) · **fairness** · respecting priorities · using all resources evenly.
**No method wins on every criterion** for every system → every choice is a **compromise**.

**The two classes:**

| | **Non-preemptive** (cooperative) | **Preemptive** |
|---|---|---|
| Rule | a process **keeps the CPU** until it **finishes** or **gives it up voluntarily** | the OS **may take the CPU away** before the process is done; it's **paused** and resumes later |
| Picture | a speaker who talks as long as they like | a moderator with a timer who can cut a speaker off |
| Drawback | **one process can hog the CPU** as long as it wants, while others (perhaps more important) wait | **more overhead** (many switches) |
| | | its benefits (especially **respecting priorities**) **outweigh** that |
| Examples | Windows 3.x, MacOS 8/9 | **Linux**, macOS, **Windows NT…11**, FreeBSD |

**"Order matters", decoded** (A needs 24 ms, B needs 2 ms, run one after the other):
- **A first:** A finishes at 24, B at 26 → average runtime $(24 + 26)/2 = 25$. A waited 0, B waited 24 → average wait 12.
- **B first:** B finishes at 2, A at 26 → average runtime 14; B waited 0, A waited 2 → average wait **1**.
- Running **short before long** hurts the long one only **a little**; **long before short** hurts the short one **a lot**.

**The three numbers every task asks for:**
- **CPU time** = how long a process **needs** the CPU in total (given in the task).
- **Runtime** (also "lifetime", "turnaround") = from **arrival** to **finish**: **runtime = finish time − arrival time** (= CPU time + waiting time).
- **Waiting time** = time spent **ready but not running**: **waiting time = runtime − CPU time**.

---

## 3. The scheduling methods
In the course: priority-driven, FCFS, Round Robin, EDF, fair-share, multilevel feedback, CFS, EEVDF. Struck through (not required): LCFS, HRRN, static multilevel, O(1).

### 3.1 Priority-driven
- The **ready process with the highest priority** gets the CPU. Priority can come from many things (importance, needed resources, the user's rank, real-time needs).
- Can be **preemptive** (a higher-priority arrival kicks the runner off) or not.
- **Static** priorities never change (common in real-time systems); **dynamic** ones change over time ([[#3.6 Multilevel feedback|§3.6]]).
- **Risk: starvation**: a low-priority process may **never** get a turn because higher ones keep arriving → **not fair**.
- Good for interactive systems.

### 3.2 First Come First Served (FCFS) = FIFO
- Run processes **in arrival order**, each to completion: like a queue at a bakery. **Non-preemptive.**
- **Fair** (everyone gets served eventually), but the **average waiting time can be huge**: short jobs stuck behind a long one.
- Used for batch processing (OS 01) and for Linux's non-preemptive real-time class SCHED_FIFO ([[#3.7 Linux scheduling classes|§3.7]]).

### 3.3 Round Robin (RR)
- Every process gets a **fixed time slice** (the **quantum**, $q$), then goes to the **back of the queue**: like children taking turns on a swing, a fixed number of pushes each.
  - the first in the queue runs for one slice;
  - slice over → back of the queue;
  - finished → leaves the queue;
  - newcomers join **at the back**.
- **Fair.** **RR with an infinitely long slice = FCFS.**
- **Slice size:** too **short** → constant switching → **overhead**; too **long** → it stops feeling simultaneous → the system feels **jerky**. Usual: a few ms to a few dozen ms.
- **Favours short processes** (they finish after few turns). **Preemptive.** Good for interactive systems; Linux's real-time class SCHED_RR.

### 3.4 Earliest Deadline First (EDF)
- Each process has a **deadline**; the one whose deadline is **closest** runs next, like doing the homework due tomorrow before the one due next week.
- The order is updated when a process becomes ready or finishes.
- **Preemptive** EDF suits real-time OSs; **non-preemptive** EDF suits batch processing. Linux: SCHED_DEADLINE.

### 3.5 Fair-share
- Shares CPU time fairly **between users (or groups)**, not between processes. A user who starts 100 processes doesn't get more than a user with 1 process.
- Used on clusters and grids ([[OS 01 Fundamentals and Generations#5.5 Fifth generation (2000–2022)|OS 01 §5.5]]) and in job schedulers like Grid Engine.

### 3.6 Multilevel feedback
- Nobody can know in advance how long a process will run. So instead, **processes that used a lot of CPU in the past get demoted**.
- **How it works**, like a school with several classes (levels):
  - several **queues**, each with its own priority or **share of the CPU** (e.g. 70 % / 15 % / 10 % / 5 %);
  - **every new process starts in the top queue**;
  - **inside each queue: Round Robin**;
  - a process that **gives the CPU back early** (because it's waiting for input/output) **stays in its queue**;
  - a process that **uses up its whole slice** **drops one queue lower**.
- → **Dynamic** priorities, **preemptive**.
- **Benefits:** no guessing needed; newcomers are sorted out quickly. It **favours new processes** and **I/O-heavy processes** (they often give up the CPU voluntarily to wait for the disk or keyboard, so they keep their high priority, which makes interactive programs feel snappy). Long number-crunchers sink to the bottom.
- Used by **Windows** (NT family), Mac OS X, FreeBSD, NetBSD, and Linux up to 2.4.

### 3.7 Linux scheduling classes
- **SCHED_FIFO**: real-time; FIFO among equal priorities; higher priorities can interrupt; no time slices.
- **SCHED_RR**: real-time; Round Robin.
- **SCHED_DEADLINE**: real-time; **EDF**, configured with a runtime, a deadline and a period.
- **SCHED_OTHER**: **all normal processes** (the default). Its method changed over the years: multilevel feedback (≤ 2.4) → O(1) → **CFS** (2.6.23–6.5) → **EEVDF** (since 6.6).
- `chrt -p PID` shows a process's class and priority; `chrt` with other options sets them.

### 3.8 Completely Fair Scheduler (CFS)
- One CFS per CPU core. Every normal process has a **`vruntime`** (*virtual runtime*, in nanoseconds) = **how much CPU time it has had so far**.
- **Rule: the process with the smallest vruntime runs next** (whoever has had the least goes first).
- **Where they're kept: a red-black tree.**
  - A **binary search tree** is a way of storing sorted items: each item (a **node**) has at most two children; everything **smaller** hangs to its **left**, everything **bigger** to its **right**. So the **smallest item is always the leftmost** one.
  - **Red-black** is a variant that keeps itself **balanced** (never lopsided), so finding and inserting stay fast.
  - Here the nodes are sorted by vruntime; the **leftmost node** runs next. (The "leaves" at the bottom are empty **NIL** placeholders without data.)
- After running, a process's vruntime **grows by the time it ran**, so it's re-inserted **further right**. Every process thus drifts from right to left and gets its turn again → fair.
- **Goal:** with $n$ processes, **each gets $1/n$** of the CPU; the scheduler tries to keep all vruntimes equal.
- **Nice values** ([[OS 07 Processes and Process Management#2.1 Two states (the minimum)|OS 07 §2.1]]) are respected by **weighting**: for a "nicer" (lower-priority) process, vruntime grows **faster**, as if its "virtual clock runs faster", so it gets less real CPU time.
- Only for SCHED_OTHER, not for real-time processes.

### 3.9 EEVDF (Earliest Eligible Virtual Deadline First)
- Linux's scheduler since 6.6: **CFS's fairness + EDF-style deadlines** for better responsiveness.
- **Lag** = **what a process should have received − what it actually received**. Formally, the average weighted vruntime of all processes minus its own:
  - **lag < 0** → it has had **too much** → **not eligible** (it must wait);
  - **lag ≥ 0** → it's owed time → **eligible**.
  - All lags on one core **add up to 0** (one process's surplus is exactly the others' deficit).
- **Eligible time** = when a non-eligible process will become eligible again.
- **Virtual deadline** = computed from the eligible time and the slice length (which depends on the nice value).
- **Rule: among the eligible processes, the one with the earliest virtual deadline runs next.** This gives interactive and latency-sensitive processes faster service.

**The lag example, decoded** (3 processes, equal priority, 30 ms slices → each "deserves" 10 ms of every 30 ms):
- Start: everyone has lag 0 → all eligible.
- A runs 30 ms: A deserved 10 but got 30 → lag $10 - 30 = -20$. B and C deserved 10 each and got nothing → +10 each. Sum: $-20 + 10 + 10 = 0$ ✓. Eligible: B, C.
- B runs 30 ms: A earns 10 → −10; B earns 10 but pays 30 → $10 + 10 - 30 = -10$; C earns 10 → +20. Sum 0 ✓. **Only C** is eligible.

### 3.10 The summary table, decoded
- **NP / P** = can be used non-preemptively / preemptively.
- **"Fair"** here means: **every process eventually gets the CPU**. **All methods are fair except priority-driven** (starvation).
- **Preemptive:** all except FCFS.
- **"CPU time must be known"**: none of these need it. That's exactly why methods that **do** need it (like SJF = "shortest job first") were dropped: run times **can't be calculated in advance**.
- **Priorities:** priority-driven (yes), multilevel feedback (dynamic), CFS and EEVDF (via nice values).

---

## 4. The Gantt-chart method
**The recipe, the same every time:**
1. Work out the **order** the method produces:
   - FCFS: by arrival time;
   - priority: highest first. **Read the task** to see whether a high number means high priority;
   - EDF: earliest deadline first;
   - RR: cycle through A, B, C, … one slice each; **drop processes once they finish**.
2. Draw 1 ms boxes and mark each process's **finish time**.
3. **Runtime = finish − arrival** (arrival 0 if everyone's ready at the start).
4. **Waiting time = runtime − CPU time.**
5. Averages = sum ÷ number of processes. **Check:** average runtime − average waiting time = average CPU time.

**The slide examples, decoded** (CPU times A 8, B 4, C 7, D 13 ms; total 32 ms):
- **Priority** (A 3, B 15, C 8, D 4; high number = high priority) → order **B, C, D, A**: B 0–4, C 4–11, D 11–24, A 24–32.
  - Runtimes (all arrived at 0, so = finish times): A 32, B 4, C 11, D 24 → average $71/4 = 17.75$ ms.
  - Waits (runtime − CPU time): A $32 - 8 = 24$, B 0, C $11 - 7 = 4$, D $24 - 13 = 11$ → average $39/4 = 9.75$ ms.
- **FCFS** with arrivals A 0, B 1, C 3, D 5: A 0–8, B 8–12, C 12–19, D 19–32.
  - Runtimes = finish − arrival: A 8, B $12 - 1 = 11$, C $19 - 3 = 16$, D $32 - 5 = 27$ → average 15.5 ms.
  - Waits: 0, $11 - 4 = 7$, $16 - 7 = 9$, $27 - 13 = 14$ → average 7.5 ms.
- **RR, $q$ = 1 ms** (all at 0):
  - Rounds of ABCD from 0 to 16. B has 4 ms, so its 4th box (13–14) finishes it → **B done at 14**.
  - Then rounds of ACD: C's 7th box ends at **24** → C done.
  - Then A and D: A's 8th box ends at **26** → A done.
  - D runs alone from 27 to **32** (5 more boxes; the original's string shows six D's there, but the finish time 32 is what counts: 13 ms of D in total).
  - Runtimes 26, 14, 24, 32 → average 24 ms. Waits $26 - 8 = 18$, $14 - 4 = 10$, $24 - 7 = 17$, $32 - 13 = 19$ → average 16 ms.
- **EDF** (deadlines A 25, B 18, C 9, D 34) → order **C, B, A, D**: C 0–7, B 7–11, A 11–19, D 19–32.
  - Runtimes A 19, B 11, C 7, D 32 → 17.25 ms. Waits 11, 7, 0, 19 → 9.25 ms.

---

## ✍️ The practice questions, decoded
1. **Idle process** → [[#1. Process switching the dispatcher|§1]].
2. **Preemptive vs. non-preemptive** → [[#2. Criteria and the two classes|§2]].
3. **Windows: multilevel feedback; Linux: CFS (until 6.5), EEVDF (since 6.6)** → [[#3.6 Multilevel feedback|§3.6–3.9]].
4. **CFS** → [[#3.8 Completely Fair Scheduler (CFS)|§3.8]]. **5. Multilevel feedback** → [[#3.6 Multilevel feedback|§3.6]].
6. **Fair** = everyone gets the CPU eventually: all except priority-driven. **7. Preemptive:** all except FCFS → [[#3.10 The summary table, decoded|§3.10]].

**8. The five-process task, decoded** (A 5 ms prio 15, B 10 ms prio 5, C 3 ms prio 4, D 6 ms prio 12, E 8 ms prio 7; all at 0; high number = high priority):
- **RR ($q$ = 1):** three full rounds ABCDE (0–15): C has had 3 → done at **13**. Then ABDE twice (15–23): A's 5th box ends at **20**. Then BDE (23–26): D's 6th box ends at **25**. Then BE, BE (26–30): E's 8th box ends at **30**. Finally BB (30–32): B done at **32**.
- **FCFS** (all at 0, so in the order listed): A 0–5, B 5–15, C 15–18, D 18–24, E 24–32.
- **Priority** (15, 12, 7, 5, 4 → **A, D, E, B, C**): A 0–5, D 5–11, E 11–19, B 19–29, C 29–32.
- Runtimes = finish times; waits = runtime − CPU time. E.g. RR, B: $32 - 10 = 22$. The averages: RR 24 / 17.6; FCFS 18.8 / 12.4; priority 19.2 / 12.8 ms.

**9. EDF** → the slide example in [[#4. The Gantt-chart method|§4]].

**10–12: the shell scripts, decoded.**
- **10 (calculator):** `read OPERATOR` etc. read three inputs. `case $OPERATOR in … esac` picks a branch by value: `+)` for plus … `*)` for **anything else** (error). Each branch ends with `;;`. `expr 3 + 4` **evaluates** arithmetic (`expr` = expression). The `*` sign must be written `\*`, because the shell otherwise reads `*` as the wildcard "all files" ([[OS 03 Computer Architecture, IO and Storage#6. Shell permissions, links, wildcards (from sheet 3)|OS 03 §6]]). `>&2` sends the error message to the **error output** instead of the normal output; `exit 1` ends with an error code.
  - **The library version:** put each calculation into a **function** (`add() { … }` = define a function named add) in a separate file `funktionen.bib`. The script **loads** that file with `. funktionen.bib` (a dot, a space, the file name = "run this file's contents here") and then calls `add`.
- **11 (random numbers):** `[[ $MAX -ge 10 && $MAX -le 32767 ]]` = "MAX ≥ 10 **and** MAX ≤ 32767" (`-ge` greater or equal, `-le` less or equal). `for (( i=1; i<=${ANZAHL}; i+=1 ))` = a counting loop from 1 to ANZAHL ("number"). `$RANDOM` gives a random number from 0 to 32767 (hence the cap on MAX); `% $MAX` ([[#0.3 Modulo|§0.3]]) squeezes it into 0 … MAX−1.
- **12 (create and rename 10 000 files):** `{0..9999}` produces 0, 1, … 9999. `printf "%04u" $i` writes the number with **4 digits and leading zeros** (7 → 0007). The renaming loop uses `sed` (OS 06 Practice 23) with a **capture group**: `\( … \)` grabs the four digits out of the old name, and `\1` puts them back into the new one.

## ✅ The "Can I…?" list, decoded
Dispatching steps → [[#1. Process switching the dispatcher|§1]] · idle process → [[#1. Process switching the dispatcher|§1]] · criteria, compromise → [[#2. Criteria and the two classes|§2]] · preemptive vs. not → [[#2. Criteria and the two classes|§2]] · the methods → [[#3.1 Priority-driven|§3.1–3.6]] · Linux classes → [[#3.7 Linux scheduling classes|§3.7]] · CFS, EEVDF, lag → [[#3.8 Completely Fair Scheduler (CFS)|§3.8–3.9]] · summary table → [[#3.10 The summary table, decoded|§3.10]] · Gantt charts → [[#4. The Gantt-chart method|§4]] · scripts → Practice 10–12.

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Binary search tree | sorted tree: smaller left, bigger right |
| `case … esac` | shell's "choose a branch by value" |
| `chrt` | show or set a process's scheduling class |
| CFS | Completely Fair Scheduler: lowest vruntime runs next |
| CPU time | how long a process needs the CPU |
| Dispatching / scheduling | doing the switch / deciding when and who |
| EDF | Earliest Deadline First |
| EEVDF, lag, eligible, virtual deadline | Linux's newest scheduler: owed-time balance; allowed to run; computed due time |
| `expr` | evaluate arithmetic in the shell |
| FCFS = FIFO | first come, first served |
| Fair (here) | every process gets the CPU eventually |
| Fair-share | fairness between users, not processes |
| Gantt chart | timeline of who has the CPU |
| Idle process / idle task | lowest-priority filler that runs when nothing else can |
| Multilevel feedback | several RR queues; using a full slice → demotion |
| Nice weighting | lower priority → virtual clock runs faster |
| Non-preemptive / preemptive | process keeps the CPU / OS may take it away |
| Quantum (time slice) | fixed CPU turn length in RR |
| Red-black tree | self-balancing binary search tree |
| Response / turnaround / waiting time | reaction speed / arrival to finish / time ready but not running |
| Round Robin (RR) | fixed slices in a circular queue |
| Runtime | finish − arrival |
| SCHED_FIFO / RR / DEADLINE / OTHER | Linux's scheduling classes |
| Starvation | never getting a turn |
| Throughput | jobs finished per time unit |
| vruntime | a process's (weighted) CPU time so far |
| `$RANDOM`, `%` | random number 0–32767 / remainder |

---
➡️ Now open [[OS 08 Scheduling]] and read it from the top. Next companion: [[OS 09 Synchronization, Deadlocks and IPC - Clueless]]
