#include <cuda_runtime.h>
#include <device_launch_parameters.h>

#include <algorithm>
#include <array>
#include <iomanip>
#include <iostream>
#include <iterator>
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

__global__ void correctIncrement(int* counter) { atomicAdd(counter, 1); }

/**
 * @brief Implements Assignment 2.2 Race Conditions and Atomics
 */
void runCorrectIncrement() {
    // initialize the results
    int* resultAtomic;
    checkCuda(cudaMallocManaged(&resultAtomic, sizeof(int)));
    *resultAtomic = 0;

    // run atomic-based approach and provided kernel to sum all the values of
    // the array
    // const size_t threadsPerBlock = 256;
    // const size_t numBlocks = (N + threadsPerBlock - 1) / threadsPerBlock;
    const size_t threadsPerBlock = 1024;
    const size_t numBlocks = 1;
    correctIncrement<<<numBlocks, threadsPerBlock>>>(resultAtomic);
    checkCuda(cudaGetLastError());
    checkCuda(cudaDeviceSynchronize());

    printf("Result atomic: %d\n", *resultAtomic);

    // free up resources
    cudaFree(resultAtomic);
}

__global__ void computeHistogram(int* data, int* histogram, int N, int bins) {
    int i = threadIdx.x + blockDim.x * blockIdx.x;

    // handle block configuration mismatch by operating only on valid index i
    if (i < N) {
        // extract the color value for `i`
        const int colorVal = data[i];

        // increase the bucket for the color value by one
        atomicAdd(&histogram[colorVal], 1);
    }
}

int* initHist(const int maxVal = 256) {
    int* hist;
    const int minVal = 0;
    checkCuda(cudaMallocManaged(&hist, maxVal * sizeof(int)));
    checkCuda(cudaMemset(hist, minVal, maxVal * sizeof(int)));
    return hist;
}

template <std::size_t N>
int* initData(const int (&hostData)[N]) {
    int* data;
    checkCuda(cudaMallocManaged(&data, N * sizeof(int)));

    // copy data from hostData to unified memory
    std::memcpy(data, hostData, N * sizeof(int));
    return data;
}

void printHistogramTwoRows(const int* hist, int bins) {
    std::cout << "[ ";
    for (int i = 0; i < bins; i++) {
        if (hist[i] > 0) {
            std::cout << "(" << i << ": " << hist[i] << ")";
            if (i < bins - 1) std::cout << ", ";
        }
    }
    std::cout << " ]" << std::endl;
}

void computeHistData(int* data, const int dataSize, int* hist,
                     const size_t threadsPerBlock = 256,
                     const int maxVal = 256) {
    const size_t numBlocks = (dataSize + threadsPerBlock - 1) / threadsPerBlock;
    computeHistogram<<<numBlocks, threadsPerBlock>>>(data, hist, dataSize,
                                                     maxVal);
    checkCuda(cudaGetLastError());
    checkCuda(cudaDeviceSynchronize());
    printHistogramTwoRows(hist, maxVal);
}

/**
 * @brief Implements Assignment 2.3 Histogram Computation with Atomics
 */
void runComputeHistogram() {
    const int maxVal = 256;

    // initialize histograms
    int* hist0 = initHist(maxVal);
    int* hist1 = initHist(maxVal);
    int* hist2 = initHist(maxVal);
    int* hist3 = initHist(maxVal);
    int* hist4 = initHist(maxVal);
    int* hist5 = initHist(maxVal);

    // initialize data
    int hostData0[] = {0, 0, 0, 0, 0, 0, 0, 0};
    int* data0 = initData(hostData0);
    int hostData1[] = {0, 1, 2, 3, 4, 5, 6, 7};
    int* data1 = initData(hostData1);
    int hostData2[] = {4, 1, 3, 7, 10, 6, 2, 5};
    int* data2 = initData(hostData2);
    int hostData3[] = {70, 70, 210, 210, 70, 70, 210, 210};
    int* data3 = initData(hostData3);
    int hostData4[] = {70, 71, 10, 11, 70, 10, 71, 71};
    int* data4 = initData(hostData4);
    int hostData5[] = {56, 55, 56, 56, 56, 53, 50, 50};
    int* data5 = initData(hostData5);

    const size_t threadsPerBlock = 256;

    // compute histograms for all available data
    computeHistData(data0, std::size(hostData0), hist0, threadsPerBlock,
                    maxVal);
    computeHistData(data1, std::size(hostData1), hist1, threadsPerBlock,
                    maxVal);
    computeHistData(data2, std::size(hostData2), hist2, threadsPerBlock,
                    maxVal);
    computeHistData(data3, std::size(hostData3), hist3, threadsPerBlock,
                    maxVal);
    computeHistData(data4, std::size(hostData4), hist4, threadsPerBlock,
                    maxVal);
    computeHistData(data5, std::size(hostData5), hist5, threadsPerBlock,
                    maxVal);

    // free up resources
    cudaFree(hist0);
    cudaFree(hist1);
    cudaFree(hist2);
    cudaFree(hist3);
    cudaFree(hist4);
    cudaFree(hist5);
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
        case 2:
            runCorrectIncrement();
            break;
        case 3:
            runComputeHistogram();
            break;
        default:
            std::cerr << "Not implemented yet." << std::endl;
            break;
    }

    return 0;
}
