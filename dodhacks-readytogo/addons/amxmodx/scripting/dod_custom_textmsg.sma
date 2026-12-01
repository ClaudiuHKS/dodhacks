
#pragma semicolon 1
#pragma ctrlchar  '\'

#include <amxmodx>
#include <amxmisc>
#include <dodx>

new Trie: g_Data;

public plugin_init()
{
    register_plugin("DoD Custom TextMsg", "1.0.0.1", "Hattrick HKS (claudiuhks)");

    register_message(get_user_msgid("TextMsg"), "On_Msg_TextMsg");

    new bool: British = bool: dod_get_map_info(MI_ALLIES_TEAM);

    g_Data = TrieCreate();

    TrieSetString(g_Data, "#game_score_allie_point",    British ? "* British score 1 point."    : "* Allies score 1 point.");
    TrieSetString(g_Data, "#game_score_allie_points",   British ? "* British score %s1 points." : "* Allies score %s1 points.");
    TrieSetString(g_Data, "#game_capture_broken_allie", British ? "* British capture broken."   : "* Allies capture broken.");

    TrieSetString(g_Data, "#game_nextmap",              "Next Map: %s1");
    TrieSetString(g_Data, "#game_time_left1",           "Time Left:  %s1:%s2");

    TrieSetString(g_Data, "#game_uneven_teams",         "Uneven teams. Please join the team with fewer players.");
    TrieSetString(g_Data, "#game_switch_teams_once",    "Only allowed to switch teams once between respawns.");

    TrieSetString(g_Data, "#game_shoulder_pschreck",    "You must shoulder your PSCHRECK to fire!");
    TrieSetString(g_Data, "#game_shoulder_piat",        "You must shoulder your PIAT to fire!");
    TrieSetString(g_Data, "#game_shoulder_bazooka",     "You must shoulder your BAZOOKA to fire!");

    TrieSetString(g_Data, "#game_cannot_drop",          "You can't drop this weapon!");
    TrieSetString(g_Data, "#game_cannot_drop_while",    "You can't drop this weapon while it's deployed!");

    TrieSetString(g_Data, "#game_spawn_as",             "* You'll spawn as %s1.");
    TrieSetString(g_Data, "#game_respawn_as",           "* You'll respawn as %s1.");
    TrieSetString(g_Data, "#game_spawn_asrandom",       "* You'll spawn as random class.");
    TrieSetString(g_Data, "#game_respawn_asrandom",     "* You'll respawn as random class.");
    TrieSetString(g_Data, "#game_will_spawn",           "* You'll respawn when you've selected a class.");
    TrieSetString(g_Data, "#game_now_as",               "* Your player class is now %s1.");
    TrieSetString(g_Data, "#game_time_left2",           "* No time limit.");
    TrieSetString(g_Data, "#game_no_spawns",            "* No free spawn points, will check again shortly.");
    TrieSetString(g_Data, "#game_bogus_round",          "* This round won't count, not enough players.");
    TrieSetString(g_Data, "#game_not_enough",           "* Not enough players, will check again shortly.");
    TrieSetString(g_Data, "#game_score_axis_point",     "* Axis score 1 point.");
    TrieSetString(g_Data, "#game_score_axis_points",    "* Axis score %s1 points.");
    TrieSetString(g_Data, "#game_capture_broken_axis",  "* Axis capture broken.");
    TrieSetString(g_Data, "#game_changed_name",         "* %s1 changed their name to \"%s2\".");
    TrieSetString(g_Data, "#game_class_limit",          "* Server has reached the limit of number of %s1.");
    TrieSetString(g_Data, "#game_kick_tk",              "* %s1 has team killed too many times, now being kicked.");
    TrieSetString(g_Data, "#game_unknown_command",      "* Unknown command: \"%s1\".");
    TrieSetString(g_Data, "#game_cant_change_name",     "* Not allowed to change name when dead or spectating.");
    TrieSetString(g_Data, "#game_has_object",           "* %s1 has %s2!");
    TrieSetString(g_Data, "#game_lost_object",          "* %s1 lost %s2!");
    TrieSetString(g_Data, "#game_capture_object",       "* %s1 captured %s2!");
    TrieSetString(g_Data, "#game_left_object",          "* %s1 captured %s2!");
    TrieSetString(g_Data, "#game_chat_on",              "* Chat turned ON!");
    TrieSetString(g_Data, "#game_chat_off",             "* Chat turned OFF!");
    TrieSetString(g_Data, "#game_deathmsg_on",          "* Death messages turned ON!");
    TrieSetString(g_Data, "#game_deathmsg_off",         "* Death messages turned OFF!");
    TrieSetString(g_Data, "#game_dont_cheat",           "* Please don't cheat!");
    TrieSetString(g_Data, "#game_left_object",          "* 1 object to go!");
    TrieSetString(g_Data, "#game_left_plural_object",   "* %s1 objects to go!");
}

public On_Msg_TextMsg(Index, Destination, Entity)
{
    static Key[32], Val[256], Type;

    if ((Destination != MSG_ONE && MSG_ALL != Destination) || get_msg_args() < 2 || ARG_BYTE != get_msg_argtype(1))
    {
        return PLUGIN_CONTINUE;
    }

    Type = get_msg_arg_int(1);

    if (Type < print_notify || Type > print_center || ARG_STRING != get_msg_argtype(2) ||
        get_msg_arg_string(2, Key, charsmax(Key)) < 12 || !TrieGetString(g_Data, Key, Val, charsmax(Val)))
    {
        return PLUGIN_CONTINUE;
    }

    set_msg_arg_string(2, Val);

    return PLUGIN_CONTINUE;
}

/**
Message_Argument_Type_To_String(Value, Buffer[], Size)
{
    switch (Value)
    {
        case ARG_BYTE:   copy(Buffer, Size, "ARG_BYTE");
        case ARG_CHAR:   copy(Buffer, Size, "ARG_CHAR");
        case ARG_SHORT:  copy(Buffer, Size, "ARG_SHORT");
        case ARG_LONG:   copy(Buffer, Size, "ARG_LONG");
        case ARG_ANGLE:  copy(Buffer, Size, "ARG_ANGLE");
        case ARG_COORD:  copy(Buffer, Size, "ARG_COORD");
        case ARG_STRING: copy(Buffer, Size, "ARG_STRING");
        case ARG_ENTITY: copy(Buffer, Size, "ARG_ENTITY");
        default:         copy(Buffer, Size, "?");
    }
}

Message_Destination_To_String(Value, Buffer[], Size)
{
    switch (Value)
    {
        case MSG_BROADCAST:      copy(Buffer, Size, "MSG_BROADCAST");
        case MSG_ONE:            copy(Buffer, Size, "MSG_ONE");
        case MSG_ALL:            copy(Buffer, Size, "MSG_ALL");
        case MSG_INIT:           copy(Buffer, Size, "MSG_INIT");
        case MSG_PVS:            copy(Buffer, Size, "MSG_PVS");
        case MSG_PAS:            copy(Buffer, Size, "MSG_PAS");
        case MSG_PVS_R:          copy(Buffer, Size, "MSG_PVS_R");
        case MSG_PAS_R:          copy(Buffer, Size, "MSG_PAS_R");
        case MSG_ONE_UNRELIABLE: copy(Buffer, Size, "MSG_ONE_UNRELIABLE");
        case MSG_SPEC:           copy(Buffer, Size, "MSG_SPEC");
        default:                 copy(Buffer, Size, "?");
    }
}
*/
