

requires "solidity-syntax.k"
requires "configuration.k"

module STATEMENT

imports SOLIDITY-SYNTAX
imports CONFIGURATION

rule S:Statement Ss:Statements => S ~> Ss
rule .Statements => .

rule if (true) S:Statement => S
rule if (false) S:Statement => .
rule if (true) S:Statement else S1:Statement => S
rule if (false) S:Statement else S1:Statement => S1

rule { Ss:Statements } =>  Ss 

rule _:Value ; => . 


endmodule
