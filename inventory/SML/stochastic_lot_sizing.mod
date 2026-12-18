param T integer >= 1;
set Periods := 1..T;
set Stages ordered := 1..T+1;
set Nodes;
param conditionalProbability{Nodes} >= 0, <= 1;
param parent{Nodes} symbolic;
param demand{Nodes} integer >= 0;

param initialInventory integer >= 0;
param setupCost{Periods} >= 0;
param unitCost{Periods} >= 0;
param holdingCost{Periods} >= 0;
param productionBound{Periods} integer >= 0;

block LotSizing stochastic using (n in Nodes, conditionalProbability,
                                 parent, t in Stages): {
    # At stage t, inventory is the stock before period t demand.
    var inventory integer >= 0;

    stages {1}: {
        subject to InitialStock: inventory = initialInventory;
    }

    stages {1..T}: {
        var production integer >= 0;
        var setup binary;

        subject to SetupUpper: production <= productionBound[t] * setup;
        subject to SetupLower: setup <= production;
    }

    stages {2..T+1}: {
        subject to Balance:
            inventory = ancestor(1).inventory + ancestor(1).production - demand[n];

        # Charge the previous period's costs here. SML weights each node's term.
        minimize ExpectedCost:
            setupCost[t-1] * ancestor(1).setup
            + unitCost[t-1] * ancestor(1).production
            + holdingCost[t-1] * inventory;
    }
}
