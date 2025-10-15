//macros & packages 

// macro : is smart substitution of text with/without sent arguments
// macro : is started with backtick(`) & define as : `define 
// macro : if macro takes more than one line, the new line is preceded by a backslash (\)
// macro : usually the backslash is placed at the end of the preceding line
// `" replaces each " to means what is between the quotation mark has arguments substitution not just fixed. 
// as long as there is a delimiter mark the argument inside `" is recognized
// `` (Double tick) used to indicate the enclosed text is argument not fixed substitution 
// let arg be a : top_``arg results in top_a , top_``arg``_top results in top_a_top , arg``_top results in a_top
module exp1;


`define width 8           // define without arguments number
`define hi "hello world"  // define without arguments text
`define print_number(x) $display("The value of x is %0d", x);              // define with arguments
`define print_inc(x)    x=x+1; $display(`"The value of x is %0d `", x);   // define with inside quotation substution
`define check1(x) $display(`" No need for double tick x.top is %0d `", x); 
`define check2(x) $display(`" We need double tick bad   x_top is %0d `", x); 
`define check3(x) $display(`" We need double tick good x``_top is %0d `", x);
`define check4(x) $display(" We need double tick good too x``_top is %0d ", x);


// multiline macro
`define multi_print(min,max,x) for (int i = min; i < max; i++) begin  \ 
$display ("The value of Var_``x  or x``_var or var_``x``_var is %0d", x); \
x = x + 1; \
end




logic [`width-1:0] a = 64; // expand the macro that called with 


initial begin
    $display(`hi);
    $display("Combining " , `hi , " text ", `hi); 
    `print_number(10);
    `print_inc(a);
    `multi_print(1,10,a);
    `check1(a);
    `check2(a);
    `check3(a);
    `check4(a);
end
endmodule