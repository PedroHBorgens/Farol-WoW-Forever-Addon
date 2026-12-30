--[[
  Simulador mínimo da API do World of Warcraft para testar o Farol fora do jogo.
  Minimal World of Warcraft API mock used to test Farol outside the game.

  Cada teste cria um ambiente isolado com Mock.new{ ... }:
    mode   = "forever" (padrão: cliente moderno do WoW Forever) | "wotlk" (3.3.5a, APIs antigas)
    locale = "ptBR" | "enUS" ...
    secret = true  -> simula "secret values" do Midnight (valores bloqueados pelo jogo)

  O addon é carregado nesse ambiente (setfenv no Lua 5.1), então nada vaza entre testes.
]]

local Mock = {}

local ADDON_DIR = "Farol/"
local ADDON_FILES = { "Core.lua", "Alarm.lua", "Loot.lua", "Warnings.lua", "Appearance.lua", "Order.lua", "MyBar.lua", "MyWarnings.lua", "BarClick.lua", "MySettings.lua", "Tasks.lua", "Notes.lua", "Goals.lua", "Farm.lua", "Keep.lua", "Quests.lua", "Hearth.lua", "Runs.lua", "Combat.lua", "Completed.lua", "Sources.lua", "Timeline.lua", "Where.lua", "Reputation.lua", "Mail.lua", "Recipes.lua", "Shop.lua", "Who.lua", "Records.lua", "Checklist.lua", "Trades.lua", "Spend.lua", "Perf.lua", "Share.lua", "Sheet.lua", "ItemSheet.lua", "Search.lua", "Help.lua", "Diag.lua", "News.lua", "Hub.lua", "Start.lua", "MinimapButton.lua" }

local function noop() end

---------------------------------------------------------------------------
-- Frames
---------------------------------------------------------------------------

local Frame = {}

function Frame:SetScript(name, fn) self._scripts[name] = fn end
function Frame:GetScript(name) return self._scripts[name] end
function Frame:RegisterEvent(name) self._events[name] = true end
function Frame:RegisterUnitEvent(name) self._events[name] = true end
function Frame:UnregisterEvent(name) self._events[name] = nil end

function Frame:Show()
    if self._shown then return end
    self._shown = true
    if self._scripts.OnShow then self._scripts.OnShow(self) end
end
-- Como o jogo: esconder um quadro também dispara o OnHide dos filhos que estavam aparecendo (eles continuam
-- IsShown() = true, só deixam de estar visíveis). Já causou bug: a Central fechava e a janela encaixada, ao receber
-- o OnHide, se soltava e continuava aberta sozinha (3.31.2).
local function HideKids(self)
    for kid in pairs(self._kids or {}) do
        if kid._parent == self and kid._shown then
            kid._focused = false -- como o jogo: caixa de texto que deixa de aparecer perde o foco
            if kid._scripts.OnHide then kid._scripts.OnHide(kid) end
            HideKids(kid)
        end
    end
end
function Frame:Hide()
    if not self._shown then return end
    self._shown = false
    self._focused = false -- como o jogo: esconder uma caixa de texto tira o foco dela (3.53.1)
    HideKids(self) -- os filhos primeiro: a ordem que expõe o bug (o jogo não garante a ordem)
    if self._scripts.OnHide then self._scripts.OnHide(self) end
end
function Frame:IsShown() return self._shown end
function Frame:GetName() return self._name end
function Frame:SetParent(parent)
    self._parent = parent
    if type(parent) == "table" then parent._kids = parent._kids or {}; parent._kids[self] = true end
end
function Frame:IsVisible() return self._shown end
function Frame:GetObjectType() return self._kind end
-- Como o jogo: devolve os quadros filhos (não as texturas nem os textos). A ordem não é garantida.
function Frame:GetChildren()
    local list = {}
    for kid in pairs(self._kids or {}) do if kid._parent == self then list[#list + 1] = kid end end
    return (table.unpack or unpack)(list)
end
function Frame:GetNumChildren()
    local n = 0
    for kid in pairs(self._kids or {}) do if kid._parent == self then n = n + 1 end end
    return n
end
function Frame:SetAlpha(a) self._alpha = a end

function Frame:SetSize(w, h) self._w, self._h = w, h end
function Frame:SetWidth(w) self._w = w end
function Frame:SetHeight(h) self._h = h end
function Frame:GetWidth() return self._w or 0 end
function Frame:GetHeight() return self._h or 0 end
function Frame:GetPoint() return "CENTER", nil, "CENTER", 12.3, -4.6 end
function Frame:GetFrameLevel() return 1 end

function Frame:SetText(text)
    self._text = text
    if self._fontString then self._fontString._text = text end
end
function Frame:GetText() return self._text end
function Frame:GetStringWidth() return 150 end
function Frame:SetTextColor(r, g, b) self._color = { r, g, b } end
-- a fonte do jogo vem com sombra preta (3.80.1)
function Frame:SetShadowColor(r, g, b, a) self._shadow = { r, g, b, a } end
function Frame:GetShadowColor() local s = self._shadow or { 0, 0, 0, 1 }; return s[1], s[2], s[3], s[4] end

function Frame:SetChecked(value) self._checked = value and true or false end
function Frame:GetChecked() return self._checked and 1 or nil end -- como o 3.3.5a: 1/nil
function Frame:LockHighlight() self._highlight = true end
function Frame:UnlockHighlight() self._highlight = false end
function Frame:HasFocus() return self._focused == true end
function Frame:SetFocus() self._focused = true end
function Frame:ClearFocus() self._focused = false end
function Frame:EnableMouse(value) self._mouse = value end
function Frame:SetTexture(texture) self._texture = texture end
function Frame:SetScale(scale) self._scale = scale end
-- Camadas: Raise() registra a ordem em que a janela veio para a frente (maior = mais na frente).
local raiseCounter = 0
function Frame:Raise() raiseCounter = raiseCounter + 1; self._raisedAt = raiseCounter end
function Frame:SetToplevel(value) self._toplevel = value end
function Frame:GetParent() return self._parent end
function Frame:Enable() self._disabled = false end
function Frame:Disable() self._disabled = true end
function Frame:IsEnabled() return not self._disabled end
function Frame:HookScript(name, fn)
    local original = self._scripts[name]
    self._scripts[name] = function(...)
        if original then original(...) end
        fn(...)
    end
end
function Frame:SetPoint(point, relativeTo, relativePoint, x, y)
    self._anchor = type(relativeTo) == "table" and relativeTo or nil
    self._anchorPoint = point
    if type(relativeTo) == "number" then x, y = relativeTo, relativePoint end -- SetPoint("TOPLEFT", x, y)
    self._x, self._y = x, y
end
function Frame:GetStringHeight() return self._stringHeight end -- os testes podem definir
function Frame:ClearAllPoints() self._anchor = nil end
function Frame:GetScale() return self._scale or 1 end
function Frame:SetBackdropColor(r, g, b, a) self._bgAlpha = a end
function Frame:SetBackdropBorderColor(r, g, b, a) self._borderAlpha = a end
function Frame:SetJustifyH(justify) self._justify = justify end
function Frame:GetFont() return self._fontPath or "Fonts\\FRIZQT__.TTF", self._fontSize or 10, "" end
function Frame:SetFont(path, size) self._fontPath, self._fontSize = path, size end

local function NewObject(env, kind, name)
    local object = { _scripts = {}, _events = {}, _kind = kind, _name = name, _shown = true, _env = env }
    return setmetatable(object, {
        __index = function(_, key)
            local method = Frame[key]
            if method then return method end
            -- Outros métodos do WoW (SetPoint, SetBackdrop...) viram no-op; campos comuns ficam nil.
            if type(key) == "string" and string.match(key, "^%u") then return noop end
            return nil
        end,
    })
end

function Frame:CreateFontString()
    local fs = NewObject(self._env, "FontString")
    self._fontStrings = self._fontStrings or {}
    table.insert(self._fontStrings, fs)
    return fs
end
function Frame:CreateTexture() return NewObject(self._env, "Texture") end
function Frame:GetFontString()
    self._fontString = self._fontString or NewObject(self._env, "FontString")
    return self._fontString
end

---------------------------------------------------------------------------
-- Ambiente
---------------------------------------------------------------------------

function Mock.new(opts)
    opts = opts or {}
    local mode = opts.mode or "forever"
    local env = setmetatable({}, { __index = _G })
    env._G = env

    local H = { env = env, msgs = {}, frames = {}, now = 1000, clock = { hour = 7, min = 29 },
                dailyReset = 5 * 3600 + 12 * 60, weeklyReset = 2 * 86400 + 4 * 3600,
                -- Profissões: { nome, nível, máximo do treinamento, principal? }
                profs = { { "Mineração", 148, 150, true }, { "Herborismo", 92, 150, true }, { "Culinária", 60, 75, false } } }

    -- Chat e frames
    env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) table.insert(H.msgs, msg) end }
    -- Janelas de chat do jogador (3.20): H.chatWindows[i] = { name, shown?, docked? }; a 1 é o chat principal
    -- (DEFAULT_CHAT_FRAME, mensagens em H.msgs); as outras guardam em H.chatMsgs[i].
    H.chatWindows = { { "Geral", shown = true }, { "Registro de combate", docked = true } }
    H.chatMsgs = {}
    env.NUM_CHAT_WINDOWS = 10
    env.ChatFrame1 = env.DEFAULT_CHAT_FRAME
    for i = 2, 10 do
        env["ChatFrame" .. i] = { AddMessage = function(_, msg)
            H.chatMsgs[i] = H.chatMsgs[i] or {}
            table.insert(H.chatMsgs[i], msg)
        end }
    end
    env.GetChatWindowInfo = function(i)
        local w = H.chatWindows[i]
        if not w then return "", 14, 1, 1, 1, 1, false, false, false, false end
        return w[1], 14, 1, 1, 1, 1, w.shown or false, false, w.docked or false, false
    end
    env.UIParent = NewObject(env, "Frame", "UIParent")
    env.CreateFrame = function(kind, name, parent, template)
        local frame = NewObject(env, kind, name)
        frame._template = template
        frame._parent = parent
        -- Modelos do jogo com as 3 texturas (parentKey Left/Middle/Right): botão e caixa de texto
        if type(template) == "string" and (string.find(template, "UIPanelButtonTemplate", 1, true) or string.find(template, "InputBoxTemplate", 1, true)) then
            frame.Left, frame.Middle, frame.Right = NewObject(env, "Texture"), NewObject(env, "Texture"), NewObject(env, "Texture")
        end
        if type(parent) == "table" then parent._kids = parent._kids or {}; parent._kids[frame] = true end
        table.insert(H.frames, frame)
        if name then env[name] = frame end
        return frame
    end
    env.UISpecialFrames = {}
    env.tinsert = table.insert
    env.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
    env.SlashCmdList = {}
    env.InCombatLockdown = function() return H.inCombat or false end
    env.UnitGUID = function(unit) if unit == "player" then return "Player-1-0000AAAA" end return nil end
    env.UnitCanAttack = function() return H.hostileTarget ~= false end
    env.LOCALIZED_CLASS_NAMES_MALE = { ROGUE = "Ladino", MAGE = "Mago", PRIEST = "Sacerdote", WARRIOR = "Guerreiro" }
    env.IsShiftKeyDown = function() return H.shift or false end
    env.IsInInstance = function()
        if H.instanceType then return true, H.instanceType end
        return false, "none"
    end
    env.GetLocale = function() return opts.locale or "ptBR" end

    -- Tooltip
    local tooltip = { lines = {} }
    function tooltip:SetOwner(owner) self.owner = owner end
    function tooltip:ClearLines() self.lines = {} end
    function tooltip:AddLine(text) table.insert(self.lines, text) end
    function tooltip:AddDoubleLine(a, b) table.insert(self.lines, a .. " = " .. b) end
    function tooltip:SetHyperlink(link) self.link = link end
    function tooltip:SetSpellByID(id) self.spell = id; table.insert(self.lines, "spell:" .. tostring(id)) end
    function tooltip:Show() self.shown = true end
    function tooltip:Hide() self.shown = false end
    function tooltip:IsShown() return self.shown end
    function tooltip:IsOwned(frame) return self.owner == frame end
    env.GameTooltip = tooltip

    -- Tempo
    env.GetTime = function() return H.now end
    env.time = os.time
    env.date = function(fmt, t)
        if fmt == "*t" then return { hour = H.clock.hour, min = H.clock.min } end
        return os.date(fmt, t)
    end
    env.GetGameTime = function() return 21, 5 end

    -- Personagem e mundo
    env.GetFramerate = function() return 60.2 end
    -- Personagem atual e reino (o ouro de outros personagens vem do FarolDB salvo).
    H.playerName, H.realm = "Garrosh", "Azralon"
    -- Mock.REAL (passada "forever-real" do run.lua): como o WoW Forever responde de verdade — reino vazio ("") e
    -- sobrenome no 2º valor de UnitName("player"). Testes que fixam H.realm/H.playerName continuam valendo.
    if Mock.REAL then H.realm, H.surname = "", "Montes" end
    -- Memória do addon (confirmado no WoW Forever com /run, 3.52): GetAddOnMemoryUsage existe (função) e
    -- C_AddOns.GetAddOnMemoryUsage não (nil). No modo REAL o simulador responde igual.
    if Mock.REAL then
        env.UpdateAddOnMemoryUsage = function() end
        env.GetAddOnMemoryUsage = function(name) return name == "Farol" and 1536.25 or 0 end
        -- Tempo por addon (confirmado no WoW Forever com /run, 3.88): ms por quadro — jogo, todos os addons, Farol.
        env.C_AddOnProfiler = { IsEnabled = function() return true end,
            GetApplicationMetric = function() return 14.006999228899 end,
            GetOverallMetric = function() return 0.91596527374103 end,
            GetAddOnMetric = function(name) return name == "Farol" and 0.042223976912277 or 0 end }
    end
    env.UnitName = function(unit) if unit == "player" then return H.playerName, H.surname end return nil end
    env.GetRealmName = function() return H.realm end
    env.GetNormalizedRealmName = function() return H.realm end
    env.IsResting = function() return H.resting or false end -- estalagem/cidade
    -- Diário de missões: H.quests = { { title, level, header?, done?, failed?, have?, need?, collapsed? } }
    -- (moderno: C_QuestLog; 3.3.5a: GetQuestLogTitle com o "grupo sugerido" no 4º valor). H.questMax = limite.
    H.quests, H.questMax = {}, 20
    -- Pedra de Regresso: H.bind = lugar (nil = o jogo não informa), H.hearthCD = { início, duração } (GetTime),
    -- quantidade em H.itemCounts[6948].
    H.bind, H.hearthCD = nil, { 0, 0 }
    env.GetBindLocation = function() return H.bind end
    local function hearthCooldown(id)
        if id ~= 6948 then return 0, 0, 1 end
        return H.hearthCD[1], H.hearthCD[2], 1
    end
    if mode == "wotlk" then env.GetItemCooldown = hearthCooldown else H.containerCooldown = hearthCooldown end
    local function questCount()
        local n = 0
        for _, q in ipairs(H.quests) do if not q.header then n = n + 1 end end
        return n
    end
    if mode == "wotlk" then
        env.MAX_QUESTLOGQUESTS = 25
        env.GetNumQuestLogEntries = function() return #H.quests, questCount() end
        env.GetQuestLogTitle = function(i)
            local q = H.quests[i]
            if not q then return nil end
            local complete = q.done and 1 or (q.failed and -1 or nil)
            return q.title, q.level, nil, 0, q.header and 1 or nil, q.collapsed and 1 or nil, complete, nil, i
        end
        env.GetNumQuestLeaderBoards = function(i) return (H.quests[i] and H.quests[i].need) and 1 or 0 end
        env.GetQuestLogLeaderBoard = function(_, i)
            local q = H.quests[i]
            return "Objetivo: " .. q.have .. "/" .. q.need, "monster", q.have >= q.need and 1 or nil
        end
    else
        env.C_QuestLog = {
            GetNumQuestLogEntries = function() return #H.quests, questCount() end,
            GetInfo = function(i)
                local q = H.quests[i]
                if not q then return nil end
                return { title = q.title, level = q.level, isHeader = q.header or false, isCollapsed = q.collapsed or false,
                         isHidden = q.hidden or false, questID = 1000 + i }
            end,
            IsComplete = function(id) local q = H.quests[id - 1000]; return q and q.done or false end,
            IsFailed = function(id) local q = H.quests[id - 1000]; return q and q.failed or false end,
            GetQuestObjectives = function(id)
                local q = H.quests[id - 1000]
                if not q or not q.need then return {} end
                return { { text = "Objetivo", finished = q.have >= q.need, numFulfilled = q.have, numRequired = q.need } }
            end,
            GetMaxNumQuestsCanAccept = function() return H.questMax end,
            -- Missões concluídas (Completed.lua): H.completedIDs = lista de números; H.questTitles[id] = nome.
            GetAllCompletedQuestIDs = function() return H.completedIDs end,
            GetTitleForQuestID = function(id) return H.questTitles[id] end,
            GetLogIndexForQuestID = function(id) local i = id - 1000; return H.quests[i] and i or nil end,
        }
        -- Recompensa de cada missão do diário (confirmado no WoW Forever 3.22): q.xp e q.money (cobre).
        env.GetQuestLogRewardXP = function(id) local q = H.quests[id - 1000]; return q and q.xp or 0 end
        env.GetQuestLogRewardMoney = function(id) local q = H.quests[id - 1000]; return q and q.money or 0 end
        env.GetQuestDifficultyColor = function(level)
            local d = level - (H.xp.level or 1)
            if d >= 5 then return { r = 1, g = 0.1, b = 0.1 } end
            if d >= 3 then return { r = 1, g = 0.5, b = 0.25 } end
            if d >= -2 then return { r = 1, g = 1, b = 0 } end
            if d >= -8 then return { r = 0.25, g = 0.75, b = 0.25 } end
            return { r = 0.5, g = 0.5, b = 0.5 }
        end
    end
    -- Janela de recompensa da missão (QUEST_COMPLETE): H.rewardQuest = { id, title } (GetQuestID/GetTitleText).
    H.completedIDs, H.completedMap, H.questTitles, H.rewardQuest = nil, nil, {}, nil
    env.GetQuestID = function() return H.rewardQuest and H.rewardQuest.id or 0 end
    env.GetTitleText = function() return H.rewardQuest and H.rewardQuest.title or "" end
    env.ERR_QUEST_COMPLETE_S = mode == "wotlk" and "%s completed." or "%s concluída."
    if mode == "wotlk" then env.GetQuestsCompleted = function() return H.completedMap or {} end end
    -- Classe e contagens: H.class ("WARRIOR" não usa reagentes), H.itemCounts[id], H.ammo (espaço da munição).
    H.class, H.itemCounts, H.ammo = "WARRIOR", {}, 0
    env.UnitClass = function() return "Classe", H.class, 1 end
    env.GetItemCount = function(id, bank) return (H.itemCounts[id] or 0) + (bank and H.bankCounts and H.bankCounts[id] or 0) end
    env.GetInventoryItemCount = function(_, slot) if slot == 0 then return H.ammo end return 0 end
    -- Instâncias salvas: { nome, chefes mortos, total, segundos até o reset }. Só aparecem depois do RequestRaidInfo.
    H.lockouts = { { "Núcleo Derretido", 7, 10, 2 * 86400 + 4 * 3600 }, { "Covil de Onyxia", 1, 1, 2 * 86400 + 4 * 3600 } }
    H.raidInfoRequests = 0
    env.RequestRaidInfo = function() H.raidInfoRequests = H.raidInfoRequests + 1; H.raidInfoReady = true end
    env.GetNumSavedInstances = function() return H.raidInfoReady and #H.lockouts or 0 end
    env.GetSavedInstanceInfo = function(i)
        local l = H.lockouts[i]
        if not l then return nil end
        if mode == "wotlk" then -- 3.3.5a: sem contagem de chefes
            return l[1], 100 + i, l[4], 3, true, false, 0, true, 40, "40 Player"
        end
        return l[1], 100 + i, l[4], 9, true, false, 0, true, 40, "40 Player", l[3], l[2]
    end
    -- WoW Forever: no PLAYER_LOGOUT (também no /reload) o jogo devolve 0 de ouro (H.loggingOut, ligado por H:event).
    env.GetMoney = function()
        if H.loggingOut and mode == "forever" then return 0 end
        return H.money or 1234567
    end
    env.GetRealZoneText = function() return "Floresta de Elwynn" end
    env.GetSubZoneText = function() return "Vale Norte" end
    H.durability = { [1] = { 50, 100 }, [5] = { 15, 100 }, [16] = { 100, 100 } }
    env.GetInventoryItemDurability = function(slot)
        local d = H.durability[slot]
        if d then return d[1], d[2] end
    end
    env.GetInventoryItemLink = function(_, slot) if slot == 1 then return "[Elmo]" end end
    H.equipped = {} -- [espaço] = id do item vestido (onde está o item, 3.39)
    env.GetInventoryItemID = function(_, slot) return H.equipped[slot] end
    -- Caixa de correio (3.42): H.mail = { {sender, subject, money, cod, days, items = { {id, count} }, returned?} }
    -- (o jogo só mostra as cartas com a caixa aberta; H.mailTotal = total na caixa, se maior do que o mostrado)
    H.mail = {}
    env.ATTACHMENTS_MAX_RECEIVE = 16
    env.GetInboxNumItems = function() return #H.mail, H.mailTotal or #H.mail end
    env.GetInboxHeaderInfo = function(i)
        local m = H.mail[i]
        if not m then return nil end
        local has = m.items and #m.items > 0 and #m.items or nil
        -- ícone, papel, remetente, assunto, dinheiro, cobrança, dias, itens, lida, devolvida, texto, responder, GM
        return 133784, nil, m.sender or "Fulano", m.subject or "Carta", m.money or 0, m.cod or 0, m.days or 30, has,
            false, m.returned or false, false, true, false
    end
    env.GetInboxItem = function(i, a)
        local m = H.mail[i]
        local it = m and m.items and m.items[a]
        if not it then return nil end
        local item = H.items[it[1]] or {}
        -- moderno: nome, id, textura, quantidade, qualidade, pode usar, ... (confirmado no WoW Forever, 3.42:
        -- "Carne-seca Dura", 117, 133972, 1, 1, true, false)
        return item[1] or "item", it[1], 133784, it[2] or 1, item[2] or 1, true, false
    end
    env.GetInboxItemLink = function(i, a)
        local m = H.mail[i]
        local it = m and m.items and m.items[a]
        if not it then return nil end
        local item = H.items[it[1]] or {}
        return "|cffffffff|Hitem:" .. it[1] .. "::::|h[" .. tostring(item[1]) .. "]|h|r"
    end
    -- Profissões (3.43): H.trade = { prof = {professionID, professionName, skillLevel, maxSkillLevel}, ready, linked,
    -- recipes = { {id, name, learned, item, mats = { {item, qtd, tipo?} }} } }. Como no WoW Forever (confirmado com /run): GetAllRecipeIDs também lista
    -- as não aprendidas; o jogo responde mesmo com a janela fechada (a última profissão aberta).
    H.trade = nil
    if mode ~= "wotlk" then
        local function Rec(id)
            for _, r in ipairs(H.trade and H.trade.recipes or {}) do if r[1] == id then return r end end
        end
        env.C_TradeSkillUI = {
            IsTradeSkillReady = function() return H.trade ~= nil and H.trade.ready ~= false end,
            IsTradeSkillLinked = function() return H.trade ~= nil and H.trade.linked == true end,
            IsTradeSkillGuild = function() return false end,
            IsNPCCrafting = function() return false end,
            GetBaseProfessionInfo = function()
                local p = H.trade and H.trade.prof
                if not p then return {} end
                return { professionID = p[1], professionName = p[2], skillLevel = p[3], maxSkillLevel = p[4],
                         expansionName = "", isPrimaryProfession = true }
            end,
            GetAllRecipeIDs = function()
                local ids = {}
                for i, r in ipairs(H.trade and H.trade.recipes or {}) do ids[i] = r[1] end
                return ids
            end,
            GetRecipeInfo = function(id)
                local r = Rec(id)
                if not r then return nil end
                return { recipeID = id, name = r[2], learned = r[3] == true, icon = 133784, categoryID = 1 }
            end,
            GetRecipeSchematic = function(id)
                local r = Rec(id)
                if not r then return nil end
                -- 3.58: materiais como no WoW Forever (confirmado com /run: quantityRequired, reagentType 1 = comum,
                -- reagents[1].itemID). r[5] = { {item, qtd, tipo?} }; tipo padrão 1.
                local slots = {}
                for i, m in ipairs(r[5] or {}) do
                    slots[i] = { quantityRequired = m[2], reagentType = m[3] or 1, reagents = { { itemID = m[1] } } }
                end
                return { recipeID = id, outputItemID = r[4], quantityMin = 1, quantityMax = 1, reagentSlotSchematics = slots }
            end,
        }
    end
    env.GetUnitSpeed = function() return 0, 7 end
    env.NUM_BAG_SLOTS = 4
    H.xp = { cur = 6200, max = 10000, level = 30, rested = 1500 } -- os testes podem alterar
    env.UnitXP = function() return H.xp.cur end
    env.UnitXPMax = function() return H.xp.max end
    env.GetXPExhaustion = function() return H.xp.rested end
    env.UnitLevel = function() return H.xp.level end
    env.GetMaxPlayerLevel = function() return 60 end
    env.BNGetNumFriends = function() return 10, 5 end
    env.IsInGuild = function() return true end
    H.rosterRequests = 0

    -- Sons e itens
    -- Sons: H.sounds conta o som do alarme (aviso de raide); H.warnSounds conta o dos avisos.
    H.sounds, H.warnSounds = 0, 0
    env.PlaySound = function(sound)
        if sound == 8959 or sound == "RaidWarning" then
            H.sounds = H.sounds + 1
        else
            H.warnSounds = H.warnSounds + 1
        end
    end
    env.UIErrorsFrame = { AddMessage = function(_, text) H.screen = text end }
    H.bagFree = { [0] = 2, 1, 1, 1, 1 } -- espaços livres por bolsa (total 6 de 80)
    -- Itens conhecidos: [id] = { nome, qualidade, preço de venda (cobre por unidade) }
    H.items = {
        [9001] = { "Couro Rasgado", 0, 800 }, [9002] = { "Garra Quebrada", 0, 1250 },
        [9003] = { "Espada Enferrujada", 0, 25000 }, [9010] = { "Pão de Centeio", 1, 25 },
        [9020] = { "Pedra Sem Valor", 0, 0 },
    }
    -- Bolsas: [bolsa][espaço] = { id, quantidade }. Lixo: 8 couros (64s) + 1 garra (12s 50c) + 1 espada (2g 50s).
    H.bagItems = { [0] = { [1] = { 9001, 8 }, [2] = { 9010, 5 }, [3] = { 9002, 1 } }, [1] = { [4] = { 9003, 1 },
                   [5] = { 9020, 1 } } }
    -- Informação de item: nome, link, qualidade, ..., preço de venda (11º valor). Global nos clientes antigos,
    -- C_Item.GetItemInfo nos modernos.
    local function itemInfo(link)
        local id = type(link) == "number" and link or tonumber(string.match(tostring(link), "Hitem:(%d+)"))
        local item = H.items[id]
        if item then
            if H.itemsLoading and H.itemsLoading[id] then return nil end -- ainda não carregado
            return item[1], link, item[2], 1, 1, "Misc", "Junk", 20, "", 133784, item[3]
        end
        return "item", link, H.itemQuality[id]
    end
    local function bagItem(bag, slot)
        local entry = H.bagItems[bag] and H.bagItems[bag][slot]
        if not entry then return nil end
        local item = H.items[entry[1]] or {}
        return entry, item, "|cff9d9d9d|Hitem:" .. entry[1] .. "::::|h[" .. tostring(item[1]) .. "]|h|r"
    end

    -- Reputação: H.faction = { name, reaction, min, max, value, id } ou nil (nenhuma facção acompanhada)
    local standings = { "Odiado", "Hostil", "Inamistoso", "Neutro", "Amistoso", "Honrado", "Reverenciado", "Exaltado" }
    for i = 1, 8 do env["FACTION_STANDING_LABEL" .. i] = standings[i] end
    env.FACTION_BAR_COLORS = {}
    for i = 1, 8 do env.FACTION_BAR_COLORS[i] = { r = 0, g = 0.6, b = 0.1 } end

    -- Talentos, grimório e barras de ação (os testes podem alterar)
    H.talentPoints = 0
    H.spells = { [133] = { "Bola de Fogo", 1 }, [143] = { "Bola de Fogo", 2 }, [145] = { "Bola de Fogo", 3 },
                 [116] = { "Seta de Gelo", 1 }, [118] = { "Polimorfia", nil } }
    H.book = { 133, 143, 145, 116, 118 }  -- magias conhecidas
    H.actions = {}                         -- [espaço] = { "spell", id }
    env.HasAction = function(slot) return H.actions[slot] ~= nil end
    env.GetActionInfo = function(slot)
        local action = H.actions[slot]
        if action then return action[1], action[2] end
    end
    local function rankText(id, word)
        local spell = H.spells[id]
        return spell and spell[2] and (word .. " " .. spell[2]) or ""
    end
    env.LOOT_ITEM_SELF = "Você recebe saque: %s."
    env.LOOT_ITEM_SELF_MULTIPLE = "Você recebe saque: %sx%d."
    env.LOOT_ITEM_PUSHED_SELF = "Você recebe o item: %s."
    env.LOOT_ITEM_PUSHED_SELF_MULTIPLE = "Você recebe o item: %sx%d."
    local qualityNames = { "Inferior", "Comum", "Incomum", "Raro", "Épico", "Lendário", "Artefato", "Herança" }
    for i = 0, 7 do env["ITEM_QUALITY" .. i .. "_DESC"] = qualityNames[i + 1] end
    env.GetItemQualityColor = function() return 1, 0.5, 0 end
    H.itemQuality = { [19019] = 5, [2589] = 1 }
    env.HandleModifiedItemClick = function(link) H.clickedLink = link end

    if mode == "wotlk" then
        -- Cliente 3.3.5a: APIs antigas, sem C_* modernos.
        env.GetBuildInfo = function() return "3.3.5", "12340", "Jun 24 2010" end
        env.GetNetStats = function() return 1, 2, 87 end
        env.GetPlayerMapPosition = function() return 0.453, 0.611 end
        env.SetMapToCurrentZone = noop
        env.GetContainerNumSlots = function(bag) return (bag >= 0 and bag <= 4) and 16 or (H.bankSlots and H.bankSlots[bag]) or 0 end
        env.GetContainerNumFreeSlots = function(bag) return H.bagFree[bag] or 0, 0 end
        env.GetItemInfo = itemInfo
        env.GetContainerItemInfo = function(bag, slot) -- 3.3.5a
            local entry, item, link = bagItem(bag, slot)
            if not entry then return nil end
            return "icon", entry[2], false, item[2], false, false, link
        end
        env.GetContainerItemLink = function(bag, slot)
            local _, _, link = bagItem(bag, slot)
            return link
        end
        env.GetItemIcon = function(id) return "icon" .. id end
        env.GetNumFriends = function() return 7, 3 end
        env.GetNumGuildMembers = function() return 3 end
        env.GetGuildRosterInfo = function(i) return nil, nil, nil, nil, nil, nil, nil, nil, i ~= 2 end
        env.GuildRoster = function() H.rosterRequests = H.rosterRequests + 1 end
        env.InterfaceOptions_AddCategory = function(panel) H.settingsPanel = panel end
        env.UnitCharacterPoints = function() return H.talentPoints, 0 end
        env.GetQuestResetTime = function() return H.dailyReset end -- 3.3.5a: só o diário
        -- 3.3.5a: lista de perícias com cabeçalhos; profissões principais podem ser abandonadas.
        env.GetNumSkillLines = function()
            H.skillLines = { { "Habilidades de classe", true }, { "Defesa", false, 290, 300, false } ,
                             { "Profissões", true } }
            for _, p in ipairs(H.profs) do if p[4] then table.insert(H.skillLines, { p[1], false, p[2], p[3], true }) end end
            table.insert(H.skillLines, { "Profissões secundárias", true })
            for _, p in ipairs(H.profs) do if not p[4] then table.insert(H.skillLines, { p[1], false, p[2], p[3], false }) end end
            table.insert(H.skillLines, { "Armas", true })
            table.insert(H.skillLines, { "Espadas", false, 150, 150, false })
            return #H.skillLines
        end
        env.GetSkillLineInfo = function(i)
            local line = H.skillLines[i]
            if not line then return nil end
            -- nome, cabeçalho?, expandido?, nível, temp, modificador, máximo, abandonável?
            return line[1], line[2], true, line[3] or 0, 0, 0, line[4] or 0, line[5] or false
        end
        env.GetWatchedFactionInfo = function()
            local f = H.faction
            if f then return f.name, f.reaction, f.min, f.max, f.value, f.id end
        end
        -- Painel de reputação (3.41): H.factions = { {name, reaction, min, max, value, id, header?, collapsed?, hasRep?} }
        env.GetNumFactions = function() return H.factions and #H.factions or 0 end
        env.GetFactionInfo = function(i)
            local f = H.factions and H.factions[i]
            if not f then return nil end
            return f.name, "", f.reaction, f.min, f.max, f.value, false, false, f.header or false, f.collapsed or false,
                f.hasRep or false, false, false, f.id
        end
        env.GetSpellInfo = function(id)
            local spell = H.spells[id]
            if spell then return spell[1], rankText(id, "Rank") end
        end
        env.BOOKTYPE_SPELL = "spell"
        env.GetNumSpellTabs = function() return 1 end
        env.GetSpellTabInfo = function() return "Geral", nil, 0, #H.book end
        env.GetSpellName = function(index)
            local id = H.book[index]
            local spell = H.spells[id]
            if spell then return spell[1], rankText(id, "Rank") end
        end
    else
        -- Cliente moderno (WoW Forever / Midnight).
        env.GetBuildInfo = function() return "1.60.1", "70959", "Nov 13 2026", 16001 end
        env.GetNetStats = function() return 1, 2, 40, 60 end
        env.BackdropTemplateMixin = {}
        env.SOUNDKIT = { RAID_WARNING = 8959, READY_CHECK = 8960 }
        env.C_Map = {
            GetBestMapForUnit = function() return 1 end,
            GetPlayerMapPosition = function()
                return { GetXY = function() return 0.45, 0.61 end }
            end,
        }
        env.C_Container = {
            GetItemCooldown = function(id) return H.containerCooldown(id) end,
            GetContainerNumSlots = function(bag) return (bag >= 0 and bag <= 4) and 16 or (H.bankSlots and H.bankSlots[bag]) or 0 end,
            GetContainerNumFreeSlots = function(bag) return H.bagFree[bag] or 0, 0 end,
            GetContainerItemInfo = function(bag, slot) -- cliente moderno: tabela
                local entry, item, link = bagItem(bag, slot)
                if not entry then return nil end
                return { stackCount = entry[2], quality = item[2], hyperlink = link, itemID = entry[1],
                         hasNoValue = (item[3] or 0) == 0 }
            end,
        }
        env.C_Item = {
            GetItemInfo = itemInfo,
            GetItemCount = function(id, bank) return (H.itemCounts[id] or 0) + (bank and H.bankCounts and H.bankCounts[id] or 0) end,
            GetItemQualityByID = function(link)
                return H.itemQuality[tonumber(string.match(link, "Hitem:(%d+)"))]
            end,
            GetItemIconByID = function(id) return "icon" .. id end,
        }
        env.C_FriendList = { GetNumOnlineFriends = function() return 3 end }
        env.GetNumGuildMembers = function() return 80, 12 end
        env.C_GuildInfo = { GuildRoster = function() H.rosterRequests = H.rosterRequests + 1 end }
        env.Settings = {
            RegisterCanvasLayoutCategory = function(panel, name)
                H.settingsPanel = panel
                return { name = name }
            end,
            RegisterAddOnCategory = function(category) H.settingsCategory = category end,
        }
        env.GetUnspentTalentPoints = function() return H.talentPoints end
        -- Resets: H.dailyReset / H.weeklyReset em segundos (nil = o jogo não informa)
        -- Cliente moderno: índices das profissões (prof1, prof2, arqueologia, pesca, culinária, primeiros socorros).
        env.GetProfessions = function()
            local primary, secondary = {}, {}
            for i, p in ipairs(H.profs) do if p[4] then primary[#primary + 1] = i else secondary[#secondary + 1] = i end end
            return primary[1], primary[2], nil, nil, secondary[1], secondary[2]
        end
        env.GetProfessionInfo = function(index)
            local p = H.profs[index]
            if not p then return nil end
            return p[1], 136248, p[2], p[3]
        end
        env.C_DateAndTime = {
            GetSecondsUntilDailyReset = function() return H.dailyReset end,
            GetSecondsUntilWeeklyReset = function() return H.weeklyReset end,
        }
        env.C_Reputation = {
            GetWatchedFactionData = function()
                local f = H.faction
                if not f then return nil end
                return { name = f.name, reaction = f.reaction, currentReactionThreshold = f.min,
                         nextReactionThreshold = f.max, currentStanding = f.value, factionID = f.id }
            end,
            GetNumFactions = function() return H.factions and #H.factions or 0 end,
            GetFactionDataByIndex = function(i)
                local f = H.factions and H.factions[i]
                if not f then return nil end
                return { factionID = f.id, name = f.name, description = "", reaction = f.reaction,
                         currentReactionThreshold = f.min, nextReactionThreshold = f.max, currentStanding = f.value,
                         isHeader = f.header or false, isHeaderWithRep = f.hasRep or false, isCollapsed = f.collapsed or false,
                         isWatched = false, isChild = false }
            end,
        }
        env.Enum = { SpellBookSpellBank = { Player = 0 } }
        env.C_Spell = {
            GetSpellName = function(id) local spell = H.spells[id]; return spell and spell[1] end,
            GetSpellTexture = function(id) return H.spells[id] and (100000 + id) or nil end,
            GetSpellDescription = function(id) return H.spellDesc and H.spellDesc[id] or "" end,
            GetSchoolString = function(mask)
                local pt = { [1] = "Físico", [2] = "Sagrado", [4] = "Fogo", [8] = "Natureza", [16] = "Gelo", [32] = "Sombra", [64] = "Arcano" }
                local en = { [1] = "Physical", [2] = "Holy", [4] = "Fire", [8] = "Nature", [16] = "Frost", [32] = "Shadow", [64] = "Arcane" }
                return ((opts.locale == "enUS") and en or pt)[mask]
            end,
            GetSpellSubtext = function(id) return rankText(id, "Grau") end,
        }
        -- Medidor de dano do jogo (3.35): H.meter = { sessions = { {sessionID, name, durationSeconds} },
        -- by = { [id] = { [tipo] = sessão } }, src = { [id] = { [tipo] = { [guid] = fonte } } } } (formato lido no WoW Forever)
        H.meter = H.meter or { sessions = {}, by = {}, src = {} }
        env.C_DamageMeter = {
            IsDamageMeterAvailable = function() return H.meter ~= nil end,
            GetAvailableCombatSessions = function() return H.meter and H.meter.sessions or {} end,
            GetCombatSessionFromID = function(id, kind) return H.meter and H.meter.by[id] and H.meter.by[id][kind] end,
            GetCombatSessionSourceFromID = function(id, kind, guid)
                local s = H.meter and H.meter.src[id] and H.meter.src[id][kind]
                return s and s[guid]
            end,
            ResetAllCombatSessions = function() H.meterReset = true end, -- o Farol nunca pode chamar
        }
        env.C_SpellBook = {
            GetNumSpellBookSkillLines = function() return 1 end,
            GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = #H.book } end,
            GetSpellBookItemInfo = function(index)
                local id = H.book[index]
                local spell = H.spells[id]
                if spell then return { spellID = id, name = spell[1], subName = rankText(id, "Grau") } end
            end,
        }
    end

    if opts.secret then
        -- Simula valores bloqueados: o número 15 (durabilidade) é "secreto" e a zona dá erro.
        env.issecretvalue = function(v) return v == 15 end
        env.GetRealZoneText = function() error("blocked by the game") end
    end

    ---------------------------------------------------------------------------
    -- Ajudantes para os testes
    ---------------------------------------------------------------------------

    function H:load()
        local ns = {}
        for _, file in ipairs(ADDON_FILES) do
            local chunk, err
            if setfenv then
                chunk, err = loadfile(ADDON_DIR .. file)
                if chunk then setfenv(chunk, env) end
            else
                chunk, err = loadfile(ADDON_DIR .. file, "t", env)
            end
            assert(chunk, err)
            chunk("Farol", ns)
        end
        self.ns = ns
        return self
    end

    function H:event(name, ...)
        if name ~= "QUEST_LOG_UPDATE" then self:questSync() end
        if name == "PLAYER_LOGOUT" then self.loggingOut = true end
        for _, frame in ipairs(self.frames) do
            if frame._events[name] and frame._scripts.OnEvent then
                frame._scripts.OnEvent(frame, name, ...)
            end
        end
        self.loggingOut = nil
    end

    -- Carrega o addon e simula a entrada no mundo.
    function H:login(savedDB, savedCharDB)
        env.FarolDB = savedDB
        env.FarolCharDB = savedCharDB
        self:load()
        self.questSig, self.profSig, self.bindSig = nil, nil, nil; self:questSync() -- ponto de partida: mudanças daqui em diante disparam QUEST_LOG_UPDATE
        self:event("ADDON_LOADED", "Farol")
        self:event("PLAYER_ENTERING_WORLD")
        return self
    end

    -- Avança o relógio e roda OnUpdate dos frames visíveis (como o jogo faz).
    -- O jogo dispara QUEST_LOG_UPDATE quando o diário muda (o Farol guarda a leitura até isso, 3.60.2): o simulador
    -- confere H.quests e as funções do diário antes de cada passo e dispara o evento se algo mudou.
    function H:questSync()
        local parts = {}
        for i, q in ipairs(self.quests or {}) do
            parts[#parts + 1] = i
            for _, k in ipairs({ "title", "level", "done", "failed", "header", "collapsed", "hidden", "have", "need", "xp", "money" }) do
                parts[#parts + 1] = tostring(q[k])
            end
        end
        local log = env.C_QuestLog
        parts[#parts + 1] = tostring(self.questMax) .. tostring(self.xp and self.xp.level)
        parts[#parts + 1] = log and (tostring(log.GetNumQuestLogEntries) .. tostring(log.GetInfo) .. tostring(log.IsComplete)
            .. tostring(log.GetQuestObjectives) .. tostring(log.GetMaxNumQuestsCanAccept)) or ""
        for _, k in ipairs({ "GetNumQuestLogEntries", "GetQuestLogTitle", "GetQuestLogRewardXP", "GetQuestLogRewardMoney",
            "UnitLevel", "UnitXP", "UnitXPMax", "GetQuestLogLeaderBoard" }) do
            parts[#parts + 1] = tostring(env[k])
        end
        local sig = table.concat(parts, "\1")
        if self.questSig ~= nil and sig ~= self.questSig then
            self.questSig = sig
            self:event("QUEST_LOG_UPDATE")
        end
        self.questSig = sig
        -- 3.62.1: profissões e Pedra de Regresso também ficam guardadas até o jogo avisar (SKILL_LINES_CHANGED,
        -- HEARTHSTONE_BOUND): o simulador dispara o evento quando o teste muda H.profs/H.skillLines/H.bind ou as funções.
        local pp = { tostring(env.GetProfessions), tostring(env.GetProfessionInfo), tostring(env.GetNumSkillLines),
            tostring(env.GetSkillLineInfo) }
        for _, list in ipairs({ self.profs or {}, self.skillLines or {} }) do
            pp[#pp + 1] = "#" .. #list
            for _, e in ipairs(list) do
                for k = 1, 5 do pp[#pp + 1] = tostring(e[k]) end
            end
        end
        local psig = table.concat(pp, "\1")
        if self.profSig ~= nil and psig ~= self.profSig then self.profSig = psig; self:event("SKILL_LINES_CHANGED") end
        self.profSig = psig
        local bsig = tostring(self.bind) .. "\1" .. tostring(env.GetBindLocation)
        if self.bindSig ~= nil and bsig ~= self.bindSig then self.bindSig = bsig; self:event("HEARTHSTONE_BOUND") end
        self.bindSig = bsig
    end

    function H:update(seconds)
        self:questSync()
        self.now = self.now + seconds
        for _, frame in ipairs(self.frames) do
            if frame._shown and frame._scripts.OnUpdate then
                frame._scripts.OnUpdate(frame, seconds)
            end
        end
    end

    -- 3.80: o tooltip completo da barra (Shift com o mouse no fundo dela); o de um item é curto.
    function H:fullTip()
        local before = self.shift
        self.shift = true
        env.FarolFrame._scripts.OnEnter(env.FarolFrame)
        self.shift = before
    end
    function H:slash(text) self:questSync(); env.SlashCmdList.FAROL(text) end

    -- Mostra o texto como o chat do WoW: tira códigos de cor/ícone/link e "||" vira "|".
    function H.strip(text)
        text = tostring(text or "")
        text = string.gsub(text, "||", "\1")
        text = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
        text = string.gsub(text, "|cnIQ%d:", "")
        text = string.gsub(text, "|r", "")
        text = string.gsub(text, "|T[^|]*|t", "")
        text = string.gsub(text, "|Hitem:[^|]*|h", "")
        text = string.gsub(text, "|h", "")
        text = string.gsub(text, "\1", "|")
        return text
    end

    -- Células visíveis da barra, na ordem (cada informação é um texto próprio, numa grade).
    function H:cells()
        local list = {}
        for _, fs in ipairs(env.FarolFrame._fontStrings) do
            if fs.farolCell and fs:IsShown() then list[#list + 1] = fs end
        end
        table.sort(list, function(a, b) return a.farolCell < b.farolCell end)
        return list
    end
    -- Texto da barra com códigos (ícones, cores), células separadas por "   ".
    function H:barRaw()
        local texts = {}
        for _, cell in ipairs(self:cells()) do texts[#texts + 1] = cell._text or "" end
        return table.concat(texts, "   ")
    end
    function H:bar() return H.strip(self:barRaw()) end
    function H:lastMsg() return H.strip(self.msgs[#self.msgs]) end
    function H:click(button, mouse) button._scripts.OnClick(button, mouse or "LeftButton") end
    function H:check(checkButton, value)
        checkButton._checked = value
        self:click(checkButton)
    end
    function H:text(object) return H.strip(object._text) end

    -- Frames por tipo, na ordem de criação.
    function H:framesOf(kind)
        local list = {}
        for _, frame in ipairs(self.frames) do
            if frame._kind == kind then table.insert(list, frame) end
        end
        return list
    end

    return H
end

Mock.Frame = Frame -- usado pelo verificador de layout (tests/layout_check.lua)
return Mock
