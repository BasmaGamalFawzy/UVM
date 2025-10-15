class my_trans extends uvm_squence_item;
 `uvm_object_utils(my_trans)
rand bit [3:0] a , b ;
bit  [4:0] sum ; 

constraint a_con { a inside ;} 
constraint b_con { b inside {[0:9]}; }


endclass 