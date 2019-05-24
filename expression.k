

requires "solidity-syntax.k"
requires "configuration.k"


module EXPRESSION

imports SOLIDITY-SYNTAX
imports CONFIGURATION

rule [Allocate-Global-NonArrayType]:
    <k> #allocate(N, CN, #varInfo(X:Id, E:Value, T:NonArrayType,  #storage, L)) => . ...</k>
    <account>
        <acctID> N </acctID>
        <contractName> CN </contractName>
        <acctEnv> CONTEXT:Map => CONTEXT[X <- #storedVar(Slot +Int 1, T, #storage, 1)] </acctEnv>
        <acctStorage> STORAGE:Map => STORAGE[Slot +Int 1 <- E] </acctStorage>
        <acctSlots> Slot => Slot +Int 1 </acctSlots>
        ...
    </account>

rule [Allocate-Local-NonArrayType]:
    <k> #allocate(C, CN, #varInfo(X:Id, E:Value, T:NonArrayType, #mem, L)) => . ...</k>
    <env> ENV:Map => ENV[X <- #storedVar(Slot +Int 1, T, #mem, 1)] </env>
    <currentAccount> #account(C, CN) </currentAccount>
    <localMem> MEM:Map => MEM[Slot +Int 1 <- E] </localMem>
    <memorySlots> Slot => Slot +Int 1 </memorySlots>

rule [Allocate-Array]:
    <k> #allocate(N, CN, #varInfo(X:Id, E:Value, T:TypeName[Len:Int], M, L)) => #allocateArray(#allocate(N, CN, #varInfo(X, E, T, M, L *Int Len)), Len, 0)  ...</k>

rule
    <k> #allocateArray(A, Len, N) => A ~> #allocateArray(A, Len, N +Int 1) ...</k>
    requires N <Int Len

rule
    <k> #allocateArray(#allocate(N, CN, #varInfo(X, E, T:ElementaryTypeName, #mem, L)), Len, Len) => . ...</k>
    <env> ... X |-> #storedVar(A => A -Int L +Int 1, T => T[Len], #mem, _ => L) ...</env>

rule
    <k> #allocateArray(#allocate(N, CN, #varInfo(X, E, T:ElementaryTypeName, #storage, L)), Len, Len) => . ...</k>
    <account>
        <acctID> N </acctID>
        <contractName> CN </contractName>
        <acctEnv> ... X |-> #storedVar(A => A -Int L +Int 1, T => T[Len], #storage, _ => L) ... </acctEnv>
        ...
    </account>

rule
    <k> #allocateArray(#allocate(N, CN, #varInfo(X, E, T:ArrayTypeName, #mem, L)), Len, Len) => . ...</k>
    <env> ... X |-> #storedVar(_, T => T[Len], #mem, _) ...</env>

rule
    <k> #allocateArray(#allocate(N, CN, #varInfo(X, E, T:ArrayTypeName, #storage, L)), Len, Len) => . ...</k>
    <account>
        <acctID> N </acctID>
        <contractName> CN </contractName>
        <acctEnv> ... X |-> #storedVar(_, T => T[Len], #storage, _) ... </acctEnv>
        ...
    </account>

rule
    <k> [E:ExpressionList] => #tupleExp(E) ...</k>

rule
    <k> #read(X:Id) => #array(X) ...</k>
    <env> ... X |-> #storedVar(_, _:ArrayTypeName, _, _) ...</env>

rule 
    <k> X:Id => #read(X) ...</k>
    requires notBool (Id2String(X) ==String "this")

rule [Keyword-This]:
    <k> THIS:Id => C ... </k>
    <currentAccount> #account(C, CN) </currentAccount>
    requires Id2String(THIS) ==String "this"

rule [Assign-NonArrayType]:
    <k> X:Id = I:Value => #write(X,I) ...</k>
    <env> ... X |-> #storedVar(_, _:NonArrayType, _, _) ...</env>

rule [Assign-ArrayType-Const]:
    <k> X:Id = #tupleExp(E) => #assignArray(X, E, Addr, L /Int I, T) ~> #end_Exp ...</k>
    <env> ... X |-> #storedVar(Addr:Int, T[I:Int], _, L) ...</env>

rule
    <k> #assignArray(X, #tupleExp(E:ExpressionList),EL:ExpressionList, Addr, L, T[I]) => #assignArray(X, E, Addr, L /Int I, T) ~> #assignArray(X, EL, Addr +Int L, L, T[I]) ...</k>
    requires L >Int 1

rule
    <k> #assignArray(X, V:Value,E:Values, Addr, 1, T) => #writeAddress(Addr, V, M); ~> #assignArray(X, E, Addr +Int 1, 1, T)...</k>
    <env> ... X |-> #storedVar(_, _, M, _) ...</env>

rule
    <k> #assignArray(X, .ExpressionList, Addr, L, T) => . ...</k>

rule [Assign-ArrayType-Array]:
    <k> X:Id = #array(Y:Id) => #copyArray(AddrX, MX, AddrY, MY, LX, 0) ~> #end_Exp ...</k>
    <env> ... (X |-> #storedVar(AddrX:Int, _:ArrayTypeName, MX, LX)) (Y |-> #storedVar(AddrY:Int, _:ArrayTypeName, MY, LY)) ...</env>
    requires LX ==Int LY

rule
    <k> #copyArray(AddrX, MX, AddrY, MY, L, N) => #writeAddress(AddrX, #readAddress(AddrY, MY), MX); ~>  #copyArray(AddrX +Int 1, MX, AddrY +Int 1, MY, L, N +Int 1) ...</k>
    requires L >Int N

rule
    <k> #copyArray(AddrX, MX, AddrY, MY, L, L) => . ...</k>

rule
    <k> X:Expression[Index] => #read(X[Index]) ...</k>

rule
    <k> X:Expression[Index] = I:ValueResult => #write(X[Index],I) ...</k>

rule [Assign-ArrayType-Partial]:
    <k> X:Expression[Index] = #tupleExp(E) => #processArrayExp(X, #tupleExp(E), ListItem(Index)) ...</k>

rule
    <k> #processArrayExp(X:Expression[Index], #tupleExp(E), IdxList) => #processArrayExp(X, #tupleExp(E), ListItem(Index)IdxList) ...</k>

rule
    <k> #processArrayExp(X:Id, #tupleExp(E), ListItem(Index)IdxList) => #assignArrayPartial(X, E, T, Index *Int (L /Int I), IdxList, L /Int I) ...</k>
    <env> ... X |-> #storedVar(_, T[I:Int], _, L) ...</env>

rule
    <k> #assignArrayPartial(X, E, T[I:Int], D, ListItem(Index)IdxList, L) => #assignArrayPartial(X, E, T, D +Int (Index *Int (L /Int I)), IdxList, L /Int I) ...</k>
    
rule
    <k> #assignArrayPartial(X, E, T[I:Int], D, .List, L) => #assignArray(X, E, Addr +Int D, L /Int I, T) ~> #end_Exp ...</k>
    <env> ... X |-> #storedVar(Addr:Int, _, _, _) ...</env>

rule [Read-NonArrayType]:
    <k> #read(X:Id) => #readAddress(N, M) ...</k>
    <env> ... X |-> #storedVar(N:Int, _:NonArrayType, M, 1) ...</env>

rule [Read-ArrayType-Index]:
    <k> #read(X:Expression[Index]) => #readArray(X, X[Index]) ...</k>

rule
    <k> #readArray(X:Expression[Index], Y) => #readArray(X, Y) ...</k>

rule
    <k> #readArray(X:Id, Y:IndexAccess) => #readAddress(#getIndexAddress(N, Y, 0, T, Len), M) ...</k>
    <env> ... X |-> #storedVar(N:Int, T:ArrayTypeName, M, Len) ...</env>

rule
    <k> #getIndexAddress(N, X, D, T, Len) => #recordIndexLength(N, X, D, T, Len, .List) ...</k>

rule
    <k> #recordIndexLength(N, X, D, T[IdxLen], Len, L:List) => #recordIndexLength(N, X, D, T, Len, ListItem(IdxLen)L) ...</k>

rule
    <k> #recordIndexLength(N, X, D, T:ElementaryTypeName, Len, L:List) => #getAddress(N, X, D, 1, L) ...</k>

rule
    <k> #getAddress(N, X:Id, D, Len, L) => N +Int D ...</k>

rule
    <k> #getAddress(N, X:Expression[Index:Expression], D, Len, ListItem(IndexLen)L:List) => #getAddress(N, X, #getRelativeAddr(D, Index, Len), Len *Int IndexLen, L) ...</k>

rule
    <k> #getRelativeAddr(D, Index:Int, Len) => D +Int Index *Int Len ...</k>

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

rule [Write-NonArrayType]:
    <k> #write(X:Id,I:Value) => #writeAddress(N, I, M) ...</k>
    <env> ... X |-> #storedVar(N:Int, _:NonArrayType, M, 1) ...</env>

rule [Write-ArrayType-Index]:
    <k> #write(X:Expression[Index],I:ValueResult) => #writeArray(X, X[Index], I) ...</k>

rule
    <k> #writeArray(X:Expression[Index], Y, I:ValueResult) => #writeArray(X, Y, I) ...</k>

rule
    <k> #writeArray(X:Id, Y:IndexAccess,I:ValueResult) => #writeAddress(#getIndexAddress(N, Y, 0, T, Len), I, M) ...</k>
    <env> ... X |-> #storedVar(N:Int, T:ArrayTypeName, M, Len) ...</env>

rule [Write-Local-Variables]:
    <k> #writeAddress(N, I:ValueResult, #mem) => #end_Exp ...</k>
    <localMem> ... ((N |-> _:Value) => (N |-> I)) ...</localMem>

rule [Write-State-Variables]:
    <k> #writeAddress(N, I:ValueResult, #storage) => #end_Exp ...</k>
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
rule <k> A:Bool && B:Bool => A andBool B ... </k>
rule <k> A:Bool || B:Bool => A orBool B ... </k>


endmodule


