#include <iostream>
#include <vector>
#include <cuda_runtime.h>

// Device function to perform the actual merging of two sorted sub-arrays
__device__ void merge(int* source, int* dest, int start, int mid, int end) {
    int i = start;
    int j = mid;
    int k = start;

    while (i < mid && j < end) {
        if (source[i] <= source[j]) { dest[k++] = source[i++]; } 
        else { dest[k++] = source[j++]; }
    }
    while (i < mid) { dest[k++] = source[i++]; }
    while (j < end) { dest[k++] = source[j++]; }
}

// Global kernel executed by threads
__global__ void mergeSortKernel(int* source, int* dest, int width, int n) {
    // Each thread calculates the starting index of the segment it needs to merge
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int start = idx * 2 * width;

    if (start < n) {
        int mid = min(start + width, n);
        int end = min(start + 2 * width, n);
        merge(source, dest, start, mid, end);
    }
}

int main() {
    int n = 1000;
    size_t bytes = n * sizeof(int);
    std::vector<int> h_arr(n);
    for (int i = 0; i < n; i++) h_arr[i] = rand() % 10000;

    int *d_source, *d_dest;
    cudaMalloc(&d_source, bytes);
    cudaMalloc(&d_dest, bytes);
    cudaMemcpy(d_source, h_arr.data(), bytes, cudaMemcpyHostToDevice);

    // Setup timing
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    cudaEventRecord(start);

    // Bottom-Up Merge Sort: double the width in each step
    for (int width = 1; width < n; width *= 2) {
        // We only need enough threads to cover all merging pairs
        int numThreadsNeeded = (n + (2 * width) - 1) / (2 * width);
        int threadsPerBlock = 256;
        int blocksPerGrid = (numThreadsNeeded + threadsPerBlock - 1) / threadsPerBlock;

        mergeSortKernel<<<blocksPerGrid, threadsPerBlock>>>(d_source, d_dest, width, n);
        cudaDeviceSynchronize();

        // Ping-pong pointers: The destination of this step is the source for the next step
        int* temp = d_source;
        d_source = d_dest;
        d_dest = temp;
    }

    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);

    // The final sorted array ends up in d_source due to the pointer swapping
    cudaMemcpy(h_arr.data(), d_source, bytes, cudaMemcpyDeviceToHost);

    std::cout << "CUDA Parallel Merge Sort Time: " << milliseconds << " ms\n";

    // Verification
    bool sorted = true;
    for(int i = 1; i < n; i++) if(h_arr[i] < h_arr[i-1]) sorted = false;
    std::cout << "Array Sorted: " << (sorted ? "True" : "False") << "\n";

    cudaFree(d_source);
    cudaFree(d_dest);
    cudaEventDestroy(start);
    cudaEventDestroy(stop);

    return 0;
}