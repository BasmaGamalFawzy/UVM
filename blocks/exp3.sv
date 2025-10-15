// transaction , sequencer + driver , configuration class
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
// sequence class put together different data types to create different test-case scenarios
// sequence class (uvm_sequence) is an object which is extended from uvm_sequence_base <- uvm_sequence_item <- uvm_transaction <- uvm_object
// uvm_sequence_base: enables executing sequences via start
// uvm_sequence_item: add a sequencer hook 
// uvm_sequence: adds body task to uvm_sequence_item
// as the run_phase can be used only in components which extended from uvm_component, the sequencer does not have a run_phase
// rather it has pre_body, body & post_body tasks that called automatically andyou can use 
// it is a parameterized class that accepts: REQ= uvm_sequence_item, RSP= REQ
// you can declare the default sequencer to execute this sequence
// REQ request type and RSP response type and usually they are the same type
// so, we parameterize the sequencer with the intended transaction of uvm_sequence_item only.
// Most important properties of a sequence are:body method - m_sequencer handle
// m_sequencer is an automatic handle that is available inside a uvm_sequence. 
// It points to the sequencer that is currently running that sequence. 
// When a sequence is started using sequence.start(sequencer) from the test class, 
// UVM automatically sets the m_sequencer variable inside the sequence to point to that sequencer.
// Why Is m_sequencer Useful: 
// 1. Accessing the sequencer's properties: $display("Sequencer name is: %s", m_sequencer.get_full_name());
// 2. accessing the sequencer methods & shared resources (vif, configs, etc.) but you need to cast the sequencer.
/* 
   class my_seq extends uvm_sequence #(my_trans);
     task body();
     my_sequencer seqr;
    if (!$cast(seqr, m_sequencer)) `uvm_fatal("CAST_FAIL", "m_sequencer cast failed")
    seqr.vif.send_data(...);
    seqr.report_status(); endtask
endclass 
*/
// you can also use p_sequencer to access the sequencer's properties without casting
// but first you need to specify that your sequencer is p_sequencer from the sequence class
/* 
class my_seq extends uvm_sequence #(my_trans);
  `uvm_object_utils(my_seq)
  `uvm_declare_p_sequencer(my_sequencer)  // Tells UVM the type
  task body();
    p_sequencer.vif.send_data(...);  // No cast needed
    p_sequencer.report_status();
  endtask
endclass
*/
// Use p_sequencer when:
 // Your sequencer has custom logic, methods, or interfaces.
 // You want cleaner, more robust code.
 // You're writing sequences that are tightly coupled with the sequencer.
//---------------------------------------------------------------------------------------------------------
class seq extends uvm_sequence #(my_trans);
my_trans req;
int item = 10;
`uvm_object_utils(seq)
function new (string name="seq");
super.new(name);
endfunction
// optional 
/*
task pre_body;
`uvm_info (get_name() , ": pre_body" , UVM_NONE);
endtask
*/
// body task: generates transactions, start other sequences , read/write registers
task body;  
`uvm_info (get_name() , $sformatf( "%s is running" , get_name()) , UVM_NONE);
// 1- create the transaction
// 2- notify the driver that a request is available
// start_item is a blocking method of uvm_sequence
for (int i = 0; i < item; i = i + 1) begin
req = my_trans::type_id::create("req");
start_item(req);
req.randomize; 
`uvm_info ( get_name() , $sformatf( "req #%0d is created", i) , UVM_NONE);
req.print();
finish_item(req); end
endtask
// optional
/*
task post_body;
`uvm_info (get_name() , ": pre_body" , UVM_NONE);
endtask
*/
endclass 
//---------------------------------------------------------------------------------------------------------
// sequencer class is uvm_component that runs the sequence and deliver it to the driver
// TLM communication mechanism between sequencer and driver is implemented in the sequencer.
// that is why we need to connect the sequencer to the driver in the agent connection phase
// sequencer can run from env or test but it is recommended to run from test
// we run the sequencer using the start method from the sequence 
// start method bind given sequence to the sequencer
// as for the sequencer you only need to declare the class and do the new hook 
//---------------------------------------------------------------------------------------------------------
class my_sequencer extends uvm_sequencer #(my_trans);
`uvm_component_utils(my_sequencer)
function new (string name="my_sequencer" , uvm_component parent=null);
super.new(name,parent);
endfunction
endclass
//---------------------------------------------------------------------------------------------------------
// uvm_driver is a parameterized class that accepts transactions as input.
// uvm_driver has a built-in port seq_item_port that accepts uvm_sequence_item.
// this port has group of methods for processing items:
// 1. get_next_item: Blocks until a request item is available from the sequencer. that is used to get the next item from the sequencer 
// 2. item_done: call to complete the handshake.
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
function new (string name="my_monitor" , uvm_component parent=null);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
endfunction
function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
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
  // connect the sequencer to the driver ports
  drv.seq_item_port.connect (seq.seq_item_export);   end
endfunction
endclass
//---------------------------------------------------------------------------------------------------------

class my_env extends uvm_env;
`uvm_component_utils(my_env)
my_agent agent; 
my_config cfg;
function new (string name="my_env" , uvm_component parent=null);
super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
super.build_phase(phase);
agent = my_agent::type_id::create("agent" ,this);
uvm_config_db #(my_config)::get(this,"" , "config" , cfg);
uvm_config_db #(my_config)::set(this,"agent" , "config" , cfg);
endfunction
function void connect_phase(uvm_phase phase);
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
// run sequences 
phase.raise_objection(this, "run_phase");
seqA.item = 1 ;
seqB.item = 2 ;
// sequences will run sequentially
`uvm_info("test" , "run sequences sequentially" , UVM_NONE);
seqA.start(env.agent.seq);
seqB.start(env.agent.seq);
// sequences will run in parallel
`uvm_info("test" , "run sequences in parallel" , UVM_NONE);
fork
seqA.start(env.agent.seq);
seqB.start(env.agent.seq);
join 
/*
// sequences will run in parallel with priority
`uvm_info("test" , "run sequences in parallel with seqA has higher priority" , UVM_NONE);
fork
seqA.start(env.agent.seq , this , high);
seqB.start(env.agent.seq , this , low);
join 
*/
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