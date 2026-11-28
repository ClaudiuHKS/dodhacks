
#include <amxmodx>
#include <fakemeta>

new g_maxPlayers;

new bool: g_isFake[33];
new bool: g_inServer[33];

public plugin_init()
{
    register_plugin("DoD Improved Registry", "1.0", "AlliedModders LLC");

    register_forward(FM_TraceLine, "On_FM_TraceLine_Pre");

    g_maxPlayers = get_maxplayers();
}

#if !defined client_disconnected
#define DOD_ON_PLAYER_DISCONNECTED client_disconnect(Player) /** Old AMX Mod X versions. */
#else
#define DOD_ON_PLAYER_DISCONNECTED client_disconnected(Player, bool: Drop, Msg[], Size) /** New AMX Mod X versions. */
#endif

public client_putinserver(Player)
{
    g_inServer[Player] = true;

    g_isFake[Player]   = bool: is_user_bot(Player);
}

public DOD_ON_PLAYER_DISCONNECTED
    g_inServer[Player] = false;

public On_FM_TraceLine_Pre(Float: Pos[3], Float: To[3], Ignore, Idx, Trace)
{
    static Float: Ang[3], Float: Vec[3], Float: Des[3], Entity, Button;

    if (Ignore & IGNORE_MONSTERS || Idx < 1 || Idx > g_maxPlayers ||
        !g_inServer[Idx] || g_isFake[Idx] || !is_user_alive(Idx))
        return FMRES_IGNORED;

    Button = pev(Idx, pev_button);

    if (!(Button & IN_ATTACK) && !(Button & IN_ATTACK2))
        return FMRES_IGNORED;

    engfunc(EngFunc_TraceLine, Pos, To, Ignore, Idx, Trace);

    Entity = get_tr2(Trace, TR_pHit);

    if ((Entity > 0 && Entity <= g_maxPlayers) ||
        get_tr2(Trace, TR_iHitgroup) > HIT_GENERIC)
    {
        set_tr2(Trace, TR_flFraction, 0.1);

        return FMRES_SUPERCEDE;
    }

    pev         (Idx, pev_v_angle,         Ang);
    angle_vector(Ang, ANGLEVECTOR_FORWARD, Vec);

    Des[0] = Pos[0] + Vec[0] * 9999.0;
    Des[1] = Pos[1] + Vec[1] * 9999.0;
    Des[2] = Pos[2] + Vec[2] * 9999.0;

    engfunc(EngFunc_TraceLine, Pos, Des, Ignore, Idx, Trace);

    Entity = get_tr2(Trace, TR_pHit);

    if ((Entity > 0 && Entity <= g_maxPlayers) ||
        get_tr2(Trace, TR_iHitgroup) > HIT_GENERIC)
        set_tr2(Trace, TR_flFraction, 0.1);

    return FMRES_SUPERCEDE;
}
