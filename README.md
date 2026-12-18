# Electronic companion: A survey of AMLs in stochastic programming

![Author](https://img.shields.io/badge/Author-Roberto_Rossi-blue.svg)
[![License: CC BY 4.0](https://img.shields.io/badge/License-CC_BY_4.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)
![Date](https://img.shields.io/badge/Date-2026--12--18-blue.svg)
[![arXiv](https://img.shields.io/badge/arXiv-2612.28591-B31B1B.svg)](https://arxiv.org/abs/2612.28591)

This repository accompanies Roberto Rossi's survey, [“A survey of AMLs in
stochastic programming”](https://arxiv.org/abs/2612.28591). The paper reviews
algebraic modelling languages (AMLs) for stochastic programming and compares
how they represent uncertainty, decision stages and nonanticipativity, and how
they solve models. Its running example is a stochastic lot-sizing problem,
modelled in twelve approaches.

The repository collects the example models, data, and supporting artifacts
used by the survey. It is not a single application or a unified build: each
example has its own language, solver, and setup requirements.

## Repository contents

- [`inventory/`](inventory/) contains the stochastic lot-sizing models and
  representations. Examples cover AIMMS, GAMS and GAMS-EMP, LINGO, LINDO API,
  OPL, PySP, RSOME, SAMPL, SDDP.jl, SML, SMPS, StochOptFormat,
  StochasticPrograms.jl, XPRESS-SP, and Java/JSDP. Some formats and OPL-based
  variants are kept in separate directories.
- [`knapsack/`](knapsack/) contains supplementary knapsack examples for GAMS,
  OPL, and Stochastic PyOPL.

The companion [SMPS repository](https://github.com/gwr3n/smps) provides Python
utilities for parsing SMPS files and constructing deterministic equivalents
with Gurobi. It also includes the stochastic lot-sizing example and
instructions for running it; this repository contains the example's
[SMPS files](inventory/SMPS/) alongside its other formulations.

## Running the examples

Start with the `README.md` in the relevant subdirectory for prerequisites and
commands. Run commands from the directory specified there. Requirements vary:
some examples need language-specific packages, external solver installations,
or vendor-provided commercial software and licenses. In particular, consult
the [LINGO instructions](inventory/LINGO/README.md) and
[LINDO API instructions](inventory/LINDO/README.md) for obtaining their
Linux distributions. Their Docker images target Linux/AMD64, so Docker must
support that platform; the host can be Linux, macOS, or Windows. Commands use
standard executable names, so add installed tools to `PATH` or substitute
their full paths. For Python, use the launcher available on your system (for
example, `python`, `python3`, or `py -3`).



