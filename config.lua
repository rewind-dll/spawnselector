-- Spawn Selector Configuration
-- Easily add, remove, or modify spawn locations

Config = {}

-- General Settings
Config.Debug = false
Config.Locale = 'en'

-- Default spawn when no spawns available
Config.DefaultSpawn = vector4(225.0, -875.0, 30.0, 0.0)

-- Spawn protection (invincibility duration in ms after spawning)
Config.SpawnProtection = 5000

-- Camera Settings
Config.Camera = {
    fov = 50.0,
    distance = 80.0,
    height = 25.0,
    rotationSpeed = 0.15,
    transitionDuration = 1500, -- ms for camera transitions
    fadeDuration = 1000, -- ms for screen fade
}

-- UI Settings
Config.UI = {
    title = 'SELECT SPAWN',
    subtitle = 'Choose your starting location',
    showLastPosition = true,
    showPreviews = true, -- Show location preview images
}

-- Preview Images (optional, paths relative to web/dist/)
-- Set to false if you don't want to use preview images
Config.PreviewImages = {
    ['mirror_park'] = 'previews/mirror_park.jpg',
    ['legion_square'] = 'previews/legion_square.jpg',
    ['vinewood'] = 'previews/vinewood.jpg',
    ['del_pierro'] = 'previews/del_pierro.jpg',
    ['airport'] = 'previews/airport.jpg',
    ['paleto_bay'] = 'previews/paleto_bay.jpg',
    ['sandy_shores'] = 'previews/sandy_shores.jpg',
}

-- Spawn Locations
-- Each spawn has: name, label, description, coords, heading, camera, preview, jobs
Config.Spawns = {
    {
        name = 'mirror_park',
        label = 'MIRROR PARK',
        description = 'Mirror Park Blvd',
        coords = vector3(1190.0, -760.0, 58.0),
        heading = 270.0,
        camera = {
            coords = vector3(1170.0, -740.0, 75.0),
            lookAt = vector3(1190.0, -760.0, 58.0),
        },
        preview = 'mirror_park',
        jobs = {}, -- Empty = available to all jobs
    },
    {
        name = 'legion_square',
        label = 'LEGION SQUARE',
        description = 'Legion Square Plaza',
        coords = vector3(235.0, -870.0, 30.0),
        heading = 0.0,
        camera = {
            coords = vector3(260.0, -845.0, 45.0),
            lookAt = vector3(235.0, -870.0, 30.0),
        },
        preview = 'legion_square',
        jobs = {},
    },
    {
        name = 'vinewood',
        label = 'VINEWOOD',
        description = 'Vinewood Boulevard',
        coords = vector3(300.0, 200.0, 105.0),
        heading = 180.0,
        camera = {
            coords = vector3(280.0, 170.0, 120.0),
            lookAt = vector3(300.0, 200.0, 105.0),
        },
        preview = 'vinewood',
        jobs = {},
    },
    {
        name = 'del_pierro',
        label = 'DEL PIERRO',
        description = 'Del Pierro Beach',
        coords = vector3(-1600.0, -1050.0, 14.0),
        heading = 230.0,
        camera = {
            coords = vector3(-1580.0, -1020.0, 35.0),
            lookAt = vector3(-1600.0, -1050.0, 14.0),
        },
        preview = 'del_pierro',
        jobs = {},
    },
    {
        name = 'airport',
        label = 'LS AIRPORT',
        description = 'Los Santos International',
        coords = vector3(-1030.0, -2720.0, 20.0),
        heading = 330.0,
        camera = {
            coords = vector3(-1000.0, -2690.0, 40.0),
            lookAt = vector3(-1030.0, -2720.0, 20.0),
        },
        preview = 'airport',
        jobs = {},
    },
    {
        name = 'paleto_bay',
        label = 'PALETO BAY',
        description = 'Paleto Bay Town Center',
        coords = vector3(80.0, 6600.0, 32.0),
        heading = 45.0,
        camera = {
            coords = vector3(110.0, 6570.0, 55.0),
            lookAt = vector3(80.0, 6600.0, 32.0),
        },
        preview = 'paleto_bay',
        jobs = {},
    },
    {
        name = 'sandy_shores',
        label = 'SANDY SHORES',
        description = 'Sandy Shores Airfield',
        coords = vector3(1750.0, 3300.0, 42.0),
        heading = 180.0,
        camera = {
            coords = vector3(1780.0, 3270.0, 60.0),
            lookAt = vector3(1750.0, 3300.0, 42.0),
        },
        preview = 'sandy_shores',
        jobs = {},
    },
    -- Job-restricted spawns
    {
        name = 'police_station',
        label = 'POLICE STATION',
        description = 'Mission Row Police Dept',
        coords = vector3(440.0, -983.0, 30.0),
        heading = 0.0,
        camera = {
            coords = vector3(460.0, -960.0, 45.0),
            lookAt = vector3(440.0, -983.0, 30.0),
        },
        preview = false,
        jobs = { 'police' },
    },
    {
        name = 'hospital',
        label = 'PILLBOX HOSPITAL',
        description = 'Medical Center',
        coords = vector3(307.0, -1430.0, 30.0),
        heading = 90.0,
        camera = {
            coords = vector3(330.0, -1410.0, 50.0),
            lookAt = vector3(307.0, -1430.0, 30.0),
        },
        preview = false,
        jobs = { 'ambulance', 'doctor' },
    },
}

-- Translations
Config.Locales = {
    ['en'] = {
        title = 'SELECT SPAWN',
        subtitle = 'Choose your starting location',
        spawn = 'SPAWN',
        lastPosition = 'Select Last Position',
        loading = 'Loading...',
        noSpawns = 'No spawn locations available',
        spawnProtection = 'Spawn protection active',
    },
    ['es'] = {
        title = 'SELECCIONAR SPAWN',
        subtitle = 'Elige tu ubicación inicial',
        spawn = 'SPAWN',
        lastPosition = 'Última posición',
        loading = 'Cargando...',
        noSpawns = 'No hay ubicaciones disponibles',
        spawnProtection = 'Protección de spawn activa',
    },
    ['fr'] = {
        title = 'SÉLECTIONNER SPAWN',
        subtitle = 'Choisissez votre point de départ',
        spawn = 'SPAWN',
        lastPosition = 'Dernière position',
        loading = 'Chargement...',
        noSpawns = 'Aucun point d\'apparition disponible',
        spawnProtection = 'Protection de spawn active',
    },
}

-- Utility function to get localized string
function Config.GetString(key)
    local locale = Config.Locales[Config.Locale]
    if not locale then locale = Config.Locales['en'] end
    return locale[key] or key
end

-- Utility function to get spawn by name
function Config.GetSpawnByName(name)
    for _, spawn in ipairs(Config.Spawns) do
        if spawn.name == name then
            return spawn
        end
    end
    return nil
end

-- Utility function to get spawns available to a job
function Config.GetAvailableSpawns(jobName)
    local available = {}
    for _, spawn in ipairs(Config.Spawns) do
        if #spawn.jobs == 0 then
            table.insert(available, spawn)
        elseif jobName then
            for _, job in ipairs(spawn.jobs) do
                if job == jobName then
                    table.insert(available, spawn)
                    break
                end
            end
        end
    end
    return available
end
