---
tags: [study-plan, computer-networks]
course: "Computer Networks (WS2627) — Prof. Hahm"
updated: 2026-12-08
---

# 🌐 Computer Networks — Study Plan (target 1.0)

> [!abstract] Exam facts
> - **Written exam, 90 min** (module handbook). WS26 date and aids: **not announced yet**. Last year (WS25) the aids were **one single-sided cheat sheet + calculator**, and formulas, numbers and conversion tables were printed on the exam. Practise with the official WS25 mock exam: [[CN Mock Exam]] (9 tasks, 90 points, 45 to pass).
> - What the exam checks (script 01 "About"): **explain** main concepts **in your own words**, **select** a suitable solution for a problem, **analyze** a given solution and **detect problems**, **explain** your answers. → understanding beats memorizing; explaining out loud and the exercise sessions matter most.
> - Exercises are not mandatory, but per the script *"the vast majority of those who regularly and actively participate in the exercises pass the exam."* VGU groups: **Mon 10:00–11:30** or **Tue 16:00–17:30**, room 1-237. Lecture: **Tue 14:15–15:45**, 4-Audimax.
> - Taught up to script 06 (network layer: IP, 1 Dec). Still to come: routing, transport (TCP, UDP), application (DNS, HTTP). **Already covered from the WS25 edition** (same lecturer, scripts 01–06 identical in both years): [[CN 06 Network Layer Routing]], [[CN 07 Transport Layer]], [[CN 08 Application Layer]]. Files: `WS2627/CompNet/WS25 reference/` (scripts 01–10, sheets 1–6, exercise sessions 01–11 with official answers, mock exam). When the WS26 scripts 07+ appear, compare them with these notes.
> - Links: [course page](https://teaching.dahahm.de/teaching/compnet_ws26.html) (scripts, sheets, **Glossary**) · books: Tanenbaum/Feamster/Wetherall *Computer Networks* 6e, Kurose/Ross *Computer Networking* 8e (free via the library) · many sheet tasks come from Jörg Roth, *Prüfungstrainer Rechnernetze* (German, exam-style tasks) · back to [[00 Start Here]] · [[Master Calendar]]

## 🗺️ Course mind map
```mermaid
mindmap
  root((Computer Networks))
    Basics
      components and protocols
      cast schemes and duplex
      bandwidth throughput latency
      topologies
      OSI and TCP IP models
    Physical layer
      signals bit rate baud
      Hartley and Shannon
      line codes and modulation
      media and last mile
    Data link layer
      framing and stuffing
      Ethernet frame and MAC addresses
      bridges switches STP
      ALOHA CSMA CSMA CA MACA
      parity CRC Hamming
    Network layer
      IPv4 IPv6 addressing
      subnetting CIDR NAT
      ARP NDP ICMP
      DHCP SLAAC
    Routing
      distance vector RIP
      link state OSPF Dijkstra
      BGP
    Transport layer
      UDP and TCP
      ports and handshake
      flow and congestion control
    Application layer
      DNS
      HTTP
      e-mail SMTP IMAP
```

## 📍 Topic tracker
Note: your note numbers differ from the script numbers (script 01 is only "About").

| Script | Topic | Lecture | Note | Deck | Sheet | Conf. | Status |
|---|---|---|---|---|---|---|---|
| [02](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-02.pdf) | Basics | 13 Oct | [[CN 01 Basics]] | [[CN-01 Basics]] | [sheet 1](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Ex/compnet-ws26-exercise-sheet-01.pdf) | | ☐ |
| [03](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-03.pdf) | Physical layer | 27 Oct | [[CN 02 Physical Layer]] | [[CN-02 Physical Layer]] | [sheet 2](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Ex/compnet-ws26-exercise-sheet-02.pdf) | | ☐ |
| [04](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-04.pdf) | Data link: framing, switching | 10 Nov | [[CN 03 Data Link Framing and Switching]] | [[CN-03 Framing and Switching]] | [sheet 3](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Ex/compnet-ws26-exercise-sheet-03.pdf) | | ☐ |
| [05](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-05.pdf) | Data link: MAC, error control | 24 Nov | [[CN 04 Data Link MAC and Error Control]] | [[CN-04 MAC and Error Control]] | sheet 3 (MAC) + next sheet | | ☐ |
| [06](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-06.pdf) | Network layer: IP (addressing, ARP/NDP, subnetting, NAT, IPv6, ICMP, DHCP/SLAAC) | 1 Dec | [[CN 05 Network Layer IP]] | [[CN-05 Network Layer IP]] | [sheet 4](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Ex/compnet-ws26-exercise-sheet-04.pdf) (ex. 1–2 in CN 04, ex. 3–9 in CN 05) | | ☐ |
| [07 (WS25)](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Lect/compnet-ws25-07.pdf) | Network layer: routing (Bellman-Ford, RIP, Dijkstra, OSPF, BGP) | Dec | [[CN 06 Network Layer Routing]] | [[CN-06 Routing]] | [WS25 sheet 5](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Ex/compnet-ws25-exercise-sheet-05.pdf) | | ☐ |
| [08 (WS25)](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Lect/compnet-ws25-08.pdf) | Transport layer: TCP, UDP, flow and congestion control, QUIC | Jan | [[CN 07 Transport Layer]] | [[CN-07 Transport Layer]] | [WS25 sheet 6](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Ex/compnet-ws25-exercise-sheet-06.pdf) ex. 1–6 | | ☐ |
| [09 (WS25)](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Lect/compnet-ws25-09.pdf) + [10](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Lect/compnet-ws25-10.pdf) | Application layer: DNS, HTTP, e-mail; course summary | Jan | [[CN 08 Application Layer]] | [[CN-08 Application Layer]] | WS25 sheet 6 ex. 7–8 | | ☐ |

Official answers for every sheet: WS26 [session 02](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-02.pdf) (sheet 1), [session 04](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-04.pdf) (sheet 2), [session 06](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-06.pdf) (sheet 3); WS25 [session 08](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-08.pdf) (sheet 4, identical), [session 10](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-10.pdf) (sheet 5), [session 11](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-11.pdf) (sheet 6). All answers in CN 01–08 are now checked against them.
Linux basics: [sheet 0](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Ex/compnet-ws26-exercise-sheet-00.pdf) · official solutions in the exercise-session slides: [session 02 → sheet 1](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-02.pdf) · [session 04 → sheet 2](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-04.pdf) · [script 01](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/Lect/compnet-ws26-01.pdf) = course info and exam goals.
**Your study material:** the notes `Notes/CN 01–08` (each ends with ✍️ Practice: all sheet questions with hidden answers, and ✅ Can I…?) and [[CN Formula Sheet]] (every calculation type with drills, incl. Dijkstra and TCP) and [[CN Mock Exam]] (official WS25 mock with hidden solutions).

## 🛠️ Method: understand it well enough to explain it
- **Exercise session every week** (Mon 10:00 or Tue 16:00, 1-237). Try the sheet for at least 30 min **before** you go, so the session is for fixing, not for copying. The script itself says almost everyone who takes part regularly passes.
- **After each Tuesday lecture (20 min):** answer the **self-check questions** at the end of the script out loud, or in 1–3 sentences, without notes. Mark the ones you couldn't answer: those are your revision list.
- **Formula sheet:** [[CN Formula Sheet]]. Do its drills closed-book; new formulas (e.g. subnetting) get added there.
- **Cards are optional.** The CN-01…08 decks are for quick review; the ✍️ Practice section of each note is the main drill.

## 📅 Week by week (matches the [[Master Calendar]])
**Every week until 24 Jan:** exercise session + self-check questions after the lecture.
- [ ] **30 Nov – 6 Dec:** sheet 2 (compare with [session 04](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-04.pdf))
- [ ] **7–13 Dec:** sheet 3 (stuffing, bridges, STP, MAC)
- [ ] **14–20 Dec:** all self-check questions of scripts 02–06, short written answers, no notes
- [ ] **28 Dec – 3 Jan:** formula sheet v1 + calculation drill (data rate, latency, Shannon/Hartley, CRC, Hamming)
- [ ] **4–10 Jan · 11–17 Jan:** sheet of the week (sheet 4: subnetting ex. 4 and NAT ex. 6 on paper first)
- [ ] Ask Prof. Hahm or the tutor: allowed aids? exam date? sample questions?

**Phase B, build-up (25 Jan until E−14)**
- [ ] 🧪 **Mock 1** = the official WS25 mock exam: [[CN Mock Exam]] (90 min, closed-book, then mark)
- [ ] **Glossary pass 1** (course page → Glossary: one sentence per term)
- [ ] Self-check questions of the later scripts, all of them

**Phase C, exam mode**
- [ ] **E−14 … E−8:** one chapter a day explained out loud ([[AI Prompts v2#Prompt B — Examiner quiz|Prompt B]]) + calculation drill
- [ ] **E−7:** 🧪 **mock 2** · **Glossary pass 2**
- [ ] **E−2 … E−1:** Error Log + your revision list · sleep · nothing new

**Mock recipe (90 min):** 4 explain questions (self-check style) · 3 calculations (from sheets) · 1 "analyze this solution" (e.g. *"a colleague builds a switched network with redundant links and no STP — what happens?"*) · 1 "choose a solution" (e.g. *"MAC protocol for a busy WLAN?"*). Mark with your notes, log errors.

## ⭐ Gold examples — master these closed-book
1. **Prussian semaphore**: data rate and end-to-end latency → [[CN 01 Basics]] §1.9 · sheet 1 ex. 1
2. **Transfer time** / storing vs. transmitting data → [[CN 01 Basics]] §1.9 · sheet 1 ex. 3–4 · exercise session 02
3. **33.6k modem**: bits per symbol, required SNR, signal power → [[CN 02 Physical Layer]] §1.7 · sheet 2 ex. 4 · official solution: [session 04](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/compnet-ws26-exercise-04.pdf), PDF p. 31–38
4. **Draw NRZ and Manchester** for a bit string, find the problem of NRZ → [[CN 02 Physical Layer]] §2 · sheet 2 ex. 3 · official answers: session 04, p. 23–30
5. **Byte stuffing** (BISYNC) and **bit stuffing** (HDLC) → [[CN 03 Data Link Framing and Switching]] §2.2–2.3 · sheet 3 ex. 1–2
6. **Switch loop + STP root election** → [[CN 03 Data Link Framing and Switching]] §6 · sheet 3 ex. 4–5
7. **CRC** computation and check → [[CN 04 Data Link MAC and Error Control]] §4.5
8. **Hamming distance**: detect/correct k errors → [[CN 04 Data Link MAC and Error Control]] §4.3 (+ Hamming(7,4) in §4.6)
9. **CSMA/CA vs. MACA** timeline, hidden terminal → [[CN 04 Data Link MAC and Error Control]] §2.3–2.4
10. **Subnet calculation** (network, first/last host, broadcast, hosts) → [[CN 05 Network Layer IP]] §4.6 · sheet 4 ex. 4 · [[CN Formula Sheet]] §8
11. **NAT table** fill-in (4 messages) → [[CN 05 Network Layer IP]] §4.8 · sheet 4 ex. 6
12. **IPv6 shorten / expand** and address types → [[CN 05 Network Layer IP]] §5.2–5.4 · sheet 4 ex. 5, 7
13. **Dijkstra** step table (cost + predecessor) → [[CN 06 Network Layer Routing]] §6.2 · WS25 sheet 5 ex. 4 · mock Q7 (9 P)
14. **Bellman-Ford / RIP tables** and **count-to-infinity** → [[CN 06 Network Layer Routing]] §5 · WS25 sheet 5 ex. 3
15. **TCP table**: flags, payload, Seq, Ack for handshake, data, teardown → [[CN 07 Transport Layer]] §4 · WS25 sheet 6 ex. 3 · mock Q6 (14 P)
16. **Slow start / timeout / window ÷ RTT** → [[CN 07 Transport Layer]] §6 · WS25 sheet 6 ex. 4 · [[CN Formula Sheet]] §10
17. **What happens when you open a web page / send webmail** (all protocols, purposes) → [[CN 08 Application Layer]] §7 · WS25 sheet 6 ex. 8

## 🧮 Formulas you must be able to use without thinking
Full version with methods and drills: [[CN Formula Sheet]].
r_b = r_s · log₂ V · Hartley R = 2H log₂ V · Shannon R = H log₂(1 + S/N) · S/N = 10^(dB/10) · t_lat = t_prop + t_trans + t_wait · t_prop = d / (c · v_f) · t_trans = size / R · bits on the line = R · t_prop · interframe gap = 96 bit times · detect k errors: d = k + 1 · correct k errors: d = 2k + 1 · hosts = 2^(32−p) − 2 · network = IP AND mask · block = 256 − mask byte · MSS = MTU − 40 · throughput = window / RTT · next Seq = Seq + payload (SYN/FIN +1) · RIP: 15 · 30 s = 7:30 min
