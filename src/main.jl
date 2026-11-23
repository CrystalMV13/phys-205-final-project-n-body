using Unitful
using UnitfulAstro
using DifferentialEquations
using OrdinaryDiffEqLowOrderRK
using OrdinaryDiffEqSymplecticRK
using LinearAlgebra
using YAML
using Match
using CSV
import Configurations

const GRAVITATIONAL_CONSTANT = 6.67430e-11u"m^3/(kg * s^2)"

const CONFIG_FP = ARGS[1]
const CONFIG = YAML.load_file(CONFIG_FP)

const OUTPUT_FP = joinpath(dirname(CONFIG_FP), "simulation.csv")

const TIMESPAN = uparse(CONFIG["timespan"])
const TIMESTEP = CONFIG["timestep"] === nothing ? nothing : uparse(CONFIG["timestep"])

"""
    read_initial_positions(bodies)

Read the initial positions of a list of moving bodies, as is specified in the config YAML schema.
Errors if the initial positions are not `uparse`-able as distances.
"""
function read_initial_positions(bodies)
    initial_positions = [uparse.(body["initial_position"], unit_context=[Unitful, UnitfulAstro]) for body in bodies]
    return stack(initial_positions, dims=1) .|> u"AU" # check type implicitly
end

"""
    read_initial_velocities(bodies)

Read the initial velocities of a list of moving bodies, as is specified in the config YAML schema.
Errors if the initial positions are not `uparse`-able as velocities.
"""
function read_initial_velocities(bodies)
    initial_velocities = [uparse.(body["initial_velocity"], unit_context=[Unitful, UnitfulAstro]) for body in bodies]
    return stack(initial_velocities, dims=1) .|> u"m/s" # check type implicitly
end

"""
    read_solver(solver::String)

Interpret the correct solver algorithm from the string given in the YAML config.
"""
function read_solver(solver::String)
    @match solver begin
        "Euler" => Euler()
        "SymplecticEuler" => SymplecticEuler()
        _ => nothing
    end
end

MASSES = [uparse(body["mass"], unit_context=[Unitful, UnitfulAstro]) for body in CONFIG["bodies"]]

INITIAL_POSITIONS = read_initial_positions(CONFIG["bodies"])
INITIAL_VELOCITIES = read_initial_velocities(CONFIG["bodies"])

"""
    calculate_gravitational_acceleration(gravitator_position, gravitator_mass, gravitatee_position)

Calculate the gravitational acceleration on the gravitatee from the gravitator.
"""
function calculate_gravitational_acceleration(gravitator_position, gravitator_mass, gravitatee_position)
    distance_vector = gravitator_position - gravitatee_position
    distance = norm(distance_vector)
    return distance_vector * (GRAVITATIONAL_CONSTANT * gravitator_mass) / distance^3
end

"""
    n_body_acceleration(dv, v, u, p, t)

Acceleration function for the n-body dynamical ODE, to be used in an ODEDynamicalProblem.
"""
function n_body_acceleration(dv, v, u, p, t)
    num_objects = size(u, 1)
    for gravitatee_index in 1:num_objects
        gravitatee_position = u[gravitatee_index, :]

        acceleration = 0.0u"m/s^2" * zeros(gravitatee_position.size)
        for gravitator_index in 1:num_objects
            gravitator_is_gravitatee = gravitator_index == gravitatee_index
            if gravitator_is_gravitatee
                continue
            end

            gravitator_position = u[gravitator_index, :]
            gravitator_mass = MASSES[gravitator_index]

            acceleration += calculate_gravitational_acceleration(gravitator_position, gravitator_mass, gravitatee_position)
        end

        dv[gravitatee_index, :] = acceleration
    end
end

"""
    n_body_velocity(du, v, u, p, t)

Velocity function for the n-body dynamical ODE, to be used in an ODEDynamicalProblem.
"""
function n_body_velocity(du, v, u, p, t)
    du .= v
end

n_body_problem = DynamicalODEProblem(n_body_acceleration, n_body_velocity, INITIAL_VELOCITIES, INITIAL_POSITIONS, (0.0u"s", TIMESPAN))
solution = solve(n_body_problem, read_solver(CONFIG["solver"]), dt=TIMESTEP)

time = solution.t

# These have shape (nth body, x-y-z coordinate, time_index)
velocities = cat([solution[:, t_index].x[1] for t_index in 1:length(solution.t)]..., dims=3)
positions = cat([solution[:, t_index].x[2] for t_index in 1:length(solution.t)]..., dims=3)

# Collect and write data. We convert to standard units, then strip them.
data = Dict("time" => time .|> u"s" .|> ustrip)
for coordinate_index in 1:positions.size[2]
    for body_index in 1:positions.size[1]
        body = CONFIG["bodies"][body_index]
        data["$(body["name"])_position_$(coordinate_index)"] = positions[body_index, coordinate_index, :] .|> u"AU" .|> ustrip
        data["$(body["name"])_velocity_$(coordinate_index)"] = velocities[body_index, coordinate_index, :] .|> u"m/s" .|> ustrip
    end
end

CSV.write(OUTPUT_FP, data)