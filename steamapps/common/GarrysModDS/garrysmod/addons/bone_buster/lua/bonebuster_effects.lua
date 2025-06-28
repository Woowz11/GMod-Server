----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

require("ragmod")

local con = 0
local conV = 0
local conALT = 0
local conColor = 1
local blur1 = 0.25
local blur2 = 0

local blackeffect = 0
local saturation = 1
local satVal = 1
local isko = false
local kotime = 0
local alphaV = 0
local alphaD = 0
local alphaB = 1
local vignettePasses
local vignette = Material("vignette.png")
local darkness = Material("darkness.png")
local black = Material("black.png")
local KOsound = Sound("KO.wav")
local convars = BreakingBones.cl_convars

net.Receive("BB_Consciousness", function()
	local val = net.ReadUInt(6)

	val = math.Clamp(math.Remap(val, 0, 63, 0, 200), 0, 200)

	con = math.Clamp(math.Remap(val, 50, 190, 0, 1), 0, 1)
	conV = math.Clamp(math.Remap(val, 0, 50, 0, 1), 0, 1)
	conALT = math.Clamp(math.Remap(val, 150, 190, 0, 1), 0, 1)

	blur1 = math.Clamp(math.Remap(val, 50, 180, 0.25, 0.05), 0.05, 0.25)
	blur2 = math.Clamp(math.Remap(val, 50, 180, 0, 1), 0, 1)

	if isko then
		conColor = math.Clamp(math.Remap(val, 0, 50, 1, 0), 0, 1)
	end
end)

net.Receive("BB_IsKO_Effects", function()
	isko = net.ReadBool()
	if isko and LocalPlayer():Alive() and LocalPlayer():GetViewEntity() == LocalPlayer() then
		surface.PlaySound(KOsound)
		kotime = RealTime()
		LocalPlayer():SetDSP(4, false)
		hook.Add("Think", "BB_EffectsUpdate", function()
			if RealTime() - 1 < kotime then
				blackeffect = 1
			else
				blackeffect = 0
				hook.Remove("Think", "BB_EffectsUpdate")
			end
		end)
	else
		kotime = 0
		alphaB = 1
		conColor = 1
		LocalPlayer():SetDSP(0, true)
	end
end)

local headForce = 0
net.Receive("BB_HeadForce", function()
	headForce = net.ReadUInt(12)
end)

local BloomInfo = {
	[1] = {
		[0] = 1,
		[1] = 0, -- Lerp
		[2] = 0.1
	},
	[2] = {
		[0] = 0,
		[1] = 0, -- Lerp
		[2] = 10
	},
	[3] = {
		[0] = 0,
		[1] = 0, -- Lerp
		[2] = 5
	},
	[4] = {
		[0] = 0,
		[1] = 0, -- Lerp
		[2] = 5
	},
	[5] = {
		[0] = 0,
		[1] = 0, -- Lerp
		[2] = 4
	},
	[6] = {
		[0] = 1,
		[1] = 0, -- Lerp
		[2] = 2
	}
}

local vignetteMod = 1
local bloomSpeed = 0.5
function BreakingBones:HeadHitEffect(type)
	local amount = 0.75
	local amountInv = 0.35
	if type == "break" then
		amount = math.Clamp(math.Remap(headForce, 2300, 2760, 0.85, 1), 0.85, 1)
		amountInv = math.Clamp(math.Remap(headForce, 2300, 2760, 0.25, 0.1), 0.1, 0.25)
		bloomSpeed = math.Clamp(math.Remap(headForce, 2300, 2760, 0.5, 0.2), 0.2, 0.5)
	elseif type == "frac" then
		amount = math.Clamp(math.Remap(headForce, 1840, 2300, 0.75, 1), 0.75, 1)
		amountInv = math.Clamp(math.Remap(headForce, 1840, 2300, 0.35, 0.1), 0.1, 0.35)
		bloomSpeed = math.Clamp(math.Remap(headForce, 1840, 2300, 0.75, 0.25), 0.25, 0.75)
	end

	for i = 1, #BloomInfo, 1 do
		BloomInfo[i][1] = BloomInfo[i][2] * amount
	end
	BloomInfo[1][1] = amountInv
	vignetteMod = 0
end

hook.Add("RenderScreenspaceEffects", "BB_HeadHitEffect", function()
	if !render.SupportsPixelShaders_2_0() then return end
	if isko or !LocalPlayer():Alive() or LocalPlayer():GetViewEntity() != LocalPlayer() then
		for i = 1, #BloomInfo, 1 do
			BloomInfo[i][1] = BloomInfo[i][0]
		end
		vignetteMod = 1
	return end

	for i = 1, #BloomInfo, 1 do
		local from = BloomInfo[i][1]
		local to = BloomInfo[i][0]
		BloomInfo[i][1] = Lerp(RealFrameTime() * bloomSpeed, from, to)
	end
	vignetteMod = Lerp(RealFrameTime() * bloomSpeed, vignetteMod, 1)
	if !convars.BloomEffect:GetBool() then return end
	DrawBloom(BloomInfo[1][1], BloomInfo[2][1], BloomInfo[3][1], BloomInfo[4][1], BloomInfo[5][1], BloomInfo[6][1], 1, 1, 1)
end)

lerpBA1 = 0
lerpBA2 = 0
hook.Add("RenderScreenspaceEffects", "BB_BlurConEffect", function()
	if !render.SupportsPixelShaders_2_0() then return end
	if isko or (!convars.BlurEffectRagdoll:GetBool() and ragmod:IsRagdoll(LocalPlayer())) or LocalPlayer():GetViewEntity() != LocalPlayer() then
		lerpBA1 = Lerp(3.1 * RealFrameTime(), lerpBA1, blur1)
		lerpBA2 = Lerp(3.1 * RealFrameTime(), lerpBA2, blur2)
	return end
	lerpBA1 = Lerp(3.1 * RealFrameTime(), lerpBA1, blur1)
	lerpBA2 = Lerp(3.1 * RealFrameTime(), lerpBA2, blur2)
	if !convars.BlurEffect:GetBool() then return end
	DrawMotionBlur(lerpBA1, lerpBA2, 0.01)
end)

hook.Add("RenderScreenspaceEffects", "BB_Vignette", function()
	if !render.SupportsPixelShaders_2_0() then return end

	if !isko then
		alphaV = Lerp(3.1 * RealFrameTime(), alphaV, con)
		vignettePasses = 6
	else
		alphaV = Lerp(5 * RealFrameTime(), alphaV, conV)
		vignettePasses = 4
	end

	render.SetMaterial(vignette)
	vignette:SetFloat("$alpha", alphaV * vignetteMod)
	if !LocalPlayer():Alive() or LocalPlayer():GetViewEntity() != LocalPlayer() then return end
	if !convars.VignetteEffect:GetBool() and !isko then return end
	for i = 1, vignettePasses do render.DrawScreenQuad() end
end)

hook.Add("RenderScreenspaceEffects", "BB_Darkness", function()
	if !render.SupportsPixelShaders_2_0() then return end

	if !isko then
		alphaD = Lerp(5 * RealFrameTime(), alphaD, conALT)
	else
		alphaD = Lerp(5 * RealFrameTime(), alphaD, 0.7)
	end

	render.SetMaterial(darkness)
	darkness:SetFloat("$alpha", alphaD * vignetteMod)
	if !LocalPlayer():Alive() or LocalPlayer():GetViewEntity() != LocalPlayer() then return end
	if !convars.VignetteEffect:GetBool() and !isko then return end
	render.DrawScreenQuad()
end)

hook.Add("RenderScreenspaceEffects", "BB_Black", function()
	if !render.SupportsPixelShaders_2_0() or !isko then return end

	alphaB = Lerp(0.25 * RealFrameTime(), alphaB, blackeffect)

	render.SetMaterial(black)
	black:SetFloat("$alpha", alphaB)
	if !LocalPlayer():Alive() or LocalPlayer():GetViewEntity() != LocalPlayer() then return end
	render.DrawScreenQuad()
end)

local tab = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0
}

hook.Add("RenderScreenspaceEffects", "BB_Greyscale", function()
	if !render.SupportsPixelShaders_2_0() then return end

	if isko then
		satVal = 0
	else
		satVal = 1
	end

	saturation = Lerp(5 * RealFrameTime(), saturation, conColor)

	tab["$pp_colour_colour"] = saturation

	if !LocalPlayer():Alive() or LocalPlayer():GetViewEntity() != LocalPlayer() then return end
	DrawColorModify(tab)
end)