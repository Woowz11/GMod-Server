----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

require("ragmod")

local MOD_ENABLED
local bonestatus = BreakingBones.bonestatus
local BrokenStats = {}
local FracturedStats = {}
local isko = false
local kotime = 0
local plyinfo = {["OverallStat"] = false, ["GetUpTime"] = 0}
local info = BreakingBones.plyinfo
local Bones = BreakingBones.Bones
local convars = BreakingBones.cl_convars
local boneMaterials = {
	["ValveBiped.Bip01_Head1"] = {
		[1] = Material("normal/skull.png"),
		[2] = Material("frac/skull.png"),
		[3] = Material("broken/skull.png"),
		[4] = Material("disloc/neck.png")
	},
	["ValveBiped.Bip01_Spine2"] = {
		[1] = Material("normal/chest.png"),
		[2] = Material("frac/chest.png"),
		[3] = Material("broken/chest.png"),
	},
	["ValveBiped.Bip01_Pelvis"] = {
		[1] = Material("normal/pelvis.png"),
		[2] = Material("frac/pelvis.png"),
		[3] = Material("broken/pelvis.png"),
		[4] = Material("disloc/pelvis.png")
	},
	["ValveBiped.Bip01_R_UpperArm"] = {
		[1] = Material("normal/R-upperarm.png"),
		[2] = Material("frac/R-upperarm.png"),
		[3] = Material("broken/R-upperarm.png"),
		[4] = Material("disloc/R-upperarm.png")
	},
	["ValveBiped.Bip01_L_UpperArm"] = {
		[1] = Material("normal/L-upperarm.png"),
		[2] = Material("frac/L-upperarm.png"),
		[3] = Material("broken/L-upperarm.png"),
		[4] = Material("disloc/L-upperarm.png")
	},
	["ValveBiped.Bip01_R_Forearm"] = {
		[1] = Material("normal/R-forearm.png"),
		[2] = Material("frac/R-forearm.png"),
		[3] = Material("broken/R-forearm.png"),
		[4] = Material("disloc/R-forearm.png")
	},
	["ValveBiped.Bip01_L_Forearm"] = {
		[1] = Material("normal/L-forearm.png"),
		[2] = Material("frac/L-forearm.png"),
		[3] = Material("broken/L-forearm.png"),
		[4] = Material("disloc/L-forearm.png")
	},
	["ValveBiped.Bip01_R_Hand"] = {
		[1] = Material("normal/R-hand.png"),
		[2] = Material("frac/R-hand.png"),
		[3] = Material("broken/R-hand.png"),
		[4] = Material("disloc/R-hand.png")
	},
	["ValveBiped.Bip01_L_Hand"] = {
		[1] = Material("normal/L-hand.png"),
		[2] = Material("frac/L-hand.png"),
		[3] = Material("broken/L-hand.png"),
		[4] = Material("disloc/L-hand.png")
	},
	["ValveBiped.Bip01_R_Thigh"] = {
		[1] = Material("normal/R-femur.png"),
		[2] = Material("frac/R-femur.png"),
		[3] = Material("broken/R-femur.png"),
		[4] = Material("disloc/R-femur.png")
	},
	["ValveBiped.Bip01_L_Thigh"] = {
		[1] = Material("normal/L-femur.png"),
		[2] = Material("frac/L-femur.png"),
		[3] = Material("broken/L-femur.png"),
		[4] = Material("disloc/L-femur.png")
	},
	["ValveBiped.Bip01_R_Calf"] = {
		[1] = Material("normal/R-tibia.png"),
		[2] = Material("frac/R-tibia.png"),
		[3] = Material("broken/R-tibia.png"),
		[4] = Material("disloc/R-tibia.png")
	},
	["ValveBiped.Bip01_L_Calf"] = {
		[1] = Material("normal/L-tibia.png"),
		[2] = Material("frac/L-tibia.png"),
		[3] = Material("broken/L-tibia.png"),
		[4] = Material("disloc/L-tibia.png")
	},
	["ValveBiped.Bip01_R_Foot"] = {
		[1] = Material("normal/R-foot.png"),
		[2] = Material("frac/R-foot.png"),
		[3] = Material("broken/R-foot.png"),
		[4] = Material("disloc/R-foot.png")
	},
	["ValveBiped.Bip01_L_Foot"] = {
		[1] = Material("normal/L-foot.png"),
		[2] = Material("frac/L-foot.png"),
		[3] = Material("broken/L-foot.png"),
		[4] = Material("disloc/L-foot.png")
	}
}

local BoneGroupCheck = {
	["UpperArm"] = true,
	["Forearm"] = true,
	["Hand"] = true,
	["Thigh"] = true,
	["Calf"] = true,
	["Foot"] = true
}

local Legs = {
	[0] = "Thigh",
	[1] = "Calf",
	[2] = "Foot"
}

local function ClientInit()
	plyinfo = {
		["OverallStat"] = false,
		["GetUpTime"] = 0,
		["ImpactDir"] = {
			[1] = Vector(0,0,0),
			[2] = 0,
			[3] = 0
		}
	}

	for i = 0, #Bones, 1 do
		plyinfo[Bones[i]] = {
			["ImpactDir_Visual"] = {
				[1] = Vector(0,0,0),
				[2] = Vector(0,0,0)
			},
			["BoneAngle"] = {
				[1] = Vector(0,0,0),
				[2] = Vector(0,0,0)
			},
			["Alpha"] = 180,
			["Broken"] = false,
			["Frac"] = false,
			["Disloc"] = false
		}
	end
end
ClientInit()

net.Receive("BB_IsKO_Client", function()
	isko = net.ReadBool()
	if !isko then return end
	kotime = RealTime()
	for i = 0, #Bones, 1 do
		plyinfo[Bones[i]]["Alpha"] = 0
	end
end)

net.Receive("BB_ImpactDirection", function()
	plyinfo["ImpactDir"][1] = net.ReadVector()
	plyinfo["ImpactDir"][2] = net.ReadUInt(13)
	plyinfo["ImpactDir"][3] = net.ReadUInt(6)
end)

net.Receive("BB_ImpactDirection_Visual", function()
	local bone = net.ReadString()
	local pos1 = net.ReadVector()
	local pos2 = net.ReadVector()

	plyinfo[bone]["ImpactDir_Visual"] = {
		[1] = pos1,
		[2] = pos2
	}
end)

net.Receive("BB_BoneAngle", function()
	local bone = net.ReadString()
	local pos1 = net.ReadVector()
	local pos2 = net.ReadVector()

	plyinfo[bone]["BoneAngle"] = {
		[1] = pos1,
		[2] = pos2
	}
end)

net.Receive("BB_IsBroken", function()
	local bone = Bones[net.ReadUInt(4)]
	local stat = net.ReadBool()
	local stat2 = net.ReadBool()

	plyinfo[bone]["Broken"] = stat
	if !stat and !stat2 then
		plyinfo[bone]["Alpha"] = 180
		plyinfo["OverallStat"] = false
	else
		plyinfo[bone]["Alpha"] = 255
		plyinfo["OverallStat"] = true
	end

	if bonestatus[LocalPlayer()][bone]["break"] then
		bonestatus[LocalPlayer()][bone]["break"] = stat
		bonestatus[LocalPlayer()][bone]["status"] = stat
	return end

	bonestatus[LocalPlayer()][bone]["break"] = stat
	bonestatus[LocalPlayer()][bone]["status"] = stat

	local _, _, bonename = string.find(bone, "_(.*)")
	bonename = string.Right(bonename, #bonename - 2)

	if BoneGroupCheck[bonename] then
		local dir = BreakingBones:RightOrLeft(bone)
		bonestatus[LocalPlayer()][bonename]["break"][dir] = stat
		bonestatus[LocalPlayer()][bonename]["status"][dir] = stat
	end

	if stat then bonestatus[LocalPlayer()]["injured"] = true end

	if !stat then return end
	BreakingBones:SetPlayerSpeed("break", bone, LocalPlayer())
	BreakingBones:SetPlayerViewSway("break", bone, LocalPlayer())
	if bone != "ValveBiped.Bip01_Head1" then return end
	BreakingBones:HeadHitEffect("break")
end)

net.Receive("BB_IsFractured", function()
	local bone = Bones[net.ReadUInt(4)]
	local stat = net.ReadBool()
	local stat2 = net.ReadBool()

	plyinfo[bone]["Frac"] = stat
	if !stat and !stat2 then
		plyinfo[bone]["Alpha"] = 180
		plyinfo["OverallStat"] = false
	else
		plyinfo[bone]["Alpha"] = 255
		plyinfo["OverallStat"] = true
	end

	if bonestatus[LocalPlayer()][bone]["status"] then
		bonestatus[LocalPlayer()][bone]["frac"] = stat
		bonestatus[LocalPlayer()][bone]["status"] = stat
	return end

	bonestatus[LocalPlayer()][bone]["frac"] = stat
	bonestatus[LocalPlayer()][bone]["status"] = stat

	local _, _, bonename = string.find(bone, "_(.*)")
	bonename = string.Right(bonename, #bonename - 2)

	if BoneGroupCheck[bonename] then
		local dir = BreakingBones:RightOrLeft(bone)
		bonestatus[LocalPlayer()][bonename]["frac"][dir] = stat
		bonestatus[LocalPlayer()][bonename]["status"][dir] = stat
	end

	if stat then bonestatus[LocalPlayer()]["injured"] = true end

	if !stat then return end
	BreakingBones:SetPlayerSpeed("frac", bone, LocalPlayer())
	BreakingBones:SetPlayerViewSway("frac", bone, LocalPlayer())
	if bone != "ValveBiped.Bip01_Head1" then return end
	BreakingBones:HeadHitEffect("frac")
end)

net.Receive("BB_IsDislocated", function()
	local bone = Bones[net.ReadUInt(4)]
	local stat = net.ReadBool()

	plyinfo[bone]["Disloc"] = stat
	bonestatus[LocalPlayer()][bone]["disloc"] = stat

	local _, _, bonename = string.find(bone, "_(.*)")
	bonename = string.Right(bonename, #bonename - 2)

	if BoneGroupCheck[bonename] then
		local dir = BreakingBones:RightOrLeft(bone)
		bonestatus[LocalPlayer()][bonename]["disloc"][dir] = stat
	end

	if stat then bonestatus[LocalPlayer()]["injured"] = true end

	if !stat then return end
	BreakingBones:SetPlayerSpeed("disloc", bone, LocalPlayer())
	BreakingBones:SetPlayerViewSway("disloc", bone, LocalPlayer())
end)

net.Receive("BB_ClearAllBones", function()
	for i = 0, #Bones, 1 do
		plyinfo[Bones[i]]["Alpha"] = 180
	end
	plyinfo["OverallStat"] = false

	bonestatus[LocalPlayer()]["injured"] = false
end)

net.Receive("BB_ReEvaluatePlayerStats", function()
	BreakingBones:ReEvaluatePlayerSway(LocalPlayer())
	BreakingBones:ReEvaluatePlayerSpeed(LocalPlayer())
end)

net.Receive("BB_PlayerDeath", function()
	BreakingBones:InitPlayer(LocalPlayer())
	ClientInit()
end)

local textShow = nil
local textNum = nil
net.Receive("BB_HTW_Cvar", function()
	textNum = net.ReadUInt(1)
end)
net.Receive("BB_AW_Cvar", function()
	local int = net.ReadUInt(1)

	if int == 1 then
		textShow = true
	else
		textShow = false
	end
end)

local splitTab = {
	[0] = "==============================================================",
	[1] = "==========================================================================",
	[2] = "================================================================"
}

net.Receive("BB_SendClientMissingPB", function()
	if convars.IgnoreBadPM:GetBool() then return end
	local amount = net.ReadUInt(16)
	local compString = net.ReadData(amount)
	local decompString = util.Decompress(compString)
	local tab = util.JSONToTable(decompString)

	local int = net.ReadUInt(2)
	local split = splitTab[int]
	print(split)

	for _, bone in ipairs(table.GetKeys(tab)) do
		local isMissing = tab[bone]

		if isMissing then continue end
		print("EXTRA              "..tostring(bone))
	end

	for _, bone in ipairs(table.GetKeys(tab)) do
		local isMissing = tab[bone]

		if !isMissing then continue end
		print("MISSING            "..tostring(bone))
	end

	print(split)
	print("Manage this warning with 'bbuster_pm_ignorewarning'".."\n")
end)

cvars.AddChangeCallback("bbuster_pm_ignorewarning", function(name, old, new)
	if !MOD_ENABLED then return end

	if new == 1 and new != old then
		net.Start("BB_ClientRequestIgnore")
		net.SendToServer()
	end
	if new == 0 and new != old then
		net.Start("BB_ClientRequestNotify")
		net.SendToServer()
	end
end)

local ScrW_Percent = math.Remap(ScrW(), 0, 1920, 0, 1)
local ScrH_Percent = math.Remap(ScrH(), 0, 1080, 0, 1)

local aspectRatio = ScrW() / ScrH()
local ScrAR = math.Remap(aspectRatio, 0, 1.7777777777778, 0, 1)
local ScrAR_Inv = math.Remap(aspectRatio, 0, 1.7777777777778, 2, 1)

local scale = 0.9
local scale_norm = 0.5
local w = (625 * ScrW_Percent) * scale
local h = ((1000 * ScrH_Percent) * ScrAR) * scale
local w_norm = (625 * ScrW_Percent) * scale_norm
local h_norm = ((1000 * ScrH_Percent) * ScrAR) * scale_norm

local posX = ScrW() * (0.08 * ScrAR_Inv) + convars.HUD_X_Pos:GetFloat()
local posY = ScrH() * (0.075 * ScrAR_Inv) - convars.HUD_Y_Pos:GetFloat()
local posX_norm = ScrW() * (0.14 * ScrAR_Inv) + convars.HUD_X_Pos_Small:GetFloat()
local posY_norm = ScrH() * (0.525 * ScrAR_Inv) - convars.HUD_Y_Pos_Small:GetFloat()

local modified_posX = posX_norm
local modified_posY = posY_norm
local modified_W = w_norm
local modified_H = h_norm

local speed = 1
local speedRag = 2

local posX_Default = ScrW() * (0.08 * ScrAR_Inv)
local posY_Default = ScrH() * (0.075 * ScrAR_Inv)
local posX_norm_Default = ScrW() * (0.14 * ScrAR_Inv)
local posY_norm_Default = ScrH() * (0.525 * ScrAR_Inv)
cvars.AddChangeCallback("bbuster_hud_xpos_add", function(name, old, new)
	posX = posX_Default + new
end)
cvars.AddChangeCallback("bbuster_hud_ypos_add", function(name, old, new)
	posY = posY_Default - new
end)
cvars.AddChangeCallback("bbuster_hudsmall_xpos_add", function(name, old, new)
	posX_norm = posX_norm_Default + new
end)
cvars.AddChangeCallback("bbuster_hudsmall_ypos_add", function(name, old, new)
	posY_norm = posY_norm_Default - new
end)

local function RenderSkeleHud()
	if isko then
		modified_posX = posX
		modified_posY = posY

		modified_W = w
		modified_H = h

		for i = 0, #Bones, 1 do
			plyinfo[Bones[i]]["Alpha"] = 0
		end
	return end

	for i = 0, #Bones, 1 do
		local bone = Bones[i]
		local tab = boneMaterials[bone]
		local material
		local colorR = 255
		local colorG = 255
		local colorB = 255
		local colorA = 255

		if plyinfo[bone]["Broken"] then
			material = tab[3]

		elseif plyinfo[bone]["Frac"] then
			material = tab[2]

		else
			material = tab[1]
			colorR = 200
			colorG = 200
			colorB = 200
			colorA = 180
		end

		local alpha = plyinfo[bone]["Alpha"]
		surface.SetMaterial(material)
		surface.SetDrawColor(colorR, colorG, colorB, plyinfo[bone]["Alpha"])

		if ragmod:IsRagdoll(LocalPlayer()) then
			modified_posX = Lerp(RealFrameTime() * speedRag, modified_posX, posX)
			modified_posY = Lerp(RealFrameTime() * speedRag, modified_posY, posY)

			modified_W = Lerp(RealFrameTime() * speedRag, modified_W, w)
			modified_H = Lerp(RealFrameTime() * speedRag, modified_H, h)

			plyinfo[bone]["Alpha"] = Lerp(RealFrameTime() * 10, alpha, colorA)
			plyinfo["GetUpTime"] = RealTime()

			if !convars.EnableHUD:GetBool() then return end
			surface.DrawTexturedRect(modified_posX, modified_posY, modified_W, modified_H)
		else
			modified_posX = Lerp(RealFrameTime() * speed, modified_posX, posX_norm)
			modified_posY = Lerp(RealFrameTime() * speed, modified_posY, posY_norm)

			modified_W = Lerp(RealFrameTime() * speed, modified_W, w_norm)
			modified_H = Lerp(RealFrameTime() * speed, modified_H, h_norm)

			if plyinfo["OverallStat"] and !(RealTime() - plyinfo["GetUpTime"] > 2) then
				plyinfo[bone]["Alpha"] = Lerp(RealFrameTime() * 7.5, alpha, colorA)

			elseif plyinfo["OverallStat"] and (RealTime() - plyinfo["GetUpTime"] > 2) then
				plyinfo[bone]["Alpha"] = Lerp(RealFrameTime() * 7.5, alpha, colorA * 0.3)

			elseif RealTime() - plyinfo["GetUpTime"] > 2 then
				plyinfo[bone]["Alpha"] = Lerp(RealFrameTime() * 7.5, alpha, 0)
			end

			if !convars.EnableHUD:GetBool() then return end
			surface.DrawTexturedRect(modified_posX, modified_posY, modified_W, modified_H)
		end
	end

	for i = 0, #Bones, 1 do
		local bone = Bones[i]
		local tab = boneMaterials[bone]
		local colorR = 255
		local colorG = 255
		local colorB = 255

		local material2 = tab[4] or nil

		local a = math.Clamp(plyinfo[bone]["Alpha"] * 2, 0, 255)

		surface.SetDrawColor(colorR, colorG, colorB, a)

		if plyinfo[bone]["Disloc"] and material2 != nil then
			surface.SetMaterial(material2)
			if !convars.EnableHUD:GetBool() then return end
			surface.DrawTexturedRect(modified_posX, modified_posY, modified_W, modified_H)
		end
	end
end

local textDisplay = {
	[0] = {
		text = "Mash SPACEBAR to wake up",
		font = "HudHintTextLarge",
		pos = {
			[1] = ScrW() * 0.5,
			[2] = ScrH() * 0.8
		},
		xalign = TEXT_ALIGN_CENTER,
		yalign = TEXT_ALIGN_CENTER,
		color = Color(255,255,255,255)
	},
	[1] = {
		text = "Hold SPACEBAR to wake up",
		font = "HudHintTextLarge",
		pos = {
			[1] = ScrW() * 0.5,
			[2] = ScrH() * 0.8
		},
		xalign = TEXT_ALIGN_CENTER,
		yalign = TEXT_ALIGN_CENTER,
		color = Color(255,255,255,255)
	},
}

local function RenderText()
	if !convars.ShowKOHelptext:GetBool() or !textShow or !isko then return end
	if kotime > RealTime() - 2 then
		textDisplay[textNum]["color"]["a"] = 0
	return end
	textDisplay[textNum]["color"]["a"] = Lerp(RealFrameTime() * 2, textDisplay[textNum]["color"]["a"], 255)
	if LocalPlayer():GetViewEntity() != LocalPlayer() then return end
	draw.Text(textDisplay[textNum])
end

local function RevealHead(ragdoll) -- Taken from RagMod Reworked
	if not ragdoll.Ragmod_Bones or not ragdoll.Ragmod_Bones.Head then return end
	ragdoll:ManipulateBoneScale(ragdoll.Ragmod_Bones.Head, Vector(1, 1, 1))
end

hook.Add("RM_CanChangeCamera", "BB_AllowCustomView", function(ply)
	if ragmod:GetPlayerViewType(ply) == "thirdperson" and MOD_ENABLED then return false end
end)

local function ConvertCamRelative(vector, pos, ang)
	local vectorPos = pos + vector
	local vecAng = vector:Angle()
	return WorldToLocal(vectorPos, vecAng, pos, ang)
end

local speedPunch1 = 0
local speedPunch2 = 0
local speedPunch3 = 0
local vel1 = 0
local vel2 = 0
local vel3 = 0
local speed_vps = 1

local Ang = 0
local forceAmt = 0
local punch1 = 0
local punch2 = 0
local punch3 = 0
local modSpeed = 0

local max = 0
local force1 = 0
local force2 = 0
local force3 = 0

local SineTab = {}

local function Reset()
	Ang = 0
	forceAmt = 0
	punch1 = 0
	punch2 = 0
	punch3 = 0
	modSpeed = 7
	max = 0
	force1 = 0
	force2 = 0
	force3 = 0

	speedPunch1 = 0
	speedPunch2 = 0
	speedPunch3 = 0
	vel1 = 0
	vel2 = 0
	vel3 = 0
	speed_vps = 1

	SineTab = nil
end

local function CalculateSine(name, lerpspd, change, min, max) -- I made this before I found out TimedSin() and TimedCos() existed. I don't care to update this.
	SineTab = SineTab or {}
	if SineTab[name] == nil then
		SineTab[name] = {}
		SineTab[name]["Angle"] = 0
		SineTab[name]["Angle_Cos"] = 0
		SineTab[name]["RandomNum1"] = math.random(min, max)
		SineTab[name]["RandomNum2"] = math.random(min, max)
		SineTab[name]["Lerp1"] = 0
		SineTab[name]["Lerp2"] = 0
	end

	local truncateAng = math.Truncate( SineTab[name]["Angle"] )
	local truncateAng_Cos = math.Truncate( SineTab[name]["Angle_Cos"] )

	if truncateAng >= 360 then
		SineTab[name]["Angle"] = 0
		SineTab[name]["RandomNum1"] = math.random(min, max)
	end
	if truncateAng_Cos >= 360 then
		SineTab[name]["Angle_Cos"] = 0
		SineTab[name]["RandomNum2"] = math.random(min, max)
	end

	SineTab[name]["Lerp1"] = Lerp(RealFrameTime() * (lerpspd * change), SineTab[name]["Lerp1"], SineTab[name]["RandomNum1"])
	SineTab[name]["Lerp2"] = Lerp(RealFrameTime() * (lerpspd * change), SineTab[name]["Lerp2"], SineTab[name]["RandomNum2"])

	local timechange = math.Remap(RealFrameTime(), 0.003, 0.1, 1, 30) -- I am really not proud of this band-aid fix but it works... It makes the sine speed up as the framerate lowers

	SineTab[name]["Angle"] = math.Approach(SineTab[name]["Angle"], 360, (change * SineTab[name]["Lerp1"]) * timechange)
	SineTab[name]["Angle_Cos"] = math.Approach(SineTab[name]["Angle_Cos"], 360, (change * SineTab[name]["Lerp2"]) * timechange)

	return math.sin( math.rad(SineTab[name]["Angle"]) ), math.cos( math.rad(SineTab[name]["Angle_Cos"]) )
end

local function CalcSpeedViewPunch(speed, speedAlt, speedinv, speed4) -- I made this before I found out TimedSin() and TimedCos() existed. I don't care to update this.
	local num1 = 20
	local num2 = 20
	local num3 = 15

	local sine, cosine = CalculateSine("normal", 2, speed, 0.5, 1.25)
	local sine_fast, cosine_fast = CalculateSine("fast", 15, speed, 2.5, 4.5)

	vel1 = ((num1 * sine) + (7.5 * cosine_fast)) * speed4
	vel2 = (num2 * cosine) * speed4
	vel3 = (num3 * ((sine + cosine) / 2)) * speed4

	speedPunch1 = Lerp(RealFrameTime() * speedAlt, speedPunch1, vel1 * speed)
	speedPunch2 = Lerp(RealFrameTime() * speedAlt, speedPunch2, vel2 * speed)
	speedPunch3 = Lerp(RealFrameTime() * speedAlt, speedPunch3, vel3 * speed)

	if !convars.CameraShakeAir:GetBool() then return 0, 0, 0 end
	return speedPunch1, speedPunch2, speedPunch3
end

local speed2 = 0
local function CalcLerpSpeed()
	if forceAmt >= max then
		max = forceAmt
		speed2 = 1000
	else
		speed2 = 5
		max = Lerp(RealFrameTime() * 1.5, max, forceAmt)
	end

	Ang = Lerp(RealFrameTime() * 3.5, Ang, max)

	local diff = max - Ang

	if diff < 0 then
		return max, 2
	else
		return max, 7
	end
end



local RL = {
	[0] = "R",
	[1] = "L"
}

local function CheckLegStatus(ply)
	local R = false
	local L = false
	local state = false
	local dir = nil

	for i = 0, #Legs, 1 do
		local part = Legs[i]

		for i = 0, #RL, 1 do
			local dirTab = RL[i]
			if bonestatus[ply][part]["status"][dirTab] or bonestatus[ply][part]["disloc"][dirTab] then
				state = true
				dir = dirTab

				if dirTab == "R" then
					R = true
				end
				if dirTab == "L" then
					L = true
				end

			end
		end
	end
	if (R and L) or bonestatus[ply]["ValveBiped.Bip01_Pelvis"]["status"] then
		state = true
		dir = "both"
	end

	return state, dir
end

local sin_ang = 0
local function Sine(change, c_R, c_L, neg) -- I made this before I found out TimedSin() and TimedCos() existed. I don't care to update this.
	local truncate = math.Truncate(sin_ang)

	if truncate >= 360 or truncate <= -360 then
		sin_ang = 0
	end

	if neg then
		if sin_ang < 0 and sin_ang >= -180 then
			change = c_L
		elseif sin_ang < -180 and sin_ang >= -360 then
			change = c_R
		end

		local timechange = math.Remap(RealFrameTime(), 0.003, 0.1, 1, 30) -- I am really not proud of this band-aid fix but it works... It makes the sine speed up as the framerate lowers

		sin_ang = math.Approach(sin_ang, -360, (1 * change) * timechange)
		local rad = math.rad(sin_ang)
		local sin = math.sin(rad)

		return sin
	end

	if sin_ang > 0 and sin_ang <= 180 then
		change = c_R
	elseif sin_ang > 180 and sin_ang <= 360 then
		change = c_L
	end

	local timechange = math.Remap(RealFrameTime(), 0.003, 0.1, 1, 30) -- I am really not proud of this band-aid fix but it works... It makes the sine speed up as the framerate lowers

	sin_ang = math.Approach(sin_ang, 360, (1 * change) * timechange)
	local rad = math.rad(sin_ang)
	local sin = math.sin(rad)

	return sin
end

local lerp_limp = 0
local keys = IN_FORWARD + IN_BACK + IN_MOVERIGHT + IN_MOVELEFT
local keysLeft = IN_FORWARD + IN_BACK + IN_MOVERIGHT
local keysRight = IN_FORWARD + IN_BACK + IN_MOVELEFT
local keysFB = IN_FORWARD + IN_BACK
local keysLR = IN_MOVERIGHT + IN_MOVELEFT
local negative = false
local sine_pos = false
local sine_neg = true

local function FirstPersonViewBob(ply, origin, angles, fov)
	local state, dir = CheckLegStatus(ply)
	local x, y, z = ply:GetAbsVelocity():Unpack()
	x, y, z = math.abs(x), math.abs(y), math.abs(z)
	local vel = math.max(x, y, z)

	if vel < 20 or !ply:KeyDown(keys) or !ply:OnGround() or !state then
		lerp_limp = Lerp(RealFrameTime() * 5, lerp_limp, 0)
		limpAbs = math.abs(lerp_limp)
		local newAngles = Angle(angles[1] + (limpAbs * 0.25), angles[2], angles[3] + lerp_limp)

		sin_ang = 0
		negative = false

		return {
			origin = origin,
			angles = newAngles,
			fov = fov,
		}
	end
	ply.BB_ViewBobMul = ply.BB_ViewBobMul or 1
	local mul = ply.BB_ViewBobMul
	local viewb_other = info[ply]["ViewBobOther"]
	local viewb_R = info[ply]["ViewBob_RL"]["R"]
	local viewb_L = info[ply]["ViewBob_RL"]["L"]

	if viewb_other != 1 then
		viewb_R = math.Clamp(viewb_R + viewb_other, 1, 2)
		viewb_L = math.Clamp(viewb_L + viewb_other, 1, 2)
	end

	local amt = 5

	local change = math.Clamp(math.Remap(mul, 1, 2, 1, 0.5), 0.5, 1)
	local change_R = math.Clamp(math.Remap(viewb_R, 1, 2, 1, 0.5), 0.5, 1)
	local change_L = math.Clamp(math.Remap(viewb_L, 1, 2, 1, 0.5), 0.5, 1)

	local speed = 1
	if ply:KeyDown(IN_SPEED) then
		speed = 1.5
	end
	if ply:KeyDown(IN_MOVELEFT) and !ply:KeyDown(keysLeft) and dir != "L" then
		negative = true
		sine_pos = true
		sine_neg = false
	end
	if ply:KeyDown(IN_MOVERIGHT) and !ply:KeyDown(keysRight) and !(dir == "R" or dir == "both") then
		negative = true
	elseif ply:KeyDown(IN_MOVERIGHT) and !ply:KeyDown(keysRight) and dir != "R" then
		sine_pos = true
		sine_neg = false
	end

	if dir != "both" then
		speed = speed * 1.75
	end

	if dir == "both" and sine_pos and ply:KeyPressed(keysFB) and !ply:KeyDown(keysLR) then
		negative = true
	elseif dir == "both" and ply:KeyPressed(keysFB) then
		sine_pos = true
		sine_neg = false
	end

	if dir == "both" and sine_neg and ply:KeyPressed(keysFB) and !ply:KeyDown(keysLR) then
		negative = false
	elseif dir == "both" and ply:KeyPressed(keysFB) then
		sine_pos = false
		sine_neg = true
	end

	local sine = Sine(change * speed, change_R * speed, change_L * speed, negative)

	if sine > 0 then
		sine_pos = true
		sine_neg = false

		mul = viewb_R
	elseif sine < 0 then
		sine_pos = false
		sine_neg = true

		mul = viewb_L
	end


	local addAng = (amt * mul) * sine

	if addAng < 0 and dir == "L" then
		addAng = 0
	end

	if addAng < 0 and dir == "R" then
		addAng = 0
	elseif addAng > 0 and dir == "L" then
		addAng = -addAng
	end

	lerp_limp = Lerp(RealFrameTime() * 5, lerp_limp, addAng)

	limpAbs = math.abs(lerp_limp)

	local newAngles = Angle(angles[1] + (limpAbs * 0.25), angles[2], angles[3] + lerp_limp)

	return {
		origin = origin,
		angles = newAngles,
		fov = fov,
	}
end

local function CalcView(ply, origin, angles, fov, _, _)
	if ply:InVehicle() or ply:GetViewEntity() != ply or ragmod:GetPlayerViewType(ply) != "thirdperson" then
		Reset()
	return end

	if !ragmod:IsRagdoll(ply) and bonestatus[ply]["injured"] and ply:GetViewEntity() == ply then
		local view = FirstPersonViewBob(ply, origin, angles, fov)
		Reset()
		return view
	elseif !ragmod:IsRagdoll(ply) then return end

	local dir, force, vel = plyinfo["ImpactDir"][1], plyinfo["ImpactDir"][2], plyinfo["ImpactDir"][3]
	local rag = ragmod:GetRagmodRagdoll(ply)
	RevealHead(rag)
	local distance = 100
	local radius = 3
	local viewOrigin = rag:GetPos() + Vector(0, 0, 20)

	local relForcePos, _ = ConvertCamRelative(dir, origin, angles)

	forceAmt = math.Clamp(math.Remap(force, 0, 5000, 0, 200), 0, 40)

	local vel4 = math.Clamp(math.Remap(vel, 25, 45, 0.65, 1), 0.65, 1)
	local vel3 = math.Clamp(math.Remap(vel, 0, 20, 1, 0.5), 0.5, 1)
	local vel2 = math.Clamp(math.Remap(vel, 0, 20, 0.75, 1.5), 0.75, 1.5)
	vel = math.Clamp(math.Remap(vel, 0, 20, 0, 1.5), 0, 1.5)

	local speedViewpunch1, speedViewpunch2, speedViewpunch3 = CalcSpeedViewPunch(vel, vel2, vel3, vel4)

	local newForce, speed = CalcLerpSpeed()

	force1 = Lerp(RealFrameTime() * speed2, force1, relForcePos[3])
	force2 = Lerp(RealFrameTime() * speed2, force2, relForcePos[2])
	force3 = Lerp(RealFrameTime() * speed2, force3, relForcePos[1])

	punch1 = Lerp( RealFrameTime() * speed, punch1, newForce * force1 )
	punch2 = Lerp( RealFrameTime() * speed, punch2, newForce * force2 )
	punch3 = Lerp( RealFrameTime() * speed, punch3, newForce * force3 )

	local newPunch1
	if punch1 < 0 then
		newPunch1 = punch1 * 0.4
	else
		newPunch1 = punch1
	end

	local punch2ABS = -math.abs(punch2)

	local pitch = angles[1] + ((newPunch1 - punch3) - punch2ABS) + speedViewpunch1
	local yaw = angles[2] - punch2 + speedViewpunch2
	local roll = angles[3] + (punch2 * 1.5) + speedViewpunch3

	if !convars.CameraShake:GetBool() then pitch, yaw, roll = angles[1] + speedViewpunch1, angles[2] + speedViewpunch2, angles[3] + speedViewpunch3 end

	local finalAng = Angle( pitch, yaw, roll )

	local tr = {
		start = viewOrigin,
		endpos = viewOrigin - angles:Forward() * distance,
		filter = {rag},
		maxs = Vector(radius, radius, radius),
		mins = Vector(-radius, -radius, -radius)
	}

	local trR = util.TraceHull(tr)

	local view = {
		origin = trR.HitPos,
		angles = finalAng,
		fov = fov,
		drawviewer = false,
	}

	return view
end

local clr = Color(255, 255, 150, 255)
local clr2 = Color(150, 255, 255)

local hideHUD = {
	["CHudDamageIndicator"] = true
}

hook.Add("HUDShouldDraw", "BB_HideHud", function(name)
	if (hideHUD[name]) and MOD_ENABLED then return false end
end )

hook.Add("InitPostEntity", "BB_InitClient", function()
	BreakingBones:InitPlayer(LocalPlayer())
end)
BreakingBones:InitPlayer(LocalPlayer())

local function AddHooks()
	hook.Add("CalcView", "BB_CustomTPView", CalcView)
	hook.Add("HUDPaint", "BB_RenderText", RenderText)
	hook.Add("HUDPaint", "BB_SkeletonHUD", RenderSkeleHud)
end

local function RemoveHooks()
	hook.Remove("CalcView", "BB_CustomTPView")
	hook.Remove("HUDPaint", "BB_RenderText")
	hook.Remove("HUDPaint", "BB_SkeletonHUD")
end

net.Receive("BB_TellClientModState", function()
	local int = net.ReadUInt(1)
	MOD_ENABLED = tobool(int)
	
	if MOD_ENABLED then
		AddHooks()
		ClientInit()
		BreakingBones:InitPlayer(LocalPlayer())
	else
		RemoveHooks()
	end
end)

net.Receive("BB_TellClientResetBones", function()
	BreakingBones:ResetBones(LocalPlayer())
	ClientInit()
end)