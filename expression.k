

requires "solidity-syntax.k"
requires "configuration.k"


module EXPRESSION

imports SOLIDITY-SYNTAX
imports CONFIGURATION

syntax KItem
       ::= #setVarEnv(Id, TypeName, MemFlag, K)				[strict(4)]

rule <k> #createVar(X:Id, T:TypeName, E:Expression, M:MemFlag) =>
     	  #setVarEnv(X,T,M,#allocate(C,T,E,M)) ... </k>
     <currentAccount> #cii(C:Int,_:Id) </currentAccount>


rule <k> #setVarEnv(X:Id, T:TypeName, #mem, A:Int) => . ... </k>
     <env> ENV:Map => ENV[X <- #memInfo(A,T)] </env>

rule <k> #setVarEnv(X:Id, T:TypeName, #storage, A:Int) => . ... </k>
     <env> ENV:Map => ENV[X <- #storageInfo(A,T)] </env>


rule I1:Int + I2:Int => I1 +Int I2
rule I1:Int * I2:Int => I1 *Int I2
rule I1:Int / I2:Int => I1 /Int I2
rule I1:Int - I2:Int => I1 -Int I2
rule I1:Int < I2:Int => I1 <Int I2
rule I1:Int <= I2:Int => I1 <=Int I2
rule I1:Int > I2:Int => I1 >Int I2
rule I1:Int >= I2:Int => I1 >=Int I2

rule <k> X:Id => #read(C,VI) ... </k>
     <env> ... X |-> VI:VarInfo ... </env>
     <currentAccount> #cii(C:Int, NAME:Id) </currentAccount>

//rule .ExpressionList => .Values

rule <k> #read(C:Int,#memInfo(A:Int,_:TypeName)) => V ... </k>
     <localMem> ... A |-> V:Value ... </localMem>

rule <k> #read(C:Int,#storageInfo(A:Int,_:TypeName)) => V ... </k>
     <acctID> #cii(C,_:Id) </acctID>
     <storage> ... A |-> V:Value ... </storage>

rule <k> #write(C:Int,#memInfo(A:Int,_:TypeName), V:Value) => . ... </k>
     <localMem> ... A |-> (_ => V)  ...  </localMem>

rule <k> #write(C:Int, #storageInfo(A:Int,_:TypeName), V:Value) => . ... </k>
     <acctID> #cii(C,_:Id) </acctID>
     <storage> ... A |-> (_ => V)  ...  </storage>


/********************************
  This part is unfinished
  allocation should be done
  according to type, here we only
  implement allocate for some primary types
*********************************/
rule <k> #allocate(C:Int, T:TypeName, V:Value, #mem) => !N ... </k>
     <localMem> MEM:Map => MEM[!N:Int <- V] </localMem>

rule <k> #allocate(C:Int, T:TypeName, V:Value, #storage) => !N ... </k>
     <acctID> #cii(C,NAME:Id) </acctID>
     <storage> STORAGE:Map => STORAGE[!N:Int <- V] </storage>



endmodule


