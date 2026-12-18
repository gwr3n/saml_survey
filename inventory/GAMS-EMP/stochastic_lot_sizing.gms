$include ../GAMS/lot_sizing_data.gms

Parameter productionBound(t) /1 90, 2 70, 3 55, 4 30, 5 20/;

Integer Variables production(t), inventory(t);
Binary Variable setup(t);
Variable totalCost;

Equations objective, balance(t), upperLink(t), lowerLink(t);

objective..
    totalCost =e= sum(t, setupCost(t) * setup(t)
                       + unitCost(t) * production(t)
                       + holdingCost(t) * inventory(t));

balance(t)..
    inventory(t) =e= initialInventory$(ord(t) = 1)
                     + inventory(t-1) + production(t) - demand(t);

upperLink(t).. production(t) =l= productionBound(t) * setup(t);
lowerLink(t).. setup(t) =l= production(t);

Model lotSizing /all/;

File empInfo / '%emp.info%' /;
put empInfo;
$include emp_annotations.inc
putclose empInfo;

Set sc /s1*s4/;
Parameters
    scenarioDemand(sc,t)
    scenarioProduction(sc,t)
    scenarioInfo(sc,*) / #sc.prob 0 /;
Set dict /
    sc         .scenario. ''
    demand     .randvar . scenarioDemand
    production .level   . scenarioProduction
    ''         .opt     . scenarioInfo /;

option emp = de, optCr = 0;
solve lotSizing using emp minimizing totalCost scenario dict;
display totalCost.l, scenarioDemand, scenarioProduction, scenarioInfo;
