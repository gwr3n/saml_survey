# RSOME lot sizing

With the workspace virtual environment active, run these commands from this
directory:

```sh
python -m pip install -r requirements.txt
python stochastic_lot_sizing.py
```

The model fixes the four demand paths and their probabilities. RSOME's
default MILP solver uses SciPy and HiGHS. The optimal expected cost is
**556.625**, verified with RSOME 1.3.1 and SciPy 1.18.1.
