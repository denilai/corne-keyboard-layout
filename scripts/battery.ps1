# Battery level of the Corne as Windows reports it (Bluetooth Battery Service).
#
#   powershell -NoProfile -File scripts/battery.ps1 [-Watch <seconds>]
#
# Same job as battery.sh on macOS / Linux. Windows reads the GATT Battery Service
# itself and keeps the level in a device property, so no extra tool is needed.
# No-dongle setup: the left half is the Bluetooth device ("Corne"), it sends its
# own level and proxies the right half's one. Windows shows only one level per
# device, which is the left half's own; if the right half's level is exposed as
# a second battery service, it is printed as well.
param([int]$Watch = 0)

$key = '{104EA319-6EE2-4701-BD47-8DDBF425BBE5} 2'
$connKey = '{83DA6326-97A6-4088-9453-A1923F573B29} 15'   # DEVPKEY_Device_IsConnected

function Get-CorneBattery {
    $devs = Get-PnpDevice -Class Bluetooth -PresentOnly -ErrorAction SilentlyContinue |
        Where-Object { $_.FriendlyName -eq 'Corne' -and $_.InstanceId -like 'BTHLE\DEV_*' }
    if (-not $devs) { return $null }
    foreach ($d in $devs) {
        $p = Get-PnpDeviceProperty -InstanceId $d.InstanceId -KeyName $key -ErrorAction SilentlyContinue
        $c = Get-PnpDeviceProperty -InstanceId $d.InstanceId -KeyName $connKey -ErrorAction SilentlyContinue
        [pscustomobject]@{ Name = $d.FriendlyName; Level = $p.Data; Connected = [bool]$c.Data; Id = $d.InstanceId }
    }
}

do {
    $stamp = Get-Date -Format 'HH:mm:ss'
    $r = @(Get-CorneBattery)
    if ($r.Count -eq 0) {
        Write-Output "$stamp Corne is not paired or not connected: asleep or off (a key press wakes it)"
    } else {
        foreach ($x in $r) {
            # Windows keeps the last level after the half disconnects: mark it as old
            $lvl = if ($null -eq $x.Level) { 'no level yet (reconnecting)' }
                   elseif ($x.Connected) { "$($x.Level)%" }
                   else { "$($x.Level)% (OLD: not connected, asleep or off; press a key and run again)" }
            Write-Output "$stamp left half : $lvl"
        }
    }
    if ($Watch -gt 0) { Start-Sleep -Seconds $Watch }
} while ($Watch -gt 0)
