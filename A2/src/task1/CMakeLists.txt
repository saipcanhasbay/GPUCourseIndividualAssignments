add_executable(Task1
  task1.cu
)

# target_link_libraries(Task1 PUBLIC curand)

# per‐target compile flags, features, etc.
target_compile_features(Task1 PUBLIC cxx_std_17 cuda_std_17)

# # enable for Task 1, Question 3
# set_target_properties(Task1 PROPERTIES
#   CUDA_PTXAS_FLAGS "-dlcm=cg"
# )
# or
target_compile_options(Task1
  PRIVATE
    $<$<COMPILE_LANGUAGE:CUDA>:-Xptxas;-dlcm=cg>
)
# enable for Task 1, Question 4
# set_target_properties(Task1 PROPERTIES
#   CUDA_PTXAS_FLAGS "-dlcm=ca"
# )
# or
# target_compile_options(Task1
#   PRIVATE
#     $<$<COMPILE_LANGUAGE:CUDA>:-Xptxas;-dlcm=ca>
# )