param(
  [string] $EnvFile = ".\env.example.ps1",
  [string] $SourceEnvUrl,
  [string] $SourceApiToken,
  [string] $SourceServiceId,
  [string] $TargetServiceId,
  [string] $TargetEnvironment = "prod-managed",
  [string] $Manifest = "manifest.yaml",
  [string] $Project = "02-key-requests",
  [string] $ConfigPath = "projects/02-key-requests/config.yaml",
  [switch] $DryRun
)

$ErrorActionPreference = "Stop"

if ($EnvFile -and (Test-Path -LiteralPath $EnvFile)) {
  . $EnvFile
}

if (-not $SourceEnvUrl) {
  $SourceEnvUrl = $env:DT_TEST_ENV_URL
}

if (-not $SourceApiToken) {
  $SourceApiToken = $env:DT_TEST_API_TOKEN
}

if (-not $SourceServiceId) {
  $SourceServiceId = $env:CHECKOUT_SERVICE_ID_TEST
}

if (-not $TargetServiceId) {
  $TargetServiceId = $env:CHECKOUT_SERVICE_ID_PROD
}

if (-not $SourceEnvUrl) {
  throw "SourceEnvUrl is required. Set DT_TEST_ENV_URL or pass -SourceEnvUrl."
}

if (-not $SourceApiToken) {
  throw "SourceApiToken is required. Set DT_TEST_API_TOKEN or pass -SourceApiToken."
}

if (-not $SourceServiceId) {
  throw "SourceServiceId is required. Set CHECKOUT_SERVICE_ID_TEST or pass -SourceServiceId."
}

if (-not $TargetServiceId) {
  throw "TargetServiceId is required. Set CHECKOUT_SERVICE_ID_PROD or pass -TargetServiceId."
}

function Escape-UrlPart([string] $Value) {
  return [System.Uri]::EscapeDataString($Value)
}

function ConvertTo-YamlSingleQuoted([string] $Value) {
  return "'" + ($Value -replace "'", "''") + "'"
}

function Get-KeyRequestNames {
  param(
    [string] $EnvUrl,
    [string] $ApiToken,
    [string] $ServiceId
  )

  $baseUrl = $EnvUrl.TrimEnd("/")
  $schemaId = Escape-UrlPart "builtin:settings.subscriptions.service"
  $scope = Escape-UrlPart $ServiceId
  $fields = Escape-UrlPart "objectId,scope,value"
  $uri = "$baseUrl/api/v2/settings/objects?schemaIds=$schemaId&scopes=$scope&fields=$fields"
  $headers = @{ Authorization = "Api-Token $ApiToken" }

  $response = Invoke-RestMethod -Method Get -Uri $uri -Headers $headers
  if (-not $response.items -or $response.items.Count -eq 0) {
    return @()
  }

  return @($response.items[0].value.keyRequestNames)
}

$keyRequestNames = @(Get-KeyRequestNames -EnvUrl $SourceEnvUrl -ApiToken $SourceApiToken -ServiceId $SourceServiceId)

if ($keyRequestNames.Count -eq 0) {
  throw "No key requests found on source service $SourceServiceId."
}

$yamlValues = ($keyRequestNames | ForEach-Object { "        - $(ConvertTo-YamlSingleQuoted $_)" }) -join [Environment]::NewLine

$config = @"
configs:
- id: checkout-service-key-requests-test
  type:
    settings:
      schema: builtin:settings.subscriptions.service
      scope:
        type: environment
        name: CHECKOUT_SERVICE_ID_TEST
  config:
    template: template.json
    parameters:
      keyRequestNames:
        type: list
        values:
$yamlValues
    skip: false
  environmentOverrides:
  - environment: prod-managed
    override:
      skip: true

- id: checkout-service-key-requests-prod
  type:
    settings:
      schema: builtin:settings.subscriptions.service
      scope:
        type: environment
        name: CHECKOUT_SERVICE_ID_PROD
  config:
    template: template.json
    parameters:
      keyRequestNames:
        type: list
        values:
$yamlValues
    skip: true
  environmentOverrides:
  - environment: prod-managed
    override:
      skip: false
"@

Set-Content -LiteralPath $ConfigPath -Value $config -Encoding UTF8

Write-Host "Synced $($keyRequestNames.Count) key request(s) from $SourceServiceId to Monaco YAML:"
foreach ($name in $keyRequestNames) {
  Write-Host "  - $name"
}

$monacoArgs = @("deploy", $Manifest, "-e", $TargetEnvironment, "-p", $Project)
if ($DryRun) {
  $monacoArgs = @("deploy", $Manifest, "--dry-run", "-e", $TargetEnvironment, "-p", $Project)
}

& ".\monaco.exe" @monacoArgs
if ($LASTEXITCODE -ne 0) {
  throw "Monaco deploy failed with exit code $LASTEXITCODE."
}
