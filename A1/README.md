# GPU Architectures and Computing: Assignment 1

This directory contains the implementations for the assignment 1. Refer also to the [course page](https://tiss.tuwien.ac.at/course/educationDetails.xhtml?dswid=1722&dsrid=77&semester=2025S&courseNr=182731) and [assignment instructions](docs/assignment1.pdf).


## Compile

We use [CMake](https://cmake.org/) to build our miniprogram.

You can compile this project using the standard cmake routine or using CMake GUI:

```
mkdir build
cd build
cmake ..
make
```

This should find and build the dependencies and create a `A1` binary (see the `build` folder).

## Run

The root directory is where this `README.md` file is located.

From within the root directory directory just issue:

```./build/Release/A1.exe 1```

where 
- 1 refers to the task `1. Atomic Addition`,
- 2 refers to `2. Race Conditions and Atomics`, and
- 3 refers to `3. Histogram Computation with Atomics`.


If you use [vscode](https://code.visualstudio.com/), you can also run by selecting a launcher in the `Run & Debug Tab (Ctrl + Shift + D)` tab. See also [launch.json](.vscode/launch.json). 

### Visualization of Thread Divergence

This task expected to be completed using Python. Please refer to [visualize_thread_divergence.ipynb](src/visualize_thread_divergence.ipynb) in the `src` directory.

To run the python code, please refer to [Anaconda Instruction](#anaconda-instructions) to create a virtual environment first. After selecting the virtual environment in the [Jupyter Notebook](src/visualize_thread_divergence.ipynb), you can run the code.

## Anaconda Instructions

We use [Conda](https://docs.conda.io/projects/conda/en/latest/index.html) for the Python part of this assignment (see Assignment 1, `3 Understanding Thread Divergence: Visualization of Thread Divergence`). Conda provides package, dependency, and environment management for any language. 

### Create Environment
```
conda env create -f venv.yml
```

### Activate Environment
```
conda activate ./venv
```