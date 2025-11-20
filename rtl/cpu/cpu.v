//======================================================================
//  File Name   : cpu.v
//  Version     : 1.0
//  Author      : Qiao Zhang
//  Date        : 2025-10-27
//  Description : top module for risc-v 32-bits
//  Dependencies: all the files
//  License     : MIT
//----------------------------------------------------------------------
//  Revision History:
//      Date        Author          Description
//    2025-10-27  Qiao Zhang      Initial creation
//======================================================================

`timescale 1ns / 1ps

module cpu #(
    parameter int WIDTH = 32
)(
    output wire [WIDTH-1 : 0] PC_o,
    output wire [WIDTH-1 : 0] Instr_o,
    output wire [WIDTH-1 : 0] ALUResult_o,
    output wire [WIDTH-1 : 0] WD_o,
    output wire [WIDTH-1 : 0] RD_o,
    output wire [WIDTH-1 : 0] WD3_o,
    output wire [3:0]CurrentState_o,

    input  wire Clk_i,
    input  wire Rst_n_i
);


    //define PCUpdate unit port signal
    reg  [WIDTH-1 : 0] PCUpdate2MUX2_pc_w;

    //define MUX2 unit port signal
    wire [WIDTH-1 : 0] MUX22UnifiedMem_addr_w;

    //define UnifiedMem unit port signal
    reg [WIDTH-1 : 0] A2UnifiedMem_wd_w;
    wire [WIDTH-1 : 0] UnifiedMem2IR_rd_w;

    //define IR unit port signal
    reg  [WIDTH-1 : 0] IR2MUX3_old_pc_w;
    reg  [WIDTH-1 : 0] IR2RegFile_instr_w;

    //define Data Register unit port signal
    reg  [WIDTH-1 : 0] Data2MUX3_data_w;

    //define main_decoder of control unit port signal
    wire MainDecoder2PCUpdata_pc_write_w;
    wire [1 : 0] MainDecoder2MUX3_result_src_w;
    wire MainDecoder2UnifiedMem_mem_write_w;
    wire [1 : 0] MainDecoder2MUX3_alu_src_a_w;
    wire [1 : 0] MainDecoder2MUX3_alu_src_b_w;
    wire MainDecoder2RegFile_reg_write_w;
    wire [1 : 0] MainDecoder2ALUDecoder_alu_op_w;
    wire MainDecoder2MUX2_addr_src_w;
    wire MainDecoder2IR_ir_write_w;

    //define ALUDecoder of control unit port signal
    wire [2:0] ALUDecoder2ALU_alu_control_w;

    //define InstrDecoder of control unit port signal
    wire [1 : 0] InstrDecoder2ImmExtend_imm_src_w;

    //define RegFile port signal
    wire [WIDTH-1 : 0] RegFile2A_regfile_rd1_w;
    wire [WIDTH-1 : 0] RegFile2A_regfile_rd2_w;
    wire [WIDTH-1 : 0] MUX32RegFile_regfile_wd_w;

    //define A register unit port signal
    reg [WIDTH-1 : 0] A2MUX3_w;

    //define MUX3_SrcA unit signal
    wire [WIDTH-1 : 0] MUX32ALU_SrcA_w;
    //define MUX3_SrcB unit signal
    wire [WIDTH-1 : 0] MUX32ALU_SrcB_w;

    //define ALU unit port signal
    wire [WIDTH-1 : 0] ALU2ALUOut_alu_result_w;
    wire [3 : 0] ALU2MainDecoder_alu_status_flags_w;

    //define ALUOut register unit port signal
    reg  [WIDTH-1 : 0] ALUOut2MUX3_alu_out_w;

    //define Result Register unit port signal
    wire [WIDTH-1 : 0] Result2RegFile_result_w;

    //define imm_extend unit port signal
    wire [WIDTH-1 : 0] ImmExtend_imm_ext_w;

    //test only
    assign PC_o = PCUpdate2MUX2_pc_w;
    assign Instr_o = IR2RegFile_instr_w;
    assign ALUResult_o = ALU2ALUOut_alu_result_w;
    assign WD_o  = A2UnifiedMem_wd_w;
    assign RD_o  = UnifiedMem2IR_rd_w;
    assign WD3_o = Result2RegFile_result_w;

    //=================================================================
    // Module Instantiation :unified_mem.v main_decoder.v
    // alu_decoder.v instr_decoder.v regfile.v alu.v  mux3.v
    // imm_extend.v adder32_ripple.v
    //=================================================================

    //UnifiedMem Addr mux2 logic
    assign MUX22UnifiedMem_addr_w = (!MainDecoder2MUX2_addr_src_w) ?
                                    PCUpdate2MUX2_pc_w : Result2RegFile_result_w;

    unified_mem cpu_unified_mem(
        .RD_o(UnifiedMem2IR_rd_w),
        .WD_i(A2UnifiedMem_wd_w),
        .Addr_i(MUX22UnifiedMem_addr_w),
        .WE_i(MainDecoder2UnifiedMem_mem_write_w),
        .Clk_i(Clk_i)
    );

    //IR register sequential logic
    always @(posedge Clk_i) begin
        if(MainDecoder2IR_ir_write_w) begin
            IR2RegFile_instr_w <= UnifiedMem2IR_rd_w;
            IR2MUX3_old_pc_w   <= PCUpdate2MUX2_pc_w;
        end
    end

    //Data register sequential logic
    always @(posedge Clk_i) begin
        Data2MUX3_data_w <= UnifiedMem2IR_rd_w;
    end

    main_decoder cpu_main_decoder(
        .PCWrite_o(MainDecoder2PCUpdata_pc_write_w),
        .ResultSrc_o(MainDecoder2MUX3_result_src_w),
        .MemWrite_o (MainDecoder2UnifiedMem_mem_write_w),
        .ALUSrcA_o(MainDecoder2MUX3_alu_src_a_w),
        .ALUSrcB_o(MainDecoder2MUX3_alu_src_b_w),
        .RegWrite_o(MainDecoder2RegFile_reg_write_w),
        .ALUOp_o(MainDecoder2ALUDecoder_alu_op_w),
        .AddrSrc_o(MainDecoder2MUX2_addr_src_w),
        .IRWrite_o(MainDecoder2IR_ir_write_w),
        .StateValid_o(),
        .CurrentState_o(CurrentState_o),
        .OP_i(IR2RegFile_instr_w[6:0]),
        .ALUStatusFlags_i(ALU2MainDecoder_alu_status_flags_w),
        .Clk_i(Clk_i),
        .Rst_n_i(Rst_n_i)
    );

    alu_decoder cpu_alu_decoder(
        .alu_control_o(ALUDecoder2ALU_alu_control_w),
        .alu_op_i(MainDecoder2ALUDecoder_alu_op_w),
        .funct3_2to0_i(IR2RegFile_instr_w[14:12]),
        .funct7_5_i(IR2RegFile_instr_w[30]),
        .op_5_i(IR2RegFile_instr_w[5])
    );

    instr_decoder cpu_instr_decoder(
        .imm_src_o(InstrDecoder2ImmExtend_imm_src_w),
        .opcode_i(IR2RegFile_instr_w[6:0])
    );

    regfile cpu_regfile(
        .RD1_o(RegFile2A_regfile_rd1_w),
        .RD2_o(RegFile2A_regfile_rd2_w),
        .WD_i(Result2RegFile_result_w),
        .RDAddr_i(IR2RegFile_instr_w[11:7]),
        .RS1Addr_i(IR2RegFile_instr_w[19:15]),
        .RS2Addr_i(IR2RegFile_instr_w[24:20]),
        .WE_i(MainDecoder2RegFile_reg_write_w),
        .Clk_i(Clk_i)
    );

    //A register sequential logic
    always @(posedge Clk_i) begin
        A2MUX3_w <= RegFile2A_regfile_rd1_w;
        A2UnifiedMem_wd_w <= RegFile2A_regfile_rd2_w;
    end
    mux3 cpu_alu_mux3_a(
        .y_o(MUX32ALU_SrcA_w),
        .a_i(PCUpdate2MUX2_pc_w),
        .b_i(IR2MUX3_old_pc_w),
        .c_i(A2MUX3_w),
        .sel_i(MainDecoder2MUX3_alu_src_a_w)
    );

    mux3 cpu_alu_mux3_b(
        .y_o(MUX32ALU_SrcB_w),
        .a_i(A2UnifiedMem_wd_w),
        .b_i(ImmExtend_imm_ext_w),
        .c_i('d4),
        .sel_i(MainDecoder2MUX3_alu_src_b_w)
    );

    alu cpu_alu(
        .Result_o(ALU2ALUOut_alu_result_w),
        .ALUFlags_o(ALU2MainDecoder_alu_status_flags_w),
        .A_i(MUX32ALU_SrcA_w),
        .B_i(MUX32ALU_SrcB_w),
        .ALUControl_i(ALUDecoder2ALU_alu_control_w)
    );

    //ALUOut register sequential logic
    always @(posedge Clk_i) begin
        ALUOut2MUX3_alu_out_w <= ALU2ALUOut_alu_result_w;
    end

    mux3 cpu_result_mux3(
        .y_o(Result2RegFile_result_w),
        .a_i(ALUOut2MUX3_alu_out_w),
        .b_i(Data2MUX3_data_w),
        .c_i(ALU2ALUOut_alu_result_w),
        .sel_i(MainDecoder2MUX3_result_src_w)
    );

    imm_extend cpu_imm_extend(
        .imm_o(ImmExtend_imm_ext_w),
        .imm_i(IR2RegFile_instr_w[WIDTH-1:7]),
        .imm_type_i(InstrDecoder2ImmExtend_imm_src_w)
    );

    //pc update logic
    always @(posedge Clk_i or negedge Rst_n_i) begin
        if (! Rst_n_i) begin
            PCUpdate2MUX2_pc_w <= {WIDTH{1'b0}};
        end else if(MainDecoder2PCUpdata_pc_write_w) begin
            PCUpdate2MUX2_pc_w <= Result2RegFile_result_w;
        end
    end

endmodule
