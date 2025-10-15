//  Singleton Class & Eager Instantiation - Parameterized Class
// Singleton class is a type of class which only has one object.
// Once constructed, it will persist and can be accessed everywhere.
// Singleton pattern is actually one of the simpliest design pattern, and also pretty common in many programming languages

// local Vs private function 
// local:
// Scope: Only visible within the class where it's declared.
// Inheritance: Not accessible in derived (child) classes.
// Example: If a variable x is declared as local within a class, it can only be accessed by methods or functions defined within that same class. 
// It cannot be accessed from any other class, including subclasses that inherit from this class. 
// protected:
// Scope: Visible within the class where it's declared and within any derived (child) classes.
// Inheritance: Accessible in derived classes.
// Example: If a variable y is declared as protected within a class, it can be accessed by methods within that class and also by methods within any classes that inherit from it. 
 // Key Differences Summarized: 
 // Use local when you want to encapsulate data within a class and prevent any external access, even from derived classes.
 // Use protected when you want to allow derived classes to access and potentially modify class members. 

// this serve as aggregated class inside the parent of the singleton class
class transaction ;
 rand bit [7:0] a , b , c;
endclass

// this serve as the parent of the singleton class and as a parameterized class
// parameterized class is a class that can be instantiated with different types by sending for each object what type is needed
class parent_singleton ;
string name;
transaction t1;
function new(string name);
 t1=new();
 t1.randomize();
 this.name = name; 
endfunction
endclass


class singleton #(type trans = transaction, type numb = int) extends parent_singleton;

// it is easier to shorten the class name by creating an alias using typedef
// now we can use sig and the compiler will see it as  singleton #(transaction trans , int numb)
typedef singleton #(transaction , int) sig;

// this why we do parameterized class to make the argument generic type called trans and each object created can overide this type
// to override we can do: singleton # (transaction trans , float numb) sig_float;
// now sig_obj.x will treated as float instead of int
trans t2 ;
numb x;


/// Creating Singleton Class ///////////////////////////////////////////////

 // 1)  we need local constructor that can only be called inside this class
 local function new(string name = "default");
   super.new(name);
   t2 = new();
   t2.randomize();
 endfunction
 

// this is eager instantiation as we do instantiation inside the constructor first thing we don't wait for the object to be used


// 2) Adding static object of the class (me) & make static get_inst() function to access the class

static local sig me = get_intance();
// here we made eager instantiation by creating the object inside the constructor

static function sig get_intance(); 
if (me==null); // here the constructor called the get_intance() so we create the object & return its handeler
  me = new("singleton");
return me; // here we return the handeler to the caller 

endfunction

endclass

module top;
initial begin
singleton #() obj = singleton #()::get_intance(); 
$display("obj.name = %0s",obj.name);
$display("obj.x = %0d",obj.x);
$display("obj.t1.a = %d  obj.t1.b=%0d obj.t1.c=%0d",obj.t1.a,obj.t1.b,obj.t1.c); 
$display("obj.t2.a = %d  obj.t2.b=%0d obj.t2.c=%0d",obj.t2.a,obj.t2.b,obj.t2.c);
$finish;
obj.x = 20;
$display("obj.x = %0d",obj.x);
end
endmodule