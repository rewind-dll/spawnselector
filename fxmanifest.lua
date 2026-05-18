fx_version 'cerulean'
game 'gta5'

author 'BLDR'
description 'Modern ESX Spawn Selector with esx_multicharacter and esx_identity support'
version '1.0.0'

-- Resource dependencies
dependencies {
    'es_extended',
    'oxmysql',
}

-- Shared files (load first)
shared_scripts {
    '@es_extended/imports.lua',
    'config.lua',
}

-- Server files
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

-- Client files
client_scripts {
    'client/nui.lua',
    'client/main.lua',
}

-- NUI / Web files
ui_page 'web/dist/index.html'
files {
    'web/dist/**/*',
    'web/dist/previews/*',
}
