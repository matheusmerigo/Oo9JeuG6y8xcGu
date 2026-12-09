-- [Services & Raw FS]
local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local clonefunction = (clonefunction or copyfunction or function(func)
    return func
end)

local HttpService: HttpService = cloneref(game:GetService("HttpService"))
local Players: Players = cloneref(game:GetService("Players"))
local unpackFn = table.unpack or unpack

local RawFS = {
    isfolder = type(isfolder) == "function" and clonefunction(isfolder) or nil,
    isfile = type(isfile) == "function" and clonefunction(isfile) or nil,
    listfiles = type(listfiles) == "function" and clonefunction(listfiles) or nil,
    readfile = type(readfile) == "function" and clonefunction(readfile) or nil,
    writefile = type(writefile) == "function" and clonefunction(writefile) or nil,
    delfile = type(delfile) == "function" and clonefunction(delfile) or nil,
    makefolder = type(makefolder) == "function" and clonefunction(makefolder) or nil,
}

-- [State]
local SaveManager = {} do
    SaveManager.Folder = "MidgardLibSettings"
    SaveManager.Ignore = {}
    SaveManager.Library = nil
    SaveManager.CurrentConfig = nil
    SaveManager.ManualAutoload = nil
    SaveManager.AutoSaveDebounce = 1
    SaveManager.PendingLoads = {}
    SaveManager.PendingLoadWorker = nil
    SaveManager.AutoSaveDirty = false
    SaveManager._autoSaveTimer = nil
    SaveManager._objectChangedConnection = nil
    SaveManager._unloadConnection = nil
    SaveManager._loadGeneration = 0
    SaveManager._foldersReady = false
    SaveManager._lastSavedJson = {}
    SaveManager._lastMetaJson = nil
    SaveManager.Initialized = false
    SaveManager.LoadingMetadata = false
    SaveManager.DebugEnabled = false
    SaveManager.DebugScopes = {}

    -- [Filesystem & JSON Helpers]
    local function trim(text)
        return (tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local function cancelThread(thread)
        if typeof(thread) == "thread" and thread ~= coroutine.running() and coroutine.status(thread) ~= "dead" then
            pcall(task.cancel, thread)
        end
    end

    local FS = {}

    function FS.IsFile(path)
        if type(RawFS.isfile) ~= "function" or type(path) ~= "string" or path == "" then
            return false
        end
        local ok, result = pcall(RawFS.isfile, path)
        return ok and result == true
    end

    function FS.IsFolder(path)
        if type(RawFS.isfolder) ~= "function" or type(path) ~= "string" or path == "" then
            return false
        end
        local ok, result = pcall(RawFS.isfolder, path)
        return ok and result == true
    end

    function FS.ListFiles(path)
        if type(RawFS.listfiles) ~= "function" or type(path) ~= "string" or path == "" then
            return false, nil, "listfiles unavailable"
        end
        local ok, result = pcall(RawFS.listfiles, path)
        if not ok or type(result) ~= "table" then
            return false, nil, tostring(ok and "invalid listfiles response" or result)
        end
        return true, result
    end

    function FS.ReadFile(path)
        if type(RawFS.readfile) ~= "function" then
            return false, nil, "readfile unavailable"
        end
        if type(path) ~= "string" or path == "" or not FS.IsFile(path) then
            return false, nil, "invalid file"
        end
        local ok, data = pcall(RawFS.readfile, path)
        if not ok then
            return false, nil, tostring(data)
        end
        if type(data) ~= "string" then
            return false, nil, "invalid file data"
        end
        return true, data
    end

    function FS.WriteFile(path, data)
        if type(RawFS.writefile) ~= "function" then
            return false, "writefile unavailable"
        end
        if type(path) ~= "string" or path == "" then
            return false, "invalid path"
        end
        if type(data) ~= "string" then
            return false, "invalid data"
        end
        local ok, err = pcall(RawFS.writefile, path, data)
        if not ok then
            return false, tostring(err)
        end
        return true
    end

    function FS.DeleteFile(path)
        if type(path) ~= "string" or path == "" or not FS.IsFile(path) then
            return true
        end
        if type(RawFS.delfile) ~= "function" then
            return false, "delfile unavailable"
        end
        local ok, err = pcall(RawFS.delfile, path)
        if not ok then
            return false, tostring(err)
        end
        return true
    end

    function FS.MakeFolder(path)
        if type(path) ~= "string" or path == "" then
            return false, "invalid folder path"
        end
        if FS.IsFolder(path) then
            return true
        end
        if type(RawFS.makefolder) ~= "function" then
            return false, "makefolder unavailable"
        end
        local ok, err = pcall(RawFS.makefolder, path)
        if not ok then
            return false, tostring(err)
        end
        return true
    end

    function FS.EncodeJson(data)
        local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
        if not ok or type(encoded) ~= "string" then
            return false, nil, tostring(ok and "invalid encoded json" or encoded)
        end
        return true, encoded
    end

    function FS.DecodeJson(text)
        if type(text) ~= "string" or trim(text) == "" then
            return false, nil, "empty json"
        end
        local ok, decoded = pcall(HttpService.JSONDecode, HttpService, text)
        if not ok then
            return false, nil, tostring(decoded)
        end
        if type(decoded) ~= "table" then
            return false, nil, "invalid json structure"
        end
        return true, decoded
    end

    function FS.WriteJsonVerified(path, encodedJson)
        if FS.IsFile(path) then
            local prevOk, prevText = FS.ReadFile(path)
            if prevOk and prevText ~= "" and prevText ~= encodedJson then
                local backupOk, backupError = FS.WriteFile(path .. ".bak", prevText)
                if not backupOk then
                    SaveManager:DebugLog("FS", "Backup write failed for %s: %s", tostring(path), tostring(backupError))
                end
            end
        end

        local writeOk, writeErr = FS.WriteFile(path, encodedJson)
        if not writeOk then
            return false, "failed to write file: " .. tostring(writeErr)
        end

        local readOk, writtenText, readErr = FS.ReadFile(path)
        if not readOk then
            return false, "failed to verify file: " .. tostring(readErr)
        end

        if writtenText ~= encodedJson then
            return false, "file verification failed"
        end

        return true
    end

    function FS.ReadJsonWithBackup(path)
        local readOk, rawText, readErr = FS.ReadFile(path)
        if readOk then
            local decodeOk, decoded, decodeErr = FS.DecodeJson(rawText)
            if decodeOk then
                return true, decoded, false, nil
            end
            readErr = decodeErr
        end

        local backupPath = path .. ".bak"
        local backupReadOk, backupText = FS.ReadFile(backupPath)
        if backupReadOk then
            local backupDecodeOk, backupDecoded = FS.DecodeJson(backupText)
            if backupDecodeOk then
                local restoreOk, restoreErr = FS.WriteFile(path, backupText)
                if not restoreOk then
                    SaveManager:DebugLog("FS", "Backup restore write failed for %s: %s", tostring(path), tostring(restoreErr))
                end
                return true, backupDecoded, true, nil
            end
        end

        return false, nil, false, readErr or "invalid file"
    end

    -- [Dropdown & Value Helpers]

    local function resolveSingleDropdownValue(values, rawValue, fallbackLabel)
        if rawValue == nil then
            return nil
        end

        if values and table.find(values, rawValue) then
            return rawValue
        end

        local lookup = if fallbackLabel ~= nil then fallbackLabel else rawValue
        for _, candidate in values or {} do
            if tostring(candidate) == tostring(lookup) then
                return candidate
            end
        end

        return rawValue
    end

    local function resolveMultiDropdownValue(values, rawTable, fallbackEntries)
        local resolved = {}

        if typeof(rawTable) == "table" then
            for rawKey, active in rawTable do
                if active then
                    local candidate = resolveSingleDropdownValue(values, rawKey, rawKey)
                    if candidate ~= nil then
                        resolved[candidate] = true
                    end
                end
            end
        end

        if typeof(fallbackEntries) == "table" then
            for _, entry in fallbackEntries do
                local candidate = resolveSingleDropdownValue(values, entry.value, entry.label)
                if candidate ~= nil then
                    resolved[candidate] = true
                end
            end
        end

        return resolved
    end

    local function isAutoSaveEnabled(self)
        local library = self.Library
        local toggle = library and library.Toggles and library.Toggles.SaveManager_AutoSave
        return toggle ~= nil and toggle.Value == true
    end

    local localPlayer = Players.LocalPlayer
    SaveManager.SubFolder = (localPlayer and localPlayer.Name) or ""

    -- [Parsers]
    SaveManager.Parser = {
        Toggle = {
            Save = function(idx, object)
                return { type = "Toggle", idx = idx, value = object.Value }
            end,
            Load = function(idx, data)
                local library = SaveManager.Library
                if not (library and library.Toggles) then return end
                local object = library.Toggles[idx]
                if object and object.Value ~= data.value then
                    object:SetValue(data.value)
                end
            end,
        },
        Slider = {
            Save = function(idx, object)
                return { type = "Slider", idx = idx, value = tostring(object.Value) }
            end,
            Load = function(idx, data)
                local library = SaveManager.Library
                if not (library and library.Options) then return end
                local object = library.Options[idx]
                local numValue = tonumber(data.value)
                if object and numValue ~= nil and object.Value ~= numValue then
                    object:SetValue(numValue)
                end
            end,
        },
        Dropdown = {
            Save = function(idx, object)
                local value = object.Value
                local label = nil
                local entries = nil
                if object.SpecialType == "Player" then
                    if object.Multi then
                        local names = {}
                        for playerKey, isSelected in value or {} do
                            if typeof(playerKey) == "Instance" and playerKey:IsA("Player") then
                                names[playerKey.Name] = isSelected
                            else
                                names[tostring(playerKey)] = isSelected
                            end
                        end
                        value = names
                    else
                        if typeof(value) == "Instance" and value:IsA("Player") then
                            value = value.Name
                        end
                    end
                elseif object.Multi then
                    entries = {}
                    for selectedValue, active in value or {} do
                        if active then
                            table.insert(entries, {
                                value = selectedValue,
                                label = tostring(selectedValue),
                            })
                        end
                    end
                    table.sort(entries, function(a, b)
                        return tostring(a.value) < tostring(b.value)
                    end)
                else
                    label = value ~= nil and tostring(value) or nil
                end

                return {
                    type = "Dropdown",
                    idx = idx,
                    value = value,
                    label = label,
                    entries = entries,
                    multi = object.Multi,
                }
            end,
            Load = function(idx, data)
                local library = SaveManager.Library
                if not (library and library.Options) then return end
                local object = library.Options[idx]
                if not object then return end

                local value = data.value
                if object.SpecialType == "Player" then
                    if data.multi then
                        if typeof(value) == "table" then
                            local resolved = {}
                            for playerName, isSelected in value do
                                local player = Players:FindFirstChild(tostring(playerName))
                                if player and player:IsA("Player") then
                                    resolved[player] = isSelected
                                end
                            end
                            value = resolved
                        end
                    elseif typeof(value) == "string" and value ~= "" then
                        local player = Players:FindFirstChild(value)
                        if player and player:IsA("Player") then
                            value = player
                        else
                            return
                        end
                    end
                elseif data.multi then
                    value = resolveMultiDropdownValue(object.Values, value, data.entries)
                else
                    value = resolveSingleDropdownValue(object.Values, value, data.label)
                end

                if data.multi or object.Value ~= value then
                    if type(object.SetPendingValue) == "function" then
                        object:SetPendingValue(value)
                    else
                        object:SetValue(value)
                    end
                end
            end,
        },
        KeyPicker = {
            Save = function(idx, object)
                return { type = "KeyPicker", idx = idx, mode = object.Mode, key = object.Value, modifiers = object.Modifiers }
            end,
            Load = function(idx, data)
                local library = SaveManager.Library
                if not (library and library.Options) then return end
                local object = library.Options[idx]
                if object then
                    object:SetValue({ data.key, data.mode, data.modifiers or {} })
                end
            end,
        },
        Input = {
            Save = function(idx, object)
                return { type = "Input", idx = idx, text = object.Value }
            end,
            Load = function(idx, data)
                local library = SaveManager.Library
                if not (library and library.Options) then return end
                local object = library.Options[idx]
                if object and object.Value ~= data.text and type(data.text) == "string" then
                    object:SetValue(data.text)
                end
            end,
        },
    }

    -- [Library & Async]
    function SaveManager:SetLibrary(library)
        if library ~= self.Library then
            if self._objectChangedConnection then
                self._objectChangedConnection:Disconnect()
                self._objectChangedConnection = nil
            end
            if self._unloadConnection then
                self._unloadConnection:Disconnect()
                self._unloadConnection = nil
            end
            self.Initialized = false
        end
        self.Library = library
    end

    function SaveManager:DebugLog(scope, message, ...)
        if not self.DebugEnabled then
            return
        end

        if next(self.DebugScopes) and not self.DebugScopes[scope] then
            return
        end

        local formatted = tostring(message or "")
        if select("#", ...) > 0 then
            local ok, result = pcall(string.format, formatted, ...)
            if ok then
                formatted = result
            end
        end

        warn(string.format("[SaveManager:%s] %s", tostring(scope or "General"), formatted))
    end

    -- Async
    function SaveManager:RunAsync(scope, callback, ...)
        if type(callback) ~= "function" then
            return nil
        end

        local args = { n = select("#", ...), ... }
        return task.spawn(function()
            local ok, err = xpcall(callback, debug.traceback, unpackFn(args, 1, args.n))
            if not ok then
                warn(string.format("[SaveManager:%s] %s", tostring(scope or "Async"), tostring(err)))
            end
        end)
    end

    -- [Pending Load Queue]
    function SaveManager:ClearPendingLoads()
        if self.PendingLoadWorker then
            cancelThread(self.PendingLoadWorker)
            self.PendingLoadWorker = nil
        end
        table.clear(self.PendingLoads)
    end

    function SaveManager:QueuePendingLoad(option)
        if type(option) ~= "table" or type(option.idx) ~= "string" or option.idx == "" then
            return
        end

        self.PendingLoads[option.idx] = option
        self:DebugLog("PendingLoad", "Queued %s (%s)", tostring(option.idx), tostring(option.type))
        self:StartPendingLoadWorker()
    end

    -- Pending apply
    function SaveManager:TryApplyPendingLoads()
        local library = self.Library
        if not (library and not library.Unloaded and library.Options and library.Toggles) then
            return
        end

        local loadGeneration = self._loadGeneration
        for idx, option in self.PendingLoads do
            local optionType = option and option.type
            local parser = optionType and self.Parser[optionType]
            if not parser or self.Ignore[idx] then
                self.PendingLoads[idx] = nil
            else
                local object = if optionType == "Toggle" then library.Toggles[idx] else library.Options[idx]
                if object then
                    self.PendingLoads[idx] = nil
                    self:DebugLog("PendingLoad", "Applying queued %s (%s)", tostring(idx), tostring(optionType))
                    self:RunAsync("PendingLoad", function()
                        if self._loadGeneration == loadGeneration and self.Library == library and not library.Unloaded then
                            parser.Load(idx, option)
                        end
                    end)
                end
            end
        end
    end

    -- Pending worker
    function SaveManager:StartPendingLoadWorker()
        if self.PendingLoadWorker then
            return
        end

        local workerGeneration = self._loadGeneration
        local thread = self:RunAsync("PendingLoadWorker", function()
            for _ = 1, 60 do
                if self._loadGeneration ~= workerGeneration or not self.Library or self.Library.Unloaded then
                    break
                end

                self:TryApplyPendingLoads()

                if next(self.PendingLoads) == nil then
                    break
                end

                task.wait(0.25)
            end

            if next(self.PendingLoads) ~= nil then
                self:DebugLog("PendingLoad", "Timed out with unresolved pending loads; clearing queue")
                table.clear(self.PendingLoads)
            end
            self.PendingLoadWorker = nil
        end)

        if typeof(thread) == "thread" and coroutine.status(thread) ~= "dead" then
            self.PendingLoadWorker = thread
        else
            self.PendingLoadWorker = nil
        end
    end

    -- [Folder & Path Management]
    function SaveManager:GetSettingsRootPath()
        return self.Folder
    end

    function SaveManager:GetSubFolderPath()
        if typeof(self.SubFolder) ~= "string" or self.SubFolder == "" then
            return nil
        end

        return self:GetSettingsRootPath() .. "/" .. self.SubFolder
    end

    function SaveManager:GetPaths()
        local paths = {}
        local rootParts = self.Folder:split("/")
        for idx = 1, #rootParts do
            local segment = table.concat(rootParts, "/", 1, idx)
            if segment ~= "" then
                paths[#paths + 1] = segment
            end
        end

        if typeof(self.SubFolder) == "string" and self.SubFolder ~= "" then
            local prefix = self.Folder
            for _, part in self.SubFolder:split("/") do
                if part ~= "" then
                    prefix ..= "/" .. part
                    paths[#paths + 1] = prefix
                end
            end
        end

        return paths
    end

    function SaveManager:BuildFolderTree()
        local paths = self:GetPaths()
        local allOk = true

        for i = 1, #paths do
            local ok, err = FS.MakeFolder(paths[i])
            if not ok then
                allOk = false
                self:DebugLog("FS", "Failed to create folder %s: %s", tostring(paths[i]), tostring(err))
            end
        end

        return allOk
    end

    function SaveManager:GetSettingsPath(createFolder)
        if createFolder ~= false and not self._foldersReady then
            if self:BuildFolderTree() then
                self._foldersReady = true
            end
        end

        return self:GetSubFolderPath() or self:GetSettingsRootPath()
    end

    function SaveManager:GetConfigPath(name, createFolder)
        return self:GetSettingsPath(createFolder) .. "/" .. name .. ".json"
    end

    function SaveManager:GetAutoloadPath(createFolder)
        return self:GetSettingsPath(createFolder) .. "/autoload.txt"
    end

    function SaveManager:GetAutoSaveMetadataPath(createFolder)
        return self:GetSettingsPath(createFolder) .. "/autosave_meta.json"
    end

    function SaveManager:SetIgnoreIndexes(list)
        for _, key in list do
            self.Ignore[key] = true
        end
    end

    local function rebuildFolderCache(self)
        self._foldersReady = false
        self._lastMetaJson = nil
        table.clear(self._lastSavedJson)
        if self:BuildFolderTree() then
            self._foldersReady = true
        end
    end

    function SaveManager:SetFolder(folder)
        self.Folder = folder
        rebuildFolderCache(self)
    end

    function SaveManager:SetSubFolder(folder)
        self.SubFolder = folder
        rebuildFolderCache(self)
    end

    function SaveManager:ConfigureProject(options)
        if type(options) ~= "table" then return end
        if options.Library then
            self:SetLibrary(options.Library)
        end
        if type(options.Folder) == "string" and options.Folder ~= "" then
            self:SetFolder(options.Folder)
        end
        if type(options.SubFolder) == "string" and options.SubFolder ~= "" then
            self:SetSubFolder(options.SubFolder)
        end
        if type(options.Ignore) == "table" then
            self:SetIgnoreIndexes(options.Ignore)
        end
        if type(options.AutoSaveDebounce) == "number" and options.AutoSaveDebounce >= 0 then
            self.AutoSaveDebounce = options.AutoSaveDebounce
        end
        if type(options.DebugEnabled) == "boolean" then
            self.DebugEnabled = options.DebugEnabled
        end
        if type(options.DebugScopes) == "table" then
            self.DebugScopes = table.clone(options.DebugScopes)
        end
    end

    -- [Serialization & Config Operations]
    function SaveManager:SerializeCurrentState()
        local library = self.Library
        if not library then return false, "library not set" end

        local data = { objects = {} }

        for idx, option in library.Options do
            local optionType = option.Type
            if not self.Parser[optionType] or self.Ignore[idx] then continue end
            table.insert(data.objects, self.Parser[optionType].Save(idx, option))
        end

        for idx, toggle in library.Toggles do
            if self.Ignore[idx] then continue end
            table.insert(data.objects, self.Parser.Toggle.Save(idx, toggle))
        end

        table.sort(data.objects, function(a, b)
            local aIdx, bIdx = tostring(a.idx), tostring(b.idx)
            if aIdx ~= bIdx then
                return aIdx < bIdx
            end
            return tostring(a.type) < tostring(b.type)
        end)

        return true, data
    end

    -- Apply decoded
    function SaveManager:ApplyDecodedConfig(decoded, controlScope)
        if type(decoded) ~= "table" or type(decoded.objects) ~= "table" then
            return false, "decode error"
        end

        local library = self.Library
        if not (library and not library.Unloaded and library.Options and library.Toggles) then
            return false, "library not set"
        end

        self._loadGeneration += 1
        local loadGeneration = self._loadGeneration
        self:ClearPendingLoads()

        for _, option in decoded.objects do
            local optionType = option and option.type
            local parser = optionType and self.Parser[optionType]
            if not parser or self.Ignore[option.idx] then continue end
            local object = if optionType == "Toggle" then library.Toggles[option.idx] else library.Options[option.idx]
            if object then
                self:RunAsync(controlScope or "LoadControl", function()
                    if self._loadGeneration == loadGeneration and self.Library == library and not library.Unloaded then
                        parser.Load(option.idx, option)
                    end
                end)
            else
                self:QueuePendingLoad(option)
            end
        end

        return true
    end

    local InternalConfigFiles = {
        autosave = true,
        autosave_meta = true,
    }

    local function validateConfigName(name, allowInternal)
        if type(name) ~= "string" or trim(name) == "" then
            return false, "no config file is selected"
        end
        if not name:match("^[%w _%-]+$") then
            return false, "invalid config name"
        end
        if not allowInternal and InternalConfigFiles[name] then
            return false, "invalid config name"
        end
        return true
    end

    -- Save
    function SaveManager:Save(name, silent, allowInternal)
        local validName, nameErr = validateConfigName(name, allowInternal == true)
        if not validName then
            return false, nameErr
        end
        local fullPath = self:GetConfigPath(name, true)

        local stateOk, data = self:SerializeCurrentState()
        if not stateOk then
            return false, data
        end

        local success, encoded, encodeErr = FS.EncodeJson(data)
        if not success then
            return false, "failed to encode data: " .. tostring(encodeErr)
        end

        if self._lastSavedJson[fullPath] == encoded and FS.IsFile(fullPath) then
            if not silent then
                self.CurrentConfig = name
            end
            return true
        end

        local successWrite, err = FS.WriteJsonVerified(fullPath, encoded)
        if not successWrite then
            return false, err
        end

        self._lastSavedJson[fullPath] = encoded
        self:DebugLog("Save", "Saved config %s", tostring(name))

        if not silent then
            self.CurrentConfig = name
        end

        return true
    end

    -- Import
    function SaveManager:LoadConfigData(rawText)
        if type(rawText) ~= "string" or trim(rawText) == "" then
            return false, "empty config text"
        end

        rawText = trim(rawText)

        if rawText:match("^https?://") then
            local resolvedUrl = rawText
            local pastebinId = rawText:match("^https?://pastebin%.com/([%w]+)$")
            if pastebinId then
                resolvedUrl = "https://pastebin.com/raw/" .. pastebinId
            end

            local okFetch, fetched = pcall(game.HttpGet, game, resolvedUrl)
            if not okFetch or type(fetched) ~= "string" or fetched == "" then
                return false, "failed to fetch config url" .. (not okFetch and (": " .. tostring(fetched)) or "")
            end

            rawText = fetched
        end

        local success, decoded, decodeErr = FS.DecodeJson(rawText)
        if not success then
            return false, "invalid config json: " .. tostring(decodeErr)
        end

        return self:ApplyDecodedConfig(decoded, "ImportControl")
    end

    -- Export
    function SaveManager:ExportToClipboard()
        if type(setclipboard) ~= "function" then
            return false, "clipboard unavailable"
        end

        local success, data = self:SerializeCurrentState()
        if not success then
            return false, data
        end

        local encodedSuccess, encoded, encodeErr = FS.EncodeJson(data)
        if not encodedSuccess then
            return false, "failed to encode config: " .. tostring(encodeErr)
        end

        local clipboardSuccess, clipboardErr = pcall(setclipboard, encoded)
        if not clipboardSuccess then
            return false, tostring(clipboardErr)
        end

        return true
    end

    -- Load
    function SaveManager:Load(name, allowInternal)
        local validName, nameErr = validateConfigName(name, allowInternal == true)
        if not validName then
            return false, nameErr
        end
        local file = self:GetConfigPath(name, true)
        self._lastSavedJson[file] = nil

        local success, decoded, recoveredFromBackup, loadErr = FS.ReadJsonWithBackup(file)
        if not success then
            return false, loadErr or "invalid file"
        end

        local previousConfig = self.CurrentConfig
        self.CurrentConfig = name
        if recoveredFromBackup then
            self:DebugLog("Load", "Recovered config %s from backup", tostring(name))
        end
        self:DebugLog("Load", "Loading config %s", tostring(name))

        local applied, applyErr = self:ApplyDecodedConfig(decoded, "LoadControl")
        if not applied then
            self.CurrentConfig = previousConfig
            return false, applyErr or "invalid config"
        end

        self:SaveAutoSaveMetadata()

        return true
    end

    -- Delete
    function SaveManager:Delete(name)
        local validName, nameErr = validateConfigName(name, false)
        if not validName then
            return false, nameErr
        end

        local file = self:GetConfigPath(name, true)
        local backupFile = file .. ".bak"

        if not FS.IsFile(file) and not FS.IsFile(backupFile) then
            return false, "invalid file"
        end

        local success, err = FS.DeleteFile(file)
        if not success then return false, "delete file error: " .. tostring(err) end
        local backupSuccess, backupError = FS.DeleteFile(backupFile)
        if not backupSuccess then
            self:DebugLog("FS", "Failed to delete backup %s: %s", tostring(backupFile), tostring(backupError))
        end
        self._lastSavedJson[file] = nil

        if self:GetAutoloadConfig() == name then
            self:DeleteAutoloadConfig()
            self:UpdateAutoloadLabel("")
        end

        return true
    end

    -- Config list
    function SaveManager:RefreshConfigList()
        local ok, list, err = FS.ListFiles(self:GetSettingsPath(true))
        if not ok then
            warn("Failed to Load Config List: " .. tostring(err))
            return {}
        end

        local out = {}
        for i = 1, #list do
            local file = list[i]
            local name = type(file) == "string" and file:match("([^/\\]+)%.json$")
            if name and not InternalConfigFiles[name] then
                table.insert(out, name)
            end
        end

        table.sort(out)
        return out
    end

    -- [Autoload & Autosave Policy]
    function SaveManager:GetAutoloadConfig()
        local successRead, name = FS.ReadFile(self:GetAutoloadPath(true))
        if not successRead then
            return ""
        end
        return trim(name)
    end

    -- Autoload save
    function SaveManager:SaveAutoloadConfig(name, preserveAutoSave)
        local validName, nameErr = validateConfigName(name, preserveAutoSave == true)
        if not validName then
            return false, nameErr
        end

        local library = self.Library
        if not preserveAutoSave and isAutoSaveEnabled(self) then
            library.Toggles.SaveManager_AutoSave:SetValue(false)
        end

        local success, err = FS.WriteFile(self:GetAutoloadPath(true), name)
        if not success then return false, "write file error: " .. tostring(err) end

        if not preserveAutoSave then
            self.ManualAutoload = name
            self:SaveAutoSaveMetadata()
        end

        return true
    end

    -- Autoload clear
    function SaveManager:DeleteAutoloadConfig(skipMetadataSave)
        local success, err = FS.DeleteFile(self:GetAutoloadPath(true))
        if not success then return false, err end

        self.ManualAutoload = nil
        if not isAutoSaveEnabled(self) then
            self.CurrentConfig = nil
        end
        if not skipMetadataSave then
            self:SaveAutoSaveMetadata()
        end

        return true
    end
    SaveManager.DeleteAutoLoadConfig = SaveManager.DeleteAutoloadConfig

    -- Autoload label
    function SaveManager:UpdateAutoloadLabel(name)
        if not self.AutoloadConfigLabel then return end
        local trimmed = trim(name)
        local text = trimmed == "" and "" or ("Autoload: " .. trimmed)
        self.AutoloadConfigLabel:SetText(text)
        self.AutoloadConfigLabel:SetVisible(text ~= "")
    end

    -- Autosave policy
    function SaveManager:ApplyAutoSavePolicy(enabled)
        if self.LoadingMetadata then
            return true
        end

        if enabled then
            self:CancelAutoSaveTimer()
            self.CurrentConfig = "autosave"
            local saveSuccess, saveErr = self:Save("autosave", false, true)
            if not saveSuccess then
                return false, saveErr
            end
            local autoloadSuccess, autoloadErr = self:SaveAutoloadConfig("autosave", true)
            if not autoloadSuccess then
                return false, autoloadErr
            end
            self:UpdateAutoloadLabel("autosave")
            self:DebugLog("AutoSave", "Enabled autosave policy")
        else
            self:CancelAutoSaveTimer()
            local deleteSuccess, deleteErr = self:DeleteAutoloadConfig(true)
            if not deleteSuccess then
                return false, deleteErr
            end
            self.CurrentConfig = nil
            self:UpdateAutoloadLabel("")
            self:DebugLog("AutoSave", "Disabled autosave policy")
        end

        self:SaveAutoSaveMetadata()
        return true
    end

    -- Reset
    function SaveManager:ResetConfig()
        local library = self.Library
        if not (library and library.Toggles and library.Options) then
            return
        end

        self._loadGeneration += 1
        self:ClearPendingLoads()

        for idx, toggle in library.Toggles do
            if self.Ignore[idx] then continue end
            if toggle.Default ~= nil then
                toggle:SetValue(toggle.Default)
            end
        end

        for idx, option in library.Options do
            if self.Ignore[idx] then continue end
            local defaultValue = option.Default
            if defaultValue ~= nil then
                if option.Type == "Dropdown" then
                    if type(defaultValue) == "table" and not option.Multi then
                        local firstIndex = defaultValue[1]
                        if firstIndex and option.Values and option.Values[firstIndex] then
                            option:SetValue(option.Values[firstIndex])
                        else
                            option:SetValue(nil)
                        end
                    elseif type(defaultValue) == "table" and option.Multi then
                        local mapped = {}
                        for _, entryValue in defaultValue do
                            if type(entryValue) == "number" and option.Values and option.Values[entryValue] then
                                mapped[option.Values[entryValue]] = true
                            elseif type(entryValue) == "string" then
                                mapped[entryValue] = true
                            end
                        end
                        option:SetValue(mapped)
                    else
                        option:SetValue(defaultValue)
                    end
                elseif option.Type == "KeyPicker" then
                    option:SetValue({ defaultValue, option.Mode, option.DefaultModifiers })
                else
                    option:SetValue(defaultValue)
                end
            end
        end
    end

    -- [Config UI]
    function SaveManager:BuildManagedConfigSection(tab, options)
        assert(self.Library, "Must set SaveManager.Library")

        local function notify(message, duration)
            if self.Library and type(self.Library.Notify) == "function" then
                self.Library:Notify(message, duration or 3)
            end
        end

        local function refreshConfigDropdown()
            self.Library.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
            self.Library.Options.SaveManager_ConfigList:SetValue(nil)
        end

        tab:AddToggle("SaveManager_AutoSave", { Text = "Save Configuration", Default = false }):OnChanged(function()
            local success, err = self:ApplyAutoSavePolicy(self.Library.Toggles.SaveManager_AutoSave.Value)
            if not success then
                local message = "Failed to Update Autosave: " .. tostring(err)
                warn(message)
                notify(message)
            end
        end)

        tab:AddDivider()

        tab:AddInput("SaveManager_ConfigName", {
            Text = "",
            Placeholder = "Enter Name",
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        tab:AddButton("Create", function()
            local name = self.Library.Options.SaveManager_ConfigName.Value

            local success, err = self:Save(name)
            if not success then
                local message = "Failed to Create Config: " .. tostring(err)
                warn(message)
                notify(message)
                return
            end

            refreshConfigDropdown()
            notify("Config Created: " .. tostring(name), 2)
        end):AddButton("Reset", function()
            self:ResetConfig()
            notify("Config Reset", 2)
        end)

        tab:AddDivider()

        tab:AddDropdown("SaveManager_ConfigList", { Text = "", Values = self:RefreshConfigList(), AllowNull = true })
        tab:AddButton("Load", function()
            local name = self.Library.Options.SaveManager_ConfigList.Value

            local success, err = self:Load(name)
            if not success then
                local message = "Failed to Load Config: " .. tostring(err)
                warn(message)
                notify(message)
                return
            end

            notify("Config Loaded: " .. tostring(name), 2)
        end):AddButton("Overwrite", function()
            local name = self.Library.Options.SaveManager_ConfigList.Value

            local success, err = self:Save(name)
            if not success then
                local message = "Failed to Overwrite Config: " .. tostring(err)
                warn(message)
                notify(message)
                return
            end

            notify("Config Overwritten: " .. tostring(name), 2)
        end)

        tab:AddButton("Refresh", refreshConfigDropdown):AddButton("Delete", function()
            local name = self.Library.Options.SaveManager_ConfigList.Value

            local success, err = self:Delete(name)
            if not success then
                local message = "Failed to Delete Config: " .. tostring(err)
                warn(message)
                notify(message)
                return
            end

            refreshConfigDropdown()
            notify("Config Deleted: " .. tostring(name), 2)
        end)

        tab:AddButton("Set Autoload", function()
            local name = self.Library.Options.SaveManager_ConfigList.Value

            local success, err = self:SaveAutoloadConfig(name)
            if not success then
                local message = "Failed to Set Autoload Config: " .. tostring(err)
                warn(message)
                notify(message)
                return
            end

            self:UpdateAutoloadLabel(name)
            notify("Autoload Set: " .. tostring(name), 2)
        end):AddButton("Reset Autoload", function()
            local success, err = self:DeleteAutoloadConfig()
            if not success then
                local message = "Failed to Reset Autoload Config: " .. tostring(err)
                warn(message)
                notify(message)
                return
            end

            self:UpdateAutoloadLabel("")
            notify("Autoload Reset", 2)
        end)

        self.AutoloadConfigLabel = tab:AddLabel("", false, true)
        self:UpdateAutoloadLabel(self:GetAutoloadConfig())

        tab:AddDivider()
        tab:AddInput("SaveManager_ConfigPaste", {
            Text = "",
            Placeholder = "Enter JSON",
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        tab:AddButton("Import", function()
            local text = self.Library.Options.SaveManager_ConfigPaste and self.Library.Options.SaveManager_ConfigPaste.Value or ""
            local success, err = self:LoadConfigData(text)
            if not success then
                local message = "Failed to Import Config: " .. tostring(err)
                warn(message)
                notify(message)
                return
            end

            notify("Config Imported", 2)
        end):AddButton("Export", function()
            local success, err = self:ExportToClipboard()
            if not success then
                local message = "Failed to Export Config: " .. tostring(err)
                warn(message)
                notify(message)
                return
            end

            notify("Config Exported", 2)
        end)

        self:SetIgnoreIndexes({ "SaveManager_ConfigList", "SaveManager_ConfigName", "SaveManager_AutoSave", "SaveManager_ConfigPaste" })
        if not (type(options) == "table" and options.DeferLoad == true) then
            self:LoadAutoSaveMetadata()
            self:Initialize()
        end
    end

    -- [Autosave Lifecycle & Metadata]
    function SaveManager:CancelAutoSaveTimer(clearDirty)
        if self._autoSaveTimer then
            cancelThread(self._autoSaveTimer)
            self._autoSaveTimer = nil
        end
        if clearDirty ~= false then
            self.AutoSaveDirty = false
        end
    end

    -- Autosave flush
    function SaveManager:FlushAutoSave()
        self._autoSaveTimer = nil

        if self.LoadingMetadata or not self.AutoSaveDirty or not isAutoSaveEnabled(self) then
            return false
        end

        self.AutoSaveDirty = false
        self.CurrentConfig = "autosave"
        local ok, err = self:Save("autosave", true, true)
        if ok then
            self:SaveAutoSaveMetadata()
            self:DebugLog("AutoSave", "Flushed autosave")
        end

        return ok, err
    end

    -- Autosave schedule
    function SaveManager:ScheduleAutoSave()
        if self.LoadingMetadata or not isAutoSaveEnabled(self) then
            return
        end

        self:CancelAutoSaveTimer(false)
        local debounceDelay = tonumber(self.AutoSaveDebounce) or 1
        self:DebugLog("AutoSave", "Scheduled autosave in %.2fs", math.max(0, debounceDelay))
        self._autoSaveTimer = task.delay(math.max(0, debounceDelay), function()
            self:FlushAutoSave()
        end)
    end

    -- Autosave dirty
    function SaveManager:MarkAutoSaveDirty()
        self.AutoSaveDirty = true
        self:DebugLog("AutoSave", "Marked autosave dirty")
        self:ScheduleAutoSave()
    end

    -- Init
    function SaveManager:Initialize()
        if self.Initialized then return true end
        local library = self.Library
        if not (library and library.OnObjectChanged and library.OnObjectChanged.Event) then
            return false, "library event unavailable"
        end
        self.Initialized = true

        self._objectChangedConnection = library.OnObjectChanged.Event:Connect(function(idx)
            if idx ~= nil and self.Ignore[idx] then
                return
            end

            if not self.LoadingMetadata and isAutoSaveEnabled(self) then
                self:MarkAutoSaveDirty()
            end
        end)

        if type(library.OnUnload) == "function" then
            self._unloadConnection = library:OnUnload(function()
                self:Destroy()
            end)
        end

        return true
    end

    -- Destroy
    function SaveManager:Destroy()
        if self._destroying then return end
        self._destroying = true

        if self.AutoSaveDirty then
            local ok, err = self:FlushAutoSave()
            if ok == false and err ~= nil then
                self:DebugLog("AutoSave", "FlushAutoSave during destroy failed: %s", tostring(err))
            end
        end

        self._loadGeneration += 1
        self:CancelAutoSaveTimer()
        self:ClearPendingLoads()

        if self._objectChangedConnection then
            self._objectChangedConnection:Disconnect()
            self._objectChangedConnection = nil
        end
        if self._unloadConnection then
            self._unloadConnection:Disconnect()
            self._unloadConnection = nil
        end

        table.clear(self._lastSavedJson)
        self._lastMetaJson = nil
        self._foldersReady = false
        self.CurrentConfig = nil
        self.ManualAutoload = nil
        self.AutoloadConfigLabel = nil
        self.Library = nil
        self.Initialized = false
        self.LoadingMetadata = false
        self._destroying = nil

        local env = getgenv and getgenv() or _G
        if env.MidgardSaveManager == self then
            env.MidgardSaveManager = nil
        end
        if env.SaveManager == self then
            env.SaveManager = nil
        end
    end

    -- Metadata save
    function SaveManager:SaveAutoSaveMetadata()
        if self.LoadingMetadata then return end

        local library = self.Library
        if not (library and library.Toggles) then return end

        local path = self:GetAutoSaveMetadataPath(true)
        local autoSaveEnabled = isAutoSaveEnabled(self)
        local manualAutoload = self.ManualAutoload
        if autoSaveEnabled and manualAutoload == self.CurrentConfig then
            manualAutoload = nil
        end

        local data = {
            Enabled = autoSaveEnabled,
            CurrentConfig = self.CurrentConfig,
            ManualAutoload = manualAutoload or nil,
        }
        local encodedSuccess, encoded, encodeErr = FS.EncodeJson(data)
        if not encodedSuccess then return false, "failed to encode autosave metadata: " .. tostring(encodeErr) end

        if self._lastMetaJson == encoded and FS.IsFile(path) then
            return true
        end

        local writeSuccess, writeErr = FS.WriteJsonVerified(path, encoded)
        if not writeSuccess then return false, writeErr end

        self._lastMetaJson = encoded
        return true
    end

    -- Metadata load
    function SaveManager:LoadAutoSaveMetadata()
        if self.LoadingMetadata then
            return false, "metadata already loading"
        end

        local path = self:GetAutoSaveMetadataPath(true)

        if not FS.IsFile(path) and not FS.IsFile(path .. ".bak") then
            return true
        end

        self.LoadingMetadata = true
        local ok, result, errMsg = pcall(function()
            local decodeOk, decoded, recoveredFromBackup, metaErr = FS.ReadJsonWithBackup(path)
            if not decodeOk then
                warn("Failed to Load Autosave Metadata: " .. tostring(metaErr or "invalid autosave metadata"))
                self.ManualAutoload = nil
                self.CurrentConfig = nil
                self._lastMetaJson = nil
                FS.DeleteFile(path)
                FS.DeleteFile(path .. ".bak")
                return false, metaErr or "invalid autosave metadata"
            end
            if recoveredFromBackup then
                self:DebugLog("Metadata", "Recovered autosave metadata from backup")
            end

            self:DebugLog("Metadata", "Loading autosave metadata")

            self.ManualAutoload = (decoded.ManualAutoload ~= "" and decoded.ManualAutoload) or nil
            if decoded.Enabled == true and self.ManualAutoload == decoded.CurrentConfig then
                self.ManualAutoload = nil
            end

            local configToLoad = self.ManualAutoload or ((decoded.Enabled == true) and decoded.CurrentConfig or nil)
            if configToLoad and configToLoad ~= "" then
                self.CurrentConfig = configToLoad
                local loaded, loadErr = self:Load(self.CurrentConfig, true)
                if not loaded then
                    warn("Failed to Restore Config: " .. tostring(loadErr))
                    if self.ManualAutoload == configToLoad then
                        self.ManualAutoload = nil
                    end
                    self.CurrentConfig = nil
                    decoded.Enabled = false
                    FS.DeleteFile(path)
                end
            end

            local library = self.Library
            if decoded.Enabled ~= nil and library and library.Toggles and library.Toggles.SaveManager_AutoSave then
                library.Toggles.SaveManager_AutoSave:SetValue(decoded.Enabled)
            end

            self:DebugLog("Metadata", "Autosave metadata applied")
            self:UpdateAutoloadLabel(self.ManualAutoload or (decoded.Enabled and self.CurrentConfig) or nil)
            return true
        end)
        self.LoadingMetadata = false

        if not ok then
            warn("Failed to Load Autosave Metadata: " .. tostring(result))
            return false, tostring(result)
        end
        return result, errMsg
    end

end

-- [Global Registration]
local env = getgenv and getgenv() or _G
env.MidgardSaveManager = SaveManager
env.SaveManager = SaveManager
return SaveManager
