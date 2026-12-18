# Stochastic knapsack for PyOPL

This model is a design sketch for stochastic-programming features proposed for
PyOPL. It illustrates random item weights from `MultivariateNormal(mu, Sigma)`,
a `stages` declaration, and an expected shortage penalty using `E[...]` and
`maxl(...)`. The current PyOPL compiler does not support these stochastic
constructs, so this model cannot be compiled or solved with PyOPL.
