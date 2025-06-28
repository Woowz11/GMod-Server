----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

require("ragmod")

local ragdolls = {}
local finishedRagdolls = {}
local ragmass = BreakingBones.ragmass
local BoneCheck = BreakingBones.BoneCheck

local function RemoveHooks(condition)
	if condition != nil and condition then
		hook.Remove("Think", "HRBB_Update")
	else
		hook.Remove("RM_RagdollSpawned", "HRBB_SetRagDamping")
		hook.Remove("EntityRemoved", "HRBB_OnEntRemove")
		hook.Remove("Think", "HRBB_Update")
	end
end
RemoveHooks() // For development purposes

local function Update()
	if table.IsEmpty(ragdolls) then
		RemoveHooks(true)
	return end

	for _, v in ipairs(ragdolls) do
		if !IsValid(v:GetPhysicsObject()) or finishedRagdolls[v] then continue end
		for i = 0, v:GetPhysicsObjectCount() - 1 do // Loop through physics objects of ragdoll
			local partphys = v:GetPhysicsObjectNum(i)
			local bone = v:GetBoneName(v:TranslatePhysBoneToBone(i))

			if !BoneCheck[bone] then continue end

			partphys:SetDamping(0, 0)
			partphys:SetMass(ragmass[bone])
			partphys:SetDragCoefficient(0.25)
		end
		finishedRagdolls[v] = true
	end
	if table.Count(finishedRagdolls) != #ragdolls then return end
	table.Empty(ragdolls)
	table.Empty(finishedRagdolls)
	RemoveHooks(true)
end

local function OnEntCreate(ent)
	if !IsValid(ent) then return end
	table.insert(ragdolls, ent)
	if hook.GetTable()["Think"]["HRBB_Update"] != nil then return end
	hook.Add("Think", "HRBB_Update", Update)
end

local function OnEntRemove(ent)
	if !IsValid(ent) or !ragmod:IsRagmodRagdoll(ent) then return end
	table.RemoveByValue(ragdolls, ent)
end

local function AddHooks()
	hook.Add("Think", "HRBB_Update", Update)
	hook.Add("RM_RagdollSpawned", "HRBB_SetRagDamping", OnEntCreate)
	hook.Add("EntityRemoved", "HRBB_OnEntRemove", OnEntRemove)
end
AddHooks() // Startup

cvars.AddChangeCallback("bbuster_enable", function(name, old, new)
	if new == 1 and old != 1 then
		AddHooks()
	elseif new == 0 and old != 0 then
		RemoveHooks()
	end
end)