-- Добавляем папку конфига в пути поиска Lua
local config_dir = os.getenv("HOME") .. "/.config/hypr"
package.path = config_dir .. "/?.lua;" .. config_dir .. "/?/init.lua;" .. package.path

-- Подключаем модули в нужном порядке
require("env")
require("monitors")
require("input")
require("autostart")
require("keybindings")
require("appearance")
require("rules")
require("overview")
