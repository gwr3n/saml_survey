// Historical Stochastic OPL syntax, following Tarim et al. (2006).
int T = 5;
range Periods [1..T];
range Stages [1..T+1];

int initialInventory = 0;
float setupCost[Periods] = [100, 90, 110, 80, 95];
float unitCost[Periods] = [4.0, 4.2, 3.8, 4.1, 3.9];
float holdingCost[Periods] = [0.5, 0.6, 0.4, 0.7, 0.5];
int productionBound[Periods] = [90, 70, 55, 30, 20];

stoch int demand[Periods] = [
  <20 (1.0)>,
  <15 (0.5), 10 (0.5)>,
  <25 (0.5), 20 (0.5)>,
  <10 (1.0)>,
  <20 (1.0)>
];

// Production precedes demand; inventory[t+1] is period-t closing stock.
var int+ production[Periods] in 0..maxint;
var int+ inventory[Stages] in 0..maxint;
var int setup[Periods] in 0..1;

minimize expected(
  sum(t in Periods) (
    setupCost[t]*setup[t] +
    unitCost[t]*production[t] +
    holdingCost[t]*inventory[t+1]
  )
)
subject to {
  inventory[1] = initialInventory;

  forall(t in Periods) {
    inventory[t] + production[t] - demand[t] = inventory[t+1];
    production[t] <= productionBound[t]*setup[t];
    setup[t] <= production[t];
  };
};
