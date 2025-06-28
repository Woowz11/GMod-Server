----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

require("ragmod")

local plyinfo = BreakingBones.plyinfo
local bonestatus = BreakingBones.bonestatus

if SERVER then
	util.AddNetworkString("BB_ViewPunch")
	util.AddNetworkString("BB_ChangeWSState")
	local convars = BreakingBones.convars

	local function EntityFireBullets(ply, tbl)
		if !IsValid(ply) or !ply:IsPlayer() then return end
		net.Start("BB_ViewPunch")
		net.Send(ply)
	end

	if convars.EnableMod:GetBool() and convars.WeaponViewpunch:GetBool() then
		hook.Add("EntityFireBullets", "BB_ViewPunch", EntityFireBullets)
	end

	cvars.AddChangeCallback("bbuster_weaponviewpunch", function(name, old, new)
		if !convars.EnableMod:GetBool() then return end
		if new == 1 and old != 1 then
			hook.Add("EntityFireBullets", "BB_ViewPunch", EntityFireBullets)
			net.Start("BB_ChangeWSState")
				net.WriteBool(true)
			net.Broadcast()
		elseif new == 0 and old != 0 then
			hook.Remove("EntityFireBullets", "BB_ViewPunch")
			net.Start("BB_ChangeWSState")
				net.WriteBool(false)
			net.Broadcast()
		end
	end)

	cvars.AddChangeCallback("bbuster_enable", function(name, old, new)
		if !convars.WeaponViewpunch:GetBool() then return end
		if new == 1 and old != 1 then
			hook.Add("EntityFireBullets", "BB_ViewPunch", EntityFireBullets)
			net.Start("BB_ChangeWSState")
				net.WriteBool(true)
			net.Broadcast()
		elseif new == 0 and old != 0 then
			hook.Remove("EntityFireBullets", "BB_ViewPunch")
			net.Start("BB_ChangeWSState")
				net.WriteBool(false)
			net.Broadcast()
		end
	end)
end

if CLIENT then
	local holdtype = {
		["pistol"] = "R",
		["smg"] = 0,
		["ar2"] = 0,
		["shotgun"] = 0,
		["rpg"] = 0,
		["physgun"] = 0,
		["crossbow"] = 0,
		["duel"] = 0,
		["revolver"] = 0
	}

	local RL = {
		[0] = "R",
		[1] = "L"
	}

	function BreakingBones:SetPlayerViewSway(type, bone, ply)
		for i = 0, #RL, 1 do
			local dir = RL[i]
			local sway = plyinfo[ply]["ViewSway"][dir]
			local mul = 1

			if dir == "L" then
				mul = 0.75
			end

			if type == "break" then
				if string.EndsWith(bone, "UpperArm") and bonestatus[ply]["UpperArm"]["break"][dir] and !bonestatus[ply]["UpperArm"]["check_break"][dir] and !bonestatus[ply]["UpperArm"]["frac"][dir] then
					sway = (sway + 1.5) * mul
					bonestatus[ply]["UpperArm"]["check_break"][dir] = true

				elseif string.EndsWith(bone, "UpperArm") and bonestatus[ply]["UpperArm"]["break"][dir] and !bonestatus[ply]["UpperArm"]["check_break"][dir] then
					sway = (sway + 1) * mul
				end

				if string.EndsWith(bone, "Forearm") and bonestatus[ply]["Forearm"]["break"][dir] and !bonestatus[ply]["Forearm"]["check_break"][dir] and !bonestatus[ply]["Forearm"]["frac"][dir] then
					sway = (sway + 1) * mul
					bonestatus[ply]["Forearm"]["check_break"][dir] = true

				elseif string.EndsWith(bone, "Forearm") and bonestatus[ply]["Forearm"]["break"][dir] and !bonestatus[ply]["Forearm"]["check_break"][dir] then
					sway = (sway + 0.5) * mul
				end

				if string.EndsWith(bone, "Hand") and bonestatus[ply]["Hand"]["break"][dir] and !bonestatus[ply]["Hand"]["check_break"][dir] and !bonestatus[ply]["Hand"]["frac"][dir] then
					sway = (sway + 0.5) * mul
					bonestatus[ply]["Hand"]["check_break"][dir] = true

				elseif string.EndsWith(bone, "Hand") and bonestatus[ply]["Hand"]["break"][dir] and !bonestatus[ply]["Hand"]["check_break"][dir] then
					sway = (sway + 0.25) * mul
				end
			end

			if type == "frac" then
				if string.EndsWith(bone, "UpperArm") and bonestatus[ply]["UpperArm"]["frac"][dir] and !bonestatus[ply]["UpperArm"]["check_frac"][dir] and !bonestatus[ply]["UpperArm"]["check_break"][dir] then
					sway = (sway + 1) * mul
					bonestatus[ply]["UpperArm"]["check_frac"][dir] = true
				end

				if string.EndsWith(bone, "Forearm") and bonestatus[ply]["Forearm"]["frac"][dir] and !bonestatus[ply]["Forearm"]["check_frac"][dir] and !bonestatus[ply]["Forearm"]["check_break"][dir] then
					sway = (sway + 0.5) * mul
					bonestatus[ply]["Forearm"]["check_frac"][dir] = true
				end

				if string.EndsWith(bone, "Hand") and bonestatus[ply]["Hand"]["frac"][dir] and !bonestatus[ply]["Hand"]["check_frac"][dir] and !bonestatus[ply]["Hand"]["check_break"][dir] then
					sway = (sway + 0.25) * mul
					bonestatus[ply]["Hand"]["check_frac"][dir] = true
				end
			end

			if type == "disloc" then
				if string.EndsWith(bone, "UpperArm") and bonestatus[ply]["UpperArm"]["disloc"][dir] then
					sway = (sway + 0.75) * mul
				end

				if string.EndsWith(bone, "Forearm") and bonestatus[ply]["Forearm"]["disloc"][dir] then
					sway = (sway + 0.5) * mul
				end

				if string.EndsWith(bone, "Hand") and bonestatus[ply]["Hand"]["disloc"][dir] then
					sway = (sway + 0.25) * mul
				end
			end

			plyinfo[ply]["ViewSway"][dir] = math.Clamp(sway, 0, 3)
		end

		local R = plyinfo[ply]["ViewSway"]["R"]
		local L = plyinfo[ply]["ViewSway"]["L"]
		local sway = R + L
		plyinfo[ply]["ViewSway"][0] = math.Clamp(sway, 0, 3)
	end

	local randomP = 0
	local randomY = 0
	local swayAmt = 0
	local mM = 0
	local state = false

	net.Receive("BB_ViewPunch", function()
		local wep = LocalPlayer():GetActiveWeapon()
		if !IsValid(wep) then return end

		local holdtype = holdtype[wep:GetHoldType()] or nil
		if holdtype == nil then return end

		local max = 3
		local min = -3

		local both = plyinfo[LocalPlayer()]["ViewSway"][0] * 4
		local R = plyinfo[LocalPlayer()]["ViewSway"]["R"] * 4

		if both != 0 and holdtype == 0 then
			max = both
			min = -both
		elseif R != 0 and holdtype == "R" then
			max = R
			min = -R
		else return end

		randomP = math.random(min, max)
		randomY = math.random(min, max)
		swayAmt = plyinfo[LocalPlayer()]["ViewSway"][0]

		state = true
	end)

	local LerpP = 0
	local LerpY = 0
	local preAng = Angle(0,0,0)

	local function CalcView(ply, ori, ang, fov, _, _)
		if !state then
			preAng = ply:EyeAngles()
			LerpP = 0
			LerpY = 0
		return end

		local t = RealFrameTime() * 4
		LerpP = Lerp(t, LerpP, randomP)
		LerpY = Lerp(t, LerpY, randomY)

		local diffP = randomP - LerpP
		local diffY = randomY - LerpY

		local mouseMulP = 1
		local mouseMulY = 1

		if swayAmt >= 1.5 then
			mouseMulP = math.Clamp(math.Truncate(math.Remap(math.abs(diffP), 0, math.abs(randomP), 1, 0), 3), 0.5, 1)
			mouseMulY = math.Clamp(math.Truncate(math.Remap(math.abs(diffY), 0, math.abs(randomY), 1, 0), 3), 0.5, 1)
		end

		mM[1] = mM[1] * mouseMulP
		mM[2] = mM[2] * mouseMulY

		local newAng = Angle(0,0,0)

		local timechange = math.Remap(RealFrameTime(), 0.003, 0.1, 0.025, 0.25) -- Jank
		preAng = preAng + (mM * timechange)
		preAng[1] = math.Clamp(preAng[1], -89.9999, 89.9999)
		preAng:Normalize()

		newAng[1] = preAng[1] + LerpP
		newAng[2] = preAng[2] + LerpY

		newAng:Normalize()

		ply:SetEyeAngles(newAng)

		local trunP = math.abs(math.Round(LerpP, 2))
		local trunY = math.abs(math.Round(LerpY, 2))
		local RtrunP = math.abs(math.Truncate(randomP, 2))
		local RtrunY = math.abs(math.Truncate(randomY, 2))

		if trunP > (RtrunP - 0.01) and trunY > (RtrunY - 0.01) then
			state = false
		end

		if !ply:Alive() then
			state = false
		end
	end

	local function MouseMovement(cmd, x, y, ang)
		mM = Angle(y, -x, 0)
	end

	net.Receive("BB_ChangeWSState", function()
		local state = net.ReadBool()
		if state then
			hook.Add("CalcView", "BB_ViewSwayFiring", CalcView)
			hook.Add("InputMouseApply", "BB_MouseMovement", MouseMovement)
		else
			hook.Remove("CalcView", "BB_ViewSwayFiring")
			hook.Remove("InputMouseApply", "BB_MouseMovement")
		end
	end)
end