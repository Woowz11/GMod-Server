----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

require("ragmod_utils")

hook.Add("AddToolMenuTabs", "BB_SettingsCat", function()
	spawnmenu.AddToolCategory(rmutil:GetPhrase("label.tab.ragmod"), "BoneBuster", "#Bone Buster")
end)

local items = {}
local index
local addAmount = {}
local types = {
	[0] = "DCheckBoxLabel",
	[1] = "DNumSlider"
}

local function AddOption(name, cvar, num, parent, val1, val2, amt)
	local y = 25 * ((#items[index] + addAmount[index]) or 1)
	local key = 1 + (#items[index] or 0)

	local option = vgui.Create(types[num], parent)
	local setting = cvars.Bool(cvar, false)
	local textBool = false
	if val1 != nil and isstring(val1) then textBool = true end

	if key != 1 and items[index][key - 1]["text_bool"] then
		local add = 0.5
		for s in string.gmatch(items[index][key - 1]["text"], "\n") do
			add = add + 0.5
		end

		addAmount[index] = addAmount[index] + add
		y = 25 * ((#items[index] + addAmount[index]) or 1)
	end

	if key != 1 and (items[index][key - 1]["type"] == 1 and num != 1) then
		addAmount[index] = addAmount[index] + 0.67
		y = 25 * ((#items[index] + addAmount[index]) or 1)
	end

	Derma_Install_Convar_Functions(option)

	option:SetConVar(cvar)
	option:SetText(name)
	if num == 1 then
		addAmount[index] = addAmount[index] + 0.5
		y = 25 * ((#items[index] + addAmount[index]) or 1)

		local roundAmt = 2

		option:SetSize(275, 20)
		option:SetPos(10, 30 + y)
		option:SetDark(true)
		option:SetDefaultValue(0)
		option:SetMinMax(val1, val2)
		if amt != nil then
			roundAmt = amt
			option:SetDecimals(amt)
		end
		setting = cvars.Number(cvar, 0)
		option:SetValue(setting)

		function option:OnValueChanged(val)
			local roundedVal = math.Round(val, roundAmt)
			option:ConVarChanged(tostring(roundedVal))
		end
	else
		option:SetPos(10, 30 + y)
		option:SetTextColor(Color(0,0,0,255))
		option:SetChecked(setting)
		if val2 != nil and isstring(val2) then
			option:SetTooltip(val2)
		end

		function option:OnChange(val)
			if val then
				option:ConVarChanged("1")
			else
				option:ConVarChanged("0")
			end
		end
	end

	table.insert(items[index], {
		["name"] = cvar,
		["text_bool"] = textBool,
		["text"] = val1,
		["type"] = num
	})

	if !textBool then return end
	local textLabel = vgui.Create("DLabel", parent)
	local _, panY = textLabel:GetSize()
	local posY = (30 + y) + 13

	local mul = 1
	local sub = -3.5
	local match = false

	for s in string.gmatch(val1, "\n") do
		match = true
		mul = mul + 1
		sub = sub + 3.5
	end
	if match then
		panY = panY * mul
		posY = (38 + y) - sub
	end

	textLabel:SetSize(1000, panY)
	textLabel:SetPos(35, posY)
	textLabel:SetText(val1)
	textLabel:SetTextColor(Color(47,149,241))
end

hook.Add("PopulateToolMenu", "BB_SettingsOptions", function()
	spawnmenu.AddToolMenuOption("RagMod", "BoneBuster", "Server_Settings", "#Server Settings", "", "", function(dform)
		index = 0
		addAmount[0] = 0
		items[0] = {}
		AddOption("Enable mod", "bbuster_enable", 0, dform, nil, "Toggles the mod functionality")
		AddOption("Reset bones after ragdolling", "bbuster_resetbones", 0, dform, nil, "Heals the players bones after getting up from ragdoll")
		AddOption("Medkits heal bones", "bbuster_medkitheal", 0, dform, nil, "Medkits will heal random bones")
		AddOption("Medkit heal amount", "bbuster_medkitheal_amount", 1, dform, 1, 15, 0)
		AddOption("Enable KO's", "bbuster_ko", 0, dform, nil, "Toggles consciousness system, if disabled, will prevent players from getting knocked out")
		AddOption("Allow players to wake up faster", "bbuster_allowwake", 0, dform, nil, "Allows players to wake up faster by mashing the unpossess (get up) key")
		AddOption("Hold instead of mash when waking up", "bbuster_holdtowake", 0, dform, nil, "Makes players hold instead of mashing to wake up faster")
		AddOption("Slow motion", "bbuster_slowmotion", 0, dform, nil, "Toggles the slow motion effect when breaking bones")
		AddOption("Slow motion in multiplayer", "bbuster_slowmotion_multiplayer", 0, dform, "Will affect all players on the server!", "Allow slow motion in multiplayer")
		AddOption("Bullets and explosions break bones", "bbuster_bulletscanbreakbones", 0, dform, "Will not work on ragdolled players!", "Makes bullets and explosions break players bones")
		AddOption("Weapon viewpunch", "bbuster_weaponviewpunch", 0, dform, "If a player has high ping their viewpunch\nwill be delayed!", "Throws the players view around when they fire their weapon with injured arms")
		AddOption("Prop player knockdown", "bbuster_experimental_propinteraction", 0, dform, "EXPERIMENTAL! Can behave unexpectedly", "If a prop is headed towards a player with enough momentum, it will force them to ragdoll")
	end)
	spawnmenu.AddToolMenuOption("RagMod", "BoneBuster", "Client_Settings", "#Client Settings", "", "", function(dform)
		index = 1
		addAmount[1] = 0
		items[1] = {}
		AddOption("Enable HUD", "bbuster_enablehud", 0, dform, nil, "Toggles the skeleton HUD")
		AddOption("HUD X Position", "bbuster_hud_xpos_add", 1, dform, -ScrW(), ScrW())
		AddOption("HUD Y Position", "bbuster_hud_ypos_add", 1, dform, -ScrH(), ScrH())
		AddOption("Minimized HUD X", "bbuster_hudsmall_xpos_add", 1, dform, -ScrW(), ScrW())
		AddOption("Minimized HUD Y", "bbuster_hudsmall_ypos_add", 1, dform, -ScrH(), ScrH())
		AddOption("Show KO helptext", "bbuster_ko_helptext", 0, dform, nil, "Toggles the helptext when knocked out")
		AddOption("Ignore PM warning", "bbuster_pm_ignorewarning", 0, dform, nil, "Disables the warning when Bone Buster detects a playermodel that may not work")
		AddOption("Camera impact shake", "bbuster_camerashake_impact", 0, dform, nil, "Toggles the camera effects when hitting stuff")
		AddOption("Camera speed shake", "bbuster_camerashake_air", 0, dform, nil, "Toggles the camera effects when moving at high speeds")
		AddOption("Blur effect", "bbuster_blureffect", 0, dform, nil, "Toggles the blurry screen effect when losing consciousness")
		AddOption("Blur effect while ragdolling", "bbuster_blureffect_rag", 0, dform, nil, "Toggles the blur effect while ragdolled")
		AddOption("Bloom effect", "bbuster_bloomeffect", 0, dform, nil, "Toggles the bloom effect when fracturing or breaking your skull")
		AddOption("Vignette effect", "bbuster_vignetteeffect", 0, dform, nil, "Toggles the vignette effect when losing consciousness")
	end)
end)