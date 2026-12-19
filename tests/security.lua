--[[
  Verificação de segurança do repositório (depois da 3.60.0). Roda sozinha no GitHub Actions e também dentro da suíte de testes
  (tests/test_security.lua). Procura, em todos os arquivos versionados (git ls-files):
    1. segredos (chaves privadas, tokens do GitHub/AWS/Slack/Google/Anthropic/OpenAI);
    2. dados pessoais (e-mails e caminhos de pastas pessoais);
    3. o workflow do GitHub: ações fixadas pelo SHA, permissões só de leitura, sem pull_request_target, sem segredos,
       checkout sem guardar credenciais;
    4. o pacote: só arquivos de addon (.lua/.toc/.xml/.tga) na pasta Farol, nada oculto, a mesma versão nos 4 .toc e
       todo arquivo citado no .toc existe.
  Security check of the repository: secrets, personal data, the GitHub workflow and the package contents.

  Uso / usage (na raiz do repositório / from the repository root):
      lua5.1 tests/security.lua
  Sai com código 1 se achar algum problema. Nunca imprime o segredo encontrado, só o arquivo e a linha.
]]

local S = {}

-- Arquivos que não são texto (não dá para procurar texto neles).
local BINARY = { tga = true, png = true, jpg = true, jpeg = true, gif = true, mp4 = true, wav = true, mp3 = true,
    ogg = true, onnx = true, pyc = true, ttf = true, otf = true, zip = true, ico = true, webp = true }

-- Só isso pode ir no pacote do addon.
S.PACKAGE_EXT = { lua = true, toc = true, xml = true, tga = true }
S.TOCS = { "Farol/Farol.toc", "Farol/Farol_Mainline.toc", "Farol/Farol_Camelot.toc", "Farol/Farol_Vanilla.toc" }

local function rep(class, n) return string.rep(class, n) end

-- Segredos: nome + padrão do Lua (sem quantificador {n}: repetimos a classe).
S.SECRETS = {
    { "private key", "%-%-%-%-%-BEGIN [%u ]*PRIVATE KEY%-%-%-%-%-" },
    { "GitHub token", "gh[pousr]_" .. rep("[%w]", 36) },
    { "GitHub token", "github_pat_" .. rep("[%w_]", 40) },
    { "AWS key", "AKIA" .. rep("[%u%d]", 16) },
    { "Slack token", "xox[baprs]%-" .. rep("[%w]", 8) },
    { "Google key", "AIza" .. rep("[%w_%-]", 35) },
    { "Anthropic key", "sk%-ant%-" .. rep("[%w_%-]", 20) },
    { "OpenAI key", "sk%-" .. rep("[%w]", 32) },
}

-- Dados pessoais.
S.EMAIL = "[%w%._%+%-]+@[%w%-]+%.[%w%.%-]*%a%a"
S.EMAIL_OK = { ["pphhbbdev@gmail.com"] = true } -- só o e-mail público de doação (PayPal) do addon; nenhum outro e-mail é permitido nos arquivos (o crédito dos commits fica só no git)
S.PATHS = {
    { "personal folder", "/home/%a" },
    { "personal folder", "/Users/%a" },
    { "personal folder", "[A-Za-z]:\\+[Uu]sers\\+" },
}

local function ext(path) return (string.match(path, "%.([%w]+)$") or ""):lower() end

local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local data = f:read("*a")
    f:close()
    return data
end

-- Lista de arquivos versionados. Sem git (ou sem io.popen), devolve nil.
function S.TrackedFiles()
    if not io.popen then return nil end
    local ok, pipe = pcall(io.popen, "git ls-files")
    if not ok or not pipe then return nil end
    local list = {}
    for line in pipe:lines() do
        if line ~= "" then list[#list + 1] = line end
    end
    pipe:close()
    if #list == 0 then return nil end
    return list
end

-- Procura segredos, e-mails e pastas pessoais num texto. Devolve { {linha, tipo} }.
function S.ScanText(text)
    local found = {}
    local n = 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        for _, s in ipairs(S.SECRETS) do
            if string.find(line, s[2]) then found[#found + 1] = { n, s[1] } end
        end
        for mail in string.gmatch(line, S.EMAIL) do
            if not S.EMAIL_OK[mail:lower()] then found[#found + 1] = { n, "e-mail" } end
        end
        for _, p in ipairs(S.PATHS) do
            if string.find(line, p[2]) then found[#found + 1] = { n, p[1] } end
        end
    end
    return found
end

-- Confere um workflow do GitHub. Devolve a lista de problemas (texto).
function S.CheckWorkflow(text, name)
    local problems = {}
    local function bad(msg) problems[#problems + 1] = name .. ": " .. msg end
    local n = 0
    local checkouts, safeCheckouts = 0, 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        local code = line:gsub("^%s*#.*$", ""):gsub("%s+#.*$", "")
        local action = string.match(code, "uses:%s*(%S+)")
        if action then
            local sha = string.match(action, "@(%x+)$")
            if not sha or #sha ~= 40 then bad("line " .. n .. ": action not pinned by commit SHA") end
            if string.find(action, "actions/checkout", 1, true) then checkouts = checkouts + 1 end
        end
        if string.find(code, "persist%-credentials:%s*false") then safeCheckouts = safeCheckouts + 1 end
        if string.find(code, "pull_request_target", 1, true) then bad("line " .. n .. ": pull_request_target") end
        if string.find(code, "secrets%.") then bad("line " .. n .. ": uses secrets") end
        if string.find(code, ":%s*write") then bad("line " .. n .. ": write permission") end
        if string.find(code, "write%-all", 1, true) then bad("line " .. n .. ": write permission") end
    end
    if not string.find(text, "\npermissions:%s*\n%s+contents:%s*read") then
        bad("top-level permissions must be 'contents: read'")
    end
    if checkouts ~= safeCheckouts then bad("checkout must use persist-credentials: false") end
    return problems
end

-- Confere o pacote (pasta Farol). files = lista versionada; read(path) = conteúdo.
function S.CheckPackage(files, read)
    local problems = {}
    local inPackage = {}
    for _, path in ipairs(files) do
        if string.sub(path, 1, 6) == "Farol/" then
            inPackage[path] = true
            local base = string.match(path, "([^/]+)$") or path
            if string.sub(base, 1, 1) == "." or string.find(path, "/%.") then
                problems[#problems + 1] = path .. ": hidden file in the package"
            elseif not S.PACKAGE_EXT[ext(path)] then
                problems[#problems + 1] = path .. ": not an add-on file (.lua/.toc/.xml/.tga)"
            end
        end
    end
    local version
    for _, toc in ipairs(S.TOCS) do
        local text = read(toc)
        if not text then
            problems[#problems + 1] = toc .. ": missing"
        else
            local v = string.match(text, "\n## Version:%s*([^\r\n]+)")
            if not v then
                problems[#problems + 1] = toc .. ": no ## Version"
            elseif version and v ~= version then
                problems[#problems + 1] = toc .. ": version " .. v .. " differs from " .. version
            end
            version = version or v
            for line in (text .. "\n"):gmatch("([^\r\n]*)\r?\n") do
                if line ~= "" and not string.find(line, "^#") then
                    local file = "Farol/" .. line:gsub("\\", "/"):gsub("%s+$", "")
                    if not inPackage[file] then problems[#problems + 1] = toc .. ": lists missing file " .. line end
                end
            end
        end
    end
    return problems, version
end

-- Roda tudo. Devolve a lista de problemas e quantos arquivos foram lidos.
function S.Check()
    local files = S.TrackedFiles()
    if not files then return { "git ls-files is not available" }, 0 end
    local problems, scanned = {}, 0
    for _, path in ipairs(files) do
        if not BINARY[ext(path)] then
            local text = readFile(path)
            if text then
                scanned = scanned + 1
                for _, hit in ipairs(S.ScanText(text)) do
                    problems[#problems + 1] = string.format("%s:%d: %s", path, hit[1], hit[2])
                end
                if string.find(path, "^%.github/workflows/.+%.ya?ml$") then
                    for _, p in ipairs(S.CheckWorkflow(text, path)) do problems[#problems + 1] = p end
                end
            end
        end
    end
    local pkg = S.CheckPackage(files, readFile)
    for _, p in ipairs(pkg) do problems[#problems + 1] = p end
    return problems, scanned
end

-- Rodando direto (lua5.1 tests/security.lua): imprime e sai com 1 se houver problema.
if not (...) then
    local problems, scanned = S.Check()
    if #problems > 0 then
        print("Security check FAILED:")
        for _, p in ipairs(problems) do print("  - " .. p) end
        os.exit(1)
    end
    print(string.format("Security check passed (%d text files; secrets, personal data, workflow, package).", scanned))
end

return S
