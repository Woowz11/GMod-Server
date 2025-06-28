-- lua/autorun/server/prop_duplicator.lua
-- Fake Prop Arm Attachment Addon for Garry's Mod

if SERVER then
    -- Create server convar for heavy prop volume threshold
    local heavyPropVolume = CreateConVar("sv_heavyprop_volume", "3000", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Volume threshold for heavy props (default: 3000)")
    
    -- Table to store attached fake props for each player
    local attachedProps = {}
    
    -- Table to store original player animations
    local originalAnimations = {}
    
    -- Function to check if a prop is considered "heavy"
    local function IsHeavyProp(ent)
        if not IsValid(ent) then return false end
        
        -- Get the bounding box size to determine if it's a large object
        local mins, maxs = ent:GetCollisionBounds()
        if mins and maxs then
            local size = maxs - mins
            local volume = size.x * size.y * size.z
            print("Prop volume: " .. volume) -- Debug line
            
            -- Use convar value for volume threshold
            local volumeThreshold = heavyPropVolume:GetInt()
            if volume > volumeThreshold then 
                print("Heavy prop detected by volume! (" .. volume .. " > " .. volumeThreshold .. ")")
                return true 
            end
        end
        
        -- Check by model name for specific heavy objects
        local model = ent:GetModel():lower()
        print("Checking model: " .. model) -- Debug
        
        local heavyModels = {
            "barrel", "crate", "engine", "concrete", "metal", 
            "heavy", "cabinet", "refrigerator", "safe", "anvil",
            "chair", "table", "door", "box", "container",
            "furniture", "desk", "shelf", "locker", "toolbox"
        }
        
        for _, heavyKeyword in ipairs(heavyModels) do
            if string.find(model, heavyKeyword) then
                print("Heavy prop detected by model keyword: " .. heavyKeyword)
                return true
            end
        end
        
        -- Check for specific model patterns that are typically heavy
        if string.find(model, "wood") or string.find(model, "plastic") then
            -- Check size for wooden/plastic objects
            if mins and maxs then
                local size = maxs - mins
                -- If any dimension is > 30 units, consider it heavy
                if size.x > 30 or size.y > 30 or size.z > 30 then
                    print("Heavy prop detected by size: " .. tostring(size))
                    return true
                end
            end
        end
        
        return false
    end
    
    -- Function to set player animation for heavy lifting
    local function SetHeavyLiftAnimation(ply, enable)
        if not IsValid(ply) then return end
        
        print("Setting heavy lift animation: " .. tostring(enable)) -- Debug
        
        if enable then
            -- Store original animation if not already stored
            if not originalAnimations[ply] then
                originalAnimations[ply] = {
                    holdType = ply:GetActiveWeapon():IsValid() and ply:GetActiveWeapon():GetHoldType() or "normal"
                }
            end
            
            -- Force the hold type to dual pistols for the animation
            if ply:GetActiveWeapon():IsValid() then
                ply:GetActiveWeapon():SetHoldType("duel")
                print("Set weapon hold type to duel") -- Debug
            end
            
            -- Create a timer to continuously enforce the dual wield animation
            -- This overcomes weapons trying to reset their hold type
            timer.Create("HeavyPropAnimation_" .. ply:EntIndex(), 0.1, 0, function()
                if IsValid(ply) and IsValid(attachedProps[ply]) then
                    if ply:GetActiveWeapon():IsValid() then
                        ply:GetActiveWeapon():SetHoldType("duel")
                    end
                else
                    -- Clean up timer if prop is gone
                    timer.Remove("HeavyPropAnimation_" .. ply:EntIndex())
                end
            end)
            
            -- Also try to force the player model animation
            ply:SetAnimation(PLAYER_ATTACK1)
            
            -- Use AnimSetGestureWeight for more control
            local seq = ply:LookupSequence("gesture_item_throw")
            if seq > 0 then
                ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_ATTACK_AND_RELOAD, seq, 0, true)
            end
            
        else
            -- Remove the continuous animation timer
            timer.Remove("HeavyPropAnimation_" .. ply:EntIndex())
            
            -- Restore original animation
            if originalAnimations[ply] then
                if ply:GetActiveWeapon():IsValid() then
                    ply:GetActiveWeapon():SetHoldType(originalAnimations[ply].holdType)
                    print("Restored hold type: " .. originalAnimations[ply].holdType) -- Debug
                end
                originalAnimations[ply] = nil
            end
            
            -- Reset gesture
            ply:AnimResetGestureSlot(GESTURE_SLOT_ATTACK_AND_RELOAD)
        end
    end
    
    -- Function to remove attached fake prop
    local function RemoveAttachedProp(ply)
        if IsValid(attachedProps[ply]) then
            attachedProps[ply]:Remove()
            attachedProps[ply] = nil
            
            -- Remove heavy lifting animation
            SetHeavyLiftAnimation(ply, false)
        end
    end
    
    -- Function to create a fake prop attached to player's arm
    local function CreateAttachedFakeProp(ply, originalProp)
        if not IsValid(ply) or not IsValid(originalProp) then return end
        
        -- Remove any existing attached prop
        if IsValid(attachedProps[ply]) then
            attachedProps[ply]:Remove()
            attachedProps[ply] = nil
        end
        
        -- Check if this is a heavy prop
        local isHeavy = IsHeavyProp(originalProp)
        
        -- Get the model of the original prop
        local model = originalProp:GetModel()
        
        -- Create the fake prop
        local fakeProp = ents.Create("prop_dynamic")
        if not IsValid(fakeProp) then return end
        
        -- Set up the fake prop
        fakeProp:SetModel(model)
        
        -- Copy bodygroups from original prop
        for i = 0, originalProp:GetNumBodyGroups() - 1 do
            local bodygroup = originalProp:GetBodygroup(i)
            fakeProp:SetBodygroup(i, bodygroup)
            print("Copied bodygroup " .. i .. ": " .. bodygroup) -- Debug
        end
        
        -- Copy skin from original prop
        fakeProp:SetSkin(originalProp:GetSkin())
        print("Copied skin: " .. originalProp:GetSkin()) -- Debug
        
        -- Copy material from original prop if it has one
        if originalProp:GetMaterial() != "" then
            fakeProp:SetMaterial(originalProp:GetMaterial())
            print("Copied material: " .. originalProp:GetMaterial()) -- Debug
        end
        
        -- Copy color from original prop
        fakeProp:SetColor(originalProp:GetColor())
        
        fakeProp:SetParent(ply)
        fakeProp:SetLocalPos(Vector(20, -10, 0)) -- Position relative to player
        fakeProp:SetLocalAngles(Angle(0, 0, 0))
        fakeProp:Spawn()
        fakeProp:Activate()
        
        -- Make it non-solid so it doesn't interfere
        fakeProp:SetSolid(SOLID_NONE)
        fakeProp:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        
        -- Try to attach to the player's right hand bone if possible
        local boneIndex = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        if boneIndex then
            fakeProp:FollowBone(ply, boneIndex)
            if isHeavy then
                -- Position heavy objects differently (two-handed grip)
                fakeProp:SetLocalPos(Vector(8, -13, 7))
                fakeProp:SetLocalAngles(Angle(180, 0, -20))
            else
                fakeProp:SetLocalPos(Vector(4, -2, 0))
                fakeProp:SetLocalAngles(Angle(180, 90, 0))
            end
        end
        
        -- Store reference to this attached prop
        attachedProps[ply] = fakeProp
        
        -- Set heavy lifting animation if needed
        if isHeavy then
            SetHeavyLiftAnimation(ply, true)
                    end
        
        -- Set up cleanup when prop is removed
        fakeProp:CallOnRemove("AttachedPropCleanup", function()
            attachedProps[ply] = nil
            SetHeavyLiftAnimation(ply, false)
        end)
        
        return fakeProp
    end
    
    -- Hook into GMod's physics pickup system (same as propint_core.lua uses)
    hook.Add("OnPlayerPhysicsPickup", "FakePropPickupDetection", function(ply, ent)
        -- Check if the picked up entity is a prop
        if IsValid(ent) and ent:GetClass():StartWith("prop_") then
            -- Hide the original prop
            ent:SetNoDraw(true)
            ent:SetNotSolid(true)
            
            local fakeProp = CreateAttachedFakeProp(ply, ent)
            if IsValid(fakeProp) then
              
            end
        end
    end)
    
    -- Hook into GMod's physics drop system (same as propint_core.lua uses)
    hook.Add("OnPlayerPhysicsDrop", "FakePropDropDetection", function(ply, ent, thrown)
        -- Remove the fake prop when the real prop is dropped/thrown
        if IsValid(ent) and ent:GetClass():StartWith("prop_") then
            -- Show the original prop again
            ent:SetNoDraw(false)
            ent:SetNotSolid(false)
            
            RemoveAttachedProp(ply)
        end
    end)
    
    -- Clean up on player disconnect
    hook.Add("PlayerDisconnected", "FakePropCleanup", function(ply)
        if IsValid(attachedProps[ply]) then
            attachedProps[ply]:Remove()
            attachedProps[ply] = nil
        end
        if originalAnimations[ply] then
            originalAnimations[ply] = nil
        end
        -- Clean up animation timer
        timer.Remove("HeavyPropAnimation_" .. ply:EntIndex())
    end)
    
    -- Clean up on player death
    hook.Add("PlayerDeath", "FakePropDeathCleanup", function(ply)
        if IsValid(attachedProps[ply]) then
            attachedProps[ply]:Remove()
            attachedProps[ply] = nil
        end
        SetHeavyLiftAnimation(ply, false)
        -- Timer gets cleaned up in SetHeavyLiftAnimation
    end)
    
    -- Handle weapon switching to maintain heavy prop animation
    hook.Add("PlayerSwitchWeapon", "FakePropWeaponSwitch", function(ply, oldWeapon, newWeapon)
        if IsValid(attachedProps[ply]) then
            -- Check if current attached prop is heavy
            local isHeavy = false
            -- We need to check the original prop, but we don't store a reference to it
            -- So we'll assume if they have an attached prop and timer exists, it's heavy
            if timer.Exists("HeavyPropAnimation_" .. ply:EntIndex()) then
                isHeavy = true
            end
            
            if isHeavy then
                -- Reapply heavy lifting animation after weapon switch
                timer.Simple(0.1, function()
                    if IsValid(ply) and IsValid(attachedProps[ply]) and IsValid(newWeapon) then
                        newWeapon:SetHoldType("duel")
                    end
                end)
            end
        end
    end)
end