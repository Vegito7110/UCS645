Experiment 1: Matrix--Vector Multiplication Using Makefile
=========================================================

In this experiment, the matrix--vector multiplication program was organized into multiple source files to demonstrate modular programming and automated compilation. The file **main1.cpp** contains the main function that controls program execution, while **functions.cpp** implements the matrix--vector multiplication logic. The corresponding function prototypes were declared in **functions.h**. A **Makefile** was created to automate the compilation and linking process.

The Makefile compiles each source file separately into object files and then links them together to produce the final executable named **matrix_mult**. The OpenMP compilation flag was included to enable parallel execution capabilities if required.

Using a Makefile provided several advantages. It ensured that only modified files were recompiled, reducing compilation time. It also handled dependencies automatically and eliminated the need for manual compilation commands. Additionally, separating the program into multiple files improved code organization, readability, and maintainability, making the program easier to modify and extend.

* * * * *

Experiment 2: Correlation Between Input Vectors Using OpenMP
============================================================

The purpose of this experiment was to compute the correlation between all pairs of input vectors and improve computational performance using OpenMP-based parallelization. The input consisted of a matrix with **ny rows** and **nx columns**, where each row represented an individual vector. The goal was to calculate the correlation between every pair of vectors satisfying the condition **0 ≤ j ≤ i < ny**, and store the results in a correlation matrix.

In the sequential implementation, the program first computed the mean of each row, followed by calculating the norm of each row. After preprocessing, nested loops were used to compute the correlation between each pair of vectors.

In the parallel implementation, OpenMP was used to parallelize the outer loop responsible for computing pairwise correlations. Since each correlation computation is independent of the others, parallelization was safe and did not result in race conditions. The program accepted matrix dimensions as command-line arguments and dynamically allocated memory for both the input matrix and the result matrix.

Performance was evaluated using the **omp_get_wtime()** function to measure execution time. The results showed that the parallel implementation significantly reduced execution time compared to the sequential version. The observed speedup increased as the number of threads increased. However, the speedup was not perfectly proportional to the number of threads due to factors such as memory bandwidth limitations and thread management overhead.

* * * * *

Conclusion
==========

These experiments helped reinforce important concepts related to modular programming, automated compilation using Makefiles, and performance optimization through parallel programming. The use of OpenMP demonstrated how independent computations can be parallelized to achieve significant performance improvements. Additionally, the Makefile simplified the build process and improved code maintainability. Overall, the experiments provided practical insight into efficient program organization and parallel execution techniques.