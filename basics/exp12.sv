// tlm  + sequencer _ uvm_transaction 
// tlm has three methods: put , get , write 
// communcation goes between port (square) & export/impl (circle)
// how initiate the communication is the port (initiator) & the other end is the export/impl
// in put, the producer is the port and the consumer is the export/impl
// in get, the producer is the export/impl and the consumer is the port
// export vs impl: export is a middle layer, impl is the end that has implementation
// analysis port (diamond) can be used to send data to multiple consumers (export) & uses write
/*  uvm_tree:
    top_class 
        └──a
            └── aa
            └── ab
        └── b
            └── ba
            └── bb
*/ 

/* ports: 
**port -> export/impl
   -------------------------------
   ** aa -> ab  : put method + channel name : ch_aa_bb  
      aa :  data producer & port : create port + call put method
      ab :  data consumer & imp  : create impl + write put task
      a  : connect channel betwee aa & ab 
    ------------------------------
    -------------------------------
   ** aa -> ba  : put method + channel name : ch_aa_ba  
      aa :  data producer & port : create port + call put method
      a  :  port 
      b  : export 
      ab : data consumer & imp  : create impl + write put task
      top_class : connect channel between aa & ab

*/
`include "uvm_macros.svh" 
import uvm_pkg::*;

class my_transaction extends uvm_sequence_item;
 rand logic [7:0] a, b;
 rand logic [8:0] c;
endclass

class aa extends uvm_component;
`uvm_component_utils(aa)
my_transaction t;
uvm_blocking_put_port #(my_transaction) ch_aa_ab;
uvm_blocking_put_port #(my_transaction) ch_aa_ba;
// #(my_transaction, top_class.b.ba) imp_aa_ba;
function new(string name = "aa", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
ch_aa_ab = new("ch_aa_ab", this);
ch_aa_ba = new("ch_aa_ba", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction 
task run_phase(uvm_phase phase);
 phase.raise_objection(this);
 for (int i = 0; i < 10; i++) begin
    t = new();
    t.randomize();
    `uvm_info("aa", $sformatf("Transaction created: a=%0d, b=%0d, c=%0d", t.a, t.b, t.c), UVM_NONE);
    ch_aa_ab.put(t); 
    ch_aa_ba.put(t); end 
 phase.drop_objection(this);
endtask
endclass 

class ab extends uvm_component;
`uvm_component_utils(ab)
uvm_blocking_put_imp #(my_transaction, ab) ch_aa_ab;
function new(string name = "ab", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
ch_aa_ab = new("ch_aa_ab", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction 
task put(my_transaction t);
 `uvm_info("ab", $sformatf("Received transaction: a=%0d, b=%0d, c=%0d", t.a, t.b, t.c), UVM_NONE);
endtask
endclass 

class a extends uvm_component;
`uvm_component_utils(a)
aa aa_inst;
ab ab_inst;
uvm_blocking_put_port #(my_transaction) ch_aa_ba ; 
function new(string name = "a", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
aa_inst = aa::type_id::create("aa_inst", this);
ab_inst = ab::type_id::create("ab_inst", this);
ch_aa_ba = new("ch_aa_ab", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
aa_inst.ch_aa_ab.connect(ab_inst.ch_aa_ab);
aa_inst.ch_aa_ba.connect(ch_aa_ba);
endfunction     
endclass 

class ba extends uvm_component;
`uvm_component_utils(ba)
uvm_blocking_put_imp #(my_transaction , ba) ch_aa_ba;
function new(string name = "ba", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
ch_aa_ba = new("ch_aa_ba", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction 
task put(my_transaction t);
 `uvm_info("ba", $sformatf("Received transaction: a=%0d, b=%0d, c=%0d", t.a, t.b, t.c), UVM_NONE);
endtask
endclass 

class bb extends uvm_component;
`uvm_component_utils(bb)
function new(string name = "bb", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction 
endclass 

class b extends uvm_component;
`uvm_component_utils(b)
ba ba_inst;
bb bb_inst; 
uvm_blocking_put_export #(my_transaction) ch_aa_ba;
function new(string name = "b", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
ba_inst = ba::type_id::create("ba_inst", this);
bb_inst = bb::type_id::create("bb_inst", this);
ch_aa_ba = new("ch_aa_ba", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
ch_aa_ba.connect(ba_inst.ch_aa_ba);
endfunction 
endclass 

class top_class extends uvm_component;
`uvm_component_utils(top_class)
a a_inst;
b b_inst;
function new(string name = "top_class", uvm_component parent=null);
 super.new(name, parent);   
endfunction 
function void build_phase(uvm_phase phase); 
super.build_phase(phase);
a_inst = a::type_id::create("a_inst", this);
b_inst = b::type_id::create("b_inst", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
a_inst.ch_aa_ba.connect(b_inst.ch_aa_ba);
endfunction 
function void end_of_elaboration_phase(uvm_phase phase);
super.end_of_elaboration_phase(phase);  
uvm_top.print_topology();
endfunction
endclass        

module top;
initial begin
run_test("top_class");
uvm_top.finish_on_completion = 1; end
endmodule