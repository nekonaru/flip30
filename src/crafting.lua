-- src/crafting.lua
-- In-game rule crafting: combine a condition and an effect into a rule table.

local crafting = {}

crafting.conditions = {
  {
    id = "always",
    name = "SELALU",
    check = function(ctx)
      return true
    end,
  },
  {
    id = "low_life",
    name = "NYAWA SEDIKIT",
    check = function(ctx)
      return ctx.game ~= nil and (ctx.game.lives or 3) <= 1
    end,
  },
  {
    id = "high_combo",
    name = "COMBO TINGGI",
    check = function(ctx)
      return ctx.game ~= nil and (ctx.game.combo or 0) >= 8
    end,
  },
  {
    id = "late",
    name = "MENIT AKHIR",
    check = function(ctx)
      return (ctx.world.elapsed or 0) >= 120
    end,
  },
}

crafting.effects = {
  {
    id = "fast",
    name = "CEPAT",
    apply = function(w)
      w.speed_mul = 2
    end,
    revert = function(w)
      w.speed_mul = 1
    end,
  },
  {
    id = "slow",
    name = "LAMBAT",
    apply = function(w)
      w.speed_mul = 0.5
    end,
    revert = function(w)
      w.speed_mul = 1
    end,
  },
  {
    id = "double",
    name = "SKOR 2X",
    apply = function(w)
      w.score_mul = 2
    end,
    revert = function(w)
      w.score_mul = 1
    end,
  },
  {
    id = "magnet",
    name = "MAGNET",
    apply = function(w)
      w.magnet = true
    end,
    revert = function(w)
      w.magnet = false
    end,
  },
  {
    id = "ghost",
    name = "HANTU",
    apply = function(w)
      w.alpha = 0.35
    end,
    revert = function(w)
      w.alpha = 1
    end,
  },
}

function crafting.compile(condition_id, effect_id)
  local effect = nil
  local condition = nil
  for _, e in ipairs(crafting.effects) do
    if e.id == effect_id then
      effect = e
      break
    end
  end
  for _, c in ipairs(crafting.conditions) do
    if c.id == condition_id then
      condition = c
      break
    end
  end
  if not effect or not condition then
    return nil
  end
  local applied = false
  local function sync(ctx)
    local want = condition.check(ctx)
    if want and not applied then
      effect.apply(ctx.world)
      applied = true
    elseif not want and applied then
      effect.revert(ctx.world)
      applied = false
    end
  end
  return {
    name = "BUATAN",
    tags = { "craft" },
    hint = "Aturan buatan: " .. condition.name,
    apply = function(ctx)
      sync(ctx)
    end,
    update = function(ctx, dt)
      sync(ctx)
    end,
    revert = function(ctx)
      if applied then
        effect.revert(ctx.world)
        applied = false
      end
    end,
  }
end

return crafting
