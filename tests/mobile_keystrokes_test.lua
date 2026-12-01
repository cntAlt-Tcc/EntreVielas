-- Keystrokes no celular: nao existe tecla, entao o painel tem que ler a
-- direcao do movimento (W/A/S/D) e o dedo na tela (clique do mouse).
-- Roda com MOCK_TOUCH=1: o harness liga TouchEnabled antes do Script/A.

__ok("mobile: script carregou", __M.__err == nil, __M.__err)
__ok("mobile: corrotina terminou", coroutine.status(__M.__mainCo) == "dead")

local LIB = __FIVESYNC
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local _, char = __M.giveLocalPlayerCharacter()
local hum = char:FindFirstChildOfClass("Humanoid")

__ok("mobile: modo touch ligado", UIS.TouchEnabled == true, UIS.TouchEnabled)
__ok("mobile: teclado desligado", UIS.KeyboardEnabled == false, UIS.KeyboardEnabled)

-- A camera olha para -Z (padrao do mock): frente = -Z, direita = +X.
local camera = workspace.CurrentCamera
__ok("mobile: camera disponivel", camera ~= nil)

local function keyFrame(name)
    local found
    local function walk(o, d)
        if not o or d > 80 or found then return end
        for _, c in pairs(o:GetChildren() or {}) do
            if c.Name == "KS_" .. name then found = c end
            walk(c, d + 1)
        end
    end
    for _, s in pairs(__M.Instances) do walk(s, 0) end
    return found
end

local W, A, S, D = keyFrame("W"), keyFrame("A"), keyFrame("S"), keyFrame("D")
__ok("mobile: tecla W existe", W ~= nil)
__ok("mobile: tecla A existe", A ~= nil)
__ok("mobile: tecla S existe", S ~= nil)
__ok("mobile: tecla D existe", D ~= nil)

-- Liga o painel (desligado por default).
LIB.Flags["KS_Ativar"]:SetValue(true)
__M.__drain(10)

-- Cor de repouso de cada tecla, lida antes de qualquer movimento. A tecla
-- acesa troca BackgroundColor3; comparar com o repouso e o que distingue
-- "pressionada" de "so existe". Color3 no mock guarda R/G/B em 0..1, entao
-- limiar numerico fixo nao serve.
local rest = {
    W = W and W.BackgroundColor3,
    A = A and A.BackgroundColor3,
    S = S and S.BackgroundColor3,
    D = D and D.BackgroundColor3,
}
local function isLit(name)
    local frame = ({ W = W, A = A, S = S, D = D })[name]
    return frame ~= nil and frame.BackgroundColor3 ~= rest[name]
end

-- 1. Parado: nada aceso.
hum.MoveDirection = Vector3.new(0, 0, 0)
__M.__drain(10)
__ok("mobile: parado nao acende W", not isLit("W"))

-- 2. Andando para frente: W aceso, S apagado.
hum.MoveDirection = Vector3.new(0, 0, -1)
__M.__drain(10)
__ok("mobile: frente acende W", isLit("W"))
__ok("mobile: frente nao acende S", not isLit("S"))

-- 3. Andando para tras: S aceso, W apagado.
hum.MoveDirection = Vector3.new(0, 0, 1)
__M.__drain(10)
__ok("mobile: tras acende S", isLit("S"))
__ok("mobile: tras apaga W", not isLit("W"))

-- 4. Diagonal frente-direita: W e D acesos.
hum.MoveDirection = Vector3.new(1, 0, -1)
__M.__drain(10)
__ok("mobile: diagonal acende W", isLit("W"))
__ok("mobile: diagonal acende D", isLit("D"))

-- 5. Diagonal tras-esquerda: S e A acesos.
hum.MoveDirection = Vector3.new(-1, 0, 1)
__M.__drain(10)
__ok("mobile: diagonal tras acende S", isLit("S"))
__ok("mobile: diagonal tras acende A", isLit("A"))

-- 6. Parar apaga tudo.
hum.MoveDirection = Vector3.new(0, 0, 0)
__M.__drain(10)
__ok("mobile: parar apaga W", not isLit("W"))
__ok("mobile: parar apaga A", not isLit("A"))
__ok("mobile: parar apaga S", not isLit("S"))
__ok("mobile: parar apaga D", not isLit("D"))

-- 7. Toque na tela acende o clique do mouse. Pega o frame pela tabela que o
-- painel publica: procurar por nome acha outros "Left" da interface (slider,
-- bordas) e o teste passaria a olhar o objeto errado.
local KS = getgenv().Vsync_Keystrokes
__ok("mobile: painel publicado", KS ~= nil)
local mouseLeft = KS and KS.Mouse and KS.Mouse.Left
__ok("mobile: mouse esquerdo existe", mouseLeft ~= nil)

-- O painel confere GetTouches() para soltar um toque cujo InputEnded se
-- perdeu. Simular so o sinal deixaria a lista sempre vazia e o poll apagaria
-- o clique logo depois de acender; entao o teste mantem a lista de dedos.
local function fireInput(kind, input)
    if input.UserInputType == Enum.UserInputType.Touch then
        local touches = __M.__touches
        if kind == "InputBegan" then
            table.insert(touches, input)
        else
            for i, t in ipairs(touches) do
                if t == input then table.remove(touches, i) break end
            end
        end
    end
    local rec = __M.__signals[tostring(UIS) .. ":" .. kind]
    for _, fn in ipairs(rec.fns) do fn(input) end
end

local restColor = mouseLeft and mouseLeft.BackgroundColor3
local touch = {
    UserInputType = Enum.UserInputType.Touch,
    KeyCode = Enum.KeyCode.Unknown,
    Position = Vector3.new(100, 100, 0),
    Delta = Vector3.new(0, 0, 0),
}

fireInput("InputBegan", touch)
__M.__drain(10)
__ok("mobile: toque acende o clique",
    mouseLeft and mouseLeft.BackgroundColor3 ~= restColor,
    mouseLeft and tostring(mouseLeft.BackgroundColor3))

fireInput("InputEnded", touch)
__M.__drain(10)
__ok("mobile: soltar apaga o clique",
    mouseLeft and mouseLeft.BackgroundColor3 == restColor,
    mouseLeft and tostring(mouseLeft.BackgroundColor3))

-- 8. Dois dedos: soltar um nao pode apagar o clique enquanto o outro esta na
-- tela, senao arrastar com dois dedos pisca o mouse.
local t2 = {
    UserInputType = Enum.UserInputType.Touch,
    KeyCode = Enum.KeyCode.Unknown,
    Position = Vector3.new(200, 200, 0),
    Delta = Vector3.new(0, 0, 0),
}
fireInput("InputBegan", touch)
fireInput("InputBegan", t2)
__M.__drain(10)
fireInput("InputEnded", touch)
__M.__drain(10)
__ok("mobile: um dedo restante mantem o clique",
    mouseLeft and mouseLeft.BackgroundColor3 ~= restColor,
    mouseLeft and tostring(mouseLeft.BackgroundColor3))
fireInput("InputEnded", t2)
__M.__drain(10)
__ok("mobile: ultimo dedo apaga o clique",
    mouseLeft and mouseLeft.BackgroundColor3 == restColor,
    mouseLeft and tostring(mouseLeft.BackgroundColor3))

-- 9. InputEnded perdido (o dedo sai da area e o Roblox nao avisa): o
-- contador fica dessincronizado e o clique grudaria aceso para sempre. O poll
-- confere GetTouches() e solta. Simula o evento perdido tirando o dedo da
-- lista sem chamar o handler.
fireInput("InputBegan", touch)
__M.__drain(10)
__ok("mobile: clique aceso antes do evento perdido", mouseLeft and mouseLeft.BackgroundColor3 ~= restColor)
table.remove(__M.__touches)
__M.__drain(40)
__ok("mobile: evento perdido nao gruda o clique",
    mouseLeft and mouseLeft.BackgroundColor3 == restColor,
    mouseLeft and tostring(mouseLeft.BackgroundColor3))

-- 9b. Pulo: no celular nao existe tecla para consultar, entao o painel le o
-- estado do Humanoid. Sem isso o SPACE nunca acende quando o jogador pula.
local space = keyFrame("SPACE")
__ok("mobile: tecla SPACE existe", space ~= nil)

if space then
    local spaceRest = space.BackgroundColor3
    hum.__state = Enum.HumanoidStateType.Running
    __M.__drain(10)
    __ok("mobile: parado nao acende SPACE", space.BackgroundColor3 == spaceRest)

    hum.__state = Enum.HumanoidStateType.Jumping
    __M.__drain(10)
    __ok("mobile: subindo acende SPACE", space.BackgroundColor3 ~= spaceRest,
        tostring(space.BackgroundColor3))

    hum.__state = Enum.HumanoidStateType.Freefall
    __M.__drain(10)
    __ok("mobile: caindo mantem SPACE aceso", space.BackgroundColor3 ~= spaceRest)

    hum.__state = Enum.HumanoidStateType.Landed
    __M.__drain(10)
    __ok("mobile: pousar apaga SPACE", space.BackgroundColor3 == spaceRest)

    -- Desligar o painel com o pulo ativo nao pode deixar o SPACE preso aceso.
    hum.__state = Enum.HumanoidStateType.Jumping
    __M.__drain(10)
    __ok("mobile: SPACE aceso antes de desligar", space.BackgroundColor3 ~= spaceRest)
    LIB.Flags["KS_Ativar"]:SetValue(false)
    __M.__drain(12)
    __ok("mobile: desligar apaga SPACE", space.BackgroundColor3 == spaceRest)
    LIB.Flags["KS_Ativar"]:SetValue(true)
    hum.__state = Enum.HumanoidStateType.Running
    __M.__drain(10)
end

-- 10. Desligar o painel solta as teclas acesas, senao ficariam presas na tela.
hum.MoveDirection = Vector3.new(0, 0, -1)
__M.__drain(10)
__ok("mobile: W aceso antes de desligar", isLit("W"))
LIB.Flags["KS_Ativar"]:SetValue(false)
__M.__drain(12)
__ok("mobile: desligar apaga W", not isLit("W"))

-- 11. Com o painel desligado o movimento nao acende nada.
hum.MoveDirection = Vector3.new(0, 0, -1)
__M.__drain(10)
__ok("mobile: desligado ignora o movimento", not isLit("W"))

print(__PASS .. " passaram, " .. __FAIL .. " falharam")
