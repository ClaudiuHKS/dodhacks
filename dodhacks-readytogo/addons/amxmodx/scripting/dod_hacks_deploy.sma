
#include <amxmodx>
#include <dodhacks>

public plugin_init()
{
    register_plugin("DoD Hacks: Deploy", "1.0.1.1", "Hattrick HKS (claudiuhks)");

    set_task(0.000001, "Task_AddAdvancedDeploy");
}

public Task_AddAdvancedDeploy()
{
    if (-1 == is_plugin_loaded("DoD: Custom Deploy"))
    {
        DoD_AddAdvancedDeploy();
    }

    else
    {
        log_amx("Pausing 'DoD Hacks: Deploy' plugin, as 'DoD: Custom Deploy' is already running.");
    }
}
