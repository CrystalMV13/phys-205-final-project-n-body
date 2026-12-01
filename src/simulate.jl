module Simulate
export simulate

using Unitful
using UnitfulAstro
using LinearAlgebra
using OrdinaryDiffEq
using OrdinaryDiffEqLowOrderRK # has Euler
using OrdinaryDiffEqSymplecticRK # for dynamical symplectic integrators
using YAML
using Match
using DelimitedFiles


const CONFIG_FPS = ARGS

struct NBodyParameters
    masses::Vector{Unitful.Mass}
end


"""
    read_initial_positions(bodies)

Read the initial positions of a list of moving bodies, as is specified in the config YAML schema.
Errors if the initial positions are not `uparse`-able as distances.
"""
function read_initial_positions(bodies)
    initial_positions = [uparse.(body["initial_position"], unit_context=[Unitful, UnitfulAstro]) for body in bodies]

    # Need to convert to Float; Julia might read config as fraction if decimal not given explicitly in config.
    # This would be a problem for typing
    return stack(initial_positions, dims=1) .|> Float32 .|> u"AU" 
end

"""
    read_initial_velocities(bodies)

Read the initial velocities of a list of moving bodies, as is specified in the config YAML schema.
Errors if the initial positions are not `uparse`-able as velocities.
"""
function read_initial_velocities(bodies)
    initial_velocities = [uparse.(body["initial_velocity"], unit_context=[Unitful, UnitfulAstro]) for body in bodies]

    # Need to convert to Float; Julia might read config as fraction if decimal not given explicitly in config.
    # This would be a problem for typing
    return stack(initial_velocities, dims=1) .|> Float32 .|> u"m/s"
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

"""
    update_gravitational_acceleration(acceleration::Vector{<:Unitful.Acceleration{<:Real}}, gravitator_position::Vector{<:Unitful.Length{<:Real}}, gravitator_mass::Unitful.Mass{<:Real}, gravitatee_position::Vector{<:Unitful.Length{<:Real}})

Update the gravitational acceleration on the gravitatee from the gravitator.
Calculated in-place to save memory.
Uses the gravitational constant given in Unitful.jl, equal to 6.67430 x 10^(-11) m^3 / (kg s^2).
"""
function update_gravitational_acceleration(acceleration::AbstractArray{<:Unitful.Acceleration{<:Real}, 1}, gravitator_position::AbstractArray{<:Unitful.Length{<:Real}, 1}, gravitator_mass::Unitful.Mass{<:Real}, gravitatee_position::AbstractArray{<:Unitful.Length{<:Real}, 1})
    distance_vector = gravitator_position - gravitatee_position
    distance = norm(distance_vector)
    acceleration .+= distance_vector * (Unitful.G * gravitator_mass) / distance^3
end

"""
    n_body_acceleration(dv, v, u, p, t)

Acceleration function for the n-body dynamical ODE, to be used in an ODEDynamicalProblem.
"""
function n_body_acceleration(dv, v, u, p::NBodyParameters, t)
    num_objects = size(u, 1)
    for gravitatee_index in 1:num_objects
        gravitatee_position = @view u[gravitatee_index, :]

        acceleration = @view dv[gravitatee_index, :]
        acceleration .= 0.0u"m/s^2"
        for gravitator_index in 1:num_objects
            gravitator_is_gravitatee = gravitator_index == gravitatee_index
            if gravitator_is_gravitatee
                continue
            end

            gravitator_position = @view u[gravitator_index, :]
            gravitator_mass = p.masses[gravitator_index]

            update_gravitational_acceleration(acceleration, gravitator_position, gravitator_mass, gravitatee_position)
        end
    end
end

"""
    n_body_velocity(du, v, u, p, t)

Velocity function for the n-body dynamical ODE, to be used in an ODEDynamicalProblem.
"""
function n_body_velocity(du, v, u, p::NBodyParameters, t)
    du .= v
end

"""
    solve_n_body_problem(config::Dict)

Solve the n body problem, given a configuration as defined in the YAML schema,
for a given timespan and initial conditions.

Return a tuple of the time, velocities, and positions. Time is a vector, containing
the time since the beginning of the simulation at each timestep. Velocities and
positions each have shape (body, spatial coordinate, time).
"""
function solve_n_body_problem(config::Dict)
    timespan = uparse(config["timespan"])
    timestep = config["timestep"] === nothing ? nothing : uparse(config["timestep"])

    masses = [uparse(body["mass"], unit_context=[Unitful, UnitfulAstro]) for body in config["bodies"]]

    initial_positions = read_initial_positions(config["bodies"])
    initial_velocities = read_initial_velocities(config["bodies"])

    n_body_problem = DynamicalODEProblem(n_body_acceleration, n_body_velocity, initial_velocities, initial_positions, (0.0u"s", timespan), NBodyParameters(masses))
    solution = solve(n_body_problem, read_solver(config["solver"]), dt=timestep)

    time = solution.t
    velocities = cat([solution[:, t_index].x[1] for t_index in 1:length(solution.t)]..., dims=3)
    positions = cat([solution[:, t_index].x[2] for t_index in 1:length(solution.t)]..., dims=3)

    return time, positions, velocities
end

"""
    write_simulation(output_dir::String, time::Vector{Unitful.Time}, positions::Array{Unitful.Length}, velocities::Array{Unitful.Velocity}, body_names::Vector{String})

Write the simulation to a CSV file at the given filepath. The CSV will contain
a column "time" for each timestep, and "(body_name)_(position|velocity)_(coordinate index)".
So the column for Earth's y velocity will be "Earth_velocity_2".
"""
function write_simulation(output_dir::String, time::AbstractArray{<:Unitful.Time{<:Real}, 1}, positions::AbstractArray{<:Unitful.Length{<:Real}, 3}, velocities::AbstractArray{<:Unitful.Velocity{<:Real}, 3}, body_names::Vector{String})
    # Helper function to write csv, since default delimiter is tab
    writecsv(filepath, array) = writedlm(filepath, array, ",")

    # Collect and write data. We convert to standard units, then strip them.
    writecsv(joinpath(output_dir, "time.csv"), time .|> u"s" .|> ustrip)

    positions_standard = positions .|> u"AU" .|> ustrip
    velocities_standard = velocities .|> u"km/s" .|> ustrip

    for body_index in 1:positions.size[1]
        body_name = body_names[body_index]
        body_dir = joinpath(output_dir, body_name)
        mkpath(body_dir)

        # Transpose is needed to save each coordinate as a column
        writecsv(joinpath(body_dir, "position.csv"), positions_standard[body_index, :, :]')
        writecsv(joinpath(body_dir, "velocity.csv"), velocities_standard[body_index, :, :]')
    end
end

"""
    simulate(config_filepath::String)

Read a configuration file, run the simulation on its contents, and write it to
a CSV.
"""
function simulate(config_filepath::String)
    config = YAML.load_file(config_filepath)
    output_dir = joinpath(dirname(config_filepath), "simulation")
    mkpath(output_dir)

    time, positions, velocities = solve_n_body_problem(config)

    write_simulation(output_dir, time, positions, velocities, [body["name"] for body in config["bodies"]])
end

for config_fp in CONFIG_FPS
    simulate(config_fp)
end

end