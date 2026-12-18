-- Um peixe atravessa oito segundos de água. Não depende de relógio real.

local shoal = require("shoal")

local fish = { x = 4, phase = 0 }
local clip = shoal.par({
  shoal.tween(fish, { x = 36 }, 8, "smooth"),
  shoal.tween(fish, { phase = math.pi * 2 }, 8, "linear"),
})

local play = shoal.play(clip)
local width = 46
local body = "><>"

for _ = 1, 9 do
  local row = {}
  for column = 1, width do
    local h = math.sin(fish.phase + column * 0.55)
    if h > 0.15 then
      row[column] = "~"
    else
      row[column] = "-"
    end
  end
  local origin = math.floor(fish.x + 0.5)
  for at = origin - 1, origin + #body do
    if at >= 1 and at <= width then
      row[at] = " "
    end
  end
  for g = 1, #body do
    local at = origin + g - 1
    if at >= 1 and at <= width then
      row[at] = body:sub(g, g)
    end
  end
  print(table.concat(row))
  play:step(1)
end
