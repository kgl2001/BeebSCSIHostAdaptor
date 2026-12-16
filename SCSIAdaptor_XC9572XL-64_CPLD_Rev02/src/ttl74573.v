`timescale 1ns / 1ps
`default_nettype none
/************************************************************************
    ttl74573.v

    Edge-triggered replacement for a 74LS373/74LS573 octal latch.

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
module ttl74573(
	input [7:0] D,
	input LE,

	output reg [7:0] Q
	);

	// A real 74573 is a transparent latch: Q follows D while LE is high
	// and holds when LE goes low. In Verilog that would be an inferred
	// latch, so this captures D on the falling edge of LE instead. Q then
	// holds the value D had at the end of the LE pulse, as the real latch
	// does, but does not follow D while LE is high.
	//
	// There is no output enable: tristate outputs are only possible at the
	// pins, so the data bus control in SCSIAdaptor.v handles high-Z.

	initial begin
		Q <= 8'b0;
	end

	always @ (negedge LE)
	begin
		if (!LE) Q <= D;
	end

endmodule

`default_nettype wire
