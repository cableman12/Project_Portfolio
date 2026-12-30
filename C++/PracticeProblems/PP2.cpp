#include <iostream>


//convert seconds to hours, minutes, and seconds
// example 3671 --> 1h 1m 11s
using namespace std;

void conversion(int seconds)
{
    int hours,  minutes,  secs;

    int remainder = seconds % 3600;
    hours = seconds / 3600;
    minutes = remainder /60;
    secs = seconds % 60;

    cout << seconds << " Seconds converts to " << hours << "h "  << minutes << "m " << secs << "s" << endl;
}
int main()
{
    int seconds;

    cout << "How many seconds are we converting?\n";
    cin >> seconds;
    
    conversion(seconds);
    return 0;


}