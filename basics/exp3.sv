//UVM is an open source System Verilog library that aims to make the verification process flexible 
// by creating reusable verification components and assembling powerful test environments 
// using constrained random stimulus generation and functional coverage methodologies.
// It was developed with a view to improve/simplify test-bench creation. 
// UVM comes with a generic structure which everybody utilizes and manipulates according to their verification needs.

// We can report using the following macros severity
// uvm_info
// uvm_warning
// uvm_error
//uvm_fatal

// first include uvm macros
`include"uvm_macros.svh"
import uvm_pkg::*;

module top;
int data=45;
initial begin

   // Check my top module's verbosity level
   // root class is the parent to all the classes we add to the uvm tree 
   // root return null pointer, so we use the uvm_top globalvariable to access the root

   // we use the function get_report_verbosity_level() to get the verbosity level of the top module
   $display ("Top Module Verbose Level %0d anything less than this will not be printed", uvm_top.get_report_verbosity_level());
   
   // verbosity levels values 
   // UVM_NONE   : 0
   // UVM_LOW    : 100  
   // UVM_MEDIUM : 200 the default
   // UVM_HIGH   : 300  
   // UVM_FULL   : 400 
   // UVM_DEBUG  : 500
  
   `uvm_info("TB_Top", "UVM_NONE: 0", UVM_NONE); 
   `uvm_info("TB_Top", "UVM_LOW: 100", UVM_LOW); 
   `uvm_info("TB_Top", "UVM_MEDIUM: 200", UVM_MEDIUM); 
   `uvm_info("TB_Top", "UVM_HIGH: 300", UVM_HIGH); 
   `uvm_info("TB_Top", "UVM_FULL: 400", UVM_FULL); 
   `uvm_info("TB_Top", "UVM_DEBUG: 500", UVM_DEBUG); 
   `uvm_info("TB_Top", $sformatf ("Data=%0d",data), UVM_NONE);  

   $display(" Changing the verbosity level to UVM_DEBUG 500");
   // we use the function set_report_verbosity_level() to change the verbosity level of the top module
   uvm_top.set_report_verbosity_level(UVM_DEBUG);
   // we can change the verbosity level at run time from the command line using 
   // +UVM_VERBOSITY=<verbosity>

   `uvm_info("TB_Top", "UVM_NONE: 0", UVM_NONE); 
   `uvm_info("TB_Top", "UVM_LOW: 100", UVM_LOW); 
   `uvm_info("TB_Top", "UVM_MEDIUM: 200", UVM_MEDIUM); 
   `uvm_info("TB_Top", "UVM_HIGH: 300", UVM_HIGH); 
   `uvm_info("TB_Top", "UVM_FULL: 400", UVM_FULL); 
   `uvm_info("TB_Top", "UVM_DEBUG: 500", UVM_DEBUG); 
   `uvm_info("TB_Top", $sformatf ("Data=%0d",data), UVM_NONE); 


   // for uvm_warning, uvm_error, uvm_fatal, we can't change the verbosity level and they set to UVM_MEDIUM

   for (int i = 0; i < 10; i++) 
      `uvm_error("TB_Top", $sformatf ("UVM_Error #%0d",i)); 

   uvm_top.set_report_max_quit_count(5);

   for (int i = 0; i < 10; i++) 
     `uvm_error("TB_Top", $sformatf ("UVM_Error #%0d",i));

   
   
   // Default Report Actions 
   // uvm_info      : UVM_DISPLAY
   // uvm_warning   : UVM_DISPLAY
   // uvm_error     : UVM_DISPLAY + UVM_COUNT (gives the number of errors at the end of sim log)
   // uvm_fatal     : UVM_DISPLAY + UVM_EXIT (terminate simulation)

   // We can change the action which can be associated with UVM Reporting Severity to be one of the following
   // UVM_NO_ACTION No action is taken
   // UVM_DISPLAY Sends the report to the standard output
   // UVM_LOG Sends the report to the file(s) for this (severity,id) pair
   // UVM_COUNT Counts the number of reports with the COUNT attribute. When this value reaches max_quit_count, the simulation terminates
   // UVM_EXIT Terminates the simulation immediately.
   // UVM_CALL_HOOK Callback the report hook methods
   // UVM_STOP Causes $stop to be executed, putting the simulation into interactive mode.
   // UVM_RM_RECORD Sends the report to the recorder 

    $finish; 
end
endmodule