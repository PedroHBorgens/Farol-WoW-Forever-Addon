-- Arquivos .toc: versão consistente, Interface do WoW Forever e arquivos listados existentes.
-- .toc files: consistent version, WoW Forever Interface number and listed files present.

local TOCS = { "Farol.toc", "Farol_Mainline.toc", "Farol_Camelot.toc", "Farol_Vanilla.toc" }

local function read(path)
    local file = io.open(path, "r")
    if not file then return nil end
    local content = file:read("*a")
    file:close()
    return content
end

local function field(content, name)
    return string.match(content, "\n## " .. name .. ": ([^\r\n]+)") or
           string.match(content, "^## " .. name .. ": ([^\r\n]+)")
end

return {
    { "all .toc files exist and share the same version and metadata", function(T)
        local version, title
        for _, toc in ipairs(TOCS) do
            local content = read("Farol/" .. toc)
            T.ok(content, toc .. " missing")
            local v = field(content, "Version")
            T.ok(v and string.match(v, "^%d+%.%d+%.%d+$"), toc .. " has an invalid version: " .. tostring(v))
            version = version or v
            T.eq(v, version, toc .. " version")
            title = title or field(content, "Title")
            T.eq(field(content, "Title"), "Farol", toc .. " title")
            T.eq(field(content, "SavedVariables"), "FarolDB", toc .. " SavedVariables")
            T.eq(field(content, "SavedVariablesPerCharacter"), "FarolCharDB", toc .. " per-character SavedVariables")
        end
    end },

    { "WoW Forever clients get Interface 16001", function(T)
        -- O WoW Forever lê o _Mainline.toc (ver README); o _Camelot é reserva.
        for _, toc in ipairs({ "Farol_Mainline.toc", "Farol_Camelot.toc", "Farol.toc" }) do
            T.has(field(read("Farol/" .. toc), "Interface"), "16001", toc)
        end
    end },

    { "every file listed in the .toc exists, and the icon is present", function(T)
        for _, toc in ipairs(TOCS) do
            local content = read("Farol/" .. toc)
            for line in string.gmatch(content, "[^\r\n]+") do
                if not string.match(line, "^#") and string.match(line, "%S") then
                    T.ok(read("Farol/" .. line), toc .. " lists a missing file: " .. line)
                end
            end
            T.eq(field(content, "IconTexture"), "Interface\\AddOns\\Farol\\Media\\Farol", toc .. " icon")
        end
        T.ok(read("Farol/Media/Farol.tga"), "icon file missing")
    end },

    { "3.46/3.53 own art (switch, rounded frames, line icons): uncompressed 32-bit TGA files with power-of-two sizes", function(T)
        for _, name in ipairs({ "ToggleTrack", "ToggleKnob", "Round", "RoundEdge", "Shadow", "Icons" }) do
            local file = io.open("Farol/Media/" .. name .. ".tga", "rb")
            T.ok(file, name .. " missing")
            if file then
                local data = file:read("*a"); file:close()
                local b = function(i) return string.byte(data, i) end
                T.eq(b(3), 2, name .. " uncompressed true color"); T.eq(b(17), 32, name .. " 32 bits")
                local w, h = b(13) + b(14) * 256, b(15) + b(16) * 256
                local pow = { [8] = true, [16] = true, [32] = true, [64] = true, [128] = true, [256] = true }
                T.ok(pow[w] and pow[h], name .. " size")
                T.ok(#data >= 18 + w * h * 4, name .. " pixel data")
            end
        end
    end },

    { "addon code never uses automation, messaging or dynamic code APIs", function(T)
        -- Regra nº 1 do projeto: só ler e mostrar. Comentários são ignorados.
        local forbidden = {
            "SendAddonMessage", "SendChatMessage", "C_ChatInfo", "loadstring", "RunScript",
            "CastSpell", "UseAction", "RunMacro", "TargetUnit", "MoveForward", "JumpOrAscend",
            "SecureActionButton", "hooksecurefunc", "setfenv", "getfenv", "C_Timer", "DoEmote",
            "AcceptTrade", "PickupItem", "UseContainerItem", "BuyMerchant", "SellItem", "InviteUnit",
            "LootSlot", "ConfirmLootSlot", "RollOnLoot", "SetCVar", "RepairAllItems",
            "PickupSpell", "PickupAction", "PlaceAction", "SetBinding",
            -- itens e comerciante: vender, mover, destruir, equipar (o lixo é só mostrado, nunca vendido)
            "PickupContainerItem", "SplitContainerItem", "SellCursorItem", "DeleteCursorItem", "SellAllJunkItems",
            "PickupMerchantItem", "EquipItemByName", "UseItemByName", "AutoEquipCursorItem",
            -- profissões: nunca abandonar, treinar ou fabricar
            "AbandonSkill", "BuyTrainerService", "DoTradeSkill", "CastTradeSkill", "ExpandSkillHeader",
            -- missões: nunca aceitar, entregar, abandonar, compartilhar, acompanhar ou abrir categorias do diário
            "AcceptQuest", "CompleteQuest", "GetQuestReward", "AbandonQuest", "SetAbandonQuest", "QuestLogPushQuest",
            "AddQuestWatch", "RemoveQuestWatch", "ExpandQuestHeader", "CollapseQuestHeader", "SelectQuestLogEntry",
            "C_QuestLog.AbandonQuest", "C_QuestLog.SetAbandonQuest", "C_QuestLog.AddQuestWatch",
            -- janelas de chat (3.20): só escrever na aba que o jogador já tem; nunca criar, renomear ou configurar abas
            "FCF_OpenNewWindow", "FCF_SetWindowName", "FCF_Close", "FCF_DockFrame", "SetChatWindowName",
            "ChatFrame_AddMessageGroup", "ChatFrame_RemoveMessageGroup", "ChatFrame_AddChannel", "JoinChannelByName",
            "SetChatWindowShown", "AddChatWindowMessages", "RemoveChatWindowMessages",
            -- reputações (3.41): nunca abrir/fechar grupos, marcar a facção acompanhada, inativa ou em guerra
            "ExpandFactionHeader", "CollapseFactionHeader", "ExpandAllFactionHeaders", "CollapseAllFactionHeaders",
            "SetWatchedFactionIndex", "SetWatchedFactionByID", "SetFactionActive", "SetFactionInactive", "FactionToggleAtWar",
            "ToggleFactionAtWar", "SetSelectedFaction",
            -- correio (3.42): só ler a caixa que o jogador abriu; nunca pegar, devolver, apagar, enviar nem pedir cartas
            "TakeInboxItem", "TakeInboxMoney", "TakeInboxTextItem", "AutoLootMailItem", "ReturnInboxItem",
            "DeleteInboxItem", "SendMail", "SetSendMailMoney", "SetSendMailCOD", "ClickSendMailItemButton",
            "CheckInbox", "InboxItemCanDelete", "C_Mail",
            -- receitas (3.43): só ler a profissão que o jogador abriu; nunca fabricar, abrir/fechar a janela nem mudar filtros
            "CraftRecipe", "CraftSalvage", "CraftEnchant", "RecraftRecipe", "DoTradeSkill", "CloseTradeSkill",
            "OpenTradeSkill", "SetRecipeFavorite", "SetShowLearned", "SetShowUnlearned", "SetOnlyShowMakeable",
            "SetRecipeItemNameFilter", "SetTradeSkillItemNameFilter", "ExpandTradeSkillSubClass", "CollapseTradeSkillSubClass",
            -- Pedra de Regresso: nunca usar itens nem vincular em outro lugar
            "UseInventoryItem", "ConfirmBinder", "C_PlayerInteractionManager", "UseToy", "C_Container.UseContainerItem",
            -- combate (3.35): só ler o medidor; nunca apagar as lutas do jogo nem mexer no registro de combate dele
            "ResetAllCombatSessions", "COMBAT_LOG_EVENT", "CombatLogGetCurrentEventInfo", "ClearEntries", "SetMessageLimit",
            "SetEntryRetentionTime", "SetFilteredEventsEnabled", "ApplyFilterSettings", "RefilterEntries",
        }
        for _, file in ipairs({ "Core.lua", "Alarm.lua", "Loot.lua", "Warnings.lua", "Appearance.lua", "Order.lua", "MyBar.lua", "MyWarnings.lua", "BarClick.lua", "MySettings.lua", "Tasks.lua", "Notes.lua", "Goals.lua", "Farm.lua", "Keep.lua", "Quests.lua", "Hearth.lua", "Runs.lua", "Combat.lua", "Completed.lua", "Sources.lua", "Timeline.lua", "Where.lua", "Reputation.lua", "Mail.lua", "Recipes.lua", "Shop.lua", "Who.lua", "Records.lua", "Checklist.lua", "Trades.lua", "Spend.lua", "Perf.lua", "Share.lua", "Sheet.lua", "ItemSheet.lua", "Search.lua", "Help.lua", "Diag.lua", "News.lua", "Hub.lua", "Start.lua", "MinimapButton.lua" }) do
            local code = read("Farol/" .. file)
            code = string.gsub(code, "%-%-%[%[.-%]%]", "") -- comentários de bloco
            code = string.gsub(code, "%-%-[^\n]*", "")     -- comentários de linha
            for _, name in ipairs(forbidden) do
                T.hasnt(code, name, file .. " uses a forbidden API")
            end
        end
    end },

    { "command alias tables have no duplicate names (a repeated name silently overrides the first)", function(T)
        local tables = { { "Core.lua", "local ITEM_ALIASES = {" }, { "Warnings.lua", "local KEYS = {" },
                         { "Appearance.lua", "local WORDS = {" }, { "Tasks.lua", "local WORDS = {" }, { "Notes.lua", "local WORDS = {" }, { "Keep.lua", "local WORDS = {" }, { "Goals.lua", "local WORDS = {" }, { "Runs.lua", "local WORDS = {" }, { "MinimapButton.lua", "local WORDS = {" } }
        for _, entry in ipairs(tables) do
            local code = read("Farol/" .. entry[1])
            local start = string.find(code, entry[2], 1, true)
            T.ok(start, entry[1] .. ": table " .. entry[2] .. " found")
            local body = string.match(code, "%b{}", start)
            body = string.gsub(body, "%-%-[^\n]*", "")
            local seen = {}
            for name in string.gmatch(body, "[%[\"]*([%w_]+)[\"%]]*%s*=%s*\"") do
                T.ok(not seen[name], entry[1] .. ": alias '" .. name .. "' appears twice")
                seen[name] = true
            end
        end
    end },

    { "no Blizzard names (characters, places, items) in what players see: add-on, docs, images and videos", function(T)
        -- Regra 7: nada da Blizzard como se fosse do addon. As ilustrações usam nomes genéricos.
        local NAMES = { "Thunderfury", "Molten Core", "Orgrimmar", "Stormwind", "Ironforge", "Undercity", "Darnassus",
                        "Thunder Bluff", "Jaina", "Arthas", "Thrall", "Sylvanas", "Ragnaros", "Onyxia", "Naxxramas",
                        "Deadmines", "Blackrock", "Zul'Gurub", "Peacebloom", "Elwynn", "Durotar", "Westfall" }
        local files = { "README.md", "README.pt-BR.md", "assets/curseforge-description.md", "assets/curseforge/make_pages.py",
                        "assets/video/youtube.py",
                        "assets/video/youtube.js", "assets/video/youtube_script.txt", "assets/video/modern.py",
                        "assets/video/modern_script.txt", "assets/video/news.py", "assets/video/news_script.txt",
                        "assets/curseforge/make_newlook.py",
                        "assets/curseforge/make_newlook_screens.py" }
        for _, file in ipairs({ "Core.lua", "Alarm.lua", "Loot.lua", "Warnings.lua", "Appearance.lua", "Order.lua", "MyBar.lua", "MyWarnings.lua", "BarClick.lua", "MySettings.lua", "Tasks.lua", "Notes.lua",
                                "Goals.lua", "Farm.lua", "Keep.lua", "Quests.lua", "Hearth.lua", "Runs.lua", "Combat.lua", "Completed.lua", "Sources.lua", "Timeline.lua", "Where.lua", "Reputation.lua", "Mail.lua", "Recipes.lua", "Shop.lua", "Who.lua", "Records.lua", "Checklist.lua", "Trades.lua", "Spend.lua", "Perf.lua", "Share.lua", "Sheet.lua", "ItemSheet.lua", "Search.lua", "Help.lua", "Diag.lua", "News.lua", "Hub.lua", "Start.lua", "MinimapButton.lua" }) do
            files[#files + 1] = "Farol/" .. file
        end
        for _, path in ipairs(files) do
            local content = read(path)
            T.ok(content, "missing file: " .. path)
            local lower = string.lower(content or "")
            for _, name in ipairs(NAMES) do
                T.ok(not string.find(lower, string.lower(name), 1, true), path .. " uses a Blizzard name: " .. name)
            end
        end
    end },
    { "modern hub and news videos: every scene has narration in EN and PT, a minimum time, drawings and actions", function(T)
        -- modern.py (3.59) e news.py (3.65): cada cena de SCENES precisa estar em NARRATION_PT (legenda em português),
        -- MIN_DUR, LAYERS e ACTS; uma cena esquecida em uma das tabelas só daria erro na hora de gravar o vídeo.
        for _, name in ipairs({ "modern", "news" }) do
            local src = read("assets/video/" .. name .. ".py")
            T.ok(src, "missing assets/video/" .. name .. ".py")
            src = src or ""
            local keys = {}
            local scenes = string.match(src, "SCENES = %[(.-)\n%]") or ""
            for key in string.gmatch(scenes, "\n    %(\"(%l+)\",") do keys[#keys + 1] = key end
            T.ok(#keys >= 6, name .. ".py: found only " .. #keys .. " scenes")
            for _, tbl in ipairs({ "NARRATION_PT", "MIN_DUR", "LAYERS", "ACTS" }) do
                local body = string.match(src, "\n" .. tbl .. " = {(.-)\n}") or string.match(src, "\n" .. tbl .. " = {(.-)}") or ""
                for _, key in ipairs(keys) do
                    T.ok(string.find(body, "\"" .. key .. "\"", 1, true), name .. ".py: scene '" .. key .. "' missing in " .. tbl)
                end
            end
            local script = read("assets/video/" .. name .. "_script.txt") or ""
            local paragraphs = 0
            for _ in string.gmatch(script .. "\n\n", "(.-)\n\n") do paragraphs = paragraphs + 1 end
            T.ok(paragraphs == #keys, name .. "_script.txt: " .. paragraphs .. " paragraphs for " .. #keys .. " scenes (run " .. name .. ".py)")
        end
    end },
    { "3.35: no file overwrites another file's interface text (same key in two STRINGS tables)", function(T)
        -- O registro de combate usou "cb_on"/"cb_off", que já eram das cores para daltonismo: o texto de um sumiu
        -- em silêncio. Chave de texto (com "_", 8 espaços de recuo) só pode estar num arquivo.
        local owner, dup = {}, {}
        for _, file in ipairs({ "Core.lua", "Alarm.lua", "Loot.lua", "Warnings.lua", "Appearance.lua", "Order.lua", "MyBar.lua", "MyWarnings.lua", "BarClick.lua", "MySettings.lua", "Tasks.lua",
                "Notes.lua", "Goals.lua", "Farm.lua", "Keep.lua", "Quests.lua", "Hearth.lua", "Runs.lua", "Combat.lua",
                "Completed.lua", "Sources.lua", "Timeline.lua", "Where.lua", "Reputation.lua", "Mail.lua", "Recipes.lua", "Shop.lua", "Who.lua", "Records.lua", "Checklist.lua", "Trades.lua", "Spend.lua", "Perf.lua", "Share.lua", "Sheet.lua", "ItemSheet.lua", "Search.lua", "Help.lua", "Diag.lua", "News.lua", "Hub.lua", "Start.lua", "MinimapButton.lua" }) do
            local code = read("Farol/" .. file)
            T.ok(code, file)
            for line in string.gmatch(code or "", "[^\n]+") do
                for key in string.gmatch(" " .. (string.match(line, "^        (%l.*)") or ""), "[%s,]([%l][%w]*_[%w_]*)%s*=%s*\"") do
                    if owner[key] and owner[key] ~= file then dup[#dup + 1] = key .. " (" .. owner[key] .. ", " .. file .. ")" end
                    owner[key] = owner[key] or file
                end
            end
        end
        T.eq(#dup, 0, "repeated text keys: " .. table.concat(dup, "; "))
    end },
}
