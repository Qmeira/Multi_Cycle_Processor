module controller (
    input  logic       clk, 
    input  logic       reset, 
    input  logic [6:0] op, 
    input  logic [2:0] funct3, 
    input  logic       funct7b5, 
    input  logic       zero, 
    output logic [1:0] immsrc, 
    output logic [1:0] alusrca, alusrcb, 
    output logic [1:0] resultsrc, 
    output logic       adrsrc, 
    output logic [2:0] alucontrol, 
    output logic       irwrite, pcwrite, 
    output logic       regwrite, memwrite 
);

    // Internal signals for wires between sub-modules
    logic [1:0] aluop;
    logic       branch;
    logic       pcupdate;

    // Instantiate the Main FSM 
    mainfsm fsm (
        .clk(clk),
        .reset(reset),
        .op(op),
        .pcupdate(pcupdate),
        .branch(branch),
        .regwrite(regwrite),
        .memwrite(memwrite),
        .irwrite(irwrite),
        .resultsrc(resultsrc),
        .alusrcb(alusrcb),
        .alusrca(alusrca),
        .adrsrc(adrsrc),
        .aluop(aluop)
    );

    // Instantiate the ALU Decoder 
    aludec ad (
        .opb5(op[5]),
        .funct3(funct3),
        .funct7b5(funct7b5),
        .ALUOp(aluop),
        .ALUControl(alucontrol)
    );

    // Instantiate the Instruction Decoder 
    instrdec id (
        .op(op),
        .ImmSrc(immsrc)
    );

    // PCWrite Logic based on the top right of Figure 1 
    assign pcwrite = pcupdate | (branch & zero);

endmodule