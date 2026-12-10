---
title: Every shell command and script pattern from exercise sheets 1–10
course: Operating Systems
type: practice
up: "[[00 OpSys Plan]]"
tags:
  - os
  - practice
  - shell
---

# OS Shell Reference — sheets 1–10

> [!abstract] How to use this page
> Each sheet ends with a shell exercise, and the exam can ask you to **write a command or a short script on paper**.
> - **Part A** is the command dictionary, grouped by task.
> - **Part B** holds the script building blocks (if, test, loops, case, select, functions, arithmetic).
> - **Part C** lists every sheet's task with its solution, so you can drill them in order.
>
> On paper, write the **shebang**, quote variables (`"$1"`) and remember the **spaces inside `[ … ]`**.

---

## Part A — Command dictionary

### A1. Files and directories
| Task | Command |
|---|---|
| manual page | `man ls` |
| current directory | `pwd` |
| create directory / parent dirs too | `mkdir dir` · `mkdir -p a/b/c` |
| change directory / home / up | `cd dir` · `cd ~` · `cd ..` |
| list (long, hidden, inode, human sizes) | `ls -l` · `ls -a` · `ls -i` · `ls -lh` · `ls -lai` |
| empty file / set modification time | `touch f` · `touch -t YYYYMMDDhhmm f` |
| guess file content | `file f` |
| print / concatenate | `cat f` · `cat a b > c` |
| first / last lines | `head -n 1 f` · `tail -n 5 f` |
| copy / move-rename / delete | `cp a b` · `mv a b` · `rm f` · `rm -rf dir` · `rm -rfv dir/*` (verbose) |
| delete an empty directory | `rmdir dir` |
| hard link / symbolic link | `ln orig hard` · `ln -s orig sym` (`ls -li`: a hard link has the **same inode**) |
| count characters / words / lines | `wc -m f` · `wc -w f` · `wc -l f` |
| disk usage, free inodes, RAM and page cache | `df -h` · `df -i` · `free -m` |

### A2. Output and redirection
| Task | Command |
|---|---|
| print text with escapes | `echo -e "Line1\nLine2"` · `echo -n "no newline"` |
| overwrite / append to a file | `> file` · `>> file` |
| error output to stderr | `echo "Error" >&2` |
| pipe into the next command | `cmd1 \| cmd2` |
| run the next command only on success | `cmd1 && cmd2` |
| command substitution | `` `date` `` or `$(date)` |

### A3. Permissions and users
| Task | Command |
|---|---|
| change permissions (octal / symbolic) | `chmod 644 f` · `chmod u+x f` · `chmod u-r f` |
| octal digits | r = 4, w = 2, x = 1 → `rwxr-x---` = **750**, `rw-r-----` = **640**, 751 = `rwxr-x--x` |
| default mask for new files | `umask 222` → new files `r--r--r--`; restore with `umask 022` |
| owner / group of a file | `chown user f` · `chgrp group f` |
| users and groups | `adduser`/`useradd` · `deluser`/`userdel` · `usermod` · `groups user` · `groupadd` · `groupdel` · `groupmod` · `passwd` · `whoami` |

### A4. Processes
| Task | Command |
|---|---|
| list processes / full / process tree | `ps` · `ps -eFw` · `ps -f` · `pstree` |
| foreground / background | `fg` · `bg` · `cmd &` |
| send a signal / kill by name | `kill PID` · `kill -SIGSTOP PID` (19) · `kill -SIGCONT PID` (18) · `killall name` |
| priority of a new process / change it | `nice -n 10 cmd` · `renice 5 -p PID` (−20 = highest, 19 = lowest) |
| replace the shell with a command | `exec ps -f` |
| run on one CPU core | `taskset --cpu-list 1 ./prog` |
| scheduling policy | `chrt -p PID` |
| IPC objects: list / remove | `ipcs` (`-m` shm, `-q` queues, `-s` semaphores) · `ipcrm -m ID` |
| open pipes, sockets, files | `lsof \| grep pipe` · `netstat -n` · `/proc/<PID>/fd` |
| program segment sizes | `size /bin/cat` |

### A5. Text processing
| Task | Command |
|---|---|
| search lines (regex) | `grep -e "^datei" f` · `ls -1 \| grep -e "cd"` |
| sort: default / by field / numeric descending | `sort f` · `sort -k2.3 f` (field 2, character 3) · `sort -k3 -nr f > out` |
| translate lower → upper | `tr '[:lower:]' '[:upper:]'` |
| **sed**: substitute, print lines, delete lines | `sed "s/^/   /" f` · `sed -n "2,5p" f` · `sed "n;d;" f` · `sed -e "s/<[^>]*>//g" f` |
| **awk**: filter, compute, aggregate | `awk '$7 > 35000' f` · `awk '{print $4+$6 " " $1 $2 $3}' f` · `awk -v max=0 'max<$7 {max=$7; city=$1} END{print city, max}' f` |
| format columns | `column -t` |

### A6. Globbing (filename wildcards)
| Pattern | Matches |
|---|---|
| `*` | any string, including empty |
| `?` | exactly one character |
| `[cz]` · `[2-5]` · `[!34]` | one of c/z · a digit 2–5 · anything except 3 or 4 |
| examples | `ls datei*` · `ls *cd*` · `ls cdata[2-5].sav` · `ls ??[cz]*` · `ls a*c*t` · `ls datei[!34][!0]*` |
| grep equivalents | `^` = start, `$` = end, `.` = any char, `.*` = any string, `\{2\}` = exactly twice, `[^3-4]` = not 3–4 |

### A7. Time-based execution
- **cron** (`crontab -e` edit · `-l` list · `-r` remove; set the editor with `export EDITOR=/usr/bin/nano`).
- Fields: **minute hour day-of-month month weekday command**.
  - Weekday 0 = Sunday; **`1-5` = Mon–Fri**.
  - **`*/3`** = every 3; commas separate several values.
  - Escape **`%` as `\%`**.
  - One line, max 1024 characters, `#` for comments.

| Example | Meaning |
|---|---|
| `25 1 * * 2 rm -rfv ~/NotImportant/* >> ~/EraseLog.txt` | Tuesdays at 01:25 |
| `*/3 14 * 11 2 date >> Datum.txt` | every 3 minutes, 14:00–14:59, Tuesdays in November |
| `15 6 * * 1-5 /path/backup.sh >> /tmp/Backup-Log.txt` | weekdays at 06:15 |

- **at** runs a job once: `at 1723 today` then `ps -r`, or `at 0815 DEC 24` then `echo "It's christmas!"`; end the input with **Ctrl+D**.

### A8. Environment, aliases, archives, data
| Task | Command |
|---|---|
| environment variable: set / print / delete | `export VAR1=Testvariable` · `printenv VAR1` / `echo $VAR1` · `unset VAR1` |
| alias: create / list / remove | `alias zeit="time ls -l /dev \| wc -l"` · `alias` · `unalias zeit` |
| tar + bzip2 | `tar -cjvf name.tar.bz2 dir` (c create, j bzip2, v verbose, f file) |
| other compressors | `zip -r f.zip f` · `gzip -c f > f.gz` · `bzip2 -zk f` · `rar a f.rar f` · `arj a f.arj f` |
| file of zeros | `dd if=/dev/zero of=file bs=512 count=1` |
| random number | `$RANDOM` (0–32767) · `expr $RANDOM % $MAX` |
| date pieces | `date +%Y_%m_%d` · `date +%d.%m.%Y\ ---\ %X` |
| zero-padded number | `printf "%04u" $i` → 0007 |

---

## Part B — Script building blocks
```bash
#!/bin/bash
# $1, $2 … = command-line arguments · $# = their count · $? = return value of the last command
read -p "Zahl1: " zahl1                 # read input into a variable
x=`expr $a + $b`        # arithmetic with expr (spaces required; escape * as \*)
x=$((a + b))            # arithmetic, bash style
```

**Comparisons inside `[ ]` (spaces around the brackets!):**

| Numbers | Strings | Files |
|---|---|---|
| `-eq -ne -gt -ge -lt -le` | `==` `!=` `-z` (empty) | `-e` exists · `-f` regular file · `-d` directory · `-L` symlink · `-S` socket · `-p` named pipe · `-r/-w/-x` readable / writable / executable |
- Combine with `[[ $MAX -ge 10 && $MAX -le 32767 ]]`, or `[ … ] && [ … ]`; negate with `[ ! -f $f ]`.

```bash
if [ $a -eq $b ]; then …; elif [ $a -gt $b ]; then …; else …; fi

case $OPERATOR in
  +)  … ;;
  \*) … ;;          # * must be escaped
  *)  echo "Falsche Eingabe" >&2; exit 1 ;;
esac

while [ $i -lt $1 ]; do i=`expr $i + 1`; …; done
while [ true ]; do …; sleep 10; done        # endless loop, leave with exit / break
for i in {0..9999}; do …; done
for (( i=1; i<=$N; i+=1 )); do …; done
for file in image[0-9][0-9][0-9][0-9].jpg; do …; done

select auswahl in ZIP GZ Beenden; do … ; done   # numbered menu

add() { ERGEBNIS=`expr $OPERAND1 + $OPERAND2`; }  # function
. funktionen.bib                                   # load a function library (source)
```

---

## Part C — Sheet tasks, in order (answers hidden)
### Sheet 1
> [!question]- Create `~/BTS` and an empty `File1.txt` in it; show its size; set its time to your birth date; create a two-line `File2.txt` and print its first line; append it to `File1.txt`; copy both into `~/BTS_new_semester`; delete `~/BTS`.
> ```bash
> mkdir ~/BTS; cd ~/BTS && touch File1.txt
> ls -lh File1.txt; touch -t 200301151200 File1.txt
> echo -e "Line1\nLine2" > File2.txt; head -n 1 File2.txt
> cat File2.txt >> File1.txt
> mkdir ~/BTS_new_semester; cp ~/BTS/* ~/BTS_new_semester; rm -rf ~/BTS
> ```

### Sheet 2
> [!question]- Name the commands for: man pages, current dir, new dir, change dir, list, empty file, guess content, print, last lines, first lines, copy, move, delete, delete empty dir, print a string, permissions, password, exit with code, reboot, shut down.
> `man pwd mkdir cd ls touch file cat tail head cp mv rm rmdir echo chmod passwd exit reboot halt/shutdown`

> [!question]- Users and groups, owner, link, search · processes: list, fg, bg, kill, kill group, priority new, change priority, tree.
> `useradd userdel usermod groups groupadd groupdel groupmod chown chgrp ln grep` · `ps fg bg kill killall nice renice pstree`

> [!question]- `chmod 444 working.txt` → what does `ls -l` show? Can the owner fix it? What does `chmod 344` do?
> `-r--r--r--`; yes, the owner can always run `chmod u+w`. 344 = `-wxr--r--`: the owner can't read any more → `chmod u+r`.

### Sheet 3
> [!question]- `./script.sh` gives "permission denied". All new files should be `r--r--r--`. Hard link vs. symlink. Can you delete `.`?
> `chmod u+x script.sh` · `umask 222` · `ln Original HardLink; ln -s Original SymbLink; ls -li` (same inode vs. own inode) · `rm .` is refused.

> [!question]- Globbing in a folder with `abcdefg.bat abcxyz.bat cdata1–7.sav datei1–10.txt xyzabc.bat`: starting with datei; containing cd; cdata2–5; c or z at position 3; a…c…t; datei1–9 without 3 and 4.
> `ls datei*` · `ls *cd*` · `ls cdata[2-5].sav` · `ls ??[cz]*` · `ls a*c*t` · `ls datei[!34][!0]*`

### Sheet 4
> [!question]- Create a multi-line `Quote.txt` with echo, count characters and words; create, list and remove an alias `zeit`.
> `echo -e "…\n…" > Quote.txt; wc -m Quote.txt; wc -w Quote.txt` · `alias zeit="time ls -l /dev | wc -l"; alias; unalias zeit`

### Sheet 5
> [!question]- Cron: empty `~/NotImportant` Tuesdays 1:25, log to `~/EraseLog.txt`; every 3 minutes 14–15h, Tuesdays in November, date into `Datum.txt`. At: 17:23 today `ps`; 24 Dec 8:15 an echo. Sort `Kanzler.txt` four ways. Environment variable.
> `25 1 * * 2 rm -rfv ~/NotImportant/* >> ~/EraseLog.txt` · `*/3 14 * 11 2 date … >> Datum.txt` · `at 1723 today` / `at 0815 DEC 24` · `sort f`, `sort -k2.3 f`, `sort -k3 f`, `sort -k3 -nr f > Kanzlerdaten.txt` · `export VAR1=Testvariable; printenv VAR1; unset VAR1`

### Sheet 6
> [!question]- sed: indent every line, print lines 2–5, delete every 2nd line, strip HTML tags, replace umlauts. awk: matches > 35 000 spectators; home win with < 50 000; total goals; city with the most spectators.
> `sed "s/^/   /" f` · `sed -n "2,5p" f` · `sed "n;d;" f` · `sed -e "s/<[^>]*>//g" f` · `sed -e "s/ä/ae/g;s/Ä/Ae/g;s/ö/oe/g;s/Ö/Oe/g;s/ü/ue/g;s/Ü/Ue/g;s/ß/ss/g" f`
> `awk '$7 > 35000' f` · `awk '$4 > $6 && $7 < 50000' f` · `awk '{print $4+$6 " " $1 $2 $3}' f` · `awk -v max=0 'max<$7 {max=$7; city=$1} END{print "The most spectators were in", city, "("max")"}' f`

### Sheet 7
> [!question]- (1) Compare two numbers (equal? which is larger?). (2) Backup `.tar.bz2` named `Backup_<user>_<Y>_<m>_<d>` into /tmp, plus a check script. (3) Cron 6:15 and 11:45 on weekdays with a log header. (4) File-type and permission check. (5) Uppercase until END. (6) Processes per user, sorted. (7) Wait for `/tmp/lock.txt` every 10 s.
> 1. `if [ $zahl1 -eq $zahl2 ]; then …; elif [ $zahl1 -gt $zahl2 ]; then …; else …; fi`
> 2. ``A="Backup_`whoami`_`date +"%Y_%m_%d"`.tar.bz2"; tar -cjvf $A dir; mv $A /tmp`` · `if [ ! -f /tmp/$A ]; then echo "fehlt"; else echo "existiert"; fi`
> 3. ``15 6 * * 1-5 echo -e "*****\n`date +\%d.\%m.\%Y\ ---\ \%X`" >> /tmp/Backup-Log.txt && /path/archiv_erstellen.bat >> /tmp/Backup-Log.txt`` (and `45 11 …` for the check)
> 4. `if test -e $1; then …; if test -d $1 …; elif test -L …; elif test -S …; elif test -p …; fi; test -x / -w …; fi`
> 5. `while [ true ]; do read E; if [ "$E" == "END" ]; then exit; else echo $E | tr '[:lower:]' '[:upper:]'; fi; done`
> 6. `ps -eo user= | sort | uniq -c | sort -nr` *(my solution; the sheet prints none)*
> 7. `while [ true ]; do if test -f /tmp/lock.txt; then echo "da"; exit 0; else echo "nicht da"; fi; sleep 10; done`

### Sheet 8
> [!question]- (1) Calculator with `case` and `expr`, output `a op b = r`. (2) The same with functions in a library. (3) Random numbers with max 10–32767 and a count. (4) Create `image0000.jpg`…`image9999.jpg`. (5) Rename them to `BTS_Exercise_<Y>_<m>_<d>_NNNN.jpg`.
> 1. ``case $OPERATOR in +) ERGEBNIS=`expr $OPERAND1 + $OPERAND2` ;; \*) ERGEBNIS=`expr $OPERAND1 \* $OPERAND2` ;; *) echo "Falsche Eingabe" >&2; exit 1 ;; esac; echo "$OPERAND1 $OPERATOR $OPERAND2 = $ERGEBNIS"``
> 2. ``. funktionen.bib`` with ``add() { ERGEBNIS=`expr $OPERAND1 + $OPERAND2`; }`` etc., then `+) add $OPERAND1 $OPERAND2 ;;`
> 3. ``if [[ $MAX -ge 10 && $MAX -le 32767 ]] … ; for (( i=1; i<=${ANZAHL}; i+=1 )); do echo "Nr. $i: `expr $RANDOM % $MAX`"; done``
> 4. `for i in {0..9999}; do touch "image$(printf "%04u" $i).jpg"; done`
> 5. `for file in image[0-9][0-9][0-9][0-9].jpg; do num=$(echo $file | sed -e 's/^image\([0-9]\{4\}\)\.jpg$/\1/'); mv "$file" "$(printf "BTS_Exercise_%s_%s_%s_%s.jpg" $(date +%Y) $(date +%m) $(date +%d) "$num")"; done`

### Sheet 9
> [!question]- (1) `/tmp/testdaten/testdata.txt` full of zeros, random size 128–512 KB. (2) Compression menu with `select` (ZIP ARJ RAR GZ BZ2 All Exit), print the sizes. (3) A file browser with `select`, `cd`, `..`, and wc/file output.
> 1. ``Z=`awk -vmin=128 -vmax=512 'BEGIN{srand(); print int(min+rand()*(max-min+1))}'`; dd if=/dev/zero of=/tmp/testdaten/testdata.txt bs=$Z count=1K``
> 2. `select auswahl in ZIP ARJ RAR GZ BZ2 Alle Beenden; do case $auswahl in ZIP) zip -r $1.zip $1 ;; GZ) gzip -c $1 > $1.gz ;; BZ2) bzip2 -zk $1 ;; … esac; ls -lh $1* | awk '{print $9, $5}' | column -t; exit; done` (zeros compress to almost nothing)
> 3. `while true; do if [ "$file" == ".." ]; then cd ..; elif [ -d $file ]; then cd $file; else break; fi; select file in ".." *; do break; done; done` then ``wc -m``, ``wc -l``, ``wc -w``, `file`

### Sheet 10
> [!question]- Nested loops for `1/22/333…`, `1/12/123…`, `|_` stairs, `*` triangle, the triangle up and down, and a centred pyramid.
> ```bash
> i=0
> while [ $i -lt $1 ]; do
>   i=`expr $i + 1`; j=0
>   while [ $j -lt $i ]; do j=`expr $j + 1`; echo -n "$i"; done   # "$j" · "*" · "| "
>   echo ""                                                       # or echo "_" for the stairs
> done
> ```
> Down part: ``i=$1; while [ $i -gt 0 ]; do …; i=`expr $i - 1`; done``. Pyramid: for each row i, print `*` where `$1-i+1 ≤ j ≤ $1+i-1`, otherwise a space, over the width `2*$1`.

## 🔗 Links
[[00 OpSys Plan]] · [[OS Calculations]] · [[OS A4 Sheet Draft]]
