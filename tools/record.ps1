# A single take from the game viewport. No screen capture or microphone.
[CmdletBinding()]
param(
    [string] $Console = 'E:\develop\Godot_v4.6.1\Godot_v4.6.1-stable_win64_console.exe',
    [string] $Blender = 'E:\software\Blender\blender.exe',
    [switch] $Spring,
    [switch] $Studio,
    [switch] $FirstDay,
    [switch] $Borrowed,
    [switch] $ReturnTrip,
    [switch] $Fourth,
    [switch] $Gate,
    [switch] $Seat,
    [switch] $Stable
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$godotPath = (Resolve-Path -LiteralPath $Console).Path
$blenderPath = (Resolve-Path -LiteralPath $Blender).Path
$project = Get-Content -LiteralPath (Join-Path $root 'project.godot') -Raw -Encoding UTF8
if ($project -notmatch '(?m)^config/version="(\d+\.\d+\.\d+)"') { throw 'Missing project version.' }
if (([int][bool]$Spring + [int][bool]$Studio + [int][bool]$Stable + [int][bool]$FirstDay + [int][bool]$Borrowed + [int][bool]$ReturnTrip + [int][bool]$Fourth + [int][bool]$Gate + [int][bool]$Seat) -gt 1) { throw 'Choose one recording.' }
$scene = if ($Seat) { 'Seat' } elseif ($Gate) { 'Gate' } elseif ($Fourth) { 'Fourth' } elseif ($ReturnTrip) { 'ReturnTrip' } elseif ($Borrowed) { 'Borrowed' } elseif ($FirstDay) { 'FirstDay' } elseif ($Stable) { 'Stable' } elseif ($Studio) { 'Studio' } elseif ($Spring) { 'Spring' } else { 'NorthLane' }
$length = if ($Studio -or $ReturnTrip -or $Fourth -or $Gate) { '15000' } else { '6500' }
$test = if ($Seat) { 'res://tests/seat_movie.gd' } elseif ($Gate) { 'res://tests/gate_movie.gd' } elseif ($Fourth) { 'res://tests/fourth_movie.gd' } elseif ($ReturnTrip) { 'res://tests/return_trip_movie.gd' } elseif ($Borrowed) { 'res://tests/borrowed_movie.gd' } elseif ($FirstDay) { 'res://tests/first_day_movie.gd' } elseif ($Stable) { 'res://tests/stable_movie.gd' } elseif ($Studio) { 'res://tests/studio_movie.gd' } elseif ($Spring) { 'res://tests/spring_movie.gd' } else { 'res://tests/home_movie.gd' }
$name = "AfterClass-v$($Matches[1])-$scene.mp4"
$work = '.test/record-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
$dir = Join-Path $root $work
[void](New-Item -ItemType Directory -Path $dir)
$log = Join-Path $dir 'game.log'
$encodeLog = Join-Path $dir 'encode.log'
$target = Join-Path $root "build\$name"
Write-Host "Logs and raw movie in $dir"
if ($Gate -or $Seat) {
    # Populate only the isolated story bookmarks for this checkout.
    $prep = Join-Path $dir 'porter.log'
    $argsForGame = @('--path','.','--headless','--fixed-fps','60','--quit-after','68500',
        '--log-file',"$work/porter.log",'--','--route','--porter','--seat-takes')
    $story = Start-Process -FilePath $godotPath -WorkingDirectory $root -WindowStyle Hidden -ArgumentList $argsForGame -Wait -PassThru
    if ($story.ExitCode -ne 0 -or !(Select-String -LiteralPath $prep -Pattern 'ROUTE_PASS choices=' -Quiet) -or
        !(Select-String -LiteralPath $prep -Pattern '^TWO_COPIES_PASS ' -Quiet) -or
        (Select-String -LiteralPath $prep -Pattern 'ERROR:|WARNING:|FAIL' -Quiet)) {
        throw "Could not reach graduation. See $prep"
    }
}
$opt = @('--path','.','--log-file',"$work/game.log",'--disable-vsync','--fixed-fps','30',
    '--write-movie',"$work/game.avi",'--quit-after',$length,'--script',$test,'--','--west')
$run = Start-Process -FilePath $godotPath -WorkingDirectory $root -WindowStyle Hidden -ArgumentList $opt -Wait -PassThru
if ($run.ExitCode -ne 0 -or !(Test-Path -LiteralPath $log) -or
    !(Select-String -LiteralPath $log -Pattern '^HOME_MOVIE_PASS ' -Quiet) -or
    ($Seat -and !(Select-String -LiteralPath $log -Pattern '^SEAT_MOVIE_PASS 3 visits' -Quiet)) -or
    ($Gate -and !(Select-String -LiteralPath $log -Pattern '^GATE_MOVIE_PASS ' -Quiet)) -or
    ($Fourth -and !(Select-String -LiteralPath $log -Pattern '^FOURTH_MOVIE_PASS 3 exposures' -Quiet)) -or
    ($ReturnTrip -and !(Select-String -LiteralPath $log -Pattern 'RETURN_MOVIE_PASS' -Quiet)) -or
    ($Borrowed -and !(Select-String -LiteralPath $log -Pattern 'BORROWED_MOVIE_PASS' -Quiet)) -or
    ($FirstDay -and !(Select-String -LiteralPath $log -Pattern 'FIRST_DAY_MOVIE_PASS' -Quiet)) -or
    ($Stable -and !(Select-String -LiteralPath $log -Pattern '^STABLE_MOVIE_PASS ' -Quiet)) -or
    ($Studio -and !(Select-String -LiteralPath $log -Pattern '^STUDIO_MOVIE_PASS mum whale' -Quiet)) -or
    ($Spring -and !(Select-String -LiteralPath $log -Pattern '^SPRING_MOVIE_PASS ' -Quiet)) -or
    (Select-String -LiteralPath $log -Pattern 'SCRIPT ERROR|ERROR:|WARNING:|FAIL' -Quiet)) {
    throw "Game playback failed. See $log"
}
Select-String -LiteralPath $log -Pattern '^HOME_MOVIE_PASS ' | ForEach-Object { Write-Host $_.Line }
$opt = @('--background','--factory-startup','--threads','4','--python-exit-code','1',
    '--python','tools/encode_movie.py','--',"$work/game.avi","$work/$name")
$run = Start-Process -FilePath $blenderPath -WorkingDirectory $root -WindowStyle Hidden -ArgumentList $opt -Wait -PassThru -RedirectStandardOutput $encodeLog -RedirectStandardError (Join-Path $dir 'encode-errors.log')
if ($run.ExitCode -ne 0 -or !(Select-String -LiteralPath $encodeLog -Pattern '^MOVIE_OK ' -Quiet)) {
    throw "Encoding failed. See $encodeLog"
}
Select-String -LiteralPath $encodeLog -Pattern '^(MOVIE_OK|STEREO) ' | ForEach-Object { Write-Host $_.Line }
[void](New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force)
Copy-Item -LiteralPath (Join-Path $dir $name) -Destination $target
Get-FileHash -LiteralPath $target -Algorithm SHA256 | Format-List Hash,Path
