add_executable(bank_conflict_demo
    bank_conflict_demo.cu
)
target_compile_features(bank_conflict_demo
    PUBLIC cxx_std_17 cuda_std_17
)