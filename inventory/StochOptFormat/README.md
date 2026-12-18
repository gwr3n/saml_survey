# StochOptFormat lot sizing

[`stochastic_lot_sizing.sof.json`](stochastic_lot_sizing.sof.json) encodes the
same five-period instance as the [SDDP.jl model](../SDDP.jl/stochastic_lot_sizing.jl).
The policy graph has six nodes. Node 1 chooses production before any demand
is observed. Nodes 2 through 5 observe the preceding period's demand before
choosing production. Node 6 observes the final demand and charges the final
holding cost. The random demands at nodes 3 and 4 give four equally likely paths.

The outgoing stock at a production node is the stock available to meet demand
at the next node. Each node stores its local optimisation problem in
MathOptFormat. Its demand values and probabilities are stored separately in
`nodes`.

From this directory, use the [SDDP.jl project](../SDDP.jl/Project.toml) to
read the file and solve its deterministic equivalent:

```sh
julia --project=../SDDP.jl -e 'using Pkg; Pkg.instantiate()'
julia --project=../SDDP.jl -e '
using HiGHS, JuMP, SDDP
graph, _ = SDDP.read_from_file("stochastic_lot_sizing.sof.json")
model = SDDP.deterministic_equivalent(graph, HiGHS.Optimizer)
set_silent(model)
optimize!(model)
assert_is_solved_and_feasible(model; allow_local = false)
@assert isapprox(objective_value(model), 556.625; atol = 1e-6, rtol = 0)
println(objective_value(model))
'
```
