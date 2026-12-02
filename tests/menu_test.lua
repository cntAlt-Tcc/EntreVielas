-- Mudancas de menu:
--  1. tecla pressionada tinha contraste quase nulo (UIGradient multiplicava);
--  2. a strip de abas internas nao rolava, entao as abas que transbordavam
--     (Combat tem 5) ficavam inalcancaveis;
--  3. som opcional a cada abertura do menu.

__ok("menu: script carregou", __M.__err == nil, __M.__err)
__ok("menu: corrotina terminou", coroutine.status(__M.__mainCo) == "dead")

local L = __M.Lib
local UIS = game:GetService("UserInputService")

-- ===== 1. Contraste da tecla pressionada =====

local KS = getgenv().Vsync_Keystrokes
__ok("menu: painel de keystrokes publicado", KS ~= nil)

if KS then
    L.Flags["KS_Ativar"]:SetValue(true)
    __M.__drain(10)

    local w = KS.Keys and KS.Keys.W and KS.Keys.W.Frame
    __ok("menu: tecla W existe", w ~= nil)

    if w then
        -- Nenhum gradiente: e ele que multiplicava a cor no Roblox real, o
        -- que deixava a tecla pressionada quase igual ao repouso.
        local gradient
        for _, c in pairs(w:GetChildren() or {}) do
            if c.ClassName == "UIGradient" then gradient = c end
        end
        __ok("menu: tecla sem UIGradient", gradient == nil)

        -- Pressiona pela via real (evento de teclado), nao chamando SetKey.
        local rest = w.BackgroundColor3
        __M.__fire(UIS, "InputBegan", {
            UserInputType = Enum.UserInputType.Keyboard,
            KeyCode = Enum.KeyCode.W,
        })
        local pressed = w.BackgroundColor3
        __ok("menu: pressionada muda a cor", pressed ~= rest,
            tostring(rest) .. " -> " .. tostring(pressed))

        -- Distancia em RGB: um limiar absoluto pega o caso "mudou 1/255 e o
        -- usuario nao ve nada", que era exatamente o bug.
        local d = math.abs(pressed.R - rest.R)
            + math.abs(pressed.G - rest.G)
            + math.abs(pressed.B - rest.B)
        __ok("menu: contraste visivel (>0.15)", d > 0.15, tostring(d))

        __M.__fire(UIS, "InputEnded", {
            UserInputType = Enum.UserInputType.Keyboard,
            KeyCode = Enum.KeyCode.W,
        })
        __ok("menu: soltar volta ao repouso", w.BackgroundColor3 == rest)
    end

    L.Flags["KS_Ativar"]:SetValue(false)
    __M.__drain(5)
end

-- ===== 2. Strip de abas rola na horizontal =====

-- A strip interna de cada container (Player, Combat, Visual, Gui) tem que ser
-- um ScrollingFrame horizontal: senao a aba que transborda nao tem como
-- aparecer. Antes era um Frame comum com UIListLayout, e o que sobrava ficava
-- cortado e inalcancavel.
local function tabStrips()
    local out = {}
    local function walk(o, d)
        if not o or d > 60 then return end
        if o.ClassName == "ScrollingFrame" then
            local list
            for _, c in pairs(o:GetChildren() or {}) do
                if c.ClassName == "UIListLayout"
                    and c.FillDirection and c.FillDirection.Name == "Horizontal" then
                    list = c
                end
            end
            if list then table.insert(out, { Strip = o, Layout = list }) end
        end
        for _, c in pairs(o:GetChildren() or {}) do walk(c, d + 1) end
    end
    for _, s in pairs(__M.Instances) do walk(s, 0) end
    return out
end

local strips = tabStrips()
__ok("menu: existe strip de abas rolavel", #strips > 0, tostring(#strips))

-- Escolhe a strip mais cheia: e a do Combat, a que motiva o bug.
table.sort(strips, function(a, b)
    return #a.Strip:GetChildren() > #b.Strip:GetChildren()
end)
local strip = strips[1]

if strip then
    local S = strip.Strip
    __ok("menu: rolagem so no eixo X",
        S.ScrollingDirection ~= nil and S.ScrollingDirection.Name == "X",
        S.ScrollingDirection and S.ScrollingDirection.Name)
    __ok("menu: strip ativa para receber input", S.Active == true)
    __ok("menu: sem barra de rolagem visivel", S.ScrollBarThickness == 0)
    __ok("menu: sem elasto (arrasto nao quica)",
        S.ElasticBehavior ~= nil and S.ElasticBehavior.Name == "Never",
        S.ElasticBehavior and S.ElasticBehavior.Name)

    -- O canvas acompanha a largura do conteudo. O mock devolve
    -- AbsoluteContentSize zero, entao o teste dispara o sinal com um valor
    -- real e confere que o handler escreve no CanvasSize.
    strip.Layout.AbsoluteContentSize = Vector2.new(420, 0)
    __M.__fire(strip.Layout, "AbsoluteContentSize")
    __ok("menu: canvas segue a largura do conteudo",
        S.CanvasSize.X.Offset == 420, tostring(S.CanvasSize.X.Offset))

    -- Arrastar move o canvas e respeita os limites.
    S.AbsoluteSize = Vector2.new(300, 25)
    S.AbsoluteCanvasSize = Vector2.new(420, 25)

    local function down(x)
        return {
            UserInputType = Enum.UserInputType.MouseButton1,
            Position = Vector3.new(x, 12, 0),
            Delta = Vector3.new(0, 0, 0),
        }
    end
    local move = {
        UserInputType = Enum.UserInputType.MouseMovement,
        Position = Vector3.new(0, 12, 0),
        Delta = Vector3.new(0, 0, 0),
    }

    __M.__fire(S, "InputBegan", down(200))
    -- Arrastar 80px para a esquerda rola 80px para a direita.
    move.Position = Vector3.new(120, 12, 0)
    __M.__fire(S, "InputChanged", move)
    __ok("menu: arrastar rola o canvas",
        S.CanvasPosition.X == 80, tostring(S.CanvasPosition.X))

    -- Nao pode passar do fim do conteudo (420 - 300 = 120).
    move.Position = Vector3.new(-500, 12, 0)
    __M.__fire(S, "InputChanged", move)
    __ok("menu: rolagem para no fim",
        S.CanvasPosition.X == 120, tostring(S.CanvasPosition.X))

    -- Nem antes do inicio.
    move.Position = Vector3.new(2000, 12, 0)
    __M.__fire(S, "InputChanged", move)
    __ok("menu: rolagem para no inicio",
        S.CanvasPosition.X == 0, tostring(S.CanvasPosition.X))

    -- Soltar o botao encerra o arrasto: mover depois nao pode rolar.
    __M.__fire(S, "InputEnded", down(200))
    move.Position = Vector3.new(0, 12, 0)
    __M.__fire(S, "InputChanged", move)
    __ok("menu: soltar encerra o arrasto",
        S.CanvasPosition.X == 0, tostring(S.CanvasPosition.X))
end

-- ===== 3. Som ao abrir o menu =====

local Window = __M.Window
__ok("menu: janela publicada", Window ~= nil)
__ok("menu: OnToggle existe", Window ~= nil and type(Window.OnToggle) == "function")

if Window and type(Window.OnToggle) == "function" then
    local calls = {}
    Window:OnToggle(function(open) table.insert(calls, open) end)

    Window:Toggle(false)
    __ok("menu: fechar notifica", #calls == 1 and calls[1] == false, tostring(#calls))

    Window:Toggle(true)
    __ok("menu: abrir notifica", #calls == 2 and calls[2] == true, tostring(#calls))

    -- Um listener que estoura nao pode derrubar o Toggle nem os outros.
    Window:OnToggle(function() error("boom") end)
    local ok, err = pcall(function() Window:Toggle(false) end)
    __ok("menu: listener com erro nao derruba o toggle", ok, err)
    __ok("menu: outros listeners continuam", #calls == 3, tostring(#calls))
end

-- A flag existe e e desligada por padrao (o som e opt-in).
local flag = L.Flags["Settings_MenuOpenSound"]
__ok("menu: flag do som existe", flag ~= nil)
__ok("menu: som desligado por padrao", flag ~= nil and flag:GetValue() == false,
    flag and tostring(flag:GetValue()))

-- Conta quantas vezes o som exclusivo do menu tocou.
local function menuSounds()
    local n = 0
    for _, s in ipairs(__M.__soundsPlayed or {}) do
        if s.Name == "FiveSync_MenuOpenSelect" then n = n + 1 end
    end
    return n
end

-- A lib toca o MenuOpen dela em TODO Toggle (abrir e fechar). Com a flag
-- ligada esse som tem que sair de cena, senao toca junto com o jingle.
local function libMenuOpenSounds()
    local n = 0
    for _, s in ipairs(__M.__soundsPlayed or {}) do
        if s.Name == "FiveSync_MenuOpen" then n = n + 1 end
    end
    return n
end

-- O id importa: um som mudo ou trocado por engano passa como "tocou" se o
-- teste so contar chamadas.
local function menuSoundId()
    for _, s in ipairs(__M.__soundsPlayed or {}) do
        if s.Name == "FiveSync_MenuOpenSelect" then return tostring(s.SoundId) end
    end
end

if Window and flag then
    local before = menuSounds()
    local libBefore = libMenuOpenSounds()
    Window:Toggle(false)
    Window:Toggle(true)
    __ok("menu: desligado nao toca", menuSounds() == before,
        tostring(menuSounds()) .. " vs " .. tostring(before))
    __ok("menu: desligado mantem o som da lib", libMenuOpenSounds() > libBefore,
        tostring(libMenuOpenSounds()) .. " vs " .. tostring(libBefore))

    -- Ligado: cada abertura toca uma vez; fechar nao toca.
    flag:SetValue(true)
    local libAfterFlag = libMenuOpenSounds()
    Window:Toggle(false)
    __ok("menu: fechar nao toca mesmo ligado", menuSounds() == before,
        tostring(menuSounds()))

    Window:Toggle(true)
    __ok("menu: ligado toca ao abrir", menuSounds() == before + 1,
        tostring(menuSounds()))

    -- O bug: os dois sons tocavam juntos. Com a flag ligada a lib fica muda.
    __ok("menu: ligado silencia o MenuOpen da lib",
        libMenuOpenSounds() == libAfterFlag,
        tostring(libMenuOpenSounds()) .. " vs " .. tostring(libAfterFlag))

    local id = menuSoundId()
    __ok("menu: som do menu usa o jingle de entrada",
        id ~= nil and id:find("18362692980") ~= nil, tostring(id))

    Window:Toggle(false)
    Window:Toggle(true)
    __ok("menu: toca a cada abertura", menuSounds() == before + 2,
        tostring(menuSounds()))

    -- Desligar a flag devolve o som padrao da lib.
    flag:SetValue(false)
    local libRestored = libMenuOpenSounds()
    Window:Toggle(false)
    Window:Toggle(true)
    __ok("menu: desligar a flag devolve o MenuOpen da lib",
        libMenuOpenSounds() > libRestored,
        tostring(libMenuOpenSounds()) .. " vs " .. tostring(libRestored))
end

-- Rodape: o tempo de key so existe quando um keysystem externo publica
-- `LoaderExpireAt`. Sem ele o rodape precisa dizer "Nunca expira"; calcular
-- `0 - os.time()` imprime "Expirada" numa key que nao expira.
local gui = __M.Lib and __M.Lib.Windows and __M.Lib.Windows[1]
local expireTexts = {}
local function scanExpire(obj, depth)
    if depth > 16 then return end
    for _, child in pairs(obj:GetChildren()) do
        if child.ClassName == "TextLabel" and type(child.Text) == "string"
            and (child.Text:find("expira") or child.Text:find("Expirada")) then
            expireTexts[#expireTexts + 1] = child.Text
        end
        pcall(scanExpire, child, depth + 1)
    end
end
if gui then scanExpire(gui, 0) end
__ok("rodape: nenhum campo de expiracao encontrado", #expireTexts > 0, #expireTexts)
for _, text in ipairs(expireTexts) do
    __ok("rodape: sem keysystem diz 'Nunca expira'", text == "Nunca expira", text)
end

print(__PASS .. " passaram, " .. __FAIL .. " falharam")
