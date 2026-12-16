`timescale 1ns / 1ps
`default_nettype none
/************************************************************************
    ttl74240.v

    Replacement for a 74LS240 inverting octal buffer.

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
module ttl74240(
	input [7:0] A,
	input nOE,
	output [7:0] Y
	);

	// Combinational: Y is the inverse of A while nOE is low.
	//
	// Tristate outputs are only possible at the pins, not inside a
	// sub-module, so when disabled Y is 0 instead of high-Z. The data bus
	// control in SCSIAdaptor.v decides when the pins are actually driven.
	assign Y = (~nOE) ? ~A : 8'b0;

endmodule

`default_nettype wire
