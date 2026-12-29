# Reads COM port output for N seconds and prints it (text plus hex of non-printable bytes).
param([Parameter(Mandatory)][string]$Port, [int]$Seconds = 180, [int]$Baud = 115200)
$sp = New-Object System.IO.Ports.SerialPort $Port, $Baud, 'None', 8, 'One'
$sp.DtrEnable = $false
$sp.RtsEnable = $false
$sp.ReadTimeout = 200
$sp.Open()
Write-Host "Listening on $Port at $Baud for $Seconds s..."
$deadline = (Get-Date).AddSeconds($Seconds)
$total = 0
while ((Get-Date) -lt $deadline) {
  $n = $sp.BytesToRead
  if ($n -gt 0) {
    $buf = New-Object byte[] $n
    $r = $sp.Read($buf, 0, $n)
    $total += $r
    $sb = New-Object System.Text.StringBuilder
    for ($i = 0; $i -lt $r; $i++) {
      $b = $buf[$i]
      if (($b -ge 32 -and $b -lt 127) -or $b -eq 10 -or $b -eq 13) { [void]$sb.Append([char]$b) } else { [void]$sb.AppendFormat('<{0:X2}>', $b) }
    }
    [Console]::Write($sb.ToString())
  } else { Start-Sleep -Milliseconds 50 }
}
$sp.Close()
Write-Host "`n--- done, $total bytes received ---"
