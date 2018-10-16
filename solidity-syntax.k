

module SOLIDITY-SYNTAX

import DOMAINS-SYNTAX
import DOMAINS

syntax SolidityPGM
       ::= ContractDefinitions

syntax Exec
       ::= "#execute"

syntax ExecuteContent
       ::= Expression
         | Statements

syntax ContractDefinitions
       ::= List{ContractDefinition, ""}				[klabel(#contractDefs)]

syntax ContractDefinition
       ::= "contract" Id "{" ContractParts "}"			[klabel(#contractDef)]


syntax ContractParts
       ::= List{ContractPart, ""}				[klabel(#contractParts)]

syntax ContractPart
       ::= FunctionDefinition
         | ConstructorDefinition
         | StateVarDecl ";"
	 | StateVarDefinition ";"

syntax Id
       ::= ConstructorId

syntax ConstructorId
       ::= "constructor"

syntax ConstructorDefinition
       ::= ConstructorId "(" FParameters ")" Block

syntax StateVarDecl
       ::= TypeName FunQuanOrNone Id 			[klabel(#stateVarDecl)]

syntax StateVarDefinition
       ::=  StateVarDecl "=" Expression 			[klabel(#stateVarDef)]
       

syntax FunctionDefinition
       ::= "function" Id "(" FParameters ")" FunQuanOrNone "returns" "(" FParameters ")" Block

syntax FunQuanOrNone
       ::= FunQuantifier						
         | ""								[klabel(#none), onlyLabel]
         

syntax FParameters
       ::= List{FParameter, ","}					[klabel(#fParameters)]

syntax FParameter
       ::= VariableDeclaration


syntax VariableDeclaration
       ::= TypeName Id							[klabel(#varDeclaration)]

syntax TypeName
       ::= "int"
         | "bool"
         | Id


syntax Block
       ::= "{" Statements "}"						[klabel(#block)]

syntax Statements
       ::= List{Statement, ""}						[klabel(#statement)]

syntax Statement
       ::= SimpleStatement   ";"					[klabel(#simpleStmt)]
         | "return" Expression ";"					[klabel(#returnExp),strict]
	 | "if" "(" Expression ")" Statement "else" Statement		[klabel(#ifelsestmt),strict(1)]
	 | "if" "(" Expression ")" Statement 	    			[klabel(#ifstmt),strict(1)]
	 | Block

syntax SimpleStatement
       ::= "var" Id							[klabel(#simpleStmtV)]
         | VariableDeclaration
	 | StatementExpression

syntax FunQuantifier
       ::= "public"



syntax FunctionCall
       ::= "functionCall" "(" Id ";" ExpressionList ")"			[klabel(#funCall), strict(2)]
         | "functionCall" "(" Expression ";" Id ";" ExpressionList ")"	[klabel(#funCallContract), strict(1,3)]

syntax Value
       ::= Bool | Int | String 

syntax Values
       ::= List{Value, ","}						//[klabel(#values)]


syntax Expression
       ::= Value | Id
         | StatementExpression
         > FunctionCall
	 | Expression "(" ExpressionList ")"		[klabel(#call),strict(2)]
	 > left:
	  Expression "*" Expression			[klabel(#multexp),strict,left]
	 | Expression "/" Expression			[klabel(#divtexp),strict,left]
	 > left:
	   Expression "+" Expression			[klabel(#addexp),strict,left]
	 | Expression "-" Expression			[klabel(#subexp),strict,left]
	 > left:
	   Expression "<" Expression			[klabel(#less),seqstrict,left]
	 | Expression "<=" Expression			[klabel(#leq),seqstrict,left]
	 | Expression ">" Expression			[klabel(#great),seqstrict,left]
	 | Expression ">=" Expression			[klabel(#geq),seqstrict,left]


//The following syntax are the expressions that can be used as
//statements by adding ";"
syntax StatementExpression
       ::= Expression "=" Expression					[klabel(#assign),strict(2)]
       	 | "new" TypeName "(" ExpressionList  ")"			[klabel(#newTyInstance)]


syntax ExpressionList
       ::= List{Expression, ","}					[strict]
         | Values


/************************** Auxiliary Terms   ***************************/

syntax KItem
       ::= #createVar(Id,TypeName,Expression,MemFlag)
         

syntax MemFlag
       ::= "#mem"
         | "#storage"

syntax Value
       ::= "#Undef_Value"



/*
 #memInfo: the value of the  variable is stored in memory
 #storageInfo: the value of the variable is stored in storage
*/

syntax VarInfo
       ::= #memInfo(Int,TypeName)
         | #storageInfo(Int,TypeName)
	 | #stateVarInfo(Id, Expression, TypeName)   //Expression is the initial value of the state variable and Typename is its type


/************************** Memory Operation ****************************/

/*
 1. The first parameter of #read or #write is the address of the instance
 2. The second one is the location with the that instance
*/

syntax MemOperation
       ::= #read(Int, VarInfo)
         | #write(Int, VarInfo, Value)
	 | #allocate(Int,TypeName,Expression, MemFlag)		[strict(3)]

syntax Value
       ::= #cinstance(Int)


endmodule