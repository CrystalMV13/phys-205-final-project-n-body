using Unitful
using UnitfulAstro
using DifferentialEquations
using OrdinaryDiffEqLowOrderRK
using OrdinaryDiffEqSymplecticRK
using LinearAlgebra


gravitational_constant = 6.67430e-11u"m^3/(kg * s^2)"
solar_mass = 1.988475e30u"kg"
solar_position = [0.0u"m", 0.0u"m", 0.0u"m"]
masses = [5.9722e24u"kg" 1e10*5.9722e24u"kg"]
println(masses)

initial_positions = [1.0u"AU" 0.0u"AU" 0.0u"AU"; 0.5u"AU" 0.0u"AU" 0.0u"AU"]
initial_velocities = [0.0u"m/s" (2 * pi * 1.0u"AU") / 1u"yr" 0.0u"m/s"; 0.0u"m/s" (2 * pi * 1.0u"AU") / 1u"yr" 0.0u"m/s"]


function calculate_gravitational_acceleration(gravitator_position, gravitator_mass, gravitatee_position)
    distance_vector = gravitator_position - gravitatee_position
    distance = norm(distance_vector)
    return distance_vector * (gravitational_constant * gravitator_mass) / distance^3
end

function n_body_acceleration(dv, v, u, p, t)
    num_objects = size(u, 1)
    for gravitatee_index in 1:num_objects
        gravitatee_position = u[gravitatee_index, :]

        acceleration = calculate_gravitational_acceleration(solar_position, solar_mass, gravitatee_position)
        for gravitator_index in 1:num_objects
            gravitator_is_gravitatee = gravitator_index == gravitatee_index
            if gravitator_is_gravitatee
                continue
            end

            gravitator_position = u[gravitator_index, :]
            gravitator_mass = masses[gravitator_index]

            acceleration += calculate_gravitational_acceleration(gravitator_position, gravitator_mass, gravitatee_position)
        end

        dv[gravitatee_index, :] = acceleration
    end
end

function n_body_velocity(du, v, u, p, t)
    du .= v
end

n_body_problem = DynamicalODEProblem(n_body_acceleration, n_body_velocity, initial_velocities, initial_positions, (0.0u"yr", 1.0u"yr"))
solution = solve(n_body_problem, SymplecticEuler(), dt=24u"hr")

time = solution.t

# These have shape (nth body, x-y-z coordinate, time_index)
velocities = cat([solution[:, t_index].x[1] for t_index in 1:length(solution.t)]..., dims=3)
positions = cat([solution[:, t_index].x[2] for t_index in 1:length(solution.t)]..., dims=3)

x = positions[:, 1, :]' .|> u"AU" .|> ustrip
y = positions[:, 2, :]' .|> u"AU" .|> ustrip

using Plots;
plot(x, y, label=["Earth" "Other planet"]);
xlabel!("X (AU)")
ylabel!("Y (AU)")
xlims!(-5, 5)

savefig("test.png")