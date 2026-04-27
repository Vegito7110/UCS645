#include <iostream>
#include <vector>
#include <cstdlib>
#include <omp.h>

// Standard sequential merge function
void merge(std::vector<int>& arr, int left, int mid, int right) {
    int n1 = mid - left + 1;
    int n2 = right - mid;
    std::vector<int> L(n1), R(n2);

    for (int i = 0; i < n1; i++) L[i] = arr[left + i];
    for (int j = 0; j < n2; j++) R[j] = arr[mid + 1 + j];

    int i = 0, j = 0, k = left;
    while (i < n1 && j < n2) {
        if (L[i] <= R[j]) { arr[k++] = L[i++]; } 
        else { arr[k++] = R[j++]; }
    }
    while (i < n1) { arr[k++] = L[i++]; }
    while (j < n2) { arr[k++] = R[j++]; }
}

// Pipelined Parallel Merge Sort
void parallelMergeSort(std::vector<int>& arr, int left, int right) {
    if (left < right) {
        int mid = left + (right - left) / 2;

        // Create independent tasks for the thread pool
        // The 'if' clause prevents creating tasks for tiny arrays where overhead > compute
        #pragma omp task shared(arr) if(right - left > 100)
        parallelMergeSort(arr, left, mid);

        #pragma omp task shared(arr) if(right - left > 100)
        parallelMergeSort(arr, mid + 1, right);

        // Wait for both sub-tasks to finish before merging
        #pragma omp taskwait
        merge(arr, left, mid, right);
    }
}

int main() {
    int n = 1000;
    std::vector<int> arr(n);
    for (int i = 0; i < n; i++) arr[i] = rand() % 10000;

    double start_time = omp_get_wtime();

    // Spin up the parallel region (thread pool) exactly once.
    // You do not have to call it again inside the recursion.
    #pragma omp parallel
    {
        // Only one thread initiates the root sorting task
        #pragma omp single
        parallelMergeSort(arr, 0, n - 1);
    }

    double time_taken = omp_get_wtime() - start_time;
    std::cout << "CPU Parallel Merge Sort Time: " << time_taken * 1000 << " ms\n";
    
    // Verification
    bool sorted = true;
    for(int i = 1; i < n; i++) if(arr[i] < arr[i-1]) sorted = false;
    std::cout << "Array Sorted: " << (sorted ? "True" : "False") << "\n";

    return 0;
}