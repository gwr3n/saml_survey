import pyomo.environ as pyo


DEMAND = {
    "hh": (20, 15, 25, 10, 20),
    "hl": (20, 15, 20, 10, 20),
    "lh": (20, 10, 25, 10, 20),
    "ll": (20, 10, 20, 10, 20),
}
SETUP_COST = (100, 90, 110, 80, 95)
UNIT_COST = (4.0, 4.2, 3.8, 4.1, 3.9)
HOLDING_COST = (0.5, 0.6, 0.4, 0.7, 0.5)
PRODUCTION_BOUND = (90, 70, 55, 30, 20)


def pysp_instance_creation_callback(_scenario_tree, scenario_name, _node_names):
    demand = DEMAND[scenario_name]
    m = pyo.ConcreteModel()
    m.periods = pyo.RangeSet(1, 5)
    m.stages = pyo.RangeSet(1, 6)
    m.production = pyo.Var(m.periods, domain=pyo.NonNegativeIntegers)
    m.inventory = pyo.Var(m.periods, domain=pyo.NonNegativeIntegers)
    m.setup = pyo.Var(m.periods, domain=pyo.Binary)

    @m.Constraint(m.periods)
    def balance(m, t):
        opening = 0 if t == 1 else m.inventory[t - 1]
        return m.inventory[t] == opening + m.production[t] - demand[t - 1]

    @m.Constraint(m.periods)
    def production_limit(m, t):
        return m.production[t] <= PRODUCTION_BOUND[t - 1] * m.setup[t]

    @m.Constraint(m.periods)
    def minimum_production(m, t):
        return m.setup[t] <= m.production[t]

    @m.Expression(m.stages)
    def stage_cost(m, s):
        # Charge closing stock when demand is known, one stage after production.
        cost = 0
        if s in m.periods:
            cost += SETUP_COST[s - 1] * m.setup[s] + UNIT_COST[s - 1] * m.production[s]
        if s > 1:
            cost += HOLDING_COST[s - 2] * m.inventory[s - 1]
        return cost

    m.total_cost = pyo.Objective(expr=sum(m.stage_cost[s] for s in m.stages))
    return m
