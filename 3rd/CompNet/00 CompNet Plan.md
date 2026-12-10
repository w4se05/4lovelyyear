---
title: Computer Networks study plan
course: Computer Networks
type: plan
lecturer: Prof. Hahm
semester: WS2627
updated: 2026-12-08
up: "[[00 Start Here]]"
tags:
  - study-plan
  - computer-networks
---

# 🌐 Computer Networks — Study Plan (one loop)

> [!abstract] Exam facts
> - **Written exam, 90 min.** WS26 date and aids not announced yet (exam weeks 1–20 Feb 2027). In WS25: **one single-sided cheat sheet + calculator**, and formulas, address ranges, line codes, binary and units tables were **printed on the exam**.
> - Official WS25 mock: [[CN Mock Exam]] — 9 tasks, 90 points, **45 to pass**, **1.0 from 85.5**. **52 of 90 points** were calculation / fill-in tasks. The lecturer warns: *"Expect different questions!"* → learn **task types**, not answers.
> - Lecture **Tue 14:15–15:45**, 4-Audimax. Exercise groups **Mon 10:00–11:30** or **Tue 16:00–17:30**, room 1-237. The script says almost everyone who takes part regularly passes.
> - Taught so far: scripts 02–06 (up to IP, 1 Dec). Routing, transport and application come in Dec/Jan. Notes [[CN 06 Network Layer Routing]], [[CN 07 Transport Layer]], [[CN 08 Application Layer]] are from WS25: **leave them until the lecture.**
> - [Course page](https://teaching.dahahm.de/teaching/compnet_ws26.html) · [[00 Start Here]] · [[Master Calendar]] · [[Error Log]] · old plan: `.backup 2026-12-08/`

## 📊 Dashboard
Every note, practice page and card deck of this course. Set `status` in a note's properties (to-learn, learning, review, solid) and it shows here.

![[Study Dashboard.base#CompNet]]

## 🧭 The rule
**Study task types, not chapters.** The 18 types in the tracker below are the whole course. The notes are a **dictionary**: open one only when a problem goes wrong.

📘 **All question types on one page** — recipe, trap and a hidden worked example for each of the 18 types plus the explain formats: [[CN Question Types]].

## 🔁 The loop — one block ≈ 65 min
1. **Pick (5 min):** the next unticked type, or a redo that's due.
2. **Recipe (15 min):** read one official worked solution (column "Worked solution"), then write the method in **3–5 steps in your own words** on paper. Keep these papers together — they become your cheat sheet draft.
3. **Solve (25 min):** a *new* problem of that type (column "New problems"), **notes closed**.
4. **Check (10 min):** compare step by step. The exact step you got wrong goes into the [[Error Log]].
5. **Explain (10 min):** 5 items from the **✅ Can I…?** list of the same note, out loud. Format: **verdict + key term + one "because"** (e.g. *"Wrong: ARP cache entries have a lifetime, so they expire."*).

**Redo** each type with notes closed and no worked example: **~3 days** later (Redo 1) and **~10 days** later (Redo 2). A type is **done** when you get it right twice in a row → tick ✅.

## 📆 Every week
- **Exercise session** — try the sheet for 30 min before you go, so the session is for fixing.
- **2 blocks** — one new type, one redo.
- Time: 30 + 90 + 2 × 65 = 250 min ≈ **4 h/week**.

## 🚫 Not part of this plan
- Reading the notes front to back (≈ 45,000 words ≈ 5 h of passive reading).
- The 286 cards in `Cards/` — **paused**. A fact you miss twice goes on your cheat sheet draft (or becomes a card).
- The `Graph/` folder.
- Memorising anything the exam prints (Hartley, Shannon, latency / propagation delay, line codes, IPv4/IPv6 special ranges, binary and units tables). Practise **using** them.
- For CompNet, this loop replaces the 48-hour loop, the daily card review, glossary passes and the confidence column.

## 🎯 Task tracker — 18 types
**Floor** = the 6 mock-exam types (52 of 90 points in WS25). **Solid** = the rest. ⏳ = do it after the lecture.

| # | Task type | Route | Worked solution | New problems | Redo 1 | Redo 2 | Done |
|---|---|---|---|---|---|---|---|
| 1 | Transfer time / latency | Floor | [[CN 01 Basics#1.9 Bandwidth, throughput, goodput, latency\|CN 01 §1.9]] · [session 02](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-02.pdf) | [sheet 1](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Ex/compnet-ws26-exercise-sheet-01.pdf) ex. 3–4 · [[CN Formula Sheet]] §2–3 · mock Q2a | ☐ | ☐ | ☐ |
| 2 | Should the router forward it? (special / private ranges) | Floor | [[CN 05 Network Layer IP#4.7 Private networks\|CN 05 §4.7]] + the printed ranges | mock Q4a · note ✍️ Practice | ☐ | ☐ | ☐ |
| 3 | Subnet calculation (network, first/last host, broadcast, hosts, same subnet?) | Floor | [[CN 05 Network Layer IP#4.5 Subnets and routing the AND test\|CN 05 §4.5–4.6]] · [WS25 session 08](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-08.pdf) | [sheet 4](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Ex/compnet-ws26-exercise-sheet-04.pdf) ex. 4 · [[CN Formula Sheet]] §8 · mock Q4b, Q5b | ☐ | ☐ | ☐ |
| 4 | NAT table (4 messages) | Floor | [[CN 05 Network Layer IP#4.8 Network Address Translation (NAT)\|CN 05 §4.8]] · [WS25 session 08](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-08.pdf) | sheet 4 ex. 6 · mock Q5a | ☐ | ☐ | ☐ |
| 5 | ⏳ TCP table: flags, payload, Seq, Ack | Floor | [[CN 07 Transport Layer#4. How TCP works connection setup, data, teardown\|CN 07 §4]] · [WS25 session 11](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-11.pdf) | [WS25 sheet 6](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Ex/compnet-ws25-exercise-sheet-06.pdf) ex. 3 · [[CN Formula Sheet]] §10 · mock Q6 | ☐ | ☐ | ☐ |
| 6 | ⏳ Dijkstra step table | Floor | [[CN 06 Network Layer Routing#6.2 Dijkstra's algorithm\|CN 06 §6.2]] · [WS25 session 10](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-10.pdf) | [WS25 sheet 5](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Ex/compnet-ws25-exercise-sheet-05.pdf) ex. 4 · [[CN Formula Sheet]] §9 · mock Q7 | ☐ | ☐ | ☐ |
| 7 | Prussian semaphore: data rate + latency | Solid | [[CN 01 Basics#1.9 Bandwidth, throughput, goodput, latency\|CN 01 §1.9]] · session 02 | sheet 1 ex. 1 · [[CN Formula Sheet]] §2 | ☐ | ☐ | ☐ |
| 8 | 33.6k modem: bits per symbol, SNR, power | Solid | [[CN 02 Physical Layer#1.7 Data rate on a noisy channel Shannon-Hartley\|CN 02 §1.7]] · [session 04](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-04.pdf) p. 31–38 | [sheet 2](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Ex/compnet-ws26-exercise-sheet-02.pdf) ex. 4 · [[CN Formula Sheet]] §4 | ☐ | ☐ | ☐ |
| 9 | Draw NRZ / Manchester, NRZ's problem | Solid | [[CN 02 Physical Layer#2. Data encoding in baseband line codes\|CN 02 §2]] · session 04 p. 23–30 | sheet 2 ex. 3 · note ✍️ Practice | ☐ | ☐ | ☐ |
| 10 | Byte stuffing + bit stuffing | Solid | [[CN 03 Data Link Framing and Switching#2.2 Byte / character stuffing (BISYNC)\|CN 03 §2.2–2.3]] · [session 06](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-06.pdf) | [sheet 3](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Ex/compnet-ws26-exercise-sheet-03.pdf) ex. 1–2 · [[CN Formula Sheet]] §6 | ☐ | ☐ | ☐ |
| 11 | Switch loop + STP root election | Solid | [[CN 03 Data Link Framing and Switching#6. Loops and the Spanning Tree Protocol\|CN 03 §6]] · session 06 | sheet 3 ex. 4–5 | ☐ | ☐ | ☐ |
| 12 | CRC: compute and check | Solid | [[CN 04 Data Link MAC and Error Control#4.5 Cyclic Redundancy Check (CRC)\|CN 04 §4.5]] | [[CN Formula Sheet]] §7 · note ✍️ Practice | ☐ | ☐ | ☐ |
| 13 | Hamming distance (detect / correct k), Hamming(7,4) | Solid | [[CN 04 Data Link MAC and Error Control#4.3 Hamming distance\|CN 04 §4.3]], §4.6 | [[CN Formula Sheet]] §7 · note ✍️ Practice | ☐ | ☐ | ☐ |
| 14 | CSMA/CA vs. MACA timeline, hidden terminal | Solid | [[CN 04 Data Link MAC and Error Control#2.3 CSMA/CA (Collision Avoidance), used by WLAN\|CN 04 §2.3–2.4]] | note ✍️ Practice | ☐ | ☐ | ☐ |
| 15 | IPv6 shorten / expand, address types | Solid | [[CN 05 Network Layer IP#5.2 Writing IPv6 addresses (RFC 5952)\|CN 05 §5.2–5.4]] · WS25 session 08 | sheet 4 ex. 5, 7 · [[CN Formula Sheet]] §8 | ☐ | ☐ | ☐ |
| 16 | ⏳ Bellman-Ford / RIP tables, count-to-infinity | Solid | [[CN 06 Network Layer Routing#5. Distance vector routing\|CN 06 §5]] · WS25 session 10 | WS25 sheet 5 ex. 3 · [[CN Formula Sheet]] §9 | ☐ | ☐ | ☐ |
| 17 | ⏳ Slow start, timeout, throughput = window ÷ RTT | Solid | [[CN 07 Transport Layer#6. Congestion control don't overload the network\|CN 07 §6]] · WS25 session 11 | WS25 sheet 6 ex. 4 · [[CN Formula Sheet]] §10 | ☐ | ☐ | ☐ |
| 18 | ⏳ Opening a web page / sending webmail: every protocol and its job | Solid | [[CN 08 Application Layer#7. Putting it all together being online\|CN 08 §7]] · WS25 session 11 | WS25 sheet 6 ex. 8 | ☐ | ☐ | ☐ |

**Explain checklist:** the **✅ Can I…?** list at the end of each note (99 items in total). Tick them in the notes. Do them inside the loop (step 5), plus two full passes (see the order below).

## 🗓️ Order: Floor → Solid → Top
| When | Do |
|---|---|
| **8–20 Dec** | Types **1–4** (already lectured) |
| **21 Dec – mid-Jan** | Types **7–15**; types **5–6** as soon as they're lectured. Take a rest week over Christmas if you need it. |
| **Mid – late Jan** | Types **16–18** · ✅ Can I…? **pass 1** · 🧪 **Mock 1**: [[CN Mock Exam]], 90 min, timed, closed-book, then mark |
| **Last week before the exam** | 🧪 **Mock 2** (recipe below) · read the [[Error Log]] · ✅ Can I…? **pass 2** · write the cheat sheet · nothing new in the last 2 days |
| **Every week** | Exercise session + 2 blocks; redos when they're due |

## 🏁 Where to stop
| Route | Covers | Time |
|---|---|---|
| **Floor** | types 1–6 | 6 × 70 min ≈ **7 h** — 52 of 90 points in the WS25 mock (pass = 45) |
| **Solid** | + types 7–18 + Can I…? pass 1 | 12 × 70 min + 99 × 2 min ≈ **+17 h** |
| **Top (1.0)** | + 2 timed mocks + Can I…? pass 2 + cheat sheet | 2 × (90 + 45) min + 3.3 h ≈ **+8 h** — 1.0 means losing at most 90 − 85.5 = 4.5 points |

One type = 40 min first attempt + 2 × 15 min redos = 70 min. Total ≈ 7 + 17 + 8 = **32 h** ÷ ~7 study weeks ≈ **4.5 h/week**. The mock is only one sample, so the Floor is where the first hours go, not a guarantee.

## 🧪 Mock 2 recipe (90 min)
4 explain questions (from the Can I…? lists) · 3 calculations (new numbers, from the sheets) · 1 "analyze this solution" (e.g. *a switched network with redundant links and no STP — what happens?*) · 1 "choose a solution" (e.g. *MAC protocol for a busy WLAN?*). Mark with the notes, log every mistake.

## 📝 Cheat sheet (if allowed again: one side)
Build it from your **recipe papers** and the facts you **missed twice**. Don't copy what the exam prints. Not printed in WS25, so worth a place: TCP Seq/Ack rules, Dijkstra steps, CRC method, Hamming rules (detect k: d = k + 1 · correct k: d = 2k + 1), subnet method, port numbers, header sizes, MSS = MTU − 40, RIP limit 15 hops.

- [ ] Ask Prof. Hahm or the tutor: exam date? allowed aids?
