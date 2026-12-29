
--[[
  BALTIKA HUB v3.0 REWORK | Murder Mystery 2
  Меню: RightShift (ПК) / круглая кнопка (мобиль)
  Конфиги: workspace/BHUB rework/Games/MM2/<имя>.json
  Ассеты: github.com/BALTIKAx13/BHUB-MM3 (загружаются по мере необходимости)
]]
local G = (getgenv and getgenv()) or _G
if G.BaltikaHub and G.BaltikaHub.Unload then pcall(G.BaltikaHub.Unload) end
if not game:IsLoaded() then game.Loaded:Wait() end

Players = game:GetService("Players")
RunService = game:GetService("RunService")
UIS = game:GetService("UserInputService")
Workspace = game:GetService("Workspace")
Lighting = game:GetService("Lighting")
RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
HttpService = game:GetService("HttpService")
TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local InsertService = game:GetService("InsertService")
local CoreGui = game:GetService("CoreGui")
LP = Players.LocalPlayer
Mouse = LP:GetMouse()

Hub = {conns = {}, cleanups = {}, alive = true, flags = {}, flagCtl = {}}
function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(Hub.conns, c)
	return c
end
function onUnload(fn) table.insert(Hub.cleanups, fn) end
function disconnectAll()
	for _, c in ipairs(Hub.conns) do pcall(function() c:Disconnect() end) end
	Hub.conns = {}
end
function Hub.unload()
	if not Hub.alive then return end
	Hub.alive = false
	for i = #Hub.cleanups, 1, -1 do pcall(Hub.cleanups[i]) end
	Hub.cleanups = {}
	disconnectAll()
	pcall(function() if Hub.Win then if Hub.Win.Destroy then Hub.Win:Destroy() elseif Hub.Win.destroy then Hub.Win:destroy() end end end)
	notify("BALTIKA HUB", "Выгружено", "info")
end
do
	local G = (getgenv and getgenv()) or _G
	G.BaltikaHub = {Unload = Hub.unload}
end

function guiParent()
	local ok, hui = pcall(function() return gethui and gethui() end)
	if ok and hui then return hui end
	ok, hui = pcall(function() return CoreGui end)
	if ok and hui then return hui end
	return LP:WaitForChild("PlayerGui")
end
function protect(gui)
	pcall(function()
		if syn and syn.protect_gui then syn.protect_gui(gui) end
		if protectgui then protectgui(gui) end
	end)
end

function camera() return Workspace.CurrentCamera end
function getChar() return LP.Character end
function getHum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
function getRoot() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end
function getHead() local c = LP.Character; return c and c:FindFirstChild("Head") end
function alive(character)
	character = character or LP.Character
	if not character then return false end
	local h = character:FindFirstChildOfClass("Humanoid")
	return h and h.Health > 0 and character:FindFirstChild("HumanoidRootPart") ~= nil
end
function spawnLoop(delay, fn)
	task.spawn(function()
		while Hub.alive do
			local ok, err = pcall(fn)
			if not ok then warn("[BHUB] " .. tostring(err)) end
			task.wait(delay)
		end
	end)
end
function heartbeat(fn)
	return connect(RunService.Heartbeat, fn)
end
function renderStep(fn)
	return connect(RunService.RenderStepped, fn)
end
function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
local function lerp(a, b, t) return a + (b - a) * t end
local function round(v, n)
	local m = 10 ^ (n or 0)
	return math.floor(v * m + 0.5) / m
end
local function plrList()
	local t = {}
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(t, p) end end
	return t
end
local function findPlr(name)
	if not name then return nil end
	name = name:lower()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and (p.Name:lower():sub(1, #name) == name or p.DisplayName:lower():sub(1, #name) == name) then return p end
	end
	return nil
end
function isMobile()
	return UIS.TouchEnabled and not UIS.KeyboardEnabled
end

local NotifGui = Instance.new("ScreenGui")
NotifGui.Name = "BHUB_Notifications"
NotifGui.ResetOnSpawn = false
NotifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
NotifGui.DisplayOrder = 999999
protect(NotifGui)
NotifGui.Parent = guiParent()
local NotifHolder = Instance.new("Frame")
NotifHolder.Name = "Holder"
NotifHolder.BackgroundTransparency = 1
NotifHolder.AnchorPoint = Vector2.new(1, 1)
NotifHolder.Position = UDim2.new(1, -12, 1, -12)
NotifHolder.Size = UDim2.new(0, 300, 1, -24)
NotifHolder.Parent = NotifGui
local NotifLayout = Instance.new("UIListLayout")
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.Padding = UDim.new(0, 6)
NotifLayout.Parent = NotifHolder

local NOTIF_COLORS = {
	info = Color3.fromRGB(90, 160, 255),
	success = Color3.fromRGB(80, 220, 120),
	warning = Color3.fromRGB(250, 190, 40),
	error = Color3.fromRGB(250, 80, 80),
}
function notify(title, text, kind)
	kind = kind or "info"
	task.spawn(function()
		local accent = NOTIF_COLORS[kind] or NOTIF_COLORS.info
		local f = Instance.new("Frame")
		f.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
		f.BackgroundTransparency = 0.06
		f.BorderSizePixel = 0
		f.Size = UDim2.new(1, 0, 0, 0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		f.ClipsDescendants = true
		f.Parent = NotifHolder
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = f
		local stroke = Instance.new("UIStroke")
		stroke.Color = accent
		stroke.Thickness = 1
		stroke.Transparency = 0.55
		stroke.Parent = f
		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = accent
		bar.BorderSizePixel = 0
		bar.Size = UDim2.new(0, 3, 1, 0)
		bar.Parent = f
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0, 3)
		bc.Parent = bar
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 12)
		pad.PaddingRight = UDim.new(0, 10)
		pad.PaddingTop = UDim.new(0, 8)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.Parent = f
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, 0, 0, 14)
		t.Font = Enum.Font.GothamBold
		t.TextSize = 13
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = accent
		t.Text = tostring(title)
		t.Parent = f
		local b = Instance.new("TextLabel")
		b.BackgroundTransparency = 1
		b.Position = UDim2.new(0, 0, 0, 16)
		b.Size = UDim2.new(1, 0, 0, 0)
		b.AutomaticSize = Enum.AutomaticSize.Y
		b.Font = Enum.Font.Gotham
		b.TextSize = 12
		b.TextWrapped = true
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextColor3 = Color3.fromRGB(215, 215, 225)
		b.Text = tostring(text)
		b.Parent = f
		f.BackgroundTransparency = 1
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("TextLabel") then d.TextTransparency = 1 end
		end
		bar.BackgroundTransparency = 1
		stroke.Transparency = 1
		TweenService:Create(f, TweenInfo.new(0.25), {BackgroundTransparency = 0.06}):Play()
		TweenService:Create(bar, TweenInfo.new(0.25), {BackgroundTransparency = 0}):Play()
		TweenService:Create(stroke, TweenInfo.new(0.25), {Transparency = 0.55}):Play()
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("TextLabel") then TweenService:Create(d, TweenInfo.new(0.25), {TextTransparency = 0}):Play() end
		end
		task.wait(3.5)
		local tw = TweenService:Create(f, TweenInfo.new(0.3), {BackgroundTransparency = 1})
		tw:Play()
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("TextLabel") then TweenService:Create(d, TweenInfo.new(0.3), {TextTransparency = 1}):Play() end
		end
		TweenService:Create(bar, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
		TweenService:Create(stroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
		tw.Completed:Wait()
		f:Destroy()
	end)
end
onUnload(function() pcall(function() NotifGui:Destroy() end) end)

local AssetCache = {}
local ASSET_REPO = "https://raw.githubusercontent.com/BALTIKAx13/BHUB-MM3/main/assets/"
local function assetUrl(path)
	return ASSET_REPO .. path
end
local function getAsset(path)
	if AssetCache[path] then return AssetCache[path] end
	local gca = getcustomasset or getsynasset
	if not gca or not writefile then return nil end
	local fname = "BHUB rework/Games/MM2/assets/" .. path:gsub("/", "_")
	local ok, res = pcall(function()
		if not isfile(fname) then
			local data = game:HttpGet(assetUrl(path))
			if data and #data > 100 then writefile(fname, data) else return nil end
		end
		return gca(fname)
	end)
	if ok and res then AssetCache[path] = res return res end
	return nil
end
function httpGet(url)
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok then return res end
	return nil
end
function httpPost(url, body)
	local req = request or http_request or (syn and syn.request) or (http and http.request)
	if not req then return false end
	local ok = pcall(function()
		req({Url = url, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = body})
	end)
	return ok
end

ICON_DATA = {}
ICON_DATA.NAMES = [=[align-vertical-distribute-center,chevron-down,list-restart,table-cells-split,gavel,dna-off,refresh-ccw-dot,venus,bean,circle-question-mark,folder-code,bolt,heater,feather,align-horizontal-distribute-center,grip-vertical,pill-bottle,person-standing,badge-swiss-franc,between-horizontal-end,file-braces-corner,rotate-cw,house-plus,bus-front,shield-ellipsis,between-vertical-end,globe-lock,tags,concierge-bell,bookmark-minus,plant-pot,file-down,picture-in-picture,messages-square,scissors,file-check-corner,phone-call,anchor,hand-helping,text-wrap,birdhouse,wifi-off,cloud-alert,message-square,cloud-download,folder-plus,cctv-off,notebook-dot,mirror-round,user-round,pointer,between-horizontal-start,chevrons-up-down,brush,message-circle-more,parentheses,book-up-2,flame,chevrons-up,square-dashed,square-mouse-pointer,superscript,signal,wifi-cog,hexagon,navigation-2-off,eye-off,arrows-up-from-line,file-code-corner,square-centerline-dashed-horizontal,panels-right-bottom,scaling,hash,arrow-left-from-line,ship,ticket-percent,calendar-clock,x,non-binary,voicemail,presentation,tree-palm,badge,captions-off,align-vertical-justify-center,download,mouse-right,lens-convex,shrimp-off,focus,diamond-percent,arrow-big-up,volume-x,mouse-pointer-click,face-slightly-smiling-plus,hard-drive,grid-2x2-x,package-minus,cloud,pipette,corner-left-down,badge-cent,cloud-lightning,user-round-pen,arrow-left-to-line,book-open-text,monitor-cloud,parking-meter,cat,heart-handshake,dam,trees,ham,circle-pause,chess-king,bean-off,clef-alto,separator-horizontal,ambulance,globe-code,citrus,phone-missed,calendar-off,chart-column,battery-medium,square-minus,star-check,decimals-arrow-left,folder-output,menu,bangladeshi-taka,image-down,terminal,building-complex-plus,circle-dot-dashed,medal,cake-slice,git-graph,armchair,tickets,qr-code,copy,goal,book-bookmark,trending-down,creative-commons,layers-arrow-down,ev-charger,user-star,road,nfc,align-center-horizontal,car,notebook-tabs,ear,videotape,sun-moon,chart-scatter,podium,toolbox,calendar,calendar-cog,gallery-horizontal,clipboard-x,list-sort-ascending,book-open,circle-pile,rectangle-ellipsis,badge-plus,badge-info,file-headphone,bow-arrow,clipboard-pen-line,user-round-key,folder-search,utensils-crossed,arrow-up,arrow-up-from-dot,align-vertical-justify-start,layers-minus,pause,shrub,flag,biceps-flexed,align-horizontal-distribute-end,donut,calendar-plus-2,move-vertical,file-pen-line,badge-russian-ruble,radius,pilcrow,corner-left-up,georgian-lari,cable,book-user,square-arrow-down,circle-plus,view,cctv,circle-arrow-left,square-off,octagon-alert,panel-bottom-dashed,book-a,align-end-vertical,thumbs-up,globe,rabbit,layers-plus,door-stairwell,banknote-arrow-down,message-square-off,dice-4,message-circle-x,folder-x,message-circle-warning,map,move,arrow-up-left,award,arrow-down-wide-narrow,unfold-horizontal,lens-concave,zoom-out,motorbike,music-4,zoom-in,shield-x,file-volume,disc-3,file-signal,columns-4,archive-x,zodiac-virgo,square-dashed-kanban,mouse-pointer-2,clock-arrow-up,clock-fading,pencil-sparkles,library-big,vegan,star-plus,file-check,clef-bass,message-circle-plus,user-key,credit-card-plus,zodiac-pisces,fast-forward,user-pen,chess-knight,wifi-pen,files,send-to-back,alarm-clock,microscope,zodiac-libra,zodiac-leo,zodiac-gemini,shopping-basket,send,smartphone,square-dashed-bottom,zodiac-aries,zodiac-aquarius,land-plot,wind-arrow-down,germ-off,brush-cleaning,skip-back,x-line-top,book-audio,octagon-minus,file-scan,cupcake,midi-port,message-square-dashed,shield-check,worm,chevrons-left,workflow,umbrella,skip-forward,clipboard-copy,map-pin-off,arrow-up-from-line,circle-chevron-up,wine-off,wine,circle-small,align-vertical-space-between,lamp-desk,circle-arrow-up,zap,beaker,timeline,panel-left-right-dashed,wifi-sync,paintbrush,sliders-vertical,broccoli,wifi-high,wifi,chevron-up,triangles-centerline-dashed-horizontal,whistle,pen-tool,database-check,wheat-off,form,pencil-ruler,dna,arrow-big-down-dash,chart-area,bug-off,wheat,weight-tilde,card-sim,weight,server-crash,map-pin-search,flask-round,eye-dashed,webcam-off,ellipse,spell-check,webcam,waypoints,popcorn,blocks,waves-vertical,layer-arrow-up,microchip,waves-ladder,badge-minus,cloud-sun,circle,shield-alert,waves-horizontal,phone-incoming,map-minus,waves-arrow-down,watch,separator-vertical,washing-machine,heart-minus,scan-square,ampersands,wand-sparkles,user-search,magnet,fence,wallpaper,square-user-round,wallet-minimal,wallet-cards,sunrise,strikethrough,calendar-days,folder-bookmark,wallet,banknote-arrow-up,layout-arrow-right,vote,dollar-sign,message-square-quote,volume-off,ruler-dimension-line,volume-1,list-minus,cloud-hail,volume,eye-closed,app-window-mac,volleyball,ellipsis,copy-check,clock-arrow-right,satellite,bookmark-plus,virus,folder-key,coffee,circle-power,ligature,hourglass,tickets-plane,folder-git,video,bomb,layers-2,battery-full,sparkle,line-dot-bottom-vertical,chart-gantt,folder-tree,command,badge-dollar-sign,align-start-vertical,briefcase-conveyor-belt,message-circle-question-mark,vibrate,bluetooth-off,venus-and-mars,square-square,cannabis,equal-approximately-not,book,grip-horizontal,circle-minus,audio-waveform,moon-star,arrow-down-narrow-wide,ghost,database-backup,wand,receipt-turkish-lira,vector-polygon,calendar-minus-2,copy-minus,vault,folder-input,book-image,badge-x,mouse-left,tag-plus,shirt,van,server-off,move-up,message-circle-dashed,utensils,plug-2,users-round,chess-rook,brackets,calendar-heart,list-ordered,users,star-x,mic-off,user-x,arrow-big-left,square-split-horizontal,triangle-alert,user-round-x,clover,sun-snow,sofa,user-round-search,handbag,funnel-x,map-pin,clock-2,calendar-fold,fish-off,baby,database-x,fold-vertical,user-round-group,hop,face-angry,user-round-cog,cigarette,calendar-chevrons-right,user-round-check,user-round-arrow-left,diamond-plus,refrigerator,file-chart-column,triangle-dashed,git-pull-request-closed,badge-check,user-minus,user-lock,layers-arrow-up,plug-zap,heading-4,chess-queen,graduation-cap,grid-3x2,zodiac-sagittarius,square-dashed-x-corner,square-dashed-bottom-code,clock-7,ethernet-port,scan-text,user-group,shower-head,equal-not,user-cog,move-down,clock-arrow-down,ticket-slash,ruler,settings-2,user,circle-user-round,usb-c-port,layers,list-filter,map-pin-check,egg-off,upload,cog,dog,unplug,swords,spotlight,panel-right-dashed,signal-zero,paper-bag,truck-electric,unlink,check-line,university,bubbles,bot,chart-bar-increasing,ungroup,playing-card,air-vent,unfold-vertical,dot,ice-cream-cone,mouth,file-symlink,clipboard-paste,chevron-last,book-heart,undo-2,circle-parking,globe-check,cloud-check,panel-left,circle-chevron-right,undo,underline,squares-unite,arrow-down-up,git-fork,forward,brain-circuit,between-vertical-start,database,panel-right,umbrella-off,type-outline,flower,log-out,git-branch-plus,clipboard-minus,file-text,trending-up,fire-extinguisher,fan,table-rows-split,milk-off,tv-minimal,cloud-upload,banknote,turntable,message-circle-dashed-check,drumstick,turkish-lira,calendar-search,tube-lotion,line-dot-top-vertical,bell-ring,circle-chevron-left,truck,arrow-down,arrow-up-down,folder-dot,trophy,case-lower,whole-word,monitor,disc-2,trending-up-down,folder-cog,user-shield,triangle,tv-minimal-play,circle-stop,align-vertical-space-around,switch-camera,tree-deciduous,square-chart-gantt,arrow-big-down,circle-parking-off,calendar-x-2,user-plus,move-diagonal-2,bandage,gallery-horizontal-end,panel-top-dashed,transgender,chess-bishop,tram-front,train-front-tunnel,train-front,refresh-cw-off,audio-lines,traffic-cone,tractor,toothbrush,tower-control,rocket,fish,ear-off,touchpad-off,save-check,touchpad,torus,printer,megaphone-off,tornado,arrow-big-right,section,file-clock,toothbrush-sparkles,toy-brick,square-chevron-down,dice-1,drill,app-window,robot-vacuum,hand-metal,tool-case,spell-check-2,toilet,squirrel,list-plus,toggle-left,rotate-ccw-key,timer-reset,chart-pie,paw-print,timer,copy-slash,wind,ticket-x,layout-panel-left,moon,circle-percent,ticket-minus,circle-arrow-out-down-right,square-x,italic,chart-column-increasing,layout-freeform,step-forward,message-square-diff,a-arrow-down,broom-sparkles,sticker,tic-tac-toe,move-left,thermometer-sun,thermometer-snowflake,thermometer,theater,import,badge-turkish-lira,square-terminal,file-music,logs,beef,faucet,file-user,text-quote,square-radical,lightbulb,image-upscale,book-type,text-cursor-input,signpost-big,text-cursor,cloudy,helicopter,square-percent,text-align-justify,navigation-off,arrow-left,car-taxi-front,text-align-end,mouth-off,chevrons-right-left,text-align-center,test-tubes,test-tube-diagonal,brick-wall-fire,square-stack,tent,square-dimensions,face-slightly-smiling,align-end-horizontal,layer-arrow-down,equal,megaphone,calendar-x,telescope,ice-cream-bowl,egg,tangent,save-off,ship-cargo,circle-pound-sterling,video-off,japanese-yen,tally-3,tag,tally-1,library,file-terminal,circle-chevron-down,accessibility,route,square-library,amphora,hourglass-cog,tally-2,tablets,tablet-smartphone,building-complex,remove-formatting,sheet,circle-check-big,table-properties,table-of-contents,map-pinned,corner-down-left,circuit-board,table-columns-split,table-cells-merge,table-2,table,folder-open-dot,book-dashed,syringe,lasso,bluetooth,tree-pine,receipt-indian-rupee,swiss-franc,shield-plus,sunset,sun-medium,sun-dim,can-soda,flask-conical,power,funnel,square-star,folder-sync,monitor-pc,zodiac-ophiuchus,subscript,stretch-vertical,arrow-up-narrow-wide,fishing-hook,stretch-horizontal,maximize-2,stone,frame,calendar-arrow-down,clock-12,star-minus,heart,sticky-note-x,images,lollipop,book-text,chart-no-axes-column-increasing,lamp-floor,file-plus-corner,image,equal-approximately,badge-euro,bike,angle,gap-vertical,sticky-note-check,sticky-note,stethoscope,step-back,star-off,option,banknote-check,scroll-text,server-plus,repeat,star,stamp,toggle-right,file-x,ferris-wheel,camera-off,squircle,search-slash,repeat-off,squares-exclude,square-user,group,square-text,battery,mic-audio-lines,tent-tree,square-split-vertical,rectangle-horizontal,spade,square-slash,screen-share-off,bitcoin,square-scissors,battery-plus,database-search,square-round-corner,file-diff,joystick,square-plus,square-play,spline-pointer,square-pilcrow,axis-3d,square-pi,message-square-share,binoculars,square-pause,calendar-range,square-parking,rose,euro,mail-minus,square-m,square-kanban,square-function,pyramid,clipboard-pen,bottle-wine,alarm-clock-off,square-equal,list,square-dot,square-arrow-right,dome,badge-pound-sterling,bookmark-check,square-divide,wrench-off,shopping-bag,a-arrow-up,clock-check,shrink,chevrons-down,vibrate-off,face-grinning,zodiac-cancer,square-code,file-code,square-chevron-up,carton-off,credit-card-reader,paintbrush-vertical,cassette-tape,battery-low,square-chevron-left,receipt-japanese-yen,signpost,snail,calendar-arrow-up,landmark,fish-symbol,trash-off,loader,bold,dice-2,file-type,clipboard-clock,beer,lectern,square-centerline-dashed-vertical,square-bottom-dashed-scissors,square-bookmark,binary,move-diagonal,square-asterisk,door-closed,square-arrow-up-right,layout-template,rows-4,piano,square-arrow-right-exit,bookmark-off,hand-heart,square-arrow-right-enter,scan-qr-code,message-square-check,square-arrow-out-up-right,square-arrow-out-up-left,monitor-play,brain,square-arrow-out-down-left,server-cog,square-arrow-down-right,key,clock-11,gap-horizontal,ticket-plus,arrow-up-0-1,bell-electric,square,heading,book-open-check,panel-top-close,lasso-select,sprout,spray-can,sport-shoe,shield-off,bus,search-alert,audio-lines-x,chart-no-axes-gantt,file-spreadsheet,percent,clipboard-list,speech,contact-round,speaker,keyboard-off,sparkles,file-badge,battery-warning,mail-question-mark,arrow-down-from-line,briefcase,biohazard,rectangle-circle,braces,scale-3d,panel-top-bottom-dashed,mail-x,square-dashed-mouse-pointer,square-sparkles,lock-open,file-play,pizza,list-indent-decrease,arrow-up-wide-narrow,soup,clock-5,solar-panel,rotate-ccw,align-horizontal-justify-center,soap-dispenser-droplet,antenna,memory-stick,scan-eye,snowflake,square-check,heart-plus,smartphone-nfc,map-pin-minus-inside,git-merge,gallery-vertical-end,square-dashed-plus,hand-coins,zodiac-capricorn,wifi-low,sliders-horizontal,clock,file-pen,git-compare-arrows,cloud-sun-rain,align-horizontal-justify-start,power-off,mail-badge,skull,calendar-plus,siren,arrow-down-z-a,bath,signature,unlink-2,signal-medium,shopping-cart-minus,folder-check,signal-low,book-key,ribbon,microwave,calculator,gallery-vertical,sigma,shuffle,square-dashed-text,map-pin-pen,move-up-left,shrimp,folder-heart,hard-drive-upload,monitor-speaker,shopping-cart-plus,arrow-up-a-z,package,square-dashed-top-solid,ship-wheel,shield-user,shield-question-mark,swatch-book,receipt-cent,spool,folder-archive,folder-symlink,can,ban,message-square-x,paint-roller,git-pull-request-draft,archive,shield-lock,shield-keyhole,shield-half,circle-slash-2,shield-cog-corner,cake,cloud-rain,chart-bar,shield-cog,wrench,shield-ban,shield,shelving-unit,flag-triangle-right,shell,gamepad-directional,bell,share,shapes,music-3,chart-bar-big,user-check,proportions,settings,plane,webhook-off,carrot,square-arrow-left,file-cog,circle-dashed,server,send-horizontal,search-x,germ,squares-subtract,search-code,dices,split,list-sort-descending,search,forklift,scroll,alarm-clock-minus,heart-x,eraser,square-sigma,screen-share,bluetooth-connected,rotate-ccw-square,chart-no-axes-column,cannabis-off,folder-kanban,lighthouse,mars-stroke,roller-coaster,school,scan-search,file-box,pickaxe,paint-bucket,glass-water,mic,glasses,piggy-bank,scan-face,cuboid,cloud-off,check-check,activity,axe,plane-takeoff,scan-box,cloud-rain-wind,scan-barcode,scan,copy-x,file-axis-3d,radical,chart-column-decreasing,play-off,bug-play,align-vertical-distribute-start,save-plus,waves-arrow-up,tally-5,headset,save,saudi-riyal,circle-divide,satellite-dish,sandwich,salad,life-buoy,sailboat,external-link,volume-2,battery-charging,russian-ruble,square-arrow-up-left,brick-wall-shield,footprints,rows-3,building,rows-2,router,route-off,tag-x,book-alert,link-2,astroid,bell-minus,image-up,closed-caption,drum,arrow-up-z-a,sun,rotate-cw-fading-clock,rotate-cw-clock,file-key,rotate-ccw-clock,rotate-3d,scissors-line-dashed,house-wifi,robot-arm,rewind,ticket-check,combine,reply,replace-all,mountain,mars,picture-in-picture-2,radio-off,flower-2,replace,squares-intersect,repeat-2,repeat-1,keyboard-music,star-half,playing-cards-fan,code-xml,pencil-line,mails,brain-cog,tablet,regex,pi,trash,book-down,hdmi-port,trailer,case-upper,circle-fading-arrow-up,refresh-cw,croissant,phone,computer,barcode,pin,redo,bed,circle-arrow-right,divide,grape,rectangle-vertical,party-popper,file-chart-pie,rectangle-goggles,file-x-corner,dice-6,receipt-swiss-franc,blender,receipt-russian-ruble,zap-off,square-check-big,receipt-euro,receipt,ratio,laptop-minimal,rat,rainbow,map-pin-minus,omega,chart-spline,message-square-more,radio-receiver,chart-candlestick,radio,arrow-down-a-z,radiation,radar,move-horizontal,file-sliders,quote,square-exclamation-point,cup-soda,puzzle,projector,sword,printer-check,map-pin-x,earth,slice,dice-3,milk,mouse-pointer-ban,crown,circle-slash,circle-star,rotate-cw-square,atom,package-x,bed-double,pound-sterling,circle-dot,file-exclamation-point,hand-fist,message-circle-code,folder-git-2,message-square-code,popsicle,towel-rack,layout-grid,arrow-big-left-dash,plus,dumbbell,plug,playing-cards,houses,scale,play,flashlight,panel-top-open,plane-landing,pin-off,notebook,redo-2,pill,square-menu,pilcrow-left,monitor-smartphone,laptop,scan-line,clock-4,square-arrow-up,book-minus,file-question-mark,chevrons-left-right,phone-off,save-pen,arrow-down-to-line,phone-forwarded,refresh-ccw,venetian-mask,calendar-check-2,phi,spline,banknote-x,git-pull-request-create-arrow,pentagon,circle-check,pencil-off,caravan,pen-off,pen-line,hand-platter,pc-case,timer-off,arrow-big-right-dash,bed-single,parasol,paperclip,backpack,calendar-minus,panels-left-bottom,panel-top,panel-right-open,mic-signal,arrow-down-right,panel-right-close,letters,wifi-zero,panel-left-open,panel-left-dashed,map-pin-plus,hard-drive-download,image-off,panel-bottom-close,panel-bottom,panda,engine,square-chevron-right,mail-search,package-search,bone-fracture,package-plus,package-open,crop,package-2,lambda,ampersand,ad,shopping-cart,align-vertical-justify-end,origami,alarm-smoke,orbit,file-input,clock-8,hand-grab,cloud-cog,blend,hd,radio-tower,list-tree,droplet,line-squiggle,eye,octagon-pause,square-dashed-x,banana,gpu,message-square-heart,nut-off,circle-equal,face-slightly-frowning,nut,notepad-text-dashed,notepad-text,text-initial,arrow-up-right,maximize,leafy-green,message-square-dot,file-chart-line,columns-3-cog,newspaper,network,minimize-2,nepali-rupee,navigation-2,cone,navigation,file-image,music-2,palette,barrel,gallery-thumbnails,move-up-right,cpu,move-right,thumbs-down,merge,hamburger,move-down-right,hat-glasses,code,move-down-left,move-3d,mail-check,mouse-pointer,carton,mouse-off,kanban,bone,apple,rocking-chair,bot-off,circle-arrow-out-down-left,database-arrow-down,folder,circle-arrow-out-up-left,mop,cable-car,arrow-down-left,square-activity,message-square-text,cigarette-off,monitor-up,message-circle,circle-arrow-out-up-right,car-battery,monitor-stop,fold-horizontal,shovel,calendar-1,cloud-moon,square-arrow-out-down-right,monitor-pause,clock-plus,circle-euro,cloud-snow,anvil,arrow-big-up-dash,monitor-off,log-in,monitor-dot,monitor-cog,monitor-check,list-checks,chevrons-down-up,clipboard-plus,circle-x,list-end,minus,list-collapse,chevrons-right,audio-lines-off,message-square-reply,corner-down-right,milestone,summary,lamp-wall-down,mic-vocal,layout-arrow-down,ellipsis-vertical,globe-off,square-stop,arrow-up-1-0,align-horizontal-justify-end,scan-heart,align-vertical-distribute-end,heart-crack,airplay,case-sensitive,messages-circle,message-square-warning,monitor-x,bell-check,database-minus,square-pen,message-square-plus,message-square-lock,dice-5,octagon,ticket,folder-lock,message-circle-off,briefcase-plus,bookmark,message-circle-heart,utility-pole,message-circle-check,chart-bar-decreasing,database-plus,calendar-sync,funnel-plus,store,circle-arrow-down,notebook-pen,egg-fried,compass,keyboard,corner-right-up,map-pin-x-inside,printer-3d,user-round-plus,panel-left-close,crosshair,pilcrow-right,user-round-minus,mailbox,indian-rupee,mail-plus,mail-pen,bell-off,mail-clock,mouse-pointer-2-off,drone,slash,credit-card-x,aperture,arrow-right-left,mail,vector-square,circle-gauge,circle-alert,check,text-search,arrow-down-to-dot,monitor-down,lock-keyhole-open,chef-hat,lock-keyhole,lock,file-archive,signal-high,inbox,locate-fixed,locate,image-play,align-horizontal-space-between,loader-pinwheel,calendar-check,database-zap,droplets,loader-circle,broom,corner-right-down,layout-list,file-search,list-video,alarm-clock-plus,circle-dollar-sign,usb,house,receipt-pound-sterling,list-music,list-indent-increase,id-card,mouse,minimize,list-clock,list-chevrons-up-down,galaxy,list-chevrons-down-up,book-x,mirror-rectangular,list-check,link-2-off,link,headphone-off,asterisk,line-style,octagon-x,languages,line-dot-right-horizontal,alarm-clock-check,guitar,dock,beer-off,scooter,square-parking-off,notebook-text,arrow-right-to-line,clef-treble,tally-4,zodiac-taurus,leaf,door-open,flag-triangle-left,grid-3x3,file,layout-panel-top,pocket-knife,book-copy,castle,car-front,clock-alert,reply-all,cloud-moon-rain,clipboard-type,layout-dashboard,list-todo,printer-x,bird,list-start,lamp-wall-up,a-large-small,lamp-ceiling,lamp,map-plus,key-square,file-chart-column-increasing,kayak,database-arrow-up,arrow-right-from-line,flame-kindling,square-power,iv-bag,bring-to-front,iteration-cw,iteration-ccw,bell-plus,inspection-panel,info,infinity,folders,mail-warning,image-plus,image-minus,id-card-lanyard,bridge,chart-line,file-lock,cast,circle-fading-plus,clock-10,undo-dot,target,list-filter-plus,house-plug,drama,house-heart,baseline,martini,contrast,hotel,candy-off,hospital,book-check,heart-off,book-lock,highlighter,briefcase-medical,calendars,text-align-start,heart-pulse,hop-off,warehouse,sticky-notes,drafting-compass,save-all,file-braces,heading-6,heading-5,heading-3,heading-2,fishing-rod,book-headphones,credit-card,heading-1,haze,hard-hat,shredder,panel-bottom-open,door-closed-package,eject,credit-card-check,balloon,map-pin-plus-inside,bookmark-x,badge-question-mark,pen,hand,candy-cane,hammer,grip,gamepad-2,file-type-corner,grid-2x2-check,grid-2x2,globe-x,shield-minus,circle-off,dessert,eclipse,church,git-pull-request-create,cylinder,badge-japanese-yen,columns-3,receipt-text,git-merge-conflict,git-compare,git-commit-vertical,git-commit-horizontal,file-output,disc-album,circle-ellipsis,arrow-down-0-1,captions,git-branch,gift,philippine-peso,badge-alert,gem,folder-pen,cross,gauge,chevron-right,sticky-note-minus,square-arrow-down-left,share-2,gamepad,fullscreen,fuel,folder-up,folder-search-2,folder-root,chess-pawn,folder-open,briefcase-business,folder-minus,message-circle-reply,cloud-sync,triangle-right,folder-clock,folder-closed,mop-sparkles,type,webhook,flask-conical-off,align-horizontal-distribute-start,flashlight-off,flag-off,pointer-off,turtle,camera,fingerprint-pattern,film,git-pull-request,bluetooth-searching,arrow-up-to-line,squircle-dashed,clock-3,badge-percent,face-expressionless,file-video-camera,file-up,grid-2x2-plus,file-stack,box,file-search-corner,clock-1,file-heart,house-cog,space,file-minus-corner,file-minus,file-digit,corner-up-left,clock-6,zodiac-scorpio,key-round,headphones,tv,factory,face-neutral,rss,expand,at-sign,map-pin-check-inside,sticky-note-off,music,handshake,earth-lock,circle-user,copy-plus,droplet-off,virus-off,line-dot-left-horizontal,disc,diff,search-check,clipboard-check,columns-2,diamond-minus,clipboard,align-center-vertical,diameter,delete,club,cloud-fog,mosque,currency,map-pin-house,package-check,chevron-first,pencil,boxes,list-x,copyright,copyleft,corner-up-right,cookie,clock-arrow-left,container,contact,badge-indian-rupee,construction,redo-dot,component,align-start-horizontal,chart-column-stacked,file-plus,git-pull-request-arrow,coins,decimals-arrow-right,bell-dot,folder-down,cloud-drizzle,cloud-backup,align-horizontal-space-around,door-closed-locked,clock-9,diamond,blinds,clapperboard,circle-play,book-search,git-branch-minus,circle-dashed-check,recycle,mountain-snow,luggage,chevrons-left-right-ellipsis,bot-message-square,phone-outgoing,smartphone-charging,chevron-left,train-track,cherry,chart-bar-stacked,sticky-note-plus,chart-no-axes-column-decreasing,chart-network,chart-column-big,chart-no-axes-combined,metronome,triangles-centerline-dashed-vertical,arrow-down-1-0,credit-card-minus,candy,arrow-left-right,lightbulb-off,panels-top-left,beef-off,locate-off,bug,test-tube,brick-wall,cooking-pot,boom-box,book-up,book-plus,laptop-minimal-check,mail-open,park,baggage-claim,variable,arrow-right,archive-restore]=]
ICON_DATA.POSITIONS = [=[1,175,0;1,650,0;1,850,250;2,150,0;1,250,700;1,600,225;1,575,800;2,225,225;1,50,350;1,675,25;1,500,425;1,50,400;1,75,925;1,825,50;1,50,75;1,175,800;1,375,925;1,850,450;1,325,50;1,100,325;1,650,225;1,950,475;1,725,300;1,425,125;1,650,850;1,50,375;1,550,425;2,50,125;1,25,725;1,300,200;1,825,500;1,300,575;1,500,800;1,950,225;1,525,925;1,500,375;1,775,525;1,100,100;1,900,100;2,200,50;1,325,125;2,100,400;1,175,550;1,175,975;1,75,650;1,100,825;1,225,375;1,525,700;1,500,675;2,225,200;1,500,825;1,75,350;1,325,325;1,50,475;1,775,375;1,600,675;1,450,50;1,900,25;1,300,350;1,775,900;1,775,925;2,50,50;1,750,800;2,175,325;1,25,975;1,750,475;1,250,600;1,250,75;1,425,450;1,925,725;1,725,550;1,875,575;1,650,350;1,100,175;1,800,725;2,250,25;1,100,450;2,225,300;1,550,675;2,0,450;1,350,975;2,25,300;1,250,125;1,50,525;1,100,75;1,275,550;1,525,675;1,775,300;1,550,975;1,700,225;1,150,650;1,150,100;2,375,100;1,575,625;1,75,775;1,700,300;1,300,675;1,775,475;1,475,275;1,950,375;1,350,425;1,250,100;1,750,0;2,325,100;1,50,225;1,75,400;1,450,725;1,550,725;1,250,350;1,250,750;1,575,225;2,350,0;1,75,900;1,125,550;1,100,525;1,75,325;1,350,350;1,650,825;1,200,0;1,575,400;1,400,300;1,700,600;1,525,50;1,550,75;1,200,200;1,800,900;1,950,875;1,300,500;1,150,775;1,950,200;1,100,275;1,525,500;2,0,200;1,500,50;1,425,250;1,200,925;1,325,225;1,875,100;1,75,150;2,100,175;1,775,575;1,475,300;1,450,525;1,375,100;2,325,25;1,175,600;1,300,750;1,375,475;2,150,275;1,750,650;1,575,650;1,0,100;1,550,50;1,475,750;1,850,0;2,100,350;2,50,25;1,300,325;1,550,775;2,200,100;1,325,250;1,75,475;1,500,450;1,25,675;1,825,275;1,50,425;1,75,600;1,775,600;1,25,325;1,125,225;1,250,625;1,50,450;1,125,575;2,375,50;1,25,900;2,25,400;1,275,50;1,125,175;1,50,125;1,250,800;1,500,775;1,925,625;1,0,900;1,0,425;1,25,100;1,450,375;1,500,75;1,900,325;1,0,875;1,350,25;1,525,825;1,400,900;1,325,450;1,200,750;1,350,200;1,400,100;1,950,675;1,25,650;2,75,375;1,200,400;1,150,500;1,750,950;1,300,925;1,450,800;1,450,25;1,75,50;2,50,200;1,475,500;1,725,625;1,225,825;1,325,500;1,75,300;1,375,775;1,0,800;1,625,525;1,875,75;1,650,500;1,350,775;1,875,350;1,75,225;1,25,300;1,175,100;2,50,325;1,800,275;2,250,300;1,775,425;1,800,425;2,275,275;1,900,625;1,400,500;1,700,125;1,700,200;1,175,575;1,125,100;2,300,250;1,950,725;1,625,575;1,325,400;1,275,450;1,950,350;1,725,350;2,300,150;1,850,975;1,475,400;1,325,375;1,725,425;2,150,250;1,100,675;2,400,150;1,875,0;2,75,325;1,75,550;2,75,425;1,300,600;1,700,775;1,50,50;1,750,425;2,450,100;2,475,75;2,50,475;1,725,800;1,675,800;1,825,750;1,975,700;2,125,400;2,150,375;1,575,475;2,450,75;1,175,775;1,75,450;1,625,925;2,250,275;1,400,75;1,275,950;1,775,125;1,650,150;1,700,475;1,525,625;1,725,775;2,325,200;1,400,250;2,350,175;2,175,200;1,600,950;1,225,475;1,600,525;1,100,200;1,550,125;2,400,125;2,375,150;1,600,100;1,0,175;1,700,350;1,0,650;2,175,350;1,100,300;2,75,200;1,300,950;2,50,450;1,550,700;1,900,675;1,150,375;2,150,350;2,475,50;1,525,125;2,150,200;2,225,275;1,375,900;1,475,325;2,275,225;1,750,200;1,975,325;1,575,250;1,50,175;1,175,425;1,0,525;2,250,250;2,325,175;1,500,100;2,300,200;1,575,900;1,500,625;1,775,150;1,275,575;2,425,75;1,650,200;1,875,725;2,400,100;2,450,50;1,475,850;1,200,250;2,475,25;1,350,700;1,775,400;2,0,475;1,75,275;1,550,200;1,450,250;1,775,725;2,25,450;1,725,575;1,750,375;2,75,400;2,100,375;1,625,850;2,125,350;1,225,775;1,650,800;1,150,50;2,200,275;2,200,225;1,250,850;1,800,75;2,225,250;1,875,900;2,275,200;2,300,175;2,100,0;2,0,25;1,50,500;1,600,325;2,250,225;1,50,325;1,150,900;2,325,150;1,500,325;1,325,825;2,400,75;1,750,675;2,450,25;1,950,150;1,0,725;2,350,125;1,300,550;1,225,0;2,475,0;1,600,250;1,600,175;1,350,375;1,575,850;1,250,250;2,25,425;1,275,650;1,325,425;1,700,0;1,650,425;1,825,200;2,125,150;1,375,550;2,125,325;1,25,425;1,325,725;1,250,150;1,600,975;1,550,525;1,525,100;1,925,25;1,125,625;1,200,150;1,0,150;1,275,250;1,700,450;2,175,275;1,150,300;2,250,200;1,800,950;1,75,500;1,550,300;1,350,150;1,200,775;1,225,450;1,50,275;1,900,300;1,0,250;1,125,825;1,500,300;2,175,300;1,850,525;2,350,100;1,575,0;1,575,200;2,375,75;1,325,600;1,200,275;1,275,100;1,700,500;2,125,50;1,775,750;2,425,25;1,550,925;1,925,300;1,825,325;2,0,425;1,675,650;2,75,350;1,0,625;1,500,25;1,0,550;1,900,200;2,50,375;1,975,875;1,875,300;2,125,300;1,250,0;1,850,900;2,250,100;2,250,175;1,425,325;2,25,50;1,725,850;2,275,150;1,800,200;1,600,350;1,425,700;1,625,100;1,25,525;1,200,700;1,325,25;1,375,425;1,650,275;2,400,25;1,925,100;1,200,650;2,425,0;1,225,425;1,125,425;2,0,400;2,25,375;1,125,675;1,475,900;1,575,300;2,225,125;1,775,200;1,225,125;2,100,300;2,125,275;1,275,775;1,650,675;1,450,550;1,25,600;1,400,575;1,250,725;2,375,175;1,825,850;1,675,975;1,500,225;1,425,425;1,625,825;2,175,225;1,600,925;1,500,350;2,200,200;1,300,900;1,400,325;2,200,75;1,725,700;1,975,525;2,100,325;1,525,175;2,275,125;1,200,850;1,125,950;1,700,425;1,725,125;2,300,100;1,300,450;1,525,300;2,325,75;2,75,50;1,725,875;1,950,325;1,775,775;1,675,600;2,75,275;2,350,50;1,225,400;2,400,0;1,25,500;1,100,400;1,100,500;2,0,375;1,750,575;1,75,0;2,25,350;1,300,525;1,600,425;1,450,750;1,600,300;1,150,550;1,600,50;1,225,250;2,125,250;1,150,525;1,600,375;1,125,600;1,275,975;1,575,100;2,75,300;2,150,225;1,900,900;1,200,75;1,900,75;1,725,225;1,475,50;1,25,400;1,325,475;1,900,375;2,200,175;2,250,125;1,725,200;1,350,750;1,50,900;1,175,525;1,550,350;2,275,75;1,225,675;1,0,850;2,50,100;1,650,525;2,300,75;1,500,250;1,400,0;2,375,0;1,850,300;1,50,775;2,0,350;1,425,150;2,25,325;1,475,600;1,150,275;1,600,75;2,50,300;1,125,150;1,150,150;1,450,475;2,100,250;1,400,200;2,200,300;1,925,275;1,725,100;2,300,50;1,475,450;2,175,250;2,175,175;2,325,50;1,550,150;1,25,150;2,125,0;2,50,275;1,875,775;1,25,200;1,175,500;1,375,200;2,50,350;1,400,800;1,125,250;1,525,425;1,825,450;2,125,200;1,125,500;2,150,175;2,225,100;2,200,125;1,525,850;1,75,250;2,275,50;2,300,25;2,150,150;2,0,300;1,675,725;1,150,750;1,0,825;2,75,225;1,500,925;2,50,250;2,100,200;1,900,450;1,175,950;2,125,175;1,200,50;1,750,725;1,450,425;2,175,125;2,325,0;1,800,850;1,75,725;1,200,625;1,200,25;1,700,700;1,875,125;2,225,75;1,900,700;2,250,50;1,825,975;1,875,225;2,300,0;1,525,875;2,25,250;1,325,300;1,475,800;2,0,275;1,525,250;2,425,100;2,175,100;1,950,125;1,875,325;1,100,575;2,275,0;1,100,550;1,825,950;1,150,875;1,600,25;1,100,950;1,900,950;1,500,650;1,0,0;1,125,400;1,975,900;2,25,225;1,250,950;2,125,125;2,150,100;2,100,150;2,175,75;1,300,725;1,300,75;1,925,850;1,50,825;1,325,775;1,375,50;1,850,25;1,450,450;2,250,0;1,750,975;1,600,475;1,375,650;1,475,25;2,50,175;1,700,850;2,25,200;1,450,300;1,50,950;1,900,825;2,100,125;1,700,525;1,25,250;1,575,25;2,125,100;1,475,725;1,375,275;2,150,75;2,175,50;2,225,0;1,400,125;1,775,975;2,25,175;1,750,925;1,50,800;1,100,25;1,375,675;1,475,375;1,150,975;1,350,225;2,75,125;1,625,400;1,700,150;2,125,75;1,475,950;1,850,675;1,0,675;2,150,300;1,50,975;2,200,0;2,75,100;2,25,150;1,700,375;1,575,325;1,625,50;1,50,0;1,900,525;1,875,825;1,125,75;1,850,175;2,0,175;2,150,25;2,0,150;1,475,75;1,425,950;1,850,650;1,675,0;2,75,75;2,100,50;1,400,725;1,400,375;1,425,275;2,125,25;2,0,125;2,25,100;2,25,125;1,200,725;1,300,175;2,50,75;1,400,650;1,100,350;2,0,325;1,375,975;2,0,100;1,975,550;2,75,25;2,75,0;2,0,50;1,225,350;1,800,125;1,375,950;1,575,375;1,975,800;1,950,0;1,300,875;2,425,125;2,50,0;2,25,0;1,50,250;1,125,775;2,0,0;1,250,875;1,950,975;1,700,250;1,225,325;1,650,75;1,900,925;1,100,900;1,950,950;1,325,700;1,300,800;1,500,0;1,425,200;1,675,375;1,850,50;1,350,675;1,525,325;1,175,175;1,450,0;1,75,125;1,300,650;1,950,925;1,925,975;1,875,975;1,925,925;1,875,950;1,900,350;1,25,350;1,950,525;1,525,950;1,925,475;1,950,900;1,975,850;2,275,25;1,350,550;1,775,100;1,275,300;1,850,950;1,825,650;1,950,450;1,975,825;1,850,925;1,125,850;1,900,875;1,125,275;1,900,275;2,50,150;1,825,925;1,725,650;1,625,950;1,900,850;1,475,975;1,300,150;1,950,800;1,175,225;1,400,400;1,975,775;1,350,525;1,975,75;1,800,925;1,825,900;1,850,750;1,850,875;1,350,0;1,875,850;1,275,875;1,400,50;1,950,775;1,450,125;1,975,750;1,600,800;1,400,450;1,150,950;1,850,850;1,900,800;1,925,775;1,800,550;1,100,600;1,75,425;1,100,0;1,975,725;1,650,450;1,700,975;1,750,875;1,475,350;1,0,350;1,325,175;1,725,950;2,300,225;1,750,775;1,25,0;1,300,425;1,950,600;1,475,175;2,200,250;1,150,700;2,100,425;1,700,950;1,400,475;1,725,925;1,450,150;1,75,700;1,575,675;1,325,275;1,225,175;1,775,875;1,975,400;1,675,875;1,800,775;1,200,350;1,550,500;1,175,725;2,100,225;1,575,525;1,75,375;1,50,750;1,500,400;1,250,450;1,325,100;1,825,250;1,900,750;1,950,700;1,975,675;1,425,25;1,375,825;1,650,975;1,375,450;1,700,925;1,900,175;1,800,625;1,575,725;1,775,850;1,275,225;1,925,75;1,800,825;1,700,750;1,575,575;1,825,800;1,850,775;1,275,900;1,425,100;1,900,725;1,600,875;1,975,650;1,850,200;1,675,50;1,325,625;2,225,50;1,225,75;1,250,175;1,800,975;1,375,625;1,100,375;1,850,425;1,425,625;1,675,925;1,700,900;1,750,850;1,525,975;1,400,150;1,900,575;1,100,225;1,350,275;1,650,250;1,875,425;1,200,500;1,925,675;1,750,25;1,950,650;1,800,250;1,975,625;1,700,175;1,150,250;1,925,200;1,50,200;1,200,325;1,375,75;1,800,575;1,525,0;1,925,525;1,875,400;1,850,275;1,925,750;1,875,875;1,425,675;1,875,25;1,925,400;1,100,975;1,325,0;1,675,900;1,550,175;1,700,875;1,475,925;1,150,0;1,750,825;1,50,150;1,975,175;1,800,650;1,775,800;1,825,825;1,175,825;1,850,725;1,650,475;1,825,150;1,450,500;1,900,775;1,0,975;2,75,450;2,125,375;1,925,650;1,225,500;1,900,0;1,950,25;1,575,175;1,100,50;1,400,925;1,225,875;1,575,975;1,475,100;1,650,900;1,150,125;1,300,100;1,725,825;2,375,25;1,800,750;1,700,825;1,575,350;1,825,725;1,175,300;1,775,625;1,725,450;1,275,275;1,425,525;1,875,675;1,900,650;1,875,800;1,575,550;1,975,250;1,975,575;1,350,575;1,725,275;1,225,950;1,675,850;1,175,125;1,650,600;1,850,825;1,825,700;1,925,600;1,950,575;2,25,75;1,425,925;1,775,825;1,625,300;1,0,925;1,200,375;1,175,200;1,200,950;1,600,650;1,700,275;1,100,125;1,575,925;1,600,900;1,625,875;1,650,50;1,700,800;1,300,250;1,625,125;1,50,550;1,675,825;2,275,250;1,750,750;1,875,650;1,800,700;1,25,875;1,825,675;1,375,575;1,125,300;1,875,625;1,925,575;1,825,400;1,150,450;2,225,175;1,850,500;1,950,550;1,850,475;2,375,125;1,475,125;1,925,700;1,375,500;1,500,175;1,500,975;1,725,750;1,800,675;1,150,800;1,925,875;1,850,625;1,775,50;1,800,800;1,800,300;1,775,700;1,775,175;1,925,550;1,0,75;1,125,875;1,450,400;1,925,825;1,975,500;1,175,275;1,500,900;1,400,225;1,100,475;1,300,625;1,575,500;1,325,800;1,625,775;1,575,875;1,675,775;1,675,200;1,550,750;1,625,625;1,650,325;1,800,375;1,625,350;1,475,825;1,775,675;1,700,100;1,675,75;1,250,375;1,25,25;1,0,325;1,875,450;1,825,625;1,650,100;1,850,600;1,600,850;1,500,275;1,725,150;1,650,700;1,625,0;1,800,525;1,550,0;1,125,50;1,975,475;2,50,425;2,150,50;1,300,700;1,950,500;1,550,875;1,475,200;1,600,825;1,625,800;1,650,775;1,675,400;1,675,750;1,325,525;2,425,50;1,275,125;1,700,725;1,725,900;1,375,150;1,800,150;1,825,600;1,450,100;1,850,575;1,875,550;1,925,500;2,100,75;1,425,50;1,375,700;1,200,125;1,225,200;1,400,625;1,200,525;1,75,750;1,300,25;2,0,75;1,425,975;1,450,950;1,150,725;1,550,850;1,575,825;1,550,900;1,700,325;1,725,675;1,800,600;2,0,250;1,150,600;1,825,575;1,900,500;1,725,475;1,300,825;1,525,775;1,625,725;1,750,175;1,875,525;1,950,850;1,975,425;1,400,975;1,825,225;1,925,900;1,725,600;1,375,375;1,325,950;1,775,350;1,450,75;2,175,0;1,450,925;1,600,700;2,75,250;1,275,200;1,550,450;2,250,75;1,350,250;1,300,375;1,500,875;1,0,775;1,625,675;1,50,700;1,375,25;1,975,350;1,600,775;1,425,0;1,25,625;1,625,200;1,375,600;1,700,675;1,525,750;1,525,350;1,750,625;1,375,525;1,800,25;1,900,475;1,250,200;1,925,450;2,200,325;1,850,800;1,400,950;1,825,550;1,450,900;1,475,575;1,475,875;1,500,850;1,625,500;1,925,325;1,275,350;1,400,750;1,600,750;1,25,575;1,550,800;1,75,175;1,675,675;1,700,650;1,275,925;1,675,225;1,750,600;1,950,750;1,675,125;1,825,525;1,875,475;2,100,25;1,950,400;1,450,675;1,800,50;1,950,625;1,25,775;1,625,550;1,600,600;1,725,75;1,625,75;1,575,125;1,975,450;1,150,175;1,675,575;1,25,375;1,425,900;1,400,275;1,275,600;1,975,25;1,875,275;1,400,525;1,550,600;1,450,875;2,25,275;1,75,975;1,0,225;1,600,725;1,25,800;1,625,700;1,700,625;1,650,375;1,900,550;1,775,550;1,850,75;1,800,475;1,900,425;1,325,975;1,425,800;1,650,725;1,350,950;1,825,875;1,450,850;1,250,925;1,450,600;1,725,725;1,575,150;1,675,950;1,125,350;1,800,100;1,425,225;1,675,625;1,450,975;1,225,50;1,750,550;1,550,825;2,275,175;1,175,375;1,825,475;1,825,775;1,0,375;1,750,225;1,900,400;1,650,25;1,300,975;1,525,75;1,400,875;1,425,850;1,850,150;1,450,825;2,50,225;1,225,25;1,0,400;1,625,650;1,650,625;1,300,50;1,550,25;1,750,525;1,775,500;1,925,350;1,850,325;1,275,0;1,975,300;1,750,325;2,25,475;1,325,925;1,350,900;1,525,600;1,750,250;1,475,550;1,475,775;1,400,850;1,500,750;1,575,275;1,750,900;1,900,225;1,700,550;1,0,450;1,725,525;1,750,500;1,800,0;1,825,425;1,750,300;1,175,25;1,0,50;1,650,875;1,75,100;1,850,400;1,25,75;1,875,375;1,175,700;1,475,250;1,950,50;1,100,625;1,275,175;1,575,425;1,575,775;1,725,375;1,125,700;1,450,625;1,225,625;1,250,975;1,800,875;1,150,225;1,425,550;1,450,700;1,350,875;1,350,325;1,100,750;1,325,900;1,400,825;1,375,850;2,0,225;1,25,275;1,225,900;1,850,225;1,475,675;1,550,325;1,225,525;1,600,625;1,625,600;1,600,575;1,650,575;1,725,500;1,0,750;1,675,550;1,200,675;1,850,375;1,525,725;1,350,50;1,475,475;1,950,275;1,200,575;1,225,975;2,75,175;1,925,225;1,50,925;1,325,875;1,625,375;1,350,400;1,350,850;1,425,775;1,200,900;1,550,650;1,425,175;1,675,525;1,950,100;1,475,0;1,175,50;1,650,750;1,125,375;1,125,525;1,550,250;1,850,100;1,75,575;1,825,375;1,375,175;1,25,225;1,650,950;1,250,900;1,250,400;1,975,225;1,600,550;1,50,600;1,0,575;1,200,975;1,675,250;1,625,900;1,250,300;1,700,50;1,875,750;1,325,850;1,250,475;1,325,350;1,600,150;1,25,175;1,175,75;1,350,825;1,375,725;1,400,775;1,425,750;1,475,700;1,300,775;1,500,150;1,75,625;1,475,225;1,175,900;1,550,625;1,200,875;1,350,300;1,125,200;1,300,850;1,375,400;1,675,500;2,25,25;1,650,400;1,825,350;1,175,875;1,625,225;1,525,450;1,950,825;1,200,100;1,125,25;1,750,700;1,150,25;1,275,725;1,50,25;1,375,225;1,975,200;1,225,925;1,950,250;1,300,125;1,450,350;1,925,800;1,350,800;1,425,725;1,825,0;1,950,300;2,150,125;1,250,675;1,750,400;1,225,300;1,200,300;1,800,350;2,450,0;1,900,250;1,125,475;1,425,375;1,400,175;1,625,325;1,975,975;1,175,475;1,500,725;1,750,100;1,100,650;1,775,275;1,275,500;1,475,650;1,975,375;2,300,125;1,375,875;1,750,50;1,425,875;2,350,75;1,800,325;1,250,775;1,950,175;1,975,150;1,200,225;1,175,925;1,650,550;1,175,650;1,975,600;1,50,725;1,0,200;1,300,0;1,825,300;2,325,125;1,250,425;1,200,450;1,200,425;2,225,25;1,250,25;1,375,800;1,475,625;1,175,450;1,450,650;1,400,700;1,750,125;1,850,700;1,275,750;1,550,550;1,500,600;1,450,575;1,50,100;1,600,500;1,150,400;1,350,450;1,100,725;1,625,475;1,100,425;1,300,475;1,975,100;1,725,175;1,700,400;1,75,25;1,450,225;2,250,150;1,675,350;1,950,425;1,925,175;1,975,125;1,550,475;1,500,700;1,575,600;1,225,850;1,250,825;1,550,400;1,275,800;1,375,125;1,525,650;1,325,750;1,400,675;1,350,725;1,350,650;1,225,100;1,425,650;1,975,275;1,525,525;1,500,575;1,25,50;1,100,875;1,550,275;1,350,75;1,500,950;1,725,975;1,450,775;1,275,25;1,300,400;2,175,25;2,325,225;1,875,200;1,350,475;1,50,850;1,225,750;1,325,575;1,925,150;1,575,750;1,325,150;1,275,325;1,600,0;1,425,300;1,850,550;1,725,25;1,50,650;1,125,925;1,750,350;1,925,425;1,350,100;1,775,325;1,625,425;1,0,25;1,725,325;1,600,450;1,375,750;1,875,175;1,600,275;1,925,125;1,525,275;1,0,275;1,925,0;1,775,950;1,75,950;1,175,350;1,100,925;1,125,900;1,175,250;1,175,850;1,200,825;1,225,800;1,825,125;1,875,250;1,425,600;1,500,525;1,575,450;1,325,200;1,500,125;1,125,750;1,300,300;1,275,400;1,700,25;2,100,275;2,100,100;1,150,925;1,750,275;1,225,600;1,775,250;1,325,75;1,275,850;1,675,100;1,875,150;1,150,425;1,900,125;1,350,125;1,200,800;1,150,325;1,975,50;1,250,275;1,300,275;2,75,150;1,150,850;1,950,75;2,150,325;1,975,950;1,250,575;1,525,900;1,625,250;1,400,600;1,425,575;1,475,525;1,500,500;1,100,800;1,250,225;1,25,750;1,525,475;1,600,400;1,675,325;1,575,950;1,425,825;1,400,425;1,675,175;1,150,625;1,200,175;1,550,575;1,225,275;1,375,0;1,350,925;1,825,175;1,175,400;1,25,950;1,150,825;1,400,550;1,525,375;1,350,625;1,275,700;1,500,475;1,550,950;1,200,475;1,225,575;1,775,75;1,275,375;1,725,250;1,600,200;1,100,250;1,200,550;1,875,500;1,850,125;1,925,50;1,975,0;1,0,950;1,25,850;1,675,150;1,375,300;1,125,125;1,25,550;1,25,925;1,100,850;1,800,500;1,275,75;1,225,725;1,125,800;1,775,25;1,275,675;1,550,100;1,925,950;1,625,975;1,900,600;1,350,600;1,650,300;1,675,275;1,900,50;1,50,875;1,75,850;1,50,575;1,175,750;1,300,225;1,225,700;1,675,475;1,525,225;2,200,150;1,550,375;1,525,400;1,850,350;2,225,150;2,350,150;1,825,100;1,0,125;1,875,50;1,75,825;1,525,800;2,350,25;1,250,325;1,250,650;1,275,625;1,675,300;1,125,325;1,0,300;1,875,925;1,600,125;1,50,300;1,175,675;1,425,475;1,475,425;1,325,650;1,625,275;1,25,475;1,750,150;1,725,0;1,225,650;1,800,225;1,650,925;1,100,775;1,75,800;1,325,550;1,250,525;1,525,200;2,350,200;1,900,150;1,325,675;2,275,100;1,25,825;1,125,725;1,775,650;1,350,500;1,175,150;1,725,400;1,900,975;1,775,450;1,775,225;1,825,25;1,500,200;1,550,225;1,150,675;2,50,400;1,525,550;1,650,175;1,750,75;1,875,600;1,275,425;1,250,500;1,175,625;1,0,700;1,125,0;1,200,600;1,250,550;1,400,350;1,25,700;1,800,400;1,625,175;1,675,450;1,800,450;1,625,25;1,925,375;1,0,500;1,675,425;1,425,350;1,450,325;1,225,550;1,650,125;1,375,350;1,700,75;1,725,50;1,150,200;1,775,0;1,625,750;1,75,675;1,25,125;1,575,50;1,825,75;1,800,175;1,275,475;1,275,525;1,275,150;1,425,500;1,50,675;1,150,575;1,75,75;1,425,400;1,450,275;1,100,700;1,225,225;1,375,325;1,50,625;1,0,475;1,75,875;1,525,150;1,675,700;1,750,450;1,275,825;1,450,200;1,150,350;1,650,650;1,875,700;1,575,75;2,175,150;1,150,475;1,75,525;1,975,925;1,450,175;1,475,150;1,0,600;1,375,250;1,925,250;2,125,225;1,100,150;1,125,650;1,125,450;1,75,200;1,625,450;1,700,575;1,400,25;1,525,575;1,525,25;2,200,25;1,350,175;1,625,150;1,175,325;1,425,75;1,25,450;1,500,550;1,125,975;1,575,700;1,225,150;2,400,50;1,250,50;1,150,75]=]
ICON_DATA.URLS = {"rbxassetid://104502745253902", "rbxassetid://89421818506275"}
ICON_DATA.ALIASES = {
	["trash-2"] = "trash", gear = "settings", grid = "grid-3x3", ["person-running"] = "footprints",
	["alert-triangle"] = "triangle-alert", ["alert-circle"] = "circle-alert", ["check-circle"] = "circle-check",
	["check-circle-2"] = "circle-check-big", ["x-circle"] = "circle-x", ["help-circle"] = "circle-question-mark",
	["more-horizontal"] = "ellipsis", ["more-vertical"] = "ellipsis-vertical", edit = "pencil", ["edit-2"] = "pencil",
	["edit-3"] = "pencil-line", home = "house", unlock = "lock-open", ["bar-chart"] = "chart-bar",
	["bar-chart-2"] = "chart-bar", ["loader-2"] = "loader-circle", sliders = "sliders-horizontal", filter = "funnel",
	["wand-2"] = "wand-sparkles", ["play-circle"] = "circle-play", ["pause-circle"] = "circle-pause",
	["stop-circle"] = "circle-stop", ["user-circle"] = "circle-user", ["plus-circle"] = "circle-plus",
	["minus-circle"] = "circle-minus", ["pie-chart"] = "chart-pie", ["line-chart"] = "chart-line",
	["shield-close"] = "shield-x", ["sort-asc"] = "arrow-up-narrow-wide", ["sort-desc"] = "arrow-down-wide-narrow",
	verified = "badge-check", ["file-warning"] = "file-exclamation-point",
}


function ICON_DATA.get(name)
	local indexes = ICON_DATA._indexes
	if not indexes then
		indexes = {}
		for index, nm in ipairs(string.split(ICON_DATA.NAMES, ",")) do indexes[nm] = index end
		ICON_DATA._indexes = indexes
		ICON_DATA._positions = string.split(ICON_DATA.POSITIONS, ";")
	end
	local index = indexes[name] or indexes[ICON_DATA.ALIASES[name] or ""]
	local position = index and ICON_DATA._positions[index]
	if not position then return nil end
	local values = string.split(position, ",")
	return {
		Url = ICON_DATA.URLS[tonumber(values[1])],
		RectSize = Vector2.new(24, 24),
		RectOffset = Vector2.new(tonumber(values[2]), tonumber(values[3])),
	}
end

--========================================================================
--  BaltikaUI — кастомный движок интерфейса (тёмный минимализм)
--========================================================================
local UI = {}
UI.__index = UI

local Theme = {
	bg = Color3.fromRGB(13, 13, 18),
	side = Color3.fromRGB(16, 16, 22),
	panel = Color3.fromRGB(20, 20, 27),
	panel2 = Color3.fromRGB(26, 26, 35),
	hover = Color3.fromRGB(32, 32, 43),
	stroke = Color3.fromRGB(255, 255, 255),
	strokeTr = 0.93,
	text = Color3.fromRGB(232, 232, 240),
	textDim = Color3.fromRGB(148, 148, 163),
	accent = Color3.fromRGB(240, 180, 40),
	accentDark = Color3.fromRGB(30, 24, 8),
	good = Color3.fromRGB(80, 220, 120),
	bad = Color3.fromRGB(250, 80, 80),
}
UI.Theme = Theme

local function mk(cls, props, parent)
	local inst = Instance.new(cls)
	for k, v in pairs(props) do
		if k ~= "Parent" then pcall(function() inst[k] = v end) end
	end
	inst.Parent = parent
	return inst
end
local function corner(p, r) return mk("UICorner", {CornerRadius = UDim.new(0, r)}, p) end
local function strokeOf(p, tr, th, col)
	return mk("UIStroke", {Color = col or Theme.stroke, Transparency = tr or Theme.strokeTr, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, p)
end
local function padOf(p, l, r, t, b)
	return mk("UIPadding", {PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0), PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0)}, p)
end
local function tw(inst, time, props, style)
	local t = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function iconImg(name, size, parent)
	local data = ICON_DATA.get(name)
	local img
	if data then
		img = mk("ImageLabel", {
			BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size),
			Image = data.Url, ImageRectSize = data.RectSize, ImageRectOffset = data.RectOffset,
			ImageColor3 = Theme.textDim, ScaleType = Enum.ScaleType.Fit,
		}, parent)
	else
		img = mk("TextLabel", {
			BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size),
			Font = Enum.Font.GothamBold, TextSize = math.max(8, size - 6), Text = "•", TextColor3 = Theme.textDim,
		}, parent)
	end
	return img
end

function UI.new(opts)
	opts = opts or {}
	local self = setmetatable({}, UI)
	self.title = opts.Title or "BALTIKA HUB"
	self.sub = opts.SubTitle or ""
	self.version = opts.Version or ""
	self.toggleKey = opts.Key or Enum.KeyCode.LeftControl
	self.tabs = {}
	self.activeTab = nil
	self.accentReg = {}
	self.controls = {}
	self.openPopup = nil
	self.visible = true
	self.accent = Theme.accent

	local gui = mk("ScreenGui", {
		Name = "BHUB_v3", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 99999, IgnoreGuiInset = false,
	})
	protect(gui)
	gui.Parent = guiParent()
	self.gui = gui

	local vp = camera().ViewportSize
	local scale = math.min(1, math.min(vp.X / 720, vp.Y / 520))
	if scale < 0.55 then scale = 0.55 end

	local main = mk("Frame", {
		Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 660, 0, 440), BackgroundColor3 = Theme.bg, BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	corner(main, 10)
	local mainStroke = strokeOf(main, 0.85, 1.2)
	mk("UIScale", {Scale = scale}, main)
	self.main = main
	self.mainStroke = mainStroke

	local bgImg = mk("ImageLabel", {
		Name = "CustomBG", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
		Image = "", ImageTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = 0,
	}, main)
	corner(bgImg, 10)
	self.bgImg = bgImg
	local bgDim = mk("Frame", {Name = "BGDim", BackgroundColor3 = Theme.bg, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 0, BorderSizePixel = 0}, main)
	corner(bgDim, 10)
	self.bgDim = bgDim

	local top = mk("Frame", {Name = "Top", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), ZIndex = 3}, main)
	local logo = mk("Frame", {Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = self.accent, BorderSizePixel = 0, ZIndex = 3}, top)
	corner(logo, 7)
	local logoTxt = mk("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Font = Enum.Font.GothamBlack, TextSize = 15, Text = "B", TextColor3 = Theme.accentDark, ZIndex = 4}, logo)
	self:regAccent(logo, "BackgroundColor3")
	local ttl = mk("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.new(0, 44, 0, 5), Size = UDim2.new(0, 300, 0, 16),
		Font = Enum.Font.GothamBlack, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.text, Text = self.title, ZIndex = 3,
	}, top)
	mk("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.new(0, 44, 0, 21), Size = UDim2.new(0, 300, 0, 13),
		Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.textDim, Text = self.sub .. (self.version ~= "" and ("  •  " .. self.version) or ""), ZIndex = 3,
	}, top)

	local searchBox = mk("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0), Size = UDim2.new(0, 150, 0, 24),
		BackgroundColor3 = Theme.panel, BorderSizePixel = 0, PlaceholderText = "Поиск…",
		PlaceholderColor3 = Theme.textDim, Text = "", Font = Enum.Font.Gotham, TextSize = 12,
		TextColor3 = Theme.text, ClearTextOnFocus = false, ZIndex = 3,
	}, top)
	corner(searchBox, 6)
	padOf(searchBox, 8, 8, 0, 0)
	self.searchBox = searchBox
	searchBox:GetPropertyChangedSignal("Text"):Connect(function() self:applySearch(searchBox.Text) end)

	local hideBtn = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0, 24, 0, 24),
		BackgroundColor3 = Theme.panel, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 3,
	}, top)
	corner(hideBtn, 6)
	iconImg("chevron-down", 14, hideBtn).AnchorPoint = Vector2.new(0.5, 0.5)
	hideBtn:FindFirstChildWhichIsA("GuiObject").Position = UDim2.new(0.5, 0, 0.5, 0)
	hideBtn.MouseButton1Click:Connect(function() self:setVisible(false) end)

	do
		local dragging, dragStart, startPos
		top.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = main.Position
				self:closePopup()
			end
		end)
		top.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
		end)
		connect(UIS.InputChanged, function(input)
			if not Hub.alive then return end
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - dragStart
				main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)
		table.insert(Hub.conns, connect(UIS.InputChanged, function() end))
	end

	local side = mk("Frame", {Name = "Side", BackgroundColor3 = Theme.side, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 40), Size = UDim2.new(0, 152, 1, -40), ZIndex = 2}, main)
	local sideLine = mk("Frame", {BackgroundColor3 = Theme.stroke, BackgroundTransparency = Theme.strokeTr, BorderSizePixel = 0, Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), ZIndex = 3}, side)
	local tabList = mk("ScrollingFrame", {
		BackgroundTransparency = 1, Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 1, -64),
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.accent, BorderSizePixel = 0, ZIndex = 2,
	}, side)
	mk("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)}, tabList)
	self.tabList = tabList

	local userCard = mk("Frame", {BackgroundColor3 = Theme.panel, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -6), Size = UDim2.new(1, -12, 0, 50), ZIndex = 2}, side)
	corner(userCard, 8)
	local av = mk("ImageLabel", {BackgroundColor3 = Theme.panel2, BorderSizePixel = 0, Position = UDim2.new(0, 7, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 34, 0, 34), ZIndex = 3}, userCard)
	corner(av, 17)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok then av.Image = img end
	end)
	mk("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 47, 0, 8), Size = UDim2.new(1, -52, 0, 16), Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.text, Text = LP.DisplayName, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, userCard)
	mk("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 47, 0, 25), Size = UDim2.new(1, -52, 0, 14), Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.textDim, Text = "@" .. LP.Name, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3}, userCard)

	local content = mk("Frame", {Name = "Content", BackgroundTransparency = 1, Position = UDim2.new(0, 152, 0, 40), Size = UDim2.new(1, -152, 1, -40), ZIndex = 2}, main)
	self.content = content

	local overlay = mk("Frame", {Name = "Overlay", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 50, Visible = true}, gui)
	self.overlay = overlay

	local floatBtn = mk("TextButton", {
		Name = "FloatToggle", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -14),
		Size = UDim2.new(0, 46, 0, 46), BackgroundColor3 = Theme.panel, BorderSizePixel = 0,
		Text = "B", Font = Enum.Font.GothamBlack, TextSize = 20, TextColor3 = self.accent,
		Visible = isMobile(), ZIndex = 60, AutoButtonColor = true,
	}, gui)
	corner(floatBtn, 23)
	local fbStroke = strokeOf(floatBtn, 0.4, 1.4, self.accent)
	self:regAccent(fbStroke, "Color")
	self:regAccent(floatBtn, "TextColor3")
	self.floatBtn = floatBtn
	do
		local dragging, moved, dragStart, startPos
		floatBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging, moved = true, false
				dragStart, startPos = input.Position, floatBtn.Position
			end
		end)
		floatBtn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				if dragging and not moved then self:toggle() end
				dragging = false
			end
		end)
		connect(UIS.InputChanged, function(input)
			if not Hub.alive then return end
			if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
				local delta = input.Position - dragStart
				if (delta).Magnitude > 6 then moved = true end
				floatBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)
	end

	connect(UIS.InputBegan, function(input, gpe)
		if gpe then return end
		if input.KeyCode == self.toggleKey then self:toggle() end
	end)

	main.Visible = self.visible
	return self
end

function UI:regAccent(inst, prop)
	table.insert(self.accentReg, {inst = inst, prop = prop})
end
function UI:setAccent(col)
	self.accent = col
	Theme.accent = col
	for _, r in ipairs(self.accentReg) do
		pcall(function() r.inst[r.prop] = col end)
	end
end
function UI:setBackground(imageId, transparency)
	if imageId and imageId ~= "" then
		self.bgImg.Image = imageId
		self.bgImg.ImageTransparency = transparency or 0.75
		self.bgDim.BackgroundTransparency = 0.25
	else
		self.bgImg.Image = ""
		self.bgImg.ImageTransparency = 1
		self.bgDim.BackgroundTransparency = 1
	end
end
function UI:setVisible(v)
	self.visible = v
	self.main.Visible = v
	if not v then self:closePopup() end
end
function UI:toggle()
	self:setVisible(not self.visible)
end

function UI:closePopup()
	if self.openPopup then
		local p = self.openPopup
		self.openPopup = nil
		pcall(function() p:Destroy() end)
	end
end

function UI:openPopupAt(anchorAbsPos, anchorAbsSize, buildFn, width)
	self:closePopup()
	local w = width or 210
	local guiAbs = self.gui.AbsolutePosition
	local x = anchorAbsPos.X - guiAbs.X - w - 8
	if x < 8 then x = anchorAbsPos.X - guiAbs.X + anchorAbsSize.X + 8 end
	local y = anchorAbsPos.Y - guiAbs.Y
	local pop = mk("Frame", {
		Name = "SubPopup", BackgroundColor3 = Theme.panel, BorderSizePixel = 0,
		Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 60, ClipsDescendants = false,
	}, self.overlay)
	corner(pop, 8)
	strokeOf(pop, 0.8, 1.2)
	padOf(pop, 8, 8, 6, 8)
	mk("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)}, pop)
	self.openPopup = pop
	buildFn(pop)
	task.defer(function()
		local vp = camera().ViewportSize
		local bot = pop.AbsolutePosition.Y + pop.AbsoluteSize.Y
		if bot > vp.Y - 10 then
			pop.Position = pop.Position - UDim2.new(0, 0, 0, bot - (vp.Y - 10))
		end
	end)
	return pop
end

function UI:Tab(opts)
	opts = opts or {}
	local tab = {window = self, name = opts.Name or "Tab", sections = {}, controls = {}}
	local btn = mk("TextButton", {
		BackgroundColor3 = Theme.panel, BackgroundTransparency = 1, BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 34), Text = "", AutoButtonColor = false, LayoutOrder = #self.tabs + 1,
	}, self.tabList)
	corner(btn, 7)
	local bar = mk("Frame", {BackgroundColor3 = self.accent, BorderSizePixel = 0, Size = UDim2.new(0, 3, 0.55, 0), Position = UDim2.new(0, 0, 0.225, 0), Visible = false, ZIndex = 3}, btn)
	corner(bar, 2)
	self:regAccent(bar, "BackgroundColor3")
	local ic = iconImg(opts.Icon or "circle", 17, btn)
	ic.AnchorPoint = Vector2.new(0, 0.5)
	ic.Position = UDim2.new(0, 10, 0.5, 0)
	ic.ZIndex = 3
	local lb = mk("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.new(0, 34, 0, 0), Size = UDim2.new(1, -38, 1, 0),
		Font = Enum.Font.GothamMedium, TextSize = 12.5, TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.textDim, Text = tab.name, ZIndex = 3, TextTruncate = Enum.TextTruncate.AtEnd,
	}, btn)
	tab._btn, tab._bar, tab._icon, tab._label = btn, bar, ic, lb

	local page = mk("ScrollingFrame", {
		Name = "Page_" .. tab.name, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.accent, BorderSizePixel = 0,
		Visible = false, ZIndex = 2,
	}, self.content)
	padOf(page, 10, 12, 10, 12)
	mk("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)}, page)
	tab._page = page

	btn.MouseButton1Click:Connect(function() self:selectTab(tab) end)
	btn.MouseEnter:Connect(function() if self.activeTab ~= tab then tw(btn, 0.15, {BackgroundTransparency = 0.85}) end end)
	btn.MouseLeave:Connect(function() if self.activeTab ~= tab then tw(btn, 0.15, {BackgroundTransparency = 1}) end end)

	function tab:Section(sopts) return self.window:_section(self, sopts) end
	table.insert(self.tabs, tab)
	if #self.tabs == 1 then self:selectTab(tab) end
	return tab
end

function UI:selectTab(tab)
	self.activeTab = tab
	self:closePopup()
	for _, t in ipairs(self.tabs) do
		local on = (t == tab)
		t._page.Visible = on
		t._bar.Visible = on
		tw(t._btn, 0.15, {BackgroundTransparency = on and 0.35 or 1})
		local col = on and self.accent or Theme.textDim
		tw(t._label, 0.15, {TextColor3 = on and Theme.text or Theme.textDim})
		if t._icon:IsA("ImageLabel") then tw(t._icon, 0.15, {ImageColor3 = col}) else t._icon.TextColor3 = col end
	end
	if self.searchBox.Text ~= "" then self:applySearch(self.searchBox.Text) end
end

function UI:_section(tab, opts)
	opts = opts or {}
	local sec = {tab = tab, window = self, controls = {}}
	local holder = mk("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = #tab.sections + 1}, tab._page)
	local header = mk("TextButton", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), Text = "", AutoButtonColor = false}, holder)
	local hic = iconImg(opts.Icon or "circle", 15, header)
	hic.AnchorPoint = Vector2.new(0, 0.5)
	hic.Position = UDim2.new(0, 2, 0.5, 0)
	local hlb = mk("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.new(0, 24, 0, 0), Size = UDim2.new(1, -50, 1, 0),
		Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.text, Text = opts.Title or "Секция",
	}, header)
	local chev = iconImg("chevron-down", 15, header)
	chev.AnchorPoint = Vector2.new(1, 0.5)
	chev.Position = UDim2.new(1, -4, 0.5, 0)
	local body = mk("Frame", {BackgroundColor3 = Theme.panel, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 26), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y}, holder)
	corner(body, 8)
	strokeOf(body, 0.94, 1)
	padOf(body, 8, 8, 6, 8)
	local bodyLayout = mk("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)}, body)
	sec._holder, sec._body, sec._chev = holder, body, chev
	sec.open = true
	header.MouseButton1Click:Connect(function()
		sec.open = not sec.open
		body.Visible = sec.open
		tw(chev, 0.2, {Rotation = sec.open and 0 or -90})
	end)
	if opts.Sub then
		mk("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(1, -150, 0, 4), Size = UDim2.new(0, 120, 0, 14), Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Theme.textDim, Text = opts.Sub}, header)
	end

	local function reg(ctl)
		ctl.section = sec
		ctl.tab = tab
		table.insert(sec.controls, ctl)
		table.insert(tab.controls, ctl)
		table.insert(self.controls, ctl)
		if ctl.flag then
			Hub.flagCtl[ctl.flag] = ctl
			Hub.flags[ctl.flag] = ctl.Get()
			local oldSet = ctl.Set
			ctl.Set = function(s, v, fire)
				oldSet(s, v, fire)
				if fire ~= false and Hub.onChange then task.spawn(Hub.onChange, ctl.flag, ctl.Get()) end
			end
		end
		return ctl
	end
	sec._reg = reg

	function sec:Toggle(o) return self._reg(self.window:_toggle(self, o)) end
	function sec:Slider(o) return self._reg(self.window:_slider(self, o)) end
	function sec:Dropdown(o) return self._reg(self.window:_dropdown(self, o)) end
	function sec:Color(o) return self._reg(self.window:_color(self, o)) end
	function sec:Keybind(o) return self._reg(self.window:_keybind(self, o)) end
	function sec:Button(o) return self._reg(self.window:_button(self, o)) end
	function sec:Input(o) return self._reg(self.window:_input(self, o)) end
	function sec:Paragraph(o) return self._reg(self.window:_paragraph(self, o)) end
	function sec:Label(text) return self._reg(self.window:_paragraph(self, {Text = text, noTitle = true})) end
	function sec:Divider()
		local d = mk("Frame", {BackgroundColor3 = Theme.stroke, BackgroundTransparency = 0.9, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1)}, self._body)
		return {frame = d, SetVisible = function(_, v) d.Visible = v end}
	end
	function sec:Custom(height)
		local f = mk("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height or 100)}, self._body)
		return f
	end
	table.insert(tab.sections, sec)
	return sec
end

local function rowBase(sec, height)
	local row = mk("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height or 28)}, sec._body)
	return row
end

function UI:_mkSubBtn(parent, onClick)
	local b = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, 22, 0, 20),
		BackgroundColor3 = Theme.panel2, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 5,
	}, parent)
	corner(b, 5)
	local d = iconImg("ellipsis", 13, b)
	d.AnchorPoint = Vector2.new(0.5, 0.5)
	d.Position = UDim2.new(0.5, 0, 0.5, 0)
	b.MouseButton1Click:Connect(onClick)
	return b
end

function UI:_buildSub(pop, items, parentCtl)
	local fakeSec = {_body = pop}
	for _, it in ipairs(items or {}) do
		local t = it.Type
		if t == "Toggle" then self:_toggle(fakeSec, it)
		elseif t == "Slider" then self:_slider(fakeSec, it)
		elseif t == "Dropdown" then self:_dropdown(fakeSec, it)
		elseif t == "Color" then self:_color(fakeSec, it)
		elseif t == "Keybind" then self:_keybind(fakeSec, it)
		elseif t == "Button" then self:_button(fakeSec, it)
		elseif t == "Input" then self:_input(fakeSec, it) end
	end
end

function UI:_toggle(sec, o)
	o = o or {}
	local row = rowBase(sec, 28)
	local hit = mk("TextButton", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "", ZIndex = 4}, row)
	local lb = mk("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, -56, 1, 0),
		Font = Enum.Font.Gotham, TextSize = 12.5, TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.text, Text = o.Name or "Toggle", ZIndex = 3,
	}, row)
	local right = o.Sub and -28 or 0
	local box = mk("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, right, 0.5, 0), Size = UDim2.new(0, 18, 0, 18),
		BackgroundColor3 = Theme.panel2, BorderSizePixel = 0, ZIndex = 3,
	}, row)
	corner(box, 5)
	local boxStroke = strokeOf(box, 0.8, 1.2)
	local check = mk("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Font = Enum.Font.GothamBlack,
		TextSize = 13, Text = "✓", TextColor3 = Theme.accentDark, TextTransparency = 1, ZIndex = 4,
	}, box)
	local ctl = {kind = "toggle", flag = o.Flag, frame = row, name = o.Name or ""}
	local value = o.Default == true
	local function draw(instant)
		local t = instant and 0 or 0.15
		tw(box, t, {BackgroundColor3 = value and self.accent or Theme.panel2})
		tw(check, t, {TextTransparency = value and 0 or 1})
		boxStroke.Transparency = value and 0.4 or 0.8
		boxStroke.Color = value and self.accent or Theme.stroke
	end
	function ctl.Get() return value end
	function ctl.Set(_, v, fire)
		value = v == true
		draw()
		if fire ~= false and o.Callback then task.spawn(o.Callback, value) end
	end
	function ctl.SetVisible(_, v) row.Visible = v end
	hit.MouseButton1Click:Connect(function() ctl:Set(not value) end)
	if o.Sub then
		self:_mkSubBtn(row, function()
			local ap, as = row.AbsolutePosition, row.AbsoluteSize
			self:openPopupAt(Vector2.new(ap.X + as.X, ap.Y), Vector2.new(0, as.Y), function(pop)
				self:_buildSub(pop, o.Sub, ctl)
			end, o.SubWidth or 210)
		end)
	end
	draw(true)
	return ctl
end

function UI:_slider(sec, o)
	o = o or {}
	local row = rowBase(sec, 40)
	local lb = mk("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(1, -70, 0, 16), Font = Enum.Font.Gotham,
		TextSize = 12.5, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.text, Text = o.Name or "Slider",
	}, row)
	local valLb = mk("TextLabel", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 70, 0, 16), Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = self.accent, Text = "",
	}, row)
	self:regAccent(valLb, "TextColor3")
	local barBg = mk("Frame", {BackgroundColor3 = Theme.panel2, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 24), Size = UDim2.new(1, 0, 0, 6)}, row)
	corner(barBg, 3)
	local fill = mk("Frame", {BackgroundColor3 = self.accent, BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0)}, barBg)
	corner(fill, 3)
	self:regAccent(fill, "BackgroundColor3")
	local knob = mk("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, 12, 0, 12)}, barBg)
	corner(knob, 6)
	local hit = mk("TextButton", {BackgroundTransparency = 1, Position = UDim2.new(0, -4, 0, -8), Size = UDim2.new(1, 8, 1, 16), Text = "", ZIndex = 4}, barBg)

	local min, max = o.Min or 0, o.Max or 100
	local dec = o.Decimals or 0
	local suffix = o.Suffix or ""
	local value = clamp(o.Default or min, min, max)
	local ctl = {kind = "slider", flag = o.Flag, frame = row, name = o.Name or ""}
	local function fmt(v)
		return string.format(dec > 0 and ("%." .. dec .. "f") or "%d", v) .. suffix
	end
	local function draw()
		local a = (value - min) / (max - min)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
		valLb.Text = fmt(value)
	end
	function ctl.Get() return value end
	function ctl.Set(_, v, fire)
		value = clamp(tonumber(v) or min, min, max)
		if dec == 0 then value = math.floor(value + 0.5) end
		draw()
		if fire ~= false and o.Callback then task.spawn(o.Callback, value) end
	end
	function ctl.SetVisible(_, v) row.Visible = v end
	local dragging = false
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			local a = clamp((input.Position.X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
			ctl:Set(min + (max - min) * a)
		end
	end)
	hit.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
	connect(UIS.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local a = clamp((input.Position.X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
			ctl:Set(min + (max - min) * a)
		end
	end)
	draw()
	return ctl
end

function UI:_dropdown(sec, o)
	o = o or {}
	local row = rowBase(sec, 28)
	local lb = mk("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(0.5, 0, 1, 0), Font = Enum.Font.Gotham, TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.text, Text = o.Name or "Dropdown",
	}, row)
	local boxBtn = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 2), Size = UDim2.new(0, 150, 0, 24),
		BackgroundColor3 = Theme.panel2, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 4,
	}, row)
	corner(boxBtn, 6)
	local valLb = mk("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(1, -26, 1, 0),
		Font = Enum.Font.GothamMedium, TextSize = 11.5, TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.text, Text = "", ZIndex = 5, TextTruncate = Enum.TextTruncate.AtEnd,
	}, boxBtn)
	local chev = iconImg("chevron-down", 13, boxBtn)
	chev.AnchorPoint = Vector2.new(1, 0.5)
	chev.Position = UDim2.new(1, -6, 0.5, 0)
	chev.ZIndex = 5

	local options = o.Options or {}
	local value = o.Default
	if value == nil then value = options[1] end
	local ctl = {kind = "dropdown", flag = o.Flag, frame = row, name = o.Name or ""}
	function ctl.Get() return value end
	function ctl.Set(_, v, fire)
		value = v
		valLb.Text = tostring(v)
		if fire ~= false and o.Callback then task.spawn(o.Callback, value) end
	end
	function ctl.SetVisible(_, v) row.Visible = v end
	function ctl.Refresh(_, newOptions, keep)
		options = newOptions or options
		if not keep then ctl:Set(options[1]) else valLb.Text = tostring(value) end
	end
	boxBtn.MouseButton1Click:Connect(function()
		local ap = boxBtn.AbsolutePosition
		local as = boxBtn.AbsoluteSize
		self:openPopupAt(Vector2.new(ap.X, ap.Y + as.Y + 4), Vector2.new(as.X, 0), function(pop)
			pop.AutomaticSize = Enum.AutomaticSize.None
			local h = math.min(#options * 26 + 10, 220)
			pop.Size = UDim2.new(0, 170, 0, h)
			local sf = mk("ScrollingFrame", {
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2,
				ScrollBarImageColor3 = self.accent, BorderSizePixel = 0, ZIndex = 61,
			}, pop)
			mk("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2)}, sf)
			for _, opt in ipairs(options) do
				local ob = mk("TextButton", {
					BackgroundColor3 = Theme.panel2, BackgroundTransparency = opt == value and 0 or 0.5,
					BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 24), Text = "", AutoButtonColor = false, ZIndex = 62,
				}, sf)
				corner(ob, 5)
				mk("TextLabel", {
					BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(1, -12, 1, 0),
					Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = opt == value and self.accent or Theme.text, Text = tostring(opt), ZIndex = 63,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, ob)
				ob.MouseButton1Click:Connect(function()
					ctl:Set(opt)
					self:closePopup()
				end)
			end
		end, 170)
	end)
	valLb.Text = tostring(value)
	return ctl
end

function UI:_color(sec, o)
	o = o or {}
	local row = rowBase(sec, 28)
	mk("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(1, -60, 1, 0), Font = Enum.Font.Gotham, TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.text, Text = o.Name or "Цвет",
	}, row)
	local sw = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, 34, 0, 18),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 4,
	}, row)
	corner(sw, 5)
	strokeOf(sw, 0.7, 1)
	local value = o.Default or Color3.new(1, 1, 1)
	local ctl = {kind = "color", flag = o.Flag, frame = row, name = o.Name or ""}
	function ctl.Get() return value end
	function ctl.Set(_, v, fire)
		if typeof(v) == "Color3" then value = v end
		sw.BackgroundColor3 = value
		if fire ~= false and o.Callback then task.spawn(o.Callback, value) end
	end
	function ctl.SetVisible(_, v) row.Visible = v end
	sw.BackgroundColor3 = value
	sw.MouseButton1Click:Connect(function()
		local ap, as = sw.AbsolutePosition, sw.AbsoluteSize
		self:openPopupAt(Vector2.new(ap.X + as.X, ap.Y), Vector2.new(0, as.Y), function(pop)
			local presets = {
				Color3.fromRGB(240, 180, 40), Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 60, 120), Color3.fromRGB(190, 90, 255),
				Color3.fromRGB(120, 100, 255), Color3.fromRGB(80, 140, 255), Color3.fromRGB(70, 200, 255), Color3.fromRGB(60, 220, 180),
				Color3.fromRGB(80, 220, 120), Color3.fromRGB(180, 255, 90), Color3.fromRGB(255, 230, 90), Color3.fromRGB(255, 160, 60),
				Color3.fromRGB(255, 255, 255), Color3.fromRGB(180, 180, 190), Color3.fromRGB(110, 110, 125), Color3.fromRGB(20, 20, 26),
			}
			local grid = mk("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 4 * 24)}, pop)
			for i, c in ipairs(presets) do
				local x = (i - 1) % 4
				local y = math.floor((i - 1) / 4)
				local b = mk("TextButton", {
					BackgroundColor3 = c, BorderSizePixel = 0, Position = UDim2.new(0, x * 48, 0, y * 24),
					Size = UDim2.new(0, 42, 0, 20), Text = "", AutoButtonColor = false, ZIndex = 62,
				}, grid)
				corner(b, 5)
				b.MouseButton1Click:Connect(function() ctl:Set(c) end)
			end
			local function rgbSlider(idx, label, yy)
				local slb = mk("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, yy), Size = UDim2.new(0, 16, 0, 18), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.textDim, Text = label, ZIndex = 62}, pop)
				local bg = mk("Frame", {BackgroundColor3 = Theme.panel2, BorderSizePixel = 0, Position = UDim2.new(0, 20, 0, yy + 5), Size = UDim2.new(1, -20, 0, 8), ZIndex = 62}, pop)
				corner(bg, 4)
				local fl = mk("Frame", {BackgroundColor3 = self.accent, BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0), ZIndex = 63}, bg)
				corner(fl, 4)
				local hb = mk("TextButton", {BackgroundTransparency = 1, Position = UDim2.new(0, -4, 0, -6), Size = UDim2.new(1, 8, 1, 12), Text = "", ZIndex = 64}, bg)
				local dragging = false
				local function apply(x)
					local a = clamp((x - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
					local comps = {value.R, value.G, value.B}
					comps[idx] = a
					ctl:Set(Color3.new(comps[1], comps[2], comps[3]))
				end
				hb.InputBegan:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = true apply(inp.Position.X) end
				end)
				hb.InputEnded:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
				end)
				connect(UIS.InputChanged, function(inp)
					if not Hub.alive then return end
				if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then apply(inp.Position.X) end
				end)
				return {set = function(a) fl.Size = UDim2.new(a, 0, 1, 0) end}
			end
			local s1 = rgbSlider(1, "R", 4 * 24 + 8)
			local s2 = rgbSlider(2, "G", 4 * 24 + 30)
			local s3 = rgbSlider(3, "B", 4 * 24 + 52)
			s1.set(value.R) s2.set(value.G) s3.set(value.B)
			pop.Size = UDim2.new(0, 200, 0, 4 * 24 + 62)
			pop.AutomaticSize = Enum.AutomaticSize.None
		end, 200)
	end)
	return ctl
end

function UI:_keybind(sec, o)
	o = o or {}
	local row = rowBase(sec, 28)
	mk("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(1, -90, 1, 0), Font = Enum.Font.Gotham, TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.text, Text = o.Name or "Клавиша",
	}, row)
	local kb = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, 74, 0, 22),
		BackgroundColor3 = Theme.panel2, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 4,
	}, row)
	corner(kb, 6)
	local klb = mk("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Font = Enum.Font.GothamBold, TextSize = 11,
		TextColor3 = self.accent, Text = "", ZIndex = 5,
	}, kb)
	self:regAccent(klb, "TextColor3")
	local value = o.Default or Enum.KeyCode.Unknown
	local listening = false
	local ctl = {kind = "keybind", flag = o.Flag, frame = row, name = o.Name or ""}
	local function name()
		if value == Enum.KeyCode.Unknown then return "—" end
		return value.Name
	end
	function ctl.Get() return value.Name end
	function ctl.Set(_, v, fire)
		if typeof(v) == "EnumItem" then value = v
		elseif type(v) == "string" then
			local ok, kc = pcall(function() return Enum.KeyCode[v] end)
			if ok and kc then value = kc end
		end
		klb.Text = name()
		if fire ~= false and o.Callback then task.spawn(o.Callback, value) end
	end
	function ctl.SetVisible(_, v) row.Visible = v end
	kb.MouseButton1Click:Connect(function()
		listening = true
		klb.Text = "…"
	end)
	connect(UIS.InputBegan, function(input, gpe)
		if not listening then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			listening = false
			if input.KeyCode == Enum.KeyCode.Escape then
				klb.Text = name()
			else
				ctl:Set(input.KeyCode)
			end
		end
	end)
	klb.Text = name()
	return ctl
end

function UI:_button(sec, o)
	o = o or {}
	local b = mk("TextButton", {
		BackgroundColor3 = Theme.panel2, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 28),
		Text = "", AutoButtonColor = false, ZIndex = 4,
	}, sec._body)
	corner(b, 7)
	local st = strokeOf(b, 0.75, 1)
	st.Color = self.accent
	self:regAccent(st, "Color")
	local lb = mk("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Font = Enum.Font.GothamBold, TextSize = 12.5,
		TextColor3 = Theme.text, Text = o.Name or "Кнопка", ZIndex = 5,
	}, b)
	local ctl = {kind = "button", flag = nil, frame = b, name = o.Name or ""}
	function ctl.Get() return nil end
	function ctl.Set() end
	function ctl.SetVisible(_, v) b.Visible = v end
	function ctl.SetText(_, t) lb.Text = t end
	b.MouseButton1Click:Connect(function()
		tw(b, 0.1, {BackgroundColor3 = Theme.hover})
		task.delay(0.12, function() tw(b, 0.15, {BackgroundColor3 = Theme.panel2}) end)
		if o.Callback then task.spawn(o.Callback) end
	end)
	return ctl
end

function UI:_input(sec, o)
	o = o or {}
	local row = rowBase(sec, 28)
	mk("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(0.45, 0, 1, 0), Font = Enum.Font.Gotham, TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.text, Text = o.Name or "Поле",
	}, row)
	local box = mk("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, 160, 0, 24),
		BackgroundColor3 = Theme.panel2, BorderSizePixel = 0, Text = o.Default or "",
		PlaceholderText = o.Placeholder or "…", PlaceholderColor3 = Theme.textDim,
		Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.text, ClearTextOnFocus = false, ZIndex = 4,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	corner(box, 6)
	padOf(box, 8, 8, 0, 0)
	local ctl = {kind = "input", flag = o.Flag, frame = row, name = o.Name or ""}
	local value = o.Default or ""
	function ctl.Get() return value end
	function ctl.Set(_, v, fire)
		value = tostring(v or "")
		box.Text = value
		if fire ~= false and o.Callback then task.spawn(o.Callback, value) end
	end
	function ctl.SetVisible(_, v) row.Visible = v end
	box.FocusLost:Connect(function(enter)
		value = box.Text
		if o.Callback then task.spawn(o.Callback, value, enter) end
	end)
	return ctl
end

function UI:_paragraph(sec, o)
	o = o or {}
	local f = mk("Frame", {BackgroundColor3 = Theme.panel2, BackgroundTransparency = 0.4, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y}, sec._body)
	corner(f, 7)
	padOf(f, 10, 10, 7, 8)
	if not o.noTitle then
		mk("TextLabel", {
			BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamBold, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = self.accent, Text = o.Title or "",
		}, f)
	end
	local body = mk("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, o.noTitle and 0 or 16), Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 11.5, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		TextColor3 = Theme.textDim, Text = o.Text or "",
	}, f)
	local ctl = {kind = "paragraph", flag = nil, frame = f, name = (o.Title or "") .. " " .. (o.Text or "")}
	function ctl.Get() return nil end
	function ctl.Set() end
	function ctl.SetText(_, t) body.Text = t end
	function ctl.SetVisible(_, v) f.Visible = v end
	return ctl
end

function UI:applySearch(text)
	text = (text or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	for _, tab in ipairs(self.tabs) do
		for _, sec in ipairs(tab.sections) do
			local anyVisible = false
			for _, ctl in ipairs(sec.controls) do
				local match = text == "" or (ctl.name or ""):lower():find(text, 1, true) ~= nil
				if ctl.SetVisible then ctl:SetVisible(match) end
				if match then anyVisible = true end
			end
			sec._holder.Visible = anyVisible
		end
	end
	if text ~= "" and self.activeTab then
		local has = false
		for _, sec in ipairs(self.activeTab.sections) do
			if sec._holder.Visible then has = true break end
		end
		if not has then
			for _, tab in ipairs(self.tabs) do
				local ok = false
				for _, sec in ipairs(tab.sections) do
					if sec._holder.Visible then ok = true break end
				end
				if ok then self:selectTab(tab) break end
			end
		end
	end
end

function UI:Destroy()
	pcall(function() self.gui:Destroy() end)
end

UI_MODULE = UI

--========================================================================
--  Конфиги (BHUB rework/Games/MM2)
--  Именованный конфиг меняется ТОЛЬКО кнопкой «Сохранить».
--  Автосейв пишется в отдельный _autosave.json и грузится при старте.
--========================================================================
local Config = {dir = "BHUB rework/Games/MM2", current = nil, autosaveOn = true}
local AUTOSAVE = "_autosave"

local function cfgEncode(v)
	local t = typeof(v)
	if t == "Color3" then return {__c = {v.R, v.G, v.B}} end
	if t == "EnumItem" then return {__e = tostring(v)} end
	if t == "Vector2" then return {__v2 = {v.X, v.Y}} end
	if t == "Vector3" then return {__v3 = {v.X, v.Y, v.Z}} end
	return v
end
local function cfgDecode(v)
	if type(v) == "table" then
		if v.__c then return Color3.new(v.__c[1], v.__c[2], v.__c[3]) end
		if v.__e then return v.__e end
		if v.__v2 then return Vector2.new(v.__v2[1], v.__v2[2]) end
		if v.__v3 then return Vector3.new(v.__v3[1], v.__v3[2], v.__v3[3]) end
	end
	return v
end
local function cfgSanitize(name)
	name = tostring(name or ""):gsub("[/\\*\":']", ""):gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then return nil end
	return name
end
function Config.ensure()
	if not makefolder then return end
	pcall(function()
		if not isfolder("BHUB rework") then makefolder("BHUB rework") end
		if not isfolder("BHUB rework/Games") then makefolder("BHUB rework/Games") end
		if not isfolder(Config.dir) then makefolder(Config.dir) end
		if not isfolder(Config.dir .. "/assets") then makefolder(Config.dir .. "/assets") end
	end)
end
function Config.path(name)
	return Config.dir .. "/" .. name .. ".json"
end
function Config.list()
	local out = {}
	if not listfiles then return out end
	Config.ensure()
	local ok, files = pcall(listfiles, Config.dir)
	if not ok or type(files) ~= "table" then return out end
	for _, f in ipairs(files) do
		local n = tostring(f):match("([^/\\]+)%.json$")
		if n and n ~= AUTOSAVE then table.insert(out, n) end
	end
	table.sort(out)
	return out
end
function Config.collect()
	local data = {}
	for flag, ctl in pairs(Hub.flagCtl) do
		local ok, v = pcall(ctl.Get)
		if ok and v ~= nil then data[flag] = cfgEncode(v) end
	end
	return data
end
function Config.write(name)
	name = cfgSanitize(name)
	if not name or not writefile then return false end
	Config.ensure()
	local json = HttpService:JSONEncode(Config.collect())
	local ok = pcall(function() writefile(Config.path(name), json) end)
	return ok
end
function Config.apply(name)
	name = cfgSanitize(name)
	if not name or not readfile or not isfile then return false end
	if not isfile(Config.path(name)) then return false end
	local ok, raw = pcall(readfile, Config.path(name))
	if not ok or not raw then return false end
	local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
	if not ok2 or type(data) ~= "table" then return false end
	for flag, v in pairs(data) do
		local ctl = Hub.flagCtl[flag]
		if ctl then
			local val = cfgDecode(v)
			pcall(function() ctl:Set(val, true) end)
		end
	end
	return true
end
function Config.delete(name)
	name = cfgSanitize(name)
	if not name or not delfile then return false end
	local p = Config.path(name)
	if isfile and isfile(p) then
		return pcall(function() delfile(p) end)
	end
	return false
end

local autosaveTimer = nil
function Config.scheduleAutosave()
	if not Config.autosaveOn then return end
	if autosaveTimer then return end
	autosaveTimer = task.delay(0.6, function()
		autosaveTimer = nil
		if Config.autosaveOn and Hub.alive then
			pcall(function() Config.write(AUTOSAVE) end)
		end
	end)
end
function Config.loadAutosave()
	pcall(function() Config.apply(AUTOSAVE) end)
end

Config.ensure()
Hub.onChange = function() Config.scheduleAutosave() end

function Config.save(name) Config.write(name) end
function Config.load(name) Config.apply(name) end
Hub.Config = Config

--========================================================================
--  Настройки (значения по умолчанию)
--========================================================================
S = {
	esp = {on = false, chams = true, names = true, dist = true, health = false, tracers = false,
		murd = true, sher = true, inno = true, maxDist = 2000, fill = 0.55, outline = 0, textSize = 13,
		gun = false,
		colors = {
			Murderer = Color3.fromRGB(255, 60, 60), Sheriff = Color3.fromRGB(70, 150, 255),
			Innocent = Color3.fromRGB(80, 255, 120), Neutral = Color3.fromRGB(230, 230, 230),
			Gun = Color3.fromRGB(255, 220, 60),
		}},
	noclip = false,
	fly = {on = false, speed = 60},
	speed = {on = false, value = 24},
	jump = {on = false, value = 70},
	infJump = false, bhop = false,
	gravity = {on = false, value = 196},
	antiFling = false, antiAfk = true,
	aim = {
		silent = false, aimbot = false, autoShoot = false, mode = "Murderer", part = "HumanoidRootPart",
		pred = 0.1, hitChance = 100, wall = false, fovOn = true, fov = 200, fovShow = true, fovFill = false,
		fovColor = Color3.fromRGB(120, 220, 255), smooth = 0.35, hold = false, gunOnly = true,
		shootDelay = 2.2, wallbang = false,
	},
	knife = {auto = false, delay = 1.2, range = 150, killAll = false, aura = false, auraRange = 20, wall = true},
	troll = {target = nil, touchFling = false, orbit = false, orbitSpeed = 3, orbitRadius = 6, stick = false,
		headsit = false, spin = false, spinSpeed = 40, flingTime = 2.5},
	farm = {on = false, speed = 26, method = "Tween", full = "Reset", avoid = true, avoidDist = 30,
		autoGun = false, collected = 0, status = "Выключен",
		safe = false, safeSpeed = 14, collectMode = "V1", murderMode = false, spare = 3,
		avoidCrowd = true, crowdRadius = 25, autoRejoin = false,
		hopFarmSrv = true, farmSrvMax = 18,
		webhook = "", webhookOn = false, webhookEvery = 60},
	emote = {name = "ninja", speed = 1, auto = false, loop = true},
	vis = {fullbright = false, time = false, clock = 14, fog = false, shadows = false, fov = false, fovValue = 90,
		zoom = false, xray = false, xrayVal = 0.65, selfChams = false, selfColor = Color3.fromRGB(255, 120, 255),
		trail = false, trailColor = Color3.fromRGB(120, 220, 255), sat = 0, con = 0, bright = 0,
		tint = Color3.fromRGB(255, 255, 255), bloom = false, rays = false, ambient = false,
		ambColor = Color3.fromRGB(120, 120, 160)},
}

--========================================================================
--  Ядро фич v2.1.2: роли, аим, нож, ESP, движение, троллинг, фарм, эмоции, визуалы
--========================================================================
--========================================================================
--  Роли (MM2)
--========================================================================
local Roles = {data = {}, source = nil}
local function hasTool(plr, name)
	local c, b = plr.Character, plr:FindFirstChildOfClass("Backpack")
	return (c and c:FindFirstChild(name) ~= nil) or (b and b:FindFirstChild(name) ~= nil) or false
end
function Roles.loadSource()
	if Roles.source then return Roles.source end
	local function try(m)
		if not (m and m:IsA("ModuleScript")) then return nil end
		local ok, mod = pcall(require, m)
		if ok and type(mod) == "table" and type(mod.GetLatestPlayerData) == "function" then return mod end
	end
	local mods = RS:FindFirstChild("Modules")
	Roles.source = try(mods and mods:FindFirstChild("CurrentRoundClient"))
		or try(RS:FindFirstChild("CurrentRoundClient"))
		or try(RS:FindFirstChild("Client") and RS.Client:FindFirstChild("CurrentRoundClient"))
	return Roles.source
end
function Roles.refresh()
	local src = Roles.loadSource()
	if src then
		local ok, data = pcall(src.GetLatestPlayerData)
		if ok and type(data) == "table" then Roles.data = data; return end
	end
	local data = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local role
		if p.Character then
			for _, t in ipairs(p.Character:GetChildren()) do
				if t:IsA("Tool") then
					local n = t.Name:lower()
					if n:find("knife", 1, true) then role = "Murderer" elseif n:find("gun", 1, true) then role = "Sheriff" end
				end
			end
		end
		if role then data[p.Name] = {Role = role, Dead = not alive(p.Character)} end
	end
	Roles.data = data
end
-- возвращает "Murderer" | "Sheriff" | "Hero" | "Innocent" | nil, dead
function Roles.get(plr)
	local d = Roles.data[plr.Name]
	local role = d and d.Role and tostring(d.Role):lower()
	local dead = d and (d.Dead == true or d.Killed == true) or false
	if not role then return nil, not alive(plr.Character) end
	if role:find("murder", 1, true) then return "Murderer", dead end
	if role:find("hero", 1, true) then return "Hero", dead end
	if role:find("sheriff", 1, true) then return "Sheriff", dead end
	if hasTool(plr, "Gun") then return "Hero", dead end
	return "Innocent", dead
end
function Roles.find(kind)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and alive(p.Character) then
			local r, dead = Roles.get(p)
			if not dead and ((kind == "Murderer" and r == "Murderer") or (kind == "Sheriff" and (r == "Sheriff" or r == "Hero"))) then
				return p
			end
		end
	end
end
function Roles.mine() return Roles.get(LP) end
spawnLoop(0.25, Roles.refresh)

--========================================================================
--  Поиск цели / видимость / стрельба
--========================================================================
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function visibleFrom(origin, part)
	rayParams.FilterDescendantsInstances = {LP.Character, part.Parent}
	return Workspace:Raycast(origin, part.Position - origin, rayParams) == nil
end
local function predicted(part, t)
	local v = Vector3.zero
	pcall(function() v = part.AssemblyLinearVelocity end)
	return part.Position + v * t
end

local Aim = {last = 0, bypass = false}
local function gunTool(equip)
	local c = LP.Character
	if not c then return nil end
	local g = c:FindFirstChild("Gun")
	if g then return g end
	local b = LP:FindFirstChildOfClass("Backpack")
	g = b and b:FindFirstChild("Gun")
	if g and equip then
		local h = getHum()
		if h then pcall(function() h:EquipTool(g) end) end
		local t0 = os.clock()
		while not c:FindFirstChild("Gun") and os.clock() - t0 < 0.5 do task.wait() end
		return c:FindFirstChild("Gun")
	end
	return g
end
local function knifeTool(equip)
	local c = LP.Character
	if not c then return nil end
	local k = c:FindFirstChild("Knife")
	if k then return k end
	local b = LP:FindFirstChildOfClass("Backpack")
	k = b and b:FindFirstChild("Knife")
	if k and equip then
		local h = getHum()
		if h then pcall(function() h:EquipTool(k) end) end
		local t0 = os.clock()
		while not c:FindFirstChild("Knife") and os.clock() - t0 < 0.5 do task.wait() end
		return c:FindFirstChild("Knife")
	end
	return k
end

-- выбор цели для оружия. opts: {ignoreFov, wall}
function Aim.pick(opts)
	opts = opts or {}
	local cfg = S.aim
	local cam = camera()
	if not cam then return end
	local mouse = UIS:GetMouseLocation()
	local best, bestPart, bestScore
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and alive(p.Character) then
			local role, dead = Roles.get(p)
			local ok = not dead
			if ok and cfg.mode == "Murderer" then ok = role == "Murderer" end
			if ok then
				local part = p.Character:FindFirstChild(cfg.part) or p.Character:FindFirstChild("HumanoidRootPart")
				if part then
					local sp, onScreen = cam:WorldToViewportPoint(part.Position)
					local d2 = (Vector2.new(sp.X, sp.Y) - mouse).Magnitude
					local pass = true
					if cfg.fovOn and not opts.ignoreFov then pass = onScreen and d2 <= cfg.fov end
					if pass and (cfg.wall or opts.wall) then pass = visibleFrom(cam.CFrame.Position, part) end
					if pass then
						local score = (cfg.fovOn and not opts.ignoreFov) and d2 or (part.Position - cam.CFrame.Position).Magnitude
						if not bestScore or score < bestScore then best, bestPart, bestScore = p, part, score end
					end
				end
			end
		end
	end
	if best then return best, bestPart, predicted(bestPart, cfg.pred) end
end

function Aim.fire(gun, pos)
	local shoot = gun and gun:FindFirstChild("Shoot")
	local r = getRoot()
	if not (shoot and r) then return false end
	local muzzle = r:FindFirstChild("GunRaycastAttachment")
	local origin = muzzle and muzzle.WorldPosition or r.Position + Vector3.new(0, 1, 0)
	if S.aim.wallbang then
		local dir = (origin - pos)
		if dir.Magnitude > 4 then origin = pos + dir.Unit * 3 end
	end
	Aim.bypass = true
	local ok = pcall(function() shoot:FireServer(CFrame.new(origin, pos), CFrame.new(pos)) end)
	Aim.bypass = false
	Aim.last = os.clock()
	return ok
end

function Aim.shootMurderer()
	local m = Roles.find("Murderer")
	if not m then notify("Стрельба", "Мардер не найден", "warning"); return end
	local gun = gunTool(true)
	if not gun then notify("Стрельба", "У тебя нет пистолета", "warning"); return end
	local part = m.Character and (m.Character:FindFirstChild(S.aim.part) or m.Character:FindFirstChild("HumanoidRootPart"))
	if part then Aim.fire(gun, predicted(part, S.aim.pred)) end
end

-- Silent aim: подмена аргументов Shoot:FireServer
local hookOk = false
do
	local ok = pcall(function()
		if not (hookmetamethod and getnamecallmethod) then error("no hooks") end
		local old
		old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			if S.aim.silent and not Aim.bypass and getnamecallmethod() == "FireServer" then
				local args = {...}
				local okk = pcall(function()
					if typeof(self) == "Instance" and self.Name == "Shoot" and self.Parent and self.Parent.Name == "Gun" then
						if math.random(100) <= S.aim.hitChance then
							local _, _, pos = Aim.pick({})
							if pos then
								local o = typeof(args[1]) == "CFrame" and args[1].Position or (getRoot() and getRoot().Position) or pos
								args[1] = CFrame.new(o, pos)
								args[2] = CFrame.new(pos)
							end
						end
					end
				end)
				if okk then
					if setnamecallmethod then pcall(setnamecallmethod, "FireServer") end
					return old(self, unpack(args))
				end
			end
			return old(self, ...)
		end))
		Hub.oldNamecall = old
	end)
	hookOk = ok
end

-- Круг FOV
local FovGui = Instance.new("ScreenGui")
FovGui.Name = "BaltikaFov"; FovGui.IgnoreGuiInset = true; FovGui.ResetOnSpawn = false; FovGui.DisplayOrder = 99998
protect(FovGui); FovGui.Parent = guiParent()
local FovCircle = Instance.new("Frame")
FovCircle.AnchorPoint = Vector2.new(0.5, 0.5); FovCircle.BackgroundTransparency = 1; FovCircle.BorderSizePixel = 0
FovCircle.Visible = false; FovCircle.Parent = FovGui
local fovCorner = Instance.new("UICorner"); fovCorner.CornerRadius = UDim.new(1, 0); fovCorner.Parent = FovCircle
local fovStroke = Instance.new("UIStroke"); fovStroke.Thickness = 1.5; fovStroke.Parent = FovCircle
onUnload(function() FovGui:Destroy() end)

local aimTarget
connect(RunService.RenderStepped, function()
	local cfg = S.aim
	local show = cfg.fovShow and cfg.fovOn and (cfg.silent or cfg.aimbot)
	FovCircle.Visible = show
	if show then
		local m = UIS:GetMouseLocation()
		FovCircle.Position = UDim2.fromOffset(m.X, m.Y)
		FovCircle.Size = UDim2.fromOffset(cfg.fov * 2, cfg.fov * 2)
		FovCircle.BackgroundTransparency = cfg.fovFill and 0.85 or 1
		FovCircle.BackgroundColor3 = cfg.fovColor
		fovStroke.Color = aimTarget and Color3.fromRGB(255, 255, 255) or cfg.fovColor
	end
	-- aimbot (камера)
	aimTarget = nil
	if cfg.aimbot then
		local ch = LP.Character
		if not ch then return end
		if cfg.gunOnly and not ch:FindFirstChild("Gun") then return end
		if cfg.hold and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
		local _, _, pos = Aim.pick({})
		local cam = camera()
		if pos and cam then
			aimTarget = pos
			cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, pos), math.clamp(cfg.smooth, 0.02, 1))
		end
	end
end)

-- авто-стрельба
spawnLoop(0.1, function()
	if not S.aim.autoShoot then return end
	if os.clock() - Aim.last < S.aim.shootDelay then return end
	local r = Roles.mine()
	if r ~= "Sheriff" and r ~= "Hero" then return end
	local _, _, pos = Aim.pick({ignoreFov = true, wall = not S.aim.wallbang})
	if not pos then return end
	local gun = gunTool(true)
	if gun then Aim.fire(gun, pos) end
end)

--========================================================================
--  Нож (мардер)
--========================================================================
local Knife = {last = 0}
local KNIFE_PARTS = {"HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso", "Head"}
local function iAmMurderer()
	local r = Roles.mine()
	if r == "Murderer" then return true end
	return hasTool(LP, "Knife")
end
function Knife.hit(char)
	local k = knifeTool(true)
	if not k then return end
	local handle = k:FindFirstChild("Handle") or k:FindFirstChildWhichIsA("BasePart")
	if handle and firetouchinterest then
		for _, n in ipairs(KNIFE_PARTS) do
			local part = char:FindFirstChild(n)
			if part then
				pcall(function()
					firetouchinterest(handle, part, 0); firetouchinterest(handle, part, 1)
					firetouchinterest(part, handle, 0); firetouchinterest(part, handle, 1)
				end)
			end
		end
	end
	pcall(function() k:Activate() end)
end
function Knife.targets()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and alive(p.Character) then
			local _, dead = Roles.get(p)
			if not dead and p.Character:FindFirstChild("HumanoidRootPart") then table.insert(list, p) end
		end
	end
	return list
end
function Knife.killAll()
	if not iAmMurderer() then return end
	for _, p in ipairs(Knife.targets()) do Knife.hit(p.Character) end
end
function Knife.throw(pos)
	local k = knifeTool(true)
	local handle = k and k:FindFirstChild("Handle")
	local events = k and k:FindFirstChild("Events")
	local remote = events and events:FindFirstChild("KnifeThrown")
	if not (remote and handle) then return false end
	Knife.last = os.clock()
	return pcall(function() remote:FireServer(handle.CFrame, CFrame.new(pos)) end)
end
function Knife.nearest()
	local r = getRoot()
	local cam = camera()
	if not (r and cam) then return end
	local best, bestD
	for _, p in ipairs(Knife.targets()) do
		local part = p.Character.HumanoidRootPart
		local d = (part.Position - r.Position).Magnitude
		if d <= S.knife.range and (not S.knife.wall or visibleFrom(r.Position, part)) and (not bestD or d < bestD) then
			best, bestD = p, d
		end
	end
	return best, bestD
end
function Knife.throwNearest()
	if not iAmMurderer() then notify("Нож", "Ты не мардер", "warning"); return end
	local p, d = Knife.nearest()
	if not p then notify("Нож", "Нет целей в радиусе", "warning"); return end
	local part = p.Character.HumanoidRootPart
	Knife.throw(predicted(part, math.clamp((d or 50) / 120, 0.05, 0.4)))
end
spawnLoop(0.1, function()
	if S.knife.auto and iAmMurderer() and os.clock() - Knife.last > S.knife.delay then
		local p, d = Knife.nearest()
		if p then Knife.throw(predicted(p.Character.HumanoidRootPart, math.clamp(d / 120, 0.05, 0.4))) end
	end
end)
spawnLoop(0.2, function()
	if not iAmMurderer() then return end
	if S.knife.killAll then Knife.killAll() return end
	if S.knife.aura then
		local r = getRoot()
		if not r then return end
		for _, p in ipairs(Knife.targets()) do
			if (p.Character.HumanoidRootPart.Position - r.Position).Magnitude <= S.knife.auraRange then Knife.hit(p.Character) end
		end
	end
end)

--========================================================================
--  ESP
--========================================================================
local ESP = {objs = {}}
local function espFolder()
	if ESP.folder and ESP.folder.Parent then return ESP.folder end
	local f = Instance.new("Folder"); f.Name = "BaltikaESP"; protect(f); f.Parent = guiParent()
	ESP.folder = f
	return f
end
local function newEsp()
	local f = espFolder()
	local o = {}
	o.hl = Instance.new("Highlight")
	o.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; o.hl.Enabled = false; o.hl.Parent = f
	o.bb = Instance.new("BillboardGui")
	o.bb.AlwaysOnTop = true; o.bb.Size = UDim2.fromOffset(200, 44); o.bb.StudsOffset = Vector3.new(0, 3, 0)
	o.bb.Enabled = false; o.bb.Parent = f
	o.txt = Instance.new("TextLabel")
	o.txt.BackgroundTransparency = 1; o.txt.Size = UDim2.fromScale(1, 1); o.txt.Font = Enum.Font.GothamBold
	o.txt.TextStrokeTransparency = 0.3; o.txt.TextSize = 13; o.txt.Parent = o.bb
	if Drawing then
		pcall(function()
			o.line = Drawing.new("Line"); o.line.Thickness = 1.5; o.line.Visible = false
		end)
	end
	return o
end
local function destroyEsp(o)
	pcall(function() o.hl:Destroy() end)
	pcall(function() o.bb:Destroy() end)
	pcall(function() if o.line then o.line:Remove() end end)
end
local function roleColor(role)
	local c = S.esp.colors
	if role == "Murderer" then return c.Murderer, "Мардер" end
	if role == "Sheriff" then return c.Sheriff, "Шериф" end
	if role == "Hero" then return c.Sheriff, "Герой" end
	if role == "Innocent" then return c.Innocent, "Невинный" end
	return c.Neutral, ""
end
local function espStep()
	local cfg = S.esp
	local cam = camera()
	local myRoot = getRoot()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local o = ESP.objs[p]
			if not o then o = newEsp(); ESP.objs[p] = o end
			local c = p.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			local head = c and c:FindFirstChild("Head")
			local r = c and c:FindFirstChild("HumanoidRootPart")
			local role, dead = Roles.get(p)
			local show = cfg.on and h and h.Health > 0 and head and r and not dead
			local dist = (show and myRoot) and (r.Position - myRoot.Position).Magnitude or 0
			if show then
				if dist > cfg.maxDist then show = false
				elseif role == "Murderer" and not cfg.murd then show = false
				elseif (role == "Sheriff" or role == "Hero") and not cfg.sher then show = false
				elseif role == "Innocent" and not cfg.inno then show = false end
			end
			if show then
				local color, label = roleColor(role)
				o.hl.Enabled = cfg.chams
				if o.hl.Adornee ~= c then o.hl.Adornee = c end
				o.hl.FillColor, o.hl.OutlineColor = color, color
				o.hl.FillTransparency, o.hl.OutlineTransparency = cfg.fill, cfg.outline
				local want = cfg.names or cfg.dist or cfg.health
				o.bb.Enabled = want
				if want then
					if o.bb.Adornee ~= head then o.bb.Adornee = head end
					local lines = {}
					if cfg.names then table.insert(lines, p.DisplayName .. (label ~= "" and (" [" .. label .. "]") or "")) end
					local extra = {}
					if cfg.dist then table.insert(extra, math.floor(dist) .. "m") end
					if cfg.health then table.insert(extra, math.floor(h.Health) .. "HP") end
					if #extra > 0 then table.insert(lines, table.concat(extra, " | ")) end
					o.txt.Text = table.concat(lines, "\n")
					o.txt.TextColor3 = color; o.txt.TextSize = cfg.textSize
				end
				if o.line and cam then
					if cfg.tracers then
						local sp, on = cam:WorldToViewportPoint(r.Position)
						local vs = cam.ViewportSize
						o.line.Visible = on
						o.line.From = Vector2.new(vs.X / 2, vs.Y)
						o.line.To = Vector2.new(sp.X, sp.Y)
						o.line.Color = color
					else
						o.line.Visible = false
					end
				end
			else
				o.hl.Enabled = false; o.bb.Enabled = false
				if o.line then o.line.Visible = false end
			end
		end
	end
end
connect(RunService.RenderStepped, function() pcall(espStep) end)
connect(Players.PlayerRemoving, function(p)
	local o = ESP.objs[p]
	if o then destroyEsp(o); ESP.objs[p] = nil end
end)
onUnload(function()
	for _, o in pairs(ESP.objs) do destroyEsp(o) end
	ESP.objs = {}
	if ESP.folder then ESP.folder:Destroy() end
end)

-- ESP пистолета (GunDrop)
do
	local drops = {}
	local hl, bb, bbl
	local function ensure()
		if hl and hl.Parent then return end
		local f = espFolder()
		hl = Instance.new("Highlight"); hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = f
		bb = Instance.new("BillboardGui"); bb.AlwaysOnTop = true; bb.Size = UDim2.fromOffset(120, 24)
		bb.StudsOffset = Vector3.new(0, 2, 0); bb.Parent = f
		bbl = Instance.new("TextLabel"); bbl.BackgroundTransparency = 1; bbl.Size = UDim2.fromScale(1, 1)
		bbl.Font = Enum.Font.GothamBold; bbl.TextSize = 14; bbl.Text = "ПИСТОЛЕТ"; bbl.TextStrokeTransparency = 0.3; bbl.Parent = bb
	end
	local function remember(part)
		if part.Name == "GunDrop" and part:IsA("BasePart") then drops[part] = true end
	end
	connect(Workspace.DescendantAdded, remember)
	task.spawn(function() for _, d in ipairs(Workspace:GetDescendants()) do remember(d) end end)
	function Hub.findGunDrop()
		for part in pairs(drops) do
			if part.Parent and part:IsDescendantOf(Workspace) then return part end
			drops[part] = nil
		end
	end
	spawnLoop(0.15, function()
		local part = S.esp.gun and Hub.findGunDrop()
		if part then
			ensure()
			hl.Adornee = part; hl.Enabled = true; hl.FillColor = S.esp.colors.Gun; hl.OutlineColor = S.esp.colors.Gun
			hl.FillTransparency = 0.4
			bb.Adornee = part; bb.Enabled = true; bbl.TextColor3 = S.esp.colors.Gun
		elseif hl then
			hl.Enabled = false; bb.Enabled = false
		end
	end)
end

--========================================================================
--  Движение
--========================================================================
-- Noclip
local Move = {forceNoclip = 0}
connect(RunService.Stepped, function()
	if not (S.noclip or Move.forceNoclip > 0) then return end
	local c = LP.Character
	if not c then return end
	for _, p in ipairs(c:GetDescendants()) do
		if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
	end
end)
function Move.setNoclip(v)
	S.noclip = v
	if not v then
		local c = LP.Character
		if c then
			for _, n in ipairs({"Head", "UpperTorso", "LowerTorso", "Torso"}) do
				local p = c:FindFirstChild(n)
				if p and p:IsA("BasePart") then p.CanCollide = true end
			end
		end
	end
end

-- Fly
local Fly = {}
function Fly.stop()
	if Fly.bv then Fly.bv:Destroy(); Fly.bv = nil end
	if Fly.bg then Fly.bg:Destroy(); Fly.bg = nil end
	local h = getHum()
	if h then h.PlatformStand = false end
end
function Fly.start()
	Fly.stop()
	local r, h = getRoot(), getHum()
	if not (r and h) then return end
	Fly.bv = Instance.new("BodyVelocity")
	Fly.bv.MaxForce = Vector3.new(1e9, 1e9, 1e9); Fly.bv.Velocity = Vector3.zero; Fly.bv.Parent = r
	Fly.bg = Instance.new("BodyGyro")
	Fly.bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9); Fly.bg.P = 9e4
	Fly.bg.CFrame = camera().CFrame; Fly.bg.Parent = r
	h.PlatformStand = true
end
function Fly.set(v)
	S.fly.on = v
	if v then Fly.start() else Fly.stop() end
end
connect(RunService.RenderStepped, function()
	if not S.fly.on then return end
	local r, h, cam = getRoot(), getHum(), camera()
	if not (r and h and cam) then return end
	if not (Fly.bv and Fly.bv.Parent) then Fly.start() end
	if not Fly.bv then return end
	local move = h.MoveDirection
	local dir = Vector3.zero
	if move.Magnitude > 0 then
		local rel = cam.CFrame:VectorToObjectSpace(move)
		dir = cam.CFrame.LookVector * (-rel.Z) + cam.CFrame.RightVector * rel.X
		if dir.Magnitude > 0.05 then dir = dir.Unit * move.Magnitude end
	end
	if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
	if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q) then dir -= Vector3.yAxis end
	Fly.bv.Velocity = dir * S.fly.speed
	Fly.bg.CFrame = cam.CFrame
end)
connect(LP.CharacterAdded, function()
	if S.fly.on then task.wait(0.6); if S.fly.on then Fly.start() end end
end)
onUnload(function() Fly.stop() end)

-- Скорость / прыжок / гравитация
local origGravity = Workspace.Gravity
connect(RunService.Heartbeat, function()
	local h = getHum()
	if h then
		if S.speed.on then h.WalkSpeed = S.speed.value end
		if S.jump.on then h.UseJumpPower = true; h.JumpPower = S.jump.value end
	end
	if S.gravity.on then Workspace.Gravity = S.gravity.value end
end)
function Move.speedOff() local h = getHum(); if h then h.WalkSpeed = 16 end end
function Move.jumpOff() local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = 50 end end
function Move.gravityOff() Workspace.Gravity = origGravity end
connect(UIS.JumpRequest, function()
	if S.infJump then
		local h = getHum()
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)
onUnload(function() Move.speedOff(); Move.jumpOff(); Move.gravityOff() end)

-- Anti-AFK
connect(LP.Idled, function()
	if S.antiAfk then
		pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
	end
end)

-- Anti-Fling
connect(RunService.Stepped, function()
	if not S.antiFling then return end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			for _, part in ipairs(p.Character:GetChildren()) do
				if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
			end
		end
	end
	local r = getRoot()
	if r and not S.fly.on and not Hub.flinging and r.AssemblyLinearVelocity.Magnitude > 250 then
		r.AssemblyLinearVelocity = Vector3.zero; r.AssemblyAngularVelocity = Vector3.zero
	end
end)

-- Телепорты
local TP = {}
local function moveTo(cf)
	local r = getRoot()
	if r and cf then r.CFrame = cf; return true end
	return false
end
function TP.lobby()
	local lm = Workspace:FindFirstChild("RegularLobby") or Workspace:FindFirstChild("Lobby")
	local spawn
	if lm then
		local sp = lm:FindFirstChild("Spawns")
		spawn = (sp and sp:FindFirstChildWhichIsA("BasePart")) or lm:FindFirstChildWhichIsA("SpawnLocation", true)
	end
	spawn = spawn or Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawn then moveTo(spawn.CFrame + Vector3.new(0, 4, 0)) else notify("ТП", "Лобби не найдено", "warning") end
end
function TP.currentMap()
	for _, m in ipairs(Workspace:GetChildren()) do
		if m:IsA("Model") and not m.Name:find("Lobby", 1, true) and (m:FindFirstChild("CoinContainer") or m:FindFirstChild("Spawns")) then
			return m
		end
	end
end
function TP.map()
	local m = TP.currentMap()
	if not m then notify("ТП", "Карта не загружена", "warning"); return end
	local spawns = m:FindFirstChild("Spawns")
	local pts = {}
	if spawns then for _, p in ipairs(spawns:GetChildren()) do if p:IsA("BasePart") then table.insert(pts, p) end end end
	if #pts > 0 then moveTo(pts[math.random(#pts)].CFrame + Vector3.new(0, 4, 0)); return end
	moveTo(m:GetPivot() + Vector3.new(0, 6, 0))
end
function TP.player(p)
	if not p then return end
	local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if r then moveTo(r.CFrame * CFrame.new(0, 0, 5)) end
end
function TP.role(kind)
	local p = Roles.find(kind)
	if p then TP.player(p) else notify("ТП", "Игрок с такой ролью не найден", "warning") end
end

--========================================================================
--  Троллинг
--========================================================================
local Troll = {}
function Troll.player(name) return name and Players:FindFirstChild(name) end

local function flingInner(target, duration)
	local c, h, r = LP.Character, getHum(), getRoot()
	local tc = target.Character
	local th = tc and tc:FindFirstChildOfClass("Humanoid")
	local tr = th and (th.RootPart or tc:FindFirstChild("HumanoidRootPart"))
	if not (c and h and r and tc and th and tr) or h.Health <= 0 or th.Health <= 0 then return false end
	local home = r.CFrame
	local cam = camera()
	local oldSubject = cam and cam.CameraSubject
	pcall(function() Workspace.FallenPartsDestroyHeight = 0 / 0 end)
	if cam then cam.CameraSubject = th end
	local bv = Instance.new("BodyVelocity")
	bv.Name = "BaltikaFlingVel"; bv.Velocity = Vector3.zero; bv.MaxForce = Vector3.new(1e9, 1e9, 1e9); bv.Parent = r
	pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end)
	duration = duration or S.troll.flingTime
	local started, angle, i = os.clock(), 0, 0
	local offsets = {Vector3.new(0, 1.5, 0), Vector3.new(0, -1.5, 0), Vector3.new(2.25, 1.5, -2.25),
		Vector3.new(-2.25, -1.5, 2.25), Vector3.new(0, 1.5, 0), Vector3.new(0, -1.5, 0)}
	while Hub.alive and not Hub.cancelFling and os.clock() - started < duration do
		if not (tc.Parent and tr.Parent and target.Parent and th.Health > 0 and h.Health > 0 and r.Parent) then break end
		if th.Sit or tr.AssemblyLinearVelocity.Magnitude > 500 then break end
		angle += 100
		i = i % #offsets + 1
		local md = th.MoveDirection * math.min(tr.AssemblyLinearVelocity.Magnitude, 60) / 1.25
		r.CFrame = CFrame.new(tr.Position) * CFrame.new(offsets[i] + md) * CFrame.Angles(math.rad(angle), 0, 0)
		r.AssemblyLinearVelocity = Vector3.new(9e7, 9e7 * 10, 9e7)
		r.AssemblyAngularVelocity = Vector3.new(9e8, 9e8, 9e8)
		RunService.Heartbeat:Wait()
	end
	bv:Destroy()
	pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end)
	if cam then cam.CameraSubject = (oldSubject and oldSubject.Parent) and oldSubject or h end
	local t0 = os.clock()
	repeat
		if r.Parent then
			r.CFrame = home * CFrame.new(0, 0.5, 0)
			r.AssemblyLinearVelocity = Vector3.zero; r.AssemblyAngularVelocity = Vector3.zero
			pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		end
		RunService.Heartbeat:Wait()
	until not r.Parent or ((r.Position - home.Position).Magnitude < 25 and os.clock() - t0 > 0.4) or os.clock() - t0 > 1.5
	return true
end
function Troll.fling(target, duration)
	if Hub.flinging or not target or target == LP then return false end
	Hub.flinging = true
	Move.forceNoclip += 1
	local oldFall = Workspace.FallenPartsDestroyHeight
	local ok, res = pcall(flingInner, target, duration)
	pcall(function() Workspace.FallenPartsDestroyHeight = oldFall end)
	local r = getRoot()
	local bv = r and r:FindFirstChild("BaltikaFlingVel")
	if bv then bv:Destroy() end
	local cam, h = camera(), getHum()
	if cam and h and cam.CameraSubject ~= h then cam.CameraSubject = h end
	Move.forceNoclip -= 1
	Hub.flinging = false
	return ok and res
end
function Troll.cancel() Hub.cancelFling = true; task.delay(0.5, function() Hub.cancelFling = false end) end
function Troll.flingRole(kind)
	local p = Roles.find(kind)
	if not p then notify("Флинг", "Цель не найдена", "warning"); return end
	task.spawn(Troll.fling, p)
end
function Troll.flingAll()
	if Hub.flingAll then Hub.flingAll = false; Troll.cancel(); return end
	Hub.flingAll = true
	task.spawn(function()
		for _, p in ipairs(Players:GetPlayers()) do
			if not Hub.flingAll or not Hub.alive then break end
			if p ~= LP and alive(p.Character) then
				while Hub.flinging do task.wait(0.1) end
				Troll.fling(p)
				task.wait(0.15)
			end
		end
		Hub.flingAll = false
	end)
end

-- Touch fling (walk fling)
task.spawn(function()
	while Hub.alive do
		if S.troll.touchFling and not Hub.flinging then
			local r = getRoot()
			if r then
				RunService.Heartbeat:Wait()
				local vel = r.AssemblyLinearVelocity
				r.AssemblyLinearVelocity = vel * 1e4 + Vector3.new(0, 1e4, 0)
				RunService.RenderStepped:Wait()
				if r.Parent then r.AssemblyLinearVelocity = vel end
				RunService.Stepped:Wait()
				if r.Parent then r.AssemblyLinearVelocity = vel + Vector3.new(0, 0.1, 0) end
			else
				task.wait(0.2)
			end
		else
			task.wait(0.2)
		end
	end
end)

-- Орбита / прилипание / сидение на голове / спин
local orbitAngle = 0
connect(RunService.Heartbeat, function(dt)
	local r, h = getRoot(), getHum()
	if not (r and h) or Hub.flinging then return end
	local t = Troll.player(S.troll.target)
	local tr = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
	if tr and (S.troll.orbit or S.troll.stick or S.troll.headsit) then
		if S.troll.headsit then
			r.CFrame = tr.CFrame * CFrame.new(0, 2.4, 0)
			r.AssemblyLinearVelocity = Vector3.zero
		elseif S.troll.orbit then
			orbitAngle += dt * S.troll.orbitSpeed
			local o = Vector3.new(math.cos(orbitAngle), 0, math.sin(orbitAngle)) * S.troll.orbitRadius
			r.CFrame = CFrame.new(tr.Position + o, tr.Position)
			r.AssemblyLinearVelocity = Vector3.zero
		elseif S.troll.stick then
			r.CFrame = tr.CFrame * CFrame.new(0, 0, 2.2)
			r.AssemblyLinearVelocity = Vector3.zero
		end
	end
	if S.troll.spin then
		r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(S.troll.spinSpeed * 18) * dt, 0)
	end
end)

--========================================================================
--  Автофарм монет
--========================================================================
local Server -- forward (объявлен ниже, нужен для авто-хопа с фарм-сервера)
local Farm = {blacklist = {}, mapFull = nil, lastCollect = 0, count = 0, max = 40, t0 = nil, total = 0, lastHook = 0, farmServer = false}

-- позиции живых игроков (для обхода толп)
local function crowdPositions()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and alive(p.Character) then
			local hrp = p.Character:FindFirstChild("HumanoidRootPart")
			if hrp then table.insert(list, hrp.Position) end
		end
	end
	return list
end

-- вебхук-нофитер (BHUB NOFITER)
local function executorName()
	local ok, n = pcall(function()
		if identifyexecutor then return identifyexecutor() end
		if getexecutorname then return getexecutorname() end
		return nil
	end)
	return (ok and n) and tostring(n) or "Unknown"
end
function Farm.farmTime()
	local t = Farm.total
	if Farm.t0 then t += os.clock() - Farm.t0 end
	local h = math.floor(t / 3600)
	local m = math.floor(t % 3600 / 60)
	local s = math.floor(t % 60)
	return string.format("%d:%02d:%02d", h, m, s)
end
function Farm.sendStats()
	local url = tostring(S.farm.webhook or "")
	if url == "" then return false, "вебхук не задан" end
	local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
	if not req then return false, "экзекутор без http" end
	local msg = table.concat({
		"🔔BHUB NOFITER!🔔",
		"📜 PLAYER INFO:",
		"1." .. LP.Name,
		"2." .. executorName(),
		"",
		"📊 STATS:",
		"1. Collect: " .. tostring(S.farm.collected) .. " coin",
		"2. Time farm: " .. Farm.farmTime(),
	}, "\n")
	local ok, err = pcall(function()
		return req({Url = url, Method = "POST",
			Headers = {["Content-Type"] = "application/json"},
			Body = HttpService:JSONEncode({username = "⚡ BHUB NOFITER V1 ⚡", content = msg})})
	end)
	if ok then Farm.lastHook = os.clock() end
	return ok, err
end
local function coinContainer()
	for _, m in ipairs(Workspace:GetChildren()) do
		local cc = m:FindFirstChild("CoinContainer")
		if cc then return cc, m end
	end
end
task.spawn(function()
	local remotes = RS:WaitForChild("Remotes", 30)
	local gp = remotes and remotes:WaitForChild("Gameplay", 30)
	local ev = gp and gp:WaitForChild("CoinCollected", 30)
	if not ev then return end
	connect(ev.OnClientEvent, function(kind, count, maximum)
		Farm.lastCollect = os.clock()
		if tonumber(count) then Farm.count = count end
		if tonumber(maximum) then Farm.max = maximum end
		S.farm.collected += 1
		if tonumber(count) and tonumber(maximum) and count >= maximum then
			local _, map = coinContainer()
			Farm.mapFull = map
		end
	end)
end)
connect(LP.CharacterAdded, function() Farm.mapFull = nil end)

local function coinValid(c)
	if not (c.Parent and c:IsA("BasePart")) or Farm.blacklist[c] or not c.CanTouch then return false end
	local vis = c:FindFirstChild("CoinVisual")
	if vis and vis:IsA("BasePart") and vis.Transparency >= 0.99 then return false end
	return true
end
local function pickCoin(container, from)
	local murd = S.farm.avoid and Roles.find("Murderer")
	local mpos = murd and murd.Character and murd.Character:FindFirstChild("HumanoidRootPart")
	mpos = mpos and mpos.Position
	local iAmM = iAmMurderer()
	local crowd = (S.farm.avoidCrowd and not iAmM) and crowdPositions() or {}
	local best, bestKey -- ключ = {сколько людей рядом, насколько далеко от людей, дистанция до меня}
	local function isBetter(key, cur)
		if not cur then return true end
		if key[1] ~= cur[1] then return key[1] < cur[1] end        -- меньше людей у монеты
		if key[1] > 0 then                                        -- толпа есть везде: берём самую дальнюю от людей
			if math.abs(key[2] - cur[2]) > 0.5 then return key[2] > cur[2] end
		end
		return key[3] < cur[3]                                    -- иначе ближайшая к нам
	end
	for _, c in ipairs(container:GetChildren()) do
		if coinValid(c) then
			local d = (c.Position - from).Magnitude
			local safe = iAmM or not mpos or (c.Position - mpos).Magnitude > S.farm.avoidDist
			if safe then
				local cnt, near = 0, math.huge
				for _, pos in ipairs(crowd) do
					local cd = (c.Position - pos).Magnitude
					if cd < S.farm.crowdRadius then cnt += 1 end
					if cd < near then near = cd end
				end
				if near == math.huge then near = 1e5 end
				local key = {cnt, near, d}
				if isBetter(key, bestKey) then best, bestKey = c, key end
			end
		end
	end
	return best
end
local function flyTo(pos)
	local r = getRoot()
	if not r then return false end
	if S.farm.method == "Teleport" then
		r.CFrame = CFrame.new(pos); r.AssemblyLinearVelocity = Vector3.zero
		return true
	end
	-- safe-mode: насильно режем скорость, чтобы игра не посчитала за флай/спид
	local speed = S.farm.speed
	if S.farm.safe then speed = math.min(speed, S.farm.safeSpeed) end
	local t0 = os.clock()
	while Hub.alive and S.farm.on and r.Parent do
		local dt = RunService.Heartbeat:Wait()
		local diff = pos - r.Position
		local step = speed * dt
		if diff.Magnitude <= step then r.CFrame = CFrame.new(pos); r.AssemblyLinearVelocity = Vector3.zero; return true end
		r.CFrame = CFrame.new(r.Position + diff.Unit * step) * (r.CFrame - r.Position)
		r.AssemblyLinearVelocity = Vector3.zero
		if S.farm.safe then RunService.Heartbeat:Wait() end -- доп. кадр паузы между шагами
		if os.clock() - t0 > 20 then return false end
	end
	return false
end
-- V2-ритуал сбора: покрутиться на месте, потом на 16 st/s 3 шага вперёд и 3 назад
local function collectRitual(coin)
	local t0 = os.clock()
	while os.clock() - t0 < 0.5 and S.farm.on do
		local dt = RunService.Heartbeat:Wait()
		local rr = getRoot()
		if not rr then return end
		rr.CFrame = rr.CFrame * CFrame.Angles(0, math.rad(720 * dt), 0)
		rr.AssemblyLinearVelocity = Vector3.zero
	end
	local rr = getRoot()
	if not rr then return end
	local dir = rr.CFrame.LookVector * Vector3.new(1, 0, 1)
	dir = dir.Magnitude > 0 and dir.Unit or Vector3.new(1, 0, 0)
	local stepLen = 16 * 0.125 -- ~2 стада за шаг на скорости 16
	for _, sign in ipairs({1, 1, 1, -1, -1, -1}) do
		if not S.farm.on then break end
		local sw = os.clock()
		while os.clock() - sw < 0.125 and S.farm.on do
			local dt = RunService.Heartbeat:Wait()
			rr = getRoot()
			if not rr then return end
			rr.CFrame = rr.CFrame + dir * (sign * math.min(16 * dt, stepLen))
			rr.AssemblyLinearVelocity = Vector3.zero
		end
	end
	-- вернуться на монету
	rr = getRoot()
	if rr and coin and coin.Parent then rr.CFrame = CFrame.new(coin.Position); rr.AssemblyLinearVelocity = Vector3.zero end
end
local function farmStep()
	local f = S.farm
	if not f.on then
		f.status = "Выключен"
		if Farm.t0 then Farm.total += os.clock() - Farm.t0; Farm.t0 = nil end
		return
	end
	if not Farm.t0 then Farm.t0 = os.clock() end
	local c, h, r = LP.Character, getHum(), getRoot()
	if not (c and h and r) or h.Health <= 0 then f.status = "Ожидание персонажа"; return end
	local container, map = coinContainer()
	if not container then f.status = "Ожидание раунда"; return end
	local role, dead = Roles.mine()
	if not role or dead then f.status = "Ожидание раунда"; return end
	-- Мардер-мод: вырезаем шерифа и лишних, оставляем 2-3 живых (раунд не кончается)
	if role == "Murderer" and f.murderMode then
		local sheriff, others = {}, {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP and alive(p.Character) and p.Character:FindFirstChild("HumanoidRootPart") then
				local r2, d2 = Roles.get(p)
				if not d2 then
					if r2 == "Sheriff" or r2 == "Hero" then table.insert(sheriff, p) else table.insert(others, p) end
				end
			end
		end
		local spareN = math.clamp(math.floor(f.spare or 3), 1, 5)
		table.sort(others, function(a, b) return a.Name < b.Name end) -- стабильный список пощады
		local target
		if #sheriff > 0 then
			target = sheriff[1]
		elseif #others > spareN then
			target = others[1]
		end
		if not target then
			f.status = string.format("Мардер-мод: оставляю %d живых", spareN)
			return
		end
		f.status = "Мардер-мод: цель " .. target.Name
		local tc = target.Character
		local thrp = tc and tc:FindFirstChild("HumanoidRootPart")
		if thrp then
			Move.forceNoclip += 1
			pcall(function()
				r.CFrame = thrp.CFrame * CFrame.new(0, 0, 1.2)
				r.AssemblyLinearVelocity = Vector3.zero
				Knife.hit(tc)
			end)
			task.wait(0.25)
			Move.forceNoclip -= 1
		end
		return
	end
	if Farm.mapFull and Farm.mapFull == map then
		if f.full == "Reset" then
			f.status = "Мешок полон — ресет"
			h.Health = 0
			task.wait(3)
		else
			f.status = "Мешок полон"
		end
		return
	end
	local coin = pickCoin(container, r.Position)
	if not coin then f.status = "Монет нет"; return end
	f.status = "Фарм монет"
	Move.forceNoclip += 1
	pcall(function()
		local before = Farm.lastCollect
		local reached = flyTo(coin.Position)
		if reached and coin.Parent then
			if f.collectMode == "V2" then collectRitual(coin) end
			pcall(function()
				local rr = getRoot()
				if firetouchinterest and rr then firetouchinterest(rr, coin, 0); firetouchinterest(rr, coin, 1) end
			end)
			local t0 = os.clock()
			while coinValid(coin) and Farm.lastCollect == before and os.clock() - t0 < 1.2 and S.farm.on do task.wait(0.05) end
			if coinValid(coin) and Farm.lastCollect == before then Farm.blacklist[coin] = true end
		end
	end)
	Move.forceNoclip -= 1
end
spawnLoop(0.05, farmStep)
task.spawn(function()
	-- чистим blacklist при смене карты + детект фарм-сервера по кол-ву монет на карте
	local lastMap
	while Hub.alive do
		local cc, m = coinContainer()
		if m ~= lastMap then
			lastMap = m
			Farm.blacklist = {}
			Farm.farmServer = false
			if m and cc then
				task.wait(1.5) -- даём монетам заспавниться
				local n = cc.Parent and #cc:GetChildren() or 0
				if n > 0 and n <= (S.farm.farmSrvMax or 18) then
					Farm.farmServer = true
					if S.farm.hopFarmSrv and Server and Server.hop then
						S.farm.status = "Фарм-сервер — хоп"
						notify("Фарм", "Обнаружен фарм-сервер (" .. n .. " монет) — меняю сервер", "warning")
						task.wait(1)
						Server.hop()
					end
				end
			end
		end
		task.wait(1)
	end
end)

-- Авто-подбор пистолета
spawnLoop(0.4, function()
	if not S.farm.autoGun then return end
	if iAmMurderer() or hasTool(LP, "Gun") then return end
	local r = getRoot()
	local drop = Hub.findGunDrop and Hub.findGunDrop()
	if not (r and drop) then return end
	local home = r.CFrame
	r.CFrame = drop.CFrame
	pcall(function() if firetouchinterest then firetouchinterest(r, drop, 0); firetouchinterest(r, drop, 1) end end)
	task.wait(0.35)
	if r.Parent then r.CFrame = home end
end)

-- Вебхук-нофитер: периодическая отправка статов
spawnLoop(1, function()
	if not (S.farm.webhookOn and S.farm.on) then return end
	if tostring(S.farm.webhook) == "" then return end
	if os.clock() - Farm.lastHook >= math.max(15, tonumber(S.farm.webhookEvery) or 60) then
		Farm.sendStats()
	end
end)

--========================================================================
--  Эмоции
--========================================================================
local Emote = {}
Emote.mm2 = {"ninja", "dab", "floss", "headless", "zen", "zombie", "sit"}
Emote.roblox = {
	{"Dance 1", 507771019}, {"Dance 2", 507776043}, {"Dance 3", 507777268},
	{"Wave", 507770239}, {"Point", 507770453}, {"Cheer", 507770677}, {"Laugh", 507770818},
}
function Emote.play(name)
	local ok = pcall(function()
		local ev = RS.Remotes.Misc.PlayEmote
		if ev:IsA("BindableEvent") then ev:Fire(name) else ev:FireServer(name) end
	end)
	if not ok then notify("Эмоция", "Не удалось запустить эмоцию", "warning") end
end
function Emote.stop()
	local h = getHum()
	local animator = h and h:FindFirstChildOfClass("Animator")
	if animator then
		for _, t in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() t:Stop(0.1) end) end
	end
	if Emote.track then pcall(function() Emote.track:Stop() end); Emote.track = nil end
end
function Emote.playId(id)
	local h = getHum()
	local animator = h and h:FindFirstChildOfClass("Animator")
	if not animator then return end
	if Emote.track then pcall(function() Emote.track:Stop() end) end
	local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. tostring(id)
	local ok, track = pcall(function() return animator:LoadAnimation(a) end)
	if ok and track then
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = S.emote.loop
		track:Play(); track:AdjustSpeed(S.emote.speed)
		Emote.track = track
	end
end
function Emote.playCatalog(id)
	id = tonumber(id)
	if not id then notify("Эмоция", "Введи числовой ID", "warning"); return end
	local h = getHum()
	if not h then return end
	local ok, track = pcall(function() return h:PlayEmoteAndGetAnimTrackById(id) end)
	if ok and track then
		Emote.track = track; pcall(function() track:AdjustSpeed(S.emote.speed) end)
	else
		Emote.playId(id)
	end
end
spawnLoop(2.5, function()
	if S.emote.auto then Emote.play(S.emote.name) end
end)

--========================================================================
--  Визуалы мира
--========================================================================
local Vis = {orig = {}, xray = {}}
local function saveLighting()
	if Vis.saved then return end
	Vis.saved = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd,
		FogStart = Lighting.FogStart, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient}
end
local function effect(class, name)
	local e = Lighting:FindFirstChild(name)
	if not e then e = Instance.new(class); e.Name = name; e.Parent = Lighting end
	return e
end
function Vis.restore(keys)
	if not Vis.saved then return end
	for _, k in ipairs(keys) do pcall(function() Lighting[k] = Vis.saved[k] end) end
end
connect(RunService.RenderStepped, function()
	local v = S.vis
	saveLighting()
	if v.fullbright then Lighting.Brightness = 2.2; Lighting.Ambient = Color3.new(1, 1, 1); Lighting.OutdoorAmbient = Color3.new(1, 1, 1) end
	if v.ambient and not v.fullbright then Lighting.Ambient = v.ambColor; Lighting.OutdoorAmbient = v.ambColor end
	if v.time then Lighting.ClockTime = v.clock end
	if v.fog then Lighting.FogEnd = 1e6; Lighting.FogStart = 1e6 end
	if v.shadows then Lighting.GlobalShadows = false end
	if v.fov and camera() then camera().FieldOfView = v.fovValue end
	if v.zoom then LP.CameraMaxZoomDistance = 1000; LP.CameraMinZoomDistance = 0.5 end
	local cc = Lighting:FindFirstChild("BaltikaCC")
	local need = v.sat ~= 0 or v.con ~= 0 or v.bright ~= 0 or v.tint ~= Color3.new(1, 1, 1)
	if need then
		cc = cc or effect("ColorCorrectionEffect", "BaltikaCC")
		cc.Saturation = v.sat; cc.Contrast = v.con; cc.Brightness = v.bright; cc.TintColor = v.tint
	elseif cc then cc:Destroy() end
	local bl = Lighting:FindFirstChild("BaltikaBloom")
	if v.bloom then
		bl = bl or effect("BloomEffect", "BaltikaBloom"); bl.Intensity = 1.2; bl.Size = 28; bl.Threshold = 1.6
	elseif bl then bl:Destroy() end
	local sr = Lighting:FindFirstChild("BaltikaRays")
	if v.rays then
		sr = sr or effect("SunRaysEffect", "BaltikaRays"); sr.Intensity = 0.25; sr.Spread = 0.8
	elseif sr then sr:Destroy() end
end)
onUnload(function()
	Vis.restore({"Brightness", "ClockTime", "FogEnd", "FogStart", "GlobalShadows", "Ambient", "OutdoorAmbient"})
	for _, n in ipairs({"BaltikaCC", "BaltikaBloom", "BaltikaRays"}) do
		local e = Lighting:FindFirstChild(n); if e then e:Destroy() end
	end
end)

-- X-Ray
function Vis.xrayOff()
	for part, tr in pairs(Vis.xray) do
		if part.Parent then pcall(function() part.Transparency = tr end) end
	end
	Vis.xray = {}
end
spawnLoop(1.5, function()
	if not S.vis.xray then return end
	local map = TP.currentMap()
	if not map then return end
	for _, p in ipairs(map:GetDescendants()) do
		if p:IsA("BasePart") and not Vis.xray[p] and p.Transparency < 0.5 and p.Name ~= "Coin_Server"
			and not (p.Parent and p.Parent.Name == "CoinContainer") and not p:FindFirstAncestorOfClass("Tool") then
			Vis.xray[p] = p.Transparency
			p.Transparency = S.vis.xrayVal
		end
	end
end)
onUnload(function() Vis.xrayOff() end)

-- Chams на себя + след
do
	local hl
	spawnLoop(0.2, function()
		local c = LP.Character
		if S.vis.selfChams and c then
			if not (hl and hl.Parent) then
				hl = Instance.new("Highlight"); hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = espFolder()
			end
			hl.Adornee = c; hl.FillColor = S.vis.selfColor; hl.OutlineColor = Color3.new(1, 1, 1)
			hl.FillTransparency = 0.5; hl.Enabled = true
		elseif hl then hl.Enabled = false end
		local r = getRoot()
		local tr = r and r:FindFirstChild("BaltikaTrail")
		if S.vis.trail and r then
			if not tr then
				local a0 = Instance.new("Attachment"); a0.Name = "BaltikaA0"; a0.Position = Vector3.new(0, 1, 0); a0.Parent = r
				local a1 = Instance.new("Attachment"); a1.Name = "BaltikaA1"; a1.Position = Vector3.new(0, -1, 0); a1.Parent = r
				tr = Instance.new("Trail"); tr.Name = "BaltikaTrail"; tr.Attachment0 = a0; tr.Attachment1 = a1
				tr.Lifetime = 0.8; tr.LightEmission = 1; tr.Transparency = NumberSequence.new(0, 1); tr.Parent = r
			end
			tr.Color = ColorSequence.new(S.vis.trailColor)
		elseif tr then
			tr:Destroy()
			for _, n in ipairs({"BaltikaA0", "BaltikaA1"}) do local a = r:FindFirstChild(n); if a then a:Destroy() end end
		end
	end)
end

-- Сервер
Server = {}
function Server.rejoin()
	pcall(function()
		if #Players:GetPlayers() <= 1 then LP:Kick("\nПерезаход..."); task.wait(); TeleportService:Teleport(game.PlaceId, LP)
		else TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end
	end)
end
function Server.hop()
	task.spawn(function()
		local ok, body = pcall(function()
			local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100"
			return game:HttpGet(url)
		end)
		if not ok then notify("Сервер", "Не удалось получить список серверов", "error"); return end
		local data = HttpService:JSONDecode(body)
		local list = {}
		for _, s in ipairs(data.data or {}) do
			-- только живые нормальные сервера: людные (фарм-сервера обычно пустые), не текущий, не переполненный
			if s.id ~= game.JobId and s.playing and s.maxPlayers
				and s.playing >= 4 and s.playing < s.maxPlayers - 1 then
				table.insert(list, s.id)
			end
		end
		if #list == 0 then notify("Сервер", "Подходящих серверов нет", "warning"); return end
		-- список отсортирован по населённости: берём случайный из топ-15
		TeleportService:TeleportToPlaceInstance(game.PlaceId, list[math.random(math.min(#list, 15))], LP)
	end)
end
function Server.copyJob()
	pcall(function() setclipboard(game.JobId) end)
	notify("Сервер", "JobId скопирован", "success")
end

-- Авто-рез join при кике/вылете (нужны: авто-загрузка конфига + скрипт в auto-execute)
-- Три механизма сразу: ErrorMessageChanged (ловит 277 и любые дисконнекты),
-- страж промпта (любое окно с "Error" в названии), TeleportInitFailed (запасной телепорт).
local Rejoin = {last = 0}
function Rejoin.go()
	if not S.farm.autoRejoin then return end
	if os.clock() - Rejoin.last < 10 then return end -- анти-спам
	Rejoin.last = os.clock()
	notify("Рез join", "Вылет/кик — перезаходим...", "info")
	task.wait(1.5)
	Server.rejoin()
end
pcall(function()
	local GuiService = game:GetService("GuiService")
	connect(GuiService.ErrorMessageChanged, function(msg)
		if msg == nil or msg == "" then return end
		Rejoin.go()
	end)
end)
connect(TeleportService.TeleportInitFailed, function(player)
	if player == LP and S.farm.autoRejoin then
		task.wait(2)
		pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
	end
end)
spawnLoop(2, function()
	if not S.farm.autoRejoin then return end
	local ok, overlay = pcall(function()
		local rpg = game:GetService("CoreGui"):FindFirstChild("RobloxPromptGui")
		return rpg and rpg:FindFirstChild("promptOverlay")
	end)
	if not (ok and overlay) then return end
	for _, ch in ipairs(overlay:GetChildren()) do
		if ch.Name:find("Error", 1, true) and (ch.Visible ~= false) then
			Rejoin.go()
			break
		end
	end
end)

--========================================================================
--  Движение+ (порт механик Pulse: инвиз, камера-ноклип, анти-коин,
--  бомб-джамп, глитч, спин + улучшенный bhop)
--========================================================================
S.moveX = {
	invis = false, camNoclip = false, antiCoin = false,
	bombJump = false, bombKey = Enum.KeyCode.B,
	glitch = false, glitchMax = 120, glitchAccel = 60,
	spin = false, spinMode = "Горизонт", spinSpeed = 8,
	bhopPower = 5, bhopSound = false,
}

local MoveX = {}

do
	local active, pending, humanoidRef, rootRef = false, false, nil, nil
	local parts, heartbeatConn, lastReal, renderReal = {}, nil, nil, nil
	local nudgeUntil, nudgeConn = 0, nil

	local function nudge(dur)
		nudgeUntil = math.max(nudgeUntil, os.clock() + (dur or 0.5))
		if nudgeConn then return end
		nudgeConn = connect(RunService.Stepped, function()
			if os.clock() > nudgeUntil or not humanoidRef or not rootRef or not rootRef.Parent or humanoidRef.Health <= 0 then
				if nudgeConn then pcall(function() nudgeConn:Disconnect() end) end
				nudgeConn = nil
				return
			end
			if humanoidRef.MoveDirection.Magnitude > 0.01 then return end
			MoveX._nudgeFlip = not MoveX._nudgeFlip
			pcall(function()
				rootRef.CFrame = rootRef.CFrame * CFrame.new(0, MoveX._nudgeFlip and 0.03 or -0.03, 0)
					* CFrame.Angles(0, MoveX._nudgeFlip and 0.01 or -0.01, 0)
			end)
		end)
	end
	local function refreshParts()
		local c = LP.Character
		if not c then humanoidRef, rootRef, parts = nil, nil, {} return end
		humanoidRef = c:FindFirstChildOfClass("Humanoid")
		rootRef = c:FindFirstChild("HumanoidRootPart")
		parts = {}
		for _, part in ipairs(c:GetDescendants()) do
			if part:IsA("BasePart") and part.Transparency == 0 then
				table.insert(parts, part)
			end
		end
	end
	local function setTransparency(on)
		pcall(function()
			for _, part in ipairs(parts) do
				if part and part.Parent then part.LocalTransparencyModifier = on and 0.5 or 0 end
			end
		end)
	end
	function MoveX.invisStop()
		if not active then return end
		active, pending = false, false
		if heartbeatConn then pcall(function() heartbeatConn:Disconnect() end) heartbeatConn = nil end
		pcall(function() RunService:UnbindFromRenderStep("BHUB_InvisRestore") end)
		setTransparency(false)
		if rootRef and rootRef.Parent then
			pcall(function() rootRef.CFrame = lastReal or rootRef.CFrame end)
			pcall(function() rootRef.AssemblyLinearVelocity = Vector3.zero end)
			pcall(function() rootRef.AssemblyAngularVelocity = Vector3.zero end)
			nudge(0.5)
		end
	end
	function MoveX.invisStart()
		if active then return end
		refreshParts()
		if not humanoidRef or not rootRef then return end
		active, pending = true, false
		setTransparency(true)
		heartbeatConn = connect(RunService.Heartbeat, function()
			if not active then return end
			if not (humanoidRef and rootRef and rootRef.Parent and rootRef.Parent == LP.Character and humanoidRef.Health > 0) then return end
			pcall(function()
				local moving = humanoidRef.MoveDirection.Magnitude > 0.01
				local real = rootRef.CFrame
				local offset = -200000
				local grounded = Workspace:Raycast(rootRef.Position, Vector3.new(0, -5, 0), RaycastParams.new()) ~= nil
				if grounded and not moving then
					MoveX._groundFlip = not MoveX._groundFlip
					if MoveX._groundFlip then offset = -199999.5 end
				end
				renderReal, lastReal = real, real
				rootRef.CFrame = real * CFrame.new(0, offset, 0)
				pending = true
			end)
		end)
		pcall(function()
			RunService:BindToRenderStep("BHUB_InvisRestore", Enum.RenderPriority.Camera.Value - 1, function()
				if pending and rootRef and rootRef.Parent and renderReal then
					pcall(function() rootRef.CFrame = renderReal end)
					pending = false
				end
			end)
		end)
		nudge(0.5)
	end
	function MoveX.setInvis(on)
		S.moveX.invis = on
		if on then MoveX.invisStart() else MoveX.invisStop() end
	end
	connect(LP.CharacterAdded, function()
		local wasOn = S.moveX.invis
		active, pending = false, false
		if heartbeatConn then pcall(function() heartbeatConn:Disconnect() end) heartbeatConn = nil end
		pcall(function() RunService:UnbindFromRenderStep("BHUB_InvisRestore") end)
		task.spawn(function()
			local c = LP.Character
			if c then
				pcall(function() c:WaitForChild("HumanoidRootPart", 8) end)
				pcall(function() c:WaitForChild("Humanoid", 8) end)
			end
			task.wait(0.4)
			if wasOn and S.moveX.invis then MoveX.invisStart() end
		end)
	end)
	onUnload(function()
		pcall(function() RunService:UnbindFromRenderStep("BHUB_InvisRestore") end)
	end)
end

do
	local prevMode = nil
	function MoveX.setCamNoclip(on)
		S.moveX.camNoclip = on
		if on then
			prevMode = LP.DevCameraOcclusionMode
			LP.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
		else
			pcall(function() LP.DevCameraOcclusionMode = prevMode or Enum.DevCameraOcclusionMode.Zoom end)
		end
	end
	onUnload(function() if S.moveX.camNoclip then pcall(function() LP.DevCameraOcclusionMode = prevMode or Enum.DevCameraOcclusionMode.Zoom end) end end)
end

do
	local coins = setmetatable({}, {__mode = "k"})
	local enabled = false
	local function blockCoin(part)
		if not part:IsA("BasePart") then return end
		if coins[part] == nil then coins[part] = part.CanTouch end
		if part.CanTouch then pcall(function() part.CanTouch = false end) end
	end
	local function scan()
		for _, map in ipairs(Workspace:GetChildren()) do
			local container = map:FindFirstChild("CoinContainer")
			if container then
				for _, part in ipairs(container:GetChildren()) do pcall(blockCoin, part) end
			end
		end
	end
	function MoveX.setAntiCoin(on)
		S.moveX.antiCoin = on
		enabled = on
		if on then
			pcall(scan)
		else
			for part, orig in pairs(coins) do
				if part.Parent then pcall(function() part.CanTouch = orig end) end
				coins[part] = nil
			end
		end
	end
	connect(Workspace.DescendantAdded, function(part)
		if enabled and part.Parent and part.Parent.Name == "CoinContainer" then pcall(blockCoin, part) end
	end)
	onUnload(function() MoveX.setAntiCoin(false) end)
end

do
	local function findBomb()
		local c = LP.Character
		local bomb = c and c:FindFirstChild("FakeBomb")
		if bomb then return bomb end
		local bp = LP:FindFirstChild("Backpack")
		if not bp then return nil end
		local toys = bp:FindFirstChild("Toys")
		return (toys and toys:FindFirstChild("FakeBomb")) or bp:FindFirstChild("FakeBomb")
	end
	function MoveX.bombJump()
		local c, hum, root = LP.Character, getHum(), getRoot()
		if not (c and hum and root and hum.Health > 0) then return end
		local bomb = findBomb()
		if not bomb then notify("Бомб-джамп", "Нет FakeBomb в инвентаре", "warning") return end
		pcall(function() bomb.Parent = c end)
		task.wait(0.1)
		bomb = c:FindFirstChild("FakeBomb") or bomb
		local remote = bomb and bomb:FindFirstChild("Remote")
		if remote then
			pcall(function() remote:FireServer(CFrame.new(root.Position - Vector3.new(0, 2.5, 0)), 50) end)
		end
		task.wait(0.05)
		local power = hum.UseJumpPower == false
			and math.sqrt(2 * Workspace.Gravity * math.max(hum.JumpHeight, 1)) * 2.2
			or math.max(hum.JumpPower, 50) * 2.2
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(v.X, power, v.Z)
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
	end
	connect(UIS.InputBegan, function(input, gpe)
		if gpe or not S.moveX.bombJump then return end
		if input.KeyCode == S.moveX.bombKey then task.spawn(MoveX.bombJump) end
	end)
end

do
	local st = {speed = 0, airborne = false}
	local states = Enum.HumanoidStateType
	heartbeat(function(dt)
		if not S.moveX.glitch then
			st.speed, st.airborne = 0, false
			return
		end
		local c = LP.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local root = hum and hum.RootPart
		if not root or hum.Health <= 0 then st.speed, st.airborne = 0, false return end
		local status = hum:GetState()
		if status == states.Climbing or status == states.Swimming or status == states.Seated or status == states.Dead then
			st.speed, st.airborne = 0, false
			return
		end
		dt = math.min(dt or 1 / 60, 0.1)
		local inAir = status == states.Freefall or status == states.Jumping
		local dir = hum.MoveDirection
		local move = Vector3.new(dir.X, 0, dir.Z)
		local moving = move.Magnitude > 0.1
		local vel = root.AssemblyLinearVelocity
		local horiz = Vector3.new(vel.X, 0, vel.Z)
		if inAir then
			st.airborne = true
			if moving then
				st.speed = math.min((st.speed > 0 and st.speed or hum.WalkSpeed) + S.moveX.glitchAccel * dt, S.moveX.glitchMax)
				root.AssemblyLinearVelocity = Vector3.new(move.Unit.X * st.speed, vel.Y, move.Unit.Z * st.speed)
			end
		elseif st.airborne then
			st.airborne = false
			if moving and st.speed > hum.WalkSpeed then
				root.AssemblyLinearVelocity = Vector3.new(move.Unit.X * st.speed, vel.Y, move.Unit.Z * st.speed)
			end
			st.speed = 0
		else
			st.speed = 0
		end
	end)
end

do
	local spinning = false
	renderStep(function(dt)
		local root = getRoot()
		local hum = getHum()
		if not root or not hum or hum.Health <= 0 then return end
		if S.moveX.spin then
			local mode = S.moveX.spinMode
			local sp = S.moveX.spinSpeed * dt
			if mode == "Горизонт" then
				root.CFrame = root.CFrame * CFrame.Angles(0, sp, 0)
			elseif mode == "Кувырок" then
				root.CFrame = root.CFrame * CFrame.Angles(sp, 0, 0)
			elseif mode == "Бочка" then
				root.CFrame = root.CFrame * CFrame.Angles(0, 0, sp)
			end
		end
	end)
end

do
	local states = Enum.HumanoidStateType
	heartbeat(function()
		if not S.bhop or not UIS:IsKeyDown(Enum.KeyCode.Space) then return end
		local hum = getHum()
		local root = getRoot()
		if not hum or not root or hum.Health <= 0 then return end
		local status = hum:GetState()
		if status == states.Landed or status == states.Running then
			local power = hum.UseJumpPower == false
				and math.sqrt(2 * Workspace.Gravity * math.max(hum.JumpHeight, 1))
				or math.max(hum.JumpPower, 50)
			power = power * (0.6 + S.moveX.bhopPower / 10)
			local v = root.AssemblyLinearVelocity
			root.AssemblyLinearVelocity = Vector3.new(v.X, power, v.Z)
			pcall(function() hum:ChangeState(states.Jumping) end)
		end
	end)
end

function MoveX.setGlitch(on) S.moveX.glitch = on end
function MoveX.setBombJump(on) S.moveX.bombJump = on end
function MoveX.setSpin(mode)
	if mode == "Выкл" then S.moveX.spin = false
	else
		S.moveX.spin = true
		S.moveX.spinMode = mode == "Вертикальный" and "Кувырок" or mode == "Горизонтальный" and "Горизонт" or mode == "Вокруг оси" and "Бочка" or mode
	end
end
function MoveX.setGhost(on) MoveX.setInvis(on) end

Hub.MoveX = MoveX

--========================================================================
--  Anti-Aim (desync по механике Pulse) + Anti-Kill (предупреждение,
--  авто-уворот, контр-атака шерифа)
--========================================================================
S.antiaim = {
	on = false, mode = "Desync", dir = "Random", power = 10,
	smart = true, spoofVel = true, spoofMove = true,
}
S.antikill = {
	on = false, warn = true, dodge = true, counter = true,
	warnDist = 60, dodgeDist = 16, counterDist = 40, dodgePower = 1.5,
}

local AA = {
	active = false, angle = 0, flip = 1, jitterUntil = 0, jitterDir = nil,
	direction = nil, directionUntil = 0,
	savedVel = nil, spoofVel = nil, savedDir = nil, spoofDir = nil,
	invalid = {},
}
for _, n in ipairs({"Dead", "Seated", "Climbing", "Physics", "PlatformStanding", "Ragdoll", "FallingDown", "Swimming", "GettingUp"}) do
	AA.invalid[Enum.HumanoidStateType[n]] = true
end

local function aaSpoofVector(power)
	local function rnd() return math.random() * 2 - 1 end
	local dir = S.antiaim.dir
	if dir == "Underground" then return Vector3.new(rnd() * power * 0.15, -power, rnd() * power * 0.15) end
	if dir == "Sky" then return Vector3.new(rnd() * power * 0.15, power, rnd() * power * 0.15) end
	if dir == "Spin" then
		AA.angle = (AA.angle + 0.9 + math.random() * 0.6) % (2 * math.pi)
		return Vector3.new(math.cos(AA.angle) * power, rnd() * power * 0.35, math.sin(AA.angle) * power)
	end
	if dir == "Jitter" then
		local now = os.clock()
		if not AA.jitterDir or now >= AA.jitterUntil then
			local d = Vector3.new(rnd(), rnd() * 0.4, rnd())
			AA.jitterDir = d.Magnitude > 0.1 and d.Unit or Vector3.xAxis
			AA.jitterUntil = now + 0.25 + math.random() * 0.25
		end
		AA.flip = -AA.flip
		return AA.jitterDir * (power * 1.6 * AA.flip)
	end
	return Vector3.new((math.random() < 0.5 and -1 or 1) * power, rnd() * power, (math.random() < 0.5 and -1 or 1) * power)
end

function AA.restore()
	AA.active = false
	local root, hum = getRoot(), getHum()
	if AA.spoofVel and AA.savedVel and root and root.Parent then
		local cur = root.AssemblyLinearVelocity
		if (cur - AA.spoofVel).Magnitude < 0.05 then
			pcall(function() root.AssemblyLinearVelocity = AA.savedVel end)
		elseif (cur - AA.spoofVel).Magnitude < (cur - AA.savedVel).Magnitude then
			pcall(function()
				root.AssemblyLinearVelocity = Vector3.new(AA.savedVel.X, math.min(cur.Y, AA.savedVel.Y), AA.savedVel.Z)
			end)
		end
	end
	if AA.spoofDir and AA.savedDir and hum and hum.Parent then
		if (hum.MoveDirection - AA.spoofDir).Magnitude < 0.05 then
			pcall(function() hum:Move(AA.savedDir, false) end)
		end
	end
	AA.savedVel, AA.spoofVel, AA.savedDir, AA.spoofDir = nil, nil, nil, nil
end

function AA.step()
	if AA.active or not S.antiaim.on then return end
	if S.antiaim.mode ~= "Desync" then return end
	local c = LP.Character
	local root, hum = getRoot(), getHum()
	if not root or not hum or hum.Health <= 0 or hum.Sit or AA.invalid[hum:GetState()] then return end
	local _, myDead = Roles.get(LP)
	if myDead then return end
	if S.antiaim.smart and Hub.lastShot and os.clock() - Hub.lastShot < 0.45 then return end
	if S.antiaim.smart and S.farm.on then return end
	local power = 32767 * clamp(S.antiaim.power, 1, 10) / 10
	local spoof = aaSpoofVector(power)
	AA.active = true
	AA.savedVel = root.AssemblyLinearVelocity
	AA.spoofVel = Vector3.new(clamp(spoof.X, -32767, 32767), clamp(spoof.Y, -32767, 32767), clamp(spoof.Z, -32767, 32767))
	root.AssemblyLinearVelocity = AA.spoofVel
	if sethiddenproperty then pcall(sethiddenproperty, root, "NetworkIsSleeping", false) end
	if S.antiaim.spoofMove then
		local now = os.clock()
		if not AA.direction or now >= AA.directionUntil then
			local a = math.random() * 2 * math.pi
			AA.direction = Vector3.new(math.cos(a), 0, math.sin(a))
			AA.directionUntil = now + 0.15 + math.random() * 0.3
		end
		AA.savedDir, AA.spoofDir = hum.MoveDirection, AA.direction
		hum:Move(AA.spoofDir, false)
	end
end

connect(RunService.Heartbeat, function()
	pcall(AA.restore)
	if S.antiaim.on then
		task.defer(function()
			if not pcall(AA.step) then pcall(AA.restore) end
		end)
	end
end)
connect(RunService.PreSimulation, function() pcall(AA.restore) end)
onUnload(function() pcall(AA.restore) end)

local AntiKill = {lastWarn = 0, lastDodge = 0, lastCounter = 0, thrownWatch = {}}

local function murdererInfo()
	local m = Roles.find("Murderer")
	if not m or not m.Character then return nil end
	local root = m.Character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	return m, root
end

local function hasKnifeOut(plr)
	local c = plr.Character
	if not c then return false end
	local knife = c:FindFirstChild("Knife")
	if knife then return true end
	for _, t in ipairs(c:GetChildren()) do
		if t:IsA("Tool") and (t.Name:lower():find("knife") or t:GetAttribute("WeaponType") == "Knife") then return true end
	end
	return false
end

local function dodgeBurst()
	local root, hum = getRoot(), getHum()
	if not root or not hum then return end
	local look = root.CFrame.LookVector
	local side = Vector3.new(-look.Z, 0, look.X)
	if math.random() < 0.5 then side = -side end
	local v = root.AssemblyLinearVelocity
	local pw = S.antikill.dodgePower
	root.AssemblyLinearVelocity = Vector3.new(side.X * 45 * pw, math.max(v.Y, 30 + 20 * pw), side.Z * 45 * pw)
	pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
end

local function watchThrownKnives()
	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj.Name == "Knife" and obj:IsA("BasePart") and obj.AssemblyLinearVelocity.Magnitude > 20 then
			local root = getRoot()
			if root then
				local toMe = root.Position - obj.Position
				local dist = toMe.Magnitude
				if dist < 45 then
					local vel = obj.AssemblyLinearVelocity.Unit
					local dot = vel:Dot(toMe.Unit)
					if dot > 0.9 then
						if S.antikill.dodge and os.clock() - AntiKill.lastDodge > 0.8 then
							AntiKill.lastDodge = os.clock()
							dodgeBurst()
							if S.antikill.warn then notify("Anti-Kill", "Нож летит в тебя — уворот!", "warning") end
						end
					end
				end
			end
		end
	end
end

spawnLoop(0.12, function()
	if not S.antikill.on then return end
	if not alive() then return end
	local m, mroot = murdererInfo()
	if not m then return end
	local myRoot = getRoot()
	if not myRoot then return end
	local dist = (mroot.Position - myRoot.Position).Magnitude
	local now = os.clock()
	if dist < S.antikill.warnDist and S.antikill.warn and now - AntiKill.lastWarn > 4 then
		AntiKill.lastWarn = now
		notify("Anti-Kill", string.format("Мардер рядом: %s (%.0f стадов)", m.DisplayName, dist), "warning")
	end
	if S.antikill.dodge and dist < S.antikill.dodgeDist and hasKnifeOut(m) and now - AntiKill.lastDodge > 0.9 then
		AntiKill.lastDodge = now
		dodgeBurst()
	end
	if S.antikill.counter and dist < S.antikill.counterDist and now - AntiKill.lastCounter > 1.2 then
		local myRole = Roles.mine()
		if myRole == "Sheriff" or myRole == "Hero" then
			local gun = Hub.InstaKill and Hub.InstaKill.getGun()
			if gun and Hub.InstaKill then
				AntiKill.lastCounter = now
				local ok = Hub.InstaKill.shootAt(m)
				if ok and S.antikill.warn then notify("Anti-Kill", "Контр-атака по мардеру!", "success") end
			end
		end
	end
	pcall(watchThrownKnives)
end)

function AA.set(on)
	S.antiaim.on = on
	if not on then AA.restore() end
end
function AA.setDir(v) S.antiaim.dir = v end
function AA.setPower(v) S.antiaim.power = v end
function AntiKill.set(on) S.antikill.on = on end
function AntiKill.setWarn(v) S.antikill.warn = v end
function AntiKill.setDodge(v) S.antikill.dodge = v end
function AntiKill.setCounter(v) S.antikill.counter = v end
Hub.AA = AA
Hub.AntiKill = AntiKill

-- PShade-пресеты (расшифрованы, своя чистая реализация)
SHADER_PRESETS_V2 = {}
SHADER_ORDER = {}
SHADER_PRESETS_V2["После полудня"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.312, TintColor = Color3.fromRGB(242,243,243)},
	bloom = {Intensity = 0.31234, Size = 10, Threshold = 0.843},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 21.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.45, Density = 0.23, Color = Color3.fromRGB(255,255,255)},
	atmo = {Density = 0.364, Offset = 0.556, Color = Color3.fromRGB(175,221,255), Decay = Color3.fromRGB(13,105,172), Glare = 0.36, Haze = 0.72},
	light = {Ambient = Color3.fromRGB(33,33,33), ClockTime = 14, GeographicLatitude = -15.12, Brightness = 2.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(255,247,237), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.255, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(51,54,67), ExposureCompensation = 0.85},
}
table.insert(SHADER_ORDER, "После полудня")
SHADER_PRESETS_V2["Осень"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(255,165,0)},
	bloom = {Intensity = 0.5, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.55, Density = 0.23, Color = Color3.fromRGB(242,243,243)},
	atmo = {Density = 0.164, Offset = 0.356, Color = Color3.fromRGB(255,165,0), Decay = Color3.fromRGB(255,165,0), Glare = 0.36, Haze = 0.52},
	light = {Ambient = Color3.fromRGB(255,140,0), ClockTime = 8, GeographicLatitude = -15.12, Brightness = -2.61, ColorShift_Bottom = Color3.fromRGB(255,140,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.403, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(255,165,0), ExposureCompensation = 0.72},
}
table.insert(SHADER_ORDER, "Осень")
SHADER_PRESETS_V2["Чёрный"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(30,30,30)},
	bloom = {Intensity = 0.1, Size = 10, Threshold = 0.9},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.45, Density = 0.23, Color = Color3.fromRGB(0,0,0)},
	atmo = {Density = 0.264, Offset = 1.256, Color = Color3.fromRGB(2,2,2), Decay = Color3.fromRGB(0,0,0), Glare = 0.16, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(3,3,3), ClockTime = 5, GeographicLatitude = -45, Brightness = 0.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(255,255,255), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.255, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(0,0,0), ExposureCompensation = 0.5},
}
table.insert(SHADER_ORDER, "Чёрный")
SHADER_PRESETS_V2["Облачно"] = {
	cc = {Brightness = 0, Contrast = -0.07, Saturation = -0.1, TintColor = Color3.fromRGB(255,247,239)},
	bloom = {Intensity = 0.3, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 9.55, Density = 0.93, Color = Color3.fromRGB(161,165,162)},
	atmo = {Density = 0.164, Offset = 0.156, Color = Color3.fromRGB(161,165,162), Decay = Color3.fromRGB(242,243,243), Glare = 0.36, Haze = 0.72},
	light = {Ambient = Color3.fromRGB(109,110,108), ClockTime = 15, GeographicLatitude = 34, Brightness = -0.61, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(0,0,0), ExposureCompensation = 0.5},
}
table.insert(SHADER_ORDER, "Облачно")
SHADER_PRESETS_V2["Вечер"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(255,205,185)},
	bloom = {Intensity = 0.3234, Size = 10, Threshold = 0.813},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 21.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.55, Density = 0.43, Color = Color3.fromRGB(199,175,166)},
	atmo = {Density = 0.364, Offset = 5.556, Color = Color3.fromRGB(199,175,166), Decay = Color3.fromRGB(44,39,33), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(2,2,2), ClockTime = 16, GeographicLatitude = 45, Brightness = 2.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(255,247,237), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.215, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(0,0,0), ExposureCompensation = 0.65},
}
table.insert(SHADER_ORDER, "Вечер")
SHADER_PRESETS_V2["evening2"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(255,205,185)},
	bloom = {Intensity = 0.3234, Size = 10, Threshold = 0.813},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 21.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.55, Density = 0.43, Color = Color3.fromRGB(199,175,166)},
	atmo = {Density = 0.364, Offset = 5.556, Color = Color3.fromRGB(199,175,166), Decay = Color3.fromRGB(44,39,33), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(2,2,2), ClockTime = 16, GeographicLatitude = 45, Brightness = 2.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(255,247,237), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.215, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(0,0,0), ExposureCompensation = 0.65},
}
table.insert(SHADER_ORDER, "evening2")
SHADER_PRESETS_V2["Туман"] = {
	cc = {Brightness = 0.1, Contrast = 0.2, Saturation = 0.3, TintColor = Color3.fromRGB(255,247,239)},
	bloom = {Intensity = 0.3, Size = 10, Threshold = 0.8},
	blur = {Size = 3},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.75, Density = 0.83, Color = Color3.fromRGB(242,243,243)},
	atmo = {Density = 1.564, Offset = 0.556, Color = Color3.fromRGB(161,165,162), Decay = Color3.fromRGB(242,243,243), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(33,33,33), ClockTime = 9, GeographicLatitude = -45, Brightness = -1.61, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.403, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(51,54,67), ExposureCompensation = 0.72},
}
table.insert(SHADER_ORDER, "Туман")
SHADER_PRESETS_V2["Серый"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(199,193,183)},
	bloom = {Intensity = 0.3, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.95, Density = 0.63, Color = Color3.fromRGB(109,110,108)},
	atmo = {Density = 0.364, Offset = 0.556, Color = Color3.fromRGB(161,165,162), Decay = Color3.fromRGB(109,110,108), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(2,2,2), ClockTime = 7, GeographicLatitude = -45, Brightness = 2.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(0,0,0), ExposureCompensation = 0.5},
}
table.insert(SHADER_ORDER, "Серый")
SHADER_PRESETS_V2["Зелёный"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(132,182,141)},
	bloom = {Intensity = 0.3, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.95, Density = 0.63, Color = Color3.fromRGB(75,151,75)},
	atmo = {Density = 0.364, Offset = 0.556, Color = Color3.fromRGB(75,151,75), Decay = Color3.fromRGB(40,127,71), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(2,2,2), ClockTime = 8, GeographicLatitude = -16, Brightness = 4.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(255,255,255), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(75,151,75), ExposureCompensation = 0.5},
}
table.insert(SHADER_ORDER, "Зелёный")
SHADER_PRESETS_V2["Полдень"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(242,243,243)},
	bloom = {Intensity = 0.3, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.277, FocusDistance = 21.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.75, Density = 0.26, Color = Color3.fromRGB(255,255,255)},
	atmo = {Density = 0.364, Offset = 0.556, Color = Color3.fromRGB(175,221,255), Decay = Color3.fromRGB(13,105,172), Glare = 0.36, Haze = 0.72},
	light = {Ambient = Color3.fromRGB(2,2,2), ClockTime = 8, GeographicLatitude = -15.12, Brightness = 3.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(255,247,237), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.255, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(51,54,67), ExposureCompensation = 0.85},
}
table.insert(SHADER_ORDER, "Полдень")
SHADER_PRESETS_V2["Полночь"] = {
	cc = {Brightness = -0.1, Contrast = -0.05, Saturation = -0.3, TintColor = Color3.fromRGB(242,243,243)},
	bloom = {Intensity = 0.1, Size = 10, Threshold = 0.81},
	blur = {Size = 6},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.75, Density = 0.33, Color = Color3.fromRGB(255,255,255)},
	atmo = {Density = 0.264, Offset = 0.156, Color = Color3.fromRGB(175,221,255), Decay = Color3.fromRGB(13,105,172), Glare = 0.16, Haze = 0.72},
	light = {Ambient = Color3.fromRGB(33,33,33), ClockTime = 0, GeographicLatitude = 0, Brightness = 2.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(255,247,237), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.255, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(51,54,67), ExposureCompensation = 0.15},
}
table.insert(SHADER_ORDER, "Полночь")
SHADER_PRESETS_V2["Утро"] = {
	cc = {Brightness = -0.02, Contrast = 0.8, Saturation = -0.5, TintColor = Color3.fromRGB(100,150,200)},
	bloom = {Intensity = 0.2, Size = 5, Threshold = 0.8},
	blur = {Size = 2},
	dof = {FarIntensity = 0.5, FocusDistance = 15, InFocusRadius = 5, NearIntensity = 0.5},
	clouds = {Cover = 0.6, Density = 0.36, Color = Color3.fromRGB(255,255,255)},
	atmo = {Density = 0.2, Offset = 0.5, Color = Color3.fromRGB(70,120,170), Decay = Color3.fromRGB(10,50,100), Glare = 0.3, Haze = 1},
	light = {Ambient = Color3.fromRGB(10,10,10), ClockTime = 7.5, GeographicLatitude = 44, Brightness = 1.5, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(200,200,200), EnvironmentDiffuseScale = 0.1, EnvironmentSpecularScale = 0.1, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(10,10,10), ExposureCompensation = 0.3},
}
table.insert(SHADER_ORDER, "Утро")
SHADER_PRESETS_V2["Ночь"] = {
	cc = {Brightness = -0.06, Contrast = -0.02, Saturation = -0.2, TintColor = Color3.fromRGB(242,243,243)},
	bloom = {Intensity = 0.34, Size = 10, Threshold = 0.813},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.65, Density = 0.33, Color = Color3.fromRGB(255,255,255)},
	atmo = {Density = 0.264, Offset = 0.156, Color = Color3.fromRGB(175,221,255), Decay = Color3.fromRGB(13,105,172), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(33,33,33), ClockTime = 20, GeographicLatitude = -15, Brightness = 3.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(255,247,237), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.255, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(51,54,67), ExposureCompensation = 0.85},
}
table.insert(SHADER_ORDER, "Ночь")
SHADER_PRESETS_V2["Розовый"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(229,173,200)},
	bloom = {Intensity = 1, Size = 58, Threshold = 4},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.95, Density = 0.63, Color = Color3.fromRGB(238,196,182)},
	atmo = {Density = 0.364, Offset = 0.556, Color = Color3.fromRGB(232,186,182), Decay = Color3.fromRGB(238,196,182), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(238,196,182), ClockTime = 7, GeographicLatitude = -45, Brightness = 2.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(0,0,0), ExposureCompensation = 0.5},
}
table.insert(SHADER_ORDER, "Розовый")
SHADER_PRESETS_V2["Фиолетовый"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(165,165,203)},
	bloom = {Intensity = 0.3, Size = 46, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.65, Density = 0.63, Color = Color3.fromRGB(104,116,172)},
	atmo = {Density = 0.364, Offset = 0.556, Color = Color3.fromRGB(107,50,124), Decay = Color3.fromRGB(104,116,172), Glare = 0.36, Haze = 7.72},
	light = {Ambient = Color3.fromRGB(2,2,2), ClockTime = 10, GeographicLatitude = -45, Brightness = 2.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(0,0,0), ExposureCompensation = 0.5},
}
table.insert(SHADER_ORDER, "Фиолетовый")
SHADER_PRESETS_V2["Дождь"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(200,200,200)},
	bloom = {Intensity = 0.3, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.75, Density = 0.93, Color = Color3.fromRGB(161,165,162)},
	atmo = {Density = 0.564, Offset = 0.556, Color = Color3.fromRGB(161,165,162), Decay = Color3.fromRGB(161,165,162), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(109,110,108), ClockTime = 15, GeographicLatitude = -45, Brightness = 0.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(0,0,0), ExposureCompensation = 0.5},
}
table.insert(SHADER_ORDER, "Дождь")
SHADER_PRESETS_V2["Красный"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(238,196,182)},
	bloom = {Intensity = 0.3, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.95, Density = 0.43, Color = Color3.fromRGB(217,133,108)},
	atmo = {Density = 0.364, Offset = 0.556, Color = Color3.fromRGB(205,84,75), Decay = Color3.fromRGB(217,133,108), Glare = 0.36, Haze = 6.72},
	light = {Ambient = Color3.fromRGB(238,196,182), ClockTime = 7, GeographicLatitude = -45, Brightness = 2.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(255,255,255), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(205,84,75), ExposureCompensation = 0.5},
}
table.insert(SHADER_ORDER, "Красный")
SHADER_PRESETS_V2["Снег"] = {
	cc = {Brightness = -0.1, Contrast = 0.2, Saturation = -0.3, TintColor = Color3.fromRGB(200,200,255)},
	bloom = {Intensity = 0.3, Size = 10, Threshold = 0.8},
	blur = {Size = 3},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.55, Density = 0.93, Color = Color3.fromRGB(242,243,243)},
	atmo = {Density = 0.564, Offset = 0.556, Color = Color3.fromRGB(161,165,162), Decay = Color3.fromRGB(242,243,243), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(242,243,243), ClockTime = 10, GeographicLatitude = -45, Brightness = -0.1, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.403, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(0,0,0), ExposureCompensation = 0.2},
}
table.insert(SHADER_ORDER, "Снег")
SHADER_PRESETS_V2["Весна"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = 0.1, TintColor = Color3.fromRGB(255,247,239)},
	bloom = {Intensity = 0.5, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.65, Density = 0.53, Color = Color3.fromRGB(144,144,144)},
	atmo = {Density = 0.364, Offset = 0.156, Color = Color3.fromRGB(173,216,230), Decay = Color3.fromRGB(144,238,144), Glare = 0.36, Haze = 0.72},
	light = {Ambient = Color3.fromRGB(173,216,230), ClockTime = 9, GeographicLatitude = 0, Brightness = -1.61, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(144,238,144), ExposureCompensation = 0.72},
}
table.insert(SHADER_ORDER, "Весна")
SHADER_PRESETS_V2["Шторм"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(255,235,203)},
	bloom = {Intensity = 0.5, Size = 10, Threshold = 0.8},
	blur = {Size = 7},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 1.5, Density = 0.93, Color = Color3.fromRGB(200,200,200)},
	atmo = {Density = 0.564, Offset = 0.556, Color = Color3.fromRGB(161,165,162), Decay = Color3.fromRGB(161,165,162), Glare = 0.36, Haze = 0.72},
	light = {Ambient = Color3.fromRGB(109,110,108), ClockTime = 16, GeographicLatitude = 45, Brightness = -0.11, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.403, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(51,54,67), ExposureCompensation = 0.52},
}
table.insert(SHADER_ORDER, "Шторм")
SHADER_PRESETS_V2["Лето"] = {
	cc = {Brightness = 0.15, Contrast = 0.6, Saturation = 0.1, TintColor = Color3.fromRGB(255,250,205)},
	bloom = {Intensity = 0.4, Size = 12, Threshold = 0.7},
	blur = {Size = 4.5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.35, Density = 0.83, Color = Color3.fromRGB(242,243,243)},
	atmo = {Density = 0.464, Offset = 0.656, Color = Color3.fromRGB(255,223,186), Decay = Color3.fromRGB(255,200,160), Glare = 0.36, Haze = 0.72},
	light = {Ambient = Color3.fromRGB(255,223,186), ClockTime = 12, GeographicLatitude = 1, Brightness = 2.61, ColorShift_Bottom = Color3.fromRGB(255,223,186), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.403, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(255,223,186), ExposureCompensation = 0.72},
}
table.insert(SHADER_ORDER, "Лето")
SHADER_PRESETS_V2["Солнечно"] = {
	cc = {Brightness = 0.1, Contrast = 0.4, Saturation = -0.1, TintColor = Color3.fromRGB(255,247,239)},
	bloom = {Intensity = 0.5, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.55, Density = 0.23, Color = Color3.fromRGB(242,243,243)},
	atmo = {Density = 0.164, Offset = 0.156, Color = Color3.fromRGB(161,165,162), Decay = Color3.fromRGB(242,243,243), Glare = 0.36, Haze = 0.72},
	light = {Ambient = Color3.fromRGB(255,255,255), ClockTime = 12, GeographicLatitude = -1, Brightness = -5.61, ColorShift_Bottom = Color3.fromRGB(255,255,255), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.403, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(51,54,67), ExposureCompensation = 0.72},
}
table.insert(SHADER_ORDER, "Солнечно")
SHADER_PRESETS_V2["Белый"] = {
	cc = {Brightness = 0.1, Contrast = 0.5, Saturation = -0.3, TintColor = Color3.fromRGB(242,243,243)},
	bloom = {Intensity = 0.3, Size = 10, Threshold = 0.8},
	blur = {Size = 5},
	dof = {FarIntensity = 0.217, FocusDistance = 11.54, InFocusRadius = 16.77, NearIntensity = 0.277},
	clouds = {Cover = 0.95, Density = 0.63, Color = Color3.fromRGB(255,255,255)},
	atmo = {Density = 0.364, Offset = 0.556, Color = Color3.fromRGB(249,233,153), Decay = Color3.fromRGB(245,205,48), Glare = 0.36, Haze = 1.72},
	light = {Ambient = Color3.fromRGB(2,2,2), ClockTime = 10, GeographicLatitude = -45, Brightness = 2.25, ColorShift_Bottom = Color3.fromRGB(0,0,0), ColorShift_Top = Color3.fromRGB(0,0,0), EnvironmentDiffuseScale = 0.203, EnvironmentSpecularScale = 0.25, GlobalShadows = true, OutdoorAmbient = Color3.fromRGB(255,255,255), ExposureCompensation = 0.5},
}
table.insert(SHADER_ORDER, "Белый")
SKY_PRESETS = {}
SKY_ORDER = {}
SKY_PRESETS["Ясное"] = {bk = "rbxassetid://225469345", dn = "rbxassetid://225469349", ft = "rbxassetid://225469359", lt = "rbxassetid://225469364", rt = "rbxassetid://225469372", up = "rbxassetid://225469380"}
table.insert(SKY_ORDER, "Ясное")
SKY_PRESETS["Облачное"] = {bk = "rbxassetid://4495864450", dn = "rbxassetid://4495864887", ft = "rbxassetid://4495865458", lt = "rbxassetid://4495866035", rt = "rbxassetid://4495866584", up = "rbxassetid://4495867486"}
table.insert(SKY_ORDER, "Облачное")
SKY_PRESETS["Вечернее"] = {bk = "rbxassetid://271042516", dn = "rbxassetid://271077243", ft = "rbxassetid://271042556", lt = "rbxassetid://271042310", rt = "rbxassetid://271042467", up = "rbxassetid://271077958"}
table.insert(SKY_ORDER, "Вечернее")
SKY_PRESETS["Утреннее"] = {bk = "rbxassetid://7879352266", dn = "rbxassetid://7879347786", ft = "rbxassetid://7879358161", lt = "rbxassetid://7879393853", rt = "rbxassetid://7879350066", up = "rbxassetid://7879345023"}
table.insert(SKY_ORDER, "Утреннее")
SKY_PRESETS["Ночное"] = {bk = "rbxassetid://11832250366", dn = "rbxassetid://11832250656", ft = "rbxassetid://11832250915", lt = "rbxassetid://11832250090", rt = "rbxassetid://11832249798", up = "rbxassetid://11832257515"}
table.insert(SKY_ORDER, "Ночное")
SKY_PRESETS["Рассвет"] = {bk = "rbxassetid://4498828382", dn = "rbxassetid://4498828812", ft = "rbxassetid://4498829917", lt = "rbxassetid://4498830911", rt = "rbxassetid://4498830417", up = "rbxassetid://4498831746"}
table.insert(SKY_ORDER, "Рассвет")

--========================================================================
--  Шейдеры: V1 (авторские Baltika) + V2 (23 пресета, своя чистая
--  реализация движка — никакого внешнего кода и ссылок)
--========================================================================
S.shaders = {v1 = "Выкл", v2 = "Выкл", sky = "Выкл"}

local SHADER_PRESETS_V1 = {
	["Baltika Gold"] = {
		cc = {Brightness = 0.05, Contrast = 0.14, Saturation = 0.22, TintColor = Color3.fromRGB(255, 238, 210)},
		bloom = {Intensity = 0.85, Size = 26, Threshold = 0.9},
		atmo = {Density = 0.36, Offset = 0.2, Color = Color3.fromRGB(255, 224, 175), Decay = Color3.fromRGB(120, 90, 55), Glare = 0.35, Haze = 2.6},
		light = {ClockTime = 17.2, GeographicLatitude = 34, ExposureCompensation = 0.14, Ambient = Color3.fromRGB(96, 76, 52), OutdoorAmbient = Color3.fromRGB(128, 104, 74), EnvironmentDiffuseScale = 0.55, EnvironmentSpecularScale = 0.85},
		clouds = {Cover = 0.34, Density = 0.5, Color = Color3.fromRGB(255, 240, 218)},
	},
	["Неоновая ночь"] = {
		cc = {Brightness = -0.02, Contrast = 0.26, Saturation = 0.34, TintColor = Color3.fromRGB(188, 198, 255)},
		bloom = {Intensity = 1.35, Size = 40, Threshold = 0.78},
		atmo = {Density = 0.46, Offset = 0.3, Color = Color3.fromRGB(86, 104, 200), Decay = Color3.fromRGB(38, 38, 82), Glare = 0.45, Haze = 5.5},
		light = {ClockTime = 0, ExposureCompensation = -0.35, Ambient = Color3.fromRGB(22, 22, 44), OutdoorAmbient = Color3.fromRGB(52, 52, 96), EnvironmentDiffuseScale = 0.3, EnvironmentSpecularScale = 1},
		clouds = {Cover = 0.72, Density = 0.8, Color = Color3.fromRGB(22, 22, 44)},
	},
	["Кибер Фиолет"] = {
		cc = {Brightness = 0.02, Contrast = 0.3, Saturation = 0.2, TintColor = Color3.fromRGB(222, 182, 255)},
		bloom = {Intensity = 1.1, Size = 36, Threshold = 0.8},
		atmo = {Density = 0.5, Offset = 0.25, Color = Color3.fromRGB(150, 84, 205), Decay = Color3.fromRGB(60, 25, 95), Glare = 0.35, Haze = 4.2},
		light = {ClockTime = 21, ExposureCompensation = -0.18, Ambient = Color3.fromRGB(58, 30, 92), OutdoorAmbient = Color3.fromRGB(88, 52, 130), EnvironmentDiffuseScale = 0.4, EnvironmentSpecularScale = 0.9},
		clouds = {Cover = 0.55, Density = 0.7, Color = Color3.fromRGB(80, 45, 120)},
	},
	["Кровавый закат"] = {
		cc = {Brightness = 0, Contrast = 0.34, Saturation = 0.12, TintColor = Color3.fromRGB(255, 192, 172)},
		bloom = {Intensity = 0.75, Size = 26, Threshold = 0.86},
		atmo = {Density = 0.42, Offset = 0.2, Color = Color3.fromRGB(205, 92, 68), Decay = Color3.fromRGB(82, 22, 20), Glare = 0.6, Haze = 3.1},
		light = {ClockTime = 18.1, GeographicLatitude = 48, ExposureCompensation = -0.08, Ambient = Color3.fromRGB(72, 30, 26), OutdoorAmbient = Color3.fromRGB(112, 54, 42), EnvironmentDiffuseScale = 0.45, EnvironmentSpecularScale = 0.7},
		clouds = {Cover = 0.6, Density = 0.72, Color = Color3.fromRGB(120, 52, 40)},
	},
	["Лёд"] = {
		cc = {Brightness = 0.06, Contrast = 0.08, Saturation = -0.14, TintColor = Color3.fromRGB(214, 234, 255)},
		bloom = {Intensity = 0.9, Size = 30, Threshold = 0.9},
		atmo = {Density = 0.3, Offset = 0.15, Color = Color3.fromRGB(198, 224, 255), Decay = Color3.fromRGB(160, 180, 210), Glare = 0.15, Haze = 1.6},
		light = {ClockTime = 13, ExposureCompensation = 0.3, Ambient = Color3.fromRGB(150, 170, 200), OutdoorAmbient = Color3.fromRGB(170, 190, 215), EnvironmentDiffuseScale = 0.8, EnvironmentSpecularScale = 0.6},
		clouds = {Cover = 0.25, Density = 0.4, Color = Color3.fromRGB(240, 246, 255)},
	},
}
SHADER_V1_ORDER = {"Baltika Gold", "Неоновая ночь", "Кибер Фиолет", "Кровавый закат", "Лёд"}

local Shaders = {created = {}, savedLight = nil, savedSky = nil, active = nil}

local LIGHT_PROPS = {"Brightness", "ClockTime", "GeographicLatitude", "ColorShift_Bottom", "ColorShift_Top",
	"EnvironmentDiffuseScale", "EnvironmentSpecularScale", "GlobalShadows", "OutdoorAmbient", "Ambient",
	"ExposureCompensation", "FogStart", "FogEnd"}

local function fxInstance(class, name, parent)
	local e = Lighting:FindFirstChild(name)
	if not e then
		e = Instance.new(class)
		e.Name = name
		e.Parent = parent or Lighting
		table.insert(Shaders.created, e)
	end
	return e
end

local function saveLight()
	if Shaders.savedLight then return end
	Shaders.savedLight = {}
	for _, k in ipairs(LIGHT_PROPS) do pcall(function() Shaders.savedLight[k] = Lighting[k] end) end
end

local function applyGroup(p)
	local cc = fxInstance("ColorCorrectionEffect", "BHUBfxCC")
	cc.Enabled = true
	for k, v in pairs(p.cc or {}) do pcall(function() cc[k] = v end) end
	if p.bloom then
		local b = fxInstance("BloomEffect", "BHUBfxBloom")
		b.Enabled = true
		for k, v in pairs(p.bloom) do pcall(function() b[k] = v end) end
	end
	if p.blur then
		local bl = fxInstance("BlurEffect", "BHUBfxBlur")
		for k, v in pairs(p.blur) do pcall(function() bl[k] = v end) end
	end
	if p.dof then
		local d = fxInstance("DepthOfFieldEffect", "BHUBfxDOF")
		d.Enabled = true
		for k, v in pairs(p.dof) do pcall(function() d[k] = v end) end
	end
	if p.atmo then
		local a = fxInstance("Atmosphere", "BHUBfxAtmo")
		for k, v in pairs(p.atmo) do pcall(function() a[k] = v end) end
	end
	if p.clouds then
		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			local cl = terrain:FindFirstChild("BHUBfxClouds")
			if not cl then
				cl = Instance.new("Clouds")
				cl.Name = "BHUBfxClouds"
				cl.Parent = terrain
				table.insert(Shaders.created, cl)
			end
			for k, v in pairs(p.clouds) do pcall(function() cl[k] = v end) end
		end
	end
	if p.light then
		for k, v in pairs(p.light) do pcall(function() Lighting[k] = v end) end
	end
end

function Shaders.set(preset, source)
	saveLight()
	Shaders.active = preset and (source or "?") or nil
	if preset then applyGroup(preset) end
end

function Shaders.clear()
	for _, e in ipairs(Shaders.created) do pcall(function() e:Destroy() end) end
	Shaders.created = {}
	if Shaders.savedLight then
		for k, v in pairs(Shaders.savedLight) do pcall(function() Lighting[k] = v end) end
	end
	Shaders.active = nil
end

function Shaders.refresh()
	if S.shaders.v1 ~= "Выкл" then
		local p = SHADER_PRESETS_V1[S.shaders.v1]
		if p then Shaders.set(p, "v1") return end
	end
	if S.shaders.v2 ~= "Выкл" then
		local p = SHADER_PRESETS_V2[S.shaders.v2]
		if p then Shaders.set(p, "v2") return end
	end
	if Shaders.active then Shaders.clear() end
end

function Shaders.setSky(name)
	local sky = Lighting:FindFirstChild("BHUBSky")
	if sky then sky:Destroy() end
	if name == "Выкл" or not name then return end
	local ids = SKY_PRESETS[name]
	if not ids then return end
	local s = Instance.new("Sky")
	s.Name = "BHUBSky"
	s.SkyboxBk, s.SkyboxDn, s.SkyboxFt = ids.bk, ids.dn, ids.ft
	s.SkyboxLf, s.SkyboxRt, s.SkyboxUp = ids.lt, ids.rt, ids.up
	s.Parent = Lighting
	table.insert(Shaders.created, s)
end

spawnLoop(2.5, function()
	if Shaders.active then Shaders.refresh() end
end)
onUnload(function()
	Shaders.clear()
	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		local cl = terrain:FindFirstChild("BHUBfxClouds")
		if cl then pcall(function() cl:Destroy() end) end
	end
end)

Hub.Shaders = Shaders

--========================================================================
--  Кастомная погода (дождь/снег/метель/пепел/лепестки/конфетти/гроза)
--========================================================================
S.weather = {on = false, kind = "Дождь", rate = 60, wind = 10, size = 1, storm = false}

local WeatherFX = {part = nil, emitters = {}, conn = nil, flashUntil = 0, savedFlash = nil}

local WEATHER_KINDS = {
	["Дождь"] = {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 220, sizeMin = 0.06, sizeMax = 0.1,
		speed = 95, spread = 8, lifetime = 0.55, squash = 18, color = {Color3.fromRGB(160, 190, 230)},
		accel = Vector3.new(0, -60, 0), rotSpeed = 0, lightEmission = 0.2, boxY = 0.5},
	["Снег"] = {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 90, sizeMin = 0.12, sizeMax = 0.22,
		speed = 9, spread = 6, lifetime = 4, squash = 0, color = {Color3.fromRGB(245, 248, 255)},
		accel = Vector3.new(0, -3, 0), rotSpeed = 60, lightEmission = 0.1, sway = 3},
	["Метель"] = {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 240, sizeMin = 0.1, sizeMax = 0.2,
		speed = 55, spread = 30, lifetime = 1.6, squash = 4, color = {Color3.fromRGB(235, 242, 255)},
		accel = Vector3.new(-30, -8, 0), rotSpeed = 120, lightEmission = 0.15, sway = 8},
	["Пепел"] = {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 46, sizeMin = 0.1, sizeMax = 0.2,
		speed = -6, spread = 14, lifetime = 3.4, squash = 0, color = {Color3.fromRGB(255, 140, 50), Color3.fromRGB(255, 70, 20)},
		accel = Vector3.new(0, 4, 0), rotSpeed = 90, lightEmission = 0.85, sway = 2},
	["Лепестки"] = {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 40, sizeMin = 0.14, sizeMax = 0.24,
		speed = 7, spread = 10, lifetime = 4.5, squash = 0, color = {Color3.fromRGB(255, 170, 200), Color3.fromRGB(255, 120, 170)},
		accel = Vector3.new(0, -2, 0), rotSpeed = 150, lightEmission = 0.25, sway = 4},
	["Конфетти"] = {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 70, sizeMin = 0.1, sizeMax = 0.2,
		speed = 16, spread = 16, lifetime = 3, squash = 2, color = {Color3.fromRGB(255, 90, 90), Color3.fromRGB(90, 160, 255), Color3.fromRGB(120, 255, 130), Color3.fromRGB(255, 230, 90), Color3.fromRGB(210, 110, 255)},
		accel = Vector3.new(0, -6, 0), rotSpeed = 200, lightEmission = 0.3, sway = 3},
	["Звёздная пыль"] = {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 34, sizeMin = 0.08, sizeMax = 0.18,
		speed = 2, spread = 4, lifetime = 5, squash = 0, color = {Color3.fromRGB(255, 240, 180), Color3.fromRGB(190, 220, 255)},
		accel = Vector3.new(0, 1, 0), rotSpeed = 40, lightEmission = 0.9, sway = 2},
}

local function weatherClear()
	for _, e in ipairs(WeatherFX.emitters) do pcall(function() e:Destroy() end) end
	WeatherFX.emitters = {}
	if WeatherFX.part then pcall(function() WeatherFX.part:Destroy() end) WeatherFX.part = nil end
end

local function colorSeq(colors)
	if #colors == 1 then return ColorSequence.new(colors[1]) end
	local pts = {}
	for i, c in ipairs(colors) do
		table.insert(pts, ColorSequenceKeypoint.new((i - 1) / (#colors - 1), c))
	end
	return ColorSequence.new(pts)
end

local function weatherBuild()
	weatherClear()
	local cfg = WEATHER_KINDS[S.weather.kind]
	if not cfg then return end
	local cam = camera()
	if not cam then return end
	local part = Instance.new("Part")
	part.Name = "BHUB_Weather"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(90, 2, 90)
	part.CFrame = cam.CFrame * CFrame.new(0, 24, -20)
	part.Parent = Workspace
	WeatherFX.part = part
	local em = Instance.new("ParticleEmitter")
	em.Name = "FX"
	em.Texture = cfg.tex
	em.Rate = cfg.rate * (S.weather.rate / 60)
	em.Lifetime = NumberRange.new(cfg.lifetime * 0.8, cfg.lifetime * 1.2)
	em.Speed = NumberRange.new(cfg.speed * 0.85, cfg.speed * 1.15)
	em.SpreadAngle = Vector2.new(cfg.spread, cfg.spread)
	em.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, cfg.sizeMin * S.weather.size),
		NumberSequenceKeypoint.new(1, cfg.sizeMax * S.weather.size),
	})
	if cfg.squash and cfg.squash > 0 then
		em.Squash = NumberSequence.new({
			NumberSequenceKeypoint.new(0, cfg.squash),
			NumberSequenceKeypoint.new(1, cfg.squash * 0.8),
		})
	end
	em.Color = colorSeq(cfg.color)
	em.Acceleration = cfg.accel + Vector3.new(-S.weather.wind * 0.6, 0, 0)
	em.RotSpeed = NumberRange.new(-cfg.rotSpeed, cfg.rotSpeed)
	em.Rotation = NumberRange.new(0, 360)
	em.LightEmission = cfg.lightEmission or 0
	em.Shape = Enum.ParticleEmitterShape.Box
	em.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	em.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	em.EmissionDirection = cfg.speed >= 0 and Enum.NormalId.Bottom or Enum.NormalId.Top
	em.Enabled = true
	em.Parent = part
	table.insert(WeatherFX.emitters, em)
	if cfg.sway then
		local sw = Instance.new("ParticleEmitter")
		sw.Name = "Sway"
		sw.Texture = cfg.tex
		sw.Rate = cfg.rate * 0.35 * (S.weather.rate / 60)
		sw.Lifetime = NumberRange.new(cfg.lifetime, cfg.lifetime * 1.4)
		sw.Speed = NumberRange.new(math.abs(cfg.speed) * 0.4, math.abs(cfg.speed) * 0.7)
		sw.SpreadAngle = Vector2.new(180, 180)
		sw.Size = em.Size
		sw.Color = em.Color
		sw.Acceleration = Vector3.new(cfg.sway, cfg.accel.Y * 0.5, 0)
		sw.LightEmission = cfg.lightEmission or 0
		sw.EmissionDirection = em.EmissionDirection
		sw.RotSpeed = em.RotSpeed
		sw.Rotation = NumberRange.new(0, 360)
		sw.Shape = Enum.ParticleEmitterShape.Box
		sw.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		sw.Enabled = true
		sw.Parent = part
		table.insert(WeatherFX.emitters, sw)
	end
end

function WeatherFX.set(on)
	S.weather.on = on
	if on then
		weatherBuild()
	else
		weatherClear()
	end
end
function WeatherFX.rebuild()
	if S.weather.on then weatherBuild() end
end

heartbeat(function()
	if not S.weather.on or not WeatherFX.part then return end
	local cam = camera()
	if not cam then return end
	WeatherFX.part.CFrame = CFrame.new(cam.CFrame.Position) * CFrame.new(0, 24, 0)
	if S.weather.storm then
		if os.clock() > WeatherFX.flashUntil and math.random() < 0.004 then
			WeatherFX.flashUntil = os.clock() + math.random(3, 9)
			task.spawn(function()
				for i = 1, math.random(2, 4) do
					Lighting.ExposureCompensation = 1.6
					Lighting.Brightness = 6
					task.wait(0.06 + math.random() * 0.08)
					Lighting.ExposureCompensation = -0.4
					Lighting.Brightness = 1
					task.wait(0.05)
				end
				if Hub.Shaders and Hub.Shaders.active then Hub.Shaders.refresh()
				else
					pcall(function()
						Lighting.ExposureCompensation = 0
						Lighting.Brightness = 2
					end)
				end
			end)
		end
	end
end)
onUnload(function() weatherClear() end)
Hub.Weather = WeatherFX

--========================================================================
--  Ауры: частицы вокруг персонажа, всё настраивается
--========================================================================
S.aura = {
	on = false, mode = "Орбита",
	colorA = Color3.fromRGB(120, 220, 255), colorB = Color3.fromRGB(190, 90, 255),
	rate = 1, size = 1, speed = 1, radius = 2.4, glow = true,
}

local Aura = {made = {}, orbiters = {}, ring = nil, light = nil}

local AURA_MODES = {"Искры", "Огонь", "Дым", "Пламя души", "Орбита", "Вихрь", "Звёздная пыль", "Молния", "Лепестки", "Неоновое кольцо"}

local function auraClear()
	for _, inst in ipairs(Aura.made) do pcall(function() inst:Destroy() end) end
	Aura.made, Aura.orbiters = {}, {}
	Aura.ring, Aura.light = nil, nil
end

local function auraColorSeq()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, S.aura.colorA),
		ColorSequenceKeypoint.new(0.5, S.aura.colorB),
		ColorSequenceKeypoint.new(1, S.aura.colorA),
	})
end

local function track(inst, parent)
	inst.Parent = parent
	table.insert(Aura.made, inst)
	return inst
end

local function rootPart()
	local c = LP.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function addGlow(parent)
	if not S.aura.glow then return end
	local l = Instance.new("PointLight")
	l.Color = S.aura.colorA
	l.Brightness = 1.6
	l.Range = 12 * S.aura.size
	Aura.light = track(l, parent)
end

local function emitter(parent, props)
	local em = Instance.new("ParticleEmitter")
	em.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	em.Color = auraColorSeq()
	em.LightEmission = 0.75
	for k, v in pairs(props) do pcall(function() em[k] = v end) end
	return track(em, parent)
end

local function buildLegacy(cls, parent, props)
	local e = Instance.new(cls)
	for k, v in pairs(props) do pcall(function() e[k] = v end) end
	return track(e, parent)
end

local function buildAura()
	auraClear()
	local root = rootPart()
	if not root then return end
	local mode = S.aura.mode
	local rate, size = S.aura.rate, S.aura.size
	if mode == "Искры" then
		local s = buildLegacy("Sparkles", root, {SparkleColor = S.aura.colorA})
		local s2 = buildLegacy("Sparkles", root, {SparkleColor = S.aura.colorB})
		addGlow(root)
	elseif mode == "Огонь" then
		buildLegacy("Fire", root, {Color = S.aura.colorA, SecondaryColor = S.aura.colorB, Size = 4 * size, Heat = 8})
		addGlow(root)
	elseif mode == "Дым" then
		buildLegacy("Smoke", root, {Color = S.aura.colorA, Opacity = 0.35, RiseVelocity = 5 * S.aura.speed, Size = 2.5 * size})
	elseif mode == "Пламя души" then
		emitter(root, {
			Rate = 60 * rate, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(4, 7) ,
			SpreadAngle = Vector2.new(25, 25), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35 * size), NumberSequenceKeypoint.new(1, 0.05)}),
			Acceleration = Vector3.new(0, 6 * S.aura.speed, 0), Squash = NumberSequence.new(2),
			EmissionDirection = Enum.NormalId.Top,
		})
		addGlow(root)
	elseif mode == "Звёздная пыль" then
		emitter(root, {
			Rate = 26 * rate, Lifetime = NumberRange.new(1.6, 2.8), Speed = NumberRange.new(0.5, 1.5),
			SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.22 * size), NumberSequenceKeypoint.new(0.7, 0.16 * size), NumberSequenceKeypoint.new(1, 0)}),
			Acceleration = Vector3.new(0, 0.6, 0), RotSpeed = NumberRange.new(-60, 60), Rotation = NumberRange.new(0, 360),
		})
		addGlow(root)
	elseif mode == "Молния" then
		emitter(root, {
			Rate = 90 * rate, Lifetime = NumberRange.new(0.08, 0.22), Speed = NumberRange.new(8, 16),
			SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5 * size), NumberSequenceKeypoint.new(1, 0.05)}),
			Squash = NumberSequence.new(6), LightEmission = 1,
		})
		addGlow(root)
	elseif mode == "Лепестки" then
		emitter(root, {
			Rate = 20 * rate, Lifetime = NumberRange.new(2.4, 4), Speed = NumberRange.new(1.5, 3),
			SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.28 * size), NumberSequenceKeypoint.new(1, 0.18 * size)}),
			Acceleration = Vector3.new(0, -2.5, 0), RotSpeed = NumberRange.new(-180, 180), Rotation = NumberRange.new(0, 360),
			LightEmission = 0.35,
		})
	elseif mode == "Орбита" then
		local n = 3
		for i = 1, n do
			local orb = Instance.new("Part")
			orb.Shape = Enum.PartType.Ball
			orb.Material = Enum.Material.Neon
			orb.Size = Vector3.new(0.45, 0.45, 0.45) * size
			orb.Color = i % 2 == 1 and S.aura.colorA or S.aura.colorB
			orb.CanCollide = false
			orb.CanQuery = false
			orb.CanTouch = false
			orb.Anchored = true
			orb.CastShadow = false
			track(orb, Workspace)
			local a0 = Instance.new("Attachment", orb)
			local a1 = Instance.new("Attachment", orb)
			a0.Position = Vector3.new(0, 0.12, 0)
			a1.Position = Vector3.new(0, -0.12, 0)
			local tr = Instance.new("Trail")
			tr.Attachment0, tr.Attachment1 = a0, a1
			tr.Color = auraColorSeq()
			tr.Lifetime = 0.5
			tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
			tr.LightEmission = 0.8
			track(tr, orb)
			table.insert(Aura.orbiters, {part = orb, phase = (i - 1) * (math.pi * 2 / n)})
		end
		addGlow(root)
	elseif mode == "Вихрь" then
		for i = 1, 2 do
			local att = Instance.new("Attachment", root)
			track(att, root)
			emitter(att, {
				Rate = 40 * rate, Lifetime = NumberRange.new(0.7, 1.2), Speed = NumberRange.new(0.1, 0.4),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3 * size), NumberSequenceKeypoint.new(1, 0.02)}),
				Acceleration = Vector3.new(0, 7 * S.aura.speed, 0), LightEmission = 0.85,
			})
			table.insert(Aura.orbiters, {attachment = att, phase = (i - 1) * math.pi, isAtt = true})
		end
		addGlow(root)
	elseif mode == "Неоновое кольцо" then
		local ring = Instance.new("Part")
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Size = Vector3.new(0.08, S.aura.radius * 2.4, S.aura.radius * 2.4)
		ring.Color = S.aura.colorA
		ring.Transparency = 0.35
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.Anchored = true
		ring.CastShadow = false
		Aura.ring = track(ring, Workspace)
		addGlow(root)
	end
end

function Aura.rebuild()
	if S.aura.on then buildAura() end
end
function Aura.set(on)
	S.aura.on = on
	if on then buildAura() else auraClear() end
end

renderStep(function()
	if not S.aura.on then return end
	local root = rootPart()
	if not root or not alive() then return end
	local t = os.clock() * (1.4 * S.aura.speed)
	for _, orb in ipairs(Aura.orbiters) do
		if orb.isAtt then
			if orb.attachment and orb.attachment.Parent then
				local a = t + orb.phase
				orb.attachment.Position = Vector3.new(math.cos(a) * S.aura.radius, -2 + math.sin(t * 0.7) * 0.6, math.sin(a) * S.aura.radius)
				orb.attachment.Axis = Vector3.new(0, 1, 0)
			end
		else
			if orb.part and orb.part.Parent then
				local a = t + orb.phase
				local p = root.Position + Vector3.new(math.cos(a) * S.aura.radius, 0.4 + math.sin(t * 1.3 + orb.phase) * 0.7, math.sin(a) * S.aura.radius)
				orb.part.CFrame = CFrame.new(p)
			end
		end
	end
	if Aura.ring and Aura.ring.Parent then
		Aura.ring.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, t, math.rad(90))
	end
	if Aura.light and Aura.light.Parent then
		Aura.light.Color = (math.floor(t * 2) % 2 == 0) and S.aura.colorA or S.aura.colorB
	end
end)

connect(LP.CharacterAdded, function()
	task.wait(0.6)
	if S.aura.on then buildAura() end
end)
onUnload(auraClear)
Hub.Aura = Aura

--========================================================================
--  Эффекты убийств: партикл-взрывы на месте жертвы, шейк, звуки
--========================================================================
S.fx = {
	on = false, knifeFx = "Вихрь", gunFx = "Взрыв", onlyMine = true,
	shake = true, shakePower = 0.6, sound = true, soundId = "rbxassetid://12222242", volume = 70,
	colorA = Color3.fromRGB(255, 80, 80), colorB = Color3.fromRGB(255, 200, 60),
}

local FX = {prevDead = {}, shakeUntil = 0}

local function fxColorSeq()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, S.fx.colorA),
		ColorSequenceKeypoint.new(1, S.fx.colorB),
	})
end

local function fxEmitter(parent, props)
	local em = Instance.new("ParticleEmitter")
	em.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	em.Color = fxColorSeq()
	em.LightEmission = 0.9
	for k, v in pairs(props) do pcall(function() em[k] = v end) end
	em.Parent = parent
	return em
end

local FX_BUILDERS = {
	["Вихрь"] = function(anchor)
		fxEmitter(anchor, {
			Rate = 0, Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(6, 14),
			SpreadAngle = Vector2.new(20, 20), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0.02)}),
			Acceleration = Vector3.new(0, 14, 0), RotSpeed = NumberRange.new(-240, 240),
		}):Emit(70)
		fxEmitter(anchor, {
			Rate = 0, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(2, 5),
			SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)}),
			Squash = NumberSequence.new(3), RotSpeed = NumberRange.new(-300, 300),
		}):Emit(40)
	end,
	["Взрыв"] = function(anchor)
		fxEmitter(anchor, {
			Rate = 0, Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(18, 30),
			SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0.05)}),
		}):Emit(90)
		local ring = Instance.new("Part")
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.Color = S.fx.colorA
		ring.Transparency = 0.25
		ring.Size = Vector3.new(0.2, 1, 1)
		ring.CFrame = anchor.CFrame * CFrame.Angles(0, 0, math.rad(90))
		ring.Parent = Workspace
		task.spawn(function()
			for i = 1, 14 do
				ring.Size = Vector3.new(0.2, 1 + i * 1.8, 1 + i * 1.8)
				ring.Transparency = 0.25 + i * 0.05
				task.wait(0.024)
			end
			ring:Destroy()
		end)
	end,
	["Звезда"] = function(anchor)
		for i = 1, 5 do
			local ang = (i - 1) * (math.pi * 2 / 5)
			local dir = Vector3.new(math.cos(ang), 0.6, math.sin(ang)).Unit
			local em = fxEmitter(anchor, {
				Rate = 0, Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(16, 20),
				SpreadAngle = Vector2.new(4, 4), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0.03)}),
				Squash = NumberSequence.new(8),
			})
			em.EmissionDirection = Enum.NormalId.Top
			em.Parent = anchor
			em:Emit(16)
		end
	end,
	["Молния"] = function(anchor)
		fxEmitter(anchor, {
			Rate = 0, Lifetime = NumberRange.new(0.1, 0.3), Speed = NumberRange.new(10, 24),
			SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0.02)}),
			Squash = NumberSequence.new(10), LightEmission = 1,
		}):Emit(120)
		local l = Instance.new("PointLight")
		l.Color = S.fx.colorA
		l.Brightness = 6
		l.Range = 18
		l.Parent = anchor
		task.delay(0.25, function() pcall(function() l:Destroy() end) end)
	end,
	["Кровавый фонтан"] = function(anchor)
		local em = Instance.new("ParticleEmitter")
		em.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		em.Color = ColorSequence.new(Color3.fromRGB(200, 20, 30), Color3.fromRGB(120, 8, 16))
		em.LightEmission = 0.1
		em.Rate = 0
		em.Lifetime = NumberRange.new(0.5, 1)
		em.Speed = NumberRange.new(10, 20)
		em.SpreadAngle = Vector2.new(28, 28)
		em.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.1)})
		em.Acceleration = Vector3.new(0, -40, 0)
		em.EmissionDirection = Enum.NormalId.Top
		em.Parent = anchor
		em:Emit(110)
	end,
	["Лёд"] = function(anchor)
		local em = Instance.new("ParticleEmitter")
		em.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		em.Color = ColorSequence.new(Color3.fromRGB(150, 210, 255), Color3.fromRGB(230, 245, 255))
		em.LightEmission = 0.6
		em.Rate = 0
		em.Lifetime = NumberRange.new(0.7, 1.3)
		em.Speed = NumberRange.new(8, 18)
		em.SpreadAngle = Vector2.new(180, 180)
		em.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0.05)})
		em.Acceleration = Vector3.new(0, -12, 0)
		em.Squash = NumberSequence.new(4)
		em.RotSpeed = NumberRange.new(-200, 200)
		em.Parent = anchor
		em:Emit(80)
	end,
	["Конфетти"] = function(anchor)
		local em = Instance.new("ParticleEmitter")
		em.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		em.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(120, 255, 130)),
			ColorSequenceKeypoint.new(0.66, Color3.fromRGB(90, 160, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 230, 90)),
		})
		em.LightEmission = 0.3
		em.Rate = 0
		em.Lifetime = NumberRange.new(0.9, 1.6)
		em.Speed = NumberRange.new(10, 18)
		em.SpreadAngle = Vector2.new(180, 180)
		em.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0.12)})
		em.Acceleration = Vector3.new(0, -16, 0)
		em.RotSpeed = NumberRange.new(-260, 260)
		em.Parent = anchor
		em:Emit(100)
	end,
}

local function doShake()
	if not S.fx.shake then return end
	local cam = camera()
	if not cam then return end
	local t0 = os.clock()
	local conn
	conn = connect(RunService.RenderStepped, function()
		local dt = os.clock() - t0
		if dt > 0.35 then
			conn:Disconnect()
			return
		end
		local p = S.fx.shakePower * (1 - dt / 0.35)
		cam.CFrame = cam.CFrame * CFrame.new((math.random() - 0.5) * p, (math.random() - 0.5) * p, 0)
	end)
end

function FX.play(position, kind)
	if not S.fx.on then return end
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.CFrame = CFrame.new(position)
	anchor.Parent = Workspace
	local builder = FX_BUILDERS[kind] or FX_BUILDERS["Взрыв"]
	pcall(builder, anchor)
	if S.fx.sound and S.fx.soundId ~= "" then
		pcall(function()
			local snd = Instance.new("Sound")
			snd.SoundId = S.fx.soundId
			snd.Volume = (S.fx.volume or 70) / 100 * 3
			snd.RollOffMaxDistance = 80
			snd.Parent = anchor
			snd:Play()
		end)
	end
	doShake()
	task.delay(4, function() pcall(function() anchor:Destroy() end) end)
end

spawnLoop(0.3, function()
	if not S.fx.on then return end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local _, dead = Roles.get(p)
			local was = FX.prevDead[p.Name] or false
			FX.prevDead[p.Name] = dead == true
			if dead and not was then
				local mine = Hub.lastShot and os.clock() - Hub.lastShot < 2
				if (not S.fx.onlyMine) or mine then
					local c = p.Character
					local root = c and c:FindFirstChild("HumanoidRootPart")
					if root then
						local kind = (Hub.lastShotKind == "knife") and S.fx.knifeFx or S.fx.gunFx
						FX.play(root.Position, kind)
					end
				end
			end
		end
	end
end)
connect(Players.PlayerRemoving, function(p) FX.prevDead[p.Name] = nil end)
Hub.FX = FX

--========================================================================
--  Кастомные скины: пушки и ножи (модели по assetId, звуки, анимация спина)
--========================================================================
S.skins = {
	gunOn = false, gun = "Shotgun",
	knifeOn = false, knife = "Бабочка",
	volume = 80, inspectKey = "F", spin = true,
}

local Skins = {active = {}, cache = {}, spinAngle = 0}

local SKIN_GUNS = {
	["Shotgun"] = {id = 13638774970},
	["M911"] = {id = 6686510161},
	["Deagle"] = {id = 4716256451},
	["Golden Deagle"] = {id = 435840338},
}
local SKIN_KNIVES = {
	["Бабочка"] = {id = 448822144},
	["Керамбит"] = {id = 447221607},
	["M9 Bayonet"] = {id = 453924082},
}

local SND_SHOOT = {
	["Shotgun"] = "rbxassetid://186168978", ["M911"] = "rbxassetid://158081933",
	["Deagle"] = "rbxassetid://165308246", ["Golden Deagle"] = "rbxassetid://165308246",
}
local SND_RELOAD = {
	["Shotgun"] = "rbxassetid://127088598", ["M911"] = "rbxassetid://2697291",
	["Deagle"] = "rbxassetid://2697291", ["Golden Deagle"] = "rbxassetid://2697291",
}
local SND_DRAW = {
	["Бабочка"] = "rbxassetid://154965962", ["Керамбит"] = "rbxassetid://148638635",
	["M9 Bayonet"] = "rbxassetid://148638635",
}
local SND_SWING = "rbxassetid://608543391"
local SND_HIT = "rbxassetid://12574001"

local function loadObjects(id)
	if Skins.cache[id] then return Skins.cache[id] end
	local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
	if not (ok and typeof(res) == "table" and #res > 0) then
		ok, res = pcall(function() return {game:GetService("InsertService"):LoadAsset(id)} end)
		if not (ok and res) then return nil end
	end
	Skins.cache[id] = res
	return res
end

local function mainPartOf(obj)
	if obj:IsA("BasePart") then return obj end
	if obj:IsA("Model") then
		if obj.PrimaryPart then return obj.PrimaryPart end
		local h = obj:FindFirstChild("Handle")
		if h and h:IsA("BasePart") then return h end
		return obj:FindFirstChildWhichIsA("BasePart", true)
	end
	return obj:FindFirstChildWhichIsA("BasePart", true)
end

local function cloneAssetParts(objs)
	local model = objs[1]
	local main = mainPartOf(model)
	if not main then return nil end
	local clone = main:Clone()
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end
	end
	return clone
end

local function playLocal(id, volume)
	if not id or id == "" then return end
	pcall(function()
		local snd = Instance.new("Sound")
		snd.SoundId = id
		snd.Volume = (S.skins.volume / 100) * 2
		snd.Parent = camera() or Workspace
		snd:Play()
		game:GetService("Debris"):AddItem(snd, 4)
	end)
end

local function clearSkin(kind)
	local c = LP.Character
	if not c then return end
	for _, inst in ipairs(c:GetDescendants()) do
		if inst.Name == "BHUB_Skin_" .. kind then pcall(function() inst:Destroy() end) end
		if inst:IsA("BasePart") and inst:GetAttribute("BHUB_SkinHidden_" .. kind) then
			inst.Transparency = inst:GetAttribute("BHUB_SkinOrigT") or 0
			inst:SetAttribute("BHUB_SkinHidden_" .. kind, nil)
		end
	end
end

local function hideToolParts(tool, kind)
	for _, p in ipairs(tool:GetDescendants()) do
		if p:IsA("BasePart") then
			if p:GetAttribute("BHUB_SkinHidden_" .. kind) == nil then
				p:SetAttribute("BHUB_SkinOrigT", p.Transparency)
				p:SetAttribute("BHUB_SkinHidden_" .. kind, true)
				p.Transparency = 1
			end
		end
	end
end

local function applySkin(tool, kind)
	local entry = kind == "Gun" and SKIN_GUNS[S.skins.gun] or SKIN_KNIVES[S.skins.knife]
	if not entry then return end
	local objs = loadObjects(entry.id)
	if not objs then
		notify("Скины", "Ассет " .. entry.id .. " не загрузился", "info")
		return
	end
	local mesh = cloneAssetParts(objs)
	if not mesh then return end
	local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true)
	if not handle then return end
	hideToolParts(tool, kind)
	mesh.Name = "BHUB_Skin_" .. kind
	mesh.CanCollide = false
	mesh.CanQuery = false
	mesh.CanTouch = false
	mesh.Anchored = false
	mesh.Massless = true
	mesh.CFrame = handle.CFrame
	mesh.Parent = tool
	local w = Instance.new("WeldConstraint")
	w.Part0 = handle
	w.Part1 = mesh
	w.Parent = mesh
end

local function refreshSkins()
	local c = LP.Character
	if not c then return end
	clearSkin("Gun")
	clearSkin("Knife")
	for _, tool in ipairs(c:GetChildren()) do
		if tool:IsA("Tool") then
			if S.skins.gunOn and tool.Name == "Gun" then applySkin(tool, "Gun") end
			if S.skins.knifeOn and tool.Name == "Knife" then applySkin(tool, "Knife") end
		end
	end
end

function Skins.setGun(on)
	S.skins.gunOn = on
	if on then refreshSkins() else clearSkin("Gun") end
end
function Skins.setKnife(on)
	S.skins.knifeOn = on
	if on then refreshSkins() else clearSkin("Knife") end
end
function Skins.refresh() refreshSkins() end
function Skins.drawSound()
	if S.skins.knifeOn then playLocal(SND_DRAW[S.skins.knife]) end
end
function Skins.shootSound()
	if S.skins.gunOn then playLocal(SND_SHOOT[S.skins.gun]) end
end
function Skins.reloadSound()
	if S.skins.gunOn then playLocal(SND_RELOAD[S.skins.gun]) end
end
function Skins.swingSound()
	if S.skins.knifeOn then playLocal(SND_SWING) end
end
function Skins.hitSound()
	if S.skins.knifeOn then playLocal(SND_HIT) end
end

connect(LP.CharacterAdded, function()
	task.wait(0.5)
	refreshSkins()
end)
local function hookCharTools(char)
	connect(char.ChildAdded, function(inst)
		if inst:IsA("Tool") then
			task.wait(0.1)
			if inst.Name == "Gun" and S.skins.gunOn then applySkin(inst, "Gun") end
			if inst.Name == "Knife" and S.skins.knifeOn then
				applySkin(inst, "Knife")
				Skins.drawSound()
			end
		end
	end)
end
connect(LP.CharacterAdded, hookCharTools)
if LP.Character then hookCharTools(LP.Character) end

renderStep(function(dt)
	if not S.skins.spin then return end
	local c = LP.Character
	if not c then return end
	local skin = c:FindFirstChild("BHUB_Skin_Knife", true)
	local knife = c:FindFirstChild("Knife")
	if skin and knife and S.skins.knife == "Бабочка" then
		Skins.spinAngle = (Skins.spinAngle + dt * 10) % (math.pi * 2)
		local w = skin:FindFirstChildWhichIsA("WeldConstraint")
		if w and w.Part0 then
			skin.CFrame = w.Part0.CFrame * CFrame.Angles(0, Skins.spinAngle, 0)
		end
	end
end)

onUnload(function()
	clearSkin("Gun")
	clearSkin("Knife")
end)
Hub.Skins = Skins

--========================================================================
--  Риггинг голосования карт (MapVote): выбор приоритетной карты
--========================================================================
S.mapvote = {on = false, priority = {"MilBase", "Hotel", "Bank"}, fallback = "first"}

local MapVote = {lastLobby = nil, done = false}

local function votePads()
	local lobby = Workspace:FindFirstChild("Lobby")
	if not lobby then return nil end
	local pads = lobby:FindFirstChild("VotePads")
	if pads and lobby:FindFirstChild("VotePad1") then return lobby, pads end
	for _, model in ipairs(lobby:GetChildren()) do
		if model:IsA("Model") or model:IsA("Folder") then
			local folder = model:FindFirstChild("VotePads")
			if model:FindFirstChild("VotePad1") then return model, folder end
			if folder and folder:FindFirstChild("VotePad1") then return folder, folder end
		end
	end
	return nil
end

local function readPad(index)
	local parent, detectors = votePads()
	if not parent then return nil end
	local pad = parent:FindFirstChild("VotePad" .. index)
	local detector = detectors and detectors:FindFirstChild("Detector" .. index)
	if not detector and pad then detector = pad:FindFirstChild("Pad") end
	if not pad or not detector then return nil end
	local result = {index = index, detector = detector, name = "", votes = 0, icon = "", mode = ""}
	pcall(function()
		local container = pad.VoteInfoGui.Container
		result.name = container.MapName.Text
		result.votes = tonumber(container.Votes.Text:match("%d+")) or 0
	end)
	pcall(function()
		result.icon = pad.MapInfoGui.MapIcon.Image
		result.mode = pad.MapInfoGui.GameMode.Text
	end)
	result.active = result.icon ~= ""
	return result
end

local MAP_ALIASES = {
	milbase = {"milbase", "militarybase", "base"}, hotel = {"hotel"}, bank = {"bank", "bank2"},
	house = {"house", "house2"}, office = {"office", "office2", "office3"}, factory = {"factory"},
	mansion = {"mansion", "mansion2"}, workplace = {"workplace"}, barn = {"barn", "bio"},
	research = {"researchfacility", "research"}, hospital = {"hospital", "hospital2", "hospital3"},
	ski = {"skilodge", "ski", "lodge"}, beach = {"beachhouse", "beach"},
}

local function keyMatch(mapName, icon)
	local n = (mapName or ""):lower():gsub("%s+", "")
	for key, aliases in pairs(MAP_ALIASES) do
		for _, a in ipairs(aliases) do
			if n:find(a, 1, true) then return key end
		end
	end
	return n
end

local function choosePad(pads)
	local ranks = {}
	for i, key in ipairs(S.mapvote.priority) do ranks[key:lower()] = i end
	local chosen, bestRank
	for index = 1, 3 do
		local pad = pads[index]
		if pad and pad.active then
			local key = keyMatch(pad.name, pad.icon)
			local r = ranks[key]
			if r and (not bestRank or r < bestRank) then chosen, bestRank = index, r end
		end
	end
	if chosen then return chosen end
	if S.mapvote.fallback == "first" then
		for index = 1, 3 do if pads[index] and pads[index].active then return index end end
	elseif S.mapvote.fallback == "leading" then
		local bestVotes, best
		for index = 1, 3 do
			local pad = pads[index]
			if pad and pad.active and (not bestVotes or pad.votes > bestVotes) then bestVotes, best = pad.votes, index end
		end
		return best
	end
	return nil
end

local function rigVote()
	if not S.mapvote.on or MapVote.done then return end
	local pads = {}
	for i = 1, 3 do pads[i] = readPad(i) end
	local chosen = choosePad(pads)
	if not chosen then return end
	local pad = pads[chosen]
	if not pad then return end
	local c = LP.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	local origCF = root.CFrame
	local target = CFrame.new(pad.detector.Position - Vector3.new(0, 1.2, 0))
	root.CFrame = target
	task.wait(0.15)
	root.CFrame = origCF
	pcall(function() hum.Health = 0 end)
	MapVote.done = true
	notify("MapVote", "Выбрано: " .. (pad.name ~= "" and pad.name or ("Пад " .. chosen)), "info")
end

connect(Workspace.ChildAdded, function(inst)
	if inst.Name == "Lobby" then
		MapVote.done = false
		MapVote.lastLobby = inst
		task.delay(2, function()
			if S.mapvote.on then rigVote() end
		end)
	end
end)
spawnLoop(1.2, function()
	if S.mapvote.on and not MapVote.done and Workspace:FindFirstChild("Lobby") then
		rigVote()
	end
end)
Hub.MapVote = {rig = rigVote, readPad = readPad}

--========================================================================
--  InstaKill (шериф): велосити-спуф Shoot:FireServer без телепорта
--========================================================================
S.instakill = {on = false, keybind = "Q", autoSheriff = true, counter = true, warnRadius = 40}

local InstaKill = {lastFire = 0, warned = false}

local function shootRemote()
	local gun = LP.Backpack:FindFirstChild("Gun") or (LP.Character and LP.Character:FindFirstChild("Gun"))
	if not gun then return nil end
	local shoot = gun:FindFirstChild("Shoot") or gun:FindFirstChildWhichIsA("RemoteEvent", true)
	return shoot
end

local function spoofVelocity(mag)
	local clamped = clamp(mag, 80, 9000) * 0.1
	return Vector3.new(clamped, clamped, clamped)
end

function InstaKill.shootAt(targetPart)
	if not targetPart then return false end
	local shoot = shootRemote()
	if not shoot then return false end
	local now = os.clock()
	if now - InstaKill.lastFire < 0.28 then return false end
	InstaKill.lastFire = now
	local cam = camera()
	local myCF = cam and cam.CFrame or CFrame.new()
	local targetPos = targetPart.Position
	local dir = (targetPos - myCF.Position).Unit
	local vel = spoofVelocity(700)
	local ok = pcall(function()
		shoot:FireServer(CFrame.new(myCF.Position, targetPos), vel, dir)
	end)
	if not ok then
		pcall(function()
			shoot:FireServer(CFrame.new(myCF.Position, targetPos), vel)
		end)
	end
	Hub.lastShot = now
	Hub.lastShotKind = "gun"
	return ok
end

function InstaKill.getGun()
	return LP.Backpack:FindFirstChild("Gun") or (LP.Character and LP.Character:FindFirstChild("Gun"))
end

function InstaKill.shootMurderer()
	local m = Roles.find("Murderer")
	if not m then return false end
	local c = m.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	return InstaKill.shootAt(root)
end

function InstaKill.nearestMurderer()
	local m = Roles.find("Murderer")
	if not m then return nil, math.huge end
	local c = m.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not root or not myRoot then return nil, math.huge end
	return m, (root.Position - myRoot.Position).Magnitude
end

heartbeat(function()
	if not S.instakill.on then return end
	local m, dist = InstaKill.nearestMurderer()
	if m and dist < S.instakill.warnRadius and not InstaKill.warned then
		InstaKill.warned = true
		notify("⚠ InstaKill", m.Name .. " в " .. math.floor(dist) .. " студах!", "warning")
	elseif (not m or dist > S.instakill.warnRadius) and InstaKill.warned then
		InstaKill.warned = false
	end
end)

connect(UIS.InputBegan, function(input, gpe)
	if gpe or not S.instakill.on then return end
	local key = S.instakill.keybind
	if type(key) == "string" then
		local ok, kc = pcall(function() return Enum.KeyCode[key] end)
		if ok and kc and input.KeyCode == kc then
			task.spawn(InstaKill.shootMurderer)
		end
	end
end)

Hub.InstaKill = InstaKill

--========================================================================
--  Сборка меню: табы, секции, контролы. Привязка к S.* и Hub.*
--========================================================================
local Win = UI.new({
	Title = "BALTIKA HUB",
	SubTitle = "MM2 REWORK",
	Version = "v3.0",
	Key = Enum.KeyCode.RightShift,
})
Hub.Win = Win

local function flagToggle(sec, name, path, onChange)
	local node = S
	for key in path:gmatch("[^%.]+") do node = node and node[key] end
	return sec:Toggle({Name = name, Flag = path, Default = node == true, Callback = function(v)
		local t, last = S, nil
		local keys = {}
		for k in path:gmatch("[^%.]+") do table.insert(keys, k) end
		for i = 1, #keys - 1 do t = t[keys[i]] end
		t[keys[#keys]] = v
		if onChange then onChange(v) end
	end})
end

local function flagSlider(sec, name, path, min, max, suffix, dec)
	local node = S
	for key in path:gmatch("[^%.]+") do node = node and node[key] end
	return sec:Slider({Name = name, Flag = path, Min = min, Max = max, Default = node, Suffix = suffix, Callback = function(v)
		local t = S
		local keys = {}
		for k in path:gmatch("[^%.]+") do table.insert(keys, k) end
		for i = 1, #keys - 1 do t = t[keys[i]] end
		t[keys[#keys]] = v
	end})
end

local function flagColor(sec, name, path)
	local node = S
	for key in path:gmatch("[^%.]+") do node = node and node[key] end
	return sec:Color({Name = name, Flag = path, Default = node, Callback = function(v)
		local t = S
		local keys = {}
		for k in path:gmatch("[^%.]+") do table.insert(keys, k) end
		for i = 1, #keys - 1 do t = t[keys[i]] end
		t[keys[#keys]] = v
	end})
end

--============================================================ ГЛАВНАЯ
local tabMain = Win:Tab{Name = "Главная", Icon = "house"}
local secInfo = tabMain:Section{Title = "Инфо", Icon = "info"}
secInfo:Paragraph{Text = "BaltikaHub v3 REWORK — MM2. Полностью переписано: новый UI, конфиги, шейдеры, ауры, скины, погода, анти-аим, инста-килл, риггинг карт."}
secInfo:Label("Бинд меню: RightShift")
secInfo:Divider()
secInfo:Button{Name = "Выгрузить чит", Callback = function() Hub.unload() end}

--============================================================ ESP
local tabEsp = Win:Tab{Name = "ESP", Icon = "eye"}
local secEsp = tabEsp:Section{Title = "ESP", Icon = "eye"}
secEsp:Toggle{Name = "Включить ESP", Flag = "esp.on", Default = S.esp.on, Callback = function(v) S.esp.on = v end, Sub = {
	{Type = "Toggle", Name = "Chams", Flag = "esp.chams", Default = S.esp.chams, Callback = function(v) S.esp.chams = v end},
	{Type = "Toggle", Name = "Имена", Flag = "esp.names", Default = S.esp.names, Callback = function(v) S.esp.names = v end},
	{Type = "Toggle", Name = "Дистанция", Flag = "esp.dist", Default = S.esp.dist, Callback = function(v) S.esp.dist = v end},
	{Type = "Toggle", Name = "ХП", Flag = "esp.health", Default = S.esp.health, Callback = function(v) S.esp.health = v end},
	{Type = "Toggle", Name = "Трейсеры", Flag = "esp.tracers", Default = S.esp.tracers, Callback = function(v) S.esp.tracers = v end},
	{Type = "Slider", Name = "Дальность", Flag = "esp.maxDist", Min = 50, Max = 5000, Default = S.esp.maxDist, Suffix = " st", Callback = function(v) S.esp.maxDist = v end},
}}
secEsp:Toggle{Name = "ESP пушки", Flag = "esp.gun", Default = S.esp.gun, Callback = function(v) S.esp.gun = v end}
local secEspCol = tabEsp:Section{Title = "Цвета ESP", Icon = "palette"}
secEspCol:Color{Name = "Мёрдерер", Flag = "esp.colors.Murderer", Default = S.esp.colors.Murderer, Callback = function(v) S.esp.colors.Murderer = v end}
secEspCol:Color{Name = "Шериф", Flag = "esp.colors.Sheriff", Default = S.esp.colors.Sheriff, Callback = function(v) S.esp.colors.Sheriff = v end}
secEspCol:Color{Name = "Невинный", Flag = "esp.colors.Innocent", Default = S.esp.colors.Innocent, Callback = function(v) S.esp.colors.Innocent = v end}
secEspCol:Color{Name = "Пушка", Flag = "esp.colors.Gun", Default = S.esp.colors.Gun, Callback = function(v) S.esp.colors.Gun = v end}

--============================================================ ДВИЖЕНИЕ
local tabMove = Win:Tab{Name = "Движение", Icon = "feather"}
local secSpeed = tabMove:Section{Title = "Скорость / Прыжок", Icon = "feather"}
flagToggle(secSpeed, "Спид", "speed.on")
flagSlider(secSpeed, "Скорость", "speed.value", 16, 300, " ws")
flagToggle(secSpeed, "Высокий прыжок", "jump.on")
flagSlider(secSpeed, "Сила прыжка", "jump.value", 50, 300)
flagToggle(secSpeed, "Бесконечный прыжок", "infJump")
local secMove = tabMove:Section{Title = "Движение", Icon = "feather"}
flagToggle(secMove, "Fly", "fly.on")
flagSlider(secMove, "Скорость fly", "fly.speed", 10, 400, " ws")
flagToggle(secMove, "Noclip", "noclip")
flagToggle(secMove, "Гравитация", "gravity.on")
flagSlider(secMove, "Сила гравитации", "gravity.value", 0, 400)
flagToggle(secMove, "Bhop", "bhop")
local secMoveX = tabMove:Section{Title = "Доп. движение (Pulse)", Icon = "zap"}
if Hub.MoveX then
	secMoveX:Toggle{Name = "Невидимость (призрак)", Flag = "mx.ghost", Default = false, Callback = function(v) Hub.MoveX.setGhost(v) end}
	secMoveX:Toggle{Name = "Камера-ноклип", Flag = "mx.camNoclip", Default = false, Callback = function(v) Hub.MoveX.setCamNoclip(v) end}
	secMoveX:Toggle{Name = "Анти-монетки", Flag = "mx.antiCoin", Default = false, Callback = function(v) Hub.MoveX.setAntiCoin(v) end}
	secMoveX:Toggle{Name = "Бомб-джамп", Flag = "mx.bombJump", Default = false, Callback = function(v) Hub.MoveX.setBombJump(v) end}
	secMoveX:Toggle{Name = "Глитч (air-accel)", Flag = "mx.glitch", Default = false, Callback = function(v) Hub.MoveX.setGlitch(v) end}
	secMoveX:Dropdown{Name = "Спин", Flag = "mx.spinMode", Options = {"Выкл", "Вертикальный", "Горизонтальный", "Вокруг оси"}, Default = "Выкл", Callback = function(v) Hub.MoveX.setSpin(v) end}
end
secMove:Toggle{Name = "Анти-флинг", Flag = "antiFling", Default = S.antiFling, Callback = function(v) S.antiFling = v end}
flagToggle(secMove, "Анти-АФК", "antiAfk")

--============================================================ КОМБАТ
local tabCombat = Win:Tab{Name = "Комбат", Icon = "crosshair"}
local secAim = tabCombat:Section{Title = "Аим / Сайлент", Icon = "crosshair"}
flagToggle(secAim, "Сайлент-аим", "aim.silent")
flagToggle(secAim, "Аимбот", "aim.aimbot")
flagToggle(secAim, "Авто-выстрел", "aim.autoShoot")
secAim:Dropdown{Name = "Цель", Flag = "aim.mode", Options = {"Murderer", "Sheriff", "Ближайший", "Все"}, Default = S.aim.mode, Callback = function(v) S.aim.mode = v end}
flagSlider(secAim, "Шанс попадания", "aim.hitChance", 1, 100, "%")
flagSlider(secAim, "Предикт", "aim.pred", 0, 1)
flagToggle(secAim, "Wallbang", "aim.wallbang")
flagToggle(secAim, "FOV круг", "aim.fovShow")
flagSlider(secAim, "FOV", "aim.fov", 30, 800)
local secKnife = tabCombat:Section{Title = "Нож", Icon = "crosshair"}
flagToggle(secKnife, "Авто-килл ножом", "knife.auto")
flagSlider(secKnife, "Задержка", "knife.delay", 0.1, 5, " s")
flagSlider(secKnife, "Дальность", "knife.range", 10, 400, " st")
flagToggle(secKnife, "Kill-aura", "knife.aura")
flagSlider(secKnife, "Радиус ауры", "knife.auraRange", 5, 60, " st")
flagToggle(secKnife, "Kill All", "knife.killAll")

--============================================================ АНТИ-АИМ
local tabAA = Win:Tab{Name = "Анти-Аим", Icon = "shield"}
local secAA = tabAA:Section{Title = "Десинк", Icon = "shield"}
if Hub.AA then
	secAA:Toggle{Name = "Анти-аим", Flag = "aa.on", Default = false, Callback = function(v) Hub.AA.set(v) end, Sub = {
		{Type = "Dropdown", Name = "Направление", Flag = "aa.dir", Options = {"Random", "Jitter", "Spin", "Underground", "Sky"}, Default = "Jitter", Callback = function(v) Hub.AA.setDir(v) end},
		{Type = "Slider", Name = "Сила", Flag = "aa.power", Min = 10, Max = 9000, Default = 400, Callback = function(v) Hub.AA.setPower(v) end},
	}}
end
local secAK = tabAA:Section{Title = "Анти-Килл", Icon = "shield"}
secAK:Paragraph{Text = "Предупреждение о мёрдерере рядом, авто-уворот от брошенного ножа, контр-инстакилл шерифом."}
if Hub.AntiKill then
	secAK:Toggle{Name = "Анти-килл", Flag = "antikill.on", Default = false, Callback = function(v) Hub.AntiKill.set(v) end, Sub = {
		{Type = "Toggle", Name = "Предупреждение", Flag = "antikill.warn", Default = true, Callback = function(v) Hub.AntiKill.setWarn(v) end},
		{Type = "Toggle", Name = "Авто-уворот", Flag = "antikill.dodge", Default = true, Callback = function(v) Hub.AntiKill.setDodge(v) end},
		{Type = "Toggle", Name = "Контр-инстакилл", Flag = "antikill.counter", Default = false, Callback = function(v) Hub.AntiKill.setCounter(v) end},
	}}
end

--============================================================ ИНСТАКИЛЛ
local tabIK = Win:Tab{Name = "ИнстаКилл", Icon = "zap"}
local secIK = tabIK:Section{Title = "ИнстаКилл (шериф)", Icon = "zap"}
secIK:Toggle{Name = "Включить", Flag = "instakill.on", Default = S.instakill.on, Callback = function(v) S.instakill.on = v end, Sub = {
	{Type = "Slider", Name = "Радиус предупреждения", Flag = "instakill.warnRadius", Min = 10, Max = 200, Default = S.instakill.warnRadius, Suffix = " st", Callback = function(v) S.instakill.warnRadius = v end},
}}
secIK:Keybind{Name = "Клавиша выстрела", Flag = "instakill.keybind", Default = S.instakill.keybind, Callback = function(v) S.instakill.keybind = typeof(v) == "EnumItem" and v.Name or v end}
secIK:Button{Name = "Выстрелить в мёрдерера", Callback = function() if Hub.InstaKill then Hub.InstaKill.shootMurderer() end end}

--============================================================ ШЕЙДЕРЫ
local tabSh = Win:Tab{Name = "Шейдеры", Icon = "sparkles"}
local secShV1 = tabSh:Section{Title = "Шейдеры V1 (авторские)", Icon = "sparkles"}
if Hub.Shaders then
	local v1opts = {"Выкл"}
	for _, n in ipairs(SHADER_V1_ORDER or {}) do table.insert(v1opts, n) end
	secShV1:Dropdown{Name = "V1 Пресет", Flag = "shaders.v1", Options = v1opts, Default = S.shaders.v1, Callback = function(v)
		S.shaders.v1 = v
		Hub.Shaders.refresh()
	end}
	local secShV2 = tabSh:Section{Title = "Шейдеры V2 (Pshade)", Icon = "sparkles"}
	local v2opts = {"Выкл"}
	for _, n in ipairs(SHADER_ORDER or {}) do table.insert(v2opts, n) end
	secShV2:Dropdown{Name = "Пресет", Flag = "shaders.v2", Options = v2opts, Default = S.shaders.v2, Callback = function(v)
		S.shaders.v2 = v
		Hub.Shaders.refresh()
	end}
	local secSky = tabSh:Section{Title = "Скайбокс", Icon = "sun"}
	local skyopts = {"Выкл"}
	for _, n in ipairs(SKY_ORDER or {}) do table.insert(skyopts, n) end
	secSky:Dropdown{Name = "Небо", Flag = "shaders.sky", Options = skyopts, Default = S.shaders.sky, Callback = function(v)
		S.shaders.sky = v
		Hub.Shaders.setSky(v)
	end}
	secShV1:Button{Name = "Сбросить шейдеры", Callback = function()
		S.shaders.v1, S.shaders.v2 = "Выкл", "Выкл"
		Hub.Shaders.clear()
	end}
end

--============================================================ ВИЗУАЛЫ
local tabVis = Win:Tab{Name = "Визуалы", Icon = "sun"}
local secLight = tabVis:Section{Title = "Освещение", Icon = "sun"}
flagToggle(secLight, "Fullbright", "vis.fullbright")
flagToggle(secLight, "Время суток", "vis.time")
flagSlider(secLight, "Часы", "vis.clock", 0, 24)
flagToggle(secLight, "Без тумана", "vis.fog")
flagToggle(secLight, "Без теней", "vis.shadows")
local secCam = tabVis:Section{Title = "Камера / Мир", Icon = "camera"}
flagToggle(secCam, "FOV", "vis.fov")
flagSlider(secCam, "Значение FOV", "vis.fovValue", 30, 120)
flagToggle(secCam, "X-Ray", "vis.xray")
flagSlider(secCam, "Прозрачность X-Ray", "vis.xrayVal", 0, 1)
flagToggle(secCam, "Свои чамсы", "vis.selfChams")
secCam:Color{Name = "Цвет чамсов", Flag = "vis.selfColor", Default = S.vis.selfColor, Callback = function(v) S.vis.selfColor = v end}
flagToggle(secCam, "Трейл", "vis.trail")
secCam:Color{Name = "Цвет трейла", Flag = "vis.trailColor", Default = S.vis.trailColor, Callback = function(v) S.vis.trailColor = v end}
local secGrade = tabVis:Section{Title = "Цветокор", Icon = "palette"}
flagSlider(secGrade, "Насыщенность", "vis.sat", -1, 1)
flagSlider(secGrade, "Контраст", "vis.con", -1, 1)
flagSlider(secGrade, "Яркость", "vis.bright", -1, 1)

--============================================================ АУРА
local tabAura = Win:Tab{Name = "Аура", Icon = "star"}
local secAura = tabAura:Section{Title = "Аура", Icon = "star"}
secAura:Toggle{Name = "Включить ауру", Flag = "aura.on", Default = S.aura.on, Callback = function(v) Hub.Aura.set(v) end, Sub = {
	{Type = "Dropdown", Name = "Режим", Flag = "aura.mode", Options = {"Искры", "Огонь", "Дым", "Пламя души", "Орбита", "Вихрь", "Звёздная пыль", "Молния", "Лепестки", "Неоновое кольцо"}, Default = S.aura.mode, Callback = function(v) S.aura.mode = v Hub.Aura.rebuild() end},
	{Type = "Slider", Name = "Интенсивность", Flag = "aura.rate", Min = 0.1, Max = 4, Default = S.aura.rate, Callback = function(v) S.aura.rate = v Hub.Aura.rebuild() end},
	{Type = "Slider", Name = "Размер", Flag = "aura.size", Min = 0.3, Max = 3, Default = S.aura.size, Callback = function(v) S.aura.size = v Hub.Aura.rebuild() end},
	{Type = "Slider", Name = "Скорость", Flag = "aura.speed", Min = 0.2, Max = 4, Default = S.aura.speed, Callback = function(v) S.aura.speed = v Hub.Aura.rebuild() end},
	{Type = "Slider", Name = "Радиус", Flag = "aura.radius", Min = 1, Max = 8, Default = S.aura.radius, Callback = function(v) S.aura.radius = v Hub.Aura.rebuild() end},
	{Type = "Toggle", Name = "Свечение", Flag = "aura.glow", Default = S.aura.glow, Callback = function(v) S.aura.glow = v Hub.Aura.rebuild() end},
}}
local secAuraCol = tabAura:Section{Title = "Цвета ауры", Icon = "palette"}
secAuraCol:Color{Name = "Цвет A", Flag = "aura.colorA", Default = S.aura.colorA, Callback = function(v) S.aura.colorA = v if Hub.Aura then Hub.Aura.rebuild() end end}
secAuraCol:Color{Name = "Цвет B", Flag = "aura.colorB", Default = S.aura.colorB, Callback = function(v) S.aura.colorB = v if Hub.Aura then Hub.Aura.rebuild() end end}

--============================================================ ЭФФЕКТЫ
local tabFx = Win:Tab{Name = "Эффекты", Icon = "zap"}
local secFx = tabFx:Section{Title = "Эффекты убийств", Icon = "zap"}
secFx:Toggle{Name = "Включить", Flag = "fx.on", Default = S.fx.on, Callback = function(v) S.fx.on = v end, Sub = {
	{Type = "Dropdown", Name = "Эффект ножа", Flag = "fx.knifeFx", Options = {"Вихрь", "Взрыв", "Звезда", "Молния", "Кровавый фонтан", "Лёд", "Конфетти"}, Default = S.fx.knifeFx, Callback = function(v) S.fx.knifeFx = v end},
	{Type = "Dropdown", Name = "Эффект пушки", Flag = "fx.gunFx", Options = {"Вихрь", "Взрыв", "Звезда", "Молния", "Кровавый фонтан", "Лёд", "Конфетти"}, Default = S.fx.gunFx, Callback = function(v) S.fx.gunFx = v end},
	{Type = "Toggle", Name = "Только мои киллы", Flag = "fx.onlyMine", Default = S.fx.onlyMine, Callback = function(v) S.fx.onlyMine = v end},
	{Type = "Toggle", Name = "Шейк экрана", Flag = "fx.shake", Default = S.fx.shake, Callback = function(v) S.fx.shake = v end},
	{Type = "Slider", Name = "Сила шейка", Flag = "fx.shakePower", Min = 0.1, Max = 3, Default = S.fx.shakePower, Callback = function(v) S.fx.shakePower = v end},
	{Type = "Toggle", Name = "Звук", Flag = "fx.sound", Default = S.fx.sound, Callback = function(v) S.fx.sound = v end},
	{Type = "Input", Name = "ID звука", Flag = "fx.soundId", Default = S.fx.soundId, Callback = function(v) S.fx.soundId = v end},
	{Type = "Slider", Name = "Громкость", Flag = "fx.volume", Min = 0, Max = 100, Default = S.fx.volume, Suffix = "%", Callback = function(v) S.fx.volume = v end},
}}
local secFxCol = tabFx:Section{Title = "Цвета эффектов", Icon = "palette"}
secFxCol:Color{Name = "Цвет A", Flag = "fx.colorA", Default = S.fx.colorA, Callback = function(v) S.fx.colorA = v end}
secFxCol:Color{Name = "Цвет B", Flag = "fx.colorB", Default = S.fx.colorB, Callback = function(v) S.fx.colorB = v end}

--============================================================ ПОГОДА
local tabW = Win:Tab{Name = "Погода", Icon = "cloud"}
local secW = tabW:Section{Title = "Кастомная погода", Icon = "cloud"}
secW:Toggle{Name = "Включить", Flag = "weather.on", Default = S.weather.on, Callback = function(v) Hub.Weather.set(v) end, Sub = {
	{Type = "Dropdown", Name = "Тип", Flag = "weather.kind", Options = {"Дождь", "Снег", "Метель", "Пепел", "Лепестки", "Конфетти", "Звёздная пыль"}, Default = S.weather.kind, Callback = function(v) S.weather.kind = v Hub.Weather.rebuild() end},
	{Type = "Slider", Name = "Интенсивность", Flag = "weather.rate", Min = 10, Max = 200, Default = S.weather.rate, Callback = function(v) S.weather.rate = v Hub.Weather.rebuild() end},
	{Type = "Slider", Name = "Ветер", Flag = "weather.wind", Min = -60, Max = 60, Default = S.weather.wind, Callback = function(v) S.weather.wind = v Hub.Weather.rebuild() end},
	{Type = "Slider", Name = "Размер частиц", Flag = "weather.size", Min = 0.3, Max = 3, Default = S.weather.size, Callback = function(v) S.weather.size = v Hub.Weather.rebuild() end},
	{Type = "Toggle", Name = "Гроза (вспышки)", Flag = "weather.storm", Default = S.weather.storm, Callback = function(v) S.weather.storm = v end},
}}

--============================================================ СКИНЫ
local tabSkins = Win:Tab{Name = "Скины", Icon = "swords"}
local secGun = tabSkins:Section{Title = "Скины пушек", Icon = "swords"}
secGun:Toggle{Name = "Скин пушки", Flag = "skins.gunOn", Default = S.skins.gunOn, Callback = function(v) Hub.Skins.setGun(v) end, Sub = {
	{Type = "Dropdown", Name = "Модель", Flag = "skins.gun", Options = {"Shotgun", "M911", "Deagle", "Golden Deagle"}, Default = S.skins.gun, Callback = function(v) S.skins.gun = v Hub.Skins.refresh() end},
}}
local secKn = tabSkins:Section{Title = "Скины ножей", Icon = "swords"}
secKn:Toggle{Name = "Скин ножа", Flag = "skins.knifeOn", Default = S.skins.knifeOn, Callback = function(v) Hub.Skins.setKnife(v) end, Sub = {
	{Type = "Dropdown", Name = "Модель", Flag = "skins.knife", Options = {"Бабочка", "Керамбит", "M9 Bayonet"}, Default = S.skins.knife, Callback = function(v) S.skins.knife = v Hub.Skins.refresh() end},
	{Type = "Toggle", Name = "Анимация спина", Flag = "skins.spin", Default = S.skins.spin, Callback = function(v) S.skins.spin = v end},
}}
secKn:Slider{Name = "Громкость звуков", Flag = "skins.volume", Min = 0, Max = 100, Default = S.skins.volume, Suffix = "%", Callback = function(v) S.skins.volume = v end}

--============================================================ КАРТЫ
local tabMap = Win:Tab{Name = "Карты", Icon = "map"}
local secMap = tabMap:Section{Title = "Риггинг голосования", Icon = "map"}
secMap:Toggle{Name = "Авто-выбор карты", Flag = "mapvote.on", Default = S.mapvote.on, Callback = function(v) S.mapvote.on = v end}
secMap:Dropdown{Name = "Приоритет", Flag = "mapvote.fallback", Options = {"first", "leading"}, Default = S.mapvote.fallback, Callback = function(v) S.mapvote.fallback = v end}
secMap:Button{Name = "Выбрать карту сейчас", Callback = function() if Hub.MapVote then Hub.MapVote.rig() end end}
secMap:Paragraph{Text = "Приоритет задаётся в настройках (mapvote.priority). Скрипт телепортируется на пад нужной карты."}

--============================================================ ФАРМ
local tabFarm = Win:Tab{Name = "Фарм", Icon = "coins"}
local secFarm = tabFarm:Section{Title = "Авто-фарм монет", Icon = "coins"}
flagToggle(secFarm, "Фарм", "farm.on")
flagSlider(secFarm, "Скорость", "farm.speed", 10, 100, " ws")
secFarm:Dropdown{Name = "Метод", Flag = "farm.method", Options = {"Tween", "Teleport", "Walk"}, Default = S.farm.method, Callback = function(v) S.farm.method = v end}
flagToggle(secFarm, "Авто-подбор пушки", "farm.autoGun")
flagToggle(secFarm, "Избегать мёрдерера", "farm.avoid")
flagSlider(secFarm, "Дистанция избегания", "farm.avoidDist", 10, 100, " st")
flagToggle(secFarm, "Хоп фарм-сервера", "farm.hopFarmSrv")

--============================================================ ТРОЛЛИНГ
local tabTroll = Win:Tab{Name = "Троллинг", Icon = "ghost"}
local secTroll = tabTroll:Section{Title = "Троллинг", Icon = "ghost"}
flagToggle(secTroll, "Тач-флинг", "troll.touchFling")
flagToggle(secTroll, "Орбита вокруг цели", "troll.orbit")
flagSlider(secTroll, "Скорость орбиты", "troll.orbitSpeed", 1, 20)
flagSlider(secTroll, "Радиус орбиты", "troll.orbitRadius", 2, 20, " st")
flagToggle(secTroll, "Сесть на голову", "troll.headsit")
flagToggle(secTroll, "Спин", "troll.spin")
flagSlider(secTroll, "Скорость спина", "troll.spinSpeed", 5, 200)

--============================================================ КОНФИГ
local tabCfg = Win:Tab{Name = "Конфиг", Icon = "folder"}
local secCfg = tabCfg:Section{Title = "Конфиги", Icon = "folder"}
secCfg:Paragraph{Text = "Изменения НЕ пишутся в загруженный конфиг автоматически. Живые правки сохраняются в _autosave. Чтобы записать в именованный конфиг — жми Сохранить."}
secCfg:Input{Name = "Имя конфига", Flag = "cfg.name", Default = "default", Callback = function() end}
secCfg:Button{Name = "Сохранить конфиг", Callback = function()
	local name = (Hub.flags and Hub.flags["cfg.name"]) or "default"
	if Hub.Config then Hub.Config.save(name) notify("Конфиг", "Сохранено: " .. name, "info") end
end}
secCfg:Button{Name = "Загрузить конфиг", Callback = function()
	local name = (Hub.flags and Hub.flags["cfg.name"]) or "default"
	if Hub.Config then Hub.Config.load(name) notify("Конфиг", "Загружено: " .. name, "info") end
end}
secCfg:Button{Name = "Удалить конфиг", Callback = function()
	local name = (Hub.flags and Hub.flags["cfg.name"]) or "default"
	if Hub.Config then Hub.Config.delete(name) notify("Конфиг", "Удалено: " .. name, "info") end
end}
local secCfgList = tabCfg:Section{Title = "Список конфигов", Icon = "folder"}
local cfgListHolder = secCfgList:Custom(140)
local function rebuildCfgList()
	for _, ch in ipairs(cfgListHolder:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	if not (Hub.Config and Hub.Config.list) then return end
	local names = Hub.Config.list()
	if #names == 0 then
		secCfgList:Label("Нет сохранённых конфигов")
		return
	end
	for _, name in ipairs(names) do
		local b = Instance.new("TextButton")
		b.BackgroundColor3 = Color3.fromRGB(26, 26, 35)
		b.Size = UDim2.new(1, 0, 0, 26)
		b.Text = name
		b.TextColor3 = Color3.fromRGB(232, 232, 240)
		b.Font = Enum.Font.Gotham
		b.TextSize = 12
		b.Parent = cfgListHolder
		local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = b
		b.MouseButton1Click:Connect(function()
			if Hub.Config then Hub.Config.load(name) notify("Конфиг", "Загружено: " .. name, "info") end
		end)
	end
	local lay = cfgListHolder:FindFirstChildOfClass("UIListLayout") or Instance.new("UIListLayout", cfgListHolder)
	lay.Padding = UDim.new(0, 3)
end
secCfgList:Button{Name = "Обновить список", Callback = rebuildCfgList}
task.defer(rebuildCfgList)

Win:selectTab(tabMain)
notify("BALTIKA HUB", "Загружено. RightShift — меню", "info")
