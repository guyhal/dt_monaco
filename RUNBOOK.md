# Monaco Runbook

## 1. Load Environment

```powershell
cd C:\Users\guyhal\Desktop\monaco
. .\env.example.ps1
```

## 2. Sync Key Requests

Validate only:

```powershell
.\sync-key-requests.ps1 -DryRun
```

Copy key requests from the test service to the prod service:

```powershell
.\sync-key-requests.ps1
```

Check source service:

```powershell
.\get-key-requests.ps1 -ServiceId $env:CHECKOUT_SERVICE_ID_TEST
```

Check target service:

```powershell
.\get-key-requests.ps1 -ServiceId $env:CHECKOUT_SERVICE_ID_PROD
```

## 3. Management Zones

Validate:

```powershell
.\monaco.exe deploy manifest.yaml --dry-run -e prod-managed -p 03-management-zones
```

Deploy:

```powershell
.\monaco.exe deploy manifest.yaml -e prod-managed -p 03-management-zones
```

## 4. Validate Or Deploy All Active Stages

Validate:

```powershell
.\validate-prod-staged.ps1
```

Deploy:

```powershell
.\deploy-prod-staged.ps1
```

## Notes

- `--dry-run` validates only. It does not change Dynatrace.
- `sync-key-requests.ps1` overwrites the target service key request list with the source service list.
- Keep tokens out of Git.
