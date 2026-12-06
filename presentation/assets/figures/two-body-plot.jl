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

config_fps = [
    "simulations/2-body-circular/config.yaml"
    "simulations/2-body-parabolic/config.yaml"
    "simulations/2-body-elliptical/config.yaml"
    "simulations/2-body-hyperbolic/config.yaml"
]
sim_dirs = [joinpath(dirname(config_fp), "simulation") for config_fp in config_fps]

configs = [YAML.load_file(config_fp) for config_fp in config_fps]
body_names = ["Planet", "Moon"]

readcsv(filepath) = readdlm(filepath, ',') .|> Float64

# Assume same for all
times = readcsv(joinpath(sim_dirs[1], "time.csv"))[:, 1] * u"s" # odd indexing to get a vector. time.csv has one column
# Each has shape (body_index, time_index, coordinate_index)
positions_all = [
    stack(
        [
            readcsv(joinpath(sim_dir, body["name"], "position.csv")) for
            body in config["bodies"]
        ],
        dims = 1,
    ) * u"AU" for (sim_dir, config) in zip(sim_dirs, configs)
]
velocities_all = [
    stack(
        [
            readcsv(joinpath(sim_dir, body["name"], "velocity.csv")) for
            body in config["bodies"]
        ],
        dims = 1,
    ) * u"km/s" for (sim_dir, config) in zip(sim_dirs, configs)
]


parse_unit(unit_string) =
    uparse(unit_string, unit_context = [Unitful, UnitfulAstro]) |> Float64

# Assume same for all
masses = [body["mass"] |> parse_unit for body in configs[1]["bodies"]]
mass_planet = masses[1]
mass_moon = masses[2]

initial_positions_planet =
    [config["bodies"][1]["initial_position"] .|> parse_unit for config in configs]
initial_positions_moon =
    [config["bodies"][2]["initial_position"] .|> parse_unit for config in configs]
initial_velocities_planet =
    [config["bodies"][1]["initial_velocity"] .|> parse_unit for config in configs]
initial_velocities_moon =
    [config["bodies"][2]["initial_velocity"] .|> parse_unit for config in configs]

centers_of_mass = [
    (mass_planet * initial_position_planet + mass_moon * initial_position_moon) /
    (mass_planet + mass_moon) for (initial_position_planet, initial_position_moon) in
    zip(initial_positions_planet, initial_positions_moon)
]

# Use geometric version of calculation for clarity
gravitational_parameter = Unitful.G * (mass_planet + mass_moon)
function calculate_eccentricity_vector(center_of_mass, initial_position_planet, initial_position_moon, initial_velocity_moon, initial_velocity_planet)
    r = initial_position_moon - initial_position_planet
    v = initial_velocity_moon - initial_velocity_planet
    h = cross(r, v)
    r_unit = r / norm(r)
    return (cross(v, h) / gravitational_parameter) - r_unit
    # initial_position -= center_of_mass
    # unit_position_vector = initial_position / norm(initial_position)
    # h = cross(initial_position, initial_velocity)
    # return (cross(initial_velocity, h) / gravitational_parameter) - unit_position_vector
end

function r(eccentricity)
    # Odd sign error for elliptical orbits...
    return (theta -> (1 + (abs(eccentricity) < 1 ? -1 : 1) * eccentricity * cos(theta))^(-1))
end

theta = range(0, 2pi, length = 10^2)
eccentricity_vectors = [
    calculate_eccentricity_vector(center_of_mass, initial_position_planet, initial_position_moon, initial_velocity_moon, initial_velocity_planet) for (center_of_mass, initial_position_planet, initial_position_moon, initial_velocity_moon, initial_velocity_planet) in zip(centers_of_mass, initial_positions_planet, initial_positions_moon, initial_velocities_planet, initial_velocities_moon)
]


rs_moon = [
    theta -> ((norm(cross(initial_position, initial_velocity)))^2 / (Unitful.G * mass_planet)) *
    r(norm(eccentricity_vector))(theta) for
    (center_of_mass, eccentricity_vector, initial_position, initial_velocity) in zip(
        centers_of_mass,
        eccentricity_vectors,
        initial_positions_moon,
        initial_velocities_moon,
    )
]

# Utilize property that distance from barycenter to planet is this ratio of that to the moon
rs_planet = [
    theta -> - (mass_moon / (mass_planet + mass_moon)) * r_moon(theta) for r_moon in rs_moon
]

analytic_solutions_planet = [
    [
        center_of_mass[1] .+ r_planet.(theta) .* cos.(theta);;
        center_of_mass[2] .+ r_planet.(theta) .* sin.(theta)
    ] for (center_of_mass, r_planet) in zip(centers_of_mass, rs_planet)
]

analytic_solutions_moon = [
    [
        center_of_mass[1] .+ r_moon.(theta) .* cos.(theta);;
        center_of_mass[2] .+ r_moon.(theta) .* sin.(theta)
    ] for (center_of_mass, r_moon) in zip(centers_of_mass, rs_moon)
]


function make_frame(title::String, positions, planet_analytic, moon_analytic, last_time_index::Int, lim)
    p = plot(
        planet_analytic[:, 1] .|> u"km",
        planet_analytic[:, 2] .|> u"km",
        label = "Planet (analytic)",
        linesyle = :solid,
        color = :red,
        xlim = lim,
        ylim = lim,
        legend = :none,
        aspect_ratio = :equal,
        title = title,
    )
    p = plot(
        p,
        moon_analytic[:, 1] .|> u"km",
        moon_analytic[:, 2] .|> u"km",
        label = "Moon (analytic)",
        linestyle = :solid,
        color = :blue,
    )
    p = plot(
        p,
        positions[1, begin:last_time_index, 1] .|> u"km",
        positions[1, begin:last_time_index, 2] .|> u"km",
        label = "Planet (simulated)",
        linestyle = :dash,
        color = :orange,
    )
    p = plot(
        p,
        positions[2, begin:last_time_index, 1] .|> u"km",
        positions[2, begin:last_time_index, 2] .|> u"km",
        label = "Moon (simulated)",
        linestyle = :dash,
        color = :lightblue,
    )
    return p
end

lims = [(-550000u"km", 550000u"km"), (-.015u"AU", .015u"AU"), (-550000u"km", 550000u"km"), (-0.03u"AU", 0.03u"AU")]
titles = ["Circular", "Parabolic", "Elliptical", "Hyperbolic"]
animation = @animate for i = 1:length(times)
    frames = [
        make_frame(title, positions, planet_analytic, moon_analytic, i, lim) for
        (title, positions, planet_analytic, moon_analytic, lim) in
        zip(titles, positions_all, analytic_solutions_planet, analytic_solutions_moon, lims)
    ]
    plot(frames..., layout = (2, 2), size = (1600, 1500))
end every 3

gif(animation, joinpath(@__DIR__, "two-bodies.gif"))
