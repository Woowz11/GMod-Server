if SERVER then
	PlayerTumbler_Info = {}

	for _, info in pairs(engine.GetAddons()) do
		if info.wsid == "2817879135" and info.mounted then
			require("ragmod")
			PlayerTumbler_Info.RAGMOD_REWORKED = true
			PlayerTumbler_Info.ragmod = ragmod
			break
		elseif info.wsid == "972513789" and info.mounted then
			require("ragmod_compat")
			PlayerTumbler_Info.RAGMOD_V3 = true
			PlayerTumbler_Info.ragmod = ragmod_compat
			break
		end
	end

	include("Player-Tumbler_Convars.lua")
	include("Player-Tumbler_Main.lua")
	include("Player-Tumbler_WeaponDropping.lua")
	AddCSLuaFile("Player-Tumbler_Settings.lua")
else
	include("Player-Tumbler_Settings.lua")
end