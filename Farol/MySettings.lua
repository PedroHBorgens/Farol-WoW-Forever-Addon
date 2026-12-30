--[[
  Farol — aba Geral mais simples (3.77), só dentro da Central

  Cinco assuntos à esquerda e só as opções do assunto escolhido à direita, cada uma com uma frase do que faz. Os
  controles são os de sempre (criados no Core, com as mesmas funções): aqui só mudam de lugar. O assunto aberto fica
  só na sessão; nada novo é salvo. O menu das janelas soltas e o painel do jogo não mudam.
]]

local _, ns = ...
local T = ns.T

local MySet = { group = 1 }
ns.MySet = MySet

local STRINGS = {
    pt = {
        ms_title = "O que você quer mudar?",
        ms_look = "Aparência", ms_lang = "Idioma e chat", ms_bar = "Barra e botões", ms_hub = "Central",
        ms_data = "Perfis e dados",
        news_mysettings = "Configurações mais simples na Central: a aba Geral por assunto, cada opção com a sua explicação; as ferramentas ficam só na lateral",
    },
    en = {
        ms_title = "What do you want to change?",
        ms_look = "Appearance", ms_lang = "Language and chat", ms_bar = "Bar and buttons", ms_hub = "Hub",
        ms_data = "Profiles and data",
        news_mysettings = "simpler Settings in the hub: the General tab by subject, each option with its explanation; the tools are only in the side bar",
    },
}
for lang, strings in pairs(STRINGS) do
    for key, value in pairs(strings) do ns.STRINGS[lang][key] = value end
end

-- Assunto → linhas. Opção nova da aba Geral entra aqui (e ganha gen_desc_<linha> em PT/EN).
MySet.GROUPS = {
    { "ms_look", { "appearanceAll", "colorblind" } },
    { "ms_lang", { "lang", "chat", "summary", "summaryNow", "sources" } },
    { "ms_bar", { "barClick", "serverTime", "goldTotal", "minimap", "minimapLock" } },
    { "ms_hub", { "hub", "hubSearch", "hubAllNav", "keys" } },
    { "ms_data", { "profile", "copy", "share", "reset", "sessionReset", "forget" } },
}

function MySet.GroupOf(row)
    for g, group in ipairs(MySet.GROUPS) do
        for _, key in ipairs(group[2]) do if key == row then return g end end
    end
end

function MySet.SetGroup(g)
    if not MySet.GROUPS[g] then return end
    MySet.group = g
    ns.RefreshOptions()
end

-- A Busca abre no assunto da opção.
function MySet.Focus(row) MySet.SetGroup(MySet.GroupOf(row) or 1) end

local ROW = 60
local function Show(region, on) if on then region:Show() else region:Hide() end end

-- Os controles de uma linha, da esquerda para a direita (o 1º fica na margem).
local function Controls(set, key)
    if key == "lang" then return { set.langs.auto, set.langs.pt, set.langs.en } end
    if key == "chat" then return { set.chatLabel, set.chat } end
    if key == "profile" then return { set.pflAccount, set.pflChar } end
    return { set[key] }
end

local function Describe(set, key)
    if key == "lang" then return set.langNote end
    if key == "profile" then return set.profileNote end
    return T("gen_desc_" .. key)
end

local function Build(set, page, Fill)
    set.msGroups, set.msRows = {}, {}
    for g in ipairs(MySet.GROUPS) do
        local b = CreateFrame("Button", "FarolMySetGroup" .. g, page, "UIPanelButtonTemplate")
        b:SetSize(190, 24); b:SetScript("OnClick", function() MySet.SetGroup(g) end)
        set.msGroups[g] = b
        for _, key in ipairs(MySet.GROUPS[g][2]) do
            local row = { bg = page:CreateTexture(nil, "ARTWORK") }
            -- "Esquecer personagens" é a única linha que apaga: fundo avermelhado
            if key == "forget" then Fill(row.bg, 1, 0.3, 0.3, 0.12) else Fill(row.bg, 1, 1, 1, 0.04) end
            row.desc = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
            row.desc:SetJustifyH("LEFT"); row.desc:SetJustifyV("TOP")
            set.msRows[key] = row
        end
    end
end

-- Chamado pelo Profiles.DetailGeneral (Core) com os textos e a pele dos controles já prontos.
function MySet.Layout(set, page, W, footY, Card, Put, Fill)
    if not set.msRows then Build(set, page, Fill) end
    local skin = ns.Hub.Kit.Skin
    Card(page, "gset", 8, -2, W - 16, -(footY - 56) - 2, T("ms_title"))
    for g, group in ipairs(MySet.GROUPS) do
        local open, b = g == MySet.group, set.msGroups[g]
        b:SetText(T(group[1])); Put(b, 20, -34 - (g - 1) * 30); skin(b, open and "primary" or "normal")
        for i, key in ipairs(group[2]) do
            local row, y = set.msRows[key], -32 - (i - 1) * (ROW + 4)
            Put(row.bg, 224, y); row.bg:SetSize(W - 244, ROW)
            Put(row.desc, 238, y - 31); row.desc:SetWidth(W - 272); row.desc:SetText(Describe(set, key))
            Show(row.bg, open); Show(row.desc, open)
            local before
            for _, control in ipairs(Controls(set, key)) do
                control:ClearAllPoints()
                if before then control:SetPoint("LEFT", before, "RIGHT", 8, 0)
                elseif control == set.chatLabel or control == set.keys then control:SetPoint("TOPLEFT", 238, y - 9)
                else control:SetPoint("TOPLEFT", control.label and 234 or 238, y - 4) end
                Show(control, open)
                before = control
            end
        end
    end
end
