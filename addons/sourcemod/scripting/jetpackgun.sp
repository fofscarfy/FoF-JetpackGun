#include <sourcemod>
#include <sdktools>
#include <sdkhooks>

public Plugin:myinfo = {
	name = "JetpackGun",
	author = "Scarfy",
	description = "This plugin causes a weapon to give you a vertical boost when shot downward.",
	version = "1.0.0.0.0.0.0.0.0.0.0.0.0",
	url = "http://www.example.com/"
};

ConVar g_enabled;
ConVar g_verticalForce;
ConVar g_weapon;
ConVar g_viewAngle;

public void OnPluginStart() {
    // Establish enable cvar, weapon cvar, launch cvar, down angle cvar
    g_enabled = CreateConVar("jetpackgun_enabled", "0", "Enables the plugin.");
    g_verticalForce = CreateConVar("jetpackgun_force", "250", "Amount of vertical force to apply.");
    g_weapon = CreateConVar("jetpackgun_weapon", "weapon_hammerless", "Weapon that applies the force.");
    g_viewAngle = CreateConVar("jetpackgun_viewAngle", "70.0", "Controls how \"down\" you have to look to activate.");

    HookConVarChange(g_enabled, OnEnableDisable);

    if (g_enabled.BoolValue) OnEnable();
}

public void OnPluginEnd() {
    if (g_enabled.BoolValue) OnDisable();
}

public void OnEnableDisable(ConVar enabled, const char[] oldValue, const char[] newValue) {
    enabled.BoolValue ? OnEnable() : OnDisable();
}

public void OnEnable() {
    HookEvent("player_shoot", TryJetpack);
}

public void OnDisable() {
    UnhookEvent("player_shoot", TryJetpack);
}

public void TryJetpack(Event event, const char[] name, bool dontBroadcast) {
    // Checking for valid client
    int userid = event.GetInt("userid");
    int client = GetClientOfUserId(userid);
    if (client < 1 || client > MaxClients) return;

    // Checking for weapon match
    char classname[64], weaponname[64];
    g_weapon.GetString(weaponname, sizeof(weaponname));
    event.GetString("weapon", classname, sizeof(classname));
    if (StrContains(classname, weaponname, false) == -1) return;

    // Check if player is looking down, return if not
    float facingVector[3];
    GetClientEyeAngles(client, facingVector);
    if (facingVector[0] < g_viewAngle.FloatValue) {
        return;
    }

    // Find player velocity
    float playerVel[3];
    GetEntPropVector(client, Prop_Data, "m_vecBaseVelocity", playerVel);
    
    // Set vertical velocity to max(force, velocity)
    float force = g_verticalForce.FloatValue;
    playerVel[2] = force > playerVel[2] ? force : playerVel[2];
    SetEntPropVector(client, Prop_Data, "m_vecBaseVelocity", playerVel);

    // LogMessage("Setting velocity vector to %f, %f, %f", playerVel[0], playerVel[1], playerVel[2]);
}