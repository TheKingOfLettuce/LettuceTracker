local _, LettuceTrackerNS = ...

local function BuildData(data, statTable)
    for itemID, lootStat in pairs(statTable.Loot.Items or {}) do
        local itemName, _, quality, _, _, _, _, _, _, itemTexture = C_Item.GetItemInfo(itemID)
        if itemName then
            table.insert(data, {
                Name = itemName,
                Count = lootStat.ItemCount,
                Quality = quality,
                ItemIcon = itemTexture
            })
        end
    end

    table.sort(data, function(a, b)
        if a.Quality ~= b.Quality then
            return a.Quality > b.Quality
        end

        if a.Count ~= b.Count then
            return a.Count > b.Count
        end

        return a.Name < b.Name
    end)
end

local function UpdateRow(row, item)
    local color = ITEM_QUALITY_COLORS[item.Quality or 1]

    row.NameText:SetText(item.Name)
    row.NameText:SetTextColor(color.r, color.g, color.b)
    row.CountText:SetText(item.Count)
    row.Icon:SetTexture(item.ItemIcon)
end

LettuceTrackerNS.LootWindow = LettuceTrackerNS.Widgets.NewListWindow({
    name = "LettuceStatLootWindow",
    scrollName = "LettuceTrackerLoot",
    saveKey = "LootWindow",
    columns = { "Item", "Count" },
    rowTemplate = "LettuceTrackerLootFrameButtons",
    visibleRows = 10,
    buildData = BuildData,
    updateRow = UpdateRow,
})
