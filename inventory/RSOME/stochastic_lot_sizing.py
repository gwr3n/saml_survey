import numpy as np
from rsome import E, dro

DEMAND = {
    "hh": (20, 15, 25, 10, 20),
    "hl": (20, 15, 20, 10, 20),
    "lh": (20, 10, 25, 10, 20),
    "ll": (20, 10, 20, 10, 20),
}

SETUP_COST = (100, 90, 110, 80, 95)
UNIT_COST = (4.0, 4.2, 3.8, 4.1, 3.9)
HOLDING_COST = (0.5, 0.6, 0.4, 0.7, 0.5)
PRODUCTION_BOUND = (90, 70, 55, 30, 20)

def adapt_to_history(variable, periods_seen):
    events: dict[tuple[int, ...], list[str]] = {}
    for scenario, path in DEMAND.items():
        events.setdefault(path[:periods_seen], []).append(scenario)
    for event in events.values():
        variable.adapt(event)

def lot_sizing():
    model = dro.Model(list(DEMAND))
    periods = range(len(PRODUCTION_BOUND))
    demand = model.rvar(len(periods), name="demand")
    distribution = model.ambiguity()
    distribution.probset(model.p == 0.25)
    for scenario, path in DEMAND.items():
        distribution[scenario].suppset(demand == np.array(path))

    production = [model.dvar(vtype="I", name=f"production_{t + 1}") for t in periods]
    inventory = [model.dvar(vtype="I", name=f"inventory_{t + 1}") for t in periods]
    setup = [model.dvar(vtype="B", name=f"setup_{t + 1}") for t in periods]
    for t in periods:
        adapt_to_history(production[t], t)
        adapt_to_history(setup[t], t)
        adapt_to_history(inventory[t], t + 1)

    cost = sum(
        SETUP_COST[t] * setup[t]
        + UNIT_COST[t] * production[t]
        + HOLDING_COST[t] * inventory[t]
        for t in periods
    )
    model.minsup(E(cost), distribution)

    for t in periods:
        opening = 0 if t == 0 else inventory[t - 1]
        model.st(
            inventory[t] == opening + production[t] - demand[t],
            inventory[t] >= 0,
            setup[t] <= production[t],
            production[t] <= PRODUCTION_BOUND[t] * setup[t],
        )
    return model, production, inventory, setup

if __name__ == "__main__":
    model, *_ = lot_sizing()
    model.solve()
    print(f"Optimal expected cost: {model.get():.3f}")