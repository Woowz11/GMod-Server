AddCSLuaFile()

ENT.Base = "base_ai"

if CLIENT then
	hook.Add("AddToolMenuCategories", "ragshoot", function() 
        spawnmenu.AddToolCategory("Utilities", "RagShoot", "RagShoot")
    end)

	hook.Add("PopulateToolMenu", "ragshoot", function()
		spawnmenu.AddToolMenuOption("Utilities", "RagShoot", "RagShoot", "Settings", "", "", function(pnl)
			pnl:ClearControls()

			pnl:CheckBox("Enabled", "ragshoot_enabled")
			pnl:ControlHelp("Enabled or disable the addon.")

			pnl:NumSlider("Grab chance", "ragshoot_grab_chance", 0, 1, 3)
			pnl:ControlHelp("The chance of the ragdoll holding on to its weapon.")

			pnl:NumSlider("Shoot time", "ragshoot_shoot_time", 0, 10, 3)
			pnl:ControlHelp("How long the ragdoll should shoot the gun for.")

			pnl:NumSlider("Shoot time randomizer", "ragshoot_shoot_time_random", 0, 10, 3)
			pnl:ControlHelp("Random additional time for the shooting.")

			pnl:NumSlider("Hold time", "ragshoot_hold_time", 0, 10, 3)
			pnl:ControlHelp("How long the ragdoll should hold the gun for.")

			pnl:NumSlider("Hold time randomizer", "ragshoot_hold_time_random", 0, 10, 3)
			pnl:ControlHelp("Random additional time for the holding.")
		end)
	end)
	return 
end

local enabled = CreateConVar("ragshoot_enabled", 1, FCVAR_ARCHIVE)
local shoot_time = CreateConVar("ragshoot_shoot_time", 1, FCVAR_ARCHIVE)
local shoot_time_rand = CreateConVar("ragshoot_shoot_time_random", 1, FCVAR_ARCHIVE)
local grab_chance = CreateConVar("ragshoot_grab_chance", 1, FCVAR_ARCHIVE)
local hold_time = CreateConVar("ragshoot_hold_time", 1, FCVAR_ARCHIVE)
local hold_time_rand = CreateConVar("ragshoot_hold_time_random", 1.5, FCVAR_ARCHIVE)

local bone_hand = "ValveBiped.Bip01_R_Hand"

local sched_shoot = ai_schedule.New("ragshoot_shoot")
sched_shoot:EngTask("TASK_RANGE_ATTACK1", 0)

function ENT:Setup(ent, wep)
	ent:DeleteOnRemove(self)

	local att = ent:LookupAttachment("anim_attachment_RH")

	if !att then
		self:Remove()
		return
	end

	self:SetModel(wep:GetModel())
	self:SetNoDraw(true)
			
	local fake = ents.Create("prop_physics")
	fake:SetModel(wep:GetModel())
	fake:Spawn()

	fake:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	
	self.fake_weapon = fake
	
	local bone = ent:LookupBone(bone_hand)
	local bone_wep = fake:LookupBone(bone_hand)

	if !bone then
		self:Remove()
		fake:Remove()
		return
	end

	local pos, ang

	if bone_wep then
		local matrix = ent:GetBoneMatrix(bone)

		local matrix2 = fake:GetBoneMatrix(bone_wep)
		matrix2:Invert()

		matrix:Mul(matrix2)

		pos = matrix:GetTranslation()
		ang = matrix:GetAngles()

		self:AddEffects(EF_BONEMERGE)
	elseif wep.Offset then --TFA compatibility
		pos, ang = ent:GetBonePosition(bone)
		
		pos = pos + ang:Forward() * wep.Offset.Pos.Forward + ang:Right() * wep.Offset.Pos.Right + ang:Up() * wep.Offset.Pos.Up
		
		ang:RotateAroundAxis(ang:Up(), wep.Offset.Ang.Up)
		ang:RotateAroundAxis(ang:Right(), wep.Offset.Ang.Right)
		ang:RotateAroundAxis(ang:Forward(), wep.Offset.Ang.Forward)
	elseif wep.WorldModel_UseCustomPosition then --VJ Base compatability
		pos, ang = ent:GetBonePosition(bone)
				
		ang:RotateAroundAxis(ang:Right(), wep.WorldModel_CustomPositionAngle.x)
		ang:RotateAroundAxis(ang:Up(), wep.WorldModel_CustomPositionAngle.y)
		ang:RotateAroundAxis(ang:Forward(), wep.WorldModel_CustomPositionAngle.z)

		pos = pos + wep.WorldModel_CustomPositionOrigin.x * ang:Right()
		pos = pos + wep.WorldModel_CustomPositionOrigin.y * ang:Forward()
		pos = pos + wep.WorldModel_CustomPositionOrigin.z * ang:Up()

		self.is_VJ = true

		BroadcastLua("Entity("..wep:EntIndex()..").WorldModel_UseCustomPosition = false")
	else
		self:Remove()
		fake:Remove()
		return
	end

	self:PickupWeapon(wep)

	self:SetPos(pos)
	self:SetAngles(ang)
	self:SetParent(ent, att)

	self.lpos = self:GetLocalPos()
	self.lang = self:GetLocalAngles()
	
	fake:SetPos(pos)
	fake:SetAngles(ang)
	fake:SetNoDraw(true)

	fake:SetCollisionGroup(COLLISION_GROUP_WEAPON)

	wep:SetCustomCollisionCheck(true)
	
	local phys_bone = ent:TranslateBoneToPhysBone(bone)

	constraint.Weld(ent, fake, phys_bone, 0, 0, true)
end

function ENT:Initialize()
	if !SERVER then return end

	self:SetNotSolid(true)
	
	self.StopShootingTime = CurTime() + shoot_time:GetFloat() + math.Rand(0, shoot_time_rand:GetFloat())
	self.DropWeaponTime = CurTime() + hold_time:GetFloat() + math.Rand(0, hold_time_rand:GetFloat())
	
	self:CapabilitiesClear()

	self:CapabilitiesAdd(CAP_USE_WEAPONS + CAP_USE_SHOT_REGULATOR + CAP_WEAPON_RANGE_ATTACK1)

	self:SetCurrentWeaponProficiency(WEAPON_PROFICIENCY_POOR)

	self:SetNPCClass(CLASS_NONE)
end

function ENT:OnRemove()
	SafeRemoveEntity(self.fake_weapon)	
end

function ENT:Think()
	if !SERVER then return end

	local wep = self:GetActiveWeapon()

	if !IsValid(wep) or !IsValid(self.fake_weapon) then
		self:Remove() 
		return 
	end

	if self.DropWeaponTime < CurTime() then
		self:DropWeapon(wep)

		wep:SetCustomCollisionCheck(false)

		if self.is_VJ then
			BroadcastLua("Entity("..wep:EntIndex()..").WorldModel_UseCustomPosition = true")
		end
		
		local phys_wep = wep:GetPhysicsObject()
		local phys_fake = self.fake_weapon:GetPhysicsObject()

		if !IsValid(phys_fake) then return end

		phys_wep:SetPos(phys_fake:GetPos())
		phys_wep:SetAngles(phys_fake:GetAngles())
		phys_wep:SetVelocity(phys_fake:GetVelocity())
		phys_wep:SetAngleVelocity(phys_fake:GetAngleVelocity())

		self:Remove()

		local parent = self:GetParent()

		if IsValid(parent) then
			constraint.NoCollide(parent, wep, 0, 0)
		end

		return
	end

	self:SetLocalPos(self.lpos)
	self:SetLocalAngles(self.lang)

	local next_attack = self:GetInternalVariable("m_flNextAttack")

	self:SetEnemy(self.fake_weapon) --VJ Base requires an enemy or it won't shoot

	if self.StopShootingTime > CurTime() and next_attack < 0 then
		self:StartSchedule(sched_shoot)
	end

	self:NextThink(CurTime())

	return true
end

ENT.is_weapon_shooter = true

local NPC = FindMetaTable("NPC")

NPC._oldGetAimVector = NPC._oldGetAimVector or NPC.GetAimVector

local _oldEyeAngles = FindMetaTable("Entity").EyeAngles

function NPC:GetAimVector()
	if self.is_weapon_shooter then
		return self:GetForward()
	else
		return NPC._oldGetAimVector(self)
	end
end

function NPC:EyeAngles()
	if self.is_weapon_shooter then
		return self:GetAngles()
	else
		return _oldEyeAngles(self)
	end
end

hook.Add("CreateEntityRagdoll", "ragshoot", function(ent, ragdoll)
	if !enabled:GetBool() then return end

	if math.random() > grab_chance:GetFloat() then return end

	if ent:IsNPC() and IsValid(ent.__lastweapon) then
		local npc = ents.Create("npc_weapon_shooter")
		npc:Setup(ragdoll, ent.__lastweapon)
		npc:Spawn()
	end
end)

hook.Add("EntityTakeDamage", "ragshoot", function(ent)
	if !enabled:GetBool() then return end
	
	if ent:IsNPC() then
		ent.__lastweapon = ent:GetActiveWeapon()
	end
end)

hook.Add("EntityFireBullets", "ragshoot", function(ent, bullet)
	if !enabled:GetBool() then return end
	
	if ent:GetClass() == "npc_weapon_shooter" then
		local ragdoll = ent:GetParent()
		if !IsValid(ragdoll) then return end

		local bone = ragdoll:LookupBone(bone_hand)

		if !bone then return end

		local pos, ang = ragdoll:GetBonePosition(bone)
		bullet.Dir = ang:Forward()
		bullet.IgnoreEntity = ent.fake_weapon

		return true
	end
end)