-- UI/MainUI.lua : หน้าต่างหลัก BALL KUN HUB (Sidebar Layout) — PART 2
-- มี: Main Window • Header + Logo • ปุ่มย่อ/ปิด • ลากย้ายหน้าต่าง • ซ่อน/แสดง (ปุ่มวงกลมลอย + ฮอตคีย์)
-- ไม่มีระบบ Gameplay หน้าภายใน (ควบคุม/ระบบ/AI/ตั้งค่า) ใช้ตัวสร้างเดิม และสร้างเฉพาะหน้าที่เปิดเท่านั้น
local UIS = game:GetService("UserInputService")
local M = {}

local HEADER, SIDE, ORB = 46, 132, 58
local POP = 0.94 -- ขนาดตอนเริ่ม/จบแอนิเมชันซ่อน-แสดง

function M.Build(ctx)
	local C, T, S, Cfg, gui = ctx.C, ctx.Theme, ctx.State, ctx.Config, ctx.gui
	local Col = T.Colors
	local minimized, shown, closeArmed = false, true, false
	local popToken = 0
	local expH = S.Get("winH") or 360 -- ความสูงตอนขยาย (ใช้คำนวณตำแหน่งที่บันทึก)
	local iconId = C.Asset(Cfg.Assets.Icon)

	-- ===== หน้าต่างหลัก (พื้นหลังดำ ขอบเขียวบาง) =====
	local root = C.New("Frame", {
		Name = "Window", AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Col.Bg, BorderSizePixel = 0,
		ClipsDescendants = true, Position = UDim2.fromScale(S.Get("winX") or 0.5, 0.15), Size = UDim2.fromOffset(520, 360),
	}, gui)
	C.Round(root, 14); C.Stroke(root, true, 1.5, 0.35)
	local scale = C.New("UIScale", { Scale = S.Get("uiScale") or 1 }, root)

	-- ===== Header =====
	local header = C.New("Frame", { Name = "Header", Size = UDim2.new(1, 0, 0, HEADER), BackgroundTransparency = 1, BorderSizePixel = 0 }, root)
	local glow = C.New("Frame", { Name = "Glow", Size = UDim2.new(1, 0, 0, 2), BorderSizePixel = 0, ZIndex = 2 }, header)
	T.Bind(glow, "BackgroundColor3")
	C.New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1) }) }, glow)
	C.New("Frame", { Name = "Line", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Col.Line, BorderSizePixel = 0 }, header)

	-- พื้นที่จับลาก = ทั้งแถบ Header ยกเว้นปุ่มด้านขวา (โลโก้อยู่ข้างในจึงลากได้ด้วย)
	local dragZone = C.New("TextButton", { Name = "DragZone", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -84, 1, 0) }, header)

	-- ===== Logo: BALL KUN HUB =====
	local mark = C.New("Frame", { Name = "Mark", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Col.Panel, BorderSizePixel = 0 }, dragZone)
	C.Round(mark, 9); C.Stroke(mark, true, 1.5, 0.2)
	if iconId then
		local im = C.New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = iconId, ScaleType = Enum.ScaleType.Crop }, mark)
		C.Round(im, 9)
	else
		local bk = C.Label(mark, "BK", 12, { Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, Font = Enum.Font.GothamBlack })
		T.Bind(bk, "TextColor3")
	end
	local nameRow = C.New("Frame", { Name = "Name", BackgroundTransparency = 1, Position = UDim2.fromOffset(50, 6), Size = UDim2.new(1, -56, 0, 22) }, dragZone)
	C.New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, nameRow)
	local function word(txt, order)
		return C.Label(nameRow, txt, 17, { Font = Enum.Font.GothamBlack, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), TextWrapped = false, LayoutOrder = order, TextYAlignment = Enum.TextYAlignment.Center })
	end
	word("BALL KUN", 1)
	local hub = word("HUB", 2)
	T.Bind(hub, "TextColor3")
	C.Label(dragZone, "v" .. tostring(Cfg.Version or "?"), 10, { Position = UDim2.fromOffset(50, 27), Size = UDim2.new(1, -56, 0, 13), AutomaticSize = Enum.AutomaticSize.None, TextColor3 = Col.Sub, TextTruncate = Enum.TextTruncate.AtEnd })

	-- ===== ปุ่ม Minimize / Close =====
	local function hbtn(txt, x, isClose)
		local b = C.New("TextButton", { Text = txt, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Col.Text, BackgroundColor3 = Col.Panel, AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(34, 30) }, header)
		C.Round(b, 8)
		b.MouseEnter:Connect(function() C.Tween(b, { BackgroundColor3 = (isClose and closeArmed) and Col.Err or Col.Panel2 }, 0.1) end)
		b.MouseLeave:Connect(function() C.Tween(b, { BackgroundColor3 = (isClose and closeArmed) and Col.Err or Col.Panel }, 0.1) end)
		return b
	end
	local bClose, bMin = hbtn("×", -8, true), hbtn("–", -46, false)

	-- ===== Body: Sidebar | Content =====
	local body = C.New("Frame", { Name = "Body", Position = UDim2.fromOffset(0, HEADER), Size = UDim2.new(1, 0, 1, -HEADER), BackgroundTransparency = 1 }, root)
	local side = C.New("ScrollingFrame", { Name = "Sidebar", Size = UDim2.new(0, SIDE, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, body)
	C.New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, side)
	C.List(side, 6)
	C.New("Frame", { Name = "Divider", Position = UDim2.fromOffset(SIDE, 8), Size = UDim2.new(0, 1, 1, -16), BackgroundColor3 = Col.Line, BorderSizePixel = 0 }, body)
	local content = C.New("Frame", { Name = "Content", Position = UDim2.fromOffset(SIDE + 1, 0), Size = UDim2.new(1, -(SIDE + 1), 1, 0), BackgroundTransparency = 1, ClipsDescendants = true }, body)
	C.New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 4), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8) }, content)

	-- ===== หน้า (สร้างเมื่อเปิดครั้งแรกเท่านั้น) =====
	local pages, navBtns, current = {}, {}, nil
	local builders = {
		control = function(pg) ctx.Control.Build(pg, ctx) end,
		features = function(pg) ctx.Features.Build(pg, ctx) end,
		ai = function(pg) ctx.AIPage.Build(pg, ctx) end,
		settings = function(pg) ctx.SettingsUI.Build(pg, ctx) end,
	}
	local function refreshNav()
		for id, n in pairs(navBtns) do
			local sel = id == current
			n.btn.BackgroundTransparency = sel and 0 or 1
			n.bar.Visible = sel
			n.chip.BackgroundColor3 = sel and T.Accent or Col.Panel2
			n.glyph.TextColor3 = sel and Col.OnAccent or Col.Text
		end
	end
	local function getPage(item)
		if pages[item.id] then return pages[item.id] end
		local pg = C.New("ScrollingFrame", { Name = "Page_" .. item.id, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, BorderSizePixel = 0 }, content)
		T.Bind(pg, "ScrollBarImageColor3")
		C.List(pg, 8); C.New("UIPadding", { PaddingRight = UDim.new(0, 6) }, pg)
		local ok, err = false, "ยังไม่มีตัวสร้างหน้านี้"
		if builders[item.id] then ok, err = pcall(builders[item.id], pg) end
		if not ok then
			ctx.Logger.Error("สร้างหน้า " .. tostring(item.id) .. " ไม่สำเร็จ: " .. tostring(err))
			C.Label(pg, "เปิดหน้านี้ไม่สำเร็จ: " .. tostring(err), 12, { TextColor3 = Col.Err })
		end
		pages[item.id] = pg
		return pg
	end
	local function show(item)
		current = item.id
		for id, pg in pairs(pages) do pg.Visible = (id == item.id) end
		getPage(item).Visible = true
		refreshNav()
	end
	for idx, item in ipairs(Cfg.Menu) do
		local btn = C.New("TextButton", { Name = "Nav_" .. item.id, Text = "", AutoButtonColor = false, BackgroundColor3 = Col.Panel, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 42), LayoutOrder = idx }, side)
		C.Round(btn, 10)
		local bar = C.New("Frame", { Name = "Bar", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 20), BorderSizePixel = 0, Visible = false }, btn)
		T.Bind(bar, "BackgroundColor3"); C.Round(bar, 2)
		local chip = C.New("Frame", { Name = "Chip", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Col.Panel2, BorderSizePixel = 0 }, btn)
		C.Round(chip, 8)
		local glyph = C.Label(chip, tostring(item.glyph or "•"), 12, { Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, Font = Enum.Font.GothamBlack, TextWrapped = false })
		C.Label(btn, item.name, 13, { Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -50, 1, 0), AutomaticSize = Enum.AutomaticSize.None, Font = Enum.Font.GothamBold, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Center })
		btn.MouseEnter:Connect(function() if current ~= item.id then C.Tween(btn, { BackgroundTransparency = 0.55 }, 0.1) end end)
		btn.MouseLeave:Connect(function() if current ~= item.id then C.Tween(btn, { BackgroundTransparency = 1 }, 0.1) end end)
		btn.Activated:Connect(function() show(item) end)
		navBtns[item.id] = { btn = btn, bar = bar, chip = chip, glyph = glyph }
	end
	T.Listen(function() if root.Parent == nil then return false end; refreshNav() end)

	-- ===== ปุ่มวงกลมลอย (ซ่อน/แสดง) =====
	local float = C.New("ImageButton", { Name = "Orb", Size = UDim2.fromOffset(ORB, ORB), BackgroundColor3 = Col.Bg, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 60, Position = UDim2.fromOffset(12, 120) }, gui)
	if iconId then
		float.Image = iconId; float.ScaleType = Enum.ScaleType.Crop
	else
		local t = C.Label(float, "BK", 18, { Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, Font = Enum.Font.GothamBlack, ZIndex = 61 })
		T.Bind(t, "TextColor3")
	end
	C.Round(float, ORB / 2); C.Stroke(float, true, 3, 0)
	local function placeOrb(vw, vh)
		local ox, oy = S.Get("orbX"), S.Get("orbY")
		if ox and oy then
			float.Position = UDim2.fromOffset(math.clamp(ox * vw, 0, math.max(0, vw - ORB)), math.clamp(oy * vh, 0, math.max(0, vh - ORB)))
		else
			float.Position = UDim2.fromOffset(12, math.max(0, vh * 0.4))
		end
	end

	-- ===== ขนาด/ตำแหน่งหน้าต่าง (กันหลุดจอ) =====
	local function apply(animate)
		local vw, vh = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		if vw <= 0 or vh <= 0 then return end
		local sc = S.Get("uiScale") or 1
		local maxW, maxH = vw / sc - 16, vh / sc - 16
		local w = math.clamp(S.Get("winW") or 520, math.min(340, maxW), maxW)
		expH = math.clamp(S.Get("winH") or 360, math.min(240, maxH), maxH)
		local h = minimized and HEADER or expH
		body.Visible = not minimized
		bMin.Text = minimized and "+" or "–"
		local size = UDim2.fromOffset(w, h)
		if animate then C.Tween(root, { Size = size }, 0.16) else root.Size = size end
		local pw, ph = w * sc, h * sc
		local left = (S.Get("winX") or 0.5) * vw - pw / 2
		local top = (S.Get("winY") or 0.5) * vh - expH * sc / 2
		left = math.clamp(left, 0, math.max(0, vw - pw))
		top = math.clamp(top, 0, math.max(0, vh - ph))
		root.Position = UDim2.fromScale((left + pw / 2) / vw, top / vh)
		placeOrb(vw, vh)
	end

	-- ===== ซ่อน / แสดง =====
	local function setShown(v)
		if v == shown then return end
		shown = v
		popToken = popToken + 1
		local my = popToken
		local base = S.Get("uiScale") or 1
		if v then
			root.Visible = true
			scale.Scale = base * POP
			C.Tween(scale, { Scale = base }, 0.16)
		else
			C.Tween(scale, { Scale = base * POP }, 0.12)
			task.delay(0.14, function()
				if popToken == my and not shown then root.Visible = false; scale.Scale = base end
			end)
		end
	end

	-- ===== ลากย้ายหน้าต่าง (จับที่ Header) =====
	local dragLeft, dragTop, curLeft, curTop
	C.Drag(dragZone, function()
		dragLeft, dragTop = root.AbsolutePosition.X, root.AbsolutePosition.Y
		curLeft, curTop = nil, nil
	end, function(dx, dy)
		local vw, vh = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		if vw <= 0 or vh <= 0 then return end
		local pw, ph = root.AbsoluteSize.X, root.AbsoluteSize.Y
		curLeft = math.clamp(dragLeft + dx, 0, math.max(0, vw - pw))
		curTop = math.clamp(dragTop + dy, 0, math.max(0, vh - ph))
		root.Position = UDim2.fromScale((curLeft + pw / 2) / vw, curTop / vh)
	end, function(moved)
		if not (moved and curLeft) then return end
		local vw, vh = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		if vw <= 0 or vh <= 0 then return end
		-- บันทึกเป็นกึ่งกลางแนวนอน + กึ่งกลางของหน้าต่างตอนขยาย (ย่อ/ขยายแล้วไม่ขยับ)
		S.Set("winX", (curLeft + root.AbsoluteSize.X / 2) / vw)
		S.Set("winY", (curTop + expH * (S.Get("uiScale") or 1) / 2) / vh)
	end)

	-- ===== ลากปุ่มวงกลม: ลาก = ย้าย / แตะ = ซ่อน-แสดง =====
	local orbFrom
	C.Drag(float, function() orbFrom = float.AbsolutePosition end, function(dx, dy)
		local vw, vh = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		float.Position = UDim2.fromOffset(math.clamp(orbFrom.X + dx, 0, math.max(0, vw - ORB)), math.clamp(orbFrom.Y + dy, 0, math.max(0, vh - ORB)))
	end, function(moved)
		if moved then
			local vw, vh = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
			if vw > 0 and vh > 0 then
				S.Set("orbX", float.AbsolutePosition.X / vw); S.Set("orbY", float.AbsolutePosition.Y / vh)
				placeOrb(vw, vh)
			end
		else
			setShown(not shown)
		end
	end)

	-- ===== ปุ่ม Minimize / Close =====
	bMin.Activated:Connect(function() minimized = not minimized; apply(true) end)
	bClose.Activated:Connect(function()
		if not closeArmed then
			closeArmed = true
			bClose.BackgroundColor3 = Col.Err
			ctx.Notify("warn", "แตะ × อีกครั้งเพื่อปิดสคริปต์ (ถ้าแค่ซ่อน แตะปุ่มวงกลม)")
			task.delay(3, function()
				closeArmed = false
				if bClose.Parent then bClose.BackgroundColor3 = Col.Panel end
			end)
		else
			local ok, err = pcall(ctx.Unload)
			if not ok then ctx.Logger.Error("ปิดสคริปต์ไม่สำเร็จ: " .. tostring(err)) end
		end
	end)

	-- ฮอตคีย์ (PC)
	ctx.Maid:Add(UIS.InputBegan:Connect(function(i, gp)
		if gp or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if i.KeyCode.Name == S.Get("hotkey") then setShown(not shown) end
	end))

	-- ===== ตั้งค่า/ธีม =====
	local function applyAccent()
		for _, a in ipairs(Cfg.Accents) do if a.id == S.Get("accent") then T.SetAccent(a.color) end end
	end
	ctx.Maid:Add(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() apply(false) end))
	ctx.Maid:Add(ctx.Events.Get("Setting"):Connect(function(key)
		if key == "accent" or key == "*" then applyAccent() end
		if key == "uiScale" or key == "winW" or key == "winH" or key == "*" then
			scale.Scale = S.Get("uiScale") or 1
			apply(false)
		end
	end))

	applyAccent(); apply(false); show(Cfg.Menu[1])
	ctx.Notify("info", "แตะปุ่มวงกลมเพื่อซ่อน/แสดงหน้าต่าง ลากที่แถบด้านบนเพื่อย้าย")
	return { Root = root, Float = float, Show = function() setShown(true) end, Hide = function() setShown(false) end }
end
return M
