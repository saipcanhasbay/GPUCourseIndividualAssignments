cmake_minimum_required(VERSION 3.18)
project(A1 LANGUAGES CXX CUDA)

find_package(CUDAToolkit REQUIRED)

add_executable(${PROJECT_NAME})

target_sources(${PROJECT_NAME} PUBLIC src/main.cu)

target_include_directories(${PROJECT_NAME} PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)

# link curand for samples
# target_link_libraries(${PROJECT_NAME} PUBLIC curand)

# Set CUDA architectures
set_property(TARGET ${PROJECT_NAME} PROPERTY CUDA_ARCHITECTURES native)

target_compile_features(${PROJECT_NAME} PUBLIC cxx_std_17 cuda_std_17)