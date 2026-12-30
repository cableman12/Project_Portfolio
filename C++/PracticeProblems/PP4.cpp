#include <iostream>

using namespace std;
// check if the year is a leap year or not

bool LeapYear(int year)
{
    if((year%4)== 0 && (year %100) == 0)
    {
        if(year%400 == 0)
            return true;
        else
            return false;
    }
    else if(year%4==0 && year%100 != 0)
        return true;
    else
        return false;
}

int main()
{

    int year = 2024;
    if(LeapYear(year))
        cout << year << " Is a leap year" << endl;
    else
        cout << year << " Is NOT a leap year" << endl;

    return 0;
}