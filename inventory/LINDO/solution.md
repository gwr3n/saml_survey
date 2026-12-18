# Stochastic lot-sizing solution with LINDO API

LINDO API 16.0.7099.148 found a global optimum in the Linux AMD64 container. The minimum expected cost and its lower bound are both **556.625**.

Produce 85 units in period 1. Produce 5 more units in period 4 only if demand was 15 in period 2 and 25 in period 3. Set up only in periods with production. This matches the policy in the [paper](../../../latex/A%20survey%20of%20AMLs%20in%20stochastic%20programming.tex#L453).

Each scenario has probability 0.25. The inventory vectors give closing stock in periods 1 through 5.

| Scenario | Period 2 demand | Period 3 demand | Closing inventory | Cost |
|---|---:|---:|---|---:|
| HH | 15 | 25 | 65, 50, 25, 20, 0 | 627.0 |
| HL | 15 | 20 | 65, 50, 30, 20, 0 | 528.5 |
| LH | 10 | 25 | 65, 55, 30, 20, 0 | 531.5 |
| LL | 10 | 20 | 65, 55, 35, 25, 5 | 539.5 |

## Model

The [C program](stochastic_lot_sizing.c) loads the [shared SMPS instance](../../../python/smps/examples/stochastic_lot_sizing) with `LSreadSMPSFile` and solves it with `LSsolveSP`. The API builds the implicit deterministic equivalent. It also returns the decisions and cost for each scenario.

The [Dockerfile](Dockerfile) adapts the SMPS files inside the image. It removes quotes from the `ROOT` token and combines stages that have the same demand information. Setup and production still precede current demand, and closing inventory still follows it. The source SMPS files remain unchanged.

Setup remains binary. Production and inventory are continuous to fit the bundled license. With setups fixed, the production bounds constrain differences in cumulative production along the scenario tree. Nonnegative stock imposes lower bounds on cumulative production. These difference constraints have integer bounds, so an integral optimum exists. The solution above has integer production and inventory in all four scenarios.

## Reproduce the solve

From this directory, build the image with the local SDK archive:

```bash
docker build --platform linux/amd64 \
  --build-context smps=../../../python/smps/examples/stochastic_lot_sizing \
  -t lindo16-lot-sizing .
```

Extract the bundled license to a temporary file and mount it read-only. The license is not part of the image. The subshell removes the temporary file on exit.

```bash
(
  set -eu
  license=$(mktemp "$HOME/.lndapi.XXXXXXXX")
  trap 'rm -f -- "$license"' EXIT
  tar -xOzf LAPI-LINUX-64x86-16.0.tar.gz lindoapi/license/lndapi160.lic > "$license"
  docker run --rm --platform linux/amd64 --network none \
    --mount "type=bind,source=$license,target=/run/secrets/lndapi160.lic,readonly" \
    lindo16-lot-sizing
)
```

The program prints the decision for each period and scenario, followed by the solver status, expected cost and lower bound. It exits with an error if the API does not return an optimal solution.
