Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot "..\public\placeholders"
New-Item -ItemType Directory -Force -Path $out | Out-Null

$colors = @(
  [System.Drawing.Color]::FromArgb(30,42,58),    # ink navy
  [System.Drawing.Color]::FromArgb(58,69,86),    # muted ink
  [System.Drawing.Color]::FromArgb(184,153,104), # gold
  [System.Drawing.Color]::FromArgb(232,226,214), # stone
  [System.Drawing.Color]::FromArgb(70,85,105)    # slate
)

$names = @(
  'hero.jpg','hero-process.jpg','hero-about.jpg','hero-contact.jpg','hero-work.jpg',
  'about.jpg','p1.jpg','p2.jpg','p3.jpg',
  'phase1.jpg','phase2.jpg','phase3.jpg'
)

$i = 0
foreach ($n in $names) {
  $bmp = New-Object System.Drawing.Bitmap 1600, 1000
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $c = $colors[$i % $colors.Count]
  $g.Clear($c)
  $path = Join-Path $out $n
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Jpeg)
  $g.Dispose()
  $bmp.Dispose()
  Write-Host "wrote $path"
  $i++
}
