## GAMS lot sizing

The stochastic lot-sizing instance was solved with **GAMSPy 1.30.2**. GAMSPy
used the bundled GAMS 54.7.0 runtime to run `lot_sizing.gms` and report the
optimal production and inventory decisions.

With GAMSPy installed in your active Python environment, run the model from
this directory using that environment's Python command (for example,
`python`, `python3`, or `py -3`):

```sh
python solve_inventory.py
```
