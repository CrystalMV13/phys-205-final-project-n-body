module Plot
export plot

using DataFrames
using Plots
using YAML
using CSV
using Unitful

const CONFIG_FPS = ARGS

# Needed to not display the plot, but rather save it to a file
Plots.default(show = false)
ENV["GKSwstype"] = "nul" 

function plot_x_y_projection(out_dir::String, config::Dict, data::DataFrame)
    body_names = [body["name"] for body in config["bodies"]]

    p = plot()
    for body_name in body_names
        p = plot(
            p,
            data[!, "$(body_name)_position_1"],
            data[!, "$(body_name)_position_2"],
            label = body_name,
        )
    end

    xlabel!(p, "X (AU)")
    ylabel!(p, "Y (AU)")

    savefig(p, joinpath(out_dir, "x_y_projection.png"))
end

function plot_3d_animation(out_dir::String, config::Dict, data::DataFrame)
    body_names = [body["name"] for body in config["bodies"]]

    anim = @animate for i = 1:size(data)[1]
        p = plot3d()
        for body_name in body_names
            p = plot3d(
                p,
                data[1:i, "$(body_name)_position_1"],
                data[1:i, "$(body_name)_position_2"],
                data[1:i, "$(body_name)_position_3"],
                label = body_name,
            )
        end
    end every 10

    gif(anim, joinpath(out_dir, "3d_animation.gif"), fps = 24)
end

function plot_all(config_fp::String)
    config = YAML.load_file(config_fp)
    out_dir = dirname(config_fp)

    data = DataFrame(CSV.File(joinpath(out_dir, "simulation.csv")))

    plot_x_y_projection(out_dir, config, data)
    plot_3d_animation(out_dir, config, data)
end

for config_fp in CONFIG_FPS
    plot_all(config_fp)
end

end