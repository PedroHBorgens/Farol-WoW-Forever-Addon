-- 3.53.1: digitar numa caixa de texto nunca pode tirar o foco dela. No jogo, esconder uma caixa (ou o quadro em que
-- ela está) tira o foco; a janela "Onde está o item" redesenhava a cada letra escondendo e mostrando a caixa de
-- busca, e o jogador tinha de clicar de novo nela a cada letra (o Receitas tinha o mesmo erro). Este teste digita em
-- todas as caixas que aparecem em cada janela, no estilo simples e dentro da Central (visual de sempre e novo).
-- Typing in a text box must never take the focus away from it.

local WINDOWS = { { "onde", "FarolWhere" }, { "receitas", "FarolRecipes" }, { "concluidas", "FarolCompleted" },
    { "notas", "FarolNotes" }, { "tarefa", "FarolTasks" }, { "guardar", "FarolKeep" }, { "meta", "FarolGoals" },
    { "alarme", "FarolAlarms" }, { "saque", "FarolLoot" }, { "reputacoes", "FarolRep" }, { "correio", "FarolMail" },
    { "linha", "FarolTimeline" }, { "combate", "FarolCombat" }, { "masmorra", "FarolRuns" }, { "menu", "FarolOptions" },
    { "exportar", "FarolShare" }, { "importar", "FarolShare" } }

local function Within(f, win)
    local p = f
    for _ = 1, 30 do
        if not p then return false end
        if p == win then return true end
        p = p._parent
    end
    return false
end
local function Visible(f)
    local p = f
    for _ = 1, 30 do
        if not p or type(p) ~= "table" then return true end
        if p._shown == false then return false end
        p = p._parent
    end
    return true
end

local function TypeIn(T, H, winName, label)
    local win = H.env[winName]
    local boxes = 0
    for _, f in ipairs(H.frames) do
        if f._kind == "EditBox" and Within(f, win) and Visible(f) then
            boxes = boxes + 1
            f:SetFocus()
            local text = ""
            for _, letter in ipairs({ "e", "r", "v", "a" }) do
                text = text .. letter
                f:SetText(text); if f._scripts.OnTextChanged then f._scripts.OnTextChanged(f, true) end
                H:update(0.3) -- buscas que esperam um pouco antes de procurar
                T.ok(f:HasFocus(), label .. ": " .. (f._name or "caixa sem nome") .. " perdeu o foco depois de '" .. text .. "'")
            end
            f:SetText(""); if f._scripts.OnTextChanged then f._scripts.OnTextChanged(f, true) end; H:update(0.3); f:ClearFocus()
        end
    end
    return boxes
end

local function Run(T, Mock, extra, label)
    local saved = { items = { fps = true }, hub = false, startPending = false, recipeLog = true, mailLog = true,
        repLog = true, timeline = true, combatLog = true, questRecord = true }
    for k, v in pairs(extra) do saved[k] = v end
    local H = Mock.new():login(saved)
    local total = 0
    for _, w in ipairs(WINDOWS) do
        H:slash(w[1])
        if H.env[w[2]] and H.env[w[2]]:IsShown() then total = total + TypeIn(T, H, w[2], label .. " " .. w[2]) end
        if H.env.FarolHub and H.env.FarolHub:IsShown() then H.env.FarolHub:Hide() end
        if H.env[w[2]] and H.env[w[2]]:IsShown() then H.env[w[2]]:Hide() end
    end
    if saved.hub then
        H:slash("central"); total = total + TypeIn(T, H, "FarolHub", label .. " busca da Central")
    end
    return total
end

return {
    { "3.53.1 typing in any search or text box keeps the focus (simple style)", function(T, Mock)
        T.ok(Run(T, Mock, {}, "simples") >= 12, "the boxes were found")
    end },
    { "3.53.1 typing keeps the focus inside the hub (usual and new look)", function(T, Mock)
        T.ok(Run(T, Mock, { hub = true }, "Central") >= 12)
        T.ok(Run(T, Mock, { hub = true, hubNew = true }, "Central nova") >= 12)
    end },
    { "3.53.1 the simulator takes the focus away when a box (or its window) is hidden, like the game", function(T, Mock)
        local H = Mock.new():login({ items = { fps = true } })
        local parent = H.env.CreateFrame("Frame", nil, H.env.UIParent)
        local box = H.env.CreateFrame("EditBox", nil, parent)
        box:SetFocus(); box:Hide(); box:Show(); T.ok(not box:HasFocus(), "hiding the box")
        box:SetFocus(); parent:Hide(); parent:Show(); T.ok(not box:HasFocus(), "hiding its window")
    end },
}
