// Indexes and Ranges
int T = ...;
range Periods = 1..T;
range Stages = 1..(T + 1);

// Parameters
int initialInventory = ...;
float setupCost[Periods] = ...;
float unitCost[Periods] = ...;
float holdingCost[Periods] = ...;
int productionBound[Periods] = ...;
random int demand[Periods] = ...;

// Decision variables
dvar int+ production[Periods];
dvar int+ inventory[Stages];
dvar boolean setup[Periods];

// Stage structure (i.e. filtration)
stages = [<{inventory[t], production[t], setup[t]}, {demand[t]}> | t in Periods,
          <{inventory[T + 1]}, {}>];

minimize E[sum(t in Periods) (
  setupCost[t] * setup[t] +
  unitCost[t] * production[t] +
  holdingCost[t] * inventory[t + 1]
)];

subject to {
  inventory[1] == initialInventory;

  forall(t in Periods) {
    inventory[t] + production[t] - demand[t] == inventory[t + 1];
    production[t] <= productionBound[t] * setup[t];
    setup[t] <= production[t];
  }
}
