#include <cuda_runtime.h>
#include <stdio.h>

/**
 * @brief Applies strided access. Loads with stride and stores to output.
 */
__global__ void accessPattern(float* input, float* output, int stride) {
    int tid = threadIdx.x + blockIdx.x * blockDim.x;
    output[tid] = input[tid * stride];
}

int main() {
    // initialize total number of elements, stride factor and total mem size
    const int N = 1024;
    const int stride = 0;
    size_t size = N * sizeof(float);

    // allocate host memory
    float* h_input = (float*)malloc(size);
    float* h_output = (float*)malloc(size);

    // initialize host input array
    for (int i = 0; i < N; ++i) {
        h_input[i] = static_cast<float>(i);
    }

    // allocate device memory
    float *d_input, *d_output;
    cudaMalloc(&d_input, size);
    cudaMalloc(&d_output, size);

    // copy host input to device
    cudaMemcpy(d_input, h_input, size, cudaMemcpyHostToDevice);

    // set threads per block and number of blocks
    dim3 threadsPerBlock(256);
    dim3 numBlocks(N / threadsPerBlock.x);

    // launch the kernel
    accessPattern<<<numBlocks, threadsPerBlock>>>(d_input, d_output, stride);

    // copy output back to the host
    cudaMemcpy(h_output, d_output, size, cudaMemcpyDeviceToHost);

    // cleanup
    cudaFree(d_input);
    cudaFree(d_output);
    free(h_input);
    free(h_output);

    return 0;
}
