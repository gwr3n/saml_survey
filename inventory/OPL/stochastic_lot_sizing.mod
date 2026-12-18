// Scenario-indexed stochastic extension of the Wagner-Whitin lot-sizing model.
tuple HistoryLink {
  int period;
  string scenario1;
  string scenario2;
}

{string} Scenarios = ...;
{HistoryLink} Linked = ...;

int T = ...;
range Periods = 1..T;

int demand[Periods][Scenarios] = ...;
float probability[Scenarios] = ...;
float setupCost[Periods] = ...;
float unitCost[Periods] = ...;
float holdingCost[Periods] = ...;
int initialInventory = ...;
int productionBound[Periods] = ...;

dvar int+ production[Periods][Scenarios];
dvar int+ inventory[Periods][Scenarios];
dvar boolean setup[Periods][Scenarios];

minimize
  sum(s in Scenarios) probability[s] *
    sum(t in Periods) (
      setupCost[t] * setup[t][s] +
      unitCost[t] * production[t][s] +
      holdingCost[t] * inventory[t][s] );

subject to {
  forall(s in Scenarios) {
    FirstPeriodBalance:
      inventory[1][s] == initialInventory + production[1][s] - demand[1][s];

    forall(t in 2..T)
      InventoryBalance:
        inventory[t][s] == inventory[t-1][s] + production[t][s] - demand[t][s];
  }

  forall(t in Periods, s in Scenarios) {
    SetupProductionUpperBound:
      production[t][s] <= productionBound[t] * setup[t][s];

    SetupProductionLowerBound:
      setup[t][s] <= production[t][s];
  }

  forall(link in Linked) {
    LockSetup:
      setup[link.period][link.scenario1] == setup[link.period][link.scenario2];

    LockProduction:
      production[link.period][link.scenario1] == production[link.period][link.scenario2];
  }
}