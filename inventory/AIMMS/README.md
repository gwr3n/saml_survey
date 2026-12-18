# AIMMS stochastic lot-sizing example

This folder contains the AIMMS version of the stochastic lot-sizing example
from the repository's [survey companion](../../README.md). The model defines
four equally likely demand scenarios and assigns production and setup decisions
to stages to represent the information available when decisions are made.

## Requirements

- AIMMS with support for stochastic programming. The project file declares
  AIMMS 26.4.3; the included run output records verification with AIMMS
  27.1.2.1 and CPLEX 22.1.
- A compatible solver available to AIMMS.

## Run

1. Open `StochasticLotSizing.aimms` in AIMMS. It loads the project under
   `MainProject/`.
2. In the AIMMS model explorer, execute the `MainExecution` procedure.
3. Check the AIMMS listing or output window for `ExpectedCost`; it should be
   **556.625**.

The project loads `MainProject/stochastic_lot_sizing.ams`, which displays the
expected objective value. The alternate
`MainProject/stochastic_lot_sizing_print.ams` procedure also writes the
scenario-by-scenario production, setup, and inventory decisions to the
`Stochastic lot-sizing results` output file. That file is included as a
reference run.
