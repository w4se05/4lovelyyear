---
title: Computer Networks knowledge graph report
course: Computer Networks
type: graph-report
up: "[[00 CompNet Plan]]"
tags:
  - cn
  - graph
---

# Graph Report - g-CompNet  (2026-12-08)

## Corpus Check
- 8 files · ~44,856 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 474 nodes · 1050 edges · 14 communities
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 64 edges (avg confidence: 0.86)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Physical Layer and Media
- Network Basics and Layer Models
- Framing, Ethernet and Switching
- Application Layer: DNS, HTTP, E-Mail
- MAC Protocols and Error Control
- Routing: Distance Vector, Link State, BGP
- Transport Layer: TCP and UDP
- IP Addressing, NAT, IPv6 Types
- IPv4 Header and Fragmentation
- Subnet Calculation
- ARP, NDP and Autoconfiguration
- IPv6 Header and ICMP
- Logical Addresses IPv4/IPv6
- Inter-networking and Network Layer Tasks

## God Nodes (most connected - your core abstractions)
1. `CN 05 Network Layer IP` - 92 edges
2. `CN 02 Physical Layer` - 67 edges
3. `CN 03 Data Link Framing and Switching` - 60 edges
4. `CN 01 Basics` - 59 edges
5. `CN 08 Application Layer` - 55 edges
6. `CN 04 Data Link MAC and Error Control` - 51 edges
7. `CN 06 Network Layer Routing` - 50 edges
8. `CN 07 Transport Layer` - 46 edges
9. `CSMA/CA` - 14 edges
10. `Computer Network` - 13 edges

## Surprising Connections (you probably didn't know these)
- `Fourier Series` --semantically_similar_to--> `Bandwidth`  [INFERRED] [semantically similar]
  CN 02 Physical Layer.md → CN 01 Basics.md
- `Data Link Layer` --semantically_similar_to--> `Data Link Layer`  [INFERRED] [semantically similar]
  CN 03 Data Link Framing and Switching.md → CN 01 Basics.md
- `Media Access Control` --semantically_similar_to--> `MAC Sublayer`  [INFERRED] [semantically similar]
  CN 04 Data Link MAC and Error Control.md → CN 03 Data Link Framing and Switching.md
- `Spanning Tree` --semantically_similar_to--> `Tree Topology`  [INFERRED] [semantically similar]
  CN 03 Data Link Framing and Switching.md → CN 01 Basics.md
- `IPv6 anycast` --semantically_similar_to--> `Anycast`  [INFERRED] [semantically similar]
  CN 05 Network Layer IP.md → CN 01 Basics.md

## Hyperedges (group relationships)
- **Address autoconfiguration (DHCP, link-local, SLAAC)** — cn_05_network_layer_ip_dhcp, cn_05_network_layer_ip_link_local_address, cn_05_network_layer_ip_slaac, cn_05_network_layer_ip_duplicate_address_detection_dad, cn_05_network_layer_ip_rarp [EXTRACTED 1.00]
- **Four framing methods** — cn_03_data_link_framing_and_switching_character_count, cn_03_data_link_framing_and_switching_byte_stuffing, cn_03_data_link_framing_and_switching_bit_stuffing, cn_03_data_link_framing_and_switching_line_code_violation [EXTRACTED 1.00]
- **STP root/port/designated election** — cn_03_data_link_framing_and_switching_root_bridge, cn_03_data_link_framing_and_switching_root_port, cn_03_data_link_framing_and_switching_designated_bridge, cn_03_data_link_framing_and_switching_blocked_port, cn_03_data_link_framing_and_switching_path_cost, cn_03_data_link_framing_and_switching_bridge_id [EXTRACTED 1.00]
- **WLAN collision avoidance against hidden terminals** — cn_04_data_link_mac_and_error_control_csma_ca, cn_04_data_link_mac_and_error_control_maca, cn_04_data_link_mac_and_error_control_rts, cn_04_data_link_mac_and_error_control_cts, cn_04_data_link_mac_and_error_control_nav, cn_02_physical_layer_hidden_terminal_problem [EXTRACTED 1.00]

## Communities (14 total, 0 thin omitted)

### Community 0 - "Physical Layer and Media"
Cohesion: 0.06
Nodes (64): Mesh Topology, Physical Layer, Velocity Factor, CN 02 Physical Layer, 33.6k Modem Example, 3GPP Cellular, Ad-hoc Mode, Analog Signal (+56 more)

### Community 1 - "Network Basics and Layer Models"
Cohesion: 0.07
Nodes (61): CN 01 Basics, Anycast, ARPANET, Bandwidth, Bandwidth-Delay Product, Bus Topology, Cellular Topology, Client-Server Model (+53 more)

### Community 2 - "Framing, Ethernet and Switching"
Cohesion: 0.07
Nodes (58): Differential Manchester, CN 03 Data Link Framing and Switching, Adaptive Cut-Through, BISYNC, Bit Stuffing, Blocked Port, BPDU, Bridge (+50 more)

### Community 3 - "Application Layer: DNS, HTTP, E-Mail"
Cohesion: 0.07
Nodes (54): Application Layer, Well-known ports, CN 08 Application Layer, A and AAAA records, Anycast root servers, Application layer protocols, Being online, CNAME record (+46 more)

### Community 4 - "MAC Protocols and Error Control"
Cohesion: 0.09
Nodes (52): Exposed Terminal Problem, Hidden Terminal Problem, CN 04 Data Link MAC and Error Control, ACK, ALOHA, Backoff, Burst Error, CDMA (+44 more)

### Community 5 - "Routing: Distance Vector, Link State, BGP"
Cohesion: 0.08
Nodes (48): CN 06 Network Layer Routing, Adaptive routing, ASN, Autonomous System (AS), Bellman-Ford algorithm, BGP, BGP hijacking, BGP policies (+40 more)

### Community 6 - "Transport Layer: TCP and UDP"
Cohesion: 0.09
Nodes (44): CN 07 Transport Layer, ACK number, AIMD, Congestion avoidance, Congestion control, Congestion window, Connection termination, Control bits SYN ACK FIN (+36 more)

### Community 7 - "IP Addressing, NAT, IPv6 Types"
Cohesion: 0.13
Nodes (29): CN 05 Network Layer IP, Address classes A-E, All-nodes multicast ff02::1, CGNAT, CIDR, Class D multicast, DHCP, DHCP lease (+21 more)

### Community 8 - "IPv4 Header and Fragmentation"
Cohesion: 0.16
Nodes (16): Destination unreachable, DiffServ, Don't Fragment flag, Echo request/reply (ping), Fragment offset, Fragmentation, ICMP types and codes, Identification field (+8 more)

### Community 9 - "Subnet Calculation"
Cohesion: 0.21
Nodes (12): Broadcast, Broadcast Address, Address space, ARP request (broadcast), Broadcast address (IPv4), Dot-decimal notation, Host ID, IPv4 address (+4 more)

### Community 10 - "ARP, NDP and Autoconfiguration"
Cohesion: 0.23
Nodes (12): Address resolution, ARP, ARP reply (unicast), ARP spoofing, Duplicate Address Detection (DAD), Gratuitous ARP, Link-local address, NDP (+4 more)

### Community 11 - "IPv6 Header and ICMP"
Cohesion: 0.25
Nodes (8): Extension headers, Flow label, Hop limit, ICMP, IPv6 header, IPv6 improvements, Next header, Protocol ID

### Community 12 - "Logical Addresses IPv4/IPv6"
Cohesion: 0.25
Nodes (8): Interface identifier, IPv6 address, IPv6 in URLs (brackets), IPv6 prefix, IPv6 shortening rules, Modified EUI-64, Privacy extensions, Router Solicitation / Advertisement

### Community 13 - "Inter-networking and Network Layer Tasks"
Cohesion: 0.33
Nodes (7): AND test (direct vs. router), Default gateway, Logical address, Narrow waist of the Internet, Network layer tasks, Router, Inter-networking

## Ambiguous Edges - Review These
- `Prussian Semaphore Example` → `Hamming Distance`  [AMBIGUOUS]
  CN 01 Basics.md · relation: conceptually_related_to

## Knowledge Gaps
- **1 isolated node(s):** `Signal Protocol`
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `CN 05 Network Layer IP` connect `IP Addressing, NAT, IPv6 Types` to `Network Basics and Layer Models`, `Framing, Ethernet and Switching`, `Routing: Distance Vector, Link State, BGP`, `IPv4 Header and Fragmentation`, `Subnet Calculation`, `ARP, NDP and Autoconfiguration`, `IPv6 Header and ICMP`, `Logical Addresses IPv4/IPv6`, `Inter-networking and Network Layer Tasks`?**
  _High betweenness centrality (0.300) - this node is a cross-community bridge._
- **What connects `Signal Protocol` to the rest of the system?**
  _1 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Physical Layer and Media` be split into smaller, more focused modules?**
  _Cohesion score 0.06001984126984127 - nodes in this community are weakly interconnected._
- **Why does `CN 01 Basics` connect `Network Basics and Layer Models` to `Physical Layer and Media`, `Subnet Calculation`, `Application Layer: DNS, HTTP, E-Mail`?**
  _High betweenness centrality (0.270) - this node is a cross-community bridge._
- **Should `Network Basics and Layer Models` be split into smaller, more focused modules?**
  _Cohesion score 0.06502732240437159 - nodes in this community are weakly interconnected._
- **Why does `CN 02 Physical Layer` connect `Physical Layer and Media` to `Network Basics and Layer Models`, `Framing, Ethernet and Switching`, `MAC Protocols and Error Control`?**
  _High betweenness centrality (0.265) - this node is a cross-community bridge._

### Low-confidence Hints
_AMBIGUOUS edges — the extractor was unsure. Verify before acting on these._

- **What is the exact relationship between `Prussian Semaphore Example` and `Hamming Distance`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._