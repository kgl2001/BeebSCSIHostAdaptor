# Connector Boards - Host Adaptor Rev 03+

Connector boards for the SCSI host adaptor **Rev 03 and later**. These are
KiCad 10 projects. Each board has its own folder, with one subfolder per
revision.

For the older boards for Host Adaptor Rev 02, see
[Connector Boards - Host Adaptor Rev 02](../Connector%20Boards%20-%20Host%20Adaptor%20Rev%2002/).

## Host interface boards

A host interface board plugs into the host adaptor's 50 pin header and
straight into the first drive, holding the adaptor in place on top of the
drive. Its box header takes a 50 pin SCSI cable to any further drives.

| Folder | Revisions | Termination | Notes |
|---|---|---|---|
| `SCSIConnector - Host Interface Board - 50 pin - Non Terminating` | Rev02 | No | 50 pin pass-through. Works with Host Adaptor Rev 02 and Rev 03+ |
| `SCSIConnector - Host Interface Board - 80 pin - Non Terminating` | Rev01 | No | 80 pin SCA drive at the host adaptor, with 4-pin Molex power input |
| `SCSIConnector - Host Interface Board - 80 pin - Terminating` | Rev01, Rev02 | Yes | For when the host adaptor is at the end of the SCSI chain |

The original 50 pin plate, Rev01, made for Host Adaptor Rev 02, is in
[Connector Boards - Host Adaptor Rev 02](../Connector%20Boards%20-%20Host%20Adaptor%20Rev%2002/)
(`SCSIConnector - 50 pin`). It also works with Host Adaptor Rev 03+, but
without daisy-chaining. Rev02 adds daisy-chain support and works with Host
Adaptor Rev 02 and Rev 03+.

## Drive adaptor boards

These are for further drives on the chain. The SCSI cable from the host
interface board plugs into the drive adaptor's box header, and the board
plugs into the drive. 50 pin drives can take the cable directly.

| Folder | Revisions | Termination | Notes |
|---|---|---|---|
| `SCSIConnector - Drive Adaptor - 50 pin - Terminating` | Rev01 | Yes | Optional terminator for 50 pin drives that have lost their own termination (e.g. a removed resistor pack) |
| `SCSIConnector - Drive Adaptor - 80 pin - Non Terminating` | Rev01 | No | 50 pin cable to 80 pin SCA drive, with 4-pin Molex power input |
| `SCSIConnector - Drive Adaptor - 80 pin - Terminating` | Rev01, Rev02 | Yes | As above, with termination, for the drive at the end of the SCSI chain |

Use a terminating board only at the two ends of the SCSI chain. Every other
device on the chain needs a non-terminating board.

## 80 pin board features

All of the 80 pin boards (host interface and drive adaptor) have:

- a 4-pin Molex power connector, which supplies +5V and +12V to the drive;
- a 2x05 header with ID0-ID3 (SCSI ID, each paired with GND) and the drive's
  LED output. The LED's 1K8 series resistor is on the board, so an LED
  connects straight across pins 1-2;
- three 2x01 headers: MTR (motor start, to GND), DLY (delayed start, to GND)
  and SYN (spindle sync).

## Termination

The terminating boards use 110R resistors to a 2.85V supply, made by an
on-board AMS1117-2.85 regulator from SCSI TERMPWR. Every signal line is
terminated: DB0-DB7, DBP, ATN, BSY, ACK, RST, MSG, SEL, C/D, REQ and I/O.

On the terminating boards that have two revisions:

- **Rev01** uses 0603x4 resistor arrays.
- **Rev02** replaces them with discrete 0603 resistors.

This is the same change as Host Adaptor Rev 03 → Rev 04. Both revisions are
electrically equivalent.

## Files

Each revision folder contains the KiCad project, a schematic PDF and a
`Gerbers` folder with Gerber/drill files and a JLCPCB zip. The SMD boards
also include a JLCPCB BOM/CPL spreadsheet and a position file. Custom
footprints and 3D models are kept in the project folder (`SCSIConnector.pretty`,
`3DModels`), so the projects open without any extra libraries.
