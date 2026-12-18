// Illustrative Stage 1 syntax; stochastic declarations are not yet implemented.
int N = ...;
range Items = 1..N;
int value[Items] = ...;
float C = ...;
float penalty = 2;

float mu[Items] = ...;
float Sigma[Items][Items] = ...;
random float weight[Items] = ...;
dvar boolean x[Items];
dexpr float shortage = E[maxl(sum(i in Items) weight[i] * x[i] - C, 0)];
stages = [<{x[i] | i in Items}, {weight[i] | i in Items}>];

maximize sum(i in Items) value[i] * x[i] - penalty * shortage;
subject to {
  shortage >= 0;
}
