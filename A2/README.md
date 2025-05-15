# GPU Architectures and Computing: Assignment 2

This directory contains the implementations for the assignment 2. Refer also to the [course page](https://tiss.tuwien.ac.at/course/educationDetails.xhtml?dswid=1722&dsrid=77&semester=2025S&courseNr=182731) and [assignment instructions](docs/assignment2.pdf).


## Compile

We use [CMake](https://cmake.org/) to build.

You can compile this project using the standard cmake routine or using CMake GUI:

```
mkdir build
cd build
cmake ..
```

Then from the root folder

```
cmake -B build
cmake --build build
```

This should find and build the dependencies and create the binaries under `build/src/` (e.g., `build/src/task1/Debug/Task1.exe` or `build/src/task2/Debug/aos.exe`)

Depending on your cuda architecture, you may need to adjust `set(CMAKE_CUDA_ARCHITECTURES native)` in the `CMakeLists.txt` file. For example, we locally used `set(CMAKE_CUDA_ARCHITECTURES native)`, but university server required `set(CMAKE_CUDA_ARCHITECTURES 75)`.

## Run

The root directory is where this `README.md` file is located.

### Task 1

See also [CMakeLists](src/task1/CMakeLists.txt) to enable/disable compilation flags.

From within the root directory just issue:

```./build/src/task1/Debug/Task1.exe```

### Task 2

From within the root directory just issue:

```./build/src/task2/Debug/aos.exe```

where `-DUSE_SOA=0`.

Alternatively, run

```./build/src/task2/Debug/soa.exe```

where `-DUSE_SOA=1`.

If you use [vscode](https://code.visualstudio.com/), you can also run by selecting a launcher (e.g., `SOAReleaseLaunch`) in the `Run & Debug Tab (Ctrl + Shift + D)` tab. See also [launch.json](.vscode/launch.json).

### Task 3

From within the root directory just issue:

```./build/src/task3/Release/pageable.exe```

where `-DUSE_PINNED=0`.

Alternatively, run

```./build/src/task3/Release/pinned.exe```

where `-DUSE_PINNED=1`.

If you use [vscode](https://code.visualstudio.com/), you can also run by selecting a launcher (e.g., `PageableReleaseLaunch`) in the `Run & Debug Tab (Ctrl + Shift + D)` tab. See also [launch.json](.vscode/launch.json).

### Task 4

From within the root directory just issue:

```./build/src/task4/Release/bank_conflict_demo.exe```

If you use [vscode](https://code.visualstudio.com/), you can also run by selecting a launcher (e.g., `BankConflictReleaseLaunch`) in the `Run & Debug Tab (Ctrl + Shift + D)` tab. See also [launch.json](.vscode/launch.json).


## Anaconda Instructions

We use [Conda](https://docs.conda.io/projects/conda/en/latest/index.html) for the Python part of this assignment. Conda provides package, dependency, and environment management for any language. 

### Create Environment
```
conda env create -f venv.yml
```

### Activate Environment
```
conda activate ./venv
```

## Useful commands

ncu --devices 0 `
    --metrics 'l1tex__data_pipe_lsu_wavefronts_mem_shared_op_ld.sum,l1tex__data_pipe_lsu_wavefronts_mem_shared_op_ld.sum.per_second,smsp__sass_average_data_bytes_per_wavefront_mem_shared.pct' `
    .\build\src\task4\Release\bank_conflict_demo.exe

^(?:l1tex__data_pipe_lsu_wavefronts_mem_shared_op_ld.sum|l1tex__data_pipe_lsu_wavefronts_mem_shared_op_ld.sum.per_second|smsp__sass_average_data_bytes_per_wavefront_mem_shared.pct)

