# GPU Architectures and Computing: Assignment 2

This directory contains the implementations for the assignment 2. Refer also to the [course page](https://tiss.tuwien.ac.at/course/educationDetails.xhtml?dswid=1722&dsrid=77&semester=2025S&courseNr=182731) and [assignment instructions](docs/assignment2.pdf).


## Compile

We use [CMake](https://cmake.org/) to build our miniprogram.

You can compile this project using the standard cmake routine or using CMake GUI:

```
mkdir build
cd build
cmake ..
make
```

This should find and build the dependencies and create a `A2` binary (see the `build` folder).

## Run

The root directory is where this `README.md` file is located.

### Task 1

See also [CMakeLists](CMakeLists.txt) to enable/disable compilation flags.

From within the root directory directory just issue:

```./build/Release/task1.exe```

If you use [vscode](https://code.visualstudio.com/), you can also run by selecting a launcher (e.g., `Task1ReleaseLaunch`) in the `Run & Debug Tab (Ctrl + Shift + D)` tab. See also [launch.json](.vscode/launch.json). 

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