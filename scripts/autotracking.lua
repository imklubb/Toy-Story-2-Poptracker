-- Toy Story 2 (Archipelago) auto-tracking
-- Reads slot_data (the player's YAML options) on connect and fills the Settings
-- tab, auto-fills received items onto the bar, and wires the autotab bridge.
-- Loaded from init.lua only when the active variant has the "ap" flag.
if not Archipelago then return end

-- AP item name -> tracker item code (generated from the apworld item list)
local AP_ITEM_TO_CODE = {
  ["Airport Infiltration Unlock"] = "unlock_airport_infiltration",
  ["Al's Penthouse Unlock"] = "unlock_als_penthouse",
  ["Al's Space Land Unlock"] = "unlock_als_space_land",
  ["Al's Toy Barn Unlock"] = "unlock_als_toy_barn",
  ["Alien"] = "alien",
  ["Alleys and Gullies Unlock"] = "unlock_alleys_and_gullies",
  ["Andy's House Unlock"] = "unlock_andys_house",
  ["Andy's Neighborhood Unlock"] = "unlock_andys_neighborhood",
  ["Bombs Away! Unlock"] = "unlock_bombs_away",
  ["Chick"] = "chick",
  ["Coin Bundle - Airport Infiltration"] = "coin_airport_infiltration",
  ["Coin Bundle - Al's Penthouse"] = "coin_als_penthouse",
  ["Coin Bundle - Al's Space Land"] = "coin_als_space_land",
  ["Coin Bundle - Al's Toy Barn"] = "coin_als_toy_barn",
  ["Coin Bundle - Alleys and Gullies"] = "coin_alleys_and_gullies",
  ["Coin Bundle - Andy's House"] = "coin_andys_house",
  ["Coin Bundle - Andy's Neighborhood"] = "coin_andys_neighborhood",
  ["Coin Bundle - Construction Yard"] = "coin_construction_yard",
  ["Coin Bundle - Elevator Hop"] = "coin_elevator_hop",
  ["Coin Bundle - Tarmac Trouble"] = "coin_tarmac_trouble",
  ["Construction Yard Unlock"] = "unlock_construction_yard",
  ["Cosmic Shield - Al's Penthouse"] = "gadget_als_penthouse_cosmic_shield",
  ["Cosmic Shield - Al's Space Land"] = "gadget_als_space_land_cosmic_shield",
  ["Cosmic Shield - Andy's House"] = "gadget_andys_house_cosmic_shield",
  ["Critter"] = "critter",
  ["Disc Launcher - Al's Toy Barn"] = "gadget_als_toy_barn_disc_launcher",
  ["Disc Launcher - Alleys and Gullies"] = "gadget_alleys_and_gullies_disc_launcher",
  ["Disc Launcher - Construction Yard"] = "gadget_construction_yard_disc_launcher",
  ["Double Jump"] = "double_jump",
  ["Duck"] = "duck",
  ["Elevator Hop Unlock"] = "unlock_elevator_hop",
  ["Final Showdown Ticket"] = "final_showdown_ticket",
  ["Final Showdown Unlock"] = "unlock_final_showdown",
  ["Mission Star"] = "mission_star",
  ["Progressive Battery Capacity"] = "battery_capacity",
  ["Grappling Hook - Alleys and Gullies"] = "gadget_alleys_and_gullies_grappling_hook",
  ["Grappling Hook - Elevator Hop"] = "gadget_elevator_hop_grappling_hook",
  ["Hover Boots - Airport Infiltration"] = "gadget_airport_infiltration_hover_boots",
  ["Hover Boots - Al's Toy Barn"] = "gadget_als_toy_barn_hover_boots",
  ["Ledge Grab"] = "ledge_grab",
  ["Luggage"] = "luggage",
  ["Missing Arm"] = "missing_arm",
  ["Missing Ear"] = "missing_ear",
  ["Missing Eye"] = "missing_eye",
  ["Missing Foot"] = "missing_foot",
  ["Missing Mouth"] = "missing_mouth",
  ["Mouse"] = "mouse",
  ["Passenger Tike"] = "passenger_tike",
  ["Pizza Planet Token"] = "pizza_planet_token",
  ["Pole Climb"] = "pole_climb",
  ["Pole Vault"] = "pole_vault",
  ["Progressive Laser"] = "laser",
  ["Push"] = "push",
  ["Rocket Boots - Al's Toy Barn"] = "gadget_als_toy_barn_rocket_boots",
  ["Rocket Boots - Alleys and Gullies"] = "gadget_alleys_and_gullies_rocket_boots",
  ["Rocket Boots - Andy's Neighborhood"] = "gadget_andys_neighborhood_rocket_boots",
  ["Rocket Boots - Tarmac Trouble"] = "gadget_tarmac_trouble_rocket_boots",
  ["Rope Sliding"] = "rope_sliding",
  ["Sheep"] = "sheep",
  ["Slime Time Unlock"] = "unlock_slime_time",
  ["Soldier"] = "soldier",
  ["Progressive Spin"] = "spin",
  ["Stomp"] = "stomp",
  ["Tarmac Trouble Unlock"] = "unlock_tarmac_trouble",
  ["The Evil Emperor Zurg Unlock"] = "unlock_the_evil_emperor_zurg",
  ["Toy Barn Encounter Unlock"] = "unlock_toy_barn_encounter",
  ["Visor"] = "visor",
  ["Worker Tike"] = "worker_tike",
}
-- which of those codes are consumables (count) vs toggles (on/off)
local CONSUMABLE = {
  ["mission_star"] = true,
  ["battery_capacity"] = true,
  ["alien"] = true,
  ["chick"] = true,
  ["coin_airport_infiltration"] = true,
  ["coin_alleys_and_gullies"] = true,
  ["coin_als_penthouse"] = true,
  ["coin_als_space_land"] = true,
  ["coin_als_toy_barn"] = true,
  ["coin_andys_house"] = true,
  ["coin_andys_neighborhood"] = true,
  ["coin_construction_yard"] = true,
  ["coin_elevator_hop"] = true,
  ["coin_tarmac_trouble"] = true,
  ["critter"] = true,
  ["duck"] = true,
  ["final_showdown_ticket"] = true,
  ["luggage"] = true,
  ["mouse"] = true,
  ["passenger_tike"] = true,
  ["laser"] = true,
  ["spin"] = true,
  ["pizza_planet_token"] = true,
  ["sheep"] = true,
  ["soldier"] = true,
  ["worker_tike"] = true,
}
-- every auto-filled code, reset on (re)connect. Every CONSUMABLE must be here:
-- one left out keeps counting up across reconnects (3.1.3: Mission Star was).
local ALL_CODES = {
  "mission_star",
  "battery_capacity",
  "alien",
  "chick",
  "coin_airport_infiltration",
  "coin_alleys_and_gullies",
  "coin_als_penthouse",
  "coin_als_space_land",
  "coin_als_toy_barn",
  "coin_andys_house",
  "coin_andys_neighborhood",
  "coin_construction_yard",
  "coin_elevator_hop",
  "coin_tarmac_trouble",
  "critter",
  "double_jump",
  "duck",
  "final_showdown_ticket",
  "gadget_airport_infiltration_hover_boots",
  "gadget_alleys_and_gullies_disc_launcher",
  "gadget_alleys_and_gullies_grappling_hook",
  "gadget_alleys_and_gullies_rocket_boots",
  "gadget_als_penthouse_cosmic_shield",
  "gadget_als_space_land_cosmic_shield",
  "gadget_als_toy_barn_disc_launcher",
  "gadget_als_toy_barn_hover_boots",
  "gadget_als_toy_barn_rocket_boots",
  "gadget_andys_house_cosmic_shield",
  "gadget_andys_neighborhood_rocket_boots",
  "gadget_construction_yard_disc_launcher",
  "gadget_elevator_hop_grappling_hook",
  "gadget_tarmac_trouble_rocket_boots",
  "laser",
  "ledge_grab",
  "luggage",
  "missing_arm",
  "missing_ear",
  "missing_eye",
  "missing_foot",
  "missing_mouth",
  "mouse",
  "passenger_tike",
  "pizza_planet_token",
  "pole_climb",
  "pole_vault",
  "push",
  "rope_sliding",
  "sheep",
  "soldier",
  "spin",
  "stomp",
  "unlock_airport_infiltration",
  "unlock_alleys_and_gullies",
  "unlock_als_penthouse",
  "unlock_als_space_land",
  "unlock_als_toy_barn",
  "unlock_andys_house",
  "unlock_andys_neighborhood",
  "unlock_bombs_away",
  "unlock_construction_yard",
  "unlock_elevator_hop",
  "unlock_final_showdown",
  "unlock_slime_time",
  "unlock_tarmac_trouble",
  "unlock_the_evil_emperor_zurg",
  "unlock_toy_barn_encounter",
  "visor",
  "worker_tike",
}

-- 3.4.0 Souls (souls.lua): every "Soul of X" item is a toggle.
for _, s in ipairs(TS2_SOULS or {}) do
  AP_ITEM_TO_CODE[s.name] = s.code
  ALL_CODES[#ALL_CODES + 1] = s.code
end

-- Parsed options, exposed globally so later logic/marker scripts can read it.
SETTINGS = {}

local function obj(code) return Tracker:FindObjectForCode(code) end

-- Per-level coin totals (used by applySettings for the bundle visibility counts).
local COIN_COUNT  = {AH=93,AN=99,CY=72,AaG=103,ATB=71,ASL=89,EH=63,AP=72,AI=72,TT=88}

-- ── Coins Remaining counter ──────────────────────────────────────────────
-- One "Coins Remaining" section per level (item_count = that level's total). Its
-- map-pin BADGE shows the number still uncollected and ticks down as coin checks
-- arrive. We map each cleared AP id to its level via the (contiguous) coin-id
-- ranges, count per level, and set AvailableChestCount = total - collected.
local COIN_RANGES = {
  AH={1966214073,1966214165}, AN={1966214183,1966214281}, CY={1966214293,1966214364},
  AaG={1966214403,1966214505}, ATB={1966214513,1966214583}, ASL={1966214623,1966214711},
  EH={1966214733,1966214795}, AP={1966214843,1966214914}, AI={1966214953,1966215024},
  TT={1966215063,1966215150},
}
-- ab -> { [1-based coin index] = true }. A SET, not a count: the badge has to
-- answer "how many reachable coins have I not got yet", and a bare total cannot.
local COINS_COLLECTED, COIN_COUNTED = {}, {}
local function coinLevelForId(id)
  for ab,r in pairs(COIN_RANGES) do if id>=r[1] and id<=r[2] then return ab end end
  return nil
end

-- At Coinsanity CHECK bundle size 1, each coin is its own AP location with a
-- DESCRIPTOR id (_COIN_DESC_OFFSET + level*150 + coin_index) rather than the
-- "Coin Bundle N" id the rest of the tracker keys on (_COIN_BUNDLE_OFFSET +
-- level*110 + N). Translate a descriptor id to the equivalent bundle id so the
-- existing clear/count path handles both check-bundle modes.
local DESC_OFFSET = 1966217072          -- LOC_BASE + 5000  (LOC_BASE = 0x75320000 + 1000)
local DESC_PER    = 150
local AB_BY_LI = {[0]="AH",[1]="AN",[2]="CY",[3]="AaG",[4]="ATB",
                  [5]="ASL",[6]="EH",[7]="AP",[8]="AI",[9]="TT"}
local function toBundleId(id)
  if id and id >= DESC_OFFSET then
    local off = id - DESC_OFFSET
    local li  = math.floor(off / DESC_PER)
    local n   = off - li * DESC_PER            -- 1-based coin index within the level
    local ab  = AB_BY_LI[li]
    if ab and COIN_RANGES[ab] and n >= 1 then
      local bid = COIN_RANGES[ab][1] + (n - 1)
      if bid <= COIN_RANGES[ab][2] then return bid end
    end
  end
  return id
end
local LI_BY_AB = {AH=0,AN=1,CY=2,AaG=3,ATB=4,ASL=5,EH=6,AP=7,AI=8,TT=9}
-- Fill the per-level counter pin: "Reachable Coins Remaining" badge = (reachable now
-- - collected), and the "Unreachable Coins" marker = 1 when any coin is currently
-- unreachable (else 0). The marker is what mixes red into the pin -> light orange
-- (FF9F20) when some coins can't be reached; badge counts only reachable coins so the
-- pin reads as a clean counter. Recomputed on every item/location/settings change so
-- the colour and count track gadget pickups live.
-- Coins collected when individual coins are NOT AP locations. With Coinsanity
-- OFF there are no coin checks at all, so COINS_COLLECTED never moved and the
-- counter sat at its starting value forever -- it told you how many coins the
-- level has, never how many you still had to find. The client already keeps the
-- per-level collected set in AP DataStorage under ts2_coins_<team>_<slot> (it
-- has to: that set IS the coin wallet, and without it a re-entered level would
-- be farmable), so the tracker reads the same record.
--
-- It also fixes the BUNDLED Coinsanity sizes, where COINS_COLLECTED counts
-- "Coin Bundle N" checks -- one per N coins -- and so undercounted by a factor
-- of the bundle size. Taking the larger of the two is what makes one branch
-- serve all three modes: at bundle size 1 the locations ARE the record and the
-- wallet table is empty, and in the other two the wallet is exact while the
-- location count is the undercount.
local WALLET_COLLECTED = {}    -- ab -> { [coin index] = true }, from DataStorage
local WALLET_RAW = {}          -- storage key -> its last value (there can be two keys)

-- Coinsanity with a CHECK bundle size other than 1 ("bundled"). The checks are
-- "Coin Bundle N" milestones, but since 3.1.2 the per-coin pins show too, as a
-- map of which coins you have and haven't picked up -- filled in from the
-- client's DataStorage record of every coin, not from the bundle checks.
local function coins_bundled_mode()
  return SETTINGS and tonumber(SETTINGS.coinsanity or 0) ~= 0
     and tonumber(SETTINGS.coinsanity_checks_bundle_size or 1) ~= 1
end

-- The badge counts coins that are BOTH reachable and not yet collected, one coin
-- at a time.
--
-- It used to be (reachable count) - (collected count), which quietly assumes
-- every coin you picked up was one the tracker had counted as reachable. Collect
-- anything the logic did not expect -- a sequence break, or just logic being
-- conservative -- and the subtraction goes negative, clamps at zero, and the
-- badge vanishes while real reachable coins are still out there. That is what
-- hid an in-logic Zurg Boat coin in Alleys and Gullies: the pin showed nothing
-- at all rather than 1.
--
-- Both halves of the record already knew which coins, and both were throwing it
-- away: clearLoc computed the coin's index and incremented a counter with it,
-- and the DataStorage wallet arrives as a list of indices that was being reduced
-- to its length.
local function got_coin(ab, i)
  return (COINS_COLLECTED[ab] and COINS_COLLECTED[ab][i])
      or (WALLET_COLLECTED[ab] and WALLET_COLLECTED[ab][i]) or false
end

local function recomputeCoinCounts()
  for ab,total in pairs(COIN_COUNT) do
    local li = LI_BY_AB[ab]
    local left, stuck = 0, 0
    for i = 1, total do
      if not got_coin(ab, i) then
        if (li == nil) or (not coin_reachable) or coin_reachable(li, i) == 1 then
          left = left + 1
        else
          stuck = stuck + 1
        end
      end
    end
    local r = Tracker:FindObjectForCode("@"..ab.."/Reachable Coins Remaining")
    if r then r.AvailableChestCount = left end
    -- Now "there is a coin here you still cannot reach" rather than "this level
    -- contains an unreachable coin", which kept the pin orange forever once a
    -- level had one, even after everything reachable had been collected.
    local u = Tracker:FindObjectForCode("@"..ab.."/Unreachable Coins")
    if u then u.AvailableChestCount = (stuck > 0) and 1 or 0 end
  end
end
local function resetCoinsRemaining()
  COINS_COLLECTED, COIN_COUNTED = {}, {}
  WALLET_COLLECTED = {}
  WALLET_RAW = {}
  recomputeCoinCounts()
end

-- The DataStorage value comes in two shapes, and both can be in play:
--   3.1.0+  { ["<li>:<idx>"] = 1, ... }   one entry per coin
--   3.0.0   { ["<li>"] = { idx, ... }, ... }
-- and since 3.1.2 the key is scoped by seed, with the old un-scoped key read
-- too (the client still merges it). Everything from every key is unioned.
-- Keep the indices: which coins they are is exactly what the badge needs.
local function applyWallet(key, value)
  WALLET_RAW[key] = value
  WALLET_COLLECTED = {}
  local function add(li, i)
    local ab = AB_BY_LI[tonumber(li) or -1]
    i = tonumber(i)
    if ab and i then
      WALLET_COLLECTED[ab] = WALLET_COLLECTED[ab] or {}
      WALLET_COLLECTED[ab][i] = true
    end
  end
  for _, v in pairs(WALLET_RAW) do
    if type(v) == "table" then
      for k, x in pairs(v) do
        local li, i = tostring(k):match("^(%d+):(%d+)$")
        if li then
          add(li, i)
        elseif type(x) == "table" then
          for _, idx in pairs(x) do add(k, idx) end
        end
      end
    end
  end
  -- Bundled Coinsanity: grey out each coin's own pin as it is picked up.
  if coins_bundled_mode() then
    for ab, set in pairs(WALLET_COLLECTED) do
      local r = COIN_RANGES[ab]
      if r then
        for i in pairs(set) do
          local code = AP_LOC and AP_LOC[r[1] + i - 1]
          local o = code and Tracker:FindObjectForCode(code)
          if o then o.AvailableChestCount = 0 end
        end
      end
    end
  end
  recomputeCoinCounts()
end

local function clearLoc(id)
  -- Hamm under Shopsanity: his dearest slot IS the mission, so buying it clears
  -- the mission pin too.
  local mref = TS2_SHOP_MISSION_REF and TS2_SHOP_MISSION_REF[id]
  if mref then
    local mo = Tracker:FindObjectForCode(mref)
    if mo then mo.AvailableChestCount = 0 end
  end
  local was_desc = id >= DESC_OFFSET
  id = toBundleId(id)   -- size-1 sends descriptor ids; map them to the bundle id
  local ab = coinLevelForId(id)
  -- Bundled Coinsanity: "Coin Bundle N" is the Nth milestone, not coin N, so it
  -- must not grey out coin N's own pin. Those pins come from the DataStorage
  -- coin record instead (applyWallet).
  local milestone = ab and coins_bundled_mode() and not was_desc
  local code = AP_LOC and AP_LOC[id]
  if code and not milestone then
    local o = Tracker:FindObjectForCode(code)
    if o then o.AvailableChestCount = 0 end
  end
  if ab then
    -- mirror the clear onto the parallel "Coin Bundle N" section (bundle-mode pins)
    local N = id - COIN_RANGES[ab][1] + 1
    local b = Tracker:FindObjectForCode("@"..ab.."/Coin Bundle "..N)
    if b then b.AvailableChestCount = 0 end
    if not COIN_COUNTED[id] and not milestone then
      COIN_COUNTED[id] = true
      COINS_COLLECTED[ab] = COINS_COLLECTED[ab] or {}
      COINS_COLLECTED[ab][N] = true
    end
  end
end
-- Un-clear EVERY location so stale checks from a previously-tracked seed don't
-- linger grey after connecting to a new one. Called on every (re)sync before the
-- new seed's already-checked locations are re-applied.
local function resetLocations()
  if not AP_LOC then return end
  for _,code in pairs(AP_LOC) do
    local o = Tracker:FindObjectForCode(code)
    if o and o.ChestCount then o.AvailableChestCount = o.ChestCount end
  end
  -- reset the parallel "Coin Bundle N" sections too (they aren't in AP_LOC)
  for ab,r in pairs(COIN_RANGES) do
    for N=1,(r[2]-r[1]+1) do
      local b = Tracker:FindObjectForCode("@"..ab.."/Coin Bundle "..N)
      if b and b.ChestCount then b.AvailableChestCount = b.ChestCount end
    end
  end
  resetCoinsRemaining()
end
local function setCount(code,n)  local o=obj(code); if o then o.AcquiredCount=n end end
local function setActive(code,b) local o=obj(code); if o then o.Active = b and true or false end end
local function setText(code,s)   local o=obj(code); if o then o.Active=true; o:SetOverlay(tostring(s)) end end
local function setStage(code,n)  local o=obj(code); if o then o.Active=true; o.CurrentStage=n end end
local function setBadge(code,s)  local o=obj(code); if o then o:SetOverlay(tostring(s or "")) end end
local function num(sd,k) local v=sd and sd[k]; return tonumber(v) or 0 end

local MODE  = {[0]="OPEN",[1]="LINEAR"}
local SKIPS = {[0]="OFF",[1]="EASY",[2]="HARD",[3]="INSANE"}
local MOVES = {[0]="OFF",[1]="FULL",[2]="LITE-W",[3]="LITE-T"}
local GOAL  = {[0]="PPT",[1]="BOSS",[2]="UNLK",[3]="PPT+BOSS",[4]="PPT+UNLK",[5]="BOSS+UNLK",[6]="PPT+BOSS+UNLK"}

-- Level/boss display name -> unlock item code, for pre-marking starting levels
-- (precollected unlocks) so their checks aren't greyed by the access rules.
local NAME2UNLOCK = {
  ["Andy's House"]="unlock_andys_house", ["Andy's Neighborhood"]="unlock_andys_neighborhood",
  ["Construction Yard"]="unlock_construction_yard", ["Alleys and Gullies"]="unlock_alleys_and_gullies",
  ["Al's Toy Barn"]="unlock_als_toy_barn", ["Al's Space Land"]="unlock_als_space_land",
  ["Elevator Hop"]="unlock_elevator_hop", ["Al's Penthouse"]="unlock_als_penthouse",
  ["Airport Infiltration"]="unlock_airport_infiltration", ["Tarmac Trouble"]="unlock_tarmac_trouble",
  ["Bombs Away!"]="unlock_bombs_away", ["Slime Time"]="unlock_slime_time",
  ["Toy Barn Encounter"]="unlock_toy_barn_encounter", ["The Evil Emperor Zurg"]="unlock_the_evil_emperor_zurg",
  ["Prospector Showdown"]="unlock_final_showdown",
}

local function applySettings(sd)
  sd = sd or {}
  SETTINGS = sd
  setStage("set_mode",       num(sd,"game_mode"))
  setStage("set_skips",      num(sd,"skips"))
  local mv=num(sd,"movesanity")
  setStage("set_movesanity", mv)
  setBadge("set_movesanity", mv==2 and "W" or (mv==3 and "T" or ""))
  local gc = num(sd,"goal_conditions")
  setActive("set_goal_ppt",    gc==0 or gc==3 or gc==4 or gc==6)
  setActive("set_goal_bosses", gc==1 or gc==3 or gc==5 or gc==6)
  setActive("set_goal_unlock", gc==2 or gc==4 or gc==5 or gc==6)
  setCount("set_token_pool",   num(sd,"pizza_planet_token_pool"))
  setCount("set_bosses_req",   num(sd,"defeated_bosses_required"))
  ts2_load_missions(sd)
  setCount("set_gate_bombs",   num(sd,"bombs_away_token_gate"))
  setCount("set_gate_slime",   num(sd,"slime_time_token_gate"))
  setCount("set_gate_toybarn", num(sd,"toy_barn_encounter_token_gate"))
  setCount("set_gate_zurg",    num(sd,"evil_emperor_zurg_token_gate"))
  setCount("set_gate_final",   num(sd,"final_showdown_token_gate"))
  setCount("set_gate_linfinal",num(sd,"linear_final_showdown_token_gate"))
  setCount("set_coin_check",   num(sd,"coinsanity_checks_bundle_size"))
  setCount("set_coin_recv",    num(sd,"coinsanity_received_bundle_size"))
  setCount("set_toy_recv",     num(sd,"missing_toy_bundle_size"))
  -- 4.0.1: each level's coin counter tops out at what that level is worth this
  -- seed (slot_data coin_totals: vanilla, Uniform 99 or rolled), so it turns
  -- green once every coin is in. The last bundle can overshoot (93 coins in
  -- bundles of 5 is 19 bundles = 95); the cap shows the real 93.
  local totals = (num(sd, "coinsanity") ~= 0 and type(sd.coin_totals) == "table") and sd.coin_totals or {}
  for item_name, code in pairs(AP_ITEM_TO_CODE) do
    local lvl = item_name:match("^Coin Bundle %- (.+)$")
    if lvl then
      local o = obj(code)
      local cap = tonumber(totals[lvl])
      if o then o.MaxCount = (cap and cap > 0) and cap or 999 end
    end
  end
  setStage("set_coinsanity",       num(sd,"coinsanity"))
  -- Hamm's 50-coin turn-ins (2.2.0). Older seeds have no such key, so a
  -- missing value must mean ON -- that was the only behaviour before the
  -- option existed, and defaulting it off would hide ten real checks.
  -- Hamm Checks: 0 Off, 1 Vanilla, 2 Shopsanity. Replaces the old
  -- hamm_fifty_coin_checks toggle; a pre-2.3.0 seed still carries that key, so
  -- fall back to it (on -> Vanilla) rather than dropping such a seed to Off.
  local _hamm = sd["hamm_checks"]
  if _hamm == nil then
    local _legacy = sd["hamm_fifty_coin_checks"]
    _hamm = (_legacy == nil) and 1 or (num(sd,"hamm_fifty_coin_checks") > 0 and 1 or 0)
  else
    _hamm = num(sd,"hamm_checks")
  end
  setStage("set_hamm", _hamm)
  -- Hamm's Shop stock, and an exact-mode flag for the 50-coin token. Both
  -- MUST be set after _hamm is resolved above.
  --
  -- These two drive section VISIBILITY, and visibility_rules understand only
  -- plain codes and code:count -- no $functions, unlike access_rules. So a rule
  -- cannot ask "is the Hamm stage exactly 1"; these carry the answer instead:
  --   set_shop_items   = the stock, or 0 when the shop is off, so a rule of
  --                      "set_shop_items:N" shows slot N only in Shopsanity and
  --                      only when the seed actually stocked that many
  --   set_hamm_vanilla = 1 only in Vanilla, so the 50-coin token stops showing
  --                      beside the shop that replaced it
  --
  -- The token cannot simply test set_hamm_1: PopTracker progressive items are
  -- CUMULATIVE, so an item on stage 2 (Shopsanity) also provides stage 1's code.
  setCount("set_shop_items",   (_hamm == 2) and num(sd,"hamm_shop_items") or 0)
  setCount("set_hamm_vanilla", (_hamm == 1) and 1 or 0)
  -- Say out loud what this pack will gate the shop on. A gate list that does not
  -- match the prices (or the Hamm's Shop section of the spoiler log) means the
  -- running logic.lua is older than the seed -- PopTracker loads scripts once at
  -- pack load, so an update landing under an open tracker is invisible until it
  -- starts disagreeing with Universal Tracker about what is in logic.
  if _hamm == 2 then
    print("[TS2] shop logic: " .. tostring(TS2_LOGIC_REV or "UNKNOWN - logic.lua is stale"))
    local names = {[0]="Andy's House", [1]="Andy's Neighborhood",
                   [2]="Construction Yard", [3]="Alleys and Gullies",
                   [4]="Al's Toy Barn", [5]="Al's Space Land",
                   [6]="Elevator Hop", [7]="Al's Penthouse",
                   [8]="Airport Infiltration", [9]="Tarmac Trouble"}
    for li = 0, 9 do
      local prices = sd.hamm_shop_prices and sd.hamm_shop_prices[names[li]]
      if type(prices) == "table" and #prices > 0 then
        local p, g = {}, {}
        for i = 1, #prices do
          p[i] = tostring(prices[i])
          g[i] = tostring(shop_gate and shop_gate(li, i) or "?")
        end
        print(string.format("[TS2]   %-22s prices %s -> gates %s",
              names[li], table.concat(p, ","), table.concat(g, ",")))
      end
    end
  end
  setActive("set_lifesanity",      num(sd,"lifesanity")~=0)
  setActive("set_batterysanity",   num(sd,"batterysanity")~=0)
  setActive("set_greenlasersanity",num(sd,"green_laser_sanity")~=0)
  -- 3.2.0: Off / On / Hide 'n Seek, and the seed's hiding spots
  setStage("set_rexsanity",        math.max(0, math.min(2, num(sd,"rexsanity"))))
  REX_SPOTS = {}
  if type(sd.rex_spots) == "table" then
    for lv, n in pairs(sd.rex_spots) do
      local key = tostring(lv):lower():gsub("'", ""):gsub("[^a-z0-9]+", "_")
      REX_SPOTS[key] = tonumber(n)
    end
  end
  if ts2_sync_rex_maps then ts2_sync_rex_maps() end
  setActive("set_hintblocksanity", num(sd,"hint_block_sanity")~=0)
  -- 3.4.0 Souls: each group On/Off, the Final Showdown's souls, and Woody /
  -- Jessie for the goal. Then the tracker makes room to fit (souls.lua).
  setStage("set_souls_npc_off",      num(sd,"npc_souls")~=0 and 1 or 0)
  setStage("set_souls_toy_off",      num(sd,"missing_toy_souls")~=0 and 1 or 0)
  setStage("set_souls_enemy_off",    num(sd,"enemy_souls")~=0 and 1 or 0)
  setStage("set_souls_lock_off",     num(sd,"lock_souls")~=0 and 1 or 0)
  setStage("set_souls_miniboss_off", num(sd,"miniboss_souls")~=0 and 1 or 0)
  setStage("set_souls_boss_off",     num(sd,"boss_souls")~=0 and 1 or 0)
  setStage("set_souls_fs_off",       num(sd,"require_final_showdown_souls")~=0 and 1 or 0)
  setStage("set_souls_wj_off",       math.max(0, math.min(3, num(sd,"require_woody_jessie_souls"))))
  if ts2_sync_layouts then ts2_sync_layouts() end
  setActive("set_omit_airport",    num(sd,"omit_airport_infiltration")~=0)
  setActive("set_omit_elevator",   num(sd,"omit_elevator_hop")~=0)
  -- Pre-mark starting levels' (precollected) unlocks so their checks aren't greyed.
  if type(sd.starting_levels)=="table" then
    for _,lv in ipairs(sd.starting_levels) do
      local code = NAME2UNLOCK[lv]
      if code then local o=obj(code); if o then o.Active=true end end
    end
  end
  -- Coinsanity: number of Coins check-bundles per level = total / checks bundle size
  -- (size 0 = one bundle for the whole level; coinsanity off = none).
  local csan  = num(sd,"coinsanity")
  local bsize = num(sd,"coinsanity_checks_bundle_size")
  local CL = {"AH","AN","CY","AaG","ATB","ASL","EH","AP","AI","TT"}
  for idx,abbr in ipairs(CL) do
    local total = COIN_COUNT[abbr] or 0
    local n = 0
    if csan ~= 0 then n = (bsize==0) and 1 or math.ceil(total / bsize) end
    local it = obj("coinbundle"..(idx-1))
    if it then it.AcquiredCount = n end
  end
  print("[TS2] settings: mode="..(MODE[num(sd,"game_mode")] or "?")
      .." goal="..(GOAL[num(sd,"goal_conditions")] or "?")
      .." movesanity="..(MOVES[num(sd,"movesanity")] or "?")
      .." token_pool="..num(sd,"pizza_planet_token_pool")
      .." coinsanity="..tostring(num(sd,"coinsanity")~=0)
      .." check_bundle="..num(sd,"coinsanity_checks_bundle_size")
      .." recv_bundle="..num(sd,"coinsanity_received_bundle_size"))
  recomputeCoinCounts()
end

-- The index of the last item counted. Items are counted up, not set, so the
-- same item arriving twice (a resync after a dropped connection resends what
-- was already delivered) would count twice. Reset on every clear.
local LAST_ITEM_INDEX = -1
local function resetItems()
  for _,code in ipairs(ALL_CODES) do
    local o=obj(code)
    if o then if CONSUMABLE[code] then o.AcquiredCount=0 else o.Active=false end end
  end
end

-- ---- autotab bridge (ready; activates once the AP client writes the key) ----
-- The client should DataStorage-Set this key to the tab title to switch to,
-- e.g. "Andy's House", "Bosses", or "Level Select".
local LEVEL_KEY = nil
-- The "Auto Tab" setting (settings popup, Tracker group) turns this off: its
-- first stage (set_autotab) is On, the second (set_autotab_off) is Off.
local function autotabOn()
  local o = Tracker:FindObjectForCode("set_autotab")
  return not (o and o.CurrentStage == 1)
end
local function activateTab(v)
  if v and v~="" and autotabOn() then
    pcall(function() Tracker:UiHint("ActivateTab", tostring(v)) end)
  end
end

-- ---- hint highlighting --------------------------------------------------
-- Glow locations that have been hinted on AP. Hints live in AP data storage
-- under "_read_hints_<team>_<slot>"; we Get + SetNotify it (same pattern as the
-- autotab key above) and set each matching location section's Highlight.
local HINTS_KEY = nil
local hinted_codes = {}            -- section codes currently highlighted (for reset)

-- ---- coin wallet (per-coin collected set, written by the AP client) -------
local WALLET_KEYS = {}    -- storage key -> true

-- AP HintStatus -> PopTracker Highlight. PopTracker exposes a global `Highlight`
-- enum since it gained hint support (0.32.0); fall back to the raw AP status.
-- PopTracker Highlight enum (since 0.32.0): Avoid=-1, None=0, NoPriority=1,
-- Unspecified=2, Priority=3. Always return a number so the setter never gets nil.
local function highlight_for(status)
  if status == 20 then return (Highlight and Highlight.Avoid) or -1 end       -- HINT_AVOID
  if status == 10 then return (Highlight and Highlight.NoPriority) or 1 end    -- HINT_NO_PRIORITY
  if status == 1  then return (Highlight and Highlight.Unspecified) or 2 end   -- HINT_UNSPECIFIED
  return (Highlight and Highlight.Priority) or 3                               -- HINT_PRIORITY (30) / default
end

local function clearHints()
  for code in pairs(hinted_codes) do
    local o = Tracker:FindObjectForCode(code)
    if o and o.Highlight ~= nil then
      o.Highlight = (Highlight and Highlight.None) or 0
    end
  end
  hinted_codes = {}
end

local function applyHints(value)
  local ok, err = pcall(function()
    clearHints()
    if type(value) ~= "table" then return end
    local myslot = Archipelago.PlayerNumber
    local n, lit = 0, 0
    for _, h in ipairs(value) do
      n = n + 1
      -- our own locations only, not yet found
      if h.finding_player == myslot and not h.found then
        -- Coins in bundle-size-1 mode are hinted by their DESCRIPTOR id, which
        -- isn't in AP_LOC; map it to the parallel bundle id (no-op for everything
        -- else), exactly as clearLoc does for checks. Without this, hinted coin
        -- diamonds never glowed in size-1 mode.
        local code = AP_LOC and AP_LOC[toBundleId(h.location)]
        if code then
          local o = Tracker:FindObjectForCode(code)
          if o and o.Highlight ~= nil then
            o.Highlight = highlight_for(h.status or 30)
            hinted_codes[code] = true
            lit = lit + 1
          end
        end
      end
    end
  end)
  if not ok then print("[TS2] applyHints error: "..tostring(err)) end
end

-- ── Star Command Missions (3.0.0) ─────────────────────────────────────────
-- slot_data.missions: {category, level, check, star location, shop, star ID}.
-- mission_required: {category = n} or {combined = n}. logic.lua's missions_ok()
-- reads these globals; TS2_CHECKED is every checked location ID, so a category's
-- count is exact even though every Mission Star item is the same.
--
-- Map pins: every possible mission has a hidden trapezoid (on Level Select
-- beside the level's name, and on the level map beside the check). The toggle
-- items msn_<level> / msn_<level>_<category> are what show them, so only the
-- seed's own missions appear.
TS2_MISSIONS, TS2_MISSION_REQ, TS2_CHECKED = {}, {}, {}
TS2_SHOP_MISSION_REF = {}   -- shop slot ID -> its mission section (Hamm under Shopsanity)
local MSN_LEVEL_AB = {
  ["Andy's House"]="ah", ["Andy's Neighborhood"]="an", ["Construction Yard"]="cy",
  ["Alleys and Gullies"]="aag", ["Al's Toy Barn"]="atb", ["Al's Space Land"]="asl",
  ["Elevator Hop"]="eh", ["Al's Penthouse"]="ap", ["Airport Infiltration"]="ai",
  ["Tarmac Trouble"]="tt",
}
local MSN_REF_AB = { ah="AH", an="AN", cy="CY", aag="AaG", atb="ATB", asl="ASL",
                     eh="EH", ap="AP", ai="AI", tt="TT" }
local MSN_CATS = { "race", "hamm", "boss", "hidden", "missing_toys", "potato_head" }
function ts2_load_missions(sd)
  TS2_MISSIONS, TS2_MISSION_REQ, TS2_SHOP_MISSION_REF = {}, {}, {}
  for _, ab in pairs(MSN_LEVEL_AB) do
    setActive("msn_"..ab, false)
    for _, c in ipairs(MSN_CATS) do setActive("msn_"..ab.."_"..c, false) end
  end
  for _, m in ipairs((sd and sd.missions) or {}) do
    TS2_MISSIONS[#TS2_MISSIONS + 1] = { cat = tostring(m[1]), id = tonumber(m[6]) }
    local ab = MSN_LEVEL_AB[tostring(m[2])]
    if ab then
      setActive("msn_"..ab, true)
      setActive("msn_"..ab.."_"..tostring(m[1]), true)
      if tonumber(m[5]) == 1 and tonumber(m[6]) then
        TS2_SHOP_MISSION_REF[tonumber(m[6])] = "@"..MSN_REF_AB[ab].." Missions/Hamm"
      end
    end
  end
  local total = 0
  for k, v in pairs((sd and sd.mission_required) or {}) do
    TS2_MISSION_REQ[tostring(k)] = tonumber(v) or 0
    total = total + (tonumber(v) or 0)
  end
  setCount("set_missions_req", total)
end

-- 4.0.1: check marks. A missing toy or Potato Head part that's been handed
-- over (its level's Missing Toys Token / Give Potato Head His <part> location
-- is checked), and the Pizza Planet Tokens / Mission Stars / Final Showdown
-- Tickets once there are as many as this seed's goal asks for, get the check
-- mark drawn over their own picture -- count and colour stay as they are.
-- JSON items have no IconMods (that's Lua items only); they take an .Icon
-- override written "path:mod,mod". PopTracker drops the override when the
-- item's Active state flips (and when it's clicked), but NOT when a
-- consumable's count changes, so the mark is rebuilt only when it's missing,
-- unwanted, or was drawn over the greyed-out picture.
local CHECK_MOD = "overlay|images/ICONS/Misc/Delivered.png"
local DELIVERED_BY_LOC = {
  [1966212166] = "sheep",           -- Andy's House - Missing Toys Token
  [1966212288] = "soldier",         -- Andy's Neighborhood - Missing Toys Token
  [1966212384] = "worker_tike",     -- Construction Yard - Missing Toys Token
  [1966212507] = "duck",            -- Alleys and Gullies - Missing Toys Token
  [1966212601] = "chick",           -- Al's Toy Barn - Missing Toys Token
  [1966212710] = "alien",           -- Al's Space Land - Missing Toys Token
  [1966212797] = "mouse",           -- Elevator Hop - Missing Toys Token
  [1966212883] = "critter",         -- Al's Penthouse - Missing Toys Token
  [1966212977] = "passenger_tike",  -- Airport Infiltration - Missing Toys Token
  [1966213082] = "luggage",         -- Tarmac Trouble - Missing Toys Token
  [1966212176] = "missing_ear",     -- Andy's House - Give Potato Head His Ear
  [1966212394] = "missing_eye",     -- Construction Yard - Give Potato Head His Eye
  [1966212611] = "missing_arm",     -- Al's Toy Barn - Give Potato Head His Arm
  [1966212807] = "missing_foot",    -- Elevator Hop - Give Potato Head His Foot
  [1966212987] = "missing_mouth",   -- Airport Infiltration - Give Potato Head His Mouth
}
local GOAL_MARK_CODES = { "pizza_planet_token", "mission_star", "final_showdown_ticket" }
local DELIVERED = {}   -- code -> true once its location is checked
local MARKED = {}      -- code -> true while its check mark should show
local PAINTED = {}     -- code -> the Active state the mark was drawn over
local function hasMark(o)
  local icon = o.Icon
  return type(icon) == "string" and icon:find("Delivered.png", 1, true) ~= nil
end
local function paintMark(code)
  local ok, err = pcall(function()
    local o = obj(code)
    if not o then return end
    local active = o.Active and true or false
    local has = hasMark(o)
    local want = MARKED[code] and true or false
    if want == has and (not want or PAINTED[code] == active) then return end
    if has then          -- an Active flip is the only way to drop the override
      o.Active = not active
      o.Active = active
    end
    PAINTED[code] = nil
    if not want then return end
    local icon = o.Icon
    if type(icon) ~= "string" or icon == "" then return end
    o.Icon = icon .. (icon:find(":", 1, true) and "," or ":") .. CHECK_MOD
    PAINTED[code] = active
  end)
  if not ok then print("[TS2] check mark " .. tostring(code) .. ": " .. tostring(err)) end
end
local function setMark(code, on)
  MARKED[code] = on and true or nil
  paintMark(code)
end
local function count(code) return Tracker:ProviderCountForCode(code) or 0 end
-- How many of each the seed's goal asks for (0 = it doesn't ask).
local function goalNeeds()
  local sd = SETTINGS or {}
  local linear = tonumber(sd.game_mode) == 1
  local gc = tonumber(sd.goal_conditions) or 0
  local tokens, tickets = 0, 0
  if linear then
    -- the last gate on the way to Final Showdown; every boss beaten
    for _, k in ipairs({ "bombs_away_token_gate", "slime_time_token_gate",
                         "toy_barn_encounter_token_gate", "evil_emperor_zurg_token_gate",
                         "linear_final_showdown_token_gate" }) do
      tokens = math.max(tokens, tonumber(sd[k]) or 0)
    end
    tickets = 4
  else
    if gc == 0 or gc == 3 or gc == 4 or gc == 6 then
      tokens = tonumber(sd.final_showdown_token_gate) or 0
    end
    if gc == 1 or gc == 3 or gc == 5 or gc == 6 then
      tickets = tonumber(sd.defeated_bosses_required) or 0
    end
  end
  return tokens, tickets
end
-- Coins: the level's coin counter gets the mark once everything Hamm has in
-- that level is in hand -- his 50 Coins Token (Vanilla) or every slot this
-- seed stocks in his shop (Shopsanity). Hamm Checks off: no mark.
local HAMM_TOKEN_ID = {
  AH=1966212165, AN=1966212287, CY=1966212383, AaG=1966212506, ATB=1966212600,
  ASL=1966212709, EH=1966212796, AP=1966212882, AI=1966212976, TT=1966213081,
}
local SHOP_SLOT1_ID = 1966219072   -- AH slot 1; +10 per level, +1 per slot
local COIN_CODE_BY_AB = {
  AH="coin_andys_house", AN="coin_andys_neighborhood", CY="coin_construction_yard",
  AaG="coin_alleys_and_gullies", ATB="coin_als_toy_barn", ASL="coin_als_space_land",
  EH="coin_elevator_hop", AP="coin_als_penthouse", AI="coin_airport_infiltration",
  TT="coin_tarmac_trouble",
}
local function refreshHammMarks()
  local mode = (hamm_stage and hamm_stage()) or 0
  local slots = 0
  if mode == 2 then
    local n = (shop_items_count and shop_items_count()) or 0
    local cap = SHOP_MAX_STOCK or 6
    slots = (n > 0) and math.min(cap, n) or cap
  end
  local checked = TS2_CHECKED or {}
  for ab, code in pairs(COIN_CODE_BY_AB) do
    local done = false
    if mode == 1 then
      done = checked[HAMM_TOKEN_ID[ab]] and true or false
    elseif mode == 2 then
      done = true
      local base = SHOP_SLOT1_ID + 10 * LI_BY_AB[ab]
      for i = 1, slots do
        if not checked[base + i - 1] then done = false; break end
      end
    end
    setMark(code, done)
  end
end
-- 4.0.2: a character's, miniboss's or boss's soul gets the mark once every
-- check that soul is needed for (its "Required Souls" in the logic sheet) is
-- done -- Slinky's once his races are won, Hamm's once his 50 Coins Tokens or
-- every shop slot are bought, a boss's once its defeat rewards are in. Only
-- the checks this seed actually has count (a soul with none never gets it).
-- Generated from logic_data's Required Souls; Hamm's shop slots added below.
local SOUL_MARK_LOCS = {
  soul_bo_peep = { 1966212166 },  -- AH/Missing Toys Token
  soul_rc_car = { 1966212167, 1966212289 },  -- AH/Race Token; AN/Race Token
  soul_mr_potato_head = { 1966212176, 1966212394, 1966212611, 1966212807, 1966212987 },  -- AH/Give Potato Head His Ear; CY/Give Potato Head His Eye; ATB/Give Potato Head His Arm; EH/Give Potato Head His Foot; AI/Give Potato Head His Mouth
  soul_hamm = { 1966212165, 1966212287, 1966212383, 1966212506, 1966212600, 1966212709, 1966212796, 1966212882, 1966212976, 1966213081 },  -- AH/Hamm's 50 Coins Token; AN/Hamm's 50 Coins Token; CY/Hamm's 50 Coins Token; AaG/Hamm's 50 Coins Token; ATB/Hamm's 50 Coins Token; ASL/Hamm's 50 Coins Token; EH/Hamm's 50 Coins Token; AP/Hamm's 50 Coins Token; AI/Hamm's 50 Coins Token; TT/Hamm's 50 Coins Token
  soul_sarge = { 1966212288 },  -- AN/Missing Toys Token
  soul_foreman_tike = { 1966212384 },  -- CY/Missing Toys Token
  soul_slinky = { 1966212385, 1966212508, 1966213083 },  -- CY/Race Token; AaG/Race Token; TT/Race Token
  soul_mother_duck = { 1966212507 },  -- AaG/Missing Toys Token
  soul_mama_chicken = { 1966212601 },  -- ATB/Missing Toys Token
  soul_papa_chicken = { 1966212602, 1966212605 },  -- ATB/Race Token; ATB/Chick (Complete Race)
  soul_mothership = { 1966212710 },  -- ASL/Missing Toys Token
  soul_flying_saucer = { 1966212711 },  -- ASL/Race Token
  soul_mama_mouse = { 1966212797 },  -- EH/Missing Toys Token
  soul_papa_mouse = { 1966212798 },  -- EH/Race Token
  soul_jessie = { 1966212883 },  -- AP/Missing Toys Token
  soul_bullseye = { 1966212884 },  -- AP/Race Token
  soul_rocky_gibraltar = { 1966212978 },  -- AI/Race Token
  soul_pilot_tike = { 1966212977 },  -- AI/Missing Toys Token
  soul_luggage_handler_tike = { 1966213082 },  -- TT/Missing Toys Token
  soul_rex = { 1966212187, 1966212304, 1966212402, 1966212525, 1966212619, 1966212726, 1966212809, 1966212901, 1966212992, 1966213098 },  -- AH/Talk to Rex; AN/Talk to Rex; CY/Talk to Rex; AaG/Talk to Rex; ATB/Talk to Rex; ASL/Talk to Rex; EH/Talk to Rex; AP/Talk to Rex; AI/Talk to Rex; TT/Talk to Rex
  soul_tin_robot = { 1966212169 },  -- AH/Boss Token
  soul_zurg_kite = { 1966212291 },  -- AN/Boss Token
  soul_jackhammer = { 1966212387, 1966217444 },  -- CY/Boss Token; CY coin Floor 4 - Jackhammer
  soul_clown_top = { 1966212510, 1966217622 },  -- AaG/Boss Token; AaG coin Boss Arena - Clowntop
  soul_dinosaur = { 1966212604 },  -- ATB/Boss Token
  soul_buzz_lightyear_buggy = { 1966212713 },  -- ASL/Boss Token
  soul_spider_gunro = { 1966212800, 1966218024 },  -- EH/Boss Token; EH coin Boss Arena - Spider Gunro
  soul_gunslinger = { 1966212886 },  -- AP/Boss Token
  soul_stinky_pete = { 1966212980 },  -- AI/Boss Token
  soul_blacksmith = { 1966213085 },  -- TT/Boss Token
  soul_slime_time = { 1966212526, 1966212527, 1966212528 },  -- ST/Defeat Reward 1; ST/Defeat Reward 2; ST/Green Laser
  soul_bombs_away = { 1966212305, 1966212306 },  -- BA/Defeat Reward 1; BA/Defeat Reward 2
  soul_toy_barn_encounter = { 1966212727, 1966212728 },  -- TBE/Defeat Reward 1; TBE/Defeat Reward 2
  soul_zurg = { 1966212902, 1966212903 },  -- EEZ/Defeat Reward 1; EEZ/Defeat Reward 2
}
for li = 0, 9 do                       -- Hamm's Shop: every slot of every level
  for s = 0, 5 do table.insert(SOUL_MARK_LOCS.soul_hamm, SHOP_SLOT1_ID + 10 * li + s) end
end
local IN_SEED = nil   -- id -> true for every check this seed has (nil: unknown)
local function refreshSoulMarks()
  local checked = TS2_CHECKED or {}
  for code, ids in pairs(SOUL_MARK_LOCS) do
    local any, done = false, true
    for _, id in ipairs(ids) do
      if IN_SEED == nil or IN_SEED[id] then
        any = true
        if not checked[id] then done = false; break end
      end
    end
    setMark(code, any and done)
  end
end
local function refreshGoalMarks()
  if not SETTINGS then
    for _, c in ipairs(GOAL_MARK_CODES) do setMark(c, false) end
    return
  end
  local tokens, tickets = goalNeeds()
  setMark("pizza_planet_token", tokens > 0 and count("pizza_planet_token") >= tokens)
  setMark("final_showdown_ticket", tickets > 0 and count("final_showdown_ticket") >= tickets)
  -- Mission Stars: a combined count, or every category's quota met
  local req = TS2_MISSION_REQ or {}
  local stars = false
  if next(req) ~= nil then
    if req.combined then
      stars = count("mission_star") >= (tonumber(req.combined) or 0)
    else
      stars = (missions_ok and missions_ok() == 1) and true or false
    end
  end
  setMark("mission_star", stars)
  refreshHammMarks()
  refreshSoulMarks()
end
local function resetMarks()
  DELIVERED = {}
  for _, code in pairs(DELIVERED_BY_LOC) do setMark(code, false) end
  for _, c in ipairs(GOAL_MARK_CODES) do setMark(c, false) end
  for _, c in pairs(COIN_CODE_BY_AB) do setMark(c, false) end
  for c, _ in pairs(SOUL_MARK_LOCS) do setMark(c, false) end
end
local function markDelivered(id)
  local code = DELIVERED_BY_LOC[id]
  if code and not DELIVERED[code] then
    DELIVERED[code] = true
    setMark(code, true)
  end
end
-- Missing toys come five to a level (one at a time, or as a "5 X" bundle).
local TOY_MAX = 5

local function onClear(slot_data)
  local ok,err = pcall(function()
    clearHints()          -- wipe stale hint glow from any previously-tracked seed
    resetItems()
    resetMarks()
    LAST_ITEM_INDEX = -1
    resetLocations()
    applySettings(slot_data)
    TS2_CHECKED = {}
    IN_SEED = nil
    if Archipelago.CheckedLocations then
      for _,id in ipairs(Archipelago.CheckedLocations) do clearLoc(id); TS2_CHECKED[id] = true; markDelivered(id) end
    end
    if Archipelago.MissingLocations then   -- every check is checked or missing
      IN_SEED = {}
      for _,id in ipairs(Archipelago.MissingLocations) do IN_SEED[id] = true end
      for id, _ in pairs(TS2_CHECKED) do IN_SEED[id] = true end
    end
    recomputeCoinCounts()
    refreshGoalMarks()
    LEVEL_KEY = "ts2_current_level_"..tostring(Archipelago.PlayerNumber)
    Archipelago:Get({LEVEL_KEY})
    Archipelago:SetNotify({LEVEL_KEY})
    local team = Archipelago.TeamNumber
    if not team or team < 0 then team = 0 end
    HINTS_KEY = "_read_hints_"..tostring(team).."_"..tostring(Archipelago.PlayerNumber)
    Archipelago:Get({HINTS_KEY})
    Archipelago:SetNotify({HINTS_KEY})
    -- The same key the client writes. SetNotify is what makes the counter tick
    -- down as coins are picked up rather than only on reconnect.
    -- 3.1.2: the client scopes the key by seed (slot_data carries the seed
    -- name for exactly this), and still reads the old un-scoped one.
    local wbase = "ts2_coins_"..tostring(team).."_"..tostring(Archipelago.PlayerNumber)
    local wkeys = {wbase}
    if slot_data and slot_data.seed_name and slot_data.seed_name ~= "" then
      table.insert(wkeys, 1, wbase.."_"..tostring(slot_data.seed_name))
    end
    WALLET_KEYS = {}
    for _, k in ipairs(wkeys) do WALLET_KEYS[k] = true end
    Archipelago:Get(wkeys)
    Archipelago:SetNotify(wkeys)
  end)
  if not ok then print("[TS2] onClear error: "..tostring(err)) end
end

-- Bundle toys: a single "5 X" item grants all 5 of that level's toys, so it
-- adds 5 to the matching consumable instead of 1.
local TOY_BUNDLE_TO_CODE = {
  ["5 Sheep"]="sheep", ["5 Soldiers"]="soldier", ["5 Worker Tikes"]="worker_tike",
  ["5 Ducks"]="duck", ["5 Chicks"]="chick", ["5 Aliens"]="alien",
  ["5 Mice"]="mouse", ["5 Critters"]="critter",
  ["5 Passenger Tikes"]="passenger_tike", ["5 Luggage"]="luggage",
}
local TOY_BUNDLE_CODES = {}
for _, c in pairs(TOY_BUNDLE_TO_CODE) do TOY_BUNDLE_CODES[c] = true end
local function onItem(index, item_id, item_name, player)
  if index ~= nil then
    if index <= LAST_ITEM_INDEX then return end
    LAST_ITEM_INDEX = index
  end
  local bcode = TOY_BUNDLE_TO_CODE[item_name]
  if bcode then
    local bo = obj(bcode)
    if bo then bo.AcquiredCount = math.min(TOY_MAX, (bo.AcquiredCount or 0) + 5) end
    paintMark(bcode)
    refreshGoalMarks()
    return
  end
  local code = AP_ITEM_TO_CODE[item_name]
  if not code then return end
  local o = obj(code)
  if not o then return end
  if item_name:sub(1, 14) == "Coin Bundle - " then
    -- Received coin bundles: display COINS = bundles * received-bundle-size,
    -- not the raw bundle count (and makes Hamm's "50 coins" logic size-agnostic).
    local rb = (SETTINGS and tonumber(SETTINGS.coinsanity_received_bundle_size)) or 5
    o.AcquiredCount = (o.AcquiredCount or 0) + rb
  elseif CONSUMABLE[code] then
    local cap = TOY_BUNDLE_CODES[code] and TOY_MAX or nil
    o.AcquiredCount = (o.AcquiredCount or 0) + 1
    if cap and o.AcquiredCount > cap then o.AcquiredCount = cap end
  else
    o.Active = true
  end
  if MARKED[code] then paintMark(code) end
  refreshGoalMarks()
  recomputeCoinCounts()   -- a new gadget can change how many coins are reachable
end

local function onLocation(location_id, location_name)
  TS2_CHECKED[location_id] = true
  clearLoc(location_id)
  markDelivered(location_id)
  refreshGoalMarks()        -- per-category mission quotas count checked locations
  recomputeCoinCounts()
end
local function onStorage(key, value)
  if key == LEVEL_KEY then
    activateTab(value)
  elseif key == HINTS_KEY then
    applyHints(value)
  elseif WALLET_KEYS[key] then
    applyWallet(key, value)
  end
end
local function onRetrieved(key, value)      onStorage(key, value) end
local function onSetReply(key, value, old)  onStorage(key, value) end

Archipelago:AddClearHandler("ts2_clear", onClear)
Archipelago:AddItemHandler("ts2_item", onItem)
Archipelago:AddLocationHandler("ts2_loc", onLocation)
Archipelago:AddRetrievedHandler("ts2_get", onRetrieved)
Archipelago:AddSetReplyHandler("ts2_setreply", onSetReply)
print("[TS2] autotracking loaded")
