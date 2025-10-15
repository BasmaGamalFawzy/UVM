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
                                if (n_pr == dvsr-1) begin
                                    n_nxt     = 0 ;
                                    nxt_state = read ; end
                                else begin
                                    n_nxt     = n_pr + 1 ;
                                    nxt_state = cpha_delay ; end
                            end
                            else    nxt_state = read ;
                        end
                        
            read        : begin
                            if (n_pr == dvsr-1) begin
                                n_nxt     = 0 ;
                                si_nxt    = {si_pr[width-2:0], miso} ; // shift in
                                nxt_state = drive ; end 
                            else begin
                                n_nxt = n_pr + 1 ;
                                nxt_state = read ; end
                          end

            drive       : begin
                            if (n_pr == dvsr-1) begin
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