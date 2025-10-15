// UVM phasing provides a structured way to execute a testbench by dividing it into distinct phases, ensuring synchronized and consistent behavior across components. 
// Each phase is a callback method within the uvm_component class, allowing users to define actions for different stages of the simulation. 
// These phases are categorized into Build, Run, and Cleanup, with specific functions and tasks defined for each.
// those phases presented in function and tasks that can be overriden inside components
// that is why thet say uvm_component are phase aware
// all phase functions & tasks are called automatic in sequence 
// we use them to add custom job related to their scope

we have 3 main phases in UVM:
// 1. Build Phase: This phase is responsible for constructing the testbench hierarchy, creating and configuring components, and establishing connections between them.
//    - `build_phase`: This function is called to build the component hierarchy. It is where you instantiate and configure your components.
//    - `build`: This task is called to perform additional build operations, such as setting up connections between components.
// 2. Run Phase: This phase is where the actual simulation takes place. It includes the execution of test sequences and the interaction between components.
//    - `run_phase`: This function is called to start the simulation. It is where you can initiate sequences, drive signals, and perform other runtime operations.
//    - `run`: This task is called to perform additional runtime operations, such as monitoring signals or collecting data.
// 3. Cleanup Phase: This phase is responsible for cleaning up after the simulation, releasing resources, and performing any necessary finalization.
//    - `cleanup_phase`: This function is called to clean up the component hierarchy. It is where you can release resources and perform finalization tasks.
//    - `cleanup`: This task is called to perform additional cleanup operations, such as closing files or releasing memory.
//
