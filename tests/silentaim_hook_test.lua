-- Silent Aim: o redirecionamento tem que continuar valendo tiro apos tiro.
--
-- O sintoma relatado: "nos jogos o silent aim so funciona no primeiro ou no
-- segundo tiro e depois para". A suite ficava verde porque nenhum driver
-- passava uma chamada de tiro por baixo do hook -- o hook so era compilado,
-- nunca exercitado. Este driver dispara varios tiros seguidos por ele e
-- verifica que a direcao continua sendo trocada em TODOS.
local M = __M
local SA = M.SA
local GENV = getgenv()

M.giveLocalPlayerCharacter()

-- Alvo a frente da camera. O mock projeta mundo->tela como (x+960, 540-y) com
-- profundidade (z+10), entao Z precisa ser > -10 para o alvo contar como "na
-- frente" (SA_ConsiderModel descarta pos.Z <= 0). Em (0,0,5) ele cai no centro
-- exato da tela (960, 540), bem dentro do FOV.
local plr, char = M.addPlayer("Alvo", nil, 100)
local head = char:FindFirstChild("Head")
head.Position = Vector3.new(0, 0, 5)

-- Ativa pelo caminho real (o mesmo do toggle), nao escrevendo o global direto:
-- e SA_SetActive que instala o hook.
GENV.SilentAim_FOV = 150
GENV.SilentAim_ShowFOV = false
GENV.SilentAim_ShowTarget = false
GENV.SilentAim_WallCheck = true
GENV.SilentAim_360 = false
GENV.SilentAim_NPCs = false
GENV.SilentAim_TeamCheck = false
GENV.SilentAim_IgnoreFriends = false
GENV.SilentAim_ItemCheck = false
GENV.SilentAim_HitChance = 100
GENV.SilentAim_Prediction = 0
GENV.SilentAim_TargetPart = "Head"
GENV.SilentAim_FireFunc = false

-- Só Raycast: e o caminho que o jogo usa para atirar e o que o hook trata.
for k in pairs(SA.Methods) do SA.Methods[k] = false end
SA.Methods.Raycast = true

SA.SetActive(true)
__ok("SA: hook instalado ao ativar", SA.IsHooked() == true)

-- O alvo so e escolhido no RenderStepped (SA_TargetLoop). Roda um frame.
M.__step("RenderStepped", 1 / 60)
__ok("SA: alvo adquirido no primeiro frame", SA.GetTargetPart() == head,
    tostring(SA.GetTargetPart()))

-- Dispara N tiros identicos pelo namecall. A direcao original aponta para
-- longe do alvo (0,0,-1); depois do redirecionamento tem que apontar para ele.
local ORIGIN = Vector3.new(0, 0, 0)
-- Direcao original apontando para LONGE do alvo (para +X, nao para +Z). Se o
-- hook nao redirecionar, a direcao chega intacta e a assercao falha; com uma
-- direcao "para frente" o teste passaria mesmo sem hook nenhum.
local FORWARD = Vector3.new(1000, 0, 0)
local function shoot()
    M.__raycasts = {}
    M.namecall(workspace, "Raycast", ORIGIN, FORWARD, M.RaycastParams.new())
    local r = M.__raycasts[1]
    return r and r.direction
end

local function aimsAtTarget(dir)
    if not dir then return false end
    -- O alvo esta em (0,0,5) a partir da origem (0,0,0): a direcao
    -- redirecionada tem que apontar para +Z.
    local u = dir.Unit
    return u.Z > 0.9 and math.abs(u.X) < 0.1 and math.abs(u.Y) < 0.1
end

local first = shoot()
__ok("SA: primeiro tiro e redirecionado", aimsAtTarget(first), tostring(first))

-- O bug: a partir do segundo tiro o redirecionamento parava. Cada tiro passa
-- por um frame (como no jogo), porque e no RenderStepped que o alvo e
-- recalculado e a chance e sorteada.
for i = 2, 6 do
    M.__step("RenderStepped", 1 / 60)
    local dir = shoot()
    __ok("SA: tiro " .. i .. " continua redirecionado", aimsAtTarget(dir), tostring(dir))
end

-- E o hook tem que continuar instalado depois de varios tiros: se algum
-- caminho o derrubasse, o proximo tiro sairia reto sem aviso.
__ok("SA: hook continua instalado apos 6 tiros", SA.IsHooked() == true)

-- Desligar tem que remover o hook (comportamento que ja existia e nao pode
-- regredir ao consertar o redirecionamento).
SA.SetActive(false)
__ok("SA: desligar remove o hook", SA.IsHooked() == false)

M.__raycasts = {}
M.namecall(workspace, "Raycast", ORIGIN, FORWARD, M.RaycastParams.new())
local raw = M.__raycasts[1]
__ok("SA: desligado nao redireciona",
    raw ~= nil and raw.direction == FORWARD, tostring(raw and raw.direction))

-- ===== wall check nao pode ser interceptado pelo proprio hook =====
-- O hook de __namecall cobre o script inteiro, inclusive o wall check, que
-- chama workspace:Raycast. Redirecionado, o raio vira 1000 studs, atravessa o
-- alvo (excluido do filtro) e acerta o que estiver atras -> alvo valido
-- rejeitado. Este e o caso do DEFAULT do script (Nearest + wall check).
for k in pairs(SA.Methods) do SA.Methods[k] = false end
SA.Methods.Raycast = true
SA.SetActive(false)

local wall = Instance.new("Part")
wall.Name = "ParedeAtrasDoAlvo"

-- Geometria de mapa real: o raio do wall check vai da camera ate o alvo
-- (5 studs) e nao alcanca a parede; o raio redirecionado (1000) atravessa.
local savedRaycast = workspace.Raycast
workspace.Raycast = function(self, o, d, params)
    if M.__namecallHook and not M.__inNamecall then
        return M.namecall(workspace, "Raycast", o, d, params)
    end
    M.__raycasts[#M.__raycasts + 1] = { origin = o, direction = d, params = params }
    local u, reach = d.Unit, d.Magnitude
    if u.Z > 0.9 and reach > 55 then
        return { Instance = wall, Position = o + u * 55, Distance = 55, Normal = Vector3.new(0, 0, -1) }
    end
    return nil
end

GENV.SilentAim_TargetPart = "Nearest"
GENV.SilentAim_WallCheck = true
SA.SetActive(true)

local acq, redir = 0, 0
for i = 1, 20 do
    M.__step("RenderStepped", 1 / 60)
    if SA.GetTargetPart() == head then acq = acq + 1 end
    M.__raycasts = {}
    pcall(function()
        M.namecall(workspace, "Raycast", ORIGIN, FORWARD, M.RaycastParams.new())
    end)
    local r = M.__raycasts[1]
    if r and r.direction.Unit.Z > 0.9 then redir = redir + 1 end
end
__ok("SA: default Nearest acerta o alvo com wall check", acq == 20, tostring(acq))
__ok("SA: default Nearest redireciona todos os tiros", redir == 20, tostring(redir))

workspace.Raycast = savedRaycast
wall:Destroy()

-- ===== camera recriada (respawn / ADS / cutscene) =====
-- Segunda causa do "funciona 1-2 vezes e para": o Roblox recria
-- workspace.CurrentCamera no respawn, e varios jogos trocam de camera em ADS,
-- cutscene ou modo espectador. O script guardava `Camera` num upvalue do load
-- e o hook compara `self ~= Camera`; com a camera antiga morta, toda chamada
-- feita pela camera NOVA caia no `SA_OldNamecall` e o tiro saia reto.
--
-- Os metodos via Camera sao os unicos em que o `self` da chamada e a propria
-- camera, entao e por eles que o upvalue desatualizado aparece.
for k in pairs(SA.Methods) do SA.Methods[k] = false end
SA.Methods.ViewportPointToRay = true
SA.SetActive(true)
M.__step("RenderStepped", 1 / 60)
__ok("SA/camera: alvo adquirido antes da troca", SA.GetTargetPart() == head,
    tostring(SA.GetTargetPart()))

local oldCam = workspace.CurrentCamera
local newCam = Instance.new("Camera")
newCam.Name = "Camera"
newCam.ViewportSize = Vector2.new(1920, 1080)
newCam.CFrame = CFrame.new(0, 0, 0)
newCam.WorldToViewportPoint = oldCam.WorldToViewportPoint
newCam.ViewportPointToRay = oldCam.ViewportPointToRay
-- Atribuir CurrentCamera e o que dispara GetPropertyChangedSignal no Roblox.
-- O mock so dispara pelo helper explicito: um gatilho global em toda escrita
-- re-entrava na construcao da UI e derrubava outros drivers.
M.__setProperty(workspace, "CurrentCamera", newCam)
oldCam:Destroy()
M.__step("RenderStepped", 1 / 60)

local okRay, ray = pcall(function()
    return M.namecall(newCam, "ViewportPointToRay", 960, 540)
end)
local dir = okRay and ray and ray.Direction
__ok("SA/camera: tiro pela camera NOVA e redirecionado", aimsAtTarget(dir), tostring(dir))
__ok("SA/camera: alvo continua valido apos a troca", SA.GetTargetPart() == head,
    tostring(SA.GetTargetPart()))
