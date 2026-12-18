// Wagner-Whitin single-item lot-sizing model

int T = ...;                         // number of planning periods
range Periods = 1..T;

int demand[Periods] = ...;           // demand in each period
float setupCost[Periods] = ...;      // fixed cost if production is set up
float unitCost[Periods] = ...;       // variable production cost per unit
float holdingCost[Periods] = ...;    // cost per unit of ending inventory
int initialInventory = ...;          // inventory available before period 1

// Production and inventory are integer quantities; setup is a binary decision.
dvar int+ production[Periods];
dvar int+ inventory[Periods];
dvar boolean setup[Periods];

// Minimize setup, production, and end-of-period inventory costs.
minimize 
  sum(t in Periods) (
    setupCost[t] * setup[t] +
    unitCost[t] * production[t] +
    holdingCost[t] * inventory[t] );

subject to {
  // Inventory balance in the first period.
  FirstPeriodBalance:
    inventory[1] == initialInventory + production[1] - demand[1];

  // Carry inventory forward while meeting each period's demand.
  forall(t in 2..T)
    InventoryBalance:
      inventory[t] == inventory[t-1] + production[t] - demand[t];

  // Production is possible only when a setup is made. The bound is the
  // total remaining demand, since producing more cannot be useful here.
  forall(t in Periods)
    SetupProductionUpperBound:
      production[t] <= sum(k in t..T) demand[k] * setup[t];

  // A setup indicator is on only when at least one unit is produced.
  forall(t in Periods)
    SetupProductionLowerBound:
      setup[t] <= production[t];
}
