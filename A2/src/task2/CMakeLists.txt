# Build AoS version
add_executable(aos
    vec_ops.cu
)
target_compile_definitions(aos
    PRIVATE USE_SOA=0
)
# only pass -lineinfo to nvcc
target_compile_options(aos
    PRIVATE $<$<COMPILE_LANGUAGE:CUDA>:-lineinfo>
)
target_compile_features(aos
    PUBLIC cxx_std_17 cuda_std_17
)
target_link_libraries(aos
    PRIVATE CUDA::cudart
)


# Build SoA version
add_executable(soa
    vec_ops.cu
)
target_compile_definitions(soa
    PRIVATE USE_SOA=1
)
target_compile_options(soa
    PRIVATE $<$<COMPILE_LANGUAGE:CUDA>:-lineinfo>
)
target_compile_features(soa
    PUBLIC cxx_std_17 cuda_std_17
)
target_link_libraries(soa
    PRIVATE CUDA::cudart
)
