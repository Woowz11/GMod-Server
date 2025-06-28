----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

local Bones = BreakingBones.Bones
local plyinfo = BreakingBones.plyinfo
local convars = BreakingBones.convars

local bonegroups = {
	["ValveBiped.Bip01_Neck1"] = "ValveBiped.Bip01_Head1",
	["ValveBiped.Bip01_Spine"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_Spine1"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_Spine4"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_R_Clavicle"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_L_Clavicle"] = "ValveBiped.Bip01_Spine2",
	["ValveBiped.Bip01_R_Shoulder"] = "ValveBiped.Bip01_R_UpperArm",
	["ValveBiped.Bip01_L_Shoulder"] = "ValveBiped.Bip01_L_UpperArm",
	["ValveBiped.Bip01_R_Toe0"] = "ValveBiped.Bip01_R_Foot",
	["ValveBiped.Bip01_L_Toe0"] = "ValveBiped.Bip01_L_Foot"
}

local ExtraBones = {
	[15] = "ValveBiped.Bip01_Neck1",
	[16] = "ValveBiped.Bip01_Spine",
	[17] = "ValveBiped.Bip01_Spine1",
	[18] = "ValveBiped.Bip01_Spine4",
	[19] = "ValveBiped.Bip01_R_Clavicle",
	[20] = "ValveBiped.Bip01_L_Clavicle",
	[21] = "ValveBiped.Bip01_R_Shoulder",
	[22] = "ValveBiped.Bip01_L_Shoulder"
}

local chance = {
	["ValveBiped.Bip01_Head1"] = {
		["break"] = 25,
		["frac"] = 60
	},
	["ValveBiped.Bip01_Spine2"] = {
		["break"] = 25,
		["frac"] = 50
	},
	["ValveBiped.Bip01_Pelvis"] = {
		["break"] = 35,
		["frac"] = 60
	},
	["ValveBiped.Bip01_R_UpperArm"] = {
		["break"] = 45,
		["frac"] = 80
	},
	["ValveBiped.Bip01_L_UpperArm"] = {
		["break"] = 45,
		["frac"] = 80
	},
	["ValveBiped.Bip01_R_Forearm"] = {
		["break"] = 55,
		["frac"] = 80
	},
	["ValveBiped.Bip01_L_Forearm"] = {
		["break"] = 55,
		["frac"] = 80
	},
	["ValveBiped.Bip01_R_Hand"] = {
		["break"] = 65,
		["frac"] = 90
	},
	["ValveBiped.Bip01_L_Hand"] = {
		["break"] = 65,
		["frac"] = 90
	},
	["ValveBiped.Bip01_R_Thigh"] = {
		["break"] = 50,
		["frac"] = 75
	},
	["ValveBiped.Bip01_L_Thigh"] = {
		["break"] = 50,
		["frac"] = 75
	},
	["ValveBiped.Bip01_R_Calf"] = {
		["break"] = 55,
		["frac"] = 80
	},
	["ValveBiped.Bip01_L_Calf"] = {
		["break"] = 55,
		["frac"] = 80
	},
	["ValveBiped.Bip01_R_Foot"] = {
		["break"] = 65,
		["frac"] = 90
	},
	["ValveBiped.Bip01_L_Foot"] = {
		["break"] = 65,
		["frac"] = 90
	}
}

local lossamt = {
	["ValveBiped.Bip01_Head1"] = 35,
	["ValveBiped.Bip01_Spine2"] = 15,
	["ValveBiped.Bip01_Pelvis"] = 10,
	["ValveBiped.Bip01_R_UpperArm"] = 2.5,
	["ValveBiped.Bip01_L_UpperArm"] = 2.5,
	["ValveBiped.Bip01_R_Forearm"] = 2,
	["ValveBiped.Bip01_L_Forearm"] = 2,
	["ValveBiped.Bip01_R_Hand"] = 1,
	["ValveBiped.Bip01_L_Hand"] = 1,
	["ValveBiped.Bip01_R_Thigh"] = 5,
	["ValveBiped.Bip01_L_Thigh"] = 5,
	["ValveBiped.Bip01_R_Calf"] = 2.5,
	["ValveBiped.Bip01_L_Calf"] = 2.5,
	["ValveBiped.Bip01_R_Foot"] = 1.5,
	["ValveBiped.Bip01_L_Foot"] = 1.5
}

local bulletsfired = {}

local function GetChance(bone)
	local breakchance = false
	local fracchance = false

	if math.random(1, 100) <= chance[bone]["break"] then
		breakchance = true
	end
	if math.random(1, 100) <= chance[bone]["frac"] then
		fracchance = true
	end

	return breakchance, fracchance
end

local function TestBone(ply, bone)
	local canBreak, canFrac = GetChance(bone)

	if canBreak then
		if bone == "ValveBiped.Bip01_Head1" then
			plyinfo[ply][bone]["AvgForce"] = 2530
		end
		BreakingBones:BreakBone(ply, bone)
	end
	if canFrac then
		if bone == "ValveBiped.Bip01_Head1" then
			plyinfo[ply][bone]["AvgForce"] = 2070
		end
		BreakingBones:FractureBone(ply, bone)
	end
end

local function TraceBullet(pos1, pos2, ply)
	local trace = {
		start = pos1,
		endpos = pos2,
		filter = function(ent) return ent == ply end,
		ignoreworld = true
	}

	local tr = util.TraceLine(trace)

	return tr.Hit, tr.HitBox, tr.HitGroup, tr.Entity, tr.HitPos
end

local function EntityTakeDamage(ent, info)
	if !ent:IsValid() or !ent:IsPlayer() then return end

	local dmgpos = info:GetDamagePosition()

	if info:IsBulletDamage() then
		local attacker = info:GetAttacker()
		local dir

		if attacker:IsValid() then
			for i = #bulletsfired, #bulletsfired, -1 do
				local tab = bulletsfired[i]

				if !tab then continue end

				if tab[0] == attacker then
					dir = tab[1]
				end
			end
		end

		if dir != nil then
			local dirMul = (dir * 100)
			local startpos = dmgpos - dirMul
			local endpos = dmgpos + dirMul

			local hit, hitbox, hitgroup, hitent, hitpos = TraceBullet(startpos, endpos, ent)
			local hitboxbone = ent:GetHitBoxBone(hitbox, 0)

			if hit and hitboxbone != nil then
				local bone = ent:GetBoneName(hitboxbone)

				if bonegroups[bone] != nil then
					bone = bonegroups[bone]
				end

				TestBone(ent, bone)

				BreakingBones:IncreaseKOFromHit(ent, lossamt[bone])
			end
		else -- Fallback code in case attacker is a NULL entity or other oddities
			local tab = plyinfo[ent]["DistTab"]
			local bonetab = plyinfo[ent]["DistTabBones"]

			for i = 0, (#Bones + 8), 1 do
				local bone = Bones[i] or ExtraBones[i]
				local boneID = ent:LookupBone(bone)

				if boneID != nil then
					local matrix = ent:GetBoneMatrix(boneID)
					local pos = matrix:GetTranslation()
	
					local dist = dmgpos:DistToSqr(pos)
	
					table.insert(tab, dist)
					table.insert(bonetab, bone)
				end
			end

			local hitbone
			local dist = math.min(unpack(tab))

			for i = 1, #tab, 1 do
				if tab[i] == dist then
					if i > 15 then
						hitbone = bonegroups[bonetab[i]]
					else
						hitbone = bonetab[i]
					end
				end
			end
			table.Empty(tab)
			table.Empty(bonetab)

			TestBone(ent, hitbone)
			BreakingBones:IncreaseKOFromHit(ent, lossamt[hitbone])
		end
	elseif info:IsExplosionDamage() then
		for i = 0, #Bones, 1 do
			local bone = Bones[i]
			local boneID = ent:LookupBone(bone)

			local matrix = ent:GetBoneMatrix(boneID)
			local pos = matrix:GetTranslation()

			local dist = dmgpos:Distance(pos)

			local shouldBreak
			local shouldFrac
			local breakDist = math.random(45, 55)
			local fracDist = math.random(85, 95)
			local fracChance = math.random(40, 100)

			if dist < breakDist then
				shouldBreak = true
			elseif dist < fracDist then
				shouldFrac = true
			end

			if shouldBreak then
				if bone == "ValveBiped.Bip01_Head1" then
					plyinfo[ent][bone]["AvgForce"] = 2530
				end
				BreakingBones:BreakBone(ent, bone)
				BreakingBones:IncreaseKOFromHit(ent, lossamt[bone] * 2.5)
			elseif shouldFrac and math.random(0, 100) < fracChance then
				if bone == "ValveBiped.Bip01_Head1" then
					plyinfo[ent][bone]["AvgForce"] = 2070
				end
				BreakingBones:FractureBone(ent, bone)
				BreakingBones:IncreaseKOFromHit(ent, lossamt[bone] * 1.5)
			end
		end
	end
end

local function EntityFireBullets(ent, tbl)
	if !ent:IsValid() then return end
	table.insert(bulletsfired, {[0] = ent, [1] = tbl.Dir})

	if #bulletsfired > 20 then
		table.remove(bulletsfired, 1)
	end
end

if convars.EnableMod:GetBool() and convars.BulletsBreakBones:GetBool() then
	hook.Add("EntityFireBullets", "BB_BulletDirection", EntityFireBullets)
	hook.Add("EntityTakeDamage", "BB_PlayerDamage", EntityTakeDamage)
end

cvars.AddChangeCallback("bbuster_bulletscanbreakbones", function(name, old, new)
	if !convars.EnableMod:GetBool() then return end
	if new == 1 and old != 1 then
		hook.Add("EntityFireBullets", "BB_BulletDirection", EntityFireBullets)
		hook.Add("EntityTakeDamage", "BB_PlayerDamage", EntityTakeDamage)
	elseif new == 0 and old != 0 then
		hook.Remove("EntityFireBullets", "BB_BulletDirection")
		hook.Remove("EntityTakeDamage", "BB_PlayerDamage")
	end
end)

cvars.AddChangeCallback("bbuster_enable", function(name, old, new)
	if !convars.BulletsBreakBones:GetBool() then return end
	if new == 1 and old != 1 then
		hook.Add("EntityFireBullets", "BB_BulletDirection", EntityFireBullets)
		hook.Add("EntityTakeDamage", "BB_PlayerDamage", EntityTakeDamage)
	elseif new == 0 and old != 0 then
		hook.Remove("EntityFireBullets", "BB_BulletDirection")
		hook.Remove("EntityTakeDamage", "BB_PlayerDamage")
	end
end)