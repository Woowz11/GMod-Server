if not SERVER then return end

------------------------------------------------------------------
-- НАСТРОЙКИ ПО УМОЛЧАНИЮ
------------------------------------------------------------------
local KILL_HEIGHT_METERS    = 30
local DAMAGE_PER_METER      = 2
local MIN_DAMAGE_HEIGHT_M   = 2
local IMPACT_SOUND_HEIGHT_M = 2
local IMPACT_SOUND_PATH     = "physics/body/body_medium_impact_hard1.wav"
local HU_PER_METER          = 39.37

-- Список классов, не получающих урон от падения
local IGNORED_CLASSES = {
    ["npc_fastzombie"] = true,
    ["npc_antlion"] = true,
    ["npc_antlion_worker"] = true,
    ["npc_headcrab"] = true,
    ["npc_headcrab_black"] = true,
    ["npc_headcrab_fast"] = true,
    ["npc_headcrab_poison"] = true,
}

------------------------------------------------------------------
-- CVAR для множителя урона (настраивается через тулган!)
------------------------------------------------------------------
CreateConVar("npc_falldamage_multiplier", "1", {FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY}, "Множитель урона от падения для NPC")

------------------------------------------------------------------
-- Служебные структуры
------------------------------------------------------------------
local track = {}
local LETHAL_DMGTYPE = bit.bor(DMG_CRUSH, DMG_FALL, DMG_VEHICLE, DMG_GENERIC)

local function makeDmg(amount, dmgType, attacker)
    local d = DamageInfo()
    d:SetDamage(amount)
    d:SetDamageType(dmgType)
    if IsValid(attacker) then
        d:SetAttacker(attacker)
        d:SetInflictor(attacker)
    end
    return d
end

local function killNPC(npc, attacker)
    if not IsValid(npc) or npc:Health() <= 0 then return end
    npc:TakeDamageInfo(makeDmg(npc:Health() + 10000, LETHAL_DMGTYPE, attacker))
    if npc:Health() > 0 then
        npc:SetHealth(0)
        npc:TakeDamage(1, attacker, attacker)
    end
end

------------------------------------------------------------------
-- ГЛАВНЫЙ ХУК
------------------------------------------------------------------
hook.Add("Think", "NPCFallDamageTracker", function()
    local world = game.GetWorld()
    local multiplier = GetConVar("npc_falldamage_multiplier"):GetFloat()

    for _, npc in ipairs(ents.GetAll()) do
        if not (IsValid(npc) and npc:IsNPC()) then continue end
        if IGNORED_CLASSES[npc:GetClass()] then continue end

        local st = track[npc] or { falling = false, topZ = npc:GetPos().z }

        if npc:IsOnGround() then
            if st.falling then
                local fallM = (st.topZ - npc:GetPos().z) / HU_PER_METER
                if fallM > 0 then
                    if fallM >= IMPACT_SOUND_HEIGHT_M then
                        npc:EmitSound(IMPACT_SOUND_PATH, 75, 100)
                    end

                    if fallM >= KILL_HEIGHT_METERS then
                        killNPC(npc, IsValid(world) and world or npc)
                    elseif fallM >= MIN_DAMAGE_HEIGHT_M and multiplier > 0 then
                        npc:TakeDamageInfo(
                            makeDmg(fallM * DAMAGE_PER_METER * multiplier,
                                    DMG_FALL,
                                    IsValid(world) and world or npc)
                        )
                    end
                end
            end
            track[npc] = { falling = false, topZ = npc:GetPos().z }
        else
            if not st.falling then
                st.falling = true
                st.topZ    = npc:GetPos().z
            elseif npc:GetPos().z > st.topZ then
                st.topZ = npc:GetPos().z
            end
            track[npc] = st
        end
    end
end)

hook.Add("EntityRemoved", "NPCFallDamageCleanup", function(ent)
    track[ent] = nil
end)
