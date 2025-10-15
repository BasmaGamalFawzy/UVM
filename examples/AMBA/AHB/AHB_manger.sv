module fsm (
    input  logic HCLK,
    input  logic HRSTn,

    input  logic HREADY,
    input  logic HRESP,
    
    output logic HWRITE, 
    output logic [31:0] HADDR,
    input  logic [31:0] HRDATA,
    output logic [31:0] HWDATA,
    
    output logic [2:0] HSIZE,
    output logic [3:0] HTRANS,
    output logic [2:0] HBURST,
    
    

);

typedef enum logic [2:0] {
    IDLE,
    SETUP,
    ACCESS,
    WAIT
} state;

state pr , nxt ;

// Sequential Logic
always_ff @(posedge HCLK or negedge HRSTn) begin
    if (!HRSTn)
        pr <= IDLE;
    else
        pr <= nxt;          
end


endmodule