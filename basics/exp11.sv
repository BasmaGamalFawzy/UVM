//-----------------------------------------------------------------------------------------------------------------------------//
// configuration database
// uvm_config_db is a parameterized class in UVM that provides a mechanism for passing the configuring top-down through the uvm components tree
// we use it either in build phase inside class or initial block in the top module
// get & set static methods are used to access the configuration database
//-----------------------------------------------------------------------------------------------------------------------------//
// set is a static method that create or update an entry in the configuration database
//-----------------------------------------------------------------------------------------------------------------------------//
// set takes 4 parameters 
//------------------------//
// 1. cntxt: uvm_component which determines the scope that can access the configuration entry
// 1. uvm_config_db #(my_if)::set(null, , , ) : null sets the context to be the top component so all can see it
// 1. uvm_config_db #(my_if)::set(this, , , ) : this makes the entry avaible only to the current component and its children
//-----------------------------------------------------------------------------------------------------------------------------//
// 2. inst_name: string parameter present the component path that can access the configuration entry
// 2. uvm_config_db #(my_if)::set( null,"my_test.my_agent.my_driver" , , ) : only uvm_test_top.my_test.my_agent.my_driver can access the entry
// 2. uvm_config_db #(my_if)::set( null,"my_test.my_agent.*" , , ) : all the sub-components in that path uvm_test_top.my_test.my_agent.  can access the entry
// 2. uvm_config_db #(my_if)::set( null, "my_test.*" , , ) : all the sub-components in that path uvm_test_top.my_test can access the entry
// 2. uvm_config_db #(my_if)::set( , "*" , , ) : all the components starting from the context can access the entry
//-----------------------------------------------------------------------------------------------------------------------------//
// 3. field_name: string parameter that acts as the key by which the configuration entry is accessed, can be the same name as value
//-----------------------------------------------------------------------------------------------------------------------------//
// 4. value: the value of the configuration entry of the type specified in the class parameter
//-----------------------------------------------------------------------------------------------------------------------------//
// get is a static function that returns 1 if it gets an entry in the configuration database
//-----------------------------------------------------------------------------------------------------------------------------//
// get takes 4 parameters 
//------------------------//
// 1. cntxt: uvm_component which determines the start point to search for the entry in the configuration entry
// 1. uvm_config_db #(my_if)::get(this, , , ) : start the search from my configuration domain 
// 1. uvm_config_db #(my_if)::get(uvm_test_top, , , ) : start the path from the top component tree
//-----------------------------------------------------------------------------------------------------------------------------//
// 2. inst_name: string parameter present the component path that can access the configuration entry
// 2. uvm_config_db #(my_if)::get(this,"aa", , ) : get the object meant to be sent for one of my sub-blocks 
// 2. uvm_config_db #(my_if)::get(this," ", , )  : get the object meant to be sent for me
// 2. uvm_config_db #(my_if)::get(uvm_test_top,"*" , , ) : search everywhere starting from the top component
// 2. uvm_config_db #(my_if)::get(uvm_test_top,"cb" , , ): get the obbject meant to be sent for uvm_test_top.cb
//-----------------------------------------------------------------------------------------------------------------------------//
// 3. field_name: string parameter that acts as the key by which the configuration entry is accessed, can be the same name as value
//-----------------------------------------------------------------------------------------------------------------------------//
// 4. value: the value of the configuration entry of the type specified in the class parameter
//-----------------------------------------------------------------------------------------------------------------------------//
////// What to pass ??
// 1. the interface and to pass it,  it must be virtual
// 2. agent active/passive configuration  through is_active
// 3. Transaction Parameters or Values
// 4. Sequence Handles or Types

`include "uvm_macros.svh" 
import uvm_pkg::*;

interface my_if;
  logic [7:0] a , b ; 
  logic [8:0] c;
endinterface 

module adder (my_if vif);
assign vif.c = vif.a + vif.b;
endmodule

class aa extends uvm_component; 
`uvm_component_utils(aa)
virtual my_if vif;
function new(string name = "aa" , uvm_component parent = null);
 super.new(name, parent);
endfunction
virtual function void build_phase (uvm_phase phase);
  super.build_phase(phase);
  if(uvm_config_db #(virtual my_if)::get(this,"", "vif", vif)) begin
    `uvm_info("aa", "Interface set in config db", UVM_NONE) 
    `uvm_info("aa", $sformatf("a=%0d, b=%0d, c=%0d", vif.a, vif.b, vif.c), UVM_NONE); end  
  else
    `uvm_info("aa", "Failed to set interface in config db", UVM_NONE)
endfunction
endclass 

class ab extends uvm_component; 
`uvm_component_utils(ab)
virtual my_if vif;
function new(string name = "ab" , uvm_component parent = null);
 super.new(name, parent);
endfunction
virtual function void build_phase (uvm_phase phase);
  super.build_phase(phase);
  if(uvm_config_db #(virtual my_if)::get(this,"", "vif", vif)) begin
    `uvm_info("ab", "Interface set in config db", UVM_NONE)
    `uvm_info("ab", $sformatf("a=%0d, b=%0d, c=%0d", vif.a, vif.b, vif.c), UVM_NONE); end
  else
    `uvm_info("ab", "Failed to set interface in config db", UVM_NONE)
endfunction
endclass

class a extends uvm_component; 
`uvm_component_utils(a)
virtual my_if vif;
aa my_aa;
ab my_ab;
function new(string name = "a" , uvm_component parent = null);
 super.new("a", parent);
endfunction

virtual function void build_phase (uvm_phase phase);
  super.build_phase(phase);
  my_aa = aa::type_id::create("my_aa" , this);
  my_ab = ab::type_id::create("my_ab" , this);

  if(uvm_config_db #(virtual my_if)::get(this, "", "vif", vif)) begin
    `uvm_info("a", "Interface set in config db", UVM_NONE) 
    `uvm_info("a", $sformatf("a=%0d, b=%0d, c=%0d", vif.a, vif.b, vif.c), UVM_NONE); end
  else
    `uvm_info("a", "Failed to set interface in config db", UVM_NONE)

  uvm_config_db #(virtual my_if)::set(this, "my_aa", "vif", vif);
  uvm_config_db #(virtual my_if)::set(this, "my_ab", "vif", vif);
 
endfunction
// we can print the topology of the component tree only after the end of elaboration phase in the top module
virtual function void end_of_elaboration_phase (uvm_phase phase);
         uvm_top.print_topology ();
endfunction
endclass 

module top;
my_if vif();

adder dut(vif);

initial begin
  //vif = new();
  vif.a = 8'h0A; // Set initial values for a and b
  vif.b = 8'h05;
  uvm_config_db #(virtual my_if)::set(null, "a", "vif", vif); // Set the interface in the config db
  run_test("a");
  end

endmodule