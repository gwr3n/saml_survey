/*
  0-1 Knapsack

  Select items to maximize total value without exceeding the knapsack's
  weight capacity. Each item is either selected or not selected.
*/

// Number of items and their index set.
int N = ...;
range Items = 1..N;

// Input data for each item and the total weight capacity.
float weight[Items] = ...;
float value[Items] = ...;
float capacity = ...;

// Take[i] is 1 when item i is selected, and 0 otherwise.
dvar boolean Take[Items];

// Maximize the value of the selected items.
maximize TotalValue:
  sum(i in Items) value[i] * Take[i];

subject to {
  // The selected items must fit within the knapsack's capacity.
  WeightCapacity:
    sum(i in Items) weight[i] * Take[i] <= capacity;
}
