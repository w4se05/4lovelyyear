---
title: File Systems, Inodes, Block Addressing, FAT, Journaling, Extents, COW, Cache, Defragmentation
aliases:
  - OS 06
course: Operating Systems
code: OS 06
type: note
lecture: 6
source: WS2627/OpSys/Slides/bts_WS2627_slideset_06_en.pdf
sheet: 6
status:
up: "[[00 OpSys Plan]]"
prev: "[[OS 05 Memory Management]]"
next: "[[OS 07 Processes and Process Management]]"
clueless: "[[OS 06 File Systems - Clueless]]"
tags:
  - os
  - note
---

# OS 06 — File Systems

> [!nav] ↑ [[00 OpSys Plan|Plan]] · ← [[OS 05 Memory Management|OS 05]] · → [[OS 07 Processes and Process Management|OS 07]] · 🐣 [[OS 06 File Systems - Clueless|Clueless version]]

> [!abstract] The big picture
> A **file system** organizes how files (byte sequences that belong together) are stored on a drive, and manages their **names and metadata**. It works in **clusters**, not device blocks.
> There are two ways to find a file's clusters:
> - **Block addressing** (Linux ext2/3, Minix): an **inode** lists cluster numbers directly, and more via **indirect** clusters.
> - **FAT**: a table with one entry per cluster, forming a **linked list (cluster chain)** per file.
>
> Modern file systems add:
> - **Journaling**: collect writes in a journal, so a crash only needs a quick check.
> - **Extents**: store "from here, N contiguous clusters" instead of every number.
> - **Copy-on-write**: never overwrite; write new clusters and keep the old versions.
>
> The OS speeds everything up with a **page cache** in RAM (**write-back**). That is also why **defragmentation** brings almost nothing on Linux.

> [!info] Exam focus
> Mostly ==definitions, comparisons and true/false==:
> - inode contents (everything ==except the name==)
> - cluster size trade-off
> - how a directory is implemented, and why ==moving is faster than copying==
> - absolute vs. relative paths
> - boot block, super block, block groups
> - what the FAT stores
> - FAT12/16/32/exFAT limits and the reason for the ==4 GB limit==
> - the 3 journaling variants with pros and cons
> - the ==3 values of an extent==
> - COW (the two correct answers)
> - write-back vs. write-through
> - the defragmentation "discoveries"
>
> Small calculations: cluster waste, block-group size, the FAT12 maximum size, 48 KB vs. 512 MB in ext4, and reading a ==little-endian== hexdump field.
> Shell part of the sheet: ==sed== and ==awk== (see [[OS Shell Reference]]).

---

## 1. What a file system does
> [!definition] File system
> A layer of the operating system that:
> - **organizes the storage of files** on data storage devices; a file is a sequence of bytes of any length that belongs together by content;
> - **manages file names and attributes (metadata)**;
> - **forms a namespace**, i.e. a hierarchy of directories and files;
> - lets processes and users access files by their **abstract file names**, not by memory addresses;
> - should cause **only little overhead for metadata**.

^def-file-system

> [!definition] Absolute vs. relative path name
> - **Absolute path name:** describes the **complete path from the root** to the file. It starts with `/`, e.g. `/var/log/messages` or `/home/<username>/Mail/inbox/`.
> - **Relative path name:** **every path that does not begin with the root**, e.g. `Documents/MasterThesis/thesis.tex`. It is resolved from the current directory.

^def-absolute-vs-relative-path-name

> [!warning] Two classic traps
> - The path **separator is not the same** on all OSs (`/` on UNIX, `\` on Windows).
> - **UNIX** file systems **are case-sensitive**; **DOS/Windows** file systems are **not**. VFAT *displays* case but ignores it.
> - In UNIX, **file extensions have never been of great significance** (false statement on the sheet).

---

## 2. Clusters and inodes
### 2.1 Clusters
- File systems address **clusters**, **not blocks (sectors) of the device**. **Each file occupies a whole number of clusters.**
- In the literature clusters are also called **zones or blocks**. This causes confusion with device sectors, which are sometimes called blocks too.
- The cluster size is set **when the file system is created** and is essential for efficiency:

| | Small clusters | Big clusters |
|---|---|---|
| Overhead for large files | **rises** (more cluster numbers to manage) | **falls** |
| Capacity lost to **internal fragmentation** | **falls** | **rises** |

> [!example]- Internal fragmentation in numbers
> - File 1 KB, cluster 2 KB → **1 KB lost**.
> - File 1 KB, cluster 64 KB → **63 KB lost**.
> - A file of 10 KB with 4 KB clusters needs $\lceil 10/4 \rceil = 3$ **clusters = 12 KB** → 2 KB lost in the last cluster.

- **In Linux, $\text{cluster size} \leq \text{page size}$.** Page sizes: x86 = 4 KB; Alpha and UltraSPARC = 8 KB; Apple Silicon = 16 KB; IA-64 = 4/8/16/64 KB.

### 2.2 Inodes
> [!definition] Inode (index node)
> Created **for every file**. It stores the file's **metadata except the file name**, such as size, UID/GID, permissions and dates. It also holds the **references to the file's clusters**.
> - Each inode has a **unique inode number** within the file system.
> - **All Linux file systems** are based on inodes.

^def-inode-index-node

> [!definition] Directory
> A **directory is a file too**. Its content is a list of **file name + inode number** for every file in it.
> - The **name lives in the directory**, not in the inode.
> - So `ls -i` shows inode numbers. `.` is the directory itself and `..` is its parent.

^def-directory

> [!example]- Why moving is faster than copying (sheet question 6)
> - **Moving** a file *within one file system* only **removes one line (name + inode number) from the old directory and adds one line to the new one**. The data is not touched.
> - **Copying** creates a **new inode** and **duplicates all the file contents**.
> - The same holds for renaming. Moving to a *different* file system really is a copy plus a delete.

> [!warning] "No space left" although there is capacity
> When no more files can be created although capacity is free, the probable cause is that **no more inodes are available**. `df -i` shows how many inodes exist and how many are free.
> "Inodes store **all** metadata" is **false**, because the name is missing.

---

## 3. Block addressing (ext2/3, Minix, ReiserFS, Reiser4)
- The term is misleading, since file systems address **clusters**, but it has been established for decades.
- In ext2/3 each inode has **$15$ fields of $4$ bytes $= 60$ bytes** for cluster numbers:
  - **12 direct** cluster numbers;
  - if a file needs more, the remaining clusters are addressed **indirectly**, via clusters that **contain only cluster numbers**: a **single, a double and a triple indirect** field.

> [!example]- Worked example: how much each level reaches (4 KB clusters, 4-byte numbers)
> *Derived from the slide's scheme; good for understanding and a likely "why does overhead grow" argument.*
> - One indirect cluster holds $4096 / 4 =$ **1024 cluster numbers**.
> - Direct: $12 \times 4\,\text{KB} =$ **48 KB**.
> - Single indirect: $1024 \times 4\,\text{KB} =$ **4 MB**.
> - Double indirect: $1024^2 \times 4\,\text{KB} =$ **4 GB**.
> - Triple indirect: $1024^3 \times 4\,\text{KB} =$ **4 TB**.
> → The bigger the file, the more clusters are spent just on cluster numbers (**metadata overhead rises with file size**). This is the problem that **extents** solve ([[#7. Extents|§7]]).

---

## 4. Minix and ext2/3/4 layout
### 4.1 Minix file system
- Minix is a Unix-like OS by **Andrew S. Tanenbaum** (since 1987, for teaching); the last release is 3.3.0 from 2014.
  - Intel chipsets since 2015 run MINIX 3 inside the **Intel Management Engine**.
  - Its file system was the **standard Linux file system until 1992**, since Minix was the basis for Linux.
- Low overhead; used today for boot floppies and RAM disks. Storage is a linear chain of equal blocks (1–8 KB).
- **6 areas**:

| # | Area | Content |
|---|---|---|
| 1 | **Boot block** | the **boot loader** that starts the OS |
| 2 | **Super block** | information **about the file system**, e.g. **number of inodes and clusters** |
| 3 | **Inode bitmap** | per inode: occupied (1) or free (0) |
| 4 | **Cluster bitmap** | per cluster: occupied (1) or free (0) |
| 5 | **Inodes** | the inodes with metadata ($\geq 1$ inode per file/directory: type, UID/GID, privileges, size…) |
| 6 | **Data** | the file and directory contents, the **biggest part** |

### 4.2 ext2/3/4 block groups
- The clusters are combined into **block groups of the same size**. Each group manages its own metadata and free clusters.
- **Maximum size of a block group $= 8 \times \text{cluster size (in bytes)}$ clusters.** The block bitmap is one cluster, and every bit stands for one cluster.

> [!example]- Block group size
> - Cluster 4096 B → $8 \times 4096 =$ **32 768 clusters per group**.
> - $32\,768 \times 4096\,\text{B} = 134\,217\,728\,\text{B} =$ **128 MB per block group**.

- **Benefit (on HDDs):** the **inodes are physically close to the clusters they address**. This gives **shorter seek times and less fragmentation**. On flash storage the position doesn't matter.
- **Structure of one block group:**
  - The **first cluster of the file system** holds the **boot block** (1 KB) with the boot manager.
  - **Each block group contains a copy of the super block**, which improves data security.
  - The **descriptor table** holds the cluster numbers of the block bitmap and inode bitmap, and the number of free clusters and inodes in the group.
  - The **block bitmap** and **inode bitmap** are **one cluster each**.
  - The **inode table** holds the group's inodes.
  - The **rest** of the group holds data.

### 4.3 Looking inside a directory (hexdump, little-endian)
- Tools: `mkfs.ext4 /dev/sda1`, `mount`, `ls -lai`, then `debugfs /dev/sda1`. Inside debugfs, `imap <inode>` shows the group and block, and `dump testfolder testfolder.out` saves the directory file. Finally `hexdump -C` (or `od`) shows the bytes.
- **ext4 directory record layout:**

| Offset | Size | Field |
|---|---|---|
| 0x0 | 4 B | **inode number** |
| 0x4 | 2 B | **record length** |
| 0x6 | 1 B | **name length** |
| 0x7 | 1 B | **file type**: 0 unknown, **1 regular file**, **2 directory**, 3 char device, 4 block device, 5 FIFO, 6 socket, 7 symlink |
| 0x8 | string | **file name** |

> [!example]- Decoding `02 fd 05 00 14 00 0c 01 6c 69 65 73 …`
> x86 is **little-endian**: the **least significant byte comes first** (lowest address). Reverse multibyte fields before converting.
> - Inode: `02 fd 05 00` → `0x0005fd02` = **392450**. Check with `printf "%d\n" 0x0005fd02`.
> - Record length: `14 00` → `0x0014` = **20 bytes**.
> - Name length: `0c` = **12** → `liesmich.txt`.
> - Type: `01` = **regular file**.
>
> How to read a hexdump line: column 1 = **offset** in hex, column 2 = the bytes in hex (2 hex digits = 1 byte, 1 digit = 4 bits), column 3 = the same bytes as ASCII.

---

## 5. FAT file systems
> [!definition] File Allocation Table (FAT)
> A **table of fixed size** with **one entry for every cluster** of the file system. Each entry says whether the cluster is:
> - **free**, or the **medium is damaged** there; or
> - **occupied by a file**. Then it stores the **address of the next cluster** of the file, or marks it as the **last cluster**.
>
> → The clusters of a file form a **linked list (cluster chain)**. FAT was released in **1980 with QDOS** ("Quick and Dirty OS", later MS-DOS).

^def-file-allocation-table-fat

### 5.1 Structure
| Region | Content |
|---|---|
| **Boot sector** | executable x86 **machine code that starts the OS**, plus **file-system info**: block size of the device (512/1024/2048/4096 B), blocks per cluster, number of blocks, device name, FAT version |
| *(reserved blocks)* | optional, e.g. for the boot manager; not usable by the file system |
| **FAT 1** | one record per cluster (free/occupied → next) |
| **FAT 2 (copy)** | the FAT's consistency is essential, so a **backup copy** usually exists |
| **Root directory** | one entry per file/directory. FAT12/16: **directly behind the FAT with fixed size**, so the number of entries is **limited**. FAT32: **anywhere in the data region, variable size** |
| **Data region** | the actual data |

- **Root directory entry (32 bytes):** 8.3 name, attributes, creation time and date, last access, first cluster (high and low 16 bits), last modification, and **file size (4 bytes)**.

> [!warning] Why is 4 GB the maximum file size on FAT32?
> **Only 4 bytes are available for the file size** in the directory entry: $2^{32}\,\text{B} = 4\,\text{GB}$.

> [!definition] Typical FAT inconsistencies
> - **Lost clusters:** clusters marked occupied in the FAT that **no file's chain reaches**.
> - **Cross-linked clusters:** **two files' chains point to the same cluster**.

^def-typical-fat-inconsistencies

### 5.2 Versions
| | Released | Cluster number | Max. clusters | Cluster size | Limit / use today |
|---|---|---|---|---|---|
| **FAT12** | 1980 (QDOS) | 12 bit | $2^{12} =$ **4096** | 512 B – 4 KB | $4096 \times 4\,\text{KB} =$ **16 MB**; floppy disks only |
| **FAT16** | 1983 | 16 bit | $2^{16} - 12 =$ **65 524** (12 reserved) | 512 B – **256 KB** | mobile media **$\leq$ 2 GB** |
| **FAT32** | 1997 | 32 bit, **4 bits reserved** | $2^{28} =$ **268 435 456** | 512 B – 32 KB | **max file 4 GB**; mobile media $>$ 2 GB |
| **exFAT** | 2006 (royalty-free since 2019) | 32 bit | $2^{32} = 4\,294\,967\,296$ | 512 B – **32 MB** | **max file 16 EB ($2^{64}$ B)**; flash $>$ 32 GB; **fewer writes than journaling FS** |

- Names in FAT12/16/32 are **8.3 format** only: up to 8 characters for the name and 3 for the extension.
- FAT32 was introduced because HDDs grew and **clusters > 32 KB waste a lot of storage**.
- FAT16 cluster sizes: MS-DOS and Win 95/98/Me support **no clusters $>$ 32 KB**; Win 2000 to 10 support **none $>$ 64 KB**.
- In exFAT the root directory, like in FAT32, has **no fixed location**. It can grow and be fragmented, because its clusters are chained in the FAT.

### 5.3 VFAT and long file names
- **VFAT** (1997) is an extension of FAT12/16/32:
  - It supports names that **break the 8.3 format**, **up to 255 characters**, in **Unicode**.
  - Long names are split into up to **20 pseudo-directory records**. The **first 4 bits of the attribute field are 1** in those records.
  - OSs without LFN support **ignore** the pseudo records and show only the short name. This is a textbook case of **a new feature with backward compatibility**.
- VFAT and NTFS store a **unique 8.3 name for every file**. The rule for building it:
  1. Erase all **special characters and dots** inside the name.
  2. Convert **lowercase to uppercase**.
  3. Keep only the **first 6 characters**.
  4. Add **`~1`** before the dot.
  5. Keep the **first 3 characters after the (last) dot**.
  6. If the name already exists, use `~2`, `~3`, …

> [!example]- `A very long filename.test.pdf` → **`AVERYL~1.pdf`**

### 5.4 Reading a FAT32 boot sector (slide example, 35 MB image)
- Made with `dd if=/dev/zero of=fat32.dd bs=1024000 count=34`, then `mkfs.vfat -F 32`, then `mount -o loop`.
- Boot sector fields (decimal offsets, little-endian):
  - 11–12: `00 02` = **512 B/sector**
  - 13: `01` = 1 sector/cluster
  - 14–15: `20 00` = **32 reserved sectors**
  - 16: `02` = **2 FAT copies**
  - 36–39: `0B 02 00 00` = **523 sectors per FAT**
  - 44–47: root directory in **cluster 2**
  - 48–49: FSInfo in sector 1
  - 50–51: boot sector backup in sector 6
- Each **directory record is 32 bytes**.
  - An LFN record comes first, then the 8.3 record.
  - In the example, the first cluster is `03 00` → cluster 3 and the size is `10 00 00 00` → **16 bytes** ("Betriebssysteme" + line feed).

---

## 6. Journaling
> [!definition] Problem and solution
> **Problem:** a crash during a write leaves the file system possibly **inconsistent**, so it must be checked. On many-GB file systems the check can take **hours or days**, and **skipping it can cause data loss**.
> **Solution:** a **journal**. Write operations are **collected in the journal before being committed** to the file system. At fixed intervals the journal is closed and the operations are carried out.
> - **Advantage:** after a crash, **only the files (clusters) and metadata that have a record in the journal must be checked**.
> - **Drawback:** **more write operations**, because changes go to the journal first and then to the file system.

^def-problem-and-solution

| Variant | What is journaled | Advantage | Drawback | Where |
|---|---|---|---|---|
| **Metadata journaling (write-back)** | **only metadata (inode)** changes; clusters are written later by `sync()` | consistency check takes **a few seconds**; fast | only **metadata** is consistent → **data loss still possible** | optional in ext3/4, ReiserFS; **NTFS and XFS: only this** |
| **Full journaling** | **metadata and file clusters** | **consistency of the files** is ensured | **every write is done twice** | optional in ext3/4, ReiserFS |
| **Ordered journaling** (compromise) | only metadata, but **file data is written to the FS first, then the metadata goes into the journal** | check in seconds, **speed like metadata journaling** | only metadata is guaranteed. On a crash with incomplete transactions, **new files and appended data are lost** (clusters not yet assigned to inodes); **overwritten files may be inconsistent** with no old copy | **default in ext3/4 and ReiserFS; the only option in JFS** |

- `sync()` commits the **page cache** (also called buffer cache) to the HDD/SSD.
- The trade-off in one line: **high data security vs. high write speed**.

> [!warning] True/false traps
> - "The journal **reduces** the number of writes" → **false**, it increases them.
> - "With journaling, **data loss is impossible**" → **false**.
> - "Journaling narrows down the data to check" → **true**.
> - "Metadata + contents journaled → all writes twice" → **true**.

---

## 7. Extents
- **Problem:** with block addressing the **overhead grows with file size** (indirect clusters, [[#3. Block addressing (ext2/3, Minix, ReiserFS, Reiser4)|§3]]).
- **Extent** = a large area of a file mapped to a **contiguous area of clusters** on the device. It is described by **3 values**:
  1. **start of the area in the file** (cluster number within the file);
  2. **size of the area** (in clusters);
  3. **number of the first cluster on the storage device**.
- → **Less overhead** than listing every cluster.
- Used by **JFS, XFS, btrfs, ext4** (Linux) and **NTFS** (Windows).

> [!example]- ext4: same 60 bytes, much more reach
> - ext2/3: $15$ fields $\times\ 4\,\text{B} = 60\,\text{B}$ → **12 direct** clusters = **48 KB** at 4 KB clusters.
> - ext4 reuses the 60 B as an **extent header (12 B) + $4$ extents $\times$ 12 B**.
>   - An initialized extent holds up to $2^{15} = 32\,768$ clusters $\times\ 4\,\text{KB} =$ **128 MB**.
>   - 4 extents → **512 MB** directly addressed.
>   - The 16-bit length field encodes both the count and the state: values $\leq 32\,768$ mean initialized; larger values mean **unwritten**, and the length is $\text{value} - 32\,768$.
> - More than 4 extents → ext4 builds an **extent tree**, analogous to indirect addressing.
> - Maximum ext4 partition: $2^{48}$ cluster numbers $\times\ 4096\,\text{B} =$ **1 EB**.

### 7.1 NTFS
- **Versions:**
  - 1.0: NT 3.1 (1993)
  - 1.1: NT 3.5/3.51
  - 2.x: NT 4.0 to SP3
  - 3.0: NT 4.0 SP3/2000
  - 3.1: XP to 10
- **Features:**
  - **quotas** (3.x);
  - transparent **compression**;
  - transparent **encryption** (Triple-DES, AES; 2.x);
  - security on **file and directory level**;
  - names up to **255 Unicode characters**, plus an **8.3 name** for MS-DOS compatibility (like VFAT).
- **Cluster size:** 512 B to 64 KB, and up to 2 MB since Win 10 v1709.
- **Maximum file and partition size:** up to **8 PB**, depending on version and cluster size (4 KB clusters → 16 TB; 64 KB → 256 TB).
- **Master File Table (MFT):**
  - It holds the files' **references to their clusters** and the **metadata** (size, type, creation and modification dates).
  - **Small files $\leq$ 900 bytes are stored directly in the MFT.**
  - **12.5 % of the partition** is reserved for the MFT by default. When that is full, the MFT grows into free space and **can fragment** (no harm on flash).
  - So "because of the MFT, fragmentation cannot occur" is **false**.
- **Data runs** = NTFS extents, with 3 values: **VCN** (Virtual Cluster Number = start in the file), **number of clusters**, **LCN** (Logical Cluster Number = first cluster on the device).
- A **directory** is an MFT entry whose content is the **numbers of the MFT entries** of its files.

---

## 8. Copy-on-write (COW), the most advanced concept
- Writes **do not modify or erase** existing content. **Modified data is written into free clusters**, and **afterwards the metadata is changed** to point to the new version.
- → **Older versions are preserved** and can be restored. **Data security is better than with journaling.**
- **Snapshots** are possible **without delay**, because they only need a metadata change.
- Examples: **ZFS, btrfs, ReFS** (Resilient File System).

> [!warning] Sheet question 29 (two answers correct)
> When a file in a COW file system is modified, the old clusters are **preserved (not changed)** and **copied into new clusters, where the modifications are made**.

---

## 9. Page cache (buffer cache)
- The OS keeps a **page cache in main memory**.
  - A read first looks in the cache. On a miss, the file is loaded into the cache.
  - The cache is never as big as all data, so rarely used data is replaced.
  - Modified data must be **written back** at some point.
  - **Optimal use is impossible**, because accesses are **non-deterministic**.
- **Write-back** is the default: writes are **not passed down immediately**.
  - **Benefit:** better system performance.
  - **Drawback:** a **crash can cause inconsistencies**.
- Implementations:
  - DOS/Win $\leq$ 3.11: **Smartdrive**.
  - Later Windows: the **Cache Manager**.
  - **Linux buffers as much as there is free RAM.** `free -m` shows it in the **buff/cache** column.
- **Write-through** cannot be switched on globally in Linux. You can get it per application or file system, which is useful only for a DBMS with its own cache, memory-like devices or RAM disks, or benchmarking:
  - `open()` with **`O_DIRECT` + `O_SYNC`** bypasses the page cache and flushes immediately;
  - mount option **`-o sync`** (ext2, ext3, FAT, VFAT, UFS);
  - mount option **`dax`** (ext2, ext4, XFS; needs persistent memory, pmem);
  - FUSE **direct-io** mode;
  - Windows `CreateFileA` with **`FILE_FLAG_WRITE_THROUGH` + `FILE_FLAG_NO_BUFFERING`**.

> [!warning] "Modern file systems are so efficient that OS buffering is no longer common" → **false**.

---

## 10. Fragmentation and defragmentation
- **A cluster belongs to only one file.** A file bigger than a cluster is spread over several clusters.
- **Fragmentation:** **logically related clusters are not physically next to each other.**
  - On HDDs this costs head movements (seek times).
  - **On SSDs the position doesn't matter** for latency.
- **Writing always leads to fragmentation.**
- **Defragmentation result:** logically related clusters are placed **physically close/contiguous**.

> [!definition] The five "discoveries"
> 1. Defragmentation mainly accelerates **continuous forward reading**, because no seek times occur.
> 2. It **may be useful for single-tasking OSs** (e.g. MS-DOS), where the one program waits on I/O, but these are rare.
> 3. In **multitasking** OSs, apps **almost never read large amounts of data in a row**: other apps interleave requests, and the OS **reads ahead** into the cache anyway.
> 4. Defragmentation has **mainly a benchmark effect**; on Linux it has almost no positive effect (tools like `defragfs` exist but are rarely recommended).
> 5. **Enlarging the file-system cache brings better results than defragmentation.**
>
> → It **only makes sense when seek times are huge** (HDD, and an OS that caches little).

^def-the-five-discoveries

---

## ✍️ Practice (exercise sheet 6, answers hidden)
> [!question]- 1. What information do inodes store? Name three metadata examples.
> A file's **metadata except the file name**, plus the references to its clusters. Examples: **size, UID/GID, permissions, date**.

> [!question]- 2. What is a cluster?
> The unit file systems address (not device blocks). **Each file occupies an integer number of clusters.**

> [!question]- 3. How does ext2/3 (no extents) address more than 12 clusters?
> **Indirectly**, via clusters that contain **only cluster numbers** (single, double and triple indirect).

> [!question]- 4. How are directories implemented in Linux, and why is moving a large file within a file system always faster than copying it?
> A directory is a file containing **names and inode numbers**. **Moving** = delete a line in the old directory + add a line in the new one. **Copying** = a new inode + duplicating the whole content.

> [!question]- 5. One advantage and one drawback of small clusters compared with large ones?
> **Advantage:** less capacity lost to internal fragmentation. **Drawback:** more overhead for large files.

> [!question]- 6. Do DOS/Windows file systems differentiate upper and lower case? UNIX?
> DOS/Windows: **No**. UNIX: **Yes**.

> [!question]- 7. Do modern OSs use a RAM cache for stored data? Write-back or write-through? One benefit and one drawback?
> **Yes; write-back.** Benefit: **better performance**. Drawback: **a crash may cause inconsistencies**.

> [!question]- 8. Absolute or relative: `/var/log/messages`, `BTS_Vorlesung/Vorlesung_05/bts_slides_05_en.tex`, `Documents/MasterThesis/thesis.tex`, `/home/<username>/Mail/inbox/`?
> **Absolute, relative, relative, absolute.** Absolute = complete path from the root; relative = doesn't start at the root.

> [!question]- 9. What do the boot sector (boot block) and the super block store?
> **Boot block:** executable machine code (the **boot loader**) that starts the OS; in FAT12/16/32 also file-system info. **Super block:** info about the file system, e.g. **number of inodes and clusters**.

> [!question]- 10. Why does ext2/3 combine clusters into block groups?
> So the **inodes (metadata) are physically close to the clusters they address** → shorter seeks, less fragmentation (HDD).

> [!question]- 11. What is the FAT and what does it store?
> A **fixed-size table** with **one entry per cluster**: free / damaged, or occupied, in which case it holds the **address of the next cluster** of the file or marks the **last cluster**.

> [!question]- 12. Objective and benefit of the journal?
> Write operations are **collected in the journal before being committed**. After a crash, **only the clusters and metadata that have a journal record must be checked**.

> [!question]- 13. The three values of an extent? The benefit over direct addressing? One Linux and one Windows FS with extents?
> **Start in the file, size in clusters, first cluster on the device.** Benefit: **only 3 values instead of many cluster numbers → less overhead**. Linux: **JFS, XFS, btrfs, ext4**. Windows: **NTFS**.

> [!question]- 14. In a COW file system the old clusters that need modifying are… (overwritten / preserved / copied into new clusters where changes are made / erased by removing the address in the inode)
> **Preserved (not changed)** and **copied into new clusters, where the modifications are made**.

> [!question]- 15. Result of defragmenting? What does it accelerate most? When is it useful?
> Logically related clusters are placed **physically close** to each other. It accelerates **continuous forward reading** (no seeks, HDD). Useful **only if seek times are huge**.

> [!question]- 16. True or false: (a) inodes store all metadata (b) FSs address clusters, not blocks (c) smaller clusters → more overhead for large files (d) bigger clusters → less capacity lost to internal fragmentation (e) file extensions were always significant in UNIX (f) OS buffering is no longer common (g) absolute paths go from the root (h) the separator is identical for all OSs
> (a) **F** (b) **T** (c) **T** (d) **F** (e) **F** (f) **F** (g) **T** (h) **F**

> [!question]- 17. True or false: (a) block groups place inodes near their clusters (b) the FAT has one entry per cluster (c) because of the MFT, NTFS can't fragment (d) the journal reduces writes (e) journaling narrows down what is checked (f) with journaling, data loss is impossible (g) journaling metadata + contents → all writes twice (h) extents cause less overhead than block addressing
> (a) **T** (b) **T** (c) **F** (d) **F** (e) **T** (f) **F** (g) **T** (h) **T**

> [!question]- 18. FAT12 uses 12-bit cluster numbers and at most 4 KB clusters. What is the maximum file system size? Why is a FAT32 file at most 4 GB?
> $2^{12} \times 4\,\text{KB} =$ **16 MB**. FAT32: the directory entry has **only 4 bytes for the file size** → $2^{32}\,\text{B} = 4\,\text{GB}$.

> [!question]- 19. Cluster size 4096 B. How many clusters can an ext block group hold, and how big is it?
> $8 \times 4096 =$ **32 768 clusters** $\times$ 4 KB = **128 MB**.

> [!question]- 20. A directory record starts with `03 fd 05 00 14 00 09 01`. Inode number, record length, name length, type?
> Little-endian: inode `0x0005fd03` = **392451**; record length `0x0014` = **20 B**; name length **9** (`file2.txt`); type **1 = regular file**.

> [!question]- 21. Short 8.3 name for `A very long filename.test.pdf`?
> **`AVERYL~1.pdf`**: special characters and dots removed, uppercase, first 6 characters, `~1`, first 3 characters after the dot.

> [!question]- 22. Compare metadata, full and ordered journaling (what's journaled, pro, con, who uses it).
> **Metadata:** only inodes; check in seconds; data loss possible; NTFS, XFS. **Full:** metadata and data; files consistent; every write twice. **Ordered:** only metadata, but data is written first; fast and checks in seconds; new or appended data can be lost and overwritten files can be inconsistent; default in ext3/4 and ReiserFS, the only option in JFS.

> [!question]- 23. Shell (sed): name one use of sed. Indent every line of `sedtest.txt` (Line 1 … Line 6) with spaces; print lines 2–5; delete every second line.
> sed **parses and transforms text**. `sed "s/^/   /" ~/sedtest.txt` · `sed -n "2,5p" ~/sedtest.txt` · `sed "n;d;" ~/sedtest.txt`

> [!question]- 24. Shell (sed): remove all HTML tags from `htmlcode.html`; replace all umlauts and ß in `umlaute.txt`.
> `sed -e "s/<[^>]*>//g" ~/htmlcode.html`
> `sed -e "s/ä/ae/g;s/Ä/Ae/g;s/ö/oe/g;s/Ö/Oe/g;s/ü/ue/g;s/Ü/Ue/g;s/ß/ss/g" ~/umlaute.txt`

> [!question]- 25. Shell (awk), on lines like `Schalke - Bochum 3 : 2 61500 spectators`: name one use of awk. Matches with > 35000 spectators? Matches with < 50000 spectators where the home team won? Total goals per game? City with the most spectators?
> awk is for **text processing, data extraction and reporting**. Fields: `$1` home, `$2` `-`, `$3` guest, `$4` home goals, `$5` `:`, `$6` guest goals, `$7` spectators.
> - `awk '$7 > 35000' ~/bundesliga_08_0405.txt` → Schalke, Dortmund, Bremen
> - `awk '$4 > $6 && $7 < 50000' ~/bundesliga_08_0405.txt` → Leverkusen–Hamburg, Wolfsburg–Mönchengladbach
> - `awk '{print $4+$6 " " $1 $2 $3}' ~/bundesliga_08_0405.txt`
> - `awk -v max=0 'max<$7 {max=$7; city=$1} END{print "The most spectators were in", city, "("max")"}' ~/bundesliga_08_0405.txt` → Dortmund (73500)

## ✅ Can I…?
- [ ] define a file system, absolute and relative path names, and say which OSs are case-sensitive
- [ ] explain clusters and the **cluster-size trade-off**, and compute the waste for a given file
- [ ] say what an **inode** stores (not the name!), how a **directory** works, and why `mv` beats `cp`; explain `df -i`
- [ ] explain **block addressing** (12 direct + indirect) and why its overhead grows
- [ ] list the **6 Minix areas** and the parts of an **ext block group**; compute the block-group size
- [ ] decode a **little-endian** directory record
- [ ] explain the **FAT** (cluster chain, FAT copy, root directory), lost and cross-linked clusters, and the FAT12/16/32/exFAT table, including the **4 GB** reason
- [ ] explain **VFAT** LFNs and build an **8.3 short name**
- [ ] compare **metadata / full / ordered journaling**
- [ ] name the **3 extent values**, the ext4 48 KB vs. 512 MB example, and NTFS **MFT / data runs (VCN, LCN)**
- [ ] explain **COW** and snapshots, the **page cache** (write-back; ways to get write-through), and the **5 defragmentation discoveries**
- [ ] write the sheet's **sed** and **awk** one-liners from memory

## 🔗 Sources
Slides: [bts_WS2627_slideset_06_en.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Slides/bts_WS2627_slideset_06_en.pdf) · Sheet 6 + solution · Previous: [[OS 05 Memory Management]] · Next: [[OS 07 Processes and Process Management]] · [[OS Calculations]] · [[OS Shell Reference]]
