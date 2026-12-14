
param(
    [string]$Source
)

$ErrorActionPreference = 'Stop'

# Generate destination automatically
$directory = [System.IO.Path]::GetDirectoryName($Source)
$name = [System.IO.Path]::GetFileNameWithoutExtension($Source)
$extension = [System.IO.Path]::GetExtension($Source)

$Destination = Join-Path $directory ($name + '_new' + $extension)

Write-Host ""
Write-Host "Source:      $Source"
Write-Host "Destination: $Destination"
Write-Host ""
Write-Host "Video Compression"
Write-Host ""

# Get video duration
$duration = [double](& ffprobe -v error -show_entries format=duration -of csv=p=0 "$Source")

if ($LASTEXITCODE -ne 0 -or $duration -le 0) {
    Write-Host "Error: Unable to read video duration."
    exit 1
}

$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

# Run FFmpeg and capture progress
& ffmpeg -y -i "$Source" -c:v libx264 -crf 28 -preset medium -c:a aac -b:a 128k -progress pipe:1 -nostats -loglevel error "$Destination" 2>$null |
ForEach-Object {

    if ($_ -match '^out_time_us=(\d+)') {

        $currentTime = [double]$matches[1] / 1000000

        $percent = [math]::Min(100, [math]::Floor(($currentTime / $duration) * 100))

        $filled = [math]::Floor($percent * 30 / 100)
        $empty = 30 - $filled

        $bar = ('#' * $filled) + ('.' * $empty)

        $elapsed = $stopwatch.Elapsed.ToString('hh\:mm\:ss')

        $display = "`r[$bar] $percent%  |  Elapsed: $elapsed"

        [Console]::Write($display)
    }
}

$exitCode = $LASTEXITCODE
$stopwatch.Stop()

Write-Host ""

if ($exitCode -eq 0 -and (Test-Path $Destination)) {

    Write-Host ""
    Write-Host "Compression completed successfully!" -ForegroundColor Green

    $size = (Get-Item $Destination).Length / 1MB

    Write-Host ("Output size: {0:N2} MB" -f $size)
}
else {
    Write-Host "FFmpeg compression failed!" -ForegroundColor Red
    exit 1
}
