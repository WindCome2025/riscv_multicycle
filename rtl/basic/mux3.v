//======================================================================
//  File Name   : mux3.v
//  Version     : 1.1
//  Author      : Qiao Zhang
//  Date        : 2025-10-28
//  Description : 3-input MUX(32bits)
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//     2025-10-23  Qiao Zhang      Initial creation
//     2025-10-28  Qiao Zhang      Updated naming conventions
//======================================================================

`timescale 1ns/1ps

module mux3#(
    parameter WIDTH = 32
)(
    output reg  [WIDTH-1 : 0] y_o,
    input  wire [WIDTH-1 : 0] a_i,
    input  wire [WIDTH-1 : 0] b_i,
    input  wire [WIDTH-1 : 0] c_i,
    input  wire [1:0]  sel_i
);

    //combinational logic
    always @(*) begin//00 selects a_i, 01 selects b_i ,10 selects c_i ,11 assign 1 into y_o
        case (sel_i)
            2'b00 : y_o = a_i;
            2'b01 : y_o = b_i;
            2'b10 : y_o = c_i;
            default: y_o = 32'hFFFF_FFFF;
        endcase
    end

endmodule//mux3
