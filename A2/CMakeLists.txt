cmake_minimum_required(VERSION 3.18)
project(Task1 LANGUAGES CXX CUDA)

find_package(CUDAToolkit REQUIRED)

add_executable(${PROJECT_NAME})

target_sources(${PROJECT_NAME} PUBLIC src/task1.cu)

target_include_directories(${PROJECT_NAME} PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)

# link curand for samples
# target_link_libraries(${PROJECT_NAME} PUBLIC curand)

# Set CUDA architectures
set_property(TARGET ${PROJECT_NAME} PROPERTY CUDA_ARCHITECTURES native)

# # enable for Task 1, Question 3
# set_target_properties(${PROJECT_NAME} PROPERTIES
#   CUDA_PTXAS_FLAGS "-dlcm=cg"
# )
# or
target_compile_options(${PROJECT_NAME}
  PRIVATE
    $<$<COMPILE_LANGUAGE:CUDA>:-Xptxas;-dlcm=cg>
)
# enable for Task 1, Question 4
# set_target_properties(${PROJECT_NAME} PROPERTIES
#   CUDA_PTXAS_FLAGS "-dlcm=ca"
# )
# or
# target_compile_options(${PROJECT_NAME}
#   PRIVATE
#     $<$<COMPILE_LANGUAGE:CUDA>:-Xptxas;-dlcm=ca>
# )

target_compile_features(${PROJECT_NAME} PUBLIC cxx_std_17 cuda_std_17)