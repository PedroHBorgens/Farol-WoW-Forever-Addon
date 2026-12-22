-- Farol - Copiar configurações (3.67): leva as configurações do Farol para outro computador ou para um amigo num
-- código de texto. Exportar mostra o código numa caixa (o jogador copia com Ctrl+C); importar mostra antes o que vai
-- mudar e só aplica no clique, com Desfazer na sessão. Nada muda sozinho: a função só age quando o jogador pede.
-- Farol - Copy settings (3.67): export the settings as a text code and import them elsewhere, with a preview and Undo.
--
-- Segurança: o código leva SÓ configurações (barras sem a posição, avisos, alarmes e algumas opções gerais) — nada de
-- personagens, ouro, nomes, anotações, saques, correio ou receitas. O leitor é próprio (nunca executa código), com
-- limite de tamanho, de profundidade, de itens e de texto; tudo o que chega passa pela validação de sempre
-- (ns.ShareCore.Clean, no Core). Código adulterado, cortado ou de outra versão = "código inválido", nunca erro.
-- O Farol não envia o código para ninguém: copiar e colar é sempre o jogador.
--
-- Formato: "FAROL1:" .. corpo .. "!" .. soma (8 dígitos hex, estilo Adler, para pegar código cortado).
-- Corpo: t / f (booleano), n<número>; , s<tamanho>:<bytes> , { chave valor ... } (chave = texto ou inteiro 1..100).
local _, ns = ...

local Share = {}
ns.Share = Share

local VERSION = 1
local PREFIX = "FAROL"
local MAX_CODE = 16000     -- letras no máximo (a caixa também corta aqui)
local MAX_DEPTH = 5        -- raiz > parte > barra > itens > valor
local MAX_NODES = 3000     -- valores no total
local MAX_ENTRIES = 200    -- chaves por tabela
local MAX_STR = 200        -- bytes por texto
local MAX_NUM = 24         -- letras por número
local PARTS = { "bars", "warnings", "alarms", "general" }

local STRINGS = {
    pt = {
        cp_title      = "Copiar configurações",
        cp_sub        = "Leve suas configurações do Farol para outro computador ou para um amigo.",
        cp_export     = "Exportar",
        cp_import     = "Importar",
        cp_part_bars  = "Barras",
        cp_part_warnings = "Avisos",
        cp_part_alarms = "Alarmes",
        cp_part_general = "Opções gerais",
        cp_box_export = "Código: clique na caixa e use Ctrl+A e Ctrl+C para copiar.",
        cp_box_import = "Cole aqui o código (Ctrl+V):",
        cp_size       = "%d letras · só configurações: nenhum personagem, ouro ou anotação vai junto.",
        cp_none       = "Escolha pelo menos uma parte para exportar.",
        cp_wait       = "Nada muda até você clicar em Aplicar.",
        cp_valid      = "Código válido. Confira o que vai mudar:",
        cp_invalid    = "Código inválido: confira se copiou o código inteiro.",
        cp_too_long   = "Código grande demais: confira se colou só o código do Farol.",
        cp_newer      = "Este código é de uma versão mais nova do Farol: atualize o addon para importar.",
        cp_empty_code = "O código não traz nenhuma configuração.",
        cp_bars       = "Barras: %s (a posição continua a sua)",
        cp_bar_on     = "barra %d com %d itens",
        cp_bar_on_1   = "barra %d com %d item",
        cp_bar_off    = "barra %d escondida",
        cp_warnings   = "Avisos: %d de %d ligados",
        cp_alarms     = "Alarmes: %d (%s)",
        cp_alarms_none = "Alarmes: nenhum",
        cp_general    = "Opções gerais: %d (idioma: %s; cores para daltonismo: %s)",
        cp_lang_auto  = "automático",
        cp_yes        = "sim",
        cp_no         = "não",
        cp_apply      = "Aplicar",
        cp_undo       = "Desfazer",
        cp_applied    = "Configurações aplicadas: %s. Desfazer volta como estava (nesta sessão).",
        cp_undone     = "Configurações de antes restauradas.",
        cp_nothing    = "Escolha pelo menos uma parte para aplicar.",
        cp_chat_open  = "Copiar configurações: janela aberta (Configurações > Geral também abre).",
        cp_button     = "Copiar configurações...",
        cp_card       = "Copiar configurações",
        cp_card_hint  = "exportar ou importar num código",
        gen_desc_share = "Exporta suas configurações num código de texto ou importa um código (com prévia e Desfazer).",
        help_share    = "  /farol exportar      - copiar suas configurações num código (e /farol importar para colar um código)",
        news_share    = "Novo: Copiar configurações — exporte barras, avisos, alarmes e opções num código e importe em outro computador, com prévia e Desfazer (Configurações > Geral ou /farol exportar).",
    },
    en = {
        cp_title      = "Copy settings",
        cp_sub        = "Take your Farol settings to another computer or to a friend.",
        cp_export     = "Export",
        cp_import     = "Import",
        cp_part_bars  = "Bars",
        cp_part_warnings = "Warnings",
        cp_part_alarms = "Alarms",
        cp_part_general = "General options",
        cp_box_export = "Code: click the box and use Ctrl+A and Ctrl+C to copy.",
        cp_box_import = "Paste the code here (Ctrl+V):",
        cp_size       = "%d letters · settings only: no character, gold or note goes along.",
        cp_none       = "Choose at least one part to export.",
        cp_wait       = "Nothing changes until you click Apply.",
        cp_valid      = "Valid code. Check what will change:",
        cp_invalid    = "Invalid code: check that you copied the whole code.",
        cp_too_long   = "Code too long: check that you pasted only the Farol code.",
        cp_newer      = "This code is from a newer Farol version: update the addon to import it.",
        cp_empty_code = "The code has no settings in it.",
        cp_bars       = "Bars: %s (your position stays)",
        cp_bar_on     = "bar %d with %d items",
        cp_bar_on_1   = "bar %d with %d item",
        cp_bar_off    = "bar %d hidden",
        cp_warnings   = "Warnings: %d of %d on",
        cp_alarms     = "Alarms: %d (%s)",
        cp_alarms_none = "Alarms: none",
        cp_general    = "General options: %d (language: %s; colorblind colors: %s)",
        cp_lang_auto  = "automatic",
        cp_yes        = "yes",
        cp_no         = "no",
        cp_apply      = "Apply",
        cp_undo       = "Undo",
        cp_applied    = "Settings applied: %s. Undo brings back what you had (this session).",
        cp_undone     = "Previous settings restored.",
        cp_nothing    = "Choose at least one part to apply.",
        cp_chat_open  = "Copy settings: window open (Settings > General opens it too).",
        cp_button     = "Copy settings...",
        cp_card       = "Copy settings",
        cp_card_hint  = "export or import as a code",
        gen_desc_share = "Exports your settings as a text code or imports a code (with preview and Undo).",
        help_share    = "  /farol export        - copy your settings as a code (and /farol import to paste a code)",
        news_share    = "New: Copy settings — export bars, warnings, alarms and options as a code and import them on another computer, with preview and Undo (Settings > General or /farol export).",
    },
}
for lang, entries in pairs(STRINGS) do
    ns.STRINGS[lang] = ns.STRINGS[lang] or {}
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function Print(text) if ns.Print then ns.Print(text) end end

---------------------------------------------------------------------------
-- Código: escrever e ler (sem executar nada)
---------------------------------------------------------------------------

local function Finite(n) return type(n) == "number" and n == n and n > -math.huge and n < math.huge end

-- Chaves em ordem fixa (números primeiro, depois textos): o mesmo dado dá sempre o mesmo código.
local function SortedKeys(t)
    local keys = {}
    for k in pairs(t) do
        if type(k) == "string" or (type(k) == "number" and Finite(k)) then keys[#keys + 1] = k end
    end
    table.sort(keys, function(a, b)
        if type(a) ~= type(b) then return type(a) == "number" end
        return a < b
    end)
    return keys
end

local function NumText(n)
    if n == math.floor(n) and n > -1e15 and n < 1e15 then return string.format("%d", n) end
    return string.format("%.10g", n)
end

local function Write(out, value, depth)
    local kind = type(value)
    if kind == "boolean" then
        out[#out + 1] = value and "t" or "f"
    elseif kind == "number" then
        if not Finite(value) then return false end
        out[#out + 1] = "n" .. NumText(value) .. ";"
    elseif kind == "string" then
        local s = string.sub(string.gsub(value, "[%c|]", ""), 1, MAX_STR) -- sem códigos do chat nem controle
        out[#out + 1] = "s" .. #s .. ":" .. s
    elseif kind == "table" then
        if depth >= MAX_DEPTH then return false end
        out[#out + 1] = "{"
        for _, k in ipairs(SortedKeys(value)) do
            local mark = #out
            if not (Write(out, k, depth + 1) and Write(out, value[k], depth + 1)) then
                for i = #out, mark + 1, -1 do out[i] = nil end -- valor que não dá para escrever: fica de fora
            end
        end
        out[#out + 1] = "}"
    else
        return false
    end
    return true
end

local function Checksum(body)
    local a, b = 1, 0
    for i = 1, #body do
        a = (a + string.byte(body, i)) % 65521
        b = (b + a) % 65521
    end
    return string.format("%04x%04x", b, a)
end

-- Código das partes escolhidas (sel = { bars = true, ... }); nil se nenhuma.
function Share.Encode(data, sel)
    if type(data) ~= "table" then return nil end
    local root, any = {}, false
    for _, part in ipairs(PARTS) do
        if (not sel or sel[part]) and data[part] ~= nil then root[part] = data[part]; any = true end
    end
    if not any then return nil end
    local out = {}
    Write(out, root, 0)
    local body = table.concat(out)
    return PREFIX .. VERSION .. ":" .. body .. "!" .. Checksum(body)
end

local FAIL = {}
local function Fail() error(FAIL, 0) end

local function Parse(body)
    local pos, nodes = 1, 0
    local function Value(depth)
        if depth > MAX_DEPTH then Fail() end
        nodes = nodes + 1
        if nodes > MAX_NODES then Fail() end
        local c = string.sub(body, pos, pos)
        if c == "t" then pos = pos + 1 return true end
        if c == "f" then pos = pos + 1 return false end
        if c == "n" then
            local stop = string.find(body, ";", pos + 1, true)
            if not stop or stop - pos - 1 > MAX_NUM or stop == pos + 1 then Fail() end
            local text = string.sub(body, pos + 1, stop - 1)
            if not string.find(text, "^%-?[%d%.eE%+%-]+$") then Fail() end
            local n = tonumber(text)
            if not Finite(n) then Fail() end
            pos = stop + 1
            return n
        end
        if c == "s" then
            local len, start = string.match(body, "^(%d%d?%d?):()", pos + 1)
            len = tonumber(len)
            if not len or len > MAX_STR then Fail() end
            local s = string.sub(body, start, start + len - 1)
            if #s < len or string.find(s, "[%c|]") then Fail() end
            pos = start + len
            return s
        end
        if c == "{" then
            pos = pos + 1
            local t, count = {}, 0
            while true do
                if string.sub(body, pos, pos) == "}" then pos = pos + 1 return t end
                if pos > #body then Fail() end
                count = count + 1
                if count > MAX_ENTRIES then Fail() end
                local key = Value(depth + 1)
                if type(key) == "number" then
                    if key ~= math.floor(key) or key < 1 or key > 100 then Fail() end
                elseif type(key) ~= "string" then
                    Fail()
                end
                if t[key] ~= nil then Fail() end
                t[key] = Value(depth + 1)
            end
        end
        Fail()
    end
    local value = Value(0)
    if pos ~= #body + 1 then Fail() end
    return value
end

-- Apara espaços nas pontas em tempo linear (o código pode ter até MAX_CODE letras).
local function TrimEnds(text)
    local first = string.find(text, "%S")
    if not first then return "" end
    local last = #text
    while last > first do
        local byte = string.byte(text, last)
        if byte ~= 32 and (byte < 9 or byte > 13) then break end
        last = last - 1
    end
    return string.sub(text, first, last)
end

-- Lê um código. Devolve (dados validados) ou (nil, chave do motivo). Nunca dá erro.
function Share.Decode(text)
    if type(text) ~= "string" then return nil, "cp_invalid" end
    if #text > MAX_CODE + 64 then return nil, "cp_too_long" end
    text = TrimEnds(text)
    if #text > MAX_CODE then return nil, "cp_too_long" end
    local version, rest = string.match(text, "^" .. PREFIX .. "(%d%d?%d?):(.*)$")
    version = tonumber(version)
    if not version then return nil, "cp_invalid" end
    if version > VERSION then return nil, "cp_newer" end
    if version ~= VERSION then return nil, "cp_invalid" end
    local body, sum = string.match(rest, "^(.*)!(%x%x%x%x%x%x%x%x)$")
    if not body or string.lower(sum) ~= Checksum(body) then return nil, "cp_invalid" end
    local ok, value = pcall(Parse, body)
    if not ok or type(value) ~= "table" then return nil, "cp_invalid" end
    local core = ns.ShareCore
    local okClean, clean = pcall(core and core.Clean or function() return nil end, value)
    if not okClean then return nil, "cp_invalid" end
    if not clean then return nil, "cp_empty_code" end
    return clean
end

---------------------------------------------------------------------------
-- Prévia: o que o código traz (também usada no Exportar, para mostrar o que vai junto)
---------------------------------------------------------------------------

local function LangName(code)
    if code == "pt" then return "Português" elseif code == "en" then return "English" end
    return T("cp_lang_auto")
end

function Share.Describe(data)
    local lines = {}
    if type(data) ~= "table" then return lines end
    if type(data.bars) == "table" then
        local parts = {}
        for n = 1, 3 do
            local bar = data.bars[n]
            if type(bar) == "table" then
                if bar.shown then
                    local count = 0
                    if type(bar.items) == "table" then
                        for _, on in pairs(bar.items) do if on == true then count = count + 1 end end
                    end
                    parts[#parts + 1] = string.format(T(count == 1 and "cp_bar_on_1" or "cp_bar_on"), n, count)
                else
                    parts[#parts + 1] = string.format(T("cp_bar_off"), n)
                end
            end
        end
        lines[#lines + 1] = { part = "bars", text = string.format(T("cp_bars"), table.concat(parts, " · ")) }
    end
    if type(data.warnings) == "table" then
        local keys = ns.Warnings and ns.Warnings.TOGGLE_KEYS or {}
        local on = 0
        for _, key in ipairs(keys) do if data.warnings[key] == true then on = on + 1 end end
        lines[#lines + 1] = { part = "warnings", text = string.format(T("cp_warnings"), on, #keys) }
    end
    if type(data.alarms) == "table" then
        local times = {}
        for i, alarm in ipairs(data.alarms) do
            if i > 4 then times[#times + 1] = "..." break end
            if type(alarm) == "table" and Finite(alarm.h) and Finite(alarm.m) then
                times[#times + 1] = string.format("%02d:%02d", alarm.h, alarm.m)
            end
        end
        lines[#lines + 1] = { part = "alarms", text = #data.alarms == 0 and T("cp_alarms_none")
            or string.format(T("cp_alarms"), #data.alarms, table.concat(times, ", ")) }
    end
    if type(data.general) == "table" then
        local count = 0
        for _ in pairs(data.general) do count = count + 1 end
        local g = data.general
        lines[#lines + 1] = { part = "general", text = string.format(T("cp_general"), count,
            g.lang ~= nil and LangName(g.lang) or "--", g.colorblind == nil and "--" or T(g.colorblind and "cp_yes" or "cp_no")) }
    end
    return lines
end

---------------------------------------------------------------------------
-- Aplicar e Desfazer (só na sessão)
---------------------------------------------------------------------------

Share.backup = nil -- { data, parts }: o que havia antes do último Aplicar

local function PartNames(done)
    local names = {}
    for _, part in ipairs(PARTS) do
        if done[part] then names[#names + 1] = string.lower(T("cp_part_" .. part)) end
    end
    return table.concat(names, ", ")
end

function Share.Apply(data, sel)
    local core = ns.ShareCore
    if not core or type(data) ~= "table" then return false end
    local parts = {}
    for _, part in ipairs(PARTS) do if sel[part] and data[part] ~= nil then parts[part] = true end end
    if next(parts) == nil then Print(T("cp_nothing")) return false end
    local ok, backup, done = pcall(core.Apply, data, parts)
    if not ok or not backup then return false end
    Share.backup = { data = backup, parts = done }
    Print(string.format(T("cp_applied"), PartNames(done)))
    return true
end

function Share.Undo()
    local core = ns.ShareCore
    local saved = Share.backup
    if not (core and saved) then return false end
    Share.backup = nil
    local ok = pcall(core.Apply, saved.data, saved.parts)
    if ok then Print(T("cp_undone")) end
    return ok
end

---------------------------------------------------------------------------
-- Janela
---------------------------------------------------------------------------

local window
local mode = "export"
local exportSel = { bars = true, warnings = true, alarms = true, general = true }
local importSel = { bars = true, warnings = true, alarms = true, general = true }
local pending, problem, exportCode -- código lido (validado) / motivo do erro / código mostrado
local LINES = 4
local Refresh

local function CurrentData()
    local core = ns.ShareCore
    if not core then return nil end
    local ok, data = pcall(core.Collect)
    return ok and data or nil
end

function Share.ExportCode(sel)
    local data = CurrentData()
    return data and Share.Encode(data, sel or exportSel) or nil
end

local function SetMode(newMode)
    mode = newMode == "import" and "import" or "export"
    if window then
        window.box:SetText("")
        if mode == "import" then pending, problem = nil, nil end
        Refresh()
    end
end

local function OnBoxChanged(self, userInput)
    if not userInput then return end
    if mode == "export" then
        -- Só leitura: o que o jogador digitar volta ao código (a caixa fica com o foco).
        self:SetText(exportCode or "")
        if self.HighlightText then self:HighlightText() end
        return
    end
    local text = self:GetText() or ""
    if TrimEnds(string.sub(text, 1, 64)) == "" and #text < 64 then
        pending, problem = nil, nil
    else
        pending, problem = Share.Decode(text)
    end
    Refresh()
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolShare", UIParent, ns.backdropTemplate)
    frame:SetSize(620, 392)
    frame:SetPoint("CENTER", 0, 40)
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
    frame.sub = ns.Dim(frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    frame.sub:SetPoint("TOP", 0, -42)
    frame.sub:SetWidth(560)
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    frame.farolClose = close
    close:SetPoint("TOPRIGHT", -6, -6)

    frame.tabs = {}
    for i, key in ipairs({ "export", "import" }) do
        local tab = CreateFrame("Button", i == 1 and "FarolShareExport" or "FarolShareImport", frame, "UIPanelButtonTemplate")
        tab:SetSize(150, 24)
        tab:SetPoint("TOPLEFT", 24 + (i - 1) * 158, -64)
        tab:SetScript("OnClick", function() SetMode(key) end)
        frame.tabs[key] = tab
    end

    frame.parts = {}
    for i, part in ipairs(PARTS) do
        local check = CreateFrame("CheckButton", "FarolSharePart" .. i, frame, "UICheckButtonTemplate")
        check:SetSize(24, 24)
        check:SetPoint("TOPLEFT", 22 + (i - 1) * 144, -98)
        check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        check.label:SetPoint("LEFT", check, "RIGHT", 2, 0)
        check.label:SetJustifyH("LEFT")
        check:SetScript("OnClick", function(self)
            local on = self:GetChecked() and true or false
            if mode == "export" then exportSel[part] = on else importSel[part] = on end
            Refresh()
        end)
        frame.parts[part] = check
    end

    frame.boxLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.boxLabel:SetPoint("TOPLEFT", 26, -134)
    frame.boxLabel:SetWidth(568)
    frame.boxLabel:SetJustifyH("LEFT")
    local box = CreateFrame("EditBox", "FarolShareBox", frame, "InputBoxTemplate")
    box:SetSize(560, 24)
    box:SetPoint("TOPLEFT", 32, -152)
    box:SetAutoFocus(false)
    if box.SetMaxLetters then box:SetMaxLetters(MAX_CODE) end
    box:SetScript("OnTextChanged", OnBoxChanged)
    box:SetScript("OnEditFocusGained", function(self)
        if mode == "export" and self.HighlightText then self:HighlightText() end
    end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    frame.box = box

    frame.status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.status:SetPoint("TOPLEFT", 26, -186)
    frame.status:SetWidth(568)
    frame.status:SetJustifyH("LEFT")
    frame.lines = {}
    for i = 1, LINES do
        local fs = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        fs:SetPoint("TOPLEFT", 26, -212 - (i - 1) * 24)
        fs:SetWidth(568)
        fs:SetJustifyH("LEFT")
        frame.lines[i] = fs
    end
    frame.note = ns.Dim(frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    frame.note:SetPoint("TOPLEFT", 26, -316)
    frame.note:SetWidth(568)
    frame.note:SetJustifyH("LEFT")

    frame.apply = CreateFrame("Button", "FarolShareApply", frame, "UIPanelButtonTemplate")
    frame.apply:SetSize(150, 24)
    frame.apply:SetPoint("BOTTOMLEFT", 24, 20)
    frame.apply:SetScript("OnClick", function()
        if pending and Share.Apply(pending, importSel) then Refresh() end
    end)
    frame.undo = CreateFrame("Button", "FarolShareUndo", frame, "UIPanelButtonTemplate")
    frame.undo:SetSize(150, 24)
    frame.undo:SetPoint("BOTTOMLEFT", 182, 20)
    frame.undo:SetScript("OnClick", function()
        Share.Undo()
        Refresh()
    end)

    frame:SetScript("OnShow", function() pcall(Refresh) end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolShare")
    ns.MakeToplevel(frame)
    return frame
end

Refresh = function()
    if not (window and window:IsShown()) then return end
    local C = ns.C or {}
    window.title:SetText(T("cp_title"))
    window.sub:SetText(T("cp_sub"))
    for key, tab in pairs(window.tabs) do
        tab:SetText(key == mode and ("|cffffffff" .. T("cp_" .. key) .. "|r") or T("cp_" .. key))
        if tab.LockHighlight then if key == mode then tab:LockHighlight() else tab:UnlockHighlight() end end
    end
    local sel = mode == "export" and exportSel or importSel
    for _, part in ipairs(PARTS) do
        local check = window.parts[part]
        check.label:SetText(T("cp_part_" .. part))
        check:SetChecked(sel[part] and true or false)
        local usable = mode == "export" or (pending ~= nil and pending[part] ~= nil)
        if usable then check:Enable() else check:Disable() end
        check:SetAlpha(usable and 1 or 0.5)
    end
    local describe
    if mode == "export" then
        local data = CurrentData()
        exportCode = data and Share.Encode(data, exportSel) or nil
        window.boxLabel:SetText(T("cp_box_export"))
        window.box:SetText(exportCode or "")
        if exportCode then
            window.status:SetText(string.format(T("cp_size"), #exportCode))
            local chosen = {}
            for _, part in ipairs(PARTS) do if exportSel[part] then chosen[part] = data[part] end end
            describe = Share.Describe(chosen)
        else
            window.status:SetText((C.warn or "") .. T("cp_none") .. "|r")
            describe = {}
        end
        window.note:SetText("")
        window.apply:Hide()
    else
        window.boxLabel:SetText(T("cp_box_import"))
        if pending then
            window.status:SetText((C.good or "") .. T("cp_valid") .. "|r")
            local chosen = {}
            for _, part in ipairs(PARTS) do if importSel[part] then chosen[part] = pending[part] end end
            describe = Share.Describe(chosen)
            window.note:SetText(T("cp_wait"))
        elseif problem then
            window.status:SetText((C.bad or "") .. T(problem) .. "|r")
            describe = {}
            window.note:SetText("")
        else
            window.status:SetText("")
            describe = {}
            window.note:SetText(T("cp_wait"))
        end
        window.apply:SetText(T("cp_apply"))
        window.apply:Show()
        local any = false
        if pending then for _, part in ipairs(PARTS) do if importSel[part] and pending[part] ~= nil then any = true end end end
        if any then window.apply:Enable() else window.apply:Disable() end
    end
    for i = 1, LINES do
        local line = describe[i]
        window.lines[i]:SetText(line and line.text or "")
    end
    window.undo:SetText(T("cp_undo"))
    if Share.backup then window.undo:Show() else window.undo:Hide() end
end

function Share.Open(which)
    if not window then window = CreateWindow() end
    mode = which == "import" and "import" or "export"
    if mode == "import" then pending, problem = nil, nil; window.box:SetText("") end
    if window:IsShown() then Refresh() else window:Show() end
    return window
end

function Share.Toggle(which)
    if window and window:IsShown() and (not which or which == mode) then window:Hide() return end
    Share.Open(which)
end

function Share.Refresh() if window then pcall(Refresh) end end

-- /farol exportar | /farol importar
function Share.Command(which)
    Share.Open(which)
    Print(T("cp_chat_open"))
end
