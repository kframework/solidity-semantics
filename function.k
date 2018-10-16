
requires "solidity-syntax.k"
requires "configuration.k"
requires "contract.k"

module FUNCTION

imports SOLIDITY-SYNTAX
imports CONFIGURATION
imports CONTRACT

syntax State
       ::= #state(ContractInstanceSig,Map,K)
         | #state(Map,K)


rule [function-definition]:
     <k> #pcsContractPart(Ct:Id, function F:Id (Ps:FParameters) FQ:FunQuanOrNone returns (Rs:FParameters) B:Block)
            => . ... </k>
     <cname> Ct </cname>
     (.Bag =>
       <Function>
	   <fname> F </fname>
	   <inputParams> Ps </inputParams>
	   <Returns> Rs </Returns>
	   <quantifiers> FQ </quantifiers>
	   <visibility> .K </visibility>
	   <body> B </body>
       </Function>
     )

rule <k> #pcsContractPart(Ct:Id, constructor (Ps:FParameters) B:Block) => . ... </k>

     <cname> Ct </cname>
     (.Bag =>
       <Function>
	   <fname> constructor </fname>
	   <inputParams> Ps </inputParams>
	   <Returns> 	 .K </Returns>
	   <quantifiers> .K   </quantifiers>
	   <visibility>  .K </visibility>
	   <body> B </body>
       </Function>
     )


    

syntax FunAuxItem
       ::= #Call(Id,Values)
         | #InitParams(FParameters, Values)
         | "#return"



rule [ContractFunction-Call]:
     <k> functionCall(#cinstance(C:Int); F:Id; Vs:Values) ~> RestPGM:K => #Call(F,Vs)  </k>
     <currentAccount> #cii(C1,N1) => #cii(C,N) </currentAccount>
     <env> Rho:Map => CRho </env>
     <acctID> #cii(C,N:Id) </acctID>
     <callStack> .List => ListItem(#state(#cii(C1,N1), Rho, RestPGM)) ListItem(#Undef_Value) ... </callStack>
     <context> CRho:Map </context>


rule [Function-Call]:
     <k> functionCall(F:Id; Vs:Values) ~> RestPGM:K => #Call(F,Vs) </k>
     <env> ENV:Map  </env>
     <callStack> .List => ListItem(#state(ENV,RestPGM)) ListItem(#Undef_Value) ... </callStack> 
     

rule <k> #Call(F:Id, Vs:Values) => #InitParams(Ps, Vs) ~> Ss ~> #return  ...  </k>
     <currentAccount> #cii(C:Int,N:Id) </currentAccount>
     <cname> N:Id </cname>
     <fname> F </fname>
     <inputParams> Ps:FParameters </inputParams>
     <body> { Ss:Statements } </body>

     
rule #InitParams(#fParameters(#varDeclaration(T:TypeName, X:Id), Ps:FParameters), V:Value,Vs:Values)
     	    => #createVar(X,T,V,#mem) ~> #InitParams(Ps, Vs)

rule #InitParams(.FParameters, .Values) => .

rule <k> #return  => #returnVal(RV,RestPGM)  </k>
     <callStack> (ListItem(#state(Rho:Map,RestPGM:K)) ListItem(RV)) => .List  ... </callStack>
     <env> _ => Rho </env>

rule <k> #return => #returnVal(RV,RestPGM)  </k>
     <callStack> (ListItem(#state(C:ContractInstanceSig,Rho:Map,RestPGM:K)) ListItem(RV)) => .List ... </callStack>
     <env> _ => Rho </env>
     <currentAccount> _ => C  </currentAccount>

rule <k> return V:Value ; ~> _:K => #return </k>
     <callStack> ListItem(_:State) ListItem(#Undef_Value => V) ... </callStack>

rule <k> return V:Value ; => return V ; ...  </k>
     <callStack> ListItem(Rho:Map) => .List ...  </callStack>

syntax K
       ::= #returnVal(Value,K)	[function]


rule #returnVal(V:Value, P:K) => V ~> P
     requires V =/=K #Undef_Value

rule #returnVal(#Undef_Value, P:K) => P



endmodule



