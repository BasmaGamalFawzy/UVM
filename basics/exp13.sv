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
   ** ab <- aa  : get method + channel name : ch_ba_aa
      ab :  data consumer & port : for loop in run phase + call get method
      aa :  data producer & imp  : create impl + write get task
      a  : connect channel betwee aa & ab 
    ------------------------------
    -------------------------------
   ** ba <- aa  : get method + channel name : ch_ba_aa  
      ba :  data consumer & port : for loop in run phase + call get method
      b  :  port 
      a  : export 
      aa : data producer & imp  : create impl + write get task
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
uvm_blocking_get_imp #(my_transaction, aa) ch_ab_aa;
uvm_blocking_get_imp #(my_transaction ,aa) ch_ba_aa;
function new(string name = "aa", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
ch_ab_aa = new("ch_ab_aa", this);
ch_ba_aa = new("ch_ba_aa", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction 
task run_phase(uvm_phase phase);
endtask
task get(output my_transaction t); begin 
    t = new();
    t.randomize();
   `uvm_info("aa", $sformatf("Transaction created: a=%0d, b=%0d, c=%0d", t.a, t.b, t.c), UVM_NONE); end
endtask
endclass 

class ab extends uvm_component;
`uvm_component_utils(ab)
my_transaction t;
uvm_blocking_get_port #(my_transaction) ch_ab_aa;
function new(string name = "ab", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
ch_ab_aa = new("ch_ab_aa", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction 
task run_phase(uvm_phase phase);
 phase.raise_objection(this);
 for (int i = 0; i < 10; i++) begin
  #5;
  ch_ab_aa.get(t);
  `uvm_info("ab", $sformatf("Received transaction: a=%0d, b=%0d, c=%0d", t.a, t.b, t.c), UVM_NONE); end
 phase.drop_objection(this);
endtask
endclass 

class a extends uvm_component;
`uvm_component_utils(a)
aa aa_inst;
ab ab_inst;
uvm_blocking_get_export #(my_transaction) ch_ba_aa ; 
function new(string name = "a", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
aa_inst = aa::type_id::create("aa_inst", this);
ab_inst = ab::type_id::create("ab_inst", this);
ch_ba_aa = new("ch_ba_aa", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
ab_inst.ch_ab_aa.connect(aa_inst.ch_ab_aa);
ch_ba_aa.connect(aa_inst.ch_ba_aa);
endfunction     
endclass 

class ba extends uvm_component;
`uvm_component_utils(ba)
my_transaction t;
uvm_blocking_get_port #(my_transaction) ch_ba_aa;
function new(string name = "ba", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
ch_ba_aa = new("ch_aa_ba", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction 
task run_phase(uvm_phase phase);
 for (int i = 0; i < 10; i++) begin
  #3;
  ch_ba_aa.get(t);
  `uvm_info("ba", $sformatf("Received transaction: a=%0d, b=%0d, c=%0d", t.a, t.b, t.c), UVM_NONE); end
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
uvm_blocking_get_port #(my_transaction) ch_ba_aa;
function new(string name = "b", uvm_component parent=null);
 super.new(name, parent);
endfunction 
function void build_phase(uvm_phase phase);
super.build_phase(phase);
ba_inst = ba::type_id::create("ba_inst", this);
bb_inst = bb::type_id::create("bb_inst", this);
ch_ba_aa = new("ch_ba_aa", this);
endfunction 
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
ba_inst.ch_ba_aa.connect(ch_ba_aa);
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
b_inst.ch_ba_aa.connect(a_inst.ch_ba_aa);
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