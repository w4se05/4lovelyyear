---
title: Routing (flashcards)
aliases:
  - CN-06 cards
course: Computer Networks
type: cards
source: "[[CN 06 Network Layer Routing]]"
up: "[[00 CompNet Plan]]"
tags:
  - cn
  - cards
---

#flashcards/cn/06-routing

# CN-06 Network Layer: Routing — Cards (WS25 script 07)

> [!info] How to use
> Answer from memory first; do the Dijkstra and Bellman-Ford tasks on paper. Check in [[CN 06 Network Layer Routing|CN 06]]. Plan: [[00 CompNet Plan]]

## Inter-networking and structure

X sends to Y through a router: which addresses change at each hop?::Only the MAC addresses (new frame per link: source = sending interface, destination = next hop). Source and destination IP stay the same (no NAT); TTL decrements.

How does X decide that Y is in another network?::It ANDs its netmask with its own and Y's IP address. Different network IDs → send to the default gateway.

Autonomous system (AS)?::Group of logical networks operated by one organisation (ISP, company, university) that uses one routing protocol inside (the IGP).

IGP vs. EGP?::IGP = intra-domain routing inside one AS (RIP, OSPF, IS-IS), best path by metric. EGP = inter-domain routing between ASes (BGP), driven by policies.

Who assigns AS numbers?::IANA gives blocks to the Regional Internet Registries (RIRs), which assign them; Europe: RIPE NCC. Frankfurt UAS: AS680 (DFN).

Tanenbaum's three AS categories?::Stub networks, multi-connected (multihomed) networks, transit networks.

Routing vs. forwarding?::Routing = determining paths, distributed among routers, fills the RIB. Forwarding = moving one packet to the right outgoing port, local, uses the FIB.

RIB vs. FIB?::RIB = Routing Information Base, everything the routing protocol learned. FIB = Forwarding Information Base, the chosen next hop per destination, result of the routing decision.

Command to see your FIB?::netstat -r (Windows, Linux) or ip route show (Linux).

Longest prefix match?::Of all table entries whose network matches the destination (dest AND mask = entry), use the one with the longest mask. Default route 0.0.0.0/0 only if nothing else matches.

## Routing schemes

Requirements for a routing scheme?::Scalability, low overhead, fault tolerance, loop freedom.

Classification of routing algorithms?::Static vs. adaptive; adaptive: isolated/local (flooding, hot potato), central, distributed (distance vector, link state).

Flooding: idea, pro, con?::Forward every packet on all interfaces except the incoming one. Simple and robust; huge overhead, needs loop detection against broadcast storms.

Hot potato routing?::Forward each packet immediately on the next free port. Simple, very fast, keeps queues empty; inefficient.

Source routing vs. hop-by-hop routing?::Source: sender puts the whole path in each packet; routers need no state, but no fault tolerance. Hop-by-hop: each router chooses the next hop; fault tolerant, but effort per router.

Reactive vs. proactive routing?::Reactive: paths found on demand; less control overhead, but acquisition delay and buffering. Proactive: all paths kept in advance; no delay, but control traffic overhead.

Typical routing metrics?::Hop count, maximum throughput, latency, link quality (ETX), energy.

## Distance vector

Distance vector routing: idea?::Each router keeps cheapest cost + next hop to every destination and periodically sends its table to its direct neighbours only; updates on cheaper/new routes. Bellman-Ford.

Bellman-Ford update rule?::If Metric(i,j) + Metric(j,k) < Metric(i,k): Hop(i,k) := j, Metric(i,k) := Metric(i,j) + Metric(j,k).

Bellman-Ford initialisation?::Own entry: hop = self, metric 0. All others: hop ?, metric ∞. Then direct neighbours: hop = neighbour, metric = link cost.

RIP facts?::First IGP, RFC 1058, distance vector, proactive; updates every 30 s via UDP (port 520); metric hop count; max 15 hops, ∞ = 16; max 25 entries per message.

Count-to-infinity?::After a link failure, routers learn outdated routes from each other (routes that run back through themselves) and raise the distance step by step until ∞. Bad news travels slowly; packets loop meanwhile.

How long can RIP take to detect a failure without triggered updates?::15 · 30 s = 450 s = 7:30 min.

Countermeasures to count-to-infinity?::Finite ∞ (16), triggered updates, split horizon, poison reverse.

Split horizon?::Never advertise a route back over the port/neighbour it was learned from. Needs to store where each route came from. Fails in loops of 3+ routers.

Poison reverse?::Advertise a route back to the neighbour it was learned from with metric ∞, so the reverse path is explicitly marked unreachable.

RIPv1 vs. RIPv2 vs. RIPng?::v1 (RFC 1058): classful, no subnets. v2 (RFC 2453): subnets, CIDR, authentication, multicast. RIPng (RFC 2080): IPv6.

Drawback of the hop count metric?::All segments weigh the same regardless of speed/quality → routes are often not optimal.

## Link state

Link state routing: idea?::Each router measures its links, floods link state advertisements to all routers, builds the full topology map and computes shortest paths with Dijkstra.

OSPF facts?::Link state, intra-AS, RFC 2328; directly in IPv4 with protocol ID 89 (no transport protocol); Hello protocol for neighbours; areas.

Why OSPF areas?::Split the AS into areas invisible to each other → routing hierarchy → better scalability (smaller databases, local flooding) and security.

Dijkstra steps?::Start 0, others ∞. Repeat: visit the unvisited node with smallest distance; for each unvisited neighbour, if dist(current) + weight < stored, update distance and predecessor. Result: shortest-path tree.

Distance vector vs. link state: overhead and convergence?::DV: talks only to neighbours, little overhead, slow convergence, no full topology. LS: floods to all, high overhead, fast convergence, full topology database, scales with areas.

## Other protocols

BGP?::Inter-AS (EGP) path vector protocol, BGP-4 RFC 4271; peers exchange AS paths to prefixes; policy-based; default-free zone (complete RIB, no default route).

BGP selection steps?::1 preference by local policy, 2 route selection (highest preference, shortest AS path, tie breakers) → FIB, 3 route forwarding: filter by policy before advertising.

Hot potato vs. cold potato (BGP)?::Hot potato: hand traffic to the next AS as early as possible. Cold potato: keep it in your own network as long as possible.

BGP hijacking?::Accidental or malicious takeover of IP prefixes by announcing them in BGP (e.g. China 2010, Iran 2017).

IS-IS?::Link state like OSPF, from OSI (RFC 1142), layer-3 neutral (early IPv6), lower overhead; used in large provider networks.

RPL?::IoT routing (RFC 6550): distance vector, proactive, tree-based, convergecast to a sink, Objective Function metric, hop-by-hop and source routing.

OLSR?::Proactive link state for MANETs (RFC 3626); Multipoint Relays reduce flooding overhead.
