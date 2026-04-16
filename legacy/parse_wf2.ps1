$raw = Get-Content 'C:\Users\jhenc\.claude\projects\C--Users-jhenc-CCode\7c28edfb-8713-47af-94df-f56e32b6ee90\tool-results\mcp-ff0596d0-a680-4c0b-9ef7-c58ac9130b2d-element_tool-1772158187274.txt' -Raw

# Show first 500 chars to understand structure
Write-Output "=== First 500 chars ==="
Write-Output $raw.Substring(0, [Math]::Min(500, $raw.Length))
Write-Output ""
Write-Output "=== Total length ==="
Write-Output $raw.Length
