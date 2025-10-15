// copy - clone - compare field methods

`include "uvm_macros.svh"
import uvm_pkg::*;

class transaction;
rand bit [7:0] a;
endclass

class obj extends uvm_object;
rand bit [7:0] b; 
transaction t;
 function new(string name = "instance_name");
    super.new(name);
    t = new();
    t.randomize();
 endfunction

`uvm_object_utils_begin(obj)
 `uvm_field_int(b , UVM_DEFAULT | UVM_DEC)
 `uvm_field_int(t.a , UVM_DEFAULT | UVM_DEC)
`uvm_object_utils_end
endclass

module top;

obj obj1 , obj2 , obj3;

initial begin
    obj1 = new("inst_1");
    obj1.randomize();
    obj1.print();
    // using copy method require to call the constructor function manually
    obj2 = new("inst_2");
    obj2.copy(obj1);
    obj2.print();
    // using clone method doesn't require to call the constructor function
    // this gives error as obj1.clone() return uvm_object handler while obj3 is of type obj
    // obj3= obj1.clone();
    // so we use cast 
    $cast(obj3 , obj1.clone());
    obj3.print(); 

    if (obj1.compare(obj2))  $display("obj1 & obj2 are equal");    
    else                     $display("obj1 & obj2 are not equal");    
    if (obj1.compare(obj3))  $display("obj1 & obj3 are equal");    
    else                     $display("obj1 & obj3 are not equal");

    $display("modifying obj1");
    obj1.b = 'd10;
    obj1.t.a = 'd20;
    obj1.print();
    obj2.print();
    obj3.print();
    if (obj1.compare(obj2))  $display("obj1 & obj2 are equal");    
    else                     $display("obj1 & obj2 are not equal");    
    if (obj1.compare(obj3))  $display("obj1 & obj3 are equal");    
    else                     $display("obj1 & obj3 are not equal");

    $display("modifying obj2 & obj3");
    obj2.b = 'd30;
    obj2.t.a = 'd40;
    obj3.b = 'd50;
    obj3.t.a = 'd60;
    obj1.print();
    obj2.print();
    obj3.print();
    if (obj1.compare(obj2))  $display("obj1 & obj2 are equal");    
    else                     $display("obj1 & obj2 are not equal");    
    if (obj1.compare(obj3))  $display("obj1 & obj3 are equal");    
    else                     $display("obj1 & obj3 are not equal");
    // this means both copy & clone do deep copy
    
    $finish;
end

endmodule