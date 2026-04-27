#include <iostream>
#include <cuda_runtime.h>

#define N 1000000 // Increased N to accurately measure bandwidth

// 1.1 Statically defined global variables (Device Symbols)
__device__ float d_A[N];
__device__ float d_B[N];
__device__ float d_C[N];

__global__ void vectorAddStatic() {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < N) {
        d_C[idx] = d_A[idx] + d_B[idx];
    }
}

int main() {
    size_t bytes = N * sizeof(float);
    float *h_A = new float[N];
    float *h_B = new float[N];
    
    for(int i=0; i<N; i++) { h_A[i] = 1.0f; h_B[i] = 2.0f; }

    // Copy to static device symbols
    cudaMemcpyToSymbol(d_A, h_A, bytes);
    cudaMemcpyToSymbol(d_B, h_B, bytes);

    // 1.2 Setup timing events
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int threads = 256;
    int blocks = (N + threads - 1) / threads;

    // Record start, execute, record stop
    cudaEventRecord(start);
    vectorAddStatic<<<blocks, threads>>>();
    cudaEventRecord(stop);
    
    cudaEventSynchronize(stop);
    
    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);
    
    std::cout << "Kernel Execution Time: " << milliseconds << " ms\n";

    // 1.3 Theoretical Bandwidth Calculation
    cudaDeviceProp prop;
    cudaGetDeviceProperties(&prop, 0);
    
    // memoryClockRate is in kHz. memoryBusWidth is in bits.
    // DDR is double pumped (x2).
    double memClockHz = prop.memoryClockRate * 1000.0;
    double busWidthBits = prop.memoryBusWidth;
    
    // Formula calculation in GB/s
    double theoreticalBW = (memClockHz * busWidthBits * 2.0) / (8.0 * 1e9);
    
    std::cout << "Theoretical Bandwidth: " << theoreticalBW << " GB/s\n";

    // 1.4 Measured Bandwidth Calculation
    // RBytes: Reading A and B. WBytes: Writing C.
    long long RBytes = 2LL * N * sizeof(float);
    long long WBytes = 1LL * N * sizeof(float);
    
    double timeSeconds = milliseconds / 1000.0;
    
    // measuredBW = (RBytes + WBytes) / t
    double measuredBW = ((RBytes + WBytes) / timeSeconds) / 1e9;
    
    std::cout << "Measured Bandwidth: " << measuredBW << " GB/s\n";

    // Cleanup
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    delete[] h_A;
    delete[] h_B;

    return 0;
}