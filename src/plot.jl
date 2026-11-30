module Plot
export plot

using DelimitedFiles
using Plots
using YAML
using Unitful
using UnitfulAstro

const CONFIG_FPS = ARGS

# Needed to not display the plot, but rather save it to a file
Plots.default(show = false)
ENV["GKSwstype"] = "nul"


"""
Calculate the kinetic energy of a body of a certain mass moving at a specified velocity.
"""
function calculate_kinetic_energy(mass::Unitful.Mass{<:Real}, velocity::AbstractArray{<:Unitful.Velocity{<:Real}, 1})
    return (mass * norm(velocity)^2) / 2
end

"""
Calculates the potential energy between two gravitating bodies. Note that the potential
eergy here is associated to the pair, not to either body individually.
"""
function calculate_potential_energy(mass_1::Unitful.Mass{<:Real}, mass_2::Unitful.Mass{<:Real}, position_1::AbstractArray{Unitful.Length{<:Real}}, position_2::AbstractArray{Unitful})
    distance = norm(position_1 - position_2)
    return GRAVITATIONAL_CONSTANT * (mass_1 * mass_2) / distance
end

function plot_energy(out_dir::String, config::Dict, times::AbstractArray{<:Unitful.Time{<:Real}, 1}, positions::AbstractArray{<:Unitful.Length{<:Real}, 3}, velocities::AbstractArray{<:Unitful.Velocity{<:Real}, 3})
    masses = [uparse(body["mass"], unit_context=[Unitful, UnitfulAstro]) for body in config["bodies"]]


end

function plot_x_y_projection(out_dir::String, config::Dict, positions::AbstractArray{<:Unitful.Length{<:Real}, 3})
    body_names = [body["name"] for body in config["bodies"]]

    p = plot()
    for body_index in 1:positions.size[1]
        p = plot(
            p,
            positions[body_index, :, 1],
            positions[body_index, :, 2],
            label = body_names[body_index],
        )
    end

    xlabel!(p, "X")
    ylabel!(p, "Y")

    savefig(p, joinpath(out_dir, "x_y_projection.png"))
end

function plot_3d_animation(out_dir::String, config::Dict, positions::AbstractArray{<:Unitful.Length{<:Real}, 3})
    body_names = [body["name"] for body in config["bodies"]]

    anim = @animate for i = 1:positions.size[2]
        p = plot3d()
        for body_index in 1:positions.size[1]
            p = plot3d(
                p,
                positions[body_index, 1:i, 1],
                positions[body_index, 1:i, 2],
                positions[body_index, 1:i, 3],
                label = body_names[body_index],
            )
        end
    end every 10

    gif(anim, joinpath(out_dir, "3d_animation.gif"), fps = 24)
end

function plot_all(config_fp::String)
    config = YAML.load_file(config_fp)
    out_dir = dirname(config_fp)
    sim_dir = joinpath(out_dir, "simulation")

    readcsv(filepath) = readdlm(filepath, ',')

    # Shape (body_index, time_index, coordinate_index)
    positions = stack([readcsv(joinpath(sim_dir, body["name"], "position.csv")) for body in config["bodies"]], dims=1) * u"AU"
    velocities = stack([readcsv(joinpath(sim_dir, body["name"], "velocity.csv")) for body in config["bodies"]], dims=1) * u"km/s"

    plot_x_y_projection(out_dir, config, positions)
    plot_3d_animation(out_dir, config, positions)
end

for config_fp in CONFIG_FPS
    plot_all(config_fp)
end

end