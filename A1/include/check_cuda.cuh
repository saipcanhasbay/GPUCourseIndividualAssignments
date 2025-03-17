#pragma once

#include <cuda_runtime.h>
#include <stdio.h>
#include <stdlib.h>

inline void checkCuda(cudaError_t error) {
    if (error != cudaSuccess) {
        fprintf(stderr, "Error: %s:%d, ", __FILE__, __LINE__);
        fprintf(stderr, "code: %d, reasons: %s\n", error,
                cudaGetErrorString(error));
        exit(1);
    }
}