# SCSI utilities

BBC BASIC utilities for preparing and testing SCSI drives on the host
adaptor. They run on a BBC Micro or Master 128.

| Program | What it does |
|---|---|
| HDFORM | Prepares a drive for ADFS |
| HDCOPY | Copies a whole ADFS drive, or a directory tree, to another |
| SCSIDIAG | Sends SCSI commands straight to a drive, bypassing ADFS |
| HDTEST | Destructive write/read test of a drive through ADFS |
| RDTEST | Read stress test through ADFS |

## Files

- `SCSIUtils.ssd`: a DFS disc image with all the programs, for an
  emulator, Gotek or similar. DFS names are limited to seven characters,
  so SCSIDIAG is called **SDIAG** on the disc.
- `HDFORM`, `HDCOPY`, `HDTEST`, `SCSIDIAG`, `RDTEST`: the tokenised BASIC programs, with `.inf`
  files for transfer tools.
- `*.bas.txt`: plain-text listings of the same programs.

Load with `CHAIN "HDFORM"` (or `CHAIN "HDCOPY"`, `CHAIN "HDTEST"`,
`CHAIN "SDIAG"`, `CHAIN "RDTEST"`).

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
   the whole drive and can take several minutes. A drive with 512 byte
   sectors can instead be kept as it is, if ADFS has it mapped with
   `*SCSIMAP <Drv> <Adr> <ID> <LUN> 512` (the `*SCSIMAP` ROMs, r4 and
   later): HDFORM checks this itself (it reads `*SCSIMAP`'s listing), and
   then skips the low-level format. ADFS then keeps one 256 byte sector
   in each 512 byte one, so it gets half the space. If a drive with 256
   byte sectors is mapped with 512, HDFORM stops, as ADFS would read and
   write it wrongly.
4. Writes an empty ADFS free space map and root directory, reading each
   sector back to check it. ADFS can use at most 512MB (&1FFFFF sectors),
   so larger drives are limited to that.

ALL DATA ON THE DRIVE IS LOST.

HDFORM runs on a 6502 co-processor too, except for setting SCSI-1 mode
(step 2), which talks to the adaptor directly: turn the co-processor off
for that.

The size comes from READ CAPACITY where the drive supports it, which
gives the right answer for large drives where MODE SENSE doesn't.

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

## SCSIDIAG

Talks to a drive directly through the host adaptor's registers, without
ADFS, for diagnosing drives that ADFS can't use. It asks for the adaptor
(0 = &FC40, 1 = &FC44, 2 = &FC48, 3 = &FC4C), SCSI ID and LUN, then offers
a menu:

- TEST UNIT READY, START UNIT, INQUIRY, read sector 0
- REQUEST SENSE with allocation length 0, 4 or 18
- MODE SENSE page 0, current and changeable values
- START UNIT or TEST UNIT READY followed by REQUEST SENSE with length 0,
  as ADFS does, with an optional delay between them
- CHANGE DEFINITION to SCSI-1 or SCSI-2, either for now only or saved in
  the drive

Each command shows the bytes sent and received, and the bus state. If no drive answers at that SCSI ID, it says so; press BREAK
before using ADFS again, as the adaptor is still trying to select it.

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
