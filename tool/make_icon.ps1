# Genera windows\runner\resources\app_icon.ico con la identidad de NovaHub.
# Uso: powershell -ExecutionPolicy Bypass -File tool\make_icon.ps1

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$outPath = Join-Path $PSScriptRoot '..\windows\runner\resources\app_icon.ico'
$sizes = @(16, 24, 32, 48, 64, 128, 256)

function Get-RoundedPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = $r * 2
  $path.AddArc($x, $y, $d, $d, 180, 90)
  $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $path.CloseFigure()
  return $path
}

function New-IconPng([int]$size) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.Clear([System.Drawing.Color]::Transparent)

  $s = $size / 1024.0

  # Fondo redondeado.
  $bg = Get-RoundedPath (28 * $s) (28 * $s) (968 * $s) (968 * $s) (210 * $s)
  $bgBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#282C34'))
  $g.FillPath($bgBrush, $bg)

  # Borde sutil.
  $borderPen = New-Object System.Drawing.Pen ([System.Drawing.ColorTranslator]::FromHtml('#181A1F')), (26 * $s)
  $g.DrawPath($borderPen, $bg)

  # Flecha de descarga.
  $arrowBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#7FA3CC'))
  $shaft = New-Object System.Drawing.RectangleF (452 * $s), (190 * $s), (120 * $s), (420 * $s)
  $g.FillRectangle($arrowBrush, $shaft)
  $head = @(
    (New-Object System.Drawing.PointF (320 * $s), (540 * $s)),
    (New-Object System.Drawing.PointF (704 * $s), (540 * $s)),
    (New-Object System.Drawing.PointF (512 * $s), (800 * $s))
  )
  $g.FillPolygon($arrowBrush, $head)

  # Bandeja.
  $trayPen = New-Object System.Drawing.Pen ([System.Drawing.ColorTranslator]::FromHtml('#7FA3CC')), (74 * $s)
  $trayPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $trayPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  $g.DrawLine($trayPen, (320 * $s), (872 * $s), (704 * $s), (872 * $s))

  $ms = New-Object System.IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  $bytes = $ms.ToArray()

  $g.Dispose()
  $bmp.Dispose()
  $bgBrush.Dispose()
  $borderPen.Dispose()
  $arrowBrush.Dispose()
  $trayPen.Dispose()
  $bg.Dispose()
  $ms.Dispose()

  return ,$bytes
}

$images = @()
foreach ($size in $sizes) { $images += ,(New-IconPng $size) }

$fs = [System.IO.File]::Create($outPath)
$bw = New-Object System.IO.BinaryWriter $fs
$bw.Write([UInt16]0)          # reserved
$bw.Write([UInt16]1)          # type: icon
$bw.Write([UInt16]$sizes.Count)

$offset = 6 + (16 * $sizes.Count)
for ($i = 0; $i -lt $sizes.Count; $i++) {
  $size = $sizes[$i]
  $data = $images[$i]
  $dim = 0
  if ($size -lt 256) { $dim = $size }
  $bw.Write([Byte]$dim)       # width (0 = 256)
  $bw.Write([Byte]$dim)       # height
  $bw.Write([Byte]0)          # palette
  $bw.Write([Byte]0)          # reserved
  $bw.Write([UInt16]1)        # planes
  $bw.Write([UInt16]32)       # bpp
  $bw.Write([UInt32]$data.Length)
  $bw.Write([UInt32]$offset)
  $offset += $data.Length
}

foreach ($data in $images) { $bw.Write($data) }
$bw.Flush()
$bw.Close()
$fs.Close()

Write-Host "Icono generado: $outPath"
