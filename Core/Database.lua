local addonName, ns = ...

-- Saved data.
--
-- One account-wide table, GoldwiseDB, laid out like this:
--
--   schema     version of this layout, for migrations
--   settings   the player's options
--   markets    price data, one entry per auction house market (see Ledger)
--   feedHouses which house in the price feed serves each market (see Feed)
--   deposits   what listing costs on each market, as measured (see Deposit)
--   characters what each character held when last played (see Characters)
--   banks      what's in each character's bank, and the shared one (see Bank)
--   crafts     the recipes each character knows (see Crafts)
--   drops      what each kind of creature the account has looted dropped,
--              by npcID: kills, skinnings, coin and items (see Drops)
--   dropsCorpses  the corpses looted just before a logout or reload, kept
--              for a few minutes so one isn't counted twice (see Drops)
--   dropsVersion  which way of keeping drops records made them; older
--              ones are let go (see Drops)
--   keep       what the player has said isn't for sale (see Keep)
--   listings   what each character has up for auction, as of their last
--              visit to the auction house (see Listings)
--   purse      money in and out, and coin held, by the hour, for the
--              account and each character (see Purse)
--   trade      auction sales, purchases and deposits by day (see Trade)
--   worth      coin and goods by day (see Worth)
--   directory  trainers and services the account has visited (see Directory)
--   training   what class trainers charge, and what each character has
--              still to learn (with unlearned; see Training)
--   vendorPrices  what vendors were seen to ask for recipes (see Recipes)
--   ignoredRecipes  recipes the player has dismissed from the recipe card
--              (see Recipes)
--   sessions   each character's current play session (see Session)
--   places     where auction houses are, learned by opening them, by map
--              (see NextStep)
--   newsSeen   which what's-new notes have been shown (see NextStep)
--   lastDeepScan  when the account's deep scan cooldown was last spent
--              (see DeepScan)
--   itemNames  every item name come across, with the day it was last
--              seen, for the Items tab's search (see Names)
--   log        the last couple of hundred diagnostic lines
--   errors     faults noted for a bug report
--
-- Most of these are made the first time they're needed, by the file that
-- owns them.
--
-- Forever's beta builds had a bug where saved data was written but not read
-- back. It's fixed in the build we developed on, but the lesson stands:
-- never assume the table is there, and never replace what did load with
-- defaults. We only ever fill in what's missing.

local SCHEMA = 2

local DEFAULT_SETTINGS = {
    -- Scan when the auction house opens, unless we scanned recently.
    autoScan = true,

    -- "Recently", in seconds.
    scanInterval = 15 * 60,

    -- Use the deep scan (every individual auction) when its fifteen-minute
    -- cooldown allows, falling back to the ordinary one.
    deepScan = true,

    -- Days of history to keep for items the player holds or follows. This
    -- is what the player's own game has read, so how long it's kept is up
    -- to them. (The feed is another matter: Blizzard's terms hold that to
    -- thirty days, and the collector sees to it.)
    historyDays = 90,

    -- Days of whole-market snapshots to keep. These are large, so not many.
    marketDays = 10,

    -- Whether the goblin delivers advice at full volume.
    auditorMode = false,

    -- The button on the minimap's rim, and where on the rim it sits, in
    -- degrees anticlockwise from three o'clock.
    minimapButton = true,
    minimapAngle = 215,

    -- The small panel on top of the auction house window that says what
    -- Goldwise is reading and what it found.
    scanPanel = true,

    -- A gold rim and coin on items in bags and the bank that are worth
    -- taking to the auction house.
    markSellable = true,

    -- The unprompted cards (an auction house worth a visit, a recipe for
    -- sale nearby, a word before vendoring), and whether they make a sound.
    cityPrompt = true,
    recipePrompt = true,
    -- The same card also points out recipes sold nearby that would fetch
    -- a good deal more at auction, whether or not the player can use them:
    -- at least resaleShare percent more than the vendor asks, after the
    -- auction house's cut. The Prospects list goes by the same figure.
    resalePrompt = true,
    resaleShare = 25,
    vendorCheck = true,
    promptSound = false,
    -- Whether a card puts itself away after a while. Otherwise it stays
    -- until it's closed.
    cardsPutAway = false,

    -- An auction price on item tooltips. Skipped when another addon is
    -- already showing one for the item, unless tooltipPriceAlways.
    tooltipPrice = true,
    tooltipPriceAlways = false,

    -- The verdict (sell, hold, vendor, keep) on the tooltip of anything
    -- in the player's bags.
    tooltipVerdict = true,

    -- A small price chart under item tooltips, for items with history.
    tooltipChart = true,

    -- A tooltip line saying how many of an item the player's other
    -- characters carry. Left to Bagnon when that's installed.
    tooltipHeld = true,

    -- A tooltip line, on things the player can make or make something
    -- from, saying how to open their crafting tree.
    tooltipTree = true,

    -- What an enemy is worth a kill, from the player's own loot: on its
    -- tooltip, and as a small coin over its nameplate. The coin is off to
    -- begin with, since nameplates are crowded enough.
    mobValueTooltip = true,
    mobValuePlates = false,

    -- A strip over the bank window, while it's open, saying what's in the
    -- bank would fetch.
    bankValue = true,

    -- Which click on an item opens its crafting tree: a place in the
    -- list in UI\Shortcuts.lua, or 0 for none.
    treeClick = 1,

    -- Trade prices with other Goldwise players over a hidden chat channel.
    sharePrices = true,

    -- Whether the list shows every character's holdings or just this one's.
    allCharacters = true,

    -- How the Assets list is ordered: "value", "name" or "verdict".
    assetsSort = "value",

    -- How long a stretch each bar of the Purse chart covers: a place in
    -- the list in UI\PurseTab.lua. And whether that chart shows a line of
    -- coin held in place of the bars.
    purseSpan = 1,

    -- How finely the Profit chart cuts up time: 0 to choose for itself,
    -- or a place in the list in UI\ProfitTab.lua.
    profitScale = 0,
    purseCoin = false,

    -- Whether the Money tab shows the whole account's money or one
    -- character's, and which other character if it isn't the one being
    -- played. It starts on the whole account, and remembers.
    moneyAccountWide = true,
    moneyViewing = nil,

    -- What the Money tab looks back over: "session", "week" or "month";
    -- and which of "What you did" (1) and "What you traded" (2) it shows.
    moneyPeriod = "month",
    moneyView = 1,

    -- The window's tab last on show, by its page name, to open on again.
    windowTab = nil,

    -- The session tracker: whether it's on screen, and whether it's
    -- pinned where it is. Where it is goes in sessionTrackerPoint, once
    -- it's been moved.
    sessionTracker = false,
    sessionTrackerLocked = false,
    -- Its sections (coin in and out, and what the bags would fetch), and
    -- whether the bags' gains count towards its total.
    sessionTrackerCoin = true,
    sessionTrackerBags = true,
    sessionTrackerCountBags = false,
    -- Whether what the bags would fetch takes in the bank as well.
    sessionTrackerBank = false,
    -- Whether it's folded down to one line.
    sessionTrackerFolded = false,

    -- What an item's price history page draws: a place in the list in
    -- UI\ItemDetail.lua.
    historyView = 1,
}

-- The options page needs these too, for its "Defaults" button.
ns.DEFAULT_SETTINGS = DEFAULT_SETTINGS

-- Copies defaults into target wherever target has no value of its own.
local function FillDefaults(target, defaults)
    for key, value in pairs(defaults) do
        if target[key] == nil then
            target[key] = type(value) == "table" and CopyTable(value) or value
        end
    end
end

-- Returns db[key] if it's a table, otherwise puts a fresh one there.
local function EnsureTable(db, key)
    if type(db[key]) ~= "table" then
        db[key] = {}
    end
    return db[key]
end

-- The realm this character was filed under before the game stopped saying,
-- read from the keys of the saved characters ("Bjorn-CAMWOW US1 Realm 1
-- PvE"). Failing that, the one realm every known character shares. Nil if
-- the characters don't settle it.
local function RealmFromRoster()
    local roster = ns.db and ns.db.characters
    if type(roster) ~= "table" then
        return nil
    end

    local me = UnitName("player")
    local mine, everyone = {}, {}
    for key in pairs(roster) do
        local who, where = tostring(key):match("^([^-]+)%-(.+)$")
        if where then
            everyone[where] = true
            if who == me then
                mine[where] = true
            end
        end
    end

    local function OnlyOne(set)
        local found = next(set)
        if found and next(set, found) == nil then
            return found
        end
    end
    return OnlyOne(mine) or OnlyOne(everyone)
end

--- The realm's name, which on Forever also carries the ruleset ("CAMWOW
--- US1 Realm 1 PvE"). The game can give it as blank, for a while after
--- logging in or for a whole session, and records filed under a blank
--- realm turned up as a second "Bjorn" beside the first, with prices
--- filed under a market of unknown ruleset. So the last name seen is kept
--- and stands in until the game says it again, and before there is one
--- the saved characters say where this one lives.
---@return string realm  "" only if nothing has ever said
function ns.RealmName()
    local realm = GetRealmName()
    if type(realm) == "string" and realm ~= "" then
        if ns.db then
            ns.db.realm = realm
        end
        return realm
    end

    if not ns.db then
        return ""
    end
    if not ns.db.realm then
        ns.db.realm = RealmFromRoster()
    end
    return ns.db.realm or ""
end

ns.OnEvent("ADDON_LOADED", function(name)
    if name ~= addonName then
        return
    end

    if type(GoldwiseDB) ~= "table" then
        GoldwiseDB = {}
    end

    local db = GoldwiseDB
    local settings = EnsureTable(db, "settings")

    -- Schema 2 brought the default history length down from 180 days to
    -- 90. Before then there was no way to choose it, so anyone holding the
    -- old figure simply moves to the new one.
    if (db.schema or SCHEMA) < 2 and settings.historyDays == 180 then
        settings.historyDays = nil
    end
    db.schema = SCHEMA

    FillDefaults(settings, DEFAULT_SETTINGS)
    EnsureTable(db, "markets")
    EnsureTable(db, "places")

    ns.db = db
    ns.settings = db.settings

    ns.Publish("DATABASE_READY")
end)

-- Diagnostics -----------------------------------------------------------------

-- A short running log, kept in the saved data. When a scan misbehaves on
-- someone's machine, this is what tells us what happened without asking
-- them to reproduce it.
local LOG_LIMIT = 200

--- Adds a line to the diagnostic log. Arguments are as for string.format.
function ns.Log(text, ...)
    -- Things can happen before the saved data has loaded. Rare, and not
    -- worth holding on to.
    if not ns.db then
        return
    end

    if select("#", ...) > 0 then
        text = text:format(...)
    end

    local log = EnsureTable(ns.db, "log")
    table.insert(log, date("%m-%d %H:%M:%S ") .. text)
    while #log > LOG_LIMIT do
        table.remove(log, 1)
    end
end

-- Errors of our own, kept for bug reports. The same error tends to repeat,
-- so each is kept once with a count.
local ERROR_LIMIT = 20

-- Whether the player has been told this session that something went wrong.
local errorMentioned = false

-- The last error noted and when, to tell a repeat from an echo.
local lastNoted, lastNotedAt = nil, 0

--- Notes an error raised by one of Goldwise's own handlers.
---@param message string  the error text
---@param stack string    where it happened
function ns.NoteError(message, stack)
    if not ns.db then
        return
    end

    local errors = EnsureTable(ns.db, "errors")
    message = tostring(message)

    -- One failure can reach us twice: where Events.lua catches it, and
    -- again in the error handler below that it's passed on to. Count it
    -- once.
    local now = GetTime()
    if message == lastNoted and now - lastNotedAt < 1 then
        return
    end
    lastNoted, lastNotedAt = message, now

    for _, known in ipairs(errors) do
        if known.message == message then
            known.count = known.count + 1
            known.at = date("%m-%d %H:%M:%S")
            return
        end
    end

    table.insert(errors, {
        message = message,
        stack = stack,
        count = 1,
        at = date("%m-%d %H:%M:%S"),
        version = C_AddOns.GetAddOnMetadata(addonName, "Version"),
    })
    while #errors > ERROR_LIMIT do
        table.remove(errors, 1)
    end

    -- Once a session is enough. The game shows the error itself to
    -- anyone who has asked to see them; this is for everyone else.
    if not errorMentioned then
        errorMentioned = true
        ns.Print("Something went wrong inside Goldwise. Type /gw report to send in the details.")
    end
end

-- Errors in our event handlers are noted where they're caught (see
-- Events.lua). That leaves the ones raised from a button click or a timer,
-- which go straight to the game's error handler. So we stand in front of
-- it: anything that names Goldwise is noted, and everything, ours or not,
-- is passed on exactly as it came. Done at login, once the other addons
-- that take an interest in errors have put their own handlers in place.
ns.OnEvent("PLAYER_LOGIN", function()
    local passOn = geterrorhandler()

    seterrorhandler(function(message, ...)
        -- This now runs for every error in the game, so it must never be
        -- the thing that fails. Looking at the message is done under
        -- protection: in restricted content it can be a value we aren't
        -- allowed to read.
        pcall(function()
            local readable = type(message) == "string"
                and not (issecretvalue and issecretvalue(message))
            if readable and message:find(addonName, 1, true) then
                ns.NoteError(message, debugstack(3, 12, 0))
            end
        end)
        return passOn(message, ...)
    end)
end)

--- Returns the saved data for one market, creating it on first use.
---@param marketKey string  from ns.Market
---@return table market  { tracked = {}, daily = {}, lastScan = number|nil }
function ns.MarketData(marketKey)
    local market = EnsureTable(ns.db.markets, marketKey)
    EnsureTable(market, "tracked")
    EnsureTable(market, "daily")
    return market
end
