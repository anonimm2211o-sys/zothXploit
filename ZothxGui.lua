--!strict
-- ZOTHX UI v2 | Compact mobile-first
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local previous = pg:FindFirstChild("ZothxUI")
if previous then previous:Destroy() end

local WHITE = Color3.fromRGB(245,245,247)
local BLACK = Color3.fromRGB(5,5,6)
local PANEL = Color3.fromRGB(14,14,16)
local SIDE = Color3.fromRGB(9,9,11)
local MUTED = Color3.fromRGB(145,145,152)
local LINE = Color3.fromRGB(72,72,78)

local function make(className: string, props: {[string]: any}, parent: Instance): Instance
	local obj = Instance.new(className)
	for k,v in props do (obj :: any)[k] = v end
	obj.Parent = parent
	return obj
end
local function corner(parent: Instance, radius: number)
	make("UICorner",{CornerRadius=UDim.new(0,radius)},parent)
end
local function stroke(parent: Instance, transparency: number?)
	make("UIStroke",{Color=WHITE,Thickness=1,Transparency=transparency or 0.5},parent)
end
local function label(parent: Instance, value: string, size: number, color: Color3, font: Enum.Font?, align: Enum.TextXAlignment?)
	return make("TextLabel",{BackgroundTransparency=1,Text=value,TextSize=size,TextColor3=color,Font=font or Enum.Font.Gotham,TextXAlignment=align or Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center},parent) :: TextLabel
end

local gui = make("ScreenGui",{Name="ZothxUI",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=40},pg) :: ScreenGui
local bg = make("Frame",{Name="Background",Size=UDim2.fromScale(1,1),BackgroundColor3=BLACK,BorderSizePixel=0,ZIndex=0},gui) :: Frame
local gradient = make("UIGradient",{Rotation=25,Offset=Vector2.new(-0.5,0),Color=ColorSequence.new({ColorSequenceKeypoint.new(0,BLACK),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(72,72,78)),ColorSequenceKeypoint.new(1,BLACK)}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.3),NumberSequenceKeypoint.new(0.5,0.82),NumberSequenceKeypoint.new(1,0.3)})},bg)
local bgSweep = TweenService:Create(gradient,TweenInfo.new(7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Offset=Vector2.new(0.5,0)})
bgSweep:Play()

-- Loading screen
local loading = make("Frame",{Name="Loading",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=10},gui) :: Frame
local loadingSheen = make("Frame",{Name="LoadingSheen",Size=UDim2.fromScale(1,1),BackgroundColor3=WHITE,BackgroundTransparency=0.94,BorderSizePixel=0,ZIndex=10},loading) :: Frame
local loadingGradient = make("UIGradient",{Rotation=25,Offset=Vector2.new(-1,0),Color=ColorSequence.new(WHITE,Color3.fromRGB(105,105,112)),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.5,0.48),NumberSequenceKeypoint.new(1,1)})},loadingSheen) :: UIGradient
TweenService:Create(loadingGradient,TweenInfo.new(3.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Offset=Vector2.new(1,0)}):Play()
local logo = label(loading,"ZothX",48,WHITE,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
logo.AnchorPoint=Vector2.new(0.5,0.5); logo.Position=UDim2.fromScale(0.5,0.43); logo.Size=UDim2.new(0.7,0,0,60)
make("UITextSizeConstraint",{MaxTextSize=48,MinTextSize=28},logo)
local glow=make("UIStroke",{Color=WHITE,Thickness=1,Transparency=0.55},logo) :: UIStroke
TweenService:Create(glow,TweenInfo.new(1.2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=0.92}):Play()
local bar=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.68),Size=UDim2.new(0.58,0,0,7),BackgroundColor3=Color3.fromRGB(38,38,42),BorderSizePixel=0},loading) :: Frame
make("UISizeConstraint",{MinSize=Vector2.new(170,7),MaxSize=Vector2.new(360,7)},bar); corner(bar,8)
local fill=make("Frame",{Size=UDim2.fromScale(0,1),BackgroundColor3=WHITE,BorderSizePixel=0},bar) :: Frame; corner(fill,8)
local percent=label(loading,"0%",15,WHITE,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
percent.AnchorPoint=Vector2.new(0.5,0.5); percent.Position=UDim2.fromScale(0.5,0.75); percent.Size=UDim2.new(0.4,0,0,24)
local status=label(loading,"Initializing interface...",11,MUTED,Enum.Font.Gotham,Enum.TextXAlignment.Center)
status.AnchorPoint=Vector2.new(0.5,0.5); status.Position=UDim2.fromScale(0.5,0.80); status.Size=UDim2.new(0.8,0,0,20)

-- Compact main panel: 76% x 70%, capped on desktop
local wrapper=make("Frame",{Name="PanelWrapper",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},gui) :: Frame
local group=make("CanvasGroup",{Name="PanelGroup",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,GroupTransparency=1},wrapper) :: CanvasGroup
local shadow=make("Frame",{Name="Shadow",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,8,0.5,10),Size=UDim2.fromScale(0.76,0.70),BackgroundColor3=BLACK,BackgroundTransparency=0.25,BorderSizePixel=0,ZIndex=5},group) :: Frame
corner(shadow,13)
local panel=make("Frame",{Name="PanelRoot",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.76,0.70),BackgroundColor3=PANEL,BorderSizePixel=0,ClipsDescendants=true,ZIndex=6},group) :: Frame
make("UISizeConstraint",{MinSize=Vector2.new(285,330),MaxSize=Vector2.new(780,520)},panel)
corner(panel,13)
local panelStroke=make("UIStroke",{Color=WHITE,Thickness=1.2,Transparency=0.48},panel) :: UIStroke
local panelGradient = make("UIGradient",{Rotation=25,Offset=Vector2.new(-0.7,0),Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(10,10,12)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(34,34,38)),ColorSequenceKeypoint.new(1,Color3.fromRGB(10,10,12))}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.08),NumberSequenceKeypoint.new(0.5,0.72),NumberSequenceKeypoint.new(1,0.08)})},panel) :: UIGradient
TweenService:Create(panelGradient,TweenInfo.new(6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Offset=Vector2.new(0.7,0)}):Play()
local scale=make("UIScale",{Scale=0.94},panel) :: UIScale
make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,SortOrder=Enum.SortOrder.LayoutOrder},panel)

local sidebar=make("Frame",{Name="Sidebar",LayoutOrder=1,Size=UDim2.new(0,142,1,0),BackgroundColor3=SIDE,BorderSizePixel=0,ZIndex=7},panel) :: Frame
make("UIPadding",{PaddingTop=UDim.new(0,12),PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9),PaddingBottom=UDim.new(0,10)},sidebar)
make("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,8)},sidebar)
local brand=make("Frame",{LayoutOrder=0,Size=UDim2.new(1,0,0,54),BackgroundTransparency=1},sidebar)
local brandText=label(brand,"ZothX",22,WHITE,Enum.Font.GothamBlack,Enum.TextXAlignment.Center); brandText.Size=UDim2.fromScale(1,0.75)
make("Frame",{Position=UDim2.new(0.2,0,0.9,0),Size=UDim2.new(0.6,0,0,1),BackgroundColor3=LINE,BorderSizePixel=0},brand)

local content=make("Frame",{Name="ContentArea",LayoutOrder=2,Size=UDim2.new(1,-142,1,0),BackgroundTransparency=1,ZIndex=7},panel) :: Frame
local header=make("Frame",{Size=UDim2.new(1,0,0,48),BackgroundTransparency=1,ZIndex=8},content)
local sparkle=label(header,"✦",20,WHITE,Enum.Font.GothamBold); sparkle.Position=UDim2.new(0,13,0,0); sparkle.Size=UDim2.fromOffset(25,48)
local title=label(header,"Dashboard Panel",17,WHITE,Enum.Font.GothamBold); title.Position=UDim2.new(0,43,0,0); title.Size=UDim2.new(1,-90,1,0)
local close=make("TextButton",{Name="CloseButton",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-9,0.5,0),Size=UDim2.fromOffset(34,34),BackgroundColor3=Color3.fromRGB(22,22,25),Text="×",TextColor3=WHITE,TextSize=25,Font=Enum.Font.Gotham,AutoButtonColor=false,ZIndex=9},header) :: TextButton
corner(close,7); stroke(close,0.4)
make("Frame",{Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),BackgroundColor3=LINE,BackgroundTransparency=0.5,BorderSizePixel=0},header)
local holder=make("Frame",{Name="ContentHolder",Position=UDim2.new(0,0,0,49),Size=UDim2.new(1,0,1,-49),BackgroundTransparency=1,ZIndex=8},content)
make("UIPadding",{PaddingTop=UDim.new(0,12),PaddingLeft=UDim.new(0,13),PaddingRight=UDim.new(0,13),PaddingBottom=UDim.new(0,12)},holder)

local names={"Dashboard","Exploit","Bypass"}
local letters={Dashboard="D",Exploit="E",Bypass="B"}
local pages: {[string]: Frame}={}
local refs: {[string]: {button:TextButton,badge:Frame,badgeText:TextLabel,label:TextLabel}}={}
local currentTab = ""
local tabBusy = false
local function selectTab(selected: string)
	if selected == currentTab or tabBusy then return end
	tabBusy = true
	local oldPage = pages[currentTab]
	local newPage = pages[selected]
	if oldPage then
		local fadeOut = TweenService:Create(oldPage, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position=UDim2.fromOffset(-5,0)})
		fadeOut:Play()
		fadeOut.Completed:Wait()
		oldPage.Visible = false
		oldPage.Position = UDim2.fromOffset(0,0)
	end
	for name,ref in refs do
		local active=name==selected
		TweenService:Create(ref.button, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			BackgroundTransparency=active and 0 or 1,
			BackgroundColor3=active and WHITE or SIDE,
		}):Play()
		TweenService:Create(ref.badge, TweenInfo.new(0.18), {BackgroundColor3=active and WHITE or PANEL}):Play()
		ref.badgeText.TextColor3=active and BLACK or WHITE
		ref.label.TextColor3=active and BLACK or WHITE
	end
	title.Text=selected.." Panel"
	newPage.Visible = true
	newPage.Position = UDim2.fromOffset(7,0)
	TweenService:Create(newPage, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position=UDim2.fromOffset(0,0)}):Play()
	currentTab = selected
	task.delay(0.24, function() tabBusy = false end)
end
for i,name in ipairs(names) do
	local button=make("TextButton",{Name=name.."Nav",LayoutOrder=i,Size=UDim2.new(1,0,0,40),BackgroundColor3=SIDE,BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=8},sidebar) :: TextButton
	corner(button,7)
	local badge=make("Frame",{Position=UDim2.new(0,5,0.5,-13),Size=UDim2.fromOffset(26,26),BackgroundColor3=PANEL,ZIndex=9},button) :: Frame
	corner(badge,13); stroke(badge,0.45)
	local badgeText=label(badge,letters[name],12,WHITE,Enum.Font.GothamBold,Enum.TextXAlignment.Center); badgeText.Size=UDim2.fromScale(1,1)
	local navLabel=label(button,name,12,WHITE,Enum.Font.GothamBold); navLabel.Position=UDim2.new(0,39,0,0); navLabel.Size=UDim2.new(1,-43,1,0)
	refs[name]={button=button,badge=badge,badgeText=badgeText,label=navLabel}
	local page=make("Frame",{Name=name.."Content",Position=UDim2.fromOffset(0,0),Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false,ZIndex=8},holder) :: Frame
	pages[name]=page
	button.MouseEnter:Connect(function()
		if currentTab ~= name then
			TweenService:Create(button, TweenInfo.new(0.14), {BackgroundTransparency=0.72}):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		if currentTab ~= name then
			TweenService:Create(button, TweenInfo.new(0.16), {BackgroundTransparency=1}):Play()
		end
	end)
	button.Activated:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.08), {Size=UDim2.new(1,-3,0,38)}):Play()
		task.delay(0.09, function()
			if button.Parent then TweenService:Create(button, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size=UDim2.new(1,0,0,40)}):Play() end
		end)
		selectTab(name)
	end)
end

-- Dashboard: session overview + project credits
local dashboard = pages["Dashboard"]
local function sectionHeading(parent:Instance, text:string, y:number)
	local h=label(parent,text,10,MUTED,Enum.Font.GothamBold)
	h.Position=UDim2.fromOffset(2,y); h.Size=UDim2.new(1,-4,0,16)
	return h
end
local dashScroll=make("ScrollingFrame",{Name="DashboardScroll",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=LINE,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y},dashboard) :: ScrollingFrame
make("UIListLayout",{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},dashScroll)
make("UIPadding",{PaddingRight=UDim.new(0,4),PaddingBottom=UDim.new(0,5)},dashScroll)
local function dashCard(order:number, caption:string, value:string, note:string)
	local card=make("Frame",{Name=caption.."Card",LayoutOrder=order,Size=UDim2.new(1,0,0,55),BackgroundColor3=Color3.fromRGB(19,19,22),BorderSizePixel=0},dashScroll) :: Frame
	corner(card,7); stroke(card,0.78)
	local cap=label(card,caption:upper(),8,MUTED,Enum.Font.GothamBold)
	cap.Position=UDim2.fromOffset(10,5); cap.Size=UDim2.new(1,-20,0,13)
	local val=label(card,value,13,WHITE,Enum.Font.GothamBold)
	val.Position=UDim2.fromOffset(10,18); val.Size=UDim2.new(1,-20,0,17)
	local sub=label(card,note,8,MUTED,Enum.Font.Gotham)
	sub.Position=UDim2.fromOffset(10,36); sub.Size=UDim2.new(1,-20,0,13)
end
sectionHeading(dashScroll,"SESSION STATUS",0)
dashCard(1,"Session","UI READY","Local interface preview • no remote actions")
dashCard(2,"Quick Actions","Open Exploit  /  Open Bypass","Use the sidebar to browse the feature catalog")
dashCard(3,"Activity Feed","Interface initialized","No actions have been executed")
sectionHeading(dashScroll,"PROJECT CREDITS",1)
dashCard(4,"Project / UI","ZOTHX V2","Designed and assembled for this experience")
dashCard(5,"Owner","Pirgi_98","Roblox owner account")
dashCard(6,"TikTok","Belum ditambahkan","Social profile")

local exploitItems={
	"Runtime Editor","Server Sync","Remote Scanner","Remote Spy","Remote Fuzzer",
	"Remote Spammer","Server Destroyer","Property Injector","Text Board Override",
	"Character Controller","Teleport & Noclip","Freeze & Anchor","Speed & Jump Override",
	"Gravity Controller","Hitbox Expander","Sound & Lighting Spoofer","Anti-Exploit Detector",
	"Instance Cloner","Camera Manipulator","Map Object Spoofer"
}
local bypassItems={
	"Anti-Bypass Master","Property Spoof","Position Spoof","Remote Blocker",
	"Kick Blocker","Honeypot Shield","Debug Hiding","Connection Watchdog",
	"Script Unload","Bypass Log"
}
local detailFrames: {[string]: Frame} = {}

local function buildCatalog(tabName:string, items:{string})
	local page=pages[tabName]
	local list=make("ScrollingFrame",{Name=tabName.."Catalog",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=LINE,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y},page) :: ScrollingFrame
	make("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},list)
	make("UIPadding",{PaddingRight=UDim.new(0,4),PaddingBottom=UDim.new(0,5)},list)
	local detail=make("Frame",{Name=tabName.."Detail",Visible=false,Size=UDim2.fromScale(1,1),BackgroundColor3=PANEL,ZIndex=12},page) :: Frame
	corner(detail,8); stroke(detail,0.65)
	local back=make("TextButton",{Size=UDim2.fromOffset(62,27),Position=UDim2.fromOffset(9,9),BackgroundColor3=Color3.fromRGB(30,30,34),Text="← Back",TextColor3=WHITE,TextSize=10,Font=Enum.Font.GothamBold,AutoButtonColor=false,ZIndex=13},detail) :: TextButton
	corner(back,6)
	local featureTitle=label(detail,"Feature",16,WHITE,Enum.Font.GothamBold)
	featureTitle.Position=UDim2.fromOffset(10,46); featureTitle.Size=UDim2.new(1,-20,0,28); featureTitle.ZIndex=13
	local statusText=label(detail,"UI PREVIEW ONLY",9,MUTED,Enum.Font.GothamBold)
	statusText.Position=UDim2.fromOffset(10,80); statusText.Size=UDim2.new(1,-20,0,18); statusText.ZIndex=13
	local description=label(detail,"This is a visual placeholder. No remote calls, exploit actions, or protection bypasses are connected.",11,MUTED,Enum.Font.Gotham)
	description.Position=UDim2.fromOffset(10,108); description.Size=UDim2.new(1,-20,0,58); description.TextWrapped=true; description.TextYAlignment=Enum.TextYAlignment.Top; description.ZIndex=13
	back.Activated:Connect(function() detail.Visible=false; list.Visible=true end)
	detailFrames[tabName] = detail
	for i,itemName in ipairs(items) do
		local item=make("TextButton",{Name="Item"..i,LayoutOrder=i,Size=UDim2.new(1,0,0,38),BackgroundColor3=Color3.fromRGB(20,20,23),Text="",AutoButtonColor=false},list) :: TextButton
		corner(item,6); stroke(item,0.82)
		local itemLabel=label(item,itemName,10,WHITE,Enum.Font.GothamBold)
		itemLabel.Position=UDim2.fromOffset(10,0); itemLabel.Size=UDim2.new(1,-34,1,0)
		local arrow=label(item,"›",18,MUTED,Enum.Font.Gotham)
		arrow.Position=UDim2.new(1,-24,0,0); arrow.Size=UDim2.fromOffset(16,38); arrow.TextXAlignment=Enum.TextXAlignment.Center
		item.MouseEnter:Connect(function() TweenService:Create(item,TweenInfo.new(0.12),{BackgroundColor3=Color3.fromRGB(34,34,38)}):Play() end)
		item.MouseLeave:Connect(function() TweenService:Create(item,TweenInfo.new(0.14),{BackgroundColor3=Color3.fromRGB(20,20,23)}):Play() end)
		item.Activated:Connect(function()
			featureTitle.Text=itemName
			detail.Visible=true
			list.Visible=false
			local env2 = getgenv and getgenv() or _G
			local handlers = env2.ZothxExploitHandlers
			if tabName == "Bypass" then
				handlers = env2.ZothxBypassHandlers
			end
			if handlers and handlers[itemName] and handlers[itemName].Mount then
				handlers[itemName].Mount(detail, itemName)
			end
		end)
	end
end
buildCatalog("Exploit",exploitItems)
buildCatalog("Bypass",bypassItems)

local footer=label(sidebar,"ZOTHX • v2",8,Color3.fromRGB(105,105,112),Enum.Font.GothamMedium,Enum.TextXAlignment.Center)
footer.LayoutOrder=20; footer.Size=UDim2.new(1,0,0,18)
selectTab("Dashboard")

local reopen=make("TextButton",{Name="ReopenButton",AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-14,1,-14),Size=UDim2.fromOffset(42,42),BackgroundColor3=WHITE,Text="Z",TextColor3=BLACK,TextSize=18,Font=Enum.Font.GothamBlack,Visible=false,AutoButtonColor=false,ZIndex=20},gui) :: TextButton
corner(reopen,21); stroke(reopen,0.25)
local busy=false
close.Activated:Connect(function()
	if busy then return end; busy=true
	local fade=TweenService:Create(group,TweenInfo.new(0.2,Enum.EasingStyle.Quart,Enum.EasingDirection.In),{GroupTransparency=1})
	local shrink=TweenService:Create(scale,TweenInfo.new(0.22,Enum.EasingStyle.Back,Enum.EasingDirection.In),{Scale=0.94})
	fade:Play(); shrink:Play(); fade.Completed:Wait()
	wrapper.Visible=false
		bg.Visible=false
		bgSweep:Pause()
		reopen.Visible=true
		busy=false
end)
reopen.Activated:Connect(function()
	if busy then return end; busy=true
	reopen.Visible=false
		bg.Visible=true
		bgSweep:Play()
		wrapper.Visible=true
		group.GroupTransparency=1
		scale.Scale=0.94
	local fade=TweenService:Create(group,TweenInfo.new(0.24,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{GroupTransparency=0})
	local pop=TweenService:Create(scale,TweenInfo.new(0.38,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1})
	fade:Play(); pop:Play(); fade.Completed:Wait(); busy=false
end)

local function responsive()
	local narrow=panel.AbsoluteSize.X<430
	local width=narrow and 54 or 142
	sidebar.Size=UDim2.new(0,width,1,0)
	content.Size=UDim2.new(1,-width,1,0)
	brandText.Text=narrow and "Z" or "ZothX"
	footer.Visible=not narrow
	for _,ref in refs do
		ref.label.Visible=not narrow
		ref.badge.Position=narrow and UDim2.new(0.5,-13,0.5,-13) or UDim2.new(0,5,0.5,-13)
	end
end
panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(responsive)
responsive()

local tilt = Vector2.zero
local tiltVelocity = Vector2.zero
local idleClock = 0
RunService.RenderStepped:Connect(function(dt)
	if not wrapper.Visible then return end
	dt = math.min(dt, 1/30)
	local target: Vector2
	if UIS.MouseEnabled then
		local pos=UIS:GetMouseLocation()
		local center=gui.AbsoluteSize/2
		local delta=pos-center
		target=Vector2.new(
			math.clamp(delta.X/math.max(center.X,1),-1,1),
			math.clamp(delta.Y/math.max(center.Y,1),-1,1)
		)
	else
		idleClock += dt
		target=Vector2.new(math.sin(idleClock*0.65),math.cos(idleClock*0.52))*0.16
	end
	local stiffness = 5.5
	local damping = 4.8
	tiltVelocity += (target - tilt) * stiffness * dt
	tiltVelocity *= math.exp(-damping * dt)
	tilt += tiltVelocity * dt
	if (target - tilt).Magnitude < 0.002 and tiltVelocity.Magnitude < 0.002 then
		tilt = target
		tiltVelocity = Vector2.zero
	end
	local rot=tilt.X*2.1
	panel.Rotation=rot
	shadow.Rotation=rot*0.72
	panel.Position=UDim2.fromScale(0.5,0.5)+UDim2.fromOffset(tilt.X*3.5,tilt.Y*3.5)
	shadow.Position=UDim2.fromScale(0.5,0.5)+UDim2.fromOffset(9-tilt.X*12,11-tilt.Y*12)
	panelStroke.Transparency=0.5-math.clamp(tilt.Magnitude*0.1,0,0.12)
end)

local function progress(value:number)
	local p=math.clamp(value,0,100); percent.Text=tostring(p).."%"
	TweenService:Create(fill,TweenInfo.new(0.1,Enum.EasingStyle.Quad),{Size=UDim2.fromScale(p/100,1)}):Play()
end
task.spawn(function()
	for i=1,100 do progress(i); task.wait(0.012) end
	status.Text="Ready"; task.wait(0.18)
	for _,item in loading:GetDescendants() do
		if item:IsA("TextLabel") then TweenService:Create(item,TweenInfo.new(0.25),{TextTransparency=1}):Play()
		elseif item:IsA("Frame") then TweenService:Create(item,TweenInfo.new(0.25),{BackgroundTransparency=1}):Play()
		elseif item:IsA("UIStroke") then TweenService:Create(item,TweenInfo.new(0.25),{Transparency=1}):Play() end
	end
	task.wait(0.28); loading.Visible=false; wrapper.Visible=true
	TweenService:Create(group,TweenInfo.new(0.28),{GroupTransparency=0}):Play()
	TweenService:Create(scale,TweenInfo.new(0.38,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
end)

local env = getgenv and getgenv() or _G
env.ZothxUI = {
    pages = pages,
    refs = refs,
    details = detailFrames,
    selectTab = selectTab,
    buildCatalog = buildCatalog,
    exploitItems = exploitItems,
    bypassItems = bypassItems,
}
