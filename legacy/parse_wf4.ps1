$raw = Get-Content 'C:\Users\jhenc\.claude\projects\C--Users-jhenc-CCode\7c28edfb-8713-47af-94df-f56e32b6ee90\tool-results\mcp-ff0596d0-a680-4c0b-9ef7-c58ac9130b2d-element_tool-1772158187274.txt' -Raw
$outer = $raw | ConvertFrom-Json
$innerJson = $outer[0].text
$innerArray = $innerJson | ConvertFrom-Json
$elements = $innerArray[0].data

# Show top-level children of Body (first element)
$body = $elements[0]
Write-Output "=== Body top-level children ==="
foreach ($child in $body.children) {
  $styleNames = @()
  if ($child.styles) { foreach ($s in $child.styles) { $styleNames += $s.name } }
  Write-Output ("  type: " + $child.type + " | element: " + $child.id.element + " | styles: " + ($styleNames -join ", "))
}
