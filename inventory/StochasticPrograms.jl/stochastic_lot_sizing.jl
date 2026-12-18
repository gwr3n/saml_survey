using GLPK, StochasticPrograms

const DEMAND_2 = (10, 15)
const DEMAND_3 = (20, 25)
const SETUP_COST = (100, 90, 110, 80, 95)
const UNIT_COST = (4.0, 4.2, 3.8, 4.1, 3.9)
const HOLDING_COST = (0.5, 0.6, 0.4, 0.7, 0.5)
const PRODUCTION_BOUND = (90, 70, 55, 30, 20)

lot_sizing = @stochastic_model begin
    @stage 1 begin
        @decision(model, early_production[1:2] >= 0, Int)
        @decision(model, early_setup[1:2], Bin)
        @decision(model, production_3[DEMAND_2] >= 0, Int)
        @decision(model, setup_3[DEMAND_2], Bin)

        @constraint(model, [t in 1:2], early_setup[t] <= early_production[t])
        @constraint(model, [t in 1:2], early_production[t] <= PRODUCTION_BOUND[t] * early_setup[t])
        @constraint(model, [d in DEMAND_2], setup_3[d] <= production_3[d])
        @constraint(model, [d in DEMAND_2], production_3[d] <= PRODUCTION_BOUND[3] * setup_3[d])
        @objective(model, Min, sum(SETUP_COST[t] * early_setup[t] +
            UNIT_COST[t] * early_production[t] for t in 1:2))
    end

    @stage 2 begin
        @uncertain demand_2 demand_3
        @recourse(model, late_production[4:5] >= 0, Int)
        @recourse(model, late_setup[4:5], Bin)
        @recourse(model, inventory[1:5] >= 0, Int)

        demand = (20, demand_2, demand_3, 10, 20)
        production = (early_production[1], early_production[2], production_3[demand_2],
            late_production[4], late_production[5])
        @constraint(model, inventory[1] == production[1] - demand[1])
        @constraint(model, [t in 2:5], inventory[t] == inventory[t-1] + production[t] - demand[t])
        @constraint(model, [t in 4:5], late_setup[t] <= late_production[t])
        @constraint(model, [t in 4:5], late_production[t] <= PRODUCTION_BOUND[t] * late_setup[t])

        @objective(model, Min, SETUP_COST[3] * setup_3[demand_2] +
            UNIT_COST[3] * production_3[demand_2] +
            sum(SETUP_COST[t] * late_setup[t] + UNIT_COST[t] * late_production[t] for t in 4:5) +
            sum(HOLDING_COST[t] * inventory[t] for t in 1:5))
    end
end

# Each combination of the two independent observations has probability 0.25.
paths = [Scenario(demand_2 = d2, demand_3 = d3, probability = 0.25)
    for d2 in DEMAND_2 for d3 in DEMAND_3]
program = instantiate(lot_sizing, paths; instantiation = Deterministic(), optimizer = GLPK.Optimizer)
optimize!(program)
termination_status(program) == MOI.OPTIMAL || error("Solve failed: $(termination_status(program))")
println("Optimal expected cost: ", objective_value(program))
