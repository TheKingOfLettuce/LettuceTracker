local _, LettuceTrackerNS = ...

local Widgets = LettuceTrackerNS.Widgets

LettuceTrackerNS.SettingsWindow = {}

local SAVE_KEY = "SettingsWindow"

local GROUP_HEIGHT = 30
local GROUP_SPACING = 16
local GROUP_INDENT = 16

-- Each group is one line of checkboxes. Key is the setting's name in the saved
-- SettingsWindow table, Tracker is the main window tracker it turns on and off
local CHECKBOX_GROUPS = {
    {
        { Key = "TrackGold", Label = "Track Gold", Tracker = "Gold" },
        { Key = "TrackKills", Label = "Track Kills", Tracker = "Kills" },
        { Key = "TrackLoot", Label = "Track Loot", Tracker = "Loot" },
    },
    {
        { Key = "KillsTooltip", Label = "Show Kills Tooltip" },
        { Key = "LootTooltip", Label = "Show Loot Tooltip" },
    },
    {
        { Key = "PartyKills", Label = "Include Party Kills" },
    },
}

local _frame

local function ApplyDefaultSettings()
    local settings = LettuceTrackerCharacterDB.SettingsWindow or {}
    LettuceTrackerCharacterDB.SettingsWindow = settings

    if settings.SelectView == nil then
        settings.SelectView = "Character"
    end

    for _, group in ipairs(CHECKBOX_GROUPS) do
        for _, setting in ipairs(group) do
            if settings[setting.Key] == nil then
                settings[setting.Key] = true
            end
        end
    end
end

local function CreateCheckbox(parent, setting)
    local checkbox = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")

    checkbox.text = checkbox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    checkbox.text:SetPoint("LEFT", checkbox, "RIGHT", 4, 0)
    checkbox.text:SetText(setting.Label)

    checkbox:SetChecked(LettuceTrackerCharacterDB.SettingsWindow[setting.Key])
    checkbox:SetScript("OnClick", function(self)
        local checked = self:GetChecked()
        LettuceTrackerCharacterDB.SettingsWindow[setting.Key] = checked

        if setting.Tracker then
            LettuceTrackerNS.MainWindow:SetTracked(setting.Tracker, checked)
        end
    end)

    return checkbox
end

local function CreateCheckboxGroup(parent, settings, y)
    local group = CreateFrame("Frame", nil, parent)
    group:SetHeight(GROUP_HEIGHT)
    group:SetPoint("TOPLEFT", GROUP_INDENT, -y)
    group:SetPoint("TOPRIGHT", -GROUP_INDENT, -y)

    local previous
    for _, setting in ipairs(settings) do
        local checkbox = CreateCheckbox(group, setting)

        if previous then
            checkbox:SetPoint("LEFT", previous.text, "RIGHT", 20, 0)
        else
            checkbox:SetPoint("LEFT")
        end

        previous = checkbox
    end
end

function LettuceTrackerNS.SettingsWindow:Create()
    if _frame then return _frame end

    ApplyDefaultSettings()

    _frame = Widgets.CreateWindow({
        name = "LettuceStatsSettingsFrame",
        saveKey = SAVE_KEY,
        title = "Lettuce Stats Settings",
        width = 400,
        contentHeight = #CHECKBOX_GROUPS * (GROUP_HEIGHT + GROUP_SPACING) - GROUP_SPACING,
        alpha = 0.7,
    })

    for i, group in ipairs(CHECKBOX_GROUPS) do
        CreateCheckboxGroup(_frame, group, Widgets.CONTENT_TOP + (i - 1) * (GROUP_HEIGHT + GROUP_SPACING))
    end

    return _frame
end

function LettuceTrackerNS.SettingsWindow:Toggle()
    if _frame:IsShown() then
        self:Hide()
    else
        self:Show()
    end
end

function LettuceTrackerNS.SettingsWindow:Show()
    _frame:Show()
end

function LettuceTrackerNS.SettingsWindow:Hide()
    _frame:Hide()
end
