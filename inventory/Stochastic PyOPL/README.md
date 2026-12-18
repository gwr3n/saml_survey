# Stochastic lot sizing for PyOPL

This model is a design sketch for stochastic-programming features proposed for
PyOPL. It uses random demand with `pmf(...)`, a `stages` declaration, and an
expected-value objective (`E[...]`). The current PyOPL compiler does not support
these constructs, so this model cannot be compiled or solved with PyOPL.