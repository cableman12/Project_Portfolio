#include <iostream>

using namespace std;
// Print the average of two ints. 3 4 → 3.5, not 3
double average(int num1, int num2)
{
    int total = num1 + num2;
    return static_cast<double>(total) / 2;
}
int main()
{

    int num1, num2;
    cout << "Give me two numbers to average" << endl;
    cin >> num1 >> num2;
    double avg = average(num1, num2);
    cout << num1 << "---------" << num2 << endl;
    cout << "Average value: " << avg << endl;
    return 0;
}