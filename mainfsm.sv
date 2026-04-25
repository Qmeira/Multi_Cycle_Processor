module mainfsm (
    input  logic       clk,
    input  logic       reset,
    input  logic [6:0] op,
    output logic       pcupdate,
    output logic       branch,
    output logic       regwrite,
    output logic       memwrite,
    output logic       irwrite,
    output logic [1:0] resultsrc,
    output logic [1:0] alusrcb,
    output logic [1:0] alusrca,
    output logic       adrsrc,
    output logic [1:0] aluop
);

    typedef enum logic [3:0] {
        FETCH, DECODE, MEMADR, MEMREAD, MEMWB, 
        MEMWRITE, EXECUTER, ALUWB, EXECUTEI, JAL, BEQ
    } statetype;

    statetype state, nextstate;

    // State Register
    always_ff @(posedge clk or posedge reset) begin
        if (reset) state <= FETCH;
        else       state <= nextstate;
    end

    // Next State Logic 
    always_comb begin
        case (state)
            FETCH:    nextstate = DECODE;
            DECODE: begin
                case (op)
                    7'b0000011: nextstate = MEMADR;   // lw
                    7'b0100011: nextstate = MEMADR;   // sw
                    7'b0110011: nextstate = EXECUTER; // R-type
                    7'b0010011: nextstate = EXECUTEI; // I-type ALU
                    7'b1101111: nextstate = JAL;      // jal
                    7'b1100011: nextstate = BEQ;      // beq
                    default:    nextstate = FETCH;
                endcase
            end
            MEMADR: begin
                case (op)
                    7'b0000011: nextstate = MEMREAD;  // lw
                    7'b0100011: nextstate = MEMWRITE; // sw
                    default:    nextstate = FETCH;
                endcase
            end
            MEMREAD:  nextstate = MEMWB;
            MEMWB:    nextstate = FETCH;
            MEMWRITE: nextstate = FETCH;
            EXECUTER: nextstate = ALUWB;
            ALUWB:    nextstate = FETCH;
            EXECUTEI: nextstate = ALUWB;
            JAL:      nextstate = ALUWB;
            BEQ:      nextstate = FETCH;
            default:  nextstate = FETCH;
        endcase
    end

    // Output Logic (Default all to 0 to provide a deterministic value) 
    always_comb begin
        pcupdate  = 1'b0;
        branch    = 1'b0;
        regwrite  = 1'b0;
        memwrite  = 1'b0;
        irwrite   = 1'b0;
        resultsrc = 2'b00;
        alusrcb   = 2'b00;
        alusrca   = 2'b00;
        adrsrc    = 1'b0;
        aluop     = 2'b00;

        // Active outputs based on current state 
        case (state)
            FETCH: begin
                adrsrc    = 1'b0;
                irwrite   = 1'b1;
                alusrca   = 2'b00;
                alusrcb   = 2'b10;
                aluop     = 2'b00;
                resultsrc = 2'b10;
                pcupdate  = 1'b1;
            end
            DECODE: begin
                alusrca   = 2'b01;
                alusrcb   = 2'b01;
                aluop     = 2'b00;
            end
            MEMADR: begin
                alusrca   = 2'b10;
                alusrcb   = 2'b01;
                aluop     = 2'b00;
            end
            MEMREAD: begin
                resultsrc = 2'b00;
                adrsrc    = 1'b1;
            end
            MEMWB: begin
                resultsrc = 2'b01;
                regwrite  = 1'b1;
            end
            MEMWRITE: begin
                resultsrc = 2'b00;
                adrsrc    = 1'b1;
                memwrite  = 1'b1;
            end
            EXECUTER: begin
                alusrca   = 2'b10;
                alusrcb   = 2'b00;
                aluop     = 2'b10;
            end
            ALUWB: begin
                resultsrc = 2'b00;
                regwrite  = 1'b1;
            end
            EXECUTEI: begin
                alusrca   = 2'b10;
                alusrcb   = 2'b01;
                aluop     = 2'b10;
            end
            JAL: begin
                alusrca   = 2'b01;
                alusrcb   = 2'b10;
                aluop     = 2'b00;
                resultsrc = 2'b00;
                pcupdate  = 1'b1;
            end
            BEQ: begin
                alusrca   = 2'b10;
                alusrcb   = 2'b00;
                aluop     = 2'b01;
                resultsrc = 2'b00;
                branch    = 1'b1;
            end
        endcase
    end
endmodule