# CPLD - Host Adaptor Rev 03+

XC9572XL-10-VQ64 CPLD logic for the SCSI host adaptor PCB **Rev 03 and
later** (Rev 03 and Rev 04 share the same pinout).

The Rev 02 board has a different pinout. Use
[SCSIAdaptor_XC9572XL-64_CPLD_Rev02](../SCSIAdaptor_XC9572XL-64_CPLD_Rev02/)
for that.

## Programming

Program `SCSIAdaptor.jed` into the CPLD with any XC9500XL-compatible JTAG
programmer (for example Xilinx iMPACT).

The host adaptor's base address is set with DIP switches SW1-1 and SW1-2:

| SW1-1 | SW1-2 | Address |
|---|---|---|
| off | off | &FC40-&FC43 |
| on | off | &FC44-&FC47 |
| off | on | &FC48-&FC4B |
| on | on | &FC4C-&FC4F |

## Changes from the February 2025 build

- **Parity:** the data bus parity bit is now odd parity, as SCSI requires,
  and is only driven while the host is driving the bus. The earlier build
  generated even parity, so it could not be used with drives that have
  parity checking enabled.
- **ACK timing:** ACK is asserted on the next rising edge of 1MHzE after an
  &FC40 access, rather than at the end of the access. This gives the data
  and parity time to settle before ACK. Without it, a drive with parity
  checking could check a byte against the previous byte's parity.

## Building

Open `SCSIAdaptor.xise` in Xilinx ISE 14.7 and run "Generate Programming
File". Sources and the pin constraints (`SCSIAdaptor.ucf`) are in `src/`.
ISE writes all build output to `build/`, which is not kept in the
repository; copy `build/SCSIAdaptor.jed` here to release a new build.

ISE does not handle spaces in paths, so keep the project in a folder whose
path has none.
