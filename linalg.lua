---@class Vec3
---@field x integer
---@field y integer
---@field z integer
Vec3 = {}
Vec3.__index = Vec3

---Create a new 3d Vector
---@param x number
---@param y number
---@param z number
---@return Vec3
function Vec3:new(x, y, z)
  local vec = { x = x, y = y, z = z }
  setmetatable(vec, Vec3)
  return vec
end

function Vec3:__eq(v)
  return self.x == v.x and self.y == v.y and self.z == v.z
end

---Addition of two vectors
---@param vec Vec3
---@return Vec3
function Vec3:add(vec)
  return Vec3:new(self.x + vec.x, self.y + vec.y, self.z + vec.z)
end

---calculate the difference between two vectors
---@param vec Vec3
---@return Vec3
function Vec3:sub(vec)
  return Vec3:new(self.x - vec.x, self.y - vec.y, self.z - vec.z)
end

function Vec3:scale(k)
  return Vec3:new(self.x * k, self.y * k, self.z * k)
end

function Vec3:toString()
  return "(" .. self.x .. ", " .. self.y .. ", " .. self.z .. ")"
end

---Calculate the euclidean length of the vector
---@return number
function Vec3:length()
  return math.sqrt(math.pow(self.x, 2) + math.pow(self.y, 2) + math.pow(self.z, 2))
end

---Returns the manhatten distance for two points in 3d space
---@param p Vec3
---@return integer
function Vec3:manhatten(p)
  return math.abs(p.x - self.x) + math.abs(p.y - self.y) + math.abs(p.z - self.z)
end

---Returns the euclidean length for two points in 3d space
---@param p Vec3
---@return number
function Vec3:euclidean(p)
  return math.sqrt(math.pow(p.x - self.x, 2) + math.pow(p.y - self.y, 2) + math.pow(p.z - self.z, 2))
end

---Get the closest Point from a list of points
---@param ps table
---@return number, number index of the closest Point and the distance
function Vec3:closestPoint(ps)
  local min_idx
  local min_dist = math.huge
  for i, p in pairs(ps) do
    local d = self:manhatten(p)
    if d < min_dist then
      min_idx = i
      min_dist = d
    end
  end
  return min_idx, min_dist
end

return Vec3
