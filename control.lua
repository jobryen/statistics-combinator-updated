-- Statistics Combinators Updated
-- Runtime logic for Factorio 2.1.

local STATISTICS_COMBINATOR_NAME = "statistics-combinator"
local POLLUTION_COMBINATOR_NAME = "pollution-combinator"
local SETTINGS_FRAME_NAME = "statistics_combinator_settings"
local LEGACY_SETTINGS_FRAME_NAME = "prod_combo_precision"
local PRECISION_DROPDOWN_NAME = "statistics_combinator_precision"
local MODE_SWITCH_NAME = "statistics_combinator_mode"
local BLUEPRINT_TAG_NAME = "statistics_combinator_updated"
local DEFAULT_PRECISION = defines.flow_precision_index.one_minute

local PRECISION_OPTIONS = {
  {
    label = {"statistics-combinator-gui.five-seconds"},
    index = defines.flow_precision_index.five_seconds
  },
  {
    label = {"statistics-combinator-gui.one-minute"},
    index = defines.flow_precision_index.one_minute
  },
  {
    label = {"statistics-combinator-gui.ten-minutes"},
    index = defines.flow_precision_index.ten_minutes
  },
  {
    label = {"statistics-combinator-gui.one-hour"},
    index = defines.flow_precision_index.one_hour
  },
  {
    label = {"statistics-combinator-gui.ten-hours"},
    index = defines.flow_precision_index.ten_hours
  },
  {
    label = {"statistics-combinator-gui.fifty-hours"},
    index = defines.flow_precision_index.fifty_hours
  },
  {
    label = {"statistics-combinator-gui.two-hundred-fifty-hours"},
    index = defines.flow_precision_index.two_hundred_fifty_hours
  },
  {
    label = {"statistics-combinator-gui.one-thousand-hours"},
    index = defines.flow_precision_index.one_thousand_hours
  }
}

local VALID_PRECISIONS = {}
for _, option in ipairs(PRECISION_OPTIONS) do
  VALID_PRECISIONS[option.index] = true
end

local function is_combinator(entity)
  return entity
    and entity.valid
    and (entity.name == STATISTICS_COMBINATOR_NAME
      or entity.name == POLLUTION_COMBINATOR_NAME)
end

local function init_storage()
  storage.combinators = storage.combinators or {}
end

local function ensure_section(entity, add_default_pollution_signal)
  local behavior = entity.get_or_create_control_behavior()
  if not behavior then return end

  if behavior.sections_count == 0 then
    behavior.add_section()
  end

  if add_default_pollution_signal and behavior.sections_count > 0 then
    local section = behavior.get_section(1)
    local first_slot = section and section.get_slot(1)
    if section and not (first_slot and first_slot.value) then
      section.set_slot(1, {
        value = {
          type = "virtual",
          name = "signal-P"
        },
        min = 0,
        max = 0
      })
    end
  end
end

local function normalise_data(entity, existing, tags)
  local data = existing or {}
  local saved = tags and tags[BLUEPRINT_TAG_NAME]

  data.entity = entity
  data.kind = entity.name == POLLUTION_COMBINATOR_NAME and "pollution" or "statistics"

  if saved and VALID_PRECISIONS[saved.precision] then
    data.precision = saved.precision
  elseif not VALID_PRECISIONS[data.precision] then
    data.precision = DEFAULT_PRECISION
  end

  if data.kind == "statistics" then
    if saved and (saved.category == "input" or saved.category == "output") then
      data.category = saved.category
    elseif data.category ~= "input" and data.category ~= "output" then
      data.category = "input"
    end
  else
    data.category = "input"
  end

  return data
end

local function register_combinator(entity, tags)
  if not is_combinator(entity) then return end

  init_storage()
  local unit_number = entity.unit_number
  local existing = storage.combinators[unit_number]
  storage.combinators[unit_number] = normalise_data(entity, existing, tags)
  ensure_section(entity, entity.name == POLLUTION_COMBINATOR_NAME and not existing)
end

local function register_existing_combinators()
  init_storage()

  for unit_number, data in pairs(storage.combinators) do
    if not (data.entity and data.entity.valid) then
      storage.combinators[unit_number] = nil
    end
  end

  for _, surface in pairs(game.surfaces) do
    local entities = surface.find_entities_filtered{
      name = {STATISTICS_COMBINATOR_NAME, POLLUTION_COMBINATOR_NAME}
    }
    for _, entity in pairs(entities) do
      register_combinator(entity)
    end
  end
end

local function destroy_settings_gui(player)
  if not (player and player.valid) then return end
  local frame = player.gui.relative[SETTINGS_FRAME_NAME]
  if frame then frame.destroy() end
  local legacy_frame = player.gui.relative[LEGACY_SETTINGS_FRAME_NAME]
  if legacy_frame then legacy_frame.destroy() end
end

script.on_init(function()
  init_storage()
  register_existing_combinators()
end)

script.on_configuration_changed(function()
  init_storage()
  register_existing_combinators()

  -- Old relative GUIs can survive a mod update. Remove them so a normal
  -- constant combinator can never inherit this mod's controls.
  for _, player in pairs(game.players) do
    destroy_settings_gui(player)
  end
end)

local build_events = {
  defines.events.on_built_entity,
  defines.events.on_robot_built_entity,
  defines.events.script_raised_built,
  defines.events.script_raised_revive
}

if defines.events.on_space_platform_built_entity then
  table.insert(build_events, defines.events.on_space_platform_built_entity)
end

script.on_event(build_events, function(event)
  local entity = event.entity or event.created_entity
  register_combinator(entity, event.tags)
end)

script.on_event(defines.events.on_entity_cloned, function(event)
  local destination = event.destination
  if not is_combinator(destination) then return end

  local source_data = event.source
    and event.source.valid
    and storage.combinators[event.source.unit_number]
  local tags
  if source_data then
    tags = {
      [BLUEPRINT_TAG_NAME] = {
        precision = source_data.precision,
        category = source_data.category
      }
    }
  end
  register_combinator(destination, tags)
end)

local removal_events = {
  defines.events.on_pre_player_mined_item,
  defines.events.on_robot_pre_mined,
  defines.events.on_entity_died,
  defines.events.script_raised_destroy
}

script.on_event(removal_events, function(event)
  local entity = event.entity
  if entity and entity.unit_number and storage.combinators then
    storage.combinators[entity.unit_number] = nil
  end
end)

script.on_event(defines.events.on_entity_settings_pasted, function(event)
  if not is_combinator(event.destination) then return end

  register_combinator(event.destination)
  local source_data = is_combinator(event.source)
    and storage.combinators[event.source.unit_number]
  local destination_data = storage.combinators[event.destination.unit_number]
  if not (source_data and destination_data) then return end

  destination_data.precision = source_data.precision
  if destination_data.kind == "statistics" and source_data.kind == "statistics" then
    destination_data.category = source_data.category
  end
end)

-- Save the script-owned mode and interval in blueprints.
script.on_event(defines.events.on_player_setup_blueprint, function(event)
  local blueprint = event.stack or event.record
  if not blueprint then return end

  local mapping = event.mapping.get()
  for blueprint_index, entity in pairs(mapping) do
    if is_combinator(entity) then
      local data = storage.combinators[entity.unit_number]
      if data then
        blueprint.set_blueprint_entity_tag(
          blueprint_index,
          BLUEPRINT_TAG_NAME,
          {
            precision = data.precision,
            category = data.category
          }
        )
      end
    end
  end
end)

local function precision_selected_index(precision)
  for index, option in ipairs(PRECISION_OPTIONS) do
    if option.index == precision then return index end
  end
  return 2
end

script.on_event(defines.events.on_gui_opened, function(event)
  local player = game.get_player(event.player_index)
  if not player then return end

  -- Always clean up first. In particular, opening a vanilla constant
  -- combinator must not leave this mod's relative GUI visible.
  destroy_settings_gui(player)

  if event.gui_type ~= defines.gui_type.entity or not is_combinator(event.entity) then
    return
  end

  local entity = event.entity
  register_combinator(entity)
  local data = storage.combinators[entity.unit_number]

  local frame = player.gui.relative.add{
    type = "frame",
    name = SETTINGS_FRAME_NAME,
    anchor = {
      gui = defines.relative_gui_type.constant_combinator_gui,
      position = defines.relative_gui_position.bottom,
      name = entity.name
    },
    caption = {"statistics-combinator-gui.settings"},
    direction = "vertical"
  }

  if data.kind == "statistics" then
    frame.add{
      type = "switch",
      name = MODE_SWITCH_NAME,
      left_label_caption = {"statistics-combinator-gui.production"},
      right_label_caption = {"statistics-combinator-gui.consumption"},
      switch_state = data.category == "output" and "right" or "left",
      allow_none_state = false,
      tags = {unit_number = entity.unit_number}
    }
  end

  local flow = frame.add{
    type = "flow",
    direction = "horizontal"
  }
  flow.add{
    type = "label",
    caption = {"statistics-combinator-gui.time-interval"}
  }
  local dropdown = flow.add{
    type = "drop-down",
    name = PRECISION_DROPDOWN_NAME,
    items = (function()
      local items = {}
      for _, option in ipairs(PRECISION_OPTIONS) do
        table.insert(items, option.label)
      end
      return items
    end)(),
    selected_index = precision_selected_index(data.precision),
    tags = {unit_number = entity.unit_number}
  }
  dropdown.style.minimal_width = 150
end)

script.on_event(defines.events.on_gui_closed, function(event)
  local player = game.get_player(event.player_index)
  destroy_settings_gui(player)
end)

script.on_event(defines.events.on_gui_selection_state_changed, function(event)
  local element = event.element
  if not (element and element.valid and element.name == PRECISION_DROPDOWN_NAME) then
    return
  end

  local data = storage.combinators[element.tags.unit_number]
  local option = PRECISION_OPTIONS[element.selected_index]
  if data and option then
    data.precision = option.index
  end
end)

script.on_event(defines.events.on_gui_switch_state_changed, function(event)
  local element = event.element
  if not (element and element.valid and element.name == MODE_SWITCH_NAME) then
    return
  end

  local data = storage.combinators[element.tags.unit_number]
  if data and data.kind == "statistics" then
    data.category = element.switch_state == "right" and "output" or "input"
  end
end)

local function update_slot(section, slot_index, count)
  local slot = section.get_slot(slot_index)
  if not (slot and slot.value and slot.value.name) then return end

  local signal = slot.value
  signal.comparator = nil
  signal.quality = signal.quality or "normal"
  slot.value = signal
  slot.min = count
  slot.max = count
  section.set_slot(slot_index, slot)
end

local function statistics_count(entity, signal, category, precision)
  if signal.type == nil or signal.type == "item" then
    local statistics = entity.force.get_item_production_statistics(entity.surface)
    local name = signal.name
    if signal.quality and signal.quality ~= "normal" then
      name = {
        type = "item",
        name = signal.name,
        quality = signal.quality
      }
    end
    return statistics.get_flow_count{
      name = name,
      category = category,
      precision_index = precision,
      count = true
    } or 0
  elseif signal.type == "fluid" then
    local statistics = entity.force.get_fluid_production_statistics(entity.surface)
    return statistics.get_flow_count{
      name = signal.name,
      category = category,
      precision_index = precision,
      count = true
    } or 0
  end
  return 0
end

local function created_pollution(surface, precision)
  local statistics = game.get_pollution_statistics(surface)
  local total = 0

  -- Pollution statistics are keyed by the entity prototype that emitted it.
  -- Positive flows are stored in the input category, so summing these gives
  -- created pollution without subtracting pollution absorbed by terrain,
  -- trees, or other consumers.
  for entity_name in pairs(statistics.input_counts) do
    total = total + (statistics.get_flow_count{
      name = entity_name,
      category = "input",
      precision_index = precision,
      count = true
    } or 0)
  end

  return total
end

script.on_nth_tick(60, function()
  for unit_number, data in pairs(storage.combinators) do
    local entity = data.entity
    if not is_combinator(entity) then
      storage.combinators[unit_number] = nil
    else
      local behavior = entity.get_control_behavior()
      if behavior then
        local precision = VALID_PRECISIONS[data.precision]
          and data.precision
          or DEFAULT_PRECISION
        local pollution_count
        if data.kind == "pollution" then
          pollution_count = created_pollution(entity.surface, precision)
        end

        for section_index = 1, behavior.sections_count do
          local section = behavior.get_section(section_index)
          if section and section.is_manual then
            for slot_index = 1, section.filters_count do
              local slot = section.get_slot(slot_index)
              if slot and slot.value and slot.value.name then
                local count
                if data.kind == "pollution" then
                  count = pollution_count
                else
                  count = statistics_count(
                    entity,
                    slot.value,
                    data.category,
                    precision
                  )
                end
                update_slot(section, slot_index, math.floor(count))
              end
            end
          end
        end
      end
    end
  end
end)
