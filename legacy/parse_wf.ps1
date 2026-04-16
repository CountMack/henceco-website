$raw = Get-Content 'C:\Users\jhenc\.claude\projects\C--Users-jhenc-CCode\7c28edfb-8713-47af-94df-f56e32b6ee90\tool-results\mcp-ff0596d0-a680-4c0b-9ef7-c58ac9130b2d-element_tool-1772158187274.txt' -Raw
$outer = $raw | ConvertFrom-Json
if ($outer -is [array]) {
  $innerStr = $outer[0]
  $data = $innerStr | ConvertFrom-Json
} else {
  $data = $outer
}

# Get all component IDs
$components = @()
$sections = @()
$footer = $null

function Walk-Elements($elements) {
  foreach ($el in $elements) {
    if ($el.id -and $el.id.component) {
      if ($el.id.component -notin $script:components) {
        $script:components += $el.id.component
      }
    }
    if ($el.type -eq 'Section') {
      $styles = ""
      if ($el.styles) { $styles = ($el.styles | ForEach-Object { $_.name }) -join ", " }
      $script:sections += [PSCustomObject]@{
        ElementID = $el.id.element
        Styles = $styles
      }
    }
    # Check for footer
    if ($el.type -eq 'ComponentInstance') {
      $name = ""
      if ($el.name) { $name = $el.name }
      if ($name -match 'footer' -or $name -match 'Footer') {
        $script:footer = $el.id.element
      }
    }
    # Also check styles for footer hint
    if ($el.styles) {
      foreach ($s in $el.styles) {
        if ($s.name -match 'footer' -or $s.name -match 'Footer') {
          if (-not $script:footer) {
            $script:footer = $el.id.element
          }
        }
      }
    }
    if ($el.children) {
      Walk-Elements $el.children
    }
  }
}

if ($data -is [array]) {
  Walk-Elements $data
} else {
  Walk-Elements @($data)
}

Write-Output "=== Component IDs ==="
$components | ForEach-Object { Write-Output $_ }

Write-Output ""
Write-Output "=== Section Elements ==="
$sections | ForEach-Object { Write-Output ("  element: " + $_.ElementID + " | styles: " + $_.Styles) }

Write-Output ""
Write-Output "=== Footer Component Element ID ==="
if ($footer) { Write-Output $footer } else { Write-Output "(not found by name)" }
