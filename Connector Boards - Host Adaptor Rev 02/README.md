# Connector Boards - Host Adaptor Rev 02

Connector boards for the **Rev 02** SCSI host adaptor. These are KiCad 5
projects (2020).

For Host Adaptor Rev 03 and later, see
[Connector Boards - Host Adaptor Rev 03+](../Connector%20Boards%20-%20Host%20Adaptor%20Rev%2003+/).

| Folder | Board | Notes |
|---|---|---|
| `SCSIConnector - 50 pin` | 50 pin connector plate (Rev01, Feb 2020) | Straight pass-through, no other components. Also works with Host Adaptor Rev 03+, but without daisy-chaining |
| `SCSIConnector - 80 pin` | 80 pin SCA connector plate, unbuffered (Rev01, Apr 2020) | No data line termination; 2K2 pull-ups on ACK, RST and SEL |
| `SCSIConnector - 80 pin Buffered` | 80 pin SCA connector plate with its own FCT buffers (Nov 2020) | Full 220R/330R termination on the SCSI side; 220R/330R on the host adaptor's ACK, RST and SEL. Rev 02 host adaptor only |

Both 80 pin plates have:

- a 4-pin Molex power connector (J2), which supplies +5V and +12V to the
  drive;
- a 2x08 header (J1) that brings out the drive's SCA control pins, each
  paired with GND: ID0-ID3 (SCSI ID), MTR (motor start), DLY (delayed start),
  SYN (spindle sync) and LED. The LED's series resistor (R1) is on the board,
  so an LED connects straight across J1 pins 1-2.

The buffered plate also has a solder jumper (JP1, bridged 1-2 by default)
that selects the I/O signal for the buffer direction, from the host adaptor's
CPLD or from the SCSI bus.

The unbuffered and buffered 80 pin plates share a common origin, but they are
separate designs, each with its own revision history.

The `-cache.lib` files are KiCad 5 symbol caches. Keep them, so the
schematics open without the original symbol libraries.
