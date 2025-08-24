Queue = require("queue")
Directions = require("directions")
Vec3 = require("linalg")
Space = require("space")

---@class Movement
---@field pos Vec3
---@field dir Vec3
---@field obstacles Space
Movement = {
  pos = { x = 0, y = 0, z = 0 },
  dir = { x = 0, y = 0, z = 0 },
  obstacles = Space:new()
}

function Movement:determinePos()
  local x, y, z = gps.locate()
  if x and y and z then
    self.pos = Vec3:new(x, y, z)

    return self.pos
  else
    print("wasn't able to get gps coordinates")
    print("make sure there is a gps setup loaded in your world")

    return nil
  end
end

-- right now this will fail if the turtle has no open direction to move to
-- could update to find an open location by moving up or down
function Movement:determineDir()
  if self:determinePos() == nil then return nil end

  -- find an open direction
  local turns = 0
  while turtle.detect() do
    turtle.turnLeft()
    turns = turns + 1
    if turns == 4 then
      print("turtle stuck :/")
      return nil
    end
  end

  -- move a bit
  turtle.forward()

  -- get the second location
  local x, y, z = gps.locate()

  if x and y and z then
    -- calculate diff
    self.dir = Vec3:new(x, y, z):sub(self.pos)

    -- move to original position
    turtle.back()
    for _ = 1, turns do
      self:turnRight() --- !!!
    end

    return self.dir
  else
    return false, "couldnt determine position"
  end
end

function Movement:setup()
  self:determinePos()
  self:determineDir()
end

---Turn to a direction specified by a vector `dirv`
---cardinal directions and their corresponding x and z values
---           N (0, -1)
---W (-1, 0)            E (1, 0)
---           S (0, 1)
---@param dirv table only contain one value != 0
---@return boolean true if turn was performed
function Movement:turn(dirv)
  -- if direction is up or down, no turning needs to be done; return
  if (dirv.x == 0 and dirv.z == 0) or dirv == self.dir then
    return false
  end

  while self.dir ~= dirv do
    self:turnLeft()
  end

  return true
end

function Movement:turnRight()
  self.dir = Vec3:new((-1 * self.dir.z), 0, self.dir.x)
  turtle.turnRight()
end

function Movement:turnLeft()
  self.dir = Vec3:new(self.dir.z, 0, (-1 * self.dir.x))
  turtle.turnLeft()
end

---Move in the specified direction
---@param dirv Vec3
---@return boolean true if move was successful
function Movement:step(dirv)
  if not self:turn(dirv) then
    if dirv.y == 1 then
      return Movement:up()
    elseif dirv.y == -1 then
      return Movement:down()
    end
  end
  return self:forward()
end

function Movement:forward()
  local success = turtle.forward()
  if success then
    self.pos = self.pos:add(self.dir)
    return true
  end
  return success
end

---Move the turtle up
---@return boolean true if turtle moved up successfully
function Movement:up()
  if turtle.up() then
    self.pos.y = self.pos.y + 1
    return true
  end
  return false
end

---Move the turtle down
---@return boolean true if turtle moved down successfully
function Movement:down()
  if turtle.down() then
    self.pos.y = self.pos.y - 1
    return true
  end
  return false
end

---Calculate shortest path from current position to a set of points
---@param ps table
---@return Path | nil
function Movement:pathToPoints(ps)
  -- setup queue for partial paths
  local q = Queue:new()
  q:pushs(Path:new(self.pos))


  while true do
    local base = q:pops()
    if not base then break end

    -- check if we found the path
    for _, p in pairs(ps) do
      if base.target == p then
        -- print("found path:", new_path.source:toString() .. "->" .. new_path.target:toString())
        return base
      end
    end

    local _, distance = base.target:closestPoint(ps)
    for _, d in pairs(Directions) do
      local base_copy = base:clone()
      local new_path = base_copy:addStep(d)

      if not self.obstacles:get(new_path.target) then
        local _, path_dist = new_path.target:closestPoint(ps)
        if path_dist < distance then
          q:pushs(new_path)
        else
          q:pushe(new_path)
        end
        -- print("added path:", new_path.source:toString() .. "->" .. new_path.target:toString())
      else
        -- print("can't add path to", new_path.target, "because it's blocked")
        sleep(0.5)
      end
    end
  end
end

---Go to one of a set of points
---@param ps table
---@return boolean true if moved to point else false
function Movement:goToPoints(ps)
  local path = self:pathToPoints(ps)
  if path then
    for _, s in pairs(path.steps) do
      -- print("stepping:", s:toString())
      if not self:step(s) then
        local obst = self.pos:add(s)
        self.obstacles:add(obst, true)
        return self:goToPoints(ps)
      end
    end
    return true
  end
  return false
end

---Break the block at a certain position
---@param block Vec3
---@return boolean if block was broken
function Movement:breakBlock(block)
  local adjacent_points = {}
  for i, d in pairs(Directions) do
    adjacent_points[i] = block:add(d)
  end

  if not self:goToPoints(adjacent_points) then return false end
  local d = block:sub(self.pos)
  local broken = self:dig(d)
  if broken then
    self.obstacles:remove(block)
    return true
  end

  return false
end

function Movement:inspectBlock(block)
  local adjacent_points = {}
  for i, d in pairs(Directions) do
    adjacent_points[i] = block:add(d)
  end

  if not self:goToPoints(adjacent_points) then return false end
  local d = block:sub(self.pos)
  return self:inspect(d)
end

---Place block in specified slot at specified position
---@param pos Vec3
---@param slot number
function Movement:placeBlock(pos, slot)
  local adjacent_points = {}
  for i, d in pairs(Directions) do
    adjacent_points[i] = pos:add(d)
  end

  if not self:goToPoints(adjacent_points) then return false end
  local d = pos:sub(self.pos)
  local placed = self:place(d, slot)
  if placed then
    self.obstacles:add(pos, true)
    return true
  end

  return false
end

function Movement:place(d, slot)
  turtle.select(slot)
  if d.y == 1 then
    return turtle.placeUp()
  elseif d.y == -1 then
    return turtle.placeDown()
  else
    self:turn(d)
    return turtle.place()
  end
end

---Inspect in a specified direction
---@param d Vec3
---@return boolean blockPresent If there is a block above the turtle
---@return ccTweaked.turtle.inspectInfo|string info Info about the block or a message explaining that there is no block
function Movement:inspect(d)
  if d.y == 1 then
    return turtle.inspectUp()
  elseif d.y == -1 then
    return turtle.inspectDown()
  else
    self:turn(d)
    return turtle.inspect()
  end
end

function Movement:find(name)
  for _, d in pairs(Directions) do
    local success, info = self:inspect(d)
    if success and info.name == name then
      return d
    end
  end
end

function Movement:drop(d)
  if d.y == 1 then
    return turtle.dropUp()
  elseif d.y == -1 then
    return turtle.dropDown()
  else
    self:turn(d)
    return turtle.drop()
  end
end

---dig in a specified direction
---@param d Vec3
---@return boolean success If a block was broken
---@return string|nil errorMessage The reason no block was broken
function Movement:dig(d)
  if d.y == 1 then
    return turtle.digUp()
  elseif d.y == -1 then
    return turtle.digDown()
  else
    self:turn(d)
    return turtle.dig()
  end
end

---Vein mine a resource according to some predicate
---@param pred function
function Movement:veinMine(pred)
  local blockq = Queue:new()
  local inq = Space:new()

  while true do
    for _, d in pairs(Directions) do
      local blockPresent, info = self:inspect(d)
      if blockPresent and pred(info) and not inq:get(self.pos:add(d)) then
        print("found suitable block", self.pos:add(d):toString())
        blockq:pushs(self.pos:add(d))
        inq:add(self.pos:add(d), true)
      end
    end

    local nextBlock = blockq:pops()
    if nextBlock then
      self:breakBlock(nextBlock)
      self:step(nextBlock:sub(self.pos))
    else
      return
    end
  end
end

---@class Path
---@field steps table of steps
---@field source Vec3
---@field target Vec3
Path = {}
Path.__index = Path

---Create a new empty path
---@param source Vec3
---@return Path
function Path:new(source)
  local path = { steps = {}, source = source, target = source }
  setmetatable(path, Path)
  return path
end

function Path:addStep(s)
  self.target = self.target:add(s)
  self.steps[#self.steps + 1] = s
  return self
end

function Path:clone()
  local copy = {
    steps = { table.unpack(self.steps) },
    source = self.source,
    target = self.target
  }
  setmetatable(copy, Path)
  return copy
end

return Movement
