SCSI UTILITIES FOR THE BBC MICRO
================================
For the BBC SCSI host adaptor (and
Pi1MHz/BeebSCSI) with ADFS. CHAIN any
of them. All run with or without a 6502
co-processor, except SCSITRC.

Check a new drive's sector size before
ADFS uses it (HDSCAN or SDIAG). ADFS
needs 256-byte sectors, or 512 with a
SCSIMAP build and 512 in *SCSIMAP.
A 512-byte drive used without 512 in
*SCSIMAP can corrupt ADFS's workspace.

HDSCAN  Finds SCSI devices on each
        adaptor (&FC40-&FC4C), ID and
        LUN: type, name, state, size.
        Starts stopped drives. Ends
        with suggested *SCSIMAP lines.
        Press BREAK afterwards if it
        says so.

SDIAG   SCSIDIAG: talks to a drive
        directly, without ADFS. Drive
        summary, single SCSI commands,
        sector browser (arrow keys, Q),
        START/STOP, SCSI-1/SCSI-2 mode,
        low-level format. T: target,
        X: expert tests and the
        co-processor log.

SCSITRC Traces a drive's replies to
        READ, REQUEST SENSE (length 0,
        4 and 18) and START UNIT,
        phase by phase, each wait
        limited. For a drive that hangs
        ADFS. Co-processor off first.

HDFORM  Prepares a drive for ADFS:
        SCSI-1 mode if needed, optional
        low-level format (256 or 512),
        then a new empty ADFS disc.
        ERASES THE DRIVE. A format can
        take an hour or more: don't
        press BREAK or switch off.

HDCLONE Copies an ADFS drive to another
        sector by sector (used areas
        only, verified), then writes a
        map for the destination's size.
        ERASES THE DESTINATION.

HDSIZE  Checks the disc size in a
        drive's ADFS map against the
        drive, and corrects the map if
        asked. Files are not moved.

HDCOPY  Copies a whole ADFS drive, or
        a directory tree, to another,
        file by file through ADFS.

HDTEST  Writes test data over a range
        of sectors, reads it back and
        checks it. ALL DATA IN THE
        RANGE IS LOST.

RDTEST  Reads the same sectors again
        and again and compares them:
        for checking a board, cable or
        drive.

ADFS limit: 512MB, &200000 sectors
(numbered 0 to &1FFFFF).

Full notes: README.md in the
BeebSCSIHostAdaptor repository,
Utilities folder (github.com/kgl2001).
