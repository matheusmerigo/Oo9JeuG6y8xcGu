local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))
local VirtualUser: VirtualUser = cloneref(game:GetService("VirtualUser"))
local HttpService: HttpService = cloneref(game:GetService("HttpService"))
local UnpackFn = table.unpack or unpack
local TextBoundsParams = Instance.new("GetTextBoundsParams")
TextBoundsParams.RichText = true

local getgenv = getgenv or function()
    return shared
end
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local Library = {
    LocalPlayer = LocalPlayer,
    DevicePlatform = nil,
    IsMobile = false,
    IsRobloxFocused = true,

    ScreenGui = nil,

    SearchText = "",
    Searching = false,

    ActiveTab = nil,
    Tabs = {},
    DependencyBoxes = {},
    ContextMenus = {},
    ActiveWindow = nil,
    Windows = {},

    KeybindFrame = nil,
    KeybindContainer = nil,
    SharedUI = {
        ModalElement = nil,
    },

    Notifications = {},
    Dialogues = {},
    ActiveDialog = nil,
    StatusPanels = {},
    StatusState = {
        Task = "Idle",
        State = "Idle",
        Detail = "Waiting for activity...",
        Target = nil,
        Progress = nil,
        ProgressText = nil,
        StartedAt = nil,
        Metrics = {},
        MetricOrder = {},
        Logs = {},
        MaxLogs = 6,
    },

    Corners = setmetatable({}, { __mode = "v" }),

    ToggleKeybind = Enum.KeyCode.RightControl,
    TweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    Toggled = false,
    Unloaded = false,

    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,
    Registries = {
        Labels = Labels,
        Buttons = Buttons,
        Toggles = Toggles,
        Options = Options,
    },

    NotifySide = "Right",
    ForceCheckbox = false,
    ShowToggleFrameInKeybinds = true,
    ToggleInteractionCooldown = 1,
    CollapsibleStartCollapsed = true,
    NotifyOnError = false,
    DebugEnabled = false,
    DebugScopes = {},
    AsyncErrorCooldown = 2,
    AsyncLastErrorTick = {},
    Throttles = {},
    SignalGroups = {},
    ActiveLoops = {},

    CantDragForced = false,

    Signals = {},
    UnloadSignals = {},
    AntiAFKState = {
        Running = false,
        Connections = {},
        Loop = nil,
        ClickHold = 0.15,
        DisableExistingIdled = true,
    },
    PauseBypassState = {
        Running = false,
        Connections = {},
        Loop = nil,
        Interval = 2,
    },
    OnObjectChanged = Instance.new("BindableEvent"),

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 4,
    CornerRadiusDropdown = false,

    Scheme = {
        BackgroundColor = Color3.fromRGB(15, 15, 15),
        ChromeColor = Color3.fromRGB(8, 8, 8),
        MainColor = Color3.fromRGB(25, 25, 25),
        AccentColor = Color3.fromHex("ffff00"),
        ToggleColor = Color3.fromHex("ffff00"),
        SliderColor = Color3.fromHex("ffff00"),
        TabIndicatorColor = Color3.fromHex("ffff00"),
        OutlineColor = Color3.fromRGB(40, 40, 40),
        FontColor = Color3.new(1, 1, 1),
        Font = Font.fromEnum(Enum.Font.BuilderSans),

        RedColor = Color3.fromRGB(255, 50, 50),
        DarkColor = Color3.new(0, 0, 0),
        WhiteColor = Color3.new(1, 1, 1),
    },

    Registry = {},
    Scales = setmetatable({}, { __mode = "v" }),

}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)
    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    -- UI
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        AutoLocalize = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoLocalize = false,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        AutoLocalize = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    -- Library
    Window = {
        Title = "Midgard",
        Footer = "",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(600, 520),
        IconSize = UDim2.fromOffset(30, 30),
        AutoShow = false,
        Center = true,
        Resizable = true,
        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = false,
        CornerRadius = 4,
        NotifySide = "Right",
        Font = Enum.Font.BuilderSans,
        ToggleKeybind = Enum.KeyCode.RightControl,
        ShowToggleButton = false,
        UnlockMouseWhileOpen = true,
        Icon = "rbxassetid://86720583626882",

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = true,
        MinContainerWidth = 256,

        -- Snapping
        MinSidebarWidth = 128,
        SidebarCompactWidth = 48,
        SidebarCollapseThreshold = 0.5,

        -- Dragging
        CompactWidthActivation = 128,
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        Icon = nil,
        TitleColor = nil,
        DescriptionColor = nil,
        Width = nil,
        StartHidden = false,
        AutoDestroy = false,
        AutoDismiss = true,
        OutsideClickDismiss = true,
        ButtonsSide = "Right",
        FooterButtons = {},
        OnDismiss = nil,
        OnDestroy = nil,
        OnShow = nil,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,
        InteractionCooldown = nil,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    StatusPanel = {
        ShowMetrics = true,
        ShowLogs = true,
        ShowClearButton = true,
        IdleAsset = "rbxassetid://96374194428433",
        MaxLogs = 5,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        ClearTextOnBlur = false,
        Placeholder = "",
        TextXAlignment = Enum.TextXAlignment.Left,
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,
        Committed = function() end,
        VerifyValue = nil,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "[",
        Suffix = "]",
        HideMax = true,

        Callback = function() end,
        Changed = function() end,
        Committed = function() end,

        Disabled = false,
        Visible = true,
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        Multi = false,
        MaxVisibleDropdownItems = 5,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    -- Addons
    KeyPicker = {
        Text = "KeyPicker",

        Default = "None",
        DefaultModifiers = {},

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}

-- Scheme
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        return Library.Scheme[ReplaceAliasIndex]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    return Library.Scheme[Index]
end

-- Base
local function WaitForEvent(Event, Timeout)
    local Fired = false
    local Connection = Event:Connect(function()
        Fired = true
    end)

    local Start = os.clock()
    while not Fired and (os.clock() - Start) < (Timeout or 5) do
        task.wait()
    end

    if Connection then
        Connection:Disconnect()
    end

    return Fired
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function DeferredResize(Target, ...)
    local Args = { n = select("#", ...), ... }
    task.defer(function()
        if Target and type(Target.Resize) == "function" then
            if type(UnpackFn) == "function" then
                Target:Resize(UnpackFn(Args, 1, Args.n))
            else
                Target:Resize()
            end
        end
    end)
end
local function StopTween(Tween: TweenBase)
    if not (Tween and Tween.PlaybackState == Enum.PlaybackState.Playing) then
        return
    end

    Tween:Cancel()
end
local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end

-- Slider display
local function FormatSliderDisplayValue(Value)
    if typeof(Value) ~= "number" then
        return tostring(Value)
    end

    if Value >= 0 then
        return tostring(math.floor(Value))
    end

    return tostring(math.ceil(Value))
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

function Library:UpdateDependencyBoxes()
    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

local function FilterElementList(Elements, ParentMatch, Search)
    local VisibleElements = 0

    for _, ElementInfo in Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            local Visible = false
            local TextMatch = ParentMatch or (ElementInfo.Text and ElementInfo.Text:lower():find(Search, 1, true))
            local SubTextMatch = ParentMatch or (ElementInfo.SubButton.Text and ElementInfo.SubButton.Text:lower():find(Search, 1, true))

            if TextMatch and ElementInfo.Visible then
                Visible = true
                ElementInfo.Base.Visible = true
            else
                ElementInfo.Base.Visible = false
            end

            if SubTextMatch and ElementInfo.SubButton.Visible then
                Visible = true
                ElementInfo.SubButton.Base.Visible = true
            else
                ElementInfo.SubButton.Base.Visible = false
            end

            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        local Visible = (ParentMatch or (ElementInfo.Text and ElementInfo.Text:lower():find(Search, 1, true))) and ElementInfo.Visible
        ElementInfo.Holder.Visible = Visible == true
        if Visible then
            VisibleElements += 1
        end
    end

    return VisibleElements
end

local function CheckDepbox(Box, Search, OverrideMatch)
    local VisibleElements = 0

    local Match = OverrideMatch or (Box.Name and Box.Name:lower():find(Search, 1, true))
    if Match then
        VisibleElements = 1
    end

    VisibleElements += FilterElementList(Box.Elements, Match, Search)

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        VisibleElements += CheckDepbox(Depbox, Search, Match)
    end

    Box.Holder.Visible = VisibleElements > 0
    if VisibleElements > 0 then
        Box:Resize()
        DeferredResize(Box)
    end

    return VisibleElements
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    if Box.Update then
        Box:Update(true)
    else
        Box.Holder.Visible = true
        Box:Resize()
    end

    for _, Depbox in Box.DependencyBoxes do
        RestoreDepbox(Depbox)
    end
end

local function DeferredDoubleResize(Tabbox, TargetTab)
    task.defer(function()
        task.wait()
        if Tabbox.ActiveTab == TargetTab then
            TargetTab:Resize()
            task.wait()
            TargetTab:Resize()
        end
    end)
end

local function RestoreElementVisibility(Elements)
    for _, ElementInfo in Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = true
        else
            ElementInfo.Holder.Visible = ElementInfo.Visible ~= false
            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end
    end
end

local function SyncParentGroupboxForTabbox(Tab, Tabbox, ForceVisible)
    local Parent = Tabbox.BoxHolder.Parent
    if Parent and Parent.Name == "Container" and Parent.Parent then
        for _, gb in Tab.Groupboxes do
            if gb.Holder == Parent.Parent then
                if ForceVisible then
                    gb.BoxHolder.Visible = true
                end

                if gb.ApplyCollapse then
                    gb:ApplyCollapse()
                else
                    gb:Resize()
                    DeferredResize(gb)
                end
                break
            end
        end
    end
end

local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return
    end

    local HasVisible = false

    -- Groupboxes
    for _, Groupbox in Tab.Groupboxes do
        local VisibleElements = 0

        local GroupboxMatch = Groupbox.Name and Groupbox.Name:lower():find(Search, 1, true)
        if GroupboxMatch then
            VisibleElements = 1
        end

        VisibleElements += FilterElementList(Groupbox.Elements, GroupboxMatch, Search)

        for _, Depbox in Groupbox.DependencyBoxes do
            VisibleElements += CheckDepbox(Depbox, Search, GroupboxMatch)
        end

        -- Visibility
        Groupbox.BoxHolder.Visible = VisibleElements > 0

        if VisibleElements > 0 then
            HasVisible = true
        end

        if Groupbox.ApplyCollapse then
            Groupbox:ApplyCollapse()
        else
            Groupbox:Resize()
            DeferredResize(Groupbox)
        end
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}

        local TabboxMatch = Tabbox.Name and Tabbox.Name:lower():find(Search, 1, true)

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            local SubTabMatch = (TabboxMatch or (SubTab.Name and SubTab.Name:lower():find(Search, 1, true)))
            if SubTabMatch then
                VisibleElements[SubTab] = 1
            end

            VisibleElements[SubTab] += FilterElementList(SubTab.Elements, SubTabMatch, Search)

            for _, Depbox in SubTab.DependencyBoxes do
                VisibleElements[SubTab] += CheckDepbox(Depbox, Search, SubTabMatch)
            end
        end

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                if Tabbox.ActiveTab == SubTab then
                    DeferredDoubleResize(Tabbox, SubTab)
                elseif Tabbox.ActiveTab and VisibleElements[Tabbox.ActiveTab] == 0 then
                    SubTab:Show()
                end
            end
        end

        Tabbox.BoxHolder.Visible = VisibleTabs > 0
        SyncParentGroupboxForTabbox(Tab, Tabbox, VisibleTabs > 0)
    end

    return HasVisible
end

local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        RestoreElementVisibility(Groupbox.Elements)

        for _, Depbox in Groupbox.DependencyBoxes do
            RestoreDepbox(Depbox)
        end

        Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false

        if Groupbox.ApplyCollapse then
            Groupbox:ApplyCollapse()
        else
            Groupbox:Resize()
            DeferredResize(Groupbox)
        end
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            RestoreElementVisibility(SubTab.Elements)

            for _, Depbox in SubTab.DependencyBoxes do
                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        local tabToRestore = Tabbox.PreSearchActiveTab or Tabbox.ActiveTab
        Tabbox.PreSearchActiveTab = nil

        if tabToRestore then
            if tabToRestore ~= Tabbox.ActiveTab then
                tabToRestore:Show()
            else
                DeferredDoubleResize(Tabbox, Tabbox.ActiveTab)
            end
        end
        Tabbox.BoxHolder.Visible = Tabbox.Visible ~= false
        SyncParentGroupboxForTabbox(Tab, Tabbox, false)
    end
end

function Library:UpdateSearch(SearchText)
    local Window = Library.ActiveWindow
    if Window and type(Window.UpdateSearch) == "function" then
        return Window:UpdateSearch(SearchText)
    end

    return nil
end

local function UpdateWindowSearchState(Window, SearchText)
    Window.Searching = false
    Window.SearchText = SearchText

    Library.Searching = Window.Searching
    Library.SearchText = Window.SearchText
    if Window.ActiveTab then
        Library.ActiveTab = Window.ActiveTab
    end

    local TabsToReset = {}

    if Window.GlobalSearch then
        for _, Tab in Window.Tabs do
            if typeof(Tab) == "table" and not Tab.IsKeyTab then
                table.insert(TabsToReset, Tab)
            end
        end
    elseif Window.LastSearchTab and typeof(Window.LastSearchTab) == "table" then
        table.insert(TabsToReset, Window.LastSearchTab)
    end

    local Search = SearchText:lower()
    if Trim(Search) == "" then
        Window.Searching = false
        Window.LastSearchTab = nil
        Library.Searching = false

        for _, Tab in TabsToReset do
            ResetTab(Tab)
        end

        return
    end

    for _, Tab in TabsToReset do
        ResetTab(Tab)
    end
    if not Window.GlobalSearch and Window.ActiveTab and Window.ActiveTab.IsKeyTab then
        Window.Searching = false
        Window.LastSearchTab = nil
        Library.Searching = false
        return
    end

    Window.Searching = true
    Library.Searching = true

    local TabsToSearch = {}

    if Window.GlobalSearch then
        TabsToSearch = TabsToReset
    elseif Window.ActiveTab then
        table.insert(TabsToSearch, Window.ActiveTab)
    end

    local FirstVisibleTab = nil
    local ActiveHasVisible = false

    for _, Tab in TabsToSearch do
        for _, Tabbox in Tab.Tabboxes do
            Tabbox.PreSearchActiveTab = Tabbox.ActiveTab
        end
    end

    for _, Tab in TabsToSearch do
        local HasVisible = ApplySearchToTab(Tab, Search)
        if HasVisible then
            if not FirstVisibleTab then
                FirstVisibleTab = Tab
            end
            if Tab == Window.ActiveTab then
                ActiveHasVisible = true
            end
        end
    end

    if Window.GlobalSearch then
        if ActiveHasVisible and Window.ActiveTab then
            Window.ActiveTab:RefreshSides()
        elseif FirstVisibleTab then
            local SearchMarker = SearchText
            task.defer(function()
                if Window.SearchText ~= SearchMarker then
                    return
                end

                if Window.ActiveTab ~= FirstVisibleTab then
                    FirstVisibleTab:Show()
                end
            end)
        end
        Window.LastSearchTab = nil
    else
        Window.LastSearchTab = Window.ActiveTab
    end

    Library.Searching = Window.Searching
    Library.SearchText = Window.SearchText
    if Window.ActiveTab then
        Library.ActiveTab = Window.ActiveTab
    end
end

function Library:AddToRegistry(Object, Properties)
    Library.Registry[Object] = Properties
end

function Library:RemoveFromRegistry(Object)
    Library.Registry[Object] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Object, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Object[Property] = SchemeValue or Index()
            end
        end
    end
end

local dpiScaleToken = 0

function Library:SetDPIScale(DPIScale: number)
    if type(DPIScale) ~= "number" or DPIScale <= 0 then
        return
    end

    dpiScaleToken += 1
    local token = dpiScaleToken

    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

    local nudged = {}
    for _, UIScale in Library.Scales do
        if UIScale and UIScale.Parent then
            UIScale.Scale = Library.DPIScale
            local parent = UIScale.Parent
            if parent:IsA("GuiObject") and not nudged[parent] then
                local pos = parent.Position
                nudged[parent] = pos
                parent.Position = UDim2.new(pos.X.Scale, pos.X.Offset + 1, pos.Y.Scale, pos.Y.Offset)
            end
        end
    end

    task.spawn(function()
        RunService.RenderStepped:Wait()
        if Library.Unloaded then
            return
        end

        for parent, pos in nudged do
            if parent and parent.Parent then
                parent.Position = pos
            end
        end

        if dpiScaleToken ~= token then
            return
        end

        for _, Option in Options do
            if Option.Type == "Dropdown" then
                Option:RecalculateListSize()
            end
        end

        for _, Notification in Library.Notifications do
            Notification:Resize()
        end

        for _, Tab in Library.Tabs do
            if Tab.Groupboxes then
                for _, Groupbox in Tab.Groupboxes do
                    if Groupbox.Resize then Groupbox:Resize(true) end
                end
            end
            if Tab.Tabboxes then
                for _, Tabbox in Tab.Tabboxes do
                    if Tabbox.ActiveTab and Tabbox.ActiveTab.Resize then
                        Tabbox.ActiveTab:Resize(true)
                    end
                end
            end
        end
    end)
end

function Library:GiveSignal(Connection)
    if Connection and typeof(Connection) == "RBXScriptConnection" then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function Library:DisconnectSignalGroup(GroupName)
    if type(GroupName) ~= "string" or GroupName == "" then
        return
    end

    local group = Library.SignalGroups[GroupName]
    if type(group) ~= "table" then
        Library.SignalGroups[GroupName] = nil
        return
    end

    for index = #group, 1, -1 do
        local connection = table.remove(group, index)
        if typeof(connection) == "RBXScriptConnection" and connection.Connected then
            pcall(function()
                connection:Disconnect()
            end)
        end
        Library:RemoveArrayItem(Library.Signals, connection)
    end

    Library.SignalGroups[GroupName] = nil
end

local function PackArgs(...)
    return { n = select("#", ...), ... }
end

local function UnpackArgs(packed)
    if type(UnpackFn) ~= "function" then
        return nil
    end
    return UnpackFn(packed, 1, packed.n)
end

function Library:ConnectSignalGroup(GroupName, Signal, Callback)
    if not (type(GroupName) == "string" and GroupName ~= "" and Signal and type(Callback) == "function") then
        return nil
    end

    if type(Library.SignalGroups[GroupName]) ~= "table" then
        Library.SignalGroups[GroupName] = {}
    end

    local connection = Signal:Connect(function(...)
        local packed = PackArgs(...)
        local ok, err = xpcall(function()
            Callback(UnpackArgs(packed))
        end, debug.traceback)
        if not ok then
            Library:WarnThrottled(
                "SignalGroupError:" .. tostring(GroupName),
                2,
                "[Library] Signal group error [" .. tostring(GroupName) .. "]: " .. tostring(err)
            )
        end
    end)

    table.insert(Library.SignalGroups[GroupName], connection)
    Library:GiveSignal(connection)
    return connection
end

local function IsUtilityActive(State)
    return State and State.Running and not Library.Unloaded
end

local function TrackUtilityConnection(State, Connection)
    if Connection then
        State.Connections = State.Connections or {}
        table.insert(State.Connections, Connection)
    end
    return Connection
end

local function StopUtilityState(State)
    State.Running = false

    if State.Loop then
        pcall(task.cancel, State.Loop)
        State.Loop = nil
    end

    for index = #(State.Connections or {}), 1, -1 do
        local connection = table.remove(State.Connections, index)
        if connection and connection.Connected then
            pcall(function()
                connection:Disconnect()
            end)
        end
    end
end

-- Utility log
function Library:UtilityLog(Kind, Message)
    warn(string.format("[%s] %s", tostring(Kind or "Library"), tostring(Message or "")))
end

function Library:SetDebugEnabled(Enabled, Scopes)
    Library.DebugEnabled = Enabled == true
    Library.DebugScopes = type(Scopes) == "table" and table.clone(Scopes) or {}
end

function Library:DebugLog(Scope, Message, ...)
    if not Library.DebugEnabled then
        return
    end

    if next(Library.DebugScopes) and not Library.DebugScopes[Scope] then
        return
    end

    local formatted = tostring(Message or "")
    local ok, result = pcall(string.format, formatted, ...)
    if ok then
        formatted = result
    end

    Library:UtilityLog("Library:" .. tostring(Scope or "General"), formatted)
end

local function NormalizeAsyncInvocation(contextOrCallback, callbackOrArg, ...)
    if type(contextOrCallback) == "function" then
        return "async", contextOrCallback, PackArgs(callbackOrArg, ...)
    end
    if type(contextOrCallback) == "string" and contextOrCallback ~= "" and type(callbackOrArg) == "function" then
        return contextOrCallback, callbackOrArg, PackArgs(...)
    end
    if type(contextOrCallback) == "table" and type(contextOrCallback.Name) == "string" and type(callbackOrArg) == "function" then
        return contextOrCallback.Name, callbackOrArg, PackArgs(...)
    end
    return nil, nil, nil
end

function Library:PackArgs(...)
    return PackArgs(...)
end

function Library:NormalizeAsyncInvocation(contextOrCallback, callbackOrArg, ...)
    return NormalizeAsyncInvocation(contextOrCallback, callbackOrArg, ...)
end

function Library:GetToggleValue(container, key, defaultValue)
    local entry = type(container) == "table" and container[key] or nil
    local value = type(entry) == "table" and entry.Value or nil
    if value == nil then
        return defaultValue == true
    end
    return value == true
end

function Library:GetOptionValue(container, key, defaultValue)
    local entry = type(container) == "table" and container[key] or nil
    local value = type(entry) == "table" and entry.Value or nil
    if value ~= nil then
        return value
    end
    return defaultValue
end

function Library:GetOptionTable(container, key)
    local value = Library:GetOptionValue(container, key, nil)
    if type(value) == "table" then
        return value
    end
    return {}
end

function Library:GetOptionString(container, key, defaultValue)
    local fallback = defaultValue or ""
    local value = Library:GetOptionValue(container, key, fallback)
    if type(value) == "string" then
        return value
    end
    return fallback
end

function Library:GetOptionNumber(container, key, defaultValue)
    local value = tonumber(Library:GetOptionValue(container, key, defaultValue))
    if value ~= nil then
        return value
    end
    return tonumber(defaultValue) or 0
end

function Library:ThrottleReady(Key, Cooldown)
    if type(Key) ~= "string" or Key == "" then
        return true
    end

    local now = os.clock()
    local cooldown = tonumber(Cooldown) or 0
    return (now - (Library.Throttles[Key] or 0)) >= cooldown
end

function Library:UseThrottle(Key)
    if type(Key) ~= "string" or Key == "" then
        return
    end

    Library.Throttles[Key] = os.clock()
end

function Library:WarnThrottled(Key, Cooldown, ...)
    if not Library:ThrottleReady(Key, Cooldown) then
        return
    end

    Library:UseThrottle(Key)
    warn(...)
end

function Library:WarnAsyncThrottled(Scope, Err)
    local key = tostring(Scope or "async")
    local now = os.clock()
    if (now - (Library.AsyncLastErrorTick[key] or 0)) < Library.AsyncErrorCooldown then
        return
    end

    Library.AsyncLastErrorTick[key] = now
    warn("[Library] Async callback error [" .. key .. "]: " .. tostring(Err))
end

function Library:RunProtectedAsync(Callback, PackedArgs, Scope)
    if type(Callback) ~= "function" then
        return false, "invalid callback"
    end

    local ok, err = xpcall(function()
        Callback(UnpackArgs(PackedArgs or PackArgs()))
    end, debug.traceback)

    if not ok then
        Library:WarnAsyncThrottled(Scope, err)
    end

    return ok, err
end

function Library:TaskSpawn(contextOrCallback, callbackOrArg, ...)
    local scope, callback, packed = NormalizeAsyncInvocation(contextOrCallback, callbackOrArg, ...)
    if type(callback) ~= "function" then
        return nil
    end

    return task.spawn(function()
        Library:RunProtectedAsync(callback, packed, scope or "task.spawn")
    end)
end

function Library:TaskDefer(contextOrCallback, callbackOrArg, ...)
    local scope, callback, packed = NormalizeAsyncInvocation(contextOrCallback, callbackOrArg, ...)
    if type(callback) ~= "function" then
        return nil
    end

    return task.defer(function()
        Library:RunProtectedAsync(callback, packed, scope or "task.defer")
    end)
end

function Library:GetHttpRequestFunction()
    if type(request) == "function" then
        return request, "request"
    end
    if type(http_request) == "function" then
        return http_request, "http_request"
    end
    if type(syn) == "table" and type(syn.request) == "function" then
        return syn.request, "syn.request"
    end
    if type(http) == "table" and type(http.request) == "function" then
        return http.request, "http.request"
    end
    return nil, nil
end

function Library:HttpRequest(Options)
    local requestFn = Library:GetHttpRequestFunction()
    if type(requestFn) ~= "function" then
        return false, "Missing HTTP request function"
    end
    return pcall(requestFn, Options)
end

function Library:GetGameName()
    if type(Library._GameName) == "string" and Library._GameName ~= "" then
        return Library._GameName
    end

    local gameId = game.GameId
    if type(gameId) ~= "number" or gameId == 0 then
        return ""
    end

    local url = "https://games.roblox.com/v1/games?universeIds=" .. tostring(gameId)
    local body = nil

    if type(Library:GetHttpRequestFunction()) == "function" then
        local ok, response = Library:HttpRequest({
            Url = url,
            Method = "GET",
        })
        if ok and type(response) == "table" and response.Success ~= false and type(response.Body) == "string" then
            body = response.Body
        end
    else
        local ok, fetched = pcall(game.HttpGet, game, url)
        if ok and type(fetched) == "string" then
            body = fetched
        end
    end

    if type(body) == "string" and body ~= "" then
        local decodeOk, decoded = pcall(HttpService.JSONDecode, HttpService, body)
        local entry = decodeOk and type(decoded) == "table" and type(decoded.data) == "table" and decoded.data[1]
        if type(entry) == "table" and type(entry.name) == "string" and entry.name ~= "" then
            Library._GameName = entry.name
            return entry.name
        end
    end

    return ""
end

function Library:CreateNamedTaskLoop(Name, Func, ...)
    if type(Name) ~= "string" or Name == "" or type(Func) ~= "function" then
        return nil
    end

    Library:DestroyNamedTaskLoop(Name)

    local placeholder = {}
    Library.ActiveLoops[Name] = placeholder

    local packed = PackArgs(...)
    local handle
    handle = Library:TaskSpawn(Name, function()
        Library:RunProtectedAsync(Func, packed, Name)
        if Library.ActiveLoops[Name] == handle or Library.ActiveLoops[Name] == placeholder then
            Library.ActiveLoops[Name] = nil
        end
    end)

    if Library.ActiveLoops[Name] == placeholder then
        Library.ActiveLoops[Name] = handle
    end
    return handle
end

function Library:DestroyNamedTaskLoop(Name)
    if type(Name) ~= "string" or Name == "" then
        return
    end
    local active = Library.ActiveLoops[Name]
    if typeof(active) == "thread" and coroutine.status(active :: thread) ~= "dead" then
        if active ~= coroutine.running() then
            pcall(task.cancel, active)
        end
    end
    Library.ActiveLoops[Name] = nil
end

function Library:DestroyAllNamedTaskLoops()
    for name in Library.ActiveLoops do
        Library:DestroyNamedTaskLoop(name)
    end
end

function Library:Thread(Name, Func, Enabled, ...)
    if Enabled then
        return Library:CreateNamedTaskLoop(Name, Func, ...)
    end
    Library:DestroyNamedTaskLoop(Name)
    return nil
end

local STATUS_TEXT_COLORS = {
    Idle = "#969696",
    Running = "#50DC78",
    Searching = "#FFFF00",
    Moving = "#5AAFFF",
    Waiting = "#FFAF41",
    Error = "#FF5050",
    Success = "#50DC78",
}

local STATUS_DOT_COLORS = {
    Idle = Color3.fromHex("969696"),
    Running = Color3.fromHex("50DC78"),
    Searching = Color3.fromHex("FFFF00"),
    Moving = Color3.fromHex("5AAFFF"),
    Waiting = Color3.fromHex("FFAF41"),
    Error = Color3.fromHex("FF5050"),
    Success = Color3.fromHex("50DC78"),
}

local LOG_LEVEL_COLORS = {
    info = "#D8D8D8",
    success = "#50DC78",
    warn = "#FFFF00",
    error = "#FF5050",
}

local function EscapeRichText(str): string
    local escaped = tostring(str or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    return escaped
end

local function FormatElapsed(seconds)
    local total = math.max(math.floor(tonumber(seconds) or 0), 0)
    local h = math.floor(total / 3600)
    local m = math.floor((total % 3600) / 60)
    local s = total % 60
    if h > 0 then
        return string.format("%02d:%02d:%02d", h, m, s)
    end
    return string.format("%02d:%02d", m, s)
end

local statusRefreshThread = nil
local statusClockThread = nil

local function refreshStatusPanels()
    if Library.Unloaded then
        return
    end

    for _, panel in Library.StatusPanels do
        if type(panel) == "table" and type(panel.Refresh) == "function" then
            pcall(panel.Refresh, panel)
        end
    end
end

local function ensureStatusClock()
    if statusClockThread or Library.Unloaded then
        return
    end
    if Library.StatusState.StartedAt == nil or #Library.StatusPanels == 0 then
        return
    end

    statusClockThread = task.spawn(function()
        while not Library.Unloaded and Library.StatusState.StartedAt ~= nil and #Library.StatusPanels > 0 do
            task.wait(1)
            if Library.Unloaded or Library.StatusState.StartedAt == nil or #Library.StatusPanels == 0 then
                break
            end
            refreshStatusPanels()
        end
        statusClockThread = nil
    end)
end

local function scheduleStatusRefresh()
    if Library.Unloaded then
        return
    end
    ensureStatusClock()
    if statusRefreshThread then
        return
    end

    statusRefreshThread = task.delay(0.08, function()
        statusRefreshThread = nil
        refreshStatusPanels()
    end)
end

function Library:GetStatus()
    return Library.StatusState
end

function Library:SetStatus(Info)
    local state = Library.StatusState
    if type(Info) == "string" then
        Info = {
            State = "Running",
            Detail = Info,
        }
    elseif type(Info) ~= "table" then
        return
    end

    local prevTask = state.Task
    local nextState = type(Info.State) == "string" and Info.State ~= "" and Info.State or "Running"
    local nextTask = type(Info.Task) == "string" and Info.Task ~= "" and Info.Task or (if nextState == "Idle" then "Idle" else state.Task)

    state.Task = nextTask
    state.State = nextState
    if Info.Detail ~= nil then
        state.Detail = tostring(Info.Detail)
    elseif nextState == "Idle" then
        state.Detail = "Waiting for activity..."
    end

    if Info.Target == false or Info.Target == "" then
        state.Target = nil
    elseif Info.Target ~= nil then
        state.Target = tostring(Info.Target)
    else
        state.Target = nil
    end

    if type(Info.Progress) == "number" then
        state.Progress = math.clamp(Info.Progress, 0, 1)
        state.ProgressText = Info.ProgressText ~= nil and tostring(Info.ProgressText) or nil
    else
        state.Progress = nil
        state.ProgressText = nil
    end

    if nextState == "Idle" then
        state.StartedAt = nil
    elseif prevTask ~= nextTask or state.StartedAt == nil then
        state.StartedAt = os.clock()
    end

    scheduleStatusRefresh()
end

function Library:UpdateStatus(Patch)
    if type(Patch) ~= "table" then
        return
    end

    local state = Library.StatusState
    if type(Patch.Task) == "string" and Patch.Task ~= "" then
        if state.Task ~= Patch.Task then
            state.StartedAt = os.clock()
        end
        state.Task = Patch.Task
    end
    if type(Patch.State) == "string" and Patch.State ~= "" then
        state.State = Patch.State
        if Patch.State == "Idle" then
            state.StartedAt = nil
        elseif state.StartedAt == nil then
            state.StartedAt = os.clock()
        end
    end
    if Patch.Detail ~= nil then
        state.Detail = tostring(Patch.Detail)
    end
    if Patch.Target == false or Patch.Target == "" then
        state.Target = nil
    elseif Patch.Target ~= nil then
        state.Target = tostring(Patch.Target)
    end
    if Patch.Progress == false then
        state.Progress = nil
        state.ProgressText = nil
    elseif type(Patch.Progress) == "number" then
        state.Progress = math.clamp(Patch.Progress, 0, 1)
    end
    if Patch.ProgressText == false or Patch.ProgressText == "" then
        state.ProgressText = nil
    elseif Patch.ProgressText ~= nil then
        state.ProgressText = tostring(Patch.ProgressText)
    end

    scheduleStatusRefresh()
end

function Library:ClearStatus(TaskName)
    local state = Library.StatusState
    if TaskName ~= nil and state.Task ~= TaskName then
        return
    end

    state.Task = "Idle"
    state.State = "Idle"
    state.Detail = "Waiting for activity..."
    state.Target = nil
    state.Progress = nil
    state.ProgressText = nil
    state.StartedAt = nil

    scheduleStatusRefresh()
end

function Library:SetStatusMetric(Key, Value)
    if type(Key) ~= "string" or Key == "" then
        return
    end

    local state = Library.StatusState
    if Value == nil then
        state.Metrics[Key] = nil
        Library:RemoveArrayItem(state.MetricOrder, Key)
    else
        if state.Metrics[Key] == nil then
            table.insert(state.MetricOrder, Key)
        end
        state.Metrics[Key] = Value
    end

    scheduleStatusRefresh()
end

function Library:IncrementStatusMetric(Key, Delta)
    if type(Key) ~= "string" or Key == "" then
        return
    end

    local current = tonumber(Library.StatusState.Metrics[Key]) or 0
    Library:SetStatusMetric(Key, current + (tonumber(Delta) or 1))
end

function Library:ClearStatusMetrics()
    local state = Library.StatusState
    table.clear(state.Metrics)
    table.clear(state.MetricOrder)
    scheduleStatusRefresh()
end

function Library:PushStatusLog(Message, Level)
    if Message == nil then
        return
    end

    local text = tostring(Message)
    if text == "" then
        return
    end

    local state = Library.StatusState
    local level = type(Level) == "string" and Level:lower() or "info"
    if not LOG_LEVEL_COLORS[level] then
        level = "info"
    end

    table.insert(state.Logs, {
        Time = os.date("%H:%M:%S"),
        Text = text,
        Level = level,
    })

    local maxKeep = math.max(tonumber(state.MaxLogs) or 6, 1)
    while #state.Logs > maxKeep do
        table.remove(state.Logs, 1)
    end

    scheduleStatusRefresh()
end

function Library:ClearStatusLogs()
    table.clear(Library.StatusState.Logs)
    scheduleStatusRefresh()
end

function Library:FormatStatusText()
    local state = Library.StatusState
    local lines = {}
    local taskName = tostring(state.Task or "Idle")
    local stateName = tostring(state.State or "Idle")
    if taskName == stateName then
        table.insert(lines, string.format("[%s]", stateName))
    else
        table.insert(lines, string.format("[%s - %s]", taskName, stateName))
    end
    if type(state.Detail) == "string" and state.Detail ~= "" then
        table.insert(lines, state.Detail)
    end
    if type(state.Target) == "string" and state.Target ~= "" then
        table.insert(lines, "Target: " .. state.Target)
    end
    for _, key in state.MetricOrder do
        local val = state.Metrics[key]
        if val ~= nil then
            table.insert(lines, string.format("%s: %s", tostring(key), tostring(val)))
        end
    end
    if #state.Logs > 0 then
        table.insert(lines, "Activity:")
        for i = #state.Logs, 1, -1 do
            local entry = state.Logs[i]
            table.insert(lines, string.format("[%s] %s", tostring(entry.Time), tostring(entry.Text)))
        end
    end
    return table.concat(lines, "\n")
end

function Library:RegisterFeature(Config)
    assert(type(Config) == "table" and type(Config.Name) == "string" and Config.Name ~= "", "Feature Name required")

    local name = Config.Name
    local toggle = Config.Toggle
    local option = Config.Option
    local currentToken = 0
    local active = false

    local function makeContext(token)
        local function isTokenActive()
            return not Library.Unloaded and currentToken == token and (not toggle or toggle.Value == true)
        end

        return {
            Name = name,
            Token = token,
            IsActive = isTokenActive,
            Connect = function(signal, fn)
                return Library:ConnectSignalGroup(name, signal, fn)
            end,
            Loop = function(fn)
                return Library:CreateNamedTaskLoop(name, function()
                    fn(makeContext(token))
                end)
            end,
            SetStatus = function(info)
                if not isTokenActive() then
                    return
                end
                if type(info) == "string" then
                    Library:SetStatus({ Task = name, State = "Running", Detail = info })
                elseif type(info) == "table" then
                    local payload = table.clone(info)
                    payload.Task = payload.Task or name
                    Library:SetStatus(payload)
                end
            end,
            UpdateStatus = function(patch)
                if not isTokenActive() or type(patch) ~= "table" then
                    return
                end
                local payload = table.clone(patch)
                if Library.StatusState.Task == "Idle" and not payload.Task then
                    payload.Task = name
                end
                Library:UpdateStatus(payload)
            end,
            ClearStatus = function()
                Library:ClearStatus(name)
            end,
            SetMetric = function(key, value)
                if not isTokenActive() then
                    return
                end
                Library:SetStatusMetric(key, value)
            end,
            IncrementMetric = function(key, delta)
                if not isTokenActive() then
                    return
                end
                Library:IncrementStatusMetric(key, delta)
            end,
            Log = function(message, level)
                if not isTokenActive() then
                    return
                end
                Library:PushStatusLog(message, level)
            end,
        }
    end

    local function disable()
        currentToken += 1
        local wasActive = active
        active = false
        Library:DisconnectSignalGroup(name)
        Library:DestroyNamedTaskLoop(name)
        if wasActive and type(Config.Stop) == "function" then
            local ok, err = xpcall(Config.Stop, debug.traceback, makeContext(currentToken))
            if not ok then
                Library:WarnAsyncThrottled("FeatureStop:" .. name, err)
            end
        end
        Library:ClearStatus(name)
    end

    local function enable()
        if Library.Unloaded then return end
        disable()
        currentToken += 1
        active = true
        local ctx = makeContext(currentToken)
        if type(Config.Start) == "function" then
            local ok, err = xpcall(Config.Start, debug.traceback, ctx)
            if not ok then
                Library:WarnAsyncThrottled("FeatureStart:" .. name, err)
                disable()
            end
        end
    end

    if toggle and type(toggle.OnChanged) == "function" then
        toggle:OnChanged(function(state)
            if state then
                enable()
            else
                disable()
            end
        end)
    end

    if option and type(option.OnChanged) == "function" then
        option:OnChanged(function(value)
            if Library.Unloaded then return end
            if type(Config.OnOptionChanged) == "function" then
                if not toggle or toggle.Value == true then
                    local ok, err = xpcall(Config.OnOptionChanged, debug.traceback, value, makeContext(currentToken))
                    if not ok then
                        Library:WarnAsyncThrottled("FeatureOption:" .. name, err)
                    end
                end
            elseif not toggle then
                enable()
            end
        end)
    end

    if Config.Respawn == true and LocalPlayer then
        local lifecycleGroup = "FeatureLifecycle:" .. name
        Library:DisconnectSignalGroup(lifecycleGroup)
        Library:ConnectSignalGroup(lifecycleGroup, LocalPlayer.CharacterAdded, function(char)
            local capturedToken = currentToken
            char:WaitForChild("Humanoid", 5)
            char:WaitForChild("HumanoidRootPart", 5)
            Library:TaskSpawn(function()
                task.wait(0.25)
                if Library.Unloaded or currentToken ~= capturedToken then return end
                if not toggle or toggle.Value == true then
                    enable()
                end
            end)
        end)
        Library:ConnectSignalGroup(lifecycleGroup, LocalPlayer.CharacterRemoving, function()
            disable()
        end)
    end

    Library:OnUnload(disable)

    if Config.SyncInitial ~= false then
        Library:TaskDefer(function()
            if Library.Unloaded then return end
            if toggle then
                if toggle.Value == true then
                    enable()
                end
            elseif type(Config.Start) == "function" then
                enable()
            end
        end)
    end

    return {
        Enable = enable,
        Disable = disable,
        IsActive = function()
            return active and not Library.Unloaded
        end,
    }
end

function Library:TryCall(Func, ...)
    if type(Func) ~= "function" then
        return false, "invalid function"
    end

    return pcall(Func, ...)
end

function Library:TryWarn(Label, Func, ...)
    local results = PackArgs(Library:TryCall(Func, ...))
    if results[1] ~= true then
        warn("[Library] " .. tostring(Label or "Operation") .. " error: " .. tostring(results[2]))
    end
    return UnpackArgs(results)
end

function Library:WaitUntil(Label, Timeout, Interval, Predicate)
    if type(Predicate) ~= "function" then
        return false
    end

    local deadline = os.clock() + (tonumber(Timeout) or 0)
    local step = tonumber(Interval) or 0.1
    local lastErr = nil
    repeat
        local ok, result = pcall(Predicate)
        if ok and result == true then
            return true
        elseif not ok and result ~= lastErr then
            lastErr = result
            Library:DebugLog("WaitUntil", "%s predicate error: %s", tostring(Label or "condition"), tostring(result))
        end
        task.wait(step)
    until os.clock() >= deadline

    Library:DebugLog("WaitUntil", "%s timed out after %.2fs", tostring(Label or "condition"), tonumber(Timeout) or 0)
    return false
end

function Library:RunBootstrapSection(Label, Func, Fatal)
    local ok, err = xpcall(Func, debug.traceback)
    if ok then
        return true
    end

    local prefix = "[Midgard:" .. tostring(Label or "Bootstrap") .. "] "
    if Fatal == true then
        error(prefix .. tostring(err))
    end

    warn(prefix .. tostring(err))
    return false
end

-- Anti-AFK cleanup
function Library:DisableIdledConnections()
    pcall(function()
        local getConnectionsFn = getconnections or get_signal_cons
        if not getConnectionsFn then
            return
        end

        for _, connection in getConnectionsFn(LocalPlayer.Idled) do
            if connection.Disable then
                connection:Disable()
            elseif connection.Disconnect then
                connection:Disconnect()
            end
        end
    end)
end

-- Anti-AFK stop
function Library:StopAntiAFK()
    StopUtilityState(Library.AntiAFKState)
end

-- Anti-AFK start
function Library:StartAntiAFK(Config)
    local state = Library.AntiAFKState
    if Library.Unloaded or IsUtilityActive(state) then
        return not Library.Unloaded
    end

    Library:StopAntiAFK()

    Config = type(Config) == "table" and Config or {}
    state.ClickHold = math.max(tonumber(Config.ClickHold) or state.ClickHold or 0.15, 0.05)
    state.DisableExistingIdled = Config.DisableExistingIdled ~= false
    state.Running = true

    if state.DisableExistingIdled then
        Library:DisableIdledConnections()
    end

    TrackUtilityConnection(state, LocalPlayer.Idled:Connect(function()
        if not IsUtilityActive(state) then
            return
        end

        pcall(function()
            local camera = workspace.CurrentCamera
            if not camera then
                return
            end

            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.new(0, 0), camera.CFrame)
            task.wait(state.ClickHold)
            VirtualUser:Button2Up(Vector2.new(0, 0), camera.CFrame)
        end)
    end))

    return true
end

-- Pause bypass stop
function Library:StopPauseBypass()
    StopUtilityState(Library.PauseBypassState)
end

-- Pause bypass apply
function Library:ApplyPauseBypass()
    if Library.Unloaded then
        return
    end

    pcall(function()
        local pauseGui = CoreGui:FindFirstChild("RobloxNetworkPauseNotification")
        if pauseGui then
            pauseGui.Enabled = false
        end
        RunService:SetRobloxGuiFocused(false)
    end)
end

-- Pause bypass start
function Library:StartPauseBypass(Config)
    local state = Library.PauseBypassState
    if Library.Unloaded then
        return false
    end

    Library:StopPauseBypass()

    Config = type(Config) == "table" and Config or {}
    state.Running = true
    state.Interval = math.max(tonumber(Config.Interval) or state.Interval or 2, 0.25)

    if getconnections then
        pcall(function()
            for _, connection in getconnections(LocalPlayer:GetPropertyChangedSignal("GameplayPaused")) do
                if connection.Disable then
                    connection:Disable()
                elseif connection.Disconnect then
                    connection:Disconnect()
                end
            end
        end)
    end

    TrackUtilityConnection(state, LocalPlayer:GetPropertyChangedSignal("GameplayPaused"):Connect(function()
        if IsUtilityActive(state) then
            Library:ApplyPauseBypass()
        end
    end))

    Library:ApplyPauseBypass()

    state.Loop = task.spawn(function()
        while IsUtilityActive(state) do
            task.wait(state.Interval)
            if IsUtilityActive(state) then
                Library:ApplyPauseBypass()
            end
        end
    end)

    return true
end

local function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string"
        and (Icon:match("rbxasset") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

type Icon = {
    Url: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
    Custom: boolean?,
}

local function BuildAssetIcon(assetId: number): Icon
    return {
        Url = string.format("rbxassetid://%d", assetId),
        ImageRectOffset = Vector2.zero,
        ImageRectSize = Vector2.zero,
        Custom = false,
    }
end

function Library:GetCustomIcon(IconName: string)
    if not IsValidCustomIcon(IconName) then
        return nil
    end

    return {
        Url = IconName,
        ImageRectOffset = Vector2.zero,
        ImageRectSize = Vector2.zero,
        Custom = true,
    }
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any })
    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

-- Creator
local function FillInstance(Table: { [string]: any }, Object: GuiObject)
    local ThemeProperties = Library.Registry[Object] or {}

    for key, value in Table do
        if ThemeProperties[key] then
            ThemeProperties[key] = nil
        
        elseif key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            end
        end

        Object[key] = value
    end

    if next(ThemeProperties) ~= nil then
        Library.Registry[Object] = ThemeProperties
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Object = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Object)
    end
    FillInstance(Properties, Object)

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Object.ZIndex = Properties.Parent.ZIndex
        end)
    end

    return Object
end

-- Main instances
local function ParentUI(Object: Instance)
    pcall(protectgui, Object)
    local success = pcall(function()
        Object.Parent = gethui()
    end)

    if not (success and Object.Parent) then
        Object.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

local ScreenGui = New("ScreenGui", {
    Name = "Midgard",
    DisplayOrder = 999,
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui
ScreenGui.DescendantRemoving:Connect(function(Object)
    Library:RemoveFromRegistry(Object)
end)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})
Library.SharedUI.ModalElement = ModalElement

-- Notification
local NotificationArea
local NotificationList
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Scale = Library.DPIScale,
            Parent = NotificationArea,
        })
    )

    NotificationList = New("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
        Parent = NotificationArea,
    })
end

function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * 2
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

local BoundsCache, BoundsCount = {}, 0
function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local resolvedWidth = math.floor(Width or workspace.CurrentCamera.ViewportSize.X - 32)
    local key = table.concat({ Font.Family, Font.Weight.Name, Font.Style.Name, Size, resolvedWidth, Text }, "|")
    local hit = BoundsCache[key]
    if hit then
        return hit[1], hit[2]
    end

    TextBoundsParams.Text = Text
    TextBoundsParams.Font = Font
    TextBoundsParams.Size = Size
    TextBoundsParams.Width = resolvedWidth

    local Bounds = TextService:GetTextBoundsAsync(TextBoundsParams)
    if BoundsCount >= 300 then
        table.clear(BoundsCache)
        BoundsCount = 0
    end
    BoundsCache[key] = { Bounds.X, Bounds.Y }
    BoundsCount += 1
    return Bounds.X, Bounds.Y
end

function Library:ResolveSelectionMap(selection, displayMap)
    if type(selection) ~= "table" then
        return {}
    end

    local resolved = {}
    local map = type(displayMap) == "table" and displayMap or {}

    local function resolveOne(entry)
        if type(entry) ~= "string" then
            return entry
        end

        local mapped = map[entry]
        if mapped then
            return mapped
        end

        local stripped = entry:match("^(.-)%s*%[[^%]]+%]$")
        if stripped and stripped ~= "" then
            return map[stripped] or stripped
        end

        return entry
    end

    for key, value in selection do
        if type(key) == "number" and type(value) == "string" then
            resolved[resolveOne(value)] = true
        elseif value == true then
            resolved[resolveOne(key)] = true
        elseif type(key) == "string" then
            resolved[resolveOne(key)] = value
        end
    end

    return resolved
end

function Library:HasAnyEnabledSelection(selection)
    if type(selection) ~= "table" then
        return false
    end

    for _, enabled in selection do
        if enabled then
            return true
        end
    end

    return false
end

function Library:RefreshElementLayout(Groupbox, Holder, Visible)
    if Holder and Visible ~= nil then
        Holder.Visible = Visible
    end
    if Groupbox and Groupbox.Resize then
        Groupbox:Resize()
        DeferredResize(Groupbox)
    end
end

function Library:CreateListenerList(initial)
    local listeners = {}
    if type(initial) == "function" then
        listeners[1] = initial
    end
    return listeners
end

function Library:AddListener(listeners, func)
    if type(listeners) ~= "table" or type(func) ~= "function" then
        return nil
    end

    local exists = false
    for _, existing in listeners do
        if existing == func then
            exists = true
            break
        end
    end

    if not exists then
        table.insert(listeners, func)
    end

    return {
        Disconnect = function()
            for index, listener in listeners do
                if listener == func then
                    table.remove(listeners, index)
                    break
                end
            end
        end,
    }
end

function Library:DispatchListeners(listeners, ...)
    if type(listeners) ~= "table" then
        return
    end

    for _, listener in listeners do
        Library:SafeCallback(listener, ...)
    end
end

function Library:RemoveArrayItem(array, item)
    if type(array) ~= "table" then
        return
    end

    for index, value in array do
        if value == item then
            table.remove(array, index)
            return
        end
    end
end

function Library:TrackConnection(array, connection, connectionSet)
    if type(array) ~= "table" or typeof(connection) ~= "RBXScriptConnection" then
        return connection
    end

    if type(connectionSet) == "table" then
        if connectionSet[connection] then
            return connection
        end
        connectionSet[connection] = true
    else
        for _, existing in array do
            if existing == connection then
                return connection
            end
        end
    end

    table.insert(array, connection)
    return connection
end

function Library:UntrackConnection(array, connection, connectionSet)
    if type(array) ~= "table" or typeof(connection) ~= "RBXScriptConnection" then
        return
    end

    if type(connectionSet) == "table" then
        connectionSet[connection] = nil
    end

    for index = #array, 1, -1 do
        if array[index] == connection then
            array[index] = array[#array]
            array[#array] = nil
        end
    end
end

function Library:PruneConnectionArray(array, targetConnection, connectionSet, disconnectRemoved)
    if type(array) ~= "table" then
        return
    end

    for index = #array, 1, -1 do
        local existing = array[index]
        local shouldRemove = existing == targetConnection
            or typeof(existing) ~= "RBXScriptConnection"
            or existing.Connected ~= true

        if shouldRemove then
            if type(connectionSet) == "table" then
                connectionSet[existing] = nil
            end
            if disconnectRemoved == true and typeof(existing) == "RBXScriptConnection" and existing ~= targetConnection and existing.Connected then
                existing:Disconnect()
            end
            array[index] = array[#array]
            array[#array] = nil
        end
    end
end

function Library:DisconnectConnectionArray(array, connectionSet)
    if type(array) ~= "table" then
        return
    end

    for index = #array, 1, -1 do
        local connection = array[index]
        if typeof(connection) == "RBXScriptConnection" and connection.Connected then
            connection:Disconnect()
        end
        array[index] = nil
    end

    if type(connectionSet) == "table" then
        table.clear(connectionSet)
    end
end

function Library:RemoveTableReference(container, key, value)
    if type(container) ~= "table" then
        return
    end

    if key ~= nil and container[key] == value then
        container[key] = nil
    end

    for entryKey, entryValue in container do
        if entryValue == value then
            if type(entryKey) == "number" then
                table.remove(container, entryKey)
            else
                container[entryKey] = nil
            end
            break
        end
    end
end

local function SafeDestroy(item)
    if type(item) == "table" and type(item.Destroy) == "function" and not item.Destroyed then
        pcall(item.Destroy, item)
    elseif type(item) == "table" and typeof(item.Holder) == "Instance" and item.Holder.Parent then
        pcall(item.Holder.Destroy, item.Holder)
    end
end

function Library:DestroyCollection(items)
    if type(items) ~= "table" then
        return
    end

    for index = #items, 1, -1 do
        SafeDestroy(items[index])
    end
end

function Library:DestroyTableValues(items)
    if type(items) ~= "table" then
        return
    end

    for _, item in items do
        SafeDestroy(item)
    end
end

function Library:DestroyComponent(component)
    if type(component) ~= "table" or component.Destroyed then
        return
    end

    component.Destroyed = true

    if type(component.Addons) == "table" then
        for _, addon in component.Addons do
            if type(addon) == "table" and type(addon.Destroy) == "function" and not addon.Destroyed then
                pcall(addon.Destroy, addon)
            end
        end
    end

    if type(component._DestroyExtra) == "function" then
        pcall(component._DestroyExtra, component)
    end

    if component.TooltipTable and type(component.TooltipTable.Destroy) == "function" then
        pcall(component.TooltipTable.Destroy, component.TooltipTable)
    end

    if component.Menu and type(component.Menu.Close) == "function" then
        pcall(component.Menu.Close, component.Menu)
        local menuFrame = component.Menu.Menu
        if typeof(menuFrame) == "Instance" and menuFrame.Parent then
            pcall(menuFrame.Destroy, menuFrame)
        end
    end

    if component.Groupbox and type(component.Groupbox.Elements) == "table" then
        Library:RemoveArrayItem(component.Groupbox.Elements, component)
    end

    if component.RegistryTable and component.RegistryKey ~= nil then
        component.RegistryTable[component.RegistryKey] = nil
    end

    if component.WindowRegistryTable and component.WindowRegistryKey ~= nil then
        component.WindowRegistryTable[component.WindowRegistryKey] = nil
    end

    if typeof(component.Holder) == "Instance" and component.Holder.Parent then
        pcall(component.Holder.Destroy, component.Holder)
    end

    if component.Groupbox and type(component.Groupbox.Resize) == "function" then
        component.Groupbox:Resize()
        DeferredResize(component.Groupbox)
    end
end

function Library:ResolveWindowRegistry(window, registryTable)
    if type(window) ~= "table" or type(window.Registries) ~= "table" then
        return nil
    end

    if registryTable == Options then
        return window.Registries.Options
    elseif registryTable == Toggles then
        return window.Registries.Toggles
    elseif registryTable == Labels then
        return window.Registries.Labels
    elseif registryTable == Buttons then
        return window.Registries.Buttons
    end

    return nil
end

function Library:BindComponentLifecycle(component, groupbox, registryTable, registryKey)
    component.Groupbox = groupbox
    component.RegistryTable = registryTable
    component.RegistryKey = registryKey
    component.Window = groupbox and groupbox.Window or nil
    component.WindowRegistryKey = registryKey
    component.WindowRegistryTable = Library:ResolveWindowRegistry(component.Window, registryTable)

    if component.WindowRegistryTable and registryKey ~= nil then
        component.WindowRegistryTable[registryKey] = component
    end

    function component:Destroy()
        Library:DestroyComponent(component)
    end

    return component
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = PackArgs(xpcall(Func, function(Error)
        return debug.traceback(tostring(Error), 2)
    end, ...))

    if not Result[1] then
        task.defer(error, Result[2])
        if Library.NotifyOnError then
            pcall(Library.Notify, Library, tostring(Result[2]))
        end
        return nil
    end

    if type(UnpackFn) ~= "function" then
        return nil
    end
    return UnpackFn(Result, 2, Result.n)
end

function Library:OnOptionChanged(Callback)
    assert(typeof(Callback) == "function", "Expected function for OnOptionChanged callback")
    return Library.OnObjectChanged.Event:Connect(Callback)
end

function Library:EmitOptionChanged(Idx, Value)
    if Library.OnObjectChanged then
        Library.OnObjectChanged:Fire(Idx, Value)
    end
end

function Library:GetDiagnostics()
    local visibleWindows = 0
    for _, window in Library.Windows do
        if type(window) == "table" and window.Visible then
            visibleWindows += 1
        end
    end

    return {
        Unloaded = Library.Unloaded == true,
        Toggled = Library.Toggled == true,
        ActiveWindowTitle = Library.ActiveWindow and Library.ActiveWindow.Title or nil,
        ActiveTabTitle = Library.ActiveTab and Library.ActiveTab.Title or nil,
        Searching = Library.Searching == true,
        SearchText = Library.SearchText,
        VisibleWindows = visibleWindows,
        WindowCount = GetTableSize(Library.Windows),
        TabCount = GetTableSize(Library.Tabs),
        NotificationCount = GetTableSize(Library.Notifications),
        DialogCount = GetTableSize(Library.Dialogues),
        ContextMenuCount = GetTableSize(Library.ContextMenus),
        SignalCount = GetTableSize(Library.Signals),
        ToggleKeybind = Library:GetWindowToggleKeybind(Library.ActiveWindow),
    }
end

function Library:GetRegistry(Name)
    if type(Name) ~= "string" then
        return nil
    end

    return Library.Registries and Library.Registries[Name] or nil
end

function Library:GetOption(Idx)
    return Library.Options[Idx]
end

function Library:GetToggle(Idx)
    return Library.Toggles[Idx]
end

function Library:GetLabel(Idx)
    return Library.Labels[Idx]
end

function Library:GetButton(Idx)
    return Library.Buttons[Idx]
end

function Library:ForEachRegistryEntry(Name, Callback)
    local registry = Library:GetRegistry(Name)
    if type(registry) ~= "table" or typeof(Callback) ~= "function" then
        return
    end

    for key, value in registry do
        Callback(key, value)
    end
end

function Library:ForEachOption(Callback)
    Library:ForEachRegistryEntry("Options", Callback)
end

function Library:CloseTransientElements()
    Library:ForEachOption(function(_, Option)
        if type(Option) ~= "table" then
            return
        end

        if (Option.Type == "Dropdown" or Option.Type == "KeyPicker") and Option.Menu and type(Option.Menu.Close) == "function" then
            Option.Menu:Close()
        end
    end)
end

function Library:ClearRegistries()
    for _, registry in Library.Registries or {} do
        if type(registry) == "table" then
            table.clear(registry)
        end
    end
end

function Library:GetContextWindow(Context)
    if type(Context) ~= "table" then
        return Library.ActiveWindow
    end

    return Context.Window
        or Context.Tab and Context.Tab.Window
        or Context.Groupbox and Context.Groupbox.Window
        or Library.ActiveWindow
end

function Library:IsSearchActive(Context)
    local Window = Library:GetContextWindow(Context)
    if Window then
        return Window.Searching == true
    end

    return Library.Searching == true
end

function Library:GetSearchText(Context)
    local Window = Library:GetContextWindow(Context)
    if Window and type(Window.SearchText) == "string" then
        return Window.SearchText
    end

    return Library.SearchText
end

function Library:RefreshSearch(Context)
    local Window = Library:GetContextWindow(Context)
    local SearchText = Library:GetSearchText(Context)

    if Window and type(Window.UpdateSearch) == "function" then
        Window:UpdateSearch(SearchText)
    else
        Library:UpdateSearch(SearchText)
    end
end

function Library:GetContextTab(Context)
    if type(Context) ~= "table" then
        local Window = Library:GetContextWindow(nil)
        return Window and Window.ActiveTab or Library.ActiveTab
    end

    local ContextWindow = Library:GetContextWindow(Context)
    return Context.Tab
        or Context.Groupbox and Context.Groupbox.Tab
        or ContextWindow and ContextWindow.ActiveTab
        or Library.ActiveTab
end

function Library:GetModalElement()
    return Library.SharedUI and Library.SharedUI.ModalElement
end

function Library:IsAnyWindowVisible()
    for _, Window in Library.Windows do
        if type(Window) == "table" and Window.Visible then
            return true
        end
    end

    return false
end

function Library:GetActiveDialog(Context)
    local Window = Library:GetContextWindow(Context)
    if Window and Window.ActiveDialog then
        return Window.ActiveDialog
    end

    for index = #Library.Windows, 1, -1 do
        local Candidate = Library.Windows[index]
        if type(Candidate) == "table" and Candidate.ActiveDialog then
            return Candidate.ActiveDialog
        end
    end

    return Library.ActiveDialog
end

function Library:GetWindowToggleKeybind(Window)
    if type(Window) == "table" and Window.ToggleKeybindConfigured then
        return Window.ToggleKeybind
    end

    return Library.ToggleKeybind
end

-- Keybind normalize
function Library:NormalizeToggleKeybind(Binding)
    local bindingType = typeof(Binding)
    if Binding == nil then
        return nil
    end

    if bindingType == "EnumItem" and Binding.EnumType == Enum.KeyCode then
        return Binding
    end

    if bindingType == "table" and Binding.Type == "KeyPicker" then
        return Binding
    end

    if type(Binding) == "string" then
        return Enum.KeyCode[Binding] or nil
    end

    return nil
end

function Library:AddBoundControl(Tab, MethodName, Idx, Info, OnChanged)
    if type(Tab) ~= "table" or type(MethodName) ~= "string" or type(Tab[MethodName]) ~= "function" then
        return nil
    end

    Tab[MethodName](Tab, Idx, Info)

    local control = Options[Idx] or Toggles[Idx]
    if control and type(control.OnChanged) == "function" and type(OnChanged) == "function" then
        control:OnChanged(OnChanged)
    end

    return control
end

function Library:AddLabeledToggle(Tab, Idx, Text, DefaultValue, OnChanged)
    return Library:AddBoundControl(Tab, "AddToggle", Idx, {
        Text = Text,
        Default = DefaultValue == true,
    }, OnChanged)
end

function Library:ShallowMapEquals(Left, Right)
    if Left == Right then
        return true
    end

    if type(Left) ~= "table" or type(Right) ~= "table" then
        return false
    end

    for Key, Value in Left do
        if Right[Key] ~= Value then
            return false
        end
    end

    for Key, Value in Right do
        if Left[Key] ~= Value then
            return false
        end
    end

    return true
end

-- Dropdown group
function Library:BindExclusiveDropdownGroup(Dropdowns, FallbackValues)
    if type(Dropdowns) ~= "table" then
        return function() end
    end

    local dropdownList = {}
    for _, dropdown in Dropdowns do
        if type(dropdown) == "table" and dropdown.Type == "Dropdown" then
            table.insert(dropdownList, dropdown)
        end
    end

    local fallbackList = {}
    for _, value in type(FallbackValues) == "table" and FallbackValues or {} do
        fallbackList[#fallbackList + 1] = value
    end

    local applying = false
    local function normalize(forceDefault)
        if applying then
            return
        end

        applying = true

        local allowed = {}
        local allowedList = {}
        for _, dropdown in dropdownList do
            for _, value in dropdown.Values or {} do
                if allowed[value] ~= true then
                    allowed[value] = true
                    allowedList[#allowedList + 1] = value
                end
            end
        end

        local ordered = table.create(#dropdownList)
        local used = {}

        for index, dropdown in dropdownList do
            local value = if forceDefault then nil else dropdown.Value
            if type(value) == "string" and allowed[value] and not used[value] then
                ordered[index] = value
                used[value] = true
            end
        end

        local function assignNextValue(sourceList)
            for _, candidate in sourceList do
                if allowed[candidate] and not used[candidate] then
                    used[candidate] = true
                    return candidate
                end
            end

            return nil
        end

        for index = 1, #dropdownList do
            if not ordered[index] then
                ordered[index] = assignNextValue(fallbackList) or assignNextValue(allowedList)
            end
        end

        for index, dropdown in dropdownList do
            local target = ordered[index]
            if target and dropdown.Value ~= target then
                pcall(function()
                    dropdown:SetValue(target)
                end)
            end
        end

        applying = false
    end

    for _, dropdown in dropdownList do
        dropdown:OnChanged(function()
            normalize(false)
        end)
    end

    return normalize
end

local function BindDragSession(DragFrame: GuiObject, Config)
    local StartPos
    local Dragging = false
    local Changed

    local function ClearDrag()
        Dragging = false
        if Changed and Changed.Connected then
            Changed:Disconnect()
            Changed = nil
        end
    end

    Library:GiveSignal(DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or (Config.CanStart and not Config.CanStart()) then
            return
        end

        StartPos = Input.Position
        Dragging = true
        if Config.OnStart then
            Config.OnStart()
        end

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            ClearDrag()
            if Config.OnEnd then
                Config.OnEnd()
            end
        end)
    end))

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if Config.ShouldCancel() then
            ClearDrag()
            return
        end

        if Dragging and IsHoverInput(Input) then
            Config.OnMove(Input.Position - StartPos)
        end
    end))
end

function Library:MakeDraggable(UI: GuiObject, DragFrame: GuiObject, IgnoreToggled: boolean?, IsMainWindow: boolean?)
    local FramePos
    BindDragSession(DragFrame, {
        CanStart = function()
            return not (IsMainWindow and Library.CantDragForced)
        end,
        OnStart = function()
            FramePos = UI.Position
        end,
        ShouldCancel = function()
            return (not IgnoreToggled and not Library.Toggled)
                or (IsMainWindow and Library.CantDragForced)
                or not (ScreenGui and ScreenGui.Parent)
        end,
        OnMove = function(Delta)
            UI.Position =
                UDim2.new(FramePos.X.Scale, FramePos.X.Offset + Delta.X, FramePos.Y.Scale, FramePos.Y.Offset + Delta.Y)
        end,
    })
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local FrameSize
    BindDragSession(DragFrame, {
        OnStart = function()
            FrameSize = UI.Size
        end,
        ShouldCancel = function()
            return not UI.Visible or not (ScreenGui and ScreenGui.Parent)
        end,
        OnMove = function(Delta)
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, Library.MinSize.X, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end,
    })
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    return OutlineStroke
end

function Library:AddDraggableLabel(Text: string)
    local Table = {}

    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 10,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Corners, 
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Scale = Library.DPIScale,
            Parent = Label,
        })
    )
    Library:AddOutline(Label)

    Library:MakeDraggable(Label, Label, true)

    Table.Label = Label

    function Table:SetText(Text: string)
        Label.Text = Text
    end

    function Table:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    return Table
end

function Library:AddDraggableButton(Text: string, Func, ExcludeScaling: boolean?)
    local Table = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 10,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Corners, 
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Scale = Library.DPIScale,
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    Button.MouseButton1Click:Connect(function()
        Library:SafeCallback(Func, Table)
    end)
    Library:MakeDraggable(Button, Button, true)

    Table.Button = Button

    local IconImage

    function Table:SetText(Text: string)
        if IconImage then
            IconImage.Visible = false
        end
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end

    function Table:SetIcon(IconName: string, Size: number?)
        local iconSize = tonumber(Size) or 32
        local Icon = Library:GetCustomIcon(IconName)
        if not Icon then
            return
        end

        Button.Text = ""
        Button.Size = UDim2.fromOffset(iconSize, iconSize)

        if not IconImage then
            IconImage = New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                ImageColor3 = "FontColor",
                ZIndex = 11,
                Parent = Button,
            })
        end

        IconImage.Size = UDim2.fromOffset(iconSize * 0.6, iconSize * 0.6)
        IconImage.Image = Icon.Url or Icon
        IconImage.ImageRectOffset = Icon.ImageRectOffset or Vector2.zero
        IconImage.ImageRectSize = Icon.ImageRectSize or Vector2.zero
        IconImage.Visible = true
    end

    Table:SetText(Text)

    return Table
end

function Library:AddDraggableMenu(Name: string, IconName: string?)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 10,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Scale = Library.DPIScale,
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local HasName = type(Name) == "string" and Name ~= ""
    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = HasName and Name or "",
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Icon = IconName and Library:GetCustomIcon(IconName) or nil
    if Icon and not HasName then
        New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Image = Icon.Url,
            ImageColor3 = "WhiteColor",
            ImageRectOffset = Icon.ImageRectOffset,
            ImageRectSize = Icon.ImageRectSize,
            Position = UDim2.new(0.5, 0, 0, 17),
            Size = UDim2.fromOffset(16, 16),
            Parent = Holder,
        })
    end

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)
    return Holder, Container
end

-- Watermark
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

-- Context menu
local CurrentMenu
function Library:AddContextMenu(
    Holder,
    Size,
    Offset,
    List,
    ActiveCallback,
    IgnoreCornerRadius
)
    local Menu
    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = List == 2 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and Size() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 100,
            Parent = Holder,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and Size() or Size,
            Visible = false,
            ZIndex = 100,
            Parent = Holder,
        })
    end



    New("UIStroke", {
        Color = "OutlineColor",
        Parent = Menu,
    })

    if IgnoreCornerRadius ~= true then
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            })
        )
    end

    local Table = {
        Active = false,
        Destroyed = false,
        Holder = Holder,
        Menu = Menu,
        List = nil,

        Size = Size,
    }

    if List then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    local menuToken = 0
    local menuTween = nil

    function Table:Open()
        if Table.Destroyed then
            return
        end

        if CurrentMenu == Table then
            return
        elseif CurrentMenu then
            CurrentMenu:Close()
        end

        menuToken += 1
        if menuTween then
            menuTween:Cancel()
            menuTween = nil
        end

        CurrentMenu = Table
        Table.Active = true

        if typeof(Offset) == "function" then
            local off = Offset()
            Menu.Position = UDim2.fromOffset(off[1], off[2])
        else
            Menu.Position = UDim2.fromOffset(Offset[1], Offset[2])
        end

        local NewSize = typeof(Table.Size) == "function" and Table.Size() or Table.Size
        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        local hasHeight = (NewSize.Y.Offset > 0 or NewSize.Y.Scale > 0)
        if List == 2 then
            if hasHeight then
                Menu.ClipsDescendants = true
                Menu.Size = UDim2.new(NewSize.X.Scale, NewSize.X.Offset, NewSize.Y.Scale, 0)
                Menu.Visible = true
                local tween = TweenService:Create(
                    Menu,
                    TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                    { Size = NewSize }
                )
                menuTween = tween
                tween:Play()
            else
                Menu.Size = NewSize
                Menu.Visible = false
            end
        else
            Menu.Size = NewSize
            Menu.Visible = hasHeight
        end
    end

    function Table:Close()
        if Table.Destroyed then
            return
        end

        menuToken += 1
        local token = menuToken
        if menuTween then
            menuTween:Cancel()
            menuTween = nil
        end

        Table.Active = false
        if CurrentMenu == Table then
            CurrentMenu = nil
        end
        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end

        if List == 2 and Menu.Visible then
            Menu.ClipsDescendants = true
            local targetClose = UDim2.new(Menu.Size.X.Scale, Menu.Size.X.Offset, 0, 0)
            local tween = TweenService:Create(
                Menu,
                TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Size = targetClose }
            )
            menuTween = tween
            tween.Completed:Connect(function(state)
                if state == Enum.PlaybackState.Completed and menuToken == token and not Table.Active and not Table.Destroyed then
                    Menu.Visible = false
                end
            end)
            tween:Play()
        else
            Menu.Visible = false
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size
        if menuTween then
            menuTween:Cancel()
            menuTween = nil
        end
        Menu.Size = typeof(Size) == "function" and Size() or Size
    end

    function Table:Destroy()
        if Table.Destroyed then
            return
        end

        Table:Close()
        Table.Destroyed = true
        Library:RemoveArrayItem(Library.ContextMenus, Table)

        if Menu and Menu.Parent then
            Menu:Destroy()
        end
    end

    table.insert(Library.ContextMenus, Table)

    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        if
            CurrentMenu
            and not (
                Library:MouseIsOverFrame(CurrentMenu.Menu, Location)
                or Library:MouseIsOverFrame(CurrentMenu.Holder, Location)
            )
        then
            CurrentMenu:Close()
        end
    end
end))

-- Tooltip
local TooltipLabel = New("TextLabel", {
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = "BackgroundColor",
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 20,
    Parent = ScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 2),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Scale = Library.DPIScale,
        Parent = TooltipLabel,
    })
)
New("UIStroke", {
    Color = "OutlineColor",
    Parent = TooltipLabel,
})
table.insert(
    Library.Corners,
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
        Parent = TooltipLabel,
    })
)
TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    if Library.Unloaded then
        return
    end

    local X, _ = Library:GetTextBounds(
        TooltipLabel.Text,
        TooltipLabel.FontFace,
        TooltipLabel.TextSize,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    TooltipLabel.Size = UDim2.fromOffset(X + 8)
end)

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Signals = {},
    }

    local function DoHover()
        local ActiveDialog = Library:GetActiveDialog()
        if
            CurrentHoverInstance == HoverInstance
            or ActiveDialog
            or (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Visible = true

        while
            Library.Toggled
            and not Library.Unloaded
            and not Library:GetActiveDialog()
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + 14,
                Mouse.Y + 12
            )

            task.wait()
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end

        Library:RemoveArrayItem(Tooltips, TooltipTable)
    end

    table.insert(Tooltips, TooltipTable)
    return TooltipTable
end

function Library:OnUnload(Callback)
    assert(typeof(Callback) == "function", "Expected function for OnUnload callback")

    table.insert(Library.UnloadSignals, Callback)
    local disconnected = false

    return {
        Disconnect = function()
            if disconnected then
                return
            end

            disconnected = true
            Library:RemoveArrayItem(Library.UnloadSignals, Callback)
        end,
    }
end

Library:OnUnload(function()
    Library:StopAntiAFK()
    Library:StopPauseBypass()
end)

function Library:Unload()
    if Library.Unloaded then
        return
    end

    Library.Unloaded = true

    if CurrentMenu and type(CurrentMenu.Destroy) == "function" then
        pcall(function()
            CurrentMenu:Destroy()
        end)
    end
    CurrentMenu = nil

    Library:DestroyCollection(Library.ContextMenus)
    Library:DestroyTableValues(Library.Dialogues)
    Library:DestroyTableValues(Library.Notifications)
    Library:DestroyTableValues(Library.Tabs)
    Library:DestroyAllNamedTaskLoops()
    for GroupName in Library.SignalGroups do
        Library:DisconnectSignalGroup(GroupName)
    end

    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)
        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    for _, Callback in Library.UnloadSignals do
        Library:SafeCallback(Callback)
    end

    for _, Tooltip in Tooltips do
        for _, Signal in Tooltip.Signals do
            if Signal and Signal.Connected then
                Signal:Disconnect()
            end
        end
    end
    table.clear(Tooltips)

    local screenGui = Library.ScreenGui
    if screenGui then
        pcall(function()
            screenGui.Enabled = false
            task.delay(0.1, function()
                if screenGui and screenGui.Parent then
                    screenGui:Destroy()
                end
            end)
        end)
    end

    if statusRefreshThread then
        pcall(task.cancel, statusRefreshThread)
        statusRefreshThread = nil
    end
    if statusClockThread then
        pcall(task.cancel, statusClockThread)
        statusClockThread = nil
    end

    table.clear(Library.Tabs)
    Library:ClearRegistries()
    table.clear(Library.UnloadSignals)
    table.clear(Library.DependencyBoxes)
    table.clear(Library.ContextMenus)
    table.clear(Library.Notifications)
    table.clear(Library.Dialogues)
    table.clear(Library.StatusPanels)
    table.clear(Library.Windows)

    if Library.StatusState then
        Library.StatusState.Task = "Idle"
        Library.StatusState.State = "Idle"
        Library.StatusState.Detail = "Waiting for activity..."
        Library.StatusState.Target = nil
        Library.StatusState.Progress = nil
        Library.StatusState.ProgressText = nil
        Library.StatusState.StartedAt = nil
        table.clear(Library.StatusState.Metrics)
        table.clear(Library.StatusState.MetricOrder)
        table.clear(Library.StatusState.Logs)
    end

    -- Clear globals
    if getgenv().MidgardSaveManager then getgenv().MidgardSaveManager = nil end
    if getgenv().Midgard_Running then getgenv().Midgard_Running = false end

    table.clear(Library.Registry)
    table.clear(Library.Corners)
    table.clear(Library.Scales)
    table.clear(BoundsCache)
    BoundsCount = 0

    Library.ActiveDialog = nil
    Library.ActiveWindow = nil
    Library.ActiveTab = nil
    Library.Searching = false
    Library.SearchText = ""
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil
    Library.ScreenGui = nil
    if Library.SharedUI then
        Library.SharedUI.ModalElement = nil
    end

    if Library.OnObjectChanged then
        pcall(function()
            Library.OnObjectChanged:Destroy()
        end)
        Library.OnObjectChanged = nil
    end

    getgenv().Library = nil
end

local CheckIcon = BuildAssetIcon(136734716346836)
local ArrowIcon = BuildAssetIcon(97701193495928)
local ArrowDownIcon = BuildAssetIcon(128259194661926)
local ResizeIcon = BuildAssetIcon(121257222570504)
local KeyIcon = BuildAssetIcon(113969619760808)

-- Special keys
local SpecialKeys = {
    ["MB1"] = Enum.UserInputType.MouseButton1,
    ["MB2"] = Enum.UserInputType.MouseButton2,
    ["MB3"] = Enum.UserInputType.MouseButton3,
}

local SpecialKeysInput = {
    [Enum.UserInputType.MouseButton1] = "MB1",
    [Enum.UserInputType.MouseButton2] = "MB2",
    [Enum.UserInputType.MouseButton3] = "MB3",
}

-- Modifiers
local Modifiers = {
    ["LAlt"] = Enum.KeyCode.LeftAlt,
    ["RAlt"] = Enum.KeyCode.RightAlt,

    ["LCtrl"] = Enum.KeyCode.LeftControl,
    ["RCtrl"] = Enum.KeyCode.RightControl,

    ["LShift"] = Enum.KeyCode.LeftShift,
    ["RShift"] = Enum.KeyCode.RightShift,

    ["Tab"] = Enum.KeyCode.Tab,
    ["CapsLock"] = Enum.KeyCode.CapsLock,
}

local ModifiersInput = {
    [Enum.KeyCode.LeftAlt] = "LAlt",
    [Enum.KeyCode.RightAlt] = "RAlt",

    [Enum.KeyCode.LeftControl] = "LCtrl",
    [Enum.KeyCode.RightControl] = "RCtrl",

    [Enum.KeyCode.LeftShift] = "LShift",
    [Enum.KeyCode.RightShift] = "RShift",

    [Enum.KeyCode.Tab] = "Tab",
    [Enum.KeyCode.CapsLock] = "CapsLock",
}

local function IsModifierInput(Input)
    return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
end

local function GetActiveModifiers()
    local ActiveModifiers = {}

    for Name, Input in Modifiers do
        if not UserInputService:IsKeyDown(Input) then
            continue
        end

        table.insert(ActiveModifiers, Name)
    end

    return ActiveModifiers
end

local function AreModifiersHeld(Required)
    if not (typeof(Required) == "table" and next(Required) ~= nil) then
        return true
    end

    local ActiveModifiers = GetActiveModifiers()
    for _, Name in Required do
        if not table.find(ActiveModifiers, Name) then
            return false
        end
    end

    return true
end

local function IsInputDown(Input)
    if not Input then
        return false
    end

    if SpecialKeysInput[Input.UserInputType] ~= nil then
        return UserInputService:IsMouseButtonPressed(Input.UserInputType)
            and not UserInputService:GetFocusedTextBox()
    elseif Input.UserInputType == Enum.UserInputType.Keyboard then
        return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
    else
        return false
    end
end

local function ConvertToInputModifiers(CurrentModifiers)
    local InputModifiers = {}

    for _, name in CurrentModifiers do
        table.insert(InputModifiers, Modifiers[name])
    end

    return InputModifiers
end

local function VerifyModifiers(CurrentModifiers)
    if typeof(CurrentModifiers) ~= "table" then
        return {}
    end

    local ValidModifiers = {}

    for _, name in CurrentModifiers do
        if not Modifiers[name] then
            continue
        end

        table.insert(ValidModifiers, name)
    end

    return ValidModifiers
end


local BaseAddons = {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local KeyPicker = {
            Text = Info.Text,
            Value = Info.Default, -- Key
            Default = Info.Default,
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            ChangedCallbacks = Library:CreateListenerList(Info.Changed),
            Clicked = Info.Clicked,
            ClickedCallbacks = Library:CreateListenerList(Info.Clicked),

            Type = "KeyPicker",
            Idx = Idx,
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label", "KeyPicker with the mode 'Press' can be only applied on Labels.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, KeyPicker.Mode) then
                KeyPicker.Mode = "Toggle"
            end
        end

        local Picking = false

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(18, 18),
            Text = KeyPicker.Value,
            TextSize = 14,
            Visible = not Library.IsMobile,
            Parent = ToggleLabel,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Picker,
            })
        )

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = (not Info.NoUI) and (not Library.IsMobile),
                Parent = Library.KeybindContainer,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = New("ImageLabel", {
                Image = CheckIcon.Url,
                ImageColor3 = "FontColor",
                ImageRectOffset = CheckIcon.ImageRectOffset,
                ImageRectSize = CheckIcon.ImageRectSize,
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                Label.TextTransparency = State and 0 or 0.5
                CheckImage.ImageTransparency = State and 0 or 1
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                Holder.Active = not Normal
                Label.Position = Normal and UDim2.fromOffset(0, 0) or UDim2.fromOffset(22, 0)
                Checkbox.Visible = not Normal
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            Holder.MouseButton1Click:Connect(function()
                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
            end)

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
        end

        local MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, nil, true)
        KeyPicker.Menu = MenuTable

        local ModeButtons = {}
        for _, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Text = Mode,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end)

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local X, Y = Library:GetTextBounds(
                PickerText or KeyPicker.DisplayValue,
                Picker.FontFace,
                Picker.TextSize,
                ToggleLabel.AbsoluteSize.X
            )
            Picker.Text = PickerText or KeyPicker.DisplayValue
            Picker.Size = UDim2.fromOffset((X + 9), (Y + 4))
        end

        function KeyPicker:Update()
            KeyPicker:Display()

            if Library.IsMobile then
                KeybindsToggle:SetVisibility(false)
                return
            end

            if Info.NoUI then
                return
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
            end

            if ShowToggle then
                KeybindsToggle:SetNormal(false)
            else
                KeybindsToggle:SetNormal(true)
            end

            KeybindsToggle:SetText(("[%s] %s"):format(KeyPicker.DisplayValue, KeyPicker.Text))
            KeybindsToggle:SetVisibility(true)
            KeybindsToggle:Display(State)
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key]) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
            return Library:AddListener(KeyPicker.ChangedCallbacks, Func)
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
            return Library:AddListener(KeyPicker.ClickedCallbacks, Func)
        end

        function KeyPicker:DoClick()
            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:DispatchListeners(KeyPicker.ClickedCallbacks, KeyPicker.Toggled)

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if next(KeyPicker.Modifiers) ~= nil
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:DispatchListeners(KeyPicker.ChangedCallbacks, KeyCode, NewModifiers)

            KeyPicker:Update()
            Library:EmitOptionChanged(KeyPicker.Idx, KeyPicker.Value)
        end

        function KeyPicker:SetText(Text)
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()
        end

        Picker.MouseButton1Click:Connect(function()
            if Picking then
                return
            end

            Picking = true

            Picker.Text = "..."
            Picker.Size = UDim2.fromOffset(29, 18)

            -- Wait key
            local Input
            local ActiveModifiers = {}

            local GetInput = nil; GetInput = function()
                Input = UserInputService.InputBegan:Wait()
                if UserInputService:GetFocusedTextBox() ~= nil then
                    return true
                end

                if Input.KeyCode == Enum.KeyCode.Escape then
                    return false
                end

                local IsMod = IsModifierInput(Input)
                local KeyName
                if SpecialKeysInput[Input.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[Input.UserInputType]
                elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[Input.KeyCode]
                    else
                        KeyName = Input.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return GetInput()
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return GetInput()
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return GetInput()
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return GetInput()
                        end
                    end
                end

                return false
            end

            task.wait()

            -- Wait input
            if GetInput() then
                Picking = false
                KeyPicker:Update()
                return
            end

            -- Modifiers
            if Input.KeyCode ~= Enum.KeyCode.Escape and IsModifierInput(Input) then
                local StopLoop = false

                repeat
                    task.wait()
                    if UserInputService:IsKeyDown(Input.KeyCode) then
                        task.wait(0.075)

                        if UserInputService:IsKeyDown(Input.KeyCode) then
                            -- Add modifier
                            if not table.find(ActiveModifiers, ModifiersInput[Input.KeyCode]) then
                                ActiveModifiers[#ActiveModifiers + 1] = ModifiersInput[Input.KeyCode]
                                KeyPicker:Display(table.concat(ActiveModifiers, " + ") .. " + ...")
                            end

                            -- Wait next
                            if GetInput() then
                                StopLoop = true
                                break -- Invalid Input
                            end

                            -- Escape
                            if Input.KeyCode == Enum.KeyCode.Escape then
                                break
                            end

                            -- Stop on key
                            if not IsModifierInput(Input) then
                                break
                            end
                        else
                            if not table.find(ActiveModifiers, ModifiersInput[Input.KeyCode]) then
                                break -- Modifier is meant to be used as a normal key --
                            end
                        end
                    end
                until false

                if StopLoop then
                    Picking = false
                    KeyPicker:Update()
                    return
                end
            end

            local Key = "Unknown"
            if SpecialKeysInput[Input.UserInputType] ~= nil then
                Key = SpecialKeysInput[Input.UserInputType]
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                Key = Input.KeyCode == Enum.KeyCode.Escape and "None" or Input.KeyCode.Name
            end

            ActiveModifiers = if Input.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(Input) or UserInputService:GetFocusedTextBox()
            Picking = false
        end)
        Picker.MouseButton2Click:Connect(MenuTable.Toggle)

        local keyPickerGroup = "KeyPicker:" .. tostring(Idx)
        Library:ConnectSignalGroup(keyPickerGroup, UserInputService.InputBegan, function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            if
                KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or UserInputService:GetFocusedTextBox()
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if KeyPicker.Mode == "Toggle" then
                if HoldingKey then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                end
            elseif KeyPicker.Mode == "Press" then
                if HoldingKey then
                    KeyPicker:DoClick()
                end
            end

            KeyPicker:Update()
        end)

        Library:ConnectSignalGroup(keyPickerGroup, UserInputService.InputEnded, function()
            if Library.Unloaded then
                return
            end

            if
                KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or UserInputService:GetFocusedTextBox()
            then
                return
            end

            KeyPicker:Update()
        end)

        KeyPicker:Update()

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, KeyPicker)
        end

        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})
        KeyPicker.Holder = Picker
        KeyPicker._DestroyExtra = function()
            Library:DisconnectSignalGroup(keyPickerGroup)
            if ParentObj.Addons then
                Library:RemoveArrayItem(ParentObj.Addons, KeyPicker)
            end
            if KeybindsToggle and KeybindsToggle.Holder and KeybindsToggle.Holder.Parent then
                KeybindsToggle.Holder:Destroy()
            end
        end
        Library:BindComponentLifecycle(KeyPicker, nil, Options, Idx)

        Options[Idx] = KeyPicker

        return self
    end

    BaseAddons.__index = Funcs
end

local BaseGroupbox = {}
do
    local Funcs = {}

    local function CreateMediaBox(Container, Height, Visible, BackgroundTransparency)
        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Height),
            Visible = Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            BackgroundTransparency = BackgroundTransparency,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        return Holder, Box
    end

    local function ValidateDependencies(Dependencies)
        for _, Dependency in Dependencies do
            assert(typeof(Dependency) == "table", "Dependency should be a table.")
            assert(Dependency[1] ~= nil, "Dependency is missing element.")
            assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
        end
    end

    local function AreDependenciesMet(Dependencies)
        for _, Dependency in Dependencies do
            local Element = Dependency[1]
            local Value = Dependency[2]

            if Element.Type == "Toggle" and Element.Value ~= Value then
                return false
            elseif Element.Type == "Dropdown" then
                if typeof(Element.Value) == "table" then
                    if not Element.Value[Value] then
                        return false
                    end
                elseif Element.Value ~= Value then
                    return false
                end
            end
        end

        return true
    end

    function Funcs:Toggle(Idx, Text, Default, Callback)
        return self:AddToggle(Idx, {
            Text = Text,
            Default = Default == true,
            Callback = Callback
        })
    end

    function Funcs:Slider(Idx, Text, Min, Max, Default, Rounding, Callback)
        return self:AddSlider(Idx, {
            Text = Text,
            Min = Min or 0,
            Max = Max or 100,
            Default = Default or Min or 0,
            Rounding = Rounding or 0,
            Callback = Callback
        })
    end

    function Funcs:Dropdown(Idx, Text, Values, Default, Multi, Callback)
        return self:AddDropdown(Idx, {
            Text = Text,
            Values = Values or {},
            Default = Default,
            Multi = Multi == true,
            Callback = Callback
        })
    end

    function Funcs:Input(Idx, Text, Placeholder, Default, Numeric, Callback)
        return self:AddInput(Idx, {
            Text = Text,
            Placeholder = Placeholder or "",
            Default = Default or "",
            Numeric = Numeric == true,
            Callback = Callback
        })
    end

    function Funcs:Button(Text, Callback)
        return self:AddButton({
            Text = Text,
            Func = Callback
        })
    end

    function Funcs:Keybind(Idx, Text, Default, Mode, Callback)
        local Label = self:AddLabel({ Text = Text, Visible = not Library.IsMobile })
        return Label:AddKeyPicker(Idx, {
            Default = Default or "None",
            Mode = Mode or "Toggle",
            Callback = Callback
        })
    end

    function Funcs:AddRequiredDropdown(Idx, Info)
        Info = Info or {}
        Info.MinSelection = Info.MinSelection or 1
        local Dropdown = self:AddDropdown(Idx, Info)
        return Dropdown
    end


    function Funcs:AddDivider(...)
        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" then
            Text = Params
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 6 + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Text = Text,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Parent = InnerHolder,
            })
        end

        Groupbox:Resize()

        table.insert(Groupbox.Elements, {
            Holder = Holder,
            Type = "Divider",
        })
    end

    function Funcs:AddLabel(...)
        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Center = Params.Center or false
            Data.Size = Params.Size or 14
            Data.Visible = Params.Visible ~= false
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Center = select(3, ...) or false
            Data.Size = 14
            Data.Visible = true
            Data.Idx = select(4, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextXAlignment = (Data.Center or Groupbox.IsKeyTab) and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Parent = Container,
        })

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible
            Library:RefreshElementLayout(Groupbox, TextLabel, Label.Visible)
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            TextLabel.Text = Text

            if Label.DoesWrap then
                local _, Y =
                    Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
                TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)
            end

            Groupbox:Resize()
            DeferredResize(Groupbox)
        end

        if Label.DoesWrap then
            local _, Y =
                Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)

            local Last = TextLabel.AbsoluteSize
            TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                local _, Y =
                    Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
                TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)

                Last = TextLabel.AbsoluteSize
                Groupbox:Resize()
            end)
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        Groupbox:Resize()

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)
        Library:BindComponentLifecycle(Label, Groupbox, Data.Idx and Labels or nil, Data.Idx)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        return Label
    end

    function Funcs:AddStatusPanel(Idx, Info)
        if typeof(Idx) == "table" then
            Info = Idx
            Idx = nil
        end
        Info = Library:Validate(Info or {}, Templates.StatusPanel)

        local Groupbox = self
        local Container = Groupbox.Container
        local maxLogs = math.max(tonumber(Info.MaxLogs) or 5, 1)
        if maxLogs > (tonumber(Library.StatusState.MaxLogs) or 6) then
            Library.StatusState.MaxLogs = maxLogs
        end

        local StatusPanel = {
            Visible = Info.Visible ~= false,
            ShowMetrics = Info.ShowMetrics ~= false,
            ShowLogs = Info.ShowLogs ~= false,
            MaxLogs = maxLogs,
            Idx = Idx,
            Type = "StatusPanel",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(1, 0, 0, 0),
            Visible = StatusPanel.Visible,
            Parent = Container,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            Parent = Holder,
        })

        -- Minimal status card (action only, no title/subtitle)
        local StatusCard = New("Frame", {
            BackgroundColor3 = "MainColor",
            AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = StatusCard,
            })
        )
        Library:AddOutline(StatusCard)
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 9),
            PaddingRight = UDim.new(0, 9),
            PaddingTop = UDim.new(0, 8),
            Parent = StatusCard,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 5),
            Parent = StatusCard,
        })

        local IdleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 26),
            Visible = true,
            Parent = StatusCard,
        })
        New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = Info.IdleAsset or "rbxassetid://96374194428433",
            ImageColor3 = "FontColor",
            ImageTransparency = 0.35,
            Position = UDim2.fromScale(0.5, 0.5),
            ScaleType = Enum.ScaleType.Fit,
            Size = UDim2.fromOffset(22, 22),
            Parent = IdleHolder,
        })

        local ActionRow = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 16),
            Visible = false,
            Parent = StatusCard,
        })

        local DetailLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Text = "",
            TextSize = 13,
            TextTransparency = 0.15,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = ActionRow,
        })
        local TimerLabel = New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0, 52, 0, 16),
            Text = "",
            TextSize = 12,
            TextTransparency = 0.45,
            TextXAlignment = Enum.TextXAlignment.Right,
            Visible = false,
            Parent = ActionRow,
        })

        local TargetLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Text = "",
            TextSize = 12,
            TextTransparency = 0.35,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = false,
            Parent = StatusCard,
        })

        local ProgressHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Visible = false,
            Parent = StatusCard,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 3),
            Parent = ProgressHolder,
        })
        local ProgressTextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = "",
            TextSize = 12,
            TextTransparency = 0.3,
            TextXAlignment = Enum.TextXAlignment.Right,
            Visible = false,
            Parent = ProgressHolder,
        })
        local ProgressBar = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 5),
            Parent = ProgressHolder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = ProgressBar,
        })
        local ProgressFill = New("Frame", {
            BackgroundColor3 = "TabIndicatorColor",
            Size = UDim2.fromScale(0, 1),
            Parent = ProgressBar,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = ProgressFill,
        })

        -- Metrics section (hidden when empty)
        local MetricsSection = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Visible = false,
            Parent = StatusCard,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 5),
            Parent = MetricsSection,
        })
        New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            Parent = MetricsSection,
        })
        local MetricsLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Text = "",
            TextSize = 12,
            TextTransparency = 0.15,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = MetricsSection,
        })

        -- Activity log section (no subtitle, hidden when empty)
        local LogsSection
        local LogLabel
        if StatusPanel.ShowLogs then
            LogsSection = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Visible = false,
                Parent = StatusCard,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 5),
                Parent = LogsSection,
            })
            New("Frame", {
                BackgroundColor3 = "OutlineColor",
                BackgroundTransparency = 0.35,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 1),
                Parent = LogsSection,
            })
            LogLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Text = "",
                TextSize = 12,
                TextTransparency = 0.2,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = LogsSection,
            })
        end

        local cached = {
            Idle = nil,
            Timer = nil,
            Detail = nil,
            Target = nil,
            Progress = nil,
            ProgressText = nil,
            Metrics = nil,
            Logs = nil,
        }

        function StatusPanel:Refresh()
            if Library.Unloaded then
                return
            end

            local state = Library.StatusState
            local stateName = tostring(state.State or "Idle")

            local timerText = state.StartedAt and FormatElapsed(os.clock() - state.StartedAt) or ""
            if cached.Timer ~= timerText then
                cached.Timer = timerText
                TimerLabel.Text = timerText
                TimerLabel.Visible = timerText ~= ""
                DetailLabel.Size = timerText ~= "" and UDim2.new(1, -56, 0, 0) or UDim2.new(1, 0, 0, 0)
            end

            local hasCustomDetail = type(state.Detail) == "string"
                and state.Detail ~= ""
                and state.Detail ~= "Waiting for activity..."
            local hasCustomTask = type(state.Task) == "string"
                and state.Task ~= ""
                and state.Task ~= "Idle"
            local actionText = hasCustomDetail and state.Detail
                or (hasCustomTask and state.Task or "")
            local detailText = EscapeRichText(actionText)
            if cached.Detail ~= detailText then
                cached.Detail = detailText
                DetailLabel.Text = detailText
            end

            local targetText = (type(state.Target) == "string" and state.Target ~= "")
                and ("<b>Target:</b> " .. EscapeRichText(state.Target))
                or ""
            if cached.Target ~= targetText then
                cached.Target = targetText
                TargetLabel.Text = targetText
                TargetLabel.Visible = targetText ~= ""
            end

            if type(state.Progress) == "number" then
                local p = math.clamp(state.Progress, 0, 1)
                if cached.Progress ~= p then
                    cached.Progress = p
                    ProgressFill.Size = UDim2.fromScale(p, 1)
                end
                local pText = state.ProgressText and EscapeRichText(state.ProgressText)
                    or string.format("%d%%", math.floor(p * 100 + 0.5))
                if cached.ProgressText ~= pText then
                    cached.ProgressText = pText
                    ProgressTextLabel.Text = pText
                    ProgressTextLabel.Visible = true
                end
                ProgressHolder.Visible = true
            elseif cached.Progress ~= nil then
                cached.Progress = nil
                cached.ProgressText = nil
                ProgressHolder.Visible = false
            end

            local hasMetrics = false
            if StatusPanel.ShowMetrics then
                local metricLines = {}
                for _, key in state.MetricOrder do
                    local val = state.Metrics[key]
                    if val ~= nil then
                        table.insert(metricLines, string.format(
                            "<b>%s:</b> %s",
                            EscapeRichText(key),
                            EscapeRichText(tostring(val))
                        ))
                    end
                end
                local metricsText = table.concat(metricLines, "\n")
                hasMetrics = metricsText ~= ""
                if cached.Metrics ~= metricsText then
                    cached.Metrics = metricsText
                    MetricsLabel.Text = metricsText
                    MetricsSection.Visible = hasMetrics
                end
            end

            local hasLogs = false
            if StatusPanel.ShowLogs and LogLabel and LogsSection then
                local logLines = {}
                local totalLogs = #state.Logs
                local startIdx = math.max(1, totalLogs - StatusPanel.MaxLogs + 1)
                for i = totalLogs, startIdx, -1 do
                    local entry = state.Logs[i]
                    local lvlColor = LOG_LEVEL_COLORS[entry.Level] or LOG_LEVEL_COLORS.info
                    table.insert(logLines, string.format(
                        "<font color='#808080'>[%s]</font> <font color='%s'>%s</font>",
                        EscapeRichText(entry.Time),
                        lvlColor,
                        EscapeRichText(entry.Text)
                    ))
                end
                local logsText = table.concat(logLines, "\n")
                hasLogs = logsText ~= ""
                if cached.Logs ~= logsText then
                    cached.Logs = logsText
                    LogLabel.Text = logsText
                    LogsSection.Visible = hasLogs
                end
            end

            local isIdle = stateName == "Idle"
                and actionText == ""
                and targetText == ""
                and type(state.Progress) ~= "number"
                and timerText == ""
                and not hasMetrics
                and not hasLogs
            if cached.Idle ~= isIdle then
                cached.Idle = isIdle
                IdleHolder.Visible = isIdle
            end
            ActionRow.Visible = (not isIdle) and (actionText ~= "" or timerText ~= "" or stateName ~= "Idle")
        end

        function StatusPanel:SetVisible(Visible: boolean)
            StatusPanel.Visible = Visible
            Library:RefreshElementLayout(Groupbox, Holder, StatusPanel.Visible)
        end

        local lastHeight = -1
        Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            local h = math.floor(Holder.AbsoluteSize.Y)
            if h ~= lastHeight then
                lastHeight = h
                Groupbox:Resize()
            end
        end)

        StatusPanel.Holder = Holder
        StatusPanel._DestroyExtra = function()
            Library:RemoveArrayItem(Library.StatusPanels, StatusPanel)
        end

        table.insert(Library.StatusPanels, StatusPanel)
        table.insert(Groupbox.Elements, StatusPanel)
        Library:BindComponentLifecycle(StatusPanel, Groupbox, nil, nil)

        StatusPanel:Refresh()
        ensureStatusClock()
        Groupbox:Resize()

        return StatusPanel
    end

    function Funcs:AddButton(...)
        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = Params.Visible ~= false
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Tween = nil,
            Type = "Button",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 9),
            Parent = Holder,
        })

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor",
                Size = UDim2.fromScale(1, 1),
                Text = Button.Text,
                TextSize = 14,
                TextTransparency = 0.4,
                Visible = Button.Visible,
                Parent = Holder,
            })

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0,
                Parent = Base,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Base,
                })
            )

            return Base, Stroke
        end

        local function InitEvents(Button)
            Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    TextTransparency = 0,
                })
                Button.Tween:Play()
            end)
            Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    TextTransparency = 0.4,
                })
                Button.Tween:Play()
            end)

            Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    Button.Base.Text = "Confirm?"
                    Button.Base.TextColor3 = Color3.fromRGB(0, 255, 0)
                    Library.Registry[Button.Base].TextColor3 = function() return Color3.fromRGB(0, 255, 0) end

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 1.5)

                    Button.Base.Text = Button.Text
                    Button.Base.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Base].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    task.wait()
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end)
        end

        local function InitButtonObject(Target, VisibleTarget)
            function Target:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(Target.Tween)

                Target.Base.BackgroundColor3 = Target.Disabled and Library.Scheme.BackgroundColor
                    or Library.Scheme.MainColor
                Target.Base.TextTransparency = Target.Disabled and 0.8 or 0.4
                Target.Stroke.Transparency = Target.Disabled and 0.5 or 0

                Library.Registry[Target.Base].BackgroundColor3 = Target.Disabled and "BackgroundColor"
                    or "MainColor"
            end

            function Target:SetDisabled(Disabled: boolean)
                Target.Disabled = Disabled

                if Target.TooltipTable then
                    Target.TooltipTable.Disabled = Target.Disabled
                end

                Target.Base.Active = not Target.Disabled
                Target:UpdateColors()
            end

            function Target:SetVisible(Visible: boolean)
                Target.Visible = Visible
                Library:RefreshElementLayout(Groupbox, VisibleTarget, Target.Visible)
            end

            function Target:SetText(Text: string)
                Target.Text = Text
                Target.Base.Text = Text
            end

            if typeof(Target.Tooltip) == "string" or typeof(Target.DisabledTooltip) == "string" then
                Target.TooltipTable = Library:AddTooltip(Target.Tooltip, Target.DisabledTooltip, Target.Base)
                Target.TooltipTable.Disabled = Target.Disabled
            end

            if Target.Risky then
                Target.Base.TextColor3 = Library.Scheme.RedColor
                Library.Registry[Target.Base].TextColor3 = "RedColor"
            end

            Target:UpdateColors()
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)
        InitButtonObject(Button, Holder)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)
            InitButtonObject(SubButton, SubButton.Base)

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            return SubButton
        end

        Groupbox:Resize()

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)
        Button._DestroyExtra = function()
            if Button.SubButton and Button.SubButton.TooltipTable and type(Button.SubButton.TooltipTable.Destroy) == "function" then
                Button.SubButton.TooltipTable:Destroy()
            end
        end
        Library:BindComponentLifecycle(Button, Groupbox, Info.Idx and Buttons or nil, Info.Idx)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        return Button
    end

    local function BuildToggleElement(Groupbox, Idx, Info, UseCheckbox)
        Info = Library:Validate(Info, Templates.Toggle)

        local Container = Groupbox.Container

        local Toggle = {
            Text = Info.Text,
            Value = Info.Default,
            Default = Info.Default,
            InteractionCooldown = tonumber(Info.InteractionCooldown),
            LastUserInteractionTick = 0,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            ChangedCallbacks = Library:CreateListenerList(Info.Changed),

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Addons = {},

            Type = "Toggle",
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UseCheckbox and UDim2.fromOffset(26, 0) or nil,
            Size = UseCheckbox and UDim2.new(1, -26, 1, 0) or UDim2.new(1, -40, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        if UseCheckbox then
            local Checkbox = New("Frame", {
                BackgroundColor3 = "MainColor",
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )

            local CheckboxStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = New("ImageLabel", {
                Image = CheckIcon.Url,
                ImageColor3 = "FontColor",
                ImageRectOffset = CheckIcon.ImageRectOffset,
                ImageRectSize = CheckIcon.ImageRectSize,
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function Toggle:Display()
                if Library.Unloaded then
                    return
                end

                CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

                if Toggle.Disabled then
                    Label.TextTransparency = 0.8
                    CheckImage.ImageTransparency = Toggle.Value and 0.8 or 1

                    Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                    Library.Registry[Checkbox].BackgroundColor3 = "BackgroundColor"

                    return
                end

                TweenService:Create(Label, Library.TweenInfo, {
                    TextTransparency = Toggle.Value and 0 or 0.4,
                }):Play()
                TweenService:Create(CheckImage, Library.TweenInfo, {
                    ImageTransparency = Toggle.Value and 0 or 1,
                }):Play()

                Checkbox.BackgroundColor3 = Library.Scheme.MainColor
                Library.Registry[Checkbox].BackgroundColor3 = "MainColor"
            end
        else
            local Switch = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromOffset(32, 18),
                Parent = Button,
            })
            New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = Switch,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = Switch,
            })
            local SwitchStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = Switch,
            })

            local Ball = New("Frame", {
                BackgroundColor3 = "FontColor",
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Switch,
            })
            New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = Ball,
            })

            function Toggle:Display()
                if Library.Unloaded then
                    return
                end

                local Offset = Toggle.Value and 1 or 0

                Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
                SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

                Switch.BackgroundColor3 = Toggle.Value and Library.Scheme.ToggleColor or Library.Scheme.MainColor
                SwitchStroke.Color = Toggle.Value and Library.Scheme.ToggleColor or Library.Scheme.OutlineColor

                Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "ToggleColor" or "MainColor"
                Library.Registry[SwitchStroke].Color = Toggle.Value and "ToggleColor" or "OutlineColor"

                if Toggle.Disabled then
                    Label.TextTransparency = 0.8
                    Ball.AnchorPoint = Vector2.new(Offset, 0)
                    Ball.Position = UDim2.fromScale(Offset, 0)

                    Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                    Library.Registry[Ball].BackgroundColor3 = function()
                        return Library:GetDarkerColor(Library.Scheme.FontColor)
                    end

                    return
                end

                TweenService:Create(Label, Library.TweenInfo, {
                    TextTransparency = Toggle.Value and 0 or 0.4,
                }):Play()
                TweenService:Create(Ball, Library.TweenInfo, {
                    AnchorPoint = Vector2.new(Offset, 0),
                    Position = UDim2.fromScale(Offset, 0),
                }):Play()

                Ball.BackgroundColor3 = Library.Scheme.FontColor
                Library.Registry[Ball].BackgroundColor3 = "FontColor"
            end
        end

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
            return Library:AddListener(Toggle.ChangedCallbacks, Func)
        end

        function Toggle:SetValue(Value)
            if Toggle.Disabled then
                return
            end

            if Toggle.Value == Value then
                return
            end

            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            Library:UpdateDependencyBoxes()
            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:DispatchListeners(Toggle.ChangedCallbacks, Toggle.Value)

            Library:EmitOptionChanged(Idx, Toggle.Value)
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon:Update()
                end
            end

            Button.Active = not Toggle.Disabled
            Toggle:Display()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible
            Library:RefreshElementLayout(Groupbox, Button, Toggle.Visible)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        function Toggle:SetInteractionCooldown(Cooldown: number?)
            Toggle.InteractionCooldown = tonumber(Cooldown)
        end

        Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            local cooldown = Toggle.InteractionCooldown
            if cooldown == nil then
                cooldown = Library.ToggleInteractionCooldown
            end
            cooldown = math.max(tonumber(cooldown) or 0, 0)
            local now = os.clock()
            if cooldown > 0 and (now - (Toggle.LastUserInteractionTick or 0)) < cooldown then
                return
            end
            Toggle.LastUserInteractionTick = now

            Toggle:SetValue(not Toggle.Value)
        end)

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)
        Library:BindComponentLifecycle(Toggle, Groupbox, Toggles, Idx)

        Toggles[Idx] = Toggle

        return Toggle
    end

    function Funcs:AddCheckbox(Idx, Info)
        return BuildToggleElement(self, Idx, Info, true)
    end

    function Funcs:AddToggle(Idx, Info)
        return BuildToggleElement(self, Idx, Info, Library.ForceCheckbox == true)
    end

    function Funcs:AddInput(Idx, Info)
        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Text = Info.Text,
            Value = Info.Default,
            Default = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            DigitsOnly = Info.DigitsOnly == true,
            Compact = Info.Compact == true,
            BoxWidth = tonumber(Info.BoxWidth) or 64,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            TextXAlignment = Info.TextXAlignment,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            ChangedCallbacks = Library:CreateListenerList(Info.Changed),
            Committed = Info.Committed,
            CommittedCallbacks = Library:CreateListenerList(Info.Committed),
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 39),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextScaled = true,
            TextXAlignment = Info.TextXAlignment or Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
        end

        function Input:RefreshLayout()
            local hasLabel = type(Input.Text) == "string" and Input.Text ~= ""
            if Input.Compact and hasLabel then
                Holder.Size = UDim2.new(1, 0, 0, 21)
                Label.Visible = true
                Label.Size = UDim2.new(1, -Input.BoxWidth - 8, 1, 0)
                Box.AnchorPoint = Vector2.new(1, 0)
                Box.Position = UDim2.fromScale(1, 0)
                Box.Size = UDim2.new(0, Input.BoxWidth, 0, 21)
                Box.TextXAlignment = Enum.TextXAlignment.Center
            else
                Holder.Size = UDim2.new(1, 0, 0, hasLabel and 39 or 21)
                Label.Visible = hasLabel
                Label.Size = UDim2.new(1, 0, 0, 14)
                Box.AnchorPoint = hasLabel and Vector2.new(0, 1) or Vector2.new(0, 0)
                Box.Position = hasLabel and UDim2.fromScale(0, 1) or UDim2.fromOffset(0, 0)
                Box.Size = UDim2.new(1, 0, 0, 21)
                Box.TextXAlignment = Input.TextXAlignment or Enum.TextXAlignment.Left
            end
            Library:RefreshElementLayout(Groupbox)
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
            return Library:AddListener(Input.ChangedCallbacks, Func)
        end

        function Input:OnValueCommitted(Func)
            Input.Committed = Func
            return Library:AddListener(Input.CommittedCallbacks, Func)
        end

        function Input:SetValue(Text)
            Text = tostring(Text or "")
            if Input.DigitsOnly then
                Text = Text:gsub("%D", "")
            end

            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #Text > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            if typeof(Input.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Input.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            local Changed = Text ~= Input.Value
            Input.Value = Text
            Box.Text = Text

            if not Changed or Input.Disabled then
                return
            end

            Library:SafeCallback(Input.Callback, Input.Value)
            Library:DispatchListeners(Input.ChangedCallbacks, Input.Value)
            Library:EmitOptionChanged(Idx, Input.Value)
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible
            Library:RefreshElementLayout(Groupbox, Holder, Input.Visible)
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
            Input:RefreshLayout()
        end

        if Input.Finished then
            if Input.DigitsOnly or Info.MaxLength then
                Box:GetPropertyChangedSignal("Text"):Connect(function()
                    local filtered = Box.Text
                    if Input.DigitsOnly then
                        filtered = filtered:gsub("%D", "")
                    end
                    if Info.MaxLength and #filtered > Info.MaxLength then
                        filtered = filtered:sub(1, Info.MaxLength)
                    end
                    if filtered ~= Box.Text then
                        Box.Text = filtered
                    end
                end)
            end

            Box.FocusLost:Connect(function(Enter)
                if not Enter then
                    if Input.ClearTextOnBlur then
                        Box.Text = Input.Value
                    end

                    return
                end

                Input:SetValue(Box.Text)
                Library:DispatchListeners(Input.CommittedCallbacks, Input.Value)
            end)
        else
            Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end
                
                Input:SetValue(Box.Text)
            end)
            Box.FocusLost:Connect(function()
                if Box.Text ~= Input.Value then
                    Input:SetValue(Box.Text)
                end
                Library:DispatchListeners(Input.CommittedCallbacks, Input.Value)
            end)
        end

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        Input:RefreshLayout()

        Input.Holder = Holder
        table.insert(Groupbox.Elements, Input)
        Library:BindComponentLifecycle(Input, Groupbox, Options, Idx)

        if typeof(Input.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Input.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end
        
        Options[Idx] = Input

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Text = Info.Text,
            Value = Info.Default,
            Default = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            HideMax = Info.HideMax,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            -- Integer step
            Increment = Info.Increment ~= nil and Info.Increment or (Info.Rounding == 0 and 1 or nil),

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            ChangedCallbacks = Library:CreateListenerList(Info.Changed),
            Committed = Info.Committed,
            CommittedCallbacks = Library:CreateListenerList(Info.Committed),

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Compact and 15 or 33),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Text = Slider.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 15),
            Text = "",
            Parent = Holder,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Bar,
        })

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            ZIndex = 2,
            Parent = Bar,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
            Color = "DarkColor",
            LineJoinMode = Enum.LineJoinMode.Miter,
            Parent = DisplayLabel,
        })

        local Fill = New("Frame", {
            BackgroundColor3 = "SliderColor",
            Size = UDim2.fromScale(0.5, 1),
            Parent = Bar,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Bar,
            })
        )

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Fill,
            })
        )

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.SliderColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "SliderColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                local DisplayValue = FormatSliderDisplayValue(Slider.Value)
                local DisplayMax = FormatSliderDisplayValue(Slider.Max)

                if Info.Compact then
                    DisplayLabel.Text =
                        string.format("%s %s%s%s", Slider.Text, Slider.Prefix, DisplayValue, Slider.Suffix)
                elseif Slider.HideMax then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, DisplayValue, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s/%s%s%s",
                        Slider.Prefix,
                        DisplayValue,
                        Slider.Suffix,
                        Slider.Prefix,
                        DisplayMax,
                        Slider.Suffix
                    )
                end
            end

            local X = (Slider.Max > Slider.Min) and (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min) or 0
            Fill.Size = UDim2.fromScale(X, 1)
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
            return Library:AddListener(Slider.ChangedCallbacks, Func)
        end

        function Slider:OnReleased(Func)
            Slider.Released = Func
            return Library:AddListener(Slider.CommittedCallbacks, Func)
        end

        function Slider:OnValueCommitted(Func)
            Slider.Committed = Func
            return Library:AddListener(Slider.CommittedCallbacks, Func)
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value))
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max))
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:SetValue(Num)
            if Slider.Disabled then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)
            if Slider.Increment and Slider.Increment > 0 then
                Num = math.round((Num - Slider.Min) / Slider.Increment) * Slider.Increment + Slider.Min
                Num = math.clamp(Num, Slider.Min, Slider.Max)
            end

            if Slider.Rounding and Slider.Rounding > 0 then
                local p = 10 ^ Slider.Rounding
                Num = math.round(Num * p) / p
            end

            if Num == Slider.Value then
                return
            end

            Slider.Value = Num
            Slider:Display()

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:DispatchListeners(Slider.ChangedCallbacks, Slider.Value)

            Library:EmitOptionChanged(Idx, Slider.Value)
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible
            Library:RefreshElementLayout(Groupbox, Holder, Slider.Visible)
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        Bar.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) or Slider.Disabled then
                return
            end

            local Tab = Library:GetContextTab(Slider)
            local DragChanged = false
            local function ApplyMouseValue()
                local OldValue = Slider.Value
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local RawValue = Slider.Min + ((Slider.Max - Slider.Min) * Scale)
                Slider:SetValue(RawValue)
                if Slider.Value ~= OldValue then
                    DragChanged = true
                end
            end
            if Tab and Tab.Sides then
                for _, Side in Tab.Sides do
                    Side.ScrollingEnabled = false
                end
            end

            ApplyMouseValue()

            while IsDragInput(Input) do
                ApplyMouseValue()

                task.wait()
            end

            if Tab and Tab.Sides then
                for _, Side in Tab.Sides do
                    Side.ScrollingEnabled = true
                end
            end

            if DragChanged then
                Library:DispatchListeners(Slider.CommittedCallbacks, Slider.Value)
            end
        end)

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        Groupbox:Resize()

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)
        Library:BindComponentLifecycle(Slider, Groupbox, Options, Idx)

        Options[Idx] = Slider

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Text = typeof(Info.Text) == "string" and Info.Text or nil,
            Value = Info.Multi and {} or nil,
            Default = Info.Default,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            Multi = Info.Multi,
            PendingValue = nil,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            ChangedCallbacks = Library:CreateListenerList(Info.Changed),

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Dropdown",
        }

        local MenuTable

        local hasInitialLabel = type(Dropdown.Text) == "string" and Dropdown.Text ~= ""

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, hasInitialLabel and 39 or 21),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Dropdown.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = hasInitialLabel,
            ZIndex = 3,
            Parent = Holder,
        })

        local Display = New("TextButton", {
            Active = not Dropdown.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "---",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = Display,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Display,
        })

        if Library.CornerRadiusDropdown == true then
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Display,
                })
            )
        end

        -- Connected menu

        local ArrowImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Image = ArrowIcon.Url,
            ImageColor3 = "FontColor",
            ImageRectOffset = ArrowIcon.ImageRectOffset,
            ImageRectSize = ArrowIcon.ImageRectSize,
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = Display,
        })

        Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if MenuTable then
                Dropdown:RecalculateListSize()
            end
        end)

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, -12, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = Display,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })
        end

        MenuTable = Library:AddContextMenu(
            Holder,
            function()
                return UDim2.new(1, 0, 0, 0)
            end,
            function()
                return { 0, Holder.Size.Y.Offset + 1 }
            end,
            2,
            function(Active: boolean)
                Display.TextTransparency = (Active and SearchBox) and 1 or 0
                TweenService:Create(ArrowImage, Library.TweenInfo, {
                    ImageTransparency = Active and 0 or 0.5,
                    Rotation = Active and 180 or 0,
                }):Play()
                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end
            end,
            true
        )
        Dropdown.Menu = MenuTable

        function Dropdown:RecalculateListSize(Count)
            local Y = math.clamp((Count or #Dropdown.Values) * 21, 0, Info.MaxVisibleDropdownItems * 21)

            MenuTable:SetSize(function()
                return UDim2.new(1, 0, 0, Y)
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            Display.TextTransparency = Dropdown.Disabled and 0.8 or 0
            ArrowImage.ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.5
        end

        function Dropdown:RefreshLayout()
            local hasLabel = type(Dropdown.Text) == "string" and Dropdown.Text ~= ""
            Holder.Size = UDim2.new(1, 0, 0, hasLabel and 39 or 21)
            Label.Text = hasLabel and Dropdown.Text or ""
            Label.Visible = hasLabel
            Library:RefreshElementLayout(Groupbox, Holder, Dropdown.Visible)
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""

            if Info.Multi then
                for _, Value in Dropdown.Values do
                    if Dropdown.Value[Value] then
                        Str = Str
                            .. (Info.FormatDisplayValue and tostring(Info.FormatDisplayValue(Value)) or tostring(Value))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                Str = Dropdown.Value and tostring(Dropdown.Value) or ""
                if Str ~= "" and Info.FormatDisplayValue then
                    Str = tostring(Info.FormatDisplayValue(Str))
                end
            end

            if #Str > 25 then
                Str = Str:sub(1, 22) .. "..."
            end

            Display.Text = (Str == "" and "---" or Str)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
            return Library:AddListener(Dropdown.ChangedCallbacks, Func)
        end

        function Dropdown:GetActiveValues()
            if Info.Multi then
                local Table = {}

                for Value, _ in Dropdown.Value do
                    table.insert(Table, Value)
                end

                return Table
            end

            return Dropdown.Value and { Dropdown.Value } or {}
        end

        function Dropdown:GetSelectionMap()
            if Info.Multi then
                return table.clone(Dropdown.Value or {})
            end

            if Dropdown.Value == nil then
                return {}
            end

            return { [Dropdown.Value] = true }
        end

        function Dropdown:GetSelectionList()
            return Dropdown:GetActiveValues()
        end

        function Dropdown:GetSelectedCount()
            if Info.Multi then
                local count = 0
                for _, enabled in Dropdown.Value or {} do
                    if enabled then
                        count += 1
                    end
                end
                return count
            end

            return Dropdown.Value ~= nil and 1 or 0
        end

        function Dropdown:HasSelection()
            return Dropdown:GetSelectedCount() > 0
        end

        function Dropdown:IsSelectionValid()
            if Info.Multi then
                for value, enabled in Dropdown.Value or {} do
                    if enabled and not table.find(Dropdown.Values, value) then
                        return false
                    end
                end
                return true
            end

            return Dropdown.Value == nil or table.find(Dropdown.Values, Dropdown.Value) ~= nil
        end

        function Dropdown:SetSelectionMap(SelectionMap)
            if type(SelectionMap) ~= "table" then
                Dropdown:SetValue(Info.Multi and {} or nil)
                return
            end

            if Info.Multi then
                Dropdown:SetValue(SelectionMap)
                return
            end

            for value, enabled in SelectionMap do
                if enabled then
                    Dropdown:SetValue(value)
                    return
                end
            end

            Dropdown:SetValue(nil)
        end

        function Dropdown:SetSelectionList(SelectionList)
            if type(SelectionList) ~= "table" then
                Dropdown:SetValue(Info.Multi and {} or nil)
                return
            end

            if Info.Multi then
                local map = {}
                for _, value in SelectionList do
                    map[value] = true
                end
                Dropdown:SetValue(map)
                return
            end

            Dropdown:SetValue(SelectionList[1])
        end

        function Dropdown:SetSelection(Selection)
            if Selection == nil then
                Dropdown:ClearSelection()
                return
            end

            if type(Selection) ~= "table" then
                if Info.Multi then
                    Dropdown:SetSelectionList({ Selection })
                else
                    Dropdown:SetValue(Selection)
                end
                return
            end

            local hasBooleanValues = false
            for _, value in Selection do
                if typeof(value) == "boolean" then
                    hasBooleanValues = true
                    break
                end
            end

            if hasBooleanValues then
                Dropdown:SetSelectionMap(Selection)
            else
                Dropdown:SetSelectionList(Selection)
            end
        end

        function Dropdown:ClearSelection()
            Dropdown:SetValue(Info.Multi and {} or nil)
        end

        local DropdownButtons = {}
        function Dropdown:BuildDropdownList()
            local Values = type(Dropdown.Values) == "table" and Dropdown.Values or {}
            local DisabledValues = type(Dropdown.DisabledValues) == "table" and Dropdown.DisabledValues or {}

            for Button, _ in DropdownButtons do
                if Button and typeof(Button) == "Instance" and Button.Parent then
                    Button:Destroy()
                end
            end
            table.clear(DropdownButtons)

            local Count = 0
            for _, Value in Values do
                local FormattedValue = tostring(Info.FormatListValue and Info.FormatListValue(Value) or Value)
                if SearchBox and not FormattedValue:lower():find(SearchBox.Text:lower(), 1, true) then
                    continue
                end

                Count += 1

                local IsDisabled = table.find(DisabledValues, Value)
                local Table = {}

                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    LayoutOrder = IsDisabled and 1 or 0,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = FormattedValue,
                    TextSize = 14,
                    TextTransparency = 0.5,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = MenuTable.Menu,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    Parent = Button,
                })

                local Selected

                function Table:UpdateButton()
                    if Info.Multi then
                        Selected = Dropdown.Value[Value]
                    else
                        Selected = Dropdown.Value == Value
                    end

                    Button.BackgroundTransparency = Selected and 0 or 1
                    Button.TextTransparency = IsDisabled and 0.8 or Selected and 0 or 0.5
                end

                if not IsDisabled then
                    Button.MouseButton1Click:Connect(function()
                        local Try = not Selected

                        local activeCount = 0
                        if Info.Multi then
                            for _, v in Dropdown.Value do if v then activeCount += 1 end end
                        else
                            activeCount = Dropdown.Value ~= nil and 1 or 0
                        end
                        local minSel = Info.MinSelection or (Info.AllowNull == false and 1 or 0)

                        if not (activeCount <= minSel and not Try) then
                            Selected = Try
                            if Info.Multi then
                                Dropdown.Value[Value] = Selected and true or nil
                            else
                                Dropdown.Value = Selected and Value or nil
                            end

                            for _, OtherButton in DropdownButtons do
                                OtherButton:UpdateButton()
                            end
                        end

                        Dropdown:Display()

                        Library:UpdateDependencyBoxes()
                        Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                        Library:DispatchListeners(Dropdown.ChangedCallbacks, Dropdown.Value)

                        Library:EmitOptionChanged(Idx, Dropdown.Value)
                    end)
                end

                Table:UpdateButton()

                DropdownButtons[Button] = Table
            end

            Dropdown:Display()
            Dropdown:RecalculateListSize(Count)
        end

        local function TryApplyPendingValue()
            if Dropdown.PendingValue == nil then
                return
            end

            local pending = Dropdown.PendingValue
            Dropdown.PendingValue = nil
            Dropdown:SetValue(pending)
        end

        function Dropdown:SetValue(Value)
            local fullyApplied = true
            local oldValue = Info.Multi and table.clone(Dropdown.Value or {}) or Dropdown.Value

            if Info.Multi then
                local Table = {}
                local requestedCount = 0
                local appliedCount = 0

                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        requestedCount += 1
                        if table.find(Dropdown.Values, Active) then
                            appliedCount += 1
                        end
                        Table[Active] = true
                    elseif Active and table.find(Dropdown.Values, Val) then
                        requestedCount += 1
                        appliedCount += 1
                        Table[Val] = true
                    elseif Active then
                        requestedCount += 1
                    end
                end

                fullyApplied = requestedCount == appliedCount
                Dropdown.Value = Table
            else
                if table.find(Dropdown.Values, Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                else
                    fullyApplied = false
                end
            end

            Dropdown.PendingValue = if fullyApplied then nil else Value
            local changed
            if Info.Multi then
                changed = not Library:ShallowMapEquals(oldValue, Dropdown.Value)
            else
                changed = oldValue ~= Dropdown.Value
            end

            Dropdown:Display()
            for _, Button in DropdownButtons do
                Button:UpdateButton()
            end

            if changed and not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
                Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                Library:DispatchListeners(Dropdown.ChangedCallbacks, Dropdown.Value)
                Library:EmitOptionChanged(Idx, Dropdown.Value)
            end
        end

        function Dropdown:SetValues(Values, PreserveSelection)
            local previousValue = nil
            if PreserveSelection then
                previousValue = Info.Multi and table.clone(Dropdown.Value or {}) or Dropdown.Value
            end

            Dropdown.Values = type(Values) == "table" and Values or {}
            Dropdown:BuildDropdownList()
            if PreserveSelection then
                Dropdown:SetValue(previousValue)
            else
                TryApplyPendingValue()
            end
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) == "table" then
                for _, val in Values do
                    table.insert(Dropdown.Values, val)
                end
            elseif typeof(Values) == "string" then
                table.insert(Dropdown.Values, Values)
            else
                return
            end

            Dropdown:BuildDropdownList()
            TryApplyPendingValue()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in DisabledValues do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            Display.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible
            Library:RefreshElementLayout(Groupbox, Holder, Dropdown.Visible)
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Dropdown:RefreshLayout()
        end

        Display.MouseButton1Click:Connect(function()
            if Dropdown.Disabled then
                return
            end

            MenuTable:Toggle()
        end)

        local searchDebounceThread = nil
        if SearchBox then
            SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                if searchDebounceThread then
                    pcall(task.cancel, searchDebounceThread)
                    searchDebounceThread = nil
                end
                searchDebounceThread = task.delay(0.12, function()
                    searchDebounceThread = nil
                    if not Dropdown.Destroyed and not Library.Unloaded then
                        Dropdown:BuildDropdownList()
                    end
                end)
            end)
        end

        local Defaults = {}
        if typeof(Info.Default) == "string" then
            local Index = table.find(Dropdown.Values, Info.Default)
            if Index then
                table.insert(Defaults, Index)
            end
        elseif typeof(Info.Default) == "table" then
            for _, Value in next, Info.Default do
                local Index = table.find(Dropdown.Values, Value)
                if Index then
                    table.insert(Defaults, Index)
                end
            end
        elseif Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default)
        end

        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index]
                end

                if not Info.Multi then
                    break
                end
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, Display)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        Dropdown:RefreshLayout()

        Dropdown.Holder = Holder
        table.insert(Groupbox.Elements, Dropdown)
        Dropdown._DestroyExtra = function()
            if searchDebounceThread then
                pcall(task.cancel, searchDebounceThread)
                searchDebounceThread = nil
            end
        end
        Library:BindComponentLifecycle(Dropdown, Groupbox, Options, Idx)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        function Dropdown:SetPendingValue(Value)
            Dropdown.PendingValue = Value
            TryApplyPendingValue()
        end

        return Dropdown
    end


    function Funcs:AddViewport(Idx, Info)
        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local Viewport = {
            Object = ViewportObject,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        assert(
            typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
            "Instance must be a BasePart or Model."
        )

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 2
            local ModelPosition = Viewport.Object:GetPivot().Position

            Viewport.Camera.CFrame =
                CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
        end

        local Holder, Box = CreateMediaBox(Container, Info.Height, Viewport.Visible)

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })

        ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            local Tab = Library:GetContextTab(Groupbox)
            if Tab and Tab.Sides then
                for _, Side in Tab.Sides do
                    Side.ScrollingEnabled = false
                end
            end
        end)

        ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            local Tab = Library:GetContextTab(Groupbox)
            if Tab and Tab.Sides then
                for _, Side in Tab.Sides do
                    Side.ScrollingEnabled = true
                end
            end
        end)

        ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                Dragging = true
                LastMousePos = input.Position
            elseif input.UserInputType == Enum.UserInputType.Touch and not Pinching then
                Dragging = true
                LastMousePos = input.Position
            end
        end)

        local viewportGroup = "Viewport:" .. tostring(Idx)
        Library:ConnectSignalGroup(viewportGroup, UserInputService.InputEnded, function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                Dragging = false
            elseif input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end)

        Library:ConnectSignalGroup(viewportGroup, UserInputService.InputChanged, function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                local Position = Viewport.Object:GetPivot().Position
                local Camera = Viewport.Camera

                local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -MouseDelta.X * 0.01)
                Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

                local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, -MouseDelta.Y * 0.01)
                local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

                if PitchedCFrame.UpVector.Y > 0.1 then
                    Camera.CFrame = PitchedCFrame
                end
            end
        end)

        ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                local ZoomAmount = input.Position.Z * 2
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * ZoomAmount
            end
        end)

        Library:ConnectSignalGroup(viewportGroup, UserInputService.TouchPinch, function(touchPositions, scale, velocity, state)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * delta
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end)

        Viewport.Object.Parent = ViewportFrame
        if Viewport.AutoFocus then
            FocusCamera()
        end

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
            Viewport.Object.Parent = ViewportFrame

            Groupbox:Resize()
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible
            Library:RefreshElementLayout(Groupbox, Holder, Viewport.Visible)
        end

        Groupbox:Resize()

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)
        Viewport._DestroyExtra = function()
            Library:DisconnectSignalGroup(viewportGroup)
            if Viewport.Object then
                Viewport.Object.Parent = nil
            end
        end
        Library:BindComponentLifecycle(Viewport, Groupbox, Options, Idx)

        Options[Idx] = Viewport

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder, Box = CreateMediaBox(Container, Info.Height, Image.Visible, Image.BackgroundTransparency)

        local ImageProperties = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = Image.Image,
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ImageRectOffset = Image.RectOffset,
            ImageRectSize = Image.RectSize,
            ScaleType = Image.ScaleType,
            Parent = Box,
        }

        local Icon = Library:GetCustomIcon(ImageProperties.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        ImageProperties.Image = Icon.Url

        local ImageLabel = New("ImageLabel", ImageProperties)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            NewImage = Icon.Url
            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            ImageLabel.Image = NewImage
            Image.Image = NewImage
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible
            Library:RefreshElementLayout(Groupbox, Holder, Image.Visible)
        end

        Groupbox:Resize()

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)
        Library:BindComponentLifecycle(Image, Groupbox, Options, Idx)

        Options[Idx] = Image

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder, Box = CreateMediaBox(Container, Info.Height, Video.Visible)

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible
            Library:RefreshElementLayout(Groupbox, Holder, Video.Visible)
        end

        Groupbox:Resize()

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)
        Library:BindComponentLifecycle(Video, Groupbox, Options, Idx)

        Options[Idx] = Video

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        Groupbox:Resize()

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Passthrough:SetInstance(Object: Instance)
            assert(Object, "Instance must be provided.")
            assert(
                typeof(Object) == "Instance" and Object:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Object
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible
            Library:RefreshElementLayout(Groupbox, Holder, Passthrough.Visible)
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)
        Passthrough._DestroyExtra = function()
            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end
        end
        Library:BindComponentLifecycle(Passthrough, Groupbox, Options, Idx)

        Options[Idx] = Passthrough

        return Passthrough
    end

    function Funcs:AddDependencyBox()
        local Groupbox = self
        local Container = Groupbox.Container

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Visible = false,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Visible = false,
            Dependencies = {},

            Groupbox = Groupbox,
            Window = Groupbox.Window,
            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {},
        }

        function Depbox:Resize()
            Groupbox:Resize()
        end

        DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if Depbox.Visible and not Library:IsSearchActive(Depbox) then
                Depbox:Resize()
            end
        end)

        function Depbox:Update(CancelSearch)
            if not AreDependenciesMet(Depbox.Dependencies) then
                DepboxContainer.Visible = false
                Depbox.Visible = false
                return
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not Library:IsSearchActive(Depbox) then
                task.defer(function()
                    Depbox:Resize()
                end)
            elseif not CancelSearch then
                Library:RefreshSearch(Depbox)
            end
        end

        function Depbox:SetupDependencies(Dependencies)
            ValidateDependencies(Dependencies)
            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            Depbox:Resize()
        end)

        setmetatable(Depbox, BaseGroupbox)

        function Depbox:Destroy()
            if Depbox.Destroyed then
                return
            end

            Depbox.Destroyed = true
            Library:DestroyCollection(Depbox.DependencyBoxes)
            Library:DestroyCollection(Depbox.Elements)
            Library:RemoveArrayItem(Groupbox.DependencyBoxes, Depbox)
            Library:RemoveArrayItem(Library.DependencyBoxes, Depbox)
            if Depbox.Holder and Depbox.Holder.Parent then
                Depbox.Holder:Destroy()
            end
            Groupbox:Resize()
        end

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer

        do
            DepGroupboxContainer = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.new(1, 0, 0, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Groupbox = Groupbox,
            Window = Groupbox.Window,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            Groupbox:Resize()
        end

        function DepGroupbox:Update(CancelSearch)
            if not AreDependenciesMet(DepGroupbox.Dependencies) then
                DepGroupboxContainer.Visible = false
                DepGroupbox.Visible = false
                return
            end

            DepGroupbox.Visible = true
            if not Library:IsSearchActive(DepGroupbox) then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                Library:RefreshSearch(DepGroupbox)
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            ValidateDependencies(Dependencies)
            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        function DepGroupbox:Destroy()
            if DepGroupbox.Destroyed then
                return
            end

            DepGroupbox.Destroyed = true
            Library:DestroyCollection(DepGroupbox.DependencyBoxes)
            Library:DestroyCollection(DepGroupbox.Elements)
            Library:RemoveArrayItem(Tab.DependencyGroupboxes, DepGroupbox)
            Library:RemoveArrayItem(Library.DependencyBoxes, DepGroupbox)
            if DepGroupbox.Holder and DepGroupbox.Holder.Parent then
                DepGroupbox.Holder:Destroy()
            end
            Groupbox:Resize()
        end

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox)

        return DepGroupbox
    end

    function Funcs:MakeCollapsible(StartCollapsed: boolean?, HideDivider: boolean?)
        local Holder = self.Holder
        local Container = self.Container

        if StartCollapsed == nil then
            StartCollapsed = Library.CollapsibleStartCollapsed
        end

        self.Collapsed = false

        self.HideDivider = HideDivider == nil and true or HideDivider

        local DividerLine = Holder:FindFirstChild("DividerLine")
        if not DividerLine then
            for _, Child in Holder:GetChildren() do
                if Child:IsA("Frame") and Child.Position == UDim2.fromOffset(0, 34) and Child.Size == UDim2.new(1, 0, 0, 1) then
                    DividerLine = Child
                    break
                end
            end
        end

        local Arrow = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Image = ArrowDownIcon.Url,
            ImageColor3 = "FontColor",
            ImageRectOffset = ArrowDownIcon.ImageRectOffset,
            ImageRectSize = ArrowDownIcon.ImageRectSize,
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(16, 16),
            Parent = Holder,
        })

        local CollapseButton = New("TextButton", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 34),
            Text = "",
            ZIndex = 5,
            Parent = Holder,
        })

        local collapseToken = 0
        local arrowTween = nil
        local containerPosTween = nil
        local strokeTweens = {}
        local strokeOrigTransparency = setmetatable({}, { __mode = "k" })

        local function cancelStrokeTweens()
            for _, tw in ipairs(strokeTweens) do
                tw:Cancel()
            end
            table.clear(strokeTweens)
        end

        local function fadeInnerStrokes(targetVisible: boolean, duration: number)
            cancelStrokeTweens()
            local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            for _, desc in ipairs(Container:GetDescendants()) do
                if desc:IsA("UIStroke") then
                    if strokeOrigTransparency[desc] == nil then
                        strokeOrigTransparency[desc] = desc.Transparency
                    end
                    local targetT = targetVisible and strokeOrigTransparency[desc] or 1
                    if targetVisible then
                        desc.Transparency = 1
                    end
                    local tw = TweenService:Create(desc, info, { Transparency = targetT })
                    table.insert(strokeTweens, tw)
                    tw:Play()
                end
            end
        end

        function self:ApplyCollapse()
            collapseToken += 1
            local token = collapseToken
            local IsOpen = not self.Collapsed

            if containerPosTween then
                containerPosTween:Cancel()
                containerPosTween = nil
            end

            if IsOpen then
                Holder.ClipsDescendants = true
                Container.Position = UDim2.fromOffset(0, 29)
                Container.Visible = true
                if DividerLine then
                    DividerLine.Visible = not self.HideDivider
                end

                containerPosTween = TweenService:Create(
                    Container,
                    TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                    { Position = UDim2.fromOffset(0, 35) }
                )
                containerPosTween:Play()

                self._PendingCollapseDone = function()
                    if collapseToken == token and not self.Collapsed then
                        Holder.ClipsDescendants = false
                        Container.Position = UDim2.fromOffset(0, 35)
                    end
                end

                fadeInnerStrokes(true, 0.22)
                DeferredResize(self)
            else
                Holder.ClipsDescendants = true
                containerPosTween = TweenService:Create(
                    Container,
                    TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { Position = UDim2.fromOffset(0, 30) }
                )
                containerPosTween:Play()

                self._PendingCollapseDone = function()
                    if collapseToken == token and self.Collapsed then
                        Container.Visible = false
                        Container.Position = UDim2.fromOffset(0, 35)
                        if DividerLine then
                            DividerLine.Visible = false
                        end
                        cancelStrokeTweens()
                        for desc, origT in pairs(strokeOrigTransparency) do
                            if desc and desc.Parent then
                                desc.Transparency = origT
                            end
                        end
                    end
                end

                fadeInnerStrokes(false, 0.1)
                self:Resize()
            end

            if arrowTween then
                arrowTween:Cancel()
            end
            arrowTween = TweenService:Create(Arrow, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Rotation = self.Collapsed and 180 or 0,
            })
            arrowTween:Play()
        end

        CollapseButton.MouseButton1Click:Connect(function()
            self.Collapsed = not self.Collapsed
            self:ApplyCollapse()
        end)

        if StartCollapsed then
            self.Collapsed = true
            Container.Visible = false
            Container.Position = UDim2.fromOffset(0, 35)
            if DividerLine then DividerLine.Visible = false end
            Holder.ClipsDescendants = true
            Arrow.Rotation = 180
            task.defer(function()
                Holder.Size = UDim2.new(1, 0, 0, 34)
                Container.Position = UDim2.fromOffset(0, 35)
                Arrow.Rotation = 180
            end)
        elseif DividerLine and self.HideDivider then
            DividerLine.Visible = false
        end

        return self
    end

    BaseGroupbox.__index = Funcs
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()
end

function Library:SetNotifySide(Side: string)
    Library.NotifySide = Side

    if Side:lower() == "left" then
        NotificationArea.AnchorPoint = Vector2.new(0, 0)
        NotificationArea.Position = UDim2.fromOffset(6, 6)
        NotificationList.HorizontalAlignment = Enum.HorizontalAlignment.Left
    else
        NotificationArea.AnchorPoint = Vector2.new(1, 0)
        NotificationArea.Position = UDim2.new(1, -6, 0, 6)
        NotificationList.HorizontalAlignment = Enum.HorizontalAlignment.Right
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = Info.Title
        Data.Description = Info.Description
        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist
        Data.Icon = Info.Icon
        Data.BigIcon = Info.BigIcon
        if Data.BigIcon == nil and not Data.Icon then
            Data.BigIcon = "rbxassetid://89555983404188"
        end
        Data.IconColor = Info.IconColor
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
        Data.BigIcon = "rbxassetid://89555983404188"
    end
    Data.Destroyed = false

    local DeletedInstance = false
    local DeleteConnection = nil
    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true

            DeleteConnection:Disconnect()
            DeleteConnection = nil
        end)
    end

    local FakeBackground = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "MainColor",
        Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8),
        Parent = Holder,
    })
    Library:AddOutline(Holder)

    local ContentContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromScale(1, 0),
        Parent = Holder,
    })
    
    if Data.BigIcon then
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ContentContainer,
        })
    end

    local BigIconLabel
    local BigIconSize = Data.Title and 24 or 20
    if Data.BigIcon then
        local ParsedIcon = Library:GetCustomIcon(Data.BigIcon)
        if ParsedIcon then
            BigIconLabel = New("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(BigIconSize, BigIconSize),
                Image = ParsedIcon.Url,
                ImageColor3 = Data.IconColor or "FontColor",
                ImageRectOffset = ParsedIcon.ImageRectOffset,
                ImageRectSize = ParsedIcon.ImageRectSize,
                Parent = ContentContainer,
            })
        end
    end

    local TextContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromScale(0, 0),
        Parent = ContentContainer,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = TextContainer,
    })
    
    local TitleContainer
    if Data.Title then
        TitleContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Parent = TextContainer,
        })
    end

    local IconLabel
    if Data.Icon and TitleContainer then
        local ParsedIcon = Library:GetCustomIcon(Data.Icon)
        if ParsedIcon then
            IconLabel = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(15, 15),
                Image = ParsedIcon.Url,
                ImageColor3 = Data.IconColor or "FontColor",
                ImageRectOffset = ParsedIcon.ImageRectOffset,
                ImageRectSize = ParsedIcon.ImageRectSize,
                Parent = TitleContainer,
            })
        end
    end

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (Data.Icon and 21 or 0), 0.5, 0),
            Size = UDim2.fromScale(0, 0),
            Text = Data.Title,
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true,
            Parent = TitleContainer,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = TextContainer,
        })
    end

    function Data:Resize()
        local ExtraWidth = BigIconLabel and (BigIconSize + 8) or 0
        local IconWidth = IconLabel and 21 or 0

        if Title then
            local X, Y =
                Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth - IconWidth)
            Title.Size = UDim2.fromOffset(X, Y)
            TitleX = X + IconWidth
            TitleContainer.Size = UDim2.fromOffset(TitleX, math.max(Y, IconLabel and 16 or 0))
        end

        if Desc then
            local X, Y =
                Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth)
            Desc.Size = UDim2.fromOffset(X, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 24 + ExtraWidth, 0)
    end

    function Data:ChangeTitle(Text)
        if Title then
            Data.Title = tostring(Text)
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(Text)
        if Desc then
            Data.Description = tostring(Text)
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TimerFill.Size = UDim2.fromScale(NewStep / Data.Steps, 1)
        end
    end

    function Data:Destroy()
        Data.Destroyed = true

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        TweenService
            :Create(Holder, Library.NotifyTweenInfo, {
                Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    Data:Resize()

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = Holder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(0, 2),
        Size = UDim2.new(1, 0, 0, 3),
        Parent = TimerHolder,
    })
    New("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = TimerBar,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "TabIndicatorColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })
    New("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = TimerFill,
    })

    if typeof(Data.Time) == "Instance" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end

        New("Sound", {
            SoundId = SoundId,
            Volume = 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Library.Notifications[FakeBackground] = Data

    FakeBackground.Visible = true
    TweenService:Create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.delay(Library.NotifyTweenInfo.Time, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            task.wait(Data.Time)
        end

        if not Data.Destroyed then
            Data:Destroy()
        end
    end)

    return Data
end

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if ViewportSize.X <= 5 or ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local Margin = Library.IsMobile and 10 or 64
    local MaxX = ViewportSize.X - Margin
    local MaxY = ViewportSize.Y - Margin

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Library.OriginalMinSize

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)
    
    -- Aliases
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(48, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(48, WindowInfo.CompactWidthActivation)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.Scheme.Font = WindowInfo.Font
    local normalizedWindowToggleKeybind = Library:NormalizeToggleKeybind(WindowInfo.ToggleKeybind)
    if Library.ToggleKeybind == nil then
        Library.ToggleKeybind = normalizedWindowToggleKeybind
    end

    local Window
    local IsDefaultSearchbarSize = WindowInfo.SearchbarSize == UDim2.fromScale(1, 1)
    local MainFrame
    local DividerLine
    local TopBarLine
    local TitleHolder
    local WindowTitle
    local WindowIcon
    local RightWrapper
    local SearchBox
    local CurrentTabInfo
    local CurrentTabLabel
    local ResizeButton
    local Tabs
    local Container
    local BackgroundImage
    local BottomBackground
    local FooterLabel

    local InitialLeftWidth = math.ceil(WindowInfo.Size.X.Offset * 0.3)
    local IsCompact = WindowInfo.SidebarCompacted
    local LastExpandedWidth = InitialLeftWidth

    do
        if not (Library.KeybindFrame and Library.KeybindFrame.Parent and Library.KeybindContainer and Library.KeybindContainer.Parent) then
            Library.KeybindFrame, Library.KeybindContainer = Library:AddDraggableMenu("", "rbxassetid://100756641241894")
            Library.KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
            Library.KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
            Library.KeybindFrame.Visible = false
        end

        MainFrame = New("TextButton", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
            end,
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = MainFrame,
            })
        )
        table.insert(
            Library.Scales,
            New("UIScale", {
                Scale = Library.DPIScale,
                Parent = MainFrame,
            })
        )
        Library:AddOutline(MainFrame)
        TopBarLine = Library:MakeLine(MainFrame, {
            Position = UDim2.fromOffset(InitialLeftWidth + 1, 48),
            Size = UDim2.new(1, -InitialLeftWidth - 1, 0, 1),
        })

        DividerLine = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.fromOffset(InitialLeftWidth, 0),
            Size = UDim2.new(0, 1, 1, -21),
            ZIndex = 2,
            Parent = MainFrame,
        })

        if WindowInfo.BackgroundImage then
            BackgroundImage = New("ImageLabel", {
                Image = WindowInfo.BackgroundImage,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                ScaleType = Enum.ScaleType.Stretch,
                ZIndex = 999,
                BackgroundTransparency = 1,
                ImageTransparency = 0.75,
                Parent = MainFrame,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = BackgroundImage,
                })
            )
        end

        if WindowInfo.Center then
            MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
            MainFrame.Position = UDim2.fromScale(0.5, 0.5)
        end

        -- Top bar
        local TopBar = New("Frame", {
            BackgroundColor3 = "ChromeColor",
            Size = UDim2.new(1, 0, 0, 48),
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true)

        -- Title
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, InitialLeftWidth, 1, 0),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = TitleHolder,
        })

        if WindowInfo.Icon then
            WindowIcon = New("ImageLabel", {
                Image = if tonumber(WindowInfo.Icon)
                    then string.format("rbxassetid://%d", WindowInfo.Icon)
                    else WindowInfo.Icon,
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
        else
            WindowIcon = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = WindowInfo.IconSize,
                Text = WindowInfo.Title:sub(1, 1),
                TextScaled = true,
                Visible = false,
                Parent = TitleHolder,
            })
        end

        local X = Library:GetTextBounds(
            WindowInfo.Title,
            Library.Scheme.Font,
            20,
            TitleHolder.AbsoluteSize.X - (WindowInfo.Icon and WindowInfo.IconSize.X.Offset + 6 or 0) - 12
        )
        WindowTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, X, 1, 0),
            Text = WindowInfo.Title,
            TextSize = 20,
            Parent = TitleHolder,
        })

        -- Actions
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.new(1, -InitialLeftWidth - 16 - 1, 1, -16),
            Parent = TopBar,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = RightWrapper,
        })

        CurrentTabInfo = New("Frame", {
            Size = UDim2.fromScale(WindowInfo.DisableSearch and 1 or 0.536, 1),
            Visible = false,
            BackgroundTransparency = 1,
            Parent = RightWrapper,
        })

        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Grow,
            Parent = CurrentTabInfo,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = CurrentTabInfo,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = CurrentTabInfo,
        })

        CurrentTabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextSize = 18,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            PlaceholderText = "Search",
            Size = WindowInfo.SearchbarSize,
            TextScaled = true,
            Visible = not (WindowInfo.DisableSearch or false),
            Parent = RightWrapper,
        })
        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Shrink,
            Parent = SearchBox,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SearchBox,
            })
        )
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = SearchBox,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = SearchBox,
        })

        local SearchIcon = BuildAssetIcon(76330464544459)
        New("ImageLabel", {
            Image = SearchIcon.Url,
            ImageColor3 = "FontColor",
            ImageRectOffset = SearchIcon.ImageRectOffset,
            ImageRectSize = SearchIcon.ImageRectSize,
            ImageTransparency = 0.5,
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = SearchBox,
        })

        -- Bottom bar
        BottomBackground = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "ChromeColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 22 + WindowInfo.CornerRadius),
            Parent = MainFrame
        })
        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 22),
            Parent = MainFrame,
        })
        Library:MakeLine(MainFrame, {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, -21),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 2,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BottomBackground,
            })
        )

        -- Footer
        FooterLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = WindowInfo.Footer,
            TextSize = 14,
            TextTransparency = 0.5,
            Parent = BottomBar,
        })

        -- Resize
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -WindowInfo.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                if Window then
                    Window:ForEachTab(function(_, Tab)
                        Tab:Resize(true)
                    end)
                end
            end)
        end

        New("ImageLabel", {
            Image = ResizeIcon.Url,
            ImageColor3 = "FontColor",
            ImageRectOffset = ResizeIcon.ImageRectOffset,
            ImageRectSize = ResizeIcon.ImageRectSize,
            ImageTransparency = 0.5,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = ResizeButton,
        })

        -- Tabs
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "ChromeColor",
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(0, 49),
            ScrollBarThickness = 0,
            Size = UDim2.new(0, InitialLeftWidth, 1, -70),
            Parent = MainFrame,
        })
        New("UIListLayout", {
            Parent = Tabs,
        })

        -- Container
        Container = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 1)
            end,
            Name = "Container",
            Position = UDim2.new(1, 0, 0, 49),
            Size = UDim2.new(1, -InitialLeftWidth - 1, 1, -70),
            Parent = MainFrame,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })
    end

    -- Window
    Window = {
        ActiveTab = nil,
        ActiveDialog = nil,
        Dialogues = {},
        GlobalSearch = WindowInfo.GlobalSearch,
        Title = WindowInfo.Title,
        ToggleKeybind = normalizedWindowToggleKeybind,
        ToggleKeybindConfigured = WindowInfo.ToggleKeybind ~= nil,
        Registries = {
            Labels = {},
            Buttons = {},
            Toggles = {},
            Options = {},
        },
        LastSearchTab = nil,
        Searching = false,
        SearchText = "",
        TabButtons = {},
        Tabs = {},
        Visible = false,
        Destroyed = false,
    }

    function Window:GetRegistry(Name)
        if type(Name) ~= "string" then
            return nil
        end

        return Window.Registries[Name]
    end

    function Window:GetOption(Idx)
        return Window.Registries.Options[Idx]
    end

    function Window:GetToggle(Idx)
        return Window.Registries.Toggles[Idx]
    end

    function Window:GetLabel(Idx)
        return Window.Registries.Labels[Idx]
    end

    function Window:GetButton(Idx)
        return Window.Registries.Buttons[Idx]
    end

    function Window:GetToggleKeybind()
        return Window.ToggleKeybindConfigured and Window.ToggleKeybind or nil
    end

    function Window:ForEachRegistryEntry(Name, Callback)
        local registry = Window:GetRegistry(Name)
        if type(registry) ~= "table" or typeof(Callback) ~= "function" then
            return
        end

        for key, value in registry do
            Callback(key, value)
        end
    end

    function Window:ForEachOption(Callback)
        Window:ForEachRegistryEntry("Options", Callback)
    end

    function Window:ForEachTab(Callback)
        if typeof(Callback) ~= "function" then
            return
        end

        for key, value in Window.Tabs do
            Callback(key, value)
        end
    end

    function Window:ClearRegistries()
        for _, registry in Window.Registries do
            table.clear(registry)
        end
    end

    function Window:UpdateSearch(SearchText)
        UpdateWindowSearchState(Window, SearchText)
    end

    -- Window keybind
    function Window:SetToggleKeybind(Binding)
        Window.ToggleKeybind = Library:NormalizeToggleKeybind(Binding)
        Window.ToggleKeybindConfigured = true

        if Library.ToggleKeybind == nil then
            Library.ToggleKeybind = Window.ToggleKeybind
        end

        Library:DebugLog("ToggleKeybind", "Window toggle keybind updated to %s", tostring(Window.ToggleKeybind))
    end

    function Window:SetActive()
        if Window.Destroyed then
            return
        end

        Library.ActiveWindow = Window
        Library.ActiveDialog = Window.ActiveDialog
        if Window.ActiveTab then
            Library.ActiveTab = Window.ActiveTab
        end
        Library.Searching = Window.Searching
        Library.SearchText = Window.SearchText
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
    end

    if WindowInfo.BackgroundImage then
        function Window:SetBackgroundImage(Image: string)
            assert(typeof(Image) == "string", "Expected string for Image got: " .. typeof(Image))
    
            BackgroundImage.Image = Image
            WindowInfo.BackgroundImage = Image
        end
    end

    function Window:SetFooter(footer: string)
        assert(typeof(footer) == "string", "Expected string for footer got: " .. typeof(footer))

        FooterLabel.Text = footer
        WindowInfo.Footer = footer
    end

    local WindowToggleButton

    function Window:Destroy()
        if Window.Destroyed then
            return
        end

        Window:Hide()
        Window.Destroyed = true

        if WindowToggleButton and WindowToggleButton.Button and WindowToggleButton.Button.Parent then
            WindowToggleButton.Button:Destroy()
        end
        WindowToggleButton = nil

        for _, Dialog in Window.Dialogues do
            if type(Dialog) == "table" and type(Dialog.Destroy) == "function" and not Dialog.Destroyed then
                Dialog:Destroy()
            end
        end

        local tabsToDestroy = {}
        Window:ForEachTab(function(_, Tab)
            if type(Tab) == "table" then
                table.insert(tabsToDestroy, Tab)
            end
        end)
        for _, Tab in tabsToDestroy do
            if type(Tab.Destroy) == "function" and not Tab.Destroyed then
                Tab:Destroy()
            end
        end

        Library:RemoveArrayItem(Library.Windows, Window)
        Window:ClearRegistries()
        table.clear(Window.Dialogues)

        if MainFrame and MainFrame.Parent then
            MainFrame:Destroy()
        end

        if Library.ActiveWindow == Window then
            Library.ActiveWindow = nil
        end
        if Library.ActiveTab and Library.ActiveTab.Window == Window then
            Library.ActiveTab = nil
        end
        if Library.ActiveDialog and Library.ActiveDialog.Window == Window then
            Library.ActiveDialog = nil
        end
        Window.ActiveDialog = nil

        for index = #Library.Windows, 1, -1 do
            local Candidate = Library.Windows[index]
            if type(Candidate) == "table" and not Candidate.Destroyed then
                if Candidate.Visible then
                    Candidate:SetActive()
                    break
                end
            end
        end

        Library.Toggled = Library:IsAnyWindowVisible()
        if not Library.Toggled then
            TooltipLabel.Visible = false
            Library:CloseTransientElements()
        end
    end

    table.insert(Library.Windows, Window)
    Window:SetActive()

    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        Radius = math.min(Radius, 20)

        for _, UICorner in Library.Corners do
            if UICorner.CornerRadius.Offset == Library.CornerRadius / 2 then
                UICorner.CornerRadius = UDim.new(0, Radius / 2)
            else
                UICorner.CornerRadius = UDim.new(0, Radius)
            end
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        ResizeButton.Position = UDim2.new(1, -Radius / 4, 0, 0)
        BottomBackground.Size = UDim2.new(1, 0, 0, 20 + Radius)

        Window:ForEachTab(function(_, Tab)
            if Tab.IsKeyTab then
                return
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end)
    end

    local function ApplyCompact()
        IsCompact = Window:GetSidebarWidth() == WindowInfo.SidebarCompactWidth
        if WindowInfo.DisableCompactingSnap then
            IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
        end

        WindowTitle.Visible = not IsCompact
        if not WindowInfo.Icon then
            WindowIcon.Visible = IsCompact
        end

        for _, Button in Window.TabButtons do
            if not Button.Icon then
                continue
            end

            Button.Label.Visible = not IsCompact
            Button.Padding.PaddingBottom = UDim.new(0, IsCompact and 6 or 11)
            Button.Padding.PaddingLeft = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingRight = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingTop = UDim.new(0, IsCompact and 6 or 11)
            Button.Icon.SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY
        end
    end

    function Window:IsSidebarCompacted()
        return IsCompact
    end

    function Window:SetCompact(State)
        Window:SetSidebarWidth(State and WindowInfo.SidebarCompactWidth or LastExpandedWidth)
    end

    function Window:GetSidebarWidth()
        return Tabs.Size.X.Offset
    end

    function Window:SetSidebarWidth(Width)
        Width = math.clamp(Width, 48, MainFrame.Size.X.Offset - WindowInfo.MinContainerWidth - 1)

        DividerLine.Position = UDim2.fromOffset(Width, 0)
        TopBarLine.Position = UDim2.fromOffset(Width + 1, 48)
        TopBarLine.Size = UDim2.new(1, -Width - 1, 0, 1)

        TitleHolder.Size = UDim2.new(0, Width, 1, 0)
        RightWrapper.Size = UDim2.new(1, -Width - 16 - 1, 1, -16)
        Tabs.Size = UDim2.new(0, Width, 1, -70)
        Container.Size = UDim2.new(1, -Width - 1, 1, -70)

        if WindowInfo.EnableCompacting then
            ApplyCompact()
        end
        if not IsCompact then
            LastExpandedWidth = Width
        end
    end

    function Window:ShowTabInfo(Name)
        CurrentTabLabel.Text = Name

        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(0.464, 1)
        end
        CurrentTabInfo.Visible = true
    end
    function Window:HideTabInfo()
        CurrentTabInfo.Visible = false
        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(1, 1)
        end
    end

    local function ParseTabArgs(DefaultName, ...)
        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            return Info.Name or "Tab", Info.Icon
        end

        return select(1, ...) or DefaultName, select(2, ...)
    end

    local function CreateSidebarTabButton(Name, Icon, UseFitScale)
        local TabRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 40),
            Parent = Tabs,
        })

        local TabButton: TextButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Parent = TabRow,
        })

        local TabIndicator = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "TabIndicatorColor",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(2, 18),
            ZIndex = 2,
            Parent = TabRow,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = TabIndicator,
        })
        local ButtonPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
            PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
            PaddingRight = UDim.new(0, IsCompact and 6 or 12),
            PaddingTop = UDim.new(0, IsCompact and 6 or 11),
            Parent = TabButton,
        })

        local TabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(30, 0),
            Size = UDim2.new(1, -30, 1, 0),
            Text = Name,
            TextSize = 16,
            TextTransparency = 0.5,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not IsCompact,
            Parent = TabButton,
        })

        local TabIcon
        if Icon then
            TabIcon = New("ImageLabel", {
                Image = Icon.Url,
                ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                ImageRectOffset = Icon.ImageRectOffset,
                ImageRectSize = Icon.ImageRectSize,
                ImageTransparency = 0.5,
                ScaleType = UseFitScale and Enum.ScaleType.Fit or nil,
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                Parent = TabButton,
            })
        end

        local TabButtonData = {
            Label = TabLabel,
            Padding = ButtonPadding,
            Icon = TabIcon,
        }
        table.insert(Window.TabButtons, TabButtonData)

        return TabRow, TabButton, TabIndicator, TabLabel, TabIcon, TabButtonData
    end

    local function CreateTabSide(Parent, IsRight)
        local Side = New("ScrollingFrame", {
            AnchorPoint = IsRight and Vector2.new(1, 0) or nil,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            CanvasSize = UDim2.fromScale(0, 0),
            Position = IsRight and UDim2.fromScale(1, 0) or nil,
            ScrollBarImageTransparency = 1,
            ScrollBarThickness = 0,
            Size = UDim2.new(0.5, -3, 1, 0),
            Parent = Parent,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            Parent = Side,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
            PaddingTop = UDim.new(0, 2),
            Parent = Side,
        })
        New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = -1,
            Parent = Side,
        })
        New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Parent = Side,
        })
        return Side
    end

    local function CreateBoxHolder(Parent)
        local BoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = Parent,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            Parent = BoxHolder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 4),
            PaddingTop = UDim.new(0, 4),
            Parent = BoxHolder,
        })
        return BoxHolder
    end

    local function BindTabMethodsAndEvents(Tab, Name, TabRow, TabButton, TabIndicator, TabLabel, TabIcon, TabButtonData, TabContainer, OnDestroyExtra)
        function Tab:Hover(Hovering)
            if Window.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.25 or 0.5,
                }):Play()
            end
        end

        function Tab:Show()
            if Window.ActiveTab then
                Window.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabIndicator, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
            end
            Window:ShowTabInfo(Name)

            TabContainer.Visible = true
            if not Tab.IsKeyTab then
                Tab:RefreshSides()
            end

            Window.ActiveTab = Tab
            Library.ActiveTab = Tab

            if Window.Searching then
                Window:UpdateSearch(Window.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabIndicator, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.5,
                }):Play()
            end
            TabContainer.Visible = false

            Window:HideTabInfo()

            if Window.ActiveTab == Tab then
                Window.ActiveTab = nil
            end
            if Library.ActiveTab == Tab then
                Library.ActiveTab = nil
            end
        end

        function Tab:SetVisible(Visible: boolean)
            TabRow.Visible = Visible

            if not Visible and Window.ActiveTab == Tab then
                Tab:Hide()
            end

            if not Tab.IsKeyTab then
                Tab:Resize()
                DeferredResize(Tab)
            end
        end

        function Tab:Destroy()
            if Tab.Destroyed then
                return
            end

            Tab.Destroyed = true
            if OnDestroyExtra then
                OnDestroyExtra()
            end

            if Window.ActiveTab == Tab then
                Tab:Hide()
            end

            Library:RemoveTableReference(Library.Tabs, Name, Tab)
            Library:RemoveTableReference(Window.Tabs, Name, Tab)
            Library:RemoveArrayItem(Window.TabButtons, TabButtonData)

            if TabRow and TabRow.Parent then
                TabRow:Destroy()
            end
            if TabContainer and TabContainer.Parent then
                TabContainer:Destroy()
            end
        end

        if not Window.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Library.Tabs[Name] = Tab
        Window.Tabs[Name] = Tab
    end

    function Window:AddTab(...)
        local Name, Icon = ParseTabArgs(nil, ...)
        Icon = Library:GetCustomIcon(Icon)

        local TabRow, TabButton, TabIndicator, TabLabel, TabIcon, TabButtonData =
            CreateSidebarTabButton(Name, Icon, true)

        -- Tab container
        local TabContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            Parent = Container,
        })

        local TabLeft = CreateTabSide(TabContainer, false)
        local TabRight = CreateTabSide(TabContainer, true)

        -- Warning
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        local WarningBox
        local WarningBoxOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline = Library:AddOutline(WarningBox)

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "DarkColor",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        -- Tab
        local Tab = {
            Title = Name,
            Window = Window,
            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
            Sides = {
                TabLeft,
                TabRight,
            },
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },
        }

        function Tab:UpdateWarningBox(Info)
            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor
                or Color3.fromRGB(127, 0, 0)

            WarningBoxOutline.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor
                or Color3.fromRGB(255, 50, 50)

            WarningTitle.TextColor3 = Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor
                or Color3.fromRGB(255, 50, 50)
            WarningStroke.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor
                or Color3.fromRGB(169, 0, 0)

            if not Library.Registry[WarningBox] then
                Library:AddToRegistry(WarningBox, {})
            end
            if not Library.Registry[WarningBoxOutline] then
                Library:AddToRegistry(WarningBoxOutline, {})
            end
            if not Library.Registry[WarningTitle] then
                Library:AddToRegistry(WarningTitle, {})
            end
            if not Library.Registry[WarningStroke] then
                Library:AddToRegistry(WarningStroke, {})
            end

            Library.Registry[WarningBox].BackgroundColor3 = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
            end

            Library.Registry[WarningBoxOutline].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningTitle].TextColor3 = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningStroke].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
            end
        end

        function Tab:RefreshSides()
            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            for _, Side in Tab.Sides do
                Side.Position = UDim2.new(Side.Position.X.Scale, 0, 0, Offset)
                Side.Size = UDim2.new(0.5, -3, 1, -Offset)
            end
        end

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor(TabContainer.AbsoluteSize.Y / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        function Tab:AddGroupbox(Info)
            local BoxHolder = CreateBoxHolder(Info.Side == 1 and TabLeft or TabRight)

            local GroupboxHolder
            local GroupboxLabel

            local GroupboxContainer
            local GroupboxList

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = GroupboxHolder,
                    })
                )
                Library:AddOutline(GroupboxHolder)

                Library:MakeLine(GroupboxHolder, {
                    Position = UDim2.fromOffset(0, 34),
                    Size = UDim2.new(1, 0, 0, 1),
                }).Name = "DividerLine"

                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    New("ImageLabel", {
                        Image = BoxIcon.Url,
                        ImageColor3 = "WhiteColor",
                        ImageRectOffset = BoxIcon.ImageRectOffset,
                        ImageRectSize = BoxIcon.ImageRectSize,
                        Position = UDim2.fromOffset(6, 6),
                        Size = UDim2.fromOffset(22, 22),
                        Parent = GroupboxHolder,
                    })
                end

                GroupboxLabel = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(BoxIcon and 24 or 0, 0),
                    Size = UDim2.new(1, 0, 0, 34),
                    Text = Info.Name,
                    TextSize = 15,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 12),
                    PaddingRight = UDim.new(0, 12),
                    Parent = GroupboxLabel,
                })

                GroupboxContainer = New("Frame", {
                    Name = "Container",
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 35),
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox = {
                Name = Info.Name,
                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,

                Visible = true,
                Tab = Tab,
                Window = Window,
                DependencyBoxes = {},
                Elements = {},
            }

            function Groupbox:Resize(Instant, OverrideContentH)
                local TargetH = 34
                local Duration = 0.18
                local Easing = Enum.EasingStyle.Quad

                if not self.Collapsed then
                    local contentH = type(OverrideContentH) == "number"
                        and OverrideContentH
                        or (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale)
                    TargetH = math.round(contentH + 49)
                    Duration = 0.22
                    Easing = Enum.EasingStyle.Quint
                end

                if Groupbox.SizeTween then
                    Groupbox.SizeTween:Cancel()
                    Groupbox.SizeTween = nil
                end

                local TargetSize = UDim2.new(1, 0, 0, TargetH)

                if Instant then
                    GroupboxHolder.Size = TargetSize
                    if type(self._PendingCollapseDone) == "function" then
                        local done = self._PendingCollapseDone
                        self._PendingCollapseDone = nil
                        done()
                    end
                else
                    local CollapseTweenInfo = TweenInfo.new(Duration, Easing, Enum.EasingDirection.Out)
                    local tween = TweenService:Create(GroupboxHolder, CollapseTweenInfo, {
                        Size = TargetSize,
                    })
                    Groupbox.SizeTween = tween
                    tween.Completed:Connect(function(state)
                        if state == Enum.PlaybackState.Completed and Groupbox.SizeTween == tween then
                            Groupbox.SizeTween = nil
                            if type(self._PendingCollapseDone) == "function" then
                                local done = self._PendingCollapseDone
                                self._PendingCollapseDone = nil
                                done()
                            end
                        end
                    end)
                    tween:Play()
                end
            end

            GroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if not Library:IsSearchActive(Groupbox) and not Groupbox._SuppressAutoResize then
                    Groupbox:Resize()
                end
            end)

            setmetatable(Groupbox, BaseGroupbox)

            function Groupbox:SetVisible(Visible)
                Groupbox.Visible = Visible
                Groupbox.BoxHolder.Visible = Visible
                Groupbox:Resize(true)
                DeferredResize(Groupbox, true)
            end

            function Groupbox:Destroy()
                if Groupbox.Destroyed then
                    return
                end

                Groupbox.Destroyed = true
                Library:DestroyCollection(Groupbox.DependencyBoxes)
                Library:DestroyCollection(Groupbox.Elements)
                Library:RemoveTableReference(Tab.Groupboxes, Info.Name, Groupbox)
                if Groupbox.BoxHolder and Groupbox.BoxHolder.Parent then
                    Groupbox.BoxHolder:Destroy()
                end
                Tab:Resize()
            end

            if Info.Visible ~= nil then
                Groupbox:SetVisible(Info.Visible)
            end

            Groupbox:Resize(true)
            Tab.Groupboxes[Info.Name] = Groupbox

            return Groupbox
        end

        function Tab:AddLeftGroupbox(Name, IconName)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName })
        end

        function Tab:AddRightGroupbox(Name, IconName)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName })
        end

        function Tab:AddTabbox(Info)
            local BoxHolder = CreateBoxHolder(Info.Side == 1 and TabLeft or TabRight)

            local TabboxHolder
            local TabboxButtons

            do
                TabboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = TabboxHolder,
                    })
                )
                Library:AddOutline(TabboxHolder)

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end

            local TotalButtons = 0
            local Tabbox = {
                Name = Info.Name,
                Visible = true,
                ActiveTab = nil,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {}
            }

            function Tabbox:UpdateCorners()
                for _, Tab in Tabbox.Tabs do
                    Tab:UpdateCorners()
                end
            end

            function Tabbox:AddTab(Name, IconName)
                TotalButtons = TotalButtons + 1
                local TabIndex = TotalButtons

                local BoxIcon = Library:GetCustomIcon(IconName)

                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local Indicator = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 1),
                    BackgroundColor3 = "TabIndicatorColor",
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Position = UDim2.new(0.5, 0, 1, 0),
                    Size = UDim2.new(0.6, 0, 0, 2),
                    Parent = Button,
                })

                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = Button,
                    })
                )

                local BottomCover = New("Frame", {
                    Name = "BottomCover",
                    BackgroundColor3 = "MainColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -WindowInfo.CornerRadius),
                    Size = UDim2.new(1, 0, 0, WindowInfo.CornerRadius),
                    Parent = Button,
                })

                local LeftCover = New("Frame", {
                    Name = "LeftCover",
                    BackgroundColor3 = "MainColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(0, WindowInfo.CornerRadius, 1, 0),
                    Visible = false,
                    Parent = Button,
                })

                local RightCover = New("Frame", {
                    Name = "RightCover",
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundColor3 = "MainColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, WindowInfo.CornerRadius, 1, 0),
                    Visible = false,
                    Parent = Button,
                })

                local ButtonContent = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    Parent = Button,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 8),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                if BoxIcon then
                    ButtonIcon = New("ImageLabel", {
                        Image = BoxIcon.Url,
                        ImageColor3 = "WhiteColor",
                        ImageRectOffset = BoxIcon.ImageRectOffset,
                        ImageRectSize = BoxIcon.ImageRectSize,
                        ImageTransparency = 0.5,
                        Size = UDim2.fromOffset(16, 16),
                        Parent = ButtonContent,
                    })
                end

                local HasName = type(Name) == "string" and Name ~= ""
                local ButtonLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(0, 16),
                    Text = HasName and Name or "",
                    TextSize = 15,
                    TextTransparency = 0.5,
                    Visible = HasName,
                    Parent = ButtonContent,
                })

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 35),
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = Container,
                })

                local Tab = {
                    Name = Name,
                    Tabbox = Tabbox,
                    ButtonHolder = Button,
                    Container = Container,

                    Tab = Tab,
                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1
                    BottomCover.BackgroundTransparency = 1
                    LeftCover.BackgroundTransparency = 1
                    RightCover.BackgroundTransparency = 1

                    ButtonLabel.TextTransparency = 0
                    if ButtonIcon then
                        ButtonIcon.ImageTransparency = 0
                    end
                    TweenService:Create(Indicator, Library.TweenInfo, {
                        BackgroundTransparency = 0,
                    }):Play()
                    Line.Visible = false

                    Tabbox.ActiveTab = Tab
                    Container.Visible = true
                    -- Wait layout
                    DeferredDoubleResize(Tabbox, Tab)
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0
                    BottomCover.BackgroundTransparency = 0
                    LeftCover.BackgroundTransparency = 0
                    RightCover.BackgroundTransparency = 0

                    ButtonLabel.TextTransparency = 0.5
                    if ButtonIcon then
                        ButtonIcon.ImageTransparency = 0.5
                    end
                    TweenService:Create(Indicator, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                    Line.Visible = true
                    Container.Visible = false
                    -- Avoid layout jump

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize(Instant)
                    if Tabbox.ActiveTab ~= Tab then return end
                    local H = math.round((List.AbsoluteContentSize.Y / Library.DPIScale) + 49)
                    if not Instant and Tabbox._LastTargetH == H and TabboxHolder.Size.Y.Offset == H then
                        return
                    end
                    Tabbox._LastTargetH = H

                    if Tabbox.SizeTween then
                        Tabbox.SizeTween:Cancel()
                        Tabbox.SizeTween = nil
                    end

                    local TargetSize = UDim2.new(1, 0, 0, H)
                    local shouldInstant = Instant == true or TabboxHolder.Size.Y.Offset <= 0

                    if shouldInstant then
                        TabboxHolder.Size = TargetSize
                        TabboxHolder.ClipsDescendants = false
                        if Tabbox._OnTargetHeightChanged then
                            Tabbox._OnTargetHeightChanged(H, true)
                        end
                    else
                        TabboxHolder.ClipsDescendants = true
                        if Tabbox._OnTargetHeightChanged then
                            Tabbox._OnTargetHeightChanged(H, false)
                        end

                        local tween = TweenService:Create(
                            TabboxHolder,
                            TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                            { Size = TargetSize }
                        )
                        Tabbox.SizeTween = tween
                        tween.Completed:Connect(function(state)
                            if state == Enum.PlaybackState.Completed and Tabbox.SizeTween == tween then
                                Tabbox.SizeTween = nil
                                TabboxHolder.ClipsDescendants = false
                                if Tabbox._OnTweenSettled then
                                    Tabbox._OnTweenSettled()
                                end
                            end
                        end)
                        tween:Play()
                    end
                end

                List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    if Tabbox.ActiveTab == Tab and not Library:IsSearchActive(Tab) then
                        Tab:Resize()
                    end
                end)

                function Tab:UpdateCorners()
                    LeftCover.Visible = TabIndex ~= 1
                    RightCover.Visible = TabIndex ~= TotalButtons
        
                    BottomCover.Position = UDim2.new(0, 0, 1, -WindowInfo.CornerRadius)
                    BottomCover.Size = UDim2.new(1, 0, 0, WindowInfo.CornerRadius)
        
                    LeftCover.Size = UDim2.new(0, WindowInfo.CornerRadius, 1, 0)
                    RightCover.Size = UDim2.new(0, WindowInfo.CornerRadius, 1, 0)
                end

                -- Build
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(Tab.Show)

                setmetatable(Tab, BaseGroupbox)

                local tabKey = (type(Name) == "string" and Name ~= "" and Tabbox.Tabs[Name] == nil) and Name or TabIndex
                Tabbox.Tabs[tabKey] = Tab
                Tabbox:UpdateCorners()

                return Tab
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            function Tabbox:SetVisible(Visible)
                Tabbox.Visible = Visible
                Tabbox.BoxHolder.Visible = Visible
                if Tabbox.ActiveTab then
                    Tabbox.ActiveTab:Resize()
                    DeferredResize(Tabbox.ActiveTab)
                end
            end

            function Tabbox:Destroy()
                if Tabbox.Destroyed then
                    return
                end

                Tabbox.Destroyed = true
                for _, SubTab in Tabbox.Tabs do
                    if type(SubTab) == "table" then
                        Library:DestroyCollection(SubTab.DependencyBoxes)
                        Library:DestroyCollection(SubTab.Elements)
                    end
                end
                Library:RemoveTableReference(Tab.Tabboxes, Info.Name, Tabbox)
                if Tabbox.BoxHolder and Tabbox.BoxHolder.Parent then
                    Tabbox.BoxHolder:Destroy()
                end
                Tab:Resize()
            end

            return Tabbox
        end

        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:AddCollapsibleTabbox(Info)
            local gb = Tab:AddGroupbox({ Side = Info.Side, Name = Info.Name, IconName = Info.IconName })
            local tb = Tab:AddTabbox({ Side = Info.Side, Name = Info.Name })
            tb.BoxHolder.Parent = gb.Container
            gb.Container:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 0)
            tb._OnTargetHeightChanged = function(targetH, instant)
                if gb.Container.Visible and not gb.Collapsed then
                    gb._SuppressAutoResize = not instant
                    gb:Resize(instant, targetH + 8)
                end
            end
            tb._OnTweenSettled = function()
                gb._SuppressAutoResize = false
            end
            gb:MakeCollapsible(if Info.StartCollapsed ~= nil then Info.StartCollapsed else true, true)
            gb:Resize()
            return tb
        end

        function Tab:AddLeftCollapsibleTabbox(Name, IconName, StartCollapsed)
            return Tab:AddCollapsibleTabbox({ Side = 1, Name = Name, IconName = IconName, StartCollapsed = StartCollapsed })
        end

        function Tab:AddRightCollapsibleTabbox(Name, IconName, StartCollapsed)
            return Tab:AddCollapsibleTabbox({ Side = 2, Name = Name, IconName = IconName, StartCollapsed = StartCollapsed })
        end

        function Tab:AddSingleCollapsibleTab(Side, Title, AssetId, InnerTitle, StartCollapsed)
            local tb = Side == "Left"
                and Tab:AddLeftCollapsibleTabbox(Title, AssetId, StartCollapsed)
                or Tab:AddRightCollapsibleTabbox(Title, AssetId, StartCollapsed)
            return tb:AddTab(InnerTitle or "", AssetId)
        end

        function Tab:AddCollapsibleTabs(Side, Title, AssetId, InnerSpecs, StartCollapsed)
            local tb = Side == "Left"
                and Tab:AddLeftCollapsibleTabbox(Title, AssetId, StartCollapsed)
                or Tab:AddRightCollapsibleTabbox(Title, AssetId, StartCollapsed)
            local innerTabs = {}
            for _, spec in ipairs(InnerSpecs or {}) do
                innerTabs[spec.Key] = tb:AddTab(spec.Title or "", spec.Asset or AssetId)
            end
            return innerTabs, tb
        end

        function Tab:AddCollapseLayout(Layout)
            local result = { Left = {}, Right = {} }
            for _, side in ipairs({ "Left", "Right" }) do
                for _, spec in ipairs((Layout and Layout[side]) or {}) do
                    if spec.When ~= false then
                        local tb = side == "Left"
                            and Tab:AddLeftCollapsibleTabbox(spec.Title or spec.Key, spec.Asset, spec.StartCollapsed)
                            or Tab:AddRightCollapsibleTabbox(spec.Title or spec.Key, spec.Asset, spec.StartCollapsed)
                        result[side][spec.Key] = tb:AddTab(spec.InnerTitle or "", spec.Asset)
                    end
                end
            end
            return result
        end

        function Tab:AddBanner(Info)
            Info = Info or {}
            local Height   = Info.Height or 88
            local AvatarId = Info.AvatarId
            local Title    = Info.Title or ""

            local Container = TabLeft.Parent

            -- Banner
            local Banner = Instance.new("Frame")
            Banner.BackgroundColor3 = Library.Scheme.BackgroundColor
            Banner.BorderSizePixel  = 0
            Banner.Position         = UDim2.new(0, 2, 0, 8)
            Banner.Size             = UDim2.new(1, -4, 0, Height)
            Banner.ClipsDescendants = true
            Banner.Parent           = Container
            Library:AddToRegistry(Banner, { BackgroundColor3 = "BackgroundColor" })

            local BannerCorner = Instance.new("UICorner")
            BannerCorner.CornerRadius = UDim.new(0, Library.CornerRadius)
            BannerCorner.Parent = Banner
            table.insert(Library.Corners, BannerCorner)

            Library:AddOutline(Banner)

            if AvatarId then
                local AvatarImg = Instance.new("ImageLabel")
                AvatarImg.BackgroundTransparency = 1
                AvatarImg.Image    = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", AvatarId)
                AvatarImg.Position = UDim2.new(0, 10, 0.5, -32)
                AvatarImg.Size     = UDim2.new(0, 64, 0, 64)
                AvatarImg.Parent   = Banner

                local AvatarCorner = Instance.new("UICorner")
                AvatarCorner.CornerRadius = UDim.new(0, 16)
                AvatarCorner.Parent = AvatarImg

                local AvatarStroke = Instance.new("UIStroke")
                AvatarStroke.Color     = Library.Scheme.OutlineColor
                AvatarStroke.Thickness = 1
                AvatarStroke.Parent    = AvatarImg
                Library:AddToRegistry(AvatarStroke, { Color = "OutlineColor" })
            end

            local TextFrame = Instance.new("Frame")
            TextFrame.BackgroundTransparency = 1
            TextFrame.Position = UDim2.new(0, AvatarId and 84 or 10, 0, 0)
            TextFrame.Size     = UDim2.new(1, AvatarId and -90 or -16, 1, 0)
            TextFrame.Parent   = Banner

            local TxtLayout = Instance.new("UIListLayout")
            TxtLayout.FillDirection    = Enum.FillDirection.Vertical
            TxtLayout.SortOrder        = Enum.SortOrder.LayoutOrder
            TxtLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            TxtLayout.Padding          = UDim.new(0, 3)
            TxtLayout.Parent           = TextFrame

            local TitleLabel = Instance.new("TextLabel")
            TitleLabel.BackgroundTransparency = 1
            TitleLabel.Size             = UDim2.new(1, 0, 0, 16)
            TitleLabel.Text             = Title
            TitleLabel.RichText         = true
            TitleLabel.TextColor3       = Library.Scheme.FontColor
            TitleLabel.TextSize         = 14
            TitleLabel.TextXAlignment   = Enum.TextXAlignment.Left
            TitleLabel.TextYAlignment   = Enum.TextYAlignment.Center
            TitleLabel.Font             = Enum.Font.BuilderSansBold
            TitleLabel.Parent           = TextFrame
            Library:AddToRegistry(TitleLabel, { TextColor3 = "FontColor" })

            -- Banner offset
            local OFFSET = Height + 10
            local function ApplyOffset()
                TabLeft.Position  = UDim2.new(0, 0, 0, OFFSET)
                TabLeft.Size      = UDim2.new(0.5, -3, 1, -OFFSET)
                TabRight.Position = UDim2.new(1, 0, 0, OFFSET)
                TabRight.Size     = UDim2.new(0.5, -3, 1, -OFFSET)
            end
            ApplyOffset()

            local origRefresh = Tab.RefreshSides
            Tab.RefreshSides = function(self)
                origRefresh(self)
                ApplyOffset()
            end

            return {
                Banner     = Banner,
                TitleLabel = TitleLabel,
                SetTitle   = function(_, text) TitleLabel.Text = text end,
            }
        end

        BindTabMethodsAndEvents(Tab, Name, TabRow, TabButton, TabIndicator, TabLabel, TabIcon, TabButtonData, TabContainer, function()
            Library:DestroyCollection(Tab.DependencyGroupboxes)
            Library:DestroyCollection(Tab.Tabboxes)
            Library:DestroyCollection(Tab.Groupboxes)
        end)

        return Tab
    end

    function Window:AddKeyTab(...)
        local Name, Icon = ParseTabArgs("Tab", ...)
        Icon = Icon or "rbxassetid://113969619760808"
        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)

        local TabRow, TabButton, TabIndicator, TabLabel, TabIcon, TabButtonData =
            CreateSidebarTabButton(Name, Icon, false)

        -- Tab container
        local TabContainer = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            CanvasSize = UDim2.fromScale(0, 0),
            ScrollBarThickness = 0,
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            Parent = Container,
        })
        New("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Padding = UDim.new(0, 8),
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = TabContainer,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 1),
            PaddingRight = UDim.new(0, 1),
            Parent = TabContainer,
        })

        -- Tab
        local Tab = {
            Title = Name,
            Elements = {},
            IsKeyTab = true,
            Window = Window,
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Box,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Box,
                })
            )

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = 14,
                Parent = Holder,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
            )

            Button.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then
                    return
                end

                if not Library:MouseIsOverFrame(Button, Input.Position) then
                    return
                end

                Callback(Box.Text)
            end)
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        BindTabMethodsAndEvents(Tab, Name, TabRow, TabButton, TabIndicator, TabLabel, TabIcon, TabButtonData, TabContainer)

        return Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}
        local DialogScale
        local DialogDestroyed = false
        local DialogVisible = not Info.StartHidden

        if Window.ActiveDialog then
            Window.ActiveDialog:Dismiss()
        end

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = false,
            ZIndex = 9000,
            Visible = DialogVisible,
            Parent = MainFrame,
        })
        if DialogVisible then
            TweenService:Create(DialogOverlay, Library.TweenInfo, {
                BackgroundTransparency = 0.5,
            }):Play()
        end

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(Info.Width or 300, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 9001,
            Parent = DialogOverlay,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = DialogFrame,
            })
        )
        Library:AddOutline(DialogFrame)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 9002,
            Parent = DialogFrame,
        })
        DialogScale = New("UIScale", {
            Scale = Library.DPIScale * 0.95,
            Parent = DialogFrame,
        })
        if DialogVisible then
            TweenService:Create(DialogScale, Library.TweenInfo, {
                Scale = Library.DPIScale
            }):Play()
        end
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 9002,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 9002,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                local IconImg = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(16, 16),
                    Image = ParsedIcon.Url,
                    ImageColor3 = "FontColor",
                    ImageRectOffset = ParsedIcon.ImageRectOffset,
                    ImageRectSize = ParsedIcon.ImageRectSize,
                    LayoutOrder = 1,
                    ZIndex = 9002,
                    Parent = TitleRow,
                })
                if Info.TitleColor then
                    IconImg.ImageColor3 = Info.TitleColor
                end
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Title,
            TextSize = 18,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 9002,
            Parent = TitleRow,
        })
        if Info.TitleColor then
            TitleLabel.TextColor3 = Info.TitleColor
        end

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextSize = 14,
            TextTransparency = Info.DescriptionColor and 0 or 0.2,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 9002,
            Parent = HeaderContainer,
        })
        if Info.DescriptionColor then
            DescriptionLabel.TextColor3 = Info.DescriptionColor
        end

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 9002,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })
        
        local _Sep2 = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 9002,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 9002,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Info.ButtonsSide == "Left" and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Elements = {},
            Container = DialogContainer,
            Window = Window,
            Visible = DialogVisible,
            Destroyed = false,
            FooterButtons = FooterButtonsList,
        }

        function Dialog:Resize()
            local MaxWidth = MainFrame.AbsoluteSize.X * 0.75
            local MinWidth = 400

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = Info.Width or MinWidth
            if not Info.Width and HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            elseif Info.Width then
                TargetWidth = math.min(math.max(Info.Width, 280), MaxWidth)
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, Library.Scheme.Font, 14, TargetWidth - 30)
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:SetSize(Width)
            if type(Width) == "number" then
                Info.Width = Width
            end
            Dialog:Resize()
        end

        function Dialog:IsVisible()
            return Dialog.Visible == true
        end

        function Dialog:Show()
            if DialogDestroyed or Dialog.Visible then
                return
            end

            if Window.ActiveDialog and Window.ActiveDialog ~= Dialog then
                Window.ActiveDialog:Dismiss()
            end

            Dialog.Visible = true
            Window.ActiveDialog = Dialog
            Library.ActiveDialog = Dialog
            DialogOverlay.Visible = true
            DialogOverlay.BackgroundTransparency = 1
            DialogScale.Scale = Library.DPIScale * 0.95

            TweenService:Create(DialogOverlay, Library.TweenInfo, {
                BackgroundTransparency = 0.5,
            }):Play()
            TweenService:Create(DialogScale, Library.TweenInfo, {
                Scale = Library.DPIScale
            }):Play()

            if Info.OnShow then
                Library:SafeCallback(Info.OnShow, Dialog)
            end
        end

        function Dialog:Dismiss()
            if DialogDestroyed or not Dialog.Visible then
                return
            end

            Dialog.Visible = false
            if Window.ActiveDialog == Dialog then
                Window.ActiveDialog = nil
            end
            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end
            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.95 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()
            
            task.delay(Library.TweenInfo.Time, function()
                if DialogDestroyed then
                    return
                end
                DialogOverlay.Visible = false
            end)

            if Info.OnDismiss then
                Library:SafeCallback(Info.OnDismiss, Dialog)
            end

            if Info.AutoDestroy then
                task.delay(Library.TweenInfo.Time, function()
                    if not DialogDestroyed then
                        Dialog:Destroy()
                    end
                end)
            end
        end

        function Dialog:Destroy()
            if DialogDestroyed then
                return
            end

            DialogDestroyed = true
            Dialog.Destroyed = true
            Dialog.Visible = false

            if Window.ActiveDialog == Dialog then
                Window.ActiveDialog = nil
            end
            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end

            local buttonsToRemove = {}
            for buttonIdx in FooterButtonsList do
                table.insert(buttonsToRemove, buttonIdx)
            end
            for _, buttonIdx in buttonsToRemove do
                Dialog:RemoveFooterButton(buttonIdx)
            end

            if Info.OnDestroy then
                Library:SafeCallback(Info.OnDestroy, Dialog)
            end

            Window.Dialogues[Idx] = nil
            Library.Dialogues[Idx] = nil

            if DialogOverlay and DialogOverlay.Parent then
                DialogOverlay:Destroy()
            end
        end

        DialogOverlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
                Dialog:Resize()
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonVariant(ButtonIdx, NewVariant)
            local BtnWrap = FooterButtonsList[ButtonIdx]
            if not BtnWrap then
                return
            end

            local BtnColor = Library.Scheme.MainColor
            local TextColor = Library.Scheme.FontColor

            if NewVariant == "Primary" then
                BtnColor = Library.Scheme.FontColor
                TextColor = Library.Scheme.BackgroundColor
            elseif NewVariant == "Destructive" then
                BtnColor = Color3.fromRGB(220, 38, 38)
                TextColor = Color3.new(1, 1, 1)
            elseif NewVariant == "Ghost" then
                BtnColor = Library.Scheme.BackgroundColor
            end

            BtnWrap.Variant = NewVariant
            BtnWrap.ActiveColor = BtnColor
            BtnWrap.HoverColor = NewVariant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(BtnColor, 10)
            BtnWrap.TextBtn.BackgroundColor3 = BtnColor
            BtnWrap.Label.TextColor3 = TextColor
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 9002,
                Parent = ButtonsHolder,
            })
            
            local BtnColor = "MainColor"
            local Variant = ButtonInfo.Variant or "Primary"
            
            if Variant == "Primary" then
                BtnColor = "FontColor"
            elseif Variant == "Destructive" then
                BtnColor = Color3.fromRGB(220, 38, 38)
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 9002,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", { 
                    CornerRadius = UDim.new(0, Library.CornerRadius), 
                    Parent = TextBtn 
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end
            
            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 14,
                ZIndex = 9002,
                Parent = TextBtn,
            })
            
            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", { 
                        CornerRadius = UDim.new(0, Library.CornerRadius), 
                        Parent = ProgressBar 
                    })
                )
            end

            local IsActive = WaitTime <= 0
            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            local ButtonWrap = {
                Container = ButtonContainer,
                TextBtn = TextBtn,
                Label = BtnLabel,
                Variant = Variant,
                ActiveColor = ActiveColor,
                HoverColor = HoverColor,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ButtonWrap.HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ButtonWrap.ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                TweenService:Create(ProgressBar, TweenInfo.new(WaitTime, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 0, 2)
                }):Play()
                
                task.delay(WaitTime, function()
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
                        TweenService:Create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
            if ButtonInfo.Disabled then
                ButtonWrap:SetDisabled(true)
            end
            Dialog:Resize()
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Window.Dialogues[Idx] = Dialog
        Library.Dialogues[Idx] = Dialog

        Dialog:Resize()
        
        if DialogVisible then
            Window.ActiveDialog = Dialog
            Library.ActiveDialog = Dialog
        end
        return Dialog
    end

    function Window:SetVisible(Value: boolean)
        if Window.Destroyed then
            return
        end

        local ModalElement = Library:GetModalElement()
        Window.Visible = Value
        MainFrame.Visible = Value

        if Value then
            Window:SetActive()
        end

        Library.Toggled = Library:IsAnyWindowVisible()

        if WindowInfo.UnlockMouseWhileOpen and ModalElement then
            ModalElement.Modal = Value
        end

        if not Library.Toggled then
            TooltipLabel.Visible = false

            Library:CloseTransientElements()
        end
    end

    function Window:Show()
        Window:SetVisible(true)
    end

    function Window:Hide()
        if Window.Destroyed then
            return
        end

        if Window.ActiveDialog and type(Window.ActiveDialog.Dismiss) == "function" then
            pcall(function()
                Window.ActiveDialog:Dismiss()
            end)
        end

        Window:SetVisible(false)

        if Library.ActiveWindow == Window then
            Library.ActiveWindow = nil
            Library.ActiveTab = nil
            Library.Searching = false
            Library.SearchText = ""
            Library.ActiveDialog = nil

            for index = #Library.Windows, 1, -1 do
                local Candidate = Library.Windows[index]
                if type(Candidate) == "table" and Candidate.Visible then
                    Candidate:SetActive()
                    break
                end
            end
        end
    end

    function Window:Toggle(Value: boolean?)
        if Window.Destroyed then
            return
        end

        if typeof(Value) == "boolean" then
            Window:SetVisible(Value)
        else
            Window:SetVisible(not Window.Visible)
        end
    end

    function Library:Toggle(Value: boolean?, TargetWindow)
        local WindowTarget = TargetWindow or Library.ActiveWindow or Window
        if WindowTarget and type(WindowTarget.Toggle) == "function" then
            WindowTarget:Toggle(Value)
        end
    end

    if WindowInfo.EnableSidebarResize then
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartWidth

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })

        BindDragSession(SidebarGrabber, {
            OnStart = function()
                Library.CantDragForced = true
                StartWidth = Window:GetSidebarWidth()
            end,
            OnEnd = function()
                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()
            end,
            ShouldCancel = function()
                return not Library.Toggled or not (ScreenGui and ScreenGui.Parent)
            end,
            OnMove = function(Delta)
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end,
        })
    end
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow then
        task.defer(function()
            Window:Show()
        end)
    end

    local ShouldShowToggle = WindowInfo.ShowToggleButton
    if ShouldShowToggle then
        local ButtonSize = Library.IsMobile and 42 or 50

        if Library.IsMobile then
            task.defer(function()
                task.wait()
                Library:SetDPIScale(75)
            end)
        end

        WindowToggleButton = Library:AddDraggableButton("", function()
            Window:Toggle()
        end, true)
        
        WindowToggleButton:SetIcon("rbxassetid://86720583626882", ButtonSize)
        
        local IconImage = WindowToggleButton.Button:FindFirstChildWhichIsA("ImageLabel")
        if IconImage then
            IconImage.ImageColor3 = Color3.new(1, 1, 1)
            IconImage.Size = UDim2.fromScale(0.8, 0.8)
        end

        WindowToggleButton.Button.AnchorPoint = Vector2.new(0, 1)
        WindowToggleButton.Button.Position = UDim2.new(0, 10, 1, -10)
    end

    -- Build
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end)

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
        end

        if UserInputService:GetFocusedTextBox() then
            return
        end

        local ActiveWindow = Library.ActiveWindow
        local ToggleKeybind = Library:GetWindowToggleKeybind(ActiveWindow)

        if
            (
                typeof(ToggleKeybind) == "table"
                and ToggleKeybind.Type == "KeyPicker"
                and Input.KeyCode.Name == ToggleKeybind.Value
            ) or Input.KeyCode == ToggleKeybind
        then
            Library:Toggle(nil, ActiveWindow)
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    function Window:AddTabs(Specs)
        local tabs = {}
        for _, spec in ipairs(Specs or {}) do
            tabs[spec.Key] = Window:AddTab(spec.Title or spec.Key, spec.Asset, spec.Description)
        end
        return tabs
    end

    if WindowInfo.Footer == "" then
        Library:TaskSpawn(function()
            local gameName = Library:GetGameName()
            if type(gameName) == "string" and gameName ~= "" and not Window.Destroyed and WindowInfo.Footer == "" then
                Window:SetFooter(gameName)
            end
        end)
    end

    return Window
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

function Library:BuildConfigPanel(settingsTab, saveManager, options)
    assert(typeof(settingsTab) == "table", "settingsTab must be a tab")
    assert(type(saveManager) == "table", "saveManager must be a table")

    local panelOptions = type(options) == "table" and options or {}
    local boxName = panelOptions.Name or "Setting"
    local boxIcon = panelOptions.Icon or "rbxassetid://95940780435079"
    local tabName = panelOptions.TabName or ""
    local tabIcon = panelOptions.TabIcon or "rbxassetid://122811892296432"

    local tabbox = settingsTab:AddRightCollapsibleTabbox(boxName, boxIcon)
    local tab = tabbox:AddTab(tabName, tabIcon)

    if type(saveManager.BuildManagedConfigSection) == "function" then
        saveManager:BuildManagedConfigSection(tab)
    else
        saveManager:BuildConfigSection(tab)
    end

    return tabbox, tab
end

function Library:BuildDefaultSettingsTab(SettingsTab, Window, SaveManager, ProjectConfig)
    assert(typeof(SettingsTab) == "table", "SettingsTab must be a tab")

    local menuTab = SettingsTab:AddSingleCollapsibleTab("Left", "Menu", "rbxassetid://121879189012078")

    if not Library.IsMobile then
        menuTab:AddLabel("Menu"):AddKeyPicker("MenuKeybind", {
            Default = "U",
            NoUI = true,
            Text = "Menu keybind",
            Modes = { "Toggle", "Hold" },
            Mode = "Toggle",
        })

        if Window and Options.MenuKeybind and type(Window.SetToggleKeybind) == "function" then
            Window:SetToggleKeybind(Options.MenuKeybind)
        end
    end

    menuTab:AddToggle("AutoShowUI", {
        Text = "Show UI",
        Default = false,
    })

    if not Library.IsMobile then
        menuTab:AddToggle("KeybindMenuOpen", {
            Default = Library.KeybindFrame.Visible,
            Text = "Key Bind Menu",
            Callback = function(value)
                Library.KeybindFrame.Visible = value
            end,
        })
    end

    menuTab:AddDivider()
    menuTab:AddDropdown("DPIDropdown", {
        Values = { "50%", "75%", "100%" },
        Default = Library.IsMobile and "75%" or "100%",
        Text = "",
        Callback = function(Value)
            Value = Value:gsub("%%", "")
            Library:SetDPIScale(tonumber(Value))
        end,
    })

    local unloadHandler = type(ProjectConfig) == "table" and ProjectConfig.OnUnload or nil
    menuTab:AddButton("Unload", function()
        if type(unloadHandler) == "function" then
            unloadHandler()
        else
            Library:Unload()
        end
    end)

    local settingsPanel, settingsPanelTab
    if type(SaveManager) == "table" then
        if type(ProjectConfig) == "table" and type(SaveManager.ConfigureProject) == "function" then
            SaveManager:ConfigureProject(ProjectConfig)
        end
        settingsPanel, settingsPanelTab = Library:BuildConfigPanel(SettingsTab, SaveManager)
    end

    if Window and Toggles.AutoShowUI and Toggles.AutoShowUI.Value == true and type(Window.Show) == "function" then
        Library:TaskDefer(function()
            if not Window.Destroyed and not Window.Visible then
                Window:Show()
            end
        end)
    end

    return menuTab, settingsPanel, settingsPanelTab
end

getgenv().Library = Library
getgenv().MidgardLibrary = Library
return Library
