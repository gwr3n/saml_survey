Sets
    t "planning periods" /1*5/;

Parameters
    demand(t)      /1 20, 2 15, 3 25, 4 10, 5 20/
    setupCost(t)   /1 100, 2 90, 3 110, 4 80, 5 95/
    unitCost(t)    /1 4.0, 2 4.2, 3 3.8, 4 4.1, 5 3.9/
    holdingCost(t) /1 0.5, 2 0.6, 3 0.4, 4 0.7, 5 0.5/;

Scalar initialInventory /0/;
