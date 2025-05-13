#include <cuda_runtime.h>
#include <stdio.h>

// 0 = pageable host memory , 1 = pinned (page - locked ) host memory
#ifndef USE_PINNED
#define USE_PINNED 1
#endif

const size_t N = 1 << 27;  // 128 Mi elements around 512 MB ( float )
const int TPB = 256;       // threads per block
const float SCALE = 2.0f;  // y = SCALE * x

__global__ void saxpy(float *d_y, const float *d_x, float a, size_t n) {
    size_t tid = threadIdx.x + blockIdx.x * blockDim.x;
    if (tid < n) d_y[tid] = a * d_x[tid];
}

int main() {
    // 1. Allocate host memory
    float *h_x, *h_y;
#if USE_PINNED
    cudaHostAlloc(&h_x, N * sizeof(float), cudaHostAllocDefault);
    cudaHostAlloc(&h_y, N * sizeof(float), cudaHostAllocDefault);
#else
    h_x = (float *)malloc(N * sizeof(float));
    h_y = (float *)malloc(N * sizeof(float));
#endif

    for (size_t i = 0; i < N; ++i) h_x[i] = static_cast<float>(i);

    // 2. Allocate device memory
    float *d_x, *d_y;
    cudaMalloc(&d_x, N * sizeof(float));
    cudaMalloc(&d_y, N * sizeof(float));

    // 3. Create a stream for overlap
    cudaStream_t stream;
    cudaStreamCreate(&stream);

    // 4. Events for timing
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    // 5. Host --> Device copy ( async )
    cudaEventRecord(start);
    cudaMemcpyAsync(d_x, h_x, N * sizeof(float), cudaMemcpyHostToDevice,
                    stream);

    // 6. Launch kernel in the same stream
    dim3 blocks((N + TPB - 1) / TPB);
    saxpy<<<blocks, TPB, 0, stream>>>(d_y, d_x, SCALE, N);

    // 7. Device --> Host copy ( async )
    cudaMemcpyAsync(h_y, d_y, N * sizeof(float), cudaMemcpyDeviceToHost,
                    stream);

    cudaEventRecord(stop, stream);
    cudaEventSynchronize(stop);

    float ms = 0.f;
    cudaEventElapsedTime(&ms, start, stop);
    printf(" Total elapsed time (%s memory ): %.2f ms\n",
           USE_PINNED ? " pinned " : " pageable ", ms);

    // 8. Cleanup
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaStreamDestroy(stream);
    cudaFree(d_x);
    cudaFree(d_y);
#if USE_PINNED
    cudaFreeHost(h_x);
    cudaFreeHost(h_y);
#else
    free(h_x);
    free(h_y);
#endif
    return 0;
}