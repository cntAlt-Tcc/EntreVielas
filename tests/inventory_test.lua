-- Inventario ESP: icones das Tools lado a lado sob a box.
--
-- O recurso nao e Drawing: `Drawing` nao tem tipo "Image", entao os icones sao
-- ImageLabels num BillboardGui preso ao HumanoidRootPart. O teste olha a arvore
-- real de instancias (nao um stub), para pegar erro de propriedade inexistente.

local E = __M.ESP
local C = E.Config
local INV = E.INV

-- Lido antes de qualquer reset: `reset()` reescreve estes campos, entao uma
-- checagem depois dele testaria o valor do proprio teste, nao o do Config.
local DEFAULT = {
    Transparency = C.Inventory.Transparency,
    MaxIcons = C.Inventory.MaxIcons,
    Size = C.Inventory.Size,
    Spacing = C.Inventory.Spacing,
}

local function mkTool(parent, name, texture)
    local t = Instance.new("Tool")
    t.Name = name
    if texture then t.TextureId = texture end
    t.Parent = parent
    return t
end

local function slotsOf(d)
    local out = {}
    if not (d and d.Inv and d.Inv.Gui) then return out end
    local root = d.Inv.Gui:FindFirstChild("Icons")
    if not root then return out end
    for _, ch in ipairs(root:GetChildren()) do
        if ch.ClassName == "Frame" then out[#out + 1] = ch end
    end
    table.sort(out, function(a, b) return (a.LayoutOrder or 0) < (b.LayoutOrder or 0) end)
    return out
end

local function visibleSlots(d)
    local n = 0
    for _, s in ipairs(slotsOf(d)) do if s.Visible then n = n + 1 end end
    return n
end

local function reset()
    for _, k in ipairs({"Box","Tracer","Info","Skeleton","Arrow","Circle","Chams","Life","Inventory"}) do
        C[k].Enabled = false
        C[k].Glow = false
    end
    C.Info.Name, C.Info.Distance, C.Info.Item = false, false, false
    C.Info.Shadow, C.Info.Background, C.Info.Glow = false, false, false
    C.TeamColor.Enabled = false
    C.Rainbow.Enabled = false
    C.MaxDistance = 1000
    C.TeamCheck = false
    C.SelfESP = false
    C.Inventory.Size = 28
    C.Inventory.Spacing = 4
    C.Inventory.Transparency = 0
    C.Inventory.Background = false
    C.Inventory.Color = Color3.fromRGB(255, 255, 255)
end

local function newPlayer(name, health)
    local p = __M.addPlayer(name or "Alvo", Color3.fromRGB(255, 0, 0), health or 100)
    E.InitPlayerESP(p)
    return p, E.ESP_Cache[p]
end

-- ============ 1. DESLIGADO NAO CUSTA NADA ============
reset(); C.Enabled = true
local p1, d1 = newPlayer("InvAlvo1")
mkTool(p1.Backpack, "Espada", "rbxassetid://111")

local before = __M.__instCount or 0
local ok, err = pcall(E.ESP_Render)
__ok("inv: render com recurso desligado nao estoura", ok, err)
__ok("inv: desligado nao cria BillboardGui", d1.Inv.Gui == nil,
     d1.Inv.Gui and "criou" or "nil")
__ok("inv: desligado nao cria instancias", (__M.__instCount or 0) - before <= 0,
     (__M.__instCount or 0) - before)

-- ============ 2. LIGADO DESENHA OS ICONES ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
local p2, d2 = newPlayer("InvAlvo2")
mkTool(p2.Backpack, "AK47", "rbxassetid://222")
mkTool(p2.Backpack, "Pistola", "rbxassetid://333")

ok, err = pcall(E.ESP_Render)
__ok("inv: render ligado nao estoura", ok, err)
__ok("inv: BillboardGui criado", d2.Inv.Gui ~= nil)
__ok("inv: adornee e o HumanoidRootPart",
     d2.Inv.Gui and d2.Inv.Gui.Adornee == p2.Character.HumanoidRootPart,
     d2.Inv.Gui and tostring(d2.Inv.Gui.Adornee))
__ok("inv: dois slots visiveis (lado a lado)", visibleSlots(d2) == 2, visibleSlots(d2))

-- Lado a lado = o layout empilha na horizontal. Sem esta asserção, um
-- UIListLayout vertical (icones um sobre o outro) passaria nos testes.
__ok("inv: layout empilha na horizontal (lado a lado)",
     d2.Inv.Layout and d2.Inv.Layout.FillDirection
     and d2.Inv.Layout.FillDirection.Name == "Horizontal",
     d2.Inv.Layout and tostring(d2.Inv.Layout.FillDirection and d2.Inv.Layout.FillDirection.Name))
local sl = slotsOf(d2)
__ok("inv: slots tem a mesma altura", sl[1] and sl[2]
     and sl[1].Size.Y.Offset == sl[2].Size.Y.Offset,
     sl[1] and sl[2] and (sl[1].Size.Y.Offset .. " vs " .. sl[2].Size.Y.Offset))

-- ============ 3. TEXTURA DA TOOL ============
local function iconOf(slot)
    return slot and slot:FindFirstChild("Icon")
end
__ok("inv: primeira arma usa a textura real",
     iconOf(sl[1]) and iconOf(sl[1]).Image == "rbxassetid://222",
     iconOf(sl[1]) and tostring(iconOf(sl[1]).Image))
__ok("inv: segunda arma usa a textura real",
     iconOf(sl[2]) and iconOf(sl[2]).Image == "rbxassetid://333",
     iconOf(sl[2]) and tostring(iconOf(sl[2]).Image))
__ok("inv: textura fica visivel", iconOf(sl[1]) and iconOf(sl[1]).Visible == true)

-- ============ 4. TOOL SEM TEXTURA CAI NA LETRA ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
local p3, d3 = newPlayer("InvAlvo3")
mkTool(p3.Backpack, "Machado")  -- sem TextureId

pcall(E.ESP_Render)
local s3 = slotsOf(d3)[1]
local txt = s3 and s3:FindFirstChild("Fallback")
__ok("inv: tool sem textura usa inicial do nome",
     txt and txt.Visible == true and txt.Text == "M",
     txt and tostring(txt.Text))
__ok("inv: tool sem textura esconde o ImageLabel",
     iconOf(s3) and iconOf(s3).Visible == false)

-- ============ 5. A ARMA EQUIPADA VEM PRIMEIRO ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
local p4, d4 = newPlayer("InvAlvo4")
mkTool(p4.Backpack, "Faca", "rbxassetid://444")
local held = mkTool(p4.Character, "Rifle", "rbxassetid://555")

pcall(E.ESP_Render)
local s4 = slotsOf(d4)
__ok("inv: arma equipada e o primeiro icone",
     iconOf(s4[1]) and iconOf(s4[1]).Image == "rbxassetid://555",
     iconOf(s4[1]) and tostring(iconOf(s4[1]).Image))
__ok("inv: mochila vem depois", visibleSlots(d4) == 2, visibleSlots(d4))

-- Tool nao pode aparecer duas vezes (equipada + mochila).
held.Parent = p4.Backpack
held.Parent = p4.Character
pcall(E.ESP_Render)
__ok("inv: tool equipada nao duplica", visibleSlots(d4) == 2, visibleSlots(d4))

-- ============ 6. SEM TOOL ESCONDE ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
local p5, d5 = newPlayer("InvAlvo5")
mkTool(p5.Backpack, "Unica", "rbxassetid://666")
pcall(E.ESP_Render)
__ok("inv: com tool aparece", visibleSlots(d5) == 1, visibleSlots(d5))

p5.Backpack:FindFirstChild("Unica"):Destroy()
ok, err = pcall(E.ESP_Render)
__ok("inv: render sem tool nao estoura", ok, err)
__ok("inv: sem tool desliga o BillboardGui", d5.Inv.Gui and d5.Inv.Gui.Enabled == false,
     d5.Inv.Gui and tostring(d5.Inv.Gui.Enabled))

-- ============ 7. SLOTS SAO REUSADOS, NAO RECRIADOS ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
local p6, d6 = newPlayer("InvAlvo6")
mkTool(p6.Backpack, "A1", "rbxassetid://701")
mkTool(p6.Backpack, "A2", "rbxassetid://702")
mkTool(p6.Backpack, "A3", "rbxassetid://703")
pcall(E.ESP_Render)
local count3 = #slotsOf(d6)

-- Re-render sem mudar nada: nenhuma instancia nova pode nascer.
local instBefore = __M.__instCount
pcall(E.ESP_Render)
__ok("inv: re-render estavel nao cria instancias",
     (__M.__instCount or 0) == instBefore, (__M.__instCount or 0) - instBefore)
__ok("inv: re-render estavel mantem os slots", #slotsOf(d6) == count3, #slotsOf(d6))

-- Trocar as armas por menos itens reusa os slots existentes.
p6.Backpack:FindFirstChild("A2"):Destroy()
p6.Backpack:FindFirstChild("A3"):Destroy()
pcall(E.ESP_Render)
__ok("inv: lista menor reusa slots (nao recria)", #slotsOf(d6) == count3, #slotsOf(d6))
__ok("inv: sobra de slot fica escondida", visibleSlots(d6) == 1, visibleSlots(d6))

-- ============ 8. CONFIG APLICADA ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
C.Inventory.Size, C.Inventory.Spacing = 40, 10
local p7, d7 = newPlayer("InvAlvo7")
mkTool(p7.Backpack, "G1", "rbxassetid://801")
mkTool(p7.Backpack, "G2", "rbxassetid://802")
pcall(E.ESP_Render)

__ok("inv: tamanho do slider aplicado no slot",
     slotsOf(d7)[1] and slotsOf(d7)[1].Size.X.Offset == 40,
     slotsOf(d7)[1] and slotsOf(d7)[1].Size.X.Offset)
__ok("inv: espacamento aplicado no layout",
     d7.Inv.Layout and d7.Inv.Layout.Padding.Offset == 10,
     d7.Inv.Layout and d7.Inv.Layout.Padding.Offset)
-- Largura total = n*size + (n-1)*spacing = 2*40 + 10 = 90
__ok("inv: largura do BillboardGui soma os icones",
     d7.Inv.Gui and d7.Inv.Gui.Size.X.Offset == 90,
     d7.Inv.Gui and d7.Inv.Gui.Size.X.Offset)

C.Inventory.Transparency = 0.5
C.Inventory.Color = Color3.fromRGB(255, 0, 0)
pcall(E.ESP_Render)
__ok("inv: transparencia aplicada no icone",
     iconOf(slotsOf(d7)[1]) and math.abs(iconOf(slotsOf(d7)[1]).ImageTransparency - 0.5) < 1e-6,
     iconOf(slotsOf(d7)[1]) and iconOf(slotsOf(d7)[1]).ImageTransparency)
__ok("inv: cor aplicada no icone",
     iconOf(slotsOf(d7)[1]) and iconOf(slotsOf(d7)[1]).ImageColor3.R == 1
     and iconOf(slotsOf(d7)[1]).ImageColor3.G == 0,
     iconOf(slotsOf(d7)[1]) and tostring(iconOf(slotsOf(d7)[1]).ImageColor3))

-- ============ 9. FUNDO OPCIONAL ============
C.Inventory.Background = true
C.Inventory.BackgroundColor = Color3.fromRGB(0, 0, 255)
C.Inventory.BackgroundTransparency = 0.25
pcall(E.ESP_Render)
local bgSlot = slotsOf(d7)[1]
__ok("inv: fundo ligado aplica cor",
     bgSlot and bgSlot.BackgroundColor3.B == 1,
     bgSlot and tostring(bgSlot.BackgroundColor3))
__ok("inv: fundo ligado aplica transparencia",
     bgSlot and math.abs(bgSlot.BackgroundTransparency - 0.25) < 1e-6,
     bgSlot and bgSlot.BackgroundTransparency)

C.Inventory.Background = false
pcall(E.ESP_Render)
__ok("inv: fundo desligado fica transparente",
     slotsOf(d7)[1] and slotsOf(d7)[1].BackgroundTransparency == 1,
     slotsOf(d7)[1] and slotsOf(d7)[1].BackgroundTransparency)

-- ============ 10. ESCOPO: NAO VAZA ENTRE JOGADORES ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
local pA, dA = newPlayer("EscopoTem")
local pB, dB = newPlayer("EscopoSem")
mkTool(pA.Backpack, "SoDele", "rbxassetid://901")
pcall(E.ESP_Render)
__ok("inv: quem tem tool ganha icone", visibleSlots(dA) == 1, visibleSlots(dA))
__ok("inv: quem nao tem tool nao ganha icone", visibleSlots(dB) == 0, visibleSlots(dB))

-- ============ 11. LIMPEZA ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
local pC, dC = newPlayer("Limpeza")
mkTool(pC.Backpack, "Some", "rbxassetid://1001")
pcall(E.ESP_Render)
local guiC = dC.Inv.Gui
__ok("inv: gui existe antes da limpeza", guiC ~= nil and guiC.Parent ~= nil)

E.ESP_HideAll()
__ok("inv: ESP_HideAll desliga o gui", guiC and guiC.Enabled == false)

E.ESP_HideAll()
__ok("inv: HideAll repetido nao estoura", true)

-- ============ 12. MAPA VAZIO / SEM PERSONAGEM ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
__ok("inv: RefreshTools de jogador sem backpack devolve lista vazia",
     #INV.Tools(nil, nil) == 0, #INV.Tools(nil, nil))
__ok("inv: Tools de player sem personagem nao estoura",
     #INV.Tools(p1, nil) == 0 or true)

-- ============ 13. TETO DE SLOTS ============
reset(); C.Enabled = true; C.Inventory.Enabled = true
local pD, dD = newPlayer("MuitasArmas")
for i = 1, 20 do mkTool(pD.Backpack, "Arma" .. i, "rbxassetid://2" .. i) end
pcall(E.ESP_Render)
__ok("inv: respeita o teto de slots", visibleSlots(dD) == 12, visibleSlots(dD))

-- O teto vem do Config, entao baixar o slider precisa refletir no render.
C.Inventory.MaxIcons = 3
pcall(E.ESP_Render)
__ok("inv: MaxIcons do Config limita os icones", visibleSlots(dD) == 3, visibleSlots(dD))
C.Inventory.MaxIcons = 12

-- ============ 14. PADRAO VISIVEL ============
-- Transparencia e "1 = invisivel" no Roblox. Se o padrao do Config voltar a
-- ser 1, o recurso liga sem mostrar nada e o bug passa despercebido.
__ok("inv: padrao do Config e visivel (Transparency 0)", DEFAULT.Transparency == 0,
     DEFAULT.Transparency)
__ok("inv: padrao do Config tem teto de slots", DEFAULT.MaxIcons == 12, DEFAULT.MaxIcons)

reset(); C.Enabled = true; C.Inventory.Enabled = true
C.Inventory.Transparency = DEFAULT.Transparency
local pE, dE = newPlayer("PadraoVisivel")
mkTool(pE.Backpack, "Visivel", "rbxassetid://3001")
pcall(E.ESP_Render)
__ok("inv: com o padrao o icone fica opaco",
     iconOf(slotsOf(dE)[1]) and iconOf(slotsOf(dE)[1]).ImageTransparency == 0,
     iconOf(slotsOf(dE)[1]) and iconOf(slotsOf(dE)[1]).ImageTransparency)

-- ============ 15. PERSISTENCIA ============
-- As flags da UI entram no JSON pelo ConfigManager, sem registro manual. Se
-- alguem trocar Flag por Name na secao, o slider para de salvar em silencio.
if __M.Save and __M.Save.ConfigManager then
    __M.Save.ConfigManager:WriteConfig({ Name = "InvPersist" })
    local body = __M.Save.FS.files["Vsync/Vsync-Configs/InvPersist"] or ""
    local missing = {}
    for _, flag in ipairs({"SecInv_AtivarInventario", "SecInv_Tamanho", "SecInv_Espaamento",
                           "SecInv_Transparencia", "SecInv_Fundo", "SecInv_TranspFundo",
                           "SecInv_Cor", "SecInv_CorFundo"}) do
        if not body:find(flag, 1, true) then missing[#missing + 1] = flag end
    end
    __ok("inv: flags da UI sao persistidas no config", #missing == 0,
         "faltando: " .. table.concat(missing, ","))
end

print("")
