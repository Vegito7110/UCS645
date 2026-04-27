#include <iostream>
#include <vector>
#include <cuda_runtime.h>

// Kernel demonstrating warp divergence
__global__ void divergentTaskKernel(int* d_out, int n) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    // Even threads: Iterative Approach
    if (idx % 2 == 0) {
        long long sum = 0;
        for (int i = 1; i <= n; ++i) {
            sum += i;
        }
        d_out[idx] = sum;
    } 
    // Odd threads: Direct Formula
    else {
        d_out[idx] = (n * (n + 1)) / 2;
    }
}

int main() {
    int N = 1024; // Number of integers to sum
    int numThreads = 256; // Launching 256 threads total for demonstration
    size_t bytes = numThreads * sizeof(int);

    // 2. Create arrays
    std::vector<int> h_out(numThreads, 0);
    int* d_out;

    // 3. Allocate memory on device
    cudaMalloc(&d_out, bytes);

    // 6. Define block and grid sizes
    int threadsPerBlock = 256;
    int blocksPerGrid = 1;

    // 7. Create the kernel and call it
    divergentTaskKernel<<<blocksPerGrid, threadsPerBlock>>>(d_out, N);
    cudaDeviceSynchronize();

    // 5. Copy data from device to host
    cudaMemcpy(h_out.data(), d_out, bytes, cudaMemcpyDeviceToHost);

    std::cout << "Thread 0 (Iterative) Result: " << h_out[0] << std::endl;
    std::cout << "Thread 1 (Formula) Result: " << h_out[1] << std::endl;

    cudaFree(d_out);
    return 0;
}