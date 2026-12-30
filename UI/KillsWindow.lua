local _, LettuceTrackerNS = ...

local function BuildData(data, statTable)
    for npcId, killStat in pairs(statTable.Kills.NPCs or {}) do
        local enemy = LettuceTrackerStaticDB.EnemyInformation[npcId]

        table.insert(data, {
            Name = enemy.Name,
            Kills = killStat.KillCount,
            Location = enemy.LocationName
        })
    end

    table.sort(data, function(a, b)
        if a.Kills ~= b.Kills then
            return a.Kills > b.Kills
        end

        return a.Name < b.Name
    end)
end

local function UpdateRow(row, item)
    row.NameText:SetText(item.Name)
    row.KillsText:SetText(item.Kills)
    row.LocationText:SetText(item.Location)
end

LettuceTrackerNS.KillWindow = LettuceTrackerNS.Widgets.NewListWindow({
    name = "LettuceStatKillsWindow",
    scrollName = "LettuceTrackerKills",
    saveKey = "KillsWindow",
    columns = { "Enemy", "Kills" },
    rowTemplate = "LettuceTrackerKillFrameButtons",
    visibleRows = 7,
    buildData = BuildData,
    updateRow = UpdateRow,
})
