display.setStatusBar(display.HiddenStatusBar)
math.randomseed(42)

local world = {
  width = display.contentWidth,
  height = display.contentHeight
}

local agents = {}
local obstacles = {}
local tick = 0
local logPath = system.pathForFile("solar2d_ai_observations.jsonl", system.DocumentsDirectory)
local logFile = io.open(logPath, "w")

local function point()
  return {
    x = math.random(60, world.width - 60),
    y = math.random(60, world.height - 60)
  }
end

local function distance(a, b)
  local dx = a.x - b.x
  local dy = a.y - b.y
  return math.sqrt(dx * dx + dy * dy)
end

local function encode(record)
  local parts = {}
  for key, value in pairs(record) do
    local encodedValue = type(value) == "string" and string.format("%q", value) or tostring(value)
    parts[#parts + 1] = string.format("%q:%s", key, encodedValue)
  end
  return "{" .. table.concat(parts, ",") .. "}"
end

local function writeRecord(record)
  if logFile then
    logFile:write(encode(record) .. "\n")
    if tick % 120 == 0 then
      logFile:flush()
    end
  end
end

local background = display.newRect(display.contentCenterX, display.contentCenterY, world.width, world.height)
background:setFillColor(0.015, 0.02, 0.045)

local title = display.newText({
  text = "Solar2D AI Training Sim - tap to add curriculum obstacles",
  x = display.contentCenterX,
  y = 28,
  font = native.systemFontBold,
  fontSize = 22
})
title:setFillColor(0.45, 0.9, 1)

local function spawnObstacle(x, y, radius)
  local obstacle = {
    x = x or math.random(120, world.width - 120),
    y = y or math.random(110, world.height - 110),
    radius = radius or math.random(20, 46)
  }
  obstacle.shape = display.newCircle(obstacle.x, obstacle.y, obstacle.radius)
  obstacle.shape:setFillColor(0.9, 0.28, 0.18, 0.85)
  obstacles[#obstacles + 1] = obstacle
end

local function spawnAgent(id)
  local start = point()
  local goal = point()
  local agent = {
    id = id,
    x = start.x,
    y = start.y,
    vx = 0,
    vy = 0,
    goal = goal,
    rewardTotal = 0,
    collisions = 0
  }
  agent.goalShape = display.newCircle(goal.x, goal.y, 18)
  agent.goalShape:setFillColor(0.25, 0.95, 0.55, 0.42)
  agent.shape = display.newCircle(start.x, start.y, 12)
  agent.shape:setFillColor(0.24, 0.62, 1.0)
  agents[#agents + 1] = agent
end

for i = 1, 11 do
  spawnObstacle()
end

for i = 1, 9 do
  spawnAgent(i)
end

local function updateAgent(agent)
  local dx = agent.goal.x - agent.x
  local dy = agent.goal.y - agent.y
  local goalDistance = math.max(math.sqrt(dx * dx + dy * dy), 0.001)
  local ax = dx / goalDistance
  local ay = dy / goalDistance
  local collision = false

  for _, obstacle in ipairs(obstacles) do
    local odx = agent.x - obstacle.x
    local ody = agent.y - obstacle.y
    local d = math.max(math.sqrt(odx * odx + ody * ody), 0.001)
    if d < obstacle.radius + 12 then
      collision = true
      agent.collisions = agent.collisions + 1
    end
    if d < obstacle.radius + 70 then
      ax = ax + (odx / d) * 1.7
      ay = ay + (ody / d) * 1.7
    end
  end

  agent.vx = agent.vx * 0.9 + ax * 2.8
  agent.vy = agent.vy * 0.9 + ay * 2.8
  agent.x = math.max(20, math.min(world.width - 20, agent.x + agent.vx))
  agent.y = math.max(48, math.min(world.height - 20, agent.y + agent.vy))

  goalDistance = distance(agent, agent.goal)
  local reward = -goalDistance / 1500
  if collision then
    reward = reward - 1.0
  end
  if goalDistance < 24 then
    reward = reward + 5.0
    agent.goal = point()
    agent.goalShape.x = agent.goal.x
    agent.goalShape.y = agent.goal.y
  end

  agent.rewardTotal = agent.rewardTotal + reward
  agent.shape.x = agent.x
  agent.shape.y = agent.y

  writeRecord({
    tick = tick,
    agent_id = agent.id,
    x = math.floor(agent.x * 100) / 100,
    y = math.floor(agent.y * 100) / 100,
    vx = math.floor(agent.vx * 100) / 100,
    vy = math.floor(agent.vy * 100) / 100,
    goal_x = math.floor(agent.goal.x * 100) / 100,
    goal_y = math.floor(agent.goal.y * 100) / 100,
    distance_to_goal = math.floor(goalDistance * 100) / 100,
    collision = collision,
    reward = math.floor(reward * 10000) / 10000,
    reward_total = math.floor(agent.rewardTotal * 10000) / 10000
  })
end

local function enterFrame()
  tick = tick + 1
  for _, agent in ipairs(agents) do
    updateAgent(agent)
  end
end

Runtime:addEventListener("enterFrame", enterFrame)

background:addEventListener("tap", function(event)
  spawnObstacle(event.x, event.y, math.random(18, 42))
  return true
end)

Runtime:addEventListener("system", function(event)
  if event.type == "applicationExit" and logFile then
    logFile:close()
  end
end)

print("Writing AI observations to " .. tostring(logPath))

