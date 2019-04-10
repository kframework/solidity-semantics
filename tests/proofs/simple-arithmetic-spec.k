requires "solidity.k"

module SIMPLE-ARITHMETIC-SPEC
    imports SOLIDITY

    rule <k> X:Id * Y:Id => XI *Int YI ... </k>
         <env>
           X |-> #storedVar(0, _:TypeName, #mem)
           Y |-> #storedVar(1, _:TypeName, #mem)
         </env>
         <localMem>
           0 |-> XI:Int
           1 |-> YI:Int
         </localMem>
      requires Id2String(X) =/=K "this"
       andBool Id2String(Y) =/=K "this"

    rule <k> X:Id + Y:Id => XI +Int YI ... </k>
         <env>
           X |-> #storedVar(0, _:TypeName, #mem)
           Y |-> #storedVar(1, _:TypeName, #mem)
         </env>
         <localMem>
           0 |-> XI:Int
           1 |-> YI:Int
         </localMem>
      requires Id2String(X) =/=K "this"
       andBool Id2String(Y) =/=K "this"

    rule <k> X:Id / Y:Id => XI /Int YI ... </k>
         <env>
           X |-> #storedVar(0, _:TypeName, #mem)
           Y |-> #storedVar(1, _:TypeName, #mem)
         </env>
         <localMem>
           0 |-> XI:Int
           1 |-> YI:Int
         </localMem>
      requires Id2String(X) =/=K "this"
       andBool Id2String(Y) =/=K "this"
       andBool Y1 =/=Int 0

endmodule
