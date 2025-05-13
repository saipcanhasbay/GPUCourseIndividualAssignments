# Build pageable version
add_executable(pageable
    pinned_benchmark.cu
)
target_compile_definitions(pageable
    PRIVATE USE_PINNED=0
)
target_compile_features(pageable
    PUBLIC cxx_std_17 cuda_std_17
)

# Build pinned version
add_executable(pinned
    pinned_benchmark.cu
)
target_compile_definitions(pinned
    PRIVATE USE_PINNED=1
)
target_compile_features(pinned
    PUBLIC cxx_std_17 cuda_std_17
)