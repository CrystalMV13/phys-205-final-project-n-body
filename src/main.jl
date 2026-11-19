using Unitful
using UnitfulAstro
using DifferentialEquations
using OrdinaryDiffEqLowOrderRK
using LinearAlgebra


gravitational_constant = 6.67430e-11u"m^3/(kg * s^2)"
solar_mass = 1.988475e30u"kg"
solar_position = [0.0u"m", 0.0u"m", 0.0u"m"]
earth_mass = 5.9722e24u"kg"

earth_initial_position = [1.0u"AU", 0.0u"AU", 0.0u"AU"]
earth_initial_velocity = [0.0u"m/s", (2 * pi * 1.0u"AU") / 1u"yr", 0.0u"m/s"]


function calculate_gravitational_force(gravitator_position, gravitator_mass, gravitatee_position, gravitatee_mass)
    distance_vector = gravitator_position - gravitatee_position
    distance = norm(distance_vector)
    return distance_vector * (gravitational_constant * gravitator_mass * gravitatee_mass) / distance^3
end

function two_body(du, u, p, t)
    velocity = u[1:3]
    position = u[4:6]

    gravitational_force = calculate_gravitational_force(solar_position, solar_mass, position, earth_mass)

    du[1:3] = gravitational_force / earth_mass
    du[4:6] = velocity
end

two_body_problem = ODEProblem(two_body, [earth_initial_velocity; earth_initial_position], (0.0u"yr", 5.0u"yr"))
two_body_solution = solve(two_body_problem, Euler(), dt=1u"yr" / 1e4)
# solution = solve(problem, RK4(), dt=1u"yr" / 1e4)

time = two_body_solution.t
velocities = two_body_solution[1:3, :]'
positions = two_body_solution[4:6, :]'

x = positions[:, 1] .|> u"AU" .|> ustrip
y = positions[:, 2] .|> u"AU" .|> ustrip

using Plots;
plot(x, y)

savefig("test.png")
