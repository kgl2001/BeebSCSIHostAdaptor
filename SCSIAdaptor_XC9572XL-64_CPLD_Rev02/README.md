# CPLD - Host Adaptor Rev 02

XC9572XL-10-VQ64 CPLD logic for the **Rev 02** SCSI host adaptor PCB.

Rev 03 and later boards have a different pinout. Use
[SCSIAdaptor_XC9572XL-64_CPLD_Rev03plus](../SCSIAdaptor_XC9572XL-64_CPLD_Rev03plus/)
for those.

## Programming

Program `SCSIAdaptor.jed` into the CPLD with any XC9500XL-compatible JTAG
programmer (for example Xilinx iMPACT).

**Disable parity checking on the drive.** The Rev 02 board does not
generate SCSI parity, so a drive with parity checking enabled will reject
commands.

The host adaptor is fixed at &FC40-&FC43.

## Changes from the 2021 build

- ACK is asserted on the next rising edge of 1MHzE after an &FC40 access,
  rather than at the end of the access. This gives the data written to the
  SCSI bus time to settle before ACK, as SCSI requires.

The original 2021 build is available from the
[cpld-rev02-2021](https://github.com/kgl2001/BeebSCSIHostAdaptor/releases/tag/cpld-rev02-2021)
release. Use it only if the current build gives problems with a particular
drive.

## Building

Open `SCSIAdaptor.xise` in Xilinx ISE 14.7 and run "Generate Programming
File". Sources and the pin constraints (`SCSIAdaptor.ucf`) are in `src/`.
ISE writes all build output to `build/`, which is not kept in the
repository; copy `build/SCSIAdaptor.jed` here to release a new build.

ISE does not handle spaces in paths, so keep the project in a folder whose
path has none.
