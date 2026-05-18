-- Spawn Selector Client
-- Handles camera system, spawn logic, and NUI communication

local isOpen = false
local currentCamera = nil
local previewCamera = nil
local spawnProtection = false
local playerSpawning = false
local protectionThread = nil

-- Camera settings
local cameraConfig = {
    fov = Config.Camera.fov,
    distance = Config.Camera.distance,
    height = Config.Camera.height,
    transitionDuration = Config.Camera.transitionDuration,
    fadeDuration = Config.Camera.fadeDuration,
}

-- Clear post-processing effects for clean preview
local function ClearPostProcessingEffects()
    -- Clear any timecycle modifiers that may cause blur
    ClearTimecycleModifier()
    ClearOverrideWeather()
    
    -- Set a clear weather for preview
    SetWeatherTypeNowPersist('CLEAR')
    
    -- Disable hi-dof (depth of field)
    SetUseHiDof(false)
end

-- Initialize camera for spawn selector
local function InitializeCamera()
    if currentCamera then
        DestroyCam(currentCamera, false)
    end
    
    -- Clear post-processing effects
    ClearPostProcessingEffects()
    
    currentCamera = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamFov(currentCamera, cameraConfig.fov)
    SetCamActive(currentCamera, true)
    RenderScriptCams(true, true, cameraConfig.transitionDuration, true, false)
end

-- Load scene at coordinates (fixes LOD/blurry textures)
local function LoadSceneAtCoords(coords)
    local x, y, z = coords.x, coords.y, coords.z
    
    -- Request collision data for the area
    RequestCollisionAtCoord(x, y, z)
    
    -- Start loading the scene
    NewLoadSceneStart(x, y, z, x, y, z, 50.0, 0)
    
    -- Wait for scene to load (with timeout)
    local timeout = 0
    while not IsNewLoadSceneLoaded() and timeout < 100 do
        Wait(50)
        timeout = timeout + 1
    end
    
    -- Give it a moment for textures to stream in
    Wait(200)
end

-- Transition camera to spawn preview
local function TransitionToSpawn(spawnData)
    if not currentCamera then
        InitializeCamera()
    end
    
    local camData = spawnData.camera
    if not camData then return end
    
    -- Load the scene first to prevent LOD textures
    LoadSceneAtCoords(camData.coords)
    
    -- Ensure clean post-processing
    ClearPostProcessingEffects()
    
    -- Create preview camera
    if previewCamera then
        DestroyCam(previewCamera, false)
    end
    
    previewCamera = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    
    -- Calculate camera position with proper height offset
    local camX = camData.coords.x
    local camY = camData.coords.y
    local camZ = camData.coords.z + cameraConfig.height
    
    -- Set camera position and look at target
    SetCamCoord(previewCamera, camX, camY, camZ)
    PointCamAtCoord(previewCamera, camData.lookAt.x, camData.lookAt.y, camData.lookAt.z)
    SetCamFov(previewCamera, cameraConfig.fov)
    
    -- Smooth transition between cameras
    SetCamActiveWithInterp(previewCamera, currentCamera, cameraConfig.transitionDuration, 1, 1)
    SetCamActive(previewCamera, true)
    
    -- Swap cameras
    local tempCam = currentCamera
    currentCamera = previewCamera
    previewCamera = tempCam
end

-- Fade screen
local function FadeScreen(fadeOut, duration)
    if fadeOut then
        DoScreenFadeOut(duration)
    else
        DoScreenFadeIn(duration)
    end
end

-- Open spawn selector
local function OpenSpawnSelector()
    if isOpen then return end
    isOpen = true
    
    -- Get player ped and fully protect them
    local ped = PlayerPedId()
    
    -- First, revive and heal the player completely
    local maxHealth = GetEntityMaxHealth(ped)
    SetEntityHealth(ped, maxHealth)
    
    -- Remove any weapons/items that could cause issues
    ClearPedBloodDamage(ped)
    
    -- Make player invincible and disable collision
    SetEntityInvincible(ped, true)
    SetEntityCollision(ped, false, false)
    FreezeEntityPosition(ped, true)
    SetEntityVisible(ped, false, false)
    
    -- Disable player controls
    SetPlayerControl(PlayerId(), false, 0)
    
    -- Start a protection thread that continuously ensures player is safe
    protectionThread = CreateThread(function()
        while isOpen do
            local ped = PlayerPedId()
            
            -- Ensure player stays invincible and healed
            if not GetEntityInvincible(ped) then
                SetEntityInvincible(ped, true)
            end
            
            -- Keep health maxed
            local health = GetEntityHealth(ped)
            local maxHealth = GetEntityMaxHealth(ped)
            if health < maxHealth then
                SetEntityHealth(ped, maxHealth)
            end
            
            -- Ensure collision stays off
            SetEntityCollision(ped, false, false)
            
            -- Prevent ragdoll
            SetPedCanRagdoll(ped, false)
            
            Wait(0)
        end
    end)
    
    -- Fade out and initialize camera
    FadeScreen(true, cameraConfig.fadeDuration)
    Wait(cameraConfig.fadeDuration)
    
    -- Load scene for first spawn location
    local firstSpawn = Config.Spawns[1]
    if firstSpawn and firstSpawn.camera then
        LoadSceneAtCoords(firstSpawn.camera.coords)
    end
    
    InitializeCamera()
    
    -- Fade back in
    FadeScreen(false, cameraConfig.fadeDuration)
    
    -- Request spawn data from server
    TriggerServerEvent('spawn_selector:server:getSpawnData')
    
    -- Open NUI
    NUI.SetFocus(true, true)
    NUI.SendMessage('setVisible', { visible = true })
end

-- Close spawn selector
local function CloseSpawnSelector()
    if not isOpen then return end
    isOpen = false
    
    -- Stop protection thread
    protectionThread = nil
    
    -- Clear focus area (restore normal world focus)
    ClearFocus()
    
    -- Restore player controls
    SetPlayerControl(PlayerId(), true, 0)
    
    -- Close NUI
    NUI.SetFocus(false, false)
    NUI.SendMessage('setVisible', { visible = false })
end

-- Spawn player at location
local function SpawnPlayer(data)
    if playerSpawning then return end
    playerSpawning = true
    
    -- Stop the protection thread
    if protectionThread then
        protectionThread = nil
    end
    
    -- Close selector
    CloseSpawnSelector()
    
    -- Fade out
    FadeScreen(true, cameraConfig.fadeDuration)
    Wait(cameraConfig.fadeDuration)
    
    -- Get player ped
    local ped = PlayerPedId()
    
    -- Load scene at spawn location
    LoadSceneAtCoords(data.coords)
    
    -- Restore controls before spawning
    SetPlayerControl(PlayerId(), true, 0)
    
    -- Restore player collision and visibility
    SetEntityCollision(ped, true, true)
    SetPedCanRagdoll(ped, true)
    FreezeEntityPosition(ped, false)
    SetEntityVisible(ped, true, false)
    
    -- Set player coordinates
    local coords = data.coords
    SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, true)
    SetEntityHeading(ped, data.heading or 0.0)
    
    -- Clear focus to restore normal world rendering
    ClearFocus()
    
    -- Remove invincibility unless spawn protection is enabled
    if data.protection and data.protection > 0 then
        -- Keep invincible during spawn protection
        spawnProtection = true
        
        -- Show protection notification
        if Config.Debug then
            ESX.ShowNotification(Config.GetString('spawnProtection'), 'info')
        end
        
        -- Remove protection after duration
        CreateThread(function()
            Wait(data.protection)
            spawnProtection = false
            local ped = PlayerPedId()
            if DoesEntityExist(ped) then
                SetEntityInvincible(ped, false)
            end
        end)
    else
        SetEntityInvincible(ped, false)
    end
    
    -- Cleanup cameras
    if currentCamera then
        DestroyCam(currentCamera, false)
        currentCamera = nil
    end
    if previewCamera then
        DestroyCam(previewCamera, false)
        previewCamera = nil
    end
    RenderScriptCams(false, true, cameraConfig.transitionDuration, true, false)
    
    -- Fade in
    FadeScreen(false, cameraConfig.fadeDuration)
    
    playerSpawning = false
end

-- Event: Open spawn selector (from server)
RegisterNetEvent('spawn_selector:client:open', function()
    OpenSpawnSelector()
end)

-- Event: Receive spawn data from server
RegisterNetEvent('spawn_selector:client:receiveSpawnData', function(data)
    -- Send data to NUI
    NUI.SendMessage('setSpawnData', data)
end)

-- Event: Spawn player at selected location
RegisterNetEvent('spawn_selector:client:spawnPlayer', function(data)
    SpawnPlayer(data)
end)

-- NUI Callback: Select spawn point
RegisterNuiCallback('selectSpawn', function(data, cb)
    TriggerServerEvent('spawn_selector:server:selectSpawn', data.spawnName)
    cb({ success = true })
end)

-- NUI Callback: Select last position
RegisterNuiCallback('selectLastPosition', function(data, cb)
    TriggerServerEvent('spawn_selector:server:selectLastPosition')
    cb({ success = true })
end)

-- NUI Callback: Close spawn selector (shouldn't happen, but handle it)
RegisterNuiCallback('close', function(data, cb)
    CloseSpawnSelector()
    cb({ success = true })
end)

-- NUI Callback: Preview spawn location (camera transition)
RegisterNuiCallback('previewSpawn', function(data, cb)
    local spawn = Config.GetSpawnByName(data.spawnName)
    if spawn then
        TransitionToSpawn(spawn)
    end
    cb({ success = true })
end)

-- ESX Integration: Handle player loaded event
AddEventHandler('esx:playerLoaded', function(xPlayer)
    -- Small delay to ensure everything is ready
    Wait(500)
    OpenSpawnSelector()
end)

-- ESX Integration: Handle respawn (after death)
AddEventHandler('esx:onPlayerDeath', function()
    -- Reset spawn protection if active
    spawnProtection = false
end)

-- Command to reopen spawn selector (admin/debug)
RegisterCommand('spawnsel', function()
    if not isOpen then
        OpenSpawnSelector()
    end
end, false)

-- Debug: Auto-open in development
if Config.Debug then
    CreateThread(function()
        Wait(2000)
        if not isOpen then
            OpenSpawnSelector()
        end
    end)
end

-- Cleanup on resource stop
AddEventHandler('onClientResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        -- Clear focus
        ClearFocus()
        
        -- Stop protection thread
        protectionThread = nil
        
        -- Cleanup cameras
        if currentCamera then
            DestroyCam(currentCamera, false)
        end
        if previewCamera then
            DestroyCam(previewCamera, false)
        end
        RenderScriptCams(false, false, 0, false, false)
        
        -- Restore player state
        local ped = PlayerPedId()
        SetPlayerControl(PlayerId(), true, 0)
        SetPedCanRagdoll(ped, true)
        FreezeEntityPosition(ped, false)
        SetEntityVisible(ped, true, false)
        SetEntityInvincible(ped, false)
        SetEntityCollision(ped, true, true)
    end
end)

-- Export: Check if spawn selector is open
exports('isOpen', function()
    return isOpen
end)

-- Export: Check if spawn protection is active
exports('hasSpawnProtection', function()
    return spawnProtection
end)

-- Thread: Maintain clean camera view while selector is open
CreateThread(function()
    while true do
        if isOpen then
            -- Keep clearing timecycle effects
            ClearTimecycleModifier()
            SetUseHiDof(false)
            
            -- Ensure weather stays clear
            SetWeatherTypePersist('CLEAR')
            
            Wait(0)
        else
            Wait(500)
        end
    end
end)
