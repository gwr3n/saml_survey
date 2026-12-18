import java.util.ArrayList;
import java.util.Arrays;
import java.util.function.Function;

import jsdp.sdp.Action;
import jsdp.sdp.HashType;
import jsdp.sdp.ImmediateValueFunction;
import jsdp.sdp.RandomOutcomeFunction;
import jsdp.sdp.Recursion.OptimisationDirection;
import jsdp.sdp.State;
import jsdp.sdp.impl.univariate.ActionImpl;
import jsdp.sdp.impl.univariate.BackwardRecursionImpl;
import jsdp.sdp.impl.univariate.SamplingScheme;
import jsdp.sdp.impl.univariate.StateImpl;
import umontreal.ssj.probdist.DiscreteDistribution;
import umontreal.ssj.probdist.Distribution;

public class StochasticLotSizing {
    // Equally likely demand values of each period, in increasing order.
    static final double[][] DEMAND = {{20}, {10, 15}, {20, 25}, {10}, {20}};
    static final double[] SETUP_COST = {100, 90, 110, 80, 95};
    static final double[] UNIT_COST = {4.0, 4.2, 3.8, 4.1, 3.9};
    static final double[] HOLDING_COST = {0.5, 0.6, 0.4, 0.7, 0.5};
    static final double MAX_STOCK = 90;

    static double stock(State state) {
        return ((StateImpl) state).getInitialState();
    }

    static double quantity(Action action) {
        return ((ActionImpl) action).getAction();
    }

    static double cost(int period, double production, double closingStock) {
        double ordering = production > 0
            ? SETUP_COST[period] + UNIT_COST[period] * production : 0;
        return ordering + HOLDING_COST[period] * closingStock;
    }

    static Distribution equallyLikely(double[] values) {
        double[] probabilities = new double[values.length];
        Arrays.fill(probabilities, 1.0 / values.length);
        return new DiscreteDistribution(values, probabilities, values.length);
    }

    static BackwardRecursionImpl lotSizing() {
        StateImpl.setStateBoundaries(1, 0, MAX_STOCK);

        Distribution[] demand = Arrays.stream(DEMAND)
            .map(StochasticLotSizing::equallyLikely)
            .toArray(Distribution[]::new);
        double[] lowest = Arrays.stream(DEMAND).mapToDouble(d -> d[0]).toArray();
        double[] highest = Arrays.stream(DEMAND)
            .mapToDouble(d -> d[d.length - 1]).toArray();

        // No shortages: stock after production covers the highest demand.
        Function<State, ArrayList<Action>> actions = s -> {
            double first = Math.max(stock(s), highest[s.getPeriod()]);
            ArrayList<Action> feasible = new ArrayList<>();
            for (double after = first; after <= MAX_STOCK; after++)
                feasible.add(new ActionImpl(s, after - stock(s)));
            return feasible;
        };

        ImmediateValueFunction<State, Action, Double> immediateCost =
            (from, action, to) ->
                cost(from.getPeriod(), quantity(action), stock(to));

        // Demand is the difference between available and closing stock.
        RandomOutcomeFunction<State, Action, Double> realisedDemand =
            (from, action, to) -> stock(from) + quantity(action) - stock(to);

        // Arguments after the actions: discount factor, then sampling settings.
        return new BackwardRecursionImpl(OptimisationDirection.MIN,
            demand, lowest, highest, immediateCost, realisedDemand,
            actions, s -> new ActionImpl(s, 0.0),
            1.0, SamplingScheme.NONE, 100, 1.0, HashType.THASHMAP);
    }

    public static void main(String[] args) {
        BackwardRecursionImpl recursion = lotSizing();
        recursion.runBackwardRecursion();
        System.out.println("Expected cost: " + recursion.getExpectedCost(0));
    }
}
