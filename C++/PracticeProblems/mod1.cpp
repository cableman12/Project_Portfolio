#include <iostream> // to use cin/cout
#include <iomanip> // to set percision
using namespace std;
// changing tempurature from F --> C
double F_to_C(double Fah)
{
    double Cel = ((Fah - 32)*(5.0/9.0));
    return Cel;
}

int main()
{

    double F = 0;
    double C = 0;

    cout << "Input a Fahrenheit value: " << endl;
    cin >> F;
    cout << "Here is  your Fahrenheit value converted to Celsisus: "<< endl;
    C = F_to_C(F);
    cout << C << endl;
    cout << fixed << setprecision(1) << C << endl;
    return 0;
}