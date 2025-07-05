// ------------------------------------------------------------------- //
// -------------------- Third Person Flashlight ---------------------- //
// ------------------------------------------------------------------- //
// -------------------- By Wheatley ---------------------------------- //
// ------------------------------------------------------------------- //
// -------------------- Improved by BeltedRose85463 ------------------ //
// ------------------------------------------------------------------- //

AddCSLuaFile( 'autorun/client/tpf_cl.lua' )
local pjs = pjs or {};

CreateConVar( 'tpf_enabled', 				'1', {FCVAR_ARCHIVE, FCVAR_NOTIFY} );
CreateConVar( 'tpf_ap_enabled', 			'1', {FCVAR_ARCHIVE, FCVAR_NOTIFY} );
CreateConVar( 'tpf_should_load_defaults', 	'1', {FCVAR_ARCHIVE, FCVAR_NOTIFY} );

CreateConVar( 'tpf_sv_max_farz', 	'1000', {FCVAR_ARCHIVE, FCVAR_NOTIFY} );
CreateConVar( 'tpf_sv_max_fov', 	'90', {FCVAR_ARCHIVE, FCVAR_NOTIFY} );
CreateConVar( 'tpf_sv_max_bright', 	'2000', {FCVAR_ARCHIVE, FCVAR_NOTIFY} );
CreateConVar( 'tpf_sv_light_forward_offset', 	'15', {FCVAR_ARCHIVE, FCVAR_NOTIFY} );

// Create default filesystem

if !file.Find( 'tpf_configs/default.txt', 'DATA' )[1] then
	local str = '{"fov":75,"color":{"r":255,"b":255,"a":255,"g":255},"maxs_farz":"2000","farz":750,"mat":"effects/flashlight001","maxs_brig":"1000","maxs_fov":"90","shadows":1,"bright":255,"aptype":"nnn"}'
	file.CreateDir( 'tpf_configs' )
	file.Write( 'tpf_configs/default.txt', '!!!DO NOT MODIFY THIS FILE!!!\n' .. str )
	file.Write( 'tpf_configs/server_default.txt', '!!!DO NOT MODIFY THIS FILE!!!\n' .. str )
end

function TPF_ShouldUseTPF()
	if (GetConVarNumber( 'tpf_enabled' ) != 0) then return true end
	return false
end

local function TPF_READCONFIGFILE( path )
	local str = file.Read( string.sub( path, 6 ), 'DATA' )
	return str
end

local function TPF_TRANSATECONFIG( str )
	if !str then return end
	str = string.Explode( '\n', str )
	local tbl = util.JSONToTable( str[2] )
	return tbl
end

function TPF_SetupProjectedTexture( ply )
	if ply.m_bTPFDisabled then return end
	if SERVER then
	pjs[ ply ] = ents.Create( "env_projectedtexture" );
	pjs[ ply ]:SetPos( ply:EyePos() + ply:EyeAngles():Forward() * GetConVarNumber( 'tpf_sv_light_forward_offset' ) );
	pjs[ ply ]:SetAngles( ply:EyeAngles() );
	pjs[ ply ].SHD = ply:GetNWInt( 'PlayerData_TPF_Shadows' );
	pjs[ ply ]:SetKeyValue( "enableshadows", ply:GetNWInt( 'PlayerData_TPF_Shadows' ) );
	pjs[ ply ].FARZ = ply:GetNWFloat( 'PlayerData_TPF_Farz' );
	pjs[ ply ]:SetKeyValue( "farz", ply:GetNWFloat( 'PlayerData_TPF_Farz' ) );
	pjs[ ply ]:SetKeyValue( "nearz", 10 );
	pjs[ ply ].FOV = ply:GetNWFloat( 'PlayerData_TPF_Fov' );
	pjs[ ply ]:SetKeyValue( "lightfov", ply:GetNWFloat( 'PlayerData_TPF_Fov' ) );
	pjs[ ply ].Bright = ply:GetNWFloat( 'PlayerData_TPF_Bright' );
	pjs[ ply ].R = ply:GetNWVector( 'PlayerData_TPF_Clr' ).x;
	pjs[ ply ].G = ply:GetNWVector( 'PlayerData_TPF_Clr' ).y;
	pjs[ ply ].B = ply:GetNWVector( 'PlayerData_TPF_Clr' ).z;
	pjs[ ply ]:SetKeyValue( "lightcolor", Format( "%i %i %i %i", ply:GetNWVector( 'PlayerData_TPF_Clr' ).x, ply:GetNWVector( 'PlayerData_TPF_Clr' ).y, ply:GetNWVector( 'PlayerData_TPF_Clr' ).z, ply:GetNWFloat( 'PlayerData_TPF_Bright' ) ) );
	pjs[ ply ]:Spawn()
	pjs[ ply ]:SetNWBool("TPF_IsFlashlight", true)
	pjs[ ply ].Mat = ply:GetNWString( 'PlayerData_TPF_Mat' );
	pjs[ ply ]:Input( "SpotlightTexture", NULL, NULL, ply:GetNWString( 'PlayerData_TPF_Mat' ) )
	ply:SetNWEntity( 'TPF_Flashlight', pjs[ ply ] )
	end
	local curapt = 1
	timer.Create( 'tpf_apptypes_' .. ply:EntIndex(), 0.1, 0, function()
		if GetConVarNumber( 'tpf_ap_enabled' ) == 0 then timer.Remove( 'tpf_apptypes_' .. ply:EntIndex() ) return end
		if !ply or !pjs[ ply ] then return end
		curapt = curapt + 1
		if ply:GetNWString( 'PlayerData_TPF_AptypeString' ) == '' then return end // never cycle with null string
		if curapt > #ply:GetNWString( 'PlayerData_TPF_AptypeString' ) then curapt = 1 end // never higher than aptype string's chars count
		local char = ply:GetNWString( 'PlayerData_TPF_AptypeString' )[curapt]
		if char == 'H' then
			pjs[ ply ]:Fire( "TurnOff", NULL, NULL )
		elseif char == 'S' then
			pjs[ ply ]:Fire( "TurnOn", NULL, NULL )
		elseif char == 'F' then
			pjs[ ply ]:SetKeyValue( "lightcolor", Format( "%i %i %i %i", ply:GetNWVector( 'PlayerData_TPF_Clr' ).x, ply:GetNWVector( 'PlayerData_TPF_Clr' ).y, ply:GetNWVector( 'PlayerData_TPF_Clr' ).z, ply:GetNWFloat( 'PlayerData_TPF_Bright' ) / 2 ) );
		elseif char == 'G' then
			pjs[ ply ]:SetKeyValue( "lightcolor", Format( "%i %i %i %i", ply:GetNWVector( 'PlayerData_TPF_Clr' ).x, ply:GetNWVector( 'PlayerData_TPF_Clr' ).y, ply:GetNWVector( 'PlayerData_TPF_Clr' ).z, ply:GetNWFloat( 'PlayerData_TPF_Bright' ) * 2 ) );
		elseif char == 'N' then
			pjs[ ply ]:SetKeyValue( "lightcolor", Format( "%i %i %i %i", ply:GetNWVector( 'PlayerData_TPF_Clr' ).x, ply:GetNWVector( 'PlayerData_TPF_Clr' ).y, ply:GetNWVector( 'PlayerData_TPF_Clr' ).z, ply:GetNWFloat( 'PlayerData_TPF_Bright' ) ) );
		elseif char == 'R' then
			pjs[ ply ]:SetKeyValue( "lightcolor", Format( "%i %i %i %i", math.random( 255, 0 ), math.random( 255, 0 ), math.random( 255, 0 ), ply:GetNWFloat( 'PlayerData_TPF_Bright' ) ) );
		end
	end )
end

function TPF_RemoveProjectedTexture( ply )
	if pjs[ ply ] then
		ply:SetNWEntity( 'TPF_Flashlight', NULL )
		timer.Remove( 'tpf_apptypes_' .. ply:EntIndex() )
		SafeRemoveEntity( pjs[ ply ] );
		pjs[ ply ] = nil;
	end
end

function TPF_SwitchFlashlight( ply, state, nosound, override )
	if ((not override) and (not ply:Alive())) then return end
	
	local newState
	
	if (state != nil) then
		newState = state
	else
		newState = (not ply:GetNWBool("TPF_FlashlightOn"))
	end
	
	ply:SetNWBool("TPF_FlashlightOn", newState)
	
	if newState then
		if !pjs[ ply ] then
			TPF_SetupProjectedTexture( ply )
		end
	else
		if pjs[ ply ] then
			TPF_RemoveProjectedTexture( ply )
		end
	end
	
	if (!nosound and !ply.m_bTPFDisabled) then
		ply:SendLua( "surface.PlaySound( 'items/flashlight1.wav' )" );
	end
end

function TPF_SwitchFlashlightHook( ply, state )
	if (not TPF_ShouldUseTPF()) then return true end
	if ply.TPF_FlashlightDisallowed then return false end
	
	TPF_SwitchFlashlight(ply, nil)
	
	return false
end

local PLAYER_META = FindMetaTable("Player")

PLAYER_META.TPF_AllowFlashlight = PLAYER_META.AllowFlashlight
PLAYER_META.AllowFlashlight = function(self, allow)
	self.TPF_FlashlightDisallowed = (not allow)
	self:TPF_AllowFlashlight(allow)
end

PLAYER_META.TPF_Flashlight = PLAYER_META.Flashlight
PLAYER_META.Flashlight = function(self, isOn)
	if TPF_ShouldUseTPF() then
		TPF_SwitchFlashlight(self, isOn)
	else
		self:SetNWBool("TPF_FlashlightOn", isOn)
		self:TPF_Flashlight(isOn)
	end
end

PLAYER_META.TPF_FlashlightIsOn = PLAYER_META.FlashlightIsOn
PLAYER_META.FlashlightIsOn = function(self)
	if TPF_ShouldUseTPF() then
		return self:GetNWBool("TPF_FlashlightOn")
	else
		return self:TPF_FlashlightIsOn()
	end
end

function TPF_LoadServerDefaults( ply )
	if GetConVarNumber( 'tpf_should_load_defaults' ) == 0 then return end
	if !TPF_READCONFIGFILE( 'data/tpf_configs/server_default.txt' ) then return end
	local data = TPF_TRANSATECONFIG( TPF_READCONFIGFILE( 'data/tpf_configs/server_default.txt' ) )
	ply:SetNWFloat( 'PlayerData_TPF_Shadows', tonumber( data.shadows ) )
	ply:SetNWFloat( 'PlayerData_TPF_Farz', tonumber( data.farz ) )
	ply:SetNWFloat( 'PlayerData_TPF_Fov', tonumber( data.fov ) )
	ply:SetNWFloat( 'PlayerData_TPF_Bright', tonumber( data.bright ) )
	ply:SetNWVector( 'PlayerData_TPF_Clr', Vector( tonumber( data.color.r ), tonumber( data.color.g ), tonumber( data.color.b ) ) )
	ply:SetNWString( 'PlayerData_TPF_Mat', tostring( data.mat ) )
	ply:SetNWString( 'PlayerData_TPF_AptypeString', tostring( data.aptype ) )
	
	ply:SendLua( "RunConsoleCommand( 'tpf_cl_shadows', '" .. data.shadows .. "' )" )
	ply:SendLua( "RunConsoleCommand( 'tpf_cl_farz', '" .. data.farz .. "' )" )
	ply:SendLua( "RunConsoleCommand( 'tpf_cl_fov', '" .. data.fov .. "' )" )
	ply:SendLua( "RunConsoleCommand( 'tpf_cl_bright', '" .. data.bright .. "' )" )
	ply:SendLua( "RunConsoleCommand( 'tpf_cl_material', '" .. data.mat .. "' )" )
	ply:SendLua( "RunConsoleCommand( 'tpf_cl_aptype', '" .. data.aptype .. "' )" )
	
	ply:SendLua( "RunConsoleCommand( 'tpf_cl_color_red', '" .. data.color.r .. "' )" )
	ply:SendLua( "RunConsoleCommand( 'tpf_cl_color_green', '" .. data.color.g .. "' )" )
	ply:SendLua( "RunConsoleCommand( 'tpf_cl_color_blue', '" .. data.color.b .. "' )" )
end

util.AddNetworkString( 'TPF_UpdateClientLight' )
util.AddNetworkString( 'TPF_UpdateAllClientsLight' )
util.AddNetworkString( 'TPF_UpdateServerLimits' )

net.Receive( 'TPF_UpdateClientLight', function( _, ply )
	local shad = net.ReadFloat()
	local farz = net.ReadFloat()
	local fov = net.ReadFloat()
	local bright = net.ReadFloat()
	local clr = net.ReadVector()
	local mat = net.ReadString()
	local aptype = net.ReadString()
	ply:SetNWFloat( 'PlayerData_TPF_Shadows', shad )
	ply:SetNWFloat( 'PlayerData_TPF_Farz', farz )
	ply:SetNWFloat( 'PlayerData_TPF_Fov', fov )
	ply:SetNWFloat( 'PlayerData_TPF_Bright', bright )
	ply:SetNWVector( 'PlayerData_TPF_Clr', clr )
	ply:SetNWString( 'PlayerData_TPF_Mat', mat )
	ply:SetNWString( 'PlayerData_TPF_AptypeString', aptype )
end )

net.Receive( 'TPF_UpdateAllClientsLight', function()
	local shad = net.ReadFloat()
	local farz = net.ReadFloat()
	local fov = net.ReadFloat()
	local bright = net.ReadFloat()
	local clr = net.ReadVector()
	local mat = net.ReadString()
	local aptype = net.ReadString()
	for i, v in pairs( player.GetAll() ) do
		v:SetNWFloat( 'PlayerData_TPF_Shadows', shad )
		v:SetNWFloat( 'PlayerData_TPF_Farz', farz )
		v:SetNWFloat( 'PlayerData_TPF_Fov', fov )
		v:SetNWFloat( 'PlayerData_TPF_Bright', bright )
		v:SetNWVector( 'PlayerData_TPF_Clr', clr )
		v:SetNWString( 'PlayerData_TPF_Mat', mat )
		v:SetNWString( 'PlayerData_TPF_AptypeString', aptype )
	end
end )

net.Receive( 'TPF_UpdateServerLimits', function()
	local mfarz = net.ReadFloat()
	local mfov = net.ReadFloat()
	local mbright = net.ReadFloat()
	RunConsoleCommand( 'tpf_sv_max_farz', mfarz )
	RunConsoleCommand( 'tpf_sv_max_fov', mfov )
	RunConsoleCommand( 'tpf_sv_max_bright', mbright )
end )

function TPF_CanUpdate()
	if TPF_ShouldUseTPF() then
		return true
	end
	return false
end

function TPF_UpdateLight( ply )
	if TPF_CanUpdate() and IsValid( pjs[ ply ] ) then
		if SERVER then
			pjs[ ply ]:SetPos( ply:EyePos() + ply:EyeAngles():Forward() * GetConVarNumber( 'tpf_sv_light_forward_offset' ) )
			pjs[ ply ]:SetAngles( ply:EyeAngles() )
		end
	end
	
	if ply:GetNWFloat( 'PlayerData_TPF_Bright' ) > GetConVarNumber( 'tpf_sv_max_bright' ) then
		ply:SetNWFloat( 'PlayerData_TPF_Bright', GetConVarNumber( 'tpf_sv_max_bright' ) ) --Never higher than server limits
	end
	
	if ply:GetNWFloat( 'PlayerData_TPF_Fov' ) > GetConVarNumber( 'tpf_sv_max_fov' ) then
		ply:SetNWFloat( 'PlayerData_TPF_Fov', GetConVarNumber( 'tpf_sv_max_fov' ) )
	end
	
	if ply:GetNWFloat( 'PlayerData_TPF_Farz' ) > GetConVarNumber( 'tpf_sv_max_farz' ) then
		ply:SetNWFloat( 'PlayerData_TPF_Farz', GetConVarNumber( 'tpf_sv_max_farz' ) )
	end
	
	if IsValid( pjs[ ply ] ) then			
		if ply:GetNWFloat( 'PlayerData_TPF_Bright' ) != pjs[ ply ].Bright or ply:GetNWVector( 'PlayerData_TPF_Clr' ).x != pjs[ ply ].R or ply:GetNWVector( 'PlayerData_TPF_Clr' ).y != pjs[ ply ].G or ply:GetNWVector( 'PlayerData_TPF_Clr' ).z != pjs[ ply ].B then
			pjs[ ply ].Bright = ply:GetNWFloat( 'PlayerData_TPF_Bright' ); pjs[ ply ].R = ply:GetNWVector( 'PlayerData_TPF_Clr' ).x; pjs[ ply ].G = ply:GetNWVector( 'PlayerData_TPF_Clr' ).y; pjs[ ply ].B = ply:GetNWVector( 'PlayerData_TPF_Clr' ).z;
			pjs[ ply ]:SetKeyValue( "lightcolor", Format( "%i %i %i %i", ply:GetNWVector( 'PlayerData_TPF_Clr' ).x, ply:GetNWVector( 'PlayerData_TPF_Clr' ).y, ply:GetNWVector( 'PlayerData_TPF_Clr' ).z, ply:GetNWFloat( 'PlayerData_TPF_Bright' ) ) );			
		end
		
		if ply:GetNWFloat( 'PlayerData_TPF_Fov' ) != pjs[ ply ].FOV then
			pjs[ ply ].FOV = ply:GetNWFloat( 'PlayerData_TPF_Fov' );
			pjs[ ply ]:SetKeyValue( "lightfov", ply:GetNWFloat( 'PlayerData_TPF_Fov' ) );
		end
		
		if ply:GetNWFloat( 'PlayerData_TPF_Farz' ) != pjs[ ply ].FARZ then
			pjs[ ply ].FARZ = ply:GetNWFloat( 'PlayerData_TPF_Farz' );
			pjs[ ply ]:SetKeyValue( "farz", ply:GetNWFloat( 'PlayerData_TPF_Farz' ) );
		end
		
		if ply:GetNWInt( 'PlayerData_TPF_Shadows' ) != pjs[ ply ].SHD then
			pjs[ ply ].SHD = ply:GetNWInt( 'PlayerData_TPF_Shadows' );
			pjs[ ply ]:SetKeyValue( "enableshadows", ply:GetNWInt( 'PlayerData_TPF_Shadows' ) );
		end
		
		if ply:GetNWString( 'PlayerData_TPF_Mat' ) != pjs[ ply ].Mat then
			pjs[ ply ].Mat = ply:GetNWString( 'PlayerData_TPF_Mat' );
			pjs[ ply ]:Input( "SpotlightTexture", NULL, NULL, ply:GetNWString( 'PlayerData_TPF_Mat' ) )
		end
	end
end

local TPF_UpdateEnabled = {}

function TPF_Update( ply )
	if TPF_UpdateEnabled[ply] then
		if (not ply:Alive()) and pjs[ ply ] then TPF_RemoveProjectedTexture( ply ) end
		if ply:Alive() then
			if TPF_ShouldUseTPF() then
				if ply:TPF_FlashlightIsOn() then
					ply:TPF_Flashlight( false )
					ply:SetNWBool("TPF_FlashlightOn", true)
				end
				
				ply:TPF_AllowFlashlight( false )
			else
				TPF_RemoveProjectedTexture( ply )
				ply:TPF_AllowFlashlight( true )
				
				if ply:GetNWBool("TPF_FlashlightOn") then
					ply:TPF_Flashlight( true )
					ply:SetNWBool("TPF_FlashlightOn", false)
				end
			end
		end
	end
	
	TPF_UpdateEnabled[ply] = (GetConVarNumber( 'tpf_enabled' ) != 0)
	
	TPF_UpdateLight(ply)
end

hook.Add( 'PlayerDisconnected', 'TPF_HookPlayerDisconnects', function( ply )
	if IsValid( pjs[ ply ] ) then
		SafeRemoveEntity( pjs[ ply ] )
		pjs[ ply ] = nil
	end
end )

hook.Add( 'PlayerSwitchFlashlight', 'TPF_SwitchFlashlightHook', TPF_SwitchFlashlightHook )

hook.Add( 'PlayerInitialSpawn', 'TPF_InitServerDefaults', TPF_LoadServerDefaults )

hook.Add( 'PlayerPostThink', 'TPF_Update', TPF_Update )
