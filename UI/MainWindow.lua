local _, ns = ...

-- The Goldwise window: a status line, a tab for each list, and the page
-- for a single item. Built on Blizzard's own panel template, so it picks
-- up the game's frame art, close button and title bar for free.

local Theme = ns.Theme

-- Tall enough for the tabs that don't scroll. The Money tab, which has
-- the most to fit, scrolls inside it.
local WIDTH, HEIGHT = 780, 570

-- What the portrait says when pointed at. The About tab has the long
-- version.
local ABOUT = "A clear guide to buying and selling. It tracks prices for what you carry "
    .. "and tells you what's worth doing with it."

-- The tabs along the bottom edge, in order. Each names the page it shows
-- (a field on the window) and how to bring that page up to date. Whatever
-- refresh returns goes in the footer.
local TABS = {
    {
        label = "Assets",
        page = "List",
        refresh = function(page)
            local total = page:Refresh()
            local parts = {}
            if total > 0 then
                table.insert(
                    parts,
                    ("About %s from what's marked Sell."):format(Theme.Coins(total))
                )
            end

            -- In the first few days there are prices but nothing to judge
            -- them against. Say so, and say that it passes, so a list of
            -- cautious verdicts doesn't look like all there is.
            local days = ns.Ledger.DaysRecorded(ns.Market.Current())
            local needed = ns.Stats.DAYS_FOR_USUAL
            if days > 0 and days < needed then
                local early = "Day %d of your price history. "
                    .. "Trends and sharper advice come after day %d."
                table.insert(parts, early:format(days, needed))
            end
            return table.concat(parts, " ")
        end,
    },
    {
        label = "Prospects",
        page = "Prospects",
        refresh = function(page)
            -- The tab has more than one thing it can show, and knows what
            -- to say about each.
            return page:Refresh()
        end,
    },
    {
        label = "Money",
        page = "Money",
        refresh = function(page)
            -- What needs saying depends on which of its views is on show.
            return page:Refresh()
        end,
    },
    {
        label = "Places",
        page = "Places",
        refresh = function(page)
            page:Refresh()
            if ns.Directory.HasQuestie() then
                return "Nearest in a straight line. For a craft, the nearest trainer "
                    .. "who can teach you more at your skill."
            end
            return "Goldwise learns places as you visit them. "
                .. "With Questie installed it knows them from the start."
        end,
    },
    {
        label = "Recipes",
        page = "Recipes",
        refresh = function(page)
            page:Refresh()
            return "Click a recipe for its history, or its pin for the vendor. "
                .. "Vendor lists from What's Training?."
        end,
    },
    {
        label = "Items",
        page = "Items",
        refresh = function(page)
            -- Whether the search found more than it can list is the
            -- tab's to say.
            return page:Refresh()
        end,
    },
    {
        label = "About",
        page = "About",
        refresh = function() end,
    },
}

local window
local currentTab = 1

-- How far the scan in progress has got, or nil when idle. The deep scan
-- knows how much there is to do; the ordinary one doesn't.
local scanProgress, scanTotal

-- Why the last scan gave up, if it did. Shown until the next one starts.
local stopReason

-- What we know about how fresh the prices are.
local function PriceAgeText()
    local marketKey = ns.Market.Current()
    local lastScan = ns.Ledger.LastScan(marketKey)

    -- The feed may cover this market too. Wherever its prices can appear,
    -- say where they come from, as Blizzard's terms ask.
    local feedUpdated = ns.Feed.UpdatedAt(marketKey)

    if lastScan then
        local text = ("%s. Prices read %s."):format(
            ns.Market.Label(marketKey),
            ns.Ago(GetServerTime() - lastScan)
        )
        if feedUpdated then
            text = text .. " Gaps filled from " .. ns.Feed.SOURCE .. "."
        end
        return text
    end

    -- Nothing of the player's own yet.
    if feedUpdated then
        return ("Prices from %s, updated %s. Visit an auction house for live ones."):format(
            ns.Feed.SOURCE,
            ns.Ago(GetServerTime() - feedUpdated)
        )
    elseif ns.Market.IsOpen() then
        return "No prices yet. Press Read prices to fetch them."
    end
    return "No prices yet. Open an auction house and Goldwise will read it."
end

local function StatusText()
    if ns.Scanner.IsScanning() then
        if scanProgress and scanTotal then
            return ("Reading every auction: %s of %s..."):format(
                FormatLargeNumber(scanProgress),
                FormatLargeNumber(scanTotal)
            )
        elseif scanProgress then
            return ("Reading the auction house: %s items so far..."):format(
                FormatLargeNumber(scanProgress)
            )
        end
        return "Reading the auction house..."
    end

    -- The reason a read stopped has the line to itself. With the age of
    -- the prices tacked on, neither fits.
    return stopReason or PriceAgeText()
end

local function RefreshStatus()
    if window and window:IsShown() then
        window.Status:SetText(StatusText())
    end
end

local function Refresh()
    if not window or not window:IsShown() then
        return
    end

    window.Status:SetText(StatusText())
    window.ScanButton:SetEnabled(ns.Market.IsOpen() and not ns.Scanner.IsScanning())

    -- The crafting tree is made of prices and names, and both can change
    -- under it. While it or an item's page covers the tab, the tab isn't
    -- rebuilt: nobody can see it, and it catches up when they go back.
    -- The footer stays the tab's.
    if window.Tree:IsShown() then
        window.Tree:Refresh()
        return
    elseif window.Detail:IsShown() then
        return
    end

    -- Only the tab on show is rebuilt. The others catch up when the
    -- player switches to them.
    local tab = TABS[currentTab]
    window.Footer:SetText(tab.refresh(window[tab.page]) or "")
end

-- Puts away every tab's page, and the two pages that can cover them.
local function HidePages()
    for _, tab in ipairs(TABS) do
        window[tab.page]:Hide()
    end
    window.Detail:Hide()
    window.Tree:Hide()
end

local function ShowTab(index)
    currentTab = index
    -- Opened again on the same tab, this session or the next.
    ns.settings.windowTab = TABS[index].page
    PanelTemplates_SetTab(window, index)

    HidePages()
    window[TABS[index].page]:Show()
    Refresh()
end

-- Back from an item's page or the crafting tree to the tab underneath.
local function ShowCurrentTab()
    ShowTab(currentTab)
end

-- Whether the item's page on show was reached from the crafting tree,
-- in which case that's where Back returns to.
local detailFromTree = false

local function ShowDetail(row)
    detailFromTree = false
    HidePages()
    window.Detail:ShowItem(row)
end

-- Back from an item's page: to the tree if that's where it was opened
-- from, with the trail the player had walked still in place, and to the
-- tab otherwise.
local function LeaveDetail()
    if detailFromTree then
        detailFromTree = false
        HidePages()
        window.Tree:Show()
        window.Tree:Refresh()
    else
        ShowCurrentTab()
    end
end

local function CreateTabs(frame)
    for index, definition in ipairs(TABS) do
        -- The template adds each tab to frame.Tabs for us.
        local tab = CreateFrame("Button", nil, frame, "PanelTabButtonTemplate")
        tab:SetID(index)
        tab:SetText(definition.label)
        PanelTemplates_TabResize(tab, 0)
        tab:SetScript("OnClick", function(self)
            ShowTab(self:GetID())
        end)

        -- Only the first needs placing. SetNumTabs chains the rest to it.
        if index == 1 then
            tab:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 11, 2)
        end
    end

    -- Back on the tab it was left on, last session included.
    local remembered = ns.settings.windowTab
    for index, definition in ipairs(TABS) do
        if definition.page == remembered then
            currentTab = index
        end
    end

    PanelTemplates_SetNumTabs(frame, #TABS)
    PanelTemplates_SetTab(frame, currentTab)
end

-- Tells anyone who points at the goblin what Goldwise is.
local function CreatePortraitTooltip(frame)
    local hover = CreateFrame("Frame", nil, frame)
    hover:SetAllPoints(frame:GetPortrait())
    hover:SetFrameLevel(frame.CloseButton:GetFrameLevel())

    -- It only wants to know the mouse is there. Clicks go through to the
    -- window, so it can still be dragged by this corner.
    hover:SetMouseClickEnabled(false)
    hover:SetMouseMotionEnabled(true)

    hover:SetScript("OnEnter", function(self)
        local muted = Theme.MUTED
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Goldwise", unpack(Theme.COIN))
        GameTooltip:AddLine(ABOUT, 1, 1, 1, true)

        local version = C_AddOns.GetAddOnMetadata(ns.name, "Version")
        if version then
            GameTooltip:AddLine("Version " .. version, muted[1], muted[2], muted[3])
        end
        GameTooltip:Show()
    end)
    hover:SetScript("OnLeave", GameTooltip_Hide)
end

-- A small cog beside the close button that opens Goldwise's options, the
-- one the game uses for settings on its own panels.
local function CreateOptionsButton(frame)
    local button = CreateFrame("Button", nil, frame)
    button:SetSize(16, 16)
    button:SetPoint("RIGHT", frame.CloseButton, "LEFT", -2, 0)
    button:SetFrameLevel(frame.CloseButton:GetFrameLevel())

    local cog = button:CreateTexture(nil, "ARTWORK")
    cog:SetAtlas("questlog-icon-setting")
    cog:SetAllPoints()

    local glow = button:CreateTexture(nil, "HIGHLIGHT")
    glow:SetAtlas("questlog-icon-setting")
    glow:SetBlendMode("ADD")
    glow:SetAlpha(0.4)
    glow:SetAllPoints()

    button:SetScript("OnClick", function()
        ns.OpenOptions()
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Options")
        GameTooltip:AddLine(
            "Prompts, tooltips, how prices are read, and the dismissed recipes.",
            1,
            1,
            1,
            true
        )
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)
    return button
end

-- A button on the title bar, left of the cog, that puts the session
-- tracker on screen or takes it off. It stays lit while the tracker is
-- showing, so it says which way it'll go.
local function CreateSessionButton(frame, beside)
    local button = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    button:SetHeight(18)
    button:SetPoint("RIGHT", beside, "LEFT", -6, 0)
    button:SetFrameLevel(frame.CloseButton:GetFrameLevel())
    -- Named in full, with a coin in front: "Session" alone didn't say it
    -- opened anything.
    button:SetText("|TInterface\\MoneyFrame\\UI-GoldIcon:12:12|t Session tracker")
    button:SetWidth(button:GetFontString():GetStringWidth() + 20)

    local function Update()
        if ns.SessionTrackerShown() then
            button:LockHighlight()
        else
            button:UnlockHighlight()
        end
    end

    button:SetScript("OnClick", function()
        ns.ToggleSessionTracker()
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Session tracker")
        GameTooltip:AddLine(
            ns.SessionTrackerShown() and "Click to take it off the screen."
                or "Click for a small panel to keep on screen: what this session has "
                    .. "earned or lost, and what your bags are worth at the prices "
                    .. "Goldwise would sell them for. /gw session does the same.",
            1,
            1,
            1,
            true
        )
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)

    ns.Subscribe("SESSION_TRACKER_TOGGLED", Update)
    Update()
end

-- Stands in for the Money tab when its file hasn't been loaded. The game
-- only reads files an update adds when it starts, so after a /reload the
-- tab can be missing while the rest of the window is there.
local function CreateRestartPage(parent)
    local page = CreateFrame("Frame", nil, parent)
    page:SetAllPoints()
    page:Hide()

    local text = page:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
    text:SetPoint("CENTER", 0, 20)
    text:SetWidth(500)
    text:SetText("Restart the game to finish updating Goldwise.")

    function page:Refresh()
        return ""
    end
    return page
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "GoldwiseWindow", UIParent, "ButtonFrameTemplate")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER")
    frame:SetTitle("Goldwise")
    frame:SetPortraitTextureRaw(Theme.PORTRAIT)
    CreatePortraitTooltip(frame)
    CreateSessionButton(frame, CreateOptionsButton(frame))
    frame:Hide()

    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    -- The tabs hang below the frame's own edge. Count them as part of it,
    -- or the window can be dragged until they're off the screen.
    frame:SetClampRectInsets(0, 0, 0, -30)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

    -- Lets Escape close the window like any other panel. Going through
    -- ShowUIPanel instead would refuse to open it in combat.
    table.insert(UISpecialFrames, frame:GetName())

    -- The strip between the title bar and the inset, clear of the portrait.
    frame.Status = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    frame.Status:SetPoint("TOPLEFT", 66, -34)
    frame.Status:SetPoint("RIGHT", -16, 0)
    frame.Status:SetJustifyH("LEFT")
    frame.Status:SetWordWrap(false)

    -- The bar along the bottom edge.
    frame.ScanButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.ScanButton:SetSize(110, 22)
    frame.ScanButton:SetPoint("BOTTOMRIGHT", -8, 4)
    frame.ScanButton:SetText("Read prices")
    frame.ScanButton:SetScript("OnClick", function()
        ns.Scanner.ReadPrices()
    end)

    frame.Footer = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    frame.Footer:SetPoint("BOTTOMLEFT", 14, 10)
    frame.Footer:SetPoint("RIGHT", frame.ScanButton, "LEFT", -10, 0)
    frame.Footer:SetJustifyH("LEFT")
    frame.Footer:SetWordWrap(false)

    frame.List = ns.ShelfList.Create(frame.Inset, ShowDetail)
    frame.Prospects = ns.ProspectList.Create(frame.Inset, ShowDetail)
    frame.Money = ns.MoneyTab and ns.MoneyTab.Create(frame.Inset) or CreateRestartPage(frame.Inset)
    frame.Places = ns.PlacesTab.Create(frame.Inset)
    frame.Recipes = ns.RecipesTab.Create(frame.Inset)
    frame.Items = ns.ItemsTab.Create(frame.Inset)
    frame.About = ns.AboutTab.Create(frame.Inset)
    frame.Detail = ns.ItemDetail.Create(frame.Inset, LeaveDetail)
    frame.Tree = ns.CraftTreeView.Create(frame.Inset, ShowCurrentTab, function(itemID)
        ns.ShowItemHistory(itemID)
        detailFromTree = true
    end)
    CreateTabs(frame)

    frame:SetScript("OnShow", function(self)
        Refresh()
        ns.OfferNews(self)
    end)
    return frame
end

--- Opens the window, or closes it if it's already open.
function ns.ToggleWindow()
    if not window then
        window = CreateWindow()
        -- On the tab it was last left on, not whichever page was made
        -- showing.
        ShowTab(currentTab)
    end
    window:SetShown(not window:IsShown())
end

--- Opens the window, and leaves it be if it's open already.
function ns.ShowWindow()
    if not window then
        window = CreateWindow()
        -- On the tab it was last left on, not whichever page was made
        -- showing.
        ShowTab(currentTab)
    end
    window:Show()
end

-- Tabs that have since become part of another, and where they went.
local MERGED_TABS = { Purse = "Money", Profit = "Money" }

--- Opens the window on a particular tab.
---@param page string  the tab's page, as named in TABS: "Recipes", say
function ns.ShowWindowTab(page)
    page = MERGED_TABS[page] or page
    ns.ShowWindow()
    for index, tab in ipairs(TABS) do
        if tab.page == page then
            ShowTab(index)
            return
        end
    end
end

--- Opens the window on one item's price history, whether or not the
--- player is carrying any.
---@param itemID number
---@param link string|nil  the item's link, if there is one to hand
function ns.ShowItemHistory(itemID, link)
    local marketKey = ns.Market.Current()
    local name, itemLink, quality, _, _, _, _, _, _, icon = C_Item.GetItemInfo(link or itemID)
    local count = ns.Bags.Counts()[itemID] or 0

    -- Asking about an item is a sign of interest in it. Follow it from
    -- here on, so the history is longer the next time they look.
    ns.Ledger.Track(marketKey, itemID)

    local row = ns.Assets.Describe({
        itemID = itemID,
        name = name,
        icon = icon or C_Item.GetItemIconByID(itemID),
        quality = quality,
        link = itemLink or link,
        count = count,
    }, marketKey)

    -- A verdict is advice on what to do with a holding. With nothing
    -- held, there's none to give.
    if count == 0 then
        row.advice = { verb = ns.Advice.UNKNOWN, reason = "You aren't carrying any of these." }
    end

    ns.ShowWindow()
    ShowDetail(row)
end

--- Opens the window on the Items tab, searching for something.
---@param text string  part of a name, or an item link
function ns.FindItems(text)
    ns.ShowWindowTab("Items")
    window.Items:Find(text)
end

--- Opens the window on one item's crafting tree: what it's made from and
--- what it goes into.
---@param itemID number
function ns.ShowCraftTree(itemID)
    ns.ShowWindow()
    HidePages()
    window.Tree:ShowItem(itemID)
end

-- Opens the history of whatever the player last pointed at.
local function ShowPointedAtItem()
    local itemID, link = ns.PointedAtItem()
    if itemID then
        ns.ShowItemHistory(itemID, link)
    else
        ns.Print("Point at an item first, then try again.")
    end
end

-- Opens the crafting tree of whatever the player last pointed at.
local function ShowPointedAtTree()
    local itemID = ns.PointedAtItem()
    if itemID then
        ns.ShowCraftTree(itemID)
    else
        ns.Print("Point at an item first, then try again.")
    end
end

-- Keeping it current ----------------------------------------------------------

ns.Subscribe("SCAN_STARTED", function()
    scanProgress, scanTotal = nil, nil
    stopReason = nil
    Refresh()
end)

-- Only the status line changes mid-scan. Redrawing the whole list for
-- every page would be wasted work.
ns.Subscribe("SCAN_PROGRESS", function(done, total)
    scanProgress, scanTotal = done, total
    RefreshStatus()
end)

-- The new prices have already redrawn the list by the time this arrives
-- (see PRICES_CHANGED below), so there's only the status left to update.
ns.Subscribe("SCAN_FINISHED", function()
    stopReason = nil
    RefreshStatus()
end)

ns.Subscribe("SCAN_STOPPED", function(reason)
    stopReason = reason
    Refresh()
end)

ns.Subscribe("AUCTION_HOUSE_OPENED", function()
    stopReason = nil
    Refresh()
end)

for _, message in ipairs({
    "PRICES_CHANGED",
    "BAGS_CHANGED",
    "CRAFTS_CHANGED",
    "COURSE_CHANGED",
    "ITEM_NAMES_LOADED",
    "PROFILE_CHANGED",
    "SETTINGS_CHANGED",
    "WATCH_CHANGED",
    "AUCTION_HOUSE_CLOSED",
}) do
    ns.Subscribe(message, Refresh)
end

-- Money, durability, trades and time played change constantly, and only
-- the Money tab cares. One coin picked up says so several ways at once
-- (the purse, the session, the activity record), so the redraw waits for
-- the next frame and is done once for all of them.
local moneyRedrawWaiting = false

for _, message in ipairs({
    "PURSE_CHANGED",
    "TRADE_CHANGED",
    "ACTIVITY_CHANGED",
    "SESSION_CHANGED",
}) do
    ns.Subscribe(message, function()
        if TABS[currentTab].page ~= "Money" or moneyRedrawWaiting then
            return
        end
        moneyRedrawWaiting = true
        C_Timer.After(0, function()
            moneyRedrawWaiting = false
            Refresh()
        end)
    end)
end

-- Likewise a newly learned place. It also names a trainer on the Money
-- tab's map menu, but that's built fresh each time it's opened.
ns.Subscribe("PLACES_CHANGED", function()
    if TABS[currentTab].page == "Places" then
        Refresh()
    end
end)

-- Ways in ---------------------------------------------------------------------

-- More gold than this isn't a goal, it's a typo (or "inf", which Lua will
-- happily read as a number).
local MAX_GOAL_GOLD = 1e7

-- "/gw goal 50" sets a savings target of 50 gold; "/gw goal off" clears it.
local function SetGoal(amount)
    local gold = tonumber(amount)
    if gold and gold > 0 and gold <= MAX_GOAL_GOLD then
        ns.settings.goalCopper = math.floor(gold * ns.COPPER_PER_GOLD)
        ns.Print("Saving toward %s. The Money tab tracks it.", ns.Money(ns.settings.goalCopper))
    elseif amount == "off" or amount == "0" then
        ns.settings.goalCopper = nil
        ns.Print("Savings goal cleared.")
    else
        ns.Print("Give an amount in gold, like /gw goal 50, or /gw goal off to clear it.")
        return
    end
    ns.Publish("SETTINGS_CHANGED")
end

SLASH_GOLDWISE1 = "/goldwise"
SLASH_GOLDWISE2 = "/gw"
SlashCmdList.GOLDWISE = function(message)
    message = strtrim(message or "")

    -- "/gw find linen" searches the Items tab. Taken first, and with the
    -- text as typed, so "/gw find [Linen Cloth]" searches too.
    local first, rest = message:match("^(%S*)%s*(.-)$")
    if first:lower() == "find" or first:lower() == "search" then
        ns.FindItems(rest)
        return
    end

    -- An item shift-clicked into the command: "/gw [Light Leather]" for
    -- its price history, "/gw tree [Light Leather]" for its crafting tree.
    local linkedItem = message:match("|Hitem:(%d+)")
    if linkedItem and message:lower():find("^watch[%s|]") then
        local watching = ns.Watch.Toggle(tonumber(linkedItem))
        ns.Print(
            watching and "Watching %s. It's on the Assets tab, under Watched."
                or "No longer watching %s.",
            message:match("|c.-|h|r") or ("item " .. linkedItem)
        )
        return
    elseif linkedItem and message:lower():find("^tree[%s|]") then
        ns.ShowCraftTree(tonumber(linkedItem))
        return
    elseif linkedItem then
        ns.ShowItemHistory(tonumber(linkedItem), message:match("|c.-|h|r"))
        return
    end

    -- "/gw watch [Linen Cloth]" starts or stops watching it.
    if linkedItem == nil and first:lower() == "watch" then
        -- The Assets list makes this when the window is first built.
        ns.ShowWindowTab("List")
        if ns.ShowWatchList then
            ns.ShowWatchList()
        end
        return
    end

    local command, argument = message:lower():match("^(%S*)%s*(.-)$")
    if command == "goal" then
        SetGoal(argument)
    elseif command == "history" then
        ShowPointedAtItem()
    elseif command == "tree" then
        ShowPointedAtTree()
    elseif command == "check" then
        ns.RunCheck()
    elseif command == "report" or command == "bug" then
        ns.ShowReport()
    elseif command == "idea" or command == "ideas" or command == "feedback" then
        ns.ShowIdeas()
    elseif command == "news" or command == "new" then
        ns.ShowWindow()
        ns.ShowNewsBeside(window)
    elseif command == "session" or command == "tracker" then
        ns.ToggleSessionTracker()
    elseif command == "demo" and ns.ToggleDemo then
        -- Only on dev: release builds leave the demo out (see .pkgmeta).
        ns.ToggleDemo()
    else
        ns.ToggleWindow()
    end
end

-- The key bindings, declared in Bindings.xml. The game finds the
-- functions and these labels by name, so they have to be global.
BINDING_NAME_GOLDWISE_HISTORY = "Price history for the item under the mouse"
BINDING_NAME_GOLDWISE_TREE = "Crafting tree for the item under the mouse"

function Goldwise_ShowHoveredItemHistory()
    ShowPointedAtItem()
end

function Goldwise_ShowHoveredItemTree()
    ShowPointedAtTree()
end

-- The click that opens the crafting tree from an item is in Shortcuts.lua,
-- with the page where it and these keys are set.

-- Named in the TOC file. The client calls it when the player picks Goldwise
-- from the addon list by the minimap. Right-click goes to the options, the
-- same as on the minimap button.
function Goldwise_OnAddonCompartmentClick(_, mouseButton)
    if mouseButton == "RightButton" then
        ns.OpenOptions()
    else
        ns.ToggleWindow()
    end
end
