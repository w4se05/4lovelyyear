---
title: 3rd Year project map
type: map
up: "[[00 Start Here]]"
tags:
  - graph
  - map
---

# 3rd Year: project map (read this, not the folders)

One-page index of the whole vault. Built 4 Dec 2026 by merging the 5 course graphs; re-merged 8 Dec 2026 after CN 06–08 were added (now 1622 concepts, 3087 links). OOP Java is not included.

## Rule for any session
1. Read only this file at the start. Do not open course folders, notes or graph.json.
2. To answer a question, query the merged graph and read just the section you need:
   - `graphify query "question" --graph 3rd/Graph/graph.json --budget 1500`
   - `graphify explain "Concept" --graph 3rd/Graph/graph.json`
   - `graphify path "A" "B" --graph 3rd/Graph/graph.json`
   - `graphify section "Heading" --graph <course>/Graph/graph.json`
3. Deeper course map if needed: `<course>/Graph/GRAPH_REPORT.md` (about 2.5k tokens each).
4. graphify is not installed by default in cloud sessions: `pip install graphifyy==0.9.124`.

## Courses and topic clusters
**OpSyS** (OS 01-10, exam): File systems (FAT, ext, NTFS) · Synchronization, deadlocks, IPC · Virtualization and containers · OS history · Processes and memory layout · Paging and page replacement · CPU scheduling · Kernel architectures · Von Neumann and CPU · RAID · Disk geometry · Flash/SSD. Extras: Practice/OS Calculations, OS Shell Reference, Summary/OS A4 Sheet Draft.

**CompNet** (CN 01-08, exam; CN 06-08 built from the WS25 edition in `WS2627/CompNet/WS25 reference/`): Physical layer and media · Network basics and layer models · Framing, Ethernet and switching (STP, MAC addresses) · MAC protocols and error control · Topologies · Network layer IP (CN 05): logical addresses IPv4/IPv6 · subnet calculation · CIDR and address classes · ARP, NDP and autoconfiguration (DHCP, SLAAC) · NAT and IPv6 address types · IPv4 header and fragmentation · IPv6 header and ICMP · traceroute · Routing (CN 06): AS, IGP/EGP, RIB/FIB, longest prefix match, Bellman-Ford, RIP, count-to-infinity, split horizon, Dijkstra, OSPF areas, BGP path vector · Transport (CN 07): ports, sockets, TCP header, Seq/ACK, handshake, flow control, sliding window, silly window, congestion control, slow start, AIMD, fast retransmit/recovery, UDP, QUIC · Application (CN 08): DNS (FQDN, RRs, resolution, TTL), HTTP (methods, status codes, vhosts, versions), e-mail (SMTP, IMAP, POP3), MQTT, CoAP, exam info. Extras: Practice/CN Formula Sheet (§8 subnetting, §9 routing, §10 TCP drills), Practice/CN Mock Exam (official WS25 mock with hidden solutions).

**DB** (DB 01-07, exam): DBMS concepts and views · Relational algebra · Tuple calculus · Quantifiers and division · Subqueries and aggregation · SQL basics, DDL, NULL · Modification, recursion, sheet 8 (in DB 06 §7) · Keys and schema · Data models and design phases · ER model and cardinalities (DB 07: (min, max), weak entities, is_a, design decisions). Extras: Practice/DB Query Patterns, DB Test Database (.md/.sql).

**SWE-A** (SE 01-06, pass/fail, team report due 25 Jan 2027): UML behaviour diagrams · Requirements engineering · Class diagrams and OO analysis · Scrum events and artifacts · Process models and course project · SE phases and project failure · ISO 25010 quality · Agile foundations · Use case diagrams. Extras: Practice/SE UML Notation and Mistakes, Summary/SE Report Skeleton (no drafted report text).

**Statistics** (ST 01-05, exam): Probability and Bayes · Covariance, correlation, chi-square · Describing data and plots · Distributions, cdf/pdf · Expectation and inequalities · Simulation and Monte Carlo · Counting and discrete families · Binomial/Poisson/Normal approximation · dplyr data workflow · Frequency tables · Sampling distributions. Extras: Practice/ST R Cookbook, ST Timed Tasks, ST Exam Template.Rmd, Summary/ST Cheat Sheet Draft.

## Where things live
- Notes: `3rd/<course>/Notes/<CODE> NN Title.md` (main study material). Cards, Practice, Summary beside them.
- Study system: `3rd/00 Study System/` (Start Here, Master Calendar, Error Log, tutor prompts, per-course Project Instructions).
- Course slides and sheets: `WS2627/<course>/Lect` and `/Ex` (PDFs, large; open one page range only when needed).
- Old raw lecture notes in course roots (e.g. `CompNet/01-Basics.md`, `OpSyS/01_OS_...md`) are superseded by Notes/; don't read them.

## Rebuild
When new notes land (CN 06+, DB 08+, ST 06+, new SE notes): rebuild that course graph into `<course>/Graph/`, then rerun `graphify merge-graphs` on the 5 course graph.json files with `--out 3rd/Graph/graph.json` and update this map.
- Cheap incremental rebuild (used 4 Dec for DB 07 / CN 05, 8 Dec for CN 06–08): keep the course graph.json, extract only the new notes' concepts as graphify nodes/edges, then `build_from_json` + `cluster` + `to_json`/`to_html` + report, and re-merge. No full re-extraction needed.
