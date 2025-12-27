fx_version 'cerulean'
game 'gta5'
author 'basoken'
ui_page 'html/index.html'

files {
    'html/index.html',
    'html/yazi.png',
    'html/tura.png'
}

client_script 'client.lua'
server_script 'server.lua'

shared_scripts {
    'config.lua',
}

escrow_ignore {
    'config.lua'
}
