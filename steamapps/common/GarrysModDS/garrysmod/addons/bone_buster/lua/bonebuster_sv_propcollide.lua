----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

require("ragmod")

local plyinfo = BreakingBones.plyinfo
local convars = BreakingBones.convars

local entCheck = {
	["prop_physics"] = true
}

local physgunPicked = {}

local function CalculateMomentum(phys)
	local mass = phys:GetMass()
	local vel = phys:GetVelocity() * 0.01905
	local momentum = mass * vel
	momentum[1] = math.abs(momentum[1])
	momentum[2] = math.abs(momentum[2])
	momentum[3] = math.abs(momentum[3])
	local avgMomentum = (momentum[1] + momentum[2] + momentum[3]) / 3

	vel[1] = math.abs(vel[1])
	vel[2] = math.abs(vel[2])
	vel[3] = math.abs(vel[3])
	local maxVel = math.max(vel[1], vel[2], vel[3])

	if avgMomentum >= 150 then return true, avgMomentum, maxVel end
	return false, avgMomentum, maxVel
end

local function IsValidDistance(ply, entPos, modifier)
	local pos = ply:GetPos()
	pos[3] = pos[3] + (ply:OBBMaxs()[3] * 0.5)

	local dist = pos:Distance(entPos)

	local mod = math.Clamp(math.Remap(modifier, 0, 250, 0, 500), 0, 500)

	if dist <= mod then return true end
	return true
end

local function CompareVelocity(ply, phys, vel)
	local plyVel = ply:GetAbsVelocity()
	local entVel = phys:GetVelocity()

	plyVel[3] = vel

	plyVelMAX = math.max(math.abs(plyVel[1]), math.abs(plyVel[2]), math.abs(plyVel[3]))
	entVelMAX = math.max(math.abs(entVel[1]), math.abs(entVel[2]), math.abs(entVel[3]))

	if math.abs(plyVel[1]) == plyVelMAX and plyVel[1] != plyVelMAX then
		plyVelMAX = -plyVelMAX
	elseif math.abs(plyVel[2]) == plyVelMAX and plyVel[2] != plyVelMAX then
		plyVelMAX = -plyVelMAX
	elseif math.abs(plyVel[3]) == plyVelMAX and plyVel[3] != plyVelMAX then
		plyVelMAX = -plyVelMAX
	end

	if math.abs(entVel[1]) == entVelMAX and entVel[1] != entVelMAX then
		entVelMAX = -entVelMAX
	elseif math.abs(entVel[2]) == entVelMAX and entVel[2] != entVelMAX then
		entVelMAX = -entVelMAX
	elseif math.abs(entVel[3]) == entVelMAX and entVel[3] != entVelMAX then
		entVelMAX = -entVelMAX
	end
	
	local diff = entVelMAX - plyVelMAX

	if diff < 150 and diff > -150 then return false end
	return true
end

local function TracePly(phys, ply, plyVel)
	if !IsValid(phys) then return end
	local pos = ply:GetPos()
	local maxs = ply:OBBMaxs()
	local mins = ply:OBBMins()

	local entVel = phys:GetVelocity():GetNormalized()
	entVel = entVel * -1
	local dir = pos + (entVel * 100)

	local trace = {
		start = pos,
		endpos = dir,
		maxs = maxs,
		mins = mins,
		filter = ply,
		ignoreworld = true
	}

	local tr = util.TraceHull(trace)
	local ent = phys:GetEntity()

	if !tr.Hit then return end
	local shouldRagdoll, momentum, vel = CalculateMomentum(phys)
	if !shouldRagdoll or ent == physgunPicked[ply] or ent:GetCollisionGroup() != 0 or !CompareVelocity(ply, phys, plyVel) or !IsValidDistance(ply, tr.HitPos, vel) or ply:GetMoveType() == 8 then return end
	ragmod:TryToRagdoll(ply)
end

hook.Add("OnPhysgunPickup", "BB_AddEntToTable", function(ply, ent)
	physgunPicked[ply] = ent
end)

hook.Add("PhysgunDrop", "BB_RemoveEntFromTable", function(ply, ent)
	physgunPicked[ply] = nil
end)

local function CalculatePosVelocity(ply)
	plyinfo[ply]["PrePos"][0] = plyinfo[ply]["Pos"][0]
	plyinfo[ply]["Pos"][0] = ply:GetPos()[3]

	plyinfo[ply]["PrePos"][1] = plyinfo[ply]["Pos"][1]
	plyinfo[ply]["Pos"][1] = SysTime()

	local changePos = plyinfo[ply]["Pos"][0] - plyinfo[ply]["PrePos"][0]
	local changeTime = plyinfo[ply]["Pos"][1] - plyinfo[ply]["PrePos"][1]

	local velocity = changePos / changeTime

	if changeTime < 0.01 or changeTime > 0.02 then return plyinfo[ply]["NILVel"] end

	plyinfo[ply]["NILVel"] = velocity
	return velocity
end

local function CheckForProps(ply, _)
	if ragmod:IsRagdoll(ply) or !ply.BB_IsLoaded then return end

	local pos = ply:GetPos()
	local vel = CalculatePosVelocity(ply)
	pos[3] = pos[3] + (ply:OBBMaxs()[3] * 0.5)
	local entTab = ents.FindInSphere(pos, 150)
	local count = 0
	for k, v in ipairs(entTab) do
		if entCheck[v:GetClass()] then
			count = count + 1
			if count > 20 then break end

			local phys = v:GetPhysicsObject()
			TracePly(phys, ply, vel)
		end
	end
end

if convars.EnableMod:GetBool() and convars.EnablePropInteraction:GetBool() then
	hook.Add("Move", "BB_CheckForProps", CheckForProps)
end

cvars.AddChangeCallback("bbuster_experimental_propinteraction", function(name, old, new)
	if !convars.EnableMod:GetBool() then return end
	if new == 1 and old != 1 then
		hook.Add("Move", "BB_CheckForProps", CheckForProps)
	elseif new == 0 and old != 0 then
		hook.Remove("Move", "BB_CheckForProps")
	end
end)

cvars.AddChangeCallback("bbuster_enable", function(name, old, new)
	if !convars.EnablePropInteraction:GetBool() then return end
	if new == 1 and old != 1 then
		hook.Add("Move", "BB_CheckForProps", CheckForProps)
	elseif new == 0 and old != 0 then
		hook.Remove("Move", "BB_CheckForProps")
	end
end)