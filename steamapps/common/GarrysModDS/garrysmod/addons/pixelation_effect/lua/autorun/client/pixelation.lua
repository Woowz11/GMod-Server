local post_process = {
	Convars = {
		Enabled = CreateClientConVar("pp_pixelation", "0", false, false, "Toggle pixelation"),
		Level = CreateClientConVar("pp_pixelation_level", "4", true, false, "Level of Pixelation", 2),
		ForceEnabled = CreateClientConVar("pp_pixelation_force", "0", true, false, "Toggle force pixelation"),
		AntiAliasing = CreateClientConVar("pp_pixelation_aa", "0", true, false, "Toggle pixelation antialiasing")
	},
	Materials = {
		RT = nil,
		Mat = nil
	},
	Wait = 0
}
post_process.RebuildMaterials = function()
	if post_process.Wait > SysTime() then return end
	local w, h = ScrW(), ScrH()

	post_process.Materials.RT = GetRenderTarget("pixelation_rt", w, h, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, 1, 0, IMAGE_FORMAT_BGRA8888)
	post_process.Materials.Mat = CreateMaterial("pixelation_material", "UnlitGeneric", {
		["$basetexture"] = post_process.Materials.RT:GetName()
	})
	post_process.Materials.Mat:SetInt("$flags", bit.bor(post_process.Materials.Mat:GetInt("$flags"), 32768))
	post_process.Wait = SysTime() + 1 
end
post_process.Draw = function()
	if not post_process.Convars.Enabled:GetBool() and not post_process.Convars.ForceEnabled:GetBool() then return end
	local mat, rt = post_process.Materials.Mat, post_process.Materials.RT
	
	if not mat or not rt then return post_process.RebuildMaterials() end

	local pixelLevel = post_process.Convars.Level:GetInt()
	local w, h = ScrW(), ScrH()

	if pixelLevel < 2 then return end

	render.CopyRenderTargetToTexture(render.GetScreenEffectTexture())

	local wDiv, hDiv = math.ceil(w / pixelLevel), math.ceil(h / pixelLevel)
	render.PushRenderTarget(post_process.Materials.RT, 0, 0, wDiv, hDiv)
		render.DrawTextureToScreenRect(render.GetScreenEffectTexture(), 0, 0, wDiv, hDiv)
	render.PopRenderTarget()

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(post_process.Materials.Mat)

	local filter = post_process.Convars.AntiAliasing:GetBool() and 2 or 1
	render.PushFilterMag(filter)
		surface.DrawTexturedRect(0, 0, math.ceil(w * pixelLevel), math.ceil(h * pixelLevel))
	render.PopFilterMag()
end

hook.Add("Initialize", "pixelation_postprocess", function()
	hook.Add("RenderScreenspaceEffects", "pixelation_pp", post_process.Draw)
	hook.Add("OnScreenSizeChanged", "pixelation", post_process.RebuildMaterials)
end)

list.Set("PostProcess", "Pixelation", {
	icon = "gui/postprocess/pixelation.png",
	convar = "pp_pixelation",
	category = "#shaders_pp",

	cpanel = function(CPanel)
		CPanel:AddControl("Header", {Description = "Makes your screen pixelated"})
		CPanel:AddControl("CheckBox", {Label = "Enable", Command = "pp_pixelation"})
		CPanel:AddControl("CheckBox", {Label = "Force enabled", Command = "pp_pixelation_force"})

		local params = {Options = {}, CVars = {}, MenuButton = "1", Folder = "pixelation"}
		params.Options["#preset.default"] = {
			pp_pixelation_level = 4,
			pp_pixelation_aa = 0,
			pp_pixelation_force = 0
		}
		params.CVars = table.GetKeys(params.Options["#preset.default"])
		CPanel:AddControl("ComboBox", params)

		CPanel:AddControl("CheckBox", {Label = "Anti aliasing", Command = "pp_pixelation_aa"})
		CPanel:AddControl("Slider", {
			Label = "Pixelation Level",
			Command = "pp_pixelation_level",
			Type = "Integer",
			Min = "2", 
			Max = "64"
		})
	end
})