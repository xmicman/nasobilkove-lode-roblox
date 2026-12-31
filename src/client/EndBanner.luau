--!strict
-- Velký nápis na konci partie nahoře ve volné části obrazovky: výsledek, počet výstřelů a odměny.
-- Při výhře padají konfety. Jen vzhled na klientovi, výsledek přijde ze serveru.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local FindBadges = require(Shared:WaitForChild("FindBadges"))
local BadgeView = require(script.Parent.BadgeView)
local UiTheme = require(script.Parent.UiTheme)

local WIN_COLOR = UiTheme.COLORS.win
local CALM_COLOR = UiTheme.COLORS.calm
local CONFETTI_COLORS = UiTheme.CONFETTI
local CONFETTI_COUNT = 40
local MAX_WIDTH = 560 -- body
local MAX_HEIGHT = 120 -- body
local MAX_HEIGHT_REWARDS = 175 -- body, s řádkem odměn
local HEIGHT_SHARE = 0.2 -- nejvýš tolik výšky obrazovky
local HEIGHT_SHARE_REWARDS = 0.32
local MARGIN = 8 -- body od horního okraje volné plochy
local BADGE_SIZE = 36 -- odznaky nových objevů pod kartou
local BADGE_SIZE_SMALL = 28 -- na nízké obrazovce (telefon)
local SMALL_SCREEN = 500 -- body výšky, od kdy je obrazovka nízká
local BADGE_GAP = 6

type Fields = {
	gui: ScreenGui,
	card: Frame,
	title: TextLabel,
	detail: TextLabel,
	rewards: TextLabel,
	hasRewards: boolean,
	badges: Frame, -- řada odznaků nových objevů pod kartou
	badgeCount: number,
	scale: UIScale,
	confetti: Frame,
	visible: boolean,
	generation: number,
}

local EndBanner = {}
EndBanner.__index = EndBanner

export type EndBanner = typeof(setmetatable({} :: Fields, EndBanner))

function EndBanner.new(): EndBanner
	local gui = Instance.new("ScreenGui")
	gui.Name = "NasobilkoveLodeKonec"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 6 -- nad BoardFlat
	gui.Enabled = false

	local confetti = Instance.new("Frame")
	confetti.Name = "Konfety"
	confetti.BackgroundTransparency = 1
	confetti.Size = UDim2.fromScale(1, 1)
	confetti.ClipsDescendants = true
	confetti.Parent = gui

	local card = Instance.new("Frame")
	card.Name = "Karta"
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = card
	-- Okno ve stylu Robloxu, obrys v barvě výsledku (nastaví show).
	UiTheme.window(card)
	local scale = Instance.new("UIScale")
	scale.Parent = card

	local title = Instance.new("TextLabel")
	title.Name = "Vysledek"
	title.BackgroundTransparency = 1
	title.FontFace = UiTheme.FONT
	title.TextScaled = true
	UiTheme.outline(title, 3)
	title.Position = UDim2.fromScale(0.05, 0.06)
	title.Size = UDim2.fromScale(0.9, 0.58)
	title.Parent = card

	local detail = Instance.new("TextLabel")
	detail.Name = "Vystrely"
	detail.BackgroundTransparency = 1
	detail.FontFace = UiTheme.FONT_TEXT
	detail.TextColor3 = UiTheme.COLORS.text
	detail.TextScaled = true
	UiTheme.outline(detail)
	detail.Position = UDim2.fromScale(0.05, 0.66)
	detail.Size = UDim2.fromScale(0.9, 0.26)
	detail.Parent = card
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 22
	limit.Parent = detail

	-- Co hráč v partii získal: mince, nové karty, objevy, denní úkol. Na úzké obrazovce se zalomí.
	local rewards = Instance.new("TextLabel")
	rewards.Name = "Odmeny"
	rewards.BackgroundTransparency = 1
	rewards.FontFace = UiTheme.FONT_TEXT
	rewards.TextColor3 = WIN_COLOR
	UiTheme.outline(rewards, 1)
	rewards.TextScaled = true
	rewards.TextWrapped = true
	rewards.Visible = false
	rewards.Parent = card
	local rewardsLimit = Instance.new("UITextSizeConstraint")
	rewardsLimit.MaxTextSize = 20
	rewardsLimit.Parent = rewards

	-- Odznaky nových objevů: řada pod kartou, uprostřed.
	local badges = Instance.new("Frame")
	badges.Name = "Odznaky"
	badges.BackgroundTransparency = 1
	badges.AnchorPoint = Vector2.new(0.5, 0)
	badges.Visible = false
	badges.Parent = gui
	local badgeList = Instance.new("UIListLayout")
	badgeList.FillDirection = Enum.FillDirection.Horizontal
	badgeList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	badgeList.Padding = UDim.new(0, BADGE_GAP)
	badgeList.SortOrder = Enum.SortOrder.LayoutOrder
	badgeList.Parent = badges

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local self: Fields = {
		gui = gui,
		card = card,
		title = title,
		detail = detail,
		rewards = rewards,
		hasRewards = false,
		badges = badges,
		badgeCount = 0,
		scale = scale,
		confetti = confetti,
		visible = false,
		generation = 0,
	}
	return setmetatable(self, EndBanner)
end

-- Výška karty jako díl výšky obrazovky, aby kamera mohla moře posunout pod ni.
function EndBanner.share(self: EndBanner): number
	if not self.visible then
		return 0
	end
	local viewport = workspace.CurrentCamera.ViewportSize
	local badges = if self.badgeCount > 0 then self:_badgeSize(viewport) + BADGE_GAP else 0
	return (self:_height(viewport) + badges + 2 * MARGIN) / viewport.Y
end

function EndBanner._badgeSize(_self: EndBanner, viewport: Vector2): number
	return if viewport.Y < SMALL_SCREEN then BADGE_SIZE_SMALL else BADGE_SIZE
end

function EndBanner._height(self: EndBanner, viewport: Vector2): number
	if self.hasRewards then
		return math.min(MAX_HEIGHT_REWARDS, viewport.Y * HEIGHT_SHARE_REWARDS)
	end
	return math.min(MAX_HEIGHT, viewport.Y * HEIGHT_SHARE)
end

-- Umístí kartu nahoru doprostřed volné plochy (díly obrazovky jako BoardFlat.freeRect).
function EndBanner.place(self: EndBanner, free: { x0: number, y0: number, x1: number, y1: number })
	local viewport = workspace.CurrentCamera.ViewportSize
	local freeW = (free.x1 - free.x0) * viewport.X
	local w = math.min(MAX_WIDTH, freeW * 0.92)
	local h = self:_height(viewport)
	self.card.Size = UDim2.fromOffset(w, h)
	self.card.Position = UDim2.new((free.x0 + free.x1) / 2, 0, free.y0, MARGIN)
	local size = self:_badgeSize(viewport)
	self.badges.Size = UDim2.fromOffset(w, size)
	self.badges.Position = UDim2.new((free.x0 + free.x1) / 2, 0, free.y0, MARGIN + h + BADGE_GAP)
	for _, child in self.badges:GetChildren() do
		if child:IsA("Frame") then
			child.Size = UDim2.fromOffset(size, size)
		end
	end
end

local function dropConfetti(self: EndBanner, generation: number)
	local seconds = Config.CONFETTI_SECONDS
	for i = 1, CONFETTI_COUNT do
		local bit = Instance.new("Frame")
		bit.BorderSizePixel = 0
		bit.BackgroundColor3 = CONFETTI_COLORS[(i - 1) % #CONFETTI_COLORS + 1]
		local s = 8 + math.random() * 8
		bit.Size = UDim2.fromOffset(s, s * 0.6)
		local x = math.random()
		bit.Position = UDim2.fromScale(x, 0) - UDim2.fromOffset(0, 20)
		bit.Rotation = math.random() * 360
		bit.Parent = self.confetti
		local delayTime = math.random() * seconds * 0.5
		local fall = seconds - delayTime
		task.delay(delayTime, function()
			if self.generation ~= generation or not bit.Parent then
				return
			end
			TweenService:Create(bit, TweenInfo.new(fall, Enum.EasingStyle.Linear), {
				Position = UDim2.new(x + (math.random() - 0.5) * 0.15, 0, 1, 20),
				Rotation = bit.Rotation + (math.random() - 0.5) * 720,
			}):Play()
		end)
		task.delay(seconds + 0.1, function()
			bit:Destroy()
		end)
	end
end

-- Ukáže výsledek. rewards: řádek s odměnami, "" = bez něj. finds: nové objevy (FindBadges.list).
-- animate: vyskočení a při výhře konfety (ne při „méně efektů“).
function EndBanner.show(
	self: EndBanner,
	won: boolean,
	title: string,
	detail: string,
	rewards: string,
	animate: boolean,
	finds: { string }?
)
	self.generation += 1
	for _, child in self.badges:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	local list = finds or {}
	self.badgeCount = #list
	self.badges.Visible = #list > 0
	for i, id in list do
		local box = Instance.new("Frame")
		box.Name = id
		box.LayoutOrder = i
		box.BackgroundTransparency = 1
		box.Size = UDim2.fromOffset(BADGE_SIZE, BADGE_SIZE)
		box.Parent = self.badges
		BadgeView.draw(box, FindBadges.badge(id, true))
	end
	self.visible = true
	self.gui.Enabled = true
	self.hasRewards = rewards ~= ""
	self.rewards.Text = rewards
	self.rewards.Visible = self.hasRewards
	if self.hasRewards then
		self.title.Position, self.title.Size = UDim2.fromScale(0.05, 0.04), UDim2.fromScale(0.9, 0.4)
		self.detail.Position, self.detail.Size = UDim2.fromScale(0.05, 0.45), UDim2.fromScale(0.9, 0.17)
		self.rewards.Position, self.rewards.Size = UDim2.fromScale(0.05, 0.64), UDim2.fromScale(0.9, 0.32)
	else
		self.title.Position, self.title.Size = UDim2.fromScale(0.05, 0.06), UDim2.fromScale(0.9, 0.58)
		self.detail.Position, self.detail.Size = UDim2.fromScale(0.05, 0.66), UDim2.fromScale(0.9, 0.26)
	end
	self.title.Text = title
	self.title.TextColor3 = if won then WIN_COLOR else CALM_COLOR
	self.detail.Text = detail
	local stroke = self.card:FindFirstChild("Okraj") :: UIStroke?
	if stroke then
		stroke.Color = if won then WIN_COLOR else CALM_COLOR
	end
	if animate then
		self.scale.Scale = 0.4
		TweenService:Create(self.scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			:Play()
		if won then
			dropConfetti(self, self.generation)
		end
	else
		self.scale.Scale = 1
	end
end

-- Po změně jazyka: jen texty, bez animace a konfet.
function EndBanner.setTexts(self: EndBanner, title: string, detail: string, rewards: string)
	if not self.visible then
		return
	end
	self.title.Text = title
	self.detail.Text = detail
	self.rewards.Text = rewards
end

function EndBanner.hide(self: EndBanner)
	if not self.visible then
		return
	end
	self.generation += 1
	self.visible = false
	self.gui.Enabled = false
	self.confetti:ClearAllChildren()
end

function EndBanner.destroy(self: EndBanner)
	self.generation += 1
	self.visible = false
	self.gui:Destroy()
end

return EndBanner
