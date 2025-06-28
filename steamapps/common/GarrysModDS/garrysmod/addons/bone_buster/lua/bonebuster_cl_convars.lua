----------- Bone Buster -----------

---- Created by: Radical Larry ----
----  If you want to use code  ----
----    from my mod ask me!    ----

----------- Bone Buster -----------

BreakingBones.cl_convars = {}

local convars = BreakingBones.cl_convars
local cvarFlagsNumeric = FCVAR_ARCHIVE + FCVAR_NEVER_AS_STRING

convars.EnableHUD = CreateConVar("bbuster_enablehud", "1", cvarFlagsNumeric, "Enables the in-game HUD", 0, 1)
convars.BloomEffect = CreateConVar("bbuster_bloomeffect", "1", cvarFlagsNumeric, "Bloom effect.", 0, 1)
convars.BlurEffect = CreateConVar("bbuster_blureffect", "1", cvarFlagsNumeric, "Blur effect.", 0, 1)
convars.VignetteEffect = CreateConVar("bbuster_vignetteeffect", "1", cvarFlagsNumeric, "Vignette effect.", 0, 1)
convars.BlurEffectRagdoll = CreateConVar("bbuster_blureffect_rag", "0", cvarFlagsNumeric, "Enable blur effect while ragdolling.", 0, 1)
convars.CameraShake = CreateConVar("bbuster_camerashake_impact", "1", cvarFlagsNumeric, "Enable impact camera effects.", 0, 1)
convars.CameraShakeAir = CreateConVar("bbuster_camerashake_air", "1", cvarFlagsNumeric, "Enable speed/air camera effects.", 0, 1)
convars.ShowKOHelptext = CreateConVar("bbuster_ko_helptext", "1", cvarFlagsNumeric, "Show KO helptext.", 0, 1)
convars.HUD_X_Pos = CreateConVar("bbuster_hud_xpos_add", "0", cvarFlagsNumeric)
convars.HUD_Y_Pos = CreateConVar("bbuster_hud_ypos_add", "0", cvarFlagsNumeric)
convars.HUD_X_Pos_Small = CreateConVar("bbuster_hudsmall_xpos_add", "0", cvarFlagsNumeric)
convars.HUD_Y_Pos_Small = CreateConVar("bbuster_hudsmall_ypos_add", "0", cvarFlagsNumeric)
convars.IgnoreBadPM = CreateConVar("bbuster_pm_ignorewarning", "0", cvarFlagsNumeric, "Suppress warning for bad playermodels.", 0, 1)