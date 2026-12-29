# Waits until the CamS3 is in ROM download mode (boot message seen, or silence + SYNC reply).
param([Parameter(Mandatory)][string]$Port, [int]$Seconds = 900)
$sp = New-Object System.IO.Ports.SerialPort $Port, 115200, 'None', 8, 'One'
$sp.DtrEnable = $false; $sp.RtsEnable = $false; $sp.ReadTimeout = 200
$sp.Open()
$sync = [byte[]](@(0xC0, 0x00, 0x08, 0x24, 0x00, 0x00, 0x00, 0x00, 0x00, 0x07, 0x07, 0x12, 0x20) + (@(0x55) * 32) + @(0xC0))
$deadline = (Get-Date).AddSeconds($Seconds)
$lastData = Get-Date
$text = ''
$found = $false
while ((Get-Date) -lt $deadline -and -not $found) {
  $n = $sp.BytesToRead
  if ($n -gt 0) {
    $buf = New-Object byte[] $n
    [void]$sp.Read($buf, 0, $n)
    $lastData = Get-Date
    $text += [System.Text.Encoding]::ASCII.GetString($buf)
    if ($text.Length -gt 4000) { $text = $text.Substring($text.Length - 1000) }
    if ($text -match 'waiting for download') { $found = $true; Write-Host 'DOWNLOAD MODE: boot message seen' }
  } elseif (((Get-Date) - $lastData).TotalSeconds -gt 3) {
    $sp.DiscardInBuffer()
    $sp.Write($sync, 0, $sync.Length)
    Start-Sleep -Milliseconds 500
    $m = $sp.BytesToRead
    if ($m -ge 6) {
      $r = New-Object byte[] $m
      [void]$sp.Read($r, 0, $m)
      $hex = ($r | ForEach-Object { $_.ToString('X2') }) -join ' '
      if ($hex -match 'C0 01 08') { $found = $true; Write-Host 'DOWNLOAD MODE: SYNC answered' } else { $lastData = Get-Date }
    } else { $lastData = (Get-Date).AddSeconds(-1) }
  } else { Start-Sleep -Milliseconds 100 }
}
$sp.Close()
if (-not $found) { Write-Host 'TIMEOUT: download mode not detected' }
