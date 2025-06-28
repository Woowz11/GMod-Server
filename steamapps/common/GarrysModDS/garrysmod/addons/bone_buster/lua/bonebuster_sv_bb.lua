----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------


-------- FREESOUND CREDITS --------
-- InspectorJ Cracking/Crunching, A
-- https://freesound.org/people/InspectorJ/sounds/333818/

-- mrmccormack Foley_Celery_ZoomH2_freesound
-- https://freesound.org/people/mrmccormack/sounds/177342/

-- HerbertBoland CrackingDryWood
-- https://freesound.org/people/HerbertBoland/sounds/33206/

-- ChazzRavenelle Pillow Body Hit Multiple
-- https://freesound.org/people/ChazzRavenelle/sounds/421903/
-------- FREESOUND CREDITS --------

util.AddNetworkString("BB_TellClientModState")
util.AddNetworkString("BB_Consciousness")
util.AddNetworkString("BB_IsKO_Client")
util.AddNetworkString("BB_IsKO_Effects")
util.AddNetworkString("BB_ImpactDirection")
util.AddNetworkString("BB_HeadForce")
util.AddNetworkString("BB_ImpactDirection_Visual")
util.AddNetworkString("BB_IsBroken")
util.AddNetworkString("BB_IsFractured")
util.AddNetworkString("BB_BoneAngle")
util.AddNetworkString("BB_PlayerDeath")
util.AddNetworkString("BB_IsDislocated")
util.AddNetworkString("BB_SendClientMissingPB")

require("ragmod")

local bonethresholds = {
	["ValveBiped.Bip01_Head1"] = 2300,
	["ValveBiped.Bip01_Spine2"] = 3300,
	["ValveBiped.Bip01_Pelvis"] = 10000,
	["ValveBiped.Bip01_R_UpperArm"] = 800,
	["ValveBiped.Bip01_L_UpperArm"] = 800,
	["ValveBiped.Bip01_R_Forearm"] = 700,
	["ValveBiped.Bip01_L_Forearm"] = 700,
	["ValveBiped.Bip01_R_Hand"] = 400,
	["ValveBiped.Bip01_L_Hand"] = 400,
	["ValveBiped.Bip01_R_Thigh"] = 4000,
	["ValveBiped.Bip01_L_Thigh"] = 4000,
	["ValveBiped.Bip01_R_Calf"] = 1600,
	["ValveBiped.Bip01_L_Calf"] = 1600,
	["ValveBiped.Bip01_L_Foot"] = 450,
	["ValveBiped.Bip01_R_Foot"] = 450
}

local GetFractureChance = {
	["ValveBiped.Bip01_Head1"] = 30,
	["ValveBiped.Bip01_Spine2"] = 35,
	["ValveBiped.Bip01_Pelvis"] = 20,
	["ValveBiped.Bip01_R_UpperArm"] = 40,
	["ValveBiped.Bip01_L_UpperArm"] = 40,
	["ValveBiped.Bip01_R_Forearm"] = 40,
	["ValveBiped.Bip01_L_Forearm"] = 40,
	["ValveBiped.Bip01_R_Hand"] = 55,
	["ValveBiped.Bip01_L_Hand"] = 55,
	["ValveBiped.Bip01_R_Thigh"] = 35,
	["ValveBiped.Bip01_L_Thigh"] = 35,
	["ValveBiped.Bip01_R_Calf"] = 40,
	["ValveBiped.Bip01_L_Calf"] = 40,
	["ValveBiped.Bip01_L_Foot"] = 45,
	["ValveBiped.Bip01_R_Foot"] = 45
}

local GetBreakChance = {
	["ValveBiped.Bip01_Head1"] = 20,
	["ValveBiped.Bip01_Spine2"] = 25,
	["ValveBiped.Bip01_Pelvis"] = 15,
	["ValveBiped.Bip01_R_UpperArm"] = 30,
	["ValveBiped.Bip01_L_UpperArm"] = 30,
	["ValveBiped.Bip01_R_Forearm"] = 30,
	["ValveBiped.Bip01_L_Forearm"] = 30,
	["ValveBiped.Bip01_R_Hand"] = 45,
	["ValveBiped.Bip01_L_Hand"] = 45,
	["ValveBiped.Bip01_R_Thigh"] = 25,
	["ValveBiped.Bip01_L_Thigh"] = 25,
	["ValveBiped.Bip01_R_Calf"] = 30,
	["ValveBiped.Bip01_L_Calf"] = 30,
	["ValveBiped.Bip01_L_Foot"] = 35,
	["ValveBiped.Bip01_R_Foot"] = 35
}

local AllowedBones = {
	["ValveBiped.Bip01_R_UpperArm"] = true,
	["ValveBiped.Bip01_L_UpperArm"] = true,
	["ValveBiped.Bip01_R_Forearm"] = true,
	["ValveBiped.Bip01_L_Forearm"] = true,
	["ValveBiped.Bip01_R_Thigh"] = true,
	["ValveBiped.Bip01_L_Thigh"] = true,
	["ValveBiped.Bip01_R_Calf"] = true,
	["ValveBiped.Bip01_L_Calf"] = true
}

local BoneGroupCheck = {
	["UpperArm"] = true,
	["Forearm"] = true,
	["Hand"] = true,
	["Thigh"] = true,
	["Calf"] = true,
	["Foot"] = true
}

local Sounds = {
	["break"] = {
		Sound("break/break1.wav"),
		Sound("break/break2.wav"),
		Sound("break/break3.wav"),
		Sound("break/break4.wav"),
		Sound("break/break5.wav")
	},
	["smush"] = {
		Sound("smush/smush1.wav"),
		Sound("smush/smush2.wav"),
		Sound("smush/smush3.wav"),
		Sound("smush/smush4.wav"),
		Sound("smush/smush5.wav"),
		Sound("smush/smush6.wav"),
		Sound("smush/smush7.wav"),
		Sound("smush/smush8.wav")
	},
	["thud"] = {
		Sound("thud/thud1.wav"),
		Sound("thud/thud2.wav"),
		Sound("thud/thud3.wav"),
		Sound("thud/thud4.wav"),
		Sound("thud/thud5.wav"),
		Sound("thud/thud6.wav"),
		Sound("thud/thud7.wav"),
		Sound("thud/thud8.wav")
	}
	--[[["disloc"] = { -- Unused for now, need dislocation sfx
		Sound("disloc/disloc1.wav"),
		Sound("disloc/disloc2.wav"),
		Sound("disloc/disloc3.wav"),
		Sound("disloc/disloc4.wav"),
		Sound("disloc/disloc5.wav"),
		Sound("disloc/disloc6.wav"),
		Sound("disloc/disloc7.wav"),
		Sound("disloc/disloc8.wav"),
		Sound("disloc/disloc9.wav")
	}]]
}

local bonestatus = BreakingBones.bonestatus
local plyinfo = BreakingBones.plyinfo
local Bones = BreakingBones.Bones
local BoneGroups = BreakingBones.BoneGroups
local ragmass = BreakingBones.ragmass
local convars = BreakingBones.convars
local BoneCheck = BreakingBones.BoneCheck






local function InitPlayers()
	for _, v in ipairs(player.GetHumans()) do
		BreakingBones:InitPlayer(v)
	end
end

InitPlayers()

local function BreakSound(rag, bone, force, ply)
	local randombreak = math.random(1, #Sounds["break"])
	local randomsmush = math.random(1, #Sounds["smush"])
	local randomthud = math.random(1, #Sounds["thud"])

	local mass
	if IsValid(rag) then
		mass = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(rag:LookupBone(bone))):GetMass()
	else
		mass = ragmass[bone]
		rag = ply
	end

	local modPitch = math.Clamp(math.Remap(mass, 0, 5, 130, 70), 70, 130)
	local pitch1 = math.random(modPitch - 10, modPitch + 10)
	local pitch2 = math.random(modPitch - 10, modPitch + 10)
	local pitch3 = math.random(modPitch - 10, modPitch + 10)

	local max = bonethresholds[bone]
	local min = bonethresholds[bone] * 0.8
	local forcePitchMod = math.Clamp(math.Remap(force, min, max * 2, 0, 5), 0, 5)
	local volume = math.Clamp(math.Remap(force, min, max, 65, 85), 65, 85)

	if ply.BB_lastsound1 != nil then
		while randombreak == ply.BB_lastsound1 do
			randombreak = math.random(1, #Sounds["break"])
		end
	end
	if ply.BB_lastsound2 != nil then
		while randomsmush == ply.BB_lastsound2 do
			randomsmush = math.random(1, #Sounds["smush"])
		end
	end
	if ply.BB_lastsound3 != nil then
		while randomthud == ply.BB_lastsound3 do
			randomthud = math.random(1, #Sounds["thud"])
		end
	end

	local breaksound = Sounds["break"][randombreak]
	local smushsound = Sounds["smush"][randomsmush]
	local thudsound = Sounds["thud"][randomthud]

	rag:EmitSound(breaksound, volume, pitch1 - forcePitchMod, 1, CHAN_STATIC)
	rag:EmitSound(smushsound, volume * 0.85, pitch2 - forcePitchMod, 1, CHAN_STATIC)
	rag:EmitSound(thudsound, volume, pitch3 - forcePitchMod, 1, CHAN_STATIC)

	ply.BB_lastsound1 = breaksound
	ply.BB_lastsound2 = smushsound
	ply.BB_lastsound3 = thudsound
end

game.SetTimeScale(1)
hook.Remove("Think", "BB_TimeScaleMod")

local timescale = 1
local function ScaleTime(ply, force)
	if !convars.SlowMotion:GetBool() or ply.BB_IsKnockedOut then
		timescale = 1
		game.SetTimeScale(timescale)
		hook.Remove("Think", "BB_TimeScaleMod")
	return end
	local slowamt = math.Clamp(math.Remap(force, 2000, 7000, 0.25, 0.1), 0.1, 0.25)
	local length = math.Clamp(math.Remap(force, 3000, 10000, 0.5, 1.25), 0.5, 1.25)

	if (RealTime() - ply.BB_ScaleTimeStart) < length then
		timescale = Lerp(FrameTime() * 20, timescale, slowamt)
		game.SetTimeScale(timescale)
	return end

	timescale = Lerp(FrameTime() * 10, timescale, 1)
	game.SetTimeScale(timescale)

	if timescale > 0.9 then
		timescale = 1
		game.SetTimeScale(timescale)
		hook.Remove("Think", "BB_TimeScaleMod")
	end
end

local function BreakChance(bone, ply, chance)
	local force = plyinfo[ply][bone]["AvgForce"]
	local max = bonethresholds[bone] * 3
	local influence = math.Clamp(math.ceil(math.Remap(force, 0, max, 0, 100)), 0, 100)

	if math.random(0, 100) - influence <= GetBreakChance[bone] * chance then
		return true
	end
end

local function FractureChance(bone, ply, chance)
	local force = plyinfo[ply][bone]["AvgForce"]
	local max = bonethresholds[bone] * 2
	local influence = math.Clamp(math.ceil(math.Remap(force, 0, max, 0, 100)), 0, 100)

	if math.random(0, 100) - influence <= GetFractureChance[bone] * chance then
		return true
	end
end

function BreakingBones:BreakBone(ply, bone)
	if bonestatus[ply][bone]["break"] then return end

	local _, _, bonename = string.find(bone, "_(.*)")
	bonename = string.Right(bonename, #bonename - 2)

	bonestatus[ply]["injured"] = true
	if !bonestatus[ply][bone]["injured"] then
		table.insert(bonestatus[ply]["injuredTab"], bone)
		bonestatus[ply][bone]["injured"] = true
	end
	bonestatus[ply][bone]["break"] = true
	bonestatus[ply][bone]["status"] = true
	if BoneGroupCheck[bonename] then
		local dir = BreakingBones:RightOrLeft(bone)
		bonestatus[ply][bonename]["break"][dir] = true
		bonestatus[ply][bonename]["status"][dir] = true
	end

	local force = math.abs(plyinfo[ply][bone]["AvgForce"])
	if (convars.SlowMotionMultiplayer:GetBool() or game.SinglePlayer()) and !ply.BB_IsKnockedOut and force >= 2000 then
		ply.BB_ScaleTimeStart = RealTime()
		hook.Add("Think", "BB_TimeScaleMod", function()
			ScaleTime(ply, force)
		end)
	end
	BreakSound(ragmod:GetRagmodRagdoll(ply), bone, plyinfo[ply][bone]["AvgForce"], ply)

	local netBone = table.KeyFromValue(Bones, bone)
	net.Start("BB_IsBroken")
		net.WriteUInt(netBone, 4)
		net.WriteBool(true)
		net.WriteBool(false)
	net.Send(ply)

	if bone == "ValveBiped.Bip01_Head1" then
		local headforce = plyinfo[ply][bone]["AvgForce"]
		headforce = math.Clamp(headforce, 0, 2760)
		net.Start("BB_HeadForce")
			net.WriteUInt(headforce, 12)
		net.Send(ply)
	end

	BreakingBones:SetPlayerSpeed("break", bone, ply)
end

function BreakingBones:FractureBone(ply, bone)
	if bonestatus[ply][bone]["status"] then return end

	local _, _, bonename = string.find(bone, "_(.*)")
	bonename = string.Right(bonename, #bonename - 2)

	bonestatus[ply]["injured"] = true
	if !bonestatus[ply][bone]["injured"] then
		table.insert(bonestatus[ply]["injuredTab"], bone)
		bonestatus[ply][bone]["injured"] = true
	end
	bonestatus[ply][bone]["frac"] = true
	bonestatus[ply][bone]["status"] = true
	if BoneGroupCheck[bonename] then
		local dir = BreakingBones:RightOrLeft(bone)
		bonestatus[ply][bonename]["frac"][dir] = true
		bonestatus[ply][bonename]["status"][dir] = true
	end

	BreakSound(ragmod:GetRagmodRagdoll(ply), bone, plyinfo[ply][bone]["AvgForce"], ply)

	local netBone = table.KeyFromValue(Bones, bone)
	net.Start("BB_IsFractured")
		net.WriteUInt(netBone, 4)
		net.WriteBool(true)
		net.WriteBool(false)
	net.Send(ply)

	if bone == "ValveBiped.Bip01_Head1" then
		local headforce = plyinfo[ply][bone]["AvgForce"]
		headforce = math.Clamp(headforce, 0, 2300)
		net.Start("BB_HeadForce")
			net.WriteUInt(headforce, 12)
		net.Send(ply)
	end

	BreakingBones:SetPlayerSpeed("frac", bone, ply)
end

local function AttemptToWakeHeld(ply)
	if !convars.AllowWakeup:GetBool() or !convars.HoldToWakeup:GetBool() then
		hook.Remove("Think", "BB_HoldtoWakeup"..tostring(ply))
	return end

	if ply:KeyDown(IN_JUMP) then
		local count = plyinfo[ply]["AttemptCountHeld"]
		plyinfo[ply]["AttemptCountHeld"] = math.Approach(count, 100, 1)
		plyinfo[ply]["AttemptCount"] = math.Clamp(math.Remap(count, 0, 100, 0, 10), 0, 10)
	return end

	plyinfo[ply]["AttemptCountHeld"] = 0
end

local function NetworkConsciousness(ply)
	if !convars.EnableKO:GetBool() then return end
	local netCon = math.Truncate(math.Clamp(math.Remap(plyinfo[ply]["Consciousness"], 0, 200, 0, 63), 0, 63))

	plyinfo[ply]["LastNetCon"] = plyinfo[ply]["NetCon"]
	plyinfo[ply]["NetCon"] = netCon
	if netCon != plyinfo[ply]["LastNetCon"] then
		net.Start("BB_Consciousness")
			net.WriteUInt(netCon, 6)
		net.Send(ply)
	end
end

local function IncreaseKO(ply, bone, modifier)
	if !convars.EnableKO:GetBool() or !ply:Alive() or !ragmod:IsRagdoll(ply) then return end
	local force = plyinfo[ply][bone]["AvgForce"]
	local max = 6000 * modifier
	local influence = math.Clamp(math.ceil(math.Remap(force, 0, max, 0, 100)), 0, 100)
	local maxKoAmount
	if influence < 15 then return end

	if ply.BB_IsKnockedOut then
		maxKoAmount = math.Clamp(math.Remap(SysTime() - ply.BB_KOTime, 0, 30, 200, 400), 200, 400)
	else
		maxKoAmount = 200
	end

	if ply.BB_IsKnockedOut and influence >= 25 then
		plyinfo[ply]["HitAmount"] = math.Approach(plyinfo[ply]["HitAmount"], 10, 1)
	end

	plyinfo[ply]["TimeSinceLastHit"] = CurTime()

	plyinfo[ply]["Consciousness"] = math.Clamp(plyinfo[ply]["Consciousness"] + influence, 0, maxKoAmount)

	NetworkConsciousness(ply)

	if plyinfo[ply]["Consciousness"] >= 50 and !ply.BB_ConToggle then
		ply.BB_LosingConsciousness = CurTime()
		ply.BB_ConToggle = true
	elseif plyinfo[ply]["Consciousness"] < 50 and ply.BB_ConToggle then
		ply.BB_LosingConsciousness = 0
		ply.BB_ConToggle = false
	end

	if plyinfo[ply]["Consciousness"] < 200 or ply.BB_IsKnockedOut then return end

	net.Start("BB_IsKO_Effects")
		net.WriteBool(true)
	net.Send(ply)
	net.Start("BB_IsKO_Client")
		net.WriteBool(true)
	net.Send(ply)

	ply.BB_IsKnockedOut = true
	ply.BB_KOTime = SysTime()
	ply.BB_KOTimeCount = SysTime()

	hook.Add("Think", "BB_HoldtoWakeup"..tostring(ply), function() AttemptToWakeHeld(ply) end)
end

function BreakingBones:IncreaseKOFromHit(ply, amt)
	if !convars.EnableKO:GetBool() or !ply:Alive() then return end

	plyinfo[ply]["TimeSinceLastHit"] = CurTime()

	plyinfo[ply]["Consciousness"] = math.Clamp(plyinfo[ply]["Consciousness"] + amt, 0, 200)

	NetworkConsciousness(ply)

	if plyinfo[ply]["Consciousness"] < 200 or ply.BB_IsKnockedOut then return end

	ragmod:TryToRagdoll(ply)

	net.Start("BB_IsKO_Effects")
		net.WriteBool(true)
	net.Send(ply)
	net.Start("BB_IsKO_Client")
		net.WriteBool(true)
	net.Send(ply)

	ply.BB_IsKnockedOut = true
	ply.BB_KOTime = SysTime()
	ply.BB_KOTimeCount = SysTime()

	hook.Add("Think", "BB_HoldtoWakeup"..tostring(ply), function() AttemptToWakeHeld(ply) end)
end

local function DrainKO(ply)
	if !convars.EnableKO:GetBool() or !ply:Alive() then return end
	local drainamt = 0
	local max = 1
	local difference = math.abs(CurTime() - plyinfo[ply]["TimeSinceLastHit"])
	local drainspeed
	local drainMod = plyinfo[ply]["AttemptCount"]

	drainMod = math.Clamp(math.Remap(drainMod, 0, 10, 1, 5), 1, 10)

	if ply.BB_IsKnockedOut then
		drainspeed = math.Clamp(math.Remap(plyinfo[ply]["HitAmount"], 0, 10, 10, 30), 10, 30)

	elseif !ply.BB_IsKnockedOut and plyinfo[ply]["Consciousness"] >= 100 then
		if !ply.BB_ConToggle then
			ply.BB_LosingConsciousness = CurTime()
			ply.BB_ConToggle = true
		end
		local diff = CurTime() - ply.BB_LosingConsciousness
		drainspeed = math.Clamp(math.Remap(diff, 0, 30, 10, 60), 10, 60)

	else
		ply.BB_ConToggle = false
		drainspeed = 10
	end

	drainamt = math.Clamp(math.Remap(difference, 0, drainspeed, 0, max), 0, max)

	plyinfo[ply]["Consciousness"] = math.Approach(plyinfo[ply]["Consciousness"], 0, drainamt * drainMod)

	NetworkConsciousness(ply)

	if plyinfo[ply]["Consciousness"] > 0 or !ply.BB_IsKnockedOut then return end

	net.Start("BB_IsKO_Effects")
		net.WriteBool(false)
	net.Send(ply)
	net.Start("BB_IsKO_Client")
		net.WriteBool(false)
	net.Send(ply)

	ply.BB_AwakeTime = RealTime()
	ply.BB_IsKnockedOut = false
	plyinfo[ply]["HitAmount"] = 0
	hook.Remove("Think", "BB_HoldtoWakeup"..tostring(ply))
end

local function AttemptToWake(ply)
	if !convars.AllowWakeup:GetBool() or convars.HoldToWakeup:GetBool() then
		plyinfo[ply]["AttemptCountHeld"] = 0
		plyinfo[ply]["AttemptCount"] = 0
		table.Empty(plyinfo[ply]["MashingSpeed"])
	return end

	local count = plyinfo[ply]["AttemptCount"]
	local diff = RealTime() - plyinfo[ply]["TimeSinceLastAttempt"]
	local tbl = plyinfo[ply]["MashingSpeed"]

	table.insert(tbl, diff)
	if #tbl > 5 then table.remove(tbl, 1) end

	local add = 0
	for i = 1, #tbl, 1 do
		add = add + tbl[i]
	end

	local avg = (add / #tbl)

	if avg > 0.35 then
		plyinfo[ply]["AttemptCount"] = 0
		plyinfo[ply]["TimeSinceLastAttempt"] = RealTime()
	return end

	local speed = math.Clamp(math.Remap(avg, 0.1, 0.23, 20, 1), 2, 20)

	plyinfo[ply]["AttemptCount"] = speed
	plyinfo[ply]["TimeSinceLastAttempt"] = RealTime()
end

local function ForceDirection(ply, bone, force)
	if !AllowedBones[bone] then
		return bonethresholds[bone]
	end

	local breakthresh = bonethresholds[bone]
	local rag = ragmod:GetRagmodRagdoll(ply)
	local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(rag:LookupBone(bone)))
	local anglePos = phys:GetAngles():Forward() * -1
	local angleNeg = phys:GetAngles():Forward()
	local pos = phys:LocalToWorld(phys:GetMassCenter())
	local direction = force:GetNormalized()

	local sub = anglePos - direction
	local avg = (( math.abs(sub[1]) + math.abs(sub[2]) + math.abs(sub[3]) ) / 3)
	avg = math.abs(math.Clamp(math.Remap(avg, 0, 1, 1, -1), -1, 1))
	local reductionAmt = math.Remap(avg, 0, 1, breakthresh * 0.7, breakthresh)

	return reductionAmt
end

local function TestIfCanBreak(ply, bone, force)
	local bonethresh = ForceDirection(ply, bone, plyinfo[ply][bone]["ForceRAW"])
	local fractureMul = 0.8

	if (force >= (bonethresh * fractureMul)) and not (force >= bonethresh) then
		if !FractureChance(bone, ply, 1) or bonestatus[ply][bone]["status"] then return end
		BreakingBones:FractureBone(ply, bone)
	end

	if plyinfo[ply][bone]["AfterFrac"] and bonestatus[ply][bone]["frac"] and !bonestatus[ply][bone]["break"] then -- Might remove, weakens bone when fractured
		bonethresh = bonethresh * 0.9
	end

	if (force >= bonethresh) then
		if BreakChance(bone, ply, 1) and !bonestatus[ply][bone]["break"] then
			BreakingBones:BreakBone(ply, bone)
		elseif !bonestatus[ply][bone]["status"] and FractureChance(bone, ply, 1.25) then
			BreakingBones:FractureBone(ply, bone)
		end
	end

	if !plyinfo[ply][bone]["AfterFrac"] and bonestatus[ply][bone]["frac"] and !bonestatus[ply][bone]["break"] then -- dont forget about me!! ^
		plyinfo[ply][bone]["AfterFrac"] = true
	end

	if bone == "ValveBiped.Bip01_Head1" and force >= 600 and !ply.BB_HitHead then
		IncreaseKO(ply, bone, 0.8)
		ply.BB_HitHead = true
	elseif bone == "ValveBiped.Bip01_Head1" and force < 400 and ply.BB_HitHead then
		ply.BB_HitHead = false
	end

	if bone == "ValveBiped.Bip01_Spine2" and force >= 1300 and !ply.BB_HitChest then
		IncreaseKO(ply, bone, 1.75)
		ply.BB_HitChest = true
	elseif bone == "ValveBiped.Bip01_Spine2" and force < 1000 and ply.BB_HitChest then
		ply.BB_HitChest = false
	end
end

local dislocInfo = {
	["ValveBiped.Bip01_Head1"] = {
		[1] = 1250, -- Threshold
		[2] = "ValveBiped.Bip01_Spine2", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = false -- Negative
	},
	["ValveBiped.Bip01_Pelvis"] = {
		[1] = 3000, -- Threshold
		[2] = "ValveBiped.Bip01_Spine2", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = true -- Negative
	},
	["ValveBiped.Bip01_R_UpperArm"] = {
		[1] = 300, -- Threshold
		[2] = "ValveBiped.Bip01_Spine2", -- Parent bone
		[3] = 3, -- Vector axis
		[4] = true -- Negative
	},
	["ValveBiped.Bip01_L_UpperArm"] = {
		[1] = 300, -- Threshold
		[2] = "ValveBiped.Bip01_Spine2", -- Parent bone
		[3] = 3, -- Vector axis
		[4] = false -- Negative
	},
	["ValveBiped.Bip01_R_Forearm"] = {
		[1] = 300, -- Threshold
		[2] = "ValveBiped.Bip01_R_UpperArm", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = false -- Negative
	},
	["ValveBiped.Bip01_L_Forearm"] = {
		[1] = 300, -- Threshold
		[2] = "ValveBiped.Bip01_L_UpperArm", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = false -- Negative
	},
	["ValveBiped.Bip01_R_Hand"] = {
		[1] = 160, -- Threshold
		[2] = "ValveBiped.Bip01_R_Forearm", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = false -- Negative
	},
	["ValveBiped.Bip01_L_Hand"] = {
		[1] = 160, -- Threshold
		[2] = "ValveBiped.Bip01_L_Forearm", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = false -- Negative
	},
	["ValveBiped.Bip01_R_Thigh"] = {
		[1] = 1500, -- Threshold
		[2] = "ValveBiped.Bip01_Pelvis", -- Parent bone
		[3] = 2, -- Vector axis
		[4] = true -- Negative
	},
	["ValveBiped.Bip01_L_Thigh"] = {
		[1] = 1500, -- Threshold
		[2] = "ValveBiped.Bip01_Pelvis", -- Parent bone
		[3] = 2, -- Vector axis
		[4] = true -- Negative
	},
	["ValveBiped.Bip01_R_Calf"] = {
		[1] = 800, -- Threshold
		[2] = "ValveBiped.Bip01_R_Thigh", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = false -- Negative
	},
	["ValveBiped.Bip01_L_Calf"] = {
		[1] = 800, -- Threshold
		[2] = "ValveBiped.Bip01_L_Thigh", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = false -- Negative
	},
	["ValveBiped.Bip01_R_Foot"] = {
		[1] = 400, -- Threshold
		[2] = "ValveBiped.Bip01_R_Calf", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = false -- Negative
	},
	["ValveBiped.Bip01_L_Foot"] = {
		[1] = 400, -- Threshold
		[2] = "ValveBiped.Bip01_L_Calf", -- Parent bone
		[3] = 1, -- Vector axis
		[4] = false -- Negative
	}
}

local function DislocateSound(rag, bone, force)
	-- local randomdisc = math.random(1, #Sounds["disloc"]) -- Unused for now, need dislocation sfx
	local randomsmush = math.random(1, #Sounds["smush"])
	local mass = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(rag:LookupBone(bone))):GetMass()
	local modPitch = math.Clamp(math.Remap(mass, 0, 5, 130, 70), 70, 130)
	local pitch1 = math.random(modPitch - 10, modPitch + 10)
	local pitch2 = math.random(modPitch - 10, modPitch + 10)
	local pitch3 = math.random(modPitch - 10, modPitch + 10)
	local thresh = dislocInfo[bone][1]

	local max = thresh * 4
	local min = thresh
	local forcePitchMod = math.Clamp(math.Remap(force, min, max * 2, 0, 5), 0, 5)
	local volume = math.Clamp(math.Remap(force, min, max, 85, 100), 85, 100)

	if rag:GetPossessor().BB_lastsound2_Disloc != nil and rag:GetPossessor().BB_lastsound2 then
		while randomsmush == rag:GetPossessor().BB_lastsound2_Disloc do
			randomsmush = math.random(1, #Sounds["smush"])
		end
	end

	-- local discsound = Sounds["disloc"][randomdisc] -- Unused for now, need dislocation sfx
	local smushsound = Sounds["smush"][randomsmush]

	rag:EmitSound(smushsound, volume * 0.75, pitch2 - forcePitchMod, 1, CHAN_STATIC)

	rag:GetPossessor().BB_lastsound2_Disloc = smushsound
end

local function DislocateBone(ply, bone, force)
	if bonestatus[ply][bone]["disloc"] then return end

	local _, _, bonename = string.find(bone, "_(.*)")
	bonename = string.Right(bonename, #bonename - 2)

	if BoneGroupCheck[bonename] then
		local dir = BreakingBones:RightOrLeft(bone)
		bonestatus[ply][bonename]["disloc"][dir] = true
	end

	bonestatus[ply]["injured"] = true
	if !bonestatus[ply][bone]["injured"] then
		table.insert(bonestatus[ply]["injuredTab"], bone)
		bonestatus[ply][bone]["injured"] = true
	end
	bonestatus[ply][bone]["disloc"] = true

	local rag = ragmod:GetRagmodRagdoll(ply)
	DislocateSound(rag, bone, force)

	local netBone = table.KeyFromValue(Bones, bone)
	net.Start("BB_IsDislocated")
		net.WriteUInt(netBone, 4)
		net.WriteBool(true)
	net.Send(ply)

	BreakingBones:SetPlayerSpeed("disloc", bone, ply)
end

local function TestIfCanDislocate(ply, bone, force)
	if bone == "ValveBiped.Bip01_Spine2" then return end
	local bone2 = dislocInfo[bone][2]
	local num = dislocInfo[bone][3]

	local avgF = plyinfo[ply][bone]["AvgForce"]

	local rag = ragmod:GetRagmodRagdoll(ply)
	local boneNum = rag:LookupBone(bone2)

	if !boneNum then return end

	local phys = rag:GetPhysicsObjectNum(rag:TranslateBoneToPhysBone(boneNum))
	local angles = phys:GetAngles()

	local norm = force:GetNormalized() * avgF

	local pos = plyinfo[ply][bone]["Pos"]
	local pos2 = plyinfo[ply][bone2]["Pos"]

	pos = pos + norm

	local dir = phys:WorldToLocal(pos)

	if dislocInfo[bone][4] then
		dir = dir * -1
	end

	local dirAbs = {[1] = math.abs(dir[1]), [2] = math.abs(dir[2]), [3] = math.abs(dir[3])}
	local dirAvg = (dir[1] + dirAbs[2] + dirAbs[3]) / 3
	local max = math.max(dir[1], dirAbs[2], dirAbs[3])

	local thresh = dislocInfo[bone][1]

	if dir[num] < thresh then return end

	DislocateBone(ply, bone, dir[num])
end

local function UpdateRagdollForces(ply)
	if !ragmod:IsRagdoll(ply) then return end
	local rag = ragmod:GetRagmodRagdoll(ply)
	local ragPreVel = plyinfo[ply]["Velocity"]
	local ragPreTime = ply.BB_InitTime

	for i = 0, rag:GetPhysicsObjectCount() - 1 do
		local phys = rag:GetPhysicsObjectNum(i)
		local vel = phys:GetVelocity() * 0.01905
		local mass = phys:GetMass()
		local bone = rag:GetBoneName(rag:TranslatePhysBoneToBone(i))
		local pos = phys:LocalToWorld(phys:GetMassCenter())

		if !BoneCheck[bone] then continue end

		plyinfo[ply][bone]["RagPreVel"] = plyinfo[ply][bone]["RagVel"]
		plyinfo[ply][bone]["RagVel"] = vel

		plyinfo[ply][bone]["RagPreTime"] = plyinfo[ply][bone]["RagTime"]
		plyinfo[ply][bone]["RagTime"] = CurTime()

		if !ply.BB_InitPossess then
			ragPreVel = plyinfo[ply][bone]["RagPreVel"]
			ragPreTime = plyinfo[ply][bone]["RagPreTime"]
		end

		local change = (mass * (plyinfo[ply][bone]["RagVel"] - ragPreVel))
		local changet = (plyinfo[ply][bone]["RagTime"] - ragPreTime)

		if changet < 0 then changet = 0.014999389648438 end

		local forceRAW = (change / changet)
		local force = Vector( math.abs(forceRAW[1]), math.abs(forceRAW[2]), math.abs(forceRAW[3]) )
		local avgforceRAW = ((forceRAW[1] + forceRAW[2] + forceRAW[3]) / 3)
		local avgforce = ((force[1] + force[2] + force[3]) / 3)

		local absVel = Vector( math.abs(vel[1]), math.abs(vel[2]), math.abs(vel[3]) )
		local avgvel = math.max(absVel[1], absVel[2], absVel[3])

		plyinfo[ply][bone]["Force"] = force
		plyinfo[ply][bone]["ForceRAW"] = forceRAW
		plyinfo[ply][bone]["AvgForce"] = avgforce
		plyinfo[ply][bone]["AvgForceRAW"] = avgforceRAW
		plyinfo[ply][bone]["AvgVel"] = avgvel
		plyinfo[ply][bone]["Pos"] = pos

		TestIfCanBreak(ply, bone, avgforce)
		TestIfCanDislocate(ply, bone, forceRAW)
	end
	ply.BB_InitPossess = false
end

local function IsNaN(val)
	val = tostring(val)
	return val == tostring(0/0) or val == tostring(-(0/0))
end

local function NetworkForceInfo(ply)
	if !ragmod:IsRagdoll(ply) then return end
	local rag = ragmod:GetRagmodRagdoll(ply)

	local dirNet = Vector(0,0,0)
	local forceNet = 0
	local velNet = 0

	for i = 0, #Bones, 1 do
		local bone = Bones[i]

		local force = plyinfo[ply][bone]["ForceRAW"]
		local avgforce = plyinfo[ply][bone]["AvgForce"]
		local avgvel = plyinfo[ply][bone]["AvgVel"]

		dirNet = dirNet + force
		forceNet = forceNet + avgforce
		velNet = velNet + avgvel
	end
	dirNet = dirNet / #Bones
	forceNet = forceNet / #Bones
	velNet = velNet / #Bones

	dirNet:Normalize()
	forceNet = math.Truncate(math.Clamp(forceNet, 0, 8191))
	velNet = math.Truncate(math.Clamp(velNet, 0, 63))

	if IsNaN(dirNet[1]) or IsNaN(dirNet[2]) or IsNaN(dirNet[3]) then return end
	net.Start("BB_ImpactDirection")
		net.WriteVector(dirNet)
		net.WriteUInt(forceNet, 13)
		net.WriteUInt(velNet, 6)
	net.Send(ply)
end

local function Update()
	for _, v in ipairs(player.GetHumans()) do
		if !v.BB_IsLoaded then continue end
		UpdateRagdollForces(v)
		NetworkForceInfo(v)
		DrainKO(v)
	end
end

local shouldIgnore = {}
local shouldIgnoreRag = {}
local lastPM = {}
local function CheckIfRagIsValid(rag, ply)
	local ragModel = rag:GetModel()

	if lastPM[ply] == ragModel then
		lastPM[ply] = ragModel	
	return end
	lastPM[ply] = ragModel
	if shouldIgnore[ply] or shouldIgnoreRag[ragModel] then return end

	local physBoneCheck
	local missingPB
	local filteredBones = table.ClearKeys(Bones, false)
	local hasMissing = false
	local hasExtra = false

	for i = 0, rag:GetPhysicsObjectCount() - 1 do
		local bone = rag:GetBoneName(rag:TranslatePhysBoneToBone(i))

		if BoneCheck[bone] then
			table.RemoveByValue(filteredBones, bone)
		end
	end

	for i = 0, rag:GetPhysicsObjectCount() - 1 do
		local bone = rag:GetBoneName(rag:TranslatePhysBoneToBone(i))

		if !BoneCheck[bone] or !table.IsEmpty(filteredBones) then
			physBoneCheck = true
			missingPB = missingPB or {}
	
			if !BoneCheck[bone] then
				missingPB[bone] = false
				hasExtra = true
			else
				for i = 1, #filteredBones, 1 do
					local val = filteredBones[i]
					missingPB[val] = true
					hasMissing = true
				end
			end
		end
	end

	local text
	local netInt = 0
	local startText = "will not work with"
	if hasMissing and hasExtra then
		text = "Missing and Extra"
		netInt = 1
	elseif hasMissing then
		text = "Missing"
		netInt = 2
	elseif hasExtra then
		text = "Extra"
		startText = "may not work with"
	end

	if physBoneCheck and !plyinfo[ply]["HasPrintedMessage"] then
		ply:ChatPrint(" \n".."WARNING! This playermodel "..startText.." Bone Buster!\n"..text.." bones with PhysObjects have been printed to the console.")
		local jsonTable = util.TableToJSON(missingPB)
		local compString = util.Compress(jsonTable)

		net.Start("BB_SendClientMissingPB")
			net.WriteUInt(#compString, 16)
			net.WriteData(compString, #compString)
			net.WriteUInt(netInt, 2)
		net.Send(ply)

		plyinfo[ply]["HasPrintedMessage"] = true
	elseif !physBoneCheck then
		shouldIgnoreRag[ragModel] = true
	end
end

net.Receive("BB_ClientRequestIgnore", function(_, ply)
	shouldIgnore[ply] = true
end)
net.Receive("BB_ClientRequestNotify", function(_, ply)
	shouldIgnore[ply] = false
end)

if convars.EnableMod:GetBool() then
	hook.Add("Think", "BB_UpdatePlayers", Update)
end

if !convars.HasConfiguredRagmod:GetBool() then
	RunConsoleCommand("rm_damage_phys_multiplier", 0.25)
	RunConsoleCommand("rm_enabled", 1)
	RunConsoleCommand("rm_movement_roll_force", 100)
	RunConsoleCommand("rm_limbs_force", 110)
	RunConsoleCommand("bbuster_internal_hasconfiguredragmod", 1)
end

cvars.AddChangeCallback("bbuster_enable", function(name, old, new)
	if new == 1 and old != 1 then
		hook.Add("Think", "BB_UpdatePlayers", Update)
		
		net.Start("BB_TellClientModState")
			net.WriteUInt(new, 1)
		net.Broadcast()
		
	elseif new == 0 and old != 0 then
		hook.Remove("Think", "BB_UpdatePlayers")
		game.SetTimeScale(1)

		net.Start("BB_TellClientModState")
			net.WriteUInt(new, 1)
		net.Broadcast()
		net.Start("BB_Consciousness")
			net.WriteUInt(0, 6)
		net.Broadcast()
		net.Start("BB_IsKO_Effects")
			net.WriteBool(false)
		net.Broadcast()
		net.Start("BB_IsKO_Client")
			net.WriteBool(false)
		net.Broadcast()

		for _, v in ipairs(player.GetHumans()) do
			BreakingBones:InitPlayer(v)
			v.BB_IsKnockedOut = false
			v.BB_IsDead = false
		end
	end
end)

cvars.AddChangeCallback("bbuster_ko", function(name, old, new)
	if !convars.EnableMod:GetBool() then return end
	if new == 0 and old != 0 then
		for _, v in ipairs(player.GetHumans()) do
			plyinfo[v]["Consciousness"] = 0
			v.BB_IsKnockedOut = false
		end
		net.Start("BB_Consciousness")
			net.WriteUInt(0, 6)
		net.Broadcast()
		net.Start("BB_IsKO_Effects")
			net.WriteBool(false)
		net.Broadcast()
		net.Start("BB_IsKO_Client")
			net.WriteBool(false)
		net.Broadcast()
	end
end)

hook.Add("EntityRemoved", "BB_RagdollRemovedCheck", function(ent)
	if !convars.ResetBonesAfter:GetBool() or !ragmod:IsRagmodRagdoll(ent) then return end
	local ply = ent:GetOwningPlayer()
	BreakingBones:ResetBones(ply)
end)

hook.Add("RM_RagdollReady", "BB_RagdollReady", function(rag, ply)
	ply.BB_AwakeTime = -1

	AttemptToWake(ply)
	CheckIfRagIsValid(rag, ply)

	ply.BB_InitPossess = true
end)

hook.Add("RM_OwnerInitialized", "BB_GetPlayersVel", function(_, ply)
	if !IsValid(ply) or !ply:IsValid() or ply == nil then return end
	local vel = ply:GetAbsVelocity() * 0.01905
	plyinfo[ply]["Velocity"] = vel
	ply.BB_InitTime = CurTime()
end)

hook.Add("AllowPlayerPickup", "BB_DenyPickup", function(ply, ent)
	local mass = ent:GetPhysicsObject():GetMass()
	if mass < 15 then return end
	if plyinfo[ply]["ViewSway"][0] > 1.5 then return false end
end)

hook.Add("RM_CanPlaySound", "BB_CanPlaySound", function(rag, sound)
	local ply = rag:GetPossessor()
	if ply.BB_IsKnockedOut or (ply.BB_AwakeTime != nil and (!ply.BB_IsKnockedOut and (RealTime() - 1) < ply.BB_AwakeTime)) then return false end
end)

hook.Add("RM_CanMove", "BB_CanMove", function(rag, action)
	local ply = rag:GetPossessor()
	if ply.BB_IsKnockedOut then return false end
end)

hook.Add("RM_CanAction", "BB_CanAction", function(ply, action)
	if (ply.BB_IsKnockedOut or (ply.BB_AwakeTime != nil and (!ply.BB_IsKnockedOut and (RealTime() - 0.5) < ply.BB_AwakeTime))) and action == "unpossess" then
		AttemptToWake(ply)
	return false end
end)

hook.Add("RM_CanGrab", "BB_CanGrab", function(rag, limb)
	local ply = rag:GetPossessor()

	if limb == "arm_left" and (bonestatus[ply]["ValveBiped.Bip01_L_Hand"]["status"] or bonestatus[ply]["ValveBiped.Bip01_L_Hand"]["disloc"]) then
		return false
	elseif limb == "arm_right" and (bonestatus[ply]["ValveBiped.Bip01_R_Hand"]["status"] or bonestatus[ply]["ValveBiped.Bip01_R_Hand"]["disloc"]) then
		return false
	end
end)

hook.Add("RM_CanReach", "BB_CanReach", function(rag, limb)
	local ply = rag:GetPossessor()

	if limb == "arm_left" and (bonestatus[ply]["ValveBiped.Bip01_L_UpperArm"]["break"] or bonestatus[ply]["ValveBiped.Bip01_L_UpperArm"]["disloc"]) then
		return false
	elseif limb == "arm_right" and (bonestatus[ply]["ValveBiped.Bip01_R_UpperArm"]["break"] or bonestatus[ply]["ValveBiped.Bip01_R_UpperArm"]["disloc"]) then
		return false
	end
end)

net.Receive("BoneBuster_ClientReady", function(_, ply)
	if ply.BB_IsLoaded then return end
	BreakingBones:InitPlayer(ply)
	ply.BB_IsLoaded = true

	net.Start("BB_TellClientModState")
		net.WriteUInt(convars.EnableMod:GetInt(), 1)
	net.Send(ply)

	if convars.EnableMod:GetBool() and convars.WeaponViewpunch:GetBool() then
		net.Start("BB_ChangeWSState")
			net.WriteBool(true)
		net.Send(ply)
	end
end)

hook.Add("PlayerSpawn", "BB_ResetBreaks", function(ent)
	if !ent.BB_IsLoaded then return end

	plyinfo[ent]["HasPrintedMessage"] = false

	if ent.BB_IsDead then

		ent.BB_IsDead = false

		BreakingBones:InitPlayer(ent)

		net.Start("BB_PlayerDeath")
		net.Send(ent)
	end

	for i = 0, #Bones, 1 do
		local bone = Bones[i]
		plyinfo[ent][bone]["RagPreVel"] = Vector(0,0,0)
		plyinfo[ent][bone]["RagVel"] = Vector(0,0,0)
	end
end)

hook.Add("PostPlayerDeath", "BB_MarkDead", function(ply)
	if ply.BB_IsDead then return end

	hook.Remove("Think", "BB_HoldtoWakeup"..tostring(ply))

	ply.BB_IsDead = true
	plyinfo[ply]["Consciousness"] = 0
	ply.BB_IsKnockedOut = false
	net.Start("BB_IsKO_Effects")
		net.WriteBool(false)
	net.Send(ply)
	net.Start("BB_IsKO_Client")
		net.WriteBool(false)
	net.Send(ply)

	NetworkConsciousness(ply)
end)