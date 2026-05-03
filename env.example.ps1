# Copy these commands into your PowerShell session and replace the placeholders.
# Managed URLs usually look like: https://<managed-host>/e/<environment-id>

$env:DT_TEST_ENV_URL = "https://<env_id>.live.dynatrace.com"
$env:DT_TEST_API_TOKEN = ""

$env:DT_PROD_ENV_URL = "https://<env_id>.live.dynatrace.com"
$env:DT_PROD_API_TOKEN = ""

# Entity IDs are environment-specific. Fill these from each environment.
$env:CHECKOUT_SERVICE_ID_TEST = "SERVICE-E210A9574C39172D"
$env:CHECKOUT_SERVICE_ID_PROD = "SERVICE-B25626F540123F3A"
