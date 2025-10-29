#include <stdio.h>

extern void fibonacci(long n);  // declare assembly routine

int main() {
    long n;
    printf("Enter number of terms: ");
    scanf("%ld", &n);
    fibonacci(n);
    return 0;
}
