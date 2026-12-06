# Graph Report - g-CompNet  (2026-12-04)

## Corpus Check
- 5 files · ~25,430 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 325 nodes · 737 edges · 13 communities
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 38 edges (avg confidence: 0.86)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Physical Layer and Media
- Framing, Ethernet and Switching
- Network Basics and Layer Models
- MAC Protocols and Error Control
- IP Addressing, NAT, IPv6 Types
- ARP, NDP and Autoconfiguration
- Network Topologies
- Logical Addresses IPv4/IPv6
- IPv4 Header and Fragmentation
- Subnet Calculation
- IPv6 Header and ICMP
- CIDR and Address Classes
- ICMP Messages and traceroute

## God Nodes (most connected - your core abstractions)
1. `CN 05 Network Layer IP` - 91 edges
2. `CN 02 Physical Layer` - 67 edges
3. `CN 03 Data Link Framing and Switching` - 60 edges
4. `CN 01 Basics` - 59 edges
5. `CN 04 Data Link MAC and Error Control` - 51 edges
6. `Computer Network` - 13 edges
7. `CSMA/CA` - 13 edges
8. `Ethernet Frame` - 12 edges
9. `ISO/OSI Model` - 11 edges
10. `Spanning Tree Protocol` - 11 edges

## Surprising Connections (you probably didn't know these)
- `Fourier Series` --semantically_similar_to--> `Bandwidth`  [INFERRED] [semantically similar]
  CN 02 Physical Layer.md → CN 01 Basics.md
- `IPv6 anycast` --semantically_similar_to--> `Anycast`  [INFERRED] [semantically similar]
  CN 05 Network Layer IP.md → CN 01 Basics.md
- `Data Link Layer` --semantically_similar_to--> `Data Link Layer`  [INFERRED] [semantically similar]
  CN 03 Data Link Framing and Switching.md → CN 01 Basics.md
- `Hamming Distance` --conceptually_related_to--> `Prussian Semaphore Example`  [AMBIGUOUS]
  CN 04 Data Link MAC and Error Control.md → CN 01 Basics.md
- `IPv4 header checksum` --semantically_similar_to--> `Checksum`  [INFERRED] [semantically similar]
  CN 05 Network Layer IP.md → CN 04 Data Link MAC and Error Control.md

## Hyperedges (group relationships)
- **Four framing methods** — cn_03_data_link_framing_and_switching_character_count, cn_03_data_link_framing_and_switching_byte_stuffing, cn_03_data_link_framing_and_switching_bit_stuffing, cn_03_data_link_framing_and_switching_line_code_violation [EXTRACTED 1.00]
- **STP root/port/designated election** — cn_03_data_link_framing_and_switching_root_bridge, cn_03_data_link_framing_and_switching_root_port, cn_03_data_link_framing_and_switching_designated_bridge, cn_03_data_link_framing_and_switching_blocked_port, cn_03_data_link_framing_and_switching_path_cost, cn_03_data_link_framing_and_switching_bridge_id [EXTRACTED 1.00]
- **WLAN collision avoidance against hidden terminals** — cn_04_data_link_mac_and_error_control_csma_ca, cn_04_data_link_mac_and_error_control_maca, cn_04_data_link_mac_and_error_control_rts, cn_04_data_link_mac_and_error_control_cts, cn_04_data_link_mac_and_error_control_nav, cn_02_physical_layer_hidden_terminal_problem [EXTRACTED 1.00]
- **Address autoconfiguration (DHCP, link-local, SLAAC)** — cn_05_network_layer_ip_dhcp, cn_05_network_layer_ip_link_local_address, cn_05_network_layer_ip_slaac, cn_05_network_layer_ip_duplicate_address_detection_dad, cn_05_network_layer_ip_rarp [EXTRACTED 1.00]

## Communities (13 total, 0 thin omitted)

### Community 0 - "Physical Layer and Media"
Cohesion: 0.06
Nodes (65): Physical Layer, Velocity Factor, CN 02 Physical Layer, 33.6k Modem Example, 3GPP Cellular, Analog Signal, ASK, Attenuation (+57 more)

### Community 1 - "Framing, Ethernet and Switching"
Cohesion: 0.08
Nodes (55): CN 03 Data Link Framing and Switching, Adaptive Cut-Through, BISYNC, Bit Stuffing, Blocked Port, BPDU, Bridge, Bridge ID (+47 more)

### Community 2 - "Network Basics and Layer Models"
Cohesion: 0.07
Nodes (53): CN 01 Basics, Anycast, Application Layer, ARPANET, Bandwidth, Bandwidth-Delay Product, Broadcast, Client-Server Model (+45 more)

### Community 3 - "MAC Protocols and Error Control"
Cohesion: 0.09
Nodes (50): CN 04 Data Link MAC and Error Control, ACK, ALOHA, Backoff, Burst Error, CDMA, Checksum, Codeword (+42 more)

### Community 4 - "IP Addressing, NAT, IPv6 Types"
Cohesion: 0.16
Nodes (23): CN 05 Network Layer IP, All-nodes multicast ff02::1, CGNAT, DHCP, DHCP lease, DHCP relay agent, DNS64, Global unicast address (+15 more)

### Community 5 - "ARP, NDP and Autoconfiguration"
Cohesion: 0.19
Nodes (14): Address resolution, ARP, ARP reply (unicast), ARP spoofing, Duplicate Address Detection (DAD), Gratuitous ARP, IPv6 prefix, Link-local address (+6 more)

### Community 6 - "Network Topologies"
Cohesion: 0.23
Nodes (12): Bus Topology, Cellular Topology, Mesh Topology, Network Topology, Ring Topology, Single Point of Failure, Star Topology, Tree Topology (+4 more)

### Community 7 - "Logical Addresses IPv4/IPv6"
Cohesion: 0.18
Nodes (12): Address space, Dot-decimal notation, Interface identifier, IPv4 address, IPv6 address, IPv6 in URLs (brackets), IPv6 shortening rules, Logical address (+4 more)

### Community 8 - "IPv4 Header and Fragmentation"
Cohesion: 0.22
Nodes (11): DiffServ, Fragment offset, Fragmentation, Identification field, IHL, IPv4 header, IPv4 header checksum, MTU (+3 more)

### Community 9 - "Subnet Calculation"
Cohesion: 0.31
Nodes (8): AND test (direct vs. router), Broadcast address (IPv4), Default gateway, Host ID, Netmask, Network address, Network ID, Usable hosts 2^h - 2

### Community 10 - "IPv6 Header and ICMP"
Cohesion: 0.25
Nodes (8): Extension headers, Flow label, Hop limit, ICMP, IPv6 header, IPv6 improvements, Next header, Protocol ID

### Community 11 - "CIDR and Address Classes"
Cohesion: 0.29
Nodes (7): Address classes A-E, CIDR, Class D multicast, Drawbacks of address classes, Prefix length, Subnet ID, Subnetting

### Community 12 - "ICMP Messages and traceroute"
Cohesion: 0.40
Nodes (6): Destination unreachable, Don't Fragment flag, Echo request/reply (ping), ICMP types and codes, Time exceeded, traceroute

## Ambiguous Edges - Review These
- `Prussian Semaphore Example` → `Hamming Distance`  [AMBIGUOUS]
  CN 01 Basics.md · relation: conceptually_related_to

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `CN 02 Physical Layer` connect `Physical Layer and Media` to `Framing, Ethernet and Switching`, `Network Basics and Layer Models`, `MAC Protocols and Error Control`, `Network Topologies`?**
  _High betweenness centrality (0.399) - this node is a cross-community bridge._
- **Should `Physical Layer and Media` be split into smaller, more focused modules?**
  _Cohesion score 0.06009615384615385 - nodes in this community are weakly interconnected._
- **Why does `CN 05 Network Layer IP` connect `IP Addressing, NAT, IPv6 Types` to `Network Basics and Layer Models`, `ARP, NDP and Autoconfiguration`, `Logical Addresses IPv4/IPv6`, `IPv4 Header and Fragmentation`, `Subnet Calculation`, `IPv6 Header and ICMP`, `CIDR and Address Classes`, `ICMP Messages and traceroute`?**
  _High betweenness centrality (0.363) - this node is a cross-community bridge._
- **Should `Framing, Ethernet and Switching` be split into smaller, more focused modules?**
  _Cohesion score 0.07676767676767676 - nodes in this community are weakly interconnected._
- **Why does `CN 03 Data Link Framing and Switching` connect `Framing, Ethernet and Switching` to `Physical Layer and Media`, `Network Basics and Layer Models`, `MAC Protocols and Error Control`, `Network Topologies`?**
  _High betweenness centrality (0.318) - this node is a cross-community bridge._
- **Should `Network Basics and Layer Models` be split into smaller, more focused modules?**
  _Cohesion score 0.07329462989840348 - nodes in this community are weakly interconnected._

### Low-confidence Hints
_AMBIGUOUS edges — the extractor was unsure. Verify before acting on these._

- **What is the exact relationship between `Prussian Semaphore Example` and `Hamming Distance`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._