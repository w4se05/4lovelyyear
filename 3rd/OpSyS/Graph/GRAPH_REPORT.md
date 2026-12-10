---
title: Operating Systems knowledge graph report
course: Operating Systems
type: graph-report
up: "[[00 OpSys Plan]]"
tags:
  - os
  - graph
---

# Graph Report - os-graph  (2026-12-01)

## Corpus Check
- Corpus is ~41,506 words - fits in a single context window. You may not need a graph.

## Summary
- 451 nodes · 829 edges · 20 communities (19 shown, 1 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 51 edges (avg confidence: 0.79)
- Token cost: 264,131 input · 0 output

## Community Hubs (Navigation)
- File Systems (FAT, ext, NTFS)
- Synchronization, Deadlocks, IPC
- Virtualization and Containers
- OS History and Features
- Processes and Memory Layout
- Paging and Page Replacement
- CPU Scheduling
- Kernel Architectures
- Von Neumann and CPU Basics
- RAID Levels
- Disk Geometry and Addressing
- Flash and SSD Hardware
- Linux Boot Process
- Memory Hierarchy
- What an OS Is
- Flash Cell Types and Wear
- Device Types and Storage Tiers
- HDD Timing
- Links and Inodes
- File Permissions

## God Nodes (most connected - your core abstractions)
1. `OS 07 Processes and Process Management` - 49 edges
2. `OS 06 File Systems` - 46 edges
3. `OS 09 Synchronization, Deadlocks and IPC` - 46 edges
4. `OS 10 Virtualization` - 41 edges
5. `OS 08 Scheduling` - 34 edges
6. `RAID` - 12 edges
7. `Virtualization` - 12 edges
8. `System Call` - 11 edges
9. `Solid State Drive` - 10 edges
10. `Page Replacement Strategies` - 10 edges

## Surprising Connections (you probably didn't know these)
- `Multi-user Operation` --semantically_similar_to--> `Multi-user OS`  [INFERRED] [semantically similar]
  OS 01 Fundamentals and Generations.md → OS 02 Classifications, Kernels and Booting.md
- `Multitasking` --semantically_similar_to--> `Multitasking`  [INFERRED] [semantically similar]
  OS 01 Fundamentals and Generations.md → OS 02 Classifications, Kernels and Booting.md
- `Master Boot Record` --conceptually_related_to--> `Sector`  [INFERRED]
  OS 02 Classifications, Kernels and Booting.md → OS 04 HDD, SSD and RAID.md
- `Paging` --conceptually_related_to--> `Flash Pages and Blocks`  [AMBIGUOUS]
  OS 05 Memory Management.md → OS 04 HDD, SSD and RAID.md
- `Copy-on-Write` --semantically_similar_to--> `fork()`  [INFERRED] [semantically similar]
  OS 06 File Systems.md → OS 07 Processes and Process Management.md

## Hyperedges (group relationships)
- **Linux Boot Sequence** — os_02_classifications_kernels_and_booting_firmware, os_02_classifications_kernels_and_booting_post, os_02_classifications_kernels_and_booting_boot_loader, os_02_classifications_kernels_and_booting_initramfs, os_02_classifications_kernels_and_booting_root_file_system, os_02_classifications_kernels_and_booting_init, os_02_classifications_kernels_and_booting_getty [EXTRACTED 1.00]
- **Three Ways to Read Data from I/O Devices** — os_03_computer_architecture_io_and_storage_busy_waiting, os_03_computer_architecture_io_and_storage_interrupt_driven_i_o, os_03_computer_architecture_io_and_storage_direct_memory_access [EXTRACTED 1.00]
- **Page Replacement Strategies** — os_05_memory_management_opt, os_05_memory_management_lru, os_05_memory_management_lfu, os_05_memory_management_fifo, os_05_memory_management_clock_algorithm, os_05_memory_management_random_replacement, os_05_memory_management_ttl [EXTRACTED 1.00]
- **Coffman deadlock conditions** — os_09_synchronization_deadlocks_and_ipc_mutual_exclusion, os_09_synchronization_deadlocks_and_ipc_hold_and_wait, os_09_synchronization_deadlocks_and_ipc_no_preemption, os_09_synchronization_deadlocks_and_ipc_circular_wait [EXTRACTED 1.00]
- **UNIX process creation via fork + exec** — os_07_processes_and_process_management_fork_, os_07_processes_and_process_management_exec_, os_07_processes_and_process_management_process_creation, os_07_processes_and_process_management_process_forking, os_07_processes_and_process_management_process_chaining [EXTRACTED 1.00]
- **Ring placement across virtualization variants** — os_10_virtualization_full_virtualization, os_10_virtualization_paravirtualization, os_10_virtualization_hardware_assisted_virtualization, os_10_virtualization_x86_rings, os_10_virtualization_ring_1 [EXTRACTED 1.00]

## Communities (20 total, 1 thin omitted)

### Community 0 - "File Systems (FAT, ext, NTFS)"
Cohesion: 0.09
Nodes (46): OS 06 File Systems, 8.3 Short Name, Absolute Path Name, Block Addressing, Block Group, Boot Block, Cluster, Cluster Bitmap (+38 more)

### Community 1 - "Synchronization, Deadlocks, IPC"
Cohesion: 0.10
Nodes (44): OS 09 Synchronization, Deadlocks and IPC, Anonymous Pipe, Available Resource Vector, Binary Semaphore, Circular Wait, Coffman Conditions, Critical Section, Current Allocation Matrix (+36 more)

### Community 2 - "Virtualization and Containers"
Cohesion: 0.10
Nodes (43): Interrupt, Kernel Mode, OS 10 Virtualization, AMD-V, Application Virtualization, Bytecode, chroot, Containers (+35 more)

### Community 3 - "OS History and Features"
Cohesion: 0.06
Nodes (32): Batch Files and Shell Scripts, File Systems for Quasi-simultaneous Access, Fixed Partitions, Fourth Generation, Generations of Computer Systems, Generative AI, Intuitive User Interfaces, Multi-user Operation (+24 more)

### Community 4 - "Processes and Memory Layout"
Cohesion: 0.10
Nodes (42): OS 07 Processes and Process Management, Blocked Queue, BSS, Data Segment, exec(), Five-State Model, fork(), Fork Bomb (+34 more)

### Community 5 - "Paging and Page Replacement"
Cohesion: 0.07
Nodes (35): Swapping, init, systemd, User Mode, Dirty Bit, HDD Cache, Access Violation, Belady's Anomaly (+27 more)

### Community 6 - "CPU Scheduling"
Cohesion: 0.11
Nodes (38): Dispatcher, Nice Value, Process Switch, Scheduler, OS 08 Scheduling, chrt, Completely Fair Scheduler, CPU Time (+30 more)

### Community 7 - "Kernel Architectures"
Cohesion: 0.08
Nodes (29): Distributed Systems, Fifth Generation, Multicore Processors, Virtualization, Context Switch, Distributed OS, glibc, GNU HURD (+21 more)

### Community 8 - "Von Neumann and CPU Basics"
Cohesion: 0.08
Nodes (32): Conditional Jump, ENIAC, First Generation, John von Neumann, Konrad Zuse, Separation of Memory and CPU, Stored Program, Universal Computer (+24 more)

### Community 9 - "RAID Levels"
Cohesion: 0.15
Nodes (16): Backup, Dedicated Parity Drive, Hamming Code, Hardware RAID, Host RAID, mdadm, RAID 0, RAID 1 (+8 more)

### Community 10 - "Disk Geometry and Addressing"
Cohesion: 0.27
Nodes (9): BIOS, CHS Addressing, CHS Capacity Limit, Cluster, Cylinder, Logical Geometry, Platter, Sector (+1 more)

### Community 11 - "Flash and SSD Hardware"
Cohesion: 0.31
Nodes (9): Flash Memory, Secondary Storage, Storage Without Moving Parts, Flash Cell, Flash Pages and Blocks, Floating Gate, Fowler-Nordheim Tunnelling, NAND Flash (+1 more)

### Community 12 - "Linux Boot Process"
Cohesion: 0.25
Nodes (7): Boot Loader, Boot Process, EFI System Partition, getty, GRUB, Master Boot Record, Root File System

### Community 13 - "Memory Hierarchy"
Cohesion: 0.28
Nodes (8): Firmware, POST, Cache, DRAM, Main Memory, Primary Storage, Random Access, SRAM

### Community 14 - "What an OS Is"
Cohesion: 0.29
Nodes (7): Kernel, Operating System, Practical Computer Science, System Processes, System Software, Technical Computer Science, User Processes

### Community 15 - "Flash Cell Types and Wear"
Cohesion: 0.29
Nodes (7): Flash File Systems, MLC, Program/Erase Cycles, QLC, SLC, TLC, Wear Levelling

### Community 16 - "Device Types and Storage Tiers"
Cohesion: 0.33
Nodes (6): Block Devices, Character Devices, Device Controller, Near-line Storage, Off-line Storage, Tertiary Storage

### Community 17 - "HDD Timing"
Cohesion: 0.33
Nodes (5): Access Time, Average Rotational Latency, Average Seek Time, Latency Gap, Read/Write Head

### Community 18 - "Links and Inodes"
Cohesion: 0.67
Nodes (3): Hard Link, Inode, Symbolic Link

## Ambiguous Edges - Review These
- `Flash Pages and Blocks` → `Paging`  [AMBIGUOUS]
  OS 05 Memory Management.md · relation: conceptually_related_to

## Knowledge Gaps
- **69 isolated node(s):** `System Software`, `User Processes`, `Practical Computer Science`, `Technical Computer Science`, `Conditional Jump` (+64 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 71 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `OS 07 Processes and Process Management` connect `Processes and Memory Layout` to `File Systems (FAT, ext, NTFS)`, `Virtualization and Containers`, `CPU Scheduling`?**
  _High betweenness centrality (0.096) - this node is a cross-community bridge._
- **What connects `System Software`, `User Processes`, `Practical Computer Science` to the rest of the system?**
  _69 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `File Systems (FAT, ext, NTFS)` be split into smaller, more focused modules?**
  _Cohesion score 0.09178743961352658 - nodes in this community are weakly interconnected._
- **Why does `OS 09 Synchronization, Deadlocks and IPC` connect `Synchronization, Deadlocks, IPC` to `Virtualization and Containers`, `CPU Scheduling`?**
  _High betweenness centrality (0.080) - this node is a cross-community bridge._
- **Should `Synchronization, Deadlocks, IPC` be split into smaller, more focused modules?**
  _Cohesion score 0.10253699788583509 - nodes in this community are weakly interconnected._
- **Why does `OS 06 File Systems` connect `File Systems (FAT, ext, NTFS)` to `Processes and Memory Layout`?**
  _High betweenness centrality (0.076) - this node is a cross-community bridge._

### Low-confidence Hints
_AMBIGUOUS edges — the extractor was unsure. Verify before acting on these._

- **What is the exact relationship between `Flash Pages and Blocks` and `Paging`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._