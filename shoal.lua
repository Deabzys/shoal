-- shoal: uma linha do tempo pequena.
--
-- Um clipe tem duração e sample(tempo_local). tempo_local é em segundos,
-- a partir do começo daquele clipe.
--
-- O tween lê o valor de partida na primeira vez que é amostrado, não na
-- hora em que o clipe é montado. Por isso uma sequência funciona: o clipe
-- anterior já foi amostrado até o fim quando o próximo acorda.
--
-- sample anda para a frente. call dispara uma vez e não desfaz.

local shoal = {}

shoal.ease = {
  linear = function(t) return t end,
  smooth = function(t) return t * t * (3 - 2 * t) end,
  ["in"] = function(t) return t * t end,
  out = function(t) return 1 - (1 - t) * (1 - t) end,
}

local function clamp01(t)
  if t < 0 then return 0 end
  if t > 1 then return 1 end
  return t
end

local function resolve_ease(ease)
  if type(ease) == "function" then return ease end
  local fn = shoal.ease[ease or "smooth"]
  if not fn then
    error("ease desconhecida: " .. tostring(ease))
  end
  return fn
end

function shoal.tween(target, goals, duration, ease)
  duration = duration or 0
  local ease_fn = resolve_ease(ease)
  local captured = false
  local start = {}
  return {
    duration = duration,
    sample = function(_, time)
      if not captured then
        captured = true
        for key in pairs(goals) do
          start[key] = target[key] or 0
        end
      end
      local u = duration <= 0 and 1 or clamp01(time / duration)
      local e = ease_fn(u)
      for key, goal in pairs(goals) do
        target[key] = start[key] + (goal - start[key]) * e
      end
    end,
  }
end

function shoal.wait(seconds)
  return {
    duration = seconds or 0,
    sample = function() end,
  }
end

function shoal.call(fn)
  local fired = false
  return {
    duration = 0,
    sample = function()
      if not fired then
        fired = true
        fn()
      end
    end,
  }
end

function shoal.seq(parts)
  local spans = {}
  local total = 0
  for i, clip in ipairs(parts) do
    spans[i] = { clip = clip, at = total }
    total = total + clip.duration
  end
  return {
    duration = total,
    sample = function(_, time)
      for _, span in ipairs(spans) do
        if time >= span.at then
          local local_t = time - span.at
          if local_t > span.clip.duration then
            local_t = span.clip.duration
          end
          span.clip:sample(local_t)
        end
      end
    end,
  }
end

function shoal.par(parts)
  local total = 0
  for _, clip in ipairs(parts) do
    if clip.duration > total then
      total = clip.duration
    end
  end
  return {
    duration = total,
    sample = function(_, time)
      for _, clip in ipairs(parts) do
        local local_t = time
        if local_t > clip.duration then
          local_t = clip.duration
        end
        clip:sample(local_t)
      end
    end,
  }
end

function shoal.play(clip)
  local state = {
    time = 0,
    done = clip.duration <= 0,
  }
  function state:step(dt)
    if self.done then
      clip:sample(clip.duration)
      return
    end
    self.time = self.time + (dt or 0)
    if self.time >= clip.duration then
      self.time = clip.duration
      self.done = true
    end
    clip:sample(self.time)
  end
  clip:sample(0)
  if clip.duration <= 0 then
    state.done = true
  end
  return state
end

return shoal
