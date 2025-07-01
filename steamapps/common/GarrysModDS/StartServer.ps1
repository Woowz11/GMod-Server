$process = Start-Process -FilePath "W:\Programs\Steam\steamapps\common\GarrysMod\GMod-Server\steamapps\common\GarrysModDS\srcds.exe" `
    -ArgumentList '-game garrysmod -console -insecure +maxplayers 32 +gamemode woowzserver +map gm_construct +sv_setsteamaccount A211DD220CBD7700835189E06EFA29AC +host_workshop_collection 3511288266' `
    -WindowStyle Normal -PassThru

Start-Sleep -Seconds 2

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32 {
    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool MoveWindow(IntPtr hWnd, int X, int Y, int nWidth, int nHeight, bool bRepaint);
    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
}
"@

$hwnd = (Get-Process -Id $process.Id).MainWindowHandle
[Win32]::ShowWindow($hwnd, 3) # SW_MAXIMIZE
[Win32]::MoveWindow($hwnd, 1920, 0, 1920, 1080, $true)