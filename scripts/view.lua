-- 4.0.1: where the souls go. The settings popup's Souls Placement switch puts
-- them along the bottom of the map (the way it's always been) or down its
-- right side. The map area is a named sub-layout (ts2_main, and ts2_main_wide
-- for a wide window); loading layouts/parts/main_<side>.json replaces it.
local VIEW_STATE = "horizontal"          -- what tracker.json starts with
function ts2_sync_view()
  local ok, err = pcall(function()
    local o = Tracker:FindObjectForCode("set_souls_horizontal")
    local side = (o and o.CurrentStage == 1) and "vertical" or "horizontal"
    if side == VIEW_STATE then return end
    VIEW_STATE = side
    local file = "layouts/parts/main_" .. side .. ".json"
    local loaded = Tracker:AddLayouts(file)
    print("[TS2] layout " .. file .. (loaded == false and " FAILED to load" or ""))
  end)
  if not ok then print("[TS2] souls placement error: " .. tostring(err)) end
end
if ScriptHost and ScriptHost.AddWatchForCode then
  for _, c in ipairs({ "set_souls_horizontal", "set_souls_vertical" }) do
    ScriptHost:AddWatchForCode("ts2_view_" .. c, c, function() ts2_sync_view() end)
  end
end
