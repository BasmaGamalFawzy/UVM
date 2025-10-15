// some spi controller offers configurable MSB/LSB transfer direction & width
// here, we assume 8-bit with MSB is transferred first 
//-------------------------------------------------------------------------------------------------
// SPI master controller used to: 
// 1. shift in and shift out data bit by bit at a specific rate 
// 2. generate the SPI clock for 4 modes (cpol, cpha) 
// processor check slave clk mode and set cpol, cpha of spi master controlleraccordingly
// The SPI controller is constructed by an FSMD and special output logic to generate the SPI clock
//-------------------------------------------------------------------------------------------------
// spi master controller pins:
// 1. spi master & spi slave interface: 
//    input: miso
//    output: mosi, s_clk
// 2. processor interface:
//    input: clk, start, data_in[7:0], cpol, cpha , dvsr[15:0]
//    output: data_out[7:0], done, ready
//-------------------------------------------------------------------------------------------------
// spi controller is a part of processor peripherals and there are preserved registers for spi
// if we wrote on the registers directly, it called direct access or bare-metal access, 
// so, we write a spi driver to use more abstracted functions to access the spi controller
// spi master block has: 
// DMA, interrupt handler, fifo, shift control, clk divider, controller, slave interface
// spi master is a slave of the processor bus so it needs salve interface to interact with the bus
// ------------------------------------------------------------------------------------------------- 
// counters in fsm doesn't work the same way as VHDL 
// in VHDL, counters are declared as variables that are immediately assigned before clock 
// in SV, counters are declared as int or logic and ask & update their values will create unstabe feedback loop
// so we use induced flip-flop to store the counter values and update them in clk 
//-------------------------------------------------------------------------------------------------
// dvsr: here is the number of clk cycles for half spi clk period
//-------------------------------------------------------------------------------------------------

module spi_master #(width = 8)
(   input  logic clk , rst , start ,
    input  logic cpol , cpha ,
    input  logic [15:0] dvsr , 
    input  logic [width-1:0] data_in ,
    output logic [width-1:0] data_out , 
    output logic done , 
    output logic ready,
    input  logic miso ,
    output logic mosi , 
    output logic s_clk  );
       
    
    typedef enum logic [1:0] {idle , cpha_delay , read , drive} state ;
    state pr_state , nxt_state ;

    int b_pr , b_nxt , n_pr , n_nxt ; // bit counter & clk divider counter
    logic s_clk_reg ;
    logic [width-1:0] si_pr , si_nxt , so_pr , so_nxt ; // shift register
    
    // state register
    always_ff @(posedge clk) 
        if (rst == 1) begin 
            b_pr <= 0 ;
            n_pr <= 0 ;
            pr_state <= idle ; end
        else  begin
            b_pr  <= b_nxt  ;
            n_pr  <= n_nxt  ;
            si_pr <= si_nxt ;
            so_pr <= so_nxt ;
            pr_state <= nxt_state ; end

    // next state logic
    always @(*)  begin
        b_nxt     = b_pr;
        n_nxt     = n_pr;
        si_nxt    = si_pr;
        so_nxt    = so_pr;
        done      = 0;
        ready     = 0;
       
        case (pr_state) 
            idle        : begin
                            if (start == 1) begin
                                b_nxt     = 0 ;
                                n_nxt     = 0 ;
                                so_nxt    = data_in ;
                                done      = 0 ;
                                ready     = 0 ;
                                nxt_state = cpha_delay ; end
                            else begin
                                ready     = 1 ;
                                nxt_state = idle ; end
                        end
            cpha_delay  : begin
                            if (cpha == 1) begin 
                                if (n_pr == dvsr) begin
                                    n_nxt     = 0 ;
                                    nxt_state = read ; end
                                else begin
                                    n_nxt     = n_pr + 1 ;
                                    nxt_state = cpha_delay ; end
                            end
                            else    nxt_state = read ;
                        end
                        
            read        : begin
                            if (n_pr == dvsr) begin
                                n_nxt     = 0 ;
                                si_nxt    = {si_pr[width-2:0], miso} ; // shift in
                                nxt_state = drive ; end 
                            else begin
                                n_nxt = n_pr + 1 ;
                                nxt_state = read ; end
                          end

            drive       : begin
                            if (n_pr == dvsr) begin
                                n_nxt  = 0 ;
                                so_nxt = {so_pr[width-2:0], 1'b0} ; 
                                if (b_pr == width-1) begin
                                    done = 1 ;
                                    nxt_state = idle ; end
                                else  begin
                                    b_nxt     = b_pr + 1 ;
                                    nxt_state = read ; end
                            end
                            else begin
                                n_nxt     = n_pr + 1 ;
                                nxt_state = drive ; end
                            end
                                
            default : nxt_state = idle ;
        endcase
    end
assign mosi = so_pr[width-1] ;
assign data_out = si_pr ; 
assign s_clk_reg = (pr_state == read && cpha ) || (pr_state == drive && !cpha);
assign s_clk = (cpol == 0) ? s_clk_reg : ~s_clk_reg ; 
endmodule

module top ;
  parameter width = 8;
  logic clk = 0 ;
  logic rst = 1 ;
  logic cpol = 0, cpha = 0 ;
  logic [15:0] dvsr = 2 ;
  logic [width-1:0] data_in , data_out ;
  logic done , start , ready , miso , mosi , s_clk ; 
  int mode = 0 ;

  spi_master #(width) dut
(   clk , rst , start,
    cpol , cpha ,
    dvsr , 
    data_in ,
    data_out , 
    done , 
    ready,
    miso ,
    mosi , 
    s_clk  );
  
  always  #5ns   clk = ~clk;
 
  always @(done) begin 
    
    if (done) 
        case (mode)
                         
            1: begin 
               $display ("Mode 1 Testing: CPOL = 0 , CPHA = 1 ") ;
               cpol  = 0 ;
               cpha  = 1 ;
               @(posedge clk) start = 1;
               @(posedge clk) start = 0;
               mode = 2; end
            
            2: begin
               $display ("Mode 2 Testing: CPOL = 1 , CPHA = 0 ") ;
               cpol  = 1 ;
               cpha  = 0 ; 
               @(posedge clk) start = 1;
               @(posedge clk) start = 0;
               mode = 3 ; end
            3: begin
               $display ("Mode 3 Testing: CPOL = 1 , CPHA = 1 ") ;
               cpol  = 1 ;
               cpha  = 1 ;
               @(posedge clk) start = 1;
               @(posedge clk) start = 0;
               mode = 4 ; end
            4: $finish ;
        endcase
               
  end
    
  initial begin 
    #20ns rst = 0 ;
    miso = 1 ;
    data_in = 8'b01010101 ;
    start = 1 ; 
    $display ("Mode 0 Testing: CPOL = 0 , CPHA = 0 ") ;
    mode = 1 ;
    @(posedge clk) start = 0 ;
    end
    
    
  
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
  end
  
    
endmodule 