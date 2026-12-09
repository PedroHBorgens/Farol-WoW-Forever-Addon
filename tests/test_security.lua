-- Verificação de segurança do repositório (tests/security.lua, desde depois da 3.60.0): o repositório tem de passar, e cada detector
-- tem de pegar um exemplo falso. Os exemplos são montados aqui por partes, para o próprio arquivo não conter um
-- segredo, e-mail ou caminho pessoal "de verdade".
-- Repository security check: the repository must pass and every detector must catch a fake sample.

local S = require("security")

local function kinds(text)
    local list = {}
    for _, hit in ipairs(S.ScanText(text)) do list[#list + 1] = hit[2] end
    return table.concat(list, ",")
end

local function j(...) return table.concat({ ... }) end

local WORKFLOW_OK = j("name: Tests\n", "permissions:\n  contents: read\n", "jobs:\n  test:\n    steps:\n",
    "      - uses: actions/checkout@", string.rep("a1", 20), " # v7\n",
    "        with:\n          persist-credentials: false\n")

return {
    { "CI security: the repository passes (secrets, personal data, workflow, package)", function(T)
        -- Sem git/io.popen (ex.: lupa) não dá para listar os arquivos; o passo "Security check" do workflow roda
        -- tests/security.lua direto e esse falha de verdade.
        if not S.TrackedFiles() then return end
        local problems, scanned = S.Check()
        T.eq(table.concat(problems, "\n"), "", "security problems")
        T.ok(scanned > 50, "scanned the text files")
    end },

    { "CI security: every secret detector catches a fake sample, normal text passes", function(T)
        T.has(kinds(j("-----BEGIN RSA ", "PRIVATE KEY-----")), "private key")
        T.has(kinds(j("token = gh", "p_", string.rep("Ab1", 12))), "GitHub token")
        T.has(kinds(j("github", "_pat_", string.rep("Ab_1", 10))), "GitHub token")
        T.has(kinds(j("AK", "IA", string.rep("AB12", 4))), "AWS key")
        T.has(kinds(j("xo", "xb-", "12345678abc")), "Slack token")
        T.has(kinds(j("AI", "za", string.rep("x", 35))), "Google key")
        T.has(kinds(j("sk", "-ant-", string.rep("a", 24))), "Anthropic key")
        T.has(kinds(j("sk", "-", string.rep("Ab", 16))), "OpenAI key")
        -- texto normal do addon e do guia não pode dar falso alarme
        T.eq(kinds("local ok, err = pcall(GetItemInfo, id) -- sk-ip ghost task"), "")
        T.eq(kinds("## Version: 3.60.1\nInterface 16001, 1.60.1"), "")
        T.eq(kinds("assets/media/icon-2x.png e Farol/Media/Farol.tga"), "")
    end },

    { "CI security: e-mails and personal folders are caught", function(T)
        T.has(kinds(j("contato: alguem", "@", "exemplo.com")), "e-mail")
        T.has(kinds(j("cd /ho", "me/fulano/WoW")), "personal folder")
        T.has(kinds(j("/Us", "ers/fulano/Games")), "personal folder")
        T.has(kinds(j("C:", "\\", "Users", "\\", "fulano\\Games")), "personal folder")
        T.eq(kinds("World of Warcraft/_forever_/Interface/AddOns/"), "", "the add-on folder is not personal")
        -- a linha é informada, o texto encontrado não
        local hits = S.ScanText(j("a\nb\nemail: x", "@", "y.org\n"))
        T.eq(#hits, 1)
        T.eq(hits[1][1], 3)
    end },

    { "CI security: the workflow rules (SHA, read-only, no secrets, no pull_request_target)", function(T)
        T.eq(table.concat(S.CheckWorkflow(WORKFLOW_OK, "w"), "\n"), "", "a safe workflow passes")
        local function has(text, frag) T.has(table.concat(S.CheckWorkflow(text, "w"), "\n"), frag) end
        has(WORKFLOW_OK:gsub("@" .. string.rep("a1", 20), "@v7"), "not pinned")
        has(WORKFLOW_OK:gsub("@" .. string.rep("a1", 20), "@" .. string.rep("a1", 4)), "not pinned")
        has(WORKFLOW_OK:gsub("contents: read", "contents: write"), "write permission")
        has(WORKFLOW_OK:gsub("permissions:\n  contents: read\n", ""), "contents: read")
        has(WORKFLOW_OK .. "on:\n  pull_request_target:\n", "pull_request_target")
        has(WORKFLOW_OK .. j("      - run: echo ${{ ", "secrets", ".TOKEN }}\n"), "uses secrets")
        has(WORKFLOW_OK:gsub("persist%-credentials: false", "persist-credentials: true"), "persist-credentials")
        has(WORKFLOW_OK .. "permissions: write-all\n", "write permission")
        -- comentário com "write" não conta
        T.eq(table.concat(S.CheckWorkflow(WORKFLOW_OK .. "# nunca: write\n", "w"), "\n"), "")
    end },

    { "CI security: the package has only add-on files, one version and every .toc file exists", function(T)
        local toc = "## Interface: 16001\n## Version: 1.0.0\nCore.lua\nBindings.xml\n"
        local files = { "Farol/Core.lua", "Farol/Bindings.xml", "Farol/Media/Farol.tga" }
        for _, t in ipairs(S.TOCS) do files[#files + 1] = t end
        local tocs = {}
        for _, t in ipairs(S.TOCS) do tocs[t] = toc end
        local function read(path) return tocs[path] end
        local problems, version = S.CheckPackage(files, read)
        T.eq(table.concat(problems, "\n"), "")
        T.eq(version, "1.0.0")

        local more = { "Farol/notes.txt", "Farol/.env", "Farol/Media/.DS_Store", "Farol/run.sh" }
        for _, f in ipairs(files) do more[#more + 1] = f end
        local list = table.concat(S.CheckPackage(more, read), "\n")
        T.has(list, "notes.txt: not an add-on file")
        T.has(list, "run.sh: not an add-on file")
        T.has(list, "Farol/.env: hidden file")
        T.has(list, ".DS_Store: hidden file")

        tocs[S.TOCS[3]] = toc:gsub("1%.0%.0", "1.0.1")
        T.has(table.concat(S.CheckPackage(files, read), "\n"), "differs")
        tocs[S.TOCS[3]] = toc .. "Missing.lua\n"
        T.has(table.concat(S.CheckPackage(files, read), "\n"), "lists missing file Missing.lua")
        tocs[S.TOCS[4]] = nil
        T.has(table.concat(S.CheckPackage(files, read), "\n"), "missing")
    end },
}
