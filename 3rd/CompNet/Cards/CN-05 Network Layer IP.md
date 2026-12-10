---
title: Network Layer IP (flashcards)
aliases:
  - CN-05 cards
course: Computer Networks
type: cards
source: "[[CN 05 Network Layer IP]]"
up: "[[00 CompNet Plan]]"
tags:
  - cn
  - cards
---

#flashcards/cn/05-ip

# CN-05 Network Layer: Internet Protocol — Cards (script 06)

> [!info] How to use
> Answer from memory first; do the subnet and IPv6 calculations on paper. Check in [[CN 05 Network Layer IP|CN-05]] or script 06. Plan: [[00 CompNet Plan]]

## Basics and address resolution

Tasks of the network layer?::Inter-networking, logical addresses, forwarding packets, finding the best path (routing). Device: router. Protocols: IPv4, IPv6.

Why logical addresses instead of MAC addresses?::MACs are bound to hardware: no logical hierarchy, hosts can't be replaced transparently. Logical addresses separate network position from the device.

IPv4 vs. IPv6 address length and space?::IPv4 32 bit, 2^32 ≈ 4.3 billion. IPv6 128 bit, 2^128 ≈ 3.4·10^38.

How does ARP work?::Broadcast request "who has IP x?" → every host compares → owner replies by unicast → sender caches IP → MAC.

NDP vs. ARP?::NDP (IPv6, part of ICMPv6) uses solicited-node multicast instead of broadcast, and also does router discovery, prefix info, DAD, redirects.

Solicited-node multicast address?::ff02::1:ff00:0/104 + last 24 bits of the unicast address (e.g. …7a5c:f408 → ff02::1:ff5c:f408).

Neighbor (ARP) cache?::Table of L3 protocol, L3 address, MAC, lifetime; speeds up resolution; lifetime set by OS, extended when used. arp -n / ip neigh.

## IPv4 addressing

Netmask?::1-bits mark the network part, 0-bits the host part of an address.

Network and broadcast address?::All host bits 0 = network address; all host bits 1 = broadcast. Neither is assignable → hosts = 2^h − 2.

Address classes by first byte?::A 0–127 (prefix 0), B 128–191 (10), C 192–223 (110), D 224–239 multicast (1110), E 240–255 reserved (1111).

Drawbacks of address classes?::Not adjustable, many addresses wasted (class C with 2 hosts wastes 253, class B with 256 wastes >64,000), only 128 class A nets, migration is hard.

CIDR?::Classless Inter-Domain Routing (1993): split at any bit, written address/prefix length (number of 1-bits in the mask).

Usable hosts for /24, /25, /26, /27, /28, /29, /30?::254, 126, 62, 30, 14, 6, 2.

How does a host decide between direct delivery and the router?::Own mask AND destination IP; equal to own subnet address → direct; otherwise → router.

151.175.31.100/28: network, first, last, broadcast?::151.175.31.96, .97, .110, .111.

151.175.31.100/23: network and broadcast?::151.175.30.0 and 151.175.31.255 (510 hosts).

Private IPv4 ranges?::10.0.0.0/8, 172.16.0.0/12 (172.16–172.31), 192.168.0.0/16. Never routed in the Internet.

Link-local prefixes?::IPv4 169.254.0.0/16, IPv6 fe80::/10.

## NAT and fragmentation

How does NAT work?::Router replaces private source IP:port with its public IP + own port, stores the mapping in the NAT table (ports are the key), rewrites replies back.

CGNAT?::Carrier-grade NAT: the ISP NATs its whole backbone, customers get no public IP.

MTU of Ethernet?::1,500 bytes (WLAN 2,312, PPPoE ≤ 1,492, ISDN 576, FDDI 4,352).

Fragmentation rules (IPv4)?::Routers or sender may fragment unless DF is set (then drop + ICMP 3/4); only the receiver reassembles; missing fragments after a few seconds → all discarded.

## IPv6

IPv6 improvements over IPv4?::Huge address space, several addresses per interface, SLAAC, easy renumbering, IPsec, fixed 40-byte header with extension headers, no checksum, no router fragmentation, better multicast/anycast and mobility.

IPv6 shortening rules?::Drop leading zeros in a block; replace one run of zero blocks by :: (only once, the longest run).

IPv6 address with port in a URL?::Brackets around the address, port outside: http://[2001:500:1::803f:235]:8080/

Structure of an IPv6 address?::Prefix (network) + interface identifier (auto from MAC via modified EUI-64, manual, or DHCPv6).

Privacy problem of EUI-64 and the fixes?::MAC in the address makes the host trackable. RFC 4941: changing interface IDs; RFC 7217: ID from a stable secret.

IPv6 address types by prefix?::fc00::/7 unique local · fe80::/10 link-local · ::1 loopback · :: unspecified · 2000::/3 global unicast · ff00::/8 multicast · anycast from unicast range.

IPv6 broadcast?::None. Use multicast: all nodes ff02::1, all routers ff02::2.

IPv4-mapped IPv6 address of 131.246.107.35?::::ffff:83f6:6b23 (prefix ::ffff:0:0/96).

NAT64 + DNS64?::DNS64 synthesizes an AAAA record embedding the IPv4 address; the NAT64 gateway translates between IPv6-only clients and IPv4 servers.

## Headers and ICMP

IHL = 5 means?::Header length 5 × 4 bytes = 20 bytes.

Max. IPv4 packet size and why?::65,535 bytes: Total length field is 16 bits.

TTL?::Max. number of hops; each router decrements, at 0 the packet is discarded (ICMP 11/0). IPv6: hop limit.

Protocol ID values?::1 ICMP, 6 TCP, 17 UDP.

Why must every router recompute the IPv4 checksum?::The TTL changes at every hop and the checksum covers the header.

What did IPv6 remove from the header?::IHL, fragmentation fields, checksum, options, padding. Fixed 40 bytes.

ICMP types 0, 3, 8, 11?::0 echo reply, 3 destination unreachable (code 3 port, code 4 fragmentation needed but DF), 8 echo request, 11 time exceeded (code 0 TTL).

How does traceroute work?::Send with TTL 1, 2, 3 …; each router where TTL hits 0 replies ICMP 11/0; the destination replies ICMP 3/3 (port unreachable).

## Autoconfiguration

Why was RARP replaced?::Routers don't forward RARP requests → a RARP server needed in every LAN. Replaced by DHCP.

DHCP basics?::DISCOVER → OFFER (IP, mask, router, DNS …) (→ REQUEST → ACK); addresses have a lease time; relay agent per subnet.

Link-local addresses?::Only valid on the local link, not routed; IPv4 random host ID + DAD via ARP; IPv6 from MAC; temporary until a real address exists.

SLAAC steps?::Tentative link-local address → DAD via NS (no NA = unique) → RS/RA to find the router → RA prefix + interface ID = global address.
