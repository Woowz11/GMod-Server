-- cl_lodge_objects.lua (Client-Side)
-- Creates a settings panel under Options > Lodging Options > Lodging
-- with sliders to adjust lodge_force_needed and lodge_chance,
-- and a blacklist manager to add/remove model paths.

if CLIENT then

    -- We'll keep a local copy of the server's blacklist in memory for display
    local blacklistedModelsClient = {}
    local LodgeBlacklistList  -- DListView reference

    -- Network messages we expect from the server
    net.Receive("Lodge_SendBlacklist", function()
        local count = net.ReadUInt(16)
        blacklistedModelsClient = {}

        for i = 1, count do
            local mdl = net.ReadString()
            blacklistedModelsClient[mdl] = true
        end

        -- Update our DListView
        if IsValid(LodgeBlacklistList) then
            LodgeBlacklistList:Clear()
            for mdl, _ in pairs(blacklistedModelsClient) do
                LodgeBlacklistList:AddLine(mdl)
            end
        end
    end)

    -- When opening the menu, request the server's current blacklist
    local function RequestBlacklistFromServer()
        net.Start("Lodge_RequestBlacklist")
        net.SendToServer()
    end

    hook.Add("PopulateToolMenu", "AddLodgeOptionsMenu", function()
        spawnmenu.AddToolMenuOption("Options", "Lodging Options", "Lodging", "Lodging", "", "", function(panel)
            panel:ClearControls()

            panel:Help("Adjust the force needed and the base chance for objects to lodge.\nThese values affect lodging probability dynamically.")

            -- Slider for Force Needed
            local forceSlider = panel:NumSlider("Force Needed (Speed Threshold)", nil, 0, 3000, 0)
            forceSlider:SetDecimals(0)
            forceSlider:SetValue(GetConVar("lodge_force_needed"):GetInt())
            forceSlider.OnValueChanged = function(_, val)
                RunConsoleCommand("lodge_force_needed", math.floor(val))
            end
            panel:AddItem(forceSlider)

            -- Slider for Lodging Chance
            local chanceSlider = panel:NumSlider("Base Lodging Chance (0-100)", nil, 0, 100, 0)
            chanceSlider:SetDecimals(0)
            chanceSlider:SetValue(GetConVar("lodge_chance"):GetInt())
            chanceSlider.OnValueChanged = function(_, val)
                RunConsoleCommand("lodge_chance", math.floor(val))
            end
            panel:AddItem(chanceSlider)

            panel:Help("\nBlacklist Management (Admins Only)")

            -- Text entry for adding a new blacklisted model
            local modelText = vgui.Create("DTextEntry", panel)
            modelText:SetPlaceholderText("Type model path here, e.g. models/props_c17/FurnitureTable003a.mdl")
            panel:AddItem(modelText)

            local addBtn = vgui.Create("DButton", panel)
            addBtn:SetText("Add to Blacklist")
            addBtn.DoClick = function()
                local mdl = modelText:GetValue() or ""
                if mdl == "" then return end

                net.Start("Lodge_AddBlacklist")
                net.WriteString(mdl)
                net.SendToServer()

                modelText:SetValue("")
            end
            panel:AddItem(addBtn)

            local removeBtn = vgui.Create("DButton", panel)
            removeBtn:SetText("Remove Selected")
            removeBtn.DoClick = function()
                if not IsValid(LodgeBlacklistList) then return end
                local selected = LodgeBlacklistList:GetSelected()
                for _, line in ipairs(selected) do
                    local mdl = line:GetValue(1)
                    net.Start("Lodge_RemoveBlacklist")
                    net.WriteString(mdl)
                    net.SendToServer()
                end
            end
            panel:AddItem(removeBtn)

            -- List of blacklisted models
            LodgeBlacklistList = vgui.Create("DListView", panel)
            LodgeBlacklistList:SetHeight(200)
            LodgeBlacklistList:AddColumn("Blacklisted Model")
            panel:AddItem(LodgeBlacklistList)

            -- Request current blacklist on panel open
            RequestBlacklistFromServer()
        end)
    end)
end