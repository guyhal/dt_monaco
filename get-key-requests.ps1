param(
  [string] $EnvUrl = $env:DT_TEST_ENV_URL,
  [string] $ApiToken = $env:DT_TEST_API_TOKEN,
  [string] $ServiceId = $env:CHECKOUT_SERVICE_ID_TEST
)

$ErrorActionPreference = "Stop"

if (-not $EnvUrl) {
  throw "EnvUrl is required. Set DT_TEST_ENV_URL or pass -EnvUrl."
}

if (-not $ApiToken) {
  throw "ApiToken is required. Set DT_TEST_API_TOKEN or pass -ApiToken."
}

if (-not $ServiceId) {
  throw "ServiceId is required. Set CHECKOUT_SERVICE_ID_TEST or pass -ServiceId."
}

$baseUrl = $EnvUrl.TrimEnd("/")
$schemaId = [System.Uri]::EscapeDataString("builtin:settings.subscriptions.service")
$scope = [System.Uri]::EscapeDataString($ServiceId)
$fields = [System.Uri]::EscapeDataString("objectId,scope,value")
$uri = "$baseUrl/api/v2/settings/objects?schemaIds=$schemaId&scopes=$scope&fields=$fields"

$headers = @{
  Authorization = "Api-Token $ApiToken"
}

$response = Invoke-RestMethod -Method Get -Uri $uri -Headers $headers

if (-not $response.items -or $response.items.Count -eq 0) {
  Write-Host "No key request settings found for $ServiceId"
  exit 0
}

foreach ($item in $response.items) {
  Write-Host "Service: $($item.scope)"
  Write-Host "ObjectId: $($item.objectId)"
  Write-Host "Key requests:"

  foreach ($name in $item.value.keyRequestNames) {
    Write-Host "  - $name"
  }
}
