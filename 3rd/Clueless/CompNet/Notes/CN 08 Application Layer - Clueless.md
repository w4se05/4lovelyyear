---
title: Application Layer (explained from zero)
aliases:
  - CN 08 Clueless
course: Computer Networks
code: CN 08
type: clueless
companion-to: "[[CN 08 Application Layer]]"
assumes: CN 01–07, original and Clueless versions
up: "[[00 CompNet Plan]]"
prev: "[[CN 07 Transport Layer - Clueless]]"
next:
tags:
  - cn
  - clueless
---

# CN 08 — Application Layer: DNS, HTTP, E-Mail, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[CN 08 Application Layer]]
> **Assumes you know:** CN 01–07, especially CN 07 (ports, sockets, TCP vs. UDP, QUIC) and CN 05 (IP addresses, DHCP).
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first: caches, trees of names, requests and responses, encryption words, and the commands used in the examples.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[CN 07 Transport Layer - Clueless]] · This is the last CompNet companion.

---

## 0. New tools for this lecture

### 0.1 Requests, responses and "human-readable"
- Most application protocols work by **request and response**: the client asks ("give me this page"), the server answers ("here it is" or "not found").
- Messages can be **binary** (raw bits, compact, unreadable for people) or **human-readable** text in **ASCII** (the basic table of letters, digits and symbols, CN 01). HTTP/1.1 and SMTP are plain text: you could type them by hand ([[#5. E-mail|§5]] does).
- **CR LF** (*carriage return, line feed*) = the two invisible characters that end a line of text ("new line").

### 0.2 Caches and "idempotent"
- A **cache** is a stored copy kept for a while, so you don't have to ask again: like noting a friend's phone number instead of calling directory assistance every time.
- **TTL** (*time to live*) here = how many **seconds** a copy may be kept before it must be fetched fresh. (It's a different TTL from the hop counter in the IP header, CN 05.)
- **Idempotent** = asking twice does no harm: the result is the same as asking once. "What's the time in Tokyo?" is idempotent; "transfer 50 €" is not.

### 0.3 Names as a tree
- Domain names form a **tree** (CN 03 [[#0.4 Security words|§0.4]]), like a family tree drawn upside down: the **root** at the top, then `de`, `com`, `org`…, then names inside those.
- A name is read **right to left**, from general to specific: in `www.frankfurt-university.de`, `de` is the top, `frankfurt-university` is inside `de`, and `www` is inside that.

### 0.4 Security words
- **Encryption** scrambles data so only the intended reader can unscramble it. **TLS** (*Transport Layer Security*) encrypts a connection; **HTTPS** = HTTP over TLS (CN 07 [[#0.5 Web words|§0.5]]).
- A **digital signature** proves who wrote something and that it wasn't changed; it uses a **public key** (which anyone may know, to check signatures) and a **private key** (a secret, to make them) (CN 05, practice 8.1).
- A **hash** is a short fingerprint computed from data (CN 05, practice 8.1).
- A **tunnel** carries one kind of connection hidden inside another.
- A **proxy** is a middleman server that passes requests on, on a client's behalf.

### 0.5 Web words
- **URL** (*Uniform Resource Locator*): a web address, like `https://example.org/index.html`: the protocol, the server's name, the path to the file.
- **HTML** (*HyperText Markup Language*): the text format of web pages. **CSS** describes their look; **scripts** add behaviour.
- **The World Wide Web**: all the web pages linked together, built on HTTP + URL + HTML.
- **Browser**: the program that fetches and shows web pages (the client).
- **Shell / command line / terminal**: a text window where you type commands instead of clicking.

### 0.6 The commands in the examples

| Command | What it does |
|---|---|
| `dig` | asks DNS questions and prints the answers. `+trace` shows every step down the tree |
| `nc` (netcat) | opens a raw TCP connection, so you can type a protocol's commands by hand |
| `openssl s_client` | the same, but with TLS encryption |

---

## The opening boxes, decoded
- **The source warning:** like CN 06–07, this is built from **last year's** scripts 09 (application layer) and 10 (summary) and sheet 6 ex. 7–8, with last year's **official answers** (exercise session 11). Check it against this year's scripts when they appear.
- **Big picture:**
  - With TCP/UDP and sockets (CN 07), any two programs can exchange bytes. But to say something **useful**, both sides must agree on **what** they say and in what format: that's an **application layer protocol**.
  - A few are **helpers** that almost every computer needs: **DHCP** (getting an address, CN 05), **DNS** (names → addresses), NTP (setting the clock).
  - Others carry what users actually do: **HTTP** (the web), **SMTP/IMAP/POP** (e-mail), **SSH** (remote command lines), **MQTT/CoAP** (the Internet of Things).
  - **DNS** turns names into IP addresses, using a **hierarchical** (tree-shaped), **distributed** (spread over many servers) database, with **caching** controlled by the **TTL** ([[#2. DNS the Domain Name System|§2]]).
  - **HTTP** is a **stateless** request/response protocol over TCP (ports 80/443); **status codes** say what happened; it evolved from version 1.0 to 1.1, 2 and 3 ([[#4. HTTP the Hypertext Transfer Protocol|§4]]).
  - **E-mail:** user agents (**MUA**) and transfer agents (**MTA**); **SMTP** sends, **POP/IMAP** fetch ([[#5. E-mail|§5]]).
- **Exam focus:**
  - **DNS** ([[#2. DNS the Domain Name System|§2]]): the four reasons for UDP; FQDNs; the **label rules** (which names are valid); the record types A, AAAA, NS, MX, CNAME, PTR, SOA; the resolution path root → TLD → authoritative; the TTL trade-off;
  - **what happens when you open a web page or send webmail**: every protocol, per layer, with its purpose ([[#7. Putting it all together being online, decoded|§7]]);
  - **HTTP**: methods, status-code classes, common codes (200, 301, 404, …), **vhosts** (why the bare IP gives 404 while the name gives 200) ([[#4. HTTP the Hypertext Transfer Protocol|§4]]);
  - **e-mail**: MUA/MTA; SMTP vs. POP vs. IMAP with their ports; envelope, header, body ([[#5. E-mail|§5]]);
  - the port numbers: DNS 53, SSH 22, Telnet 23, HTTP 80, HTTPS 443, SMTP 25 (and 587/465), POP3 110, IMAP 143, CoAP 5683;
  - the summary script's key-term list ([[#8. Course summary (script 10) and exam information|§8]]) = the exam's scope.
  - **Skip:** the table of root servers, the full `dig` output, the list of SSH ciphers, the names of mail-server products.

---

## 1. Why application layer protocols?

**The definition, decoded:**
- The application layer (layer 7 in OSI, layer 4 in the TCP/IP model; CN 01) holds the protocols that **work with applications** (a browser, an e-mail program), and the **messages** themselves (web pages, e-mails) in each protocol's format.
- Messages may be **binary** or **human-readable** ([[#0.1 Requests, responses and "human-readable"|§0.1]]).
- **Devices:** none of its own. **Protocols:** DNS, DHCP, NTP, Telnet, SSH, HTTP, SMTP, FTP, …

**Why standardise?**
- Sockets are technically "all you need" to build a network program.
- But **standard** protocols let **different implementations work together**: any browser with any web server, any mail program with any mail server.
- Some helpers, like DHCP and DNS, are needed by practically every computer.
- **The summary question** "Do we need standardised application protocols?": technically **no** (sockets are enough for your own client and server), but in practice **yes**: interoperability between independent programs, reuse of tested solutions, and shared services (DNS, DHCP) that every computer relies on.

---

## 2. DNS: the Domain Name System

**The definition, decoded:**
- **DNS** translates human-friendly **domain names** (`www.frankfurt-university.de`) into the numeric **IP addresses** that packets need (RFC 1034 and 1035, by Paul Mockapetris). Like directory assistance: name in, number out.
- It's built on a **hierarchical namespace** ([[#0.3 Names as a tree|§0.3]]), and the records are **spread over name servers** all over the Internet: no single server knows everything.

**Why DNS uses UDP (port 53): the four reasons, decoded:**
1. **Less delay**: no handshake before the question ([[CN 07 Transport Layer#4.1 Three-way handshake|CN 07 §4.1]]).
2. **No state** on the server: it doesn't have to keep a connection per client, so one server can answer huge numbers of clients.
3. DNS messages are **small**: they fit into **one datagram** (the classic limit is a 512-byte reply over UDP).
4. DNS questions are **idempotent** ([[#0.2 Caches and "idempotent"|§0.2]]): asking twice does no harm. So the program simply sets a **timer**; no answer in time → it just asks again. No need for TCP's resending.
- For **large** answers (whole-zone copies, big DNSSEC answers, [[#2.3 How a name is resolved, decoded|§2.3]]), DNS switches to **TCP**, also on port 53.

**The `/etc/hosts` box, decoded:** before DNS existed, every computer kept a local file listing name ↔ address pairs, `/etc/hosts`. It still exists, and its entries **win over** DNS. Example: `127.0.0.1 localhost` ([[CN 05 Network Layer IP#4.3 Address classes (historic)|CN 05 §4.3]]).

### 2.1 The domain namespace, decoded
- The namespace is a **tree** ([[#0.3 Names as a tree|§0.3]]). Its nodes are **labels** (the parts between the dots); each branch, with everything below it, is a **domain**.
- A full domain name = all the labels on the path up to the root, joined with dots, written **right to left** (further right = **higher** in the tree).
- The level directly below the root is the **top-level domain (TLD)**: `de`, `org`, `com`, `berlin`, …
- **FQDN** (*fully qualified domain name*): the complete name, **ending with a dot**. Formally every label ends with a dot, and the root's label is empty, so a full name ends in "." : `teaching.dahahm.de.`, `www.riot-os.org.`. In daily use, that last dot is left out.

**The label rules, decoded.** Each label:
- may contain only **letters, digits** and the **hyphen** `-`;
- is **1 to 63** characters long;
- may **not start or end with a hyphen**;
- may **not consist only of digits**.
- A whole name is at most 253 characters (255 bytes in the stored format), so every name fits into one minimal UDP packet.

**Why "not all digits", decoded:** that's how a browser tells `176.9.70.110` (every label is a number → it's an **IP address**) from `teaching.dahahm.de` (a **name**) (sheet 6 ex. 8.4).

### 2.2 Zones, root servers, resource records, decoded
- A domain's DNS data is stored as **resource records (RRs)** in a **zone file** (a "zone") on one or more name servers that are **authoritative** (officially responsible) for it.
- **The 13 root name servers**, `a.root-servers.net` to `m.root-servers.net`, publish the **root zone** (about 1600 entries): the names and addresses of the name servers of every TLD.
  - Each "root server" is really **many machines** all over the world, sharing **one IP address** through **anycast** (CN 01, [[CN 05 Network Layer IP#5.4 IPv6 address types (RFC 4291)|CN 05 §5.4]]: the nearest copy answers).
  - Their addresses rarely change, and every resolver must know them in advance.

**A resource record, decoded.** It's one **name/value binding** with five parts: ⟨**Name, Value, Type, Class, TTL**⟩.
- **Class** is almost always `IN` = Internet.
- **TTL**: name servers may **cache** the record for that many seconds ([[#0.2 Caches and "idempotent"|§0.2]]).

**The record types:**

| Type | In plain words | Example |
|---|---|---|
| **A** | the **IPv4 address** of a host | www → 192.109.234.218 |
| **AAAA** | the **IPv6 address** of a host | ("quad A": four times as long as an A) |
| **NS** | which **name server** is responsible for a zone | `de.` → a.nic.de |
| **MX** | which **mail server** receives mail for a domain (*mail exchanger*) | where to deliver mail for `@fra-uas.de` |
| **CNAME** | an **alias**: "this name is just another name for that one" (*canonical name*) | `www` → `server7` |
| **PTR** | the **name for an IP address**: the reverse direction (*pointer*) | 192.109.234.218 → www.frankfurt-university.de |
| **SOA** | **start of authority**: the zone's management details (the admin's e-mail, a serial number for versions, timers) | |

### 2.3 How a name is resolved, decoded

**The `dig` example, decoded.** The command `dig +trace +additional -t A www.frankfurt-university.de.` asks for the IPv4 address (`-t A`), shows every step down the tree (`+trace`), and also prints the addresses of the servers being referred to (`+additional`).
1. The computer's **local name server** (here 10.2.0.1) knows the **root servers**: the list of 13.
2. A root server (here, by chance, **h.root-servers.net**) doesn't know the answer, but **delegates** (refers onwards): "ask one of the servers for `de.`" (6 of them, e.g. a.nic.de, f.nic.de), with their addresses.
3. A `de.` server (**f.nic.de**) delegates again: "ask the servers for `frankfurt-university.de.`" (deneb.dfn.de, medusa.fh-frankfurt.de).
4. **deneb.dfn.de** is **authoritative** and answers with the **A record**: `www.frankfurt-university.de. 86400 IN A 192.109.234.218`. Read it as: name, TTL (86 400 s = 1 day), class Internet, type A, value (the address).
- **Four** name servers were asked, one after another. Numbers like `172800` and `86400` are TTLs in seconds (2 days, 1 day).

**Iterative vs. recursive resolution, decoded:**
- **Recursive:** the client asks **one** resolver and gets back the **final answer**; the resolver does all the work. Like asking a librarian, who comes back with the book.
- **Iterative:** the asked server only answers with a **referral** ("ask these servers next"), and the **asker** sends the next question itself, as in the `dig +trace` example. Like being told "try shelf 4", then "try the third row", and fetching it yourself.
- **Typically:** your computer → the local resolver is **recursive**; the resolver → root, TLD and authoritative servers is **iterative**.

```mermaid
flowchart LR
    H["Your computer"] -- "1. recursive question" --> R["Local resolver"]
    R -- "2. iterative question" --> Root["Root server"]
    Root -. "ask the de. servers" .-> R
    R -- "3." --> DE["de. server"]
    DE -. "ask deneb.dfn.de" .-> R
    R -- "4." --> A["Authoritative server"]
    A -. "A record" .-> R
    R -. "final answer" .-> H
```

**DNSSEC, decoded.** It adds **authenticity and integrity** to DNS (the answer really comes from the right zone, unchanged), but **not confidentiality** (the answers aren't secret). It uses signatures ([[#0.4 Security words|§0.4]]):
- **RRSIG**: the digital signature over a set of records;
- **NSEC3**: a hashed "next existing name" entry, which proves that a name does **not** exist (so an attacker can't fake "no such name");
- **DS** (*Delegation Signer*): links a signed child zone to its parent. This builds a **chain of trust**, where each parent vouches for its child, all the way up to the root. So one single public key, the root's, is enough to check everything.

**The TTL trade-off, decoded** (sheet 6 ex. 7.3):
- **long TTL** → a change (e.g. a new IP address) takes hours or days to reach everyone, because old copies stay cached;
- **very short TTL** → copies expire quickly → **many more questions**, **more load** on the network and the name servers, and slower lookups for users;
- so use short TTLs only **temporarily**, e.g. shortly before a planned move to a new address.

---

## 3. Remote command lines: Telnet and SSH, decoded
Both give you a **command line** ([[#0.5 Web words|§0.5]]) on another computer, over the network.

| | **Telnet** | **SSH** (*Secure Shell*) |
|---|---|---|
| Purpose | **remote access** to another computer's command line | a **secure channel** between two computers over an **insecure network** |
| Standard and port | RFC 854, **TCP 23** | RFC 4250–4254, **TCP 22** |
| Security | **no encryption** by default: even passwords travel as readable text. Therefore replaced by SSH | **encrypted**. SSH-2 uses **AES-128** by default (a standard encryption method; others include 3DES, Blowfish, Twofish) |
| Extras | works character by character; its predecessors were **rsh** and **rlogin**; still handy for **debugging**: you can connect to any TCP port and type by hand | **port forwarding**: carry **any TCP connection** through the encrypted SSH connection (a tunnel, [[#0.4 Security words\|§0.4]]). Invented by Tatu Ylönen in 1995, version SSH-2 from 1996; the common implementation is **OpenSSH** |

---

## 4. HTTP: the Hypertext Transfer Protocol

**The definition, decoded:**
- HTTP is **stateless**: every message contains **everything** needed to understand it. The server **remembers nothing** about the client between requests; every request is an **independent transaction**. Like a shop assistant with no memory: every time you walk up, you must say everything again.
- It uses **TCP** port **80**, or **443** for **HTTPS** (HTTP inside TLS, [[#0.4 Security words|§0.4]]). HTTP needs **reliable** transport, hence TCP (until HTTP/3, [[#4.4 HTTP versions, decoded|§4.4]]).
- It was created from 1989 at **CERN** (the European physics laboratory) by Roy Fielding, Tim Berners-Lee and others (RFC 1945, 2068, 7540, 9114, …).
- Together with **URL** and **HTML** ([[#0.5 Web words|§0.5]]), it's the basis of the **World Wide Web**.
- Each message = a **header** (the encoding, language, browser, type of content, …) + a **body** (the payload, e.g. a page's HTML).

**State despite statelessness, decoded:** applications that need memory (being logged in, a shopping basket) use **cookies**. The server gives the client an ID number in the header, and the client sends that ID back with every request, so the server can look up "who is this again?". Like a cloakroom ticket.

### 4.1 Methods, decoded

| Method | Meaning |
|---|---|
| **GET** | **fetch** a resource (a page, a picture) |
| **POST** | **send data** to the server to process or store (a form, a log-in) |
| **PUT** | upload a **new resource**, to a given URL |
| **DELETE** | **delete** a resource |
| **HEAD** | fetch only the **header** of a resource, not its body (e.g. to check its size or date) |
| **TRACE** | the server sends the request back **exactly as it received it** (for troubleshooting) |
| **OPTIONS** | list the methods the server **supports** |
| **CONNECT** | set up an **encrypted tunnel** through a **proxy** ([[#0.4 Security words\|§0.4]]) |

### 4.2 Status codes, decoded
Every answer starts with a three-digit code. The **first digit** gives the class:

| Class | Meaning |
|---|---|
| **1xx** | **information**: request received, still working on it |
| **2xx** | **success**: received, understood, accepted, done |
| **3xx** | **redirection**: the client must do something more (e.g. go to another address) |
| **4xx** | **client error**: the request itself was the problem |
| **5xx** | **server error**: a valid request failed on the server's side |

**The common codes:**
- **200 OK**: done; the result is in the response;
- 202 Accepted: accepted, will be carried out later;
- 204 No Content: done, and the response is deliberately empty;
- **301 Moved Permanently**: the old address is no longer valid (use the new one from now on);
- 307 Temporary Redirect: moved for now; the old address stays valid;
- 400 Bad Request: the request's syntax is wrong;
- **401 Unauthorized**: valid **authentication** is needed (log in first);
- **403 Forbidden**: you're identified, but lack the **privileges**;
- **404 Not Found**: no such resource;
- **500 Internal Server Error**: something unexpected broke on the server.

### 4.3 Opening `http://example.teaching.dahahm.de/index.html`, decoded
1. The browser looks up the **host name** with **DNS** → the IP address ([[#2.3 How a name is resolved, decoded|§2.3]]).
2. It opens a **TCP** connection to that IP address, port **80**: the three-way handshake ([[CN 07 Transport Layer#4.1 Three-way handshake|CN 07 §4.1]]). For HTTPS: port 443, plus a TLS handshake to set up the encryption.
3. It sends the **request**, line by line:
   - `GET /index.html HTTP/1.1`: the method, the path of the file, and the HTTP version;
   - `Host: example.teaching.dahahm.de`: which website on that server is meant (see vhosts, below);
   - `User-Agent: Mozilla/5.0 …`: which browser is asking;
   - `Accept: text/html,…`: which kinds of content it understands;
   - `Accept-Language: en-US,en;q=0.5`: preferred languages. `q=0.5` gives general English a lower preference weight than US English;
   - `Connection: keep-alive`: please keep the TCP connection open for further requests.
4. The server sends the **response**:
   - the **status line** `HTTP/1.1 200 OK`;
   - the **header**: `Server: nginx/1.18.0` (the server software), `Content-Type: text/html` (an HTML page follows), `Content-Length: 274` (274 bytes of body);
   - an **empty line** (it separates the header from the body);
   - the **body**: the page's HTML, ending with "Happy networking!".

**Virtual hosts (vhosts), decoded:**
- One web server usually serves **several websites** under the **same IP address**.
- It picks the right site from the request's **`Host:` header**. Like one building housing several companies: the receptionist sends you on by the company name you give.
- If you ask by **IP address** only, there's no matching name, so you get a default site, or **404** (sheet 6 ex. 8.5).

### 4.4 HTTP versions, decoded

| Version | Defined in | What's new |
|---|---|---|
| **HTTP/1.0** | RFC 1945 | a **new TCP connection for every request**, closed by the server after its answer |
| **HTTP/1.1** | RFC 2616 | **persistent connections**: one connection reused for many requests; **resuming** interrupted downloads; the `Host:` header (making vhosts possible) |
| **HTTP/2** | RFC 7540 (2015) | **binary** instead of text; **header compression** (HPACK, RFC 7541: repeated headers are sent in shorthand); **multiplexing**: many requests at once over one connection; **server push**: the server sends files (styles, scripts) it knows the browser will need, before being asked |
| **HTTP/3** | RFC 9114 (2022) | runs on **QUIC** over UDP ([[CN 07 Transport Layer#10. Other transport protocols\|CN 07 §10]]) → no TCP head-of-line blocking, and a faster setup |

---

## 5. E-mail

**The architecture, decoded:**
- **MUA** (*Mail User Agent*) = the **mail program** you use: Thunderbird, Outlook, or a webmail page.
- **MTA** (*Message Transfer Agent*) = a **mail server** that passes mail on: Postfix, Exim, qmail, Exchange; historically Sendmail.
- An e-mail has three parts, like a letter:
  - the **envelope**: the sender and recipients used by SMTP for delivery (what's written on the outside of the envelope);
  - the **header**: From, To, Subject, Date, Received, … (the letterhead and date line);
  - the **body**: the actual message.
- The body is ASCII text ([[#0.1 Requests, responses and "human-readable"|§0.1]]), or other content (pictures, attachments, other alphabets) encoded with **MIME** (*Multipurpose Internet Mail Extensions*). Plain ASCII is good practice.

**The three protocols, decoded:**

| Protocol | Job | Port |
|---|---|---|
| **SMTP** (*Simple Mail Transfer Protocol*, RFC 5321) | **send**: from the MUA to an MTA, and **from MTA to MTA** | TCP **25**; for handing in mail from your own program: 587 (upgraded to encryption with STARTTLS) or 465 (encrypted from the start) |
| **POP3** (*Post Office Protocol*) | **fetch** mail, usually **deleting** it from the server afterwards | TCP **110** (encrypted: POP3S, 995) |
| **IMAP** (*Internet Message Access Protocol*) | **read and manage** mail, which **stays on the server**, so several devices see the same mailbox | TCP **143** (encrypted: IMAPS, 993) |

**The path of a mail** (the original's diagram): sender's MUA → (SMTP) → sender's MTA → (SMTP) → recipient's MTA → (IMAP or POP3) → recipient's MUA.
- The sender's MTA finds the recipient's MTA by asking DNS for the **MX record** ([[#2.2 Zones, root servers, resource records, decoded|§2.2]]) of the recipient's domain: for `@fra-uas.de`, "which mail server takes mail for fra-uas.de?".

**The SMTP session typed by hand, decoded:**
- `nc sea-02.cit.frankfurt-university.de 25` opens a plain TCP connection to the mail server, port 25 ([[#0.6 The commands in the examples|§0.6]]).
- `220 …`: the server is ready.
- `HELO applecore`: "hello, I'm applecore" (the client's name) → `250`: OK.
- `MAIL FROM: <sender@riot-os.org>`: the envelope's sender → `250 … Ok`.
- `RCPT TO: <receiver@fb2.fra-uas.de>`: the envelope's recipient → `250 … Ok`.
- `DATA` → `354`: "go ahead; end with a line containing only a dot" (CR LF, ".", CR LF; [[#0.1 Requests, responses and "human-readable"|§0.1]]).
- Then the header lines (From, To, Subject) and the body ("Hello! And goodbye.").
- A line with a single **"."** ends the mail → `250 … queued`: accepted for delivery.
- `QUIT` → `221 Bye`.
- **The commands:** HELO, MAIL FROM, RCPT TO, DATA, **RSET** (abort this mail), **NOOP** (do nothing, just keep the connection alive), QUIT.
- **The replies:** **2xx** success; **4xx** a temporary failure (try again later); **5xx** a permanent failure. The extra numbers after some codes (like `2.1.0` or `2.0.0`) are more detailed status codes; the first digit means the same thing.
- **Encrypted:** `openssl s_client -starttls smtp -connect <server>:587` (start plain, then upgrade with **STARTTLS**), or `-connect <server>:465` (encrypted from the first byte).

**Reading a mail header, decoded:** every MTA on the way adds a **Received:** line **at the top**, so the route is read **from the bottom up**. Other header fields: Return-path, Delivery-date, **DKIM-Signature** ([[#5.1 Problems and security, decoded|§5.1]]), Message-ID, MIME-Version, Content-Type.

### 5.1 Problems and security, decoded
**The threats:**
- **spam**: unwanted mail sent in bulk;
- **phishing**: tricking the recipient into revealing sensitive data (passwords, bank details) or paying money;
- **spoofing**: faking the **sender**. SMTP doesn't check `MAIL FROM`, so anyone can claim to be anyone.

**The countermeasures:**
- **SASL** (*Simple Authentication and Security Layer*): a framework for **logging in** to an SMTP server, so only real users can send through it;
- **SPF**, **DKIM** and **DMARC** check whether a mail really comes from where it claims:
  - **SPF** (*Sender Policy Framework*): the domain publishes in DNS which servers may send mail in its name;
  - **DKIM** (*DomainKeys Identified Mail*): the sending domain **signs** each mail ([[#0.4 Security words|§0.4]]); the public key for checking is in DNS;
  - **DMARC**: the domain's policy for what receivers should do when SPF or DKIM fail (reject, quarantine, report);
  - together they fight spam, phishing and spoofing;
- **S/MIME** and **PGP**: **encrypt and sign the content** itself, **end to end**: only the recipient can read it, even if a server on the way is compromised;
- **TLS** (STARTTLS): encrypts only the **transport** of each hop; on the servers themselves, the mail is readable.

---

## 6. More application protocols (IoT and messaging), decoded
- **MQTT** (*Message Queuing Telemetry Transport*, standardised by OASIS):
  - **publish-subscribe**: devices **publish** messages on a **topic** (like `house/livingroom/temperature`) to a central **broker**; other devices **subscribe** to topics; the broker forwards every new message to the subscribers. Like a newsletter service: writers send articles to the editor, readers subscribe to sections;
  - it needs ordered, lossless, two-way transport → **TCP**. **MQTT-SN** (for sensor networks) can run over **UDP**.
- **The Signal Protocol**:
  - **end-to-end encryption** for chat messages: only the two phones can read them, not even the servers in between (TextSecure, by Perrin and Marlinspike, 2013);
  - used by WhatsApp, Facebook Messenger and Signal; **phone numbers** serve as the identities.
- **CoAP** (*Constrained Application Protocol*, RFC 7252):
  - like a tiny HTTP for **constrained** devices (very little memory, power and bandwidth);
  - **RESTful** = it works like the web: resources with addresses, fetched and changed with methods like GET and PUT;
  - runs over **UDP, port 5683**, in **binary** ([[#0.1 Requests, responses and "human-readable"|§0.1]]);
  - **blockwise transfer** (big data sent in blocks); **observe** (subscribe to changes of a resource); easy to translate to and from HTTP;
  - requests are **confirmable** (must be acknowledged; resent if not) or **non-confirmable**; responses are an **acknowledgement** or a **reset** ("I can't handle that message").

---

## 7. Putting it all together: being online, decoded
**Sheet 6 ex. 8: boot your PC, open webmail, log in, send a mail** (the official answer):
1. **Boot:** **DHCP** (over UDP, IPv4, Ethernet or Wi-Fi) or **SLAAC** (IPv6) gets an IP address, plus the gateway and the DNS server ([[CN 05 Network Layer IP#8. Address autoconfiguration|CN 05 §8]]). ARP or NDP finds the gateway's MAC ([[CN 05 Network Layer IP#3. Address resolution ARP and NDP|CN 05 §3]]).
2. **Open https://webmail…:** **DNS** (over UDP) for the server's IP; the **TCP** handshake; **TLS**; an **HTTP** GET.
3. **Log in:** an **HTTP POST** (the log-in form); the webmail server then talks **IMAP** to the mail server, over TCP/IP.
4. **Send a mail:** an **HTTP POST** (maybe PUT) to the webmail; it hands the mail to the MTA with **SMTP**; the MTAs deliver it with SMTP, using an MX lookup in DNS.

**Each protocol's purpose:** DHCP = automatic address setup · HTTP = talking to the web server that shows the webmail pages · IMAP = fetching and reading mail · SMTP = sending mail · UDP = transport for DHCP (and DNS) · TCP = reliable transport for the other application protocols · IP = addressing the web and mail servers, and finding the path · Ethernet / Wi-Fi = connecting the computer to the local router (gateway).

**The application layer protocols among them:** DHCP, DNS, HTTP, IMAP, SMTP. (The official answer lists DHCP, HTTP, SMTP and IMAP.)

---

## 8. Course summary (script 10) and exam information

**The exam info, decoded** (last year's rules; check this year's when announced):
- A written exam (last year: 10 February 2026). Allowed: **one single-sided cheat sheet** and a **calculator**.
- **All the formulas, specific numbers and some conversion tables you need are printed in the exam** (see the back pages of [[CN Mock Exam]]):
  - the WKS sampling theorem (the Nyquist rule, CN 02);
  - Hartley and Shannon-Hartley (CN 02);
  - latency, line codes, IP ranges, a decimal-binary table, units.
- Registration is through **Franca** (the exam-registration system named in the script). Bring **photo ID and your student card**; no extra time if you arrive late.
- The tasks are **similar to the exercise sheets** and look like the **mock exam**, but the lecturer warns: "**Expect different questions!**" You must be able to:
  - **explain** concepts in your own words;
  - **choose** a solution;
  - **analyse** a given solution and find its problems;
  - **justify** your answers.

**"What does it mean to be online?" (the summary storyline), decoded:**
- Watching a video or a web page = **HTTP** over **TCP** over **IP**; the IP packets are **routed** hop by hop (CN 06); the last hop is **Wi-Fi or Ethernet** to the local **gateway**.
- Streaming and gaming prefer **UDP** (low delay, CN 07).
- E-mail is confidential **in transit** with **TLS**, and **end to end** only with **PGP/GPG** or **S/MIME** ([[#5.1 Problems and security, decoded|§5.1]]).
- Wireless: the data travels as **radio waves** (CN 02), and access to the shared air is organised by **CSMA/CA** (CN 04).

**The key-term list = the exam's scope.** Each group, with where it's explained:
- **Basics** (hosts, clients, servers, protocols, network types, casting, duplex, topologies, bandwidth, latency, reference models) → [[CN 01 Basics]] and [[CN 01 Basics - Clueless]];
- **Physical layer** (signals, sampling, frequency, symbol and data rate, line codes, modulation, cables, fibre) → [[CN 02 Physical Layer]] and [[CN 02 Physical Layer - Clueless]];
- **Data link layer** (frames, stuffing, MAC addresses, switches, STP, ALOHA, CSMA/CA, MACA, TDMA/FDMA/CDMA, error detection and correction, Hamming distance, parity, CRC) → CN 03–04 and their companions [[CN 03 Data Link Framing and Switching - Clueless]], [[CN 04 Data Link MAC and Error Control - Clueless]];
- **Network layer** (ARP, NDP, IP headers, addresses and ranges, classes, subnetting, NAT, fragmentation, ICMP, DHCP, SLAAC; routing, ASes, distance vector, link state) → [[CN 05 Network Layer IP - Clueless]] and [[CN 06 Network Layer Routing - Clueless]];
- **Transport layer** (ports, reliability, flow and congestion control, TCP, UDP, QUIC, sockets, Seq/ACK, handshake, AIMD, slow start, sliding window, silly window, fast retransmit and recovery, SYN flood) → [[CN 07 Transport Layer - Clueless]];
- **Application layer** (DNS, domains, records, zones, labels, TTL, FQDN) → this note.

**The calculation types the summary names:**
- bandwidth, throughput and latency;
- symbol rate ↔ data rate;
- Hamming distance; parity and CRC;
- IP subnetting and address ranges;
- MTU and fragmentation;
- sliding-window and congestion-window behaviour;
- routing metrics (Dijkstra, Bellman-Ford).
- All of them are collected in [[CN Formula Sheet]].

---

## ✍️ The practice questions, decoded

**The script's summary questions:**
1. **Do we need standardised application protocols?** → [[#1. Why application layer protocols?|§1]]: technically no, in practice yes (interoperability, reuse, shared services).
2. **TCP or UDP for an application protocol?**
   - **TCP** if it needs reliability, order or large transfers: HTTP/1–2, SMTP, IMAP, SSH;
   - **UDP** if it needs low delay, small idempotent question-and-answer exchanges, multicast/broadcast, or must run on very constrained devices, and can live with (or handle) losses: DNS, DHCP, NTP, VoIP, CoAP. QUIC builds its own reliability on top of UDP.
3. **Important application protocols** → DNS, DHCP, NTP, HTTP(S), SMTP, IMAP, POP3, SSH, Telnet, FTP; for IoT, MQTT and CoAP.
4. **FQDN** → [[#2.1 The domain namespace, decoded|§2.1]]: the complete name up to the root, ending with a dot: `teaching.dahahm.de.`.
5. **What happens when you open a web page** → [[#2.3 How a name is resolved, decoded|§2.3]] + §4.3:
   1. a DNS lookup (resolver → root → TLD → authoritative);
   2. the TCP handshake to port 80/443 (plus TLS);
   3. an HTTP GET with the `Host:` header;
   4. the answer: status line + header + body (HTML);
   5. the browser then requests the further objects (styles, pictures, scripts), over the same persistent connection (HTTP/1.1) or all at once (HTTP/2 and 3).
6. **How an e-mail travels** → [[#5. E-mail|§5]]:
   1. the sender's MUA hands it to the sender's MTA (SMTP, submission port 587);
   2. that MTA looks up the recipient domain's **MX** record in DNS;
   3. it delivers to the recipient's MTA (SMTP, port 25), which stores it in the mailbox;
   4. the recipient's MUA fetches it with **IMAP** (the copy stays) or **POP3** (downloaded).

**Sheet 6, ex. 7–8** (the original's answers come from last year's official solution, exercise session 11):
- **7.1 DNS over UDP has no automatic loss recovery. A problem?** No: DNS questions are **idempotent** ([[#0.2 Caches and "idempotent"|§0.2]]). The program starts a **timer**, and if it runs out without an answer, it simply asks again.
- **7.2 UDP packets may be limited to 576 bytes. What about a longer name: two packets?** The problem can't occur: the standard requires names to be **shorter than 256 bytes**, so every name fits into one minimum-size packet. For other large answers, DNS can use TCP.
- **7.3 Very small TTLs, so changes spread quickly?** Not in general: the shorter the TTL, the shorter answers can be cached → more questions, more load on the network and the name servers, and slower lookups ([[#2.3 How a name is resolved, decoded|§2.3]]).
- **7.4 Which domain names are valid?** Check each label against the rules of [[#2.1 The domain namespace, decoded|§2.1]]:
  - `mail.frankfurt-university.de.` → **valid**;
  - `www.frankfurt/university.de.` → **invalid**: `/` isn't allowed (only the hyphen);
  - `sea-01.cit.frankfurt-university.de.` → **valid**;
  - `university.berlin.` → **valid** (`berlin` is a real TLD);
  - `www1.frankfurt-university.de.` → **valid**;
  - `1www.frankfurt-university.de.` → **valid**: a label may start with a digit; it just mustn't be *all* digits;
  - `www.frankfurt.-university.de.` → **invalid**: the label `-university` **starts with a hyphen**;
  - `myhost.local.domain.` → valid **syntax**, but it won't resolve on the Internet: there's no TLD called `domain`.
- **8.1–8.3 Which protocols for boot → webmail → log-in → send?** → [[#7. Putting it all together being online, decoded|§7]].
- **8.4 IP address or name?** A label may not be all digits. `176.9.70.110` has only numeric labels → it must be an **IP address**; anything with a non-numeric label is a **name**, and gets looked up in DNS.
- **8.5 404 by IP, 200 by name?** 200 = success; 404 = resource not found. The server hosts several **vhosts** on one IP address and picks the site by the `Host:` header. The bare IP matches no name, so a default configuration is used, which doesn't have that page (§4.3).
- **8.6 Two e-mail protocols and their service** → **SMTP**: transfer between MTAs, and sending from the MUA. **IMAP** and **POP**: fetching mail from the server (IMAP keeps it there, POP downloads it).

**The extra drills, decoded:**
- **Drill A (mock exam Q1(h)):** "Since DNS, IP addresses are obsolete" → **wrong**: DNS only **translates** names into IP addresses; every packet is still addressed with IP addresses.
- **Drill B:** (a) IPv6 address → **AAAA**; (b) where to deliver mail → **MX**; (c) an alias → **CNAME**; (d) the name for 192.109.234.218 → **PTR** ([[#2.2 Zones, root servers, resource records, decoded|§2.2]]).
- **Drill C:** the HTTP versions in one line each → [[#4.4 HTTP versions, decoded|§4.4]].
- **Drill D:** for reading mail on a phone **and** a laptop → **IMAP**: mail stays on the server and is kept in sync, so every device sees the same state. POP3 typically downloads and deletes.

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| what the application layer holds; why standards matter | [[#1. Why application layer protocols?\|§1]] |
| the four reasons DNS uses UDP; when it uses TCP | [[#2. DNS the Domain Name System\|§2]] |
| the DNS tree, TLD, zone, FQDN; checking names against the label rules | [[#2.1 The domain namespace, decoded\|§2.1–2.2]] |
| the record types and an RR's five fields | [[#2.2 Zones, root servers, resource records, decoded\|§2.2]] |
| resolution root → TLD → authoritative; iterative vs. recursive; root servers and anycast | [[#2.2 Zones, root servers, resource records, decoded\|§2.2–2.3]] |
| the TTL trade-off; what DNSSEC adds | [[#2.3 How a name is resolved, decoded\|§2.3]] |
| Telnet vs. SSH | [[#3. Remote command lines Telnet and SSH, decoded\|§3]] |
| stateless HTTP, cookies, methods, status codes, vhosts | [[#4.1 Methods, decoded\|§4.1–4.3]] |
| the full sequence for loading a page | §4.3 |
| HTTP/1.0, 1.1, 2, 3 | [[#4.4 HTTP versions, decoded\|§4.4]] |
| MUA/MTA; envelope, header, body; SMTP vs. POP vs. IMAP; an SMTP dialogue | [[#5. E-mail\|§5]] |
| spam, phishing, spoofing and their countermeasures | [[#5.1 Problems and security, decoded\|§5.1]] |
| MQTT, CoAP, Signal | [[#6. More application protocols (IoT and messaging), decoded\|§6]] |
| all the protocols in "boot → webmail → send" | [[#7. Putting it all together being online, decoded\|§7]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| A / AAAA record | a name's IPv4 / IPv6 address |
| Authoritative server | the server officially responsible for a zone |
| Body / header / envelope | the message / its information lines / the delivery addresses |
| Broker (MQTT) | the central server that passes messages to subscribers |
| Cache | a stored copy kept for a while |
| CNAME | an alias for another name |
| CoAP | a tiny, web-like protocol over UDP for constrained devices |
| Cookie | an ID the server gives the client, sent back with every request |
| DKIM, SPF, DMARC | checks that a mail really comes from its claimed domain |
| DNS | the system translating names into IP addresses |
| DNSSEC | signatures that make DNS answers trustworthy |
| FQDN | the complete domain name, ending with a dot |
| HTTP / HTTPS | the web's request/response protocol / the same, encrypted |
| Idempotent | asking twice does no harm |
| IMAP / POP3 | fetching mail (it stays on the server / it's downloaded) |
| Iterative / recursive resolution | the asker follows referrals itself / the resolver does all the work |
| Label | one part of a domain name, between the dots |
| MIME | encoding non-text content into e-mail |
| MQTT | publish-subscribe messaging for the IoT |
| MUA / MTA | mail program / mail server |
| MX record | the mail server for a domain |
| NS record | the name server for a zone |
| Phishing / spam / spoofing | tricking people / bulk junk mail / faking the sender |
| Port forwarding (SSH) | tunnelling another TCP connection through SSH |
| PTR record | the name for an IP address (reverse lookup) |
| Resource record (RR) | ⟨name, value, type, class, TTL⟩ |
| Root servers | the 13 named servers at the top of the DNS tree |
| S/MIME, PGP | end-to-end encryption and signing of mail content |
| SMTP | the protocol for sending mail |
| SOA record | a zone's management details |
| SSH / Telnet | encrypted / unencrypted remote command line |
| Stateless | the server remembers nothing between requests |
| Status code | the three-digit result of an HTTP request (2xx success, 4xx client error, …) |
| TLD | top-level domain: `de`, `com`, `org`, … |
| TTL (DNS) | how many seconds an answer may be cached |
| Vhost | one of several websites sharing one server and IP address |
| Zone | a domain's set of records on its name servers |

---
➡️ Now open [[CN 08 Application Layer]] and read it from the top. This was the last CompNet companion.
