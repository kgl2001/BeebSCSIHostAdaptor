# BeebSCSIHostAdaptor

A SCSI host adaptor for the BBC Micro and Master 128. It plugs into the 1MHz
bus and emulates the Acorn SCSI host adaptor, so it works with ADFS and
modern SCSI hard drives.

For background and discussion, see the
[Stardot thread](https://stardot.org.uk/forums/viewtopic.php?f=3&t=18815).

## Repository layout

| Folder | Contents |
|---|---|
| `SCSIAdaptorXC9572-64 - Rev 02` | Host adaptor PCB, Rev 02 (KiCad 5) |
| `SCSIAdaptorXC9572-64 - Rev 03` | Host adaptor PCB, Rev 03 (KiCad 10) |
| `SCSIAdaptorXC9572-64 - Rev 04` | Host adaptor PCB, Rev 04 (KiCad 10) |
| `SCSIAdaptor_XC9572XL-64_CPLD_Rev02` | CPLD logic for the Rev 02 board |
| `SCSIAdaptor_XC9572XL-64_CPLD_Rev03plus` | CPLD logic for Rev 03 and Rev 04 boards |
| `Connector Boards - Host Adaptor Rev 02` | Connector plates for the Rev 02 board |
| `Connector Boards - Host Adaptor Rev 03+` | Host interface and drive adaptor boards for Rev 03+ |
| `Utilities` | BBC BASIC utilities for preparing and testing SCSI drives |

Each PCB folder holds the KiCad project, Gerber and drill files, and a
JLCPCB zip. The SMD boards also include a JLCPCB BOM/CPL spreadsheet and a
position file.

## Host adaptor

All revisions use a Xilinx XC9572XL CPLD in place of the Acorn adaptor's TTL
logic, and connect to the BBC with a 34-way 1MHz bus cable. The SCSI side
is a 50 pin connector, which takes a connector board (see below).

| Revision | Changes | CPLD build |
|---|---|---|
| Rev 02 | Fixed address &FC40. Passive termination: 220R/330R on the SCSI lines, 2K2/2K2 on the 1MHz bus lines. No SCSI parity. | `..._CPLD_Rev02` |
| Rev 03 | Buffered SCSI bus. SCSI parity. Switchable active SCSI termination, switchable 1MHz bus termination and switchable TERMPWR supply. Selectable base address, so up to four adaptors can share the 1MHz bus. | `..._CPLD_Rev03plus` |
| Rev 04 | As Rev 03, with the 0603x4 termination resistor arrays replaced by discrete 0603 resistors. | `..._CPLD_Rev03plus` |

Rev 03 and Rev 04 use the same pinout and CPLD build. The Rev 02 board has a
different pinout and needs its own build.

### DIP switches (Rev 03+)

ON enables each function.

| SW1 | Function |
|---|---|
| 1, 2 | Base address: &FC40, &FC44, &FC48 or &FC4C. See the [CPLD README](SCSIAdaptor_XC9572XL-64_CPLD_Rev03plus/) for the settings. |
| 3 | Supply TERMPWR to the SCSI cable. Only turn this on if nothing else on the bus supplies TERMPWR. |
| 4 | SCSI termination on the host adaptor. |
| 5 | 1MHz bus termination on the host adaptor. |
| 6 | Spare. |

### JP1: termination supply (Rev 03+)

JP1 selects where the host adaptor's SCSI terminator (its 2.85V regulator)
gets its power:

| JP1 | Terminator supply |
|---|---|
| 1-2 | The host adaptor's own +5V. The terminator works whatever is on TERMPWR. |
| 2-3 | TERMPWR on the SCSI cable (pin 26). |

With JP1 at 2-3, something must supply TERMPWR, either SW1-3 on the host
adaptor or a drive set to supply it. If the terminator is switched on
(SW1-4) with no TERMPWR, it pulls the SCSI lines low and the bus won't
work.

SW1-3 puts the host adaptor's +5V onto TERMPWR through a current-limited
switch, for terminators elsewhere on the bus (for example on a drive
adaptor board).

## Drive requirements

- The drive must support formatting with **256 byte sectors**, which ADFS
  uses. Drives fixed at **512 byte sectors** can be used with the
  `*SCSIMAP` ADFS ROMs from r4 (`*SCSIMAP <Drv> <Adr> <ID> <LUN> 512`),
  which keep one ADFS sector in each 512 byte sector, so half the drive's
  space is used.
- The drive must work in **SCSI-1** mode. Many SCSI-2 drives can be set to
  SCSI-1 with a jumper or a saved mode setting.
- **Rev 02 boards** don't generate SCSI parity, so it must be possible to
  disable parity checking on the drive. Rev 03+ boards with the current
  CPLD build work with parity checking on or off.

HDFORM, in `Utilities`, prepares a drive for ADFS. It can low-level format
it to 256 byte sectors (or keep 512 byte sectors, see above) and set many
SCSI-2 drives to SCSI-1 mode.

## Utilities

The [`Utilities`](Utilities/) folder has BBC BASIC programs, also on a
DFS disc image (`SCSIUtils.ssd`), among them:

- **HDFORM:** prepares a drive for ADFS.
- **HDCOPY:** copies a whole ADFS drive, or a directory tree, to another,
  keeping attributes and titles.
- **SCSIDIAG:** sends SCSI commands straight to a drive, bypassing ADFS.
- **SCSITRC:** traces a drive's replies to ADFS's commands, phase by
  phase, to find why a drive hangs ADFS.
- **RDTEST:** read stress test through ADFS.

See the README there for details.

## CPLD

The CPLD logic is written in Verilog for Xilinx ISE 14.7. Each CPLD folder
has a ready-built `SCSIAdaptor.jed` for programming with a JTAG programmer,
and an ISE project to rebuild it. See the README in each folder for
details.

The original 2021 Rev 02 build is kept as the
[cpld-rev02-2021](https://github.com/kgl2001/BeebSCSIHostAdaptor/releases/tag/cpld-rev02-2021)
release.

## Mounting

The host adaptor is designed to sit on top of the hard drive, with a
double-sided sticky foam pad between the two to keep the adaptor clear of
the drive case. The connector board then plugs into both the adaptor and
the drive, and holds the adaptor firmly in place.

## Connector boards

- **One drive:** fit a **host interface board** between the host adaptor
  and the drive (50 pin or 80 pin SCA). A 50 pin drive can also be
  connected with a plain 50 pin cable.
- **More drives** (each with its own SCSI ID): run a 50 pin SCSI cable from
  the box header on the host interface board to the other drives. The cable
  plugs straight into 50 pin drives; 80 pin SCA drives connect through the
  box header on a **drive adaptor board**.

The SCSI bus must be terminated at both ends of the chain, and nowhere
else. Use terminating or non-terminating boards (or the drive's own
termination) to suit.

See the README in each connector board folder for the individual boards and
which host adaptor revisions they work with.

## Author

BeebSCSIHostAdaptor is developed and maintained by Ken Lowe.

The design is based on the BeebSCSI project by Simon Inns:
https://github.com/simoninns/BeebSCSI

## Software licence (GPLv3)

The CPLD logic is free software: you can redistribute it and/or modify it
under the terms of the GNU General Public License as published by the Free
Software Foundation, either version 3 of the License, or (at your option)
any later version.

It is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
details.

You should have received a copy of the GNU General Public License along
with this program. If not, see <http://www.gnu.org/licenses/>.

## Hardware licence (Creative Commons BY-SA 4.0)

The hardware designs are licensed under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).

You are free to:

- **Share:** copy and redistribute the material in any medium or format.
- **Adapt:** remix, transform, and build upon the material for any purpose,
  even commercially.

The licensor cannot revoke these freedoms as long as you follow the licence
terms:

- **Attribution:** you must give appropriate credit, provide a link to the
  licence, and indicate if changes were made. You may do so in any
  reasonable manner, but not in any way that suggests the licensor endorses
  you or your use.
- **ShareAlike:** if you remix, transform, or build upon the material, you
  must distribute your contributions under the same licence as the
  original.
- **No additional restrictions:** you may not apply legal terms or
  technological measures that legally restrict others from doing anything
  the licence permits.
