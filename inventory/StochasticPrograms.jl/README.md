# StochasticPrograms.jl lot sizing

From this directory, install the project dependencies and run the model:

```sh
julia --project=. -e 'using Pkg; Pkg.instantiate()'
julia --project=. stochastic_lot_sizing.jl
```

The model uses two stage blocks. Period-3 production and setup are indexed
by period-2 demand, so paths with the same observed demand share those
decisions. Period-4 and period-5 decisions can use both observations.

GLPK solves the mixed-integer deterministic equivalent to **556.625**.
Verified with Julia 1.13.4, StochasticPrograms.jl 0.6.4 and GLPK.jl 1.3.0.
