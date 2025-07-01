if SERVER then
	AddCSLuaFile("shared.lua")
	SWEP.HoldType = "pistol"
else
	SWEP.PrintName		= "AdminGun"			
	SWEP.Author			= "Woowz11"
	SWEP.Slot			= 1
	SWEP.SlotPos		= 1
	SWEP.iconletter		= "f"
end

SWEP.Base				= "weapon_base"
SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true
SWEP.AdminOnly 			= true
SWEP.ViewModel			= "models/weapons/v_pist_weagon.mdl"
SWEP.WorldModel			= "models/weapons/w_pist_weagon.mdl"
SWEP.ViewModelFlip 		= true
SWEP.Weight				= 5
SWEP.AutoSwitchTo		= false
SWEP.AutoSwitchFrom		= false
SWEP.HoldType 			= "Pistol"
SWEP.FiresUnderwater 	= true
SWEP.Weight 			= 5
SWEP.DrawCrosshair 		= true
SWEP.Category 			= "#spawnmenu.category.other"
SWEP.DrawAmmo 			= false
SWEP.ReloadSound 		= "sound/weapons/alyxgun/alyx_gun_reload.wav"
SWEP.base 				= "weapon_base"

SWEP.CSMuzzleFlashes = true

SWEP.Primary.Sound = Sound("weapons/pistol/pistol_fire3.wav")
SWEP.Primary.Damage = 10000000
SWEP.Primary.TakeAmmo = 0
SWEP.Primary.ClipSize = 10000000
SWEP.Primary.Ammo = "Pistol"
SWEP.Primary.DefaultClip = 10000000
SWEP.Primary.Spread = 1
SWEP.Primary.NumberofShots = 75
SWEP.Primary.Automatic = true
SWEP.Primary.Delay = 0.05
SWEP.Primary.Force = 10000000

SWEP.Secondary.Sound = Sound("weapons/rpg/rocketfire1.wav")
SWEP.Secondary.Damage = 10000000
SWEP.Secondary.TakeAmmo = 0
SWEP.Secondary.ClipSize = 10000000
SWEP.Secondary.Ammo = "Pistol"
SWEP.Secondary.DefaultClip = 10000000
SWEP.Secondary.NumberofShots = 1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Delay = 0.05
SWEP.Secondary.Force = 10000000

function SWEP:Initialize()
	self:SetWeaponHoldType( self.HoldType )
end

function SWEP:PrimaryAttack()
	if (!self:CanPrimaryAttack()) then return end

	local bullet = {}
	bullet.Num = self.Primary.NumberofShots
	bullet.Src = self.Owner:GetShootPos()
	bullet.Dir = self.Owner:GetAimVector()
	bullet.Spread = Vector(self.Primary.Spread * 0.1, self.Primary.Spread * 0.1, 0)
	bullet.Tracer = 0
	bullet.Force = self.Primary.Force
	bullet.Damage = self.Primary.Damage
	bullet.AmmoType = self.Primary.Ammo

	self:ShootEffects()

	self.Owner:FireBullets( bullet )
	self:EmitSound(Sound(self.Primary.Sound))
	self.Owner:ViewPunch(Angle(math.random(-1,1)/10,math.random(-1,1)/10,math.random(-1,1)/10))

	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
end

function SWEP:SecondaryAttack()
	if (!self:CanSecondaryAttack()) then return end

	self.Owner:ViewPunch(Angle(math.random(-1,1),math.random(-1,1),math.random(-1,1)))
	self:EmitSound(self.Secondary.Sound)
	self:ShootEffects()
	if SERVER then
		local boom = ents.Create ("env_explosion")
		boom:SetPos(self.Owner:GetEyeTrace().HitPos)
		boom:SetOwner(self.Owner)
		boom:Spawn()
		boom:SetKeyValue("iMagnitude","175")
		boom:Fire("Explode", 100, 0 )
		boom:EmitSound("weapon_AWP.Single", 400, 400 )
	
		self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)
	end
end
