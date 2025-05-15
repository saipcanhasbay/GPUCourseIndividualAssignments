cmake_minimum_required(VERSION 3.18)
project(GPUAssignment2 LANGUAGES CXX CUDA)

# find CUDA once for everyone
find_package(CUDAToolkit REQUIRED)

# global settings
set(CMAKE_CXX_STANDARD    17)
set(CMAKE_CUDA_STANDARD   17)
set(CMAKE_CUDA_ARCHITECTURES native)

# where headers live
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/include)

# pull in each executable
add_subdirectory(src/task1)
add_subdirectory(src/task2)
add_subdirectory(src/task3)
add_subdirectory(src/task4)