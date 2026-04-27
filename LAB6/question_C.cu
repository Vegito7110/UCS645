#include <iostream>
#include <cstdlib>
#include <ctime>
#include <cuda_runtime.h>

// Your provided initialization function
void initArray(float* A, int length) {
    for(int i=0; i<length; i++) {
        A[i] = rand() / (float)RAND_MAX;
    }
}

// CUDA Kernel for 2D Matrix Addition (Float)
__global__ void matrixAddKernel(float* A, float* B, float* C, int width, int height) {
    // Calculate global row and column for each thread
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;

    // Boundary check to ensure threads don't read/write out of bounds
    if (col < width && row < height) {
        // Flatten 2D indices to 1D array index
        int index = row * width + col;
        C[index] = A[index] + B[index];
    }
}

int main() {
    // Seed the random number generator ONCE in main. 
    // If you seed it inside initArray, both arrays will get the exact same numbers 
    // if called within the same second.
    std::srand(std::time(nullptr));

    // Matrix dimensions
    int width = 1024;
    int height = 1024;
    int numElements = width * height;
    size_t bytes = numElements * sizeof(float);

    // 1. Allocate Host (CPU) memory
    float *h_A = new float[numElements];
    float *h_B = new float[numElements];
    float *h_C = new float[numElements];

    // Initialize the arrays using your function
    initArray(h_A, numElements);
    initArray(h_B, numElements);

    // 2. Allocate Device (GPU) memory
    float *d_A, *d_B, *d_C;
    cudaMalloc(&d_A, bytes);
    cudaMalloc(&d_B, bytes);
    cudaMalloc(&d_C, bytes);

    // 3. Copy data from Host to Device
    cudaMemcpy(d_A, h_A, bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, h_B, bytes, cudaMemcpyHostToDevice);

    // 4. Initialize thread block and kernel grid dimensions
    // We use a 2D block and grid for matrix operations
    dim3 threadsPerBlock(16, 16); 
    dim3 blocksPerGrid(
        (width + threadsPerBlock.x - 1) / threadsPerBlock.x,
        (height + threadsPerBlock.y - 1) / threadsPerBlock.y
    );

    std::cout << "Launching Kernel with Grid (" 
              << blocksPerGrid.x << ", " << blocksPerGrid.y << ") and Block (" 
              << threadsPerBlock.x << ", " << threadsPerBlock.y << ")..." << std::endl;

    // 5. Invoke CUDA kernel
    matrixAddKernel<<<blocksPerGrid, threadsPerBlock>>>(d_A, d_B, d_C, width, height);

    // Wait for GPU to finish
    cudaDeviceSynchronize();

    // 6. Copy results from Device to Host
    cudaMemcpy(h_C, d_C, bytes, cudaMemcpyDeviceToHost);

    // Optional: Verify the result for the first element
    std::cout << "Verification Check [0]: " << h_A[0] << " + " << h_B[0] << " = " << h_C[0] << std::endl;

    // 7. Free Device and Host memory
    cudaFree(d_A);
    cudaFree(d_B);
    cudaFree(d_C);

    delete[] h_A;
    delete[] h_B;
    delete[] h_C;

    return 0;
}