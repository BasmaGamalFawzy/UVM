Recommended directory/file structure
• A directory named after the component and its version number, e.g. hdmi1.4_uvc-2.0.3/
• README/files
• A directory named doc/
• documentation
• A directory named uvc/ containing the SV uvc (Universal Verification Component) code 
• The following named files (some optional) containing code as above:
• hdmi1.4_uvc_pkg.sv
• hdmi1.4_interface.svh
• hdmi1.4_data.svh
• hdmi1.4_config.svh
• hdmi1.4_sequence.svh
• hdmi1.4_driver.svh
• hdmi1.4_monitor.svh
• hdmi1.4_agent.svh
• hdmi1.4_coverage.svh
//////////////////////////////////////////////////
UVM Best Practices
• Define classes within packages
• Define one class per file
• Use factory registration macros
• Use message macros
• Always Specify the "name" argument to uvm_object constructor
• Manually implement do_copy(), do_compare(), etc.
• Use sequence.start(sequencer)
• Use start_item() and finish_item() for sequence items
• Use the uvm_config_db API
• Use a configuration class for each agent
• Use phase objection mechanism
• Use the phase_ready_to_end() func
• Use the run_phase() in transactors
• Use the reset/configure/main/shutdown phases in tests
UVM Don'ts
• Avoid `including a class in multiple locations
• Avoid constructor arguments other than name and parent
• Avoid field automation macros
• Avoid calling super.build_phase() from any component extended from a UVM base class
• Avoid uvm_comparer policy class
• Avoid the sequence list and default sequence
• Avoid the sequence macros (`uvm_do)
• Avoid pre_body() and post_body() in a sequence
• Avoid explicitly consuming time in sequences
• Avoid set/get_config_string/_int/_object()
• Avoid the uvm_resource_db API
• Avoid callbacks
• Avoid user defined phases
• Avoid phase jumping and phase domains (for now)
• Avoid embedding covergroups in transactions
• Avoid raising and lowering objections for every transaction
//////////////////////////////////////////////////////////////////
.sv files: contain the main implementation of SystemVerilog constructs such as:
Modules - Interfaces - Programs
Packages -Classes
Tasks and functions (defined within these constructs)
.sv files are generally compiled directly by the SystemVerilog compiler as part of the design or verification environment.

.svh files: designated as "header" files and are primarily intended to be included into other SystemVerilog files using the \`include directive.
They commonly contain:
Common definitions (e.g., parameters, localparams, typedefs)
Macro definitions (\`define)
Function or task prototypes (though full implementations are also sometimes placed here)
Class declarations (often without the full method implementations, which might be in separate .sv files)
.svh indicate that the file is meant to be included, rather than compiled independently. 
This helps in organizing code and managing dependencies, especially in large verification environments where common definitions need to be shared across multiple files.
