---
title: 'Network Layer: Routing (inter-networking, autonomous systems, IGP/EGP, routing vs. forwarding, RIB/FIB, routing schemes, metrics, distance vector and Bellman-Ford, RIP, count-to-infinity, split horizon, link state and Dijkstra, OSPF areas, IS-IS, BGP, RPL, OLSR)'
aliases:
  - CN 06
course: Computer Networks
code: CN 06
type: note
lecture: 7
source: WS2627/CompNet/WS25 reference/Lect/compnet-ws25-07.pdf (WS25 edition; WS26 script 07 not out yet)
sheet: WS25 sheet 5 (official answers in WS25 exercise session 10)
status:
up: "[[00 CompNet Plan]]"
prev: "[[CN 05 Network Layer IP]]"
next: "[[CN 07 Transport Layer]]"
clueless: "[[CN 06 Network Layer Routing - Clueless]]"
cards:
  - "[[CN-06 Routing]]"
tags:
  - cn
  - note
---

# CN 06 — Network Layer: Routing

> [!nav] ↑ [[00 CompNet Plan|Plan]] · ← [[CN 05 Network Layer IP|CN 05]] · → [[CN 07 Transport Layer|CN 07]] · 🐣 [[CN 06 Network Layer Routing - Clueless|Clueless version]] · 🃏 [[CN-06 Routing|Cards CN-06]]

> [!warning] Source: WS25 edition
> Your WS26 course hasn't released script 07 yet. This note is built from the **WS25 script 07** (same lecturer; scripts 01–06 were identical in both years) and **WS25 sheet 5** with the **official answers from WS25 exercise session 10**. When the WS26 script comes out, check it against this note for changes.

> [!abstract] The big picture
> CN 05 gave every host a **logical address** and showed how a router **forwards** one packet. This lecture answers the question CN 05 left open: **how does a router know which way to send a packet?**
> - The Internet is a network of **autonomous systems** (ASes, roughly one per provider/organisation). **Inside** an AS an **IGP** (RIP, OSPF, IS-IS) finds paths; **between** ASes the **EGP** **BGP** does.
> - **Routing** = finding paths (distributed, between routers, fills the **RIB**). **Forwarding** = sending one packet out of the right port (local, uses the **FIB**).
> - Two big families of adaptive routing: **distance vector** (each router only talks to its **neighbours**, **Bellman-Ford**, e.g. **RIP**; little overhead, slow, **count-to-infinity**) and **link state** (every router learns the **whole topology** by flooding and runs **Dijkstra**, e.g. **OSPF**; fast, more overhead).
> - **BGP** is neither: it's a **path vector** protocol driven by **policies**.

> [!info] Exam focus
> - ==Dijkstra by hand==: distance + predecessor for every node from a start node (mock exam Q7, ==9 of 90 points==; sheet 5 ex. 4). Write a step table.
> - ==Bellman-Ford / RIP tables== round by round (sheet 5 ex. 3; script example).
> - ==Count-to-infinity==: what happens, why, the $15 \cdot 30\ \text{s} = 7{:}30$ min calculation, countermeasures (finite ∞, triggered updates, ==split horizon==, ==poison reverse==).
> - ==Which interface does the kernel choose?== for a routing table → ==longest prefix match== (sheet 5 ex. 2.2). ==Does the packet leave the subnet?== → AND with the mask (sheet 5 ex. 2.1, mock Q5b).
> - ==Classify protocols==: RIP = intra-AS, distance vector · OSPF = intra-AS, link state · BGP = inter-AS, ==path vector== (sheet 5 ex. 1).
> - ==DV vs. LS== advantages/drawbacks; hop count drawback.
> - Definitions: AS, IGP/EGP, routing vs. forwarding, RIB/FIB, routing metric, source vs. hop-by-hop, reactive vs. proactive.
> - The script's closing questions (in ✍️ Practice). ==Skip:== OSPF internals (the script says "not discussed in detail"), the CAIDA map, RFC numbers beyond the main ones.

---

## 1. Inter-networking: what happens when a packet crosses a router

The Internet joins **many networks with different layer 1/2 technologies** (Ethernet, WLAN, DSL, …). The network layer's job is to **interconnect** them.

**Scenario** (all hosts have public IPs): host **X** in network A sends an IP packet to host **Y** in network B, with one router between them.

1. X knows Y's **IP address** (e.g. from DNS, CN 08).
2. X **applies its netmask** to its own address and to Y's address. **Different network IDs** → Y is in **another logical network** → X can't deliver directly; it sends the packet to its **default gateway** (the router).
3. X wraps the IP packet in a **frame** addressed to the **router's MAC** (found with ARP). In the IP header: **source = IP of X**, **destination = IP of Y**.
4. The router receives the frame, takes out the IP packet and looks up the destination in its **forwarding table** (which lists all logical networks it's connected to and where to send everything else).
5. The router is connected to Y's physical network through one of its NICs. It finds **Y's MAC with ARP**.
6. The router puts the IP packet into a **new frame**: source MAC = **router**, destination MAC = **Y**.
7. If network B's **MTU** is smaller than network A's, the router may have to **fragment** the packet (IPv4 only, [[CN 05 Network Layer IP#4.9 Fragmentation|CN 05 §4.9]]).

> [!definition] What changes at each hop, and what doesn't
> | | Changes at every hop | Stays the same end to end |
> |---|---|---|
> | **MAC addresses** (layer 2) | ✅ new frame per link: source = sending interface, destination = next hop | |
> | **IP addresses** (layer 3) | | ✅ source = X, destination = Y (without NAT) |
> | TTL / hop limit | ✅ decremented by 1 | |
> | Header checksum (IPv4) | ✅ recomputed (TTL changed) | |

^def-what-changes-at-each-hop-and-what-doesn

> [!warning] Trap
> "The router replaces the destination IP with its own" is **wrong**. Only the **MAC** addresses change per hop. (Exception: a **NAT** router rewrites IPs and ports, [[CN 05 Network Layer IP#4.8 Network Address Translation (NAT)|CN 05 §4.8]].)

---

## 2. Autonomous systems: how the Internet is structured

> [!definition] Autonomous system (AS)
> A group of logical networks that
> - is **operated and managed by the same organisation** (an ISP, a company, a university), and
> - uses **the same routing protocol** inside, the **Interior Gateway Protocol (IGP)** (also: **intra-domain** routing protocol).
>
> ASes are connected by routers called **gateways**. Routing **between** ASes uses an **Exterior Gateway Protocol (EGP)** (also: **inter-domain** routing protocol). Today's EGP is **BGP**.

^def-autonomous-system-as

> [!definition] Autonomous System Number (ASN)
> Every AS has a **unique ASN**. **IANA** assigns blocks of ASNs to the **Regional Internet Registries (RIRs)**, which assign them to organisations in their region. Europe: **RIPE NCC**. (Frankfurt UAS sits in **AS680**, the DFN research network, sheet 5 ex. 5.)

^def-autonomous-system-number-asn

| | IGP (intra-domain) | EGP (inter-domain) |
|---|---|---|
| Where | inside **one** AS | **between** ASes |
| Goal | **best path** by a technical metric (hops, cost) | reachability under **policies** (business relations, preferences) |
| Examples | **RIP**, **OSPF**, **IS-IS** | **BGP** |

> [!info] Three kinds of AS (Tanenbaum, sheet 5 ex. 5.2)
> **Stub** networks (only one connection to the rest of the Internet), **multi-connected** (multihomed) networks (several connections, but don't carry others' traffic), and **transit** networks (carry traffic between other ASes, i.e. backbone providers).

---

## 3. Routing vs. forwarding

> [!definition] Routing vs. forwarding
> | | **Routing** | **Forwarding** |
> |---|---|---|
> | What | **determining the path** through the network | **passing one packet** from the incoming to the right **outgoing port** |
> | Where | **distributed** process **among routers** | **local** process on **one** host/router |
> | Based on | topology discovery and path finding | the **forwarding table** |
> | Table | **Routing Information Base (RIB)**: auxiliary table with what the router has learned | **Forwarding Information Base (FIB)**: result of the local routing decision, only the **best next hop** per destination |
> | Speed | slow (seconds, minutes) | fast (per packet, nanoseconds in hardware) |

^def-routing-vs-forwarding

> [!tip] See your own FIB
> `netstat -r` (Windows and Linux) or `ip route show` (Linux). Columns: destination network, gateway (next hop, `0.0.0.0` = directly connected), mask, flags (`U` up, `G` via gateway, `H` host route), interface.

### 3.1 How a forwarding table is used: longest prefix match

The script doesn't name it, but sheet 5 ex. 2.2 needs it:

> [!definition] Longest prefix match
> For a destination address, check **every** entry: does `destination AND genmask` equal the entry's destination? Of all matching entries, take the one with the **longest mask** (most 1-bits, most specific). The **default route** `0.0.0.0/0` matches everything but has the shortest mask, so it's used only when nothing else matches.

^def-longest-prefix-match

> [!example]- Example: which interface for 10.207.51.4? (sheet 5 ex. 2.2)
> | Destination | Genmask | Prefix | Iface |
> |---|---|---|---|
> | 0.0.0.0 | 0.0.0.0 | /0 | eth0 (via 10.2.0.1) |
> | 10.2.0.0 | 255.255.255.0 | /24 | eth1 |
> | 10.204.0.0 | 255.252.0.0 | /14 | wlan0 |
> | 10.200.0.0 | 255.248.0.0 | /13 | eth2 |
> | 172.17.8.15 | 255.255.255.255 | /32 | eth2 |
> | 192.168.23.0 | 255.255.255.0 | /24 | wlan1 |
> | 192.168.42.0 | 255.255.255.240 | /28 | eth3 |
>
> 10.207.51.4: second byte 207 = `11001111`.
> - /13 (mask byte 248 = `11111000`): 207 AND 248 = `11001000` = 200 → matches **10.200.0.0/13** (covers 10.200–10.207).
> - /14 (mask byte 252 = `11111100`): 207 AND 252 = `11001100` = 204 → matches **10.204.0.0/14** (covers 10.204–10.207).
> - Both match → the **longer** prefix wins → **wlan0**.

---

## 4. Routing schemes

**Static** routing tables (typed in by hand) are **not flexible enough** for the constantly changing Internet. A **routing scheme** lets routers **monitor and exchange topology information**, so that each router can make correct forwarding decisions. It is built on a **routing algorithm** that updates the local forwarding tables.

> [!definition] Requirements for a routing scheme
> **Scalability** · **low overhead** (local and network resources) · **fault tolerance** · **loop freedom**.

^def-requirements-for-a-routing-scheme

### 4.1 Classification of routing algorithms

```mermaid
flowchart TD
  R[Routing algorithms] --> S[Static]
  R --> A[Adaptive]
  A --> I[Isolated / local]
  A --> C[Central]
  A --> D[Distributed]
  I --> F[Flooding]
  I --> H[Hot potato]
  D --> DV[Distance vector routing]
  D --> LS[Link state routing]
```

### 4.2 Local (isolated) routing decisions

| | How | Advantage | Drawback |
|---|---|---|---|
| **Flooding** | epidemic principle: forward every packet on **all** interfaces **except** the one it came in on | very **simple**, **robust** against router failures (if any path exists, it's found) | **huge overhead**; needs **loop detection** (hop counter, sequence numbers) to avoid **broadcast storms** |
| **Hot potato** | forward every packet **immediately** on the **next free port** | simple, **very fast**, keeps the local queues empty | **inefficient** (packets wander around) |

> [!warning] Mock exam Q1(j)
> "Local routing decisions are usually **more efficient** than distributed algorithms because less communication is needed" → **wrong**. Local algorithms know almost nothing about the topology, so they perform **very badly** (flooding wastes capacity, hot potato takes detours).

### 4.3 Who decides the path? Source routing vs. hop-by-hop routing

| | **Source routing** | **Hop-by-hop routing** |
|---|---|---|
| Who decides | the **source** puts the **whole path** into every packet (e.g. `1,3,4,7,6`) | **each router** decides the **next hop** |
| Advantage | intermediate routers need **no state** | **fault tolerant**: if a downstream link breaks, a router can choose another next hop |
| Drawback | **no fault tolerance** if a router/link on the path breaks | **extra effort** in every router (tables, lookups) |

### 4.4 When is the path searched? Reactive vs. proactive

| | **Reactive** (on demand) | **Proactive** (table-driven) |
|---|---|---|
| How | path is found and maintained **only when needed** | **all** paths are found and maintained **in advance** |
| Advantage | **less control overhead** | **no path acquisition delay**, no buffering |
| Drawback | **delay** before the first packet, user data must be **buffered** | **overhead from control traffic** even for unused paths |
| Examples | (ad-hoc protocols such as AODV) | **RIP**, OSPF, **OLSR**, RPL |

### 4.5 Routing metrics

> [!definition] Routing metric
> The **cost per link** defined by the routing protocol, used to compare paths and choose the **best** one. Path cost = **sum** of the link costs.
> Typical metrics: **hop count** · **maximum throughput** (bandwidth) · **latency** · **link quality** (e.g. **ETX**, expected/estimated transmission count: how many transmissions a packet needs on average on a lossy link) · **energy** resources (sensor networks) · …

^def-routing-metric

---

## 5. Distance vector routing

> [!definition] Distance vector routing
> - Goal: every router keeps a list of the **cheapest path to every destination**: per destination the **distance** (metric) and the **next hop** (the "vector").
> - Every router **periodically sends its table to its direct neighbours only**.
> - If a received table contains a path to a **new destination** or a **cheaper path** to a known one, the router **updates** its own table.
> - It implements the **Bellman-Ford algorithm** (distributed).

^def-distance-vector-routing

### 5.1 Bellman-Ford algorithm

Notation: router $R_i$ stores for every destination $R_k$ a next hop $\text{Hop}_{ik}$ and a cost $\text{Metric}_{ik}$.

1. **Initialisation:**
   - for itself ($k = i$): $\text{Hop}_{ii} \leftarrow R_i$, $\text{Metric}_{ii} \leftarrow 0$
   - for every other destination: $\text{Hop}_{ik} \leftarrow ?$, $\text{Metric}_{ik} \leftarrow \infty$
2. **Direct neighbours:** for each neighbour $R_j$: $\text{Hop}_{ij} \leftarrow R_j$, $\text{Metric}_{ij} \leftarrow \text{Distance}(R_i, R_j)$.
3. **Exchange:** every neighbour $R_j$ sends its table to $R_i$. For every entry $R_k$ in that table, $R_i$ checks

$$\text{Metric}_{ij} + \text{Metric}_{jk} < \text{Metric}_{ik} \;?$$

   If yes: $\text{Hop}_{ik} \leftarrow R_j$ and $\text{Metric}_{ik} \leftarrow \text{Metric}_{ij} + \text{Metric}_{jk}$.
4. Repeat step 3 every round until **nothing changes** any more → **convergence**.

> [!tip] In words
> "If my neighbour can reach $k$ for $x$, and my neighbour costs me $y$, then I can reach $k$ for $x + y$ through that neighbour. Keep it if it's cheaper than what I have."

> [!example]- Script example (6 routers, from Roth, *Prüfungstrainer*)
> Links and costs: R1–R2 **1**, R2–R3 **1**, R1–R4 **10**, R1–R5 **4**, R2–R4 **3**, R3–R4 **8**, R3–R5 **1**, R3–R6 **7**, R4–R5 **11**, R5–R6 **5**.
>
> ```mermaid
> flowchart LR
>   R1 ---|1| R2 ---|1| R3
>   R1 ---|10| R4
>   R1 ---|4| R5
>   R2 ---|3| R4
>   R3 ---|8| R4
>   R3 ---|1| R5
>   R3 ---|7| R6
>   R4 ---|11| R5
>   R5 ---|5| R6
> ```
>
> **Round 1 (direct neighbours only)**, table of R1: R1 0 · R2 via R2 **1** · R4 via R4 **10** · R5 via R5 **4** · R3, R6 ∞.
>
> **Round 2**, R1 gets R2's table (R3: 1, R4: 3) and R5's table (R3: 1, R6: 5):
> - R3 via R2: $1 + 1 = 2$ < ∞ → **R3 via R2, 2**
> - R4 via R2: $1 + 3 = 4$ < 10 → **R4 via R2, 4**
> - R6 via R5: $4 + 5 = 9$ < ∞ → **R6 via R5, 9**
>
> **Round 3**: R2 now knows R5 via R3 for 2 → R1: R5 via R2 $1 + 2 = 3$ < 4 → **R5 via R2, 3**.
> **Round 4**: R2 now knows R6 via R3 for 7 → R1: R6 via R2 $1 + 7 = 8$ < 9 → **R6 via R2, 8**. After that nothing changes: **converged**.
>
> **Final tables** (destination: next hop / cost):
>
> | Router | R1 | R2 | R3 | R4 | R5 | R6 |
> |---|---|---|---|---|---|---|
> | **R1** | – / 0 | R2 / 1 | R2 / 2 | R2 / 4 | R2 / 3 | R2 / 8 |
> | **R2** | R1 / 1 | – / 0 | R3 / 1 | R4 / 3 | R3 / 2 | R3 / 7 |
> | **R3** | R2 / 2 | R2 / 1 | – / 0 | R2 / 4 | R5 / 1 | R5 / 6 |
> | **R4** | R2 / 4 | R2 / 3 | R2 / 4 | – / 0 | R2 / 5 | R2 / 10 |
> | **R5** | R3 / 3 | R3 / 2 | R3 / 1 | R3 / 5 | – / 0 | R6 / 5 |
> | **R6** | R5 / 8 | R5 / 7 | R5 / 6 | R5 / 10 | R5 / 5 | – / 0 |
>
> Note: the **direct** link is often **not** the best (R1–R4 costs 10, but R1→R2→R4 costs 4; R3–R6 costs 7, but R3→R5→R6 costs 6). Good news ("cheaper path") spreads **one hop per round**. (Results checked with a Python simulation.)

### 5.2 RIP: Routing Information Protocol

> [!definition] RIP
> - The **first IGP** used in the Internet, **RFC 1058**, **distance vector**, **proactive**.
> - RIP messages are exchanged **every 30 seconds** as **UDP** datagrams (port 520) between neighbours.
> - Metric: **hop count**.
> - Maximum **15 hops**; **∞ := 16** (unreachable).
> - One message carries **at most 25** routing table entries.

^def-rip

### 5.3 The count-to-infinity problem

Good news travels fast, **bad news travels slowly**. Chain of three routers **A – B – C**, every link costs 1. Converged state (distance to A): A **0**, B **1**, C **2**.

**Now the link A–B fails.**
- **Round 1:** B hears nothing from A any more. But C still advertises "A in **2**". B doesn't know that C's route goes **through B itself**, so it thinks "via C: $2 + 1 = 3$" → B stores **3**.
- **Round 2:** C hears "A in 3" from B, its next hop to A → C stores $3 + 1 =$ **4**.
- **Round 3:** B hears 4 from C → **5**. And so on: the two routers push each other up by 2 every two rounds.

| Round | A | B | C |
|---|---|---|---|
| before failure | 0 | 1 | 2 |
| 1 | 0 | 3 | 2 |
| 2 | 0 | 3 | 4 |
| 3 | 0 | 5 | 4 |
| 4 | 0 | 5 | 6 |
| … | … | … | … |
| 12 | 0 | 13 | 14 |
| 13 | 0 | 15 | 14 |
| 14 | 0 | 15 | **∞** |
| 15 | 0 | **∞** | **∞** |

Only when the values reach **∞ = 16** do both routers know A is unreachable. Meanwhile packets for A **loop** between B and C.

> [!definition] Count-to-infinity
> After a link failure, distance vector routers keep **increasing** their distance to the lost destination **step by step** because they learn **outdated** routes from each other (routes that lead back through themselves), until the distance reaches the protocol's **∞**. Cause: a router only knows **distances**, not **paths**, so it can't see that a neighbour's route goes through itself.

^def-count-to-infinity

> [!example]- Calculation from the script: how long can it take?
> Advertisements every **30 s**, ∞ is reached after **15** steps:
> $$15 \cdot 30\ \text{s} = 450\ \text{s} = 7{:}30\ \text{min}$$
> Without **triggered updates**, it can take up to **7 minutes 30 seconds** until a failure between two routers is detected and the routes are marked unavailable.

> [!definition] Countermeasures
> | Countermeasure | Idea |
> |---|---|
> | **Finite ∞** | define a small "infinity" (RIP: 16), so counting stops. Limits the network diameter to 15 hops, and still wastes time |
> | **Triggered updates** | send an update **immediately** when a route changes instead of waiting for the next 30 s period |
> | **Split horizon** | **never advertise a route back over the port it was learned from**. C learned "A via B", so C never tells B about A. Requires storing **from which neighbour/port** each route was learned |
> | **Poison reverse** (poisoned reverse) | stronger version: advertise the route back to where it was learned **with metric ∞** ("don't use me to reach A"). Actively marks the reverse path unreachable |

^def-countermeasures

> [!example]- Split horizon on the A – B – C chain
> C learned from B that A is reachable via B. A fails:
> - With split horizon, C **never** advertised A to B, so B has no wrong route to pick up. B tells C in its next update that A is **unreachable**, C updates its table, and **neither now nor later** sends routing information about A back to B. Problem solved in one step.
> - **Limits:** split horizon fails in many topologies, especially **loops of three or more routers** (C can still learn the bad route from a third router D and pass it on). Then **poison reverse** is used to mark the path as unreachable in the reverse direction.

### 5.4 RIP versions and why RIP is outdated

| Version | RFC | What |
|---|---|---|
| **RIPv1** | 1058 | only **classful** networks, **no subnets** |
| **RIPv2** | 2453 | **subnets, CIDR**, **authentication**, **multicast** updates |
| **RIPng** | 2080 | **IPv6** |

> [!warning] Drawback of the hop count metric (sheet 5 ex. 1.11)
> RIP was designed when networks were small and links were similar. Today, **all segments count the same** whether they're 10 Gb/s fibre or a slow radio link, so the shortest-hop route is **often not the best** route.

---

## 6. Link state routing

> [!definition] Link state routing
> Every router
> 1. determines the **state of its links** to its neighbours and **the cost** to reach them,
> 2. sends this connection information (**link state advertisements, LSAs**) to **all** other routers by **flooding**, regularly,
> 3. builds its **own complete map** (topology database) of the network,
> 4. computes shortest paths on that map with the **Dijkstra algorithm** (Shortest Path First, SPF).
>
> **+** reacts **faster** to topology changes and failures (fast convergence).
> **−** every router stores the **whole topology**; **flooding** creates overhead.

^def-link-state-routing

### 6.1 OSPF: Open Shortest Path First

> [!definition] OSPF
> - **Link state** IGP for routing **inside** an AS (**intra-AS**), **RFC 2328**.
> - OSPF messages go **directly in IPv4 packets**, **without** a transport protocol: **protocol ID 89** in the IPv4 header.
> - Neighbour relationships are established and kept alive with the **Hello protocol** (sheet 5 ex. 5.1).
> - Much more complex than RIP (not covered in detail in this course).

^def-ospf

> [!definition] Routing hierarchies with OSPF areas
> Big difference to RIP: OSPF can build **hierarchies**. An AS is split into **areas**:
> - each area is a **group of routers**,
> - an area is **invisible to the other areas** of the AS (they only see summaries),
> - a router can belong to **several areas** (area border routers connect them to the backbone).
>
> Advantages: **better scalability** (smaller topology databases, flooding stays inside an area) and **improved security**.

^def-routing-hierarchies-with-ospf-areas

### 6.2 Dijkstra's algorithm

Computes the shortest path from **one start node** to **all other nodes** in a graph with **non-negative** edge weights.

1. Give every node two properties: **distance** and **predecessor**. Start node: distance **0**. All others: **∞**.
2. While there are unvisited nodes:
   - pick the **unvisited node with the smallest distance**, mark it **visited**;
   - for each **unvisited neighbour**: compute **distance(current) + edge weight**. If that's **smaller** than the neighbour's stored distance, **update** the distance and set the **current node as predecessor**.
3. Result: shortest distance and predecessor for every node → following the predecessors gives a **shortest-path spanning tree**.

If you only need the path to **one** target node, you can stop as soon as that node is **visited**.

> [!tip] Exam method: the step table
> One row per step, one column per node. In each cell write `distance, predecessor`. **Circle/mark** the node you visit in that row (smallest distance among the unvisited). Once a node is visited, its value is final: don't update it again. Ties: take either (say which), the final distances are the same.

> [!example]- Script example: start A
> Edges: A–B **1**, A–C **2**, A–D **4**, A–E **4**, A–F **6**, B–C **1**, C–D **1**, D–E **1**, E–F **1**.
>
> ```mermaid
> flowchart LR
>   E ---|1| D ---|1| C
>   E ---|1| F
>   A ---|4| E
>   A ---|4| D
>   A ---|2| C
>   C ---|1| B
>   F ---|6| A
>   A ---|1| B
> ```
>
> | Step | visit | B | C | D | E | F |
> |---|---|---|---|---|---|---|
> | 1 | **A** (0) | 1, A | 2, A | 4, A | 4, A | 6, A |
> | 2 | **B** (1) | ✔ | 2, A (via B: 1+1 = 2, not smaller) | 4, A | 4, A | 6, A |
> | 3 | **C** (2) | ✔ | ✔ | **3, C** (2+1 < 4) | 4, A | 6, A |
> | 4 | **D** (3) | ✔ | ✔ | ✔ | 4, A (3+1 = 4, not smaller) | 6, A |
> | 5 | **E** (4) | ✔ | ✔ | ✔ | ✔ | **5, E** (4+1 < 6) |
> | 6 | **F** (5) | ✔ | ✔ | ✔ | ✔ | ✔ |
>
> **Result:** B 1 (A) · C 2 (A) · D 3 (C) · E 4 (A) · F 5 (E). Tree edges: A→B, A→C, C→D, A→E, E→F.
> Again the **direct** edges A–D (4) and A–F (6) are not the shortest.

### 6.3 Distance vector vs. link state

| | **Distance vector** (Bellman-Ford) | **Link state** (Dijkstra) |
|---|---|---|
| Who talks to whom | each router **only with its direct neighbours** | **all routers** with each other (flooding) |
| What is sent | its **distance table** | its **link states** |
| Topology knowledge | **no** router knows the whole topology | every router has the **complete topology database** |
| Overhead | **little** (network not flooded) | **high** (flooding) |
| Convergence | **slow**, updates propagate hop by hop; **count-to-infinity** | **fast** |
| Memory/CPU | low | higher (database + Dijkstra) |
| Scaling | limited (RIP: 15 hops) | good with **areas** (hierarchy) |
| Examples | **RIP**, RPL | **OSPF**, IS-IS, OLSR |

---

## 7. More routing protocols

| Protocol | Type | Where | Key points |
|---|---|---|---|
| **IS-IS** (Intermediate System to Intermediate System) | proactive **link state**, very similar to OSPF | large provider networks (many routers) | from **OSI**, republished as **RFC 1142**; **neutral to the layer 3 protocol** → supported **IPv6 faster** than OSPF; **lower overhead** than OSPF |
| **BGP** (Border Gateway Protocol) | **path vector** (neither DV nor LS) | **inter-AS** (EGP), the Internet's backbone | RFC 1771–1773, **BGP-4: RFC 4271**; the most common inter-domain protocol; **policies** decide |
| **RPL** (Routing Protocol for Low-Power and Lossy Networks) | **distance vector**, proactive, **tree-based** | IoT / sensor networks | RFC 6550; hop-by-hop **and** source routing (for nodes with little memory); traffic mostly **convergecast** towards a **sink**; flexible **Objective Function** as metric; **P2P-RPL** (RFC 6997) for paths across the tree |
| **OLSR** (Optimized Link State Routing) | proactive **link state** | **MANETs** (mobile ad-hoc networks) | RFC 3626; like OSPF with less overhead: **Multipoint Relays (MPRs)** reduce flooding cost and packet size |

### 7.1 BGP in more detail

> [!definition] BGP: path vector routing
> - BGP routers exchange **path vectors** with their **BGP neighbours (peers)**, usually connected directly or via a switch.
> - A path vector is the **list of ASes** a route passes (the **AS path**) to reach a **prefix**. Because the whole AS path is known, **loops** are easy to detect (an AS that sees its own number in the path rejects it).
> - BGP routers store the learned paths (possibly several per prefix) in the **BGP RIB**.
> - BGP routers in the **default-free zone** must have a **complete RIB**: **no default route**.
> - Peers **accept or discard** paths according to **policies** (shortest path, preferred neighbours, **hot potato** = hand traffic to the other AS as soon as possible, **cold potato** = keep it in your own network as long as possible), and decide by policy **which** routes they **advertise**.

^def-bgp-path-vector-routing

> [!definition] BGP selection in three steps
> 1. **Preference:** assign every RIB entry a **preference** based on local **policies** and attributes.
> 2. **Route selection:** per prefix choose by (1) **highest preference**, (2) **shortest AS path**, (3) additional **tie breakers**. The selected routes go into the **FIB**.
> 3. **Route forwarding (advertising):** before passing FIB entries on to peers, **filter** them according to the policies.

^def-bgp-selection-in-three-steps

> [!info] BGP hijacking (sheet 5 ex. 5.3)
> Accidental or malicious **takeover of IP prefixes** by announcing them in BGP (routers trust the announcements). Examples from the official answer: **8 April 2010**, a Chinese ISP announced ~15 % of Internet prefixes; **January 2017**, Iranian pornography censorship routes leaked to other networks. (Another famous one: Pakistan Telecom blocking YouTube worldwide in 2008.)

---

## ✍️ Practice (WS25 sheet 5 + script summary, answers hidden)

### Script summary questions

> [!question]- 1. What is the difference between routing and forwarding?
> **Routing** = finding paths: a **distributed** process between routers, based on topology discovery, results in the **RIB**. **Forwarding** = moving a single packet from the incoming to the correct outgoing port: a **local** process using the **FIB** (the result of the routing decision).

> [!question]- 2. What are routing metrics?
> The **cost per link** that the routing protocol defines, used to compare alternative paths (path cost = sum of link costs). Examples: hop count, throughput, latency, link quality (ETX), energy.

> [!question]- 3. Which different types of routing protocols exist?
> Static vs. **adaptive**; adaptive: **isolated/local** (flooding, hot potato), **central**, **distributed** (**distance vector**, e.g. RIP; **link state**, e.g. OSPF, IS-IS). Plus **path vector** (BGP). Other distinctions: **source vs. hop-by-hop**, **reactive vs. proactive**, **IGP vs. EGP**.

> [!question]- 4. How is the Internet structured and which purposes do IGP and EGP fulfil?
> The Internet is a network of **autonomous systems**, each run by one organisation with one routing protocol inside. The **IGP** (RIP, OSPF, IS-IS) finds the best paths **inside** an AS by a technical metric; the **EGP** (**BGP**) exchanges reachability **between** ASes, driven by **policies**.

### Sheet 5 (official answers from WS25 exercise session 10)

> [!question]- Ex. 1.1: What is an autonomous system?
> A group of logical networks that use IP, are **operated and managed by the same organisation** (ISP, corporation, university) and use **the same routing protocol** (IGP).

> [!question]- Ex. 1.2–1.3: Which two major classes of adaptive routing protocols exist, and which algorithms do they implement?
> **Distance vector** routing protocols → **Bellman-Ford**. **Link state** routing protocols → **Dijkstra**.

> [!question]- Ex. 1.4–1.9: BGP, OSPF, RIP: intra- or inter-AS? Which class?
> - **BGP:** **inter-AS**. Class: **none of the two**, BGP is a **path vector** protocol.
> - **OSPF:** **intra-AS**, **link state**.
> - **RIP:** **intra-AS**, **distance vector**.

> [!question]- Ex. 1.10: RIP routers only talk to their direct neighbours. Advantages and drawbacks?
> **+** the network is **not flooded** → **little overhead**. **−** **long convergence time** because updates propagate slowly (hop by hop; count-to-infinity).

> [!question]- Ex. 1.11: RIP's metric is the hop count. Drawback?
> **All network segments have equal weight**, regardless of data rate or quality → routes are **often not optimal** (a 2-hop path over slow links beats a 3-hop path over fast fibre).

> [!question]- Ex. 1.12: With OSPF all routers communicate with each other. Advantages and drawbacks?
> **+** **short convergence time**. **−** the network is **flooded** → **strong overhead** (and every router stores the whole topology).

> [!question]- Ex. 2.1 a: Sender 201.20.222.13, receiver 201.20.222.17, mask 255.255.255.240. Subnet IDs? Does the packet leave the subnet?
> Mask /28 → last byte AND `11110000`.
> - Sender: 13 = `00001101` → `00000000` → network **201.20.222.0**, subnet ID (the 4 subnet bits) **0**.
> - Receiver: 17 = `00010001` → `00010000` → network **201.20.222.16**, subnet ID **1**.
> - Different → **yes**, the packet **leaves the subnet** and must be routed.

> [!question]- Ex. 2.1 b: Sender 15.200.99.23, receiver 15.239.1.1, mask 255.192.0.0. Subnet IDs? Leaves the subnet?
> Mask /10 → second byte AND `11000000`.
> - Sender: 200 = `11001000` → `11000000` = 192 → network **15.192.0.0**, subnet ID (2 bits) **3**.
> - Receiver: 239 = `11101111` → `11000000` = 192 → network **15.192.0.0**, subnet ID **3**.
> - Same → **no**, the packet stays in the subnet and is delivered directly on the link layer.

> [!question]- Ex. 2.2: Which interface does the kernel choose for each destination? (table in [[#3.1 How a forwarding table is used longest prefix match|§3.1]])
> Longest prefix match:
>
> | # | Destination | Matching entries | Chosen |
> |---|---|---|---|
> | 1 | 192.168.23.14 | 192.168.23.0/24, default | **wlan1** |
> | 2 | 192.168.42.17 | /28 covers only .0–.15 → only default | **eth0** (default route) |
> | 3 | 192.168.42.15 | 192.168.42.0/28, default | **eth3** |
> | 4 | 10.2.0.255 | 10.2.0.0/24 (it's that network's broadcast), default | **eth1** |
> | 5 | 10.207.51.4 | 10.200.0.0/13 **and** 10.204.0.0/14 | **wlan0** (longer prefix) |
> | 6 | 172.17.8.18 | host route is only for .15 → default | **eth0** (default route) |
> | 7 | 172.17.8.15 | host route /32 | **eth2** |
> | 8 | 10.202.4.3 | 10.200.0.0/13 (202 is in 200–207, not in 204–207) | **eth2** |
> | 9 | 10.216.168.23 | 216 is outside 200–207 → only default | **eth0** (default route) |

> [!question]- Ex. 3: Bellman-Ford / RIP with hop metric: tables per round. Graph: A–B, A–C, B–D, C–D, B–E, D–F (every link 1).
> ```mermaid
> flowchart LR
>   A --- C --- D --- F
>   A --- B --- E
>   B --- D
> ```
> **Step 1 (initialisation):** every router knows only itself (0), all others ? / ∞.
> **Step 2 (direct neighbours):**
>
> | | A | B | C | D | E | F |
> |---|---|---|---|---|---|---|
> | A | –/0 | B/1 | C/1 | ∞ | ∞ | ∞ |
> | B | A/1 | –/0 | ∞ | D/1 | E/1 | ∞ |
> | C | A/1 | ∞ | –/0 | D/1 | ∞ | ∞ |
> | D | ∞ | B/1 | C/1 | –/0 | ∞ | F/1 |
> | E | ∞ | B/1 | ∞ | ∞ | –/0 | ∞ |
> | F | ∞ | ∞ | ∞ | D/1 | ∞ | –/0 |
>
> **Step 3 (first exchange):** new 2-hop routes:
>
> | | A | B | C | D | E | F |
> |---|---|---|---|---|---|---|
> | A | –/0 | B/1 | C/1 | **B or C/2** | **B/2** | ∞ |
> | B | A/1 | –/0 | **A or D/2** | D/1 | E/1 | **D/2** |
> | C | A/1 | **A or D/2** | –/0 | D/1 | ∞ | **D/2** |
> | D | **B or C/2** | B/1 | C/1 | –/0 | **B/2** | F/1 |
> | E | **B/2** | B/1 | ∞ | **B/2** | –/0 | ∞ |
> | F | ∞ | **D/2** | **D/2** | D/1 | ∞ | –/0 |
>
> **Step 4 (second exchange, converged):** the last missing entries are 3 hops:
> - A → F: **B or C / 3** · C → E: **A or D / 3** · E → C: **B / 3** · E → F: **B / 3** · F → A: **D / 3** · F → E: **D / 3**.
>
> Ties (two equally good next hops) may be resolved either way; the official slide picks e.g. A→D via B, A→F via B, C→E via A, D→A via B. All costs are the same. After step 4 no table changes any more.

> [!question]- Ex. 4.1: Dijkstra from A. Edges A–B 2, A–C 2, A–D 3, B–E 1, B–F 100, C–F 10, D–E 5, D–F 4, E–F 2.
> | Step | visit | B | C | D | E | F |
> |---|---|---|---|---|---|---|
> | 1 | A (0) | 2, A | 2, A | 3, A | ∞ | ∞ |
> | 2 | B (2) | ✔ | 2, A | 3, A | **3, B** | 102, B |
> | 3 | C (2) | ✔ | ✔ | 3, A | 3, B | **12, C** |
> | 4 | D (3) | ✔ | ✔ | ✔ | 3, B (3+5 not smaller) | **7, D** |
> | 5 | E (3) | ✔ | ✔ | ✔ | ✔ | **5, E** |
> | 6 | F (5) | | | | | ✔ |
>
> **Result:** B 2 (A) · C 2 (A) · D 3 (A) · E 3 (B) · F 5 (E). Tree: A–B, A–C, A–D, B–E, E–F (matches the official slide). (D and E both have 3 in step 4; either order works.)

> [!question]- Ex. 4.2: Dijkstra from A. Edges A–B 3, A–C 5, B–C 1, B–D 8, B–E 4, C–D 8, C–E 4, D–E 2, D–F 1, E–F 4.
> | Step | visit | B | C | D | E | F |
> |---|---|---|---|---|---|---|
> | 1 | A (0) | 3, A | 5, A | ∞ | ∞ | ∞ |
> | 2 | B (3) | ✔ | **4, B** | 11, B | 7, B | ∞ |
> | 3 | C (4) | | ✔ | 11, B (4+8 not smaller) | 7, B (4+4 not smaller) | ∞ |
> | 4 | E (7) | | | **9, E** | ✔ | 11, E |
> | 5 | D (9) | | | ✔ | | **10, D** |
> | 6 | F (10) | | | | | ✔ |
>
> **Result:** B 3 (A) · C 4 (B) · E 7 (B) · D 9 (E) · F 10 (D). Tree: A–B, B–C, B–E, E–D, D–F (matches the official slide).

> [!question]- Ex. 5: Research: OSPF neighbour protocol? Tanenbaum's three AS categories? BGP hijacking? University ASN?
> 1. The **Hello protocol**.
> 2. **Stub** networks, **multi-connected** networks, **transit** networks.
> 3. **BGP hijacking** = accidental or malicious takeover of IP ranges by corrupting BGP routing tables (announcing prefixes you don't own). Incidents: **8 Apr 2010** Chinese ISP "hijacks the Internet"; **Jan 2017** Iranian pornography censorship leaked.
> 4. **AS680**, Verein zur Förderung eines Deutschen Forschungsnetzes e.V. (**DFN**).

> [!question]- Ex. 6: Lab: four PCs in a row, IP forwarding. What happens on the first ping from Host 1 to Host 4, and what changes?
> (Lab, my expected observations; no official answer.)
> 1. Before any routes: Host 1 only has a route for its **directly connected** network → ping to Host 4 fails with **"Network is unreachable"** (no matching route, no default).
> 2. `ip route show` lists one **kernel route per configured address** (`10.x.y.0/24 dev … proto kernel scope link`): each host only knows the networks it's attached to.
> 3. Hosts 2 and 3 must work as **routers**: set `net.ipv4.ip_forward=1` in `/etc/sysctl.d/99-sysctl.conf` and apply with `sudo sysctl -p`. Without it they **drop** packets that aren't addressed to them.
> 4. After adding the static routes (default route on Host 1, network routes on Hosts 2–4 **in both directions**), the ping works: the **request** needs routes towards Host 4, the **reply** needs routes back to Host 1. Missing one direction = requests arrive but **replies get lost**.
> 5. Lesson: this is **static routing** by hand; routing protocols (RIP, OSPF) fill these tables automatically.

### Extra drills (exam style)

> [!question]- Drill A: Mock exam Q7. Dijkstra from A: A–B 2, A–C 15, A–D 3, A–E 7, B–E 3, C–D 4, C–G 6, D–E 1, D–F 10, D–G 9, E–F 2, F–G 1. Cost and predecessor of every node?
> | Step | visit | B | C | D | E | F | G |
> |---|---|---|---|---|---|---|---|
> | 1 | A (0) | 2, A | 15, A | 3, A | 7, A | ∞ | ∞ |
> | 2 | B (2) | ✔ | 15, A | 3, A | **5, B** | ∞ | ∞ |
> | 3 | D (3) | | **7, D** | ✔ | **4, D** | 13, D | 12, D |
> | 4 | E (4) | | 7, D | | ✔ | **6, E** | 12, D |
> | 5 | F (6) | | 7, D | | | ✔ | **7, F** |
> | 6 | C (7) | | ✔ | | | | 7, F (7+6 not smaller) |
> | 7 | G (7) | | | | | | ✔ |
>
> **Official result:** B **2, A** · C **7, D** · D **3, A** · E **4, D** · F **6, E** · G **7, F**. (9 points.)

> [!question]- Drill B: In the A – B – C chain (links cost 1) the link A–B fails. Without split horizon, what does B store for A after round 1, and why? With split horizon?
> **Without:** B stores **3 via C**: C still advertises "A in 2", and B can't see that this route runs through B itself → count-to-infinity starts. **With split horizon:** C never advertised A back to B (it learned A from B), so B correctly marks A **unreachable**, and tells C in the next update.

> [!question]- Drill C: RIP: why is ∞ defined as 16, and what is the consequence?
> A small ∞ makes count-to-infinity **stop** (after at most 15 steps, $15 \cdot 30\ \text{s} = 7{:}30$ min without triggered updates). Consequence: RIP networks can have a diameter of at most **15 hops**.

> [!question]- Drill D: True or wrong? "A link state router only knows its neighbours' distance tables."
> **Wrong.** That describes **distance vector**. A link state router has the **complete topology** (all link states, flooded by every router) and runs Dijkstra on it.

## ✅ Can I…?
- [ ] describe step by step what happens when X sends a packet to Y through a router (which addresses change, which don't)
- [ ] define **AS**, **ASN**, **IGP**, **EGP** and give examples
- [ ] explain **routing vs. forwarding**, **RIB vs. FIB**
- [ ] pick the interface from a routing table with **longest prefix match**
- [ ] list the **requirements** for a routing scheme and draw the **classification** tree
- [ ] compare flooding / hot potato, **source / hop-by-hop**, **reactive / proactive**
- [ ] name typical **routing metrics** and the drawback of **hop count**
- [ ] run **Bellman-Ford** round by round and fill in routing tables
- [ ] state RIP's facts (RFC 1058, UDP, 30 s, hop count, ∞ = 16, 25 entries)
- [ ] explain **count-to-infinity** with a table, compute the **7:30 min**, and explain **split horizon** and **poison reverse**
- [ ] run **Dijkstra** with a step table (distance + predecessor) and draw the shortest-path tree
- [ ] explain **OSPF** (link state, protocol 89, Hello, areas and why)
- [ ] compare **distance vector vs. link state** in a table
- [ ] explain **BGP** as **path vector**, policies, its three selection steps, hot/cold potato, BGP hijacking
- [ ] say what IS-IS, RPL and OLSR are for

## 🔗 Sources
Script: [compnet-ws25-07.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Lect/compnet-ws25-07.pdf) (Network Layer – Routing, WS25, 16 Dec 2025) · Sheet: [compnet-ws25-exercise-sheet-05.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Ex/compnet-ws25-exercise-sheet-05.pdf) · Official answers: [compnet-ws25-exercise-10.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-10.pdf) (Bellman-Ford p. 38–41, Dijkstra p. 42–45) · Mock exam Q7: [[CN Mock Exam]] · Dijkstra and Bellman-Ford results checked with a Python simulation · Previous: [[CN 05 Network Layer IP]] · Next: [[CN 07 Transport Layer]] · [[CN Formula Sheet]] · Cards: [[CN-06 Routing]] · Plan: [[00 CompNet Plan]]
