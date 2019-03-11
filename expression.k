

requires "solidity-syntax.k"
requires "configuration.k"


module EXPRESSION

imports SOLIDITY-SYNTAX
imports CONFIGURATION

rule [Allocate-State-Variables]:
    <k> #allocate(N, CN, #varInfo(X:Id, E:Value, T:ElementaryTypeName,  #storage)) => . ...</k>
    <account>
        <acctID> N </acctID>
        <contractName> CN </contractName>
        <acctEnv> CONTEXT:Map => CONTEXT[X <- #storedVar(Slot +Int 1, T, #storage)] </acctEnv>
        <acctStorage> STORAGE:Map => STORAGE[Slot +Int 1 <- E] </acctStorage>
        <acctSlots> Slot => Slot +Int 1 </acctSlots>
        ...
    </account>

rule [Allocate-Local-Variables]:
    <k> #allocate(C, CN, #varInfo(X:Id, E:Value, T:ElementaryTypeName, #mem)) => . ...</k>
    <env> ENV:Map => ENV[X <- #storedVar(Slot +Int 1, T, #mem)] </env>
    <currentAccount> #account(C, CN) </currentAccount>
    <localMem> MEM:Map => MEM[Slot +Int 1 <- E] </localMem>
    <memorySlots> Slot => Slot +Int 1 </memorySlots>

rule [Allocate-Array]:
    <k> #allocate(N, CN, #varInfo(X:Id, E:Value, T:ElementaryTypeName[Len:Int],  L)) => #allocateArray(#allocate(N, CN, #varInfo(X, E, T, L)), Len, 0) ...</k>

rule
    <k> #allocateArray(A, Len, N) => A ~> #allocateArray(A, Len, N +Int 1) ...</k>
    requires N <Int Len

rule
    <k> #allocateArray(#allocate(N, CN, #varInfo(X, E, T, #mem)), Len, Len) => . ...</k>
    <env> ... X |-> #storedVar(A => A -Int Len +Int 1, T => T[Len], #mem) ...</env>

rule
    <k> #allocateArray(#allocate(N, CN, #varInfo(X, E, T, #storage)), Len, Len) => . ...</k>
    <account>
        <acctID> N </acctID>
        <contractName> CN </contractName>
        <acctEnv> ... X |-> #storedVar(A => A -Int Len +Int 1, T => T[Len], #storage) ... </acctEnv>
        ...
    </account>

rule
    <k> X:Id => #read(X) ...</k>
    requires notBool (Id2String(X) ==String "this")

rule [Keyword-This]:
    <k> THIS:Id => C ... </k>
    <currentAccount> #account(C, CN) </currentAccount>
    requires Id2String(THIS) ==String "this"

rule
    <k> X:Id = I:Value => #write(X,I) ...</k>

rule
    <k> X:Id[Index:Int] => #read(X[Index]) ...</k>

rule
    <k> X:Id[Index:Int] = I:Value => #write(X[Index],I) ...</k>

rule [Read-ElementaryType]:
    <k> #read(X:Id) => #readAddress(N, L) ...</k>
    <env> ... X |-> #storedVar(N:Int, _:ElementaryTypeName, L) ...</env>

rule [Read-ArrayType]:
    <k> #read(X:Id[Index:Int]) => #readAddress(N +Int Index, L) ...</k>
    <env> ... X |-> #storedVar(N:Int, T:ArrayTypeName, L) ...</env>

rule [Read-Local-Variables]:
    <k> #readAddress(N, #mem) => I ...</k>
    <localMem> ... N |-> I:Value ...</localMem>

rule [Read-State-Variables]:
    <k> #readAddress(N, #storage) => I ...</k>
    <currentAccount> #account(C, CN) </currentAccount>
    <account>
        <acctID> C </acctID>
        <contractName> CN </contractName>
        <acctStorage> ... N |-> I:Value ...</acctStorage>
        ...
    </account>

rule [Write-ElementaryType]:
    <k> #write(X:Id,I:Value) => #writeAddress(N, I, L) ...</k>
    <env> ... X |-> #storedVar(N:Int, _:ElementaryTypeName, L) ...</env>

rule [Write-ArrayType]:
    <k> #write(X:Id[Index:Int],I:Value) => #writeAddress(N +Int Index, I, L) ...</k>
    <env> ... X |-> #storedVar(N:Int, T:ArrayTypeName, L) ...</env>

rule [Write-Local-Variables]:
    <k> #writeAddress(N, I, #mem) => #end_Exp ...</k>
    <localMem> ... ((N |-> _:Value) => (N |-> I)) ...</localMem>

rule [Write-State-Variables]:
    <k> #writeAddress(N, I, #storage) => #end_Exp ...</k>
    <currentAccount> #account(C, CN) </currentAccount>
    <account>
        <acctID> C </acctID>
        <contractName> CN </contractName>
        <acctStorage> ... ((N |-> _:Value) => (N |-> I)) ...</acctStorage>
        ...
    </account>

rule [Address-Balance]:
    <k> #memberAccess(Base:Int, N:Id) => B ... </k>
    <account>
        <acctID> Base </acctID>
        <balance> B </balance>
        ...
    </account>
    requires Id2String(N) ==String "balance"


rule <k> I1:Int +  I2:Int => I1  +Int I2 ... </k>
rule <k> I1:Int *  I2:Int => I1  *Int I2 ... </k>
rule <k> I1:Int /  I2:Int => I1  /Int I2 ... </k>
rule <k> I1:Int -  I2:Int => I1  -Int I2 ... </k>
rule <k> I1:Int <  I2:Int => I1  <Int I2 ... </k>
rule <k> I1:Int <= I2:Int => I1 <=Int I2 ... </k>
rule <k> I1:Int >  I2:Int => I1  >Int I2 ... </k>
rule <k> I1:Int >= I2:Int => I1 >=Int I2 ... </k>


endmodule


