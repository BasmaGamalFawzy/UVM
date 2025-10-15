// coverage groups 
`include "uvm_macros.svh"
import uvm_pkg::*;
typedef enum logic [1:0] { add , sub , comp , mul} operations;
interface my_if;
 logic [7:0] a, b;
 operations op [4];
 logic [15:0] res;
endinterface
//---------------------------------------------------------------------------------------------------------
module alu (my_if vif);
always @(*) begin 
    case (vif.op[0])
    00:  vif.res = vif.a + vif.b;
    01:  vif.res = vif.a - vif.b;
    10: vif.res = vif.a - vif.b;
    11:  vif.res = vif.a * vif.b;
    endcase
end
endmodule
//---------------------------------------------------------------------------------------------------------
class my_config extends uvm_object;
`uvm_object_utils(my_config) 
uvm_printer_knobs knobs;
virtual my_if vif; 
uvm_active_passive_enum is_active = UVM_ACTIVE;
int disable_scoreboard = 0;
function new (string name="my_config");
super.new(name);
knobs = new();
endfunction
function uvm_printer_knobs config_knobs();
knobs.header = 1;                   // display the header
knobs.footer = 1;                   // display the footer
knobs.type_name = 1;                // display the type name column
knobs.size = 1;                     // display the size column       
knobs.show_radix = 1 ;              // display the radix column          
knobs.indent = 2;                   // adjust the indent to the right by 1 spaces instead of the default 2
knobs.default_radix = UVM_DEC;      // Set default radix for intergal values the default is UVM_HEX
knobs.dec_radix = "d: ";            // Will use d: as radix for decimal values rather than "'d"
knobs.hex_radix = "0x: ";           // Will use 0x as radix for hex values
knobs.bin_radix = "0b: ";           // Will use 0b as radix for binary values = 1
knobs.separator = " | ";            // Field separator
return knobs;
endfunction
endclass
//---------------------------------------------------------------------------------------------------------
class my_trans extends uvm_sequence_item;
`uvm_object_utils(my_trans)
rand logic [7:0] a, b;
rand operations op [4]; 
     logic [15:0] res;
constraint con_data {
    a >= 0 && a <= 50;
    b >= 0 && b <= 50;
    op[0] inside {add, sub}; 
    op[1] inside {add, comp};  
    op[2] inside {sub, mul};
    op[3] inside {mul, comp};
    } 
function new (string name="my_trans");
 super.new(name);
endfunction
function void do_print(uvm_printer printer);
super.do_print(printer);
printer.print_int ("a", a , $bits(a));
printer.print_int ("b", b , $bits(b));
printer.print_generic("op" , "ENUM Array", 4 , "--------");
foreach (op[i]) begin
printer.print_string($sformatf(" op[%0d]",i), op[i].name()); end
printer.print_int ("res", res , $bits(res));
endfunction 
endclass  
//---------------------------------------------------------------------------------------------------------
class seq extends uvm_sequence #(my_trans);
my_trans req;
int item = 10;
`uvm_object_utils(seq)
function new (string name="seq");
super.new(name);
endfunction
task body;  
`uvm_info (get_name() , $sformatf( "%s is running" , get_name()) , UVM_NONE);
for (int i = 0; i < item; i = i + 1) begin
req = my_trans::type_id::create("req");
start_item(req);
req.randomize; 
`uvm_info ( get_name() , $sformatf( "req #%0d is created", i) , UVM_NONE);
req.print();
finish_item(req); end
endtask
endclass 
//---------------------------------------------------------------------------------------------------------
class my_sequencer extends uvm_sequencer #(my_trans);
`uvm_component_utils(my_sequencer)
function new (string name="my_sequencer" , uvm_component parent=null);
super.new(name,parent);
endfunction
endclass
//---------------------------------------------------------------------------------------------------------
class my_driver extends uvm_driver #(my_trans);
`uvm_component_utils(my_driver)
my_trans trans;
virtual my_if vif;
function new (string name="my_driver" , uvm_component parent=null);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction
task run_phase(uvm_phase phase);
forever begin
seq_item_port.get_next_item(trans);
`uvm_info(get_name(), "Received transaction", UVM_NONE);
trans.print();
vif.a = trans.a;
vif.b = trans.b;
vif.op[0] = trans.op[0];
seq_item_port.item_done(trans); end   
endtask
endclass
//---------------------------------------------------------------------------------------------------------
class my_monitor extends uvm_monitor;
`uvm_component_utils(my_monitor)
my_trans trans;
virtual my_if vif;
uvm_analysis_port #(my_trans) analysis_port;
function new (string name="my_monitor" , uvm_component parent=null);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
analysis_port = new ("analysis_port", this);
endfunction
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction
task run_phase(uvm_phase phase);
forever begin
@(vif.res);
trans = my_trans::type_id::create("trans");
trans.res = vif.res;
trans.a = vif.a;
trans.b = vif.b;
trans.op[0] = vif.op[0];
trans.op[1] = vif.op[1];
trans.op[2] = vif.op[2];
trans.op[3] = vif.op[3];
analysis_port.write(trans);
end   
endtask
endclass
//---------------------------------------------------------------------------------------------------------
// scoreboard extended from uvm_scoreboard just for distiguish it from other components
// no special function is offered by uvm_scoreboard
class my_scoreboard extends uvm_scoreboard;
`uvm_component_utils(my_scoreboard)
logic [15:0] res; 
int disable_scoreboard = 0;
int pass = 0;
int fail = 0;
int total = 0;
uvm_analysis_imp #(my_trans , my_scoreboard) analysis_imp;

function new (string name="my_scoreboard" , uvm_component parent=null);
super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
analysis_imp = new("analysis_imp", this);
endfunction

function void write(my_trans t);
if (!disable_scoreboard)
verify(t); 
total++;
endfunction 

function void verify (my_trans t);
if (t.op[0] == add) begin
  res = t.a + t.b;
  `uvm_info(get_name(), $sformatf("Scoreboard: %0d + %0d = %0d", t.a, t.b, t.res), UVM_LOW);
end else if (t.op[0] == sub) begin
  t.res = t.a - t.b;
  `uvm_info(get_name(), $sformatf("Scoreboard: %0d - %0d = %0d", t.a, t.b, t.res), UVM_LOW);
end else if (t.op[0] == mul) begin
  t.res = t.a * t.b;
  `uvm_info(get_name(), $sformatf("Scoreboard: %0d * %0d = %0d", t.a, t.b, t.res), UVM_LOW);
end else if (t.op[0] == comp) begin
  t.res = t.a - t.b ;
  `uvm_info(get_name(), $sformatf("Scoreboard: %0d - %0d", t.a, t.b), UVM_LOW);
  
  end
if (t.res == res ) begin
    pass++;
    `uvm_info(get_name(), $sformatf("Scoreboard: PASS for %0d", t.res), UVM_LOW);
end else begin
    fail++;
    `uvm_error(get_name(), $sformatf("Scoreboard: FAIL for %0d", t.res));
end
endfunction

endclass
//---------------------------------------------------------------------------------------------------------

class my_agent extends uvm_agent;
`uvm_component_utils(my_agent)
my_driver drv;
my_monitor mon;
my_sequencer seq;
my_config cfg;
function new (string name="my_agent" , uvm_component parent=null);  
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
assert (uvm_config_db #(my_config)::get(this ,"", "config" ,cfg)) ; 
is_active = cfg.is_active;
if (get_is_active()) begin 
  `uvm_info("agt", "Creating active agent components", UVM_NONE);
  drv = my_driver::type_id::create("drv" , this); 
  seq = my_sequencer::type_id::create("seq" , this); end 
else `uvm_info("agt", "Creating Passive agent components", UVM_NONE);
mon = my_monitor::type_id::create("mon" , this);
endfunction
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
if (get_is_active()) begin
  drv.vif = cfg.vif; 
  mon.vif = cfg.vif;
  drv.seq_item_port.connect (seq.seq_item_export);   end
endfunction
endclass
//---------------------------------------------------------------------------------------------------------
// here goes the coverage group for each input in the transaction 
// sample() is how the covergroup gets its inputs!
// Declaring a covergroup sets it up, but it doesn’t track values automatically.
//---------------------------------------------------------------------------------------------------------
class my_cov extends uvm_subscriber #(my_trans);
`uvm_component_utils(my_cov)
my_trans t;
int num=0;
// covergroup cg after creating t 
covergroup cg with function sample (my_trans t); 
  option.per_instance = 1;
  cp_a:  coverpoint t.a ;
  cp_b:  coverpoint t.b ;
  cp_op: coverpoint t.op[0] ;
endgroup
function new (string name="my_cov" , uvm_component parent=null);
super.new(name,parent);
// declare covergroup handle 
cg = new();
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction 
// we must define write method to get the transactions
function void write(my_trans t);
real current_coverage;
num++; 
`uvm_info(get_name(), "Subscriber received transaction", UVM_NONE);
// monitor the coverpoints
cg.sample(t);
// indicate how many coverage points are collected
current_coverage = $get_coverage();
`uvm_info("Coverage of CoverGroup#1", $sformatf("%0d Packets sampled, Coverage is %f%%", num ,current_coverage), UVM_NONE );
t.print();
endfunction
endclass
//---------------------------------------------------------------------------------------------------------
class my_env extends uvm_env;
`uvm_component_utils(my_env)
my_agent agent; 
my_config cfg;
my_cov fcov;
my_scoreboard sb;
function new (string name="my_env" , uvm_component parent=null);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
agent = my_agent::type_id::create("agent" ,this);
fcov = my_cov::type_id::create("fcov" ,this);
sb = my_scoreboard::type_id::create("sb" ,this);
assert (uvm_config_db #(my_config)::get(this,"" , "config" , cfg));
uvm_config_db #(my_config)::set(this,"agent" , "config" , cfg);
sb.disable_scoreboard = cfg.disable_scoreboard;
endfunction
function void connect_phase(uvm_phase phase);
agent.mon.analysis_port.connect(fcov.analysis_export);
agent.mon.analysis_port.connect(sb.analysis_imp);
super.connect_phase(phase);
endfunction
endclass 
//---------------------------------------------------------------------------------------------------------
class my_test extends uvm_test;
`uvm_component_utils(my_test)
my_env env;
my_config cfg;
seq seqA;
seq seqB;
function new (string name="my_test" , uvm_component parent=null);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
assert (uvm_config_db #(my_config)::get(this,"" , "config" , cfg));
uvm_config_db #(my_config)::set(this,"env" , "config" , cfg);
env = my_env::type_id::create("env", this);
seqA = seq::type_id::create("seqA");
seqB = seq::type_id::create("seqB");
endfunction
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
endfunction
function void end_of_elaboration_phase(uvm_phase phase);
super.end_of_elaboration_phase(phase);
uvm_top.print_topology();
endfunction
task run_phase(uvm_phase phase);
phase.raise_objection(this, "run_phase");
seqA.item = 1 ;
seqB.item = 2 ;
`uvm_info("test" , "run sequences in parallel" , UVM_NONE);
fork
seqA.start(env.agent.seq);
seqB.start(env.agent.seq);
join 
`uvm_info("test" , $sformatf( "Test completed: total number of transactions = %0d",env.sb.total) , UVM_NONE);
`uvm_info("test" , $sformatf( "Test passed: %0d, failed: %0d", env.sb.pass, env.sb.fail) , UVM_NONE);
`uvm_info("test" , $sformatf( "Coverage collected: %0d", env.fcov.num) , UVM_NONE);
`uvm_info("test" , $sformatf( "Coverage points collected: %0d", env.fcov.cg.get_coverage()) , UVM_NONE);
phase.drop_objection(this, "run_phase");
endtask
endclass 
//---------------------------------------------------------------------------------------------------------
module top; 
my_config cfg;
my_if vif(); 
alu dut(vif);
initial begin
cfg = my_config::type_id::create("cfg");
uvm_default_printer.knobs = cfg.config_knobs();
cfg.vif = vif;
uvm_config_db #(my_config)::set(null, "uvm_test_top", "config", cfg);
run_test("my_test");
$finish;  end
endmodule