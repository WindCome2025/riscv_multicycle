`timescale  1ns / 1ps

module tb_cpu;

// cpu Parameters
parameter PERIOD = 10;
parameter WIDTH  = 32;

// cpu Inputs
reg   Clk_i ;
reg   Rst_n_i;

// cpu Outputs
wire  [WIDTH-1:0]  PC_o                    ;
wire  [WIDTH-1:0]  Instr_o                 ;
wire  [WIDTH-1:0]  ALUResult_o             ;
wire  [WIDTH-1:0]  WD_o                    ;
wire  [WIDTH-1:0]  RD_o                    ;
wire  [WIDTH-1:0]  WD3_o                   ;
wire  [3:0]   CurrentState_o               ;

initial
begin
    forever #(PERIOD/2)  Clk_i=~Clk_i;
end

initial
begin
    Clk_i = 1'b0;
    #(PERIOD)   Rst_n_i  = 1'b0;
    #(PERIOD)   Rst_n_i  = 1'b1;
end

cpu #(
    .WIDTH ( WIDTH ))
 u_cpu (
    .Clk_i                   ( Clk_i                    ),
    .Rst_n_i                 ( Rst_n_i                  ),

    .CurrentState_o          ( CurrentState_o           ),
    .WD3_o                   ( WD3_o        [WIDTH-1:0] ),
    .PC_o                    ( PC_o         [WIDTH-1:0] ),
    .Instr_o                 ( Instr_o      [WIDTH-1:0] ),
    .ALUResult_o             ( ALUResult_o  [WIDTH-1:0] ),
    .WD_o                    ( WD_o         [WIDTH-1:0] ),
    .RD_o                    ( RD_o         [WIDTH-1:0] )
);

initial
begin
    #(PERIOD*30);
    $finish;
end

initial begin
    $monitor("Time=%0t | PC=%h | Instr=%h | ALU=%h | WD=%h | RD=%h |WD3=%h | CurrentState_o=%b,x5=%h | x6=%h | x7=%h",
     $time, PC_o, Instr_o, ALUResult_o, WD_o, RD_o, WD3_o,CurrentState_o,tb_cpu.u_cpu.cpu_regfile.regs[5], tb_cpu.u_cpu.cpu_regfile.regs[6],
     tb_cpu.u_cpu.cpu_regfile.regs[7]);
end

endmodule
