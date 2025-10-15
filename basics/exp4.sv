// UVM is a base class library
// instances we create is either a uvm_component or a uvm_object
// uvm_component is static instance that is created from the beginnig to the end of the simulation
// uvm_object is dynamic instance that is created at run time

`include "uvm_macros.svh" 
import uvm_pkg::*;


class obj1 extends uvm_object;
`uvm_object_utils(obj1)

// every uvm object or component must have a constructor that calls its parent constructor
// and pass a name tag of the created object of the child class (name)
// it is a good coding style to initialize name with the name of the class
// and every object shall send its unique name during initialization call
// it's ok for multiple objects to have the same name
// it is ok for components from different parents to have the same name
// the name is different than the object name in the code and in the class
// example: 
// in the class: function new (string name ="obj1"); // obj1 is the class name
// in the top module: obj1 o1 = new("instance1"); // object o1 is created and can be used in the code as o1
//  it also has name "instance1" that will be displayed in the report & uvm_factory uvm_tree
function new (string name ="obj1");
super.new(name);
endfunction 
rand logic [3:0] a ;
endclass



class obj2 extends uvm_object;
rand logic [3:0] a ,b ;

typedef enum bit[1:0] {s0 , s1 , s2 , s3 } state;  
rand state s;

real r= 1.6 ;
string st = "UVM" ; 
// here we create a field macro to use print method 
// first we register the data into the factory
// UVM_NOPRINT is used to hide the data from the print method
// UVM_DEC is used to print the data in decimal 
// | is used to combine the flags
`uvm_object_utils_begin(obj2)
 `uvm_field_int(a, UVM_DEFAULT | UVM_DEC);
 `uvm_field_int(b, UVM_NOPRINT | UVM_DEC);
 `uvm_field_enum(state, s, UVM_DEFAULT);
 `uvm_field_string(st, UVM_DEFAULT);
 `uvm_field_real(r, UVM_DEFAULT);
`uvm_object_utils_end 
function new (string path ="obj2");
super.new(path);
endfunction
endclass

module top;   
obj1 o1 = new();
obj2 o2 = new(); 
initial begin
   o1.randomize();
   `uvm_info("TB_Top", $sformatf ("a=%0d",o1.a), UVM_NONE);
   o2.randomize();
   // print is only available for registerd data in the factory
   // in print() we didn't specify the printing format so it is printed by default as table uvm_table_printer
   o2.print();
   o2.print(uvm_default_tree_printer);
   o2.print(uvm_default_line_printer);
   $finish;

end
endmodule   