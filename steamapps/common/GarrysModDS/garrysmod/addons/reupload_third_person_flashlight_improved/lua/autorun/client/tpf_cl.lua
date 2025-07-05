// ------------------------------------------------------------------- //
// -------------------- Third Person Flashlight ---------------------- //
// ------------------------------------------------------------------- //
// -------------------- By Wheatley ---------------------------------- //
// ------------------------------------------------------------------- //
// -------------------- Improved by BeltedRose85463 ------------------ //
// ------------------------------------------------------------------- //

local developer = false

CreateConVar( 'tpf_enabled', 				'1' )
CreateConVar( 'tpf_ap_enabled', 			'1' )
CreateConVar( 'tpf_should_load_defaults', 	'1' )

CreateConVar( 'tpf_sv_max_farz', 	'1000' )
CreateConVar( 'tpf_sv_max_fov', 	'90' )
CreateConVar( 'tpf_sv_max_bright', 	'2000' )
CreateConVar( 'tpf_sv_light_forward_offset', 	'15' )

CreateClientConVar( 'tpf_cl_farz', 				'750', true, false )
CreateClientConVar( 'tpf_cl_bright', 			'255', true, false )
CreateClientConVar( 'tpf_cl_fov', 				'60', true, false )
CreateClientConVar( 'tpf_cl_shadows', 			'1', true, false )
CreateClientConVar( 'tpf_cl_color_red', 		'255', true, false )
CreateClientConVar( 'tpf_cl_color_green', 		'255', true, false )
CreateClientConVar( 'tpf_cl_color_blue', 		'255', true, false )
CreateClientConVar( 'tpf_cl_material', 			'effects/flashlight001', true, false )
CreateClientConVar( 'tpf_cl_aptype', 			'nnn', true, false )

--Create the default filesystem

if !file.Find( 'tpf_configs/default.txt', 'DATA' )[1] then
	local str = '{"fov":60,"color":{"r":255,"b":255,"a":255,"g":255},"maxs_farz":"2000","farz":750,"mat":"effects/flashlight001","maxs_brig":"1000","maxs_fov":"90","shadows":1,"bright":255,"aptype":"nnn"}'
	file.CreateDir( 'tpf_configs' )
	file.Write( 'tpf_configs/default.txt', '!!!DO NOT MODIFY THIS FILE!!!\n' .. str )
	file.Write( 'tpf_configs/server_default.txt', '!!!DO NOT MODIFY THIS FILE!!!\n' .. str )
end

local function CalcView( ply, pos, angles, fov, znear, zfar )
	local flashlight = ply:GetNWEntity( 'TPF_Flashlight' )
	if flashlight:IsValid() then
		flashlight:SetPos( ply:EyePos() + ply:EyeAngles():Forward() * GetConVarNumber("tpf_sv_light_forward_offset") )
		flashlight:SetAngles( ply:EyeAngles() )
	end
end

local function TPF_LOADDEFAULT()
	net.Start( 'TPF_UpdateClientLight' )
		net.WriteFloat( 1 )
		net.WriteFloat( 750 )
		net.WriteFloat( 75 )
		net.WriteFloat( 255 )
		net.WriteVector( Vector( 255, 255, 255 ) )
		net.WriteString( 'effects/flashlight001' )
		net.WriteString( 'n' )
	net.SendToServer()
end

local function TPF_TRANSATECONFIG( str )
	if !str then return end
	str = string.Explode( '\n', str )
	if !str[2] then return end
	local tbl = util.JSONToTable( str[2] )
	return tbl
end

local function SendCurrentDataToServer()
	net.Start( 'TPF_UpdateClientLight' )
		net.WriteFloat( GetConVarNumber( 'tpf_cl_shadows' ) )
		net.WriteFloat( GetConVarNumber( 'tpf_cl_farz' ) )
		net.WriteFloat( GetConVarNumber( 'tpf_cl_fov' ) )
		net.WriteFloat( GetConVarNumber( 'tpf_cl_bright' ) )
		net.WriteVector( Vector( GetConVarNumber( 'tpf_cl_color_red' ), GetConVarNumber( 'tpf_cl_color_green' ), GetConVarNumber( 'tpf_cl_color_blue' ) ) )
		net.WriteString( GetConVar( 'tpf_cl_material' ):GetString() )
		net.WriteString( GetConVar( 'tpf_cl_aptype' ):GetString() )
	net.SendToServer()
end

local function SendCurrentDataToAllClients()
	net.Start( 'TPF_UpdateAllClientsLight' )
		net.WriteFloat( GetConVarNumber( 'tpf_cl_shadows' ) )
		net.WriteFloat( GetConVarNumber( 'tpf_cl_farz' ) )
		net.WriteFloat( GetConVarNumber( 'tpf_cl_fov' ) )
		net.WriteFloat( GetConVarNumber( 'tpf_cl_bright' ) )
		net.WriteVector( Vector( GetConVarNumber( 'tpf_cl_color_red' ), GetConVarNumber( 'tpf_cl_color_green' ), GetConVarNumber( 'tpf_cl_color_blue' ) ) )
		net.WriteString( GetConVar( 'tpf_cl_material' ):GetString() )
		net.WriteString( GetConVar( 'tpf_cl_aptype' ):GetString() )
	net.SendToServer()
end

timer.Create( 'tpf_client_update', 1, 0, function()
	--Update our data on the server
	SendCurrentDataToServer()
end )

local function TPF_APPLYCONFIGFILE( str )
	if !str then return end
	RunConsoleCommand( 'tpf_cl_shadows', str.shadows )
	RunConsoleCommand( 'tpf_cl_farz', str.farz )
	RunConsoleCommand( 'tpf_cl_fov', str.fov )
	RunConsoleCommand( 'tpf_cl_bright', str.bright )
	RunConsoleCommand( 'tpf_cl_color_red', str.color.r )
	RunConsoleCommand( 'tpf_cl_color_green', str.color.g )
	RunConsoleCommand( 'tpf_cl_color_blue', str.color.b )
	RunConsoleCommand( 'tpf_cl_material', str.mat )
	RunConsoleCommand( 'tpf_cl_aptype', str.aptype )
	RunConsoleCommand( 'tpf_sv_max_fov', str.maxs_fov )
	RunConsoleCommand( 'tpf_sv_max_farz', str.maxs_farz )
	RunConsoleCommand( 'tpf_sv_max_bright', str.maxs_brig )
	RunConsoleCommand( 'tpf_sv_light_forward_offset', str.light_forward_offset )
	timer.Simple( 0.01, function() SendCurrentDataToServer() end )
end

local function TPF_READCONFIGFILE( path )
	local str = file.Read( path, 'DATA' )
	return str
end

local function TPF_WRITECONFIGFILE( path )
	local data = {}
	data.color = Color( GetConVarNumber( 'tpf_cl_color_red' ), GetConVarNumber( 'tpf_cl_color_green' ), GetConVarNumber( 'tpf_cl_color_blue' ) )
	data.fov = GetConVarNumber( 'tpf_cl_fov' )
	data.farz = GetConVarNumber( 'tpf_cl_farz' )
	data.mat = GetConVar( 'tpf_cl_material' ):GetString()
	data.shadows = GetConVarNumber( 'tpf_cl_shadows' )
	data.bright = GetConVarNumber( 'tpf_cl_bright' )
	data.aptype = GetConVar( 'tpf_cl_aptype' ):GetString()
	data.maxs_fov = GetConVarNumber( 'tpf_sv_max_fov' )
	data.maxs_farz = GetConVarNumber( 'tpf_sv_max_farz' )
	data.maxs_brig = GetConVarNumber( 'tpf_sv_max_bright' )
	data.light_forward_offset = GetConVarNumber( 'tpf_sv_light_forward_offset' )
	file.Write( path, '!!!DO NOT MODIFY THIS FILE!!!\n' .. util.TableToJSON( data ) )
end

function OpenTPFSaveFileDialog()
	local size = { x = ScrW() / 3, y = ScrH() / 2 }

	local f = vgui.Create( 'DFrame' )
	f:SetPos( ( ScrW() / 2 ) - ( size.x / 2 ), ( ScrH() / 2 ) - ( size.y / 2 ) )
	f:SetSize( size.x, size.y )
	f:ShowCloseButton( true )
	f:SetTitle( 'Third Person Flashlight: Save config' )
	f:MakePopup()
	f:Show()
	f.Paint = function()
		surface.SetDrawColor( 25, 25, 25, 220 )
		surface.DrawRect( 0, 0, f:GetWide(), f:GetTall() )
		surface.DrawRect( 0, 0, f:GetWide(), 25 )
		
		surface.SetDrawColor( 0, 0, 0, 255 )
		surface.DrawLine( 0, 0, 0, f:GetTall() )
		surface.DrawLine( 0, f:GetTall() - 1, f:GetWide(), f:GetTall() - 1 )
		surface.DrawLine( f:GetWide() - 1, f:GetTall() - 1, f:GetWide() - 1, 0 )
	end
	
	local path = vgui.Create( 'DTextEntry', f )
	path:Dock( TOP )
	path:SetText( 'unnnamed' )
	
	local save = vgui.Create( 'DButton', f )
	save:SetText( 'Save' )
	save:Dock( TOP )
    save:SetColor( Color( 255, 255, 255, 255 ) )

	save.DoClick = function()
		TPF_WRITECONFIGFILE( 'tpf_configs/' .. path:GetValue() .. '.txt' )
		f:Close()
		chat.AddText( Color( 255, 191, 0 ), '[TPF]: ', color_white, 'Config has been saved.' )
	end
	
	save.Paint = function()
		surface.SetDrawColor( 5, 5, 5, 200 )
		surface.DrawRect( 0, 0, save:GetWide(), save:GetTall() )
		
		surface.SetDrawColor( 255, 255, 255, 200 )
		surface.DrawLine( 0, 0, save:GetWide(), 0 )
		surface.DrawLine( save:GetWide() - 1, 0, save:GetWide() - 1, save:GetTall() )
		surface.DrawLine( save:GetWide() - 1, save:GetTall() - 1, 0, save:GetTall() - 1 )
		surface.DrawLine( 0, save:GetTall() - 1, 0, 0 )
	end
end

function OpenTPFLoadFileDialog()
	local fl  = ''
	local size = { x = ScrW() / 4, y = ScrH() / 2 }

	local f = vgui.Create( 'DFrame' )
	f:SetPos( ( ScrW() / 2 ) - ( size.x / 2 ), ( ScrH() / 2 ) - ( size.y / 3 ) )
	f:SetSize( size.x, size.y )
	f:ShowCloseButton( true )
	f:SetTitle( 'Third Person Flashlight: Load config' )
	f:MakePopup()
	f:Show()
	f.Paint = function()
		surface.SetDrawColor( 25, 25, 25, 220 )
		surface.DrawRect( 0, 0, f:GetWide(), f:GetTall() )
		surface.DrawRect( 0, 0, f:GetWide(), 25 )
		
		surface.SetDrawColor( 0, 0, 0, 255 )
		surface.DrawLine( 0, 0, 0, f:GetTall() )
		surface.DrawLine( 0, f:GetTall() - 1, f:GetWide(), f:GetTall() - 1 )
		surface.DrawLine( f:GetWide() - 1, f:GetTall() - 1, f:GetWide() - 1, 0 )
	end
	
	local fb = vgui.Create( 'DFileBrowser', f )
	fb:SetName( "TPF Configs" )
	fb:SetPath( "DATA" )
	fb:SetBaseFolder( "tpf_configs" )
	fb:SetCurrentFolder( "tpf_configs" )
	fb:Dock( FILL )
	fb:SetFileTypes( "*.txt" )
	fb.OnSelect = function( _, v )
		fl = v
	end
	
	local refreshButton = vgui.Create( 'DButton', f )
	refreshButton:SetText( 'Refresh' )
	refreshButton:Dock( BOTTOM )
	
    refreshButton:SetColor( Color( 255, 255, 255, 255 ) )

	refreshButton.DoClick = function()
		f:Close()
		OpenTPFLoadFileDialog()
	end
	
	refreshButton.Paint = function()
		surface.SetDrawColor( 5, 5, 5, 200 )
		surface.DrawRect( 0, 0, refreshButton:GetWide(), refreshButton:GetTall() )
		
		surface.SetDrawColor( 255, 255, 255, 200 )
		surface.DrawLine( 0, 0, refreshButton:GetWide(), 0 )
		surface.DrawLine( refreshButton:GetWide() - 1, 0, refreshButton:GetWide() - 1, refreshButton:GetTall() )
		surface.DrawLine( refreshButton:GetWide() - 1, refreshButton:GetTall() - 1, 0, refreshButton:GetTall() - 1 )
		surface.DrawLine( 0, refreshButton:GetTall() - 1, 0, 0 )
	end
	
	local deleteButton = vgui.Create( 'DButton', f )
	deleteButton:SetText( 'Delete' )
	deleteButton:Dock( BOTTOM )
	
    deleteButton:SetColor( Color( 255, 255, 255, 255 ) )

	deleteButton.DoClick = function()
		file.Delete( fl )
	end
	
	deleteButton.Paint = function()
		surface.SetDrawColor( 5, 5, 5, 200 )
		surface.DrawRect( 0, 0, deleteButton:GetWide(), deleteButton:GetTall() )
		
		surface.SetDrawColor( 255, 255, 255, 200 )
		surface.DrawLine( 0, 0, deleteButton:GetWide(), 0 )
		surface.DrawLine( deleteButton:GetWide() - 1, 0, deleteButton:GetWide() - 1, deleteButton:GetTall() )
		surface.DrawLine( deleteButton:GetWide() - 1, deleteButton:GetTall() - 1, 0, deleteButton:GetTall() - 1 )
		surface.DrawLine( 0, deleteButton:GetTall() - 1, 0, 0 )
	end
	
	local loadButton = vgui.Create( 'DButton', f )
	loadButton:SetText( 'Load' )
	loadButton:Dock( BOTTOM )
	
    loadButton:SetColor( Color( 255, 255, 255, 255 ) )

	loadButton.DoClick = function()
		local str = TPF_READCONFIGFILE( fl )
		
		if str then
			local stringTable = TPF_TRANSATECONFIG( str )
			
			if stringTable then
				TPF_APPLYCONFIGFILE( stringTable )
				SendCurrentDataToServer()
				f:Close()
			end
		end
	end
	
	loadButton.Paint = function()
		surface.SetDrawColor( 5, 5, 5, 200 )
		surface.DrawRect( 0, 0, loadButton:GetWide(), loadButton:GetTall() )
		
		surface.SetDrawColor( 255, 255, 255, 200 )
		surface.DrawLine( 0, 0, loadButton:GetWide(), 0 )
		surface.DrawLine( loadButton:GetWide() - 1, 0, loadButton:GetWide() - 1, loadButton:GetTall() )
		surface.DrawLine( loadButton:GetWide() - 1, loadButton:GetTall() - 1, 0, loadButton:GetTall() - 1 )
		surface.DrawLine( 0, loadButton:GetTall() - 1, 0, 0 )
	end
end

local function InRange( corner, pos )
    if corner[1] < pos[1] && corner[2] < pos[2] && corner[3] > pos[1] && corner[4] > pos[2] then
        return true
    end
    return false
end

local function OpenTPFColorMixer( clr )
	local size = { x = ScrW() / 4, y = ScrH() / 3 }
	local pclr = LocalPlayer():GetNWVector( 'PlayerData_TPF_Clr' )
	RunConsoleCommand( 'tpf_cl_color_red', tostring( pclr[1] ) )
	RunConsoleCommand( 'tpf_cl_color_green', tostring( pclr[2] ) )
	RunConsoleCommand( 'tpf_cl_color_blue', tostring( pclr[3] ) )
	local f = vgui.Create( 'DFrame' )
	f:SetPos( ( ScrW() / 2 ) - ( size.x / 2 ), ( ScrH() / 2 ) - ( size.y / 2 ) )
	f:SetSize( size.x, size.y )
	f:ShowCloseButton( true )
	f:SetTitle( 'Third Person Flashlight: Color mixer' )
	f:MakePopup()
	f:Show()
	f.Paint = function()
		surface.SetDrawColor( 25, 25, 25, 220 )
		surface.DrawRect( 0, 0, f:GetWide(), f:GetTall() )
		surface.DrawRect( 0, 0, f:GetWide(), 25 )
		
		surface.DrawRect( 0, f:GetTall() - 25, f:GetWide(), 25 )
		
		surface.SetDrawColor( 0, 0, 0, 255 )
		surface.DrawLine( 0, 0, 0, f:GetTall() )
		surface.DrawLine( 0, f:GetTall() - 1, f:GetWide(), f:GetTall() - 1 )
		surface.DrawLine( f:GetWide() - 1, f:GetTall() - 1, f:GetWide() - 1, 0 )
		
		surface.DrawLine( 0, f:GetTall() - 25, f:GetWide(), f:GetTall() - 25 )
		surface.DrawLine( f:GetWide() / 2, f:GetTall() - 25, f:GetWide() / 2, f:GetTall() )
		
		surface.SetFont( 'Default' )
		surface.SetTextColor( 255, 255, 255, 255 )
		surface.SetTextPos( ( f:GetWide() / 2 ) / 2 - surface.GetTextSize( 'Select this' ) / 2, f:GetTall() - 20 )
		surface.DrawText( 'Select this' )
		
		surface.SetTextPos( ( f:GetWide() / 2 ) + ( ( f:GetWide() / 2 ) / 2 ) - surface.GetTextSize( 'Discard' ) / 2, f:GetTall() - 20 )
		surface.DrawText( 'Discard' )
	end

	local clr_mix_panel = vgui.Create( "DColorMixer", f )
	clr_mix_panel:SetPos( 2, 27 )
	clr_mix_panel:SetColor( clr )
	clr_mix_panel:SetSize( f:GetWide() - 4, f:GetTall() - 55 )
	clr_mix_panel:SetPalette( true )
	clr_mix_panel:SetAlphaBar( false )
	clr_mix_panel:SetWangs( true )

	f.Think = function()
		local mx, my = gui.MousePos();
		local fx, fy = ( ScrW() / 2 ) - ( size.x / 2 ), ( ScrH() / 2 ) - ( size.y / 2 )
		
		if InRange( { fx, fy + ( f:GetTall() - 25 ), fx + ( f:GetWide() / 2 ), fy + f:GetTall() }, { mx, my } ) and input.IsMouseDown( MOUSE_LEFT ) then
			local clr = clr_mix_panel:GetColor()
			RunConsoleCommand( 'tpf_cl_color_red',    clr.r )
			RunConsoleCommand( 'tpf_cl_color_green',  clr.g )
			RunConsoleCommand( 'tpf_cl_color_blue',   clr.b )
			f:Close()
		end
		
		if InRange( { fx + ( f:GetWide() / 2 ), fy + ( f:GetTall() - 25 ), fx + ( f:GetWide() ), fy + f:GetTall() }, { mx, my } ) and input.IsMouseDown( MOUSE_LEFT ) then
			f:Close()
		end
	end
end

local function OpenTPFSettings()
	local size = { x = ScrW() * 0.75, y = ScrH() * 0.75}
	local f = vgui.Create( 'DFrame' )
	f:SetPos( ( ScrW() / 2 ) - ( size.x / 2 ), ( ScrH() / 2 ) - ( size.y / 2 ) )
	f:SetSize( size.x, size.y )
	f:ShowCloseButton( true )
	f:SetTitle( 'Third Person Flashlight: Control panel' )
	f:MakePopup()
	f:Show()
	f.helptext = ''
	f.Paint = function()
		surface.SetDrawColor( 25, 25, 25, 220 )
		surface.DrawRect( 0, 0, f:GetWide(), f:GetTall() )
		surface.DrawRect( 0, 0, f:GetWide(), 25 )
		
		surface.DrawRect( 0, f:GetTall() - 25, f:GetWide(), 25 )
		
		surface.SetDrawColor( 0, 0, 0, 255 )
		surface.DrawLine( 0, 0, 0, f:GetTall() )
		surface.DrawLine( 0, f:GetTall() - 1, f:GetWide(), f:GetTall() - 1 )
		surface.DrawLine( f:GetWide() - 1, f:GetTall() - 1, f:GetWide() - 1, 0 )
		
		surface.DrawLine( 0, f:GetTall() - 25, f:GetWide(), f:GetTall() - 25 )
		surface.DrawLine( f:GetWide() - 35, f:GetTall() - 25, f:GetWide() - 35, f:GetTall() )
		
		surface.SetFont( 'Default' )
		surface.SetTextColor( 255, 255, 255, 255 )
		surface.SetTextPos( 5, f:GetTall() - 20 )
		surface.DrawText( f.helptext )
		
		surface.SetTextPos( f:GetWide() - 26, f:GetTall() - 20 )
		surface.DrawText( 'WP' )
		
		surface.SetTextColor( 255, 255, 255, 150 )
		surface.SetTextPos( 5, f:GetTall() - 40 )
		surface.DrawText( 'Third Person Flashlight. Credits: Wheatley, BeltedRose85463, Addme' )
	end

	local enabled = vgui.Create( 'DCheckBoxLabel', f )
	enabled:SetPos( 5, 30 )
	enabled:SetText( 'Enable TPF system?' )
	enabled:SizeToContents()
	enabled:SetConVar( 'tpf_enabled' )

	local brig = vgui.Create( 'DNumSlider', f )
	brig:SetPos( 5, 50 )
	brig:SetSize( 250, 25 )
	brig:SetText( 'Brightness' )
	brig:SetMin( 0 )
	brig:SetMax( 1000 )
	brig:SetDecimals( 0 )
	brig:SetConVar( 'tpf_cl_bright' )
	brig.Paint = function()
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawRect( brig:GetWide() / 2.5, 5, brig:GetWide() / 1.9, 16 )
	end
	brig.OnValueChanged = function()
		SendCurrentDataToServer()
	end

	local farz = vgui.Create( 'DNumSlider', f )
	farz:SetPos( 5, 70 )
	farz:SetSize( 250, 25 )
	farz:SetText( 'Range limit' )
	farz:SetMin( 12 )
	farz:SetMax( 2000 )
	farz:SetDecimals( 0 )
	farz:SetConVar( 'tpf_cl_farz' )
	farz.Paint = function()
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawRect( farz:GetWide() / 2.5, 5, farz:GetWide() / 1.9, 16 )
	end
	farz.OnValueChanged = function()
		SendCurrentDataToServer()
	end

	local fwdOffset = vgui.Create( 'DNumSlider', f )
	fwdOffset:SetPos( 5, 90 )
	fwdOffset:SetSize( 250, 25 )
	fwdOffset:SetText( 'Forward Offset' )
	fwdOffset:SetMin( 0 )
	fwdOffset:SetMax( 30 )
	fwdOffset:SetDecimals( 0 )
	fwdOffset:SetConVar( 'tpf_sv_light_forward_offset' )
	fwdOffset.Paint = function()
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawRect( fwdOffset:GetWide() / 2.5, 5, fwdOffset:GetWide() / 1.9, 16 )
	end
	fwdOffset.OnValueChanged = function()
		SendCurrentDataToServer()
	end

	local fov = vgui.Create( 'DNumSlider', f )
	fov:SetPos( 5, 110 )
	fov:SetSize( 250, 25 )
	fov:SetText( 'FOV' )
	fov:SetMin( 10 )
	fov:SetMax( 130 )
	fov:SetDecimals( 0 )
	fov:SetConVar( 'tpf_cl_fov' )
	fov.Paint = function()
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawRect( fov:GetWide() / 2.5, 5, fov:GetWide() / 1.9, 16 )
	end
	fov.OnValueChanged = function()
		SendCurrentDataToServer()
	end

	local cutex = vgui.Create( "DTextEntry", f )
	cutex:SetPos( 5, 135 )
	cutex:SetSize( 232, 20 )
	cutex:SetText( GetConVar( 'tpf_cl_material' ):GetString() )
	cutex.OnChange = function()
		RunConsoleCommand( 'tpf_cl_material', cutex:GetValue() )
		SendCurrentDataToServer()
	end

	local shd = vgui.Create( 'DCheckBoxLabel', f )
	shd:SetPos( 5, 165 )
	shd:SetText( 'Enable shadows' )
	shd:SizeToContents()
	shd:SetConVar( 'tpf_cl_shadows' )
	shd.OnChange = function()
		SendCurrentDataToServer()
	end

	local clrred = vgui.Create( 'DNumSlider', f )
	clrred:SetPos( 5, 185 )
	clrred:SetSize( 250, 25 )
	clrred:SetText( 'Color - red' )
	clrred:SetMin( 0 )
	clrred:SetMax( 255 )
	clrred:SetDecimals( 0 )
	clrred:SetConVar( 'tpf_cl_color_red' )
	clrred.Paint = function()
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawRect( clrred:GetWide() / 2.5, 5, clrred:GetWide() / 1.9, 16 )
	end
	clrred.OnValueChanged = function()
		SendCurrentDataToServer()
	end

	local clrgre = vgui.Create( 'DNumSlider', f )
	clrgre:SetPos( 5, 205 )
	clrgre:SetSize( 250, 25 )
	clrgre:SetText( 'Color - green' )
	clrgre:SetMin( 0 )
	clrgre:SetMax( 255 )
	clrgre:SetDecimals( 0 )
	clrgre:SetConVar( 'tpf_cl_color_green' )
	clrgre.Paint = function()
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawRect( clrgre:GetWide() / 2.5, 5, clrgre:GetWide() / 1.9, 16 )
	end
	clrgre.OnValueChanged = function()
		SendCurrentDataToServer()
	end

	local clrblu = vgui.Create( 'DNumSlider', f )
	clrblu:SetPos( 5, 225 )
	clrblu:SetSize( 250, 25 )
	clrblu:SetText( 'Color - blue' )
	clrblu:SetMin( 0 )
	clrblu:SetMax( 255 )
	clrblu:SetDecimals( 0 )
	clrblu:SetConVar( 'tpf_cl_color_blue' )
	clrblu.Paint = function()
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawRect( clrblu:GetWide() / 2.5, 5, clrblu:GetWide() / 1.9, 16 )
	end
	clrblu.OnValueChanged = function()
		SendCurrentDataToServer()
	end

	local clrexm = vgui.Create( 'DPanel', f )
	clrexm:SetPos( 5, 250 )
	clrexm:SetSize( 99, 25 )
	clrexm.Paint = function()
		surface.SetDrawColor( GetConVarNumber( 'tpf_cl_color_red' ), GetConVarNumber( 'tpf_cl_color_green' ), GetConVarNumber( 'tpf_cl_color_blue' ), 255 )
		surface.DrawRect( 0, 0, clrexm:GetWide(), clrexm:GetTall() )
	end

	local paintcan = Material( 'icon16/paintcan.png' )
	local colorwheel = Material( 'icon16/color_wheel.png' )

	local pclrfwp = vgui.Create( 'DButton', f )
	pclrfwp:SetPos( 115, 165 )
	pclrfwp:SetSize( 20, 20 )
	pclrfwp:SetText( '' )
	pclrfwp.Paint = function()
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( paintcan )
		surface.DrawTexturedRect( 0, 0, pclrfwp:GetWide(), pclrfwp:GetTall() )
	end
	pclrfwp.DoClick = function()
		local info = LocalPlayer():GetInfo( 'cl_weaponcolor' )
		local clr = string.Explode( ' ', info )
		RunConsoleCommand( 'tpf_cl_color_red',    clr[1] * 255 )
		RunConsoleCommand( 'tpf_cl_color_green',  clr[2] * 255 )
		RunConsoleCommand( 'tpf_cl_color_blue',   clr[3] * 255 )
		SendCurrentDataToServer()
	end

	local pclr = vgui.Create( 'DButton', f )
	pclr:SetPos( 145, 165 )
	pclr:SetSize( 20, 20 )
	pclr:SetText( '' )
	pclr.Paint = function()
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( colorwheel )
		surface.DrawTexturedRect( 0, 0, pclr:GetWide(), pclr:GetTall() )
	end
	pclr.DoClick = function()
		OpenTPFColorMixer( Color( GetConVarNumber( 'tpf_cl_color_red' ), GetConVarNumber( 'tpf_cl_color_green' ), GetConVarNumber( 'tpf_cl_color_blue' ) ) )
		SendCurrentDataToServer()
	end

	if developer then
		local icons = vgui.Create( "DIconBrowser", f )
		icons:SetPos( 270, 30 )
		icons:SetSize( 200, 150 ) 
	end

	//icon16/color_wheel.png
	//icon16/paintcan.png
	
	local loadbtn = vgui.Create( 'DButton', f )
	loadbtn:SetText( 'Load config' )
	loadbtn:SetPos( f:GetWide() - 105, 60 )
	loadbtn:SetSize( 99, 25 )
    loadbtn:SetColor( Color( 255, 255, 255, 255 ) )

	loadbtn.DoClick = function()
		f:Close()
		OpenTPFLoadFileDialog()
	end
	
	loadbtn.Paint = function()
		surface.SetDrawColor( 5, 5, 5, 200 )
		surface.DrawRect( 0, 0, loadbtn:GetWide(), loadbtn:GetTall() )
		
		surface.SetDrawColor( 255, 255, 255, 200 )
		surface.DrawLine( 0, 0, loadbtn:GetWide(), 0 )
		surface.DrawLine( loadbtn:GetWide() - 1, 0, loadbtn:GetWide() - 1, loadbtn:GetTall() )
		surface.DrawLine( loadbtn:GetWide() - 1, loadbtn:GetTall() - 1, 0, loadbtn:GetTall() - 1 )
		surface.DrawLine( 0, loadbtn:GetTall() - 1, 0, 0 )
	end

	local savebtn = vgui.Create( 'DButton', f )
	savebtn:SetText( 'Save config' )
	savebtn:SetPos( f:GetWide() - 105, 30 )
	savebtn:SetSize( 99, 25 )
	savebtn:SetColor( Color( 255, 255, 255, 255 ) )

	savebtn.DoClick = function()
		f:Close()
		OpenTPFSaveFileDialog()
	end

	savebtn.Paint = function()
		surface.SetDrawColor( 5, 5, 5, 200 )
		surface.DrawRect( 0, 0, savebtn:GetWide(), savebtn:GetTall() )
		
		surface.SetDrawColor( 255, 255, 255, 200 )
		surface.DrawLine( 0, 0, savebtn:GetWide(), 0 )
		surface.DrawLine( savebtn:GetWide() - 1, 0, savebtn:GetWide() - 1, savebtn:GetTall() )
		surface.DrawLine( savebtn:GetWide() - 1, savebtn:GetTall() - 1, 0, savebtn:GetTall() - 1 )
		surface.DrawLine( 0, savebtn:GetTall() - 1, 0, 0 )
	end
	
	local sendbtn = vgui.Create( 'DButton', f )
	sendbtn:SetText( 'Send to clients' )
	sendbtn:SetPos( f:GetWide() - 105, 90 )
	sendbtn:SetSize( 99, 25 )
	sendbtn:SetDisabled( true )
	sendbtn:SetColor( Color( 150, 150, 150, 255 ) )

	sendbtn.DoClick = function()
		f:Close()
		SendCurrentDataToAllClients()
	end

	sendbtn.Paint = function()
		surface.SetDrawColor( 5, 5, 5, 200 )
		surface.DrawRect( 0, 0, sendbtn:GetWide(), sendbtn:GetTall() )
		
		surface.SetDrawColor( 255, 255, 255, 200 )
		surface.DrawLine( 0, 0, sendbtn:GetWide(), 0 )
		surface.DrawLine( sendbtn:GetWide() - 1, 0, sendbtn:GetWide() - 1, sendbtn:GetTall() )
		surface.DrawLine( sendbtn:GetWide() - 1, sendbtn:GetTall() - 1, 0, sendbtn:GetTall() - 1 )
		surface.DrawLine( 0, sendbtn:GetTall() - 1, 0, 0 )
	end

	local aptypetex = vgui.Create( "DTextEntry", f )
	aptypetex:SetPos( 5, 271 )
	aptypetex:SetSize( 232, 20 )
	aptypetex:SetText( GetConVar( 'tpf_cl_aptype' ):GetString() )
	aptypetex.OnChange = function()
		RunConsoleCommand( 'tpf_cl_aptype', aptypetex:GetValue() )
		SendCurrentDataToServer()
	end
	
	local aptype_show = vgui.Create( 'DButton', f )
	aptype_show:SetPos( 5, 292 )
	aptype_show:SetSize( 115, 20 )
	aptype_show:SetText( 'Show' )
	aptype_show:SetColor( Color( 255, 255, 255 ) )
	aptype_show.Paint = function()
		surface.SetDrawColor( 0, 0, 0, 200 )
		surface.DrawRect( 0, 0, aptype_show:GetWide(), aptype_show:GetTall() )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( 0, 0, aptype_show:GetWide(), aptype_show:GetTall() )
	end
	aptype_show.DoClick = function()
		RunConsoleCommand( 'tpf_cl_aptype', GetConVar( 'tpf_cl_aptype' ):GetString() .. 'S' )
		timer.Simple( 0.5, function() aptypetex:SetText( GetConVar( 'tpf_cl_aptype' ):GetString() ) end )
		SendCurrentDataToServer()
	end
	local aptype_hide = vgui.Create( 'DButton', f )
	aptype_hide:SetPos( 121, 292 )
	aptype_hide:SetSize( 115, 20 )
	aptype_hide:SetText( 'Hide' )
	aptype_hide:SetColor( Color( 255, 255, 255 ) )
	aptype_hide.Paint = function()
		surface.SetDrawColor( 0, 0, 0, 200 )
		surface.DrawRect( 0, 0, aptype_hide:GetWide(), aptype_hide:GetTall() )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( 0, 0, aptype_hide:GetWide(), aptype_hide:GetTall() )
	end
	aptype_hide.DoClick = function()
		RunConsoleCommand( 'tpf_cl_aptype', GetConVar( 'tpf_cl_aptype' ):GetString() .. 'H' )
		timer.Simple( 0.5, function() aptypetex:SetText( GetConVar( 'tpf_cl_aptype' ):GetString() ) end )
		SendCurrentDataToServer()
	end
	local aptype_fade_out = vgui.Create( 'DButton', f )
	aptype_fade_out:SetPos( 5, 313 )
	aptype_fade_out:SetSize( 115, 20 )
	aptype_fade_out:SetText( 'Multiple' )
	aptype_fade_out:SetColor( Color( 255, 255, 255 ) )
	aptype_fade_out.Paint = function()
		surface.SetDrawColor( 0, 0, 0, 200 )
		surface.DrawRect( 0, 0, aptype_fade_out:GetWide(), aptype_fade_out:GetTall() )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( 0, 0, aptype_fade_out:GetWide(), aptype_fade_out:GetTall() )
	end
	aptype_fade_out.DoClick = function()
		RunConsoleCommand( 'tpf_cl_aptype', GetConVar( 'tpf_cl_aptype' ):GetString() .. 'G' )
		timer.Simple( 0.5, function() aptypetex:SetText( GetConVar( 'tpf_cl_aptype' ):GetString() ) end )
		SendCurrentDataToServer()
	end
	local aptype_fade_in = vgui.Create( 'DButton', f )
	aptype_fade_in:SetPos( 121, 313 )
	aptype_fade_in:SetSize( 115, 20 )
	aptype_fade_in:SetText( 'Divide' )
	aptype_fade_in:SetColor( Color( 255, 255, 255 ) )
	aptype_fade_in.Paint = function()
		surface.SetDrawColor( 0, 0, 0, 200 )
		surface.DrawRect( 0, 0, aptype_fade_in:GetWide(), aptype_fade_in:GetTall() )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( 0, 0, aptype_fade_in:GetWide(), aptype_fade_in:GetTall() )
	end
	aptype_fade_in.DoClick = function()
		RunConsoleCommand( 'tpf_cl_aptype', GetConVar( 'tpf_cl_aptype' ):GetString() .. 'F' )
		timer.Simple( 0.5, function() aptypetex:SetText( GetConVar( 'tpf_cl_aptype' ):GetString() ) end )
		SendCurrentDataToServer()
	end
	local aptype_idle = vgui.Create( 'DButton', f )
	aptype_idle:SetPos( 5, 334 )
	aptype_idle:SetSize( 115, 20 )
	aptype_idle:SetText( 'Idle' )
	aptype_idle:SetColor( Color( 255, 255, 255 ) )
	aptype_idle.Paint = function()
		surface.SetDrawColor( 0, 0, 0, 200 )
		surface.DrawRect( 0, 0, aptype_idle:GetWide(), aptype_idle:GetTall() )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( 0, 0, aptype_idle:GetWide(), aptype_idle:GetTall() )
	end
	aptype_idle.DoClick = function()
		RunConsoleCommand( 'tpf_cl_aptype', GetConVar( 'tpf_cl_aptype' ):GetString() .. 'n' )
		timer.Simple( 0.5, function() aptypetex:SetText( GetConVar( 'tpf_cl_aptype' ):GetString() ) end )
		SendCurrentDataToServer()
	end
	local aptype_normal = vgui.Create( 'DButton', f )
	aptype_normal:SetPos( 121, 334 )
	aptype_normal:SetSize( 115, 20 )
	aptype_normal:SetText( 'Normalize' )
	aptype_normal:SetColor( Color( 255, 255, 255 ) )
	aptype_normal.Paint = function()
		surface.SetDrawColor( 0, 0, 0, 200 )
		surface.DrawRect( 0, 0, aptype_normal:GetWide(), aptype_normal:GetTall() )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( 0, 0, aptype_normal:GetWide(), aptype_normal:GetTall() )
	end
	aptype_normal.DoClick = function()
		RunConsoleCommand( 'tpf_cl_aptype', GetConVar( 'tpf_cl_aptype' ):GetString() .. 'N' )
		timer.Simple( 0.5, function() aptypetex:SetText( GetConVar( 'tpf_cl_aptype' ):GetString() ) end )
		SendCurrentDataToServer()
	end
	local aptype_rdnclr = vgui.Create( 'DButton', f )
	aptype_rdnclr:SetPos( 5, 355 )
	aptype_rdnclr:SetSize( 115, 20 )
	aptype_rdnclr:SetText( 'Randomize color' )
	aptype_rdnclr:SetColor( Color( 255, 255, 255 ) )
	aptype_rdnclr.Paint = function()
		surface.SetDrawColor( 0, 0, 0, 200 )
		surface.DrawRect( 0, 0, aptype_rdnclr:GetWide(), aptype_rdnclr:GetTall() )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( 0, 0, aptype_rdnclr:GetWide(), aptype_rdnclr:GetTall() )
	end
	aptype_rdnclr.DoClick = function()
		RunConsoleCommand( 'tpf_cl_aptype', GetConVar( 'tpf_cl_aptype' ):GetString() .. 'R' )
		timer.Simple( 0.5, function() aptypetex:SetText( GetConVar( 'tpf_cl_aptype' ):GetString() ) end )
		SendCurrentDataToServer()
	end
	
	local maxfarz
	local maxfov
	local maxbright
	local loadsvdef
	local enableap
	
	if (LocalPlayer():IsAdmin() or LocalPlayer():IsUserGroup("admin")) then
		sendbtn:SetDisabled( false )
		sendbtn:SetColor( Color( 255, 255, 255, 255 ) )
		
		local maxfarz = vgui.Create( 'DNumSlider', f )
		maxfarz:SetPos( f:GetWide() - 237, 115 )
		maxfarz:SetSize( 250, 25 )
		maxfarz:SetText( 'FarZ limit' )
		maxfarz:SetMin( 0 )
		maxfarz:SetMax( 2000 )
		maxfarz:SetDecimals( 0 )
		maxfarz:SetConVar( 'tpf_sv_max_farz' )
		maxfarz.Paint = function()
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.DrawRect( maxfarz:GetWide() / 2.5, 5, maxfarz:GetWide() / 1.9, 16 )
		end
		
		local maxfov = vgui.Create( 'DNumSlider', f )
		maxfov:SetPos( f:GetWide() - 237, 135 )
		maxfov:SetSize( 250, 25 )
		maxfov:SetText( 'FOV limit' )
		maxfov:SetMin( 0 )
		maxfov:SetMax( 90 )
		maxfov:SetDecimals( 0 )
		maxfov:SetConVar( 'tpf_sv_max_fov' )
		maxfov.Paint = function()
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.DrawRect( maxfov:GetWide() / 2.5, 5, maxfov:GetWide() / 1.9, 16 )
		end
		
		local maxbright = vgui.Create( 'DNumSlider', f )
		maxbright:SetPos( f:GetWide() - 237, 155 )
		maxbright:SetSize( 250, 25 )
		maxbright:SetText( 'Brightness limit' )
		maxbright:SetMin( 0 )
		maxbright:SetMax( 1000 )
		maxbright:SetDecimals( 0 )
		maxbright:SetConVar( 'tpf_sv_max_bright' )
		maxbright.Paint = function()
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.DrawRect( maxbright:GetWide() / 2.5, 5, maxbright:GetWide() / 1.9, 16 )
		end
		
		local loadsvdef = vgui.Create( 'DCheckBoxLabel', f )
		loadsvdef:SetText( 'Load server defaults' )
		loadsvdef:SizeToContents()
		loadsvdef:SetPos( f:GetWide() / 2, 180 )
		loadsvdef:SetConVar( 'tpf_should_load_defaults' )
		
		local enableap = vgui.Create( 'DCheckBoxLabel', f )
		enableap:SetText( 'Enable appearance types' )
		enableap:SizeToContents()
		enableap:SetPos( f:GetWide() / 2, 200 )
		enableap:SetConVar( 'tpf_ap_enabled' )
	end
	
	f.Think = function()
		if !f:IsActive() then return end
		local mx, my = gui.MousePos();
		local fx, fy = f:GetPos()
		local px, py = 0, 0
		
		if input.IsMouseDown( MOUSE_MIDDLE ) and developer then
			print( icons:GetSelectedIcon() )
		end
		
		px, py = enabled:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + enabled:GetWide(), fy + py + enabled:GetTall() }, { mx, my } ) then
			f.helptext = 'Should the TPF system be enabled on server?'
			return
		end
		
		px, py = brig:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + brig:GetWide(), fy + py + brig:GetTall() }, { mx, my } ) then
			f.helptext = 'Brightness of the flashlight'
			return
		end
		
		px, py = farz:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + farz:GetWide(), fy + py + farz:GetTall() }, { mx, my } ) then
			f.helptext = 'Objects beyond this distance will not receive the projection. Default is 750.'
			return
		end
		
		px, py = fwdOffset:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + fwdOffset:GetWide(), fy + py + fwdOffset:GetTall() }, { mx, my } ) then
			f.helptext = 'How far each flashlight is from each player\'s view.'
			return
		end
		
		px, py = fov:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + fov:GetWide(), fy + py + fov:GetTall() }, { mx, my } ) then
			f.helptext = 'The field of view angle at which the texture is projected.'
			return
		end
		
		px, py = cutex:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + cutex:GetWide(), fy + py + cutex:GetTall() }, { mx, my } ) then
			f.helptext = 'Custom texture or material which should be used as flashlight.'
			return
		end
			
		px, py = shd:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + shd:GetWide(), fy + py + shd:GetTall() }, { mx, my } ) then
			f.helptext = 'Should draw shadows? Saves some CPU cycles.'
			return
		end
		
		px, py = clrred:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + clrred:GetWide(), fy + py + clrred:GetTall() }, { mx, my } ) then
			f.helptext = 'Red component of the color of the flashlight.'
			return
		end
		
		px, py = clrgre:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + clrgre:GetWide(), fy + py + clrgre:GetTall() }, { mx, my } ) then
			f.helptext = 'Green component of the color of the flashlight.'
			return
		end
		
		px, py = clrblu:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + clrblu:GetWide(), fy + py + clrblu:GetTall() }, { mx, my } ) then
			f.helptext = 'Blue component of the color of the flashlight.'
			return
		end
		
		px, py = pclrfwp:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + pclrfwp:GetWide(), fy + py + pclrfwp:GetTall() }, { mx, my } ) then
			f.helptext = 'Pick color from player\'s weapon color.'
			return
		end
		
		px, py = aptypetex:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + aptypetex:GetWide(), fy + py + aptypetex:GetTall() }, { mx, my } ) then
			f.helptext = 'Custom \'appearance type code\' of the flashlight.'
			return
		end
		
		px, py = aptype_show:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + 116, fy + py + 63 }, { mx, my } ) then
			f.helptext = 'List of appearance types.'
			return
		end
		
		if (maxfarz and maxfov and maxbright and loadsvdef and enableap) then
			if InRange( { fx + ( f:GetWide() / 2 ), fy + 115, fx + f:GetWide(), fy + 180 }, { mx, my } ) then
				f.helptext = 'Server limits.'
				return
			end
			
			px, py = loadsvdef:GetPos()
			
			if InRange( { fx + px, fy + py, fx + px + loadsvdef:GetWide(), fy + py + loadsvdef:GetTall() }, { mx, my } ) then
				f.helptext = 'Load default config for every client from \'server_default.txt\' file?'
				return
			end
			
			px, py = enableap:GetPos()
			
			if InRange( { fx + px, fy + py, fx + px + enableap:GetWide(), fy + py + enableap:GetTall() }, { mx, my } ) then
				f.helptext = 'Enable appearance types.'
				return
			end
			
			px, py = clrexm:GetPos()
			
			if InRange( { fx + px, fy + py, fx + px + clrexm:GetWide(), fy + py + clrexm:GetTall() }, { mx, my } ) then
				f.helptext = 'Output color.'
				return
			end
			
			px, py = savebtn:GetPos()
			
			if InRange( { fx + px, fy + py, fx + px + savebtn:GetWide(), fy + py + savebtn:GetTall() }, { mx, my } ) then
				f.helptext = 'Save current config to file.'
				return
			end

			px, py = loadbtn:GetPos()
			
			if InRange( { fx + px, fy + py, fx + px + loadbtn:GetWide(), fy + py + loadbtn:GetTall() }, { mx, my } ) then
				f.helptext = 'Load configuration from file.'
				return
			end
		end
		
		px, py = sendbtn:GetPos()
		
		if InRange( { fx + px, fy + py, fx + px + sendbtn:GetWide(), fy + py + sendbtn:GetTall() }, { mx, my } ) then
			f.helptext = 'Send this configuration to all clients. Admin only.'
			return
		end
		
		if InRange( { fx + ( f:GetWide() - 35 ), fy + ( f:GetTall() - 25 ), fx + f:GetWide(), fy + f:GetTall() }, { mx, my } ) then
			if input.IsMouseDown( MOUSE_LEFT ) then
				gui.OpenURL( 'http://steamcommunity.com/sharedfiles/filedetails/?id=925309004' )
			end
			f.helptext = 'Open Workshop page'
			return
		end
		
		f.helptext = ''
	end
end

local PLAYER_META = FindMetaTable("Player")

PLAYER_META.TPF_FlashlightIsOn = PLAYER_META.FlashlightIsOn
PLAYER_META.FlashlightIsOn = function(self)
	if (GetConVarNumber( 'tpf_enabled' ) != 0) then
		return self:GetNWBool("TPF_FlashlightOn")
	else
		return self:TPF_FlashlightIsOn()
	end
end

local function Build_ToolPanel( panel )
	local button_openmenu = panel:AddControl("Button", {
		Label = "Open options",
	})
	
	button_openmenu.DoClick = function()
		OpenTPFSettings();
	end
end

local function Build_ToolMenu()
	spawnmenu.AddToolMenuOption( 'Options', 'Player', 'Flashlight', 'Flashlight Settings', "", "", Build_ToolPanel, {} )
end

if TPF_READCONFIGFILE( 'data/tpf_configs/default.txt' ) != nil and GetConVarNumber( 'tpf_should_load_defaults' ) == 0 then
	TPF_APPLYCONFIGFILE( TPF_TRANSATECONFIG( TPF_READCONFIGFILE( 'data/tpf_configs/default.txt' ) ) ) --Apply default.txt confing if it exists.
elseif TPF_READCONFIGFILE( 'data/tpf_configs/default.txt' ) == nil and GetConVarNumber( 'tpf_should_load_defaults' ) == 0 then
	TPF_LOADDEFAULT() --No default.txt file? Load all defaults
end

hook.Add( "CalcView", "TPF_CalcView", CalcView )
hook.Add( "PopulateToolMenu", "TPF_AddMenuItem", Build_ToolMenu )

concommand.Add( 'tpf_open_menu', OpenTPFSettings )
