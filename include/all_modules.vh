//======================================================================
//  File Name   : all_modules.vh
//  Description : Centralized include header for all RTL modules
//  Author      : Qiao Zhang
//======================================================================

`ifndef ALL_MODULES_VH
`define ALL_MODULES_VH

//-----------------------------
// ALU-related modules
//-----------------------------
`include "rtl/alu/fulladder1.v"
`include "rtl/alu/adder32_ripple.v"
`include "rtl/alu/alu.v"

//-----------------------------
// BASIC modules
//-----------------------------
`include "rtl/basic/and32.v"
`include "rtl/basic/or32.v"
`include "rtl/basic/mux2.v"
`include "rtl/basic/mux3.v"
`include "rtl/basic/imm_extend.v"

//-----------------------------
// CONTROL modules
//-----------------------------
`include "rtl/control/alu_decoder.v"
`include "rtl/control/main_decoder.v"

//-----------------------------
// CPU Core modules
//-----------------------------
`include "rtl/cpu/cpu.v"
`include "rtl/cpu/pc_update.v"

//-----------------------------
// MEMORY modules
//-----------------------------
`include "rtl/memory/data_mem.v"
`include "rtl/memory/instr_mem.v"

//-----------------------------
// REGISTER FILE
//-----------------------------
`include "rtl/register_file/regfile.v"

`endif
