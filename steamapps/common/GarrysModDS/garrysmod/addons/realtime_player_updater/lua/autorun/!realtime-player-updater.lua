local lower = string.lower
local Run = hook.Run
local net = net
if SERVER then
	util.AddNetworkString("RPU::Network")
end
module("rpu", package.seeall)
local register = nil
if CLIENT then
	local ErrorNoHaltWithStack = ErrorNoHaltWithStack
	local Start, WriteString, SendToServer = net.Start, net.WriteString, net.SendToServer
	local AddChangeCallback = cvars.AddChangeCallback
	local LocalPlayer = LocalPlayer
	local xpcall = xpcall
	register = function(name, func)
		name = lower(name)
		return AddChangeCallback(name, function(_, __, value)
			local ply = LocalPlayer()
			if not (ply and ply:IsValid()) then
				return
			end
			if Run("RPUChange", ply, name, value) == false then
				return
			end
			Start("RPU::Network")
			WriteString(name)
			WriteString(value)
			xpcall(Run, ErrorNoHaltWithStack, "RPUChanged", ply, name, value)
			SendToServer()
			if not func then
				return
			end
			return func(ply, value)
		end, "RPU::ConVar")
	end
	register("cl_playerbodygroups")
	register("cl_playermodel")
	register("cl_playerskin")
	register("cl_playercolor")
	register("cl_weaponcolor")
else
	local ReadString = net.ReadString
	local receivers = { }
	Receivers = receivers
	net.Receive("RPU::Network", function(_, ply)
		local name = ReadString()
		local func = receivers[name]
		if not func then
			return
		end
		local value = ReadString()
		if Run("RPUChange", ply, name, value) == false then
			return
		end
		func(ply, value)
		return Run("RPUChanged", ply, name, value)
	end)
	register = function(name, func)
		receivers[lower(name)] = func
	end
	do
		local setupModel
		setupModel = function(self)
			Run("PlayerSetModel", self)
			return self:SetupHands()
		end
		register("cl_playerbodygroups", setupModel)
		register("cl_playermodel", setupModel)
		register("cl_playerskin", setupModel)
	end
	do
		local Vector = Vector
		register("cl_playercolor", function(self, value)
			self:SetPlayerColor(Vector(value))
			return self:SetupHands()
		end)
		do
			local default = Vector(0.001, 0.001, 0.001)
			register("cl_weaponcolor", function(self, value)
				local color = Vector(value)
				return self:SetWeaponColor(color:Length() < 0.001 and default or color)
			end)
		end
	end
end
Register = register
hook.Add("RPUChange", "RPU::Alive Only", function(self)
	if not self:Alive() then
		return false
	end
end)
return Run("RPULoaded", register)
