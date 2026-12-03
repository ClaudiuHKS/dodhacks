
#pragma semicolon 1
#pragma ctrlchar  '\'

#include <amxmodx>
#include <amxmisc>
#include <fakemeta>
#include <hamsandwich>
#include <dodx>

#define TimerBase_CustomDeploy 279176

new g_maxPlayers;
new g_spawnHook;
new g_userId[33];
new bool: g_ankIsKnee;
new bool: g_eraseSandBags;
new bool: g_evenFrame[33];
new bool: g_eyeFree[33];
new bool: g_ankObs[33];
new Float: g_ankDis;
new Float: g_eyeDis;

public plugin_precache()
{
    new Buffer[256];
    get_configsdir(Buffer, charsmax(Buffer));
    add(Buffer, charsmax(Buffer), "/dod_custom_deploy.ini");
    new Config = fopen(Buffer, "r");
    if (!Config)
    {
        log_amx       ("Error opening '%s'!", Buffer);
        set_fail_state("Error opening plugin specific cfg. file!");
        return PLUGIN_HANDLED;
    }

    new Key[32], Val[32];
    while (fgets(Config, Buffer, charsmax(Buffer)) > 0)
    {
        trim(Buffer);
        if (!Buffer[0] || Buffer[0] == ';' || Buffer[0] == '/' ||
            parse(Buffer, Key, charsmax(Key), Val, charsmax(Val)) < 2)
            continue;
        if      (equali(Key, "@ankle_is_knee"))
            g_ankIsKnee     = bool: str_to_num(Val);
        else if (equali(Key, "@eye_distance"))
            g_eyeDis        =       str_to_float(Val);
        else if (equali(Key, "@ankle_distance"))
            g_ankDis        =       str_to_float(Val);
        else if (equali(Key, "@erase_sand_bags"))
            g_eraseSandBags = bool: str_to_num(Val);
    }
    fclose(Config);

    g_maxPlayers    = get_maxplayers();

    if (g_eraseSandBags)
        g_spawnHook = register_forward(FM_Spawn, "On_FM_Spawn_Pre");

    return PLUGIN_CONTINUE;
}

public plugin_init()
{
    register_plugin("DoD: Custom Deploy", "1.0.0.1", "Hattrick HKS (claudiuhks)");

    if (g_eraseSandBags)
        unregister_forward(FM_Spawn, g_spawnHook);

    RegisterHam(Ham_Killed, "player", "On_Ham_Player_Killed_Pre");
}

public On_FM_Spawn_Pre(Entity)
{
    static Class[32];
    if (Entity <= g_maxPlayers || pev_valid(Entity) < 1 ||
        pev(Entity, pev_classname, Class, charsmax(Class)) < 19 ||
        false == bool: equali("dod_trigger_sandbag", Class))
        return FMRES_IGNORED;

    engfunc(EngFunc_RemoveEntity, Entity);
    return FMRES_SUPERCEDE;
}

public client_putinserver(Player)
{
    g_evenFrame[Player] = false;
    g_eyeFree[Player]   = false;
    g_ankObs[Player]    = false;
    g_userId[Player]    = get_user_userid(Player);

    set_task(0.1, "Timer_Custom_Deploy",
        TimerBase_CustomDeploy + g_userId[Player], "", 0, "b");
}

#if !defined client_disconnected
#define DOD_ON_PLAYER_DISCONNECTED client_disconnect(Player) /** Old AMX Mod X versions. */
#else
#define DOD_ON_PLAYER_DISCONNECTED client_disconnected(Player, bool: Drop, Msg[], Size) /** New AMX Mod X versions. */
#endif

public DOD_ON_PLAYER_DISCONNECTED
{
    static taskIdx;

    g_evenFrame[Player] = false;
    g_eyeFree[Player]   = false;
    g_ankObs[Player]    = false;

    taskIdx = g_userId[Player] + TimerBase_CustomDeploy;
    if (task_exists(taskIdx))
        remove_task(taskIdx);
}

public On_Ham_Player_Killed_Pre(Player)
{
    g_evenFrame[Player] = false;
    g_eyeFree[Player]   = false;
    g_ankObs[Player]    = false;
}

public Timer_Custom_Deploy(taskIdx)
{
    static Player, Weapon, Flags, Float: Key[3], Float: Ang[3],
        Float: Vec[3], Float: Des[3], Float: End[3], Float: Pos[3],
        Float: Ofs[3], Float: Eye[3], Float: Ank[3];

    Player = find_player("fk", taskIdx - TimerBase_CustomDeploy);
    if (Player < 1 || pev(Player, pev_vuser1, Key) < 1 || Key[0] > 1.0)
        return PLUGIN_CONTINUE;

    Weapon = dod_get_user_weapon(Player);
    if (DODW_30_CAL != Weapon && DODW_MG34 != Weapon && DODW_MG42 != Weapon &&
        DODW_BAR != Weapon && DODW_FG42 != Weapon && DODW_BREN != Weapon)
    {
        clearPlayer:

        g_ankObs[Player]    = false;
        g_eyeFree[Player]   = false;
        g_evenFrame[Player] = false;
        if (Key[0] > 0.0)
        {
            Key[0] = 0.0;
            set_pev(Player, pev_vuser1, Key);
        }
        return PLUGIN_CONTINUE;
    }

    Flags = pev(Player, pev_flags);
    if (!(Flags & FL_ONGROUND) || (Flags & (FL_DUCKING | FL_INWATER)) ||
        (pev(Player, pev_button) & (IN_DUCK | IN_JUMP)))
        goto clearPlayer;

    pev(Player, pev_origin,   Pos);
    pev(Player, pev_v_angle,  Ang);
    pev(Player, pev_view_ofs, Ofs);

    Ang[0] = 0.0;
    Ang[2] = 0.0;

    angle_vector(Ang, ANGLEVECTOR_FORWARD, Vec);

    Eye[0] = Pos[0] + Ofs[0];
    Eye[1] = Pos[1] + Ofs[1];
    Eye[2] = Pos[2] + Ofs[2];

    Ank[0] = Pos[0] - Ofs[0];
    Ank[1] = Pos[1] - Ofs[1];

    if (!g_ankIsKnee)
        Ank[2] = Pos[2] - Ofs[2];
    else
        Ank[2] = Pos[2] - Ofs[2] / 2.0;

    Des[0] = Eye[0] + Vec[0] * 9999.0;
    Des[1] = Eye[1] + Vec[1] * 9999.0;
    Des[2] = Eye[2] + Vec[2] * 9999.0;

    if (g_evenFrame[Player])
    {
        engfunc(EngFunc_TraceLine, Ank, Des,
            IGNORE_MONSTERS | IGNORE_MISSILE | IGNORE_GLASS, Player, 0);
        get_tr2(0, TR_vecEndPos, End);

        g_ankObs[Player]    = get_distance_f(End, Ank) < g_ankDis ? true : false;
        g_evenFrame[Player] = false;
    }
    else
    {
        engfunc(EngFunc_TraceLine, Eye, Des,
            IGNORE_MONSTERS | IGNORE_MISSILE | IGNORE_GLASS, Player, 0);
        get_tr2(0, TR_vecEndPos, End);

        g_eyeFree[Player]   = get_distance_f(End, Eye) > g_eyeDis ? true : false;
        g_evenFrame[Player] = true;
    }

    if (g_eyeFree[Player] && g_ankObs[Player])
    {
        if (Key[0] < 1.0)
        {
            Key[0] = 1.0;
            set_pev(Player, pev_vuser1, Key);
        }
    }
    else
    {
        if (Key[0] > 0.0)
        {
            Key[0] = 0.0;
            set_pev(Player, pev_vuser1, Key);
        }
    }
    return PLUGIN_CONTINUE;
}
