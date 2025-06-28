----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

BreakingBones.convars = {}

util.AddNetworkString("BB_HTW_Cvar")
util.AddNetworkString("BB_AW_Cvar")

local convars = BreakingBones.convars
local cvarFlagsNumeric = FCVAR_ARCHIVE + FCVAR_SERVER_CAN_EXECUTE + FCVAR_NEVER_AS_STRING
local cvarFlagsString = FCVAR_ARCHIVE + FCVAR_SERVER_CAN_EXECUTE

convars.EnableMod = CreateConVar("bbuster_enable", "1", cvarFlagsNumeric, "Enable or disable Breaking Bones.", 0, 1)
convars.AllowWakeup = CreateConVar("bbuster_allowwake", "1", cvarFlagsNumeric, "Allow players to wake up faster by mashing or holding the spacebar.", 0, 1)
convars.HoldToWakeup = CreateConVar("bbuster_holdtowake", "0", cvarFlagsNumeric, "Hold spacebar instead of mashing to wakeup faster.", 0, 1)
convars.EnablePropInteraction = CreateConVar("bbuster_experimental_propinteraction", "0", cvarFlagsNumeric, "EXPERIMENTAL! Make props ragdoll the player before hitting them.", 0, 1)
convars.EnableKO = CreateConVar("bbuster_ko", "1", cvarFlagsNumeric, "Set whether or not players can get knocked out.", 0, 1)
convars.ResetBonesAfter = CreateConVar("bbuster_resetbones", "0", cvarFlagsNumeric, "Reset bones after ragdolling.", 0, 1)
convars.SlowMotion = CreateConVar("bbuster_slowmotion", "1", cvarFlagsNumeric, "Enable slow motion.", 0, 1)
convars.SlowMotionMultiplayer = CreateConVar("bbuster_slowmotion_multiplayer", "0", cvarFlagsNumeric, "Allow slow motion in multiplayer.", 0, 1)
convars.BulletsBreakBones = CreateConVar("bbuster_bulletscanbreakbones", "1", cvarFlagsNumeric, "Set if bullets can break players bones.", 0, 1)
convars.WeaponViewpunch = CreateConVar("bbuster_weaponviewpunch", "1", cvarFlagsNumeric, "Weapon viewpunch when arms are damaged.", 0, 1)
convars.HasConfiguredRagmod = CreateConVar("bbuster_internal_hasconfiguredragmod", "0", cvarFlagsNumeric, _, 0, 1)
convars.MedkitHeal = CreateConVar("bbuster_medkitheal", "1", cvarFlagsNumeric, _, 0, 1)
convars.MedkitHealAmount = CreateConVar("bbuster_medkitheal_amount", "4", cvarFlagsNumeric, _, 1, 15)

cvars.AddChangeCallback("bbuster_holdtowake", function(name, old, new)
	local int = convars.HoldToWakeup:GetInt()
	net.Start("BB_HTW_Cvar")
		net.WriteUInt(int, 1)
	net.Broadcast()
end)

cvars.AddChangeCallback("bbuster_allowwake", function(name, old, new)
	local int = convars.AllowWakeup:GetInt()
	net.Start("BB_AW_Cvar")
		net.WriteUInt(int, 1)
	net.Broadcast()
end)