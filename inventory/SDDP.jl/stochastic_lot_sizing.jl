using HiGHS, JuMP, SDDP

# Each node observes the preceding period's demand before choosing production.
const DEMAND = ([0], [20], [10, 15], [20, 25], [10], [20])
const SETUP_COST = (100, 90, 110, 80, 95)
const UNIT_COST = (4.0, 4.2, 3.8, 4.1, 3.9)
const HOLDING_COST = (0.5, 0.6, 0.4, 0.7, 0.5)
const PRODUCTION_BOUND = (90, 70, 55, 30, 20)

function lot_sizing()
    return SDDP.LinearPolicyGraph(;
        stages = length(DEMAND), lower_bound = 0.0, optimizer = HiGHS.Optimizer,
    ) do node, s
        @variable(node, stock >= 0, Int, SDDP.State, initial_value = 0)
        @variable(node, demand)
        SDDP.parameterize(node, DEMAND[s]) do observed
            fix(demand, observed)
        end

        @expression(node, closing, stock.in - demand)
        holding = s == 1 ? 0.0 : HOLDING_COST[s - 1] * closing

        if s <= length(PRODUCTION_BOUND)
            @variable(node, production >= 0, Int)
            @variable(node, setup, Bin)
            @constraint(node, setup <= production)
            @constraint(node, production <= PRODUCTION_BOUND[s] * setup)
            @constraint(node, stock.out == closing + production)
            # Ensure that the next node can meet demand before it can produce.
            @constraint(node, stock.out >= maximum(DEMAND[s + 1]))
            @stageobjective(node, holding + UNIT_COST[s] * production + SETUP_COST[s] * setup)
        else
            @constraint(node, stock.out == closing)
            @stageobjective(node, holding)
        end
    end
end
