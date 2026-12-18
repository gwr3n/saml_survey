# SDDP.jl lot sizing

From this directory, install the Julia project dependencies and validate the
model:

```sh
julia --project=. -e 'using Pkg; Pkg.instantiate()'
julia --project=. validate.jl
```

The validation script solves the deterministic equivalent with HiGHS, trains
the policy for 100 iterations, then evaluates it on all four equally likely
paths. With Julia 1.13.4, SDDP.jl 1.15.0 and HiGHS.jl 1.28.1, the trained
policy cost **589.750**, versus the exact optimum of **556.625**. SDDP.jl
does not guarantee a globally optimal policy for general mixed-integer models.
