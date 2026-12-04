local base_entity = data.raw["constant-combinator"]["constant-combinator"]
local base_item = data.raw.item["constant-combinator"]
local pyanodons_enabled = mods["pycoalprocessing"] ~= nil

local function combinator_entity(name, sprite)
  local entity = table.deepcopy(base_entity)
  entity.name = name
  entity.minable.result = name
  entity.sprites = {
    layers = {
      {
        filename = sprite,
        width = 114,
        height = 102,
        scale = 0.5,
        shift = util.by_pixel(0, 5)
      },
      {
        filename = "__base__/graphics/entity/combinator/constant-combinator-shadow.png",
        width = 98,
        height = 66,
        scale = 0.5,
        shift = util.by_pixel(9.5, 5.5),
        draw_as_shadow = true
      }
    }
  }
  return entity
end

local function combinator_item(name, icon, order)
  local item = table.deepcopy(base_item)
  item.name = name
  item.place_result = name
  item.order = order
  item.icon = nil
  item.icon_size = nil
  item.icons = {
    {
      icon = icon,
      icon_size = 64
    }
  }
  return item
end

local function combinator_recipe(name, advanced_circuits, electronic_circuits)
  local ingredients
  if pyanodons_enabled then
    -- Keep the recipes within the Py1 era. Advanced circuits are much later
    -- in Pyanodons and would defeat the early science unlock.
    ingredients = {
      {type = "item", name = "copper-cable", amount = 5},
      {type = "item", name = "constant-combinator", amount = 2},
      {type = "item", name = "electronic-circuit", amount = 5}
    }
  else
    ingredients = {
      {type = "item", name = "copper-cable", amount = 5},
      {type = "item", name = "constant-combinator", amount = 2},
      {type = "item", name = "advanced-circuit", amount = advanced_circuits},
      {type = "item", name = "electronic-circuit", amount = electronic_circuits}
    }
  end

  return {
    type = "recipe",
    name = name,
    energy_required = 0.5,
    ingredients = ingredients,
    results = {
      {type = "item", name = name, amount = 1}
    },
    enabled = false
  }
end

local technology_prerequisites = {
  "advanced-circuit",
  "lamp",
  "advanced-combinators"
}
local technology_ingredients = {
  {"automation-science-pack", 1},
  {"logistic-science-pack", 1},
  {"chemical-science-pack", 1}
}
local technology_count = 100

if pyanodons_enabled then
  technology_prerequisites = {}
  if data.raw.technology["py-science-pack-mk01"] then
    technology_prerequisites = {"py-science-pack-mk01"}
  end
  technology_ingredients = {
    {"automation-science-pack", 1},
    {"py-science-pack-1", 1}
  }
  technology_count = 50
end

data:extend{
  combinator_entity(
    "statistics-combinator",
    "__statistics-combinator-updated__/graphics/production-combinator.png"
  ),
  combinator_entity(
    "pollution-combinator",
    "__statistics-combinator-updated__/graphics/consumption-combinator.png"
  ),
  combinator_item(
    "statistics-combinator",
    "__statistics-combinator-updated__/graphics/production-combinator-icon.png",
    "c[combinators]-c[constant-combinator]-a[statistics-combinator]"
  ),
  combinator_item(
    "pollution-combinator",
    "__statistics-combinator-updated__/graphics/consumption-combinator-icon.png",
    "c[combinators]-c[constant-combinator]-b[pollution-combinator]"
  ),
  combinator_recipe("statistics-combinator", 3, 3),
  combinator_recipe("pollution-combinator", 2, 4),
  {
    type = "technology",
    name = "statistics-combinator",
    prerequisites = technology_prerequisites,
    icon = "__statistics-combinator-updated__/graphics/technology.png",
    icon_size = 1024,
    order = "a-h-d-a",
    effects = {
      {type = "unlock-recipe", recipe = "statistics-combinator"},
      {type = "unlock-recipe", recipe = "pollution-combinator"}
    },
    unit = {
      time = 30,
      count = technology_count,
      ingredients = technology_ingredients
    }
  }
}
