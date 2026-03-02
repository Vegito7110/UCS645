#include <iostream>
#include <omp.h>
#include <chrono>
#include <iomanip>

using namespace std;
using namespace std::chrono;

// Performance measurement function
double calculate_pi_parallel(long long steps, int num_threads) {

    double step = 1.0 / (double)steps;
    double sum = 0.0;

    auto start = high_resolution_clock::now();

    #pragma omp parallel num_threads(num_threads)
    {
        double x, local_sum = 0.0;

        #pragma omp for
        for (long long i = 0; i < steps; i++) {
            x = (i + 0.5) * step;
            local_sum += 4.0 / (1.0 + x * x);
        }

        #pragma omp atomic
        sum += local_sum;
    }

    auto end = high_resolution_clock::now();
    duration<double> diff = end - start;

    return diff.count();
}

int main() {

    int max_cores = omp_get_max_threads();
    long long base_steps = 100000000; // 100 Million

    cout << fixed << setprecision(4);

    // ---------- STRONG SCALING ----------
    long long strong_total_steps = 500000000;

    cout << "\n--- STRONG SCALING ---\n";
    cout << left << setw(10) << "Cores" << setw(15) << "Time(s)" << "Speedup\n";

    double t1 = calculate_pi_parallel(strong_total_steps, 1);

    cout << setw(10) << 1 << setw(15) << t1 << "1.00x\n";

    for (int n = 2; n <= 8; n *= 2) {
        double tp = calculate_pi_parallel(strong_total_steps, n);
        cout << setw(10) << n << setw(15) << tp << (t1 / tp) << "x\n";
    }

    // ---------- WEAK SCALING ----------
    cout << "\n--- WEAK SCALING ---\n";
    cout << left << setw(10) << "Cores" << setw(20) << "Total Work"
         << setw(15) << "Time(s)" << "Efficiency\n";

    double t_serial = calculate_pi_parallel(base_steps, 1);

    cout << setw(10) << 1 << setw(20) << base_steps << setw(15)
         << t_serial << "100%\n";

    for (int n = 2; n <= 8; n *= 2) {

        long long work = base_steps * n;
        double tp = calculate_pi_parallel(work, n);
        double eff = (t_serial / tp) * 100.0;

        cout << setw(10) << n << setw(20) << work
             << setw(15) << tp << eff << "%\n";
    }

    return 0;
}