local scroll_zoom_step = 0.2

local viewer = swayimg.viewer

swayimg.imagelist.adjacent = true
swayimg.imagelist.recursive = false
swayimg.imagelist.order = "numeric"

viewer.default_scale = "fit"
viewer.default_position = "center"
viewer.autopos = "free"
viewer.loop = true
viewer.set_window_background(0xff000000)
swayimg.antialiasing = true
swayimg.text.timeout = 0
swayimg.text.visible = false

viewer.bind_reset()
viewer.drag_button = "MouseLeft"

local rotation = 0

viewer.on_image_change(function()
  rotation = 0
end)

local function restore_rotation()
  if rotation ~= 0 then
    viewer.rotate(360 - rotation)
    rotation = 0
  end
end

local function open(direction)
  restore_rotation()
  viewer.open(direction)
end

viewer.on_key({ "Left", "bracketleft", "s" }, function() open("prev") end)
viewer.on_key({ "Right", "bracketright", "d" }, function() open("next") end)

local function zoom(factor, x, y)
  local scale = math.min(100, math.max(0.1, viewer.scale * factor))
  viewer.set_abs_scale(scale, x, y)
end

viewer.on_key({ "Up", "z" }, function() zoom(1.04) end)
viewer.on_key({ "Down", "x" }, function() zoom(1 / 1.04) end)

local function pan(dx, dy)
  local pos = viewer.get_position()
  viewer.set_abs_position(pos.x + dx, pos.y + dy)
end

viewer.on_scroll(function(modifiers, horizontal, vertical)
  local zoom_modifier = modifiers == "" or modifiers == "Shift" or modifiers == "Ctrl"
  if zoom_modifier and vertical ~= 0 then
    local mouse = swayimg.get_mouse_pos()
    zoom((1 + scroll_zoom_step) ^ -vertical, mouse.x, mouse.y)
  elseif modifiers ~= "Ctrl" then
    pan(math.floor(horizontal * 50), math.floor(vertical * 50))
  end
end)

viewer.on_key("h", function() pan(50, 0) end)
viewer.on_key("j", function() pan(0, -50) end)
viewer.on_key("k", function() pan(0, 50) end)
viewer.on_key("l", function() pan(-50, 0) end)
viewer.on_key("c", function() viewer.set_fix_position("center") end)
viewer.on_key("r", function()
  restore_rotation()
  viewer.reset()
end)
viewer.on_key("Shift+r", function()
  if viewer.get_image() then
    viewer.rotate(90)
    rotation = (rotation + 90) % 360
  end
end)

viewer.on_key("space", function()
  viewer.animation = not viewer.animation
end)
viewer.on_key("period", function()
  local image = viewer.get_image()
  if image and image.frames > 1 then
    local was_playing = viewer.animation
    viewer.frame = (viewer.frame + 1) % image.frames
    if was_playing then
      viewer.animation = true
    end
  end
end)

viewer.on_key("a", function() swayimg.antialiasing = not swayimg.antialiasing end)
viewer.on_key("f", function() swayimg.fullscreen = not swayimg.fullscreen end)
viewer.on_key("i", function() swayimg.text.visible = not swayimg.text.visible end)
viewer.on_key("p", function()
  local image = viewer.get_image()
  if image then
    print(image.path)
  end
end)
viewer.on_key("q", function() swayimg.exit() end)

