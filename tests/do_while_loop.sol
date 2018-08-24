contract Test {

    int foo = 123;

    function f(uint n) returns(uint nfac) {
        nfac = 1;
        var i = 2;
        do { nfac *= i++; } while (i <= n);
    }

    function g(uint n1) returns(uint nfac1) {
       i = 999;
    }
}

contract main {
    function main() { 
        new Test();   
        functionCall(-1; 0; f; 0; msginfo(-1,0,2,2)); //expected result: i=3, nfac =2
        functionCall(-1; 0; g; 1; msginfo(-2,0,2,2)); //expected result: i=3, nfac =2
        //functionCall(-1; 0; f; 2; msginfo(-2,0,2,2)); //expected result: i=3, nfac =2
    }
}