# SCSI utilities

BBC BASIC utilities for preparing and testing SCSI drives on the host
adaptor. They run on a BBC Micro or Master 128.

| Program | What it does |
|---|---|
| HDFORM | Prepares a drive for ADFS |
| HDCOPY | Copies a whole ADFS drive, or a directory tree, to another |
| HDCLONE | Copies a whole ADFS drive sector by sector (faster than HDCOPY) |
| HDSIZE | Checks the disc size in an ADFS free space map against the drive, and corrects it |
| HDSCAN | Finds every SCSI device on every host adaptor |
| SCSIDIAG | Sends SCSI commands straight to a drive, bypassing ADFS |
| SCSITRC | Traces a drive's replies to ADFS's commands, phase by phase |
| HDTEST | Destructive write/read test of a drive through ADFS |
| RDTEST | Read stress test through ADFS |

**Check a new drive's sector size before ADFS uses it.** Most SCSI drives come
formatted with 512-byte sectors, and ADFS reading a drive with sectors bigger than
256 bytes overwrites its own workspace, which can lead to data being written to the
wrong place. Run HDSCAN or SCSIDIAG first, then either low-level format the drive to
256-byte sectors with HDFORM, or (in the `*SCSIMAP` ROMs, r4 and later) map it with
`512` and prepare it with HDFORM keeping 512-byte sectors. See
[issue #12](https://github.com/kgl2001/ADFS-multi-target/issues/12) in
ADFS-multi-target.

## Files

- `SCSIUtils.ssd`: a DFS disc image with all the programs, for an
  emulator, Gotek or similar. DFS names are limited to seven characters,
  so SCSIDIAG is called **SDIAG** on the disc. It also holds a short
  40-column `README`: `*TYPE README` (CTRL-N first to page it).
- `HDFORM`, `HDCOPY`, `HDCLONE`, `HDSIZE`, `HDSCAN`, `HDTEST`, `SCSIDIAG`, `SCSITRC`, `RDTEST`: the tokenised BASIC programs, with `.inf`
  files for transfer tools.
- `README`, `README.inf`: that short README as it is on the disc (CR line
  endings); `README.txt` is the same text with normal line endings, to
  edit. Keep the lines to 39 characters, so Mode 7 doesn't wrap them.
- `*.bas.txt`: plain-text listings of the same programs. SCSIDIAG's
  program on the disc has the comment (`REM`) lines left out to save
  memory; the other lines and their numbers are the same as in the
  listing.

Load with `CHAIN "HDFORM"` (or `CHAIN "HDCOPY"`, `CHAIN "HDCLONE"`,
`CHAIN "HDSIZE"`, `CHAIN "HDSCAN"`, `CHAIN "HDTEST"`, `CHAIN "SDIAG"`,
`CHAIN "SCSITRC"`, `CHAIN "RDTEST"`). They all run with or without a 6502
co-processor, except SCSITRC, which needs the co-processor turned off.

## HDFORM

Prepares a SCSI drive for ADFS. It asks for the ADFS drive number (0-3),
then:

1. Starts the drive and shows its INQUIRY details.
2. Checks how the drive answers ADFS's REQUEST SENSE. If it sends no error
   details (as SCSI-2 drives such as the Fujitsu M1603S do), any disc error
   would hang ADFS. HDFORM then offers to set the drive to SCSI-1 mode,
   saved in the drive. This needs the drive's adaptor, SCSI ID and LUN,
   and HDFORM checks the drive there matches before changing anything.
3. Reads the sector size and size. If the drive isn't using 256 byte
   sectors, it offers a low-level format to 256 byte sectors. This erases
   the whole drive and can take an hour or more. A drive with 512 byte
   sectors can instead be kept as it is, if ADFS has it mapped with
   `*SCSIMAP <Drv> <Adr> <ID> <LUN> 512` (the `*SCSIMAP` ROMs, r4 and
   later): HDFORM checks this itself (it reads `*SCSIMAP`'s listing), and
   then asks whether to low-level format it anyway, keeping 512 byte
   sectors (for example a drive that reports "medium format corrupted"
   after an interrupted format). ADFS then keeps one 256 byte sector
   in each 512 byte one, so it gets half the space. If a drive with 256
   byte sectors is mapped with 512, HDFORM stops, as ADFS would read and
   write it wrongly.
4. Writes an empty ADFS free space map and root directory, reading each
   sector back to check it. ADFS can use at most 512MB (&200000 sectors, numbered 0 to &1FFFFF),
   so larger drives are limited to that.

ALL DATA ON THE DRIVE IS LOST.

HDFORM runs on a 6502 co-processor too. Setting SCSI-1 mode (step 2)
talks to the adaptor directly, so with a co-processor HDFORM puts that
code in the BBC's own memory and runs it there with OSBYTE &88 (`*CODE`,
through USERV).

The size comes from READ CAPACITY where the drive supports it, which
gives the right answer for large drives where MODE SENSE doesn't.

## HDCLONE

Copies a whole ADFS hard drive to another, sector by sector, through ADFS
(OSWORD &72). It's much quicker than HDCOPY for setting up new drives from
a master copy, because it moves the data in large blocks rather than file
by file.

It asks for the source and destination drive numbers, then:

- **Checks both drives' sector sizes** against `*SCSIMAP` before reading
  any sectors (a 512-byte drive must be mapped with `512`, a 256-byte drive
  without it; see the warning above).
- **Checks whether the destination is empty:** if it already holds an ADFS
  disc (a free space map with good checksums), it shows that disc's title
  and how much space it uses, and asks before overwriting it.
- **Reads the source's free space map** and copies only the used parts of
  the drive. Free space isn't copied, so a mostly empty source is quick.
- **Verifies as it goes:** each block is written, read back and compared.
- **Writes the destination's own free space map last:** the source's map,
  with the disc size changed to the destination's, and any extra space
  added as free (or the free space at the end reduced, if the destination
  is smaller). The destination must be at least as big as the last used
  sector of the source.

Everything on the destination is replaced, including its disc title and
boot option, which come from the source. The layout is copied as it is, so
`*COMPACT` the source first if you want the free space in one piece (HDCOPY,
which copies file by file, compacts as it goes). The destination needs a
low-level format with the right sector size first, but not HDFORM's map and
root directory, as the copy brings its own.

It runs on a co-processor too, where the larger memory gives bigger blocks.

## HDCOPY

Copies a whole ADFS drive, or one directory and everything below it, to
another drive or directory. It copies files and directories one by one
through ADFS (not sector by sector), and keeps:

- load and exec addresses,
- file and directory attributes, including locks,
- directory titles (and so the disc title),
- the boot option (`*OPT 4`), when copying a whole drive.

It asks for:

- **Source:** `:0` for the whole of drive 0, or a directory such as
  `:0.$.GAMES`.
- **Target:** `:1` for the whole of drive 1, or a directory such as
  `:1.$.GAMES`. A target directory that doesn't exist is created; its
  parent must exist.
- **Verify:** if Y, each file is read back after copying and compared with
  the source. This makes the copy slower.

The target must be empty: HDCOPY refuses to start if the target drive or
directory already has anything in it, and nothing is changed. Prepare an
empty target drive with HDFORM first. It also refuses a target inside the
source. The source and target can be on the same drive.

Notes:

- Files with the **E** (execute only) attribute can't be read through
  ADFS, so they aren't copied. HDCOPY lists them and gives a count at the
  end.
- A file without **R** (read) access is given R briefly so it can be read,
  then its attributes are put back. This is the only change HDCOPY makes
  to the source.
- It runs in MODE 7, and uses the free memory as a copy buffer: about 6K
  with PAGE at &1D00, or about 9K with PAGE at &1200. Files larger
  than the buffer are copied in pieces. On a 6502 second processor the buffer is much larger, which
  speeds up large files.
- Directories can be nested about 40 levels deep; deeper than that it
  stops with "No room".
- On a BBC B (PAGE &1200, MODE 7, no second processor), a drive with
  352 files in 38 directories, 5.5MB in all, took about 15 minutes with
  verify on.
- If an error stops the copy (for example "Disc full"), HDCOPY reports it
  with the path it was working on when it failed (source or target), and
  the target is left incomplete.
- For fault finding, change line 105 to `105 DB%=TRUE` and RUN: HDCOPY
  then prints each OSFILE call (number, path and result), each file it
  opens and each `*DIR` and `*CDIR`, so the last lines before an error
  show exactly which call failed.

## HDSIZE

Checks that the disc size recorded in a drive's ADFS free space map
matches the drive's real size, and corrects the map if they differ. A map
that is too big lets ADFS put files past the end of the drive, where every
write fails; one that is too small leaves the end of the drive unused. It
works through ADFS (OSWORD &72), so it runs on a co-processor too.

It asks for the drive number (0-3), then:

- **Checks the sector size** against `*SCSIMAP` and reads the drive's size,
  as HDCLONE does (READ CAPACITY, capped at ADFS's limit of &200000
  sectors).
- **Checks the free space map:** both checksums, and that the free areas
  are in order.
- **Compares the two sizes** and shows the disc title, the size in the map,
  the size of the drive and the free space.
- **Corrects the map** if you answer Y: the disc size is set to the
  drive's, free space past the end of the drive is removed, and extra space
  at the end is added as free. The new map is written, read back and
  checked, then the drive is mounted and `*FREE` shows the result.

Only the map's disc size and free areas change; files, the disc title and
the boot option are left alone. If the map shows space past the end of the
drive as in use rather than free, HDSIZE stops without changing anything,
because a file there can't have been written properly: copy off what you
can and prepare the drive again with HDFORM.

## HDSCAN

Looks for SCSI devices at every host adaptor address, SCSI ID and LUN,
and reports what answers. Like SCSIDIAG it talks to the adaptors
directly; with a co-processor its code runs in the BBC's own memory, as
SCSIDIAG's does, so a scan takes longer (most of all with LUNs 1-7).

It asks which adaptor addresses to scan (0 = &FC40, 1 = &FC44, 2 = &FC48,
3 = &FC4C; RETURN for all four), and whether to check LUNs 1-7 as well as
LUN 0. Writing to an address that has other hardware on it may upset that
hardware, so leave out any address you know is used by something else.

- **Adaptors:** each address is tested as ADFS does, by writing &80 and
  &00 to the data register and reading them back, after waiting for the
  bus to be free. Like ADFS, it writes 0 to &FC43 between each write and
  read-back; otherwise an empty address can read back the byte just
  written, still held on the 1MHz bus.
- **Devices:** each ID is selected, and each LUN asked for INQUIRY: the
  device type and SCSI level, vendor, product and revision. Older
  controllers without INQUIRY (SASI, early SCSI-1) are found with TEST
  UNIT READY instead. A LUN with nothing there (the device says so) is
  skipped.
- **State and size:** TEST UNIT READY (clearing the unit attention after a
  reset; a drive that says it isn't ready is sent START UNIT and given up
  to 30 seconds, and is listed as "ready (started)" if that worked) and,
  for discs, READ CAPACITY, or MODE SENSE's block descriptor
  if that fails.
- **LUNs:** a LUN whose INQUIRY data matches LUN 0's is noted as such. If
  all eight LUNs of an ID match, it's most likely one device that ignores
  the LUN, and it's listed once.
- **Not ready:** a drive that still isn't ready (for example a Pi1MHz
  LUN with a `.cfg` but no image file, which refuses START UNIT) is
  listed with the drive's reason, but left out of the `*SCSIMAP`
  suggestions.
- **IDs:** an ID that gives the same results as ID 0 (the same LUNs,
  device, name and size) is most likely the same device answering again,
  so it's marked "same as ID 0" and left out of the `*SCSIMAP`
  suggestions; if all eight IDs match, the device is listed once, at
  ID 0. Pi1MHz, for example, answers every ID: IDs 1-3 reach its drives 1-3
  whatever the LUN, ID 4 its VFS LUNs, and IDs 0 and 5-7 the drive the
  LUN gives (`SCSIID=` in `Pi1MHz.cfg` limits it to one ID).

At the end it lists what was found, a page at a time, followed by
`*SCSIMAP` lines for the first four discs (for the SCSIMAP builds of
ADFS). A selection that nobody answers leaves the adaptor trying to select
that ID, so if any did, it reminds you to press BREAK before using ADFS.

## SCSIDIAG

Talks to a drive directly through the host adaptor's registers, without
ADFS, for diagnosing drives that ADFS can't use. With a 6502
co-processor it still works: its machine code is copied into the BBC's
own memory above OSHWM (OSWORD 6), run there with OSBYTE &88 (`*CODE`,
through USERV), and the results read back (OSWORD 5). Each command takes a
little longer that way, most noticeably when reading sectors.

The screen is in Mode 7. The top four lines are a header that always
shows the target (adaptor address, SCSI ID and LUN), and what is known
about the drive there: its name and SCSI level, whether it's ready, its
sector size, sector count and capacity, and what ADFS needs to use it.
Below that, under a graphics line, is a window for the menu and results. Choose from the menu
with a single key; a command clears the window, shows its results and
waits for a key, then the menu comes back. Escape goes back to the menu
from any prompt.

The header is filled in only by the drive summary (when a target is
chosen, from **1**, and after a mode change or a format). Other commands
don't update it by sending commands of their own, so nothing is sent that
you didn't ask for: for example, a pending error stays there for
REQUEST SENSE to read.

**Information**

- **1 Drive summary.** Reads only, apart from starting a stopped drive.
  - **Ready:** from TEST UNIT READY. A check condition straight after a
    reset (unit attention) is cleared and the test repeated. If the drive
    still isn't ready, it's sent START UNIT (some drives wait for this
    before spinning up, as ADFS's own start-up does) and tested once a
    second for up to 30 seconds. If it still isn't ready, the reason from
    REQUEST SENSE is shown.
  - **Device, vendor, product, revision** from INQUIRY.
  - **SCSI mode:** the SCSI level the drive reports in INQUIRY (SCSI-1,
    CCS, SCSI-2), which follows CHANGE DEFINITION on drives that support
    it.
  - **Sense len 0:** how many bytes REQUEST SENSE with allocation length
    0 returns. ADFS reads its error details this way; fewer than 4 means a
    disc error would hang ADFS, and the drive needs SCSI-1 mode (**9**).
  - **Sectors, sector size, capacity** from READ CAPACITY, with a note if
    ADFS needs `512` in `*SCSIMAP`, a low-level format to 256 byte
    sectors, or can use only the first 512MB (sectors 0 to &1FFFFF).
  - **Mode sense:** the block size and count from MODE SENSE's block
    descriptor, and whether the drive is write protected. If the block
    size there differs from READ CAPACITY, the drive has been set to a new
    size that it hasn't been formatted to yet.
- **2 TEST UNIT READY.**
- **3 REQUEST SENSE,** with allocation length 0, 4 or 18, and what the
  reply means (for example "medium error &31/&00").
- **4 INQUIRY,** raw and decoded.
- **5 READ CAPACITY,** raw and decoded.
- **6 MODE SENSE** page 0, current or changeable values.
- **7 Read a sector,** given in decimal or `&hex`, shown 8 bytes a row
  with the offset, the bytes in hex and as text, 128 bytes a page. Up and
  down arrows move between the pages of the sector (two for 256-byte
  sectors, four for 512), left and right arrows read the previous and next
  sector (staying on the same page), and Q goes back to the menu. Sectors
  above &1FFFFF are read with the 10-byte READ command.

A raw command that ends in a check condition says so, and points to
**3**: it doesn't send REQUEST SENSE itself.

**Control**

- **8 START or STOP** the drive. Most drives only answer once the
  spindle has started or stopped, which can take several seconds, so
  SCSIDIAG waits up to a minute for this one. (Every other command gets
  about 10 seconds per step before SCSIDIAG gives up on it.)

**Changes to the drive**

- **9 SCSI-1 or SCSI-2 mode** (CHANGE DEFINITION), either until the drive
  is switched off, or saved in the drive (which asks again first).
- **F Low-level format** (erases the whole drive): MODE SELECT for 256 or
  512 byte sectors, then FORMAT UNIT, either keeping the drive's defect
  lists, dropping the grown defect list, or ignoring both lists (for a
  drive whose own defect lists are damaged). It waits as long as the
  format takes, and if the drive reports an error it shows the drive's
  reason, which ADFS (and so HDFORM) can't. Run HDFORM afterwards to write
  the ADFS map and root directory.

**Other**

- **T Change target:** another adaptor (0 = &FC40, 1 = &FC44, 2 = &FC48,
  3 = &FC4C), SCSI ID or LUN, then shows its summary. Each is chosen with
  a single key; RETURN keeps the value shown. The same screen appears when
  SCSIDIAG starts.
- **X Expert tests:** START UNIT or TEST UNIT READY, then REQUEST SENSE
  with length 0 after a delay you choose, as ADFS does after an error.
  Shows the results of both. **3 Co-processor log** (with a co-processor
  only) shows what the BBC side recorded: the last 16 commands, with how
  each ended there and the bus status; how many times the code ran; a
  check that the code in the BBC's memory is still what SCSIDIAG sent;
  and the USERV, entry and OSHWM addresses. Useful if the co-processor
  path ever misbehaves, for example if something else on the BBC uses
  the memory above OSHWM.
- **Q Quit.**

Commands show the bytes sent and received, and the bus state. If no drive
answers at that SCSI ID, it says so; press BREAK before using ADFS again,
as the adaptor is still trying to select it.

## SCSITRC

Shows, phase by phase, how a drive answers the commands ADFS sends, in
particular REQUEST SENSE. It was written to find why a Seagate ST39173
hung ADFS at BREAK while spinning up (see below). It talks to the
adaptor directly and runs only in the BBC itself: with a co-processor
it stops and asks for it to be turned off.

It asks for the adaptor (0-3), SCSI ID and LUN, then sends these
commands in turn, pausing after each for a key:

1. READ sector 0 (2 sectors)
2. REQUEST SENSE, length 0 (what Acorn's ADFS sends)
3. READ again
4. REQUEST SENSE, length 4 (what the r5 ADFS builds with SENSE_LEN4 send)
5. READ again
6. REQUEST SENSE, length 18 (the full sense data: ASC and ASCQ)

It then offers to send START UNIT and repeat READ and REQUEST SENSE
(length 0), to see the drive once it's ready.

For each command it lists the bus phases in order (command, data in, data
out, status, message in, message out), with the bytes in each (up to 18
shown), and how long the drive took where it kept the BBC waiting. It
ends at bus free. Unlike ADFS, every wait has a limit (about 10 seconds,
or 50 for START UNIT), so a drive that stops answering is shown as a
TIMEOUT, with the bus status, instead of hanging the BBC. A drive that
doesn't answer the selection is reported too; press BREAK before using
ADFS, as the adaptor is still trying to select it.

**What to look for:** ADFS reads exactly four bytes after REQUEST SENSE,
whatever it asked for, then the status and message. SCSI-1 reads length 0
as four bytes; SCSI-2 reads it as none. A drive whose REQUEST SENSE with
length 0 goes straight to the status phase with no data in would hang
Acorn's ADFS after any error. For example, the Seagate ST39173, set to
SCSI-1 but still stopped or spinning up, sent no data for length 0,
`70 00 02 00` (not ready) for length 4, and ASC/ASCQ 04 02 (needs START
UNIT) for length 18; once ready, length 0 gave four bytes. BeebSCSI and
Pi1MHz send four bytes for any length.

## HDTEST

Writes test data over a range of sectors through ADFS (OSWORD &72), then
reads it back and checks it. ALL DATA IN THE RANGE IS LOST. It's for
finding faults in a drive, cable, board or ADFS itself, and goes through
the same code as normal file access (including 512-byte sector drives, and
the Tube with a co-processor).

- It asks for the drive (0-3), first sector and number of sectors (hex),
  and the number of passes (0 runs until Escape). It needs an ADFS map on
  the drive (format it with HDFORM first), and takes the size from it.
  The default range starts at sector 7, which leaves the map and root
  directory alone, so an empty drive stays a valid empty ADFS disc.
- Each sector gets its own data: a 4-byte header (its sector number and
  the pass) and a pattern made from both. Each pass uses a different
  pattern, and every other pass is inverted.
- Each pass writes the whole range, then reads it back, both in random
  chunk sizes (often 1, 2 and 5 sectors, as ADFS uses, else up to 48),
  then does random reads, and rewrites read straight back, anywhere in the
  range.
- Disc errors are reported (error number, command, sector and count) and
  the test carries on. Each bad sector is reported with the byte, what was
  expected and what was read, and, if it holds another sector's data,
  which one: so data that lands in the wrong place shows up as such.
- It checks `*SCSIMAP` against the drive's sector size first, and stops if
  they don't match (a 512-byte drive not mapped with 512, or the reverse),
  as ADFS would then read past the end of its buffer.
- Run it in MODE 7: it uses a 12K buffer. It also runs on a 6502
  co-processor, which tests the Tube transfers too.

## RDTEST

Reads the same block of sectors repeatedly through ADFS and compares each
pass with the first. It asks for the drive (0-3), start sector (hex) and
number of passes, then reports read errors, bad bytes, and which bits were
wrongly set or cleared. Useful for checking a new board, cable or drive.
