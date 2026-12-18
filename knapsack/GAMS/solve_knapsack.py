"""Solve the knapsack instance from knapsack.gms with GAMSPy."""

import gamspy as gp


container = gp.Container()
items = gp.Set(container, name="i", records=["1", "2", "3", "4", "5"])
weight = gp.Parameter(
    container,
    name="weight",
    domain=items,
    records=[("1", 2), ("2", 3), ("3", 4), ("4", 5), ("5", 5)],
)
value = gp.Parameter(
    container,
    name="value",
    domain=items,
    records=[("1", 2), ("2", 3), ("3", 4), ("4", 5), ("5", 5)],
)
capacity = gp.Parameter(container, name="capacity", records=10)
take = gp.Variable(
    container,
    name="Take",
    domain=items,
    type=gp.VariableType.BINARY,
)
weight_capacity = gp.Equation(
    container,
    name="WeightCapacity",
    definition=gp.Sum(items, weight[items] * take[items]) <= capacity,
)

model = gp.Model(
    container,
    name="knapsack",
    equations=[weight_capacity],
    problem=gp.Problem.MIP,
    sense=gp.Sense.MAX,
    objective=gp.Sum(items, value[items] * take[items]),
)
model.solve()

if take.records is None:
    raise SystemExit("GAMSPy did not return variable records.")

selected = take.records.loc[take.records["level"] > 0.5, "i"].tolist()
print(f"Objective value: {model.objective_value}")
print(f"Selected items: {selected}")
