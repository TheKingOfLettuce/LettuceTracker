local _, LettuceTrackerNS = ...

-- Shared building blocks for every window. Sizes and spacing live here, the
-- windows only describe their content and let the heights be calculated.
LettuceTrackerNS.Widgets = {}

local Widgets = LettuceTrackerNS.Widgets

Widgets.PADDING = 8
Widgets.CONTENT_TOP = 40 -- space above the content, holds the title and close button
Widgets.CONTENT_BOTTOM = 12
Widgets.ROW_HEIGHT = 18
Widgets.ROW_SPACING = 4

local STAT_FONT = "Fonts\\FRIZQT__.TTF"
local STAT_FONT_SIZE = 12

-- List windows use Blizzard's frame art, these keep the rows inside of it
local LIST_TOP = 30
local LIST_BOTTOM = 8
local LIST_SCROLLBAR_WIDTH = 24
local LIST_ROW_MARGIN = 8

------------------------------------------------------------
-- Window state
------------------------------------------------------------

local function SaveWindowState(frame, options)
    local state = LettuceTrackerCharacterDB[options.saveKey] or {}
    LettuceTrackerCharacterDB[options.saveKey] = state

    local point, _, relativePoint, xOfs, yOfs = frame:GetPoint()

    state.Shown = frame:IsShown()
    state.Point = point
    state.RelativePoint = relativePoint
    state.X = xOfs
    state.Y = yOfs

    if options.maxWidth then
        state.Width = frame:GetWidth()
    end
end

-- Height is never restored, it always comes from the window's content
local function RestoreWindowState(frame, options)
    local state = LettuceTrackerCharacterDB[options.saveKey] or {}
    local width = options.width

    if options.maxWidth and state.Width then
        width = math.max(options.width, math.min(state.Width, options.maxWidth))
    end

    local point = state.Point or "CENTER"

    frame:SetSize(width, options.height)
    frame:ClearAllPoints()
    frame:SetPoint(point, UIParent, state.RelativePoint or point, state.X or 0, state.Y or 0)
end

------------------------------------------------------------
-- Windows
------------------------------------------------------------

local function AddTitle(frame, title)
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.title:SetPoint("TOP", 0, -5)
    frame.title:SetText(title)
end

local function AddBackground(frame, alpha)
    frame.bg = frame:CreateTexture(nil, "BACKGROUND")
    frame.bg:SetAllPoints()
    frame.bg:SetColorTexture(0, 0, 0, alpha)
end

local function AddCloseButton(frame)
    local button = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    button:SetPoint("TOPRIGHT", 2, 2)
    button:SetScript("OnClick", function()
        frame:Hide()
    end)
end

local function AddResizeButton(frame, options)
    frame:SetResizable(true)
    frame:SetResizeBounds(options.width, options.height, options.maxWidth, options.height)

    local button = CreateFrame("Button", nil, frame)
    button:SetSize(16, 16)
    button:SetPoint("BOTTOMRIGHT", -2, 2)

    button:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    button:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    button:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")

    button:SetScript("OnMouseDown", function()
        frame:StartSizing("BOTTOMRIGHT")
    end)
    button:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        SaveWindowState(frame, options)
    end)
end

-- Creates a hidden, movable window that remembers its position.
--   name           global frame name
--   saveKey        key in LettuceTrackerCharacterDB the window state is saved under
--   width          width, also the minimum width when resizable
--   maxWidth       optional, makes the width resizable up to this
--   contentHeight  height of everything between the title and the bottom edge
--   title          title text
--   alpha          optional background opacity
-- Windows using a Blizzard frame template bring their own art, so they pass
-- template and height instead of contentHeight, title and alpha.
function Widgets.CreateWindow(options)
    options.height = options.height
        or (Widgets.CONTENT_TOP + options.contentHeight + Widgets.CONTENT_BOTTOM)

    local frame = CreateFrame("Frame", options.name, UIParent, options.template)
    frame:Hide()
    RestoreWindowState(frame, options)

    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetToplevel(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SaveWindowState(self, options)
    end)

    if not options.template then
        AddTitle(frame, options.title)
        AddBackground(frame, options.alpha or 0.4)
        AddCloseButton(frame)
    end

    if options.maxWidth then
        AddResizeButton(frame, options)
    end

    -- Covers every way a window can open or close. Hooked, so template scripts still run
    frame:HookScript("OnShow", function(self)
        SaveWindowState(self, options)
    end)
    frame:HookScript("OnHide", function(self)
        SaveWindowState(self, options)
    end)

    return frame
end

-- Whether the window was open when the player last logged out
function Widgets.WasShown(saveKey)
    local state = LettuceTrackerCharacterDB[saveKey]
    return state ~= nil and state.Shown == true
end

------------------------------------------------------------
-- Content
------------------------------------------------------------

function Widgets.GetStatRowsHeight(count)
    return count * Widgets.ROW_HEIGHT + (count - 1) * Widgets.ROW_SPACING
end

-- Creates a stack of "Label:      Value" rows from a list of {Key, Label}.
-- topOffset is the distance below the start of the content area.
-- Returns the rows by Key, each with a Label and Value font string.
function Widgets.CreateStatRows(parent, definitions, topOffset)
    local rows = {}
    local y = Widgets.CONTENT_TOP + (topOffset or 0)

    for _, definition in ipairs(definitions) do
        local row = CreateFrame("Frame", nil, parent)
        row:SetHeight(Widgets.ROW_HEIGHT)
        row:SetPoint("TOPLEFT", Widgets.PADDING, -y)
        row:SetPoint("TOPRIGHT", -Widgets.PADDING, -y)

        row.Label = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        row.Label:SetPoint("LEFT")
        row.Label:SetFont(STAT_FONT, STAT_FONT_SIZE, "OUTLINE")
        row.Label:SetText(definition.Label)

        row.Value = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.Value:SetPoint("RIGHT")
        row.Value:SetFont(STAT_FONT, STAT_FONT_SIZE, "OUTLINE")

        rows[definition.Key] = row
        y = y + Widgets.ROW_HEIGHT + Widgets.ROW_SPACING
    end

    return rows
end

-- A square button that is just a texture, highlighted on mouse over
function Widgets.CreateIconButton(parent, size, texture, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(size, size)

    button.texture = button:CreateTexture(nil, "ARTWORK")
    button.texture:SetAllPoints()
    button.texture:SetTexture(texture)

    button:SetScript("OnEnter", function()
        button.texture:SetVertexColor(1, 0.8, 0.2)
    end)
    button:SetScript("OnLeave", function()
        button.texture:SetVertexColor(1, 1, 1)
    end)
    button:SetScript("OnClick", onClick)

    return button
end

------------------------------------------------------------
-- List windows
------------------------------------------------------------

local ListWindow = {}
ListWindow.__index = ListWindow

-- Defines a scrolling list window, call Create on it once saved variables are loaded.
--   name         global frame name
--   scrollName   prefix for the global scroll frame and scroll bar names
--   saveKey      key in LettuceTrackerCharacterDB the window state is saved under
--   columns      {left, right} header text
--   rowTemplate  XML template for a row, the window is sized to fit it
--   visibleRows  how many rows fit without scrolling
--   buildData    function(data, statTable) that fills and sorts the empty data list
--   updateRow    function(row, item) that displays an item
function Widgets.NewListWindow(options)
    return setmetatable({ Options = options, DisplayData = {} }, ListWindow)
end

function ListWindow:Create()
    if self.Frame then return self.Frame end

    local options = self.Options

    -- The XML template is the only place a row's size is defined, so measure one
    local sampleRow = CreateFrame("Frame", nil, UIParent, options.rowTemplate)
    sampleRow:Hide()
    local rowWidth, rowHeight = sampleRow:GetSize()

    local scrollWidth = rowWidth + LIST_ROW_MARGIN
    local scrollHeight = rowHeight * options.visibleRows

    local frame = Widgets.CreateWindow({
        name = options.name,
        saveKey = options.saveKey,
        template = "BasicFrameTemplateWithInset",
        width = scrollWidth + LIST_SCROLLBAR_WIDTH,
        height = LIST_TOP + scrollHeight + LIST_BOTTOM,
    })

    -- Header, sits in the title bar
    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT")
    header:SetPoint("TOPRIGHT")
    header:SetHeight(24)

    header.Left = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header.Left:SetPoint("LEFT", Widgets.PADDING, 0)
    header.Left:SetText(options.columns[1])

    header.Right = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header.Right:SetPoint("RIGHT", -28, 0)
    header.Right:SetText(options.columns[2])

    -- Scroll frame
    local scrollFrame = CreateFrame("ScrollFrame", options.scrollName .. "ScrollFrame", frame, "HybridScrollFrameTemplate")
    scrollFrame:SetSize(scrollWidth, scrollHeight)
    scrollFrame:SetPoint("TOPLEFT", 0, -LIST_TOP)

    local scrollBar = CreateFrame("Slider", options.scrollName .. "ScrollBar", scrollFrame, "HybridScrollBarTemplate")
    scrollBar:SetPoint("TOPLEFT", scrollFrame, "TOPRIGHT", -3, -16)
    scrollBar:SetPoint("BOTTOMLEFT", scrollFrame, "BOTTOMRIGHT", 1, 16)

    HybridScrollFrame_CreateButtons(scrollFrame, options.rowTemplate, 0, 0, "TOP", "TOP", 0, 0, "TOP", "BOTTOM")

    scrollFrame.update = function()
        self:UpdateRows()
    end

    self.Frame = frame
    self.ScrollFrame = scrollFrame
    self.RowHeight = rowHeight

    return frame
end

function ListWindow:Toggle()
    if self.Frame:IsShown() then
        self:Hide()
    else
        self:Show()
    end
end

function ListWindow:Show()
    self:Rebuild()
    self.Frame:Show()
end

-- Can be called before Create, when the main window applies the tracking settings
function ListWindow:Hide()
    if self.Frame then
        self.Frame:Hide()
    end
end

-- Rebuilds the list if it is open, a closed list is rebuilt when it opens
function ListWindow:RefreshEverything()
    if self.Frame and self.Frame:IsShown() then
        self:Rebuild()
    end
end

function ListWindow:Rebuild()
    wipe(self.DisplayData)
    self.Options.buildData(self.DisplayData, LettuceTrackerNS.DB:GetSelectedView())
    self:UpdateRows()
end

function ListWindow:UpdateRows()
    local scrollFrame = self.ScrollFrame
    local offset = HybridScrollFrame_GetOffset(scrollFrame)

    for i, row in ipairs(scrollFrame.buttons) do
        local item = self.DisplayData[offset + i]

        if item then
            self.Options.updateRow(row, item)
            row:Show()
        else
            row:Hide()
        end
    end

    HybridScrollFrame_Update(scrollFrame, #self.DisplayData * self.RowHeight, scrollFrame:GetHeight())
end
