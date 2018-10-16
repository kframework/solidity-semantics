
requires "solidity-syntax.k"
requires "configuration.k"

module CONTRACT

imports SOLIDITY-SYNTAX
imports CONFIGURATION
imports KAST

rule [ContractDefinitions]:
     C:ContractDefinition Cs:ContractDefinitions => C ~> Cs

rule .ContractDefinitions => .

rule [ContractDefinition]:
     <k> contract C:Id { Cs:ContractParts } => #pcsContractParts(C,Cs) ...  </k>
     (.Bag =>
       <Contract>
	  <cname> C </cname>
	  <functions> .Bag </functions>
	  <stateVar> .List </stateVar>
       </Contract>
     )

syntax SolidityItem
       ::= #pcsContractParts(Id, ContractParts)
         | #pcsContractPart(Id, ContractPart)


rule #pcsContractParts(_:Id, .ContractParts) => .
rule #pcsContractParts(Ct:Id, C:ContractPart Cs:ContractParts) =>
     	   #pcsContractPart(Ct, C) ~> #pcsContractParts(Ct,Cs)

syntax KItem
       ::= #finishNewInstance(Map,ContractInstanceSig)
         | #createStateVars(List)

syntax K
       ::= #exeConstructor(ExpressionList)	    

rule <k> #exeConstructor(Es:ExpressionList) => functionCall(constructor; Es) ... </k>
     <currentAccount> #cii(N,C)  </currentAccount>
     <cname> C </cname>
     <fname> constructor </fname>



rule <k> new C:Id ( Es:ExpressionList ) ; =>  #createStateVars(SV)
                        ~> #exeConstructor(Es) ~>
			   #finishNewInstance(Rho,CI) ~> #cinstance(N)  ... </k>
     <currentAccount> CI:ContractInstanceSig => #cii(N,C)  </currentAccount>
     <env> Rho:Map => .Map </env>
     <cname> C </cname>
     <stateVar> SV:List </stateVar>
     <cntAccount> N:Int => N +Int 1 </cntAccount>
     (.Bag =>
       <account>
	  <acctID> #cii(N,C) </acctID>
	  <balance> 0 </balance>
	  <context> .Map </context>
	  <code>
		<associatedContract> .K </associatedContract>
		<availableContracts> .K </availableContracts>
	  </code>
	  <storage> .Map </storage>
	  <nonce> .K </nonce>
	  ...
       </account>)

rule <k> #finishNewInstance(Rho:Map, C:ContractInstanceSig) => . ... </k>
     <env> ENV:Map => Rho </env>
     <currentAccount> CP:ContractInstanceSig => C </currentAccount>
     <acctID> CP </acctID>
     <context> _ => ENV </context>

rule #createStateVars(ListItem(#stateVarInfo(X:Id,E:Expression,T:TypeName)) L:List) =>
     		#createVar(X,T,E,#storage) ~> #createStateVars(L)

rule #createStateVars(.List) => .

/*
  The FunQuan can public ...
  Still not decide how to deal with it
*/

rule <k> #pcsContractPart(C:Id, #stateVarDecl(T:TypeName,FQ:FunQuanOrNone,V:Id) ;) =>
     	  . ...</k>
     <cname> C </cname>
     <stateVar> ... .List => ListItem(#stateVarInfo(V, #Undef_Value, T)) </stateVar>

rule <k> #pcsContractPart(C:Id, #stateVarDef(#stateVarDecl(T:TypeName, FQ:FunQuanOrNone, V:Id), E:Expression,.KList) ; ) => . ... </k>
     <cname> C </cname>
     <stateVar> ... .List => ListItem(#stateVarInfo(V, E, T)) </stateVar>


endmodule

