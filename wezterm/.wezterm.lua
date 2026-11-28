local wezterm = require("wezterm")
local config = wezterm.config_builder()

local is_windows = wezterm.target_triple:find("windows") ~= nil

local brightness = 0.05
local font_size = is_windows and 13 or 11

-- Wallpapers live in the repo's bg/ folder. The config is copied or symlinked
-- into $HOME, so locate the repo via $DOTFILES (fallback: ~/dotfiles) on every OS.
local home = os.getenv(is_windows and "USERPROFILE" or "HOME")
local dotfiles = os.getenv("DOTFILES") or (home .. "/dotfiles")
local wallpaper_dir = dotfiles .. "/bg"

-- "" = no background; then every file in wallpaper_dir, cycled with CTRL+SHIFT+B
local images = { "" }
local ok, files = pcall(wezterm.read_dir, wallpaper_dir)
if ok then
  for _, f in ipairs(files) do
    if f:lower():match("%.[jp][pn]e?g$") then
      table.insert(images, f)
    end
  end
end
local image_index = 1

local function hsb()
  return { brightness = brightness, hue = 1.0, saturation = 0.8 }
end

local function apply(window)
  window:set_config_overrides({
    window_background_image_hsb = hsb(),
    window_background_image = images[image_index],
    font_size = font_size,
  })
end

config.window_background_image_hsb = hsb()
config.window_background_image = images[image_index]
config.window_background_opacity = 1

config.color_scheme = "Catppuccin Mocha"
config.enable_tab_bar = false
config.default_cursor_style = "BlinkingUnderline"
config.cursor_thickness = 2
config.font_size = font_size

if is_windows then
  config.font = wezterm.font("CaskaydiaCove Nerd Font", { weight = "Regular", stretch = "Expanded" })
  config.window_decorations = "RESIZE"
  config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
  config.max_fps = 120
  config.default_domain = "WSL:archlinux"
else
  config.font = wezterm.font("CaskaydiaMono Nerd Font", { weight = "Medium", stretch = "Expanded" })
  config.window_decorations = "NONE"
  config.window_padding = { left = 7, right = 7, top = 7, bottom = 0 }
  config.max_fps = 144
  config.enable_wayland = true
end

config.keys = {
  { key = "F11", mods = "", action = wezterm.action.ToggleFullScreen },
  { key = "0", mods = "CTRL|SHIFT", action = wezterm.action.ResetFontSize },
  { key = "L", mods = "CTRL|SHIFT", action = wezterm.action.OpenLinkAtMouseCursor },
  {
    key = ">",
    mods = "CTRL|SHIFT",
    action = wezterm.action_callback(function(window)
      brightness = math.min(brightness + 0.01, 1.0)
      apply(window)
    end),
  },
  {
    key = "<",
    mods = "CTRL|SHIFT",
    action = wezterm.action_callback(function(window)
      brightness = math.max(brightness - 0.01, 0.01)
      apply(window)
    end),
  },
  {
    key = "B",
    mods = "CTRL|SHIFT",
    action = wezterm.action_callback(function(window)
      image_index = image_index % #images + 1
      apply(window)
    end),
  },
  {
    key = "j",
    mods = "ALT|CTRL|SHIFT",
    action = wezterm.action_callback(function(window)
      font_size = math.max(font_size - 1, 10)
      apply(window)
    end),
  },
  {
    key = "k",
    mods = "ALT|CTRL|SHIFT",
    action = wezterm.action_callback(function(window)
      font_size = math.min(font_size + 1, 25)
      apply(window)
    end),
  },
}

return config
