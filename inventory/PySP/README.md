# PySP lot sizing

[ReferenceModel.py](./ReferenceModel.py) builds a Pyomo model for each demand
path. [ScenarioStructure.dat](./ScenarioStructure.dat) defines the tree, branch
probabilities, and stage assignments. There are four paths, each with
probability 0.25. The tree branches after demand in periods 2 and 3 is known.

For Python 3.13, install the tested versions in the active environment:

```sh
python -m pip install 'PySP @ git+https://github.com/Pyomo/pysp.git@98dbc9f6d500b0b2485a89bb22813e6c51b64411' 'Pyomo==6.8.0' 'zombie-imp==0.0.4'
```

On this setup, `runef` fails during option registration. Use PySP's
extensive-form API instead. With the CPLEX executable on `PATH`, run the
following Python code from this directory. To avoid shell-specific inline
script syntax, save it as `solve_pysp.py` and invoke it with your Python
launcher (for example, `python solve_pysp.py` or `py -3 solve_pysp.py`):

```python
import pyomo.environ as pyo
from pysp.ef import create_ef_instance
from pysp.scenariotree.instance_factory import ScenarioTreeInstanceFactory

with ScenarioTreeInstanceFactory('.', '.') as factory:
    tree = factory.generate_scenario_tree()
    tree.validate()
    tree.linkInInstances(factory.construct_instances_for_scenario_tree(tree))
    model = create_ef_instance(tree)
    pyo.assert_optimal_termination(pyo.SolverFactory('cplex').solve(model))
    objective = next(model.component_data_objects(pyo.Objective, active=True))
    print(f'Optimal expected cost: {pyo.value(objective):.3f}')
```

The optimal expected cost is **556.625**.
