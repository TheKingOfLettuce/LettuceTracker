local _, LettuceTrackerNS = ...

local Widgets = LettuceTrackerNS.Widgets

LettuceTrackerNS.MainWindow = {}

local SAVE_KEY = "MainWindow"

local DROPDOWN_HEIGHT = 20
local BUTTON_WIDTH = 60
local BUTTON_HEIGHT = 22

local VIEWS = { "Character", "Account", "Session" }

local ROWS = {
    { Key = "Gold", Label = "Total Gold:" },
    { Key = "Kills", Label = "Total Kills:" },
    { Key = "Loot", Label = "Total Items:" },
    { Key = "SessionTime", Label = "Session Time:" },
}

-- What each tracker's setting and window are called, and where its button sits.
-- The keys match both the rows above and the fields in the saved stat tables
local TRACKERS = {
    Gold = { Setting = "TrackGold", Window = "GoldWindow", ButtonPoint = "BOTTOMLEFT", ButtonX = Widgets.PADDING },
    Kills = { Setting = "TrackKills", Window = "KillWindow", ButtonPoint = "BOTTOM", ButtonX = 0 },
    Loot = { Setting = "TrackLoot", Window = "LootWindow", ButtonPoint = "BOTTOMRIGHT", ButtonX = -Widgets.PADDING },
}

local _frame
local _rows
local _trackerButtons = {}
local _sessionResetButton
local _sessionSeconds = 0

local function CreateSimpleDropdown(parent, width, items, default, onSelect)
    local dropdown = CreateFrame("Frame", nil, parent, "UIDropDownMenuTemplate")

    UIDropDownMenu_SetWidth(dropdown, width)

    UIDropDownMenu_Initialize(dropdown, function(self, level)
        -- The open menu is a frame shared by every dropdown and isn't part of our window.
        -- Blizzard resets its scale right before calling this, so match the window here.
        -- There is no level when this runs during creation, only when the menu opens
        if level then
            _G["DropDownList" .. level]:SetScale(dropdown:GetEffectiveScale())
        end

        local info = UIDropDownMenu_CreateInfo()

        for _, value in ipairs(items) do
            info.text = value
            info.value = value
            info.checked = false
            info.isNotRadio = false
            info.func = function(self)
                UIDropDownMenu_SetSelectedValue(dropdown, self.value)
                UIDropDownMenu_SetText(dropdown, self.value)

                if onSelect then
                    onSelect(self.value)
                end
            end

            UIDropDownMenu_AddButton(info)
        end
    end)

    UIDropDownMenu_SetSelectedValue(dropdown, default)
    UIDropDownMenu_SetText(dropdown, default)

    return dropdown
end

function LettuceTrackerNS.MainWindow:Create()
    if _frame then return _frame end

    _frame = Widgets.CreateWindow({
        name = "LettuceStatsFrame",
        saveKey = SAVE_KEY,
        title = "Lettuce Tracker",
        width = 200,
        contentHeight = DROPDOWN_HEIGHT + Widgets.GetStatRowsHeight(#ROWS) + Widgets.ROW_SPACING + BUTTON_HEIGHT,
    })
    _rows = Widgets.CreateStatRows(_frame, ROWS, DROPDOWN_HEIGHT)

    local settingsButton = Widgets.CreateIconButton(_frame, 18, "Interface\\Buttons\\UI-OptionsButton", function()
        LettuceTrackerNS.SettingsWindow:Toggle()
    end)
    settingsButton:SetPoint("TOPLEFT", 2, -3)

    _sessionResetButton = Widgets.CreateIconButton(_frame, 16, "Interface\\Buttons\\UI-RefreshButton", function()
        LettuceTrackerNS.DB:ResetSessionDB()
        _sessionSeconds = 0
        self:RefreshEverything()
    end)
    _sessionResetButton:SetPoint("TOPLEFT", Widgets.PADDING, -33)

    self:CreateTrackerButtons()
    self:CreateDropdown()

    C_Timer.NewTicker(1, function()
        _sessionSeconds = _sessionSeconds + 1
        self:RefreshSessionTime()
    end)

    if Widgets.WasShown(SAVE_KEY) then
        self:Show()
    end

    return _frame
end

function LettuceTrackerNS.MainWindow:CreateTrackerButtons()
    for key, tracker in pairs(TRACKERS) do
        local button = CreateFrame("Button", nil, _frame, "UIPanelButtonTemplate")
        button:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
        button:SetPoint(tracker.ButtonPoint, tracker.ButtonX, Widgets.CONTENT_BOTTOM)
        button:SetText(key)
        button:SetScript("OnClick", function()
            LettuceTrackerNS[tracker.Window]:Toggle()
        end)
        _trackerButtons[key] = button

        self:SetTracked(key, LettuceTrackerCharacterDB.SettingsWindow[tracker.Setting])
    end
end

function LettuceTrackerNS.MainWindow:CreateDropdown()
    local settings = LettuceTrackerCharacterDB.SettingsWindow

    local dropdown = CreateSimpleDropdown(_frame, 120, VIEWS, settings.SelectView, function(value)
        settings.SelectView = value
        _sessionResetButton:SetShown(value == "Session")

        self:RefreshEverything()
        LettuceTrackerNS.GoldWindow:RefreshEverything()
        LettuceTrackerNS.KillWindow:RefreshEverything()
        LettuceTrackerNS.LootWindow:RefreshEverything()
    end)
    dropdown:SetPoint("TOP", 0, -25)

    _sessionResetButton:SetShown(settings.SelectView == "Session")
end

function LettuceTrackerNS.MainWindow:Toggle()
    if _frame:IsShown() then
        self:Hide()
    else
        self:Show()
    end
end

function LettuceTrackerNS.MainWindow:Show()
    _frame:Show()
    self:RefreshEverything()
end

function LettuceTrackerNS.MainWindow:Hide()
    _frame:Hide()
end

-- Shows or hides a tracker's button, called when its setting changes
function LettuceTrackerNS.MainWindow:SetTracked(key, tracked)
    _trackerButtons[key]:SetShown(tracked)

    if not tracked then
        LettuceTrackerNS[TRACKERS[key].Window]:Hide()
    end

    self:RefreshTotal(key)
end

function LettuceTrackerNS.MainWindow:RefreshEverything()
    for key in pairs(TRACKERS) do
        self:RefreshTotal(key)
    end

    self:RefreshSessionTime()
end

function LettuceTrackerNS.MainWindow:RefreshTotal(key)
    if not _frame or not _frame:IsShown() then
        return
    end

    local text = "N/A"

    if LettuceTrackerCharacterDB.SettingsWindow[TRACKERS[key].Setting] then
        text = LettuceTrackerNS.DB:GetSelectedView()[key].Total

        if key == "Gold" then
            text = C_CurrencyInfo.GetCoinTextureString(text)
        end
    end

    _rows[key].Value:SetText(text)
end

function LettuceTrackerNS.MainWindow:RefreshSessionTime()
    if not _frame or not _frame:IsShown() then
        return
    end

    local h = math.floor(_sessionSeconds / 3600)
    local m = math.floor((_sessionSeconds % 3600) / 60)
    local s = math.floor(_sessionSeconds % 60)

    _rows.SessionTime.Value:SetText(string.format("%02d:%02d:%02d", h, m, s))
end
