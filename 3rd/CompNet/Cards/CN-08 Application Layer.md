---
title: Application Layer (flashcards)
aliases:
  - CN-08 cards
course: Computer Networks
type: cards
source: "[[CN 08 Application Layer]]"
up: "[[00 CompNet Plan]]"
tags:
  - cn
  - cards
---

#flashcards/cn/08-application

# CN-08 Application Layer: DNS, HTTP, E-Mail — Cards (WS25 script 09)

> [!info] How to use
> Answer from memory first. Check in [[CN 08 Application Layer|CN 08]]. Plan: [[00 CompNet Plan]]

## DNS

What does DNS do?::Resolves human-readable domain names into IP addresses using a hierarchical, distributed database (RFC 1034/1035).

Why does DNS use UDP (port 53)?::Less latency, no state, messages fit in one datagram (512 B), queries are idempotent so a timeout + retry suffices.

When does DNS use TCP?::For answers too large for UDP (zone transfers, large records).

FQDN?::Fully qualified domain name: all labels up to the root, ending with a period, e.g. teaching.dahahm.de.

Label rules?::Letters, digits, hyphen only; 1–63 characters; no leading/trailing hyphen; not all numeric.

How does a browser tell an IP from a name?::DNS labels may not be all numeric → all-numeric labels = IP address.

TLD?::Top-level domain, the level directly below the root (de, org, com, berlin).

Root name servers?::13 logical servers a–m.root-servers.net publishing the root zone (TLD name servers); many physical servers each, reached via anycast.

Resource record fields?::Name, Value, Type, Class, TTL.

RR types A, AAAA, NS, MX, CNAME, PTR, SOA?::IPv4 address, IPv6 address, zone's name server, domain's mail server, alias, reverse lookup (IP → name), zone management info.

Iterative vs. recursive resolution?::Recursive: the resolver returns the final answer. Iterative: each server returns a referral and the asker queries the next server itself (root → TLD → authoritative).

Very small TTL: good idea?::No: less caching → many more queries, more load on network and name servers.

DNSSEC?::Signatures for authenticity and integrity of DNS data: RRSIG, NSEC3, DS → chain of trust.

/etc/hosts?::Local name → IP table from before DNS; still overrides DNS results.

## Remote shells, HTTP

Telnet vs. SSH?::Telnet TCP 23, unencrypted. SSH TCP 22, encrypted secure channel (AES-128), port forwarding, OpenSSH.

HTTP is stateless: meaning?::Every message contains everything needed to understand it; the server keeps no session state; each request is independent. State via cookies.

HTTP ports?::80 (HTTP), 443 (HTTPS = HTTP over TLS).

HTTP methods?::GET, POST, PUT, DELETE, HEAD, TRACE, OPTIONS, CONNECT.

HTTP status classes?::1xx informational, 2xx success, 3xx redirection, 4xx client error, 5xx server error.

200, 301, 401, 403, 404, 500?::OK, moved permanently, unauthorised (needs authentication), forbidden (no privileges), not found, internal server error.

Virtual hosts?::One server/IP serves several domains, chosen by the Host header. Request by bare IP → default host → e.g. 404.

Steps to load a web page?::DNS lookup → TCP handshake (+TLS) → HTTP GET with Host header → response (status, header, body) → further objects.

HTTP/1.0, 1.1, 2, 3?::1.0 connection per request; 1.1 persistent connections, resume; 2 binary, HPACK, multiplexing, server push; 3 over QUIC.

## E-mail and more

MUA vs. MTA?::MUA = mail client; MTA = mail server transferring mail.

Parts of an e-mail?::Envelope, header, body (MIME for non-ASCII content).

SMTP, POP3, IMAP: purpose and ports?::SMTP sends (MUA→MTA, MTA→MTA), 25 (587 submission STARTTLS, 465 TLS). POP3 downloads, 110. IMAP retrieves and keeps mail on server, 143.

SMTP commands?::HELO, MAIL FROM, RCPT TO, DATA (end with a single "."), RSET, NOOP, QUIT.

SMTP reply classes?::2xx success, 4xx temporary failure, 5xx permanent failure.

How does an MTA find the recipient's mail server?::DNS MX record of the recipient's domain.

Spam, phishing, spoofing?::Bulk unsolicited mail; tricking into revealing data/paying; faking the sender identity.

SPF/DKIM/DMARC vs. S/MIME/PGP?::SPF/DKIM/DMARC check that an MTA may send for a domain (anti-spam/spoofing). S/MIME and PGP encrypt and sign the content end to end.

MQTT?::Publish-subscribe via a broker and topics, over TCP (MQTT-SN over UDP).

CoAP?::RESTful protocol for constrained devices, UDP 5683, binary, observe, blockwise; message types confirmable, non-confirmable, ACK, reset.

Protocols when booting and sending webmail?::DHCP/SLAAC, DNS, TCP, TLS, HTTP (GET/POST), IMAP, SMTP, UDP, IP, Ethernet/WLAN.
