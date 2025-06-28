----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

local plyinfo = BreakingBones.plyinfo
local bonestatus = BreakingBones.bonestatus
local LegGroups = BreakingBones.LegGroups
local ArmGroups = BreakingBones.ArmGroups

local RL = {
	[0] = "R",
	[1] = "L"
}

local Legs = {
	[0] = "Thigh",
	[1] = "Calf",
	[2] = "Foot"
}

local LegsPelvis = {
	[0] = "ValveBiped.Bip01_Pelvis",
	[1] = "ValveBiped.Bip01_R_Thigh",
	[2] = "ValveBiped.Bip01_L_Thigh",
	[3] = "ValveBiped.Bip01_R_Calf",
	[4] = "ValveBiped.Bip01_L_Calf",
	[5] = "ValveBiped.Bip01_R_Foot",
	[6] = "ValveBiped.Bip01_L_Foot"
}

local Arms = {
	[0] = "ValveBiped.Bip01_R_UpperArm",
	[1] = "ValveBiped.Bip01_L_UpperArm",
	[2] = "ValveBiped.Bip01_R_Forearm",
	[3] = "ValveBiped.Bip01_L_Forearm",
	[4] = "ValveBiped.Bip01_R_Hand",
	[5] = "ValveBiped.Bip01_L_Hand",
}

local function CheckLegs(ply)
	local r = false
	local l = false

	for i = 0, #Legs, 1 do
		local part = Legs[i]

		if bonestatus[ply][part]["status"]["R"] then
			r = true
		end
		if bonestatus[ply][part]["status"]["L"] then
			l = true
		end
	end

	if r and l then
		return true
	else
		return false
	end
end

function BreakingBones:SetPlayerSpeed(type, bone, ply)
	local maxNorm = ply:GetMaxSpeed()
	local runNorm = ply:GetRunSpeed()
	local walkNorm = ply:GetWalkSpeed()
	local slowwalkNorm = ply:GetSlowWalkSpeed()
	local mul = plyinfo[ply]["MaxSpeed"]
	local viewb = plyinfo[ply]["ViewBob"]
	local pelvis = "ValveBiped.Bip01_Pelvis"

	for i = 0, #RL, 1 do
		local dir = RL[i]
		local viewb_RL = plyinfo[ply]["ViewBob_RL"][dir]
		if type == "break" then
			if string.EndsWith(bone, "Thigh") and bonestatus[ply]["Thigh"]["break"][dir] and !bonestatus[ply]["Thigh"]["check_break"][dir] and !bonestatus[ply]["Thigh"]["frac"][dir] then
				mul = mul - 0.5
				viewb = viewb + 0.5
				viewb_RL = viewb_RL + 0.5

				bonestatus[ply]["Thigh"]["check_break"][dir] = true

			elseif string.EndsWith(bone, "Thigh") and bonestatus[ply]["Thigh"]["break"][dir] and !bonestatus[ply]["Thigh"]["check_break"][dir] then
				mul = mul - 0.25
				viewb = viewb + 0.25
				viewb_RL = viewb_RL + 0.25

				bonestatus[ply]["Thigh"]["check_break"][dir] = true
			end

			if string.EndsWith(bone, "Calf") and bonestatus[ply]["Calf"]["break"][dir] and !bonestatus[ply]["Calf"]["check_break"][dir] and !bonestatus[ply]["Calf"]["frac"][dir] then
				mul = mul - 0.3
				viewb = viewb + 0.3
				viewb_RL = viewb_RL + 0.3

				bonestatus[ply]["Calf"]["check_break"][dir] = true

			elseif string.EndsWith(bone, "Calf") and bonestatus[ply]["Calf"]["break"][dir] and !bonestatus[ply]["Calf"]["check_break"][dir] then
				mul = mul - 0.15
				viewb = viewb + 0.15
				viewb_RL = viewb_RL + 0.15

				bonestatus[ply]["Calf"]["check_break"][dir] = true
			end

			if string.EndsWith(bone, "Foot") and bonestatus[ply]["Foot"]["break"][dir] and !bonestatus[ply]["Foot"]["check_break"][dir] and !bonestatus[ply]["Foot"]["frac"][dir] then
				mul = mul - 0.2
				viewb = viewb + 0.2
				viewb_RL = viewb_RL + 0.2

				bonestatus[ply]["Foot"]["check_break"][dir] = true

			elseif string.EndsWith(bone, "Foot") and bonestatus[ply]["Foot"]["break"][dir] and !bonestatus[ply]["Foot"]["check_break"][dir] then
				mul = mul - 0.1
				viewb = viewb + 0.1
				viewb_RL = viewb_RL + 0.1

				bonestatus[ply]["Foot"]["check_break"][dir] = true
			end
		end

		if type == "frac" then
			if string.EndsWith(bone, "Thigh") and bonestatus[ply]["Thigh"]["frac"][dir] and !bonestatus[ply]["Thigh"]["check_frac"][dir] and !bonestatus[ply]["Thigh"]["check_break"][dir] then
				mul = mul - 0.25
				viewb = viewb + 0.25
				viewb_RL = viewb_RL + 0.25

				bonestatus[ply]["Thigh"]["check_frac"][dir] = true
			end

			if string.EndsWith(bone, "Calf") and bonestatus[ply]["Calf"]["frac"][dir] and !bonestatus[ply]["Calf"]["check_frac"][dir] and !bonestatus[ply]["Calf"]["check_break"][dir] then
				mul = mul - 0.15
				viewb = viewb + 0.15
				viewb_RL = viewb_RL + 0.15

				bonestatus[ply]["Calf"]["check_frac"][dir] = true
			end

			if string.EndsWith(bone, "Foot") and bonestatus[ply]["Foot"]["frac"][dir] and !bonestatus[ply]["Foot"]["check_frac"][dir] and !bonestatus[ply]["Foot"]["check_break"][dir] then
				mul = mul - 0.1
				viewb = viewb + 0.1
				viewb_RL = viewb_RL + 0.1

				bonestatus[ply]["Foot"]["check_frac"][dir] = true
			end
		end

		if type == "disloc" then
			if string.EndsWith(bone, "Thigh") and bonestatus[ply]["Thigh"]["disloc"][dir] then
				mul = mul - 0.4
				viewb = viewb + 0.4
				viewb_RL = viewb_RL + 0.4
			end

			if string.EndsWith(bone, "Calf") and bonestatus[ply]["Calf"]["disloc"][dir] then
				mul = mul - 0.2
				viewb = viewb + 0.2
				viewb_RL = viewb_RL + 0.2
			end

			if string.EndsWith(bone, "Foot") and bonestatus[ply]["Foot"]["disloc"][dir] then
				mul = mul - 0.15
				viewb = viewb + 0.15
				viewb_RL = viewb_RL + 0.15
			end
		end

		plyinfo[ply]["ViewBob_RL"][dir] = math.Clamp(viewb_RL, 1, 2)
	end

	local otherVB = plyinfo[ply]["ViewBobOther"]
	if type == "break" then
		if string.EndsWith(bone, "Pelvis") and bonestatus[ply][pelvis]["break"] and !bonestatus[ply][pelvis]["check_break"] and !bonestatus[ply][pelvis]["frac"] then
			mul = mul - 0.5
			viewb = viewb + 0.5
			otherVB = otherVB + 0.5

			bonestatus[ply][pelvis]["check_break"] = true

		elseif string.EndsWith(bone, "Pelvis") and bonestatus[ply][pelvis]["break"] and !bonestatus[ply][pelvis]["check_break"] then
			mul = mul - 0.3
			viewb = viewb + 0.3
			otherVB = otherVB + 0.3

			bonestatus[ply][pelvis]["check_break"] = true
		end
	end

	if type == "frac" then
		if string.EndsWith(bone, "Pelvis") and bonestatus[ply][pelvis]["frac"] and !bonestatus[ply][pelvis]["check_frac"] and !bonestatus[ply][pelvis]["check_break"] then
			mul = mul - 0.3
			viewb = viewb + 0.3
			otherVB = otherVB + 0.3

			bonestatus[ply][pelvis]["check_frac"] = true
		end
	end

	plyinfo[ply]["ViewBobOther"] = math.Clamp(otherVB, 1, 2)

	plyinfo[ply]["MaxSpeed"] = math.Clamp(mul, 0.15, 1)
	plyinfo[ply]["ViewBob"] = math.Clamp(viewb, 1, 2)
	ply.BB_MoveSpeedMul = plyinfo[ply]["MaxSpeed"]
	ply.BB_ViewBobMul = plyinfo[ply]["ViewBob"]

	if plyinfo[ply]["MaxSpeed"] >= 0.5 and !CheckLegs(ply) then
		ply.BB_JumpHeightMul = plyinfo[ply]["MaxSpeed"]
	elseif !CheckLegs(ply) then
		ply.BB_JumpHeightMul = 0.5
	elseif CheckLegs(ply) then
		ply.BB_JumpHeightMul = 0
	end
end

function BreakingBones:ReEvaluatePlayerSpeed(ply)
	for i = 0, #LegGroups, 1 do
		local bone = LegGroups[i]
		for i = 0, #RL, 1 do
			local dir = RL[i]
			bonestatus[ply][bone]["check_break"][dir] = false
			bonestatus[ply][bone]["check_frac"][dir] = false
		end
	end
	bonestatus[ply]["ValveBiped.Bip01_Pelvis"]["check_break"] = false
	bonestatus[ply]["ValveBiped.Bip01_Pelvis"]["check_frac"] = false

	ply.BB_JumpHeightMul = 1
	ply.BB_MoveSpeedMul = 1
	ply.BB_ViewBobMul = 1

	plyinfo[ply]["MaxSpeed"] = 1
	plyinfo[ply]["ViewBob"] = 1
	plyinfo[ply]["ViewBob_RL"]["R"] = 1
	plyinfo[ply]["ViewBob_RL"]["L"] = 1
	plyinfo[ply]["ViewBobOther"] = 1

	for i = 0, #LegsPelvis, 1 do
		local bone = LegsPelvis[i]
		if bonestatus[ply][bone]["break"] then
			BreakingBones:SetPlayerSpeed("break", bone, ply)
		elseif bonestatus[ply][bone]["frac"] then
			BreakingBones:SetPlayerSpeed("frac", bone, ply)
		end

		if bonestatus[ply][bone]["disloc"] then
			BreakingBones:SetPlayerSpeed("disloc", bone, ply)
		end
	end
end

function BreakingBones:ReEvaluatePlayerSway(ply)
	for i = 0, #ArmGroups, 1 do
		local bone = ArmGroups[i]
		for i = 0, #RL, 1 do
			local dir = RL[i]
			bonestatus[ply][bone]["check_break"][dir] = false
			bonestatus[ply][bone]["check_frac"][dir] = false
		end
	end

	plyinfo[ply]["ViewSway"][0] = 0
	plyinfo[ply]["ViewSway"]["R"] = 0
	plyinfo[ply]["ViewSway"]["L"] = 0

	for i = 0, #Arms, 1 do
		local bone = Arms[i]
		if bonestatus[ply][bone]["break"] then
			BreakingBones:SetPlayerViewSway("break", bone, ply)
		elseif bonestatus[ply][bone]["frac"] then
			BreakingBones:SetPlayerViewSway("frac", bone, ply)
		end

		if bonestatus[ply][bone]["disloc"] then
			BreakingBones:SetPlayerViewSway("disloc", bone, ply)
		end
	end
end

function BreakingBones:RightOrLeft(bone)
	for i = 0, #RL, 1 do
		local dir = RL[i]
		if string.match(bone, dir) != nil then
			return string.match(bone, dir)
		end
	end
end

-- Thanks gmod wiki --
local CMoveData = FindMetaTable("CMoveData")

function CMoveData:BB_RemoveKeys(keys)
	-- Using bitwise operations to clear the key bits.
	local newbuttons = bit.band(self:GetButtons(), bit.bnot(keys))
	self:SetButtons(newbuttons)
end

hook.Add("SetupMove", "BB_ModifyMoveSpeed", function(ply, mv, cmd)
	ply.BB_MoveSpeedMul = ply.BB_MoveSpeedMul or 1
	ply.BB_JumpHeightMul = ply.BB_JumpHeightMul or 1
	local movespeed = mv:GetMaxClientSpeed() * ply.BB_MoveSpeedMul
	ply:SetJumpPower(200)
	local jumpheight = ply:GetJumpPower() * ply.BB_JumpHeightMul
	mv:SetMaxClientSpeed(movespeed)
	ply:SetJumpPower(jumpheight)

	if (ply:GetMoveType() != 8 and ply:WaterLevel() < 2) and mv:KeyDown(IN_JUMP) and jumpheight <= 0 then
		mv:BB_RemoveKeys(IN_JUMP)
	end
end)