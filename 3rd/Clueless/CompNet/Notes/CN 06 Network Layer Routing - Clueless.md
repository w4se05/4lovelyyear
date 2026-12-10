---
title: Network Layer Routing (explained from zero)
aliases:
  - CN 06 Clueless
course: Computer Networks
code: CN 06
type: clueless
companion-to: "[[CN 06 Network Layer Routing]]"
assumes: CN 01–05, original and Clueless versions
up: "[[00 CompNet Plan]]"
prev: "[[CN 05 Network Layer IP - Clueless]]"
next: "[[CN 07 Transport Layer - Clueless]]"
tags:
  - cn
  - clueless
---

# CN 06 — Network Layer: Routing, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[CN 06 Network Layer Routing]]
> **Assumes you know:** CN 01–05, especially CN 05 (IP addresses, netmasks and the AND test, subnets, ARP, the default gateway, the IPv4 header) and CN 03 [[#0.4 Words from neighbouring layers|§0.4]] (graphs, cycles and trees).
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first: graphs with costs, what "algorithm", "round" and "convergence" mean, the notation of [[#5.1 Bellman-Ford, decoded|§5.1]], and the lab's Linux commands.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[CN 05 Network Layer IP - Clueless]] · Next: [[CN 07 Transport Layer - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Networks as graphs with costs
- CN 03 [[#0.4 Words from neighbouring layers|§0.4]] drew networks as **graphs**: **nodes** (dots) joined by **edges** (lines). Here the nodes are **routers** (or whole networks) and the edges are **links**.
- Each edge carries a number, its **cost** (or **weight**): how "expensive" that link is to use (slow, long, unreliable). The cost of a **path** is the **sum** of the costs of its edges.
- In the original's Mermaid pictures, `R1 ---|1| R2` means "a link between R1 and R2 with cost 1".
- The **shortest path** = the path with the **smallest total cost**, not necessarily the one with the fewest links.
- A **shortest-path tree** = for every node, the one best way to reach it from the start, all drawn together. It's a tree ([[CN 03 Data Link Framing and Switching#6.2 Spanning tree|CN 03 §6.2]]): no cycles.

### 0.2 Algorithms, rounds and convergence
- An **algorithm** is a recipe: a fixed list of steps that always produces the answer.
- Some routing algorithms work in **rounds**: in each round every router sends what it knows to its neighbours, and updates its own table from what it hears.
- **Convergence** = the moment when another round changes nothing any more: everyone has the final answer.

### 0.3 The notation of §5.1

| Symbol | Read it as |
|---|---|
| $R_i$, $R_j$, $R_k$ | router number i (me), j (one of my neighbours), k (a destination) |
| $\text{Metric}_{ik}$ | the best cost known so far from router i to router k |
| $\text{Hop}_{ik}$ | the **next hop**: the neighbour that router i hands packets for k to |
| $\leftarrow$ | "becomes": store this value |
| ? | unknown |
| $\infty$ | infinity: "I know no way there" (unreachable) |

### 0.4 Words from neighbouring layers
- **UDP**: a simple way for programs on different computers to send each other messages. A **port** (e.g. 520) is the number saying which program gets the message. CN 07 explains both.
- **Kernel**: the core of the operating system. It holds the forwarding table and decides where each outgoing packet goes.
- **Interface names** on Linux: `eth0`, `eth1`, … are cable sockets; `wlan0`, `wlan1` are Wi-Fi. (CN 05 called these "network sockets".)
- **IANA** (Internet Assigned Numbers Authority) hands out number blocks to the **RIRs** ([[CN 05 Network Layer IP#5.5 IPv6 networks and IPv4 embedding|CN 05 §5.5]]), such as **RIPE NCC** for Europe.
- **ISP**: Internet Service Provider (CN 01).
- **Tanenbaum**: Andrew Tanenbaum, author of a classic networking textbook, quoted in the sheet.

### 0.5 The lab's Linux commands

| Command | What it does |
|---|---|
| `netstat -r`, `ip route show` | print the forwarding table ([[#3. Routing vs. forwarding\|§3]]) |
| `ip route add …` | add a static route by hand |
| `net.ipv4.ip_forward=1` | a kernel setting that lets a computer pass on packets not meant for itself, i.e. act as a router |
| `/etc/sysctl.d/99-sysctl.conf` | a settings file read at start-up; `sudo sysctl -p` applies it right away (`sudo` = as administrator) |

---

## The opening boxes, decoded
- **The source warning:** this year's course hasn't published the routing script yet. The original is built from **last year's** script and sheet (WS25 = winter semester 2025/26) by the same lecturer, whose earlier scripts were identical in both years, plus last year's **official answers** (exercise session 10). When this year's script appears, compare it with the note.
- **Big picture:**
  - CN 05 gave every device an address and showed how a router forwards **one** packet. The open question: **how does a router know which way to send it?**
  - The Internet is a network of **autonomous systems (ASes)**, roughly one per provider or organisation ([[#2. Autonomous systems how the Internet is structured|§2]]):
    - **inside** an AS, an **IGP** (interior gateway protocol: RIP, OSPF, IS-IS) finds the paths;
    - **between** ASes, the **EGP** (exterior gateway protocol), **BGP**, does.
  - **Routing** = finding the paths: routers working together, filling a table called the **RIB**. **Forwarding** = pushing one packet out of the right port, using a table called the **FIB** ([[#3. Routing vs. forwarding|§3]]).
  - The two families of adaptive routing ([[#5. Distance vector routing|§5–6]]):
    - **distance vector**: each router talks only to its **neighbours** (algorithm **Bellman-Ford**, example **RIP**). Little overhead, but slow, and it suffers from **count-to-infinity**;
    - **link state**: every router learns the **whole map** by **flooding** and computes the paths with **Dijkstra** (example **OSPF**). Fast, but more overhead.
  - **BGP** is neither: it's a **path vector** protocol, driven by **policies** ([[#7.1 BGP in more detail, decoded|§7.1]]).
- **Exam focus:**
  - **Dijkstra by hand** with a step table ([[#6.2 Dijkstra's algorithm, decoded|§6.2]]). The mock exam's question 7 is worth **9 of 90 points**; sheet 5 ex. 4 practises it;
  - **Bellman-Ford / RIP tables** round by round ([[#5.1 Bellman-Ford, decoded|§5.1]]; sheet 5 ex. 3);
  - **count-to-infinity**: what happens and why, the 7:30-minute calculation, and the countermeasures ([[#5.3 The count-to-infinity problem, decoded|§5.3]]);
  - which interface the kernel chooses (**longest prefix match**, [[#3.1 Longest prefix match, decoded|§3.1]]), and whether a packet leaves its subnet (the AND test of [[CN 05 Network Layer IP#4.5 Subnets and routing the AND test|CN 05 §4.5]]);
  - classifying RIP, OSPF and BGP; distance vector vs. link state; the drawback of hop counts;
  - the definitions (AS, IGP/EGP, routing vs. forwarding, RIB/FIB, metric, source vs. hop-by-hop, reactive vs. proactive), and the script's closing questions.
  - **Skip:** OSPF's internals, the CAIDA map (a famous picture of how the Internet's ASes are connected), and RFC numbers beyond the main ones.

---

## 1. Inter-networking: what happens when a packet crosses a router
The Internet joins **many networks** built with different link technologies (Ethernet, Wi-Fi, DSL, …). The network layer **connects** them.

**The scenario, step by step:** host **X** in network A sends a packet to host **Y** in network B, with one router in between (all addresses are public).
1. X knows Y's IP address (e.g. from **DNS**, the Internet's phone book: CN 08).
2. X applies its **netmask** to its own address and to Y's (the AND test, [[CN 05 Network Layer IP#4.5 Subnets and routing the AND test|CN 05 §4.5]]). The network parts differ → Y is in **another network** → X can't deliver directly, so it hands the packet to its **default gateway** (the router).
3. X wraps the IP packet in a **frame** addressed to the **router's MAC** (found with ARP, [[CN 05 Network Layer IP#3. Address resolution ARP and NDP|CN 05 §3]]). The IP header still says **source = X, destination = Y**.
4. The router unpacks the frame and looks up Y's address in its **forwarding table** (the networks it's attached to, and where to send everything else).
5. The router is attached to Y's network through one of its network cards (**NICs**), and finds **Y's MAC** with ARP.
6. It puts the **same** IP packet into a **new frame**: source MAC = the router, destination MAC = Y.
7. If network B's **MTU** is smaller, the router may have to **fragment** the packet (IPv4 only, [[CN 05 Network Layer IP#4.9 Fragmentation|CN 05 §4.9]]).

**What changes at each hop, and what doesn't:**

| | Changes at every hop | Stays the same end to end |
|---|---|---|
| MAC addresses (layer 2) | yes: a new frame for every link (source = the sending interface, destination = the next hop) | |
| IP addresses (layer 3) | | yes: source X, destination Y (unless there's NAT) |
| TTL / hop limit | yes: minus 1 at every router ([[CN 05 Network Layer IP#6.1 IPv4 header\|CN 05 §6.1]]) | |
| IPv4 header checksum | yes: recomputed, because the TTL changed | |

It's like a parcel crossing a country: the **address label** (IP) stays the same all the way, while each delivery van (link) gets its own **van ticket** (MAC frame).

⚠️ **The trap:** "the router replaces the destination IP with its own" is **wrong**: only the MAC addresses change per hop. The exception is a **NAT** router, which rewrites IPs and ports ([[CN 05 Network Layer IP#4.8 Network Address Translation (NAT)|CN 05 §4.8]]).

---

## 2. Autonomous systems: how the Internet is structured
- An **autonomous system (AS)** is a group of networks that:
  - is **run by one organisation** (an ISP, a company, a university), and
  - uses **one routing protocol** inside: its **IGP** (interior gateway protocol), also called **intra-domain** routing ("intra" = inside).
- ASes are connected by routers called **gateways**. Between ASes, an **EGP** (exterior gateway protocol) is used, also called **inter-domain** routing ("inter" = between). Today's EGP is **BGP**.
- **ASN** (AS number): every AS has a **unique** number. **IANA** hands blocks of ASNs to the **RIRs**, which give them to organisations in their region (Europe: **RIPE NCC**). Frankfurt UAS sits in **AS680**, the German research network **DFN** (sheet 5 ex. 5).

**IGP vs. EGP, decoded:**

| | IGP | EGP |
|---|---|---|
| Where | inside **one** AS | **between** ASes |
| Goal | the **best path** by a technical measure (hops, cost) | reaching everything under **policies**: business deals and preferences, such as "send traffic via the partner we have a contract with" |
| Examples | RIP, OSPF, IS-IS | BGP |

**Tanenbaum's three kinds of AS** (sheet 5 ex. 5.2):
- **stub** networks: only **one** connection to the rest of the Internet (a dead end);
- **multi-connected** (**multihomed**) networks: several connections, but they don't carry other people's traffic;
- **transit** networks: they **carry traffic between other ASes** (the big backbone providers).

---

## 3. Routing vs. forwarding

| | **Routing** | **Forwarding** |
|---|---|---|
| What | **working out the paths** through the network | **passing one packet** from its incoming port to the right outgoing port |
| Where | **distributed**: the routers cooperate | **local**: one router on its own |
| Based on | discovering the map (the topology) and finding paths | the **forwarding table** |
| Its table | the **RIB** (*Routing Information Base*): everything the router has learned, alternatives included | the **FIB** (*Forwarding Information Base*): only the **best next hop** per destination, the result of the routing decision |
| Speed | slow: seconds to minutes | fast: per packet, nanoseconds in hardware |

It's like planning a trip vs. driving it. Routing is studying the map and choosing the roads (rarely, slowly); forwarding is turning the steering wheel at each junction (constantly, instantly).

**Seeing your own FIB:** `netstat -r` or `ip route show` lists one row per destination network, with:
- the **gateway**, i.e. the next hop (`0.0.0.0` = "directly connected, no router needed");
- the **mask** (called "genmask");
- the **flags**: `U` = the route is up, `G` = via a gateway, `H` = a route to a single host;
- the **interface** to send it out of.

### 3.1 Longest prefix match, decoded
When a packet's destination matches **several** rows of the table, which one wins?
- For **every** row, compute destination AND the row's mask (CN 05 [[#0.2 Algorithms, rounds and convergence|§0.2]]). If the result equals the row's destination, the row **matches**.
- Of all the matching rows, take the one with the **longest mask**: the most 1s, i.e. the **most specific** (smallest) network.
- The **default route** `0.0.0.0/0` (a mask of all 0s) matches **everything**, but has the shortest possible mask, so it's only used when **nothing else** matches: "if you don't know where to send it, send it here".
- It's like postal sorting: a parcel for "Main Street 5, Frankfurt" goes to the Main Street shelf if there is one; otherwise to the Frankfurt shelf; otherwise into the "everything else" sack.

**Reading the original's routing table:** each row gives a destination network, its mask ("genmask"), the same mask written as /n ("prefix"), and the interface to use. The first row (0.0.0.0 with mask 0.0.0.0, i.e. /0) is the **default route**, sent via the gateway 10.2.0.1. A mask of 255.255.255.255 (/32) is a **host route**: it matches exactly one address (here 172.17.8.15).

**The example, decoded** (destination 10.207.51.4; only the 2nd byte matters here, 207 = `11001111`):
- the /13 row (10.200.0.0, mask byte 248 = `11111000`): 207 AND 248 = `11001000` = 200, which equals the row's 200 → **match**. A /13 here covers 10.200.x.x to 10.207.x.x;
- the /14 row (10.204.0.0, mask byte 252 = `11111100`): 207 AND 252 = `11001100` = 204 → **match**. It covers 10.204 to 10.207;
- both match → the **longer** prefix (/14) wins → **wlan0**.

---

## 4. Routing schemes
- **Static** routing tables (typed in by hand) can't keep up with an Internet that changes all the time.
- A **routing scheme** lets routers **watch and exchange** information about the topology, so each of them can forward correctly. Inside it runs a **routing algorithm** that keeps the forwarding tables up to date.
- **What a routing scheme must manage:**
  - **scalability**: it must still work with huge numbers of routers;
  - **low overhead**: little use of the routers' memory and processing, and of the network's capacity;
  - **fault tolerance**: it must survive broken links and routers;
  - **loop freedom**: packets must never go round in circles.

### 4.1 The classification, decoded
- **Static** (by hand) vs. **adaptive** (adjusts itself).
- Adaptive routing splits into:
  - **isolated / local**: each router decides alone, knowing nothing about the network (flooding, hot potato; [[#4.2 Local (isolated) decisions, decoded|§4.2]]);
  - **central**: one central computer calculates all the routes;
  - **distributed**: the routers cooperate, by **distance vector** ([[#5. Distance vector routing|§5]]) or by **link state** ([[#6. Link state routing|§6]]).

### 4.2 Local (isolated) decisions, decoded

| | How | Plus | Minus |
|---|---|---|---|
| **Flooding** | like an epidemic: forward every packet on **all** interfaces **except** the one it came in on | very simple; robust: if any path exists, the packet finds it | **huge overhead**: copies everywhere. It needs **loop detection** (a hop counter, or sequence numbers to spot copies already seen), or the copies multiply without end: a **broadcast storm** |
| **Hot potato** | get rid of each packet **at once**, on the **next free port**, like a hot potato in your hands | simple, very fast, the router's queues stay empty | inefficient: packets wander about |

⚠️ **Mock exam Q1(j):** "Local decisions are usually more efficient than distributed algorithms, because less communication is needed" → **wrong**. Local algorithms know almost nothing about the network, so they perform very badly (flooding wastes capacity, hot potato takes detours).

### 4.3 Who decides the path? Decoded

| | **Source routing** | **Hop-by-hop routing** |
|---|---|---|
| Who decides | the **sender** writes the **whole path** into every packet (e.g. "via routers 1, 3, 4, 7, 6") | **each router** decides only the **next** step |
| Plus | the routers on the way need to remember nothing (**no state**) | **fault tolerant**: if a link further on breaks, a router can pick another next hop |
| Minus | **no fault tolerance**: one broken router on the path breaks the delivery | **extra effort** in every router (tables, lookups) |

Like a printed itinerary (source routing) vs. asking for directions at every junction (hop-by-hop).

### 4.4 When is the path searched? Decoded

| | **Reactive** (on demand) | **Proactive** (table-driven) |
|---|---|---|
| How | a path is found **only when someone needs it** | **all** paths are found **in advance** and kept up to date |
| Plus | less control traffic | no waiting before the first packet, nothing to store meanwhile |
| Minus | a **delay** before the first packet, and the data must be **buffered** (stored) meanwhile | control traffic even for paths nobody uses |
| Examples | ad-hoc protocols such as AODV (for networks without fixed infrastructure) | RIP, OSPF, OLSR, RPL |

### 4.5 Routing metrics, decoded
- A **routing metric** is the **cost per link** that a routing protocol defines, used to compare paths. The cost of a path is the **sum** of its link costs.
- Typical metrics:
  - **hop count**: every link costs 1, so you simply count the routers on the way;
  - **maximum throughput** (bandwidth): faster links cost less;
  - **latency**: links with less delay cost less;
  - **link quality**, e.g. **ETX** (*expected transmission count*): how many times, on average, a packet must be sent over a lossy link (like Wi-Fi) before it gets through. A perfect link has ETX 1;
  - **energy**: in battery-powered sensor networks, avoid routes through nodes whose batteries are nearly empty.

---

## 5. Distance vector routing
- **The goal:** every router keeps a list with, **per destination**, the **distance** (the best known cost) and the **next hop** to use. The distances to all destinations form a list of numbers, a "vector": hence the name.
- Every router **regularly sends its whole list to its direct neighbours only**.
- If a neighbour's list shows a **new destination**, or a **cheaper** way to a known one, the router **updates** its own list.
- This is the **Bellman-Ford** algorithm (named after its inventors), run in a distributed way.

### 5.1 Bellman-Ford, decoded
Using the notation of [[#0.3 The notation of §5.1|§0.3]]:
1. **Start:** a router knows only itself (cost 0, next hop itself). For every other destination, the next hop is unknown (?) and the cost ∞.
2. **Direct neighbours:** for each neighbour, store "next hop = that neighbour, cost = the link's cost".
3. **Exchange:** each neighbour $R_j$ sends its list. For each destination $R_k$ on that list, router $R_i$ asks:
$$\text{Metric}_{ij} + \text{Metric}_{jk} < \text{Metric}_{ik} \;?$$
   In words: "is my cost to this neighbour, plus the neighbour's cost to k, less than my current best?" If yes, the next hop to k becomes $R_j$, and the cost becomes that sum.
4. Repeat step 3 every round until nothing changes: **convergence** ([[#0.2 Algorithms, rounds and convergence|§0.2]]).

**The tip box, in words:** "If my neighbour can reach k for x, and reaching my neighbour costs me y, then I can reach k for x + y through that neighbour. I keep that if it's cheaper than what I have."

**The script's example (6 routers), decoded.** The link costs are listed in the original and drawn in its picture. Follow router R1:
- **Round 1** (direct neighbours only): R2 costs 1, R4 costs 10, R5 costs 4. R3 and R6 are still unknown (∞).
- **Round 2:** R1 receives the lists of R2 (which knows R3 for 1 and R4 for 3) and of R5 (which knows R3 for 1 and R6 for 5):
  - R3 via R2: 1 + 1 = 2, better than ∞ → **R3 via R2, cost 2**;
  - R4 via R2: 1 + 3 = 4, better than the direct 10 → **R4 via R2, cost 4**;
  - R6 via R5: 4 + 5 = 9 → **R6 via R5, cost 9**.
- **Round 3:** R2 has meanwhile learned R5 via R3 for 2. So R1 gets R5 via R2 = 1 + 2 = 3, better than the direct 4 → **R5 via R2, cost 3**.
- **Round 4:** R2 has learned R6 via R3 for 7. So R1 gets R6 via R2 = 1 + 7 = 8, better than 9 → **R6 via R2, cost 8**. After that nothing changes: converged.
- **The final tables:** read the original's big table row by row. Each cell is "next hop / cost". For example, row R3, column R6 says "R5 / 6": R3 sends packets for R6 to R5, at a total cost of 6.
- **Two lessons:**
  - the **direct** link is often **not** the best: R1–R4 costs 10, but R1 → R2 → R4 costs only 4;
  - good news (a cheaper path) spreads **one hop per round**.

### 5.2 RIP, decoded
**RIP** (*Routing Information Protocol*) is the Internet's oldest IGP, defined in RFC 1058:
- a **distance vector** protocol, and **proactive** ([[#4.4 When is the path searched? Decoded|§4.4]]);
- routers send their lists to their neighbours **every 30 seconds**, as **UDP** messages on port 520 ([[#0.4 Words from neighbouring layers|§0.4]]);
- its metric is the **hop count** ([[#4.5 Routing metrics, decoded|§4.5]]);
- a route may have at most **15 hops**; the number **16 means ∞** ("unreachable");
- one message carries at most **25** table rows.

### 5.3 The count-to-infinity problem, decoded
"Good news travels fast, **bad news travels slowly**." Take a chain of three routers, **A – B – C**, each link costing 1. Their distances to A are: A 0, B 1, C 2.

**Now the link A–B breaks:**
- **Round 1:** B hears nothing from A any more. But C still announces "I reach A for **2**". B doesn't know that C's route runs **through B itself**, so B thinks "via C: 2 + 1 = 3" and stores **3**.
- **Round 2:** C hears "A for 3" from B, its own next hop towards A, and stores 3 + 1 = **4**.
- **Round 3:** B hears 4 from C, and stores **5**. And so on: the two keep pushing each other up.
- The original's table shows the values round by round. Only when they reach **16 = ∞** (round 14 for C, round 15 for B) do both know that A is unreachable. Meanwhile, packets for A **bounce back and forth** between B and C.
- **Why it happens:** a distance vector router only knows **distances**, not **paths**, so it can't see that a neighbour's offer leads back through itself.

**The calculation, decoded:** RIP sends updates every 30 s, and it takes 15 steps to reach ∞:
$$15 \cdot 30\ \text{s} = 450\ \text{s} = 7\ \text{min}\ 30\ \text{s}$$
So without **triggered updates** (below), it can take up to 7 minutes 30 seconds before a failure is noticed and the route is marked unreachable.

**The countermeasures, decoded:**

| Countermeasure | Idea |
|---|---|
| **Finite ∞** | make "infinity" a small number (RIP: 16), so the counting stops. The price: no route may be longer than 15 hops, and time is still wasted |
| **Triggered updates** | announce a change **immediately**, instead of waiting for the next 30-second round |
| **Split horizon** | **never announce a route back to the neighbour you learned it from.** C learned "A via B", so C never tells B about A. Each router must remember which neighbour (port) each route came from |
| **Poison reverse** | the stronger version: announce the route back to where you learned it, **with cost ∞** ("don't use me to reach A"). This actively marks the reverse direction as unusable |

**Split horizon on the chain, decoded:** C never told B about A. So when A–B breaks, B has no false route to pick up: B tells C "A is unreachable", C updates, and C never sends anything about A back to B. Solved in one step.
- **Its limit:** in **loops of three or more routers**, C can still learn the bad route from a third router D and pass it on. Then **poison reverse** is used.

### 5.4 RIP versions, decoded

| Version | Defined in | What it adds |
|---|---|---|
| **RIPv1** | RFC 1058 | only the old address **classes** ([[CN 05 Network Layer IP#4.3 Address classes (historic)\|CN 05 §4.3]]): no subnets |
| **RIPv2** | RFC 2453 | **subnets and CIDR** ([[CN 05 Network Layer IP#4.4 CIDR\|CN 05 §4.4]]); **authentication** (proving an update really comes from a trusted router); updates sent by **multicast** |
| **RIPng** | RFC 2080 | **IPv6** ("ng" = next generation) |

⚠️ **The drawback of hop counts** (sheet 5 ex. 1.11): RIP was designed when networks were small and their links similar. Today a 10 Gbit/s fibre link and a slow radio link both count as "1 hop", so the route with the fewest hops is **often not the best**.

---

## 6. Link state routing
**How it works**, in four steps. Every router:
1. finds out the **state of its own links**: which neighbours it has, and at what cost;
2. sends this information, packed into **LSAs** (*link state advertisements*), to **all** other routers by **flooding** ([[#4.2 Local (isolated) decisions, decoded|§4.2]]), regularly;
3. builds its **own complete map** of the network (the **topology database**) from everyone's LSAs;
4. computes the shortest paths on that map with **Dijkstra** ([[#6.2 Dijkstra's algorithm, decoded|§6.2]]), which is also called **SPF** (*shortest path first*).

- **Plus:** it reacts **faster** to changes and failures (fast convergence).
- **Minus:** every router stores the **whole** map, and the flooding creates overhead.
- It's like everyone in a city receiving every road-closure notice and planning routes on their own complete map. Distance vector is more like asking your neighbours "how far is it from you?".

### 6.1 OSPF, decoded
- **OSPF** (*Open Shortest Path First*) is a **link state** IGP for routing **inside** an AS (RFC 2328).
- OSPF messages travel **directly inside IP packets**, with no transport protocol in between: the **Protocol** field of the IPv4 header ([[CN 05 Network Layer IP#6.1 IPv4 header|CN 05 §6.1]]) says **89**.
- Neighbouring routers find each other and keep checking on each other with the **Hello protocol**: small "I'm still here" messages (sheet 5 ex. 5.1).
- It's much more complex than RIP, and this course doesn't go into the details.

**OSPF areas, decoded.** OSPF can build a **hierarchy**: an AS is split into **areas**.
- Each area is a group of routers.
- An area is **invisible** to the other areas, which only see summaries of it.
- A router can belong to **several** areas: the **area border routers** connect the areas to the central **backbone** area.
- **Why:**
  - each router's map stays small, and the flooding stays inside its own area: **better scalability**;
  - the inside of an area stays hidden: **better security**.
- It's like a country with regions: you know every street of your own region, but only the main roads of the others.

### 6.2 Dijkstra's algorithm, decoded
It computes the shortest paths from **one start node** to **all** other nodes, as long as no edge has a negative cost.
1. Give every node two labels: its **distance** (the best cost from the start known so far) and its **predecessor** (the node you come from on that best path). The start gets distance 0; every other node gets ∞.
2. Repeat until every node has been visited:
   - take the **unvisited** node with the **smallest** distance, and mark it **visited**. Its distance is now final;
   - for each of its **unvisited** neighbours, compute "my distance + the edge's cost". If that's **smaller** than the neighbour's current distance, **update** the distance and make the current node its predecessor.
3. The result: the shortest distance and the predecessor of every node. Following the predecessors backwards gives each best path; together they form the **shortest-path tree**.

If you only need the path to **one** target, you may stop as soon as that target is visited.

**The exam method (the step table), decoded:**
- one **row per step**, one **column per node**; in each cell write "distance, predecessor";
- in each row, **mark** the node you visit (the smallest distance among the unvisited ones);
- once a node is visited, its value is **final**: never change it again;
- **ties** (two nodes with the same smallest distance): take either one, and say which. The final distances come out the same.

**The script's example, starting from A, decoded:**
- **Step 1, visit A (0):** its neighbours get their direct costs: B 1, C 2, D 4, E 4, F 6, all with predecessor A.
- **Step 2, visit B (1)**, the smallest: C via B would cost 1 + 1 = 2, not smaller than 2 → no change.
- **Step 3, visit C (2):** D via C = 2 + 1 = 3, smaller than 4 → **D: 3, via C**.
- **Step 4, visit D (3):** E via D = 3 + 1 = 4, not smaller than 4 → no change.
- **Step 5, visit E (4):** F via E = 4 + 1 = 5, smaller than 6 → **F: 5, via E**.
- **Step 6, visit F (5):** done.
- **The result:** B 1 (from A), C 2 (A), D 3 (C), E 4 (A), F 5 (E). The tree's edges are A→B, A→C, C→D, A→E, E→F. Again the **direct** edges A–D (4) and A–F (6) aren't the shortest.

### 6.3 Distance vector vs. link state, decoded

| | **Distance vector** (Bellman-Ford) | **Link state** (Dijkstra) |
|---|---|---|
| Who talks to whom | each router **only with its neighbours** | **all routers** with each other (flooding) |
| What is sent | its **distance list** | its **link states** |
| Who knows the map | **nobody** knows the whole map | **every** router has the complete map |
| Overhead | **little** | **high** (flooding) |
| Convergence | **slow**, hop by hop; count-to-infinity | **fast** |
| Memory and processing | low | higher (the map + Dijkstra) |
| Scaling | limited (RIP: 15 hops) | good, with **areas** |
| Examples | RIP, RPL | OSPF, IS-IS, OLSR |

---

## 7. More routing protocols, decoded
- **IS-IS** (*Intermediate System to Intermediate System*):
  - a proactive **link state** protocol, very similar to OSPF, used in large provider networks;
  - it comes from **OSI** (the 7-layer world of CN 01) and was republished as RFC 1142;
  - it doesn't care which layer-3 protocol it serves, so it supported **IPv6 sooner** than OSPF. It also has **less overhead**.
- **BGP** (*Border Gateway Protocol*): a **path vector** protocol (neither distance vector nor link state) between ASes, and the Internet's most common inter-domain protocol. The current version is **BGP-4** (RFC 4271). **Policies** decide ([[#7.1 BGP in more detail, decoded|§7.1]]).
- **RPL** (*Routing Protocol for Low-Power and Lossy Networks*, RFC 6550) is for the **IoT** (*Internet of Things*: networks of small, battery-powered sensors):
  - a proactive, **tree-based distance vector** protocol;
  - it uses hop-by-hop **and** source routing ([[#4.3 Who decides the path? Decoded|§4.3]]), the latter for nodes too small to store tables;
  - most traffic flows **towards one collecting node**, the **sink**: this is called **convergecast**;
  - its metric is a configurable **objective function** (a rule saying what "best" means, e.g. "least energy");
  - **P2P-RPL** (RFC 6997) adds paths between two nodes across the tree.
- **OLSR** (*Optimized Link State Routing*, RFC 3626) is for **MANETs** (*mobile ad-hoc networks*: devices that move around and connect without any fixed infrastructure):
  - it's like OSPF, but with less overhead;
  - only selected neighbours, the **multipoint relays (MPRs)**, pass flooded messages on. That cuts the flooding cost and the message size.

### 7.1 BGP in more detail, decoded
**Path vector routing:**
- BGP routers exchange **path vectors** with their **BGP neighbours (peers)**, which are usually connected directly or through a switch.
- A path vector is the **list of ASes** that a route passes through (the **AS path**) to reach a **prefix** (a block of addresses). For example: "to reach this prefix, go through AS 3, then AS 7, then AS 12".
- Because the whole AS path is known, **loops** are easy to spot: an AS that finds its **own number** in a path rejects it.
- Routers store the paths they learn (possibly several per prefix) in the **BGP RIB**.
- Routers in the **default-free zone** (the core of the Internet) must know a route to **every** prefix: they have **no default route** to fall back on.
- Peers **accept or discard** paths according to their **policies**. For example:
  - prefer the shortest path, or certain preferred neighbours;
  - **hot potato**: hand traffic over to the other AS **as soon as possible** (cheap for you);
  - **cold potato**: keep traffic in your own network **as long as possible** (more control over its quality).
  - Policies also decide **which** routes a router **advertises** (tells others about).

**BGP's choice, in three steps:**
1. **Preference:** give every RIB entry a score, based on the local policies and the route's properties.
2. **Selection:** for each prefix, choose (1) the highest preference, then (2) the shortest AS path, then (3) further **tie-breakers**. The winners go into the **FIB**.
3. **Advertising:** before passing routes on to the peers, **filter** them by the policies.

**BGP hijacking** (sheet 5 ex. 5.3): taking over other people's address blocks, by accident or on purpose, by **announcing** them in BGP. It works because routers trust the announcements. Examples:
- **8 April 2010:** a Chinese ISP announced about 15 % of all Internet prefixes;
- **January 2017:** routes that Iran used to censor pornography leaked into other networks;
- **2008:** Pakistan Telecom, trying to block YouTube inside Pakistan, made it unreachable worldwide.

---

## ✍️ The practice questions, decoded

**The script's summary questions:**
1. **Routing vs. forwarding** → [[#3. Routing vs. forwarding|§3]]: finding the paths together (RIB) vs. passing one packet on locally (FIB).
2. **Routing metrics** → [[#4.5 Routing metrics, decoded|§4.5]].
3. **The types of routing protocols** → [[#4.1 The classification, decoded|§4.1]] (static/adaptive; isolated, central, distributed; distance vector and link state), plus path vector ([[#7. More routing protocols, decoded|§7]]), source vs. hop-by-hop ([[#4.3 Who decides the path? Decoded|§4.3]]), reactive vs. proactive ([[#4.4 When is the path searched? Decoded|§4.4]]), and IGP vs. EGP ([[#2. Autonomous systems how the Internet is structured|§2]]).
4. **The Internet's structure; IGP and EGP** → [[#2. Autonomous systems how the Internet is structured|§2]].

**Sheet 5** (the original's answers come from last year's official solution, exercise session 10):
- **1.1 AS** → [[#2. Autonomous systems how the Internet is structured|§2]].
- **1.2–1.3** → the two families: distance vector (Bellman-Ford) and link state (Dijkstra).
- **1.4–1.9** → BGP: between ASes, path vector. OSPF: inside an AS, link state. RIP: inside an AS, distance vector.
- **1.10 RIP talking only to neighbours:** plus: the network isn't flooded, so there's little overhead. Minus: slow convergence (hop by hop; count-to-infinity).
- **1.11 The drawback of hop counts** → [[#5.4 RIP versions, decoded|§5.4]]: all links weigh the same, so routes are often not optimal (a 2-hop path over slow links beats a 3-hop path over fast fibre).
- **1.12 OSPF's "everyone talks to everyone":** plus: fast convergence. Minus: flooding overhead, and every router stores the whole map.
- **2.1 a** (201.20.222.13 sends to 201.20.222.17, mask 255.255.255.240 = /28): the last byte AND `11110000`:
  - 13 = `00001101` → `00000000` → network 201.20.222.**0**;
  - 17 = `00010001` → `00010000` → network 201.20.222.**16**;
  - the **subnet ID** = the bits the mask adds beyond the class's normal network part. 201 is class C (normally /24), so the subnet bits are the top 4 bits of the last byte: `0000` = 0 for the sender, `0001` = 1 for the receiver;
  - they differ → the packet **leaves** the subnet and must be routed.
- **2.1 b** (15.200.99.23 sends to 15.239.1.1, mask 255.192.0.0 = /10): the second byte AND `11000000`:
  - 200 = `11001000` → 192, and 239 = `11101111` → 192: both are in network 15.192.0.0;
  - 15 is class A (normally /8), so the subnet bits are the top 2 bits of the second byte: `11` = 3 for both;
  - the same → the packet **stays** in the subnet and is delivered directly on the link layer (CN 03).
- **2.2 Which interface?** → longest prefix match ([[#3.1 Longest prefix match, decoded|§3.1]]), destination by destination:
  1. 192.168.23.14 → the 192.168.23.0/24 row → **wlan1**;
  2. 192.168.42.17 → the /28 row only covers .0 to .15, so only the default matches → **eth0**;
  3. 192.168.42.15 → inside the /28 → **eth3**;
  4. 10.2.0.255 → the 10.2.0.0/24 row (it's that network's broadcast address) → **eth1**;
  5. 10.207.51.4 → matches the /13 **and** the /14; the longer wins → **wlan0**;
  6. 172.17.8.18 → the host route is only for .15 → the default → **eth0**;
  7. 172.17.8.15 → the /32 host route → **eth2**;
  8. 10.202.4.3 → 202 lies in 200–207 (the /13) but not in 204–207 (the /14) → **eth2**;
  9. 10.216.168.23 → 216 is outside 200–207 → the default → **eth0**.
- **3 Bellman-Ford with hop counts** (every link costs 1; the graph is drawn in the original):
  - **step 1:** each router knows only itself;
  - **step 2:** each router adds its direct neighbours, at cost 1;
  - **step 3** (the first exchange): the routes 2 hops away appear. For example, A learns D via B or C (cost 2), and E via B (cost 2);
  - **step 4** (the second exchange): the last 3-hop routes appear: A → F, C → E, E → C, E → F, F → A, F → E. After that nothing changes: converged.
  - "**B or C / 2**" means two equally good next hops (a **tie**); either may be chosen. The official slide picked, for example, A → D via B. The costs are the same either way.
- **4.1 Dijkstra from A**, step by step:
  - visit A: B 2, C 2, D 3 (all via A);
  - visit B (2): E via B = 2 + 1 = **3**; F via B = 2 + 100 = 102;
  - visit C (2): F via C = 2 + 10 = **12**, better than 102;
  - visit D (3): E via D would be 3 + 5 = 8, worse than 3; F via D = 3 + 4 = **7**, better than 12;
  - visit E (3): F via E = 3 + 2 = **5**, better than 7;
  - visit F (5): done.
  - **Result:** B 2 (from A), C 2 (A), D 3 (A), E 3 (B), F 5 (E). (D and E both had 3 in step 4; either order works.)
- **4.2 Dijkstra from A:**
  - visit A: B 3, C 5;
  - visit B (3): C via B = 3 + 1 = **4**, better than 5; D = 3 + 8 = 11; E = 3 + 4 = 7;
  - visit C (4): D via C = 12, E via C = 8: neither is better;
  - visit E (7): D via E = 7 + 2 = **9**, better than 11; F via E = 7 + 4 = 11;
  - visit D (9): F via D = 9 + 1 = **10**, better than 11;
  - visit F (10): done.
  - **Result:** B 3 (A), C 4 (B), E 7 (B), D 9 (E), F 10 (D).
- **5 Research:** (1) the **Hello protocol**; (2) stub, multi-connected and transit networks ([[#2. Autonomous systems how the Internet is structured|§2]]); (3) BGP hijacking ([[#7.1 BGP in more detail, decoded|§7.1]]); (4) **AS680**, run by the DFN (the association behind Germany's research network).
- **6 The lab** (four PCs in a row; the original's expected observations):
  1. Before any routes are added, Host 1 only knows the network it's directly attached to. So pinging Host 4 fails with "**Network is unreachable**": no matching row, and no default.
  2. `ip route show` lists one automatic "kernel" route per configured address: each host only knows its own networks.
  3. Hosts 2 and 3 must act as **routers**: switch on `net.ipv4.ip_forward=1` ([[#0.5 The lab's Linux commands|§0.5]]). Otherwise they **drop** packets that aren't addressed to them.
  4. After adding the static routes (a default route on Host 1; network routes on Hosts 2–4, **in both directions**), the ping works. The **request** needs routes towards Host 4, and the **reply** needs routes back to Host 1. Forget one direction, and the requests arrive but the replies get lost.
  5. **The lesson:** this is static routing by hand. Routing protocols such as RIP and OSPF fill these tables automatically.

**The extra drills, decoded:**
- **Drill A (mock exam question 7, 9 points):** Dijkstra from A:
  - visit A: B 2, C 15, D 3, E 7;
  - visit B (2): E via B = 2 + 3 = **5**, better than 7;
  - visit D (3): C via D = 3 + 4 = **7**; E via D = 3 + 1 = **4**; F = 3 + 10 = 13; G = 3 + 9 = 12;
  - visit E (4): F via E = 4 + 2 = **6**;
  - visit F (6): G via F = 6 + 1 = **7**;
  - visit C (7): G via C would be 13 → no change. Then visit G (7): done.
  - **The official result:** B 2 (A), C 7 (D), D 3 (A), E 4 (D), F 6 (E), G 7 (F).
- **Drill B** → [[#5.3 The count-to-infinity problem, decoded|§5.3]]. Without split horizon, B stores **3 via C**, and count-to-infinity starts. With it, C never advertised A back to B, so B correctly marks A unreachable.
- **Drill C** → ∞ = 16 stops the counting after at most 15 steps (7:30 min without triggered updates). The price is a maximum of 15 hops.
- **Drill D** → **wrong**: a link state router knows the **whole map**. "Only the neighbours' distance lists" describes distance vector.

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| what changes at each hop | [[#1. Inter-networking what happens when a packet crosses a router\|§1]] |
| AS, ASN, IGP, EGP | [[#2. Autonomous systems how the Internet is structured\|§2]] |
| routing vs. forwarding, RIB vs. FIB | [[#3. Routing vs. forwarding\|§3]] |
| longest prefix match | [[#3.1 Longest prefix match, decoded\|§3.1]] |
| the requirements; the classification tree | [[#4. Routing schemes\|§4]], [[#4.1 The classification, decoded\|§4.1]] |
| flooding / hot potato, source / hop-by-hop, reactive / proactive | [[#4.2 Local (isolated) decisions, decoded\|§4.2–4.4]] |
| metrics, and the hop-count drawback | [[#4.5 Routing metrics, decoded\|§4.5]], [[#5.4 RIP versions, decoded\|§5.4]] |
| Bellman-Ford round by round | [[#5.1 Bellman-Ford, decoded\|§5.1]] |
| RIP's facts | [[#5.2 RIP, decoded\|§5.2]] |
| count-to-infinity, 7:30 min, split horizon, poison reverse | [[#5.3 The count-to-infinity problem, decoded\|§5.3]] |
| Dijkstra with a step table | [[#6.2 Dijkstra's algorithm, decoded\|§6.2]] |
| OSPF: link state, protocol 89, Hello, areas | [[#6.1 OSPF, decoded\|§6.1]] |
| distance vector vs. link state | [[#6.3 Distance vector vs. link state, decoded\|§6.3]] |
| BGP: path vector, policies, the three steps, hot/cold potato, hijacking | [[#7.1 BGP in more detail, decoded\|§7.1]] |
| IS-IS, RPL, OLSR | [[#7. More routing protocols, decoded\|§7]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| ∞ (in routing) | unreachable; in RIP, the number 16 |
| AS, ASN | autonomous system (one organisation's networks); its unique number |
| AS path | the list of ASes a BGP route passes through |
| Area (OSPF) | a group of routers whose details stay hidden from the other areas |
| Bellman-Ford | the distance vector algorithm: "my cost to the neighbour + the neighbour's cost" |
| BGP | Border Gateway Protocol: the path vector protocol between ASes |
| BGP hijacking | announcing address blocks you don't own |
| Broadcast storm | flooded copies multiplying without end |
| Convergence | the point where another round changes nothing |
| Count-to-infinity | distances creeping up after a failure until they hit ∞ |
| Default route | `0.0.0.0/0`: "everything else goes here" |
| Default-free zone | the Internet's core, where routers have no default route |
| Dijkstra | the shortest-path algorithm of link state routing |
| Distance vector | routing by exchanging distance lists with neighbours |
| ETX | the expected number of transmissions over a lossy link |
| FIB / RIB | the forwarding table (best next hops) / everything the router has learned |
| Flooding | sending on all interfaces except the incoming one |
| Forwarding / routing | passing one packet on / finding the paths |
| Hello protocol | OSPF's "I'm still here" messages |
| Hop-by-hop / source routing | each router decides / the sender decides the whole path |
| Hot / cold potato | pass traffic on as soon as possible / keep it as long as possible |
| IGP / EGP | routing inside / between ASes |
| IS-IS | a link state IGP like OSPF, from the OSI world |
| Link state | routing where every router knows the whole map |
| Longest prefix match | of all the matching rows, the most specific wins |
| LSA | link state advertisement |
| Metric | the cost per link |
| Next hop | the neighbour a packet is handed to |
| OLSR | link state routing for mobile ad-hoc networks |
| OSPF | the main link state IGP (protocol 89) |
| Path vector | routing with whole AS paths (BGP) |
| Peer (BGP) | a BGP neighbour |
| Poison reverse | announcing a route back with cost ∞ |
| Policy | a business rule deciding which routes to use and to announce |
| Reactive / proactive | find paths on demand / in advance |
| RIP | the classic distance vector IGP (30 s, hop count, ∞ = 16) |
| RPL | distance vector routing for low-power IoT networks |
| Split horizon | never announce a route back to where you learned it |
| Static routing | tables typed in by hand |
| Stub / multihomed / transit AS | one connection / several connections / carries others' traffic |
| Triggered update | announcing a change immediately |

---
➡️ Now open [[CN 06 Network Layer Routing]] and read it from the top. Next companion: [[CN 07 Transport Layer - Clueless]]
