-- Jingle de entrada: toca uma vez, no volume maximo, quando o menu carrega
-- depois da escolha de modo (FULL ou PERFORMANCE).

__ok("enter: script carregou", __M.__err == nil, __M.__err)
__ok("enter: corrotina terminou", coroutine.status(__M.__mainCo) == "dead")

local SoundService = game:GetService("SoundService")

-- O som fica em SoundService, nao no seletor: o seletor se destroi em 0.23s
-- e levaria o som junto.
local enter
local function findEnter(o, d)
    if not o or d > 12 or enter then return end
    for _, c in pairs(o:GetChildren() or {}) do
        if c.Name == "EV_ModeSelector_Enter" then enter = c end
        findEnter(c, d + 1)
    end
end
findEnter(SoundService, 0)

__ok("enter: som criado", enter ~= nil)
__ok("enter: id correto",
    enter ~= nil and tostring(enter.SoundId):find("18362692980") ~= nil,
    enter and tostring(enter.SoundId))
__ok("enter: volume maximo", enter ~= nil and enter.Volume == 1,
    enter and tostring(enter.Volume))
__ok("enter: nao em loop", enter ~= nil and enter.Looped == false)

-- Tocar: o jingle e disparado uma vez por sessao. Um segundo menu (trocar de
-- modo, reabrir) nao pode empilhar o som em cima do primeiro.
__ok("enter: tocado no load", enter ~= nil and enter.PlayCount == 1,
    enter and tostring(enter.PlayCount))

local played = enter and enter.PlayCount or 0
local fn = getgenv().Vsync_PlayEnterSound
__ok("enter: funcao publicada", type(fn) == "function")
if type(fn) == "function" then
    for _ = 1, 3 do pcall(fn) end
    __ok("enter: repetir nao empilha", enter ~= nil and enter.PlayCount == played,
        enter and tostring(enter.PlayCount))
end

-- O som nao pode ser um filho do seletor destruido: se estivesse la, o
-- Parent seria nil depois do Destroy e o som morreria junto.
__ok("enter: sobreviveu ao seletor",
    enter ~= nil and enter.Parent ~= nil,
    enter and tostring(enter.Parent))

-- Os outros sons continuam com o volume original: o jingle nao pode ter
-- mexido no volume global nem no dos efeitos de hover/open/select.
local function findSound(name)
    local found
    local function walk(o, d)
        if not o or d > 12 or found then return end
        for _, c in pairs(o:GetChildren() or {}) do
            if c.Name == "EV_ModeSelector_" .. name then found = c end
            walk(c, d + 1)
        end
    end
    walk(SoundService, 0)
    return found
end
local open = findSound("Open")
__ok("enter: som Open preservado", open ~= nil and open.Volume == 0.45,
    open and tostring(open.Volume))

print(__PASS .. " passaram, " .. __FAIL .. " falharam")
