local function overview(arg)
    local ok, res = pcall(function()
        return hl.plugin.scrolloverview.overview(arg)
    end)

    -- временный лог для диагностики
    local f = io.open("/tmp/overview.log", "w")
    if f then
        f:write(tostring(ok), " ", tostring(res), "\n")
        if type(res) == "table" then
            for k, v in pairs(res) do f:write(tostring(k), " = ", tostring(v), "\n") end
        end
        f:close()
    end
end

if hl.plugin.scrolloverview then
    hl.config({
        plugin = {
            scrolloverview = {
                layout        = "vertical",
                scale         = 0.5,
                workspace_gap = 100,
                wallpaper     = 0,
                blur          = false,
            },
        },
    })

    hl.define_submap("scrolloverview", function()
        hl.bind("escape",    function() overview("close all") end)
        hl.bind("mouse:272", function() overview("select") end)
        for _, dir in ipairs({ "up", "down", "left", "right" }) do
            hl.bind(dir, function() hl.plugin.scrolloverview.navigate(dir) end)
        end
    end)

    hl.bind("SUPER + G", function() overview("toggle all") end)
end

-- Горячий левый верхний угол
local in_corner = false

hl.timer(function()
    local pos = hl.get_cursor_pos()
    if not pos then return end

    local now = pos.x <= 5 and pos.y <= 5
    if now and not in_corner and hl.plugin.scrolloverview then
        local action = hl.plugin.scrolloverview.overview("toggle all")
        if type(action) == "function" then
            hl.dispatch(action)
        end
    end
    in_corner = now
end, { timeout = 100, type = "repeat" })
