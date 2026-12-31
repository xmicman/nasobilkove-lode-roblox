--!strict
-- Detail karty z alba (zadání srozumitelne-album). Získaná karta: číslo, vzácnost, malá tabulka
-- 10 × 10 s vyznačenými políčky, věta o počtu míst a příklady, každý zvlášť. Nezískaná karta:
-- jen šedé číslo a výzva k zásahu. Zavře se křížkem i klepnutím mimo okno.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MathUtils = require(Shared:WaitForChild("MathUtils"))
local Texts = require(script.Parent.Texts)
local UiTheme = require(script.Parent.UiTheme)

local C = UiTheme.COLORS
local INK = C.outline -- tmavý text na kartě v barvě vzácnosti
local WHITE = C.text
local LOCKED = C.locked
local LOCKED_TEXT = C.lockedText
local MUTED = C.tableCell
local FONT_BIG = UiTheme.FONT
local FONT_TEXT = UiTheme.FONT_TEXT

local SIZE = 10
local CLOSE = 44 -- křížek aspoň 44 × 44
local PAD = 12

type Fields = {
	gui: ScreenGui,
	panel: TextButton,
	content: Frame,
	number: number?,
	owned: boolean,
	colors: { [string]: Color3 },
}

local CardDetail = {}
CardDetail.__index = CardDetail

export type CardDetail = typeof(setmetatable({} :: Fields, CardDetail))

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function text(parent: Instance, name: string, value: string, font: Font, color: Color3, max: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Text = value
	l.FontFace = font
	l.TextColor3 = color
	l.TextScaled = true
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	if color ~= INK then
		UiTheme.outline(l)
	end
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = max
	c.MinTextSize = 8
	c.Parent = l
	return l
end

-- colors: barvy vzácností z alba, ať detail sedí s legendou.
function CardDetail.new(displayOrder: number, colors: { [string]: Color3 }): CardDetail
	local gui = Instance.new("ScreenGui")
	gui.Name = "NasobilkoveLodeKarta"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = displayOrder
	gui.Enabled = false

	-- Pozadí přes celou obrazovku: klepnutí mimo okno ho zavře.
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Pozadi"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Size = UDim2.fromScale(1, 1)
	UiTheme.backdrop(backdrop)
	backdrop.Parent = gui

	-- Okno je tlačítko bez akce, aby klepnutí do něj nedošlo k pozadí.
	local panel = Instance.new("TextButton")
	panel.Name = "Okno"
	panel.Text = ""
	panel.AutoButtonColor = false
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Parent = gui
	corner(panel, 18)
	UiTheme.window(panel)

	local content = Instance.new("Frame")
	content.Name = "Obsah"
	content.BackgroundTransparency = 1
	content.Size = UDim2.fromScale(1, 1)
	content.Parent = panel

	local close = UiTheme.button(nil, "Zavrit", "×", "exit", 40)
	local closePad = UiTheme.caption(close):FindFirstChildOfClass("UIPadding") :: UIPadding
	closePad.PaddingTop, closePad.PaddingBottom = UDim.new(0, 0), UDim.new(0, 2)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -8, 0, 8)
	close.Size = UDim2.fromOffset(CLOSE, CLOSE)
	UiTheme.setZIndex(close, 5)
	close.Parent = panel

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local self: Fields = { gui = gui, panel = panel, content = content, number = nil, owned = false, colors = colors }
	local view = setmetatable(self, CardDetail)
	backdrop.Activated:Connect(function()
		view:close()
	end)
	close.Activated:Connect(function()
		view:close()
	end)
	-- Otočení telefonu: otevřený detail se poskládá znovu.
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		local n = view.number
		if n and view:isOpen() then
			view:show(n, view.owned)
		end
	end)
	return view
end

function CardDetail.isOpen(self: CardDetail): boolean
	return self.gui.Enabled
end

-- Po změně jazyka: otevřený detail se složí znovu.
function CardDetail.relabel(self: CardDetail)
	local n = self.number
	if n and self:isOpen() then
		self:show(n, self.owned)
	end
end

function CardDetail.close(self: CardDetail)
	self.gui.Enabled = false
	self.number = nil
end

-- Malá tabulka 10 × 10 s čísly řádků a sloupců, políčka čísla n v barvě vzácnosti.
local function drawTable(parent: Instance, n: number, color: Color3, side: number)
	local box = Instance.new("Frame")
	box.Name = "Tabulka"
	box.BackgroundTransparency = 1
	box.Size = UDim2.fromOffset(side, side)
	box.Parent = parent
	local marked: { [string]: boolean } = {}
	for _, key in MathUtils.cellsFor(n) do
		marked[key] = true
	end
	local step = side / (SIZE + 1)
	local gap = if step >= 20 then 2 else 1
	for r = 0, SIZE do
		for c = 0, SIZE do
			if r == 0 and c == 0 then
				continue
			end
			local header = r == 0 or c == 0
			local key = MathUtils.key(r, c)
			local cell: GuiObject
			if header then
				cell = text(box, `Hlavicka_{r}_{c}`, tostring(if r == 0 then c else r), FONT_BIG, WHITE, 16)
				local l = cell :: TextLabel
				l.TextXAlignment = Enum.TextXAlignment.Center
			elseif marked[key] then
				cell = text(box, `Policko_{r}_{c}`, tostring(n), FONT_BIG, INK, 16)
				local l = cell :: TextLabel
				l.TextXAlignment = Enum.TextXAlignment.Center
				l.BackgroundTransparency = 0
				l.BackgroundColor3 = color
				corner(l, 4)
			else
				local f = Instance.new("Frame")
				f.Name = `Policko_{r}_{c}`
				f.BackgroundColor3 = MUTED
				f.BorderSizePixel = 0
				f.Parent = box
				corner(f, 3)
				cell = f
			end
			cell.Position = UDim2.fromOffset(math.floor(c * step), math.floor(r * step))
			cell.Size = UDim2.fromOffset(math.floor(step) - gap, math.floor(step) - gap)
		end
	end
	return box
end

-- Otevře detail karty n. owned: hráč kartu má.
function CardDetail.show(self: CardDetail, n: number, owned: boolean)
	self.number = n
	self.owned = owned
	self.content:ClearAllChildren()
	local viewport = Workspace.CurrentCamera.ViewportSize
	local wide = viewport.X >= viewport.Y
	local content = self.content

	if not owned then
		-- Nezískaná: jen šedé číslo a výzva, žádná vzácnost ani políčka.
		local w = math.min(420, viewport.X * 0.9)
		local h = math.min(230, viewport.Y * 0.8)
		self.panel.Size = UDim2.fromOffset(w, h)
		local num = text(content, "Cislo", tostring(n), FONT_BIG, LOCKED_TEXT, 72)
		num.TextXAlignment = Enum.TextXAlignment.Center
		num.BackgroundTransparency = 0
		num.BackgroundColor3 = LOCKED
		num.Size = UDim2.fromOffset(110, 90)
		num.Position = UDim2.new(0.5, -55, 0, PAD + 10)
		corner(num, 12)
		local why = text(content, "Vyzva", Texts.cardLocked(n), FONT_TEXT, WHITE, 22)
		why.TextXAlignment = Enum.TextXAlignment.Center
		why.Position = UDim2.fromOffset(PAD, PAD + 110)
		why.Size = UDim2.new(1, -PAD * 2, 1, -PAD * 2 - 110)
		self.gui.Enabled = true
		return
	end

	local rarity = MathUtils.rarity(n)
	local cells = MathUtils.cellsFor(n)
	local color = self.colors[rarity] or WHITE
	local w, h
	if wide then
		w = math.min(600, viewport.X * 0.92)
		h = math.min(360, viewport.Y * 0.88)
	else
		w = math.min(380, viewport.X * 0.92)
		h = math.min(640, viewport.Y * 0.86)
	end
	self.panel.Size = UDim2.fromOffset(w, h)

	-- Nahoře velké číslo a štítek vzácnosti.
	local headH = 48
	local num = text(content, "Cislo", tostring(n), FONT_BIG, INK, 40)
	num.TextXAlignment = Enum.TextXAlignment.Center
	num.BackgroundTransparency = 0
	num.BackgroundColor3 = color
	num.Position = UDim2.fromOffset(PAD, PAD)
	num.Size = UDim2.fromOffset(72, headH)
	corner(num, 10)
	local tag = text(content, "Vzacnost", Texts.RARITY[rarity] or "", FONT_BIG, color, 26)
	tag.Position = UDim2.fromOffset(PAD + 72 + 12, PAD)
	tag.Size = UDim2.new(1, -(PAD + 72 + 12) - CLOSE - 16, 0, headH)

	local top = PAD + headH + 10
	local tableSide, textX, textY, textW
	if wide then
		tableSide = math.floor(math.min(h - top - PAD, w * 0.5))
		textX, textY = PAD + tableSide + 14, top
		textW = w - textX - PAD
	else
		tableSide = math.floor(math.min(w - PAD * 2, (h - top - PAD) * 0.6))
		textX, textY = PAD, top + tableSide + 10
		textW = w - PAD * 2
	end
	local grid = drawTable(content, n, color, tableSide)
	grid.Position = UDim2.fromOffset(PAD, top)

	-- Věta a pod ní příklady, každý zvlášť (nikdy dvě „=“).
	local whyH = if wide then 72 else 52
	local why = text(content, "Proc", Texts.cardWhy(n, #cells, rarity), FONT_TEXT, WHITE, 22)
	why.Position = UDim2.fromOffset(textX, textY)
	why.Size = UDim2.fromOffset(textW, whyH)
	local hint = text(content, "Priklady", Texts.CARD_EXAMPLES, FONT_TEXT, LOCKED_TEXT, 16)
	hint.Position = UDim2.fromOffset(textX, textY + whyH + 6)
	hint.Size = UDim2.fromOffset(textW, 20)
	local perRow = 2
	local chipGap = 8
	local chipW = math.floor((textW - chipGap * (perRow - 1)) / perRow)
	local chipH = 38
	for i, key in cells do
		local a, b = MathUtils.pair(key)
		local chip = text(content, `Priklad{i}`, Texts.cardExample(a, b), FONT_BIG, INK, 24)
		chip.TextXAlignment = Enum.TextXAlignment.Center
		chip.TextColor3 = WHITE
		UiTheme.fill(chip, "helper")
		UiTheme.outline(chip)
		local col = (i - 1) % perRow
		local row = (i - 1) // perRow
		chip.Position = UDim2.fromOffset(textX + col * (chipW + chipGap), textY + whyH + 32 + row * (chipH + chipGap))
		chip.Size = UDim2.fromOffset(chipW, chipH)
		corner(chip, 10)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
		pad.Parent = chip
	end
	self.gui.Enabled = true
end

return CardDetail
