-- lodge.lua (Server-Side)
-- Updated logic to correctly identify world collisions by checking if hitEnt == Entity(0)

if SERVER then
    ---------------------------------------------
    -- ConVars and Core Settings
    ---------------------------------------------
    CreateConVar("lodge_force_needed", "600", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, "Force (speed) needed for lodging.")
    CreateConVar("lodge_chance", "45",  {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, "Base percentage chance (0-100) for lodging.")

    local moveDistance   = 20
    local angleThreshold = 90
    local affectedClasses = { "prop_physics", "func_physbox" }
    local debugMode       = false

    ---------------------------------------------
    -- Blacklist Table & Networking
    ---------------------------------------------
    -- Keep a table of blacklisted models (lowercase for consistency).
    blacklistedModels = blacklistedModels or {}

    util.AddNetworkString("Lodge_RequestBlacklist")
    util.AddNetworkString("Lodge_SendBlacklist")
    util.AddNetworkString("Lodge_AddBlacklist")
    util.AddNetworkString("Lodge_RemoveBlacklist")

    local function SendBlacklistToClient(ply)
        net.Start("Lodge_SendBlacklist")
        net.WriteUInt(table.Count(blacklistedModels), 16)  -- how many entries
        for modelPath, _ in pairs(blacklistedModels) do
            net.WriteString(modelPath)
        end
        net.Send(ply)
    end

    -- Client -> Server: "Give me the current blacklist"
    net.Receive("Lodge_RequestBlacklist", function(_, ply)
        SendBlacklistToClient(ply)
    end)

    -- Client -> Server: "Add this model to the blacklist"
    net.Receive("Lodge_AddBlacklist", function(_, ply)
        if not ply:IsAdmin() then return end  -- optional permission check

        local modelPath = net.ReadString()
        if modelPath == "" then return end

        modelPath = string.lower(modelPath)
        blacklistedModels[modelPath] = true

        -- Send updated list to all players
        for _, v in ipairs(player.GetAll()) do
            SendBlacklistToClient(v)
        end
    end)

    -- Client -> Server: "Remove this model from the blacklist"
    net.Receive("Lodge_RemoveBlacklist", function(_, ply)
        if not ply:IsAdmin() then return end  -- optional permission check

        local modelPath = string.lower(net.ReadString() or "")
        blacklistedModels[modelPath] = nil

        -- Send updated list to all players
        for _, v in ipairs(player.GetAll()) do
            SendBlacklistToClient(v)
        end
    end)

    ---------------------------------------------
    -- Use Key Hook (Pulling Out Lodged Entities)
    ---------------------------------------------
    hook.Add("PlayerUse", "UnlodgeEntitiesOnUse", function(ply, ent)
        if not IsValid(ent) then return end

        -- If the entity is lodged, unlodge it
        if ent.IsLodged then
            local phys = ent:GetPhysicsObject()
            if IsValid(phys) then
                phys:EnableMotion(true)
                phys:Wake()
            end

            ent.IsLodged = false
            -- Optionally, add a small push or effect here if you want
            -- ent:SetVelocity(ply:GetAimVector() * 100)
        end
    end)

    ---------------------------------------------
    -- Collision and Lodging Logic
    ---------------------------------------------
    local excludedSurfaceProps = {
        ["tools/toolsskybox"] = true,
        ["tools/toolsnodraw"] = true,
        ["default_silent"]    = true
    }

    local surfacePropLodging = {
        ["grass"]   = { lodgeProbabilityMultiplier = 1.3 },
        ["concrete"]= { lodgeProbabilityMultiplier = 0.7 },
        ["wood"]    = { lodgeProbabilityMultiplier = 1.0 },
        ["metal"]   = { lodgeProbabilityMultiplier = 0.8 },
        ["glass"]   = { lodgeProbabilityMultiplier = 0.9 },
        ["dirt"]    = { lodgeProbabilityMultiplier = 1.1 },
        ["sand"]    = { lodgeProbabilityMultiplier = 1.2 },
        ["ice"]     = { lodgeProbabilityMultiplier = 1.4 },
        ["skybox"]  = { lodgeProbabilityMultiplier = 0.0 },
        ["nodraw"]  = { lodgeProbabilityMultiplier = 0.0 },
        ["default"] = { lodgeProbabilityMultiplier = 1.0 },
    }

    local function DebugPrint(message)
        if debugMode then
            print("[Lodge Script] " .. message)
        end
    end

    local function IsInClassList(class, classList)
        for _, v in ipairs(classList) do
            if class == v then return true end
        end
        return false
    end

    -- Simple function to see if an entity is blacklisted
    local function IsBlacklisted(ent)
        local mdl = string.lower(ent:GetModel() or "")
        return blacklistedModels[mdl] == true
    end

    local function CalculateSizeMultiplier(ent)
        local min, max = ent:WorldSpaceAABB()
        local size = max - min
        local volume = size.x * size.y * size.z

        local smallThreshold = 5000
        local largeThreshold = 20000

        if volume <= smallThreshold then
            return 1.3
        elseif volume >= largeThreshold then
            return 0.7
        else
            return 1.0
        end
    end

    -- Function to reduce chance for heavier objects exponentially above mass 50
    local function AdjustProbabilityByMass(ent, probability)
        local phys = ent:GetPhysicsObject()
        if not IsValid(phys) then return probability end

        local mass = phys:GetMass()
        if mass <= 50 then
            return probability
        else
            local massExcess = mass - 50
            -- Exponential falloff factor: tweak 0.02 to taste
            local massFactor = math.exp(-0.02 * massExcess)
            return probability * massFactor
        end
    end

    local function OnPhysicsCollide(ent, data)
        local speedThreshold = GetConVar("lodge_force_needed"):GetInt()
        local baseLodgeProbability = math.Clamp(GetConVar("lodge_chance"):GetInt(), 0, 100)

        if not IsValid(ent) then
            DebugPrint("Collision detected with an invalid entity. Ignoring.")
            return
        end

        -- Check blacklist
        if IsBlacklisted(ent) then
            DebugPrint("Entity is blacklisted. Not lodging.")
            return
        end

        local entClass = ent:GetClass()
        if not IsInClassList(entClass, affectedClasses) then
            DebugPrint("Entity class '" .. entClass .. "' is not affected. Ignoring.")
            return
        end

        DebugPrint("Processing collision for entity: " .. tostring(ent) .. " (Class: " .. entClass .. ")")
        DebugPrint("----- Collision Data Start -----")
        for key, value in pairs(data) do
            if type(value) ~= "userdata" then
                DebugPrint(key .. ": " .. tostring(value))
            else
                DebugPrint(key .. ": " .. tostring(value))
            end
        end
        DebugPrint("----- Collision Data End -----")

        local hitEnt = data.HitEntity

        -- Determine if collision is with the world or a lodged entity
        local isWithWorld = false
        if data.HitWorld then
            isWithWorld = true
        else
            if hitEnt == Entity(0) then
                isWithWorld = true
            end
        end

        local isWithFrozen = IsValid(hitEnt) and hitEnt.IsLodged == true

        DebugPrint("Is Collision with World? " .. tostring(isWithWorld))
        DebugPrint("Is Collision with Frozen Entity? " .. tostring(isWithFrozen))

        if not (isWithWorld or isWithFrozen) then
            DebugPrint("Hit entity is neither the world nor a frozen entity. Not lodging.")
            return
        end

        local speed = data.Speed
        DebugPrint("Collision speed: " .. tostring(speed))
        if speed < speedThreshold then
            DebugPrint("Speed below threshold (" .. speedThreshold .. "). Not lodging.")
            return
        end

        local velocity = data.OurOldVelocity
        if velocity:IsZero() then
            DebugPrint("Entity velocity is zero. Cannot calculate angle. Not lodging.")
            return
        end

        local normalizedVelocity = velocity:GetNormalized()
        local dotProduct = normalizedVelocity:Dot(-data.HitNormal)
        local angleBetween = math.deg(math.acos(math.Clamp(dotProduct, -1, 1)))
        DebugPrint("Angle between velocity and hit normal: " .. tostring(angleBetween) .. " degrees")
        DebugPrint("Hit Normal: " .. tostring(data.HitNormal))
        DebugPrint("Our Old Velocity: " .. tostring(data.OurOldVelocity))

        local surfaceTexture = data.TheirSurfaceProps and util.GetSurfacePropName(data.TheirSurfaceProps) or "default"
        DebugPrint("Collision Surface Property: " .. tostring(surfaceTexture))

        if excludedSurfaceProps[surfaceTexture] then
            DebugPrint("Surface property '" .. surfaceTexture .. "' is excluded from lodging. Not lodging.")
            return
        end

        local lodgeProbMultiplier = surfacePropLodging[surfaceTexture]
            and surfacePropLodging[surfaceTexture].lodgeProbabilityMultiplier
            or 1.0

        DebugPrint("Lodge Probability Multiplier (surface): " .. tostring(lodgeProbMultiplier))

        local sizeMultiplier = CalculateSizeMultiplier(ent)
        DebugPrint("Size multiplier based on object size: " .. tostring(sizeMultiplier))

        -- Combine base probability with surface + size multipliers
        local finalLodgeProbability = baseLodgeProbability * lodgeProbMultiplier * sizeMultiplier

        -- Adjust for mass if > 50
        finalLodgeProbability = AdjustProbabilityByMass(ent, finalLodgeProbability)

        finalLodgeProbability = math.Clamp(finalLodgeProbability, 0, 100)
        DebugPrint(string.format("Final lodge probability: %.2f%%", finalLodgeProbability))

        -- Random check to see if lodging "succeeds"
        if math.random(100) > finalLodgeProbability then
            DebugPrint(string.format("Lodging chance failed (%.2f%%). Not lodging.", finalLodgeProbability))
            return
        end

        if angleBetween < angleThreshold then
            DebugPrint("Angle below threshold (" .. angleThreshold .. " degrees). Not lodging.")
            return
        else
            DebugPrint("Angle meets/exceeds threshold (" .. angleThreshold .. " degrees). Lodging.")
        end

        if ent.IsLodged then
            DebugPrint("Entity is already lodged. Skipping.")
            return
        end

        -- If collision is with another frozen entity, check nearby lodged props
        if isWithFrozen then
            local nearbyEntities = ents.FindInSphere(ent:GetPos(), 50)
            for _, nearbyEnt in ipairs(nearbyEntities) do
                if IsValid(nearbyEnt) and IsValid(nearbyEnt:GetPhysicsObject()) and nearbyEnt.IsLodged and nearbyEnt ~= hitEnt then
                    DebugPrint("Nearby lodged entity detected: " .. tostring(nearbyEnt) .. ". Not lodging.")
                    return
                end
            end
        end

        -- Set "lodged" state
        ent.IsLodged = true

        local moveVector = data.HitNormal * moveDistance
        DebugPrint("Moving entity by vector: " .. tostring(moveVector))

        local oldPosition = ent:GetPos()
        local newPosition = oldPosition + moveVector
        ent:SetPos(newPosition)
        DebugPrint("Entity position changed from " .. tostring(oldPosition) .. " to " .. tostring(newPosition))

        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
            phys:SetVelocity(Vector(0, 0, 0))
            phys:Sleep()
            DebugPrint("Physics object frozen and velocity set to zero.")
        else
            DebugPrint("Failed to get valid physics object. Cannot freeze entity.")
        end

        ent:SetVelocity(Vector(0, 0, 0))
        DebugPrint("Entity velocity forcibly set to zero.")
    end

    ---------------------------------------------
    -- Hook Setup
    ---------------------------------------------
    local function AddPhysicsCollideCallback(ent)
        if IsValid(ent) and IsInClassList(ent:GetClass(), affectedClasses) then
            ent:AddCallback("PhysicsCollide", OnPhysicsCollide)
            DebugPrint("Added PhysicsCollide callback to entity: " .. tostring(ent))
        end
    end

    -- Add callbacks to existing entities
    for _, ent in ipairs(ents.GetAll()) do
        AddPhysicsCollideCallback(ent)
    end

    -- Add callbacks to newly spawned entities
    hook.Add("OnEntityCreated", "AddLodgePhysicsCollideCallback", function(ent)
        timer.Simple(0, function()
            if IsValid(ent) and IsInClassList(ent:GetClass(), affectedClasses) then
                AddPhysicsCollideCallback(ent)
            end
        end)
    end)

    DebugPrint("Lodge script loaded successfully.")
end