# GAMS EMP lot sizing

Run from this directory with a GAMS installation that includes the DE solver:

```sh
gams stochastic_lot_sizing.gms
```

DE generates four demand paths. The listing reports the demand and production
for each path. The optimal expected cost is **556.625**, verified with
GAMS 54.7.0 using DE and CPLEX.

To reproduce the result, install a full GAMS distribution for your operating
system that includes the DE solver and make the `gams` executable available
on `PATH`. You also need a compatible solver (CPLEX was used for the reported
result) and an applicable GAMS license. The GAMS runtime bundled with GAMSPy
does not include DE.
