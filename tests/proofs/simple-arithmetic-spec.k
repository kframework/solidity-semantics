requires "solidity.k"

module SIMPLE-ARITHMETIC-SPEC
    imports SOLIDITY

    rule <k> #multexp(X:Id, Y:Id) => 12 ... </k>
         <env>
           X |-> 0
           Y |-> 1
         </env>
         <localMem>
           0 |-> 4
           1 |-> 3
         </localMem>
endmodule
