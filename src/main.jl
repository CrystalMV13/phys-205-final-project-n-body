module main

using Unitful
using UnitfulAstro
using DifferentialEquations
using LinearAlgebra


gravitational_constant = 6.67430e-11u"m^3/(kg * s^2)"
solar_mass = 1.988475e30u"kg"
earth_mass = 5.9722e24u"kg"

function gravitational_force(gravitator_position, gravitator_mass, gravitatee_position, gravitatee_mass)
    distance_vector = gravitator_position - gravitatee_position
    distance = norm(distance_vector)
    return distance_vector * (gravitational_constant * gravitator_mass * gravitatee_mass) / distance^3
end

sun_position = [0.0u"m", 0.0u"m", 0.0u"m"]
earth_position = [1.0u"AU", 0.0u"m", 0.0u"m"]

println(map(u"kN", gravitational_force(sun_position, solar_mass, earth_position, earth_mass)))

end
