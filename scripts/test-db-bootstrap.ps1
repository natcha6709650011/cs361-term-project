$ErrorActionPreference = "Stop"
$SqlFile = Join-Path (Split-Path -Parent $PSScriptRoot) "database\bootstrap-local.sql"
if (-not (Test-Path $SqlFile)) { throw "Missing database/bootstrap-local.sql" }

$Name = "cs361-bootstrap-" + [Guid]::NewGuid().ToString("N").Substring(0, 10)
$Password = [Guid]::NewGuid().ToString("N")
$Created = $false

function Invoke-DockerChecked {
    & docker @args
    if ($LASTEXITCODE -ne 0) { throw "Docker command failed: exit $LASTEXITCODE" }
}

try {
    Invoke-DockerChecked run -d --name $Name -e "MYSQL_ROOT_PASSWORD=$Password" mysql:8.4
    $Created = $true
    $Ready = $false
    Write-Host "Waiting for local MySQL to become ready..."
    for ($i = 0; $i -lt 60; $i++) {
        $PreviousPreference = $ErrorActionPreference
        try {
            # A connection refusal is expected during MySQL initialization.
            $ErrorActionPreference = "Continue"
            & docker exec -e "MYSQL_PWD=$Password" $Name mysql -h 127.0.0.1 -u root -Nse "SELECT 1" 2>$null | Out-Null
            $ProbeExitCode = $LASTEXITCODE
        }
        finally {
            $ErrorActionPreference = $PreviousPreference
        }
        if ($ProbeExitCode -eq 0) { $Ready = $true; break }
        Start-Sleep -Seconds 2
    }
    if (-not $Ready) {
        Write-Host "MySQL did not become ready. Container logs:" -ForegroundColor Yellow
        $PreviousPreference = $ErrorActionPreference
        try {
            $ErrorActionPreference = "Continue"
            & docker logs --tail 80 $Name 2>&1 | ForEach-Object { Write-Host $_ }
        }
        finally {
            $ErrorActionPreference = $PreviousPreference
        }
        throw "Local MySQL did not become ready."
    }
    Write-Host "Local MySQL is ready." -ForegroundColor Green
    Invoke-DockerChecked cp $SqlFile "${Name}:/tmp/bootstrap-local.sql"
    Invoke-DockerChecked exec -e "MYSQL_PWD=$Password" $Name sh -c "mysql -u root --default-character-set=utf8mb4 < /tmp/bootstrap-local.sql"
    $Actual = & docker exec -e "MYSQL_PWD=$Password" $Name mysql -u root -Nse "SELECT CONCAT((SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='cstu_room_db_bootstrap_test' AND table_type='BASE TABLE'),':',(SELECT COUNT(*) FROM room_types),':',(SELECT COUNT(*) FROM rooms),':',(SELECT COUNT(*) FROM roles),':',(SELECT COUNT(*) FROM room_policies),':',(SELECT COUNT(*) FROM room_connections),':',(SELECT COUNT(*) FROM users),':',(SELECT COUNT(*) FROM bookings),':',(SELECT COUNT(*) FROM information_schema.columns WHERE table_schema='cstu_room_db_bootstrap_test' AND table_name='bookings' AND column_name='actual_usage_end'))" cstu_room_db_bootstrap_test
    if ($LASTEXITCODE -ne 0) { throw "Schema verification query failed." }
    if ($Actual -ne "13:9:22:2:36:2:0:0:1") { throw "Unexpected schema/seed counts: $Actual" }
    $SourceCheck = & docker exec -e "MYSQL_PWD=$Password" $Name mysql -u root -Nse "SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='bookings' AND column_name='booking_source' AND column_type='enum(''USER_REQUEST'',''FACILITY_SCHEDULE'')' AND is_nullable='NO' AND column_default='USER_REQUEST'" cstu_room_db_bootstrap_test
    if ($LASTEXITCODE -ne 0 -or $SourceCheck -ne "1") { throw "booking_source schema verification failed." }
    $IndexCheck = & docker exec -e "MYSQL_PWD=$Password" $Name mysql -u root -Nse "SELECT COUNT(*) FROM (SELECT index_name, GROUP_CONCAT(column_name ORDER BY seq_in_index) AS cols FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='bookings' GROUP BY index_name) AS i WHERE (index_name='idx_schedule_lookup' AND cols='room_id,start_time,end_time,status') OR (index_name='idx_bookings_user_status' AND cols='user_id,status')" cstu_room_db_bootstrap_test
    if ($LASTEXITCODE -ne 0 -or $IndexCheck -ne "2") { throw "Booking index verification failed." }
    Write-Host "BOOKING SCHEMA PARITY PASSED: booking_source and 2 indexes" -ForegroundColor Green
    Write-Host "BOOTSTRAP PASSED: $Actual" -ForegroundColor Green
}
finally {
    if ($Created) {
        & docker rm -f -v $Name
        if ($LASTEXITCODE -ne 0) { Write-Warning "Remove local test container manually: $Name" }
    }
}
