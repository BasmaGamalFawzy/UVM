`include "uvm_macros.svh"
import uvm_pkg::*;

class trans extends uvm_sequence_item;
  rand bit [7:0] a;
endclass 

class producer extends uvm_component;
  `uvm_component_utils(producer)
  trans t; 
  uvm_analysis_port #(trans) report;
  function new(string name ="producer", uvm_component parent=null); 
    super.new(name , parent);
    report = new("report", this);
  endfunction 
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction 
  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    for (int i = 0; i < 10; i++) begin
      t = new();
      t.randomize();
      report.write(t); 
      `uvm_info(get_name(), $sformatf("produced a = %0d", t.a), UVM_LOW); end
    phase.drop_objection(this);
  endtask
endclass

class subscriber extends uvm_component;
`uvm_component_utils(subscriber)
uvm_analysis_imp #(trans , subscriber) report;
function new(string name ="subscriber", uvm_component parent = null);
  super.new(name , parent);
endfunction
function void build_phase(uvm_phase phase);
  super.build_phase(phase);
  report = new("report", this);
 endfunction
function void connect_phase(uvm_phase phase);
endfunction 
function  write(trans t);
    `uvm_info(get_name(), $sformatf("received a = %0d", t.a), UVM_LOW)
endfunction 
endclass 


class subscriber_p extends uvm_component;
 `uvm_component_utils(subscriber_p)
 uvm_analysis_export #(trans) report_p;
 subscriber s1 ;
 subscriber s2 ;
 subscriber s3 ;
 function new(string name ="subscriber_p", uvm_component parent = null);
  super.new(name , parent);
 endfunction 
 function void build_phase(uvm_phase phase);
   super.build_phase(phase);
   s1 = subscriber::type_id::create("s1", this);
   s2 = subscriber::type_id::create("s2", this);
   s3 = subscriber::type_id::create("s3", this);
   report_p = new("report_p", this);
 endfunction 
function void connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  report_p.connect(s1.report);
  report_p.connect(s2.report);
  report_p.connect(s3.report);
 endfunction
endclass 
class top_class extends uvm_component;
 `uvm_component_utils(top_class)
 producer p;
 subscriber_p sp;
 function new(string name ="top_class", uvm_component parent = null);
  super.new(name , parent);
 endfunction 
 function void build_phase(uvm_phase phase);
   super.build_phase(phase);
   p = producer::type_id::create("p", this);
   sp = subscriber_p::type_id::create("sp", this);
 endfunction
 function void connect_phase(uvm_phase phase);
   super.connect_phase(phase);
    p.report.connect(sp.report_p);
  endfunction 
endclass

module top ;
  initial begin
    run_test("top_class");
    
  end
endmodule