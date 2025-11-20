//======================================================================
//  File Name   : main_decoder.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-11-5
//  Description : decode instruction then produce domain control signal
//  Dependencies: None
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//    2025-11-25  Qiao Zhang      Initial creation
//======================================================================

//=============================================================================
//Instruction |  OpCode   |RegWrite|ALUSrc|MemWrite|ResultSrc|Branch|ALUop|Jump
//  lw        |  0000011  |   1    |  1   |   0    |  01     |  0   | 00  | 0
//  sw        |  0100011  |   0    |  1   |   1    |  xx     |  0   | 00  | 0
// or(R-type) |  0110011  |   1    |  0   |   0    |  00     |  0   | 10  | 0
//  beq       |  1100011  |   0    |  0   |   0    |  xx     |  1   | 01  | 0
//addi(I-type)|  0010011  |   1    |  1   |   0    |  00     |  0   | 10  | 0
//   jal      |  1101111  |   1    |  1   |   0    |  10     |  0   | xx  | 1
`timescale 1ns / 1ps


module main_decoder (
    output reg PCWrite_o,
    output reg  [1 : 0] ResultSrc_o,
    output reg  MemWrite_o,
    output reg  [1 : 0]ALUSrcA_o,
    output reg  [1 : 0]ALUSrcB_o,
    output reg  RegWrite_o,
    output reg  [1 : 0] ALUOp_o,
    output reg  AddrSrc_o,
    output reg  IRWrite_o,
    output reg  StateValid_o,
    output wire [3 : 0] CurrentState_o,//for testbench

    input  wire  [6 : 0] OP_i,
    input  wire  [3 : 0] ALUStatusFlags_i,//{N,Z,C,V}
    input  wire  Clk_i,
    input  wire  Rst_n_i
);
    //==================================================================
    //        localparam define: assembly code mnemonic
    //==================================================================
    localparam LW       = 7'b000_0011;
    localparam SW       = 7'b010_0011;
    localparam R_TYPE   = 7'b011_0011;
    localparam BEQ      = 7'b110_0011;
    localparam I_TYPE   = 7'b001_0011;
    localparam JAL      = 7'b110_1111;

    //==================================================================
    //        localparam define: moore FSM state definition
    //==================================================================
    localparam [3 : 0] Rst_FSM      = 4'b1111;//Reset State
    localparam [3 : 0] Fetch_FSM    = 4'b0000;
    localparam [3 : 0] Decode_FSM   = 4'b0001;
    localparam [3 : 0] MemAddr_FSM  = 4'b0010;
    localparam [3 : 0] MemRead_FSM  = 4'b0011;
    localparam [3 : 0] MemWB_FSM    = 4'b0100;
    localparam [3 : 0] MemWrite_FSM = 4'b0101;
    localparam [3 : 0] ExecuteR_FSM = 4'b0110;
    localparam [3 : 0] ALUWB_FSM    = 4'b0111;
    localparam [3 : 0] ExecuteI_FSM = 4'b1000;
    localparam [3 : 0] JAL_FSM      = 4'b1001;
    localparam [3 : 0] BEQ_FSM      = 4'b1010;

    reg [3 : 0] current_state;
    reg [3 : 0] next_state;

    //define some main_decoder internal signal for state
    reg [1:0] ResultSrc_r;
    reg  MemWrite_r;
    reg  [1 : 0]ALUSrcA_r;
    reg  [1 : 0]ALUSrcB_r;
    reg  RegWrite_r;
    reg  [1 : 0] ALUOp_r;
    reg  AddrSrc_r;
    reg  IRWrite_r;
    reg  StateValid_r;
    //define some main_decoder internal signal for PCWrite_o
    reg branch_r;
    reg pc_update_r;
    assign CurrentState_o = current_state;//just for test


    //===============================================================
    //          FSM logic
    //===============================================================

    //=============First Stage: next state update： sequential logic======================
    always @(posedge Clk_i or negedge Rst_n_i) begin
        if(!Rst_n_i) begin
            current_state <= Rst_FSM;
        end else begin
            current_state <= next_state;
        end
    end

    //=============Second Stage: next state produce： combinational logic======
    always @(*) begin
        next_state = Fetch_FSM;

        case(current_state)
            Rst_FSM : begin
                next_state = Fetch_FSM;
            end

            Fetch_FSM: begin
                next_state = Decode_FSM;
            end

            Decode_FSM: begin
                case(OP_i)
                    LW, SW  : next_state   = MemAddr_FSM;
                    R_TYPE  : next_state   = ExecuteR_FSM;
                    I_TYPE  : next_state   = ExecuteI_FSM;
                    JAL     : next_state   = JAL_FSM;
                    BEQ     : next_state   = BEQ_FSM;
                    default : next_state   = Fetch_FSM;
                endcase
            end

            MemAddr_FSM: begin
                case (OP_i)
                    LW      : next_state   = MemRead_FSM;
                    SW      : next_state   = MemWrite_FSM;
                    default : next_state   = Fetch_FSM;
                endcase
            end

            MemRead_FSM: begin
                next_state = MemWB_FSM;
            end

            MemWB_FSM: begin
                next_state = Fetch_FSM;
            end

            MemWrite_FSM: begin
                next_state = Fetch_FSM;
            end

            ExecuteR_FSM: begin
                next_state = ALUWB_FSM;
            end

            ALUWB_FSM: begin
                next_state = Fetch_FSM;
            end

            ExecuteI_FSM:begin
                next_state = ALUWB_FSM;
            end

            JAL_FSM: begin
                next_state = ALUWB_FSM;
            end

            BEQ_FSM: begin
                next_state = Fetch_FSM;
            end

            default : next_state = Fetch_FSM;
        endcase
    end

    //=============Third Stage: current stage execute: combinational&sequential logic======
    //output decoder stage(combinational logic)
    always @(*) begin
        //default value: avoid latch
        AddrSrc_r   = 1'b0;
        IRWrite_r   = 1'b0;
        ALUSrcA_r   = 2'b00;
        ALUSrcB_r   = 2'b00;
        ALUOp_r     = 2'b00;
        ResultSrc_r = 2'b00;
        RegWrite_r  = 1'b0;
        MemWrite_r  = 1'b0;
        branch_r    = 1'b0;
        pc_update_r = 1'b0;
        StateValid_r= 1'b0;

        case(next_state)
            Fetch_FSM: begin
                AddrSrc_r   = 1'b0;
                IRWrite_r   = 1'b1;
                ALUSrcA_r   = 2'b00;
                ALUSrcB_r   = 2'b10;
                ALUOp_r     = 2'b00;
                ResultSrc_r = 2'b10;
                pc_update_r = 1'b1;
                StateValid_r= 1'b1;
            end

            Decode_FSM: begin
                ALUSrcA_r   = 2'b01;
                ALUSrcB_r   = 2'b01;
                ALUOp_r     = 2'b00;
                StateValid_r= 1'b1;
            end

            MemAddr_FSM: begin
                ALUSrcA_r = 2'b10;
                ALUSrcB_r = 2'b01;
                ALUOp_r   = 2'b00;
                StateValid_r= 1'b1;
            end

            MemRead_FSM: begin
                ResultSrc_r = 2'b00;
                AddrSrc_r   = 1'b1;
                StateValid_r= 1'b1;
            end

            MemWB_FSM: begin
                ResultSrc_r = 2'b01;
                RegWrite_r  = 1'b1;
                StateValid_r= 1'b1;
            end

            MemWrite_FSM: begin
                ResultSrc_r = 2'b00;
                AddrSrc_r   = 1'b1;
                MemWrite_r  = 1'b1;
                StateValid_r= 1'b1;
            end

            ExecuteR_FSM: begin
                ALUSrcA_r   = 2'b10;
                ALUSrcB_r   = 2'b00;
                ALUOp_r     = 2'b10;
                StateValid_r= 1'b1;
            end

            ALUWB_FSM: begin
                ResultSrc_r = 2'b00;
                RegWrite_r  = 1'b1;
                StateValid_r= 1'b1;
            end

            ExecuteI_FSM: begin
                ALUSrcA_r   = 2'b10;
                ALUSrcB_r   = 2'b01;
                ALUOp_r     = 2'b10;
                StateValid_r= 1'b1;
            end

            JAL_FSM: begin
                ALUSrcA_r   = 2'b01;
                ALUSrcB_r   = 2'b10;
                ALUOp_r     = 2'b00;
                ResultSrc_r = 2'b00;
                pc_update_r = 1'b1;
                StateValid_r= 1'b1;
            end

            BEQ_FSM: begin
                ALUSrcA_r   = 2'b10;
                ALUSrcB_r   = 2'b00;
                ALUOp_r     = 2'b01;
                ResultSrc_r = 2'b00;
                branch_r    = 1'b1;
                StateValid_r= 1'b1;
            end

            default:StateValid_r = 1'b0;
        endcase
    end

    //output register stage: sequential logic
    always @(posedge Clk_i or negedge Rst_n_i) begin
        if(! Rst_n_i) begin
            //reset state: safe value
            AddrSrc_o   <= 1'b0;
            IRWrite_o   <= 1'b1;
            ALUSrcA_o   <= 2'b00;
            ALUSrcB_o   <= 2'b00;
            ALUOp_o     <= 2'b00;
            ResultSrc_o <= 2'b00;
            RegWrite_o  <= 1'b0;
            MemWrite_o  <= 1'b0;
            StateValid_o<= 1'b0;
            PCWrite_o   <= 1'b0;
        end else begin
            AddrSrc_o   <= AddrSrc_r;
            IRWrite_o   <= IRWrite_r;
            ALUSrcA_o   <= ALUSrcA_r;
            ALUSrcB_o   <= ALUSrcB_r;
            ALUOp_o     <= ALUOp_r;
            ResultSrc_o <= ResultSrc_r;
            RegWrite_o  <= RegWrite_r;
            MemWrite_o  <= MemWrite_r;
            StateValid_o<= StateValid_r;
            PCWrite_o   <= (ALUStatusFlags_i[2] & branch_r) | pc_update_r;
        end
    end
endmodule //main_decoder
