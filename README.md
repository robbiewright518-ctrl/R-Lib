# R-Lib

A standalone UI/utility library for FiveM.

This resource provides a clean NUI for:

- TextUI prompts
- Context menus
- Notifications
- Progress circle
- Input dialog
- Skillcheck

## Required for my scripts

Some of your scripts depend on `R-Lib` exports/events.

If a script says it requires `R-Lib`, you must have `R-Lib` installed and started before it.

Examples that use `R-Lib`:

- `R-Elevators`

## Install / Start order

1. Put the folder in your resources (for example `resources/[scripts]/R-Lib`).
2. Add to `server.cfg`:

```cfg
ensure R-Lib
```

If another resource uses `R-Lib`, start `R-Lib` first:

```cfg
ensure R-Lib
ensure my-script
```

## Exports

### TextUI

Show:

```lua
exports['R-Lib']:showTextUI({
  text = 'Press E to open',
  key = 'E',
  icon = 'E',
  position = 'right', -- 'left' | 'right'
  offsetY = 0.0,
  accent = '#00eeff'
})
```

Hide:

```lua
exports['R-Lib']:hideTextUI()
```

World floor marker (native `DrawMarker`) + radius sync:

- If you pass `coords`, `R-Lib` draws a floor circle marker.
- TextUI will only show while the player is inside the marker radius.
- Radius is derived from `Config.TextUI.marker.scale.x`.

```lua
exports['R-Lib']:showTextUI({
  text = 'Press E',
  key = 'E',
  position = 'right',
  coords = vec3(445.83, -651.79, 34.46)
})
```

Update marker coords without re-opening TextUI:

```lua
exports['R-Lib']:setTextUICoords(vec3(0.0, 0.0, 0.0))
exports['R-Lib']:clearTextUICoords()
```

### Notifications

```lua
exports['R-Lib']:notify({
  title = 'Title',
  description = 'Hello',
  type = 'success', -- info | success | warning | error
  duration = 3500,
  position = 'top-right'
})
```

### Context menus

Register:

```lua
exports['R-Lib']:registerContext({
  id = 'my_menu',
  title = 'My Menu',
  options = {
    { id = 'opt1', title = 'Option 1', description = 'Does something' },
    { id = 'opt2', title = 'Option 2', description = 'Does something else' },
  }
})
```

Show:

```lua
exports['R-Lib']:showContext('my_menu', {
  closeDistance = 4.0
})
```

Hide:

```lua
exports['R-Lib']:hideContext()
```

### Progress circle

```lua
local ok = exports['R-Lib']:progressCircle({
  duration = 3500,
  label = 'Working...',
  canCancel = true,
  accent = '#00eeff'
})

if ok then
  exports['R-Lib']:notify({ title = 'Done', description = 'Finished', type = 'success' })
else
  exports['R-Lib']:notify({ title = 'Cancelled', description = 'Cancelled', type = 'warning' })
end
```

### Input dialog

```lua
local values = exports['R-Lib']:inputDialog('My Dialog', {
  { type = 'text', name = 'name', label = 'Name', required = true },
  { type = 'number', name = 'amount', label = 'Amount', default = 1, min = 1, max = 100 },
  { type = 'select', name = 'fruit', label = 'Fruit', options = { 'Apple', 'Orange' } },
})

if values then
  print(values.name, values.amount, values.fruit)
end
```

### Skillcheck

```lua
local ok = exports['R-Lib']:skillCheck({
  title = 'Skillcheck',
  instructions = 'Press E when marker is inside the zone',
  key = 'E',
  speed = 1.2,
  zoneStart = 0.42,
  zoneWidth = 0.16,
  canCancel = true
})

if ok then
  exports['R-Lib']:notify({ title = 'Skillcheck', description = 'Success!', type = 'success' })
else
  exports['R-Lib']:notify({ title = 'Skillcheck', description = 'Failed', type = 'error' })
end
```

## Events

When a context option is clicked:

- Client event:

`r_lib:context:selected (menuId, optionId)`

- Server relay event:

`r_lib:context:selected:server (src, menuId, optionId)`

## Config

Edit `config.lua`.

- `Config.TextUI`
- `Config.Notifications`
- `Config.ContextMenu`

Marker visibility distance (meters):

`Config.TextUI.marker.visibleDistance`
