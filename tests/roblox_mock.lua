-- Mock mínimo de Roblox para exercitar o bloco ESP do Script/A.
-- Só o que o ESP toca: services, Instance, Drawing, Vector2/3, Color3, Enum,
-- RunService (conexões capturadas), CoreGui.

local M = {}
__M = M

-- ===== vetores =====
local Vector2 = {}
function Vector2.new(x, y)
    return setmetatable({ X = x or 0, Y = y or 0 }, Vector2)
end
-- `Vector2.__index = Vector2` faria `Magnitude` cair em rawget e voltar nil,
-- e o codigo que mede distancia em tela (FOV) estoura em "compare number < nil".
function Vector2.__index(a, k)
    if k == "Magnitude" then return math.sqrt(a.X ^ 2 + a.Y ^ 2) end
    if k == "Unit" then
        local m = math.sqrt(a.X ^ 2 + a.Y ^ 2)
        if m == 0 then return Vector2.new(0, 0) end
        return Vector2.new(a.X / m, a.Y / m)
    end
    return rawget(Vector2, k)
end
Vector2.__add = function(a, b) return Vector2.new(a.X + b.X, a.Y + b.Y) end
Vector2.__sub = function(a, b) return Vector2.new(a.X - b.X, a.Y - b.Y) end
Vector2.__eq = function(a, b) return a.X == b.X and a.Y == b.Y end
Vector2.__mul = function(a, b)
    if type(a) == "number" then return Vector2.new(a * b.X, a * b.Y) end
    if type(b) == "number" then return Vector2.new(a.X * b, a.Y * b) end
    return Vector2.new(a.X * b.X, a.Y * b.Y)
end
Vector2.__div = function(a, b) return Vector2.new(a.X / b, a.Y / b) end
Vector2.__unm = function(a) return Vector2.new(-a.X, -a.Y) end
Vector2.__tostring = function(a) return string.format("(%.1f, %.1f)", a.X, a.Y) end

local Vector3 = {}
Vector3.__index = Vector3
function Vector3.new(x, y, z)
    return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, Vector3)
end
Vector3.__add = function(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
Vector3.__sub = function(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
Vector3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
Vector3.__mul = function(a, b)
    if type(a) == "number" then return Vector3.new(a * b.X, a * b.Y, a * b.Z) end
    if type(b) == "number" then return Vector3.new(a.X * b, a.Y * b, a.Z * b) end
    return Vector3.new(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
Vector3.__div = function(a, b) return Vector3.new(a.X / b, a.Y / b, a.Z / b) end
Vector3.__unm = function(a) return Vector3.new(-a.X, -a.Y, -a.Z) end
Vector3.__tostring = function(a) return string.format("(%.1f, %.1f, %.1f)", a.X, a.Y, a.Z) end
function Vector3.__index(a, k)
    if k == "Magnitude" then return math.sqrt(a.X ^ 2 + a.Y ^ 2 + a.Z ^ 2) end
    if k == "Unit" then
        local m = math.sqrt(a.X ^ 2 + a.Y ^ 2 + a.Z ^ 2)
        if m == 0 then return Vector3.new(0, 0, 0) end
        return Vector3.new(a.X / m, a.Y / m, a.Z / m)
    end
    return rawget(Vector3, k)
end
function Vector3:Dot(other) return self.X * other.X + self.Y * other.Y + self.Z * other.Z end

-- ===== Color3 =====
local Color3 = {}
Color3.__index = Color3
local function c3(r, g, b)
    return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, Color3)
end
Color3.fromRGB = function(r, g, b) return c3(r / 255, g / 255, b / 255) end
Color3.new = function(r, g, b) return c3(r, g, b) end
Color3.fromHSV = function(h, s, v)
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    i = i % 6
    if i == 0 then return c3(v, t, p) elseif i == 1 then return c3(q, v, p)
    elseif i == 2 then return c3(p, v, t) elseif i == 3 then return c3(p, q, v)
    elseif i == 4 then return c3(t, p, v) else return c3(v, p, q) end
end
Color3.toHSV = function(c)
    local mx = math.max(c.R, c.G, c.B)
    local mn = math.min(c.R, c.G, c.B)
    local d = mx - mn
    local h = 0
    if d > 0 then
        if mx == c.R then h = ((c.G - c.B) / d) % 6
        elseif mx == c.G then h = (c.B - c.R) / d + 2
        else h = (c.R - c.G) / d + 4 end
        h = h / 6
    end
    local s = mx == 0 and 0 or d / mx
    return h, s, mx
end
function Color3:ToHSV() return Color3.toHSV(self) end
function Color3:ToRGB() return self.R * 255, self.G * 255, self.B * 255 end
function Color3:ToHex() return string.format("%02X%02X%02X", math.floor(self.R * 255 + 0.5), math.floor(self.G * 255 + 0.5), math.floor(self.B * 255 + 0.5)) end
function Color3:Lerp(o, a)
    return c3(self.R + (o.R - self.R) * a, self.G + (o.G - self.G) * a, self.B + (o.B - self.B) * a)
end
Color3.__eq = function(a, b)
    return math.abs(a.R - b.R) < 1e-6 and math.abs(a.G - b.G) < 1e-6 and math.abs(a.B - b.B) < 1e-6
end
Color3.__tostring = function(a) return string.format("(%.2f,%.2f,%.2f)", a.R, a.G, a.B) end


-- ===== UDim / UDim2 / TweenInfo =====
local UDim = {}
UDim.new = function(sc, off) return { Scale = sc or 0, Offset = off or 0 } end
local UDim2 = {}
UDim2.new = function(xs, xo, ys, yo) return { X = UDim.new(xs, xo), Y = UDim.new(ys, yo) } end
UDim2.fromScale = function(x, y) return { X = UDim.new(x or 0, 0), Y = UDim.new(y or 0, 0) } end
UDim2.fromOffset = function(x, y) return { X = UDim.new(0, x or 0), Y = UDim.new(0, y or 0) } end
TweenInfo = { new = function(...) return { ... } end }
NumberSequenceKeypoint = { new = function(t, v) return { Time = t, Value = v } end }
NumberSequence = { new = function(a, b)
    if type(a) == "table" then return { keypoints = a } end
    return { keypoints = { { Time = 0, Value = a or 0 }, { Time = 1, Value = b or 0 } } }
end }
ColorSequenceKeypoint = { new = function(t, c) return { Time = t, Value = c } end }
ColorSequence = { new = function(a, b) return { a = a, b = b } end }
Rect = { new = function(...) return { ... } end }

-- ===== Enum =====
-- Enums listados aqui sao ESTRITOS: chave inexistente vale nil, como no Roblox.
-- E o que pega o bug de `Enum.HighlightDepthMode["Always"]` (so existe
-- AlwaysOnTop/Occluded). Os demais ficam permissivos, mas registram a chave em
-- M.__enumKeys para auditoria.
local ENUM_ITEMS = {
    HighlightDepthMode = { "AlwaysOnTop", "Occluded" },
    -- GetState() do Humanoid: o painel de keystrokes acende o SPACE pelo
    -- estado (no celular nao ha tecla). Estrito como no Roblox, para um nome
    -- errado virar nil e o bug aparecer em vez de passar calado.
    HumanoidStateType = { "Running", "Jumping", "Freefall", "Landed",
                          "Seated", "Climbing", "Swimming", "Dead" },
}
M.__enumKeys = {}
local Enum = setmetatable({}, { __index = function(t, k)
    local items = ENUM_ITEMS[k]
    if items then
        local e = {}
        for idx, name in ipairs(items) do
            e[name] = { Name = name, Value = idx, EnumType = k }
        end
        rawset(t, k, e)
        return e
    end
    -- No Roblox cada membro de Enum e um singleton: duas leituras de
    -- Enum.UserInputType.MouseButton1 devolvem a MESMA tabela. Criar uma nova
    -- a cada acesso quebra qualquer comparacao por igualdade, que e como o
    -- codigo real identifica o tipo de input.
    local cache = {}
    local e = setmetatable({}, { __index = function(_, kk)
        M.__enumKeys[k .. "." .. tostring(kk)] = true
        local item = cache[kk]
        if not item then
            item = { Name = kk, Value = 0, EnumType = k }
            cache[kk] = item
        end
        return item
    end })
    rawset(t, k, e)
    return e
end })

-- ===== Instance =====
local Instance = {}

-- ===== sinais =====
-- Eventos (Activated, MouseButton1Click, ...) viram sinais que registram os
-- callbacks, para o harness poder disparar o clique do seletor de modo.
M.__signals = {}
local SIGNAL_NAMES = {
    Activated = true, MouseButton1Click = true, MouseButton1Down = true,
    MouseButton1Up = true, InputBegan = true, InputEnded = true,
    Changed = true, CharacterAdded = true, Died = true, Loaded = true,
    Heartbeat = true, RenderStepped = true, Stepped = true, FocusLost = true,
    MouseEnter = true, MouseLeave = true, InputChanged = true, TouchTap = true,
    ChildAdded = true, ChildRemoved = true, DescendantAdded = true, AncestryChanged = true,
    Destroying = true, SelectionChanged = true, StateChanged = true, Equipped = true,
}
local function mkSignal(owner, name)
    local key = tostring(owner) .. ":" .. name
    local rec = M.__signals[key]
    if not rec then
        rec = { owner = owner, name = name, fns = {} }
        M.__signals[key] = rec
    end
    return {
        Connect = function(_, fn) table.insert(rec.fns, fn) return { Disconnect = function() end } end,
        Wait = function() return nil end,
        Once = function(_, fn) table.insert(rec.fns, fn) return { Disconnect = function() end } end,
    }
end
-- No Roblox, disparar InputBegan/InputEnded e o mesmo evento que faz
-- IsKeyDown responder true/false. Manter os dois dessincronizados no mock
-- faz o codigo de poll "soltar" uma tecla que acabou de ser pressionada e o
-- teste acusa um bug que nao existe.
local function syncInputState(name, input)
    if type(input) ~= "table" then return end
    -- No Roblox, todo InputObject carrega KeyCode, mesmo em eventos de mouse
    -- (Unknown). A lib le Input.KeyCode.Name sem checar, entao sem isso o
    -- handler dela estoura em todo clique.
    if input.KeyCode == nil then
        input.KeyCode = Enum.KeyCode.Unknown
    end
    local isBegan = (name == "InputBegan")
    local isEnded = (name == "InputEnded")
    if not (isBegan or isEnded) then return end

    local t = input.UserInputType
    if t == Enum.UserInputType.Keyboard and input.KeyCode then
        M.__keysDown[input.KeyCode.Name] = isBegan or nil
    elseif t == Enum.UserInputType.MouseButton1 then
        M.__mouseDown[1] = isBegan or nil
    elseif t == Enum.UserInputType.MouseButton2 then
        M.__mouseDown[2] = isBegan or nil
    end
end

M.__fire = function(owner, name, ...)
    local key = tostring(owner) .. ":" .. name
    local rec = M.__signals[key]
    syncInputState(name, ...)
    if not rec then return 0 end
    for _, fn in ipairs(rec.fns) do
        local ok, err = pcall(fn, ...)
        if not ok then print("ERRO handler " .. name .. ": " .. tostring(err)) end
    end
    return #rec.fns
end

local instMeta = {}
instMeta.__index = function(self, k)
    if k == "Event" then
        -- BindableEvent.Event: Wait/Fire usados pelas notificacoes da lib.
        local ev = rawget(self, "__evt")
        if not ev then
            ev = {
                fns = {},
                Connect = function(_, fn) table.insert(ev.fns, fn) return { Disconnect = function() end } end,
                Wait = function() return nil end,
                Once = function(_, fn) table.insert(ev.fns, fn) return { Disconnect = function() end } end,
            }
            rawset(self, "__evt", ev)
        end
        return ev
    end
    local raw = rawget(self, "_props")[k]
    if raw ~= nil then return raw end
    -- Propriedades de leitura que a lib consulta sem nunca setar.
    if k == "AbsoluteContentSize" or k == "AbsoluteSize" then return Vector2.new(0, 0) end
    if k == "AbsolutePosition" then return Vector2.new(0, 0) end
    local ch = rawget(self, "_children")
    for _, c in ipairs(ch) do if c.Name == k then return c end end
    if SIGNAL_NAMES[k] then return mkSignal(self, k) end
    return instMeta.methods[k]
end
instMeta.__newindex = function(self, k, v)
    if k == "Parent" then
        local old = rawget(self, "_props").Parent
        if old then
            local oc = rawget(old, "_children")
            for i, c in ipairs(oc) do if c == self then table.remove(oc, i) break end end
        end
        rawget(self, "_props").Parent = v
        if v then table.insert(rawget(v, "_children"), self) end
        return
    end
    -- Roblox recusa nil em propriedade: "Unable to assign property X".
    -- Sem isso, `h.DepthMode = nil` passaria calado e o bug nao apareceria.
    if v == nil then
        error(string.format("Unable to assign property %s. EnumItem expected, got nil", tostring(k)), 2)
    end
    rawget(self, "_props")[k] = v
end
instMeta.methods = {}

-- No Roblox toda Instance tem __namecall na metatable, e e isso que
-- hookmetamethod(game, "__namecall", ...) substitui (devolvendo o antigo).
-- Sem um valor inicial o script le `old == nil` e conclui que a instalacao
-- falhou, entao o Silent Aim nunca hookava nada no mock.
instMeta.__baseNamecall = function(self, ...)
    local method = M.__ncStack[#M.__ncStack]
    return M.__dispatchNamecall(self, method, ...)
end
instMeta.__namecall = instMeta.__baseNamecall
local methods = instMeta.methods

-- Sound: o painel de keystrokes toca um som por tecla. Sem Play/Stop no mock
-- o pcall engoliria a chamada e o teste passaria sem nunca exercitar o som.
M.__soundsPlayed = {}
function methods:Play()
    M.__soundsPlayed[#M.__soundsPlayed + 1] = self
    -- PlayCount e o que distingue "tocou" de "foi criado e nunca tocou"; sem
    -- ele o teste do jingle passaria mesmo se o som nunca saisse.
    rawset(self, "PlayCount", (rawget(self, "PlayCount") or 0) + 1)
end
function methods:Stop() end

-- Hierarquia de classes do Roblox (subconjunto que o script consulta).
-- `IsA` compara com a classe exata no mock, mas no Roblox e uma checagem de
-- ancestralidade: `Head:IsA("BasePart")` e true mesmo com ClassName "Part".
-- Sem isso, todo caminho que filtra por BasePart (a busca "Nearest" do Silent
-- Aim, que e o default) era descartado no teste.
local CLASS_PARENTS = {
    Part = { "BasePart", "PVInstance", "Instance" },
    MeshPart = { "BasePart", "PVInstance", "Instance" },
    Humanoid = { "Instance" },
    Model = { "PVInstance", "Instance" },
    Camera = { "Instance" },
    Tool = { "BackpackItem", "Instance" },
    Backpack = { "Instance" },
    Folder = { "Instance" },
    Player = { "Instance" },
    Workspace = { "Instance" },
    Sound = { "Instance" },
    Mouse = { "Instance" },
}
local function classIsA(className, cls)
    if className == cls then return true end
    for _, parent in ipairs(CLASS_PARENTS[className] or {}) do
        if parent == cls then return true end
    end
    return false
end
M.__classIsA = classIsA

function methods:FindFirstChild(name)
    for _, c in ipairs(rawget(self, "_children")) do if c.Name == name then return c end end
end
function methods:FindFirstChildOfClass(cls)
    for _, c in ipairs(rawget(self, "_children")) do if c.ClassName == cls then return c end end
end
function methods:FindFirstChildWhichIsA(cls)
    for _, c in ipairs(rawget(self, "_children")) do
        if classIsA(c.ClassName, cls) then return c end
    end
end
function methods:GetChildren() return rawget(self, "_children") end
function methods:GetDescendants()
    local out = {}
    for _, c in ipairs(rawget(self, "_children")) do
        table.insert(out, c)
        for _, d in ipairs(c:GetDescendants()) do table.insert(out, d) end
    end
    return out
end
function methods:IsA(cls) return self.ClassName == cls end
function methods:Destroy()
    self.Parent = nil
    rawget(self, "_props")._destroyed = true
end
function methods:Remove() self:Destroy() end
function methods:IsDescendantOf(root)
    local p = self.Parent
    while p do
        if p == root then return true end
        p = p.Parent
    end
    return self == root
end
function methods:GetBoundingBox()
    local cf = rawget(self, "_props").CFrame
    local size = rawget(self, "_props").Size
    return cf, size
end
function methods:GetPivot() return rawget(self, "_props").CFrame end
-- Player:GetMouse() existe no Roblox; a lib chama no LocalPlayer.
function methods:GetMouse() return M.mouse end
function methods:GetTextSize(txt) return Vector2.new(#tostring(txt or "") * 7, 14) end
function methods:GetTextSize_() end
-- Remote/Eventos: a lib usa Fire/FireServer/FireClient em notificacoes.
-- Tool:Activate dispara o tiro. Contamos as chamadas para o teste de
-- "atirar rapido" provar que a arma realmente e acionada em repeticao.
M.__activations = {}
function methods:Activate()
    M.__activations[#M.__activations + 1] = self
end
function methods:Fire() end
function methods:FireServer() end
function methods:FireClient() end
function methods:InvokeServer() return nil end
-- Amizade no Roblox e uma chamada web. O mock responde a partir de
-- M.__friends (UserId -> true), para o filtro "Ignorar Amigos" ter o que
-- exercitar sem rede. UserId fixo por Player para o teste poder marcar alguem.
M.__friends = {}
function methods:IsFriendsWith(userId)
    return M.__friends[userId] == true
end
-- Filhos moram em _children; buscar em _props devolvia nil e o render
-- tratava o personagem como morto. Recursivo como o Roblox.
local function findChild(self, name, recursive)
    for _, c in ipairs(rawget(self, "_children")) do
        if c.Name == name then return c end
    end
    if recursive then
        for _, c in ipairs(rawget(self, "_children")) do
            local f = findChild(c, name, true)
            if f then return f end
        end
    end
end
function methods:FindFirstChild(name, recursive) return findChild(self, name, recursive) end
function methods:WaitForChild(name) return findChild(self, name, false) end
function methods:FindFirstChildOfClass(cls)
    for _, c in ipairs(rawget(self, "_children")) do
        if c.ClassName == cls then return c end
    end
end
function methods:FindFirstAncestor() return nil end
function methods:IsA(cls) return classIsA(rawget(self, "ClassName"), cls) end
function methods:GetChildren() return rawget(self, "_children") end
function methods:GetDescendants() return rawget(self, "_children") end
function methods:Destroy() self.Parent = nil end
function methods:ClearAllChildren() rawset(self, "_children", {}) end
function methods:GetAttribute(k) return rawget(self, "_attrs")[k] end
function methods:SetAttribute(k, v) rawget(self, "_attrs")[k] = v end
function methods:GetAttributes() return rawget(self, "_attrs") end
-- Registrar de verdade: um Connect que descarta o handler faz o teste passar
-- sem exercitar nada (foi assim que o arrasto do HUD passou sem funcionar).
-- O nome do sinal inclui a propriedade para o teste disparar so o que quer.
function methods:GetPropertyChangedSignal(prop)
    local self_ = self
    return {
        Connect = function(_, fn)
            local key = tostring(self_) .. ":" .. tostring(prop)
            local rec = M.__signals[key]
            if not rec then rec = { owner = self_, name = prop, fns = {} } M.__signals[key] = rec end
            table.insert(rec.fns, fn)
            return { Disconnect = function() end }
        end,
    }
end

function Instance.new(cls, parent)
    M.__instCount = (M.__instCount or 0) + 1
    local o = setmetatable({
        ClassName = cls,
        _props = { ZIndex = 1, Transparency = 0, Visible = true },
        _children = {},
        _attrs = {},
    }, instMeta)
    o._props.Name = cls
    if parent ~= nil then o.Parent = parent end
    if cls == "Highlight" then
        o._props.Enabled = true
        -- No Roblox o DepthMode nasce AlwaysOnTop. E por isso que atribuir
        -- nil nele (enum inexistente) estoura em vez de passar calado.
        o._props.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    elseif cls == "BillboardGui" then
        -- Adornee nulo = o BillboardGui nao aparece. Nasce Enabled, como no
        -- Roblox; o codigo desliga explicitamente quando nao ha o que mostrar.
        o._props.Enabled = true
        o._props.Adornee = nil
    elseif cls == "ScreenGui" then
        o._props.Enabled = true
    end
    return o
end

-- ===== CFrame =====
local CFrame = {}
CFrame.__index = CFrame
function CFrame.new(x, y, z)
    if type(x) == "table" then
        return setmetatable({ Position = x }, CFrame)
    end
    return setmetatable({ Position = Vector3.new(x or 0, y or 0, z or 0) }, CFrame)
end
CFrame.__mul = function(a, b)
    return CFrame.new(a.Position + b.Position)
end
-- Direcoes derivadas da rotacao. O mock guarda so Position (sem matriz), entao
-- a rotacao e a identidade: frente = -Z, direita = +X, como no Roblox padrao.
-- O painel mobile usa LookVector para converter MoveDirection em W/A/S/D.
function CFrame.__index(a, k)
    if k == "LookVector" then return Vector3.new(0, 0, -1) end
    if k == "RightVector" then return Vector3.new(1, 0, 0) end
    if k == "UpVector" then return Vector3.new(0, 1, 0) end
    return rawget(CFrame, k)
end

-- ===== Drawing =====
-- Registra cada Drawing criado em M.drawings para o teste inspecionar.
M.drawings = {}
local Drawing = {}
function Drawing.new(kind)
    local d = setmetatable({
        __kind = kind, Visible = false, Transparency = 1, Color = Color3.fromRGB(255, 255, 255),
        Thickness = 1, Filled = false, From = Vector2.new(0, 0), To = Vector2.new(0, 0),
        Position = Vector2.new(0, 0), Size = Vector2.new(0, 0), Text = "", Center = false,
        Outline = false, PointA = Vector2.new(0, 0), PointB = Vector2.new(0, 0),
        PointC = Vector2.new(0, 0), PointD = Vector2.new(0, 0),
    }, { __index = Drawing, __newindex = function(t, k, v) rawset(t, k, v) end })
    table.insert(M.drawings, d)
    return d
end
function Drawing:Remove() self.Visible = false; self.__removed = true end

-- ===== services =====
local services = {}
local function mkService(name)
    local s = Instance.new(name)
    s.Name = name
    services[name] = s
    return s
end

local Players = mkService("Players")
local RunService = mkService("RunService")
local UserInputService = mkService("UserInputService")
local CoreGui = mkService("CoreGui")
local HttpService = mkService("HttpService")

-- JSON minimo mas real (encode/decode simetricos) para exercitar o ciclo de
-- config: numeros, strings, booleanos, arrays e objetos aninhados.
local function jsonEncode(v)
    local t = type(v)
    if t == "nil" then return "null"
    elseif t == "boolean" then return tostring(v)
    elseif t == "number" then return tostring(v)
    elseif t == "string" then
        return '"' .. v:gsub('[%c"\\]', function(c)
            if c == '"' then return '\\"' elseif c == "\\" then return "\\\\"
            elseif c == "\n" then return "\\n" elseif c == "\t" then return "\\t"
            else return string.format("\\u%04x", c:byte()) end
        end) .. '"'
    elseif t == "table" then
        local isArray = #v > 0
        if isArray then
            local parts = {}
            for i = 1, #v do parts[i] = jsonEncode(v[i]) end
            return "[" .. table.concat(parts, ",") .. "]"
        end
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys)
        local parts = {}
        for _, k in ipairs(keys) do
            parts[#parts + 1] = jsonEncode(tostring(k)) .. ":" .. jsonEncode(v[k])
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    error("jsonEncode: tipo nao suportado " .. t)
end

local function jsonDecode(str)
    local pos = 1
    local function skip()
        while pos <= #str and str:sub(pos, pos):match("[%s]") do pos = pos + 1 end
    end
    local parseValue
    local function parseString()
        pos = pos + 1
        local out = {}
        while true do
            local c = str:sub(pos, pos)
            if c == "" then error("jsonDecode: string sem fim") end
            if c == '"' then pos = pos + 1; break end
            if c == "\\" then
                local n = str:sub(pos + 1, pos + 1)
                if n == "n" then out[#out+1] = "\n"; pos = pos + 2
                elseif n == "t" then out[#out+1] = "\t"; pos = pos + 2
                elseif n == "u" then
                    out[#out+1] = string.char(tonumber(str:sub(pos+2, pos+5), 16) % 256)
                    pos = pos + 6
                else out[#out+1] = n; pos = pos + 2 end
            else out[#out+1] = c; pos = pos + 1 end
        end
        return table.concat(out)
    end
    parseValue = function()
        skip()
        local c = str:sub(pos, pos)
        if c == "{" then
            pos = pos + 1
            local obj = {}
            skip()
            if str:sub(pos, pos) == "}" then pos = pos + 1; return obj end
            while true do
                skip()
                local k = parseString()
                skip()
                pos = pos + 1 -- ':'
                obj[k] = parseValue()
                skip()
                local sep = str:sub(pos, pos); pos = pos + 1
                if sep == "}" then return obj end
            end
        elseif c == "[" then
            pos = pos + 1
            local arr = {}
            skip()
            if str:sub(pos, pos) == "]" then pos = pos + 1; return arr end
            while true do
                arr[#arr + 1] = parseValue()
                skip()
                local sep = str:sub(pos, pos); pos = pos + 1
                if sep == "]" then return arr end
            end
        elseif c == '"' then
            return parseString()
        elseif str:sub(pos, pos + 3) == "true" then pos = pos + 4; return true
        elseif str:sub(pos, pos + 4) == "false" then pos = pos + 5; return false
        elseif str:sub(pos, pos + 3) == "null" then pos = pos + 4; return nil
        else
            local num = str:match("^-?%d+%.?%d*[eE]?[-+]?%d*", pos)
            if not num or num == "" then error("jsonDecode: valor invalido em " .. pos) end
            pos = pos + #num
            return tonumber(num)
        end
    end
    local v = parseValue()
    return v
end

HttpService.JSONEncode = function(_, v) return jsonEncode(v) end
HttpService.JSONDecode = function(_, v) return jsonDecode(v) end
local TweenService = mkService("TweenService")
-- Create aplica o alvo na hora: o harness nao tem tempo real.
TweenService.Create = function(_, obj, info, goal)
    return { Play = function()
        for k, v in pairs(goal) do pcall(function() obj[k] = v end) end
    end, Cancel = function() end }
end

-- metodos de servico que a lib chama
RunService.IsStudio = function() return false end
RunService.IsClient = function() return true end
RunService.IsServer = function() return false end
RunService.IsRunning = function() return true end
RunService.Heartbeat = {
    Connect = function(_, fn)
        table.insert(M.connections, { name = "Heartbeat", fn = fn })
        return { Disconnect = function() end, Connected = true }
    end,
}
RunService.Stepped = {
    Connect = function(_, fn)
        table.insert(M.connections, { name = "Stepped", fn = fn })
        return { Disconnect = function() end, Connected = true }
    end,
}

-- conexões: guarda o callback para o teste chamar manualmente
M.connections = {}
-- Dispara as conexoes de um loop do RunService. Sem isso um teste de FPS nao
-- tem como avancar o tempo: RenderStepped nao passa por __drain.
-- Troca uma propriedade e dispara o GetPropertyChangedSignal dela.
-- Explicito (e nao no __newindex) porque disparar em TODA escrita re-entra na
-- construcao da UI: a lib escreve Size/Position/Text enquanto cria os paineis e
-- o handler roda no meio do set, derrubando 15 assercoes de outros drivers.
-- Um teste que precisa do sinal (ex.: CurrentCamera recriada no respawn) chama
-- isto em vez de atribuir direto.
M.__setProperty = function(inst, prop, value)
    rawget(inst, "_props")[prop] = value
    local rec = M.__signals[tostring(inst) .. ":" .. tostring(prop)]
    if rec then
        for _, fn in ipairs(rec.fns) do fn() end
    end
end

M.__step = function(name, dt)
    for _, c in ipairs(M.connections) do
        if c.name == name then
            local ok, err = pcall(c.fn, dt)
            if not ok then print("ERRO " .. name .. ": " .. tostring(err)) end
        end
    end
end
RunService.RenderStepped = {
    Connect = function(_, fn)
        table.insert(M.connections, { name = "RenderStepped", fn = fn })
        return { Disconnect = function() end, Connected = true }
    end,
}

-- camera
local camera = Instance.new("Camera")
camera.Name = "Camera"
camera.ViewportSize = Vector2.new(1920, 1080)
camera.CFrame = CFrame.new(0, 0, 0)
-- projeta: mundo -> viewport. Simples: identidade com Z como profundidade.
camera.WorldToViewportPoint = function(_, wp)
    return Vector3.new(wp.X + 960, 540 - wp.Y, wp.Z + 10), true
end
camera.ViewportPointToRay = function(_, x, y)
    return { Origin = Vector3.new(x, y, 0), Direction = Vector3.new(0, 0, -1), Unit = { Origin = Vector3.new(x,y,0), Direction = Vector3.new(0,0,-1) } }
end
camera.ScreenPointToRay = camera.ViewportPointToRay
camera.GetPartsObscuringTarget = function() return {} end

local PlayersSvc = services["Players"]

local workspace = Instance.new("Workspace")
workspace.Name = "Workspace"
workspace.CurrentCamera = camera

-- Raycast de verdade: devolve um resultado deterministico e registra cada
-- chamada, para o teste do Silent Aim provar que a DIRECAO enviada mudou.
-- Errar devolve nil, como no Roblox -- devolver uma tabela sempre fazia o wall
-- check (`not res`) falhar em toda parede inexistente e o alvo nunca era aceito.
--
-- A chamada passa pelo __namecall hook quando um esta instalado, mesmo quando
-- quem chama e o proprio script (o wall check). E o que acontece num executor:
-- hookmetamethod tira o metodo de TODAS as instancias, sem distinguir o autor.
-- Ignorar isso no mock escondia a auto-intercepcao do Silent Aim.
M.__raycasts = {}
M.__raycastHits = {}
local function rawRaycast(origin, direction)
    local hit = M.__raycastHits[#M.__raycasts]
    if not hit then return nil end
    return { Instance = hit.Instance or nil, Position = origin + direction,
             Distance = 1, Normal = Vector3.new(0, 1, 0) }
end
M.__rawRaycast = rawRaycast
workspace.Raycast = function(_, origin, direction, params)
    if M.__namecallHook and not M.__inNamecall then
        return M.namecall(workspace, "Raycast", origin, direction, params)
    end
    M.__raycasts[#M.__raycasts + 1] = { origin = origin, direction = direction, params = params }
    return rawRaycast(origin, direction)
end

local game = Instance.new("Game")
game.Name = "Game"
game.Workspace = workspace
game.GetService = function(_, n)
    if n == "Workspace" then return workspace end
    if services[n] then return services[n] end
    return mkService(n)
end
workspace.Parent = game
for _, sv in pairs(services) do sv.Parent = game end
game.IsLoaded = function() return true end
game.IsDescendantOf = function() return true end

-- jogadores
M.players = {}
-- Campos que o Script/A le e escreve no Humanoid. O Roblox real sempre tem
-- todos; sem eles o mock estoura com "attempt to index nil" e o teste acusa
-- erro no script em vez de no mock.
local function fillHumanoid(hum)
    hum.MoveDirection = Vector3.new(0, 0, 0)
    hum.WalkSpeed = 16
    hum.JumpPower = 50
    hum.JumpHeight = 7.2
    hum.UseJumpPower = false
    -- Estado do Humanoid: o painel de keystrokes le GetState() para acender o
    -- SPACE no celular (nao existe tecla para consultar). Sem isso o pcall
    -- engole o erro e o SPACE nunca acende.
    hum.__state = Enum.HumanoidStateType.Running
    -- Le por self.__state (que passa pelo __index do mock, ou seja _props) e
    -- nao por rawget: toda atribuicao de propriedade no mock cai em _props.
    hum.GetState = function(self) return self.__state end
    return hum
end
M.fillHumanoid = fillHumanoid

function M.addPlayer(name, teamColor, health)
    local plr = Instance.new("Player")
    plr.Name = name
    plr.DisplayName = name
    -- UserId estavel por nome, para o teste de "Ignorar Amigos" marcar quem quiser.
    plr.UserId = M.__nextUserId or 2
    M.__nextUserId = (M.__nextUserId or 2) + 1
    plr.TeamColor = { Color = teamColor or Color3.fromRGB(0, 255, 0) }
    plr.Team = { TeamColor = { Color = teamColor or Color3.fromRGB(0, 255, 0) } }
    plr.Backpack = Instance.new("Backpack")
    -- No Roblox o Backpack e filho do Player; sem isso FindFirstChildOfClass
    -- devolve nil e o codigo que procura armas nao acha nada.
    plr.Backpack.Parent = plr

    local char = Instance.new("Model")
    char.Name = name
    local hum = fillHumanoid(Instance.new("Humanoid"))
    hum.Health = health or 100
    hum.MaxHealth = 100
    hum.HipHeight = 2
    hum.RigType = { Name = "R15" }
    hum.Parent = char

    local hrp = Instance.new("Part")
    hrp.Name = "HumanoidRootPart"
    hrp.Position = Vector3.new(0, 0, 0)
    hrp.Size = Vector3.new(2, 2, 1)
    hrp.CFrame = CFrame.new(0, 0, 0)
    hrp.Parent = char

    local head = Instance.new("Part")
    head.Name = "Head"
    head.Position = Vector3.new(0, 2, 0)
    head.Size = Vector3.new(1, 1, 1)
    head.Parent = char

    for _, n in ipairs({"UpperTorso","LowerTorso","LeftUpperLeg","LeftLowerLeg","LeftFoot",
                        "RightUpperLeg","RightLowerLeg","RightFoot","LeftUpperArm","LeftLowerArm",
                        "LeftHand","RightUpperArm","RightLowerArm","RightHand"}) do
        local p = Instance.new("Part")
        p.Name = n
        p.Position = Vector3.new(0, 0, 0)
        p.Size = Vector3.new(1, 1, 1)
        p.Parent = char
    end

    char.CFrame = CFrame.new(0, 0, 0)
    char.Size = Vector3.new(2, 5, 1)
    char.Parent = workspace
    plr.Character = char
    plr.Parent = Players
    table.insert(M.players, plr)
    return plr, char, hum, hrp, head
end

-- Da um personagem completo ao LocalPlayer do mock, reaproveitando a mesma
-- estrutura de addPlayer (Position/CFrame/skeleton), para exercitar o SelfESP.
function M.giveLocalPlayerCharacter()
    local plr = M.localPlayer
    local char = Instance.new("Model")
    char.Name = "LocalPlayer"
    local hum = fillHumanoid(Instance.new("Humanoid")); hum.Health = 100; hum.MaxHealth = 100
    hum.HipHeight = 2; hum.RigType = { Name = "R15" }; hum.Parent = char
    local hrp = Instance.new("Part"); hrp.Name = "HumanoidRootPart"
    hrp.Position = Vector3.new(0, 0, 0); hrp.Size = Vector3.new(2, 2, 1)
    hrp.CFrame = CFrame.new(0, 0, 0); hrp.Parent = char
    local head = Instance.new("Part"); head.Name = "Head"
    head.Position = Vector3.new(0, 2, 0); head.Size = Vector3.new(1, 1, 1); head.Parent = char
    for _, n in ipairs({"UpperTorso","LowerTorso","LeftUpperLeg","LeftLowerLeg","LeftFoot",
                        "RightUpperLeg","RightLowerLeg","RightFoot","LeftUpperArm","LeftLowerArm",
                        "LeftHand","RightUpperArm","RightLowerArm","RightHand"}) do
        local p = Instance.new("Part"); p.Name = n; p.Position = Vector3.new(0, 0, 0)
        p.Size = Vector3.new(1, 1, 1); p.Parent = char
    end
    char.CFrame = CFrame.new(0, 0, 0); char.Size = Vector3.new(2, 5, 1)
    char.Parent = workspace
    plr.Character = char
    return plr, char
end
Players.GetPlayers = function()
    local out = {}
    for _, p in ipairs(M.players) do
        if p.Parent == Players then table.insert(out, p) end
    end
    return out
end
Players.GetPlayerFromCharacter = function(_, char)
    for _, p in ipairs(M.players) do
        if p.Character == char then return p end
    end
end
-- LocalPlayer precisa existir: o Script/A espera por ele antes de tudo.
local __lp = Instance.new("Player")
__lp.Name = "LocalPlayer"
__lp.DisplayName = "LocalPlayer"
__lp.TeamColor = { Color = Color3.fromRGB(255, 255, 255) }
__lp.Team = { TeamColor = { Color = Color3.fromRGB(255, 255, 255) } }
__lp.Backpack = Instance.new("Backpack")
__lp.Backpack.Parent = __lp
__lp.Parent = Players
Players.LocalPlayer = __lp
M.localPlayer = __lp
__lp.UserId = 1
M.__nextUserId = 2
-- Entra na lista: o render itera GetPlayers(), nao LocalPlayer.
if not M.players then M.players = {} end
table.insert(M.players, __lp)

local __mouse = {
    Hit = CFrame.new(0,0,0), Target = nil, UnitRay = { Origin = Vector3.new(0,0,0), Direction = Vector3.new(0,0,-1) },
    X = 960, Y = 540,
}
__mouse.Button1Down = { Connect = function() return { Disconnect = function() end } end }
__mouse.Button1Up = { Connect = function() return { Disconnect = function() end } end }
__mouse.Move = { Connect = function() return { Disconnect = function() end } end }
__mouse.Button1Down = __mouse.Button1Down
local Players = services["Players"]
Players.GetMouse = function() return __mouse end
Players.GetPlayerByUserId = function() return nil end
Players.GetNameFromUserIdAsync = function() return "user" end
local UIS = services["UserInputService"]
UIS.GetMouseLocation = function() return Vector2.new(960, 540) end
-- Estado de input controlavel pelo teste: o painel Keystrokes le daqui.
M.__keysDown = {}
M.__mouseDown = {}
UIS.IsKeyDown = function(_, key)
    local name = (type(key) == "table" and key.Name) or tostring(key)
    return M.__keysDown[name] == true
end
UIS.GetMouseButtonsPressed = function()
    local out = {}
    for _, idx in ipairs(M.__mouseDown) do
        out[#out + 1] = { UserInputType = (idx == 1) and Enum.UserInputType.MouseButton1
                                                   or Enum.UserInputType.MouseButton2 }
    end
    return out
end
UIS.GetFocusedTextBox = function() return nil end
-- Mobile: o painel Keystrokes escolhe o modo de leitura por estas duas flags.
-- O default e desktop (teclado), e o teste vira TouchEnabled/KeyboardEnabled
-- antes de rodar o harness para exercitar o caminho do dedo.
UIS.TouchEnabled = false
UIS.KeyboardEnabled = true
UIS.MouseEnabled = true
M.__touches = {}
UIS.GetTouches = function() return M.__touches end
-- InputBegan/InputEnded/InputChanged/TouchTap NAO sao sobrescritos: o __index
-- de instancia ja devolve sinais registraveis (mkSignal), e um stub que
-- descarta o handler faz o teste passar sem exercitar o codigo de verdade.
M.mouse = __mouse

M.services = services
M.Instances = { Players = Players, RunService = RunService, UserInputService = UserInputService, CoreGui = CoreGui }

-- globais que o bloco usa
game = game
workspace = workspace
Instance = Instance
Drawing = Drawing
Vector2 = Vector2
Vector3 = Vector3
Color3 = Color3
CFrame = CFrame
Enum = Enum
UDim = UDim
UDim2 = UDim2
tick = function() return os.clock() end
gethui = function() return CoreGui end
-- getgenv: tabela compartilhada; o bloco le/escreve varias chaves nela.
local GENV = {}
getgenv = function() return GENV end

-- Executores reais deixam `debug` gravavel (hooks trocam debug.info, e o
-- fail-open depende de detectar debug ausente). A tabela debug do Luau CLI e
-- readonly, entao o mock expoe uma copia gravavel com os mesmos campos.
local RealDebug = debug
debug = setmetatable({}, {
    __index = RealDebug,
    __newindex = function(t, k, v) rawset(t, k, v) end,
})
pcall = pcall

-- ===== filesystem do executor =====
local FS = { folders = { [""] = true }, files = {} }
isfolder = function(pth) return FS.folders[pth] ~= nil end
makefolder = function(pth) FS.folders[pth] = true end
isfile = function(pth) return FS.files[pth] ~= nil end
writefile = function(pth, data) FS.files[pth] = data end
readfile = function(pth) return FS.files[pth] end
delfile = function(pth) FS.files[pth] = nil end
-- listfiles devolve caminhos completos, como os executores reais: a lib faz
-- string.sub(v, #dir + 2) para extrair o nome, entao devolver so o nome
-- quebraria GetConfigs/GetConfigCount silenciosamente.
listfiles = function(pth)
    local out = {}
    local prefix = (pth == "" or pth == nil) and "" or (pth .. "/")
    for path in pairs(FS.files) do
        if pth == "" or pth == nil or path:sub(1, #prefix) == prefix then
            out[#out + 1] = path
        end
    end
    table.sort(out)
    return out
end
getcustomasset = function(pth) return "rbxassetid://0" end
setclipboard = function() end
setfpscap = function() end
cloneref = function(o) return o end
UserSettings = function()
    return { GetService = function(_, n)
        return { GetPropertyChangedSignal = function() return { Connect = function() return { Disconnect = function() end } end } end }
    end }
end
gethui = gethui
__FS = FS

-- ===== task =====
-- `wait` cede de verdade: sem isso, `while not X do task.wait() end` gira
-- para sempre dentro de um unico resume e o harness nunca drena.
M.__spawned = M.__spawned or {}
task = {
    wait = function(t) coroutine.yield(t or 0) return t or 0 end,
    spawn = function(fn, ...)
        local co = coroutine.create(fn)
        table.insert(M.__spawned, co)
        return co
    end,
    defer = function(fn, ...) return task.spawn(fn, ...) end,
    delay = function(_, fn, ...) return task.spawn(fn, ...) end,
    cancel = function() end,
}

-- warn existe no Roblox e no Luau padrao; a lib usa para reportar falhas nao
-- fatais. Sem ele o mock estoura exatamente nos caminhos de erro que os testes
-- querem exercitar.
warn = function(...)
    local parts = {}
    for i = 1, select('#', ...) do parts[i] = tostring((select(i, ...))) end
    M.__warnings = M.__warnings or {}
    table.insert(M.__warnings, table.concat(parts, ' '))
end

-- ===== executor: namecall / hooks =====
-- O Silent Aim redireciona tiros hookando `__namecall` em `game` e lendo o
-- metodo corrente com getnamecallmethod(). Sem essa emulacao o hook nunca era
-- exercitado: nenhum driver passava uma chamada de tiro por baixo dele, entao
-- o bug "so funciona nos primeiros tiros" passava com a suite toda verde.
--
-- O Luau do CLI (upstream, fora do Roblox) NAO chama __namecall em `obj:Metodo()`
-- -- so o Luau do Roblox faz. Por isso a emulacao e explicita: M.namecall()
-- empilha o metodo, entrega a chamada ao hook instalado (que e o que o executor
-- faz) e, sem hook, despacha direto para o metodo real.
M.__ncStack = {}
M.__namecallHook = nil

local rawType = type
local Ray, RaycastParams

typeof = function(v)
    if rawType(v) ~= "table" then return rawType(v) end
    local mt = getmetatable(v)
    if mt == instMeta then return "Instance" end
    if mt == Ray then return "Ray" end
    if mt == RaycastParams then return "RaycastParams" end
    if mt == Vector3 then return "Vector3" end
    if mt == Vector2 then return "Vector2" end
    if mt == CFrame then return "CFrame" end
    if mt == Color3 then return "Color3" end
    -- EnumItem no mock e uma tabela pura (sem metatable), marcada por EnumType.
    if rawget(v, "EnumType") ~= nil then return "EnumItem" end
    return "table"
end

-- Ray/RaycastParams: os tipos que SA_ValidateArgs compara. Sem eles o filtro
-- de argumentos rejeitava toda chamada e o redirecionamento nunca acontecia.
Ray = {}
Ray.__index = Ray
function Ray.new(origin, direction)
    return setmetatable({ Origin = origin, Direction = direction }, Ray)
end
M.Ray = Ray

RaycastParams = {}
RaycastParams.__index = RaycastParams
function RaycastParams.new()
    return setmetatable({ FilterType = nil, FilterDescendantsInstances = {} }, RaycastParams)
end
M.RaycastParams = RaycastParams

-- getnamecallmethod: topo da pilha que M.namecall empilha. E o mesmo contrato
-- do executor (devolve o metodo da chamada em curso).
getnamecallmethod = function()
    return M.__ncStack[#M.__ncStack]
end

newcclosure = function(fn) return fn end
checkcaller = function() return false end

-- hookmetamethod: troca o metametodo na metatable informada e devolve o antigo.
-- E o que SA_InstallMeta/SA_RestoreMeta usam; devolver o antigo e essencial,
-- senao o hook nao tem como repassar a chamada original.
hookmetamethod = function(obj, name, fn)
    local mt = getmetatable(obj)
    if mt == nil then error("hookmetamethod: object has no metatable", 2) end
    local old = rawget(mt, name)
    rawset(mt, name, fn)
    if name == "__namecall" then M.__namecallHook = fn end
    return old
end

-- Ghost Mode: getrawmetatable + setreadonly. setreadonly e no-op porque o Luau
-- CLI nao trava metatables; o caminho do Ghost Mode continua exercitavel.
getrawmetatable = function(o) return getmetatable(o) end
setreadonly = function() end

-- Dispatcher real: resolve o metodo como `obj:Metodo()` faria. O hook so troca
-- a direcao do tiro e cai aqui para o resto da chamada.
M.__dispatchNamecall = function(self, method, ...)
    local fn = rawget(instMeta.methods, method)
    if rawType(fn) ~= "function" then
        local p = rawget(self, "_props")
        fn = p and p[method]
    end
    if rawType(fn) ~= "function" then
        error("attempt to call missing method '" .. tostring(method) .. "'", 2)
    end
    return fn(self, ...)
end

-- Equivalente ao `obj:Metodo(...)` do Roblox: empilha o metodo (para
-- getnamecallmethod), passa pelo hook se houver um instalado, e despacha.
M.namecall = function(obj, method, ...)
    local stack = M.__ncStack
    stack[#stack + 1] = method
    local ok, res
    local hook = M.__namecallHook
    M.__inNamecall = true
    if hook then
        ok, res = pcall(hook, obj, ...)
    else
        ok, res = pcall(M.__dispatchNamecall, obj, method, ...)
    end
    M.__inNamecall = false
    stack[#stack] = nil
    if not ok then error(res, 0) end
    return res
end

-- Instala/remove o hook de namecall no mock pelo mesmo caminho que o script usa
-- (hookmetamethod em `game`), para o teste poder conferir instalacao/restauracao.
M.__installNamecallHook = function(fn)
    hookmetamethod(game, "__namecall", fn)
end
M.__restoreNamecallHook = function()
    M.__namecallHook = nil
    rawset(getmetatable(game), "__namecall", instMeta.__baseNamecall)
end

return M
