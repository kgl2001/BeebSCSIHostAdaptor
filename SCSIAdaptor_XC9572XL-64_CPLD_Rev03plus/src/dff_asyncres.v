`timescale 1ns / 1ps
`default_nettype none
/************************************************************************
    dff_asyncres.v

    D flip-flop with asynchronous active-low clear.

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
module dff_asyncres(
	input D,
	input CLK,
	input nCLR,
	output reg Q
	);

	// Q takes D on the rising edge of CLK. nCLR low forces Q low at once.
	always @ (posedge CLK or negedge nCLR)
	begin
		if (~nCLR) Q <= 1'b0;
		else Q <= D;
	end

endmodule

`default_nettype wire
