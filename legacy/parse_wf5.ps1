$raw = Get-Content 'C:\Users\jhenc\.claude\projects\C--Users-jhenc-CCode\7c28edfb-8713-47af-94df-f56e32b6ee90\tool-results\mcp-ff0596d0-a680-4c0b-9ef7-c58ac9130b2d-element_tool-1772158187274.txt' -Raw
$outer = $raw | ConvertFrom-Json
$innerJson = $outer[0].text
$innerArray = $innerJson | ConvertFrom-Json
$elements = $innerArray[0].data

# List ALL top-level elements
Write-Output "=== All top-level elements ==="
Write-Output ("Count: " + $elements.Count)
foreach ($el in $elements) {
  $styleNames = @()
  if ($el.styles) { foreach ($s in $el.styles) { $styleNames += $s.name } }
  $childCount = 0
  if ($el.children) { $childCount = $el.children.Count }
  Write-Output ("  type: " + $el.type + " | element: " + $el.id.element + " | styles: [" + ($styleNames -join ", ") + "] | children: " + $childCount)
}
