param(
    [string]$Action = "start",
    [switch]$NoOpen
)

$ErrorActionPreference = "Stop"

$ProjectRoot = "D:\newDownload\yu-ai-agent-master\yu-ai-agent-master"
$FrontendDir = Join-Path $ProjectRoot "yu-ai-agent-frontend"
$McpDir = Join-Path $ProjectRoot "yu-image-search-mcp-server"
$LogDir = Join-Path $ProjectRoot ".codex-run-logs"
$PidFile = Join-Path $LogDir "mcp-demo-pids.txt"

$BackendJar = Join-Path $ProjectRoot "target\yu-ai-agent-0.0.1-SNAPSHOT.jar"
$McpJar = Join-Path $McpDir "target\yu-image-search-mcp-server-0.0.1-SNAPSHOT.jar"
$Url = "http://localhost:3000/mcp-image-search"

function Write-Step($Message) {
    Write-Host ""
    Write-Host "==> $Message"
}

function Get-EnvValue($Name) {
    $value = [Environment]::GetEnvironmentVariable($Name, "Process")
    if ([string]::IsNullOrWhiteSpace($value)) {
        $value = [Environment]::GetEnvironmentVariable($Name, "User")
    }
    if ([string]::IsNullOrWhiteSpace($value)) {
        $value = [Environment]::GetEnvironmentVariable($Name, "Machine")
    }
    return $value
}

function Test-Port($Port) {
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $async = $client.BeginConnect("127.0.0.1", $Port, $null, $null)
        $connected = $async.AsyncWaitHandle.WaitOne(500)
        if ($connected) {
            $client.EndConnect($async)
        }
        return $connected
    }
    catch {
        return $false
    }
    finally {
        $client.Close()
    }
}

function Wait-Port($Port, $Name, $Seconds = 60) {
    Write-Host "Waiting for $Name on port $Port ..."
    for ($i = 0; $i -lt $Seconds; $i++) {
        if (Test-Port $Port) {
            Write-Host "$Name is ready."
            return $true
        }
        Start-Sleep -Seconds 1
    }
    Write-Host "$Name did not become ready in $Seconds seconds."
    return $false
}

function Add-Pid($Process) {
    if ($null -ne $Process) {
        Add-Content -Path $PidFile -Value $Process.Id
    }
}

function Stop-StartedProcesses {
    if (-not (Test-Path $PidFile)) {
        Write-Host "No pid file found. Nothing to stop."
        return
    }

    $pids = Get-Content $PidFile | Where-Object { $_ -match "^\d+$" } | Select-Object -Unique
    foreach ($pidValue in $pids) {
        try {
            $process = Get-Process -Id ([int]$pidValue) -ErrorAction Stop
            Write-Host "Stopping process $pidValue ..."
            Stop-Process -Id ([int]$pidValue) -Force
        }
        catch {
            Write-Host "Process $pidValue is not running."
        }
    }
    Remove-Item $PidFile -Force -ErrorAction SilentlyContinue
}

function Ensure-BuildArtifacts {
    if (-not (Test-Path $BackendJar)) {
        Write-Step "Backend jar not found, building backend"
        Push-Location $ProjectRoot
        try {
            & ".\mvnw.cmd" -q -DskipTests package
        }
        finally {
            Pop-Location
        }
    }

    if (-not (Test-Path $McpJar)) {
        Write-Step "MCP jar not found, building MCP server"
        Push-Location $McpDir
        try {
            & ".\mvnw.cmd" -q -DskipTests package
        }
        finally {
            Pop-Location
        }
    }

    if (-not (Test-Path (Join-Path $FrontendDir "node_modules"))) {
        Write-Step "Frontend dependencies not found, installing npm packages"
        Push-Location $FrontendDir
        try {
            & npm install
        }
        finally {
            Pop-Location
        }
    }
}

function Start-McpServer {
    if (Test-Port 8127) {
        Write-Host "MCP server already uses port 8127."
        return
    }

    $env:PEXELS_API_KEY = Get-EnvValue "PEXELS_API_KEY"
    $process = Start-Process -FilePath "java" `
        -ArgumentList @("-jar", "target\yu-image-search-mcp-server-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=sse") `
        -WorkingDirectory $McpDir `
        -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $LogDir "mcp-server.out.log") `
        -RedirectStandardError (Join-Path $LogDir "mcp-server.err.log") `
        -PassThru
    Add-Pid $process
}

function Start-Backend {
    if (Test-Port 8123) {
        Write-Host "Backend already uses port 8123."
        return
    }

    $env:DASHSCOPE_API_KEY = Get-EnvValue "DASHSCOPE_API_KEY"
    $process = Start-Process -FilePath "java" `
        -ArgumentList @("-jar", "target\yu-ai-agent-0.0.1-SNAPSHOT.jar", "--spring.profiles.active=local,mcp") `
        -WorkingDirectory $ProjectRoot `
        -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $LogDir "backend.out.log") `
        -RedirectStandardError (Join-Path $LogDir "backend.err.log") `
        -PassThru
    Add-Pid $process
}

function Start-Frontend {
    if (Test-Port 3000) {
        Write-Host "Frontend already uses port 3000."
        return
    }

    $process = Start-Process -FilePath "npm.cmd" `
        -ArgumentList @("run", "dev", "--", "--host", "0.0.0.0") `
        -WorkingDirectory $FrontendDir `
        -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $LogDir "frontend.out.log") `
        -RedirectStandardError (Join-Path $LogDir "frontend.err.log") `
        -PassThru
    Add-Pid $process
}

if ($Action -eq "stop") {
    Write-Step "Stopping MCP demo services"
    Stop-StartedProcesses
    exit 0
}

if (-not (Test-Path $ProjectRoot)) {
    throw "Project root not found: $ProjectRoot"
}

New-Item -ItemType Directory -Force $LogDir | Out-Null
Remove-Item $PidFile -Force -ErrorAction SilentlyContinue

$dashscopeKey = Get-EnvValue "DASHSCOPE_API_KEY"
$pexelsKey = Get-EnvValue "PEXELS_API_KEY"

if ([string]::IsNullOrWhiteSpace($dashscopeKey)) {
    throw "DASHSCOPE_API_KEY is missing. Set it before starting the demo."
}

if ([string]::IsNullOrWhiteSpace($pexelsKey)) {
    throw "PEXELS_API_KEY is missing. Set it before starting the demo."
}

Write-Step "Checking build artifacts"
Ensure-BuildArtifacts

Write-Step "Starting MCP server"
Start-McpServer
$mcpReady = Wait-Port 8127 "MCP server" 60
if (-not $mcpReady) {
    Write-Host "MCP server failed to start. Check logs in $LogDir."
    exit 1
}

Write-Step "Starting backend"
Start-Backend
$backendReady = Wait-Port 8123 "Backend" 90
if (-not $backendReady) {
    Write-Host "Backend failed to start. Check logs in $LogDir."
    exit 1
}

Write-Step "Starting frontend"
Start-Frontend
$frontendReady = Wait-Port 3000 "Frontend" 60
if (-not $frontendReady) {
    Write-Host "Frontend failed to start. Check logs in $LogDir."
    exit 1
}

Write-Step "Opening browser"
if ($NoOpen) {
    Write-Host "Browser opening skipped by -NoOpen."
}
else {
    Start-Process $Url
}

Write-Host ""
Write-Host "MCP demo is ready:"
Write-Host "  $Url"
Write-Host ""
Write-Host "Logs:"
Write-Host "  $LogDir"
Write-Host ""
Write-Host "To stop services started by this script, run:"
Write-Host "  start-mcp-demo.cmd stop"

exit 0
