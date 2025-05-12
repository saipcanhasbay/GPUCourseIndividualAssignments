#include <cuda_runtime.h>
#include <stdio.h>

// commented out as it overrides the flag
// # define USE_SOA 1 // flip 0 or 1 for AoS vs SoA 
const int N = 1 << 20;  // 1 Mi elements
const int TPB = 256;    // threads -per - block

#if USE_SOA
// ---------------- Structure -of - Arrays ----------------
struct VecSoA {
    float *x, *y, *z;
};
__device__ __host__ float3 loadVec(const VecSoA v, int i) {
    return make_float3(v.x[i], v.y[i], v.z[i]);
}
#else
// ---------------- Array -of - Structures ----------------
struct VecAoS {
    float x, y, z;
};
__device__ __host__ float3 loadVec(const VecAoS *v, int i) {
    float3 out = {v[i].x, v[i].y, v[i].z};
    return out;
}
#endif
// ---------------- Kernel : element - wise scale ----------------
template <typename Vec>
__global__ void scaleKernel(Vec vec, float factor) {
    int tid = threadIdx.x + blockIdx.x * blockDim.x;
    if (tid >= N) return;
    float3 val = loadVec(vec, tid);  // global LOAD we will study
    val.x *= factor;
    val.y *= factor;
    val.z *= factor;
    // write back in the same pattern ( left as extension task )
}
int main() {
// ---------- host allocations ----------
#if USE_SOA
    VecSoA h, d;
    cudaMallocHost(&h.x, N * sizeof(float));
    cudaMallocHost(&h.y, N * sizeof(float));
    cudaMallocHost(&h.z, N * sizeof(float));
    for (int i = 0; i < N; ++i) {
        h.x[i] = h.y[i] = h.z[i] = 1.0f;
    }
    cudaMalloc(&d.x, N * sizeof(float));
    cudaMalloc(&d.y, N * sizeof(float));
    cudaMalloc(&d.z, N * sizeof(float));
    cudaMemcpy(d.x, h.x, N * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(d.y, h.y, N * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(d.z, h.z, N * sizeof(float), cudaMemcpyHostToDevice);

    scaleKernel<<<(N + TPB - 1) / TPB, TPB>>>(d, 2.0f);

#else
    VecAoS *h, *d;
    cudaMallocHost(&h, N * sizeof(VecAoS));
    for (int i = 0; i < N; ++i) {
        h[i].x = h[i].y = h[i].z = 1.0f;
    }

    cudaMalloc(&d, N * sizeof(VecAoS));
    cudaMemcpy(d, h, N * sizeof(VecAoS), cudaMemcpyHostToDevice);

    scaleKernel<<<(N + TPB - 1) / TPB, TPB>>>(d, 2.0f);
#endif
    cudaDeviceSynchronize();
}