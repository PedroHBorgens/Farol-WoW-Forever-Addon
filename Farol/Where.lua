--[[
  Farol - onde está o item (3.39)

  O jogo só mostra a um addon os itens do personagem que está jogando. Por isso o Farol ANOTA o que cada um dos seus
  personagens tem nas bolsas, no banco e vestido, e a busca mostra o que foi visto por último de cada um.

  FarolDB.whereChars[reino][nome] = { t = quando as bolsas foram lidas, kt = quando o banco foi lido (nil = nunca),
      b = { [id] = quantidade } (bolsas), k = { [id] = quantidade } (banco), e = { [id] = quantidade } (vestido) }
      (20 reinos x 60 personagens; até 600 itens diferentes nas bolsas e no banco, 30 vestidos; só os próprios)
  FarolDB.whereNames[id] = { n = nome (<= 80 letras), q = qualidade, t = quando foi visto } (máx. 4000, os mais recentes)

  Sempre ligado (decisão do dono, 3.41.1: não há como desligar e não está nos Primeiros passos); a linha no tooltip
  do item é uma opção à parte, desligada (db.itemWhereTip).
  Correio (3.42): com o registro do correio ligado (Mail.lua), os itens das cartas que ainda não expiraram entram na
  busca como mais um lugar (campo "m", coluna CORREIO); nada do correio é salvo aqui.
  Só lê: o banco só é lido enquanto o próprio jogador o deixa aberto; nunca move, usa ou vende itens; nada é enviado
  e não há pedido ao servidor. Tudo é validado ao carregar.
]]

local _, ns = ...
local Where = {}
ns.Where = Where

local MAX_REALMS, MAX_NAMES = 20, 60
local MAX_ITEMS, MAX_EQUIP = 600, 30
local MAX_DICT = 4000
local MAX_ID = 10000000
local MAX_COUNT = 1000000
local NAME_MAX = 80 -- 3.80.2 (era 40: cortava nomes compridos)
local SCAN_DELAY = 2       -- segundos depois de uma mudança nas bolsas
local BANK_DELAY = 0.5
local ROWS = 16
local ROW_H = 24
local SEEN_ROWS = 5
local TIP_MAX = 5
local CHAT_MAX = 5

local STRINGS = {
    pt = {
        help_where     = "  /farol onde [item]    - onde está o item: bolsas, banco e vestido de todos os personagens",
        tool_where     = "Onde está o item...",   tool_where_desc = "bolsas e banco de todos os personagens",
        news_where     = "Onde está o item: procure um item nas bolsas, no banco e no que está vestido de todos os seus personagens (/farol onde)",
        hub_where      = "Onde está o item",
        hub_forget_where = "%d itens anotados",   hub_forget_where_1 = "1 item anotado",
        wh_title       = "Onde está o item",
        wh_sub         = "bolsas, banco e vestido de todos os personagens",
        wh_search      = "Procurar item...",
        wh_f_all       = "Todos",  wh_f_b = "Bolsas",  wh_f_k = "Banco",  wh_f_e = "Vestido",
        wh_col_char    = "PERSONAGEM", wh_col_b = "BOLSAS", wh_col_k = "BANCO", wh_col_e = "VESTIDO", wh_col_m = "CORREIO", wh_col_seen = "VISTO",
        wh_chars       = "%d personagens",        wh_chars_1 = "1 personagem",
        wh_in_b        = "bolsas",  wh_in_k = "banco",  wh_in_e = "vestido",  wh_in_m = "correio",
        wh_count       = "%d itens com \"%s\"",    wh_count_1 = "1 item com \"%s\"",
        wh_all         = "%d itens anotados",      wh_all_1 = "1 item anotado",
        wh_click       = "clique num item para ver onde está",
        wh_none        = "Nenhum item com \"%s\".",
        wh_empty       = "Nada anotado ainda.",
        wh_you         = "%s (você)",
        wh_now         = "agora",
        wh_never       = "nunca aberto",
        wh_seen_title  = "Anotado",               wh_seen_sub = "o que o Farol já viu",
        wh_seen_b      = "bolsas: %s",            wh_seen_k = "banco: %s",
        wh_more        = "e mais %d personagens", wh_more_1 = "e mais 1 personagem",
        wh_bank_note   = "O banco só é lido quando você o abre. Abra-o uma vez em cada personagem.",
        wh_opts_title  = "Opções",
        wh_tip_opt     = "Mostrar onde está no tooltip dos itens",
        wh_clear       = "Apagar anotações",
        wh_clear_ask   = "Apagar %d personagens?", wh_clear_ask_1 = "Apagar 1 personagem?",
        wh_cleared     = "onde está o item: anotações apagadas.",
        wh_tip_on      = "onde está o item no tooltip dos itens: ligado.",
        wh_tip_off     = "onde está o item no tooltip dos itens: desligado.",
        wh_tip_prefix  = "Farol:",
        wh_chat_head   = "Onde está \"%s\":",
        wh_chat_line   = "%s: %d — %s",
        wh_chat_none   = "nenhum item com \"%s\" anotado.",
        wh_chat_more   = "... e mais %d itens (veja na janela: /farol onde).",
        wh_chat_more_1 = "... e mais 1 item (veja na janela: /farol onde).",
        wh_always      = "onde está o item fica sempre ligado; só a linha no tooltip do item é opcional (/farol onde tooltip).",
        wh_usage       = "uso: /farol onde [item||tooltip||limpar]",
        wh_unknown     = "item %d",
    },
    en = {
        help_where     = "  /farol where [item]   - where is the item: bags, bank and equipped of all your characters",
        tool_where     = "Where is the item...",  tool_where_desc = "bags and bank of all your characters",
        news_where     = "Where is the item: search an item in the bags, bank and equipped gear of all your characters (/farol where)",
        hub_where      = "Where is the item",
        hub_forget_where = "%d noted items",      hub_forget_where_1 = "1 noted item",
        wh_title       = "Where is the item",
        wh_sub         = "bags, bank and equipped of all characters",
        wh_search      = "Search item...",
        wh_f_all       = "All",  wh_f_b = "Bags",  wh_f_k = "Bank",  wh_f_e = "Equipped",
        wh_col_char    = "CHARACTER", wh_col_b = "BAGS", wh_col_k = "BANK", wh_col_e = "EQUIPPED", wh_col_m = "MAIL", wh_col_seen = "SEEN",
        wh_chars       = "%d characters",         wh_chars_1 = "1 character",
        wh_in_b        = "bags",  wh_in_k = "bank",  wh_in_e = "equipped",  wh_in_m = "mail",
        wh_count       = "%d items with \"%s\"",   wh_count_1 = "1 item with \"%s\"",
        wh_all         = "%d noted items",         wh_all_1 = "1 noted item",
        wh_click       = "click an item to see where it is",
        wh_none        = "No item with \"%s\".",
        wh_empty       = "Nothing noted yet.",
        wh_you         = "%s (you)",
        wh_now         = "now",
        wh_never       = "never opened",
        wh_seen_title  = "Noted",                 wh_seen_sub = "what Farol has seen",
        wh_seen_b      = "bags: %s",              wh_seen_k = "bank: %s",
        wh_more        = "and %d more characters", wh_more_1 = "and 1 more character",
        wh_bank_note   = "The bank is only read while you have it open. Open it once on each character.",
        wh_opts_title  = "Options",
        wh_tip_opt     = "Show where it is in item tooltips",
        wh_clear       = "Clear notes",
        wh_clear_ask   = "Clear %d characters?",  wh_clear_ask_1 = "Clear 1 character?",
        wh_cleared     = "where is the item: notes cleared.",
        wh_tip_on      = "where is the item in item tooltips: on.",
        wh_tip_off     = "where is the item in item tooltips: off.",
        wh_tip_prefix  = "Farol:",
        wh_chat_head   = "Where is \"%s\":",
        wh_chat_line   = "%s: %d — %s",
        wh_chat_none   = "no noted item with \"%s\".",
        wh_chat_more   = "... and %d more items (see the window: /farol where).",
        wh_chat_more_1 = "... and 1 more item (see the window: /farol where).",
        wh_always      = "where is the item is always on; only the line in the item tooltip is optional (/farol where tooltip).",
        wh_usage       = "usage: /farol where [item||tooltip||clear]",
        wh_unknown     = "item %d",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

-- Inteiro dentro da faixa (nada de fração, NaN, infinito ou valor bloqueado).
local function Int(v, lo, hi)
    if type(v) ~= "number" or v ~= v or v ~= math.floor(v) or v < lo or v > hi then return nil end
    if ns.IsSecret and ns.IsSecret(v) then return nil end
    return v
end
local function Clean(text, limit)
    if ns.Farm and ns.Farm.CleanName then return ns.Farm.CleanName(text, limit or NAME_MAX) end
    return ""
end
local function Clock()
    local ok, t = pcall(time)
    return ok and Int(t, 0, 4e9) or 0
end

-- Sempre ligado (3.41.1): só depende de os dados salvos já estarem carregados.
function Where.Enabled()
    return DB() ~= nil
end
local function TipOn()
    local db = DB()
    return db and db.itemWhereTip == true or false
end

---------------------------------------------------------------------------
-- Dados salvos
---------------------------------------------------------------------------

-- Mapa { [id] = quantidade }, no máximo "max" itens (os de maior quantidade). Arquivo adulterado enorme: para de
-- olhar depois de max * 4 entradas (tempo limitado).
local function CleanMap(map, max)
    local out, n = {}, 0
    if type(map) ~= "table" then return out end
    local seen = 0
    for id, count in pairs(map) do
        seen = seen + 1
        if seen > max * 4 then break end
        id, count = Int(id, 1, MAX_ID), Int(count, 1, MAX_COUNT)
        if id and count then out[id] = count; n = n + 1 end
    end
    if n > max then out = ns.KeepRecent(out, max, function(c) return c end) end
    return out
end

local function CleanChar(info)
    if type(info) ~= "table" then return nil end
    local t, kt = Int(info.t, 0, 4e9), Int(info.kt, 0, 4e9)
    if not t and not kt then return nil end
    local c = { t = t, kt = kt }
    c.b = t and CleanMap(info.b, MAX_ITEMS) or {}
    c.e = t and CleanMap(info.e, MAX_EQUIP) or {}
    c.k = kt and CleanMap(info.k, MAX_ITEMS) or {}
    return c
end
local function Latest(info) return math.max(info.t or 0, info.kt or 0) end

function Where.SanitizeChars(saved)
    local clean = {}
    if type(saved) ~= "table" then return clean end
    local realms = 0
    for realm, chars in pairs(saved) do
        realms = realms + 1
        if realms > MAX_REALMS * 4 then break end
        if ns.ValidName(realm) and type(chars) == "table" then
            local list, count, seen = {}, 0, 0
            for name, info in pairs(chars) do
                seen = seen + 1
                if seen > MAX_NAMES * 4 then break end
                local entry = ns.ValidName(name) and CleanChar(info)
                if entry then list[name] = entry; count = count + 1 end
            end
            if count > 0 then clean[realm] = ns.KeepRecent(list, MAX_NAMES, Latest) end
        end
    end
    return ns.KeepRecent(clean, MAX_REALMS, function(chars)
        local latest = 0
        for _, info in pairs(chars) do latest = math.max(latest, Latest(info)) end
        return latest
    end)
end

-- Dicionário de nomes: 1) escolhe os mais recentes só pelos números (barato); 2) limpa o texto só desses.
function Where.SanitizeNames(saved)
    local clean = {}
    if type(saved) ~= "table" then return clean end
    local candidates = {}
    for id, entry in pairs(saved) do
        local iid = Int(id, 1, MAX_ID)
        if iid and type(entry) == "table" and type(entry.n) == "string" then
            candidates[iid] = { raw = entry, t = Int(entry.t, 0, 4e9) or 0 }
        end
    end
    for iid, c in pairs(ns.KeepRecent(candidates, MAX_DICT, function(e) return e.t end)) do
        local name = Clean(c.raw.n)
        if name ~= "" then clean[iid] = { n = name, q = Int(c.raw.q, 0, 8), t = c.t } end
    end
    return clean
end

local function Chars()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "whereChars")) ~= "table" then rawset(db, "whereChars", {}) end
    return rawget(db, "whereChars")
end
local function Names()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "whereNames")) ~= "table" then rawset(db, "whereNames", {}) end
    return rawget(db, "whereNames")
end
local namesCount -- quantos nomes há no dicionário (contado na primeira vez que precisa)

local function Me()
    if not ns.CurrentCharacter then return nil end
    local ok, name, realm = pcall(ns.CurrentCharacter)
    if ok and ns.ValidName(name) and ns.ValidName(realm) then return name, realm end
    return nil
end

-- A entrada deste personagem (cria se precisar e couber no limite).
local function MyEntry(create)
    local name, realm = Me()
    if not name then return nil end
    local chars = Chars()
    local list = chars[realm]
    if not list then
        if not create then return nil end
        local n = 0
        for _ in pairs(chars) do n = n + 1 end
        if n >= MAX_REALMS then return nil end
        list = {}
        chars[realm] = list
    end
    local entry = list[name]
    if not entry and create then
        local n = 0
        for _ in pairs(list) do n = n + 1 end
        if n >= MAX_NAMES then return nil end
        entry = { b = {}, k = {}, e = {} }
        list[name] = entry
    end
    return entry, name, realm
end

---------------------------------------------------------------------------
-- Leitura (só com a opção ligada; o banco só enquanto o jogador o deixa aberto)
---------------------------------------------------------------------------

local function LiveName(id)
    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if type(getInfo) ~= "function" then return nil end
    local ok, name, _, quality = pcall(getInfo, id)
    if not ok or type(name) ~= "string" then return nil end
    name = Clean(name)
    return name ~= "" and name or nil, Int(quality, 0, 8)
end

local function Learn(id, name, quality)
    local names = Names()
    local now = Clock()
    local cur = names[id]
    if not name then name, quality = LiveName(id) end
    if cur then
        cur.t = now
        if name and name ~= cur.n then cur.n = name end
        if quality then cur.q = quality end
        return
    end
    if not name then return end -- o jogo ainda não carregou o item: o nome vem numa próxima leitura
    if not namesCount then
        namesCount = 0
        for _ in pairs(names) do namesCount = namesCount + 1 end
    end
    if namesCount >= MAX_DICT + 500 then return end -- o próximo carregamento fica só com os mais recentes
    names[id] = { n = name, q = quality, t = now }
    namesCount = namesCount + 1
end

local function NumSlots(bag)
    if ns.Keep and ns.Keep.NumSlots then return ns.Keep.NumSlots(bag) end
    return 0
end

local function SlotItem(bag, slot)
    if not ns.ReadBagSlot then return nil end
    local ok, item, count, quality = pcall(ns.ReadBagSlot, bag, slot)
    if not ok or item == nil then return nil end
    local id, name
    if type(item) == "string" and ns.Farm then id, name = ns.Farm.ParseLink(item)
    elseif type(item) == "number" then id = Int(item, 1, MAX_ID) end
    if not id then return nil end
    return id, name, Int(count, 1, MAX_COUNT) or 1, Int(quality, 0, 8)
end

local function ReadContainers(bags)
    local map, slots, n = {}, 0, 0
    for _, bag in ipairs(bags) do
        local count = NumSlots(bag)
        slots = slots + count
        for slot = 1, count do
            local id, name, amount, quality = SlotItem(bag, slot)
            if id then
                if not map[id] then n = n + 1 end
                map[id] = math.min(MAX_COUNT, (map[id] or 0) + amount)
                Learn(id, name, quality)
            end
        end
    end
    if n > MAX_ITEMS then map = ns.KeepRecent(map, MAX_ITEMS, function(c) return c end) end
    return map, slots
end

local function LastBag()
    if not ns.LastBag then return 4 end
    local ok, value = pcall(ns.LastBag)
    return ok and Int(value, 0, 20) or 4
end

-- O que está vestido (espaços 1 a 19). Erro do jogo = nil (o que já estava anotado fica).
local function ReadEquipped()
    if type(GetInventoryItemID) ~= "function" then return nil end
    local map, n = {}, 0
    for slot = 1, 19 do
        local ok, id = pcall(GetInventoryItemID, "player", slot)
        if not ok then return nil end
        id = Int(id, 1, MAX_ID)
        if id and n < MAX_EQUIP then
            if not map[id] then n = n + 1 end
            map[id] = (map[id] or 0) + 1
            Learn(id)
        end
    end
    return map
end

function Where.ScanBags()
    if not Where.Enabled() then return false end
    local entry = MyEntry(true)
    if not entry then return false end
    local bags = {}
    for bag = 0, LastBag() do bags[#bags + 1] = bag end
    local map, slots = ReadContainers(bags)
    if slots == 0 then return false end -- o jogo não mostrou as bolsas: não apaga o que já estava anotado
    entry.b = map
    local worn = ReadEquipped()
    if worn then entry.e = worn end
    entry.t = Clock()
    Where.Touch()
    return true
end

local bankOpen = false

function Where.ScanBank()
    if not (Where.Enabled() and bankOpen and ns.Keep and ns.Keep.BankBags) then return false end
    local entry = MyEntry(true)
    if not entry then return false end
    local map, slots = ReadContainers(ns.Keep.BankBags(LastBag()))
    if slots == 0 then return false end
    entry.k = map
    entry.kt = Clock()
    Where.Touch()
    return true
end

---------------------------------------------------------------------------
-- Busca
---------------------------------------------------------------------------

local FIELDS = { b = "b", k = "k", e = "e", m = "m" }

local function NameOf(id)
    local saved = Names()[id]
    if saved then
        -- 3.80.2: nome gravado cortado em 40 letras por versões antigas: usa o do jogo quando ele responde
        if #saved.n >= 40 then
            local live, q = LiveName(id)
            if live and #live > #saved.n then saved.n = live; return live, q or saved.q end
        end
        return saved.n, saved.q
    end
    local name, quality = LiveName(id)
    if name then return name, quality end
    return string.format(T("wh_unknown"), id), nil
end
Where.NameOf = NameOf -- também usado pelo correio (Mail.lua)

-- Personagens do reino atual (o atual primeiro), com o que foi anotado de cada um.
-- 3.60.1: o que foi anotado mudou (bolsas, banco, esquecer personagem): as contas guardadas das receitas refazem.
function Where.Touch()
    if ns.Recipes and ns.Recipes.Touch then pcall(ns.Recipes.Touch) end
end

local function RealmChars()
    local me, realm = Me()
    local out = {}
    local list = realm and Chars()[realm]
    if type(list) ~= "table" then return out end
    for name, info in pairs(list) do
        if type(info) == "table" then out[#out + 1] = { name = name, info = info, me = name == me } end
    end
    table.sort(out, function(a, b)
        if a.me ~= b.me then return a.me end
        return a.name < b.name
    end)
    return out
end
Where.RealmChars = RealmChars

-- filter: nil/"all", "b", "k" ou "e". query: parte do nome (sem diferença de maiúsculas) ou um link de item.
-- person (3.83, opcional): só os itens deste personagem.
function Where.Search(query, filter, person)
    query = type(query) == "string" and query or ""
    if #query > 400 then query = "" end
    local wantId = ns.Farm and ns.Farm.ParseLink(query)
    local wanted = not wantId and string.lower(Clean(query)) or ""
    local only = FIELDS[filter or ""]
    local byId, out = {}, {}
    local _, realm = Me()
    for _, c in ipairs(RealmChars()) do if not person or c.name == person then
        -- correio (3.42, Mail.lua): só com o registro do correio ligado e só as cartas que ainda não expiraram
        local mail, mailT
        if ns.Mail and ns.Mail.Items and realm then
            local ok, map, t = pcall(ns.Mail.Items, realm, c.name)
            if ok and type(map) == "table" then mail, mailT = map, t end
        end
        for _, field in ipairs({ "b", "k", "e", "m" }) do
            if not only or only == field then
                local source = field == "m" and (mail or {}) or (c.info[field] or {})
                for id, count in pairs(source) do
                    if not wantId or id == wantId then
                        local r = byId[id]
                        if not r then
                            local name, quality = NameOf(id)
                            if wanted == "" or string.find(string.lower(name), wanted, 1, true) then
                                r = { id = id, n = name, q = quality, total = 0, chars = {}, byName = {} }
                                byId[id] = r
                                out[#out + 1] = r
                            else
                                byId[id] = false
                            end
                        end
                        if r then
                            local who = r.byName[c.name]
                            if not who then
                                who = { name = c.name, me = c.me, b = 0, k = 0, e = 0, m = 0, t = c.info.t, kt = c.info.kt,
                                        mt = mailT, total = 0 }
                                r.byName[c.name] = who
                                r.chars[#r.chars + 1] = who
                            end
                            who[field] = who[field] + count
                            who.total = who.total + count
                            r.total = r.total + count
                        end
                    end
                end
            end
        end
    end end
    for _, r in ipairs(out) do
        table.sort(r.chars, function(a, b)
            if a.me ~= b.me then return a.me end
            if a.total ~= b.total then return a.total > b.total end
            return a.name < b.name
        end)
        r.byName = nil
    end
    table.sort(out, function(a, b)
        local la, lb = string.lower(a.n), string.lower(b.n)
        if la ~= lb then return la < lb end
        return a.id < b.id
    end)
    return out
end

-- 3.58: quanto os personagens do reino têm de um item (bolsas, banco, vestido e correio). Devolve o total e o mesmo
-- registro de Where.Search ({ id, n, chars = { {name, me, b, k, e, m, total} } }) para Where.Parts; nil se ninguém tem.
local HOLD_FIELDS = { "b", "k", "e", "m" }
-- memo (3.60.1, opcional): tabela que quem chama passa vazia e reaproveita em várias contas seguidas (os materiais
-- de uma receita): a lista de personagens e o correio de cada um são montados uma vez só. Sem memo, monta na hora.
local function MailOf(memo, realm, name)
    if not (ns.Mail and ns.Mail.Items and realm) then return nil end
    if memo and memo.mail and memo.mail[name] ~= nil then return memo.mail[name] or nil end
    local ok, map = pcall(ns.Mail.Items, realm, name)
    map = ok and type(map) == "table" and map or nil
    if memo then memo.mail = memo.mail or {}; memo.mail[name] = map or false end
    return map
end
function Where.Holdings(id, memo)
    if type(id) ~= "number" or id ~= id or id < 1 or id ~= math.floor(id) then return 0, nil end
    if type(memo) ~= "table" then memo = nil end
    local r
    local _, realm = Me()
    local chars = memo and memo.chars
    if not chars then
        chars = RealmChars()
        if memo then memo.chars = chars end
    end
    for _, c in ipairs(chars) do
        local who -- só para quem tem o item (3.60.1: antes, uma tabela por personagem a cada conta)
        for _, field in ipairs(HOLD_FIELDS) do
            local source = field == "m" and MailOf(memo, realm, c.name) or (field ~= "m" and c.info[field])
            local count = type(source) == "table" and tonumber(source[id]) or 0
            if count and count == count and count > 0 and count < 1e9 then
                if not who then who = { name = c.name, me = c.me, b = 0, k = 0, e = 0, m = 0, total = 0 } end
                who[field] = who[field] + count; who.total = who.total + count
            end
        end
        if who then
            r = r or { id = id, total = 0, chars = {} }
            r.chars[#r.chars + 1] = who; r.total = r.total + who.total
        end
    end
    if not r then return 0, nil end
    r.n = NameOf(id)
    table.sort(r.chars, function(a, b)
        if a.me ~= b.me then return a.me end
        if a.total ~= b.total then return a.total > b.total end
        return a.name < b.name
    end)
    return r.total, r
end

-- "Mira 20 (banco)": um personagem numa linha curta (tooltip e chat).
local function Part(who)
    local text = who.name .. " " .. who.total
    if who.k == who.total then text = text .. " (" .. T("wh_in_k") .. ")"
    elseif who.e == who.total then text = text .. " (" .. T("wh_in_e") .. ")"
    elseif who.m == who.total then text = text .. " (" .. T("wh_in_m") .. ")" end
    return text
end
local function Parts(r, max)
    local parts = {}
    for i, who in ipairs(r.chars) do
        if i > max then parts[#parts + 1] = "+" .. (#r.chars - max); break end
        parts[#parts + 1] = Part(who)
    end
    return table.concat(parts, " · ")
end
Where.Parts = Parts

---------------------------------------------------------------------------
-- Linha no tooltip do item (opcional). O gancho é o mesmo dos itens guardados (Keep.HookTooltip): registrado só
-- quando o jogador liga, cada chamada protegida, só ACRESCENTA uma linha.
---------------------------------------------------------------------------

function Where.AddTooltipLine(tooltip, data)
    if not (TipOn() and tooltip and tooltip.AddLine and ns.Keep and ns.Keep.TooltipItemId) then return end
    local id = ns.Keep.TooltipItemId(tooltip, data)
    if not Int(id, 1, MAX_ID) then return end
    local r = Where.Search(string.format("|Hitem:%d|h", id))[1]
    if not r or r.total <= 0 then return end
    tooltip:AddLine(T("wh_tip_prefix") .. " " .. Parts(r, TIP_MAX), 1, 0.84, 0.35, true)
end

---------------------------------------------------------------------------
-- Ligar, desligar, apagar e esquecer um personagem
---------------------------------------------------------------------------

local dirty, dirtyAt, bankDirty = false, 0, false
local window, RefreshWindow
local query, filter, selected, offset = "", "all", nil, 0
local onlyWho -- 3.83: aberta pela ficha de um personagem: só os itens dele (só na sessão)

function Where.Refresh()
    if RefreshWindow then pcall(RefreshWindow) end
end

function Where.SetTip(value)
    local db = DB()
    if not db then return end
    db.itemWhereTip = value == true
    if db.itemWhereTip and ns.Keep then pcall(ns.Keep.HookTooltip) end
    Print(db.itemWhereTip and T("wh_tip_on") or T("wh_tip_off"))
    Where.Refresh()
end

function Where.CountChars()
    local n = 0
    for _, list in pairs(Chars()) do
        if type(list) == "table" then for _ in pairs(list) do n = n + 1 end end
    end
    return n
end

function Where.Clear()
    local db = DB()
    if not db then return end
    rawset(db, "whereChars", {})
    rawset(db, "whereNames", {})
    namesCount = 0
    selected, offset = nil, 0
    Print(T("wh_cleared"))
    if Where.Enabled() then pcall(Where.ScanBags); pcall(Where.ScanBank) end
    Where.Refresh()
end

-- Quantos itens diferentes estão anotados de um personagem (para a confirmação de "esquecer", Core/Hub).
function Where.Count(realm, name)
    local list = Chars()[realm]
    local info = type(list) == "table" and list[name]
    if type(info) ~= "table" then return 0 end
    local ids, n = {}, 0
    for _, field in ipairs({ "b", "k", "e" }) do
        for id in pairs(info[field] or {}) do if not ids[id] then ids[id] = true; n = n + 1 end end
    end
    return n
end
-- "Esquecer todos" (Core): fica só o personagem atual deste reino.
function Where.KeepOnly(realm, name)
    local list = Chars()[realm]
    if type(list) ~= "table" then return end
    for other in pairs(list) do if other ~= name then list[other] = nil end end
    Where.Touch()
end
function Where.Forget(realm, name)
    local chars = Chars()
    if type(chars[realm]) == "table" then
        chars[realm][name] = nil
        if next(chars[realm]) == nil then chars[realm] = nil end
    end
    Where.Touch()
end
function Where.Take(realm, name)
    local list = Chars()[realm]
    local entry = type(list) == "table" and list[name] or nil
    Where.Forget(realm, name)
    return type(entry) == "table" and entry or nil
end
function Where.Put(realm, name, entry)
    if type(entry) ~= "table" or type(realm) ~= "string" or type(name) ~= "string" then return end
    local chars = Chars()
    chars[realm] = chars[realm] or {}
    if chars[realm][name] == nil then chars[realm][name] = entry end
    Where.Touch()
end

---------------------------------------------------------------------------
-- Janela (estilo simples) — dentro da Central ganha o visual em cartões (frame.farolDetail)
---------------------------------------------------------------------------

local LIST_W, SIDE_X, SIDE_W = 470, 488, 272
local FILTERS = { "all", "b", "k", "e" }
local FILTER_KEY = { all = "wh_f_all", b = "wh_f_b", k = "wh_f_k", e = "wh_f_e" }
-- Colunas das linhas de personagem (x, largura, alinhamento)
local COLS = { { 54, 100, "LEFT" }, { 158, 44, "RIGHT" }, { 206, 44, "RIGHT" }, { 254, 56, "RIGHT" }, { 314, 50, "RIGHT" },
               { 368, 104, "RIGHT" } } -- 3.42: coluna do correio; VISTO na fonte pequena para caber

local function Kit() return ns.Hub and ns.Hub.Kit end
-- 3.56: na Central (visual novo) a janela ganha o espaço que sobra: "ext" px a mais de largura (vão para o nome e a
-- coluna do personagem) e "fit" linhas na lista (16 no tamanho de sempre).
local MAX_ROWS = 40
local ext, fit = 0, ROWS

local function When(t, me)
    if me then return T("wh_now") end
    if not t then return T("wh_never") end
    return ns.FormatWhen and ns.FormatWhen(t) or "--"
end

-- Quantidade: até 99999 por extenso; acima disso curta ("999k", "2.0M"), para caber na coluna.
local function Num(n)
    if n >= 1000000 then return string.format("%.1fM", math.floor(n / 100000) / 10) end
    if n >= 100000 then return math.floor(n / 1000) .. "k" end
    return tostring(n)
end

local function QualityColor(q)
    if not q or q == 1 or type(GetItemQualityColor) ~= "function" then return nil end
    local ok, r, g, b = pcall(GetItemQualityColor, q)
    if ok and type(r) == "number" and type(g) == "number" and type(b) == "number" then return ns.ReadableColor(r, g, b) end
    return nil
end

Where.Short, Where.QualityColor = Num, QualityColor -- 3.84: também usados pela ficha do item (ItemSheet.lua)

local function CreateRow(frame, i)
    local row = CreateFrame("Button", "FarolWhereRow" .. i, frame)
    row:SetSize(LIST_W - 22, ROW_H - 2)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20); row.icon:SetPoint("LEFT", 4, 0)
    local function Fs(template, x, w, justify)
        local fs = row:CreateFontString(nil, "OVERLAY", template)
        fs:SetPoint("LEFT", row, "LEFT", x, 0); fs:SetWidth(w); fs:SetJustifyH(justify or "LEFT")
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        return fs
    end
    -- linha de item: nome, onde (curto) e total
    row.name = Fs("GameFontHighlight", 30, 280)
    row.info = ns.Dim(Fs("GameFontHighlightSmall", 314, 78))
    row.total = Fs("GameFontHighlight", 396, 52, "RIGHT")
    -- cabeçalho e linhas de personagem: as colunas
    row.cols = {}
    for c, col in ipairs(COLS) do row.cols[c] = Fs("GameFontHighlight", col[1] - 24, col[2], col[3]) end
    row:SetScript("OnClick", function(self)
        if self.kind == "item" and self.r then
            -- 3.84: na Central o clique abre a ficha do item; com janelas soltas, a lista de personagens embaixo da linha
            if frame.farolInHub and ns.ItemSheet and ns.ItemSheet.Open(self.r.id) then return end
            selected = selected ~= self.r.id and self.r.id or nil
            pcall(RefreshWindow)
        end
    end)
    -- o item inteiro (nome comprido, o que ele faz) no tooltip do próprio jogo, só leitura
    row:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        if self.kind == "char" and self.fullName then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(self.fullName, 1, 1, 1); GameTooltip:Show()
            return
        end
        if self.kind ~= "item" or not self.r then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if not (GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, self.r.id)) then
            GameTooltip:AddLine(self.r.n, 1, 1, 1)
        end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta) Where.Scroll(-(tonumber(delta) or 0) * 3) end)
    return row
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolWhere", UIParent, ns.backdropTemplate)
    frame:SetSize(770, 566)
    frame:SetPoint("CENTER", 0, 20)
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    end
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOP", 0, -18)
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    frame.farolClose = close
    close:SetPoint("TOPRIGHT", -6, -6)
    -- Busca
    local box = CreateFrame("EditBox", "FarolWhereSearch", frame, "InputBoxTemplate")
    box:SetSize(150, 22)
    box:SetAutoFocus(false)
    box:SetMaxLetters(255)
    box:SetScript("OnTextChanged", function(self)
        local text = self:GetText() or ""
        if text ~= query then query = text; selected, offset = nil, 0; pcall(RefreshWindow) end
    end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    frame.search = box
    ns.Placeholder(box, "wh_search")
    frame.filters = {}
    for i, key in ipairs(FILTERS) do
        local b = CreateFrame("Button", "FarolWhereFilter" .. i, frame, "UIPanelButtonTemplate")
        b:SetSize(72, 22)
        b.key = key
        b:SetScript("OnClick", function(self) filter = self.key; selected, offset = nil, 0; pcall(RefreshWindow) end)
        frame.filters[i] = b
    end
    frame.everyone = CreateFrame("Button", "FarolWhereEveryone", frame, "UIPanelButtonTemplate")
    frame.everyone:SetSize(170, 22)
    frame.everyone:SetScript("OnClick", function() onlyWho, selected, offset = nil, nil, 0; pcall(RefreshWindow) end)
    frame.rows = {}
    for i = 1, MAX_ROWS do frame.rows[i] = CreateRow(frame, i) end
    -- Desligado / opções
    frame.clear = CreateFrame("Button", "FarolWhereClear", frame, "UIPanelButtonTemplate")
    frame.clear:SetSize(170, 22)
    frame.clear:SetScript("OnClick", function(self)
        if ns.ConfirmClick then ns.ConfirmClick(self, Where.CountChars(), "wh_clear_ask", Where.Clear) else Where.Clear() end
    end)
    local check = CreateFrame("CheckButton", "FarolWhereTip", frame, "UICheckButtonTemplate")
    check:SetSize(24, 24)
    check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    check.label:SetPoint("TOPLEFT", check, "TOPRIGHT", 2, -5)
    check.label:SetWidth(SIDE_W - 56); check.label:SetJustifyH("LEFT")
    check:SetScript("OnClick", function(self) Where.SetTip(self:GetChecked() and true or false) end)
    frame.tip = check
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(RefreshWindow) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function()
        if Where.Enabled() then pcall(Where.ScanBags) end -- a busca usa as bolsas de agora deste personagem
        pcall(RefreshWindow)
    end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolWhere")
    ns.MakeToplevel(frame)
    return frame
end

-- A caixa de busca não entra aqui (3.53.1): no jogo, esconder uma caixa de texto tira o foco dela, e a cada letra
-- digitada o jogador tinha de clicar de novo na caixa.
local function HideAll(frame)
    for _, row in ipairs(frame.rows) do row:Hide() end
    for _, b in ipairs(frame.filters) do b:Hide() end
    frame.clear:Hide(); frame.tip:Hide(); frame.everyone:Hide()
    local K = Kit()
    if K then K.ShowPanels(frame, false) end
end

-- Lista que aparece: um item por linha; o item escolhido ganha embaixo o cabeçalho e uma linha por personagem.
local function Lines(results)
    local lines = {}
    for _, r in ipairs(results) do
        lines[#lines + 1] = { kind = "item", r = r }
        if r.id == selected then
            lines[#lines + 1] = { kind = "head" }
            for _, who in ipairs(r.chars) do lines[#lines + 1] = { kind = "char", who = who } end
            -- quem sabe fazer (Recipes.lua, 3.43: só com o registro de receitas ligado)
            local makers = ns.Recipes and ns.Recipes.Crafters and ns.Recipes.Crafters(r.id) or {}
            if #makers > 0 then
                local can = ns.Recipes.CanMake and ns.Recipes.CanMake(r.id)
                lines[#lines + 1] = { kind = "craft", makers = makers, can = can }
            end
        end
    end
    return lines
end

-- Largura a mais da coluna do personagem na linha de item (3.80.2): parte do espaço que sobra na Central moderna.
local function InfoExtra() return math.min(130, math.floor(ext / 2)) end

local function ShowRow(row, line)
    row.kind, row.r = line.kind, line.r
    for _, fs in ipairs(row.cols) do fs:Hide() end
    row.icon:Hide(); row.name:Hide(); row.info:Hide(); row.total:Hide()
    ns.Hub.Kit.Underline(row, row.name, false)
    if line.kind == "item" then
        local r = line.r
        row.icon:SetTexture(ns.ItemIcon and ns.ItemIcon(r.id) or nil); row.icon:Show()
        local nw = 280 + ext - InfoExtra()
        row.name:SetWidth(nw); row.name:SetFontObject("GameFontHighlight")
        local cut = ns.Search and ns.Search.Fit
        if cut then cut(row.name, r.n, nw) else row.name:SetText(r.n) end
        local cr, cg, cb = QualityColor(r.q)
        if cr then row.name:SetTextColor(cr, cg, cb) else row.name:SetTextColor(1, 1, 1) end
        row.name:Show()
        ns.Hub.Kit.Underline(row, row.name, true) -- 3.86: a linha inteira já abre a ficha
        if #r.chars == 1 then
            local who = r.chars[1]
            local place = ""
            if who.k == who.total then place = " · " .. T("wh_in_k")
            elseif who.e == who.total then place = " · " .. T("wh_in_e")
            elseif who.m == who.total then place = " · " .. T("wh_in_m") end
            -- 3.80.2: se não couber, quem encolhe é o nome; o lugar (banco/vestido/correio) aparece sempre
            row.info:SetText(place)
            local ok, pw = pcall(row.info.GetStringWidth, row.info)
            pw = place ~= "" and ok and type(pw) == "number" and pw == pw and math.ceil(pw * 1.05) or 0
            if cut then cut(row.info, who.name, 78 + InfoExtra() - pw, true) else row.info:SetText(who.name) end
            row.info:SetText((row.info:GetText() or who.name) .. place)
        else
            row.info:SetText(string.format(ns.TN("wh_chars", #r.chars), #r.chars))
        end
        row.info:Show()
        row.total:SetText(Num(r.total)); row.total:Show()
    elseif line.kind == "craft" then
        row.name:SetWidth(LIST_W + ext - 80); row.name:SetFontObject("GameFontHighlightSmall"); row.name:SetTextColor(1, 0.84, 0.35)
        local text = string.format(T("rc_craft"), table.concat(line.makers, ", "))
        -- 3.58: com os materiais anotados, quantas vezes dá para fazer com o que todos os personagens têm
        local can = line.can
        if type(can) == "number" then text = string.format(T("rc_craft_mats"), table.concat(line.makers, ", "), can) end
        local cut = ns.Search and ns.Search.Fit
        if cut then pcall(cut, row.name, text, LIST_W + ext - 80, true) else row.name:SetText(text) end
        row.name:Show()
    elseif line.kind == "head" then
        local keys = { "wh_col_char", "wh_col_b", "wh_col_k", "wh_col_e", "wh_col_m", "wh_col_seen" }
        for c, fs in ipairs(row.cols) do
            fs:SetFontObject("GameFontNormalSmall"); fs:SetText(T(keys[c])); fs:Show()
        end
    else
        local who = line.who
        -- o personagem atual já aparece como "agora" na coluna VISTO: o nome vai sem "(você)" para caber
        local values = { who.name,
            who.b > 0 and Num(who.b) or "-", who.k > 0 and Num(who.k) or "-", who.e > 0 and Num(who.e) or "-",
            who.m > 0 and Num(who.m) or "-",
            When(math.max(who.k > 0 and who.kt or 0, (who.b > 0 or who.e > 0) and who.t or 0, who.m > 0 and who.mt or 0), who.me) }
        for c, fs in ipairs(row.cols) do
            fs:SetFontObject(c == #row.cols and "GameFontHighlightSmall" or "GameFontHighlight"); fs:SetText(values[c]); fs:Show()
        end
        -- nome com sobrenome pode não caber na coluna: corta com "..." e o tooltip da linha mostra inteiro
        row.fullName = who.name
        local cut = ns.Search and ns.Search.Fit
        if cut then pcall(cut, row.cols[1], who.name, COLS[1][2] + ext) end
        if who.me and ns.C then row.cols[1]:SetText(ns.C.warn .. (row.cols[1]:GetText() or values[1]) .. "|r") end
    end
    row:Show()
end

local lastLines = 0
function Where.Scroll(step)
    offset = math.max(0, math.min(offset + (step or 0), math.max(0, lastLines - fit)))
    pcall(RefreshWindow)
end

RefreshWindow = function()
    if not window or not window:IsShown() then return end
    local frame = window
    local K = Kit()
    frame.title:SetText(T("wh_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    if not frame.clear.farolAsk then frame.clear:SetText(T("wh_clear")) end
    HideAll(frame)
    local top = frame.farolInHub and -10 or -44
    if not K then return end
    local W, H = 770, 530
    if frame.farolInHub then W, H = K.Area(frame, 770, 530) end
    if ns.ItemSheet and ns.ItemSheet.Show(frame, W) then frame.search:Hide() return end -- 3.84: a ficha no lugar da lista
    K.ShowPanels(frame, true)
    ext = W - 770
    fit = math.max(ROWS, math.min(MAX_ROWS, math.floor((H + top + 10 - 126) / ROW_H)))
    if not frame.farolInHub then fit = ROWS end
    local lw, sx = LIST_W + ext, SIDE_X + ext
    for _, row in ipairs(frame.rows) do
        row:SetWidth(lw - 22)
        row.info:ClearAllPoints(); row.info:SetPoint("LEFT", row, "LEFT", 314 + ext - InfoExtra(), 0); row.info:SetWidth(78 + InfoExtra())
        row.total:ClearAllPoints(); row.total:SetPoint("LEFT", row, "LEFT", 396 + ext, 0)
        for c, col in ipairs(COLS) do
            local fs = row.cols[c]
            fs:ClearAllPoints(); fs:SetPoint("LEFT", row, "LEFT", col[1] - 24 + (c > 1 and ext or 0), 0)
            fs:SetWidth(col[2] + (c == 1 and ext or 0))
        end
    end
    -- Lista
    local list = K.Panel(frame, "list", 10, top, lw, frame.farolInHub and (H - 30) or 500)
    if onlyWho then
        if ns.Search and ns.Search.Fit then ns.Search.Fit(list.title, string.format(T("wh_only"), onlyWho), lw - 40)
        else list.title:SetText(string.format(T("wh_only"), onlyWho)) end
        list.sub:SetText("")
        frame.everyone:SetText(T("wh_everyone"))
        frame.everyone:ClearAllPoints(); frame.everyone:SetPoint("TOPLEFT", sx + 14, top - 420); frame.everyone:Show()
    else
        list.title:SetText(T("wh_title")); list.sub:SetText(T("wh_sub"))
    end
    frame.search:ClearAllPoints(); frame.search:SetPoint("TOPLEFT", 30, top - 36); frame.search:Show()
    ns.UpdatePlaceholder(frame.search)
    for i, b in ipairs(frame.filters) do
        b:SetText(T(FILTER_KEY[b.key]))
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", 186 + (i - 1) * 72, top - 36); b:Show()
        if b.key == filter then b:LockHighlight() else b:UnlockHighlight() end
    end
    local results = Where.Search(query, filter, onlyWho)
    local lines = Lines(results)
    lastLines = #lines
    offset = math.max(0, math.min(offset, math.max(0, #lines - fit)))
    for i, row in ipairs(frame.rows) do
        local line = i <= fit and lines[offset + i]
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 24, top - 66 - (i - 1) * ROW_H)
        if line then ShowRow(row, line) end
    end
    local foot = ns.Dim(K.Text(frame, "foot", "GameFontHighlightSmall", 24, top - 66 - fit * ROW_H - 8, lw - 28))
    local clean = Clean(query)
    if #results == 0 then
        foot:SetText(clean ~= "" and string.format(T("wh_none"), clean) or T("wh_empty"))
    else
        local count = clean ~= "" and string.format(ns.TN("wh_count", #results), #results, clean)
            or string.format(ns.TN("wh_all", #results), #results)
        foot:SetText(count .. " · " .. T(frame.farolInHub and "fi_click" or "wh_click"))
    end
    -- Anotado: quando as bolsas e o banco de cada personagem foram vistos
    local seen = K.Panel(frame, "seen", sx, top, SIDE_W, 280)
    seen.title:SetText(T("wh_seen_title")); seen.sub:SetText(T("wh_seen_sub"))
    local chars = RealmChars()
    local inner = SIDE_W - 24
    for i = 1, SEEN_ROWS do
        local c = chars[i]
        local y = top - 34 - (i - 1) * 36
        local name = K.Text(frame, "seen" .. i, "GameFontHighlight", sx + 12, y, inner)
        local b = ns.Dim(K.Text(frame, "seen" .. i .. "b", "GameFontHighlightSmall", sx + 12, y - 16, math.floor(inner / 2) - 2))
        local k = ns.Dim(K.Text(frame, "seen" .. i .. "k", "GameFontHighlightSmall", sx + 12 + math.floor(inner / 2) + 2, y - 16,
            math.floor(inner / 2) - 2, "RIGHT"))
        if c then
            name:SetText(c.me and ((ns.C and ns.C.warn or "") .. string.format(T("wh_you"), c.name) .. "|r") or c.name)
            b:SetText(string.format(T("wh_seen_b"), When(c.info.t, c.me)))
            local bank = When(c.info.kt, false)
            if not c.info.kt and ns.C then bank = ns.C.warn .. bank .. "|r" end
            k:SetText(string.format(T("wh_seen_k"), bank))
        else
            name:SetText(""); b:SetText(""); k:SetText("")
        end
    end
    local more = ns.Dim(K.Text(frame, "seenMore", "GameFontHighlightSmall", sx + 12, top - 34 - SEEN_ROWS * 36, inner))
    more:SetText(#chars > SEEN_ROWS and string.format(ns.TN("wh_more", #chars - SEEN_ROWS), #chars - SEEN_ROWS) or "")
    local note = ns.Dim(K.Text(frame, "seenNote", "GameFontHighlightSmall", sx + 12, top - 34 - SEEN_ROWS * 36 - 16, inner))
    if note.SetWordWrap then note:SetWordWrap(true) end
    note:SetText(T("wh_bank_note"))
    -- Opções
    local opts = K.Panel(frame, "opts", sx, top - 288, SIDE_W, 212)
    opts.title:SetText(T("wh_opts_title")); opts.sub:SetText("")
    frame.tip:ClearAllPoints(); frame.tip:SetPoint("TOPLEFT", sx + 10, top - 322)
    frame.tip.label:SetText(T("wh_tip_opt"))
    frame.tip:SetChecked(TipOn()); frame.tip:Show()
    frame.clear:ClearAllPoints(); frame.clear:SetPoint("TOPLEFT", sx + 14, top - 450); frame.clear:Show()
end

function Where.ToggleWindow()
    window = window or CreateWindow()
    onlyWho = nil
    if window:IsShown() then window:Hide() else window:Show() end
end

-- 3.85: o que a lista mostra, para o Voltar da Central devolver igual (só na sessão).
function Where.Place() return { who = onlyWho, query = query, filter = filter, selected = selected, offset = offset } end
function Where.SetPlace(p)
    if not (p and window) then return end
    onlyWho, query, filter, selected, offset = p.who, p.query, p.filter, p.selected, p.offset
    window.search:SetText(query)
    pcall(RefreshWindow)
end

function Where.Open(text, who)
    local hub = ns.Hub
    if hub and hub.Current() == "where" and ((ns.ItemSheet and ns.ItemSheet.Current()) or who ~= onlyWho) then hub.Step() end
    if ns.ItemSheet then ns.ItemSheet.Forget() end
    window = window or CreateWindow()
    onlyWho = type(who) == "string" and who or nil
    if onlyWho then filter = "all" end
    if type(text) == "string" then
        query, selected, offset = text, nil, 0
        window.search:SetText(text)
    end
    if not window:IsShown() then window:Show() else pcall(RefreshWindow) end
end

---------------------------------------------------------------------------
-- Comando: /farol onde [item | ligar | desligar | tooltip | limpar]
---------------------------------------------------------------------------

local WORDS = {
    ligar = "on", on = "on", desligar = "off", off = "off",
    limpar = "clear", apagar = "clear", clear = "clear",
    tooltip = "tip", dica = "tip",
}
local SWITCH = { on = true, ligar = true, sim = true, off = false, desligar = false, nao = false }

function Where.HandleCommand(rest)
    rest = ns.Trim(rest or "")
    if #rest > 400 then Print(T("wh_usage")) return end
    local word, tail = string.match(rest, "^(%a*)%s*(.-)$")
    local action = WORDS[string.lower(word or "")]
    if rest == "" then
        Where.ToggleWindow()
    elseif (action == "on" or action == "off") and tail == "" then
        Print(T("wh_always"))
    elseif action == "clear" and tail == "" then
        Where.Clear()
    elseif action == "tip" then
        local value = SWITCH[string.lower(tail)]
        if tail == "" then value = not TipOn() end
        if value == nil then Print(T("wh_usage")) else Where.SetTip(value) end
    else
        pcall(Where.ScanBags)
        local results = Where.Search(rest)
        local shown = Clean(ns.Farm and select(2, ns.Farm.ParseLink(rest)) or rest)
        if #results == 0 then Print(string.format(T("wh_chat_none"), shown)) return end
        Print(string.format(T("wh_chat_head"), shown))
        for i = 1, math.min(CHAT_MAX, #results) do
            local r = results[i]
            Print(string.format(T("wh_chat_line"), r.n, r.total, Parts(r, TIP_MAX)))
        end
        local extra = #results - CHAT_MAX
        if extra > 0 then Print(string.format(T(extra == 1 and "wh_chat_more_1" or "wh_chat_more"), extra)) end
        if window then query, selected, offset = rest, nil, 0; window.search:SetText(rest); pcall(RefreshWindow) end
    end
end

---------------------------------------------------------------------------
-- Eventos: bolsas e vestido (alguns segundos depois de mudar), banco (só aberto)
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "BAG_UPDATE", "PLAYER_EQUIPMENT_CHANGED", "BANKFRAME_OPENED",
                         "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED" }) do
    pcall(events.RegisterEvent, events, event)
end
local clock = 0
local Tick -- 3.52: só acorda com uma leitura das bolsas ou do banco marcada
events:SetScript("OnEvent", function(_, event)
    if not DB() then return end
    if event == "BANKFRAME_OPENED" then
        bankOpen = true
        pcall(Where.ScanBank)
        bankDirty = false
    elseif event == "BANKFRAME_CLOSED" then
        if bankDirty then pcall(Where.ScanBank) end
        bankOpen, bankDirty = false, false
    else
        if event == "PLAYER_ENTERING_WORLD" and TipOn() and ns.Keep then pcall(ns.Keep.HookTooltip) end
        if not dirty then dirty, dirtyAt = true, clock end
        if bankOpen and event ~= "PLAYER_ENTERING_WORLD" and event ~= "PLAYER_EQUIPMENT_CHANGED" then bankDirty = true end
        ns.Wake(events, Tick, "Where")
    end
end)
Tick = function(_, elapsed)
    clock = clock + (tonumber(elapsed) or 0)
    if not (dirty or bankDirty) then ns.Sleep(events) return end
    if not Where.Enabled() then dirty, bankDirty = false, false; ns.Sleep(events) return end
    local changed = false
    if bankDirty and bankOpen and clock - dirtyAt >= BANK_DELAY then
        bankDirty = false
        changed = (pcall(Where.ScanBank)) or changed
    end
    if dirty and clock - dirtyAt >= SCAN_DELAY then
        dirty = false
        changed = (pcall(Where.ScanBags)) or changed
    end
    if changed and window and window:IsShown() then pcall(RefreshWindow) end
    if not (dirty or bankDirty) then ns.Sleep(events) end
end
