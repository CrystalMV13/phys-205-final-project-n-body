module Plot
export plot

using DataFrames
using Plots
using YAML
using CSV

const CONFIG_FPS = ARGS

function plot_x_y_projection(out_dir::String, config::Dict, data::DataFrame)
  body_names = [body["name"] for body in config["bodies"]]

  p = plot()
  for body_name in body_names
    p = plot(p, data[!, "$(body_name)_position_1"], data[!, "$(body_name)_position_2"], label=body_name)
  end

  xlabel!(p, "X (AU)")
  ylabel!(p, "X (AU)")

  savefig(p, joinpath(out_dir, "x_y_projection.png"))
end

function plot_all(config_fp::String)
  config = YAML.load_file(config_fp)
  out_dir = dirname(config_fp)

  data = DataFrame(CSV.File(joinpath(out_dir, "simulation.csv")))

  plot_x_y_projection(out_dir, config, data)
end

for config_fp in CONFIG_FPS
    plot_all(config_fp)
end

end