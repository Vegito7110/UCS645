#include <iostream>
#include <vector>
#include <chrono>
#include "function.h"

using namespace std;
using namespace chrono;

int main() {
    // Problem size - adjust for experimentation
    const int ROWS = 5000;
    const int COLS = 5000;
    
    cout << "=====================================" << endl;
    cout << "Matrix-Vector Multiplication Lab" << endl;
    cout << "=====================================" << endl;
    cout << "Matrix size: " << ROWS << " x " << COLS << endl;
    cout << "Vector size: " << COLS << endl << endl;
    
    // Allocate memory
    vector<vector<double>> matrix(ROWS, vector<double>(COLS));
    vector<double> vec(COLS);
    vector<double> resultSeq(ROWS);
    vector<double> resultPar(ROWS);
    
    // Initialize data
    cout << "Initializing data..." << endl;
    initializeMatrix(matrix, ROWS, COLS);
    initializeVector(vec, COLS);
    
    // Sequential execution
    cout << "\n--- Sequential Execution ---" << endl;
    auto startSeq = high_resolution_clock::now();
    matrixVectorMultSeq(matrix, vec, resultSeq);
    auto endSeq = high_resolution_clock::now();
    auto durationSeq = duration_cast<milliseconds>(endSeq - startSeq);
    
    cout << "Time taken: " << durationSeq.count() << " ms" << endl;
    cout << "Result (first 5 elements): ";
    printVector(resultSeq, 5);
    
    // Parallel execution
    cout << "\n--- Parallel Execution (OpenMP) ---" << endl;
    auto startPar = high_resolution_clock::now();
    matrixVectorMultPar(matrix, vec, resultPar);
    auto endPar = high_resolution_clock::now();
    auto durationPar = duration_cast<milliseconds>(endPar - startPar);
    
    cout << "Time taken: " << durationPar.count() << " ms" << endl;
    cout << "Result (first 5 elements): ";
    printVector(resultPar, 5);
    
    // Performance analysis
    cout << "\n--- Performance Analysis ---" << endl;
    double speedup = (double)durationSeq.count() / durationPar.count();
    cout << "Speedup: " << speedup << "x" << endl;
    
    // Verify correctness
    bool correct = true;
    for (int i = 0; i < ROWS; i++) {
        if (abs(resultSeq[i] - resultPar[i]) > 1e-6) {
            correct = false;
            break;
        }
    }
    
    cout << "Results match: " << (correct ? "YES" : "NO") << endl;
    cout << "=====================================" << endl;
    
    return 0;
}