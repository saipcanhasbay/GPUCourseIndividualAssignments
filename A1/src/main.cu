#include <cuda_runtime.h>
#include <device_launch_parameters.h>

#include <algorithm>
#include <iostream>
#include <random>
#include <stdexcept>
#include <string>

#include "check_cuda.cuh"

/**
 * @brief Atomic-based approach for summing all the elements of an integer
 * array.
 *
 * @param arr An integer array of size N.
 * @param result Sum of all elements in arr.
 * @param N Size of arr.
 */
__global__ void atomicSum(int* arr, int* result, int N) {
    int i = threadIdx.x + blockDim.x * blockIdx.x;
    const int gridStride = gridDim.x * blockDim.x;
    for (; i < N; i += gridStride) {
        atomicAdd(result, arr[i]);
    }
}

/**
 * @brief Non-atomic-based approach to sum all the values in an array. Note that
 * this code is provided by the lecture staff.
 */
__global__ void globalMemoryReduction(int* input, int* output, int size) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;

    // Perform global memory reduction
    for (int stride = 1; stride < size; stride *= 2) {
        if (idx % (2 * stride) == 0 && (idx + stride) < size) {
            input[idx] += input[idx + stride];
        }
        __syncthreads();  // Ensure all updates complete before next iteration
    }

    // Store final result in output array
    if (idx == 0) {
        output[0] = input[0];
    }
}

/**
 * @brief Implements Assignment 2.1 Atomic Addition
 */
void runAtomicSum() {
    const int N = 1 << 10;  // 2**10
    // const int N = 1 << 20;  // 2**10
    const size_t nBytes = N * sizeof(int);

    // initialize array with random numbers
    int* array;
    checkCuda(cudaMallocManaged(&array, nBytes));
    std::mt19937 prng(std::random_device{}());
    std::uniform_int_distribution<int> dist(0, 100);
    std::generate(array, array + N, [&]() { return dist(prng); });

    // initialize the results
    int* resultAtomic;
    checkCuda(cudaMallocManaged(&resultAtomic, sizeof(int)));
    *resultAtomic = 0;

    int* resultRef;
    checkCuda(cudaMallocManaged(&resultRef, sizeof(int)));
    *resultRef = 0;

    // run atomic-based approach and provided kernel to sum all the values of
    // the array
    // const size_t threadsPerBlock = 256;
    // const size_t numBlocks = (N + threadsPerBlock - 1) / threadsPerBlock;
    const size_t threadsPerBlock = 1024;
    const size_t numBlocks = 1;
    atomicSum<<<numBlocks, threadsPerBlock>>>(array, resultAtomic, N);
    checkCuda(cudaGetLastError());
    checkCuda(cudaDeviceSynchronize());

    globalMemoryReduction<<<numBlocks, threadsPerBlock>>>(array, resultRef, N);
    checkCuda(cudaGetLastError());
    checkCuda(cudaDeviceSynchronize());

    printf("Result reference: %d\n", *resultRef);
    printf("Result atomic: %d\n", *resultAtomic);

    // free up resources
    cudaFree(array);
    cudaFree(resultAtomic);
    cudaFree(resultRef);
}

void printUsageInfo() {
    printf(
        "Expected one argument signifiying which subtask to run (e.g., "
        "`A1.exe 1`, where 1 refers to the task `1. Atomic Addition`, 2 "
        "refers to `2. Race Conditions and Atomics` and 3 refers to `3. "
        "Histogram Computation with Atomics`.)\n");
}

int main(int argc, char const* argv[]) {
    // check provided arguments and print usage information if necessary
    if (argc != 2) {
        printUsageInfo();
        return 0;
    }

    const std::string arg = argv[1];
    int taskNum = -1;
    try {
        std::size_t pos;
        taskNum = std::stoi(arg, &pos);
        if (pos < arg.size()) {
            std::cerr << "Trailing characters after number: " << arg << '\n';
        }
    } catch (std::invalid_argument const& ex) {
        std::cerr << "Invalid number: " << arg << '\n';
        printUsageInfo();
        return 0;
    } catch (std::out_of_range const& ex) {
        std::cerr << "Number out of range: " << arg << '\n';
        printUsageInfo();
        return 0;
    }
    if (taskNum <= 0 || taskNum > 3) {
        printUsageInfo();
        return 0;
    }

    // run the requested task
    switch (taskNum) {
        case 1:
            runAtomicSum();
            break;
        default:
            std::cerr << "Not implemented yet." << std::endl;
            break;
    }

    return 0;
}
