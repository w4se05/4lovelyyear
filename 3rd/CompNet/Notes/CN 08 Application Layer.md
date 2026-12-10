---
title: 'Application Layer (role of application protocols, DNS: namespace, FQDN, label rules, root servers, zones, resource records, TTL caching, iterative/recursive resolution, dig, DNSSEC; Telnet and SSH; HTTP: stateless, methods, status codes, request/response, vhosts, HTTP/1.0–3; e-mail: MUA/MTA, SMTP, POP, IMAP, MIME, SPF/DKIM/DMARC, S/MIME/PGP; MQTT, Signal, CoAP; course summary and exam info)'
aliases:
  - CN 08
course: Computer Networks
code: CN 08
type: note
lecture: 9
source: WS2627/CompNet/WS25 reference/Lect/compnet-ws25-09.pdf + compnet-ws25-10.pdf (WS25 edition; WS26 scripts not out yet)
sheet: WS25 sheet 6, exercises 7–8 (ex. 1–6 → CN 07; official answers in WS25 exercise session 11)
status:
up: "[[00 CompNet Plan]]"
prev: "[[CN 07 Transport Layer]]"
next:
clueless: "[[CN 08 Application Layer - Clueless]]"
cards:
  - "[[CN-08 Application Layer]]"
tags:
  - cn
  - note
---

# CN 08 — Application Layer: DNS, HTTP, E-Mail

> [!nav] ↑ [[00 CompNet Plan|Plan]] · ← [[CN 07 Transport Layer|CN 07]] · 🐣 [[CN 08 Application Layer - Clueless|Clueless version]] · 🃏 [[CN-08 Application Layer|Cards CN-08]]

> [!warning] Source: WS25 edition
> Built from the **WS25 scripts 09 (Application Layer) and 10 (Summary)** and **WS25 sheet 6 ex. 7–8** with the **official answers from WS25 exercise session 11**. Check against the WS26 scripts when they appear.

> [!abstract] The big picture
> With TCP/UDP and **sockets**, any two processes can talk over the Internet. But to talk **usefully**, both sides need to agree on **what** they say: that's an **application layer protocol**. A few are almost essential helpers (**DHCP**, **DNS**, NTP); others carry what users actually do (**HTTP** for the web, **SMTP/IMAP/POP** for e-mail, **SSH** for remote shells, **MQTT/CoAP** for IoT).
> - **DNS** turns names into IP addresses using a **hierarchical, distributed** database (root → TLD → domain), with **caching** by **TTL**.
> - **HTTP** is **stateless** request/response over TCP (80/443); **status codes** tell what happened; versions 1.0 → 1.1 → 2 → 3 (QUIC).
> - **E-mail**: user agents (**MUA**) and transfer agents (**MTA**); **SMTP** sends, **POP/IMAP** retrieve.

> [!info] Exam focus
> - ==DNS==: why ==UDP== (4 reasons), FQDN, ==label rules== (which names are valid?), ==resource record== types (A, AAAA, NS, MX, CNAME, PTR, SOA), the ==resolution path== root → TLD → authoritative, TTL trade-off (sheet 6 ex. 7, mock Q1h).
> - ==What happens when you open a web page / send a webmail?== List the protocols per layer and their purpose (sheet 6 ex. 8, script summary). DHCP → DNS → TCP handshake → HTTP(S) → IMAP/SMTP.
> - ==HTTP== methods, status code classes and common codes (200, 301, 404, …), ==vhosts== (why the IP gives 404 and the name gives 200).
> - ==E-mail==: MUA/MTA, SMTP vs. POP vs. IMAP with ports, envelope/header/body.
> - Port numbers: DNS 53, SSH 22, Telnet 23, HTTP 80, HTTPS 443, SMTP 25 (587/465), POP3 110, IMAP 143, CoAP 5683.
> - Summary script ([[#8. Course summary (script 10) and exam information|§8]]): the exam's key-term list. ==Skip:== the root server table, the full `dig` output, SSH cipher list, MTA product names.

---

## 1. Why application layer protocols?

> [!definition] Application layer (layer 7 OSI / layer 4 TCP/IP)
> - Contains the protocols that **interact with applications** (web browser, e-mail client) and the **messages** of users and applications (HTML pages, e-mails) in the format of the protocol.
> - Messages can be **binary** or **human readable** (ASCII text, e.g. HTTP/1.1, SMTP).
> - **Devices:** none. **Protocols:** DNS, DHCP, NTP, Telnet, SSH, HTTP, SMTP, FTP, …

^def-application-layer-layer-7-osi-layer-4-tc

The socket interface is "everything you need" to build a network application, but **standardised** protocols let **different implementations** work together (any browser with any web server). Some auxiliary protocols like **DHCP** and **DNS** are almost essential for every host.

> [!question] How it's asked (script summary)
> "Do we need standardised application layer protocols?" → Technically no (sockets are enough for your own client and server), but in practice **yes**: interoperability between independent implementations, reuse of tested solutions, and common services (DNS, DHCP) every host relies on.

---

## 2. DNS: Domain Name System

> [!definition] DNS
> Protocol for **resolving** human-readable **domain names** into numeric **IP addresses** (RFC 1034, 1035; Paul Mockapetris). Like directory assistance: name → number.
> Based on a **hierarchical namespace**; the records are split up and **distributed** to name servers all over the Internet.

^def-dns

> [!definition] Why DNS uses UDP (port 53)
> - UDP introduces **less latency** (no handshake),
> - UDP requires **no state** on the server,
> - DNS messages are **small enough** to fit in **one datagram** (classic limit: **512 bytes** reply over UDP),
> - DNS queries are **idempotent** (asking twice does no harm) → a **timeout** in the application is enough: no answer → just ask again.
>
> For large answers (e.g. zone transfers, big DNSSEC answers) DNS falls back to **TCP**, also port 53.

^def-why-dns-uses-udp-port-53

> [!info] /etc/hosts
> Before DNS, name ↔ address mappings were kept in a local file, `/etc/hosts`. It still exists and **overrides** DNS results (e.g. `127.0.0.1 localhost`).

### 2.1 The domain namespace

> [!definition] Domain namespace, labels, FQDN
> - The namespace is a **tree**. Its nodes and leaves are **labels**; each **subtree** is a **domain**.
> - A complete domain name is the **concatenation of all labels on the path** to the root, read **right to left** (the further right, the **higher** in the tree).
> - The level directly below the root is the **top-level domain (TLD)**: `de`, `org`, `com`, `berlin`, …
> - Formally every label ends with a period, so a **Fully Qualified Domain Name (FQDN)** **ends with a period** (the empty root label): `teaching.dahahm.de.`, `www.riot-os.org.`. In daily use the last period is omitted.

^def-domain-namespace-labels-fqdn

> [!definition] Label rules
> - only **letters, digits** and the **hyphen** `-`,
> - length **1 to 63** characters,
> - must **not start or end with a hyphen**,
> - must **not be all numeric**.
> (Whole name: at most 253/255 characters, so every name fits into one minimal UDP packet.)

^def-label-rules

> [!tip] Why "not all numeric"
> That's how a browser tells `176.9.70.110` (all labels numeric → an **IP address**) from `teaching.dahahm.de` (a **name**). (Sheet 6 ex. 8.4.)

### 2.2 Zones, root servers, resource records

- The DNS objects of a domain are stored as **resource records (RRs)** in a **zone file** ("zone") on one or more **name servers** responsible (authoritative) for it.
- The **13 root name servers** `a.root-servers.net` … `m.root-servers.net` publish the **root zone** (~1,600 entries): the names and addresses of the name servers of all **TLDs**. Each "root server" is really **many physical servers** at locations all over the world, reached via **anycast** under the **same IP address**. Root server addresses rarely change and must be known by every resolver.

> [!definition] Resource record
> A **name/value binding** with five elements: **⟨Name, Value, Type, Class, TTL⟩** (class is almost always `IN` = Internet). Name servers may **cache** records for **TTL** seconds.

^def-resource-record

| Type | Meaning |
|---|---|
| **A** | **IPv4 address** of a host |
| **AAAA** | **IPv6 address** of a host |
| **NS** | the **name server** responsible for a zone |
| **MX** | the **mail server** responsible for a domain |
| **CNAME** | an **alias** (canonical name) for a host |
| **PTR** | the **domain name for an IP address** (reverse lookup) |
| **SOA** | start of authority: zone management info (admin e-mail, serial number, timers) |

### 2.3 How a name is resolved

> [!example]- Script example: `dig +trace +additional -t A www.frankfurt-university.de.`
> `-t A` asks for the IPv4 address, `+trace` shows every step down the hierarchy, `+additional` also prints the IP addresses (glue A/AAAA records) of delegated name servers.
> 1. The host's **local name server** (here 10.2.0.1) knows the **root servers** → list of 13 root NS.
> 2. Ask a root server (randomly **h.root-servers.net**) → it **delegates**: NS records for **`de.`** (6 servers, e.g. a.nic.de, f.nic.de) + their addresses.
> 3. Ask a `de.` server (**f.nic.de**) → delegation: NS for **`frankfurt-university.de.`** (deneb.dfn.de, medusa.fh-frankfurt.de).
> 4. Ask **deneb.dfn.de** (authoritative) → **A record**: `www.frankfurt-university.de. 86400 IN A 192.109.234.218`.
>
> **Four name servers** are consulted one after another. The numbers like `172800` and `86400` are the **TTLs** in seconds (2 days, 1 day).

> [!definition] Iterative vs. recursive resolution
> - **Recursive:** the client asks **one** resolver (e.g. its ISP's or 10.2.0.1) and gets back the **final answer**; the resolver does all the work.
> - **Iterative:** the asked server answers with a **referral** ("ask these servers next"), and the **asker** sends the next query itself, as in the `dig +trace` example (root → `de.` → domain).
> Typical: host → local resolver is **recursive**; resolver → root/TLD/authoritative servers is **iterative**.

^def-iterative-vs-recursive-resolution

> [!definition] DNSSEC
> Adds **authenticity and integrity** (not confidentiality) to DNS data with signatures:
> - **RRSIG**: digital signature of an RR set,
> - **NSEC3**: hashed "next secure" entry, proves a name **doesn't** exist,
> - **DS** (Delegation Signer): links a signed child zone to its parent → **chain of trust** that can be validated with a single public key (the root's).

^def-dnssec

> [!warning] TTL trade-off (sheet 6 ex. 7.3)
> **Long TTL** → changes (new IP) take hours or days to reach everyone. **Very short TTL** → entries are cached only briefly → **many more queries**, **more load** on the network and the name servers, and slower lookups. Choose short TTLs only temporarily (e.g. before a planned move).

---

## 3. Remote shells: Telnet and SSH

| | **Telnet** | **SSH** (Secure Shell) |
|---|---|---|
| Purpose | **remote access** to a host's command line | **secure channel** between two hosts over an **insecure network** |
| Spec / port | RFC 854, **TCP 23** | RFC 4250–4254, **TCP 22** |
| Security | **no encryption** by default (passwords in clear text) → replaced by SSH | **encrypted**; SSH-2 uses **AES-128** by default (also 3DES, Blowfish, Twofish, …) |
| Extras | character-oriented; predecessors **rsh**, **rlogin**; still used as a **debugging tool** (connect to any TCP port) | **port forwarding**: tunnel **any TCP connection** through SSH; Tatu Ylönen 1995, SSH-2 1996; implementation **OpenSSH** |

---

## 4. HTTP: Hypertext Transfer Protocol

> [!definition] HTTP
> - **Stateless** protocol for data transfer: every message contains **all information** needed to understand it; the server keeps **no state/session** for the client, and every request is an **independent transaction**.
> - Uses **TCP** port **80**, or **443** for **HTTPS** (HTTP over a secure TLS channel). HTTP needs a **reliable** transport → TCP (until HTTP/3).
> - Roy Fielding, Tim Berners-Lee and others at **CERN**, from 1989. RFC 1945, 2068, 7540, 9114, …
> - Together with **URL** (Uniform Resource Locator) and **HTML** (HyperText Markup Language) the basis of the **World Wide Web**.
> - Each message = **header** (encoding, language, browser, content type, …) + **body** (payload, e.g. the HTML source).

^def-http

> [!tip] State despite statelessness
> Applications that need state (log-in, shopping cart) put **cookies** in the HTTP header: the server gives the client an ID, the client sends it with every request.

### 4.1 Methods

| Method | Meaning |
|---|---|
| **GET** | **request** a resource |
| **POST** | **upload data** to the server so it creates a resource / processes it (forms, log-in) |
| **PUT** | upload a **new resource** (at a given URL) |
| **DELETE** | **delete** a resource |
| **HEAD** | request only the **header** of a resource, not the body |
| **TRACE** | server returns the request **as it received it** (troubleshooting) |
| **OPTIONS** | list of **supported methods** |
| **CONNECT** | set up an **SSL/TLS tunnel** through a **proxy** |

### 4.2 Status codes

| Class | Meaning |
|---|---|
| **1xx** | **Informational**: request received, continuing |
| **2xx** | **Success**: received, understood, accepted, processed |
| **3xx** | **Redirection**: the client must take further action |
| **4xx** | **Client error**: the request caused the error |
| **5xx** | **Server error**: a valid request failed on the server |

| Code | Meaning |
|---|---|
| **200** OK | processed, result in the response |
| 202 Accepted | accepted, executed later |
| 204 No Content | done, response intentionally empty |
| **301** Moved Permanently | old address no longer valid |
| 307 Temporary Redirect | moved, old address stays valid |
| 400 Bad Request | bad syntax |
| **401** Unauthorized | needs valid **authentication** |
| **403** Forbidden | client lacks **privileges** |
| **404** Not Found | resource not found |
| **500** Internal Server Error | unexpected server error |

### 4.3 What happens when you open `http://example.teaching.dahahm.de/index.html`

1. The browser resolves the **hostname** via **DNS** → IP address.
2. It opens a **TCP** connection to that IP, port **80** (three-way handshake; for HTTPS port 443 + TLS handshake).
3. It sends the request:
   ```http
   GET /index.html HTTP/1.1
   Host: example.teaching.dahahm.de
   User-Agent: Mozilla/5.0 …
   Accept: text/html,…
   Accept-Language: en-US,en;q=0.5
   Connection: keep-alive
   ```
4. The server answers with a **status line**, **header**, empty line, **body**:
   ```http
   HTTP/1.1 200 OK
   Server: nginx/1.18.0
   Content-Type: text/html
   Content-Length: 274

   <!doctype html> … <p>Happy networking!</p> …
   ```

> [!definition] Virtual hosts (vhosts)
> One web server usually serves **several domains** under the **same IP address**. It picks the right site from the **`Host:` header** of the request. Request by **IP** only → no (or a default) host name → possibly the default site or **404** (sheet 6 ex. 8.5).

^def-virtual-hosts-vhosts

### 4.4 HTTP versions

| Version | RFC | What's new |
|---|---|---|
| **HTTP/1.0** | 1945 | a **new TCP connection per request**, closed by the server after the reply |
| **HTTP/1.1** | 2616 | **persistent connections** by default (reused for several requests); **resume** interrupted transfers; `Host:` header (vhosts) |
| **HTTP/2** | 7540 (2015) | **binary** instead of text; **header compression** (HPACK, RFC 7541); **multiplexing** of requests over one connection; **server push** (send CSS/scripts the browser will need) |
| **HTTP/3** | 9114 (2022) | runs on **QUIC** (UDP) → no TCP head-of-line blocking, faster setup |

---

## 5. E-mail

> [!definition] E-mail architecture
> - **MUA** (Mail User Agent) = **mail client** (Thunderbird, Outlook, a webmail front end).
> - **MTA** (Message Transfer Agent) = **mail server** (Postfix, Exim, qmail, Exchange; historically Sendmail).
> - An e-mail consists of **envelope** (sender/recipients used by SMTP for delivery), **header** (From, To, Subject, Date, Received, …) and **body**.
> - Body: ASCII text or other content encoded with **MIME** (Multipurpose Internet Mail Extensions); plain ASCII is good practice.

^def-e-mail-architecture

| Protocol | Purpose | Port |
|---|---|---|
| **SMTP** (Simple Mail Transfer Protocol, RFC 5321) | **send** mail: MUA → MTA and **MTA → MTA** | TCP **25** (submission with STARTTLS **587**, implicit TLS **465**) |
| **POP3** (Post Office Protocol) | **retrieve** (download) mail, usually **deleting** it from the server | TCP **110** (POP3S 995) |
| **IMAP** (Internet Message Access Protocol) | **retrieve/manage** mail, a copy **stays on the server** (several devices) | TCP **143** (IMAPS 993) |

```mermaid
flowchart LR
  A[Sender MUA] -- SMTP --> B[Sender's MTA]
  B -- SMTP --> C[Recipient's MTA]
  C -- IMAP or POP3 --> D[Recipient MUA]
```
The sender's MTA finds the recipient's MTA with a **DNS MX** lookup of the recipient's domain.

> [!example]- SMTP session by hand (script)
> ```
> $ nc sea-02.cit.frankfurt-university.de 25
> 220 … Mail System             ← server ready
> HELO applecore                ← start session, identify client
> 250 …
> MAIL FROM: <sender@riot-os.org>
> 250 2.1.0 Ok
> RCPT TO: <receiver@fb2.fra-uas.de>
> 250 2.1.5 Ok
> DATA
> 354 End data with <CR><LF>.<CR><LF>
> From: … To: … Subject: Testmail    ← header
> Hello! And goodbye.                ← body
> .                                  ← a single dot ends the mail
> 250 2.0.0 Ok: queued as …
> QUIT
> 221 2.0.0 Bye
> ```
> Commands: **HELO**, **MAIL FROM**, **RCPT TO**, **DATA**, **RSET** (abort), **NOOP** (keep alive), **QUIT**. Replies: **2xx** success, **4xx** temporary failure (try later), **5xx** permanent failure. Encrypted: `openssl s_client -starttls smtp -connect <server>:587` or `-connect <server>:465`.

> [!info] Reading a mail header
> Every MTA on the way adds a **Received:** line **on top**, so you read the path **bottom-up**. Also: Return-path, Delivery-date, **DKIM-Signature**, Message-ID, MIME-Version, Content-Type.

### 5.1 Problems and security

| Threat | Meaning |
|---|---|
| **Spam** | bulk sending of unsolicited mail |
| **Phishing** | tricking the receiver into revealing sensitive data or paying money |
| **Spoofing** | faking the **sender's identity** (SMTP doesn't check `MAIL FROM`) |

| Countermeasure | What it does |
|---|---|
| **SASL** | framework for **user authentication** with SMTP |
| **SPF**, **DKIM**, **DMARC** | check whether an **MTA is allowed** to send for a domain / whether the mail was **signed** by the domain → fight spam, phishing, spoofing |
| **S/MIME**, **PGP** | **encrypt and sign** the e-mail **content** end to end |
| **TLS** (STARTTLS) | encrypts the **transport** between MUA/MTA hops |

---

## 6. More application protocols (IoT and messaging)

| Protocol | Key facts |
|---|---|
| **MQTT** (Message Queuing Telemetry Transport, OASIS) | **publish-subscribe**: clients **publish** messages on a **topic** to a **broker**; clients **subscribe** to topics; the broker forwards new messages to subscribers. Needs ordered, lossless, bidirectional transport → **TCP**. **MQTT-SN** (sensor networks) can run over **UDP** |
| **Signal Protocol** | **end-to-end encryption** for messaging (TextSecure, Perrin and Marlinspike 2013); used by WhatsApp, Facebook Messenger, Signal; **phone numbers** as identities |
| **CoAP** (Constrained Application Protocol, RFC 7252) | **RESTful** protocol for **constrained** devices; **UDP port 5683**; **binary**; blockwise transfer, **observe**; easy translation to/from **HTTP**. Message types: requests **confirmable** / **non-confirmable**; responses **acknowledgement** / **reset** |

---

## 7. Putting it all together: being online

> [!example]- Boot your PC, open webmail, log in, send a mail (sheet 6 ex. 8, official answer)
> | Step | Protocols |
> |---|---|
> | **Boot** | **DHCP** (over UDP, IPv4, Ethernet/WLAN) or **SLAAC** (IPv6) to get an IP address (+ gateway, DNS server); ARP/NDP for the gateway |
> | **Open https://webmail…** | **DNS** (over UDP) for the server's IP; **TCP** handshake; **TLS**; **HTTP** GET |
> | **Log in** | **HTTP POST**; the webmail server talks **IMAP** to the mail server (over TCP/IP) |
> | **Send a mail** | **HTTP POST** (maybe PUT) to the webmail; it hands the mail to the MTA with **SMTP**; MTAs deliver it with SMTP (MX lookup via DNS) |
>
> **Purposes:** DHCP = address autoconfiguration · HTTP = talk to the web server with the webmail front end · IMAP = retrieve/read mails · SMTP = send mail · UDP = transport for DHCP (and DNS) · TCP = reliable transport for the other application protocols · IP = address the web/mail server and find the path · Ethernet/WLAN = connect the computer to the local router/gateway.
> **Application layer protocols:** **DHCP, DNS, HTTP, IMAP, SMTP** (the official answer lists DHCP, HTTP, SMTP, IMAP).

---

## 8. Course summary (script 10) and exam information

> [!info] Exam (WS25 edition, check the WS26 rules when announced)
> - Written exam (WS25: 10 Feb 2026); aids: **one single-sided cheat sheet** and a **calculator**. **All necessary formulas, concrete numbers and some conversion tables are given** in the exam (see the back pages of [[CN Mock Exam]]: WKS sampling theorem, Hartley, Shannon-Hartley, latency, line codes, IP ranges, decimal-binary table, units).
> - Register via **Franca**; bring **photo ID and student card**; no extra time for late arrival.
> - Tasks are **similar to the exercise sheets** and look like the **mock exam**, but the lecturer warns: **"Expect different questions!"** You must be able to **explain** concepts in your own words, **select** a solution, **analyse** a given solution and find problems, and **explain** your answers.

> [!definition] "What does it mean to be online?" (summary storyline)
> Watching a video or a web page: **HTTP** over **TCP** over **IP**; IP datagrams are **routed** hop by hop; the last hop is **WLAN or Ethernet** to the local **gateway**. Streaming and gaming prefer **UDP** (low latency). E-mail is confidential **in transit** with **TLS**, and **end to end** only with **PGP/GPG** or **S/MIME**. Wireless: data as **radio waves**, medium access with **CSMA/CA**.

^def-what-does-it-mean-to-be-online-summary-s

**Key terms the summary lists (= the exam's scope):**
- **Basics:** host, client, server, peer · network service, protocol · transmission media · PAN/BAN, LAN, MAN, WAN · synchronous/asynchronous · unicast, broadcast, multicast, anycast · connection-oriented/connectionless · simplex, half-/full-duplex · topologies · bandwidth, throughput, goodput, latency · reference models, layers → [[CN 01 Basics]]
- **Physical layer:** analog/digital signals, quantisation, sampling, frequency, period, amplitude, phase, bandwidth, symbol rate, data rate, line encoding, baseline wander, clock recovery, modulation, coax, twisted pair, fibre → [[CN 02 Physical Layer]]
- **Data link layer:** Ethernet, WLAN, frames, bit/byte stuffing, MAC addresses, bridges, switches, forwarding, STP, ALOHA, CSMA/CA, MACA, TDMA, FDMA, CDMA, error detection/correction, Hamming distance, parity, CRC → [[CN 03 Data Link Framing and Switching]], [[CN 04 Data Link MAC and Error Control]]
- **Network layer:** ARP, NDP, IPv4/IPv6 headers, addresses, ranges, classes, network/subnet/host ID, private/ULA/link-local, NAT, fragmentation, MTU, ICMP, ping, traceroute, DHCP, SLAAC → [[CN 05 Network Layer IP]]; internetworking, routers, forwarding, routing, AS, intra-/inter-domain routing, routing algorithms and metrics, distance vector, link state → [[CN 06 Network Layer Routing]]
- **Transport layer:** end-to-end, multiplexing, well-known ports, reliability, order, flow and congestion control, TCP, UDP, QUIC, sockets, Seq/ACK numbers, handshake, transfer, termination, AIMD, slow start, congestion avoidance, sliding window, silly window syndrome, duplicate ACKs, fast retransmit, fast recovery, SYN flood → [[CN 07 Transport Layer]]
- **Application layer:** DNS, domain, resource record, zone, label, TTL, FQDN → this note

> [!tip] Calculation types the summary names
> bandwidth / throughput / latency · symbol rate ↔ data rate · Hamming distance · parity and CRC · IP subnetting and address ranges · MTU and fragmentation · sliding window and congestion window behaviour · routing metric computation (Dijkstra, Bellman-Ford). All in [[CN Formula Sheet]].

---

## ✍️ Practice (WS25 sheet 6 ex. 7–8 + script summary, answers hidden)

### Script summary questions

> [!question]- 1. Do we need (standardised) application layer protocols for networking applications?
> Not strictly (sockets suffice for your own client + server), but **standardised** protocols let **independent implementations interoperate**, reuse proven designs, and provide common services (DNS, DHCP) every host depends on.

> [!question]- 2. How do you decide between TCP and UDP for an application protocol?
> Needs **reliability, order, large transfers** → **TCP** (HTTP/1–2, SMTP, IMAP, SSH). Needs **low latency**, small **idempotent** request/response, **multicast/broadcast**, or very **constrained** devices, and can tolerate/handle loss → **UDP** (DNS, DHCP, NTP, VoIP, CoAP; QUIC builds reliability on top).

> [!question]- 3. What are important application layer protocols in the Internet?
> **DNS**, **DHCP**, NTP, **HTTP(S)**, **SMTP**, **IMAP**, **POP3**, **SSH**, Telnet, FTP; IoT: MQTT, CoAP.

> [!question]- 4. What is a fully qualified domain name?
> The **complete** domain name: all labels from the host up to the root, **ending with a period** for the root, e.g. `teaching.dahahm.de.`.

> [!question]- 5. What happens when you access a web page?
> DNS lookup of the host name (resolver → root → TLD → authoritative) → TCP handshake to port 80/443 (+ TLS) → HTTP `GET` with `Host:` header → server answers status line + header + body (HTML) → browser requests further objects (CSS, images, scripts), over the same persistent connection (HTTP/1.1) or multiplexed (HTTP/2/3).

> [!question]- 6. How are e-mails delivered from sender to receiver?
> Sender's **MUA** → (SMTP, submission port 587) → sender's **MTA** → DNS **MX** lookup of the recipient's domain → (SMTP, port 25) → recipient's **MTA** stores it in the mailbox → recipient's MUA fetches it with **IMAP** (copy stays) or **POP3** (download).

### Sheet 6 ex. 7–8 (official answers from WS25 exercise session 11)

> [!question]- Ex. 7.1: DNS uses UDP; there's no automatic recovery from packet loss. Is that a problem? How is it solved?
> No real problem: DNS queries are **idempotent**, they can be repeated without harm. The requesting process starts a **timer**; if it expires without an answer, it **simply asks again**.

> [!question]- Ex. 7.2: UDP packets may be limited to 576 bytes. What if a DNS name to look up is longer? Can it be sent in two packets?
> The problem doesn't occur: the standard requires DNS **names to be shorter than 256 bytes**, so every name fits into a single minimum-size packet. For other cases (large RR answers) DNS can use **TCP**.

> [!question]- Ex. 7.3: Would very small TTL values be a good idea, so IP changes propagate quickly?
> No (in general): the shorter the TTL, the shorter entries can be **cached** → **more requests**, **more load** on the network and name servers (and slower resolution for users).

> [!question]- Ex. 7.4: Which are valid domain names? mail.frankfurt-university.de. · www.frankfurt/university.de. · sea-01.cit.frankfurt-university.de. · university.berlin. · www1.frankfurt-university.de. · 1www.frankfurt-university.de. · www.frankfurt.-university.de. · myhost.local.domain.
> - mail.frankfurt-university.de. → **valid**
> - www.frankfurt/university.de. → **invalid**: `/` not allowed (only the hyphen as special character)
> - sea-01.cit.frankfurt-university.de. → **valid**
> - university.berlin. → **valid** (`berlin` is a real TLD)
> - www1.frankfurt-university.de. → **valid**
> - 1www.frankfurt-university.de. → **valid** (may start with a digit, just not be *all* digits)
> - www.frankfurt.-university.de. → **invalid**: the label `-university` **starts with a hyphen**
> - myhost.local.domain. → **valid** syntax, but **won't resolve** in the Internet (no such TLD)

> [!question]- Ex. 8.1–8.3: Boot, open https://webmail.frankfurt-university.de, log in, send a mail: which protocols, what purpose, which are application layer?
> See the table in [[#7. Putting it all together being online|§7]]. Boot: **DHCP** (UDP, IPv4, Ethernet/WLAN) or **SLAAC**. Webmail page: **HTTP** over TCP/IP (and DNS for the name, TLS for https). Log-in: **HTTP POST** + **IMAP**. Sending: **HTTP POST** (maybe PUT) + **SMTP**. Purposes: DHCP address autoconfig, HTTP web front end, IMAP read mail, SMTP send mail, UDP transport for DHCP, TCP reliable transport for the rest, IP addressing and path finding, Ethernet/WLAN connection to the gateway. Application layer: **DHCP, HTTP, SMTP, IMAP** (+ DNS).

> [!question]- Ex. 8.4: teaching.dahahm.de has A record 176.9.70.110. How does the browser know whether you typed a DNS name or an IP address?
> A DNS label may **not be all numeric**. `176.9.70.110` consists only of numeric labels → it must be an **IP address**; anything with a non-numeric label is a **name** and gets resolved.

> [!question]- Ex. 8.5: https://176.9.70.110/index.html gives 404, https://teaching.dahahm.de/index.html gives 200. Meaning? Why different?
> **200 OK** = request processed successfully, result in the response. **404 Not Found** = server couldn't find the resource. The web server hosts several **virtual hosts** on the same IP and chooses the site by the **`Host:` header**. With the bare IP there's no matching host name, so a **default configuration** is used (or none), which doesn't have that page.

> [!question]- Ex. 8.6: Name at least two protocols used for e-mail and the service each provides.
> **SMTP**: transfer between **MTAs** and **sending** from the MUA. **IMAP** and **POP**: **retrieve** mails from the server (IMAP keeps them on the server, POP downloads).

### Extra drills (exam style)

> [!question]- Drill A: Mock exam Q1(h): "Since the invention of DNS the use of IP addresses has become obsolete." True or wrong?
> **Wrong.** DNS only **maps** names **to** IP addresses; every packet is still addressed with IPs.

> [!question]- Drill B: Which RR type do you need for: (a) IPv6 address of www, (b) where to deliver mail for a domain, (c) an alias, (d) the name for 192.109.234.218?
> (a) **AAAA** · (b) **MX** · (c) **CNAME** · (d) **PTR** (reverse lookup).

> [!question]- Drill C: HTTP/1.0 vs. 1.1 vs. 2 vs. 3 in one line each.
> 1.0: new TCP connection per request · 1.1: persistent connections, resume, Host header · 2: binary, HPACK header compression, multiplexing, server push · 3: over QUIC/UDP.

> [!question]- Drill D: POP3 vs. IMAP: which one for reading mail on phone and laptop, and why?
> **IMAP**: mails **stay on the server** and are synced, so every device sees the same state. POP3 typically **downloads and deletes**.

## ✅ Can I…?
- [ ] explain what the application layer contains and why standardised protocols matter
- [ ] give **4 reasons** why DNS uses UDP, and when it uses TCP
- [ ] explain the DNS tree, TLD, zone, **FQDN** (trailing dot) and check names against the **label rules**
- [ ] list RR types (A, AAAA, NS, MX, CNAME, PTR, SOA) and the 5 RR fields
- [ ] describe a resolution root → TLD → authoritative; **iterative vs. recursive**; root servers + anycast
- [ ] explain the **TTL** trade-off and what DNSSEC adds
- [ ] compare **Telnet vs. SSH** (ports, encryption, port forwarding)
- [ ] explain **stateless** HTTP, cookies, methods, status code classes, common codes, **vhosts**
- [ ] describe the full sequence for loading a web page
- [ ] compare HTTP/1.0, 1.1, 2, 3
- [ ] explain **MUA/MTA**, envelope/header/body, **SMTP vs. POP vs. IMAP** with ports, an SMTP dialogue
- [ ] name spam/phishing/spoofing countermeasures (SPF, DKIM, DMARC, S/MIME, PGP, TLS)
- [ ] say what MQTT, CoAP and the Signal Protocol are
- [ ] list all protocols involved in "boot → webmail → send mail" with layer and purpose

## 🔗 Sources
Scripts: [compnet-ws25-09.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Lect/compnet-ws25-09.pdf) (Application Layer, WS25, 20 Jan 2026) and [compnet-ws25-10.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Lect/compnet-ws25-10.pdf) (Summary, 27 Jan 2026) · Sheet: [compnet-ws25-exercise-sheet-06.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Ex/compnet-ws25-exercise-sheet-06.pdf) ex. 7–8 · Official answers: [compnet-ws25-exercise-11.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/CompNet/WS25%20reference/Sessions/compnet-ws25-exercise-11.pdf) · Glossary: `WS25 reference/WS25 glossary.html` · Mock exam: [[CN Mock Exam]] · Previous: [[CN 07 Transport Layer]] · Ex. 1–6 → [[CN 07 Transport Layer]] · Cards: [[CN-08 Application Layer]] · Plan: [[00 CompNet Plan]]
