#include <cmath>
#include <omp.h>

void correlate(int ny, int nx, const float* data, float* result)
{
    // Precompute mean and norm for each row
    double* mean = new double[ny];
    double* norm = new double[ny];

    for (int i = 0; i < ny; i++) {
        double sum = 0.0;
        for (int x = 0; x < nx; x++)
            sum += data[x + i * nx];

        mean[i] = sum / nx;

        double sq_sum = 0.0;
        for (int x = 0; x < nx; x++) {
            double diff = data[x + i * nx] - mean[i];
            sq_sum += diff * diff;
        }

        norm[i] = sqrt(sq_sum);
    }

    // PARALLELIZE THIS LOOP
    #pragma omp parallel for schedule(static)
    for (int i = 0; i < ny; i++) {
        for (int j = 0; j <= i; j++) {

            double numerator = 0.0;

            for (int x = 0; x < nx; x++) {
                double a = data[x + i * nx] - mean[i];
                double b = data[x + j * nx] - mean[j];
                numerator += a * b;
            }

            double denominator = norm[i] * norm[j];

            if (denominator == 0.0)
                result[i + j * ny] = 0.0f;
            else
                result[i + j * ny] = static_cast<float>(numerator / denominator);
        }
    }

    delete[] mean;
    delete[] norm;
}