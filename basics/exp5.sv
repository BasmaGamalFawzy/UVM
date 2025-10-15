`include "uvm_macros.svh" 
import uvm_pkg::*;

class c1 extends uvm_object;
rand logic [3:0] a , b;

function new (string path ="c1");
super.new(path);
endfunction

`uvm_object_utils_begin(c1)
 `uvm_field_int(a , UVM_DEFAULT | UVM_DEC);
 `uvm_field_int(b , UVM_DEFAULT | UVM_DEC);
`uvm_object_utils_end
endclass

class c2 extends uvm_object;
rand logic [3:0] c;
c1 o ; 
// static array 
int s_array [3] = {1,2,3};

// dynamic array
int d_array [];

// queue
int q_array [$];

// associative array
int a_array [int];


function new (string path ="c2");
super.new(path);
o = new();
d_array = new[4];
for (int i = 0 ; i < 5 ; i++) begin
   d_array[i] = i;
   q_array.push_front(i); 
   a_array[i] = i;
end
endfunction

`uvm_object_utils_begin(c2)
 `uvm_field_object(o , UVM_DEFAULT);
 `uvm_field_int(c, UVM_DEFAULT | UVM_DEC);
 `uvm_field_sarray_int(s_array , UVM_DEFAULT | UVM_DEC);
 `uvm_field_array_int(d_array , UVM_DEFAULT | UVM_DEC);
 `uvm_field_queue_int(q_array , UVM_DEFAULT | UVM_DEC);
 `uvm_field_aa_int_int(a_array , UVM_DEFAULT | UVM_DEC);
`uvm_object_utils_end
endclass


module top;
c2 o = new() ;
initial begin
   o.randomize();
   o.o.randomize();
   o.print();
   o.print(uvm_default_tree_printer);
   o.print(uvm_default_line_printer);
   $finish;
end
endmodule   