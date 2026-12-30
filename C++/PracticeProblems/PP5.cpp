#include <iostream>

using namespace std;
// FizzBuzz from 1 to 100
// Print Fizz if it's divisible by 3
// Print Buzz if it's divisible by 5
// Print FizzBuzz if it's ddivisible by both

void FizzBuzz_Checker(int num)
{
    if(num%3 == 0 && num%5 == 0)
        cout << "FizzBuzz" << endl;
    else if(num%3 == 0 )
        cout << "Fizz" << endl;
    else if(num%5 == 0)
        cout << "Buzz" << endl;
    else cout << num << endl;
}
int main()
{
    for(int i = 1; i <= 100; i++)
    {
        FizzBuzz_Checker(i);
    }
    return 0;
}