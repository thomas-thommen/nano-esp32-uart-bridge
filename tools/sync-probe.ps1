# Sends the ESP ROM bootloader SYNC command (SLIP framed) and dumps the reply in hex.
param([Parameter(Mandatory)][string]$Port, [int]$Tries = 3)
$sp = New-Object System.IO.Ports.SerialPort $Port, 115200, 'None', 8, 'One'
$sp.DtrEnable = $false; $sp.RtsEnable = $false; $sp.ReadTimeout = 200
$sp.Open()
$pkt = [byte[]](@(0xC0, 0x00, 0x08, 0x24, 0x00, 0x00, 0x00, 0x00, 0x00, 0x07, 0x07, 0x12, 0x20) + (@(0x55) * 32) + @(0xC0))
for ($t = 1; $t -le $Tries; $t++) {
  $sp.DiscardInBuffer()
  $sp.Write($pkt, 0, $pkt.Length)
  Start-Sleep -Milliseconds 600
  $n = $sp.BytesToRead
  $buf = New-Object byte[] $n
  if ($n -gt 0) { [void]$sp.Read($buf, 0, $n) }
  Write-Host ("try {0}: {1} bytes: {2}" -f $t, $n, (($buf | Select-Object -First 120 | ForEach-Object { $_.ToString('X2') }) -join ' '))
}
$sp.Close()
