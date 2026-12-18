$include knapsack_data.gms

Binary Variable Take(i);
Variable TotalValue;

Equations
    Objective
    WeightCapacity;

Objective..
    TotalValue =e= sum(i, value(i) * Take(i));

WeightCapacity..
    sum(i, weight(i) * Take(i)) =l= capacity;

Model knapsack / all /;
Solve knapsack using mip maximizing TotalValue;
