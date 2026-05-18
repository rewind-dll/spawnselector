-- Spawn Selector Server
-- Handles database operations and ESX integration

local SpawnData = {} -- Cache for player spawn data

-- Database table creation
MySQL.query([[
    CREATE TABLE IF NOT EXISTS `spawn_selector` (
        `identifier` VARCHAR(60) NOT NULL PRIMARY KEY,
        `last_coords` TEXT NULL,
        `last_spawn` VARCHAR(50) NULL,
        `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    )
]])

-- Get player identifier
local function getPlayerIdentifier(source)
    local identifier = GetPlayerIdentifierByType(source, 'license')
    if not identifier then
        identifier = GetPlayerIdentifierByType(source, 'steam')
    end
    return identifier
end

-- Get player's last position from database
local function getPlayerLastPosition(identifier)
    if not identifier then return nil end
    
    local result = MySQL.scalar.await(
        'SELECT last_coords FROM spawn_selector WHERE identifier = ?',
        { identifier }
    )
    
    if result then
        return json.decode(result)
    end
    return nil
end

-- Save player's last position
local function savePlayerLastPosition(identifier, coords, spawnName)
    if not identifier then return end
    
    MySQL.insert.await(
        'INSERT INTO spawn_selector (identifier, last_coords, last_spawn) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE last_coords = ?, last_spawn = ?',
        { identifier, json.encode(coords), spawnName, json.encode(coords), spawnName }
    )
end

-- Get available spawns for player
local function getAvailableSpawns(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    local jobName = xPlayer and xPlayer.job and xPlayer.job.name or nil
    return Config.GetAvailableSpawns(jobName)
end

-- Get spawn data for UI
local function getSpawnDataForUI(source)
    local identifier = getPlayerIdentifier(source)
    local lastPos = getPlayerLastPosition(identifier)
    local availableSpawns = getAvailableSpawns(source)
    
    -- Format spawns for UI
    local spawns = {}
    for _, spawn in ipairs(availableSpawns) do
        table.insert(spawns, {
            name = spawn.name,
            label = spawn.label,
            description = spawn.description,
            preview = spawn.preview,
        })
    end
    
    return {
        spawns = spawns,
        lastPosition = lastPos,
        locale = {
            title = Config.GetString('title'),
            subtitle = Config.GetString('subtitle'),
            spawn = Config.GetString('spawn'),
            lastPosition = Config.GetString('lastPosition'),
        },
    }
end

-- Event: Player spawning (called from esx_multicharacter or client)
RegisterNetEvent('spawn_selector:server:playerSpawned', function()
    local src = source
    TriggerClientEvent('spawn_selector:client:open', src)
end)

-- Event: Get spawn data (called from client)
RegisterNetEvent('spawn_selector:server:getSpawnData', function()
    local src = source
    local data = getSpawnDataForUI(src)
    TriggerClientEvent('spawn_selector:client:receiveSpawnData', src, data)
end)

-- Event: Player selected a spawn point
RegisterNetEvent('spawn_selector:server:selectSpawn', function(spawnName)
    local src = source
    local spawn = Config.GetSpawnByName(spawnName)
    
    if not spawn then
        print(('[Spawn Selector] Invalid spawn: %s'):format(spawnName))
        return
    end
    
    -- Check job restriction
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and #spawn.jobs > 0 then
        local hasJob = false
        for _, job in ipairs(spawn.jobs) do
            if xPlayer.job.name == job then
                hasJob = true
                break
            end
        end
        if not hasJob then
            print(('[Spawn Selector] Player %s does not have required job for %s'):format(src, spawnName))
            return
        end
    end
    
    -- Save last position
    local identifier = getPlayerIdentifier(src)
    if identifier then
        savePlayerLastPosition(identifier, spawn.coords, spawnName)
    end
    
    -- Send spawn data to client
    TriggerClientEvent('spawn_selector:client:spawnPlayer', src, {
        coords = spawn.coords,
        heading = spawn.heading,
        camera = spawn.camera,
        protection = Config.SpawnProtection,
    })
end)

-- Event: Player selected last position
RegisterNetEvent('spawn_selector:server:selectLastPosition', function()
    local src = source
    local identifier = getPlayerIdentifier(src)
    local lastPos = getPlayerLastPosition(identifier)
    
    if lastPos then
        TriggerClientEvent('spawn_selector:client:spawnPlayer', src, {
            coords = vector3(lastPos.x, lastPos.y, lastPos.z),
            heading = lastPos.w or 0.0,
            protection = Config.SpawnProtection,
            isLastPosition = true,
        })
    else
        -- No last position, spawn at default
        TriggerClientEvent('spawn_selector:client:spawnPlayer', src, {
            coords = Config.DefaultSpawn,
            heading = Config.DefaultSpawn.w,
            protection = Config.SpawnProtection,
        })
    end
end)

-- Save player position on logout/disconnect
AddEventHandler('playerDropped', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if xPlayer then
        local ped = GetPlayerPed(src)
        if ped and DoesEntityExist(ped) then
            local coords = GetEntityCoords(ped)
            local heading = GetEntityHeading(ped)
            local identifier = getPlayerIdentifier(src)
            
            if identifier and coords then
                savePlayerLastPosition(identifier, {
                    x = coords.x,
                    y = coords.y,
                    z = coords.z,
                    w = heading,
                }, 'last_position')
            end
        end
    end
end)

-- ESX Integration: Hook into player load for multicharacter/identity support
AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    -- Store player data for reference
    SpawnData[playerId] = {
        identifier = xPlayer.identifier,
        job = xPlayer.job.name,
    }
    
    -- Trigger spawn selector after player is fully loaded
    -- This works with both esx_multicharacter and esx_identity
    SetTimeout(500, function()
        TriggerClientEvent('spawn_selector:client:open', playerId)
    end)
end)

-- ESX Integration: Clean up on player logout
AddEventHandler('esx:playerDropped', function(playerId)
    SpawnData[playerId] = nil
end)

-- ESX Integration: Handle job changes (update available spawns)
AddEventHandler('esx:setJob', function(playerId, job, lastJob)
    if SpawnData[playerId] then
        SpawnData[playerId].job = job.name
    end
end)

-- Export: Get player spawn data (for external resources)
exports('getPlayerSpawnData', function(source)
    local identifier = getPlayerIdentifier(source)
    return getPlayerLastPosition(identifier)
end)

-- Export: Save player spawn data (for external resources)
exports('savePlayerSpawnData', function(source, coords, spawnName)
    local identifier = getPlayerIdentifier(source)
    if identifier then
        savePlayerLastPosition(identifier, coords, spawnName)
    end
end)

-- Command for admins to force spawn selector
ESX.RegisterCommand('spawnsel', 'admin', function(xPlayer, args, showError)
    xPlayer.triggerEvent('spawn_selector:client:open')
end, false, { help = 'Open spawn selector' })

-- Debug logging
if Config.Debug then
    AddEventHandler('spawn_selector:server:selectSpawn', function(spawnName)
        print(('[Spawn Selector] Player %s selected spawn: %s'):format(source, spawnName))
    end)
end
