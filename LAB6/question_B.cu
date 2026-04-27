#include<iostream>
#include<cuda_runtime.h>
#include <vector>
using namespace std;

__global__ void arraySumKernel(float* d_a, float *d_sum, int size){
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (idx < size) {
        // Use atomicAdd to prevent race conditions across threads
        atomicAdd(d_sum, d_a[idx]); 
    }
}

int main(){
    int size=10000;
    size_t bytes = size *sizeof(float);
    vector<int> h_a(bytes);
    float h_sum=0.0f;
    float *d_a, *d_sum;
    cudaMalloc(&d_a,bytes);
    cudaMalloc(&d_sum,sizeof(float));
    cudaMemcpy(d_a, h_a.data(), bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(d_sum, &h_sum, sizeof(float), cudaMemcpyHostToDevice);

    // 3. Initialize thread block and kernel grid dimensions [cite: 20]
    int threadsPerBlock = 256;
    int blocksPerGrid = (size + threadsPerBlock - 1) / threadsPerBlock;

    // 4. Invoke CUDA kernel [cite: 21]
    arraySumKernel<<<blocksPerGrid, threadsPerBlock>>>(d_a, d_sum, size);
    
    // Wait for kernel to finish
    cudaDeviceSynchronize(); 

    // 5. Copy results from device to host [cite: 22]
    cudaMemcpy(&h_sum, d_sum, sizeof(float), cudaMemcpyDeviceToHost);

    std::cout << "Sum is: " << h_sum << std::endl;

    // 6. Free device memory [cite: 23]
    cudaFree(d_a);
    cudaFree(d_sum);
    return 0;
}