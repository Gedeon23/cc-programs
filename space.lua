Vec3 = require("linalg")

---@class Space
Space = {}
Space.__index = Space

function Space:new()
  local s = {}
  setmetatable(s, Space)
  return s
end

---Add an entry for a position
---@param pos Vec3
---@param obj any
function Space:add(pos, obj)
  if not self[pos.x] then
    self[pos.x] = {}
  end

  if not self[pos.x][pos.y] then
    self[pos.x][pos.y] = {}
  end

  self[pos.x][pos.y][pos.z] = obj
end

---remove an entry for a position
---@param pos Vec3
function Space:remove(pos)
  if not self[pos.x] then
    return
  end

  if not self[pos.x][pos.y] then
    return
  end

  self[pos.x][pos.y][pos.z] = nil
end

function Space:get(pos)
  if not self[pos.x] then
    return nil
  end
  if not self[pos.x][pos.y] then
    return nil
  end

  return self[pos.x][pos.y][pos.z]
end

return Space
