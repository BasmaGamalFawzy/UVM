// actual verification tree extending different uvm componentuvm_tree
// extending related uvm componant to the component role in the verification architecture
// offers first code clalrity and also enable you to use methods tailored to the component role
/* -uvm component tree: 
      uvm_root (singleton, created at compile time)
        ── uvm_test_top = my_test (created dynamically via factory) -> uvm_test
          └── my_env -> uvm_env
                └── my_agent1 -> uvm_agent
                  └── my_driver -> uvm_driver
                  └── my_monitor -> uvm_monitor
                  └── my_sequencer -> uvm_sequencer
                └── my_agent2 -> uvm_agent
                  └── my_driver -> uvm_driver 
                  └── my_monitor -> uvm_monitor
                  └── my_sequencer -> uvm_sequencer
   
   -uvm_object :
      └── my_config 
      └── my_transaction  

    -interface my_if

    -dut -------    
    
    - packages & libraries */

// agent is a uvm_component that contains driver, sequencer, and monitor
// it can be active or passive, depending on the is_active flag
// if active, it contains driver and sequencer, if passive, it contains only monitor  
// is_active is already defined in uvm_agent, so we can use it directly 
// is_active is from uvm_active_passive_enum type with two values: UVM_ACTIVE =1 and UVM_PASSIVE = 0
// we can use int to set the is_active flag in the configuration database
// inside the agent, there is get_is_active() function that returns the is_active flag 
// usually, there will be multiple agents in the verification architecture
// every dut interface will have its own agent for example agent_spi_master, agent_spi_slave, agent_i2c_master, agent_i2c_slave
// agent creation is done by environment, which is a uvm_env component 


`include "uvm_macros.svh"
import uvm_pkg::*;

interface my_if;
  logic [7:0] a , b;
  logic [8:0] c;
endinterface 

module adder (my_if vif);
  assign vif.c = vif.a + vif.b;
endmodule

class my_driver extends uvm_driver;
`uvm_component_utils(my_driver)
virtual my_if vif;  
function new(string name = "my_driver" , uvm_component parent = null);
  super.new(name,parent);
endfunction
virtual function void build_phase (uvm_phase phase);
  super.build_phase(phase);
  if(! uvm_config_db #(virtual my_if) :: get (this,"", "vif", vif)) 
  `uvm_info("my_driver", "No interface found", UVM_NONE);
endfunction 
virtual task run_phase (uvm_phase phase);
  // we need 20 * 10 = 200 cycles
   for (int i = 0; i < 10; i++) begin
    vif.a = $urandom_range(0, 255);
    vif.b = $urandom_range(0, 255);
    `uvm_info("drv", $sformatf("Generated stimulus: a=%0d, b=%0d", vif.a, vif.b), UVM_NONE);  
    #20;
  end
  phase.drop_objection(this);
endtask
endclass

class my_monitor extends uvm_monitor;
`uvm_component_utils(my_monitor)
virtual my_if vif;  
// constructor  
function new(string name = "my_monitor" , uvm_component parent = null);
  super.new(name,parent); 
endfunction
virtual function void build_phase (uvm_phase phase);
  super.build_phase(phase);
  if(!uvm_config_db #(virtual my_if) :: get (this,"", "vif", vif)) 
  `uvm_info("mon", "No interface found", UVM_NONE);
endfunction 

// run phase
virtual task run_phase (uvm_phase phase);  
  for (int i = 0; i < 10; i++) begin
    #5;
    `uvm_info("mon", $sformatf("Monitoring: a=%0d, b=%0d, c=%0d", vif.a, vif.b, vif.c), UVM_NONE);
    #15;
    `uvm_info("mon", $sformatf("Received result: data=%0d", vif.c), UVM_NONE);
  end
endtask    
endclass 

class my_agent extends uvm_agent;
`uvm_component_utils(my_agent)  
my_driver drv;
my_monitor mon; 
virtual my_if vif;
function new(string name = "my_agent" , uvm_component parent = null);
  super.new(name,parent);
endfunction
virtual function void build_phase (uvm_phase phase);
  super.build_phase(phase);
  uvm_config_db #(int) :: get (this,"", "is_active", is_active);
  // if the agent is active, create driver and sequencer
  uvm_config_db #(virtual my_if) :: get (this,"", "vif", vif);
  if (get_is_active()) begin
    `uvm_info("agt", "Creating active agent components", UVM_NONE);
     drv= my_driver::type_id::create("drv",this);
     uvm_config_db #(virtual my_if) :: set(this, "drv", "vif", vif); end
  else 
    `uvm_info("agt", "Creating Passive agent components", UVM_NONE);
     mon= my_monitor::type_id::create("mon",this);
     uvm_config_db #(virtual my_if) :: set(this, "mon", "vif", vif);
endfunction
endclass 

class my_test extends uvm_test;
`uvm_component_utils(my_test)
my_agent agt;
virtual my_if vif;
function new(string name = "my_test" , uvm_component parent = null);
  super.new(name,parent);
endfunction
function void build_phase (uvm_phase phase);
super.build_phase(phase);
agt = my_agent::type_id::create("agt",this);
//uvm_config_db #(int)::set(this,"agent" , "is_active" , 1);
if(!uvm_config_db #(virtual my_if) :: get (this,"", "vif", vif)) 
  `uvm_info("test", "No interface found", UVM_NONE);
uvm_config_db #(virtual my_if) :: set (this,"agt", "vif", vif);
uvm_config_db #(int) :: set (this,"agt", "is_active", 0);
endfunction
virtual function void end_of_elaboration_phase (uvm_phase phase);
  super.end_of_elaboration_phase(phase);
  uvm_top.print_topology();
endfunction
virtual task run_phase (uvm_phase phase);
  super.run_phase(phase);
  // it's recommended that only the test component can raise and drop objections
  phase.raise_objection(this);
  #200; // wait for the driver and monitor to finish
  phase.drop_objection(this);
endtask
endclass


//-----------------------------------------------------------------------------------------------------------------------------//
// uvm_root is a singleton class, which is automatically created by the UVM library at simulation start
// making it the parent of the UVM tree and all the components with null parent
// we can access the root class using the global variable uvm_top
//-----------------------------------------------------------------------------------------------------------------------------//
module top;
my_if vif();
adder dut(vif); 
initial begin
uvm_config_db #(virtual my_if)::set(null, "*", "vif", vif);
run_test("my_test");
end
endmodule