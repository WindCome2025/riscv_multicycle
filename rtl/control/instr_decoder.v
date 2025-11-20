//=========================================================================================
//  File Name   : instr_decoder.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-11-3
//  Description : combinational logic: decode operation to produce immediate source(ImmSrc)
//  Dependencies: None
//  License     : MIT
//-----------------------------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//    2025-11-3  Qiao Zhang      Initial creation
//=========================================================================================

//===================================================================================
//         Main operation instruction <----->  ImmSrc
//-----------------------------------------------------------------------------------
//Instruction           |      OpCode           | ImmSrc
//R-type                |      0110011          |  xx
//I-type                |      0010011          |  00
//Load-type             |      0000011          |  00
//Store-type            |      0100011          |  01
//Condition-type        |      1100011          |  10
//JAL                   |      1101111          |  11

`timescale 1ns / 1ps

module instr_decoder (
    output reg  [1 : 0] imm_src_o,
    input  wire [6 : 0] opcode_i
);
    //declare some localparams for instruction type
    localparam [6 : 0] R_TYPE = 7'b0110011;
    localparam [6 : 0] I_TYPE = 7'b0010011;
    localparam [6 : 0] L_TYPE = 7'b0000011;
    localparam [6 : 0] S_TYPE = 7'b0100011;
    localparam [6 : 0] B_TYPE = 7'b1100011;
    localparam [6 : 0] J_TYPE = 7'b1101111;

    always @(*) begin
        case (opcode_i)
            I_TYPE, L_TYPE: imm_src_o = 2'b00;
            S_TYPE        : imm_src_o = 2'b01;
            B_TYPE        : imm_src_o = 2'b10;
            J_TYPE        : imm_src_o = 2'b11;
            default       : imm_src_o = 2'b00;
        endcase
    end
endmodule //instr_decoder
