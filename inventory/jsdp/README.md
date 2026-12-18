# jsdp lot sizing

Requires a JDK (17 or later) and Maven. From this directory, run the model:

```sh
mvn -q compile exec:java
```

and the validation, which follows the optimal policy along the four equally
likely demand paths:

```sh
mvn -q compile exec:java -Dexec.mainClass=Validate
```

The model is a stochastic dynamic program. The state is the stock at the start
of a period, the action is the production quantity, and the demand of each
period is an independent discrete distribution. The library enumerates all
states from 0 to 90 units and applies backward recursion. Stock after
production must cover the highest possible demand, which forbids shortages.
jsdp logs its progress at INFO level.

The optimal expected cost is **556.625**. The policy produces 85 units in
period 1, and 5 more units in period 4 when demand in periods 2 and 3 is 15 and 25. Verified with jsdp 1.0.3 and OpenJDK 25.0.2.
