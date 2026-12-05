using DelimitedFiles
using Plots
using YAML
using Unitful
using UnitfulAstro
using LinearAlgebra

# Needed to not display the plot, but rather save it to a file
Plots.default(show = false)
ENV["GKSwstype"] = "nul"

theme(:rose_pine)

# Read numbers explicitly as floats
readcsv(filepath) = readdlm(filepath, ',') .|> Float64

config_fp = "simulations/sun-and-earth-10-year-symplectic/config.yaml"
sim_dir = joinpath(dirname(config_fp), "simulation")

config = YAML.load_file(config_fp)
body_names = [body["name"] for body in config["bodies"]]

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


parse_unit(unit_string) = uparse(unit_string, unit_context = [Unitful, UnitfulAstro])
initial_position_sun = config["bodies"][1]["initial_position"] .|> parse_unit
initial_position_earth = config["bodies"][2]["initial_position"] .|> parse_unit
initial_velocity_sun = config["bodies"][1]["initial_velocity"] .|> parse_unit
initial_velocity_earth = config["bodies"][2]["initial_velocity"] .|> parse_unit
mass_sun = masses[1]
mass_earth = masses[2]

center_of_mass =
    (mass_sun * initial_position_sun + mass_earth * initial_position_earth) /
    (mass_sun + mass_earth)

# Use geometric version of calculation for clarity
gravitational_parameter = Unitful.G * (mass_sun + mass_earth)
function calculate_eccentricity_vector(initial_position, initial_velocity)
    initial_position -= center_of_mass
    unit_position_vector = initial_position / norm(initial_position)
    h = cross(initial_position, initial_velocity)
    return (cross(initial_velocity, h) / gravitational_parameter) - unit_position_vector
end

eccentricity_vector_sun = calculate_eccentricity_vector(initial_position_sun, initial_velocity_sun)
eccentricity_vector_earth = calculate_eccentricity_vector(initial_position_earth, initial_velocity_earth)


function r(eccentricity)
    return (theta -> (1 + eccentricity * cos(theta))^(-1))
end

radius_sun(theta) =
    (
        (norm(cross(initial_position_sun, initial_velocity_sun)))^2 /
        (Unitful.G * mass_earth)
    ) * r(norm(eccentricity_vector_sun))(theta)

radius_earth(theta) =
    (
        (norm(cross(initial_position_earth, initial_velocity_earth)))^2 /
        (Unitful.G * mass_sun)
    ) * r(norm(eccentricity_vector_earth))(theta)


theta = range(0, 2pi, length = 10^2)

r_sun = radius_sun.(theta)
r_earth = radius_earth.(theta)

p = plot(
    positions[1, :, 1],
    positions[1, :, 2],
    label = "Sun (simulated)",
    linestyle = :dash,
    color = :orange,
    legend = :outertopright,
    dpi = 300,
)
plot!(
    positions[2, :, 1],
    positions[2, :, 2],
    label = "Earth (simulated)",
    linestyle = :dash,
    color = :lightblue,
)



plot!(
    r_sun .* cos.(theta),
    r_sun .* sin.(theta),
    label = "Sun (analytic)",
    linesyle = :solid,
    color = :red,
)

plot!(
    r_earth .* cos.(theta),
    r_earth .* sin.(theta),
    label = "Earth (analytic)",
    linestyle = :solid,
    color = :blue,
)

savefig(p, joinpath(@__DIR__, "earth-circular-symplectic.png"))


animation = @animate for i = 1:positions.size[2]
    plot(
        positions[1, begin:i, 1],
        positions[1, begin:i, 2],
        label = "Sun (simulated)",
        linestyle = :dash,
        color = :orange,
        legend = :outertopright,
        xlim = (-2u"AU", 2u"AU"),
        ylim = (-2u"AU", 2u"AU"),
        dpi = 300,
    )
    plot!(
        positions[2, begin:i, 1],
        positions[2, begin:i, 2],
        label = "Earth (simulated)",
        linestyle = :dash,
        color = :lightblue,
    )
    plot!(
        center_of_mass[1] .+ (r_sun .* cos.(theta)),
        center_of_mass[2] .+ (r_sun .* sin.(theta)),
        label = "Sun (analytic)",
        linesyle = :solid,
        color = :red,
    )
    plot!(
        center_of_mass[1] .+ (r_earth .* cos.(theta)),
        center_of_mass[2] .+ (r_earth .* sin.(theta)),
        label = "Earth (analytic)",
        linestyle = :solid,
        color = :blue,
    )
    annotate!((1.1, 0.1), text("\$ t = $(time[i] |> u"d" |> ustrip) \\mathrm{days} \$", :white, :left))
end every 10

gif(animation, joinpath(@__DIR__, "earth-circular-animation-symplectic.gif"), fps = 24)
