// Generic uvm_tree from extending uvm_component
// need to learn how to build the tree 
// understand factory role & phases concept 
// use print_topology for debugging 
//---------------------------------------------------------------------------------------
// componant tree:
//---------------------------------------------------------------------------------------
// first we create classes by extending uvm_component, 
// that is simply to use the uvm_component class methods no tree is built yet 
// each component class must be registered with the factory using the `uvm_component_utils macro 
// registration allows the factory to create instances of the component dynamically during simulation
// also it allows components substitution and configuration through the UVM factory mechanism
// also it creates the tree seemingly 
// then we write the constructor function for each component class
// then we use the build_phase method to instantiate the component tree
// we start with small component class first or each class in different file & include them
// if we want to print the component tree we can use the print_topology method in the end_of_elaboration_phase method
//--------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// UVM Factory:
//--------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// The UVM factory is a mechanism that enables dynamic object and component creation, along with overriding their types. 
// It provides a central point for instantiating UVM objects and components, allowing for flexibility, reusability, and configurability in verification environments.
// The UVM factory acts as a lookup table where UVM objects and components are registered. 
// It provides a create method to instantiate objects, rather than using the new constructor directly. 
// This allows for dynamic object creation and type overriding, which is crucial for flexible testbench development. 
// Classes and components must be registered with the factory using macros like uvm_object_utils or uvm_component_utils. 
// The factory maintains a type override list, which enables substituting one type with another during object creation. 
// Type overrides can be global (affecting all instances of a class) or instance-specific (affecting only a particular object). 
// Benefits of Using the Factory:
// Flexibility: The factory allows for easy switching between different component implementations or data types without modifying the core testbench code.
// Reusability: Components can be reused across different testbenches with different configurations by simply overriding their types.
// Configurability: The factory enables configuring the testbench behavior at runtime by overriding component and object types.
// Polymorphism: The factory supports object-oriented programming principles by allowing different derived classes to be used interchangeably. 
// How it Works:
// 1. Registration: Classes are registered with the factory using macros like uvm_object_utils or uvm_component_utils. 
// 2. Creation: Objects are created using the create method of the factory, passing the instance name and the this pointer as arguments. 
// 3. Overriding: Type overrides are set using methods like set_type_override_by_type or set_inst_override_by_type, specifying the original type and the override type. 
//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------
// UVM Phases:
//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------
// UVM provides a set of predefined phases for synchronization and control during simulation. 
// These phases are used to coordinate the execution of various simulation activities, such as initialization, elaboration, and simulation. 
// UVM provides a set of predefined phases for synchronization and control during simulation.
// uvm components derived from uvm_component are aware of the phase concept. 
// Each component goes through a pre-defined set of phases
// Inside each component we customized the available phases to do certian operations related to their functionality 
// So UVM phases act as a synchronizing mechanism in the life cycle of a simulation
//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------

`include "uvm_macros.svh" 
import uvm_pkg::*;

class aa extends uvm_component; 
// to build the uvm_tree we must register the component with the factory
`uvm_component_utils(aa)
// make the component constructor 
// when a component is created from this class, it sends the instace name & parent 
// however, if they are not provided, it uses the default values name = "aa" and parent = null
function new(string name = "aa" , uvm_component parent = null);
 super.new(name, parent);
endfunction
// there is no child components will be created for this class so we don't need the building_phase method
// we simply use it to keep the same framework for all components
virtual function void build_phase (uvm_phase phase);
  super.build_phase(phase);
   `uvm_info("aa", "aa component is built", UVM_NONE)
endfunction
endclass 

class ab extends uvm_component; 
// to build the uvm_tree we must register the component with the factory
`uvm_component_utils(ab)
// make the component constructor 
// when a component is created from this class, it sends the instace name & parent 
// however, if they are not provided, it uses the default values name = "ab" and parent = null
function new(string name = "ab" , uvm_component parent = null);
 super.new(name, parent);
endfunction
// there is no child components will be created for this class so we don't need the building_phase method
// we simply use it to keep the same framework for all components
virtual function void build_phase (uvm_phase phase);
  super.build_phase(phase);
   `uvm_info("ab", "ab component is built", UVM_NONE)
endfunction
endclass 

class a extends uvm_component; 
`uvm_component_utils(a)
// we define two components of type aa and ab to build the uvm_tree
// their names are my_aa and my_ab
aa my_aa;
ab my_ab;
function new(string name = "a" , uvm_component parent = null);
 super.new(name, parent);
endfunction
virtual function void build_phase (uvm_phase phase);
  super.build_phase(phase);
  // we create the components my_aa and my_ab using the factory
  // name them my_aa and my_ab & set their parent to this component
  my_aa = aa::type_id::create("my_aa" , this);
  my_ab = ab::type_id::create("my_ab" , this);
  `uvm_info("a", "a component is built", UVM_NONE)
endfunction
// we can print the topology of the component tree only after the end of elaboration phase
virtual function void end_of_elaboration_phase (uvm_phase phase);
         uvm_top.print_topology ();
endfunction
endclass 

module top;
// at static initialization time, uvm_root is created automatically  (before simulation starts)  as a singleton — meaning there is only one instance of it .
// uvm_root is the root of the UVM component tree, every uvm_component you create is registered under uvm_root
// then uvm_root initializes the UVM framework, Starts the phase scheduler , Walks the entire testbench hierarchy
// and triggers all phases (build, connect, run, etc.) in the right order
initial begin
  run_test("a");
  // run_test is a global function provided by UVM, which internally calls: uvm_root::get().run_test("my_test");
  // This creates your top-level test component uvm_test_top, which is a test class instance that was created dynamically via the UVM factory
  // It becomes the root of your testbench hierarchy, and a child of uvm_root
  /* uvm_root (singleton, created at compile time)
      ── uvm_test_top (your test class, created dynamically via factory)
           └── aa
           └── ab */

end
endmodule