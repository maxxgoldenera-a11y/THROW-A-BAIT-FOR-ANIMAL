-- Development-time validator for the launch animal roster.
-- This module reports content gaps; it does not create placeholder animals.
local RosterValidator = {}

local function addIssue(report, severity, code, message)
    table.insert(report[severity], {Code = code, Message = message})
end

function RosterValidator.Validate(animalDatabase, areaDatabase, rarityDatabase)
    local report = {
        IsValid = true,
        AreasChecked = 0,
        BaseSpeciesCount = 0,
        ApexSpeciesCount = 0,
        ByArea = {},
        Errors = {},
        Warnings = {},
    }

    if type(animalDatabase) ~= "table" or type(areaDatabase) ~= "table"
        or type(rarityDatabase) ~= "table" then
        addIssue(report, "Errors", "INVALID_INPUT", "Animal, area, and rarity databases must be tables.")
        report.IsValid = false
        return report
    end

    local configuredBaseTarget = areaDatabase.SpecialRoster
        and areaDatabase.SpecialRoster.BaseSpeciesTarget or 0
    local configuredApexTarget = areaDatabase.SpecialRoster
        and areaDatabase.SpecialRoster.ApexSpeciesTarget or 0
    local configuredAreaTotal = 0
    local areaIds = {}

    for areaId, area in pairs(areaDatabase) do
        if type(area) == "table" and type(area.Order) == "number" then
            report.AreasChecked += 1
            areaIds[areaId] = true
            configuredAreaTotal += area.RosterTarget or 0
            report.ByArea[areaId] = {
                Count = 0,
                Mythical = 0,
                Secret = 0,
                Target = area.RosterTarget or 0,
            }
        end
    end

    if report.AreasChecked ~= 20 then
        addIssue(report, "Errors", "AREA_COUNT", "Expected 20 configured areas; found " .. tostring(report.AreasChecked) .. ".")
    end
    if configuredAreaTotal ~= configuredBaseTarget then
        addIssue(report, "Errors", "ROSTER_TARGET_SUM",
            "Per-area roster targets sum to " .. tostring(configuredAreaTotal)
            .. " but the global base species target is " .. tostring(configuredBaseTarget) .. ".")
    end

    local seenNames = {}
    for animalId, animal in pairs(animalDatabase) do
        if type(animal) ~= "table" then
            addIssue(report, "Errors", "INVALID_ANIMAL_RECORD", tostring(animalId) .. " is not a table.")
        else
            local areaId = animal.AreaId or animal.Area
            local areaStats = report.ByArea[areaId]
            if not areaStats then
                addIssue(report, "Errors", "UNKNOWN_AREA",
                    tostring(animalId) .. " references unknown area " .. tostring(areaId) .. ".")
            else
                areaStats.Count += 1
            end

            if type(animal.DisplayName) ~= "string" or animal.DisplayName == "" then
                addIssue(report, "Errors", "MISSING_DISPLAY_NAME", tostring(animalId) .. " has no DisplayName.")
            elseif seenNames[animal.DisplayName] then
                addIssue(report, "Warnings", "DUPLICATE_DISPLAY_NAME",
                    "Duplicate display name: " .. animal.DisplayName .. ".")
            else
                seenNames[animal.DisplayName] = true
            end

            if not rarityDatabase[animal.Rarity] then
                addIssue(report, "Errors", "UNKNOWN_RARITY",
                    tostring(animalId) .. " uses unknown rarity " .. tostring(animal.Rarity) .. ".")
            elseif animal.Rarity == "Apex" then
                report.ApexSpeciesCount += 1
            else
                report.BaseSpeciesCount += 1
                if areaStats and animal.Rarity == "Mythical" then
                    areaStats.Mythical += 1
                elseif areaStats and animal.Rarity == "Secret" then
                    areaStats.Secret += 1
                end
            end

            if type(animal.BaseValue) ~= "number" or animal.BaseValue < 0 then
                addIssue(report, "Errors", "INVALID_BASE_VALUE",
                    tostring(animalId) .. " has an invalid BaseValue.")
            end
        end
    end

    for areaId, stats in pairs(report.ByArea) do
        if stats.Count ~= stats.Target then
            addIssue(report, "Warnings", "AREA_ROSTER_INCOMPLETE",
                areaId .. " has " .. tostring(stats.Count) .. " species; target is " .. tostring(stats.Target) .. ".")
        end
        local area = areaDatabase[areaId]
        if stats.Mythical ~= (area.MythicalTarget or 0) then
            addIssue(report, "Warnings", "AREA_MYTHICAL_COUNT",
                areaId .. " has " .. tostring(stats.Mythical) .. " Mythical species; target is "
                .. tostring(area.MythicalTarget or 0) .. ".")
        end
        if stats.Secret ~= (area.SecretTarget or 0) then
            addIssue(report, "Warnings", "AREA_SECRET_COUNT",
                areaId .. " has " .. tostring(stats.Secret) .. " Secret species; target is "
                .. tostring(area.SecretTarget or 0) .. ".")
        end
    end

    if report.BaseSpeciesCount ~= configuredBaseTarget then
        addIssue(report, "Warnings", "BASE_ROSTER_COUNT",
            "Found " .. tostring(report.BaseSpeciesCount) .. " base species; target is "
            .. tostring(configuredBaseTarget) .. ".")
    end
    if report.ApexSpeciesCount ~= configuredApexTarget then
        addIssue(report, "Warnings", "APEX_ROSTER_COUNT",
            "Found " .. tostring(report.ApexSpeciesCount) .. " Apex species; target is "
            .. tostring(configuredApexTarget) .. ".")
    end

    report.IsValid = #report.Errors == 0 and #report.Warnings == 0
    return report
end

return RosterValidator
