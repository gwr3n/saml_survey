import java.util.ArrayList;
import java.util.List;

import jsdp.sdp.impl.univariate.BackwardRecursionImpl;
import jsdp.sdp.impl.univariate.StateDescriptorImpl;

public class Validate {
    public static void main(String[] args) {
        BackwardRecursionImpl recursion = StochasticLotSizing.lotSizing();
        recursion.runBackwardRecursion();
        double expected = recursion.getExpectedCost(0);
        if (Math.abs(expected - 556.625) > 1e-6)
            throw new AssertionError("Unexpected optimal cost: " + expected);

        // Follow the optimal policy along every path of equally likely demands.
        List<double[]> paths = new ArrayList<>();
        paths.add(new double[0]);
        for (double[] values : StochasticLotSizing.DEMAND) {
            List<double[]> extended = new ArrayList<>();
            for (double[] path : paths)
                for (double value : values) {
                    double[] longer = java.util.Arrays.copyOf(path, path.length + 1);
                    longer[path.length] = value;
                    extended.add(longer);
                }
            paths = extended;
        }

        double policyCost = 0;
        for (double[] path : paths) {
            double stock = 0, cost = 0;
            StringBuilder plan = new StringBuilder();
            for (int t = 0; t < path.length; t++) {
                double production = recursion
                    .getOptimalAction(new StateDescriptorImpl(t, stock)).getAction();
                stock += production - path[t];
                if (stock < 0) throw new AssertionError("Shortage on path " + plan);
                cost += StochasticLotSizing.cost(t, production, stock);
                plan.append(String.format("%.0f ", production));
            }
            System.out.printf("Demand %s -> production %scost %.3f%n",
                java.util.Arrays.toString(path), plan, cost);
            policyCost += cost / paths.size();
        }
        if (Math.abs(policyCost - expected) > 1e-6)
            throw new AssertionError("Policy cost " + policyCost + " differs from " + expected);
        System.out.printf("Expected cost: %.3f%n", expected);
    }
}
