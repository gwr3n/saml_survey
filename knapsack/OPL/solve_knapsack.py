"""Solve the knapsack instance from knapsack.mod and knapsack.dat with DOcplex."""

from docplex.mp.model import Model
from docplex.mp.utils import DOcplexException


items = range(5)
weights = [2, 3, 4, 5, 5]
values = [2, 3, 4, 5, 5]
capacity = 10

model = Model(name="knapsack")
take = model.binary_var_dict(items, name="Take")
model.maximize(model.sum(values[i] * take[i] for i in items))
model.add_constraint(
    model.sum(weights[i] * take[i] for i in items) <= capacity,
    ctname="WeightCapacity",
)

try:
    solution = model.solve(log_output=True)
except DOcplexException as exc:
    raise SystemExit(
        "DOcplex could not find a CPLEX runtime. Install CPLEX or configure "
        "a CPLEX runtime before running this example."
    ) from exc

if solution is None:
    raise SystemExit("DOcplex did not return a solution.")

selected = [i + 1 for i in items if solution.get_value(take[i]) > 0.5]
print(f"Objective value: {solution.objective_value}")
print(f"Selected items: {selected}")
