#include <stdio.h>
#include <stdlib.h>

#include "lindo.h"

enum { PERIODS = 5, CORE_COLUMNS = 3 * PERIODS };

static int check(pLSenv env, int code, const char *operation)
{
    if (!code)
        return 1;

    char message[LS_MAX_ERROR_MESSAGE_LENGTH] = "";
    if (env)
        LSgetErrorMessage(env, code, message);
    fprintf(stderr, "%s failed (LINDO error %d): %s\n", operation, code, message);
    return 0;
}

static int solve(pLSenv env, pLSmodel model)
{
    int columns, scenarios;
    if (!check(env, LSreadSMPSFile(model, "lot_sizing.cor", "lot_sizing.tim",
                                   "lot_sizing.sto", LS_UNFORMATTED_MPS), "Read SMPS") ||
        !check(env, LSgetStocInfo(model, LS_IINFO_STOC_NUM_SCENARIOS, 0, &scenarios),
               "Get scenario count") ||
        !check(env, LSgetStocInfo(model, LS_IINFO_STOC_NUM_COLS_CORE, 0, &columns),
               "Get core column count"))
        return 0;

    if (columns != CORE_COLUMNS || scenarios != 4) {
        fprintf(stderr, "Unexpected model dimensions: %d core columns, %d scenarios\n",
                columns, scenarios);
        return 0;
    }

    int production[PERIODS], setup[PERIODS], inventory[PERIODS];
    for (int t = 0; t < PERIODS; ++t) {
        char x[] = {'X', '1' + t, '\0'};
        char y[] = {'Y', '1' + t, '\0'};
        char i[] = {'I', '1' + t, '\0'};
        if (!check(env, LSgetVariableIndex(model, x, &production[t]), x) ||
            !check(env, LSgetVariableIndex(model, y, &setup[t]), y) ||
            !check(env, LSgetVariableIndex(model, i, &inventory[t]), i))
            return 0;
    }

    int status;
    if (!check(env, LSsetModelIntParameter(model, LS_IPARAM_STOC_DETEQ_TYPE,
                                           LS_DETEQ_IMPLICIT), "Select implicit equivalent") ||
        !check(env, LSsetModelIntParameter(model, LS_IPARAM_STOC_METHOD,
                                           LS_METHOD_STOC_DETEQ), "Select exact solve method") ||
        !check(env, LSsetModelIntParameter(model, LS_IPARAM_STOC_CALC_EVPI, 0), "Disable EVPI") ||
        !check(env, LSsolveSP(model, &status), "Solve stochastic model"))
        return 0;

    if (status != LS_STATUS_OPTIMAL) {
        fprintf(stderr, "Expected an optimal solution; solver status: %d\n", status);
        return 0;
    }

    double expected, bound;
    if (!check(env, LSgetStocInfo(model, LS_DINFO_STOC_EVOBJ, 0, &expected),
               "Get expected cost") ||
        !check(env, LSgetStocInfo(model, LS_DINFO_STOC_EVOBJ_LB, 0, &bound),
               "Get expected cost lower bound"))
        return 0;

    puts("scenario,probability,period,setup,production,inventory,scenario_cost");
    for (int s = 0; s < scenarios; ++s) {
        char name[256];
        double values[CORE_COLUMNS], cost, probability;
        if (!check(env, LSgetScenarioName(model, s, name), "Get scenario name") ||
            !check(env, LSgetScenario(model, s, NULL, NULL, &probability, NULL,
                                      NULL, NULL, NULL, NULL, NULL), "Get scenario probability") ||
            !check(env, LSgetScenarioPrimalSolution(model, s, values, &cost),
                   "Get scenario solution"))
            return 0;

        for (int t = 0; t < PERIODS; ++t)
            printf("%s,%.6f,%d,%.6f,%.6f,%.6f,%.6f\n", name, probability, t + 1,
                   values[setup[t]], values[production[t]], values[inventory[t]], cost);
    }
    printf("Solver status: optimal\nExpected cost: %.6f\nLower bound: %.6f\n",
           expected, bound);
    return 1;
}

int main(void)
{
    char *license = getenv("LINDOAPI_LICENSE_FILE");
    if (!license || !*license) {
        fputs("Set LINDOAPI_LICENSE_FILE to a valid LINDO API license file.\n", stderr);
        return EXIT_FAILURE;
    }

    char key[1024];
    if (!check(NULL, LSloadLicenseString(license, key), "Read LINDO API license file"))
        return EXIT_FAILURE;

    int code;
    pLSenv env = LScreateEnv(&code, key);
    if (!check(env, code, "Create LINDO API environment"))
        return EXIT_FAILURE;

    char version[256], date[256];
    LSgetVersionInfo(version, date);
    printf("LINDO API %s\n", version);

    pLSmodel model = LScreateModel(env, &code);
    int ok = check(env, code, "Create LINDO API model") && solve(env, model);
    if (model && !check(env, LSdeleteModel(&model), "Delete LINDO API model"))
        ok = 0;
    if (!check(NULL, LSdeleteEnv(&env), "Delete LINDO API environment"))
        ok = 0;
    return ok ? EXIT_SUCCESS : EXIT_FAILURE;
}
