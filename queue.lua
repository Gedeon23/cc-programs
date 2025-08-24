---@class Queue
---@field last integer
Queue = {}
Queue.__index = Queue

---Creates a new queue
---@return Queue
function Queue:new()
  local q = { first = 0, last = -1 }
  setmetatable(q, Queue)
  return q
end

---insert an Element e at the start of the queue
---@param e any
function Queue:pushs(e)
  self.first = self.first - 1
  self[self.first] = e
end

---insert an Element e at the end of the queue
---@param e any
function Queue:pushe(e)
  self.last = self.last + 1
  self[self.last] = e
end

---pop Element from the start of the queue
---@return any | nil if no element is in the queue
function Queue:pops()
  if self.first > self.last then return nil end

  local elem = self[self.first]
  self[self.first] = nil
  self.first = self.first + 1
  return elem
end

---pop element from the end of the queue
---@return any | nil if queue is empty
function Queue:pope()
  if self.first > self.last then return nil end

  local elem = self[self.last]
  self[self.last] = nil
  self.last = self.last - 1
  return elem
end

return Queue
