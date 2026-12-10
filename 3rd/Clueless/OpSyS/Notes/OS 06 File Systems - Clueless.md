---
title: File Systems (explained from zero)
aliases:
  - OS 06 Clueless
course: Operating Systems
code: OS 06
type: clueless
companion-to: "[[OS 06 File Systems]]"
assumes: OS 01–05, original and Clueless versions
up: "[[00 OpSys Plan]]"
prev: "[[OS 05 Memory Management - Clueless]]"
next: "[[OS 07 Processes and Process Management - Clueless]]"
tags:
  - os
  - clueless
---

# OS 06 — File Systems, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[OS 06 File Systems]] · **Assumes you know:** OS 01–05 (disks, sectors and clusters from OS 04, inodes and links from [[OS 03 Computer Architecture, IO and Storage#6. Shell permissions, links, wildcards (from sheet 3)|OS 03 §6]], hex, $2^n$, page size and the cache write policies, the shell).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: files and folders, "metadata", byte order (**endianness**) and a few small symbols.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[OS 05 Memory Management - Clueless]] · Next: [[OS 07 Processes and Process Management - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Files, folders, metadata
- A **file** = a named sequence of bytes that belongs together (a photo, a letter, a program). A **directory** = a folder. Folders inside folders form a **tree**; on Linux it starts at the **root** `/` (OS 02 §0.4).
- **Metadata** = "data about the data": a file's size, owner, permissions, creation date… everything except the content itself.
- **UID / GID** = *user ID / group ID*: the numbers the system uses for the owner and the group (OS 02 [[#9. Page cache (buffer cache)|§9]]).

### 0.2 Byte order: little-endian
- A number bigger than one byte is stored over several bytes. In which **order**? Two conventions, like writing dates as 31-12-2026 (smallest unit first) or 2026-12-31 (biggest first):
  - **little-endian**: the **least significant byte first** (lowest address). x86 processors (Intel/AMD) do this;
  - **big-endian**: the most significant byte first.
- So bytes `14 00` stored little-endian mean the number `0x0014` (= 20): **reverse the bytes, then read**.

### 0.3 Small symbols
- $\lceil x \rceil$ = round **up** ("ceiling"): $\lceil 10/4 \rceil = \lceil 2.5 \rceil = 3$.
- A **bitmap** = a row of bits, one per item; 1 = used, 0 = free. Like a cinema seat plan with crosses on the taken seats.
- **EB** = exabyte = $2^{60}$ bytes; **PB** = petabyte = $2^{50}$.

---

## The two opening boxes, decoded
- **Big picture:** a **file system** decides how files are laid out on a drive and keeps track of their **names and metadata**. It works with **clusters** (OS 04: groups of sectors), not single sectors. Two classic ways to remember which clusters belong to a file:
  - **block addressing** (Linux ext2/3, Minix): each file's **inode** lists its cluster numbers, directly or via extra clusters full of numbers (**indirect** clusters);
  - **FAT**: one big table with an entry per cluster; each file's clusters form a **chain** through that table.
  Modern file systems add **journaling** (a crash only needs a quick check), **extents** (say "N clusters in a row from here" instead of listing each one), and **copy-on-write** (never overwrite; write changes elsewhere and keep old versions). The OS also speeds everything up with a **page cache** in RAM (write-back), which is why **defragmentation** hardly helps on Linux.
- **Exam focus:** mostly definitions, comparisons, true/false (listed in the box), small calculations (cluster waste, block-group size, the FAT12 maximum, ext4's 48 KB vs. 512 MB, decoding a little-endian hexdump), plus the **sed** and **awk** shell tools.

---

## 1. What a file system does
A **file system** is the OS layer that:
- **stores files** (byte sequences of any length) on storage devices;
- **manages names and metadata**;
- builds a **namespace**: the tree of folders and files, so every file has a unique name in it;
- lets programs and people use files by **name** ("`/home/anna/letter.txt`") instead of disk addresses;
- keeps the **overhead** for its own bookkeeping small.

**Paths:**
- **Absolute path** = the **full route from the root**, starting with `/`: `/var/log/messages`.
- **Relative path** = a route **from the folder you're in right now** (doesn't start with `/`): `Documents/MasterThesis/thesis.tex`.

**The traps:**
- The **separator** differs: `/` on UNIX/Linux/macOS, `\` on Windows.
- **UNIX file systems are case-sensitive** (`Letter.txt` ≠ `letter.txt`); **DOS/Windows ones are not**. VFAT ([[#5.3 VFAT and long file names|§5.3]]) *shows* upper/lower case but treats them as the same.
- On UNIX, **file extensions** (`.txt`, `.pdf`) **never mattered much**: they're just part of the name.

---

## 2. Clusters and inodes

### 2.1 Clusters
- File systems hand out storage in **clusters**, never in single device sectors. **Every file occupies a whole number of clusters.** (Books also call them **zones** or **blocks**, which gets confused with the device's sectors, also called blocks.)
- The cluster size is fixed **when the file system is created** ("formatted"), and it's a trade-off:
  - **small clusters:** a big file needs **many** cluster numbers → **more bookkeeping**, but **less waste** in each file's last, partly-filled cluster;
  - **big clusters:** **less bookkeeping**, but **more waste**.
- **The waste examples:** a 1 KB file in a 2 KB cluster wastes 1 KB; in a 64 KB cluster it wastes 63 KB. A 10 KB file with 4 KB clusters needs $\lceil 10/4 \rceil = 3$ clusters = 12 KB → 2 KB wasted. That waste is **internal fragmentation** ([[OS 05 Memory Management#1. Memory management and the three concepts|OS 05 §1]]).
- **On Linux, a cluster is at most one memory page** (4 KB on x86; other page sizes in the original's list).

### 2.2 Inodes
- An **inode** (*index node*) is created **for every file**: its **record card** ([[OS 03 Computer Architecture, IO and Storage#6. Shell permissions, links, wildcards (from sheet 3)|OS 03 §6]]). It stores **all metadata except the name** (size, UID/GID, permissions, dates) and **where the file's clusters are**.
- Each inode has a **unique number** in its file system. **All Linux file systems** use inodes.
- **A directory is itself a file**, whose content is simply a list of **"name → inode number"** lines. So **the name lives in the directory, not in the inode**. `ls -i` shows inode numbers; `.` is the folder itself, `..` its parent ([[OS 03 Computer Architecture, IO and Storage#6. Shell permissions, links, wildcards (from sheet 3)|OS 03 §6]]).

**Why moving is faster than copying:**
- **Moving** a file within one file system: **one line** ("name → inode") is **deleted** from the old folder's list and **added** to the new folder's list. The file's data doesn't move at all. (Renaming works the same way.)
- **Copying**: a **new inode** and a **complete duplicate** of the content.
- Moving to a **different** file system is really copy + delete, because inode numbers only make sense within one file system.

**"No space left" although space is free:** each file system has a **fixed number of inodes**. If they're all used up (lots of tiny files), no new file can be created even with free capacity. `df -i` shows how many inodes exist and how many are free. (And the statement "inodes store **all** metadata" is false: the **name** is missing.)

---

## 3. Block addressing (ext2/3, Minix…)
- The name is historical: it really addresses **clusters**.
- In ext2/3 each inode has **15 slots of 4 bytes** (= 60 bytes) for cluster numbers:
  - **12 direct** slots: each holds the number of one of the file's clusters;
  - then **3 indirect** slots for bigger files: **single indirect** (points to a cluster that's full of cluster numbers), **double indirect** (points to a cluster full of numbers of such clusters), **triple indirect** (one level deeper).
- **Picture a table of contents** that points to further tables of contents.

**How far each level reaches** (4 KB clusters, 4-byte numbers):
- One cluster full of numbers holds $4096 / 4 = 1024$ numbers.
- Direct: $12 \times 4\,\text{KB} = 48$ KB.
- Single indirect: $1024 \times 4$ KB = 4 MB.
- Double: $1024 \times 1024 \times 4$ KB = 4 GB.
- Triple: $1024^3 \times 4$ KB = 4 TB.
- So **the bigger the file, the more clusters are spent just on storing cluster numbers**: the overhead grows. **Extents** ([[#7. Extents|§7]]) fix that.

---

## 4. Minix and ext2/3/4 layout

### 4.1 The Minix file system
- **Minix** is a small Unix-like teaching OS by **Andrew Tanenbaum** (from 1987). Fun fact: since 2015 a Minix runs inside Intel's hidden **Management Engine** ([[OS 02 Classifications, Kernels and Booting#8. Booting the operating system|OS 02 §8]]). Its file system was **Linux's standard until 1992** (Linux started on Minix). Still used for boot floppies and **RAM disks** (a pretend disk inside RAM).
- The storage is one long row of equal blocks, divided into **6 areas**:
  1. **Boot block**: the **boot loader** ([[OS 02 Classifications, Kernels and Booting#8. Booting the operating system|OS 02 §8]]).
  2. **Super block**: facts **about the file system** itself: e.g. **how many inodes and clusters** it has.
  3. **Inode bitmap**: one bit per inode: used (1) / free (0) ([[#0.3 Small symbols|§0.3]]).
  4. **Cluster bitmap**: one bit per cluster: used / free.
  5. **Inodes**: the record cards.
  6. **Data**: the actual contents, by far the biggest area.

### 4.2 ext2/3/4 block groups
- ext divides the clusters into equal **block groups**. Each group has **its own** metadata and free-space bookkeeping.
- **Maximum group size = 8 × cluster size (in bytes) clusters.** Why: the group's **block bitmap** is exactly **one cluster**, each bit stands for one cluster, and a cluster of $s$ bytes has $8s$ bits.
- **Example:** 4096-byte clusters → $8 \times 4096 = 32\,768$ clusters per group → $32\,768 \times 4096$ B = **128 MB** per group.
- **Benefit (on HDDs):** a file's inode sits **close to its clusters**, so the disk arm moves less (shorter **seek times**, OS 04) and files fragment less. On flash, position doesn't matter.
- **Inside a block group:** the **boot block** (1 KB, only at the very start of the file system) · a **copy of the super block** in **every** group (if one is damaged, there are spares) · the **descriptor table** (where this group's bitmaps are; how many free clusters and inodes it has) · the **block bitmap** and **inode bitmap** (one cluster each) · the **inode table** · and the rest: data.

### 4.3 Looking inside a directory (hexdump)
- The tools in the original, decoded: `mkfs.ext4 /dev/sda1` **creates** ("**m**a**k**es") an ext4 file system on a partition · `mount` attaches it (OS 02 §0.4) · `ls -lai` lists everything with inode numbers · `debugfs` is a **debugger** (inspection tool) for ext file systems: `imap <inode>` tells where an inode is stored, `dump testfolder testfolder.out` saves the raw directory file · `hexdump -C` (or `od`) shows any file's raw bytes.

**Reading a hexdump line:** column 1 = the **offset** (position in the file, in hex); column 2 = the **bytes** (two hex symbols = one byte); column 3 = the same bytes shown as text characters (ASCII).

**The ext4 directory record:**

| Position | Size | Field |
|---|---|---|
| 0x0 | 4 bytes | **inode number** |
| 0x4 | 2 bytes | **record length** (how long this entry is) |
| 0x6 | 1 byte | **name length** |
| 0x7 | 1 byte | **type**: 1 = normal file, 2 = directory, 7 = symlink (others: 3/4 character/block device from [[OS 03 Computer Architecture, IO and Storage#4. Input/output devices\|OS 03 §4]], 5 FIFO and 6 socket are inter-process channels, OS 09) |
| 0x8 | text | **the name** |

**Decoding `02 fd 05 00 14 00 0c 01 6c 69 65 73 …`** (little-endian, [[#0.2 Byte order little-endian|§0.2]]):
- Inode: bytes `02 fd 05 00` → reversed `00 05 fd 02` → `0x0005fd02` = **392 450**. (`printf "%d\n" 0x0005fd02` converts it in the shell.)
- Record length: `14 00` → `0x0014` = **20 bytes**.
- Name length: `0c` = **12** characters → "liesmich.txt" (German for "readme").
- Type: `01` = a **normal file**.
- (`6c 69 65 73` are the letters l, i, e, s in ASCII.)

---

## 5. FAT file systems
**FAT** (*File Allocation Table*): one **fixed-size table** with **one entry per cluster**. Each entry says: this cluster is **free**, or **damaged**, or **occupied**, and then it holds **the number of the file's next cluster**, or a marker "**this is the last one**".
- **Picture a treasure hunt:** the directory tells you where the **first** clue (cluster) is; each entry in the table tells you where the **next** one is, until "end". The clusters of a file form a **linked list**, the **cluster chain**.
- FAT appeared in **1980** with **QDOS** ("Quick and Dirty Operating System"), which became MS-DOS.

### 5.1 Structure

| Region | Plain meaning |
|---|---|
| **Boot sector** | machine code that **starts the OS**, plus file-system facts: sector size, sectors per cluster, total sectors, device name, FAT version |
| *reserved blocks* | optional space, e.g. for a boot manager |
| **FAT 1** | the table |
| **FAT 2** | a **backup copy** of the table: if the table breaks, every file is lost, so a copy is kept |
| **Root directory** | the top folder's list of entries. In FAT12/16 it sits right after the FATs with a **fixed size** → only a **limited** number of entries fit. In FAT32 it can be **anywhere** and grow |
| **Data region** | the contents |

- Each **directory entry is 32 bytes**: the **8.3 name** (up to 8 characters + 3 for the extension), attributes, creation/access/modification times, the **first cluster**, and the **file size in 4 bytes**.
- **The 4 GB limit:** 4 bytes = 32 bits for the size → the largest number is $2^{32}$ bytes = **4 GB**. A bigger file simply can't be described.
- **Typical damage:** **lost clusters** (marked "occupied" but no file's chain reaches them: wasted) and **cross-linked clusters** (two files' chains lead into the **same** cluster: both files are corrupted).

### 5.2 Versions
- **FAT12** (1980): 12-bit cluster numbers → $2^{12}$ = 4096 clusters; at most 4 KB each → $4096 \times 4$ KB = **16 MB**. Floppy disks only.
- **FAT16** (1983): 16-bit → $2^{16}$ minus 12 reserved values = 65 524 clusters; cluster sizes up to 256 KB. Today for small media ≤ 2 GB. (Old Windows versions refused clusters bigger than 32 or 64 KB.)
- **FAT32** (1997): 32-bit numbers, but **4 bits reserved** → $2^{28}$ ≈ 268 million clusters. Introduced because disks grew and clusters above 32 KB **wasted** too much. **Max file 4 GB.**
- **exFAT** (2006, free to use since 2019): $2^{32}$ clusters of up to 32 MB; max file **16 EB**. For flash cards above 32 GB, and it causes **fewer writes** than journaling file systems ([[#6. Journaling|§6]]). Its root directory can also be anywhere and grow.
- FAT12/16/32 only know **8.3 names** by themselves.

### 5.3 VFAT and long file names
- **VFAT** (1997) adds **long file names** (up to 255 characters, in **Unicode**, the world-wide character table) to FAT12/16/32.
- **The trick:** a long name is cut into pieces stored in up to 20 extra **pseudo directory entries** placed before the normal entry and marked by special attribute bits. Old systems that don't know VFAT **ignore** those and just see the short name. That's a textbook example of **backward compatibility**: a new feature that doesn't break old software.
- VFAT and NTFS keep a unique **8.3 short name** for every file. **The rule:** remove spaces, special characters and inner dots → turn into UPPERCASE → keep the first 6 characters → add `~1` → add the first 3 characters after the last dot (if the name exists already: `~2`, `~3`…).
- **Example:** `A very long filename.test.pdf` → "AVERYLONGFILENAMETEST" → "AVERYL" → `AVERYL~1` → extension "pdf" → **`AVERYL~1.pdf`**.

### 5.4 Reading a FAT32 boot sector
- **Making the test image:** `dd if=/dev/zero of=fat32.dd bs=1024000 count=34` = copy 34 blocks of zeros into a file (a 35 MB empty "disk" in a file; `dd` copies raw bytes) · `mkfs.vfat -F 32` = put a FAT32 file system on it · `mount -o loop` = attach an **image file** as if it were a real disk.
- **The fields** (positions counted in decimal, values little-endian): bytes 11–12 `00 02` → `0x0200` = **512 bytes per sector** · byte 13 = 1 sector per cluster · 14–15 `20 00` → **32 reserved sectors** · 16 = **2 FAT copies** · 36–39 `0B 02 00 00` → `0x020B` = **523 sectors per FAT** · 44–47: the root directory starts in **cluster 2** · then where the FSInfo and the backup boot sector are.
- In the example's directory: a **long-name** entry comes first, then the normal 8.3 entry; first cluster `03 00` → cluster 3; size `10 00 00 00` → **16 bytes** (the word "Betriebssysteme" = 15 letters + one line-break character).

---

## 6. Journaling
- **The problem:** if the computer crashes **in the middle of writing**, the file system can be left half-updated (**inconsistent**): e.g. the bitmap says a cluster is used, but no inode points to it. Then the whole file system must be **checked**, which on big disks takes **hours or days**; skipping it risks losing data.
- **The fix, with a picture:** a **diary of intentions**. Before changing anything, the file system writes **into a journal** "I'm about to do X". At set intervals the journal is closed and the operations are carried out. After a crash, only what's mentioned in the **journal** must be checked → seconds instead of hours.
- **Drawback:** **more writing**: everything goes into the journal first, then into the file system.

**The three variants:**

| Variant | What goes into the journal | Pro | Con | Where |
|---|---|---|---|---|
| **Metadata journaling** (write-back) | only **metadata** (inode) changes; the data clusters are written later, at the next `sync()` | check takes seconds; fast | only the **metadata** is guaranteed consistent → file **contents** can still be lost | optional in ext3/4 and ReiserFS; NTFS and XFS **only** do this |
| **Full journaling** | metadata **and** the file contents | files stay **consistent** | **every write happens twice** | optional in ext3/4, ReiserFS |
| **Ordered journaling** (compromise) | only metadata, **but** the data is written to its clusters **first**, the metadata entry **afterwards** | check in seconds, speed like metadata journaling | after a crash, **new files and appended data can be lost** (their clusters weren't yet linked to inodes), and **overwritten files can be half old, half new** | **default** in ext3/4 and ReiserFS; the only option in JFS |

- `sync()` = the command that writes everything from the **page cache** ([[#9. Page cache (buffer cache)|§9]]) to the disk.
- The trade-off in one line: **data safety vs. write speed**.
- **True/false traps:** the journal **increases** writes; journaling does **not** make data loss impossible; it **does** narrow down what must be checked; full journaling **does** write everything twice.

---

## 7. Extents
- **The problem:** listing every single cluster (block addressing, [[#3. Block addressing (ext2/3, Minix…)|§3]]) means more and more overhead for big files.
- **An extent** describes a **whole run of consecutive clusters** with just **3 numbers**:
  1. **where the run starts inside the file** (which cluster of the file);
  2. **how long the run is** (in clusters);
  3. **where it starts on the device** (the first cluster's number on disk).
- Like saying "seats 5 to 24 in row 3" instead of listing twenty seat numbers. **Less overhead.**
- Used by JFS, XFS, btrfs, **ext4** (Linux) and **NTFS** (Windows).

**ext4's example, decoded:**
- ext2/3 use the inode's 60 bytes for 12 direct numbers → only **48 KB** reachable directly (with 4 KB clusters).
- ext4 uses the **same 60 bytes** as a 12-byte header + **4 extents of 12 bytes**. One extent can cover up to $2^{15} = 32\,768$ clusters × 4 KB = **128 MB**; four extents → **512 MB** directly.
- The extent's 16-bit length field does double duty: values up to 32 768 mean a normal ("initialized") run; bigger values mean "**unwritten**" (space reserved but not yet filled), with length = value − 32 768.
- A file with more than 4 runs gets an **extent tree** (the extent version of indirect addressing).
- Biggest ext4 partition: $2^{48}$ cluster numbers × 4096 B = $2^{60}$ B = **1 EB**.

### 7.1 NTFS (Windows)
- Versions from 1.0 (Windows NT 3.1, 1993) to 3.1 (XP to 11).
- **Features:** **quotas** (limits on how much space each user may use); built-in **compression** and **encryption** (scrambling with Triple-DES or AES); permissions per file and folder; names up to 255 Unicode characters **plus** an 8.3 name for old DOS programs.
- Cluster sizes 512 B to 64 KB (up to 2 MB since 2017). Max file/partition size up to 8 PB, depending on version and cluster size.
- **The MFT** (*Master File Table*): NTFS's central table: one entry per file with its metadata and where its clusters are. **Files of up to about 900 bytes are stored right inside their MFT entry.** By default **12.5 %** of the partition is reserved for the MFT; if that fills up, the MFT grows elsewhere and **can fragment**. So "NTFS can't fragment because of the MFT" is false.
- **Data runs** = NTFS's extents, with the same 3 values: **VCN** (*Virtual Cluster Number*: start within the file), **length**, **LCN** (*Logical Cluster Number*: first cluster on the device).
- An NTFS directory is an MFT entry listing the MFT numbers of its files.

---

## 8. Copy-on-write (COW)
- **Rule: never overwrite.** Changed data is written into **free clusters**; **then** the metadata is switched to point at the new version.
- The **old version stays** (until cleaned up) → it can be restored. Safer than journaling.
- **Snapshots** (a frozen picture of the whole file system at one moment) cost **nothing** and happen **instantly**: just keep the old metadata.
- Examples: **ZFS**, **btrfs**, **ReFS** (Microsoft's *Resilient File System*).
- **Sheet question 29**, decoded: when a file is changed in a COW file system, the old clusters are **preserved (left unchanged)**, and the data is **copied into new clusters where the changes are made**: those two answers are correct.

---

## 9. Page cache (buffer cache)
- The OS keeps recently used file data **in RAM** (the **page cache**). A read checks the cache first; only on a miss does it go to the disk. The cache can't hold everything, so rarely used data gets replaced ([[OS 05 Memory Management#5. Hit, miss and page replacement|OS 05 §5]]). Perfect use is impossible because nobody knows the future accesses.
- **Write-back** ([[OS 03 Computer Architecture, IO and Storage#5.3 Cache write policies|OS 03 §5.3]]) is the default: writes stay in RAM and reach the disk later. **Pro:** fast. **Con:** a **crash** can leave things **inconsistent**.
- History: DOS/old Windows used **Smartdrive**, later Windows the **Cache Manager**. **Linux uses all free RAM as cache**: `free -m` shows it in the **buff/cache** column. (So "free RAM" on Linux is usually small, and that's good.)
- **Write-through can't be switched on globally in Linux**, only for specific programs or file systems. It's only worth it for databases with their own cache, RAM-like devices, RAM disks, or speed tests (benchmarks). The ways, decoded:
  - a program opens a file with the flags **`O_DIRECT` + `O_SYNC`** ("bypass the cache" + "write through immediately");
  - mounting with **`-o sync`**;
  - mounting with **`dax`** (*direct access*, for **persistent memory**: RAM-like chips that keep data without power);
  - **FUSE** (*Filesystem in Userspace*: file systems running as normal programs) in direct-io mode;
  - on Windows, `CreateFileA` with the flags `FILE_FLAG_WRITE_THROUGH` + `FILE_FLAG_NO_BUFFERING`.
- "File systems are now so efficient that OSs don't buffer any more" → **false**.

---

## 10. Fragmentation and defragmentation
- **A cluster belongs to one file only**; big files span many clusters.
- **Fragmentation** = a file's clusters are **not physically next to each other**. On HDDs that costs arm movements (seek time); **on SSDs it doesn't matter**. **Writing always causes some fragmentation.**
- **Defragmentation** = moving clusters so each file's clusters sit **together**.

**The five "discoveries"**, decoded:
1. It mainly speeds up **reading a file straight through** (no seeking).
2. It **may help on single-tasking systems** like MS-DOS, where one program waits for each disk read, but those are rare now.
3. On **multitasking** systems, programs **rarely read big amounts in one go**: other programs' requests come in between, and the OS **reads ahead** into the cache anyway (it guesses what you'll read next and loads it early).
4. Its effect shows up **mainly in benchmarks**; on Linux it does almost nothing useful.
5. **A bigger cache helps more** than defragmenting.
- → Only worth it when seek times are **huge** (HDD) and the OS caches little.

---

## ✍️ The practice questions, decoded
**1–22** are the material above: 1 → [[#2.2 Inodes|§2.2]] · 2 → [[#2.1 Clusters|§2.1]] · 3 → [[#3. Block addressing (ext2/3, Minix…)|§3]] · 4 → [[#2.2 Inodes|§2.2]] · 5 → [[#2.1 Clusters|§2.1]] · 6 → [[#1. What a file system does|§1]] · 7 → [[#9. Page cache (buffer cache)|§9]] · 8 → [[#1. What a file system does|§1]] (absolute = starts at `/`) · 9 → [[#4.1 The Minix file system|§4.1]] and [[#5.1 Structure|§5.1]] · 10 → [[#4.2 ext2/3/4 block groups|§4.2]] · 11 → [[#5. FAT file systems|§5]] · 12 → [[#6. Journaling|§6]] · 13 → [[#7. Extents|§7]] · 14 → [[#8. Copy-on-write (COW)|§8]] · 15 → [[#10. Fragmentation and defragmentation|§10]] · 16–17 (true/false) → the traps throughout · 18 → $2^{12} \times 4$ KB = 16 MB, and the 4-byte size field · 19 → [[#4.2 ext2/3/4 block groups|§4.2]] · 20 → like the decode in [[#4.3 Looking inside a directory (hexdump)|§4.3]]: `03 fd 05 00` → `0x0005fd03` = 392 451; `14 00` → 20; `09` → 9 characters ("file2.txt"); `01` → normal file · 21 → [[#5.3 VFAT and long file names|§5.3]] · 22 → [[#6. Journaling|§6]].

**23–24: sed** (*stream editor*): changes text line by line as it flows through.
- `s/old/new/` = **s**ubstitute the first match of "old" by "new"; a `g` at the end = **all** matches in the line. `^` = the start of a line ([[OS 03 Computer Architecture, IO and Storage#6. Shell permissions, links, wildcards (from sheet 3)|OS 03 §6]]).
- `sed "s/^/   /" file` = replace "the start of each line" by three spaces → every line **indented**.
- `sed -n "2,5p" file` = `-n` print nothing by default; `2,5p` = **p**rint lines 2 to 5.
- `sed "n;d;" file` = for each line: `n` (print it and read the **n**ext one), `d` (**d**elete that next one) → every second line disappears.
- `sed -e "s/<[^>]*>//g" file` = delete everything of the form `<…>`: `<` then any characters that aren't `>` (`[^>]*`) then `>` → all **HTML tags** removed (HTML = the language web pages are written in; its tags look like `<b>`).
- The umlaut command chains several substitutions with `;`: ä → ae, ö → oe, ü → ue, ß → ss, and the capitals.

**25: awk** (a small language for processing text in columns): it splits each line into **fields** `$1`, `$2`, … separated by spaces.
- For the football file: `$1` = home team, `$3` = guest team, `$4` = home goals, `$6` = guest goals, `$7` = spectators.
- `awk '$7 > 35000' file` = print lines where field 7 is above 35 000.
- `awk '$4 > $6 && $7 < 50000' file` = home goals > guest goals **and** (`&&`) fewer than 50 000 spectators.
- `awk '{print $4+$6 " " $1 $2 $3}' file` = for every line, print total goals and the match.
- `awk -v max=0 'max<$7 {max=$7; city=$1} END{print …}' file` = start with a variable `max` = 0; whenever a line has more spectators, remember that number and the home city; at the **END**, print the winner.

## ✅ The "Can I…?" list, decoded
File system, paths, case → [[#1. What a file system does|§1]] · clusters and waste → [[#2.1 Clusters|§2.1]] · inodes, directories, `mv` vs. `cp`, `df -i` → [[#2.2 Inodes|§2.2]] · block addressing → [[#3. Block addressing (ext2/3, Minix…)|§3]] · Minix areas, block groups → [[#4. Minix and ext2/3/4 layout|§4]] · little-endian records → [[#4.3 Looking inside a directory (hexdump)|§4.3]] · FAT, versions, 4 GB → [[#5. FAT file systems|§5]] · VFAT and 8.3 names → [[#5.3 VFAT and long file names|§5.3]] · journaling → [[#6. Journaling|§6]] · extents, ext4, NTFS → [[#7. Extents|§7]] · COW, page cache, defragmentation → [[#8. Copy-on-write (COW)|§8–10]] · sed and awk → Practice 23–25.

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| 8.3 name | old DOS name format: 8 characters + 3 for the extension |
| Absolute / relative path | route from the root / from the current folder |
| awk / sed | column-based text tool / line-based text editor |
| Backward compatibility | new feature that doesn't break old software |
| Bitmap | row of bits marking used/free items |
| Block group | ext's equal slice of clusters with its own bookkeeping |
| Block addressing (direct / indirect) | inode lists cluster numbers itself / via clusters of numbers |
| Boot block / boot sector | area holding the boot loader |
| Cluster | the file system's allocation unit |
| Cluster chain | linked list of a file's clusters in the FAT |
| COW (copy-on-write) | never overwrite; write changes to new clusters |
| Cross-linked / lost clusters | shared by two chains / reached by none |
| `debugfs`, `hexdump`, `od` | ext inspection tool; raw-byte viewers |
| Defragmentation | moving a file's clusters together |
| Directory | a file listing "name → inode number" |
| Endianness, little-endian | byte order; least significant byte first |
| exFAT, FAT12/16/32 | FAT versions |
| Extent | run of consecutive clusters: start in file, length, start on device |
| FAT | File Allocation Table: one entry per cluster |
| Full / metadata / ordered journaling | journal everything / only metadata / metadata, data written first |
| Inode / inode number | a file's record card / its ID number |
| Journal | diary of intended changes for fast crash recovery |
| LCN / VCN, data run | NTFS's on-disk / in-file cluster numbers; NTFS extent |
| Metadata | data about a file (size, owner, dates…) |
| MFT | NTFS's Master File Table |
| `mkfs`, `mount -o loop`, `dd` | create a file system / mount an image file / copy raw bytes |
| Namespace | the tree of unique file names |
| Page cache (buffer cache) | file data kept in RAM |
| Quota | limit on a user's storage |
| RAM disk | a pretend disk inside RAM |
| Read-ahead | OS loading data before it's requested |
| Snapshot | frozen picture of the file system at one moment |
| Super block | facts about the whole file system |
| `sync()` | write the cache to disk now |
| Unicode | the worldwide character table |
| VFAT | FAT extension for long names |

---
➡️ Now open [[OS 06 File Systems]] and read it from the top. Next companion: [[OS 07 Processes and Process Management - Clueless]]
