$raw = Get-Content 'C:\Users\jhenc\.claude\projects\C--Users-jhenc-CCode\7c28edfb-8713-47af-94df-f56e32b6ee90\tool-results\mcp-ff0596d0-a680-4c0b-9ef7-c58ac9130b2d-element_tool-1772158187274.txt' -Raw

# Parse outer array
$outer = $raw | ConvertFrom-Json
# Get the text field
$innerJson = $outer[0].text
# Parse the inner JSON
$innerArray = $innerJson | ConvertFrom-Json
# Get the data array from the first item
$elements = $innerArray[0].data

$components = @{}
$sections = @()
$footer = $null

function Walk-Elements($elems, $depth) {
  foreach ($el in $elems) {
    # Track component IDs
    if ($el.id -and $el.id.component) {
      $components[$el.id.component] = $true
    }

    # Find Sections
    if ($el.type -eq 'Section') {
      $styleNames = @()
      if ($el.styles) {
        foreach ($s in $el.styles) { $styleNames += $s.name }
      }
      $script:sections += [PSCustomObject]@{
        ElementID = $el.id.element
        Styles = ($styleNames -join ", ")
      }
    }

    # Find Footer (ComponentInstance with footer in name or styles)
    if ($el.type -eq 'ComponentInstance') {
      if ($el.PSObject.Properties['name'] -and $el.name -match '(?i)footer') {
        $script:footer = $el.id.element
      }
    }

    # Check styles for footer
    if ($el.styles -and -not $script:footer) {
      foreach ($s in $el.styles) {
        if ($s.name -match '(?i)footer') {
          $script:footer = $el.id.element + " (style: " + $s.name + ")"
        }
      }
    }

    # Check textContent for footer hint
    if ($el.textContent -match '(?i)footer' -and -not $script:footer) {
      $script:footer = $el.id.element + " (text match)"
    }

    if ($el.children) {
      Walk-Elements $el.children ($depth + 1)
    }
  }
}

Walk-Elements $elements 0

Write-Output "=== Component ID(s) ==="
$components.Keys | ForEach-Object { Write-Output "  $_" }

Write-Output ""
Write-Output "=== Section Elements ==="
foreach ($s in $sections) {
  Write-Output ("  element: " + $s.ElementID + " | styles: " + $s.Styles)
}

Write-Output ""
Write-Output "=== Footer ==="
if ($footer) {
  Write-Output "  $footer"
} else {
  Write-Output "  (not found - listing all ComponentInstance elements)"
  function Find-Components($elems) {
    foreach ($el in $elems) {
      if ($el.type -eq 'ComponentInstance') {
        $styleNames = @()
        if ($el.styles) { foreach ($s in $el.styles) { $styleNames += $s.name } }
        Write-Output ("  element: " + $el.id.element + " | styles: " + ($styleNames -join ", "))
      }
      if ($el.children) { Find-Components $el.children }
    }
  }
  Find-Components $elements
}
