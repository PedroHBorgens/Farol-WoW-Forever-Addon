--[[
  Farol - caixa de correio (3.42)

  O jogo só mostra a um addon as cartas do personagem que está jogando, e só com a caixa de correio aberta. Por isso
  o Farol ANOTA, quando o próprio jogador abre a caixa, as cartas que têm itens ou ouro e quando cada uma expira; a
  janela mostra as de todos os seus personagens (a que expira primeiro em cima) e um aviso opcional lembra no login.

  FarolDB.mailChars[reino][nome] = { t = quando a caixa foi lida, n = total de cartas que o jogo disse ter na caixa,
      l = { { x = quando expira (time()), g = ouro em cobre, i = { [id do item] = quantidade } } } }
      (20 reinos x 60 personagens; até 60 cartas por personagem, as que expiram primeiro; até 16 itens por carta;
      só os próprios personagens; o remetente NÃO é salvo: pode ser outro jogador)

  Desligado até o jogador ligar (regra 8: db.mailLog; o aviso no login é db.mailWarn). Só lê: nunca pega, devolve,
  apaga nem envia cartas (o test_toc proíbe essas funções do jogo); não pede a caixa ao servidor (quem pede é a
  própria janela do jogo ao abrir); nada é enviado. Tudo é validado ao carregar.
]]

local _, ns = ...
local Mail = {}
ns.Mail = Mail

local MAX_REALMS, MAX_NAMES = 20, 60
local MAX_LETTERS = 60
local MAX_ITEMS = 16
local MAX_ID = 10000000
local MAX_COUNT = 1000000
local MAX_MONEY = 99999999999
local MAX_DAYS = 60          -- o jogo dá 30 dias (3 nas devolvidas); mais que 60 é valor estranho
local MAX_READ = 100         -- cartas lidas no máximo (a caixa mostra até 50)
local SOON = 3 * 86400       -- "expira logo" (aviso e cor de alerta)
local NEAR = 7 * 86400       -- "expirando" (filtro e cor de atenção)
local READ_DELAY = 0.5       -- segundos depois de MAIL_INBOX_UPDATE
local WARN_DELAY = 5         -- segundos depois de entrar no mundo
local ROWS = 16
local ROW_H = 24
local SEEN_ROWS = 5
local NAMES_MAX = 3
local CHAT_MAX = 5

local STRINGS = {
    pt = {
        help_mail      = "  /farol correio        - caixa de correio: cartas com itens ou ouro de todos os personagens e quando expiram",
        tool_mail      = "Correio...",             tool_mail_desc = "o que expira no correio de cada personagem",
        news_mail      = "Correio: as cartas com itens ou ouro de todos os seus personagens e quando expiram, com aviso opcional — desligado (ligue em /farol correio)",
        hub_mail       = "Correio",
        hub_forget_mail = "%d cartas no correio", hub_forget_mail_1 = "1 carta no correio",
        st_mail        = "Correio",
        ml_title       = "Correio",
        ml_sub         = "cartas com itens ou ouro de todos os personagens",
        ml_head        = "%d cartas · %s",         ml_head_1 = "1 carta · %s",
        ml_f_all       = "Todas",  ml_f_soon = "Expirando",  ml_f_me = "Este personagem",
        ml_items       = "%d itens",               ml_items_1 = "1 item",
        ml_gold        = "ouro",
        ml_in_days     = "em %d dias",             ml_in_days_1 = "em 1 dia",
        ml_in_hours    = "em %d h",
        ml_expired     = "expirou",
        ml_click       = "clique numa carta para ver o que tem",
        ml_none        = "Nenhuma carta com itens ou ouro anotada.",
        ml_none_filter = "Nenhuma carta nesse filtro.",
        ml_chars_title = "Personagens",            ml_chars_sub = "quando a caixa foi aberta",
        ml_you         = "%s (você)",
        ml_letters     = "%d cartas",              ml_letters_1 = "1 carta",
        ml_of          = "%d de %d cartas",
        ml_now         = "agora",
        ml_more        = "e mais %d personagens",  ml_more_1 = "e mais 1 personagem",
        ml_note        = "O correio só é lido quando você abre a caixa de correio. Abra-a uma vez em cada personagem.",
        ml_hidden      = "A caixa tem mais cartas do que o jogo mostra: pegue algumas e abra de novo para ver o resto.",
        ml_opts_title  = "Opções",
        ml_warn_opt    = "Aviso de cartas expirando",
        ml_warn_hint   = "no login, se algo expira em menos de 3 dias",
        ml_turn_on     = "Ligar registro",         ml_turn_off = "Desligar registro",
        ml_clear       = "Apagar anotações",
        ml_clear_ask   = "Apagar %d personagens?", ml_clear_ask_1 = "Apagar 1 personagem?",
        ml_off_title   = "Correio (desligado)",
        ml_off_text    = "Anota, quando você abre a caixa de correio, as cartas com itens ou ouro de cada personagem e quando expiram, e mostra todas aqui: a que expira primeiro em cima.\nSó números e itens, só no seu computador; quem mandou não é anotado. Nada é anotado até você ligar.",
        ml_on          = "correio: ligado. Abra a caixa de correio em cada personagem para anotar as cartas.",
        ml_off         = "correio: desligado (as cartas anotadas continuam lá).",
        ml_cleared     = "correio: anotações apagadas.",
        ml_warn_on     = "correio: aviso de cartas expirando ligado.",
        ml_warn_off    = "correio: aviso de cartas expirando desligado.",
        ml_warn        = "Correio: %d cartas com itens ou ouro expiram em menos de 3 dias (%s)",
        ml_warn_1      = "Correio: 1 carta com itens ou ouro expira em menos de 3 dias (%s)",
        ml_chat_head   = "Correio:",
        ml_chat_line   = "%s: %s · a primeira expira %s",
        ml_chat_none   = "correio: nenhuma carta com itens ou ouro anotada (abra a caixa de correio).",
        ml_chat_more   = "... e mais %d personagens (veja na janela: /farol correio).",
        ml_chat_more_1 = "... e mais 1 personagem (veja na janela: /farol correio).",
        ml_off_hint    = "correio está desligado: /farol correio ligar",
        ml_usage       = "uso: /farol correio [lista||ligar||desligar||aviso||limpar]",
        ml_unknown     = "item %d",
    },
    en = {
        help_mail      = "  /farol mail           - mailbox: letters with items or gold of all your characters and when they expire",
        tool_mail      = "Mail...",                tool_mail_desc = "what expires in each character's mail",
        news_mail      = "Mail: the letters with items or gold of all your characters and when they expire, with an optional notice — off (turn it on in /farol mail)",
        hub_mail       = "Mail",
        hub_forget_mail = "%d letters in the mail", hub_forget_mail_1 = "1 letter in the mail",
        st_mail        = "Mail",
        ml_title       = "Mail",
        ml_sub         = "letters with items or gold of all characters",
        ml_head        = "%d letters · %s",        ml_head_1 = "1 letter · %s",
        ml_f_all       = "All",  ml_f_soon = "Expiring",  ml_f_me = "This character",
        ml_items       = "%d items",               ml_items_1 = "1 item",
        ml_gold        = "gold",
        ml_in_days     = "in %d days",             ml_in_days_1 = "in 1 day",
        ml_in_hours    = "in %d h",
        ml_expired     = "expired",
        ml_click       = "click a letter to see what it holds",
        ml_none        = "No letter with items or gold noted.",
        ml_none_filter = "No letter in this filter.",
        ml_chars_title = "Characters",             ml_chars_sub = "when last opened",
        ml_you         = "%s (you)",
        ml_letters     = "%d letters",             ml_letters_1 = "1 letter",
        ml_of          = "%d of %d letters",
        ml_now         = "now",
        ml_more        = "and %d more characters", ml_more_1 = "and 1 more character",
        ml_note        = "The mail is only read when you open the mailbox. Open it once on each character.",
        ml_hidden      = "The mailbox holds more letters than the game shows: take some and open it again to see the rest.",
        ml_opts_title  = "Options",
        ml_warn_opt    = "Notice of expiring letters",
        ml_warn_hint   = "at login, if something expires in less than 3 days",
        ml_turn_on     = "Turn on",                ml_turn_off = "Turn off",
        ml_clear       = "Clear notes",
        ml_clear_ask   = "Clear %d characters?",   ml_clear_ask_1 = "Clear 1 character?",
        ml_off_title   = "Mail (off)",
        ml_off_text    = "When you open the mailbox, notes each character's letters with items or gold and when they expire, and shows them all here: the one expiring first on top.\nOnly numbers and items, only on your computer; the sender is not noted. Nothing is noted until you turn it on.",
        ml_on          = "mail: on. Open the mailbox on each character to note its letters.",
        ml_off         = "mail: off (the noted letters stay there).",
        ml_cleared     = "mail: notes cleared.",
        ml_warn_on     = "mail: notice of expiring letters on.",
        ml_warn_off    = "mail: notice of expiring letters off.",
        ml_warn        = "Mail: %d letters with items or gold expire in less than 3 days (%s)",
        ml_warn_1      = "Mail: 1 letter with items or gold expires in less than 3 days (%s)",
        ml_chat_head   = "Mail:",
        ml_chat_line   = "%s: %s · the first one expires %s",
        ml_chat_none   = "mail: no letter with items or gold noted (open the mailbox).",
        ml_chat_more   = "... and %d more characters (see the window: /farol mail).",
        ml_chat_more_1 = "... and 1 more character (see the window: /farol mail).",
        ml_off_hint    = "mail is off: /farol mail on",
        ml_usage       = "usage: /farol mail [list||on||off||notice||clear]",
        ml_unknown     = "item %d",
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
-- Número do jogo: finito e na faixa (os dias que faltam vêm com fração).
local function Num(v, lo, hi)
    if type(v) ~= "number" or v ~= v or v < lo or v > hi then return nil end
    if ns.IsSecret and ns.IsSecret(v) then return nil end
    return v
end
local function Clean(text, limit)
    if type(text) ~= "string" or (ns.IsSecret and ns.IsSecret(text)) then return "" end
    if ns.Farm and ns.Farm.CleanName then return ns.Farm.CleanName(text, limit or 40) end
    return ""
end

-- Relógio do computador (os testes trocam Mail.clock para simular outros dias).
local function Clock()
    local fn = Mail.clock or time
    local ok, t = pcall(fn)
    return ok and Int(t, 0, 4e9) or 0
end

function Mail.Enabled()
    local db = DB()
    return db and db.mailLog == true or false
end
local function WarnOn()
    local db = DB()
    return db and db.mailLog == true and db.mailWarn == true or false
end

---------------------------------------------------------------------------
-- Dados salvos (da conta: todos os personagens)
---------------------------------------------------------------------------

local function CleanLetter(e)
    if type(e) ~= "table" then return nil end
    local x = Int(e.x, 0, 4e9)
    if not x then return nil end
    local g = Int(e.g, 0, MAX_MONEY) or 0
    local items, n, seen = {}, 0, 0
    if type(e.i) == "table" then
        for id, count in pairs(e.i) do
            seen = seen + 1
            if seen > MAX_ITEMS * 4 then break end -- arquivo adulterado enorme: tempo limitado
            id, count = Int(id, 1, MAX_ID), Int(count, 1, MAX_COUNT)
            if id and count and n < MAX_ITEMS then items[id] = count; n = n + 1 end
        end
    end
    if g == 0 and n == 0 then return nil end -- só cartas com itens ou ouro
    return { x = x, g = g > 0 and g or nil, i = items }
end

local function SortLetters(list)
    table.sort(list, function(a, b) return a.x < b.x end)
    return list
end

local function CleanChar(info)
    if type(info) ~= "table" then return nil end
    local t = Int(info.t, 0, 4e9)
    if not t then return nil end
    local l = ns.KeepLast(type(info.l) == "table" and info.l or nil, MAX_LETTERS, CleanLetter)
    SortLetters(l)
    local n = Int(info.n, 0, 100000)
    return { t = t, n = n and n > #l and n or nil, l = l }
end

function Mail.Sanitize(saved)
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
            if count > 0 then clean[realm] = ns.KeepRecent(list, MAX_NAMES, function(c) return c.t end) end
        end
    end
    return ns.KeepRecent(clean, MAX_REALMS, function(chars)
        local latest = 0
        for _, info in pairs(chars) do latest = math.max(latest, info.t) end
        return latest
    end)
end

local function Chars()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "mailChars")) ~= "table" then rawset(db, "mailChars", {}) end
    return rawget(db, "mailChars")
end

local function Me()
    if not ns.CurrentCharacter then return nil end
    local ok, name, realm = pcall(ns.CurrentCharacter)
    if ok and ns.ValidName(name) and ns.ValidName(realm) then return name, realm end
    return nil
end

---------------------------------------------------------------------------
-- Leitura da caixa (só com a caixa aberta pelo jogador; nunca pega nem apaga nada)
---------------------------------------------------------------------------

local function ItemOf(i, a)
    local id
    if type(GetInboxItemLink) == "function" then
        local ok, link = pcall(GetInboxItemLink, i, a)
        if ok and type(link) == "string" and ns.Farm and ns.Farm.ParseLink then id = ns.Farm.ParseLink(link) end
    end
    local count = 1
    if type(GetInboxItem) == "function" then
        -- moderno: nome, id, textura, quantidade, qualidade; antigo: nome, textura, quantidade, qualidade
        local ok, _, second, third, fourth = pcall(GetInboxItem, i, a)
        if ok then
            if Int(second, 1, MAX_ID) then
                id = id or second
                count = Int(fourth, 1, MAX_COUNT) or 1
            else
                count = Int(third, 1, MAX_COUNT) or 1
            end
        end
    end
    return Int(id, 1, MAX_ID), count
end

local function Slots()
    local n = Int(ATTACHMENTS_MAX_RECEIVE, 1, 32)
    return n or MAX_ITEMS
end

-- Lê as cartas mostradas. Devolve a lista (só cartas com itens ou ouro), quantas o jogo mostrou e o total na caixa.
function Mail.ReadInbox()
    if type(GetInboxNumItems) ~= "function" or type(GetInboxHeaderInfo) ~= "function" then return nil end
    local ok, shown, total = pcall(GetInboxNumItems)
    shown = ok and Int(shown, 0, 100000) or nil
    if not shown then return nil end
    total = Int(total, 0, 100000) or shown
    local now = Clock()
    local list, read = {}, 0
    for i = 1, math.min(shown, MAX_READ) do
        -- ícone, papel, remetente, assunto, dinheiro, cobrança, dias, itens, ... (o remetente não é lido)
        local okh, _, _, _, _, money, _, days, hasItem = pcall(GetInboxHeaderInfo, i)
        days = okh and Num(days, 0, MAX_DAYS) or nil
        if days then
            read = read + 1
            local letter = { x = now + math.floor(days * 86400), g = Int(math.floor(Num(money, 0, MAX_MONEY) or 0), 0, MAX_MONEY), i = {} }
            local n = 0
            if hasItem then
                for a = 1, Slots() do
                    local id, count = ItemOf(i, a)
                    if id then
                        if not letter.i[id] then n = n + 1 end
                        if n <= MAX_ITEMS then letter.i[id] = math.min(MAX_COUNT, (letter.i[id] or 0) + count) end
                    end
                end
            end
            if letter.g == 0 then letter.g = nil end
            if letter.g or n > 0 then list[#list + 1] = letter end
        end
    end
    if shown > 0 and read == 0 then return nil end -- o jogo não mostrou nenhuma carta: não apaga o que já estava anotado
    SortLetters(list)
    while #list > MAX_LETTERS do table.remove(list) end -- lista pequena: fica com as que expiram primeiro
    return list, shown, math.max(total, shown)
end

local mailOpen = false

function Mail.Scan()
    if not (Mail.Enabled() and mailOpen) then return false end
    local list, shown, total = Mail.ReadInbox()
    if not list then return false end
    local name, realm = Me()
    if not name then return false end
    local chars = Chars()
    local realmList = chars[realm]
    if not realmList then
        local n = 0
        for _ in pairs(chars) do n = n + 1 end
        if n >= MAX_REALMS then return false end
        realmList = {}
        chars[realm] = realmList
    end
    if not realmList[name] then
        local n = 0
        for _ in pairs(realmList) do n = n + 1 end
        if n >= MAX_NAMES then return false end
    end
    realmList[name] = { t = Clock(), n = total > shown and total or nil, l = list }
    Mail.Touch()
    return true
end

---------------------------------------------------------------------------
-- Contas
---------------------------------------------------------------------------

-- Personagens do reino atual com o que foi anotado (o atual primeiro).
local function RealmChars()
    local me, realm = Me()
    local out = {}
    local list = realm and Chars()[realm]
    if type(list) ~= "table" then return out end
    for name, info in pairs(list) do
        if type(info) == "table" and type(info.l) == "table" then
            out[#out + 1] = { name = name, info = info, me = name == me }
        end
    end
    table.sort(out, function(a, b)
        if a.me ~= b.me then return a.me end
        return a.name < b.name
    end)
    return out
end
Mail.RealmChars = RealmChars

local function ItemCount(letter)
    local n = 0
    for _ in pairs(letter.i or {}) do n = n + 1 end
    return n
end

-- Cartas do reino atual: { who, me, letter } da que expira primeiro para a última. filter: "all", "soon", "me".
function Mail.Letters(filter)
    local now = Clock()
    local out = {}
    for _, c in ipairs(RealmChars()) do
        if filter ~= "me" or c.me then
            for _, letter in ipairs(c.info.l) do
                if filter ~= "soon" or letter.x - now < NEAR then
                    out[#out + 1] = { who = c.name, me = c.me, letter = letter }
                end
            end
        end
    end
    table.sort(out, function(a, b)
        if a.letter.x ~= b.letter.x then return a.letter.x < b.letter.x end
        return a.who < b.who
    end)
    return out
end

-- Itens no correio de um personagem (Where.lua): { [id] = quantidade } das cartas que ainda não expiraram + quando foi
-- lido. Só com o registro ligado.
-- 3.60.1: o correio anotado mudou: as contas guardadas das receitas (cartão Fabricar do Início) refazem.
function Mail.Touch()
    if ns.Recipes and ns.Recipes.Touch then pcall(ns.Recipes.Touch) end
end

function Mail.Items(realm, name)
    if not Mail.Enabled() then return nil end
    local list = Chars()[realm]
    local info = type(list) == "table" and list[name]
    if type(info) ~= "table" or type(info.l) ~= "table" then return nil end
    local now, map, any = Clock(), {}, false
    for _, letter in ipairs(info.l) do
        if letter.x > now then
            for id, count in pairs(letter.i or {}) do
                map[id] = math.min(MAX_COUNT, (map[id] or 0) + count); any = true
            end
        end
    end
    if not any then return nil end
    return map, info.t
end

-- "em 2 dias" / "em 5 h" / "expirou", com a cor da paleta (menos de 3 dias = alerta, menos de 7 = atenção).
local function Expiry(x, plain)
    local left = x - Clock()
    local text
    if left <= 0 then
        text = T("ml_expired")
    elseif left < 86400 then
        text = string.format(T("ml_in_hours"), math.max(1, math.ceil(left / 3600)))
    else
        local d = math.floor(left / 86400)
        text = string.format(ns.TN("ml_in_days", d), d)
    end
    if plain or not ns.C then return text end
    if left < SOON then return ns.C.bad .. text .. "|r" end
    if left < NEAR then return ns.C.warn .. text .. "|r" end
    return text
end
Mail.Expiry = Expiry

local function Money(copper)
    if ns.FormatMoneyShort then return ns.FormatMoneyShort(copper) end
    return tostring(copper)
end

-- "3 itens · 12g 50s"
local function Content(letter)
    local parts = {}
    local n = ItemCount(letter)
    if n > 0 then parts[#parts + 1] = string.format(ns.TN("ml_items", n), n) end
    if letter.g then parts[#parts + 1] = Money(letter.g) end
    return table.concat(parts, " · ")
end

-- Cartas que expiram logo (para o aviso): quantas e de quem.
function Mail.Soon()
    local now = Clock()
    local count, names, seen = 0, {}, {}
    for _, r in ipairs(Mail.Letters("all")) do
        local left = r.letter.x - now
        if left > 0 and left < SOON then
            count = count + 1
            if not seen[r.who] then seen[r.who] = true; names[#names + 1] = r.who end
        end
    end
    return count, names
end

local function WarnText()
    local count, names = Mail.Soon()
    if count == 0 then return nil end
    local shown = {}
    for i = 1, math.min(NAMES_MAX, #names) do shown[i] = names[i] end
    if #names > NAMES_MAX then shown[#shown + 1] = "+" .. (#names - NAMES_MAX) end
    local who = table.concat(shown, ", ")
    if count == 1 then return string.format(T("ml_warn_1"), who) end
    return string.format(T("ml_warn"), count, who)
end
Mail.WarnText = WarnText

---------------------------------------------------------------------------
-- Ligar, desligar, apagar e esquecer um personagem
---------------------------------------------------------------------------

local window, RefreshWindow
local filter, selected, offset = "all", nil, 0
local lastLines = 0

function Mail.Refresh()
    if RefreshWindow then pcall(RefreshWindow) end
end

function Mail.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.mailLog = value == true
    Print(db.mailLog and T("ml_on") or T("ml_off"))
    if db.mailLog and mailOpen then pcall(Mail.Scan) end
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.Where and ns.Where.Refresh then pcall(ns.Where.Refresh) end
    Mail.Refresh()
end

function Mail.SetWarn(value)
    local db = DB()
    if not db then return end
    db.mailWarn = value == true
    Print(db.mailWarn and T("ml_warn_on") or T("ml_warn_off"))
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    Mail.Refresh()
end

function Mail.CountChars()
    local n = 0
    for _, list in pairs(Chars()) do
        if type(list) == "table" then for _ in pairs(list) do n = n + 1 end end
    end
    return n
end

function Mail.Clear()
    local db = DB()
    if not db then return end
    rawset(db, "mailChars", {})
    selected, offset = nil, 0
    Print(T("ml_cleared"))
    if Mail.Enabled() and mailOpen then pcall(Mail.Scan) end
    if ns.Where and ns.Where.Refresh then pcall(ns.Where.Refresh) end
    Mail.Refresh()
end

-- Esquecer personagem (Core/Hub): quantas cartas, tirar/devolver, ficar só com o atual.
function Mail.Count(realm, name)
    local list = Chars()[realm]
    local info = type(list) == "table" and list[name]
    return type(info) == "table" and type(info.l) == "table" and #info.l or 0
end
function Mail.Take(realm, name)
    local chars = Chars()
    local list = chars[realm]
    local entry = type(list) == "table" and list[name] or nil
    if type(list) == "table" then
        list[name] = nil
        if next(list) == nil then chars[realm] = nil end
    end
    Mail.Touch()
    return type(entry) == "table" and entry or nil
end
function Mail.Put(realm, name, entry)
    if type(entry) ~= "table" or type(realm) ~= "string" or type(name) ~= "string" then return end
    local chars = Chars()
    chars[realm] = chars[realm] or {}
    if chars[realm][name] == nil then chars[realm][name] = entry end
    Mail.Touch()
end
function Mail.KeepOnly(realm, name)
    local list = Chars()[realm]
    if type(list) ~= "table" then return end
    for other in pairs(list) do if other ~= name then list[other] = nil end end
    Mail.Touch()
end

---------------------------------------------------------------------------
-- Janela (estilo simples) — dentro da Central ganha o visual em cartões (frame.farolDetail)
---------------------------------------------------------------------------

local LIST_W, SIDE_X, SIDE_W = 470, 488, 272
-- 3.56: na Central (visual novo) a janela ganha o espaço que sobra: "ext" px a mais de largura e "fit" linhas na lista.
local MAX_ROWS = 40
local ext, fit = 0, ROWS
local FILTERS = { { "all", 84 }, { "soon", 104 }, { "me", 150 } }
local FILTER_KEY = { all = "ml_f_all", soon = "ml_f_soon", me = "ml_f_me" }
local COIN = "Interface\\Icons\\INV_Misc_Coin_01"
local LETTER = "Interface\\Icons\\INV_Letter_02"

local function Kit() return ns.Hub and ns.Hub.Kit end
local function Fit(fs, text, width, small)
    if ns.Search and ns.Search.Fit then ns.Search.Fit(fs, text, width, small) else fs:SetText(text) end
end

local function When(t, me)
    if me then return T("ml_now") end
    return ns.FormatWhen and ns.FormatWhen(t) or "--"
end

local function ItemName(id)
    local saved = ns.Where and ns.Where.NameOf and ns.Where.NameOf(id)
    if saved then return saved end
    return string.format(T("ml_unknown"), id)
end

local function QualityColor(id)
    local q
    if ns.Where and ns.Where.NameOf then q = select(2, ns.Where.NameOf(id)) end
    if not q or q == 1 or type(GetItemQualityColor) ~= "function" then return nil end
    local ok, r, g, b = pcall(GetItemQualityColor, q)
    if ok and type(r) == "number" and type(g) == "number" and type(b) == "number" then return ns.ReadableColor(r, g, b) end
    return nil
end

local function CreateRow(frame, i)
    local row = CreateFrame("Button", "FarolMailRow" .. i, frame)
    row:SetSize((LIST_W + ext) - 22, ROW_H - 2)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20)
    local function Fs(template, x, w, justify)
        local fs = row:CreateFontString(nil, "OVERLAY", template)
        fs:SetPoint("LEFT", row, "LEFT", x, 0); fs:SetWidth(w); fs:SetJustifyH(justify or "LEFT")
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        return fs
    end
    -- carta: personagem, conteúdo e quando expira
    row.name = Fs("GameFontHighlight", 30, 120)
    row.info = ns.Dim(Fs("GameFontHighlightSmall", 154, 192))
    row.when = Fs("GameFontHighlight", 350, 96, "RIGHT")
    -- item (embaixo da carta escolhida): nome e quantidade
    row.item = Fs("GameFontHighlightSmall", 52, 330)
    row.count = Fs("GameFontHighlightSmall", 386, 60, "RIGHT")
    row:SetScript("OnClick", function(self)
        if self.kind == "letter" and self.letter then
            selected = selected ~= self.letter and self.letter or nil
            pcall(RefreshWindow)
        end
    end)
    row:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        if self.kind == "item" and self.id then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if not (GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, self.id)) then
                GameTooltip:AddLine(ItemName(self.id), 1, 1, 1)
            end
            GameTooltip:Show()
        elseif self.kind == "letter" and self.letter then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(self.who or "", 1, 1, 1)
            GameTooltip:AddLine(Content(self.letter), 1, 0.82, 0.2)
            if ns.FormatWhen then GameTooltip:AddLine(ns.FormatWhen(self.letter.x, true), 0.75, 0.75, 0.75) end
            GameTooltip:Show()
        end
    end)
    row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta) Mail.Scroll(-(tonumber(delta) or 0) * 3) end)
    return row
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolMail", UIParent, ns.backdropTemplate)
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
    frame.filters = {}
    for i, f in ipairs(FILTERS) do
        local b = CreateFrame("Button", "FarolMailFilter" .. i, frame, "UIPanelButtonTemplate")
        b:SetSize(f[2], 22)
        b.key = f[1]
        b:SetScript("OnClick", function(self) filter = self.key; selected, offset = nil, 0; pcall(RefreshWindow) end)
        frame.filters[i] = b
    end
    frame.rows = {}
    for i = 1, MAX_ROWS do frame.rows[i] = CreateRow(frame, i) end
    frame.offText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.offText:SetJustifyH("LEFT"); frame.offText:SetJustifyV("TOP")
    frame.toggle = CreateFrame("Button", "FarolMailToggle", frame, "UIPanelButtonTemplate")
    frame.toggle:SetSize(170, 22)
    frame.toggle:SetScript("OnClick", function() Mail.SetEnabled(not Mail.Enabled()) end)
    frame.clear = CreateFrame("Button", "FarolMailClear", frame, "UIPanelButtonTemplate")
    frame.clear:SetSize(170, 22)
    frame.clear:SetScript("OnClick", function(self)
        if ns.ConfirmClick then ns.ConfirmClick(self, Mail.CountChars(), "ml_clear_ask", Mail.Clear) else Mail.Clear() end
    end)
    local check = CreateFrame("CheckButton", "FarolMailWarn", frame, "UICheckButtonTemplate")
    check:SetSize(24, 24)
    check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    check.label:SetPoint("TOPLEFT", check, "TOPRIGHT", 2, -5)
    check.label:SetWidth(SIDE_W - 56); check.label:SetJustifyH("LEFT")
    check:SetScript("OnClick", function(self) Mail.SetWarn(self:GetChecked() and true or false) end)
    frame.warn = check
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(RefreshWindow) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function() pcall(RefreshWindow) end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolMail")
    ns.MakeToplevel(frame)
    return frame
end

local function HideAll(frame)
    for _, row in ipairs(frame.rows) do row:Hide() end
    for _, b in ipairs(frame.filters) do b:Hide() end
    frame.offText:Hide(); frame.toggle:Hide(); frame.clear:Hide(); frame.warn:Hide()
    local K = Kit()
    if K then K.ShowPanels(frame, false) end
end

-- Linhas da lista: uma por carta; a escolhida ganha embaixo o ouro e uma linha por item.
local function Lines(letters)
    local lines = {}
    for _, r in ipairs(letters) do
        lines[#lines + 1] = { kind = "letter", r = r }
        if r.letter == selected then
            if r.letter.g then lines[#lines + 1] = { kind = "money", g = r.letter.g } end
            local ids = {}
            for id in pairs(r.letter.i or {}) do ids[#ids + 1] = id end
            table.sort(ids, function(a, b)
                local na, nb = string.lower(ItemName(a)), string.lower(ItemName(b))
                if na ~= nb then return na < nb end
                return a < b
            end)
            for _, id in ipairs(ids) do lines[#lines + 1] = { kind = "item", id = id, count = r.letter.i[id] } end
        end
    end
    return lines
end

local function ShowRow(row, line)
    row.kind, row.letter, row.id, row.who = line.kind, nil, nil, nil
    row.name:Hide(); row.info:Hide(); row.when:Hide(); row.item:Hide(); row.count:Hide()
    ns.Hub.Kit.Link(row, row.name, "char", nil); ns.Hub.Kit.Link(row, row.item, "item", nil)
    row.icon:ClearAllPoints()
    if line.kind == "letter" then
        local r = line.r
        row.letter, row.who = r.letter, r.who
        local first = next(r.letter.i or {})
        row.icon:SetSize(20, 20); row.icon:SetPoint("LEFT", 4, 0)
        row.icon:SetTexture(first and ns.ItemIcon and ns.ItemIcon(first) or (r.letter.g and COIN or LETTER))
        row.name:SetWidth(120)
        Fit(row.name, r.who, 120)
        if (r.me or r.letter == selected) and ns.C then row.name:SetText(ns.C.warn .. row.name:GetText() .. "|r") end
        row.name:Show()
        ns.Hub.Kit.Link(row, row.name, "char", r.who) -- 3.86: o nome abre a ficha
        row.info:SetText(Content(r.letter)); row.info:Show()
        row.when:SetText(Expiry(r.letter.x)); row.when:Show()
    elseif line.kind == "money" then
        row.icon:SetSize(16, 16); row.icon:SetPoint("LEFT", 30, 0); row.icon:SetTexture(COIN)
        row.item:SetText(T("ml_gold")); row.item:SetTextColor(1, 1, 1); row.item:Show()
        row.count:SetText(Money(line.g)); row.count:Show()
    else
        row.id = line.id
        row.icon:SetSize(16, 16); row.icon:SetPoint("LEFT", 30, 0)
        row.icon:SetTexture(ns.ItemIcon and ns.ItemIcon(line.id) or nil)
        row.item:SetText(ItemName(line.id))
        local cr, cg, cb = QualityColor(line.id)
        if cr then row.item:SetTextColor(cr, cg, cb) else row.item:SetTextColor(1, 1, 1) end
        row.item:Show()
        ns.Hub.Kit.Link(row, row.item, "item", line.id)
        row.count:SetText("x" .. line.count); row.count:Show()
    end
    row.icon:Show()
    row:Show()
end

function Mail.Scroll(step)
    offset = math.max(0, math.min(offset + (step or 0), math.max(0, lastLines - fit)))
    pcall(RefreshWindow)
end

RefreshWindow = function()
    if not window or not window:IsShown() then return end
    local frame = window
    local K = Kit()
    frame.title:SetText(T("ml_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    frame.toggle:SetText(Mail.Enabled() and T("ml_turn_off") or T("ml_turn_on"))
    if not frame.clear.farolAsk then frame.clear:SetText(T("ml_clear")) end
    HideAll(frame)
    local top = frame.farolInHub and -10 or -44
    if not Mail.Enabled() or not K then
        frame.offText:ClearAllPoints(); frame.offText:SetPoint("TOPLEFT", 30, top - 40); frame.offText:SetWidth(700)
        frame.offText:SetText(T("ml_off_text")); frame.offText:Show()
        if K then
            local p = K.Panel(frame, "off", 10, top, 750, 150)
            for _, part in ipairs(p.parts) do part:Show() end
            p.title:SetText(T("ml_off_title")); p.sub:SetText("")
        end
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", 30, top - 110); frame.toggle:Show()
        if K and K.Skin then K.Skin(frame.toggle, frame.farolInHub and "primary" or nil) end
        return
    end
    K.ShowPanels(frame, true)
    local W, H = 770, 530
    if frame.farolInHub then W, H = K.Area(frame, 770, 530) end
    ext = W - 770
    fit = frame.farolInHub and math.max(ROWS, math.min(MAX_ROWS, math.floor((H - 126) / ROW_H))) or ROWS
    for _, row in ipairs(frame.rows) do
        row:SetWidth(LIST_W + ext - 22)
        row.info:ClearAllPoints(); row.info:SetPoint("LEFT", row, "LEFT", 154, 0); row.info:SetWidth(192 + ext)
        row.when:ClearAllPoints(); row.when:SetPoint("LEFT", row, "LEFT", 350 + ext, 0)
        row.item:SetWidth(330 + ext)
        row.count:ClearAllPoints(); row.count:SetPoint("LEFT", row, "LEFT", 386 + ext, 0)
    end
    local off = frame.farolPanels and frame.farolPanels.off
    if off then for _, part in ipairs(off.parts) do part:Hide() end end
    -- Lista de cartas
    local all = Mail.Letters("all")
    local gold = 0
    for _, r in ipairs(all) do gold = gold + (r.letter.g or 0) end
    local list = K.Panel(frame, "list", 10, top, (LIST_W + ext), frame.farolInHub and (H - 30) or 500)
    list.title:SetText(T("ml_title"))
    list.sub:SetText(#all > 0 and string.format(ns.TN("ml_head", #all), #all, Money(gold)) or T("ml_sub"))
    local x = 24
    for _, b in ipairs(frame.filters) do
        b:SetText(T(FILTER_KEY[b.key]))
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, top - 36); b:Show()
        x = x + b:GetWidth() + 4
        if b.key == filter then b:LockHighlight() else b:UnlockHighlight() end
    end
    local letters = Mail.Letters(filter)
    local found = false
    for _, r in ipairs(letters) do if r.letter == selected then found = true end end
    if not found then selected = nil end
    local lines = Lines(letters)
    lastLines = #lines
    offset = math.max(0, math.min(offset, math.max(0, #lines - fit)))
    for i, row in ipairs(frame.rows) do
        local line = i <= fit and lines[offset + i]
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 24, top - 66 - (i - 1) * ROW_H)
        if line then ShowRow(row, line) end
    end
    local foot = ns.Dim(K.Text(frame, "foot", "GameFontHighlightSmall", 24, top - 66 - fit * ROW_H - 8, (LIST_W + ext) - 28))
    if #all == 0 then foot:SetText(T("ml_none"))
    elseif #letters == 0 then foot:SetText(T("ml_none_filter"))
    else foot:SetText(T("ml_click")) end
    -- Personagens: quando a caixa de cada um foi aberta
    local chars = RealmChars()
    local side = K.Panel(frame, "chars", (SIDE_X + ext), top, SIDE_W, 280)
    side.title:SetText(T("ml_chars_title")); side.sub:SetText(T("ml_chars_sub"))
    local inner = SIDE_W - 24
    local hidden = false
    for i = 1, SEEN_ROWS do
        local c = chars[i]
        local y = top - 34 - (i - 1) * 36
        local name = K.Text(frame, "char" .. i, "GameFontHighlight", (SIDE_X + ext) + 12, y, inner)
        local count = ns.Dim(K.Text(frame, "char" .. i .. "n", "GameFontHighlightSmall", (SIDE_X + ext) + 12, y - 16,
            math.floor(inner / 2) - 2))
        local seen = ns.Dim(K.Text(frame, "char" .. i .. "t", "GameFontHighlightSmall",
            (SIDE_X + ext) + 12 + math.floor(inner / 2) + 2, y - 16, math.floor(inner / 2) - 2, "RIGHT"))
        if c then
            local label = c.me and string.format(T("ml_you"), c.name) or c.name
            Fit(name, label, inner)
            if c.me and ns.C then name:SetText(ns.C.warn .. name:GetText() .. "|r") end
            local n = #c.info.l
            if c.info.n then
                hidden = true
                count:SetText(string.format(T("ml_of"), n, c.info.n))
            else
                count:SetText(string.format(ns.TN("ml_letters", n), n))
            end
            seen:SetText(When(c.info.t, c.me and mailOpen))
        else
            name:SetText(""); count:SetText(""); seen:SetText("")
        end
    end
    local more = ns.Dim(K.Text(frame, "charsMore", "GameFontHighlightSmall", (SIDE_X + ext) + 12, top - 34 - SEEN_ROWS * 36, inner))
    more:SetText(#chars > SEEN_ROWS and string.format(ns.TN("ml_more", #chars - SEEN_ROWS), #chars - SEEN_ROWS) or "")
    local note = ns.Dim(K.Text(frame, "charsNote", "GameFontHighlightSmall", (SIDE_X + ext) + 12, top - 34 - SEEN_ROWS * 36 - 16, inner))
    if note.SetWordWrap then note:SetWordWrap(true) end
    note:SetText(hidden and T("ml_hidden") or T("ml_note"))
    -- Opções
    local opts = K.Panel(frame, "opts", (SIDE_X + ext), top - 288, SIDE_W, 212)
    opts.title:SetText(T("ml_opts_title")); opts.sub:SetText("")
    frame.warn:ClearAllPoints(); frame.warn:SetPoint("TOPLEFT", (SIDE_X + ext) + 10, top - 322)
    frame.warn.label:SetText(T("ml_warn_opt")); frame.warn:SetChecked(WarnOn()); frame.warn:Show()
    local hint = ns.Dim(K.Text(frame, "warnHint", "GameFontHighlightSmall", (SIDE_X + ext) + 40, top - 348, SIDE_W - 52))
    if hint.SetWordWrap then hint:SetWordWrap(true) end
    hint:SetText(T("ml_warn_hint"))
    frame.clear:ClearAllPoints(); frame.clear:SetPoint("TOPLEFT", (SIDE_X + ext) + 14, top - 424); frame.clear:Show()
    -- 3.47: na Central, "Registro" e apagar ficam no cabeçalho da seção (Hub.UpdateHead usa este frame.clear)
    if frame.farolInHub then
        frame.clear:Hide(); frame.toggle:Hide()
    else
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", (SIDE_X + ext) + 14, top - 450); frame.toggle:Show()
    end
end

function Mail.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Mail.Open()
    window = window or CreateWindow()
    if not window:IsShown() then window:Show() else pcall(RefreshWindow) end
end

---------------------------------------------------------------------------
-- Comando: /farol correio [lista | ligar | desligar | aviso | limpar]
---------------------------------------------------------------------------

local WORDS = {
    ligar = "on", on = "on", desligar = "off", off = "off",
    limpar = "clear", apagar = "clear", clear = "clear",
    aviso = "warn", notice = "warn", warn = "warn",
    lista = "list", list = "list", resumo = "list",
}
local SWITCH = { on = true, ligar = true, sim = true, off = false, desligar = false, nao = false }

function Mail.HandleCommand(rest)
    rest = ns.Trim(rest or "")
    if #rest > 200 then Print(T("ml_usage")) return end
    local word, tail = string.match(rest, "^(%a*)%s*(.-)$")
    local action = WORDS[string.lower(word or "")]
    if rest == "" then
        Mail.ToggleWindow()
    elseif action == "on" and tail == "" then
        Mail.SetEnabled(true)
    elseif action == "off" and tail == "" then
        Mail.SetEnabled(false)
    elseif action == "clear" and tail == "" then
        Mail.Clear()
    elseif action == "warn" then
        local value = SWITCH[string.lower(tail)]
        if tail == "" then value = not WarnOn() end
        if value == nil then Print(T("ml_usage")) else Mail.SetWarn(value) end
    elseif action == "list" and tail == "" then
        if not Mail.Enabled() then Print(T("ml_off_hint")) return end
        local rows = {}
        for _, c in ipairs(RealmChars()) do
            if #c.info.l > 0 then rows[#rows + 1] = c end
        end
        if #rows == 0 then Print(T("ml_chat_none")) return end
        table.sort(rows, function(a, b)
            if a.info.l[1].x ~= b.info.l[1].x then return a.info.l[1].x < b.info.l[1].x end
            return a.name < b.name
        end)
        Print(T("ml_chat_head"))
        for i = 1, math.min(CHAT_MAX, #rows) do
            local c = rows[i]
            local n = #c.info.l
            Print(string.format(T("ml_chat_line"), c.name, string.format(ns.TN("ml_letters", n), n), Expiry(c.info.l[1].x)))
        end
        local extra = #rows - CHAT_MAX
        if extra > 0 then Print(string.format(T(extra == 1 and "ml_chat_more_1" or "ml_chat_more"), extra)) end
    else
        Print(T("ml_usage"))
    end
end

---------------------------------------------------------------------------
-- Eventos: só com a caixa aberta pelo jogador; aviso alguns segundos depois de entrar no mundo
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "MAIL_SHOW", "MAIL_INBOX_UPDATE", "MAIL_CLOSED" }) do
    pcall(events.RegisterEvent, events, event)
end
local clock, dirty, dirtyAt, warnAt, warned = 0, false, 0, nil, false
local Tick -- 3.52: só acorda com uma leitura ou o aviso marcados
local function ReadNow()
    dirty = false
    if (pcall(Mail.Scan)) then
        if window and window:IsShown() then pcall(RefreshWindow) end
    end
end
events:SetScript("OnEvent", function(_, event)
    if not DB() then return end
    if event == "MAIL_SHOW" then
        mailOpen = true -- a caixa ainda está vazia aqui: a leitura espera o MAIL_INBOX_UPDATE
    elseif event == "MAIL_INBOX_UPDATE" then
        if mailOpen and Mail.Enabled() and not dirty then dirty, dirtyAt = true, clock; ns.Wake(events, Tick, "Mail") end
    elseif event == "MAIL_CLOSED" then
        if dirty and Mail.Enabled() then ReadNow() end
        mailOpen, dirty = false, false
        if window and window:IsShown() then pcall(RefreshWindow) end
    elseif event == "PLAYER_ENTERING_WORLD" then
        if not warned and not warnAt then warnAt = clock + WARN_DELAY; ns.Wake(events, Tick, "Mail") end
    end
end)
Tick = function(_, elapsed)
    clock = clock + (tonumber(elapsed) or 0)
    if warnAt and clock >= warnAt then
        warnAt, warned = nil, true -- uma vez por sessão
        if WarnOn() then
            local text = WarnText()
            if text then
                if ns.Warnings and ns.Warnings.Notice then pcall(ns.Warnings.Notice, text, "mail") else Print(text) end
            end
        end
    end
    if dirty and clock - dirtyAt >= READ_DELAY then
        if Mail.Enabled() and mailOpen then ReadNow() else dirty = false end
    end
    if not warnAt and not dirty then ns.Sleep(events) end
end
