TOOL.Category = "NPC Fall Damage"         -- Separate tool tab, fully in English
TOOL.Name = "#tool.falldamage.name"
TOOL.Command = nil
TOOL.ConfigName = ""

if CLIENT then
    language.Add("tool.falldamage.name", "Fall Damage")
    language.Add("tool.falldamage.desc", "Configure fall damage for NPCs")
    language.Add("tool.falldamage.0", "Select the damage multiplier in the panel on the right.")
end

if SERVER then
    CreateConVar("npc_falldamage_multiplier", "1", {FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY}, "Fall damage multiplier for NPCs")
end

function TOOL.BuildCPanel(panel)
    panel:ClearControls()
    panel:Help("Set the fall damage multiplier for NPCs:")
    panel:NumSlider("Damage Multiplier", "npc_falldamage_multiplier", 0, 5, 0)
    panel:ControlHelp("0 = No damage, 1 = Default, 2-5 = Increased damage")
end
