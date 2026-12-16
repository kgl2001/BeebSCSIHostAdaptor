`timescale 1ns / 1ps
`default_nettype none
/************************************************************************
    SCSIAdaptor.v

    Host adaptor logic for BeebSCSIHost, a SCSI host adaptor for the
    BBC Micro 1MHz bus. Emulates the Acorn SCSI host adaptor, so it
    works with ADFS.

    This version is for the Rev 02 host adaptor PCB. Rev 03 and later
    boards use a different pinout and need the Rev 03+ build.

    Based on the BeebSCSI project by Simon Inns:
        https://github.com/simoninns/BeebSCSI

    Copyright (C) 2020-2026 Ken Lowe

    This file is part of BeebSCSIHost.

    BeebSCSIHost is free software: you can redistribute it and/or modify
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

// Register map (fixed at &FC40 on the Rev 02 board):
//
//   &FC40 read   Read the SCSI data bus (and ACK the byte)
//   &FC40 write  Write the SCSI data bus (and ACK the byte)
//   &FC41 read   Status: bit 0 MSG, bit 1 BSY, bit 4 IRQ, bit 5 REQ,
//                 bit 6 I/O, bit 7 C/D (bits 2 and 3 always 0)
//   &FC42 write  Assert SEL
//   &FC43 write  Enable (bit 0 = 1) or disable the BBC IRQ

module SCSIAdaptor(
	// BBC Micro 1MHz bus
	input bbc_RnW,
	input bbc_1MHZE,
	output bbc_nIRQ,
	input bbc_nPGFC,
	input bbc_nRST,
	inout [7:0] bbc_DATA,
	input [7:0] bbc_ADDRESS,

	// SCSI bus
	// The Rev 02 board does not drive the parity bit (DBP), so it can't be
	// used with drives that have parity checking enabled.
	output scsi_nSEL,
	output scsi_nACK,
	output scsi_nRST,
	input scsi_nMSG,
	input scsi_nBSY,
	input scsi_nREQ,
	input scsi_InO,
	input scsi_CnD,
	inout [7:0] scsi_nDATA,

	// Unused CPLD pins, driven low
	output [13:0] pins01_64
	);


	assign pins01_64 = 14'b0;

	// Register select strobes from the address decoder (all active low).
	// They are declared first because they also control the BBC data bus
	// direction.
	wire nFC40RD;	// &FC40 read  = Read SCSI data bus
	wire nFC41RD;	// &FC41 read  = Read status byte
	wire nFC40WR;	// &FC40 write = Write SCSI data bus
	wire nFC42WR;	// &FC42 write = Assert SEL
	wire nFC43WR;	// &FC43 write = Enable/disable BBC IRQ

	// Tristate buffers can only be at the pins, not inside sub-modules, so
	// the BBC data bus is driven only while one of the registers is being
	// accessed (and only on reads - see below).
	wire bbc_DATA_enable;
	assign bbc_DATA_enable = (~nFC40RD | ~nFC41RD | ~nFC40WR | ~nFC42WR | ~nFC43WR ) ? 1'b1 : 1'b0;

	// BBC data bus bidirectional control
	wire [7:0] bbc_DATA_in;
	wire [7:0] bbc_DATA_out;

	// A read returns either the SCSI data bus or the status byte,
	// depending on which register is selected.
	wire [7:0] data_out;
	wire [7:0] status_out;

	assign bbc_DATA_out = (nFC41RD) ? data_out : status_out;

	assign bbc_DATA = (bbc_DATA_enable & bbc_RnW) ? bbc_DATA_out : 8'hZZ;
	assign bbc_DATA_in = bbc_DATA;

	// SCSI data bus bidirectional control
	wire [7:0] scsi_nDATA_in;
	wire [7:0] scsi_nDATA_out;

	// The SCSI data lines are open-drain: a line is pulled low to assert
	// it, otherwise left to the terminators. They are only driven while
	// I/O is high (host to drive).
	//
	// The lines are also read back from the pins. As on the Acorn host
	// adaptor, when the drive isn't driving the bus a read of &FC40
	// returns the byte last written to it. ADFS uses this to detect the
	// host adaptor, so it must be kept.

	assign scsi_nDATA[7] = (scsi_InO & ~scsi_nDATA_out[7]) ? 1'b0 : 1'bz;
	assign scsi_nDATA[6] = (scsi_InO & ~scsi_nDATA_out[6]) ? 1'b0 : 1'bz;
	assign scsi_nDATA[5] = (scsi_InO & ~scsi_nDATA_out[5]) ? 1'b0 : 1'bz;
	assign scsi_nDATA[4] = (scsi_InO & ~scsi_nDATA_out[4]) ? 1'b0 : 1'bz;
	assign scsi_nDATA[3] = (scsi_InO & ~scsi_nDATA_out[3]) ? 1'b0 : 1'bz;
	assign scsi_nDATA[2] = (scsi_InO & ~scsi_nDATA_out[2]) ? 1'b0 : 1'bz;
	assign scsi_nDATA[1] = (scsi_InO & ~scsi_nDATA_out[1]) ? 1'b0 : 1'bz;
	assign scsi_nDATA[0] = (scsi_InO & ~scsi_nDATA_out[0]) ? 1'b0 : 1'bz;

	assign scsi_nDATA_in = scsi_nDATA;

	// The BBC reset is passed straight to the SCSI bus RST line, as on the
	// Acorn host adaptor.

	assign scsi_nRST = (~bbc_nRST) ? 1'b0 : 1'bz;

	// The BBC IRQ line is open-drain: either pulled low (interrupting) or
	// left high-Z.
	(* NOREDUCE = "TRUE" *)
	wire IRQ;
	assign bbc_nIRQ = (IRQ) ? 1'b0 : 1'bZ;

	// Page select clean-up. The Acorn host adaptor clocks nPGFC (inverted
	// by a 74LS14) through half of a 74LS74 on the rising edge of 1MHzE,
	// with the 74LS74's preset unused. This is the same thing, using a
	// D flip-flop with asynchronous clear.
	wire bbc_PGFC;
	wire cleanPGFC;
	assign bbc_PGFC = ~bbc_nPGFC;

	dff_asyncres cleanPageSelectLogic(
		.D(bbc_PGFC),
		.CLK(bbc_1MHZE),
		.nCLR(bbc_PGFC),
		.Q(cleanPGFC)
	);

	// Address decoding. The Acorn host adaptor uses two 74LS138 decoders;
	// both are combined into one module here. 1MHzE and RnW are inverted
	// first, as by the 74LS14 on the Acorn host adaptor.
	wire n1MHZE;
	wire nRW;
	assign n1MHZE = ~bbc_1MHZE;
	assign nRW = ~bbc_RnW;

	SCSIAdaptorAddressDecoder addressDecoder(
		.bbc_ADDRESS(bbc_ADDRESS),
		.cleanPGFC(cleanPGFC),
		.n1MHZE(n1MHZE),
		.nRW(nRW),

		.nFC40RD(nFC40RD),
		.nFC41RD(nFC41RD),
		.nFC40WR(nFC40WR),
		.nFC42WR(nFC42WR),
		.nFC43WR(nFC43WR)
	);

	// Data in latch. The Acorn host adaptor uses a 74LS373 transparent
	// latch, which would be an inferred latch in Verilog. Instead,
	// ttl74573 captures the BBC data bus on the falling edge of its LE
	// input, which is the end of a write to &FC40.
	wire FC40WR;
	assign FC40WR = ~nFC40WR;
	wire [7:0] dataInLatchQ;

	ttl74573 dataInLatch(
		.D(bbc_DATA_in),
		.LE(FC40WR),
		.Q(dataInLatchQ)
	);

	// On the Acorn host adaptor the latch output goes through two 74LS03s
	// (open-collector NAND gates), which invert the data onto the SCSI bus
	// and gate it with I/O. All eight gates are combined in one module.
	inverterWithOutputEnable scsiOutputInverter(
		.D(dataInLatchQ),
		.OE(scsi_InO),
		.Q(scsi_nDATA_out)
	);

	// Data out buffer to the BBC. The Acorn host adaptor uses a 74LS240
	// inverting buffer enabled by a read of &FC40. It is not a latch: the
	// drive holds the data on the bus while the BBC reads it.
	ttl74240 dataOutBuffer(
		.A(scsi_nDATA_in),
		.nOE(nFC40RD),
		.Y(data_out)
	);

	// Status byte. The SCSI control lines are inverted (so 1 = asserted)
	// and gathered into one byte.
	wire [7:0] statusByte;

	assign statusByte[0] = ~scsi_nMSG;
	assign statusByte[1] = ~scsi_nBSY;
	assign statusByte[2] = 1'b0;	// Always 0
	assign statusByte[3] = 1'b0;	// Always 0
	assign statusByte[4] = IRQ;
	assign statusByte[5] = ~scsi_nREQ;
	assign statusByte[6] = ~scsi_InO;
	assign statusByte[7] = ~scsi_CnD;

	// Status latch. As with the data in latch, the Acorn host adaptor's
	// 74LS373 is replaced with ttl74573, clocked by the &FC41 read strobe.
	ttl74573 statusOutLatch(
		.D(statusByte),
		.LE(nFC41RD),
		.Q(status_out)
	);

	// ACK logic.
	//
	// Every read or write of &FC40 acknowledges a byte. On the Acorn host
	// adaptor, half of a 74LS74 asserts ACK as soon as the access ends
	// (the rising edge of nFC40RD & nFC40WR), and REQ going inactive clears
	// it.
	//
	// Here ACK is delayed to the next rising edge of 1MHzE, about 500ns
	// after the access ends. ttl74573 updates the data in latch at the end
	// of a write to &FC40 (the original 74LS373 was transparent, so the
	// byte was on the bus during the write). With ACK at the end of the
	// access too, the new byte would change at the same moment as ACK,
	// with none of the setup time SCSI requires. The delay lets the data
	// settle first, much as the Acorn host adaptor did. (On Rev 03+ boards
	// this also covers the parity bit.)
	//
	// Stage 1 (ackDue) records that an access has ended. Stage 2 (scsi_ACK)
	// asserts ACK on the next 1MHzE rising edge, and then clears stage 1.
	// Both stages are cleared when REQ goes inactive, as before.
	wire ackLogicClk;
	wire ackLogicClr;
	assign ackLogicClk = nFC40RD & nFC40WR;   // rises at the end of an &FC40 access
	assign ackLogicClr = statusByte[5];       // REQ asserted
	wire scsi_ACK;

	// Stage 1: an access to &FC40 has ended, so an ACK is due
	wire ackDue;
	dff_asyncres ackDueLogic(
		.D(1'b1),
		.CLK(ackLogicClk),
		.nCLR(~scsi_ACK & ackLogicClr),  // cleared once ACK is out, or when REQ goes inactive
		.Q(ackDue)
	);

	// Stage 2: assert ACK on the next rising edge of 1MHzE
	dff_asyncres ackLogic(
		.D(ackDue),
		.CLK(bbc_1MHZE),
		.nCLR(ackLogicClr),              // cleared when REQ goes inactive
		.Q(scsi_ACK)
	);

	assign scsi_nACK = (scsi_ACK) ? 1'b0 : 1'bz;

	// SEL logic. Half of a 74LS74 on the Acorn host adaptor: a write to
	// &FC42 asserts SEL, and BSY going active or a BBC reset clears it.
	// SEL is not cleared if the selection times out, so the host must
	// clear it (for example with a reset) if no drive answers.
	wire selLogicClr;
	assign selLogicClr = scsi_nBSY & bbc_nRST;
	wire scsi_SEL;

	dff_asyncres selLogic(
		.D(1'b1),
		.CLK(nFC42WR),
		.nCLR(selLogicClr),
		.Q(scsi_SEL)
	);

	assign scsi_nSEL = (scsi_SEL) ? 1'b0 : 1'bz;

	// IRQ logic, first stage. Half of a 74LS74 on the Acorn host adaptor:
	// a write to &FC43 stores bit 0 of the BBC data bus (taken before the
	// data in latch) as the IRQ enable. A BBC reset clears it.
	wire irqFirstStageQ;

	dff_asyncres irqLogicFirstStage(
		.D(bbc_DATA_in[0]),
		.CLK(nFC43WR),
		.nCLR(bbc_nRST),
		.Q(irqFirstStageQ)
	);

	// IRQ logic, second stage: a NAND SR latch, as on the Acorn host
	// adaptor. The names follow the 74LS00 pins used there: nS on pin 5,
	// nR on pin 1, Q on pin 6.
	wire pin1;
	wire pin5;
	assign pin1 = ~statusByte[5];
	assign pin5 = irqFirstStageQ;
	wire pin2and6, pin3and4;

	nand (pin3and4, pin1, pin2and6);
	nand (pin2and6, pin3and4, pin5);

	assign IRQ = ~pin2and6;

endmodule

`default_nettype wire
