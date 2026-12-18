# Stochastic lot-sizing solution

LINGO 22.0.148 found a global optimum in the Linux AMD64 container. The minimum expected cost is **556.625**. The solver's objective bound is also 556.625.

Set up and produce 85 units in period 1. Set up and produce 5 more units in period 4 only if demand was 15 in period 2 and 25 in period 3. Do not produce in any other period. This policy matches the production policy in the [paper](../../../latex/A%20survey%20of%20AMLs%20in%20stochastic%20programming.tex#L453).

Each scenario has probability 0.25. Demand in periods 1, 4 and 5 is 20, 10 and 20, respectively, in all scenarios. Each inventory column gives the stock at the end of the period.

| Scenario | Period 2 demand | Period 3 demand | Inventory 1 | Inventory 2 | Inventory 3 | Inventory 4 | Inventory 5 | Cost |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| HH | 15 | 25 | 65 | 50 | 25 | 20 | 0 | 627.0 |
| HL | 15 | 20 | 65 | 50 | 30 | 20 | 0 | 528.5 |
| LH | 10 | 25 | 65 | 55 | 30 | 20 | 0 | 531.5 |
| LL | 10 | 20 | 65 | 55 | 35 | 25 | 5 | 539.5 |

## Model and decision timing

The [LINGO model](stochastic_lot_sizing.lng) uses native stochastic declarations. It has three information stages: before either uncertain demand, after period 2 demand, and after period 3 demand. Setup and production use only previously observed demand. Closing inventory also uses current demand. Deterministic periods do not add information stages.

Setup is binary. Production and inventory are continuous to stay within the demo license's integer-variable limit. With setup fixed, the production bounds constrain differences between cumulative production at successive nodes. Nonnegative stock gives lower bounds on cumulative production. These difference constraints have integer right-hand sides, so an integral optimum exists for each feasible setup policy. The reported solution has integer production and inventory in every scenario.

## Reproduce the solve

From this directory, build and run the image with Docker Desktop or another Docker engine that supports `linux/amd64`:

```bash
docker build --platform linux/amd64 -t lingo22-lot-sizing .
docker run --rm --platform linux/amd64 --network none lingo22-lot-sizing
```

The build uses the local `LINGO-LINUX-64x86-22.0.tar.gz` installer. At run time, LINGO creates a demo license inside the container if no license is present. The license is not part of the image. The run prints the solver status and the decisions for all 20 scenario-period pairs. Check for `SOLVER STATUS: 0` and `EXPECTED COST: 556.625`.
