-- src/inputmap.lua
-- Rebindable keyboard actions with defaults and persistence.

local inputmap = {}

inputmap.actions = { "left", "right", "dash", "focus", "pause", "mute" }
inputmap.defaults = {
  left = "a",
  right = "d",
  dash = "lshift",
  focus = "space",
  pause = "p",
  mute = "m",
}

function inputmap.new()
  local t = {}
  for _, action in ipairs(inputmap.actions) do
    t[action] = inputmap.defaults[action]
  end
  return t
end

function inputmap.bind(map, action, key)
  if map[action] ~= nil then
    map[action] = key
    return true
  end
  return false
end

function inputmap.matches(map, action, key)
  return map[action] == key
end

function inputmap.serialize(map)
  local lines = {}
  for _, action in ipairs(inputmap.actions) do
    table.insert(lines, action .. "=" .. (map[action] or inputmap.defaults[action]))
  end
  return table.concat(lines, "\n")
end

function inputmap.parse(raw)
  local map = inputmap.new()
  if type(raw) ~= "string" then
    return map
  end
  for line in raw:gmatch("[^\r\n]+") do
    local action, key = line:match("^%s*([%w_]+)%s*=%s*(%S+)%s*$")
    if action and map[action] ~= nil and key then
      map[action] = key
    end
  end
  return map
end

function inputmap.load()
  if not (love and love.filesystem and love.filesystem.getInfo) then
    return inputmap.new()
  end
  local ok, exists = pcall(love.filesystem.getInfo, "keymap.txt")
  if not ok or not exists then
    return inputmap.new()
  end
  local ok_read, data = pcall(love.filesystem.read, "keymap.txt")
  if not ok_read then
    return inputmap.new()
  end
  return inputmap.parse(data)
end

function inputmap.save(map)
  if not (love and love.filesystem) then
    return false
  end
  local ok, written = pcall(love.filesystem.write, "keymap.txt", inputmap.serialize(map))
  return ok and written and true or false
end

return inputmap
