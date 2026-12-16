# SCSI utilities

BBC BASIC utilities for preparing and testing SCSI drives on the host
adaptor. They run on a BBC Micro or Master 128.

| Program | What it does |
|---|---|
| HDFORM | Prepares a drive for ADFS |
| SCSIDIAG | Sends SCSI commands straight to a drive, bypassing ADFS |
| RDTEST | Read stress test through ADFS |

## Files

- `SCSIUtils.ssd`: a DFS disc image with all three programs, for an
  emulator, Gotek or similar. DFS names are limited to seven characters,
  so SCSIDIAG is called **SDIAG** on the disc.
- `HDFORM`, `SCSIDIAG`, `RDTEST`: the tokenised BASIC programs, with `.inf`
  files for transfer tools.
- `*.bas.txt`: plain-text listings of the same programs.

Load with `CHAIN "HDFORM"` (or `CHAIN "SDIAG"`, `CHAIN "RDTEST"`).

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
   the whole drive and can take several minutes.
4. Writes an empty ADFS free space map and root directory, reading each
   sector back to check it. ADFS can use at most 512MB (&1FFFFF sectors),
   so larger drives are limited to that.

ALL DATA ON THE DRIVE IS LOST.

The size comes from READ CAPACITY where the drive supports it, which
gives the right answer for large drives where MODE SENSE doesn't.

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

## RDTEST

Reads the same block of sectors repeatedly through ADFS and compares each
pass with the first. It asks for the drive (0-3), start sector (hex) and
number of passes, then reports read errors, bad bytes, and which bits were
wrongly set or cleared. Useful for checking a new board, cable or drive.
