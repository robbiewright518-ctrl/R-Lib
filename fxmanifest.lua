fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'R-Script Labs'
description 'R-Lib'
version '0.1.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/styles.css',
    'web/app.js'
}
