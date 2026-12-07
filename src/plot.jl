module Plot
export plot

using DelimitedFiles
using Plots
using YAML
using Unitful
using UnitfulAstro
using LinearAlgebra

const CONFIG_FPS = ARGS

# Needed to not display the plot, but rather save it to a file
Plots.default(show = false)
ENV["GKSwstype"] = "nul"

theme(:rose_pine)
default(dpi = 300)

"""
    calculate_kinetic_energy(mass::Unitful.Mass{<:Real}, velocity::AbstractArray{<:Unitful.Velocity{<:Real}, 1})

Calculate the kinetic energy of a body of a certain mass moving at a specified velocity.
"""
function calculate_kinetic_energy(
    mass::Unitful.Mass{<:Real},
    velocity::AbstractArray{<:Unitful.Velocity{<:Real},1},
)
    return (mass * norm(velocity)^2) / 2
end

"""
    calculate_kinetic_energies(mass::Unitful.Mass{<:Real}, velocities::AbstractArray{<:Unitful.Velocity{<:Real}, 2})

Calculate the kinetic energy of a body of a certain mass at different times, where
`velocities` is an array shaped by (time_index, coordinate_index).
"""
function calculate_kinetic_energies(
    mass::Unitful.Mass{<:Real},
    velocities::AbstractArray{<:Unitful.Velocity{<:Real},2},
)
    return [calculate_kinetic_energy(mass, velocities[i, :]) for i = 1:velocities.size[1]]
end

"""
    calculate_potential_energy(mass_1::Unitful.Mass{<:Real}, mass_2::Unitful.Mass{<:Real}, position_1::AbstractArray{Unitful.Length{<:Real}, 1}, position_2::AbstractArray{Unitful.Length{<:Real}, 1})

Calculate the potential energy between two gravitating bodies. Note that the potential
energy here is associated to the pair, not to either body individually.
"""
function calculate_potential_energy(
    mass_1::Unitful.Mass{<:Real},
    mass_2::Unitful.Mass{<:Real},
    position_1::AbstractArray{<:Unitful.Length{<:Real},1},
    position_2::AbstractArray{<:Unitful.Length{<:Real},1},
)
    distance = norm(position_1 - position_2)
    return - Unitful.G * (mass_1 * mass_2) / distance
end

"""
    calculate_potential_energies(mass_1::Unitful.Mass{<:Real}, mass_2::Unitful.Mass{<:Real}, positions_1::AbstractArray{Unitful.Length{<:Real}, 2}, positions_2::AbstractArray{Unitful.Length{<:Real}, 2})

Calculate the potential energy between two gravitating bodies. Over a period of time, where
`positions_1` and `positions_2` are arrays shaped by (time_index, coordinate_index).
Assumes that `positions_1` and `positions_2` have the same sizes.
"""
function calculate_potential_energies(
    mass_1::Unitful.Mass{<:Real},
    mass_2::Unitful.Mass{<:Real},
    positions_1::AbstractArray{<:Unitful.Length{<:Real},2},
    positions_2::AbstractArray{<:Unitful.Length{<:Real},2},
)
    return [
        calculate_potential_energy(mass_1, mass_2, positions_1[i, :], positions_2[i, :]) for
        i = 1:positions_1.size[1]
    ]
end

"""
    plot_energy(out_dir::String, config::Dict, times::AbstractArray{<:Unitful.Time{<:Real}, 1}, masses::AbstractArray{<:Unitful.Mass{<:Real}, 1}, positions::AbstractArray{<:Unitful.Length{<:Real}, 3}, velocities::AbstractArray{<:Unitful.Velocity{<:Real}, 3})

Make energy related plots. Makes a plot in `kinetic_energy.png` tracking the kinetic energy per object,
`potential_energy.png` tracking the potential energy per pairs of objects, and
`energy.png` tracking the total kinetic, total potential, and overall total energies over time. 
"""
function plot_energy(
    out_dir::String,
    config::Dict,
    times::AbstractArray{<:Unitful.Time{<:Real},1},
    masses::AbstractArray{<:Unitful.Mass{<:Real},1},
    positions::AbstractArray{<:Unitful.Length{<:Real},3},
    velocities::AbstractArray{<:Unitful.Velocity{<:Real},3},
)
    # This seems to be a nice energy unit to use
    energy_unit = u"Mearth" * u"AU^2/yr^2"

    body_names = [body["name"] for body in config["bodies"]]

    # kinetic energy plot
    kinetic_plot = plot()
    body_indices = eachindex(masses)
    total_kinetic_energies = zeros(positions.size[2]) * energy_unit # one for each timestep
    # Here we're iteratively plotting one line for each body
    for body_index in body_indices
        kinetic_energies =
            calculate_kinetic_energies(masses[body_index], velocities[body_index, :, :]) .|>
            energy_unit
        total_kinetic_energies += kinetic_energies
        kinetic_plot =
            plot(kinetic_plot, times, kinetic_energies, label = body_names[body_index])
    end
    xlabel!(kinetic_plot, "time")
    ylabel!(kinetic_plot, "kinetic energy")
    savefig(kinetic_plot, joinpath(out_dir, "kinetic.png"))

    potential_plot = plot()
    body_pair_indices =
        [(i, j) for i in eachindex(masses) for j in eachindex(masses) if i < j]
    total_potential_energies = zeros(positions.size[2]) * energy_unit # one for each timestep
    # Here we're iteratively plotting one line for each pair of bodies
    for (body1_index, body2_index) in body_pair_indices
        potential_energies =
            calculate_potential_energies(
                masses[body1_index],
                masses[body2_index],
                positions[body1_index, :, :],
                positions[body2_index, :, :],
            ) .|> energy_unit
        total_potential_energies += potential_energies
        potential_plot = plot(
            potential_plot,
            times,
            potential_energies,
            label = "$(body_names[body1_index])-$(body_names[body2_index])",
        )
    end
    xlabel!(potential_plot, "time")
    ylabel!(potential_plot, "potential energy")
    savefig(potential_plot, joinpath(out_dir, "potential.png"))


    total_energy_plot = plot()
    total_energy_plot = plot(
        total_energy_plot,
        times,
        total_kinetic_energies,
        label = "Total kinetic energy",
    )
    total_energy_plot = plot(
        total_energy_plot,
        times,
        total_potential_energies,
        label = "Total potential energy",
    )
    total_energy_plot = plot(
        total_energy_plot,
        times,
        total_kinetic_energies + total_potential_energies,
        label = "Total energy",
    )
    xlabel!(total_energy_plot, "time")
    ylabel!(total_energy_plot, "energy")
    savefig(total_energy_plot, joinpath(out_dir, "energy.png"))

end

function plot_x_y_projection(
    out_dir::String,
    config::Dict,
    positions::AbstractArray{<:Unitful.Length{<:Real},3},
)
    body_names = [body["name"] for body in config["bodies"]]

    p = plot()
    for body_index = 1:positions.size[1]
        p = plot(
            p,
            positions[body_index, :, 1],
            positions[body_index, :, 2],
            label = body_names[body_index],
            legend = :outertopright,
        )
    end

    xlabel!(p, "X")
    ylabel!(p, "Y")

    savefig(p, joinpath(out_dir, "x_y_projection.png"))
end

function plot_3d_animation(
    out_dir::String,
    config::Dict,
    positions::AbstractArray{<:Unitful.Length{<:Real},3},
)
    body_names = [body["name"] for body in config["bodies"]]

    lims = extrema(positions, dims = [1, 2])[1, 1, :]

    anim = @animate for i = 1:positions.size[2]
        p = plot3d()
        for body_index = 1:positions.size[1]
            p = plot3d(
                p,
                positions[body_index, 1:i, 1],
                positions[body_index, 1:i, 2],
                positions[body_index, 1:i, 3],
                label = body_names[body_index],
                legend = :outertopright, # stabilize animation
                xlim = lims[1],
                ylim = lims[2],
                zlim = lims[3],
            )
        end
    end every 10

    gif(anim, joinpath(out_dir, "3d_animation.gif"), fps = 24)
end

function plot_2d_animation(
    out_dir::String,
    config::Dict,
    positions::AbstractArray{<:Unitful.Length{<:Real},3},
)
    body_names = [body["name"] for body in config["bodies"]]

    # Messy code to find maximum range of dimensionality. 
    lims = extrema(positions, dims = [1, 2])[1, 1, :]
    ranges = [maxi - mini for (mini, maxi) in lims]
    max_range = maximum(ranges)

    ranges_leftover = max_range .- ranges

    lims = [(mini - (range_leftover / 2), maxi + (range_leftover) / 2) for (range_leftover, (mini, maxi)) in zip(ranges_leftover, lims)]

    anim = @animate for i = 1:positions.size[2]
        p = plot()
        for body_index = 1:positions.size[1]
            p = plot(
                p,
                positions[body_index, 1:i, 1],
                positions[body_index, 1:i, 2],
                label = body_names[body_index],
                legend = :outertopright, # stabilize animation
                xlim = lims[1],
                ylim = lims[2],
                aspect_ratio = :equal,
            )
        end
    end every 10

    gif(anim, joinpath(out_dir, "2d_animation.gif"), fps = 24)
end

function plot_all(config_fp::String)
    config = YAML.load_file(config_fp)
    out_dir = dirname(config_fp)
    sim_dir = joinpath(out_dir, "simulation")

    # Read numbers explicitly as floats
    readcsv(filepath) = readdlm(filepath, ',') .|> Float64

    time = readcsv(joinpath(sim_dir, "time.csv"))[:, 1] * u"s" # odd indexing to get a vector. time.csv has one column
    masses = [
        uparse(body["mass"], unit_context = [Unitful, UnitfulAstro]) |> Float64 for
        body in config["bodies"]
    ]
    # Shape (body_index, time_index, coordinate_index)
    positions =
        stack(
            [
                readcsv(joinpath(sim_dir, body["name"], "position.csv")) for
                body in config["bodies"]
            ],
            dims = 1,
        ) * u"AU"
    velocities =
        stack(
            [
                readcsv(joinpath(sim_dir, body["name"], "velocity.csv")) for
                body in config["bodies"]
            ],
            dims = 1,
        ) * u"km/s"

    plot_x_y_projection(out_dir, config, positions)
    plot_2d_animation(out_dir, config, positions)
    plot_3d_animation(out_dir, config, positions)
    plot_energy(out_dir, config, time, masses, positions, velocities)
end

for config_fp in CONFIG_FPS
    plot_all(config_fp)
end

end