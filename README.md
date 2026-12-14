# PHYS 205 Final Project: N-Body Simulation

By Crystal McArdle-Ventura'27.

This simple project computes an $n$ body simulation of (presumably) celestial bodies over a given timespan from given initial conditions. The code for simulations are given in the `src` directory.

# How to run
## Running a simulation

The `src/simulate.jl` script takes in a single type of argument: the path to a YAML file specifying a simulation configuration. Multiple filepaths can be given to run multiple simulations in succession. Note that Julia uses JIT compilation, so, at least in the way the code is setup now, there is some amount of time associated with compiling the code before it is actually run. So, running `simulate.jl` once with multiple configurations is faster than running multiple `simulate.jl` commands.

Specifically, the syntax is:
```bash
$ julia --project src/simulate.jl [CONFIG_FILEPATHS]
```

For each configuration filepath, the simulation is saved as a CSV file sibling to the given configuration file. For example, if the configuration path is given as `simulations/solar-system/config.yaml`, the simulation data will be saved into CSVs under the directory `simulations/solar-system/simulation`. As such, it is recommended to keep configuration files in their own directories. The CSVs save unitless quantities, so times are converted to seconds, positions to astronomical units, and velocities to kilometers per second.

The specification that a configuration file should follow is given in `config.schema.yaml`. Please see this or the `examples` folder for help on how to configure a system. It is recommended to add the following line to the top of each configuration:
```yaml
# $schema: path/to/repo/root/config.schema.yaml
```
One can also give units in the form of `<number>[e<exponent>](<unit>)`. The units available are those in the [Unitful.jl](https://juliaphysics.github.io/Unitful.jl/stable/defaultunits/) and [UnitfulAstro.jl](https://juliaastro.org/UnitfulAstro.jl/stable/) packages. Note that giving incorrect units is not explicitly checked, but will error (e.g. giving `1(m/s)` as an `initial_position` will likely throw a hard-to-interpret error, as helper functions require positions to have length units).

Be careful also not to give two objects with the same `initial_position`. Doing so will result in a long, hard-to-read error, because there Newtonian gravity tends to infinity.

All in all, once `simulate.jl` is run, a directory will look like this (note all `.csv` files are headerless):
```
├── config.yaml
└── simulation
    ├── time.csv  # contains one column of times in seconds
    └── {body_name}  # one for each body in config.yaml
        ├── position.csv  # in AU
        └── velocity.csv  # in km/s
```
Both `position.csv` and `velocity.csv` have one column for each coordinate and one row for each timestep. Each `position.csv` and `velocity.csv` will have the same number of rows as `time.csv`. After running `plot.jl`, plots will be generated as sister files to `config.yaml`. See the `examples` directory for examples.

### Presentation

A presentation about the code, presented in PHYS 205, is under the `presentation/` directory. To look at the interactive version, please download [slidev](https://sli.dev), `cd` into the `presentation/` directory, and run:
```bash
$ slidev
```

It will host a page locally on your computer. A non-interactive version is at slides.pdf.