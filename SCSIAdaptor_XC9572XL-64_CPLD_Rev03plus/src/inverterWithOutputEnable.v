`timescale 1ns / 1ps
`default_nettype none
/************************************************************************
    inverterWithOutputEnable.v

    Replacement for the 74LS03 NAND gates that drive the SCSI data bus.

    From BeebSCSI - BBC Micro SCSI Drive Emulator
    Copyright (C) 2016 Simon Inns

    This file is part of BeebSCSIHost, which is based on BeebSCSI.

    This is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <http://www.gnu.org/licenses/>.

************************************************************************/
module inverterWithOutputEnable(
    input [7:0] D,
    input OE,
    output [7:0] Q
    );

	// Q is the inverse of D while OE is high, otherwise 0.
	//
	// The real gates are open-collector, so when disabled they release the
	// bus. Tristate outputs are only possible at the pins, so here the
	// output is 0 and SCSIAdaptor.v only drives the SCSI data pins while
	// I/O is high.
	wire [7:0] data;
	assign data = ~D;

	assign Q = (OE) ? data : 8'b0;

endmodule

`default_nettype wire
