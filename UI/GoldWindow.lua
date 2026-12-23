local _, LettuceTrackerNS = ...

local Widgets = LettuceTrackerNS.Widgets

LettuceTrackerNS.GoldWindow = {}

local SAVE_KEY = "GoldWindow"

-- Key is the matching field in the saved Gold table
local ROWS = {
    { Key = "Looted", Label = "Looted Gold:" },
    { Key = "Sold", Label = "Vendor Gold:" },
    { Key = "Mail", Label = "Mail Gold:" },
    { Key = "Quests", Label = "Quest Gold:" },
    { Key = "Other", Label = "Other Gold:" },
    { Key = "Total", Label = "Total Gold:" },
}

local _frame
local _rows

function LettuceTrackerNS.GoldWindow:Create()
    if _frame then return _frame end

    _frame = Widgets.CreateWindow({
        name = "LettuceGoldStatsFrame",
        saveKey = SAVE_KEY,
        title = "Lettuce Gold Stats",
        width = 200,
        maxWidth = 600,
        contentHeight = Widgets.GetStatRowsHeight(#ROWS),
    })
    _rows = Widgets.CreateStatRows(_frame, ROWS)

    if Widgets.WasShown(SAVE_KEY) then
        self:Show()
    end

    return _frame
end

function LettuceTrackerNS.GoldWindow:Toggle()
    if _frame:IsShown() then
        self:Hide()
    else
        self:Show()
    end
end

function LettuceTrackerNS.GoldWindow:Show()
    _frame:Show()
    self:RefreshEverything()
end

-- Can be called before Create, when the main window applies the tracking settings
function LettuceTrackerNS.GoldWindow:Hide()
    if _frame then
        _frame:Hide()
    end
end

function LettuceTrackerNS.GoldWindow:RefreshEverything()
    for _, row in ipairs(ROWS) do
        self:RefreshRow(row.Key)
    end
end

function LettuceTrackerNS.GoldWindow:RefreshRow(key)
    if not _frame or not _frame:IsShown() or not _rows[key] then
        return
    end

    local gold = LettuceTrackerNS.DB:GetSelectedView().Gold
    _rows[key].Value:SetText(C_CurrencyInfo.GetCoinTextureString(gold[key]))
end
