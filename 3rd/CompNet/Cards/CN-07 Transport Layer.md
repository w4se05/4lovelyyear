---
title: Transport Layer (flashcards)
aliases:
  - CN-07 cards
course: Computer Networks
type: cards
source: "[[CN 07 Transport Layer]]"
up: "[[00 CompNet Plan]]"
tags:
  - cn
  - cards
---

#flashcards/cn/07-transport

# CN-07 Transport Layer: TCP and UDP — Cards (WS25 script 08)

> [!info] How to use
> Answer from memory first; fill in TCP tables on paper. Check in [[CN 07 Transport Layer|CN 07]]. Plan: [[00 CompNet Plan]]

## Basics

Tasks of the transport layer?::End-to-end inter-process communication, addressing processes by ports, splitting application data into segments. Protocols TCP, UDP, QUIC.

Which IP weaknesses must the transport layer compensate?::Lost packets (also TTL expiry), wrong order, duplicates (IP is connectionless, best effort).

Desired properties of a transport protocol?::Multiplexing, reliable delivery, correct order, any data size, flow control (receiver), congestion control (network).

Port number size and ranges?::16 bit (0–65535). 0–1023 well-known, 1024–49151 registered, 49152–65535 ephemeral/private.

Ports: FTP, SSH, Telnet, SMTP, DNS, DHCP, HTTP, POP3, IMAP, HTTPS?::21, 22, 23, 25, 53, 67, 80, 110, 143, 443.

Socket?::Platform-independent standard interface between the OS's transport protocol implementation and applications; IP address + port. Stream (TCP) or datagram (UDP).

## TCP structure

Seq number?::Position of the segment's first byte in the data stream.

ACK number?::Sequence number of the next expected byte/segment (cumulative: everything before has arrived).

MTU vs. MSS?::MTU = max IP packet size (Ethernet 1500, PPPoE 1492). MSS = max TCP payload = MTU − 40 (IPv4 20 + TCP 20) → 1460.

TCP header length field?::Data offset: header length in 32-bit words, because options make the header variable.

Control bits used in the course?::ACK (ack number valid), SYN (synchronise sequence numbers, setup), FIN (no more payload, termination).

Receive window field?::Number of free bytes in the sender's receive buffer → flow control. 16 bit → max 65,535.

Pseudo-header?::Source/destination IP + protocol ID + length, not transmitted but included in the checksum. NAT must therefore recompute TCP/UDP checksums.

Protocol IDs of TCP and UDP?::TCP 6, UDP 17.

Header sizes?::TCP 20 B, UDP 8 B, IPv4 20 B, IPv6 40 B (without options).

## Connection handling

Three-way handshake?::SYN (Seq x) → SYN+ACK (Seq y, Ack x+1) → ACK (Seq x+1, Ack y+1). Random initial sequence numbers, no payload.

Which segments consume sequence numbers?::Payload bytes, SYN (1) and FIN (1). A pure ACK consumes none.

Termination?::FIN → ACK → FIN → ACK (each direction closed separately), Ack = Seq + 1 for each FIN, no payload.

Seq/ACK rule for data transfer?::Next Seq = last Seq + payload length; Ack = other side's Seq + its payload length.

TCP states of the client side?::CLOSED → SYN-SENT → ESTABLISHED → FIN-WAIT-1 → FIN-WAIT-2 → TIME-WAIT → CLOSED.

TCP states of the server side?::CLOSED → LISTEN → SYN-RECEIVED → ESTABLISHED → CLOSE-WAIT → LAST-ACK → CLOSED.

## Flow control

Stop-and-wait: idea and drawback?::Wait for the ACK after every segment, resend on timeout. Throughput far below line capacity. Example TFTP.

Sliding window?::Sender may send a window of segments before an ACK is needed; ACKs (cumulative) slide the window; timeout → resend from last unacknowledged.

Receive window 0?::The sender is blocked until the receiver announces free space again.

Silly window syndrome?::Receiver announces tiny free windows (e.g. 1 B), sender sends tiny segments → huge header overhead.

Silly window syndrome avoidance?::Announce free space only when 25 % of the receive buffer is free or a full MSS fits.

## Congestion control

Two reasons for congestion?::Receiver capacity (solved by flow control) and network capacity (congestion control).

Why two windows?::Receive window (from receiver) protects the receiver; congestion window (sender) protects the network. Send min of both.

Slow start?::cwnd starts at 1 MSS and doubles each successful round (exponential) until threshold, receive window or timeout. Initial threshold 64 kB.

Congestion avoidance?::Linear growth (+1 MSS per round) after the threshold is reached.

Reaction to a timeout (Tahoe)?::threshold := cwnd / 2; cwnd := 1 MSS; slow start again.

AIMD and why?::Additive increase, multiplicative decrease: a too-large window causes losses and retransmissions that worsen congestion; a too-small one only wastes bandwidth → leave congestion fast.

Fast retransmit?::After 3 duplicate ACKs resend the lost segment immediately (TCP Reno).

Fast recovery?::After 3 duplicate ACKs skip slow start: cwnd := threshold, then linear growth.

SACK?::Selective acknowledgement of non-continuous ranges in the window (RFC 2018), negotiated at setup, in TCP options → only missing segments resent.

Throughput with a fixed window?::Window / RTT. E.g. 65,535 B per 20 ms ≈ 26.2 Mbit/s → 2.6 % of 1 Gb/s.

## SYN flood, UDP, others

SYN flood?::Many SYNs, no final ACK → half-open connections fill the server's connection table → no new connections, memory exhausted. Counter: intelligent firewalls (SYN cookies).

UDP properties?::Connectionless, best effort, only addressing, low delay, multicast/broadcast, 8-byte header (src port, dst port, length, checksum), max 65,535 B.

TCP or UDP: file transfer, video call, chat, sensor reading, web page?::TCP, UDP, TCP, UDP, TCP.

Why do IoT applications use UDP?::Fewer resources for the implementation and the network; both are constrained.

TCP socket calls?::Client: socket, connect, send/recv, close. Server: socket, bind, listen, accept, send/recv, close.

UDP socket calls?::socket, (bind on server), sendto/recvfrom, close.

SCTP?::Connection-oriented, message-oriented, multiple streams per connection with own settings, SACK, mobility; WebRTC.

DCCP?::Connection-oriented, unreliable unicast with congestion control, for real-time apps.

QUIC?::Over UDP: fast setup, stream multiplexing without head-of-line blocking, integrated TLS, multipath; base of HTTP/3.

Head-of-line blocking?::In TCP one lost segment stalls the whole byte stream, so all objects behind it wait.
