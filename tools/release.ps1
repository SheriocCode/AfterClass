# Windows PowerShell 5.1 / PowerShell 7. Run from any working directory.
[CmdletBinding()]
param(
    [string] $Console = 'E:\develop\Godot_v4.6.1\Godot_v4.6.1-stable_win64_console.exe',
    [string] $Runtime = '',
    [switch] $NoZip,
    [switch] $Captures,
    [switch] $ReviewOnly,
    [switch] $ReadThroughOnly,
    [switch] $UpdateDocs,
    [switch] $CheckDocs,
    [string[]] $Views = @()
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$consolePath = (Resolve-Path -LiteralPath $Console).Path
if ($UpdateDocs -and $CheckDocs) { throw "Choose UpdateDocs or CheckDocs." }
if ($Views.Count) {
    if ($Captures -or $UpdateDocs -or $CheckDocs -or $ReadThroughOnly) { throw "Use -Views alone to review individual scenes." }
    $ReviewOnly = $true
}
if ($ReviewOnly -or $ReadThroughOnly -or $UpdateDocs -or $CheckDocs) { $NoZip = $true }
if ($UpdateDocs -or $CheckDocs -or $ReadThroughOnly) { $Runtime = $Console }
if (!$Runtime) { $Runtime = $consolePath -replace '_console\.exe$', '.exe' }
$runtimePath = (Resolve-Path -LiteralPath $Runtime).Path
if (!$UpdateDocs -and !$CheckDocs -and !$ReadThroughOnly -and $runtimePath -eq $consolePath) { throw 'Specify the windowed Godot runtime using -Runtime.' }
$project = Get-Content -LiteralPath (Join-Path $root 'project.godot') -Raw -Encoding UTF8
if ($project -notmatch '(?m)^config/version="(\d+\.\d+\.\d+)"') { throw 'Missing project version.' }
$version = $Matches[1]
$name = "AfterClass-v$version"
$folder = Join-Path $root "build\$name"
$archive = Join-Path $root "$name-Windows.zip"
$exe = Join-Path $folder 'AfterClass.exe'
if (!$NoZip -and (Test-Path -LiteralPath $archive)) { throw "Already exists: $archive. Use -NoZip to test or move the archive first." }
$run = Join-Path $root ('.test\release-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
[void](New-Item -ItemType Directory -Path $run)
$manual = [string]([char]0x8bd5) + [char]0x73a9 + [char]0x8bf4 + [char]0x660e + '.txt'
$files = @('AfterClass.exe','AfterClass.pck','Godot-LICENSE.txt','LXGWWenKai-OFL.txt','SmileySans-OFL.txt',$manual)
function Test-ReleaseFolder {
    if (Test-Path -LiteralPath $folder) {
        foreach ($item in Get-ChildItem -LiteralPath $folder -Force) {
            if ($item.PSIsContainer -or $item.Name -cnotin $files -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                throw "Unexpected file in release folder: $($item.FullName)"
            }
        }
    }
}
function Invoke-GodotCheck {
    param([string]$Label, [string[]]$Options, [string[]]$Required, [switch]$Source)
    $log = Join-Path $run "$Label.log"
    $base = $run
    $binary = $exe
    $arguments = @('--log-file',('"' + $log + '"'))
    if ($Source) {
        $binary = $consolePath
        $base = $root
        $arguments += @('--path','.')
    }
    $arguments += $Options
    Write-Host "-> $Label"
    $process = Start-Process -FilePath $binary -WorkingDirectory $base -WindowStyle Hidden -ArgumentList $arguments -PassThru -Wait
    if (!(Test-Path -LiteralPath $log)) { throw "No output from $Label, exit $($process.ExitCode)" }
    $data = Get-Content -LiteralPath $log -Raw -Encoding UTF8
    if (!$data -or $process.ExitCode -ne 0 -or $data -match '(?i)ERROR|WARNING|_FAIL|SCRIPT ERROR|Assertion failed') {
        Get-Content -LiteralPath $log -Encoding UTF8 -Tail 25
        throw "Failed $Label, see $log"
    }
    if ($data -notmatch 'Godot Engine v4\.6\.1\.stable') { throw "Expected Godot 4.6.1 in $log" }
    foreach ($item in $Required) {
        if ($data -notmatch $item) { throw "Missing $item in $log" }
    }
    $data -split '\r?\n' | Where-Object { $_ -match 'CONTINUITY_PASS|PACKED |ROUTE_PASS |RESUME_PASS|CHAPTER_PASS|SEAT_PASS|PAGES_PASS|TIMETABLE_OK|ASSETS_OK|STATION_RETURN_PASS|ROUTE_BOOK_PASS|WEST_ALL_OK|REPO_OK|SCENARIO_PASS|READ_THROUGH_OK|_RESTORED' }
}
Write-Host "$name   logs: $run"
$head = @('--headless','--fixed-fps','60','--quit-after')
$docs = @('--','--photos')
if (!$UpdateDocs) { $docs += '--verify' }
Invoke-GodotCheck 'two-doors' ($head + @('120','--script','res://tests/two_doors.gd')) @('TWO_DOORS_PASS states=821 moves=3284') -Source
Invoke-GodotCheck 'lay-table' ($head + @('120','--script','res://tests/noon_rules.gd')) @('TABLE_RULES_PASS layouts=360 swaps=8640 needs=16 spare=8 stitch=201') -Source
Invoke-GodotCheck 'rail-lines' ($head + @('100','--script','res://tests/rail_lines.gd')) @('RAIL_LINES_PASS 6480 strokes, 9 postcards') -Source
Invoke-GodotCheck 'contract' ($head + @('70','--script','res://tests/scenario.gd')) @('SCENARIO_PASS') -Source
Invoke-GodotCheck 'chapters' ($head + @('320','--script','res://tools/story_index.gd') + $docs) @('TIMETABLE_OK','STORY_COUNTS') -Source
$stats = Get-Content -LiteralPath (Join-Path $run 'chapters.log') -Encoding UTF8 | Where-Object { $_ -match '^STORY_COUNTS ' }
$stats = ConvertFrom-Json -InputObject ($stats -replace '^STORY_COUNTS ','')
$restoreCheck = @("RESUME_PASS $($stats.pages)\b","CHAPTER_PASS $($stats.chapters)\b")
Invoke-GodotCheck 'assets' ($head + @('320','--script','res://tools/asset_index.gd') + $docs) @('ASSETS_OK') -Source
Invoke-GodotCheck 'paths' ($head + @('70','--script','res://tools/check_links.gd')) @('REPO_OK') -Source
if ($UpdateDocs -or $CheckDocs) { return }
function Invoke-StoryRoutes {
    param([switch] $FromSource)
    $required = @('XIAOMAN_RIG_OK','FATHER_RIG_OK','DORM_306_OK','BOOKSTALL_OK','COMPUTER_ROUTE_PASS','CAT_ROUTE_OK','SAME_BRIDGE_PASS','NORTH_ROUTE_PASS','YARD_ROUTE_PASS','FAIR_WALK_PASS','TOWN_WALK_PASS','FIELD_WALK_PASS','PEACH_ROUTE_PASS','BATCH_ROUTE_PASS','GATE_PORTRAIT_PASS','ROUTE_PASS choices=\d+')
    $story = $head + @('68500','--','--route','--read-through')
    Invoke-GodotCheck 'first' $story ($required + @('truth=true heard=true','MAY_ROUTE_PASS carry','WATCH_ROUTE_PASS -15','MAY_RETURN_PASS stay')) -Source:$FromSource
    Invoke-GodotCheck 'second' ($story + '--second') ($required + @('truth=false heard=false','MAY_ROUTE_PASS nap','WATCH_ROUTE_PASS no pin','MAY_RETURN_PASS send')) -Source:$FromSource
    Invoke-GodotCheck 'first-back' ($story + '--reverse-tape') ($required + @('truth=true heard=false','MAY_ROUTE_PASS teach','WATCH_ROUTE_PASS 0','MAY_RETURN_PASS stay','UMBRELLA_ROUTE_PASS meet','COACH_ROUTE_PASS meet','SEAT_PASS door 48','NOTE_PASS 2 opened=0')) -Source:$FromSource
    Invoke-GodotCheck 'second-back' ($story + @('--second','--reverse-tape')) ($required + @('truth=false heard=true','MAY_ROUTE_PASS post','WATCH_ROUTE_PASS 15','MAY_RETURN_PASS pass','UMBRELLA_ROUTE_PASS mail','COACH_ROUTE_PASS mail','SEAT_PASS row 49','NOTE_PASS 2 opened=2')) -Source:$FromSource
    Invoke-GodotCheck 'porter' ($story + '--porter') ($required + @('CREEK_ROUTE_PASS cloth send call','WAIT_ROUTE_PASS hear','TWO_COPIES_PASS','truth=true heard=true','MAY_ROUTE_PASS carry')) -Source:$FromSource
    Invoke-GodotCheck 'porter-second' ($story + @('--second','--porter')) ($required + @('CREEK_ROUTE_PASS food keep wait','WAIT_ROUTE_PASS hush','truth=false heard=false','MAY_ROUTE_PASS nap')) -Source:$FromSource
    $family = $head + @('67500','--script','res://tests/river_story.gd','--','--west','--read-through')
    Invoke-GodotCheck 'river-give' $family @('RIVER_STORY_PASS false','ORCHARD_WALK_PASS sis both 7','FIRST_BATCH_PASS mum nibble edge','CREEK_ROUTE_PASS cloth send call','FAIR_WALK_PASS','FIELD_WALK_PASS') -Source
    Invoke-GodotCheck 'river-wait' ($family + '--second') @('RIVER_STORY_PASS true','ORCHARD_WALK_PASS ours red 1','FIRST_BATCH_PASS name keep middle','CREEK_ROUTE_PASS food keep wait','FAIR_WALK_PASS','FIELD_WALK_PASS') -Source
    $side = $head + @('8000','--script','res://tests/side_answers.gd','--','--west')
    Invoke-GodotCheck 'side-1' $side @('SIDE_READ_PASS 1 ') -Source
    Invoke-GodotCheck 'side-2' ($side + '--second') @('SIDE_READ_PASS 2 ') -Source
    $job = Split-Path -Path $run -Leaf
    Invoke-GodotCheck 'read-through' ($head + @('200','--script','res://tools/readthrough.gd','--', $job,'--sides')) @('SIDE_CHECK_OK','READ_THROUGH_OK') -Source
}
if ($ReadThroughOnly) {
    Invoke-StoryRoutes -FromSource
    return
}
Test-ReleaseFolder
Invoke-GodotCheck 'paper-cuts' @('--headless','--script','res://tests/patterns.gd') @('EIGHTHS_PASS 262144') -Source
if ($Captures -or $ReviewOnly) {
    $camera = @('--disable-vsync','--fixed-fps','60','--quit-after')
    if (!$Views.Count) {
        Invoke-GodotCheck 'other-meeting' ($head + @('68500','--','--route','--porter','--seat-takes')) @('WAIT_ROUTE_PASS hear','WINDOW_STOP lastglass','ROUTE_PASS') -Source
        Invoke-GodotCheck 'window-seat' ($camera + @('5200','--script','res://tests/seat_movie.gd','--','--west','--photos')) @('SEAT_MOVIE_PASS 3 visits') -Source
        Invoke-GodotCheck 'gate-steps' ($camera + @('6200','--script','res://tests/gate_movie.gd','--','--west','--photos')) @('GATE_MOVIE_PASS') -Source
        # The photo walk sees Xiaoman off. Populate the other July bookmark on
        # this checkout as well, before reloading the captured class photo.
        Invoke-GodotCheck 'other-july' ($head + @('68500','--','--route','--second','--reverse-tape')) @('COACH_ROUTE_PASS mail','ROUTE_PASS') -Source
        Invoke-GodotCheck 'walk' ($camera + @('25000','--','--shots')) @('YARD_ANSWER_OK 2','YARD_CAMERA rewind receipt rewind','PRINT_OK 583200','CHAPTER lastglass / lastglass','STORY_OK reopen meet') -Source
        Invoke-GodotCheck 'restore-photos' ($head + @('34000','--','--check-saves')) (@('MESSAGE_RESTORED 529200','PRINT_RESTORED 583200') + $restoreCheck) -Source
    }
    $checks = [ordered]@{
        printshop='PRINTSHOP_OK'
        first_look='FIRST_LOOK_PASS 5'
        invitations="INVITATIONS_PASS $($stats.invites) notes, $($stats.spots) spots"
        arrive='ARRIVAL_PASS 2'
        threads="THREADS_PASS $($stats.people)\b"
        county='COUNTY_PASS'
        walk_form='CARBON_WAY_PASS'
        lab_survey='LAB_PICS_PASS'
        computer_class='COMPUTER_PASS'
        clock_street='CLOCK_PASS'
        umbrella='UMBRELLA_PASS'
        lamps='GLASS_PASS'
        cat='CAT_PASS'
        first_coach='FIRST_COACH_PASS'
        town='LONGSTREET_PASS 15 points'
        flour='FLOUR_PASS 14 places'
        parcels='PARCEL_PASS false'
        noodles='MILL_PASS false two hold 11 spots'
        porter_views='PORTER_VIEWS_PASS'
        half_views='HALF_VIEWS_PASS'
        high_bank='BANK_PASS apricot'
        apricots='APRICOT_PASS false'
        stones='PITS_PASS false'
        cup='CUP_PASS false'
        sill='SILL_PASS false'
        folds='FOLDS_PASS false'
        messages='WORDS_PASS '
        spring='SPRING_PASS '
        landing_visit='LANDING_VISIT_PASS 7'
        seven_prints='SEVEN_PRINTS_PASS 7'
        peach_views='PEACH_VIEWS_PASS'
        slices='PEACH_PASS false apron'
        waves='JAR_LIGHT_PASS false 7 7'
        studio_views='STUDIO_VIEWS_PASS'
        contact_sheet='PRINTS_PASS door 3'
        oven_views='OVEN_VIEWS_PASS'
        baking='BAKING_PASS false'
        dawn_views='DAWN_VIEWS_PASS'
        early='EARLY_PASS false homebus mum'
        loft='LOFT_PASS false'
        creek_views='CREEK_VIEWS_PASS'
        creek='CREEK_PASS false dorm'
        waiting='WAIT_PASS false 17 places'
        embers='EMBER_PASS false'
        third_pot='TABLE_PASS false hide note 12 spots'
        tailboard='TAILBOARD_PASS pair'
        flags='PENNANTS_PASS brick mask 7'
        petals='PETALS_PASS 7 places'
        hilltop='HILLTOP_PASS 12 places'
        fair='FAIR_PASS 16 places, even sis 3'
        fair_views='FAIR_VIEWS_PASS'
        garden='GARDEN_PASS 10 places'
        stable='STABLE_PASS'
        five='FIVE_PASS'
        blue='BLUE_ROOM_PASS 11 items, sister and white'
        sundown='SUNDOWN_PASS 10 places'
        july_watch='JULY_WATCH_PASS 14 objects'
        title_exit='TITLE_EXIT_PASS'
        byway='BYWAY_PASS true'
        two_covers='COVERS_PASS'
        primary='PRIMARY_PASS'
        album='RIVER_ALBUM_PASS 8 leaves'
        snowcheck='SNOW_PASS 21 places'
        ticket_book='TICKET_BOOK_PASS'
        noon='NOON_PASS'
        market='MARKET_SURVEY_OK'
        personal='MAP_CLIP_PASS'
        map_ink='MAP_INK_PASS'
        comfort='COMFORT_PASS'
        stations='STATION_RETURN_PASS'
        receiver='RADIO_PASS'
        corrections='JOURNAL_PASS'
        soundstage='SOUNDSTAGE_PASS'
        window_ride='WINDOW_RACE_PASS'
        sunspot='SWALLOWS_PASS'
        seatwork='SEATING_PASS 48'
        face_down='TURN_PASS 7 5'
        stubs='CONTACT_NAV_PASS 5 dorm'
        updraft='UPDRAFT_PASS 4 water'
        stand='SPORTS_VIEWS_OK'
        eve='EVE_PASS'
        river='SUMMER_PASS 25 points 5 clips'
        village_views='VILLAGE_VIEWS_OK'
        pavilion='PARK_PASS'
        morning='PROOF_PASS'
        trays='SOUP_OK'
        staff='SLIP_OK'
        film='SATURDAY_PHOTOS_OK'
        duet='PIANO_PASS 13'
        slate='WET_SLATE_PASS 4'
        landing='EYELET_PASS'
        evening='EVENING_OK'
        visiting='CHAIR_PASS'
        dorm='DORM_PASS'
        resale='RESALE_PASS'
        same_room='ROOM_REPRISE_PASS'
        first_letter='FIRST_LETTER_PASS'
        ink_names='INK_NAMES_PASS'
        desk_stamp='DESK_PRESS_PASS'
        two_rows='TWO_ROWS_PASS'
        afterimage='LAST_PHOTO_PASS'
        keepsakes='STILL_LIFE_PASS'
        notes='FIELD_PASS'
        pocket="POCKET_PASS $($stats.items) $($stats.actions)\b"
        nearby="NEAR_PASS $($stats.walkable) phases / $($stats.actions) uses"
        west_walk='WEST_ALL_OK'
        rain='WEST_CAMERA_OK'
        bench='BENCH_OK after'
    }
    foreach ($nameToCheck in $Views) {
        if (!$checks.Contains($nameToCheck)) { throw "Unknown scene check: $nameToCheck" }
    }
    $failedViews = @()
    foreach ($check in $checks.GetEnumerator()) {
        $label = $check.Key
        if ($Views.Count -and $label -notin $Views) { continue }
        $limits = @{ contact_sheet='9400'; loft='10400'; creek='9800'; parcels='9100' }
        $ticks = if ($limits.ContainsKey($label)) { $limits[$label] } else { '7500' }
        $opt = $camera + @($ticks,'--script',"res://tests/$label.gd",'--','--photos')
        if ($label -in @('byway','tailboard')) { $opt += '--second' }
        try {
            Invoke-GodotCheck "view-$label" $opt @($check.Value) -Source
            # The notebook and the route home depend on when a picture was taken.
            $evening = @{ waves='LAMP_PAGE_PASS'; slices='LAMP_FROM_HOME_PASS'; contact_sheet='PRINTS_PASS glass 3' }
            if ($evening.ContainsKey($label)) {
                Invoke-GodotCheck "view-$label-other" ($opt + '--second') @($evening[$label]) -Source
            }
        } catch {
            $failedViews += $label
            Write-Host $_.Exception.Message
        }
    }
    if ($failedViews.Count) { throw ("Failed scenes: " + ($failedViews -join ', ') + ". See " + $run) }
    if ($Views.Count) {
        Write-Host ("VIEW_SUBSET_OK " + ($Views -join ', '))
        return
    }
    Invoke-GodotCheck 'meter' @('--disable-vsync','--max-fps','90','--quit-after','6100','--script','res://tests/continuity.gd','--','--sound-check') @('CONTINUITY_PASS','SILENT_EXIT two decks') -Source
    Write-Host "REVIEW_OK $($checks.Count) scenes, full walk, saves and images in .test"
    if ($ReviewOnly) { return }
}
Invoke-GodotCheck 'pack' ($head + @('25','--script','res://tools/pack_demo.gd')) @("PACKED \d+ files for $([regex]::Escape($version))") -Source
Copy-Item -LiteralPath $runtimePath -Destination $exe
Test-ReleaseFolder
foreach ($file in $files) {
    if ((Get-Item -LiteralPath (Join-Path $folder $file)).Length -le 0) { throw "Empty $file" }
}
# The working directory for these launches contains neither assets nor project.godot.
# The six full routes intentionally share only the QA prefix. Restore before other tests.
Invoke-StoryRoutes
Invoke-GodotCheck 'restore' ($head + @('34000','--','--check-saves')) $restoreCheck
Invoke-GodotCheck 'map' ($head + @('8500','--script','res://tests/stations.gd','--','--west')) @("ROUTE_BOOK_PASS $($stats.stops)\b",'STATION_RETURN_PASS')
Invoke-GodotCheck 'paper' ($head + @('5000','--script','res://tests/pages.gd','--','--west')) @('PAGES_PASS')
Invoke-GodotCheck 'county' ($head + @('2800','--script','res://tests/county.gd','--','--west')) @('COUNTY_PASS') -Source
Invoke-GodotCheck 'coach-rules' ($head + @('50','--script','res://tests/station_rules.gd')) @('STATION_RULES_PASS') -Source
Invoke-GodotCheck 'ticket-book' ($head + @('2100','--script','res://tests/ticket_book.gd','--','--west')) @('TICKET_BOOK_PASS') -Source
Invoke-GodotCheck 'receiver' ($head + @('3100','--script','res://tests/receivers.gd','--','--west')) @('PEACH_PASS') -Source
Invoke-GodotCheck 'five' ($head + @('2900','--script','res://tests/five.gd','--','--west')) @('FIVE_PASS') -Source
Invoke-GodotCheck 'same-room' ($head + @('1500','--script','res://tests/same_room.gd','--','--west')) @('ROOM_REPRISE_PASS') -Source
Invoke-GodotCheck 'first-letter' ($head + @('1300','--script','res://tests/first_letter.gd','--','--west')) @('FIRST_LETTER_PASS') -Source
Invoke-GodotCheck 'ink-names' ($head + @('1300','--script','res://tests/ink_names.gd','--','--west')) @('INK_NAMES_PASS') -Source
Invoke-GodotCheck 'two-rows' ($head + @('1800','--script','res://tests/two_rows.gd','--','--west')) @('TWO_ROWS_PASS') -Source
Invoke-GodotCheck 'desk-stamp' ($head + @('1300','--script','res://tests/desk_stamp.gd','--','--west')) @('DESK_PRESS_PASS') -Source
Invoke-GodotCheck 'stable' ($head + @('3800','--script','res://tests/stable.gd','--','--west')) @('STABLE_PASS') -Source
Invoke-GodotCheck 'garden' ($head + @('2480','--script','res://tests/garden.gd','--','--west')) @('GARDEN_PASS 10 places') -Source
Invoke-GodotCheck 'two-books' ($head + @('1800','--script','res://tests/two_covers.gd','--','--west')) @('COVERS_PASS 07.26 / 07.29') -Source
Invoke-GodotCheck 'primary' ($head + @('1850','--script','res://tests/primary.gd','--','--west')) @('PRIMARY_PASS three pages') -Source
Invoke-GodotCheck 'byway' ($head + @('4400','--script','res://tests/byway.gd','--','--west')) @('BYWAY_PASS false') -Source
Invoke-GodotCheck 'kitchen' ($head + @('5000','--script','res://tests/kitchen.gd','--','--west')) @('KITCHEN_PASS') -Source
Invoke-GodotCheck 'snowcheck' ($head + @('4150','--script','res://tests/snowcheck.gd','--','--west')) @('SNOW_PASS 21 places') -Source
Invoke-GodotCheck 'fair' ($head + @('3200','--script','res://tests/fair.gd','--','--west','--second')) @('FAIR_PASS 16 places, two nap 1') -Source
Invoke-GodotCheck 'night-in-july' ($head + @('4500','--script','res://tests/july_watch.gd','--','--west')) @('JULY_WATCH_PASS 14 objects') -Source
Invoke-GodotCheck 'orange' ($head + @('3800','--script','res://tests/petals.gd','--','--west')) @('PETALS_PASS 7 places') -Source
Invoke-GodotCheck 'hilltop' ($head + @('3300','--script','res://tests/hilltop.gd','--','--west')) @('HILLTOP_PASS 12 places') -Source
Invoke-GodotCheck 'ride-with-dog' ($head + @('2400','--script','res://tests/tailboard.gd','--','--west')) @('TAILBOARD_PASS wake') -Source
Invoke-GodotCheck 'wait-for-mum' ($head + @('2300','--script','res://tests/flags.gd','--','--west','--second')) @('PENNANTS_PASS water mask 0') -Source
Invoke-GodotCheck 'ride-alone' ($head + @('2400','--script','res://tests/tailboard.gd','--','--west','--still')) @('TAILBOARD_PASS quiet') -Source
Invoke-GodotCheck 'album' ($head + @('2100','--script','res://tests/album.gd','--','--west')) @('RIVER_ALBUM_PASS 8 leaves') -Source
Invoke-GodotCheck 'blue' ($head + @('2600','--script','res://tests/blue.gd','--','--west')) @('BLUE_ROOM_PASS 11 items, rim and gold') -Source
Invoke-GodotCheck 'blue-evening' ($head + @('4800','--script','res://tests/blue_walk.gd','--','--west','--second')) @('THRESHOLD_PASS middle white') -Source
Invoke-GodotCheck 'waiting' ($head + @('5600','--script','res://tests/waiting.gd','--','--west')) @('WAIT_PASS false 17 places') -Source
Invoke-GodotCheck 'waiting2' ($head + @('5600','--script','res://tests/waiting.gd','--','--west','--second')) @('WAIT_PASS true 17 places') -Source
Invoke-GodotCheck 'light' ($head + @('3400','--script','res://tests/embers.gd','--','--west')) @('EMBER_PASS false') -Source
Invoke-GodotCheck 'light-again' ($head + @('3400','--script','res://tests/embers.gd','--','--west','--second')) @('EMBER_PASS true') -Source
Invoke-GodotCheck 'third_pot' ($head + @('3400','--script','res://tests/third_pot.gd','--','--west')) @('TABLE_PASS false hide note 12 spots') -Source
Invoke-GodotCheck 'coins' ($head + @('3400','--script','res://tests/third_pot.gd','--','--west','--second','--drop-w')) @('WALK_REPRESS midnight','TABLE_PASS true return join 12 spots') -Source
Invoke-GodotCheck 'noodles' ($head + @('5100','--script','res://tests/noodles.gd','--','--west')) @('MILL_PASS false two hold 11 spots') -Source
Invoke-GodotCheck 'shrimp' ($head + @('5100','--script','res://tests/noodles.gd','--','--west','--second')) @('MILL_PASS true kid run 11 spots') -Source
foreach ($label in @('apricots','stones','cup','high_bank','sill','folds','baking')) {
    $proof = @{apricots='APRICOT_PASS';stones='PITS_PASS';cup='CUP_PASS';high_bank='BANK_PASS';sill='SILL_PASS';folds='FOLDS_PASS';baking='BAKING_PASS'}[$label]
    $place = if ($label -eq 'high_bank') { @('apricot','homebus') } else { @('false','true') }
    $test = $head + @('6600','--script',"res://tests/$label.gd",'--','--west')
    Invoke-GodotCheck $label $test @("$proof $($place[0])") -Source
    Invoke-GodotCheck "$label-2" ($test + '--second') @("$proof $($place[1])") -Source
}
Invoke-GodotCheck 'dawn' ($head + @('5600','--script','res://tests/dawn.gd','--','--west')) @('DAWN_PASS false mum','FIRST_BATCH_PASS mum nibble edge') -Source
Invoke-GodotCheck 'dawn2' ($head + @('5600','--script','res://tests/dawn.gd','--','--west','--second')) @('DAWN_PASS true name','FIRST_BATCH_PASS name keep middle') -Source
Invoke-GodotCheck 'early' ($head + @('6480','--script','res://tests/early.gd','--','--west')) @('EARLY_PASS false homebus mum') -Source
Invoke-GodotCheck 'early2' ($head + @('6480','--script','res://tests/early.gd','--','--west','--second')) @('EARLY_PASS true longstreet name') -Source
Invoke-GodotCheck 'loft' ($head + @('10400','--script','res://tests/loft.gd','--','--west')) @('LOFT_PASS false') -Source
Invoke-GodotCheck 'loft2' ($head + @('10400','--script','res://tests/loft.gd','--','--west','--second')) @('LOFT_PASS true') -Source
Invoke-GodotCheck 'creek' ($head + @('9800','--script','res://tests/creek.gd','--','--west')) @('CREEK_PASS false dorm hurry borrow') -Source
Invoke-GodotCheck 'creek2' ($head + @('9800','--script','res://tests/creek.gd','--','--west','--second')) @('CREEK_PASS true homebus wait sold') -Source
Invoke-GodotCheck 'luggage' ($head + @('9100','--script','res://tests/parcels.gd','--','--west')) @('PARCEL_PASS false at dorm') -Source
Invoke-GodotCheck 'luggage-books' ($head + @('3200','--script','res://tests/parcels.gd','--','--west','--second')) @('PARCEL_PASS true at longstreet') -Source
Invoke-GodotCheck 'flour-yard' ($head + @('4900','--script','res://tests/flour.gd','--','--west')) @('FLOUR_PASS 14 places') -Source
Invoke-GodotCheck 'longstreet' ($head + @('4400','--script','res://tests/town.gd','--','--west')) @('LONGSTREET_PASS 15 points') -Source
Invoke-GodotCheck 'first-coach' ($head + @('2600','--script','res://tests/first_coach.gd','--','--west')) @('FIRST_COACH_PASS') -Source
Invoke-GodotCheck 'cat-rules' ($head + @('50','--script','res://tests/grid_fish.gd')) @('BOXES_PASS') -Source
Invoke-GodotCheck 'cat' ($head + @('7500','--script','res://tests/cat.gd','--','--west')) @('CAT_PASS') -Source
Invoke-GodotCheck 'slide-lamp' ($head + @('3100','--script','res://tests/lamps.gd','--','--west')) @('GLASS_SOLVER','GLASS_PASS') -Source
Invoke-GodotCheck 'rain-path' ($head + @('6300','--script','res://tests/umbrella.gd','--','--west')) @('UMBRELLA_PASS') -Source
Invoke-GodotCheck 'watchmaker' ($head + @('5400','--script','res://tests/clock_street.gd','--','--west')) @('CLOCK_PASS') -Source
Invoke-GodotCheck 'computer-class' ($head + @('5000','--script','res://tests/computer_class.gd','--','--west')) @('COMPUTER_PASS') -Source
Invoke-GodotCheck 'market' ($head + @('5100','--script','res://tests/noon.gd','--','--west')) @('NOON_PASS') -Source
Invoke-GodotCheck 'copy' ($head + @('1250','--script','res://tests/walk_form.gd','--','--west')) @('CARBON_WAY_PASS') -Source
Invoke-GodotCheck 'slips' ($head + @('4600','--script','res://tests/invitations.gd','--','--west')) @('SLIP_WALK_PASS',"INVITATIONS_PASS $($stats.invites) notes, $($stats.spots) spots") -Source
Invoke-GodotCheck 'landing-visit' ($head + @('2300','--script','res://tests/landing_visit.gd','--','--west')) @('LANDING_VISIT_PASS 7') -Source
$jar = $head + @('2860','--script','res://tests/waves.gd','--','--west')
Invoke-GodotCheck 'jar-lamp' $jar @('JAR_LIGHT_PASS false 7 7') -Source
Invoke-GodotCheck 'jar-borrowed' ($jar + '--second') @('JAR_LIGHT_PASS true 7 7','LAMP_PAGE_PASS') -Source
$peaches = $head + @('4700','--script','res://tests/slices.gd','--','--west')
Invoke-GodotCheck 'slices' $peaches @('PEACH_PASS false apron') -Source
Invoke-GodotCheck 'slices-alone' ($peaches + '--second') @('PEACH_PASS true apron','LAMP_FROM_HOME_PASS') -Source
$studio = $head + @('8300','--script','res://tests/contact_sheet.gd','--','--west')
Invoke-GodotCheck 'portraits' $studio @('PRINTS_PASS door 3') -Source
Invoke-GodotCheck 'portraits-again' ($studio + '--visit') @('RETURN_PRINTS_PASS door straight') -Source
Invoke-GodotCheck 'portraits-glass' ($studio + '--second') @('PRINTS_PASS glass 3') -Source
Invoke-GodotCheck 'seven-prints' ($head + @('3600','--script','res://tests/seven_prints.gd','--','--west')) @('SEVEN_PRINTS_PASS 7') -Source
Invoke-GodotCheck 'spring-yard' ($head + @('4600','--script','res://tests/spring.gd','--','--west')) @('SPRING_PASS ','SPRING_LINKS_PASS 7') -Source
Invoke-GodotCheck 'spring-reverse' ($head + @('2400','--script','res://tests/spring.gd','--','--west','--second')) @('SPRING_REVERSE_PASS') -Source
Invoke-GodotCheck 'messages' ($head + @('2900','--script','res://tests/messages.gd','--','--west')) @('WORDS_PASS ') -Source
Invoke-GodotCheck 'all-letters' ($head + @('4300','--script','res://tests/messages.gd','--','--west','--all-letters')) @('LETTERS_PASS ') -Source
Invoke-GodotCheck 'county-pins' ($head + @('4400','--script','res://tests/county.gd','--','--west','--all-pins')) @("PINS_PASS $([int]$stats.pages + 1)\b",'COUNTY_PASS') -Source
Invoke-GodotCheck 'personal' ($head + @('1100','--script','res://tests/personal.gd','--','--west')) @('MAP_CLIP_PASS') -Source
Invoke-GodotCheck 'map-ink' ($head + @('1250','--script','res://tests/map_ink.gd','--','--west')) @('MAP_INK_PASS') -Source
Invoke-GodotCheck 'people' ($head + @('2800','--script','res://tests/threads.gd','--','--west')) @("ATLAS_CROSS_LINKS $($stats.invites)\b","THREADS_PASS $($stats.people)\b")
Invoke-GodotCheck 'west' ($head + @('6500','--script','res://tests/west_walk.gd','--','--west')) @('WEST_ALL_OK')
Invoke-GodotCheck 'title' @('--quit-after','95','--','--photos') @('LINE7_OK','EAST_GATE_OK','OpenGL')
Write-Host "BUILD_CHECKED $folder"
if ($NoZip) { return }
Add-Type -AssemblyName System.IO.Compression.FileSystem
Test-ReleaseFolder
[IO.Compression.ZipFile]::CreateFromDirectory($folder,$archive,[IO.Compression.CompressionLevel]::Fastest,$true)
$reader = [IO.Compression.ZipFile]::OpenRead($archive)
try {
    if ($reader.Entries.Count -ne $files.Count) { throw 'Unexpected entry count' }
    $seen = @{}
    foreach ($entry in $reader.Entries) {
        if ($entry.Name -cnotin $files -or $seen.ContainsKey($entry.Name) -or $entry.FullName.Replace('\','/') -cne "$name/$($entry.Name)") {
            throw "Unexpected path $($entry.FullName)"
        }
        $seen[$entry.Name] = $true
        $hash = [Security.Cryptography.SHA256]::Create()
        $stream = $entry.Open()
        try { $bytes = $hash.ComputeHash($stream) } finally { $stream.Dispose(); $hash.Dispose() }
        $sum = [BitConverter]::ToString($bytes).Replace('-','')
        if ($sum -ne (Get-FileHash -LiteralPath (Join-Path $folder $entry.Name) -Algorithm SHA256).Hash) {
            throw "Mismatched $($entry.Name)"
        }
        Write-Host "VERIFIED $($entry.Name)"
    }
} finally { $reader.Dispose() }
$zipHash = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash
[IO.File]::WriteAllText(($archive+'.sha256'),($zipHash.ToLowerInvariant()+'  '+[IO.Path]::GetFileName($archive)+[Environment]::NewLine),[Text.Encoding]::ASCII)
Write-Host "ZIP_CHECKED $archive SHA256 $zipHash"
