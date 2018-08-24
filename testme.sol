contract A
{
    int public a = 123;
    int public b = 123;
    int public c = 123;
    // int [4] public d;
}

contract B is A
{
    int public b = 999;
}

contract Main
{
    function main()
    {
        new A();
        new B();
	    //functionCall(-1;1;withdraw;;msginfo(-1,1,2,75));
	 }
}
