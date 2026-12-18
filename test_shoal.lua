local shoal = require("shoal")

local fails = 0

local function near(name, got, want)
  if math.abs(got - want) > 1e-6 then
    fails = fails + 1
    io.stderr:write(string.format("%s: got %.6f want %.6f\n", name, got, want))
  end
end

local function same(name, got, want)
  if got ~= want then
    fails = fails + 1
    io.stderr:write(string.format("%s: got %s want %s\n", name, tostring(got), tostring(want)))
  end
end

do
  local spot = { x = 0 }
  local play = shoal.play(shoal.tween(spot, { x = 10 }, 1, "linear"))
  play:step(0.5)
  near("linear halfway", spot.x, 5)
  play:step(0.5)
  near("linear end", spot.x, 10)
end

do
  local spot = { x = 0 }
  local play = shoal.play(shoal.tween(spot, { x = 10 }, 1, "out"))
  play:step(0.5)
  near("out halfway", spot.x, 7.5)
end

do
  local spot = { x = 0 }
  local clip = shoal.seq({
    shoal.tween(spot, { x = 10 }, 1, "linear"),
    shoal.tween(spot, { x = 0 }, 1, "linear"),
  })
  local play = shoal.play(clip)
  play:step(1)
  near("seq holds the arrival", spot.x, 10)
  play:step(0.5)
  near("seq second tween saw the arrival", spot.x, 5)
  play:step(0.5)
  near("seq finished", spot.x, 0)
end

do
  local spot = { x = 0, y = 0 }
  local clip = shoal.par({
    shoal.tween(spot, { x = 10 }, 2, "linear"),
    shoal.tween(spot, { y = 4 }, 1, "linear"),
  })
  local play = shoal.play(clip)
  play:step(1)
  near("par x", spot.x, 5)
  near("par y done", spot.y, 4)
  same("par still running", play.done, false)
  play:step(1)
  same("par done", play.done, true)
  near("par x end", spot.x, 10)
end

do
  local hits = 0
  local spot = { x = 0 }
  local clip = shoal.seq({
    shoal.wait(1),
    shoal.call(function() hits = hits + 1 end),
    shoal.tween(spot, { x = 8 }, 1, "linear"),
  })
  local play = shoal.play(clip)
  play:step(0.4)
  same("call waits", hits, 0)
  near("tween waits", spot.x, 0)
  play:step(0.6)
  same("call once", hits, 1)
  play:step(2)
  same("call stays once", hits, 1)
  near("tween after wait", spot.x, 8)
end

if fails > 0 then
  io.stderr:write(fails .. " failed\n")
  os.exit(1)
end

print("ok")
