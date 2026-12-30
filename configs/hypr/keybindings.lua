local apps = require("programs")

-- Запуск программ
hl.bind("SUPER + Return", hl.dsp.exec_cmd(apps.terminal))
hl.bind("SUPER + B",      hl.dsp.exec_cmd(apps.browser))
hl.bind("SUPER + C",      hl.dsp.exec_cmd(apps.developEnvironment))
hl.bind("SUPER + O",      hl.dsp.exec_cmd(apps.knowledgeBase))
hl.bind("SUPER + F",      hl.dsp.exec_cmd(apps.fileManager))
hl.bind("SUPER + S",      hl.dsp.exec_cmd(apps.textEditor))
hl.bind("SUPER + H",      hl.dsp.exec_cmd(apps.vpnClient))
hl.bind("SUPER + D",      hl.dsp.exec_cmd(apps.messenger_d))
hl.bind("SUPER + T",      hl.dsp.exec_cmd(apps.messenger_t))
-- hl.bind("SUPER + K",   hl.dsp.exec_cmd(apps.passwordManager))
hl.bind("SUPER + R",      hl.dsp.exec_cmd(apps.menu))
hl.bind("SUPER + W",      hl.dsp.exec_cmd(apps.wallpaper))
hl.bind("SUPER + equal",  hl.dsp.exec_cmd(apps.fast_cals))

-- Переключение фокуса
hl.bind("SUPER + left",  hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + right", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + up",    hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + down",  hl.dsp.focus({ direction = "down" }))

-- Перемещение активного окна
hl.bind("SUPER + SHIFT + left",  hl.dsp.window.swap({ direction = "left" }))
hl.bind("SUPER + SHIFT + right", hl.dsp.window.swap({ direction = "right" }))
hl.bind("SUPER + SHIFT + up",    hl.dsp.window.swap({ direction = "up" }))
hl.bind("SUPER + SHIFT + down",  hl.dsp.window.swap({ direction = "down" }))

-- Закрытие активного окна
hl.bind("SUPER + Q", hl.dsp.window.close())

-- Полное раскрытие активного окна (Maximize)
hl.bind("SUPER + M", hl.dsp.window.fullscreen({ mode = 1 }))

-- Менеджер уведомлений
hl.bind("SUPER + N", hl.dsp.exec_cmd("swaync-client -t -sw"))

-- Рабочие столы (1..9, 0 для 10-го)
for i = 1, 10 do
    local key = i % 10
    hl.bind("SUPER + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Звук и медиа (нужен playerctl)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"),       { locked = true })

-- Скриншоты, блокировка, меню питания
hl.bind("PRINT",               hl.dsp.exec_cmd("hyprshot -m region"))
hl.bind("SHIFT + PRINT",       hl.dsp.exec_cmd("hyprshot -m window"))
hl.bind("SUPER + L",           hl.dsp.exec_cmd("hyprlock"))
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd(apps.powermenu))
