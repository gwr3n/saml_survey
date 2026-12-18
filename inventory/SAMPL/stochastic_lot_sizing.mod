set Periods := 1..5;
set ClosingStages := 2..6;
scenarioset Scenarios := 1..4;
tree DemandTree := bundles {
    (1,1),
    (2,1),
    (3,1), (3,3),
    (4,1), (4,2), (4,3), (4,4),
    (5,1), (5,2), (5,3), (5,4),
    (6,1), (6,2), (6,3), (6,4) };

param initialInventory := 0;
param setupCost{Periods} >= 0;
param unitCost{Periods} >= 0;
param holdingCost{Periods} >= 0;
param productionBound{Periods} >= 0;
random param demand{ClosingStages, Scenarios} >= 0;
probability param probabilityWeight{Scenarios} := 1/card(Scenarios);

suffix stage IN;
var production{t in Periods, Scenarios} integer >= 0, suffix stage t;
var setup{t in Periods, Scenarios} binary, suffix stage t;
var inventory{t in Periods, Scenarios} integer >= 0, suffix stage t+1;

minimize ExpectedCost:
    sum{s in Scenarios} probabilityWeight[s] * sum{t in Periods} (
        setupCost[t]*setup[t,s] + unitCost[t]*production[t,s]
        + holdingCost[t]*inventory[t,s]);

subject to Balance{t in Periods, s in Scenarios}:
    (if t = 1 then initialInventory else inventory[t-1,s])
    + production[t,s] - demand[t+1,s] = inventory[t,s];

subject to SetupUpper{t in Periods, s in Scenarios}:
    production[t,s] <= productionBound[t]*setup[t,s];

subject to SetupLower{t in Periods, s in Scenarios}:
    setup[t,s] <= production[t,s];
