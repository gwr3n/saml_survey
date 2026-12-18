## Solve with IBM ILOG CPLEX OPL

Install IBM ILOG CPLEX Optimization Studio 22.1.1 for your operating system.
Make the OPL command-line executable (`oplrun` or `oplrun.exe`) available on
your `PATH`, or invoke it using its full path. From this directory, run either
model with its data file:

```
oplrun lot_sizing.mod lot_sizing.dat
```

The deterministic model has an optimal objective value of **554**.

```
oplrun stochastic_lot_sizing.mod stochastic_lot_sizing.dat
```

The stochastic model has an optimal objective value of **556.625**.
