#include <iostream>
#include <cstdlib>
#include <omp.h>

using namespace std;

void correlate(int ny, int nx, const float* data, float* result);

int main(int argc, char* argv[])
{
    if (argc < 3) {
        cout << "Usage: ./correlate ny nx\n";
        return 1;
    }

    int ny = atoi(argv[1]);
    int nx = atoi(argv[2]);

    cout << "Matrix size: " << ny << " x " << nx << endl;

    float* data = new float[ny * nx];
    float* result = new float[ny * ny];

    // Fill matrix with random values
    for (int i = 0; i < ny * nx; i++)
        data[i] = static_cast<float>(rand()) / RAND_MAX;

    double start = omp_get_wtime();

    correlate(ny, nx, data, result);

    double end = omp_get_wtime();

    cout << "Execution time: " << end - start << " seconds\n";

    delete[] data;
    delete[] result;

    return 0;
}