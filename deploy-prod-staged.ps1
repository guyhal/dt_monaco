$ErrorActionPreference = "Stop"

.\monaco.exe deploy manifest.yaml -e prod-managed -p 02-key-requests
.\monaco.exe deploy manifest.yaml -e prod-managed -p 03-management-zones
