## Solve with Gurobi

The Gurobi command-line solver can read and solve the MPS file directly. Install
Gurobi and make a valid license available. From this directory, run:

```bash
gurobi_cl lot_sizing.mps
```

With Gurobi 14.0.0, the run finds an optimal solution with objective value
**554**.
