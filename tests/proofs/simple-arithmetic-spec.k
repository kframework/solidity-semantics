requires "solidity.k"

module SIMPLE-ARITHMETIC-SPEC
    imports SOLIDITY

    rule <k> #multexp(X:Id, Y:Id) => 12 ... </k>
         <env>
           X |-> #storedVar(0, _:TypeName, #mem)
           Y |-> #storedVar(1, _:TypeName, #mem)
         </env>
         <localMem>
           0 |-> 4
           1 |-> 3
         </localMem>
      requires Id2String(X) =/=K "this"
       andBool Id2String(Y) =/=K "this"
endmodule
