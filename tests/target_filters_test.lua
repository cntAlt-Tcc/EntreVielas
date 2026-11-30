-- ESP "Incluir NPCs" + filtros do Silent Aim (Ignorar Amigos / Item Check).
--
-- O ESP iterava so Players:GetPlayers(), entao NPC (Model com Humanoid sem
-- Player) nunca aparecia. E o Silent Aim nao tinha os filtros que o Aimbot ja
-- tinha: "Ignorar Amigos" e "Item Check (Você)". Este driver cobre os tres.
local M = __M
local E = M.ESP
local SA = M.SA
local FS = __FIVESYNC
local GENV = getgenv()
local LP = game:GetService("Players").LocalPlayer

local function countVisible(list)
    local n = 0
    for _, d in pairs(list or {}) do
        if type(d) == "table" and d.Visible then n = n + 1 end
    end
    return n
end

-- Um NPC e um Model com Humanoid dentro do workspace que NAO pertence a um
-- Player. E exatamente o que NPC_Scan procura.
local function makeNPC(name, pos)
    local model = Instance.new("Model")
    model.Name = name
    local hum = M.fillHumanoid(Instance.new("Humanoid"))
    hum.Health, hum.MaxHealth = 100, 100
    hum.HipHeight = 2
    hum.RigType = { Name = "R15" }
    hum.Parent = model
    local hrp = Instance.new("Part")
    hrp.Name = "HumanoidRootPart"
    hrp.Position = pos
    hrp.Size = Vector3.new(2, 2, 1)
    hrp.Parent = model
    local head = Instance.new("Part")
    head.Name = "Head"
    head.Position = pos + Vector3.new(0, 2, 0)
    head.Size = Vector3.new(1, 1, 1)
    head.Parent = model
    model.Parent = workspace
    return model
end

M.giveLocalPlayerCharacter()

-- =========================================================
-- 1. ESP: toggle existe, comeca desligado e liga a lista de NPCs
-- =========================================================
local espToggle = FS.Flags["SecMain_IncluirNPCs"]
__ok("ESP: toggle 'Incluir NPCs' existe", espToggle ~= nil)
__ok("ESP: 'Incluir NPCs' comeca desligado", espToggle and espToggle:GetValue() == false)

local npc = makeNPC("Dummy", Vector3.new(0, 0, -20))
E.Config.Enabled = true
E.Config.IncludeNPCs = false
E.Config.SelfESP = false
E.Config.TeamCheck = false
E.Config.MaxDistance = 10000
for _, k in ipairs({"Box", "Tracer", "Info", "Skeleton", "Arrow", "Circle", "Chams", "Life"}) do
    E.Config[k].Enabled = false
    E.Config[k].Glow = false
end
E.Config.Box.Enabled = true
E.Config.Box.Type = "Full"

E.ESP_Render()
__ok("ESP: NPC nao desenha com a opcao desligada", E.ESP_Cache[npc] == nil)

E.Config.IncludeNPCs = true
E.ESP_Render()
local npcData = E.ESP_Cache[npc]
__ok("ESP: NPC entra no cache com a opcao ligada", npcData ~= nil)
__ok("ESP: NPC desenha a box", npcData and countVisible(npcData.Box) > 0)

-- O NPC nao tem Player: nome vem do Model, e nao pode estourar por
-- player.DisplayName em nil.
E.Config.Info.Name = true
E.ESP_Render()
__ok("ESP: nome do NPC usa o nome do Model",
    npcData and npcData.Name.Text == "Dummy" and npcData.Name.Visible == true)
E.Config.Info.Name = false

-- Team Color com NPC: sem Player nao ha time, entao cai na cor fixa em vez de
-- indexar nil.
E.Config.TeamColor.Enabled = true
E.Config.TeamColor.TeamRGB = true
local okTeam, errTeam = pcall(E.ESP_Render)
__ok("ESP: Team Color nao quebra com NPC", okTeam, errTeam)
-- Com Team Check ligado o NPC tambem nao pode ser filtrado nem estourar: ele nao
-- tem Team para comparar com a do LocalPlayer.
E.Config.TeamCheck = true
local okTC, errTC = pcall(E.ESP_Render)
__ok("ESP: Team Check nao quebra com NPC", okTC, errTC)
__ok("ESP: Team Check nao esconde o NPC", E.ESP_Cache[npc] ~= nil)
E.Config.TeamCheck = false
E.Config.TeamColor.Enabled = false

-- NPC removido da cena sai do cache no render seguinte.
npc.Parent = nil
E.ESP_Render()
__ok("ESP: NPC removido e limpo do cache", E.ESP_Cache[npc] == nil)
E.Config.Enabled = false

-- =========================================================
-- 2. Silent Aim: Ignorar Amigos
-- =========================================================
local friendToggle = FS.Flags["SAConfig_IgnorarAmigos"]
local itemToggle = FS.Flags["SAConfig_ItemCheckVoc"]
__ok("SA: toggle 'Ignorar Amigos' existe", friendToggle ~= nil)
__ok("SA: toggle 'Item Check (Você)' existe", itemToggle ~= nil)
__ok("SA: 'Ignorar Amigos' comeca desligado", friendToggle and friendToggle:GetValue() == false)
__ok("SA: 'Item Check' comeca desligado", itemToggle and itemToggle:GetValue() == false)

local enemy = M.addPlayer("Enemy", nil, 100)
enemy.Character.HumanoidRootPart.Position = Vector3.new(0, 0, -5)
enemy.Character.HumanoidRootPart.CFrame = CFrame.new(0, 0, -5)
enemy.Character.Head.Position = Vector3.new(0, 2, -5)

GENV.SilentAim_Ativo = true
GENV.SilentAim_FOV = 500
GENV.SilentAim_NPCs = false
GENV.SilentAim_360 = false
GENV.SilentAim_TeamCheck = false
GENV.SilentAim_WallCheck = false
GENV.SilentAim_TargetPart = "HumanoidRootPart"
GENV.Aimbot_Whitelist = {}

-- Baseline: o inimigo e um alvo valido.
GENV.SilentAim_IgnoreFriends = false
SA.UpdateTarget()
__ok("SA: inimigo nao-amigo e alvo", SA.GetTargetPart() == enemy.Character.HumanoidRootPart)

-- Marcado como amigo: some da selecao quando o filtro esta ligado.
M.__friends[enemy.UserId] = true
GENV.SilentAim_IgnoreFriends = false
SA.UpdateTarget()
__ok("SA: amigo continua alvo com o filtro desligado",
    SA.GetTargetPart() == enemy.Character.HumanoidRootPart)

GENV.SilentAim_IgnoreFriends = true
SA.UpdateTarget()
__ok("SA: amigo sai da selecao com o filtro ligado", SA.GetTargetPart() == nil)

-- Nao-amigo continua alvo com o filtro ligado.
M.__friends[enemy.UserId] = nil
SA.UpdateTarget()
__ok("SA: nao-amigo continua alvo com o filtro ligado",
    SA.GetTargetPart() == enemy.Character.HumanoidRootPart)
GENV.SilentAim_IgnoreFriends = false

-- IsFriendsWith pode falhar (web). O filtro nao pode derrubar a selecao.
M.__friends = setmetatable({}, { __index = function() error("web offline") end })
GENV.SilentAim_IgnoreFriends = true
local okFriend = pcall(SA.UpdateTarget)
__ok("SA: erro em IsFriendsWith nao derruba a selecao", okFriend)
__ok("SA: falha de amizade conta como nao-amigo",
    SA.GetTargetPart() == enemy.Character.HumanoidRootPart)
M.__friends = {}
GENV.SilentAim_IgnoreFriends = false

-- =========================================================
-- 3. Silent Aim: Item Check (Você)
-- =========================================================
GENV.SilentAim_ItemCheck = false
SA.UpdateTarget()
__ok("SA: sem Item Check mira de maos vazias",
    SA.GetTargetPart() == enemy.Character.HumanoidRootPart)

GENV.SilentAim_ItemCheck = true
SA.UpdateTarget()
__ok("SA: Item Check sem ferramenta nao mira", SA.GetTargetPart() == nil)

local tool = Instance.new("Tool")
tool.Name = "Gun"
tool.Parent = LP.Character
SA.UpdateTarget()
__ok("SA: Item Check com ferramenta mira",
    SA.GetTargetPart() == enemy.Character.HumanoidRootPart)

-- Ferramenta guardada na mochila nao conta: Item Check olha o que esta na mao.
-- Aceitar o Backpack deixaria a mira ligada com o item desequipado.
tool.Parent = LP.Backpack
SA.UpdateTarget()
__ok("SA: Item Check ignora ferramenta so no Backpack", SA.GetTargetPart() == nil)

tool.Parent = nil
GENV.SilentAim_ItemCheck = false
GENV.SilentAim_Ativo = false

-- =========================================================
-- 4. Paridade: todo filtro do Aimbot existe no Silent Aim
-- =========================================================
-- Os elementos nao guardam o Config, so o texto desenhado (`GetText`) e a Flag.
local texts = {}
for flag, el in pairs(FS.Flags) do
    if el.GetText then texts[el:GetText()] = flag end
end
for _, name in ipairs({"Wall Check", "Team Check", "Incluir NPCs", "Ignorar Amigos", "Item Check (Você)"}) do
    __ok("paridade: Silent Aim tem '" .. name .. "'", texts[name] ~= nil)
end

-- As opcoes novas tem Flag propria, senao nao entram no save/load.
for _, flag in ipairs({"SecMain_IncluirNPCs", "SAConfig_IgnorarAmigos", "SAConfig_ItemCheckVoc"}) do
    __ok("config: '" .. flag .. "' tem Flag registrada", FS.Flags[flag] ~= nil)
end
