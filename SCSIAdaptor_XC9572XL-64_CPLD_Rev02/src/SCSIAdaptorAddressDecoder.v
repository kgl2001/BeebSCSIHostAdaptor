`timescale 1ns / 1ps
`default_nettype none
/************************************************************************
    SCSIAdaptorAddressDecoder.v

    Address decoder for the host adaptor registers (Rev 02 board, fixed
    at &FC40-&FC43).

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
module SCSIAdaptorAddressDecoder(
	input [7:0] bbc_ADDRESS,
	input cleanPGFC,
	input n1MHZE,
	input nRW,

	output nFC40RD,
	output nFC41RD,
	output nFC40WR,
	output nFC42WR,
	output nFC43WR
	);

	// The Acorn host adaptor decodes its registers with two 74LS138
	// 3-to-8 line decoders. They are not clocked, so this is plain
	// combinational logic. Like the 74LS138, the outputs are active low.
	//
	// Each strobe is active while 1MHzE is high during a valid page &FC
	// access (cleanPGFC) of the right register and direction.
	assign nFC40RD = ((bbc_ADDRESS == 8'h40) & ~nRW & ~n1MHZE & cleanPGFC) ? 1'b0 : 1'b1;
	assign nFC41RD = ((bbc_ADDRESS == 8'h41) & ~nRW & ~n1MHZE & cleanPGFC) ? 1'b0 : 1'b1;

	assign nFC40WR = ((bbc_ADDRESS == 8'h40) & nRW & ~n1MHZE & cleanPGFC) ? 1'b0 : 1'b1;
	assign nFC42WR = ((bbc_ADDRESS == 8'h42) & nRW & ~n1MHZE & cleanPGFC) ? 1'b0 : 1'b1;
	assign nFC43WR = ((bbc_ADDRESS == 8'h43) & nRW & ~n1MHZE & cleanPGFC) ? 1'b0 : 1'b1;

endmodule

`default_nettype wire
