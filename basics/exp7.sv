// printing class mechanism
//--------------------------------------------------------------------------------------------------
// 1- register data members to the factory then use object.print() or object.sprint() 
// print()  print the data members  formatted to the the UVM_STDOUT console 
// sprint() return the data members formatted to a string, you print it as you wish 
// the available formats are: uvm_default_table_printer , uvm_default_tree_printer , uvm_default_line_printer
// by default uvm_default_tree_printer is used to print the data members 
// you can change it by either: 
  // set global variable uvm_default_printer = uvm_default_line_printer 
  // or pass it as argument to print() or sprint() as print(uvm_default_line_printer)
// uvm_printer is the base class uvm_tree_printer , uvm_table_printer , uvm_line_printer are derived from uvm_printer in uvm_printer.svh
// in uvm_object_globals.svh we have uvm_default_printer, uvm_default_line_printer , uvm_default_tree_printer , uvm_default_table_printer class instances handlers are created
// uvm_default_printer is the used handeler and polymorphization allow us to change it to any of the other handlers 
// in uvm_object.sv print() & sprint() are implementted
//--------------------------------------------------------------------------------------------------
// 2- use convert2string() which returns a string of data members concatenated 
// you can use for that $sformatf() , $sformat() , { , } 
// return the string from the convert2string() function
// to print it you either embed the return inside reportinh macro uvm_info or use do_print()
//--------------------------------------------------------------------------------------------------
// 3. use do_print()  
// do_print() print either m_string or emit() 
// m_string is predefined string vaiable that holds the output string from convert2string()
// if m_string is not empty, it will be the returned value of print() , sprint() 
// emit() is and internal function that accumlate & format what will be implemeted automatically  
// emit() willnot be printed if m_string is not empty take care !!!
// if you want both, don't use m_string rather define other string variable & add it as print_string
// we include data member in emit by using print_int() & print_string() etc 
//--------------------------------------------------------------------------------------------------

`include "uvm_macros.svh"
import uvm_pkg::*;
typedef enum logic [1:0] {add , sub , comp , mul} operations;
class obj extends uvm_object;
rand bit [3:0] a , b;
rand operations op;
function new (string name = "obj");
    super.new(name);
endfunction
// register data members to the factory if you use print() or sprint() without do_print customization
/* `uvm_object_utils_begin(obj)
 `uvm_field_int(a , UVM_DEFAULT | UVM_DEC)
 `uvm_field_int(b , UVM_DEFAULT | UVM_DEC)
 `uvm_field_enum(operations , op , UVM_DEFAULT)
`uvm_object_utils_end   */
// convert2string : is user specified function that returns a string of data members concatenated 
virtual function string convert2string();
     string s;
     // we store in s any string returned by super class
     s = super.convert2string();
     s = {s, "Data by convert2string \n" };
     s = {s, $sformatf("a= %0d \n" , a ) }; 
     s = {s, $sformatf("b= %0d \n" , b ) };
     s = {s, $sformatf("op= %0s" , op.name()) };
     // $sformat is a system task whereas $sformatf is a function.
     // $sformat has 2 arguments(this interprets the second argument and stores formatted o/p string into the 1st argument).
     // $sformatf has a single argument whose result is stored into a separate variable as a return value.
     // {} is used to concatenate strings 
     // the above equivlient to this
     // s = {s, $sformatf("a= %0d \n b= %0d \n op= %0s" , a , b , op.name()) }; 
     // or this 
     // $sformat (s , "a= %0d \n b= %0d \n op= %0s" , a , b , op.name());
     return s;
endfunction
virtual function void do_print(uvm_printer printer);
    super.do_print(printer);
    // we need to add int and enum to emit()
    // during so we need to specify the number of bits so we use $bits
    // $bits is a function that returns the number of bits
    // print_int (string name, the variable , number of bits , radix)
    // radix is of type uvm_radix_enum (see uvm_object_globals.svh), it can be UVM_NORADIX , UVM_HEX , UVM_OCT , UVM_BIN , UVM_DEC
    printer.print_int("a" , a , $bits(a));
    printer.print_int("b" , b , $bits(b));
    // to register the enum we use print_string 
    printer.print_string ("op" , op.name());
    // m_string is predefined variable in uvm_printer class 
    // it stores the string returned by convert2string & overwrite uvm_printer to print m_string only 
    // if it used it will be the returned value of print()
    //printer.m_string = convert2string();
    printer.print_string("\n" , convert2string());
endfunction
endclass


module top; 
obj o;
initial begin
    // if you did't register data members to the factory don't use create use new
    //o = obj::type_id::create("o"); 
    o = new("o");
    o.randomize();
    
     // edit knobs 
    uvm_default_printer= uvm_default_table_printer;     
    // by default uvm_default_printer is uvm_default_table_printer 
    // it can be changed to uvm_default_tree_printer or uvm_default_line_printer 
    // or when we call print() or sprint(), we can pass them as argument: print(uvm_default_tree_printer) 
    uvm_default_printer.knobs.size = 0;                   
    // Will not display the size column
    uvm_default_printer.knobs.indent = 3;                 
    // Indents to the right by 3 spaces instead of the default 2
    uvm_default_printer.knobs.show_radix = 1 ;            
    // Will not display the radix column
    uvm_default_printer.knobs.hex_radix = "0x";           
    // Will use 0x as radix for hex values
    uvm_default_printer.knobs.sprint = 1;    
    // these is a deprecated knob in uvm , hereafter ignored it is written for ovm backward compatibility
    o.print(); 
    // use sprint
    `uvm_info("Top", o.sprint() , UVM_NONE);
    // we can use convert2string directly
    `uvm_info("Top", $sformatf("o= %s" , o.convert2string()) , UVM_NONE); 
    $finish;
end

endmodule   
