----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

require("ragmod")

util.AddNetworkString("BB_ClearAllBones")
util.AddNetworkString("BB_ReEvaluatePlayerStats")

local bonestatus = BreakingBones.bonestatus
local plyinfo = BreakingBones.plyinfo
local Bones = BreakingBones.Bones
local convars = BreakingBones.convars

local BoneGroupCheck = {
	["UpperArm"] = true,
	["Forearm"] = true,
	["Hand"] = true,
	["Thigh"] = true,
	["Calf"] = true,
	["Foot"] = true
}

local RL = {
	[0] = "R",
	[1] = "L"
}

local function HealRandomBones(ply, max)
	local count = 0
	for k, v in RandomPairs(bonestatus[ply]["injuredTab"]) do
		count = count + 1
		if count > max then break end

		local _, _, bonename = string.find(v, "_(.*)")
		bonename = string.Right(bonename, #bonename - 2)

		if BoneGroupCheck[bonename] then
			local dir = BreakingBones:RightOrLeft(v)

			bonestatus[ply][bonename]["status"][dir] = false
			bonestatus[ply][bonename]["frac"][dir] = false
			bonestatus[ply][bonename]["break"][dir] = false
			bonestatus[ply][bonename]["disloc"][dir] = false
		end

		bonestatus[ply][v]["status"] = false
		bonestatus[ply][v]["break"] = false
		bonestatus[ply][v]["frac"] = false
		bonestatus[ply][v]["disloc"] = false
		bonestatus[ply][v]["injured"] = false
		bonestatus[ply][v]["check_break"] = false
		bonestatus[ply][v]["check_frac"] = false

		local netBone = table.KeyFromValue(Bones, v)
		net.Start("BB_IsBroken")
			net.WriteUInt(netBone, 4)
			net.WriteBool(false)
			net.WriteBool(true)
		net.Send(ply)
		net.Start("BB_IsFractured")
			net.WriteUInt(netBone, 4)
			net.WriteBool(false)
			net.WriteBool(true)
		net.Send(ply)
		net.Start("BB_IsDislocated")
			net.WriteUInt(netBone, 4)
			net.WriteBool(false)
		net.Send(ply)

		table.RemoveByValue(bonestatus[ply]["injuredTab"], v)
	end

	if table.IsEmpty(bonestatus[ply]["injuredTab"]) then
		bonestatus[ply]["injured"] = false
		net.Start("BB_ClearAllBones")
		net.Send(ply)
	end

	net.Start("BB_ReEvaluatePlayerStats")
	net.Send(ply)

	BreakingBones:ReEvaluatePlayerSpeed(ply)
end

local canPickup = {
	["item_healthkit"] = true,
	["item_healthvial"] = true
}

local markedEnt = {}

local function PlayerPickupMedkit(ply, ent)
	if !IsValid(ent) or !canPickup[ent:GetClass()] or !bonestatus[ply]["injured"] or markedEnt[ent] then return end
	local itemClass = ent:GetClass()
	local healAmt = convars.MedkitHealAmount:GetInt()
	
	if itemClass == "item_healthvial" then healAmt = math.Truncate(math.Clamp(healAmt * 0.5, 1, 15)) end
	HealRandomBones(ply, healAmt)
	if ply:Health() != ply:GetMaxHealth() or markedEnt[ent] then
		markedEnt[ent] = true	
	return end
	ply:EmitSound("items/smallmedkit1.wav", 100, 100, 1, CHAN_ITEM, SND_NOFLAGS)
	markedEnt[ent] = true
	ent:Remove()
end

local function RemovedMarkedEnt(ent)
	if !markedEnt[ent] then return end
	table.Empty(markedEnt)
end

if convars.EnableMod:GetBool() and convars.MedkitHeal:GetBool() then
	hook.Add("PlayerCanPickupItem", "BB_PickupMedkit", PlayerPickupMedkit)
	hook.Add("EntityRemoved", "BB_CheckIfMedkit", RemovedMarkedEnt)
end

cvars.AddChangeCallback("bbuster_medkitheal", function(name, old, new)
	if !convars.EnableMod:GetBool() then return end
	if new == 1 and old != 1 then
		hook.Add("PlayerCanPickupItem", "BB_PickupMedkit", PlayerPickupMedkit)
		hook.Add("EntityRemoved", "BB_CheckIfMedkit", RemovedMarkedEnt)
	elseif new == 0 and old != 0 then
		hook.Remove("PlayerCanPickupItem", "BB_PickupMedkit")
		hook.Remove("EntityRemoved", "BB_CheckIfMedkit")
	end
end)

cvars.AddChangeCallback("bbuster_enable", function(name, old, new)
	if !convars.MedkitHeal:GetBool() then return end
	if new == 1 and old != 1 then
		hook.Add("PlayerCanPickupItem", "BB_PickupMedkit", PlayerPickupMedkit)
		hook.Add("EntityRemoved", "BB_CheckIfMedkit", RemovedMarkedEnt)
	elseif new == 0 and old != 0 then
		hook.Remove("PlayerCanPickupItem", "BB_PickupMedkit")
		hook.Remove("EntityRemoved", "BB_CheckIfMedkit")
	end
end)