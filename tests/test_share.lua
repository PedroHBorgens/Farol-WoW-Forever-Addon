-- Copiar configurações (3.67): exportar as configurações num código e importar em outro lugar, com prévia e Desfazer.
-- O código leva só configurações; o leitor nunca executa nada e tudo passa pela validação de sempre.
-- Copy settings (3.67): export/import as a text code, preview first, Undo in the session.

local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end

-- Mesma soma do Share.lua (para montar códigos adulterados que passam na soma e testar o leitor).
local function Sum(body)
    local a, b = 1, 0
    for i = 1, #body do a = (a + string.byte(body, i)) % 65521; b = (b + a) % 65521 end
    return string.format("%04x%04x", b, a)
end
local function Code(body) return "FAROL1:" .. body .. "!" .. Sum(body) end

local function Type(H, text)
    local box = H.env.FarolShareBox
    box:SetText(text); box._scripts.OnTextChanged(box, true)
end

-- Personagem com configurações "dele": barra com 3 itens e escala 80%, avisos mudados, 2 alarmes, opções gerais.
local function Source(Mock)
    local H = Mock.new({ locale = "ptBR" })
    H:login({ items = { fps = true, gold = true, clock = true }, hub = false, scale = 0.8, x = 300, y = -500,
        serverTime = true, snoozeMinutes = 10, colorblind = true,
        warnings = { durab = false, ammo = true, ammoYellow = 300, ammoRed = 100, popupW = 900 },
        notes = { { t = "SegredoNota", x = "texto secreto", d = false, m = 1 } } })
    H:slash("alarme add 07:30 servidor Raide")
    H:slash("alarme add 21:15")
    return H
end

local function Target(Mock)
    local H = Mock.new({ locale = "ptBR" })
    H:login({ items = { fps = true }, hub = false, scale = 1.2, x = 123, y = -321 })
    return H
end

return {
    { "3.67 export: only settings in the code (no names, gold or notes), always the same code, within the limit", function(T, Mock)
        local H = Source(Mock)
        local code = H.ns.Share.ExportCode()
        T.ok(code and code:sub(1, 7) == "FAROL1:", "code with the prefix")
        T.ok(not code:find("|", 1, true), "no chat codes")
        T.eq(H.ns.Share.ExportCode(), code, "same settings, same code")
        local me = H.ns.CurrentCharacter()
        T.ok(not code:find(me, 1, true), "no character name")
        T.ok(not code:find("SegredoNota", 1, true) and not code:find("secreto", 1, true), "no notes")
        T.ok(not code:find("chars", 1, true) and not code:find("gold\"", 1, true), "no characters")
        T.ok(not code:find("s5:point", 1, true) and not code:find("popupW", 1, true), "no bar position nor popup width")
        T.ok(#code < 16000, "within the limit")
        T.eq(rawget(H.ns.GetDB(), "share"), nil, "nothing new saved")
        -- Tudo cheio: 3 barras com todos os itens e 10 alarmes ainda cabe.
        local db = H.ns.GetDB()
        for _, key in ipairs(H.ns.ITEM_ORDER) do db.items[key] = true end
        for i = 3, 10 do H:slash(string.format("alarme add %02d:00 Alarme com um nome bem comprido %d", i + 6, i)) end
        local full = H.ns.Share.ExportCode()
        T.ok(#full < 16000, "full settings fit: " .. #full)
        T.ok(H.ns.Share.Decode(full), "full code reads back")
    end },

    { "3.67 import: preview first, Apply changes the settings (position stays), Undo brings them back", function(T, Mock)
        local code = Source(Mock).ns.Share.ExportCode()
        local H = Target(Mock)
        local db = H.ns.GetDB()
        H:slash("importar")
        T.ok(H.env.FarolShare:IsShown(), "window open")
        T.ok(H:text(H.env.FarolShareApply) == "Aplicar" and not H.env.FarolShareApply:IsEnabled(), "Apply waits for a code")
        Type(H, "  " .. code .. "  ")
        T.eq(db.scale, 1.2, "nothing changes before Apply")
        local preview = {}
        for _, f in ipairs(H.env.FarolShare._fontStrings) do
            if f._text then preview[#preview + 1] = H.strip(f._text) end
        end
        local all = table.concat(preview, "\n")
        T.ok(all:find("Código válido", 1, true), "valid")
        T.ok(all:find("barra 1 com 3 itens", 1, true) and all:find("barra 2 escondida", 1, true), "bars described")
        T.ok(all:find("Alarmes: 2 (07:30, 21:15)", 1, true), "alarms described")
        T.ok(all:find("cores para daltonismo: sim", 1, true), "general described")
        T.ok(H.env.FarolShareApply:IsEnabled(), "Apply enabled")
        H:click(H.env.FarolShareApply)
        T.eq(db.scale, 0.8, "bar scale applied")
        T.eq(db.items.gold, true); T.eq(db.items.clock, true)
        T.eq(db.x, 123, "own position kept"); T.eq(db.y, -321)
        T.eq(db.warnings.durab, false); T.eq(db.warnings.ammo, true); T.eq(db.warnings.ammoYellow, 300)
        T.eq(db.warnings.popupW, 0, "own popup width kept")
        T.eq(#db.alarms, 2); T.eq(db.alarms[1].label, "Raide")
        T.eq(db.serverTime, true); T.eq(db.snoozeMinutes, 10); T.eq(db.colorblind, true)
        T.ok(chat(H):find("Configurações aplicadas: barras, avisos, alarmes, opções gerais", 1, true), chat(H))
        T.ok(H.env.FarolShareUndo:IsShown(), "Undo shown")
        H:click(H.env.FarolShareUndo)
        T.eq(db.scale, 1.2, "undo: scale back"); T.eq(db.items.gold, false); T.eq(db.x, 123)
        T.eq(db.warnings.durab, true); T.eq(#db.alarms, 0); T.eq(db.serverTime, false); T.eq(db.colorblind, false)
        T.ok(not H.env.FarolShareUndo:IsShown(), "nothing more to undo")
        T.ok(chat(H):find("Configurações de antes restauradas", 1, true))
    end },

    { "3.67 import: choosing the parts applies only those", function(T, Mock)
        local code = Source(Mock).ns.Share.ExportCode()
        local H = Target(Mock)
        local db = H.ns.GetDB()
        H:slash("importar")
        Type(H, code)
        H:check(H.env.FarolSharePart1, false) -- barras
        H:check(H.env.FarolSharePart4, false) -- opções gerais
        H:click(H.env.FarolShareApply)
        T.eq(db.scale, 1.2, "bars untouched"); T.eq(db.serverTime, false, "general untouched")
        T.eq(#db.alarms, 2, "alarms applied"); T.eq(db.warnings.ammo, true, "warnings applied")
        H:check(H.env.FarolSharePart2, false); H:check(H.env.FarolSharePart3, false)
        T.ok(not H.env.FarolShareApply:IsEnabled(), "no part chosen: Apply off")
    end },

    { "3.67 export window: the box is read only, the parts change the code", function(T, Mock)
        local H = Source(Mock)
        H:slash("exportar")
        local box = H.env.FarolShareBox
        local code = box:GetText()
        T.eq(code, H.ns.Share.ExportCode(), "box shows the code")
        box:SetFocus(); Type(H, "abc")
        T.eq(box:GetText(), code, "typing goes back to the code"); T.ok(box:HasFocus(), "focus kept")
        H:check(H.env.FarolSharePart1, false)
        local less = box:GetText()
        T.ok(#less < #code and not less:find("s4:bars", 1, true), "without the bars")
        local data = H.ns.Share.Decode(less)
        T.ok(data and data.bars == nil and data.alarms, "the code has only what was chosen")
        for i = 2, 4 do H:check(H.env["FarolSharePart" .. i], false) end
        T.eq(box:GetText(), "", "nothing chosen: no code")
        T.ok(H.strip(H.env.FarolShare.status._text):find("Escolha pelo menos", 1, true))
        H:slash("exportar"); T.ok(H.env.FarolShare:IsShown())
        T.ok(chat(H):find("Copiar configurações: janela aberta", 1, true))
    end },

    { "3.67 bad codes never break and never apply: cut, changed, newer, deep, huge, bad numbers", function(T, Mock)
        local H = Source(Mock)
        local S = H.ns.Share
        local good = S.ExportCode()
        local bad = {
            { "", "cp_invalid" }, { "olá", "cp_invalid" }, { "FAROL1:", "cp_invalid" },
            { good:sub(1, #good - 5), "cp_invalid" }, { good:sub(1, 200) .. "!" .. good:sub(-8), "cp_invalid" },
            { good:gsub("n0%.8;", "n0.9;", 1), "cp_invalid" }, -- muda um valor sem refazer a soma
            { "FAROL2:{}!00000000", "cp_newer" }, { "FAROL0:{}!00000000", "cp_invalid" },
            { Code(string.rep("{s1:a", 10) .. "t" .. string.rep("}", 10)), "cp_invalid" }, -- fundo demais
            { Code("{s4:bars{n1;{s5:scalen0/0;}}}"), "cp_invalid" },
            { Code("{s4:bars{n1;{s5:scalen1e999;}}}"), "cp_invalid" }, -- infinito
            { Code("{n0;t}"), "cp_invalid" }, { Code("{n1.5;t}"), "cp_invalid" }, { Code("{n101;t}"), "cp_invalid" },
            { Code("{s1:at s1:af}"), "cp_invalid" }, { Code("{s1:ats1:af}"), "cp_invalid" }, -- repetida
            { Code("{s999:a}"), "cp_invalid" }, { Code("{s3:a|bt}"), "cp_invalid" }, { Code("{s5:abc}"), "cp_invalid" },
            { Code("{tt}"), "cp_invalid" }, { Code("{s1:a{}"), "cp_invalid" }, { Code("{}x"), "cp_invalid" },
            { Code("{s3:zzzt}"), "cp_empty_code" }, { Code("t"), "cp_invalid" },
            { string.rep("A", 20000), "cp_too_long" },
        }
        local many = { "{" }
        for i = 1, 250 do many[#many + 1] = "s" .. #tostring(i) + 1 .. ":k" .. i .. "t" end
        many[#many + 1] = "}"
        bad[#bad + 1] = { Code(table.concat(many)), "cp_invalid" } -- chaves demais
        for i, case in ipairs(bad) do
            local ok, data, why = pcall(S.Decode, case[1])
            T.ok(ok, "never errors: case " .. i)
            T.ok(data == nil and why == case[2], "case " .. i .. ": " .. tostring(why))
        end
        -- Mexer em qualquer letra do código nunca dá erro (300 mutações).
        local seed = 7
        for _ = 1, 300 do
            seed = (seed * 1103515245 + 12345) % 2147483648
            local p = seed % #good + 1
            local c = string.char(33 + seed % 90)
            local mutated = good:sub(1, p - 1) .. c .. good:sub(p + 1)
            local ok = pcall(S.Decode, mutated)
            T.ok(ok, "mutation never errors")
            local body = mutated:match("^FAROL1:(.*)!%x+$")
            if body then T.ok(pcall(S.Decode, Code(body)), "mutation with a fixed sum never errors") end
        end
        -- O que passa pela soma e pelo leitor ainda é validado: valor ruim volta ao padrão, chave estranha some.
        local data = S.Decode(Code("{s4:bars{n1;{s5:scalen99;s5:items{s3:fpsts4:evilt}s1:xn9999;}}"
            .. "s7:general{s4:langs2:xxs13:snoozeMinutesn500;s6:hackert}s8:warnings{s6:popupWn1100;s5:durabs3:sim}}"))
        T.ok(data, "readable code")
        T.eq(data.bars[1].scale, 1, "scale out of range: default")
        T.eq(data.bars[1].items.evil, nil, "unknown item dropped")
        T.eq(data.bars[1].x, H.ns.GetDB().x, "position is always your own")
        T.eq(data.general.lang, "auto"); T.eq(data.general.snoozeMinutes, 5); T.eq(data.general.hacker, nil)
        T.eq(data.warnings.durab, true, "bad type: default"); T.eq(data.warnings.popupW, H.ns.GetDB().warnings.popupW, "popup width: your own")
        -- Código inválido na janela: mensagem, Aplicar desligado, nada muda.
        H:slash("importar")
        Type(H, good:sub(1, #good - 3))
        T.ok(H.strip(H.env.FarolShare.status._text):find("Código inválido", 1, true))
        T.ok(not H.env.FarolShareApply:IsEnabled())
        Type(H, "FAROL9:{}!00000000")
        T.ok(H.strip(H.env.FarolShare.status._text):find("versão mais nova", 1, true))
    end },

    { "3.67 button in Settings > General (separate windows and hub) and English texts", function(T, Mock)
        local H = Mock.new({ locale = "enUS" }):login({ items = { fps = true }, hub = false })
        H:slash("menu")
        local found
        for _, f in ipairs(H.frames) do if f._text == "Copy settings..." and f._kind == "Button" then found = f end end
        T.ok(found, "button in the menu")
        H:click(found); T.ok(H.env.FarolShare:IsShown(), "opens the window")
        T.eq(H:text(H.env.FarolShareExport), "Export")
        H:click(H.env.FarolShareImport); T.eq(H:text(H.env.FarolShareApply), "Apply")
        local C = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, hubNew = true, startPending = false })
        C:slash("central"); C.ns.Hub.Select("settings"); C.ns.OpenOptions("general")
        local hubButton
        for _, f in ipairs(C.frames) do
            if f._text == "Copiar configurações..." and f._kind == "Button" and f._shown ~= false then hubButton = f end
        end
        T.ok(hubButton, "button in the hub General tab")
    end },
}
