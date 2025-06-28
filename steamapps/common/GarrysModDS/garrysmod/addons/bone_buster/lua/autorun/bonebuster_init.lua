----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

BreakingBones = {}

if SERVER then
	util.AddNetworkString("BB_TellClientResetBones")
	util.AddNetworkString("BoneBuster_ClientReady")
	util.AddNetworkString("BB_ClientRequestIgnore")
	util.AddNetworkString("BB_ClientRequestNotify")
	include("bonebuster_convars.lua")
end

local convars = BreakingBones.convars
BreakingBones.bonestatus = {}
BreakingBones.plyinfo = {}

local bonestatus = BreakingBones.bonestatus
local plyinfo = BreakingBones.plyinfo

BreakingBones.Bones = {
	[0] = "ValveBiped.Bip01_Head1",
	[1] = "ValveBiped.Bip01_Spine2",
	[2] = "ValveBiped.Bip01_Pelvis",
	[3] = "ValveBiped.Bip01_R_UpperArm",
	[4] = "ValveBiped.Bip01_L_UpperArm",
	[5] = "ValveBiped.Bip01_R_Forearm",
	[6] = "ValveBiped.Bip01_L_Forearm",
	[7] = "ValveBiped.Bip01_R_Hand",
	[8] = "ValveBiped.Bip01_L_Hand",
	[9] = "ValveBiped.Bip01_R_Thigh",
	[10] = "ValveBiped.Bip01_L_Thigh",
	[11] = "ValveBiped.Bip01_R_Calf",
	[12] = "ValveBiped.Bip01_L_Calf",
	[13] = "ValveBiped.Bip01_R_Foot",
	[14] = "ValveBiped.Bip01_L_Foot"
}

BreakingBones.BoneCheck = {
	["ValveBiped.Bip01_Pelvis"] = true,
	["ValveBiped.Bip01_Spine2"] = true,
	["ValveBiped.Bip01_R_UpperArm"] = true,
	["ValveBiped.Bip01_L_UpperArm"] = true,
	["ValveBiped.Bip01_L_Forearm"] = true,
	["ValveBiped.Bip01_L_Hand"] = true,
	["ValveBiped.Bip01_R_Forearm"] = true,
	["ValveBiped.Bip01_R_Hand"] = true,
	["ValveBiped.Bip01_R_Thigh"] = true,
	["ValveBiped.Bip01_R_Calf"] = true,
	["ValveBiped.Bip01_Head1"] = true,
	["ValveBiped.Bip01_L_Thigh"] = true,
	["ValveBiped.Bip01_L_Calf"] = true,
	["ValveBiped.Bip01_L_Foot"] = true,
	["ValveBiped.Bip01_R_Foot"] = true
	--[[["ValveBiped.Bip01_Spine"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_Spine1"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_Spine4"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_R_Clavicle"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_L_Clavicle"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_Neck1"] = "ValveBiped.Bip01_Head1",
	["ValveBiped.Bip01_R_Toe0"] = "ValveBiped.Bip01_R_Foot",
	["ValveBiped.Bip01_L_Toe0"] = "ValveBiped.Bip01_L_Foot"]]
}

BreakingBones.BoneGroups = {
	[0] = "UpperArm",
	[1] = "Forearm",
	[2] = "Hand",
	[3] = "Thigh",
	[4] = "Calf",
	[5] = "Foot"
}

BreakingBones.ArmGroups = {
	[0] = "UpperArm",
	[1] = "Forearm",
	[2] = "Hand"
}

BreakingBones.LegGroups = {
	[0] = "Thigh",
	[1] = "Calf",
	[2] = "Foot"
}

BreakingBones.ragmass = {
	["ValveBiped.Bip01_Pelvis"] = 20.8,
	["ValveBiped.Bip01_Spine2"] = 11.2,
	["ValveBiped.Bip01_R_UpperArm"] = 1.7,
	["ValveBiped.Bip01_L_UpperArm"] = 1.7,
	["ValveBiped.Bip01_L_Forearm"] = 1,
	["ValveBiped.Bip01_L_Hand"] = 0.41,
	["ValveBiped.Bip01_R_Forearm"] = 1,
	["ValveBiped.Bip01_R_Hand"] = 0.41,
	["ValveBiped.Bip01_R_Thigh"] = 6.22,
	["ValveBiped.Bip01_R_Calf"] = 2.92,
	["ValveBiped.Bip01_Head1"] = 4.6,
	["ValveBiped.Bip01_L_Thigh"] = 6.22,
	["ValveBiped.Bip01_L_Calf"] = 2.92,
	["ValveBiped.Bip01_L_Foot"] = 0.91,
	["ValveBiped.Bip01_R_Foot"] = 0.91
}

function BreakingBones:InitPlayer(ply)
	if SERVER then
		local int = convars.HoldToWakeup:GetInt()
		local int2 = convars.AllowWakeup:GetInt()
		net.Start("BB_HTW_Cvar")
			net.WriteUInt(int, 1)
		net.Send(ply)

		net.Start("BB_AW_Cvar")
			net.WriteUInt(int2, 1)
		net.Send(ply)
	end

	bonestatus[ply] = {["injured"] = false, ["injuredTab"] = {}}
	plyinfo[ply] = {
		["Consciousness"] = 0,
		["NetCon"] = 0,
		["LastNetCon"] = 0,
		["TimeSinceLastAttempt"] = 0,
		["MashingSpeed"] = {},
		["AttemptCount"] = 0,
		["AttemptCountHeld"] = 0,
		["HitAmount"] = 0,
		["TimeSinceLastHit"] = 0,
		["Velocity"] = Vector(0,0,0),
		["MaxSpeed"] = 1,
		["ViewBob"] = 1,
		["ViewBob_RL"] = {
			["R"] = 1,
			["L"] = 1
		},
		["ViewBobOther"] = 1,
		["DistTab"] = {},
		["DistTabBones"] = {},
		["ViewSway"] = {
			[0] = 0, -- Both
			["R"] = 0,
			["L"] = 0
		},
		["PrePos"] = {
			[0] = 0,
			[1] = 0
		},
		["Pos"] = {
			[0] = 0,
			[1] = 0
		},
		["NILVel"] = 0,
		["HasPrintedMessage"] = false
	}
	for i = 0, #BreakingBones.Bones, 1 do
		bonestatus[ply][BreakingBones.Bones[i]] = {["injured"] = false, ["status"] = false, ["frac"] = false, ["break"] = false, ["disloc"] = false, ["check_break"] = false, ["check_frac"] = false}
		plyinfo[ply][BreakingBones.Bones[i]] = {
			["AfterFrac"] = false,
			["Pos"] = Vector(0,0,0),
			["Force"] = Vector(0,0,0),
			["ForceRAW"] = Vector(0,0,0),
			["AvgForce"] = 0,
			["AvgForceRAW"] = 0,
			["AvgVel"] = 0,
			["RagVel"] = Vector(0,0,0),
			["RagPreVel"] = Vector(0,0,0),
			["RagTime"] = 0,
			["RagPreTime"] = 0
		}
	end
	for i = 0, #BreakingBones.BoneGroups, 1 do
		bonestatus[ply][BreakingBones.BoneGroups[i]] = {
			["status"] = {
				["R"] = false,
				["L"] = false
			},
			["frac"] = {
				["R"] = false,
				["L"] = false
			},
			["break"] = {
				["R"] = false,
				["L"] = false
			},
			["disloc"] = {
				["R"] = false,
				["L"] = false
			},
			["check_break"] = {
				["R"] = false,
				["L"] = false
			},
			["check_frac"] = {
				["R"] = false,
				["L"] = false
			}
		}
	end
	ply.BB_IsLoaded = true
	ply.BB_JumpHeightMul = 1
	ply.BB_MoveSpeedMul = 1
	ply.BB_ViewBobMul = 1
end

function BreakingBones:ResetBones(ply)
	if SERVER then
		net.Start("BB_TellClientResetBones")
		net.Send(ply)
	end

	bonestatus[ply]["injured"] = false
	bonestatus[ply]["injuredTab"] = {}
	for i = 0, #BreakingBones.Bones, 1 do
		bonestatus[ply][BreakingBones.Bones[i]] = {["injured"] = false, ["status"] = false, ["frac"] = false, ["break"] = false, ["disloc"] = false, ["check_break"] = false, ["check_frac"] = false}
	end
	for i = 0, #BreakingBones.BoneGroups, 1 do
		bonestatus[ply][BreakingBones.BoneGroups[i]] = {
			["status"] = {
				["R"] = false,
				["L"] = false
			},
			["frac"] = {
				["R"] = false,
				["L"] = false
			},
			["break"] = {
				["R"] = false,
				["L"] = false
			},
			["disloc"] = {
				["R"] = false,
				["L"] = false
			},
			["check_break"] = {
				["R"] = false,
				["L"] = false
			},
			["check_frac"] = {
				["R"] = false,
				["L"] = false
			}
		}
	end
	ply.BB_JumpHeightMul = 1
	ply.BB_MoveSpeedMul = 1
	ply.BB_ViewBobMul = 1

	plyinfo[ply]["MaxSpeed"] = 1
	plyinfo[ply]["ViewBob"] = 1
	plyinfo[ply]["ViewBob_RL"]["R"] = 1
	plyinfo[ply]["ViewBob_RL"]["L"] = 1
	plyinfo[ply]["ViewBobOther"] = 1
	if CLIENT then
		plyinfo[ply]["ViewSway"]["R"] = 0
		plyinfo[ply]["ViewSway"]["L"] = 0
		plyinfo[ply]["ViewSway"][0] = 0
	end
end

if SERVER then
	include("bonebuster_sv_bb.lua")
	include("bonebuster_sh_bb.lua")
	include("bonebuster_sv_heavier-ragdolls.lua")
	include("bonebuster_sv_bulletdmg.lua")
	include("bonebuster_sh_weaponsway.lua")
	include("bonebuster_sv_propcollide.lua")
	include("bonebuster_sv_healbones.lua")
	AddCSLuaFile("bonebuster_cl_convars.lua")
	AddCSLuaFile("bonebuster_sh_bb.lua")
	AddCSLuaFile("bonebuster_cl_bb.lua")
	AddCSLuaFile("bonebuster_sh_weaponsway.lua")
	AddCSLuaFile("bonebuster_settings.lua")
	AddCSLuaFile("bonebuster_effects.lua")
end

if CLIENT then
	include("bonebuster_sh_bb.lua")
	include("bonebuster_sh_weaponsway.lua")

	include("bonebuster_cl_convars.lua")
	include("bonebuster_settings.lua")
	include("bonebuster_cl_bb.lua")
	include("bonebuster_effects.lua")
end

if CLIENT then
	hook.Add("InitPostEntity", "BB_TellServerClientLoaded", function()
		net.Start("BoneBuster_ClientReady")
		net.SendToServer()

		if BreakingBones.cl_convars.IgnoreBadPM:GetBool() then
			net.Start("BB_ClientRequestIgnore")
			net.SendToServer()
		else
			net.Start("BB_ClientRequestNotify")
			net.SendToServer()
		end
	end)
end