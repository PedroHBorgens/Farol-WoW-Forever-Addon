--[[
  Farol — Aparência da barra / Bar appearance

  Escala (50% a 200%), opacidade do fundo (0% a 100%), borda, formato da barra (uma linha,
  uma coluna ou a largura que o jogador arrastar),
  esconder em combate e esconder em masmorras/raides/arenas.
  Usa botões [-] e [+] em vez de barra deslizante (o modelo de slider mudou entre versões do jogo).
]]

local _, ns = ...

local SCALE_MIN, SCALE_MAX, SCALE_STEP = 50, 200, 10  -- em %
local BG_MIN, BG_MAX, BG_STEP = 0, 100, 10            -- em %
local FONT_MIN, FONT_MAX, FONT_STEP = 8, 24, 1
local ICON_MIN, ICON_MAX, ICON_STEP = 10, 32, 2
local FONT_DEFAULT, ICON_DEFAULT = 11, 14

local Appearance = {}
ns.Appearance = Appearance

---------------------------------------------------------------------------
-- Textos / Strings
---------------------------------------------------------------------------

local STRINGS = {
    pt = {
        app_title     = "Aparência",
        app_scale     = "Escala:",
        app_bg        = "Fundo:",
        app_font      = "Texto:",
        app_icon      = "Ícones:",
        app_set_font  = "tamanho do texto: %d.",
        app_set_icon  = "tamanho dos ícones: %d.",
        app_bad_font  = "tamanho de texto inválido: use de 8 a 24.",
        app_bad_icon  = "tamanho de ícone inválido: use de 10 a 32.",
        app_layout    = "Formato:",
        app_oneline   = "Uma linha",
        app_onecolumn = "Uma coluna",
        app_layout_hint = "ou arraste a alça no canto inferior direito da barra (com a barra destravada)",
        app_set_row   = "formato: uma linha.",
        app_set_col   = "formato: uma coluna.",
        app_set_width = "largura da barra: %d pixels.",
        app_bad_width = "largura inválida: use de 60 a 4000 pixels.",
        app_border    = "Mostrar borda",
        app_combat    = "Esconder em combate",
        app_instance  = "Esconder em masmorras, raides, arenas e campos de batalha",
        app_icons     = "Mostrar ícones na barra",
        app_warnbutton = "Mostrar botão do histórico de avisos",
        app_lootbutton = "Mostrar botão de saques",
        app_notesbutton = "Mostrar botão das anotações",
        app_tooltipfull = "Tooltip completo (todas as informações em qualquer item)",
        app_reset     = "Restaurar padrão",
        app_set_scale = "escala: %d%%.",
        app_set_bg    = "fundo: %d%% de opacidade.",
        app_on        = "ligado: %s",
        app_off       = "desligado: %s",
        app_restored  = "aparência restaurada ao padrão.",
        app_bad_scale = "escala inválida: use de 50 a 200 (%).",
        app_bad_bg    = "fundo inválido: use de 0 a 100 (%).",
        app_usage     = "uso: /farol aparencia escala N || fundo N || texto N || icones N || linha || coluna || largura N || borda || icones || botao || botaosaques || combate || instancia || padrao",
        app_c_size = "Tamanho", app_c_layout = "Formato", app_c_buttons = "Botões e tooltip", app_c_hide = "Esconder a barra",
        app_m_scale = "Escala", app_m_bg = "Fundo", app_m_font = "Texto", app_m_icon = "Ícones",
        app_m_border = "Mostrar borda", app_m_icons = "Mostrar ícones",
        app_m_warnButton = "Histórico de avisos", app_m_lootButton = "Saques", app_m_notesButton = "Anotações",
        app_m_tooltipFull = "Tooltip completo", app_m_hideCombat = "Em combate", app_m_hideInstance = "Em masmorras e raides",
        app_m_layout_hint = "Ou arraste a alça no canto da barra (com ela destravada).",
        app_m_hide_hint = "Também em arenas e campos de batalha.",
        opt_appearance = "Aparência...",
        help_appearance = "  /farol aparencia     - abrir a janela de aparência (escala, fundo, formato, esconder em combate)",
    },
    en = {
        app_title     = "Appearance",
        app_scale     = "Scale:",
        app_bg        = "Background:",
        app_font      = "Text:",
        app_icon      = "Icons:",
        app_set_font  = "text size: %d.",
        app_set_icon  = "icon size: %d.",
        app_bad_font  = "invalid text size: use 8 to 24.",
        app_bad_icon  = "invalid icon size: use 10 to 32.",
        app_layout    = "Layout:",
        app_oneline   = "One line",
        app_onecolumn = "One column",
        app_layout_hint = "or drag the grip at the bottom-right corner of the bar (bar unlocked)",
        app_set_row   = "layout: one line.",
        app_set_col   = "layout: one column.",
        app_set_width = "bar width: %d pixels.",
        app_bad_width = "invalid width: use 60 to 4000 pixels.",
        app_border    = "Show border",
        app_combat    = "Hide in combat",
        app_instance  = "Hide in dungeons, raids, arenas and battlegrounds",
        app_icons     = "Show icons on the bar",
        app_warnbutton = "Show the warning history button",
        app_lootbutton = "Show the loot button",
        app_notesbutton = "Show the notes button",
        app_tooltipfull = "Full tooltip (all information on every item)",
        app_reset     = "Restore defaults",
        app_set_scale = "scale: %d%%.",
        app_set_bg    = "background: %d%% opacity.",
        app_on        = "on: %s",
        app_off       = "off: %s",
        app_restored  = "appearance restored to defaults.",
        app_bad_scale = "invalid scale: use 50 to 200 (%).",
        app_bad_bg    = "invalid background: use 0 to 100 (%).",
        app_usage     = "usage: /farol appearance scale N || bg N || text N || icons N || row || column || width N || border || icons || button || lootbutton || combat || instance || default",
        app_c_size = "Size", app_c_layout = "Layout", app_c_buttons = "Buttons and tooltip", app_c_hide = "Hide the bar",
        app_m_scale = "Scale", app_m_bg = "Background", app_m_font = "Text", app_m_icon = "Icons",
        app_m_border = "Show border", app_m_icons = "Show icons",
        app_m_warnButton = "Warning history", app_m_lootButton = "Loot", app_m_notesButton = "Notes",
        app_m_tooltipFull = "Full tooltip", app_m_hideCombat = "In combat", app_m_hideInstance = "In dungeons and raids",
        app_m_layout_hint = "Or drag the grip at the corner of the bar (bar unlocked).",
        app_m_hide_hint = "Also in arenas and battlegrounds.",
        opt_appearance = "Appearance...",
        help_appearance = "  /farol appearance    - open the appearance window (scale, background, layout, hide in combat)",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do
        ns.STRINGS[lang][key] = value
    end
end

local function T(key) return ns.T(key) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB() end

-- Opções liga/desliga: chave salva -> texto do menu
local TOGGLES = {
    border = "app_border",
    hideCombat = "app_combat",
    hideInstance = "app_instance",
    icons = "app_icons",
    warnButton = "app_warnbutton",
    lootButton = "app_lootbutton",
    notesButton = "app_notesbutton",
    tooltipFull = "app_tooltipfull",
}

---------------------------------------------------------------------------
-- Ajustes
---------------------------------------------------------------------------

local RefreshWindow -- definida abaixo

local function Apply()
    ns.ApplyAppearance()
    ns.ApplyVisibility()
    if RefreshWindow then RefreshWindow() end
    if ns.RefreshOptions then ns.RefreshOptions() end -- botões e tooltip completo também ficam na aba Geral
end

local function Percent(value) return math.floor(value * 100 + 0.5) end

local function SetScalePercent(value)
    value = tonumber(value)
    if not value or value ~= math.floor(value) or value < SCALE_MIN or value > SCALE_MAX then
        Print(T("app_bad_scale"))
        return false
    end
    DB().scale = value / 100
    Apply()
    Print(string.format(T("app_set_scale"), value))
    return true
end

local function SetBgPercent(value)
    value = tonumber(value)
    if not value or value ~= math.floor(value) or value < BG_MIN or value > BG_MAX then
        Print(T("app_bad_bg"))
        return false
    end
    DB().bgAlpha = value / 100
    Apply()
    Print(string.format(T("app_set_bg"), value))
    return true
end

local function Clamp(value, low, high) return math.max(low, math.min(high, value)) end

local function StepScale(direction)
    SetScalePercent(Clamp(Percent(DB().scale) + direction * SCALE_STEP, SCALE_MIN, SCALE_MAX))
end

local function StepBg(direction)
    SetBgPercent(Clamp(Percent(DB().bgAlpha) + direction * BG_STEP, BG_MIN, BG_MAX))
end

local function SetSize(key, value, low, high, okKey, badKey)
    value = tonumber(value)
    if not value or value ~= math.floor(value) or value < low or value > high then
        Print(T(badKey))
        return false
    end
    DB()[key] = value
    Apply()
    Print(string.format(T(okKey), value))
    return true
end

local function SetFontSize(value) return SetSize("fontSize", value, FONT_MIN, FONT_MAX, "app_set_font", "app_bad_font") end
local function SetIconSize(value) return SetSize("iconSize", value, ICON_MIN, ICON_MAX, "app_set_icon", "app_bad_icon") end

local function StepFont(direction)
    SetFontSize(Clamp(DB().fontSize + direction * FONT_STEP, FONT_MIN, FONT_MAX))
end

local function StepIcon(direction)
    SetIconSize(Clamp(DB().iconSize + direction * ICON_STEP, ICON_MIN, ICON_MAX))
end

local function SetLayout(width, messageKey)
    ns.SetBarWidth(width)
    if RefreshWindow then RefreshWindow() end
    if messageKey then Print(T(messageKey)) end
end

local function SetWidth(value)
    value = tonumber(value)
    if not value or value ~= math.floor(value) or value < 60 or value > 4000 then
        Print(T("app_bad_width"))
        return
    end
    SetLayout(value)
    Print(string.format(T("app_set_width"), value))
end

local function SetToggle(key, value)
    DB()[key] = value
    Apply()
    Print(string.format(value and T("app_on") or T("app_off"), T(TOGGLES[key])))
end

local function RestoreDefaults()
    local db = DB()
    db.scale, db.bgAlpha, db.border = 1, 0.7, true
    db.barWidth, db.hideCombat, db.hideInstance = 0, false, false
    db.icons, db.warnButton, db.lootButton = true, true, true
    db.notesButton = false
    db.tooltipFull = false
    db.fontSize, db.iconSize = FONT_DEFAULT, ICON_DEFAULT
    Apply()
    Print(T("app_restored"))
end

---------------------------------------------------------------------------
-- Janela
---------------------------------------------------------------------------

local window
local CHECK_ORDER = { "icons", "border", "warnButton", "lootButton", "notesButton", "tooltipFull", "hideCombat", "hideInstance" }

local function StepperRow(frame, y, name, onStep)
    local row = {}
    row.label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.label:SetPoint("TOPLEFT", 24, y)
    row.down = CreateFrame("Button", name .. "Down", frame, "UIPanelButtonTemplate")
    row.down:SetSize(26, 22)
    row.down:SetPoint("TOPLEFT", 130, y + 4)
    row.down:SetText("-")
    row.down:SetScript("OnClick", function() onStep(-1) end)
    row.value = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.value:SetPoint("LEFT", row.down, "RIGHT", 8, 0)
    row.value:SetWidth(48)
    row.up = CreateFrame("Button", name .. "Up", frame, "UIPanelButtonTemplate")
    row.up:SetSize(26, 22)
    row.up:SetPoint("LEFT", row.value, "RIGHT", 8, 0)
    row.up:SetText("+")
    row.up:SetScript("OnClick", function() onStep(1) end)
    return row
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolAppearance", UIParent, ns.backdropTemplate)
    frame:SetSize(520, 484) -- 3.25: + "Mostrar botão das anotações"; 3.31.2: textos longos das caixinhas cabem
    frame:SetPoint("CENTER", 0, 40)
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if frame.SetBackdrop then
        frame:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 },
        })
    end
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOP", 0, -18)
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    frame.farolClose = close -- na Central fica escondido: o X da Central fecha tudo (3.31.2)
    close:SetPoint("TOPRIGHT", -6, -6)

    frame.scale = StepperRow(frame, -54, "FarolAppScale", StepScale)
    frame.bg = StepperRow(frame, -84, "FarolAppBg", StepBg)
    frame.font = StepperRow(frame, -114, "FarolAppFont", StepFont)
    frame.icon = StepperRow(frame, -144, "FarolAppIcon", StepIcon)

    -- Formato: atalhos "Uma linha" / "Uma coluna" (ou a alça no canto da barra).
    frame.layoutLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.layoutLabel:SetPoint("TOPLEFT", 24, -174)
    frame.oneLine = CreateFrame("Button", "FarolAppOneLine", frame, "UIPanelButtonTemplate")
    frame.oneLine:SetSize(110, 22)
    frame.oneLine:SetPoint("TOPLEFT", 130, -170)
    frame.oneLine:SetScript("OnClick", function() SetLayout(0, "app_set_row") end)
    frame.oneColumn = CreateFrame("Button", "FarolAppOneColumn", frame, "UIPanelButtonTemplate")
    frame.oneColumn:SetSize(110, 22)
    frame.oneColumn:SetPoint("LEFT", frame.oneLine, "RIGHT", 8, 0)
    frame.oneColumn:SetScript("OnClick", function() SetLayout(1, "app_set_col") end)
    frame.layoutHint = ns.Dim(frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    frame.layoutHint:SetPoint("TOPLEFT", 24, -198)
    frame.layoutHint:SetWidth(420)
    frame.layoutHint:SetJustifyH("LEFT")

    frame.checks = {}
    local y = -218
    for _, key in ipairs(CHECK_ORDER) do
        local check = CreateFrame("CheckButton", "FarolApp_" .. key, frame, "UICheckButtonTemplate")
        check:SetSize(24, 24)
        check:SetPoint("TOPLEFT", 20, y)
        check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        check.label:SetPoint("LEFT", check, "RIGHT", 4, 0)
        check:SetScript("OnClick", function(self) SetToggle(key, self:GetChecked() and true or false) end)
        frame.checks[key] = check
        y = y - 26
    end

    frame.reset = CreateFrame("Button", "FarolAppReset", frame, "UIPanelButtonTemplate")
    frame.reset:SetSize(150, 22)
    frame.reset:SetPoint("BOTTOMRIGHT", -24, 18)
    frame.reset:SetScript("OnClick", RestoreDefaults)

    frame:SetScript("OnShow", function() RefreshWindow() end)
    tinsert(UISpecialFrames, "FarolAppearance") -- ESC fecha
    ns.MakeToplevel(frame) -- abre na frente e vem para a frente ao clicar
    frame:Hide()
    return frame
end

-- 3.82: na Central moderna, as mesmas opções em quatro cartões (Tamanho, Formato, Botões e tooltip, Esconder a barra)
-- com a moldura, os botões e os interruptores dela. Nos outros visuais a janela é a de sempre; trocar é reversível.
local OLD_W, OLD_H, NEW_W, NEW_H = 520, 484, 640, 386
local STEPPERS = { "scale", "font", "icon", "bg" }
local OLD_STEP = { scale = -54, bg = -84, font = -114, icon = -144 }
local CARDS = { -- chave, x, y, altura, caixinhas e onde a primeira começa
    { "size", 12, -44, 152, {} },
    { "layout", 324, -44, 152, { "border", "icons" }, -92 },
    { "buttons", 12, -206, 136, { "warnButton", "lootButton", "notesButton", "tooltipFull" }, -32 },
    { "hide", 324, -206, 136, { "hideCombat", "hideInstance" }, -32 },
}
local CARD_W = 304

local function At(region, x, y) region:ClearAllPoints(); region:SetPoint("TOPLEFT", x, y) end

local function Modern(frame, on)
    local Kit = ns.Hub and ns.Hub.Kit
    if not Kit or (not on and not frame.farolModern) then return end -- nunca ficou moderna: nada a desfazer
    if on and not frame.modernHints then
        frame.modernHints, frame.modernLines = {}, {}
        for _, key in ipairs({ "hide" }) do
            local fs = ns.Dim(frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
            fs:SetJustifyH("LEFT"); fs:SetWidth(CARD_W - 24); frame.modernHints[key] = fs
        end
        for i = 1, #CARDS do frame.modernLines[i] = frame:CreateTexture(nil, "ARTWORK") end
    end
    frame.farolModern = on
    frame.farolRoundPanels = nil -- a moldura (Kit.Popup) tem as peças arredondadas dela
    frame:SetSize(on and NEW_W or OLD_W, on and NEW_H or OLD_H)
    Kit.Popup(frame, on, NEW_W, NEW_H)
    Kit.SkinTree(frame, on, nil, 1)
    frame.title:ClearAllPoints()
    if on then frame.title:SetPoint("TOPLEFT", 38, -9) else frame.title:SetPoint("TOP", 0, -18) end
    frame.farolClose:ClearAllPoints(); frame.farolClose:SetPoint("TOPRIGHT", on and 0 or -6, on and 0 or -6)
    for i, key in ipairs(STEPPERS) do
        local row = frame[key]
        local y = on and (-44 - 34 - (i - 1) * 28) or OLD_STEP[key]
        At(row.label, 24, y)
        At(row.down, on and 196 or 130, y + 4)
        if on then row.label:SetTextColor(0.92, 0.9, 0.84) else row.label:SetTextColor(1, 0.82, 0) end
    end
    if on then
        frame.farolRoundPanels = true
        for i, card in ipairs(CARDS) do
            local panel = Kit.Panel(frame, card[1], card[2], card[3], CARD_W, card[4])
            panel.title:SetFontObject("GameFontNormal"); panel.title:SetText(T("app_c_" .. card[1])); panel.sub:SetText("")
            local line, N = frame.modernLines[i], Kit.NEW.line
            At(line, card[2] + 1, card[3] - 27); line:SetSize(CARD_W - 2, 1); Kit.Fill(line, N[1], N[2], N[3], 1); line:Show()
            for n, key in ipairs(card[5]) do
                local check = frame.checks[key]
                At(check, card[2] + CARD_W - 40, card[3] + card[6] - (n - 1) * 26)
                check.label:ClearAllPoints(); check.label:SetPoint("LEFT", check, "LEFT", -(CARD_W - 52), 0)
            end
            local hint = frame.modernHints[card[1]]
            if hint then hint:SetText(T("app_m_" .. card[1] .. "_hint")); hint:Show() end
        end
        At(frame.modernHints.hide, 336, -206 - 92)
        frame.layoutLabel:Hide()
        At(frame.oneLine, 336, -44 - 34)
        At(frame.layoutHint, 336, -44 - 62); frame.layoutHint:SetWidth(CARD_W - 24)
    else
        for _, line in ipairs(frame.modernLines or {}) do line:Hide() end
        for _, hint in pairs(frame.modernHints or {}) do hint:Hide() end
        frame.layoutLabel:Show()
        At(frame.oneLine, 130, -170)
        At(frame.layoutHint, 24, -198); frame.layoutHint:SetWidth(420)
        for i, key in ipairs(CHECK_ORDER) do
            local check = frame.checks[key]
            At(check, 20, -218 - (i - 1) * 26)
            check.label:ClearAllPoints(); check.label:SetPoint("LEFT", check, "RIGHT", 4, 0)
        end
    end
    frame.reset:ClearAllPoints(); frame.reset:SetPoint("BOTTOMRIGHT", on and -12 or -24, on and 12 or 18)
end

RefreshWindow = function()
    if not window or not window:IsShown() then return end
    local db = DB()
    window.title:SetText(T("app_title") .. (ns.BarSuffix and ns.BarSuffix() or ""))
    window.scale.label:SetText(T("app_scale"))
    window.scale.value:SetText(Percent(db.scale) .. "%")
    window.bg.label:SetText(T("app_bg"))
    window.bg.value:SetText(Percent(db.bgAlpha) .. "%")
    window.font.label:SetText(T("app_font"))
    window.font.value:SetText(tostring(db.fontSize))
    window.icon.label:SetText(T("app_icon"))
    window.icon.value:SetText(tostring(db.iconSize))
    for key, check in pairs(window.checks) do
        check.label:SetText(T(TOGGLES[key]))
        check:SetChecked(db[key])
    end
    window.reset:SetText(T("app_reset"))
    window.layoutLabel:SetText(T("app_layout"))
    window.oneLine:SetText(T("app_oneline"))
    window.oneColumn:SetText(T("app_onecolumn"))
    window.layoutHint:SetText(T("app_layout_hint"))
    local on = ns.Hub and ns.Hub.New and ns.Hub.New() or false
    Modern(window, on)
    if on then
        for _, key in ipairs(STEPPERS) do window[key].label:SetText(T("app_m_" .. key)) end
        for key, check in pairs(window.checks) do check.label:SetText(T("app_m_" .. key)) end
        window.layoutHint:SetText(T("app_m_layout_hint"))
        ns.Hub.Kit.Skin(window.oneLine, db.barWidth == 0 and "primary" or "normal")
        ns.Hub.Kit.Skin(window.oneColumn, db.barWidth == 1 and "primary" or "normal")
    end
    if db.barWidth == 0 then window.oneLine:LockHighlight() else window.oneLine:UnlockHighlight() end
    if db.barWidth == 1 then window.oneColumn:LockHighlight() else window.oneColumn:UnlockHighlight() end
end

function Appearance.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Appearance.Refresh()
    RefreshWindow()
end

---------------------------------------------------------------------------
-- Comandos: /farol aparencia ...
---------------------------------------------------------------------------

local WORDS = {
    escala = "scale", scale = "scale",
    fundo = "bg", bg = "bg", background = "bg",
    texto = "font", fonte = "font", font = "font", text = "font",
    icone = "iconsize", icon = "iconsize", tamicone = "iconsize", iconsize = "iconsize",
    linha = "row", row = "row", horizontal = "row",
    coluna = "column", column = "column", vertical = "column",
    largura = "width", width = "width",
    borda = "border", border = "border",
    combate = "hideCombat", combat = "hideCombat",
    instancia = "hideInstance", instance = "hideInstance", masmorra = "hideInstance",
    icones = "icons", icons = "icons",
    botao = "warnButton", button = "warnButton",
    botaosaques = "lootButton", lootbutton = "lootButton",
    botaonotas = "notesButton", notesbutton = "notesButton", botaoanotacoes = "notesButton",
    tooltip = "tooltipFull", dica = "tooltipFull",
    padrao = "reset", default = "reset", reset = "reset",
}

function Appearance.HandleCommand(rest)
    local word, value = string.match(rest or "", "^%s*(%a*)%s*(%d*)")
    word = string.lower(word or "")
    local action = WORDS[word]
    if word == "" then
        Appearance.ToggleWindow()
    elseif action == "scale" then
        SetScalePercent(value)
    elseif action == "bg" then
        SetBgPercent(value)
    elseif action == "font" then
        SetFontSize(value)
    elseif action == "iconsize" or (action == "icons" and value ~= "") then
        SetIconSize(value) -- "icones 20" = tamanho; "icones" sozinho = liga/desliga
    elseif action == "row" then
        SetLayout(0, "app_set_row")
    elseif action == "column" then
        SetLayout(1, "app_set_col")
    elseif action == "width" then
        SetWidth(value)
    elseif action == "reset" then
        RestoreDefaults()
    elseif action then
        SetToggle(action, not DB()[action]) -- liga/desliga
    else
        Print(T("app_usage"))
    end
end
