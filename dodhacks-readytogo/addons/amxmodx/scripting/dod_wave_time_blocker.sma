
#include <amxmodx>
#include <amxmisc>

public plugin_init()
{
    register_plugin("DoD Wave Time Blocker", "1.0.0.1", "Hattrick HKS (claudiuhks)");

    set_msg_block(get_user_msgid("WaveTime"),   BLOCK_SET);
    set_msg_block(get_user_msgid("WaveStatus"), BLOCK_SET);
}
