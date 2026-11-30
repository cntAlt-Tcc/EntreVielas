-- Fisica do pulo: o script NAO pode tocar no Humanoid enquanto "Forca do Pulo"
-- esta desligada. Antes ele forcava UseJumpPower = true no load e a cada
-- respawn, o que multiplica o pulo em jogo que usa JumpHeight e vira kick em
-- jogo com anti-cheat.
-- Roda nos dois modos (MOCK_MODE=Performance e Full) pelo runner.

__ok("jump: script carregou", __M.__err == nil, __M.__err)
__ok("jump: corrotina terminou", coroutine.status(__M.__mainCo) == "dead")

local Players = game:GetService("Players")
local LIB = __FIVESYNC
local lp = Players.LocalPlayer

-- Estado tipico de jogo que usa JumpHeight: UseJumpPower desligado. Se o
-- script escrever no Humanoid, este e o valor que muda.
local _, char = __M.giveLocalPlayerCharacter()
local hum = char:FindFirstChildOfClass("Humanoid")
hum.UseJumpPower = false
hum.JumpPower = 50
hum.JumpHeight = 7.2
hum.WalkSpeed = 16

local function respawn()
    local rec = __M.__signals[tostring(lp) .. ":CharacterAdded"]
    for _, fn in ipairs(rec.fns) do task.spawn(fn, char) end
    __M.__drain(30)
end

-- 1. Load: nenhum toggle ligado, nada pode mudar.
__ok("jump: load nao liga UseJumpPower", hum.UseJumpPower == false,
    tostring(hum.UseJumpPower))
__ok("jump: load nao muda JumpPower", hum.JumpPower == 50, tostring(hum.JumpPower))
__ok("jump: load nao muda WalkSpeed", hum.WalkSpeed == 16, tostring(hum.WalkSpeed))

-- 2. Respawn com tudo desligado: o handler de CharacterAdded roda o mesmo
-- ApplyJump; sem a guarda, era aqui que o pulo dobrava.
respawn()
__ok("jump: respawn nao liga UseJumpPower", hum.UseJumpPower == false,
    tostring(hum.UseJumpPower))
__ok("jump: respawn nao muda JumpPower", hum.JumpPower == 50, tostring(hum.JumpPower))

-- 3. Ajustar o slider sem o toggle ligado tambem nao pode escrever: o valor
-- fica guardado para quando o usuario ligar.
LIB.Flags["JumpPower"]:SetValue(80)
__M.__drain(5)
__ok("jump: slider desligado nao escreve", hum.JumpPower == 50, tostring(hum.JumpPower))
__ok("jump: slider desligado nao liga UseJumpPower", hum.UseJumpPower == false,
    tostring(hum.UseJumpPower))

-- 4. Ligar o toggle aplica de verdade.
LIB.Flags["JumpForce"]:SetValue(true)
__M.__drain(5)
__ok("jump: ligar aplica UseJumpPower", hum.UseJumpPower == true, tostring(hum.UseJumpPower))
__ok("jump: ligar aplica o valor do slider", hum.JumpPower == 80, tostring(hum.JumpPower))

-- 5. Desligar devolve o original do jogo, nao o default do script.
LIB.Flags["JumpForce"]:SetValue(false)
__M.__drain(5)
__ok("jump: desligar restaura UseJumpPower", hum.UseJumpPower == false,
    tostring(hum.UseJumpPower))
__ok("jump: desligar restaura JumpPower", hum.JumpPower == 50, tostring(hum.JumpPower))

-- 6. Ciclo completo duas vezes: o original e guardado uma vez e nao pode ser
-- sobrescrito com o valor que o proprio script escreveu (senao o "restaurar"
-- devolveria 80 e o pulo ficaria alterado para sempre).
LIB.Flags["JumpForce"]:SetValue(true)
__M.__drain(5)
LIB.Flags["JumpForce"]:SetValue(false)
__M.__drain(5)
__ok("jump: segundo ciclo restaura 50", hum.JumpPower == 50, tostring(hum.JumpPower))
__ok("jump: segundo ciclo restaura UseJumpPower", hum.UseJumpPower == false,
    tostring(hum.UseJumpPower))

-- 7. Ajustar o slider COM o toggle ligado nao pode sobrescrever o original.
-- Se ApplyJump regravar o "original" a cada chamada, ele guarda o valor que o
-- proprio script acabou de escrever (80) e "restaurar" devolve 80 em vez dos
-- 50 do jogo: o pulo fica alterado para sempre.
LIB.Flags["JumpForce"]:SetValue(true)
__M.__drain(5)
LIB.Flags["JumpPower"]:SetValue(100)
__M.__drain(5)
__ok("jump: slider ligado aplica", hum.JumpPower == 100, tostring(hum.JumpPower))
LIB.Flags["JumpForce"]:SetValue(false)
__M.__drain(5)
__ok("jump: original nao foi sobrescrito pelo slider", hum.JumpPower == 50,
    tostring(hum.JumpPower))

-- 8. Respawn com o toggle ligado: o Humanoid novo recebe o valor.
local _, char2 = __M.giveLocalPlayerCharacter()
local hum2 = char2:FindFirstChildOfClass("Humanoid")
hum2.UseJumpPower = false
hum2.JumpPower = 50
LIB.Flags["JumpForce"]:SetValue(true)
local rec2 = __M.__signals[tostring(lp) .. ":CharacterAdded"]
for _, fn in ipairs(rec2.fns) do task.spawn(fn, char2) end
__M.__drain(30)
__ok("jump: respawn com toggle ligado aplica", hum2.JumpPower == 100,
    tostring(hum2.JumpPower))

print(__PASS .. " passaram, " .. __FAIL .. " falharam")
