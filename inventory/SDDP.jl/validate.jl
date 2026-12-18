using Random, Statistics

include("stochastic_lot_sizing.jl")

graph = lot_sizing()
equivalent = SDDP.deterministic_equivalent(graph, HiGHS.Optimizer)
set_silent(equivalent)
optimize!(equivalent)
assert_is_solved_and_feasible(equivalent; allow_local = false)
exact_cost = objective_value(equivalent)
@assert isapprox(exact_cost, 556.625; atol = 1e-6, rtol = 0) exact_cost

Random.seed!(2021)
SDDP.train(graph; iteration_limit = 100, print_level = 0,
    duality_handler = SDDP.StrengthenedConicDuality())

paths = vec([collect(enumerate(path)) for path in Iterators.product(DEMAND...)])
simulations = SDDP.simulate(graph, length(paths), [:stock];
    sampling_scheme = SDDP.Historical(paths))
stock_by_history = Dict{Tuple,Int}()
for (path, simulation) in zip(paths, simulations)
    @assert [stage[:noise_term] for stage in simulation] == last.(path)
    for (s, stage) in enumerate(simulation)
        stock = stage[:stock]
        @assert stock.in + 1e-6 >= stage[:noise_term]
        history = Tuple(last.(path[1:s]))
        outgoing = round(Int, stock.out)
        @assert isapprox(stock.out, outgoing; atol = 1e-6, rtol = 0)
        @assert get!(stock_by_history, history, outgoing) == outgoing
    end
end
policy_cost = mean(sum(stage[:stage_objective] for stage in path) for path in simulations)
lower_bound = SDDP.calculate_bound(graph)
@assert lower_bound - 1e-6 <= exact_cost <= policy_cost + 1e-6

println("SDDP lower bound: ", round(lower_bound; digits = 3))
println("Trained policy cost over all four paths: ", round(policy_cost; digits = 3))
println("Exact deterministic-equivalent optimum: ", round(exact_cost; digits = 3))
