fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author "gener4l"

shared_script {
	'@ox_lib/init.lua',
	"config.lua"
}

ui_page {
	'html/index.html'
}

files {
    'html/**/**.**'
}

client_scripts {
	'utils/client.lua',
	'utils/mugshot.lua',
	'client/*.lua',
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'utils/server.lua',
	'server/*.lua',
}

escrow_ignore {
    'config.lua',
	'utils/*.lua',

	'client/*.lua',
	'server/*.lua',
}

dependencies {
    'ox_lib',
	'izzy-ambulance-addons'
}

provides {
    'qbulancejob',
	'esx_ambulancejob'
}
dependency '/assetpacks'