-- based on the algorithm presented by https://gist.github.com/Earthcomputer/41addf80c12d001dfa4391c3a0d03be8

Vec3 = require("linalg")
Directions = require("directions")
local mov = require("movement")

---@class Oak
---@param pos Vec3
Oak = {
  pos = Vec3:new(0, 0, 0),
  height_limit = 0,
  trunk_height = 0,
  branch_count_limit = 1
}
Oak.__index = Oak

Up = Vec3:new(0, 1, 0)
BranchSlope = 0.381
Phi = 1.618033989


function Oak:destroy()
  -- Destroy the trunk and count height
  self.trunk_height = 0
  mov:breakBlock(self.pos)
  mov:step(self.pos:sub(mov.pos))
  mov:dig(Up)
  while true do
    self.trunk_height = self.trunk_height + 1
    mov:step(Up)
    local success, block_above = mov:inspect(Up)
    if success and block_above and block_above.name == "minecraft:oak_log" then
      mov:dig(Up)
    else
      self.heigh_limit = Phi * self.trunk_height
      self.branch_limit_origin = self.pos:add(Vec3:new(0, self.heigh_limit * 0.5, 0))
      if self.heigh_limit > 11 then
        self.branch_count_limit = 2
      end
      break
    end
  end

  -- Move down the trunk and destroy branches (branches only spawn in the upper 80%)
  for _ = 1, self.trunk_height * 0.8 do
    local discovered_branches = 0
    -- Check adjacent_blocks for branches
    for _, d in pairs(Directions) do
      local _, branch_block = mov:inspect(d)
      if branch_block and branch_block.name == "minecraft:oak_log" then
        local branch_dir = d:add(Vec3:new(0, BranchSlope, 0))
        self.branches[#self.branches + 1] = { ystart = mov.pos.y - self.pos.y, d = branch_dir, blocks = {} }
        discovered_branches = discovered_branches + 1
      end
      if discovered_branches >= self.branch_count_limit then goto next_y_level end
    end


    -- Check diagonal blocks for branches
    -- TODO this could fail if the direction is obstructed
    -- TODO missing skip once no more branches can spawn at this y level
    for i = 1, 2 do
      local dir_checked = mov.dir
      mov:dig(mov.dir)
      mov:forward()
      mov:turnLeft()
      local _, left_block = mov:inspect(mov.dir)
      if left_block and left_block.name == "minecraft:oak_log" then
        local branch_dir = dir_checked:add(mov.dir):add(Vec3:new(0, BranchSlope, 0):scale(math.sqrt(2)))
        self.branches[#self.branches + 1] = { ystart = mov.pos.y - self.pos.y, d = branch_dir, blocks = {} }
        discovered_branches = discovered_branches + 1
      end
      mov:turnLeft()
      mov:turnLeft()
      local _, right_block = mov:inspect(mov.dir)
      if right_block and right_block.name == "minecraft:oak_log" then
        local branch_dir = dir_checked:add(mov.dir):add(Vec3:new(0, BranchSlope, 0):scale(math.sqrt(2)))
        self.branches[#self.branches + 1] = { ystart = mov.pos.y - self.pos.y, d = branch_dir, blocks = {} }
        discovered_branches = discovered_branches + 1
      end
      mov:turnRight()
      mov:forward()
    end

    ::next_y_level::
    mov:down()
  end
end
