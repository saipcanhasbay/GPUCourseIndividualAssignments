/* *******************************************************************
 * bank_conflict_demo .cu
 *
 * Two kernels :
 * 1. conflicted (): intentionally causes shared - memory bank conflicts .
 * 2. padded () : uses one float of padding per warp row to remove
them .
 *
 * Build :
 * nvcc -O3 bank_conflict_demo .cu -o bank_conflict_demo
 *
 * Run examples :
 * ./ bank_conflict_demo 1 // stride 1 (no conflicts , baseline )
 * ./ bank_conflict_demo 8 // stride 8 ( heavy conflicts )
 * ./ bank_conflict_demo 16 // stride 16 (worst - case conflicts )
 ****************************************************************** */
#include <cuda_runtime.h>
#include <stdio.h>
#include <stdlib.h>

const int N = 1 << 25;          // 32 Mi elements
const int TPB = 256;            // threads per block
const int SHARED_ELEMS = 1024;  // 4 KB tile (1024 4 B)

/* Kernel 1 intentionally conflicted */
__global__ void conflicted(const float *__restrict__ d_in,
                           float *__restrict__ d_out, int stride) {
    __shared__ float tile[SHARED_ELEMS];  // 32 banks 32 rows

    int tid = threadIdx.x + blockDim.x * blockIdx.x;
    int lane = threadIdx.x;  // 0 255 within block

    // Coalesced global shared load (no conflicts here )
    if (lane < SHARED_ELEMS) tile[lane] = d_in[lane];
    __syncthreads();

    // Each thread reads with the given stride may conflict !
    float val = tile[(lane * stride) & (SHARED_ELEMS - 1)];
    d_out[tid] = val;  // dummy sink
}

/* Kernel 2 padded to break conflicts */
__global__ void padded(const float *__restrict__ d_in,
                       float *__restrict__ d_out, int stride) {
    // +32 floats = +128 B, so each warp row starts at a new bank
    __shared__ float tile[SHARED_ELEMS + 32];

    int tid = threadIdx.x + blockDim.x * blockIdx.x;
    int lane = threadIdx.x;

    // Shift each row by ( lane >> 5) = warp_row index (0 7 )
    if (lane < SHARED_ELEMS) tile[lane + (lane >> 5)] = d_in[lane];
    __syncthreads();

    float val = tile[(lane * stride) + (lane >> 5)];
    d_out[tid] = val;
}

/* Kernel 3 padded2, two warps per unique bank-offset */
__global__ void padded2(const float *__restrict__ d_in,
                       float *__restrict__ d_out, int stride) {
    // +64 floats = +256 B, so each warp row (32 threads) is shifted by 2
    // floats, ensuring two warps touching the same 32-element row still start
    // on fresh banks
    __shared__ float tile[SHARED_ELEMS + 64];

    int tid = threadIdx.x + blockDim.x * blockIdx.x;
    int lane = threadIdx.x;
    int warpRow = lane >> 5; // 0, 1, 2, ... per warp of 32 threads
    int padding = warpRow * 2; // 0, 2, 4, ... instead

    if (lane < SHARED_ELEMS) {
        tile[lane + padding] = d_in[lane];
    }
    __syncthreads();

    // first wrap the stride index back into [0,SHARED_ELEMS)
    int base = (lane * stride) & (SHARED_ELEMS - 1);
    float val = tile[base + padding];
    d_out[tid] = val;
}

/* Timing helper */
template <typename Kernel>
void timeKernel(Kernel k, const char *label, float *d_out, const float *d_in,
                int stride) {
    dim3 blocks((N + TPB - 1) / TPB);

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);
    k<<<blocks, TPB>>>(d_in, d_out, stride);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    float ms = 0.f;
    cudaEventElapsedTime(&ms, start, stop);
    printf("%-10s | stride %-2d| %6.2fms\n", label, stride, ms);

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
}

int main(int argc, char **argv) {
    int stride = (argc > 1) ? atoi(argv[1]) : 8;  // default stride 8

    /* Host buffers */
    float *h_in = (float *)malloc(N * sizeof(float));
    float *h_out = (float *)malloc(N * sizeof(float));
    for (int i = 0; i < N; ++i) h_in[i] = static_cast<float>(i);

    /* Device buffers */
    float *d_in, *d_out;
    cudaMalloc(&d_in, N * sizeof(float));
    cudaMalloc(&d_out, N * sizeof(float));
    cudaMemcpy(d_in, h_in, N * sizeof(float), cudaMemcpyHostToDevice);

    /* Warm -up launch to remove first - kernel overhead */
    conflicted<<<1, 1>>>(d_in, d_out, stride);
    cudaDeviceSynchronize();

    /* Timed runs */
    timeKernel(conflicted, " conflicted ", d_out, d_in, stride);
    timeKernel(padded, " padded ", d_out, d_in, stride);
    timeKernel(padded2, " padded2 ", d_out, d_in, stride);

    /* Cleanup */
    cudaFree(d_in);
    cudaFree(d_out);
    free(h_in);
    free(h_out);
    return 0;
}