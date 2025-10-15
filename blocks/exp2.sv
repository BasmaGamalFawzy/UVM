// transaction object class
//---------------------------------------------------------------------------------------------------------
// transactions are objects that are derived from the uvm_sequence_item class.
// uvm_sequence_item is derived from uvm_transaction, which is derived from uvm_object.
// If you're just defining a transaction (e.g., logging or monitor output):uvm_transaction
// If you're defining a transaction that will generated from uvm_sequence & will be sent via a sequencer to a driver: uvm_sequence_item 
// we define in a transaction class the data members that need to be configured/observed for a given testcase.
// we can also define do_methods to process the data members.
`include "uvm_macros.svh"
import uvm_pkg::*;
typedef enum logic [1:0] { add , sub , comp , mul} operations;
class my_trans extends uvm_sequence_item;
// data members needed 
rand logic [7:0] a, b;
rand operations op [4]; 
// constraints
 constraint con_data {
    a >= 0 && a <= 50;
    b >= 0 && b <= 50;
    op[0] inside {add, sub}; 
    op[1] inside {add, comp};  
    op[2] inside {sub, mul};
    op[3] inside {mul, comp};
    } 
// factory registration if you wont use do_print 
/*
`uvm_object_utils_begin(my_trans)
    `uvm_field_int(a, UVM_DEFAULT | UVM_DEC)
    `uvm_field_int(b, UVM_DEFAULT | UVM_DEC)
    `uvm_field_enum(operations, op, UVM_DEFAULT)
`uvm_object_utils_end   
*/ 
//constructor function 
function new (string name="my_trans");
 super.new(name);
endfunction
// convert2string function
function string convert2string();
string s = super.convert2string();
//$sformat(s, "a= %d \n b= %d \n op= %s %s", s, a, b, op.name());
// foreach (op[i]) begin
//    s= {s, $sformatf (" \n op[%0d]= %s"  , i , op[i].name())};
// end
return s;
endfunction 
function void do_print(uvm_printer printer);
super.do_print(printer);
printer.print_int ("a", a , $bits(a));
printer.print_int ("b", b , $bits(b));
printer.print_generic("op" , "ENUM Array", 4 , "--------");
foreach (op[i]) begin
printer.print_string($sformatf(" op[%0d]",i), op[i].name()); end

// knobs if we editted them here we access them through printer. but some of them won't work so use task
/*
    printer.knobs.header = 1;                   // display the header
    printer.knobs.footer = 1;                   // display the footer
    printer.knobs.type_name = 0;                // display the type name column
    printer.knobs.size = 1;                     // display the size column       
    printer.knobs.show_radix = 1 ;              // display the radix column          
    printer.knobs.indent = 2;                   // adjust the indent to the right by 1 spaces instead of the default 2
    // the following knobs is overridden by the uvm_default_printer so it is better to change them in the top module
    printer.knobs.default_radix = UVM_HEX;      // Set default radix for intergal values the default is UVM_HEX
    printer.knobs.dec_radix = "dec";             // Will use dec as radix for decimal values rather than "'d"
    printer.knobs.hex_radix = "0x ";             // Will use 0x as radix for hex values
*/
// if you want it as string uncomment the following line
// printer.m_string = convert2string();
endfunction 
endclass 

task config_knobs();
uvm_default_printer.knobs.header = 1;                   // display the header
uvm_default_printer.knobs.footer = 1;                   // display the footer
uvm_default_printer.knobs.type_name = 1;                // display the type name column
uvm_default_printer.knobs.size = 1;                     // display the size column       
uvm_default_printer.knobs.show_radix = 1 ;              // display the radix column          
uvm_default_printer.knobs.indent = 2;                   // adjust the indent to the right by 1 spaces instead of the default 2
uvm_default_printer.knobs.default_radix = UVM_DEC;      // Set default radix for intergal values the default is UVM_HEX
uvm_default_printer.knobs.dec_radix = "d: ";            // Will use d: as radix for decimal values rather than "'d"
uvm_default_printer.knobs.hex_radix = "0x: ";           // Will use 0x as radix for hex values
uvm_default_printer.knobs.bin_radix = "0b: ";           // Will use 0b as radix for binary values = 1;
endtask


module top; 
my_trans t; 
initial begin
config_knobs;
t = new("t");
t.randomize();
t.print(); 
$finish;  end
endmodule