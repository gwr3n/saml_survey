$include lot_sizing_data.gms

Alias (t, k);

Parameter remainingDemand(t);
remainingDemand(t) = sum(k$(ord(k) >= ord(t)), demand(k));

Integer Variables production(t), inventory(t);
Binary Variable setup(t);
Variable totalCost;

Equations
    Objective
    FirstPeriodBalance
    InventoryBalance(t)
    SetupProductionUpperBound(t)
    SetupProductionLowerBound(t);

Objective..
    totalCost =e= sum(t,
        setupCost(t) * setup(t)
      + unitCost(t) * production(t)
      + holdingCost(t) * inventory(t));

FirstPeriodBalance..
    inventory('1') =e= initialInventory + production('1') - demand('1');

InventoryBalance(t)$(ord(t) > 1)..
    inventory(t) =e= inventory(t-1) + production(t) - demand(t);

SetupProductionUpperBound(t)..
    production(t) =l= remainingDemand(t) * setup(t);

SetupProductionLowerBound(t)..
    setup(t) =l= production(t);

Model lot_sizing / all /;
Solve lot_sizing using mip minimizing totalCost;
