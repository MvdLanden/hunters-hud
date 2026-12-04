-- Hunter's HUD (Rotwood)
--
-- Shows above your character's head:
--   * Greatsword (internally: "cleaver"): the meter you fill with light attacks as
--     separate pips, the heavy combo level ("LV 2"), which pips your next
--     heavy consumes, and "PERFECT!" on a perfect guard.
--   * Cannon: your shots as pips (focus shots cyan, mines purple), "RELOAD" when
--     you are empty, a timing bar for the perfect timing from plant (reload,
--     shockwave, mortar, backfire) and a countdown bar when overheated.
--   * Bow: a timing bar while you draw the arrow, with the focus zone marked.
--   * Striker (internally: "shotput"): your balls as pips, the focus window after
--     catching, and your juggle counter.
--   * Hammer: a charge bar for the charged heavy, and your spins as pips.
--
-- Installation:
--   1. Put this file in %APPDATA%\Klei\Rotwood\steam-<id>\ (next to client_log.txt).
--   2. Steam > Rotwood > Properties > Launch Options:  -enable_customcommands
--
-- Errors end up in client_log.txt (search for "WeaponOverhead").

local CONFIG = {
	Y_OFFSET = 405,          -- height of the pips above your character's feet
	PIP_W = 44,              -- width of a pip
	PIP_H = 22,              -- height of a pip
	PIP_GAP = 8,             -- space between pips
	PIP_BORDER = 4,          -- thickness of the dark border
	MAX_TOTAL_W = 520,       -- with many pips they get narrower so the row never gets wider than this
	STACK_GAP = 6,           -- space between the rows; everything is stacked around the pips automatically
	STACK_ROOM = 45,         -- room below the pips before the whole display moves up, away from your character
	LEVEL_FONT_SIZE = 84,    -- text above the pips ("LV 2", "RELOAD")
	FLASH_FONT_SIZE = 72,    -- second text line ("PERFECT!" on a guard)
	TIMER_H = 14,            -- height of the countdown bar
	TIMING_H = 22,           -- height of the timing bar
	TIMING_MIN_W = 320,      -- minimum width of the timing bar
	RESULT_TIME = 0.7,       -- how long PERFECT! / FOCUS! / TOO EARLY / TOO LATE stays on screen
	HITCOUNTER_PUSH_UP = 110, -- move the hit counter up so it does not overlap
	HIDE_LEVEL_IN_HITCOUNTER = true, -- remove the small "LV" next to the damage numbers

	-- Fade when you do nothing for a while
	IDLE_FADE = true,
	IDLE_DELAY = 4,          -- seconds without action before it fades
	IDLE_ALPHA = 0.25,       -- how visible it still is then (0 = invisible, 1 = fully visible)
	IDLE_FADE_TIME = 0.6,    -- how long the fade takes

	-- Combo list in the pause screen (all weapons)
	SHOW_COMBO_LIST = true,
	COMBO_WIDTH = 1100,      -- text width
	COMBO_FONT_SIZE = 40,
	COMBO_SCALE = 1,         -- scale the whole panel up/down (it shrinks by itself when it does not fit)
	COMBO_X = 0,             -- shift right (+) from the left edge of the Close button
	COMBO_Y = 30,            -- space between the panel and the buttons below it
	COMBO_BG_ALPHA = 0.8,    -- darkness of the background

	-- All weapons (your own character only)
	SHOW_DODGE = true,       -- small bar for your invincible frames during a dodge + text on a perfect dodge
	DODGE_BAR_W = 160,
	DODGE_BAR_H = 8,
	DODGE_TEXT = "DODGED!",
	SHOW_LOW_HEALTH = true,  -- red blinking glow behind the pips at low health

	-- Skills (all weapons, your own character only): a row at the very bottom
	SHOW_SKILL_STOCKS = true, -- orange pips for skills with Stocks (Fan of Gnarlics, Gourdo, Crystroll, Grimhollow)
	SHOW_SKILL_TIMERS = true, -- bar: green drains while a skill/power is active, red fills during cooldown
	SHOW_SKILL_READY = true,  -- text above the meter when your skill has primed your next attack
	SHOW_SKILL_CHARGE = true, -- charge bar while you hold a charge skill (full = maximum; green = Focus/strongest version)
	SHOW_GREATSWORD_VARIANTS = true, -- Berserk (purple: damage until Berserk, green: remaining time), Sword Plant traps, extra Meter from guards
	GUARD_METER_TEXT = "HEAVY +%d",
	SKILL_PIP_W = 26,
	SKILL_PIP_H = 12,
	SKILL_PIP_GAP = 6,
	SKILL_BAR_W = 200,
	SKILL_BAR_H = 10,
	SKILL_FONT_SIZE = 40,
	READY_TEXT = "PRIMED",

	-- Greatsword
	ENABLE_GREATSWORD = true,
	SHOW_HEAVY_COST = true,  -- color the pips your next heavy consumes lighter
	SHOW_GUARD_FEEDBACK = true,
	FULL_METER_FLASH = true, -- flash when the meter fills up
	SHOW_MOVE_NAMES = true,  -- show the attack name below the pips when you perform it (applies to all weapons)
	MOVE_FONT_SIZE = 52,
	MOVE_TIME = 0.9,         -- how long the name stays on screen
	ONLY_LOCAL_PLAYERS = true, -- false = also show the greatsword pips of other players in co-op

	-- Cannon
	ENABLE_CANNON = true,
	SHOW_FOCUS_SHOTS = true, -- color focus shots cyan in advance
	SHOW_MINES = true,       -- show shots that are tied up in mines as purple
	SHOW_RELOAD_TIMING = true, -- timing bar as soon as you plant the cannon
	TIMING_LATE_FRAMES = 6,  -- how many "too late" animation frames are still shown after the green zone

	-- Bow
	ENABLE_BOW = true,
	SHOW_HYPERSHOT = true,   -- bar for the Hypershot skill: drains during rapid fire, then fills during cooldown
	SHOW_SKILLSHOT = true,   -- pips for the extra arrows after a bullseye (Skillshot power)
	STRONG_GOAL_POWERS = true, -- with Volley Shot / Groundbreaker "strong" is the green zone instead of focus

	-- Striker
	ENABLE_STRIKER = true,
	SHOW_JUGGLE_COUNT = true,

	-- Hammer
	ENABLE_HAMMER = true,

	RELOAD_TEXT = "RELOAD",
	FAST_TEXT = "FAST!",
	PERFECT_TEXT = "PERFECT!",
	FOCUS_TEXT = "FOCUS!",
	STRONG_TEXT = "STRONG",
	CHARGED_TEXT = "CHARGED!",
	EARLY_TEXT = "TOO EARLY",
	LATE_TEXT = "TOO LATE",

	SHOW_IN_TOWN = true,
}

-- Name shown on the options button and dialog in the pause screen.
local MOD_NAME = "Hunter's HUD"

local function Log(...)
	print("[WeaponOverhead]", ...)
end

local ok, err = xpcall(function()
	local Widget = require("widgets/widget")
	local Image = require("widgets/image")
	local Text = require("widgets/text")
	local easing = require("util.easing")
	-- Same require paths as the game itself uses, so we patch the same class.
	local PlayerHud = require("screens.playerhud")
	local HitCounter = require("widgets/ftf/hitcounter")

	if PlayerHud._weapon_overhead_patched then
		return
	end
	PlayerHud._weapon_overhead_patched = true

	local COLOR_EMPTY = { 0.12, 0.12, 0.14, 0.85 }
	local COLOR_BORDER = { 0, 0, 0, 0.9 }
	local COLOR_FOCUS = UICOLORS.ATK_FOCUS          -- cyan
	local COLOR_FOCUS_BRIGHT = { 0.86, 1, 1, 1 }    -- almost white: will be consumed by your next heavy
	local COLOR_FOCUS_DIM = { 0.26, 0.58, 0.62, 1 } -- not enough meter for a focus heavy
	local COLOR_FULL = { 1, 0.80, 0.30, 1 }         -- gold
	local COLOR_FULL_BRIGHT = { 1, 0.95, 0.70, 1 }
	local COLOR_AMMO = { 1, 0.93, 0.82, 1 }         -- off-white
	local COLOR_MINE = { 0.72, 0.42, 1, 1 }         -- purple
	local COLOR_WARN = { 1, 0.35, 0.25, 1 }         -- red
	local COLOR_GOOD = { 0.35, 1, 0.45, 1 }         -- green
	local COLOR_ZONE_DIM = { 0.15, 0.55, 0.22, 1 }
	local COLOR_AMBER = { 1, 0.72, 0.25, 1 }        -- orange: second zone
	local COLOR_AMBER_DIM = { 0.55, 0.38, 0.12, 1 }
	local COLOR_TRACK = { 0.32, 0.32, 0.36, 0.95 }
	local COLOR_WHITE = { 1, 1, 1, 1 }

	local MODE_CLEAVER = "cleaver"
	local MODE_CANNON = "cannon"
	local MODE_BOW = "bow"
	local MODE_SHOTPUT = "shotput"
	local MODE_HAMMER = "hammer"
	local MODE_GENERIC = "generic" -- weapon without its own display: only dodge and low health

	local PLANT_STATES = {
		cannon_plant_pre = true,
		blast_TO_plant = true,
		cannon_plant_hold = true,
	}

	-- Bow: in all these states the draw builds up (see stategraphs/sg_player_bow.lua)
	local BOW_HOLD_STATES = {
		light_attack_hold = true,
		rolling_light_attack_hold = true,
		fading_light_attack_hold = true,
		heavy_attack_hold = true,
	}
	local BOW_FRAMES_FOCUS = 10   -- HOLD_FRAMES_FOCUS
	local BOW_FRAMES_STRONG = 15  -- HOLD_FRAMES_STRONG
	local BOW_FRAMES_RELEASE = 20 -- HOLD_FRAMES_RELEASE

	-- Hammer: charged heavy (see stategraphs/sg_player_hammer.lua)
	local HAMMER_CHARGE_STATES = {
		heavy_overhead_slam_pre = true,
		reverse_heavy_attack_pre = true,
	}
	local HAMMER_SWING_STATES = {
		heavy_overhead_slam = true,
		reverse_heavy_attack = true,
	}
	-- The threshold in the code is 8 frames, but releasing before frame 11 is not
	-- counted as charging by the game at all; so in practice tier 1 starts at 11.
	local HAMMER_TIER1_FRAMES = 11
	local HAMMER_TIER2_FRAMES = 16  -- REVERSE_HEAVY_TIER2_THRESHOLD (focus + knockdown)
	local HAMMER_DEFAULT_SPIN_LOOPS = 2

	-- Striker: this many ticks after catching, a throw is still a focus throw
	local SHOTPUT_FOCUS_TICKS = 5 * 2 -- POST_CATCH_FOCUS_BUFFER_ANIMFRAMES * 2

	local function NewSquare(parent, color)
		local img = parent:AddChild(Image("images/global/square.tex"))
		img:SetMultColor(color)
		return img
	end

	local function NewText(parent, size)
		local txt = parent:AddChild(Text(FONTFACE.DEFAULT, size, "", UICOLORS.ATK_FOCUS))
		txt:SetShadowAndOutlineProperties(UICOLORS.BLACK, -2, -2, UICOLORS.DARK_TOOLTIP_BG)
		return txt
	end

	---------------------------------------------------------------------------
	local WeaponOverhead = Class(Widget, function(self, owner)
		Widget._ctor(self, "WeaponOverhead")

		self:SetOwningPlayer(owner)
		self:SetClickable(false)
		self.owner = owner

		self.container = self:AddChild(Widget())
		self.idle_t = 0
		self.fade = 1

		-- Red glow at low health (added first, so behind the pips)
		self.low_glow = NewSquare(self.container, { 1, 0.1, 0.1, 0 })
		self.low_glow:Hide()
		self.low_t = 0

		-- Small bar for the invincible frames of your dodge
		self.dodge_root = self.container:AddChild(Widget())
		self.dodge_bg = NewSquare(self.dodge_root, COLOR_BORDER)
		self.dodge_bg:SetSize(CONFIG.DODGE_BAR_W + 6, CONFIG.DODGE_BAR_H + 6)
		self.dodge_fill = NewSquare(self.dodge_root, COLOR_WHITE)
		self.dodge_root:Hide()

		self.pips_root = self.container:AddChild(Widget())
		self.pips = {}
		self.pip_count = 0
		self.pip_total_w = 0
		self.meter = 0

		-- Flash across the whole row when the greatsword meter fills up
		self.full_flash = NewSquare(self.container, { 1, 1, 1, 0 })
		self.full_flash:Hide()

		-- Text above the pips: "LV n" (greatsword) or status / result (other weapons)
		self.level_root = self.container:AddChild(Widget())
		self.level_text = NewText(self.level_root, CONFIG.LEVEL_FONT_SIZE)
		self.level_root:Hide()

		-- Second text line: "PERFECT!" on a guard
		self.flash_root = self.container:AddChild(Widget())
		self.flash_text = NewText(self.flash_root, CONFIG.FLASH_FONT_SIZE)
		self.flash_root:Hide()

		-- Name of the attack you are performing (below the pips)
		self.move_root = self.container:AddChild(Widget())
		self.move_text = NewText(self.move_root, CONFIG.MOVE_FONT_SIZE)
		self.move_root:Hide()

		-- Countdown bar below the pips (cannon overheated)
		self.timer_root = self.container:AddChild(Widget())
		self.timer_bg = NewSquare(self.timer_root, COLOR_BORDER)
		self.timer_fill = NewSquare(self.timer_root, COLOR_WARN)
		self.timer_root:Hide()

		-- Timing bar: grey track, at most two colored zones, white marker
		self.timing_root = self.container:AddChild(Widget())
		self.timing_bg = NewSquare(self.timing_root, COLOR_BORDER)
		self.timing_track = NewSquare(self.timing_root, COLOR_TRACK)
		self.timing_zones = {
			NewSquare(self.timing_root, COLOR_ZONE_DIM),
			NewSquare(self.timing_root, COLOR_AMBER_DIM),
		}
		self.timing_marker = NewSquare(self.timing_root, COLOR_WHITE)
		self.timing_root:Hide()

		-- Skill row at the very bottom: stocks (small pips), active/cooldown
		-- (bar) and "primed" (text). Works for every weapon.
		self.skill_root = self.container:AddChild(Widget())
		-- Stays at 0: Layout() positions its three parts one by one.
		self.skill_pips_root = self.skill_root:AddChild(Widget())
		self.skill_pips = {}
		self.skill_bar_root = self.skill_root:AddChild(Widget())
		self.skill_bar_bg = NewSquare(self.skill_bar_root, COLOR_BORDER)
		self.skill_bar_bg:SetSize(CONFIG.SKILL_BAR_W + 6, CONFIG.SKILL_BAR_H + 6)
		self.skill_bar_fill = NewSquare(self.skill_bar_root, COLOR_GOOD)
		self.skill_bar_root:Hide()
		self.skill_text_root = self.skill_root:AddChild(Widget())
		self.skill_text = NewText(self.skill_text_root, CONFIG.SKILL_FONT_SIZE)
		self.skill_text_root:Hide()
		self.skill_tmax = {}
		self.skill_root:Hide()

		self._onmeter_changed = function(_, data) self:SafeRefresh(data) end
		self._onrefresh = function() self:SafeRefresh() end
		self._onblock_hit = function(_, data) self:SafeCall("OnBlockHit", data) end

		self.inst:ListenForEvent("cleaver_meter_changed", self._onmeter_changed, owner)
		self.inst:ListenForEvent("remote_cleaver_meter_changed", self._onmeter_changed, owner)
		self.inst:ListenForEvent("loadout_changed", self._onrefresh, owner)
		self.inst:ListenForEvent("remote_loadout_changed", self._onrefresh, owner)
		self.inst:ListenForEvent("cannon_update_ammo", self._onrefresh, owner)
		self.inst:ListenForEvent("block_hit", self._onblock_hit, owner)
		-- An attack hits you while you are invincible: during a dodge that is a perfect dodge.
		self._oninvincible_hit = function() self:SafeCall("OnInvincibleHit") end
		self.inst:ListenForEvent("hitboxcollided_invincible", self._oninvincible_hit, owner)

		-- Safety net: if we are hidden (e.g. because the weapon was not ready yet
		-- when the HUD was built), check again every now and then.
		self.inst:DoPeriodicTask(0.5, function()
			if not self:IsShown() then
				self:SafeRefresh()
			end
		end)

		self:Hide()
		self:SafeRefresh()
	end)

	function WeaponOverhead:GetMode()
		local owner = self.owner
		if not owner or not owner:IsValid() or not owner.sg then
			return nil
		end
		if not CONFIG.SHOW_IN_TOWN and TheWorld and TheWorld:HasTag("town") then
			return nil
		end
		local inventory = owner.components and owner.components.inventory
		local weapon_type = inventory and inventory:GetEquippedWeaponType()
		local is_local = owner:IsLocal()
		self.weapon_type = weapon_type

		if weapon_type == WEAPON_TYPES.CLEAVER and CONFIG.ENABLE_GREATSWORD then
			if CONFIG.ONLY_LOCAL_PLAYERS and not is_local then
				return nil
			end
			return MODE_CLEAVER
		end

		-- The rest reads state that is not sent over the network, so local only.
		if not is_local then
			return nil
		end
		if weapon_type == WEAPON_TYPES.CANNON and CONFIG.ENABLE_CANNON then
			return MODE_CANNON
		elseif weapon_type == WEAPON_TYPES.BOW and CONFIG.ENABLE_BOW then
			return MODE_BOW
		elseif weapon_type == WEAPON_TYPES.SHOTPUT and CONFIG.ENABLE_STRIKER then
			return MODE_SHOTPUT
		elseif weapon_type == WEAPON_TYPES.HAMMER and CONFIG.ENABLE_HAMMER then
			return MODE_HAMMER
		end
		if weapon_type and (CONFIG.SHOW_DODGE or CONFIG.SHOW_LOW_HEALTH or CONFIG.SHOW_SKILL_STOCKS
			or CONFIG.SHOW_SKILL_TIMERS or CONFIG.SHOW_SKILL_READY or CONFIG.SHOW_SKILL_CHARGE
			or CONFIG.SHOW_MOVE_NAMES)
		then
			return MODE_GENERIC
		end
		return nil
	end

	-- Something is happening: make it fully visible again.
	function WeaponOverhead:Poke()
		self.idle_t = 0
	end

	---------------------------------------------------------------------------
	-- Pips

	function WeaponOverhead:RebuildPips(count)
		for _, pip in ipairs(self.pips) do
			pip.root:Remove()
		end
		self.pips = {}
		self.pip_count = count
		if count <= 0 then
			self.pip_total_w = 0
			return
		end

		local gap = CONFIG.PIP_GAP
		local w = CONFIG.PIP_W
		local total_w = count * w + (count - 1) * gap
		if total_w > CONFIG.MAX_TOTAL_W then
			gap = math.max(2, gap / 2)
			w = math.max(6, (CONFIG.MAX_TOTAL_W - (count - 1) * gap) / count)
			total_w = count * w + (count - 1) * gap
		end
		self.pip_total_w = total_w
		local border = math.min(CONFIG.PIP_BORDER, gap / 2)
		local start_x = -total_w / 2 + w / 2

		for i = 1, count do
			local root = self.pips_root:AddChild(Widget())
			root:SetPosition(start_x + (i - 1) * (w + gap), 0)
			local bg = NewSquare(root, COLOR_BORDER)
			bg:SetSize(w + border * 2, CONFIG.PIP_H + CONFIG.PIP_BORDER * 2)
			local fill = NewSquare(root, COLOR_EMPTY)
			fill:SetSize(w, CONFIG.PIP_H)
			self.pips[i] = { root = root, fill = fill }
		end

		self.timer_bg:SetSize(total_w + CONFIG.PIP_BORDER * 2, CONFIG.TIMER_H + CONFIG.PIP_BORDER * 2)
		self.full_flash:SetSize(total_w + CONFIG.PIP_BORDER * 6, CONFIG.PIP_H + CONFIG.PIP_BORDER * 6)
	end

	-- color_fn(i) returns the color of pip i, or nil if it is empty.
	-- Pips above old_filled that are now filled get a short "pop".
	function WeaponOverhead:SetPips(count, color_fn, old_filled, filled, animate)
		if count ~= self.pip_count then
			self:RebuildPips(count)
		end
		for i, pip in ipairs(self.pips) do
			pip.fill:SetMultColor(color_fn(i) or COLOR_EMPTY)
			if animate and old_filled and i > old_filled and i <= filled then
				pip.root:ScaleTo(1.6, 1, 0.18, easing.outQuad)
			end
		end
	end

	function WeaponOverhead:ClearPips()
		if self.pip_count ~= 0 then
			self:RebuildPips(0)
		end
	end

	function WeaponOverhead:DoFullFlash()
		self.full_flash:Show()
		self.full_flash:StopAll()
		self.full_flash:SetMultColor({ 1, 1, 1, 0.95 })
		self.full_flash:AlphaTo(0, 0.4, easing.outQuad, function() self.full_flash:Hide() end)
		self.pips_root:ScaleTo(1.3, 1, 0.3, easing.outQuad)
	end

	---------------------------------------------------------------------------
	-- Timing bar
	--
	-- frame: where the marker is, total: length of the bar (same unit),
	-- zones: list of { from, to, dim_color, lit_color }; a zone lights up
	-- while the marker is inside it. At most two zones.
	function WeaponOverhead:DrawTimingBar(frame, total, zones)
		if not frame or not total or total <= 0 or frame > total then
			self.timing_root:Hide()
			return false
		end
		frame = math.max(0, frame)

		local w = math.max(self.pip_total_w, CONFIG.TIMING_MIN_W)
		local h = CONFIG.TIMING_H
		local b = CONFIG.PIP_BORDER

		self.timing_bg:SetSize(w + b * 2, h + b * 2)
		self.timing_track:SetSize(w, h)
		for i, img in ipairs(self.timing_zones) do
			local zone = zones[i]
			if zone then
				local from = math.max(0, math.min(total, zone[1]))
				local to = math.max(from, math.min(total, zone[2]))
				local x0 = from / total * w
				local x1 = to / total * w
				local lit = frame >= from and frame < to
				img:SetSize(math.max(1, x1 - x0), h)
				img:SetPosition(-w / 2 + (x0 + x1) / 2, 0)
				img:SetMultColor(lit and zone[4] or zone[3])
				img:Show()
			else
				img:Hide()
			end
		end
		self.timing_marker:SetSize(8, h + 18)
		-- Keep the marker inside the bar, so the bar's edges line up with the bar below it.
		self.timing_marker:SetPosition(math.max(-w / 2 + 4, math.min(w / 2 - 4, -w / 2 + frame / total * w)), 0)
		self.timing_root:Show()
		self:Poke()
		return true
	end

	-- Simple progress bar (0..1) that is filled from the left.
	function WeaponOverhead:DrawTimerBar(frac, color)
		frac = math.max(0, math.min(1, frac or 0))
		local total = self.pip_total_w > 0 and self.pip_total_w or CONFIG.TIMING_MIN_W
		local w = math.max(1, total * frac)
		self.timer_bg:SetSize(total + CONFIG.PIP_BORDER * 2, CONFIG.TIMER_H + CONFIG.PIP_BORDER * 2)
		self.timer_fill:SetMultColor(color)
		self.timer_fill:SetSize(w, CONFIG.TIMER_H)
		self.timer_fill:SetPosition(-total / 2 + w / 2, 0)
		self.timer_root:Show()
		self:Poke()
	end

	-- Power (skill, weapon power, ...) of the player by name, or nil.
	function WeaponOverhead:GetPower(name)
		local pm = self.owner.components and self.owner.components.powermanager
		if not pm or not pm.GetPowerByName then
			return nil
		end
		local okp, pow = pcall(pm.GetPowerByName, pm, name)
		return okp and pow or nil
	end

	---------------------------------------------------------------------------
	-- Texts

	-- Second text line that lights up briefly and then fades.
	function WeaponOverhead:FlashText(text, color)
		self.flash_text:SetGlyphColor(color)
		self.flash_text:SetText(text)
		if self.flash_updater then
			self.flash_root:StopUpdater(self.flash_updater)
			self.flash_updater = nil
		end
		self.flash_root:Show()
		self.flash_root:StopAll()
		self.flash_root:SetMultColorAlpha(1)
		self.flash_root:ScaleTo(1.4, 1, 0.15, easing.outQuad)
		self.flash_updater = self.flash_root:RunUpdater(Updater.Series({
			Updater.Wait(CONFIG.RESULT_TIME),
			Updater.Do(function()
				self.flash_updater = nil
				self.flash_root:AlphaTo(0, 0.3, easing.outSine, function() self.flash_root:Hide() end)
			end),
		}))
		self:Poke()
	end

	-- Briefly show the name of an attack below the pips.
	function WeaponOverhead:ShowMoveName(text, color)
		self.move_text:SetGlyphColor(color)
		self.move_text:SetText(text)
		if self.move_updater then
			self.move_root:StopUpdater(self.move_updater)
			self.move_updater = nil
		end
		self.move_root:Show()
		self.move_root:StopAll()
		self.move_root:SetMultColorAlpha(1)
		self.move_root:ScaleTo(1.25, 1, 0.12, easing.outQuad)
		self.move_updater = self.move_root:RunUpdater(Updater.Series({
			Updater.Wait(CONFIG.MOVE_TIME),
			Updater.Do(function()
				self.move_updater = nil
				self.move_root:AlphaTo(0, 0.3, easing.outSine, function() self.move_root:Hide() end)
			end),
		}))
		self:Poke()
	end

	function WeaponOverhead:StopMoveName()
		if self.move_updater then
			self.move_root:StopUpdater(self.move_updater)
			self.move_updater = nil
		end
		self.move_root:StopAll()
		self.move_root:Hide()
		self.move_state = nil
		self.move_name = nil
	end

	function WeaponOverhead:StopFlashText()
		if self.flash_updater then
			self.flash_root:StopUpdater(self.flash_updater)
			self.flash_updater = nil
		end
		self.flash_root:StopAll()
		self.flash_root:Hide()
	end

	function WeaponOverhead:StopLevelAnim()
		if self.level_updater then
			self.level_root:StopUpdater(self.level_updater)
			self.level_updater = nil
		end
		self.level_root:StopAll()
		self.level_root:SetScale(1)
	end

	-- Status text above the pips for the weapons that are polled every frame.
	-- text = nil hides it; blink makes it blink.
	function WeaponOverhead:SetStatus(text, color, blink)
		local key = text and (text .. "|" .. tostring(color)) or nil
		if key ~= self.status_key then
			self.status_key = key
			self:StopLevelAnim()
			if text then
				self.level_text:SetGlyphColor(color)
				self.level_text:SetText(text)
				self.level_root:SetMultColorAlpha(1)
				self.level_root:Show()
			else
				self.level_root:Hide()
			end
		end
		if text then
			self:Poke()
			if blink then
				self.blink_t = (self.blink_t or 0) + (self.last_dt or 0)
				self.level_root:SetMultColorAlpha(0.55 + 0.45 * math.cos(self.blink_t * 9))
			end
		end
	end

	-- Short result ("FOCUS!", "TOO LATE") that stays on screen for RESULT_TIME seconds.
	function WeaponOverhead:SetResult(text, color)
		self.result = { text = text, color = color, t = CONFIG.RESULT_TIME }
	end

	function WeaponOverhead:TickResult()
		if self.result then
			self.result.t = self.result.t - (self.last_dt or 0)
			if self.result.t <= 0 then
				self.result = nil
			end
		end
	end

	---------------------------------------------------------------------------
	-- Greatsword

	function WeaponOverhead:RefreshCleaver(data)
		local owner = self.owner
		local SGPlayerCleaver = require("stategraphs.sg_player_cleaver_common")

		local max = (data and data.max) or owner.sg:GetMem("meter_max") or 6
		local meter = (data and data.new) or SGPlayerCleaver.Fns.GetMeter(owner) or 0
		local old_meter = (data and data.old) or self.meter or 0
		max = math.max(1, math.floor(max))
		meter = math.max(0, math.min(max, math.floor(meter)))
		local animate = data ~= nil and not data.dont_animate

		-- A heavy with enough meter is a focus hit and consumes `cost` pips.
		local cost = 0
		if CONFIG.SHOW_HEAVY_COST and owner:IsLocal() then
			cost = SGPlayerCleaver.Fns.GetHeavyAttackCost(owner) or 0
		end
		local is_full = meter >= max
		local can_afford = cost <= 0 or meter >= cost

		self:SetPips(max, function(i)
			if i > meter then
				return nil
			end
			local is_spent_next = cost > 0 and can_afford and i > meter - cost
			if is_full then
				return is_spent_next and COLOR_FULL_BRIGHT or COLOR_FULL
			elseif not can_afford then
				return COLOR_FOCUS_DIM
			end
			return is_spent_next and COLOR_FOCUS_BRIGHT or COLOR_FOCUS
		end, old_meter, meter, animate)

		if CONFIG.FULL_METER_FLASH and animate and is_full and old_meter < max then
			self:DoFullFlash()
		end

		self.meter = meter
		self.timer_root:Hide()
		self.timing_root:Hide()
		if data ~= nil then
			self:Poke()
		end

		-- Same behavior as the "LV" counter in the portrait at the top left (widgets/weaponmeter.lua).
		local combo = owner.sg.statemem and owner.sg.statemem.heavyattack_combo
		if combo then
			self.level_text:SetGlyphColor(UICOLORS.ATK_FOCUS)
			self.level_text:SetText(string.format("%s %d", STRINGS.NAMES.concept_cleaver_heavy_combo_level_veryshort or "LV", combo))
			if self.level_updater then
				self.level_root:StopUpdater(self.level_updater)
				self.level_updater = nil
			end
			self.level_root:Show()
			self.level_root:StopAll()
			self.level_root:SetMultColorAlpha(1)
			self.level_root:ScaleTo(1.4, 1, 0.15, easing.outQuad)
			local fade_time = math.max(0.25, 2 - (10 * combo * TICKS))
			self.level_updater = self.level_root:RunUpdater(Updater.Series({
				Updater.Wait((50 + 10 * combo) * TICKS),
				Updater.Do(function()
					self.level_updater = nil
					self.level_root:AlphaTo(0, fade_time, easing.outSine, function() self.level_root:Hide() end)
				end),
			}))
		end
		return true
	end

	-- block_state: 1 = normal block, 2 = just defend, 3 = perfect just defend
	function WeaponOverhead:OnBlockHit(data)
		if self.mode ~= MODE_CLEAVER or not self:IsShown() then
			return
		end
		self:Poke()
		if CONFIG.SHOW_GUARD_FEEDBACK and data and data.block_state and data.block_state >= 2 and data.block_state <= 3 then
			self:FlashText(CONFIG.PERFECT_TEXT, COLOR_GOOD)
		end
	end

	---------------------------------------------------------------------------
	-- Cannon

	-- From plant you can reload with perfect timing (dodge), or do a shockwave
	-- (light), mortar (heavy) or backfire (skill). The window is the same for all
	-- four:
	--   * plant animation ("cannon_plant_pre" / "blast_TO_plant"): until frame 5 (or 6) you are too early,
	--     after that you are in the perfect window;
	--   * "cannon_plant_hold": the first 2 frames still count as perfect, after that you are too late.
	-- (see stategraphs/sg_player_cannon.lua)
	function WeaponOverhead:UpdatePlantTiming(state)
		local owner = self.owner
		local frame, start, pre_len

		if state == "cannon_plant_pre" or state == "blast_TO_plant" then
			start = (state == "cannon_plant_pre") and 5 or 6
			local okn, n = pcall(function() return owner.AnimState:GetCurrentAnimationNumFrames() end)
			pre_len = (okn and type(n) == "number" and n > start) and n or (start + 2)
			self.plant_info = { start = start, pre_len = pre_len }
			frame = owner.sg:GetTicksInState() / ANIM_FRAMES
		elseif state == "cannon_plant_hold" then
			local info = self.plant_info or { start = 5, pre_len = 7 }
			start, pre_len = info.start, info.pre_len
			frame = pre_len + owner.sg:GetTicksInState() / ANIM_FRAMES
		end

		if not frame then
			self.timing_root:Hide()
			return
		end
		local perfect_end = pre_len + 2
		self:DrawTimingBar(frame, perfect_end + CONFIG.TIMING_LATE_FRAMES, {
			{ start, perfect_end, COLOR_ZONE_DIM, COLOR_GOOD },
		})
	end

	-- Result of shockwave / mortar / backfire from plant, derived from the
	-- state the game transitions to.
	function WeaponOverhead:CheckPlantResult(prev_state, state)
		if not prev_state or not state or prev_state == state or not PLANT_STATES[prev_state] then
			return
		end
		local is_action = state:find("^shockwave_") or state:find("^mortar_") or state:find("^backfire_")
		if not is_action then
			return
		end
		if state:find("_pre_early", 1, true) then
			self:SetResult(CONFIG.EARLY_TEXT, COLOR_WARN)
		elseif state:find("_pre_late", 1, true) then
			self:SetResult(CONFIG.LATE_TEXT, COLOR_WARN)
		elseif not state:find("noammo", 1, true) and not state:find("poortiming", 1, true) then
			self:SetResult(CONFIG.PERFECT_TEXT, COLOR_GOOD)
		end
	end

	function WeaponOverhead:RefreshCannon(state)
		local owner = self.owner
		local mem = owner.sg.mem
		local Common = require("stategraphs.sg_player_common").Fns

		local max = Common.Cannon_GetMaxAmmo(owner)
		if not max or max <= 0 then
			return false
		end
		local ammo = Common.Cannon_GetRemainingAmmo(owner) or 0
		local mines = CONFIG.SHOW_MINES and math.max(0, math.floor(mem.cannon_mine_reserved or 0)) or 0
		local fmin, fmax = mem.focus_ratio_min, mem.focus_ratio_max
		local infinite = mem.cannon_infinite_ammo_power and true or false
		local cd = mem.cannon_overheat_cooldown_remaining
		local overheated = cd ~= nil and cd > 0

		-- Pips: focus shots cyan, normal shots off-white, mines purple.
		local c = self.cannon_state
		if not c or c.max ~= max or c.ammo ~= ammo or c.mines ~= mines or c.fmin ~= fmin or c.fmax ~= fmax then
			self:SetPips(max, function(i)
				if i <= ammo then
					if CONFIG.SHOW_FOCUS_SHOTS and Common.Cannon_IsFocusLightForRemaining(owner, i) then
						return COLOR_FOCUS
					end
					return COLOR_AMMO
				elseif i <= ammo + mines then
					return COLOR_MINE
				end
				return nil
			end, c and c.ammo, ammo, c ~= nil)
			if c then
				self:Poke()
			end
			self.cannon_state = { max = max, ammo = ammo, mines = mines, fmin = fmin, fmax = fmax }
		end

		-- Countdown bar when overheated.
		if overheated then
			self.cd_max = math.max(self.cd_max or 0, cd)
			self:DrawTimerBar(cd / self.cd_max, COLOR_WARN)
		else
			self.cd_max = nil
			self.timer_root:Hide()
		end

		-- Timing bar as soon as you plant.
		if CONFIG.SHOW_RELOAD_TIMING and not overheated then
			self:UpdatePlantTiming(state)
		else
			self.timing_root:Hide()
		end

		self:CheckPlantResult(self.prev_state, state)

		-- Text: seconds until you can shoot again, the result of your timing,
		-- or RELOAD when you are empty.
		if overheated then
			self:SetStatus(string.format("%.1f", cd), COLOR_WARN)
		elseif state == "planted_reload_fast" then
			self:SetStatus(CONFIG.FAST_TEXT, COLOR_GOOD)
		elseif state == "planted_reload_slow_early" then
			self:SetStatus(CONFIG.EARLY_TEXT, COLOR_WARN)
		elseif state == "planted_reload_slow_late" then
			self:SetStatus(CONFIG.LATE_TEXT, COLOR_WARN)
		elseif self.result then
			self:SetStatus(self.result.text, self.result.color)
		elseif ammo <= 0 and not infinite then
			self:SetStatus(CONFIG.RELOAD_TEXT, COLOR_WARN, true)
		else
			self:SetStatus(nil)
		end
		return true
	end

	---------------------------------------------------------------------------
	-- Bow
	--
	-- While you draw the arrow the strength builds up: weak, medium (frame 5),
	-- focus (frames 10 through 14), strong (from 15). At frame 20 it releases by itself.

	function WeaponOverhead:RefreshBow(state)
		local owner = self.owner
		local sg = owner.sg

		-- Skillshot (power): after a bullseye your next light attacks fire an extra arrow.
		local bonus, per = 0, 5
		if CONFIG.SHOW_SKILLSHOT then
			local pow = self:GetPower("bow_bullseye_light_arrows")
			if pow and pow.persistdata then
				bonus = math.max(0, math.floor(pow.persistdata.attacks or 0))
				local okv, v = pcall(function() return pow:GetVar("attacks_per_bullseye") end)
				if okv and type(v) == "number" and v >= 1 then
					per = math.floor(v)
				end
			end
		end
		if bonus > 0 then
			local count = math.ceil(bonus / per) * per
			if self.bow_bonus ~= bonus or self.pip_count ~= count then
				self:SetPips(count, function(i)
					return i <= bonus and COLOR_FOCUS or nil
				end, self.bow_bonus or 0, bonus, true)
				self.bow_bonus = bonus
				self:Poke()
			end
		else
			self:ClearPips()
			self.bow_bonus = nil
		end

		-- Volley Shot / Groundbreaker (powers): then you actually want to charge fully.
		local strong_goal = false
		if CONFIG.STRONG_GOAL_POWERS then
			if self:GetPower("bow_charge_extra_arrows") then
				strong_goal = true
			elseif state == "heavy_attack_hold" and self:GetPower("bow_charge_scales_arrow") then
				strong_goal = true
			end
		end

		if state and BOW_HOLD_STATES[state] then
			local focus_zone = { BOW_FRAMES_FOCUS, BOW_FRAMES_STRONG, COLOR_ZONE_DIM, COLOR_GOOD }
			local strong_zone = { BOW_FRAMES_STRONG, BOW_FRAMES_RELEASE, COLOR_AMBER_DIM, COLOR_AMBER }
			if strong_goal then
				focus_zone[3], focus_zone[4] = COLOR_AMBER_DIM, COLOR_AMBER
				strong_zone[3], strong_zone[4] = COLOR_ZONE_DIM, COLOR_GOOD
			end
			self:DrawTimingBar(sg:GetTicksInState() / ANIM_FRAMES, BOW_FRAMES_RELEASE, { focus_zone, strong_zone })
		else
			self.timing_root:Hide()
		end

		-- Hypershot (skill): green bar drains during the rapid fire, after that
		-- a red bar fills until the skill is ready again.
		local hyper_shown = false
		if CONFIG.SHOW_HYPERSHOT then
			if sg.mem.hypershot_active then
				self:DrawTimerBar(sg.mem.hypershot_percentremaining or 0, COLOR_GOOD)
				hyper_shown = true
			else
				local timer = owner.components and owner.components.timer
				local okt, cd = pcall(function() return timer and timer:GetTimeRemaining("bow_hypershot_cooldown") end)
				if okt and type(cd) == "number" and cd > 0 then
					local cd_total = 5
					local pow = self:GetPower("bow_hypershot")
					local okv, v = pcall(function() return pow and pow.persistdata:GetVar("cd") end)
					if okv and type(v) == "number" and v > 0 then
						cd_total = v
					end
					self:DrawTimerBar(1 - cd / cd_total, COLOR_WARN)
					hyper_shown = true
				end
			end
		end
		if not hyper_shown then
			self.timer_root:Hide()
		end

		-- Result at the moment of release.
		local prev = self.prev_state
		if prev and state and prev ~= state and BOW_HOLD_STATES[prev] and state:find("_shoot", 1, true) then
			local strength = (sg.statemem and sg.statemem.shot_strength) or sg.mem.shot_strength
			if strength == "FOCUS" then
				self:SetResult(CONFIG.FOCUS_TEXT, COLOR_GOOD)
			elseif strength == "STRONG" then
				self:SetResult(CONFIG.STRONG_TEXT, strong_goal and COLOR_GOOD or COLOR_AMBER)
			end
		end

		if self.result then
			self:SetStatus(self.result.text, self.result.color)
		else
			self:SetStatus(nil)
		end
		return true
	end

	---------------------------------------------------------------------------
	-- Striker (shotput)

	function WeaponOverhead:RefreshShotput(state)
		local sg = self.owner.sg
		local mem = sg.mem
		local max = mem.ammo_max
		if not max or max <= 0 then
			return false
		end
		self.timer_root:Hide()

		local out = 0
		if mem.active_projectiles then
			for _ in pairs(mem.active_projectiles) do
				out = out + 1
			end
		end
		local ammo = math.max(0, max - out)

		-- Pips: balls you have in your hand.
		local c = self.shotput_state
		if not c or c.max ~= max or c.ammo ~= ammo then
			self:SetPips(max, function(i)
				return i <= ammo and COLOR_AMMO or nil
			end, c and c.ammo, ammo, c ~= nil)
			if c then
				self:Poke()
			end
			self.shotput_state = { max = max, ammo = ammo }
		end

		-- Focus window: throw within 5 animation frames after catching.
		local elapsed = mem.lastcatchtime and (GetTick() - mem.lastcatchtime) or nil
		if elapsed and elapsed >= 0 and elapsed <= SHOTPUT_FOCUS_TICKS and ammo > 0 then
			self:DrawTimingBar(elapsed, SHOTPUT_FOCUS_TICKS, {
				{ 0, SHOTPUT_FOCUS_TICKS, COLOR_ZONE_DIM, COLOR_GOOD },
			})
		else
			self.timing_root:Hide()
		end

		-- Text: FOCUS! on a focus throw, otherwise your juggle counter.
		local juggle = mem.juggle_count or 0
		if sg.statemem and sg.statemem.focusthrow then
			self:SetStatus(CONFIG.FOCUS_TEXT, COLOR_GOOD)
		elseif CONFIG.SHOW_JUGGLE_COUNT and juggle >= 2 then
			self:SetStatus("x" .. tostring(juggle), COLOR_AMMO)
		else
			self:SetStatus(nil)
		end
		return true
	end

	---------------------------------------------------------------------------
	-- Hammer

	function WeaponOverhead:RefreshHammer(state)
		local owner = self.owner
		local sg = owner.sg
		self.timer_root:Hide()

		-- Spins (lariat): the last loop gives knockdown.
		if state and state:find("^fading_heavy_spin") then
			local allowed = owner.lariat_allowable_heavy_spin_loops or HAMMER_DEFAULT_SPIN_LOOPS
			local loops = sg.mem.heavyspinloops or 0
			local count = math.max(1, allowed + 1)
			local filled = math.max(1, math.min(count, loops + 1))
			local color = loops >= allowed and COLOR_FULL or COLOR_AMMO
			self:SetPips(count, function(i)
				return i <= filled and color or nil
			end, self.hammer_spins, filled, true)
			self.hammer_spins = filled
			self:Poke()
		else
			self:ClearPips()
			self.hammer_spins = nil
		end

		-- Charged heavy: tier 1 from frame 8, tier 2 from frame 16 (focus + knockdown).
		if state and HAMMER_CHARGE_STATES[state] then
			local okn, n = pcall(function() return owner.AnimState:GetCurrentAnimationNumFrames() end)
			local total = (okn and type(n) == "number" and n > HAMMER_TIER2_FRAMES + 1) and n or (HAMMER_TIER2_FRAMES + 8)
			self:DrawTimingBar(sg:GetTicksInState() / ANIM_FRAMES, total, {
				{ HAMMER_TIER2_FRAMES, total, COLOR_ZONE_DIM, COLOR_GOOD },
				{ HAMMER_TIER1_FRAMES, HAMMER_TIER2_FRAMES, COLOR_AMBER_DIM, COLOR_AMBER },
			})
		else
			self.timing_root:Hide()
		end

		-- Result: was the swing fully charged?
		local prev = self.prev_state
		if prev and state and prev ~= state and HAMMER_CHARGE_STATES[prev] and HAMMER_SWING_STATES[state] then
			local held = sg.statemem and sg.statemem.heldticks
			if held and held >= HAMMER_TIER2_FRAMES * ANIM_FRAMES then
				self:SetResult(CONFIG.FOCUS_TEXT, COLOR_GOOD)
			end
		end

		if self.result then
			self:SetStatus(self.result.text, self.result.color)
		elseif state and state:find("^charged_") and sg.statemem and sg.statemem.charged then
			-- charged light attack (weapon power)
			self:SetStatus(CONFIG.CHARGED_TEXT, COLOR_GOOD)
		else
			self:SetStatus(nil)
		end
		return true
	end

	---------------------------------------------------------------------------
	-- All weapons: dodge and low health

	function WeaponOverhead:RefreshGeneric(state)
		self:ClearPips()
		self.timer_root:Hide()
		self.timing_root:Hide()
		self:SetStatus(nil)
		return true
	end

	function WeaponOverhead:OnInvincibleHit()
		local owner = self.owner
		if not CONFIG.SHOW_DODGE or not self:IsShown() or not owner:IsLocal() then
			return
		end
		if not owner.sg or not owner.sg:HasStateTag("dodge") then
			return
		end
		-- One attack can hit multiple times; do not flash it again every time.
		local now = GetTick()
		if self.last_dodge_tick and now - self.last_dodge_tick < 20 then
			return
		end
		self.last_dodge_tick = now
		self:FlashText(CONFIG.DODGE_TEXT, COLOR_GOOD)
	end

	-- Name for an attack state of the greatsword, or nil. The official names
	-- come from the game (STRINGS.NAMES.attack_cleaver_*).
	local function CleaverMoveName(owner, state)
		local names = STRINGS and STRINGS.NAMES or {}
		local mem = owner.sg.statemem or {}
		local key
		if state == "heavyattack1" then
			key = "attack_cleaver_heavyattack1"
		elseif state == "heavyattack2" then
			if mem.flourish then
				key = "attack_cleaver_heavyattack2_flourish"
			elseif mem.version == "down" then
				key = "attack_cleaver_heavyattack2_down"
			else
				key = "attack_cleaver_heavyattack2_up"
			end
		elseif state == "heavyattack3" then
			key = mem.flourish and "attack_cleaver_heavyattack3_flourish" or "attack_cleaver_heavyattack3"
		elseif state == "bash" then
			key = mem.heavystartup_cancel_to_bash and "attack_cleaver_bash_focus" or "attack_cleaver_bash"
		elseif state == "snaptap" then
			key = "attack_cleaver_snaptap"
		elseif state == "attack_snapback" then
			key = "attack_cleaver_snapback"
		end
		local name = key and names[key]
		if type(name) == "string" and name ~= "" and not name:find("{", 1, true) then
			return name
		end
		return nil
	end

	---------------------------------------------------------------------------
	-- Skills (all weapons)
	--
	-- Three kinds, all three generic so they work for every weapon with such a skill:
	--   1. Stocks: the skill tracks `persistdata.stocks_left` (Fan of Gnarlics,
	--      Gourdo, Crystroll, Grimhollow).
	--   2. Timers: `<skill>_active` / `<skill>_cooldown` / `<power>` in the timer
	--      component (Thatcher, Sedament, parry, Shadowstep, Bonejaw).
	--   3. Primed: the skill has buffed your next attack.
	-- (see defs/powers/skillpowers.lua and equipmentpowers.lua)

	-- Timers of weapon powers that give a temporary benefit.
	local SKILL_BUFF_TIMERS = {
		"equipment_bow_shadowstep", "bow_shadowstep",
		"equipment_bonejaw_weapon", "bonejaw_weapon",
		"cleaver_berserk_status",
	}

	-- Charge skills ----------------------------------------------------------
	-- While you hold the skill button the skill charges. The bar in the skill row
	-- shows how far along you are: full = maximum, green = Focus / strongest version.
	-- (see stategraphs/playerskills/*.lua)

	local TICKS_PER_SECOND = rawget(_G, "SECONDS") or 60
	local THUMP_TIER1_FRAMES = 8       -- CHARGE_THRESHOLD_TIER1 (Order in the Court)
	local CANNON_AIM_TICKS = 25        -- CHARGED_THRESHOLD_TICKS: ticks per charged shot
	local CANNON_AIM_MAX = 6           -- BIG_BLAST_MAX_CHARGES
	local YAMMO_MAX_LOOPS = 3          -- MAX_LOOPS: Focus after 3 loops
	local EMBISON_FULL_SECONDS = 4     -- highest attainable tier (the next one is only at 56 s)
	local BONEJAW_WINDUP_FRAMES = 6

	-- Skill states that are the fully charged version: bar briefly full and green.
	local CHARGE_DONE_STATES = {
		skill_hammer_thump_atk_fullycharged = true,
		skill_polearm_extend_long_pst = true,
		skill_miniboss_floracrane_dive_focus = true,
		skill_miniboss_yammo_swing_focus = true,
	}

	-- How far along the current animation is (0..1).
	local function AnimProgress(owner)
		local okn, n = pcall(function() return owner.AnimState:GetCurrentAnimationNumFrames() end)
		if not okn or type(n) ~= "number" or n <= 0 then
			return 0
		end
		return math.max(0, math.min(1, owner.sg:GetTicksInState() / ANIM_FRAMES / n))
	end

	-- Returns frac (0..1), color, number of pips, filled pips, text; or nil
	-- if you are not charging a skill right now.
	local function SkillCharge(owner, state, pow)
		local sg = owner.sg
		if not sg or type(state) ~= "string" or not state:find("^skill_") then
			return nil
		end
		local mem = sg.mem or {}
		local sm = sg.statemem or {}

		if CHARGE_DONE_STATES[state] then
			return 1, COLOR_GOOD

		-- Hammer: Order in the Court. Releasing after frame 8 = stronger, completely full = Focus.
		elseif state == "skill_hammer_thump" then
			local frame = sg:GetTicksInState() / ANIM_FRAMES
			return AnimProgress(owner), frame > THUMP_TIER1_FRAMES and COLOR_AMBER or COLOR_AMMO

		-- Spear: As-You-Will, and Floracrane: wind-up + hold, full = long thrust / Focus.
		elseif state == "skill_polearm_extend" or state == "skill_miniboss_floracrane" then
			return AnimProgress(owner) * 0.5, COLOR_AMBER
		elseif state == "skill_polearm_extend_hold" or state == "skill_miniboss_floracrane_hold" then
			return 0.5 + AnimProgress(owner) * 0.5, COLOR_AMBER

		-- Cannon: Big Blast. Every 25 ticks one more shot, at most 6 or whatever you have left.
		elseif state:find("^skill_cannon_aim") then
			local ticks = mem.cannon_aim_chargedticks
			if type(ticks) ~= "number" then
				return nil
			end
			local oka, ammo = pcall(function()
				return require("stategraphs.sg_player_common").Fns.Cannon_GetRemainingAmmo(owner)
			end)
			local max = math.min(oka and tonumber(ammo) or CANNON_AIM_MAX, CANNON_AIM_MAX)
			if max <= 0 then
				return nil
			end
			local stocked = math.min(max, tonumber(mem.charges_stocked) or 0)
			if stocked >= max then
				return 1, COLOR_GOOD, max, stocked
			end
			return ticks / CANNON_AIM_TICKS, COLOR_AMBER, max, stocked

		-- Yammo: Big Yammo Slammo. Three loops = Focus; absorbed damage is added on top.
		elseif state == "skill_miniboss_yammo" or state == "skill_miniboss_yammo_loop" then
			local loops = state == "skill_miniboss_yammo_loop" and (tonumber(sm.yammoloops) or 0) or 0
			loops = math.max(0, math.min(YAMMO_MAX_LOOPS, loops))
			local absorbed = pow and pow.mem and tonumber(pow.mem.damageabsorbed) or 0
			local text = absorbed > 0 and string.format("+%d", math.floor(absorbed)) or nil
			if loops >= YAMMO_MAX_LOOPS then
				return 1, COLOR_GOOD, YAMMO_MAX_LOOPS, loops, text
			end
			return AnimProgress(owner), COLOR_AMBER, YAMMO_MAX_LOOPS, loops, text

		-- Embison: Turn Around Punch. 0.5 s / 1 s / 2 s / 4 s give increasingly more damage.
		elseif state:find("^skill_miniboss_embison") and state ~= "skill_miniboss_embison_punch" then
			local ticks = mem.embison_chargeticks
			if type(ticks) ~= "number" then
				return nil
			end
			local secs = ticks / TICKS_PER_SECOND
			local color = COLOR_AMMO
			if secs > 4 then
				color = COLOR_FULL
			elseif secs > 2 then
				color = COLOR_GOOD
			elseif secs > 1 then
				color = COLOR_AMBER
			end
			return secs / EMBISON_FULL_SECONDS, color

		-- Bonejaw: Charge. Once you are running, the headbutt is the strong version.
		elseif state == "skill_miniboss_bonejaw" then
			return sg:GetTicksInState() / ANIM_FRAMES / BONEJAW_WINDUP_FRAMES, COLOR_AMBER
		elseif state == "skill_miniboss_bonejaw_run" then
			return 1, COLOR_GOOD
		end
		return nil
	end

	-- Text when the skill has primed your next attack, or nil.
	local function SkillReadyText(pow)
		local name = pow.def and pow.def.name
		local pd = pow.persistdata or {}
		local mem = pow.mem or {}
		if type(name) ~= "string" then
			return nil
		end
		if name:find("^bow_primearrow") then
			return pd.primed and CONFIG.READY_TEXT or nil
		elseif name == "hammer_explodingheavy" then
			return pd.active and CONFIG.READY_TEXT or nil
		elseif name == "boss_eggzy" then
			return (mem.active or mem.attack_charged) and CONFIG.READY_TEXT or nil
		elseif name == "boss_megatreemon" then
			return mem.attack_charged and CONFIG.READY_TEXT or nil
		elseif name == "buffnextattack" then
			local n = tonumber(pd.activations) or 0
			if n > 0 then
				local okv, per = pcall(function() return pow:GetVar("percent_per_trigger") end)
				per = (okv and type(per) == "number") and per or 20
				return string.format("CRIT +%d%%", math.ceil(n * per))
			end
		elseif name == "cleaver_snapattack_boost" then
			local bonus = tonumber(mem.damage_bonus) or 0
			if bonus > 0 then
				return string.format("SNAP +%d%%", bonus)
			end
		elseif name == "cleaver_swagger_slash" then
			return pd.counter == 1 and CONFIG.READY_TEXT or nil
		elseif name == "cleaver_sheathe_weapon" then
			return mem.buff_ready and CONFIG.READY_TEXT or nil
		end
		return nil
	end

	function WeaponOverhead:SetSkillPips(count, filled)
		if count ~= #self.skill_pips then
			for _, pip in ipairs(self.skill_pips) do
				pip.root:Remove()
			end
			self.skill_pips = {}
			local w, h, gap = CONFIG.SKILL_PIP_W, CONFIG.SKILL_PIP_H, CONFIG.SKILL_PIP_GAP
			local total_w = count * w + (count - 1) * gap
			local start_x = -total_w / 2 + w / 2
			for i = 1, count do
				local root = self.skill_pips_root:AddChild(Widget())
				root:SetPosition(start_x + (i - 1) * (w + gap), 0)
				local bg = NewSquare(root, COLOR_BORDER)
				bg:SetSize(w + 6, h + 6)
				local fill = NewSquare(root, COLOR_EMPTY)
				fill:SetSize(w, h)
				self.skill_pips[i] = { root = root, fill = fill }
			end
			self.skill_filled = nil
		end
		if filled ~= self.skill_filled then
			for i, pip in ipairs(self.skill_pips) do
				pip.fill:SetMultColor(i <= filled and COLOR_AMBER or COLOR_EMPTY)
				if self.skill_filled and i > self.skill_filled and i <= filled then
					pip.root:ScaleTo(1.6, 1, 0.18, easing.outQuad)
				end
			end
			if self.skill_filled then
				self:Poke()
			end
			self.skill_filled = filled
		end
	end

	-- Remaining time of a timer plus the highest value we have seen for it
	-- (the game can add time to it, so that is our "100%").
	function WeaponOverhead:SkillTimer(timer, name)
		local okt, left = pcall(timer.GetTimeRemaining, timer, name)
		if okt and type(left) == "number" and left > 0 then
			local max = math.max(self.skill_tmax[name] or 0, left)
			self.skill_tmax[name] = max
			return left, max
		end
		self.skill_tmax[name] = nil
		return nil
	end

	function WeaponOverhead:UpdateSkill(dt)
		local owner = self.owner
		local pm = owner.components and owner.components.powermanager
		if not owner:IsLocal() or not pm then
			self.skill_root:Hide()
			return
		end

		-- Which skill do you have? Look it up again every now and then (weapon swap).
		self.skill_scan_t = (self.skill_scan_t or 0) - dt
		if self.skill_scan_t <= 0 then
			self.skill_scan_t = 0.5
			self.skill_pow = nil
			if pm.GetCurrentSkillPower then
				local oks, _, id = pcall(pm.GetCurrentSkillPower, pm)
				if oks and id then
					self.skill_pow = self:GetPower(id)
				end
			end
			-- Powers of the greatsword variants (Berserk, guard builds Meter).
			self.berserk_pow, self.guard_pow = nil, nil
			if CONFIG.SHOW_GREATSWORD_VARIANTS and self.weapon_type == WEAPON_TYPES.CLEAVER then
				self.berserk_pow = self:GetPower("equipment_cleaver_berserkmode_takedamage")
					or self:GetPower("cleaver_berserkmode_takedamage")
				self.guard_pow = self:GetPower("equipment_cleaver_guard_builds_heavy_meter")
					or self:GetPower("cleaver_guard_builds_heavy_meter")
			end
		end
		local pow = self.skill_pow
		local name = pow and pow.def and pow.def.name
		local y = 0

		-- Are you charging a skill?
		local c_frac, c_color, c_pips, c_filled, c_text
		if CONFIG.SHOW_SKILL_CHARGE and owner.sg then
			c_frac, c_color, c_pips, c_filled, c_text = SkillCharge(owner, owner.sg:GetCurrentState(), pow)
		end

		-- 1. Stocks
		local stocks_shown = false
		if CONFIG.SHOW_SKILL_STOCKS and pow and pow.persistdata and type(pow.persistdata.stocks_left) == "number" then
			local okv, max = pcall(function() return pow.persistdata:GetVar("max_stocks") end)
			if okv and type(max) == "number" and max >= 2 then
				max = math.floor(max)
				self:SetSkillPips(max, math.max(0, math.min(max, math.floor(pow.persistdata.stocks_left))))
				stocks_shown = true
			end
		end
		if not stocks_shown and c_pips then
			-- charged shots (Big Blast) or loops (Yammo)
			self:SetSkillPips(c_pips, c_filled or 0)
			stocks_shown = true
		end
		if not stocks_shown and CONFIG.SHOW_GREATSWORD_VARIANTS and name == "cleaver_block_trap" then
			-- Sword Plant: traps that are still armed.
			local traps = pow.mem and tonumber(pow.mem.num_traps) or 0
			if traps > 0 then
				self.trap_max = math.max(self.trap_max or 0, traps)
				self:SetSkillPips(self.trap_max, traps)
				stocks_shown = true
			else
				self.trap_max = nil
			end
		end
		if stocks_shown then
			self.skill_pips_root:SetPosition(0, y)
			self.skill_pips_root:Show()
			y = y - (CONFIG.SKILL_PIP_H + CONFIG.SKILL_BAR_H) / 2 - 12
		else
			self.skill_pips_root:Hide()
		end

		-- 2. Timers: green drains while something is active, red fills during cooldown.
		-- A charge bar takes priority.
		local frac, color = c_frac, c_color
		local poke = true
		local timer = owner.components and owner.components.timer
		if not frac and CONFIG.SHOW_SKILL_TIMERS and timer and timer.GetTimeRemaining then
			-- Hypershot already has its own bar with the bow.
			local own_bar = name == "bow_hypershot" and self.mode == MODE_BOW and CONFIG.SHOW_HYPERSHOT
			local left, max
			if type(name) == "string" and not own_bar then
				left, max = self:SkillTimer(timer, name .. "_active")
				if not left then
					left, max = self:SkillTimer(timer, name)
				end
			end
			if not left then
				for _, timer_name in ipairs(SKILL_BUFF_TIMERS) do
					left, max = self:SkillTimer(timer, timer_name)
					if left then
						break
					end
				end
			end
			if left then
				frac, color = left / max, COLOR_GOOD
			elseif type(name) == "string" and not own_bar then
				left, max = self:SkillTimer(timer, name .. "_cooldown")
				-- Very short cooldowns (Thatcher: 0.1 s) are not worth showing.
				if left and max >= 1 then
					frac, color = 1 - left / max, COLOR_WARN
				end
			end
		end
		-- Berserk greatsword: how much damage you have already taken toward Berserk.
		-- This bar stays visible, so it does not keep the display "awake".
		if not frac and self.berserk_pow and self.berserk_pow.persistdata then
			local pd = self.berserk_pow.persistdata
			local taken = tonumber(pd.damage_taken) or 0
			local togo = tonumber(pd.counter) or 0
			if taken > 0 and togo > 0 then
				frac, color, poke = taken / (taken + togo), COLOR_MINE, false
			end
		end
		if frac then
			frac = math.max(0, math.min(1, frac))
			local w = math.max(1, CONFIG.SKILL_BAR_W * frac)
			self.skill_bar_fill:SetMultColor(color)
			self.skill_bar_fill:SetSize(w, CONFIG.SKILL_BAR_H)
			self.skill_bar_fill:SetPosition(-CONFIG.SKILL_BAR_W / 2 + w / 2, 0)
			self.skill_bar_root:SetPosition(0, y)
			self.skill_bar_root:Show()
			y = y - CONFIG.SKILL_BAR_H / 2 - 12
			if poke then
				self:Poke()
			end
		else
			self.skill_bar_root:Hide()
		end

		-- 3. Primed
		local text = c_text or (CONFIG.SHOW_SKILL_READY and pow and SkillReadyText(pow)) or nil
		if not text and self.guard_pow and self.guard_pow.persistdata then
			-- Guards have built up extra Meter that your next Heavy may consume.
			local charges = tonumber(self.guard_pow.persistdata.charges) or 0
			if charges > 0 then
				text = string.format(CONFIG.GUARD_METER_TEXT, charges)
			end
		end
		if text then
			if text ~= self.skill_ready then
				self.skill_text:SetGlyphColor(COLOR_FULL)
				self.skill_text:SetText(text)
				self.skill_text_root:ScaleTo(1.4, 1, 0.15, easing.outQuad)
				self:Poke()
			end
			-- Layout() places it, above the meter.
			self.skill_text_root:Show()
		else
			self.skill_text_root:Hide()
		end
		self.skill_ready = text

		if stocks_shown or frac or text then
			self.skill_root:Show()
		else
			self.skill_root:Hide()
		end
	end

	-- Official name from STRINGS.NAMES, or the fallback if there is none.
	local function GameName(key, fallback)
		local name = STRINGS and STRINGS.NAMES and STRINGS.NAMES[key]
		if type(name) == "string" and name ~= "" and not name:find("{", 1, true) then
			return name
		end
		return fallback
	end

	-- Per weapon: state -> name of the attack (or nil). Normal light attacks
	-- only have the name "Light" in the game and we leave them out.
	-- (states from stategraphs/sg_player_<weapon>.lua)
	local MOVE_NAMES = {}
	MOVE_NAMES[WEAPON_TYPES.CLEAVER] = CleaverMoveName

	MOVE_NAMES[WEAPON_TYPES.HAMMER] = function(owner, state)
		if state:find("fading_light_attack", 1, true) then
			return GameName("attack_hammer_fading_light", "Fading Light")
		elseif state == "spinning_heavy_attack_air" then
			return GameName("attack_hammer_heavy_air_spin", "Jumping Heavy Somersault")
		elseif state:find("^heavy_attack_") or state:find("^rolling_heavy_attack_jump") then
			return GameName("attack_hammer_heavy_attack", "Jumping Heavy Slam")
		elseif state:find("^heavy_overhead_slam") then
			return GameName("attack_hammer_heavy_slam", "Standing Heavy Slam")
		elseif state:find("^reverse_heavy_attack") then
			return GameName("attack_hammer_golf_swing_full", "Golf Swing")
		elseif state:find("^fading_heavy_spin") then
			return GameName("attack_hammer_lariat", "Spinning Heavy Lariat")
		elseif state:find("^skill_hammer_thump") then
			return GameName("attack_hammer_thump_tier0", "Order in the Court")
		end
		return nil
	end

	MOVE_NAMES[WEAPON_TYPES.POLEARM] = function(owner, state)
		if state:find("^multithrust_beam_attack") then
			return GameName("attack_polearm_multithrust_beam", "Sonic Stab")
		elseif state:find("^multithrust_attack") then
			return GameName("attack_polearm_multithrust", "Multi-Thrust")
		elseif state:find("^rolling_drill_attack") then
			return GameName("attack_polearm_drill", "Spinning Drill")
		elseif state:find("^fading_light_attack") then
			return GameName("attack_polearm_reverse", "Fading Light")
		elseif state:find("^polearm_jump_") then
			return GameName("attack_polearm_vault_strike", "Vault Strike")
		elseif state:find("^heavy_attack") or state == "combo_heavy_attack_pre" or state:find("^rolling_heavy_attack") then
			return GameName("attack_polearm_heavy_attack", "Jumping Heavy")
		elseif state == "skill_polearm_shove" then
			return GameName("attack_polearm_shove", "Crosscheck")
		elseif state:find("^skill_polearm_extend") then
			return GameName("attack_polearm_extend", "As-You-Will")
		elseif state == "skill_polearm_javelin" then
			return GameName("attack_polearm_javelin", "Javelin")
		elseif state:find("^skill_polearm_vault") then
			return "Pole Vault"
		end
		return nil
	end

	MOVE_NAMES[WEAPON_TYPES.CANNON] = function(owner, state)
		if state == "blast" then
			if owner.sg.mem.attack_id == "BIGBLAST" then
				return "Big Blast"
			end
			return GameName("attack_cannon_blast", "Blast")
		elseif state == "blast_TO_airshoot" then
			return GameName("attack_cannon_blast_to_airshoot", "Air Shot")
		elseif state == "blast_TO_airblast" then
			return GameName("attack_cannon_blast_to_airblast", "Air Blast")
		elseif state == "cannon_quickrise" then
			return GameName("attack_cannon_quick_rise", "Quick Rise")
		end
		-- mortar_shoot_weak, shockwave_shoot_strong, ...: the strength depends on your ammo.
		local kind, tier = state:match("^(%a+)_shoot_(%a+)$")
		if kind == "mortar" or kind == "shockwave" or kind == "backfire" then
			if tier == "weak" or tier == "medium" or tier == "strong" then
				return GameName("attack_cannon_" .. kind .. "_" .. tier,
					tier:sub(1, 1):upper() .. tier:sub(2) .. " " .. kind:sub(1, 1):upper() .. kind:sub(2))
			end
		end
		return nil
	end

	-- The bow and the striker have no names for their attacks in the game;
	-- these are our own descriptive names.
	MOVE_NAMES[WEAPON_TYPES.BOW] = function(owner, state)
		if state == "rolling_light_attack_shoot" then
			return "Rolling Shot"
		elseif state == "fading_light_attack_shoot" then
			return "Fading Shot"
		elseif state == "heavy_attack_shoot" then
			local speedmult = owner.sg.statemem and owner.sg.statemem.speedmult
			if type(speedmult) == "number" and speedmult < 0 then
				return "Backward Jumping Shot"
			end
			return "Jumping Shot"
		elseif state == "skill_bow_melee" then
			return GameName("attack_bow_bow_melee", "Swing")
		end
		return nil
	end

	MOVE_NAMES[WEAPON_TYPES.SHOTPUT] = function(owner, state)
		if state == "punch3" then
			return "Headbutt"
		elseif state:find("^rolling_tackle") then
			return "Rolling Tackle"
		elseif state:find("^fading_kick") then
			return "Bicycle Kick"
		elseif state:find("^reverse_throw") then
			return "Reverse Throw"
		elseif state:find("^lob_throw") then
			return "Lob"
		elseif state == "shotput_seek" then
			return "Seek"
		end
		return nil
	end

	---------------------------------------------------------------------------
	-- Layout
	--
	-- One rule places everything, for every weapon: whatever is on screen is
	-- stacked around the meter row with a fixed gap, so two elements can never
	-- overlap. The meter row (y = 0) holds the pips; without pips the first bar
	-- takes that spot. Below it, in order: timing bar, countdown bar, attack
	-- name, skill pips, skill bar. Above it: dodge bar, status text, skill text,
	-- flash text. When the part below the meter gets taller than the room above
	-- your character's head, the whole display moves up by the difference.
	function WeaponOverhead:Layout(dt)
		local gap = CONFIG.STACK_GAP
		local border = CONFIG.PIP_BORDER * 2
		local timing = self.timing_root:IsShown()
		local timer = self.timer_root:IsShown()
		local timing_h = CONFIG.TIMING_H + 18 -- the marker sticks out
		local timer_h = CONFIG.TIMER_H + border

		local meter_h = 0
		local timing_in_row, timer_in_row = false, false
		if self.pip_total_w > 0 then
			meter_h = CONFIG.PIP_H + border
		elseif timing then
			meter_h, timing_in_row = timing_h, true
		elseif timer then
			meter_h, timer_in_row = timer_h, true
		end

		local below, above = -meter_h / 2, meter_h / 2
		local function Down(root, h)
			local y = below - gap - h / 2
			root:SetPosition(0, y)
			below = y - h / 2
		end
		local function Up(root, h)
			local y = above + gap + h / 2
			root:SetPosition(0, y)
			above = y + h / 2
		end

		if timing then
			if timing_in_row then
				self.timing_root:SetPosition(0, 0)
			else
				Down(self.timing_root, timing_h)
			end
		end
		if timer then
			if timer_in_row then
				self.timer_root:SetPosition(0, 0)
			else
				Down(self.timer_root, timer_h)
			end
		end
		if self.move_root:IsShown() then
			Down(self.move_root, CONFIG.MOVE_FONT_SIZE * 0.8)
		end
		local skills = self.skill_root:IsShown()
		if skills and self.skill_pips_root:IsShown() then
			Down(self.skill_pips_root, CONFIG.SKILL_PIP_H + 6)
		end
		if skills and self.skill_bar_root:IsShown() then
			Down(self.skill_bar_root, CONFIG.SKILL_BAR_H + 6)
		end

		if self.dodge_root:IsShown() then
			Up(self.dodge_root, CONFIG.DODGE_BAR_H + 6)
		end
		if self.level_root:IsShown() then
			Up(self.level_root, CONFIG.LEVEL_FONT_SIZE * 0.8)
		end
		if skills and self.skill_text_root:IsShown() then
			Up(self.skill_text_root, CONFIG.SKILL_FONT_SIZE * 0.8)
		end
		if self.flash_root:IsShown() then
			Up(self.flash_root, CONFIG.FLASH_FONT_SIZE * 0.8)
		end

		-- Move up when the stack below the meter would reach your character. Up is
		-- quick; back down waits a moment, so it does not bob on every attack.
		local target = math.max(0, -below - CONFIG.STACK_ROOM)
		local lift = self.lift or 0
		if target >= lift then
			lift = math.min(target, lift + (dt or 0) * 600)
			self.lift_hold = 0.8
		else
			self.lift_hold = (self.lift_hold or 0) - (dt or 0)
			if self.lift_hold <= 0 then
				lift = math.max(target, lift - (dt or 0) * 200)
			end
		end
		self.lift = lift
	end

	function WeaponOverhead:UpdateExtras(dt)
		local owner = self.owner
		if not owner:IsLocal() then
			self.dodge_root:Hide()
			self.low_glow:Hide()
			return
		end

		-- Name of the attack as soon as you start it.
		if CONFIG.SHOW_MOVE_NAMES and owner.sg then
			local state = owner.sg:GetCurrentState()
			if state ~= self.move_state then
				self.move_state = state
				local fn = self.weapon_type and MOVE_NAMES[self.weapon_type]
				local name = fn and type(state) == "string" and fn(owner, state) or nil
				-- One attack often runs through multiple states (wind-up, swing, recovery):
				-- show the name only once. The greatsword has one state per attack.
				if name and (name ~= self.move_name or self.weapon_type == WEAPON_TYPES.CLEAVER) then
					local focus = owner.sg.statemem and owner.sg.statemem.focushit
					self:ShowMoveName(name, focus and COLOR_FOCUS or COLOR_AMMO)
				end
				self.move_name = name
			end
		end

		-- Invincible frames: small bar that drains during your dodge.
		local shown = false
		if CONFIG.SHOW_DODGE and owner.sg and owner.sg:HasStateTag("dodge") then
			local roller = owner.components and owner.components.playerroller
			local left = roller and roller.current_iframes
			if type(left) == "number" and left > 0 then
				local total = math.max(1, (roller:GetIframes() or 0) * ANIM_FRAMES)
				local frac = math.max(0, math.min(1, left / total))
				local w = math.max(1, CONFIG.DODGE_BAR_W * frac)
				self.dodge_fill:SetSize(w, CONFIG.DODGE_BAR_H)
				self.dodge_fill:SetPosition(-CONFIG.DODGE_BAR_W / 2 + w / 2, 0)
				shown = true
				self:Poke()
			end
		end
		if shown then
			self.dodge_root:Show()
		else
			self.dodge_root:Hide()
		end

		-- Low health: red glow that blinks.
		local health = owner.components and owner.components.health
		local low = false
		if CONFIG.SHOW_LOW_HEALTH and health and health.IsLow then
			local okl, is_low = pcall(health.IsLow, health)
			low = okl and is_low and not (health.IsDead and health:IsDead()) or false
		end
		if low then
			self.low_t = self.low_t + dt
			local has_pips = self.pip_total_w > 0
			local w = (has_pips and self.pip_total_w or 120) + 28
			local h = has_pips and (CONFIG.PIP_H + 28) or 12
			self.low_glow:SetSize(w, h)
			self.low_glow:SetMultColor({ 1, 0.1, 0.1, 0.45 + 0.35 * math.sin(self.low_t * 8) })
			self.low_glow:Show()
			self:Poke()
		else
			self.low_t = 0
			self.low_glow:Hide()
		end
	end

	---------------------------------------------------------------------------

	-- Weapons that are polled every frame (everything except the greatsword).
	local POLLED = {
		[MODE_GENERIC] = "RefreshGeneric",
		[MODE_CANNON] = "RefreshCannon",
		[MODE_BOW] = "RefreshBow",
		[MODE_SHOTPUT] = "RefreshShotput",
		[MODE_HAMMER] = "RefreshHammer",
	}

	function WeaponOverhead:Refresh(data)
		local mode = self:GetMode()
		if mode ~= self.mode then
			-- Different weapon: clean up the state of the previous weapon.
			self.mode = mode
			self.cannon_state = nil
			self.shotput_state = nil
			self.hammer_spins = nil
			self.bow_bonus = nil
			self.status_key = nil
			self.result = nil
			self.prev_state = nil
			self.plant_info = nil
			self.cd_max = nil
			self.meter = 0
			self:StopLevelAnim()
			self:StopFlashText()
			self:StopMoveName()
			self.level_root:Hide()
			self.timer_root:Hide()
			self.timing_root:Hide()
			self.full_flash:Hide()
			self:Poke()
			data = nil
		end

		local shown = false
		if mode == MODE_CLEAVER then
			shown = self:RefreshCleaver(data)
		elseif mode and POLLED[mode] then
			local state = self.owner.sg:GetCurrentState()
			self:TickResult()
			shown = self[POLLED[mode]](self, state)
			self.prev_state = state
		end

		if not shown then
			self:StopUpdating()
			self:Hide()
			return
		end

		self:Show()
		self:UpdatePosition()
		self:StartUpdating()
	end

	function WeaponOverhead:SafeCall(fn_name, ...)
		local args = { ... }
		local ok2, err2 = xpcall(function() return self[fn_name](self, table.unpack(args)) end, debug.traceback)
		if not ok2 then
			-- Log each function once, so that an error that recurs every frame does not
			-- flood the log but a second, different error is still visible.
			self._logged_errors = self._logged_errors or {}
			if not self._logged_errors[fn_name] then
				self._logged_errors[fn_name] = true
				Log(fn_name .. " error:", err2)
			end
			return false
		end
		return true
	end

	function WeaponOverhead:SafeRefresh(data)
		if not self:SafeCall("Refresh", data) then
			self:StopUpdating()
			self:Hide()
		end
	end

	function WeaponOverhead:UpdatePosition()
		if not self.parent then
			return -- not attached to the HUD yet (during the constructor)
		end
		local x, y = self:CalcLocalPositionFromEntity(self.owner)
		self:SetPosition(x, y + CONFIG.Y_OFFSET + (self.lift or 0))
	end

	-- Fade when nothing happens for a while.
	function WeaponOverhead:UpdateIdleFade(dt)
		if not CONFIG.IDLE_FADE then
			-- Switched off (possibly while faded): back to fully visible.
			if self.fade ~= 1 then
				self.fade = 1
				self.container:SetMultColorAlpha(1)
			end
			return
		end
		local sg = self.owner.sg
		if sg and (sg:HasStateTag("attack") or (sg.statemem and sg.statemem.heavyattack_combo)) then
			self:Poke()
		end
		self.idle_t = self.idle_t + dt
		local target = self.idle_t >= CONFIG.IDLE_DELAY and CONFIG.IDLE_ALPHA or 1
		if self.fade ~= target then
			if target > self.fade then
				self.fade = math.min(target, self.fade + dt / 0.1)
			else
				self.fade = math.max(target, self.fade - dt / math.max(0.05, CONFIG.IDLE_FADE_TIME))
			end
			self.container:SetMultColorAlpha(self.fade)
		end
	end

	function WeaponOverhead:OnUpdate(dt)
		if not self.owner or not self.owner:IsValid() then
			self:StopUpdating()
			self:Hide()
			return
		end
		dt = dt or 0
		self.last_dt = dt
		if self.mode and POLLED[self.mode] then
			self:SafeRefresh()
			if not self:IsShown() then
				return
			end
		end
		self:SafeCall("UpdateExtras", dt)
		self:SafeCall("UpdateSkill", dt)
		self:SafeCall("UpdateIdleFade", dt)
		self:SafeCall("Layout", dt)
		self:UpdatePosition()
	end

	---------------------------------------------------------------------------
	-- Hooking into the HUD: every player gets the widget in their follow_ui.

	local function HideHitCounterLevel(hitcounter)
		if CONFIG.HIDE_LEVEL_IN_HITCOUNTER and CONFIG.ENABLE_GREATSWORD
			and hitcounter and hitcounter.weaponlevel and not hitcounter._overhead_level_hidden
		then
			hitcounter._overhead_level_hidden = true
			hitcounter.weaponlevel:Hide()
		end
	end

	local function Attach(player)
		if not player or not player.follow_ui or player.follow_ui.removed then
			return
		end
		if player.follow_ui.weapon_overhead then
			return
		end
		local ok2, err2 = xpcall(function()
			player.follow_ui.weapon_overhead = player.follow_ui:AddChild(WeaponOverhead(player))
			HideHitCounterLevel(player.hitcounter)
		end, debug.traceback)
		if not ok2 then
			Log("Attach error:", err2)
		end
	end

	local old_attach = PlayerHud._AttachPlayerToHud
	PlayerHud._AttachPlayerToHud = function(self, player, ...)
		local ret = old_attach(self, player, ...)
		Attach(player)
		return ret
	end

	-- Hit counter slightly up so it does not overlap the pips.
	local old_hitcounter_pos = HitCounter.UpdatePosition
	HitCounter.UpdatePosition = function(self, ...)
		old_hitcounter_pos(self, ...)
		local follow_ui = self.owner and self.owner.follow_ui
		local overhead = follow_ui and follow_ui.weapon_overhead
		if overhead then
			HideHitCounterLevel(self)
			if overhead:IsShown() and overhead.mode ~= MODE_GENERIC then
				local x, y = self:GetPosition()
				self:SetPosition(x, y + CONFIG.HITCOUNTER_PUSH_UP + (overhead.lift or 0))
			end
		end
	end

	---------------------------------------------------------------------------
	-- Combo list in the pause screen
	--
	-- The game itself has no combo list; this one is put together by hand from
	-- the weapon's stategraph. The button icons follow your own bindings.

	local K_LIGHT = "<p bind='Controls.Digital.ATTACK_LIGHT' color=LIGHT_TEXT>"
	local K_HEAVY = "<p bind='Controls.Digital.ATTACK_HEAVY' color=LIGHT_TEXT>"
	local K_DODGE = "<p bind='Controls.Digital.DODGE' color=LIGHT_TEXT>"
	local K_THEN = " <p img='images/ui_ftf/arrow_right.tex' color=0 scale=0.4> "

	local function AttackName(key, fallback)
		local names = STRINGS and STRINGS.NAMES
		local name = names and names[key]
		if type(name) ~= "string" or name == "" or name:find("{", 1, true) then
			return fallback
		end
		return name
	end

	local function Row(keys, name, note)
		local line = keys .. "   <#BLUE>" .. name .. "</>"
		if note then
			line = line .. "  " .. note
		end
		return line
	end

	local function Header(text)
		return "\n<#RED>" .. text .. "</>"
	end

	-- Per weapon a function that returns the lines.
	local COMBOS = {}

	COMBOS[WEAPON_TYPES.CLEAVER] = function(player)
		-- How much meter a focus heavy costs (normally 2; a skill can lower it).
		local cost = 2
		local okc, c = pcall(function()
			return require("stategraphs.sg_player_cleaver_common").Fns.GetHeavyAttackCost(player)
		end)
		if okc and type(c) == "number" and c > 0 then
			cost = c
		end
		local helm = AttackName("attack_cleaver_heavyattack1", "Helmsmasher")
		local chin_up = AttackName("attack_cleaver_heavyattack2_up", "Rising Chinbuster")
		local chin_down = AttackName("attack_cleaver_heavyattack2_down", "Crashing Chinbuster")
		local neck = AttackName("attack_cleaver_heavyattack3", "Necktwister")
		local chin_true = AttackName("attack_cleaver_heavyattack2_flourish", "True Chinbuster")
		local neck_whirl = AttackName("attack_cleaver_heavyattack3_flourish", "Whirling Necktwister")
		local bash = AttackName("attack_cleaver_bash", "Gut Bash")
		local snaptap = AttackName("attack_cleaver_snaptap", "Snap Tap")
		local snapback = AttackName("attack_cleaver_snapback", "Snap Back")
		return {
			"<#RED>ATTACKS</>",
			Row(K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. K_LIGHT, "Light combo", "(builds Meter)"),
			Row(K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. "Back + " .. K_LIGHT, "Reverse spin slash", "(hits behind you; Light again to continue)"),
			Row(K_HEAVY, helm, "(always this one from standing)"),

			Header("FOLLOW-UP HEAVY"),
			"After a Light, Heavy, " .. bash .. " or Roll:",
			Row(K_HEAVY, helm, "(no direction)"),
			Row("Up + " .. K_HEAVY, chin_up, "(pushes enemies away)"),
			Row("Down + " .. K_HEAVY, chin_down, "(keeps enemies close)"),
			Row("Left/Right + " .. K_HEAVY, neck, "(hold with Meter to keep spinning)"),

			Header("DEFENSE"),
			Row(K_DODGE, "Guard", "(no direction, can hold)"),
			Row("Direction + " .. K_DODGE, "Dodge roll"),

			Header("COMBOS"),
			Row(K_HEAVY .. K_THEN .. "Direction + " .. K_DODGE, bash, "(keeps your LV)"),
			Row("Roll" .. K_THEN .. K_LIGHT, "Rolling slash"),
			Row("Roll" .. K_THEN .. "Back + " .. K_LIGHT, "Reverse slash", "(flips around, bonus damage)"),
			Row("Roll" .. K_THEN .. "Back + " .. K_HEAVY, neck, "(flips around)"),

			Header("FINISHERS"),
			"At LV 3, a Heavy that spends your last Meter becomes a finisher:",
			Row(K_HEAVY, helm, "(bigger version)"),
			Row("Up/Down + " .. K_HEAVY, chin_true, "(spinning backflip through the air)"),
			Row("Left/Right + " .. K_HEAVY, neck_whirl),

			Header("AFTER BLOCKING A HIT"),
			Row(K_LIGHT, snaptap),
			Row(K_HEAVY, snapback, "(stronger after a perfect Guard)"),

			Header("METER"),
			"Heavy with " .. tostring(cost) .. "+ Meter = <#BLUE>Focus Hit</>",
			"Focus Heavies in a row raise your LV",
		}
	end

	-- The lists below follow the stategraphs: from standing a direction never
	-- matters, "Back + button" only exists right after a dodge roll.
	local ROLL = "Roll" .. K_THEN

	COMBOS[WEAPON_TYPES.HAMMER] = function(player)
		local jump = GameName("attack_hammer_heavy_attack", "Jumping Heavy Slam")
		local spin = GameName("attack_hammer_heavy_air_spin", "Jumping Heavy Somersault")
		local slam = GameName("attack_hammer_heavy_slam", "Standing Heavy Slam")
		local fading = GameName("attack_hammer_fading_light", "Fading Light")
		local golf = GameName("attack_hammer_golf_swing_full", "Golf Swing")
		local lariat = GameName("attack_hammer_lariat", "Spinning Heavy Lariat")
		return {
			"<#RED>ATTACKS</>",
			Row(K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. K_LIGHT, "Light combo"),
			Row(K_HEAVY, jump, "(always this one from standing)"),

			Header("FOLLOW-UP HEAVY"),
			Row(K_LIGHT .. K_THEN .. K_HEAVY, jump),
			Row(K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. "tap " .. K_HEAVY, jump, "(short hop)"),
			Row(K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. "hold " .. K_HEAVY, spin, "(landing is a Focus Hit)"),
			Row(K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. "hold " .. K_HEAVY, slam, "(charge)"),

			Header("AFTER A DODGE ROLL"),
			Row(ROLL .. K_LIGHT, "Light finisher", "(skips to the third Light)"),
			Row(ROLL .. "Back + " .. K_LIGHT, fading, "(turns around)"),
			Row(ROLL .. K_HEAVY, jump),
			Row(ROLL .. "Back + hold " .. K_HEAVY, golf, "(charge)"),
			Row(fading .. K_THEN .. "hold " .. K_HEAVY, lariat, "(keep holding to spin)"),

			Header("FOCUS"),
			"Hit 2+ enemies with one swing = <#BLUE>Focus Hit</>",
			"Fully charged " .. slam .. " or " .. golf .. " = <#BLUE>Focus Hit</> + knockdown",
			"Full " .. lariat .. " (all spins) ends in a <#BLUE>Focus Hit</>",
		}
	end

	COMBOS[WEAPON_TYPES.POLEARM] = function(player)
		local jump = GameName("attack_polearm_heavy_attack", "Jumping Heavy")
		local multi = GameName("attack_polearm_multithrust", "Multi-Thrust")
		local drill = GameName("attack_polearm_drill", "Spinning Drill")
		local fading = GameName("attack_polearm_reverse", "Fading Light")
		return {
			"<#RED>ATTACKS</>",
			Row(K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. K_LIGHT, "Light combo"),
			Row(K_HEAVY, jump, "(always this one from standing)"),

			Header("FOLLOW-UPS"),
			Row(K_LIGHT .. K_THEN .. K_HEAVY, jump, "(also after the second Light)"),
			Row(K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. K_HEAVY, multi),
			Row(K_HEAVY .. K_THEN .. K_LIGHT .. K_THEN .. K_HEAVY, multi, "(shortcut)"),
			Row(K_HEAVY .. K_THEN .. K_HEAVY, jump, "(again)"),

			Header("AFTER A DODGE ROLL"),
			Row(ROLL .. K_LIGHT, drill),
			Row(ROLL .. "Back + " .. K_LIGHT, fading, "(turns around)"),
			Row(ROLL .. K_HEAVY, jump),
			Row(ROLL .. "Back + " .. K_HEAVY, jump, "(backwards)"),

			Header("FOCUS"),
			"Hit with the tip of your spear = <#BLUE>Focus Hit</>",
			drill .. ": hit 2+ enemies = <#BLUE>Focus Hit</>",
		}
	end

	COMBOS[WEAPON_TYPES.CANNON] = function(player)
		local K_SKILL = "<p bind='Controls.Digital.SKILL' color=LIGHT_TEXT>"
		local blast = GameName("attack_cannon_blast", "Blast")
		local airshot = GameName("attack_cannon_blast_to_airshoot", "Air Shot")
		local airblast = GameName("attack_cannon_blast_to_airblast", "Air Blast")
		local rise = GameName("attack_cannon_quick_rise", "Quick Rise")
		-- Shockwave / Mortar / Backfire: strength only depends on your ammo (80% / 50% of full).
		local max = 6
		local okm, m = pcall(function()
			return require("stategraphs.sg_player_common").Fns.Cannon_GetMaxAmmo(player)
		end)
		if okm and type(m) == "number" and m >= 1 then
			max = math.floor(m)
		end
		local strong = math.ceil(max * 0.8)
		local medium = math.ceil(max * 0.5)
		return {
			"<#RED>ATTACKS</>",
			Row(K_LIGHT, GameName("attack_cannon_shoot", "Shoot"), "(1 ammo)"),
			Row(K_HEAVY, blast, "(1 ammo, this is your dodge; still dodges when empty)"),

			Header("IN THE AIR (after a " .. blast .. ")"),
			Row(K_LIGHT, airshot, "(can repeat)"),
			Row(K_HEAVY, airblast, "(dodges again)"),
			Row(airblast .. K_THEN .. K_HEAVY, rise, "(late in the " .. airblast .. ")"),
			Row(K_DODGE, "Plant", "(as you land)"),

			Header("PLANTED"),
			Row(K_DODGE, "Plant", "(from standing; the cannon has no roll)"),
			Row("Plant" .. K_THEN .. K_DODGE, "Reload", "(time it for a fast reload)"),
			Row("Plant" .. K_THEN .. "hold " .. K_LIGHT, "Shockwave"),
			Row("Plant" .. K_THEN .. "hold " .. K_HEAVY, "Mortar"),
			Row("Plant" .. K_THEN .. "hold " .. K_SKILL, "Backfire"),
			string.format("These fire all your ammo: %d+ = Strong, %d+ = Medium, less = Weak", strong, medium),

			Header("KNOCKED DOWN"),
			Row(K_HEAVY, rise),

			Header("FOCUS"),
			"The last half of your clip are <#BLUE>Focus</> shots",
		}
	end

	COMBOS[WEAPON_TYPES.BOW] = function(player)
		return {
			"<#RED>ATTACKS</>",
			Row("hold " .. K_LIGHT, "Light shot", "(straight)"),
			Row("hold " .. K_HEAVY, "Jumping Shot", "(angled down)"),

			Header("AFTER A DODGE ROLL"),
			Row(ROLL .. K_LIGHT, "Rolling Shot", "(sliding)"),
			Row(ROLL .. "Back + " .. K_LIGHT, "Fading Shot", "(shoots behind you)"),
			Row(ROLL .. K_HEAVY, "Jumping Shot", "(keeps your roll speed)"),
			Row(ROLL .. "Back + " .. K_HEAVY, "Backward Jumping Shot"),

			Header("FOCUS"),
			"Release in the green zone = <#BLUE>Focus Hit</> (pierces enemies)",
			"After a Focus Light shot your next Heavy draws faster",
		}
	end

	COMBOS[WEAPON_TYPES.SHOTPUT] = function(player)
		return {
			"<#RED>ATTACKS</>",
			Row(K_LIGHT .. K_THEN .. K_LIGHT .. K_THEN .. K_LIGHT, "Punch, Punch, Headbutt", "(knockdown)"),
			Row(K_HEAVY, "Throw", "(with a ball in hand)"),
			Row(K_HEAVY, "Recall a ball", "(empty-handed)"),

			Header("AFTER A DODGE ROLL"),
			Row(ROLL .. K_LIGHT, "Rolling Tackle"),
			Row(ROLL .. "Back + " .. K_LIGHT, "Bicycle Kick", "(turns around)"),
			Row(ROLL .. K_HEAVY, "Sliding throw"),
			Row(ROLL .. "Back + " .. K_HEAVY, "Reverse Throw"),
			Row(ROLL .. K_HEAVY, "Instant recall", "(empty-handed)"),

			Header("BALLS"),
			"Punch, tackle or kick a ball in the air to spike it",

			Header("FOCUS"),
			"Throw right after catching = <#BLUE>Focus Throw</>",
			"A rebounding ball always deals <#BLUE>Focus Hits</>",
			"Spiking a Focus-thrown or rebounding ball keeps the Focus",
		}
	end

	-- Name of your current skill, for the bottom of each list.
	local function SkillLine(player)
		local pm = player and player.components and player.components.powermanager
		if not pm or not pm.GetCurrentSkillPower then
			return nil
		end
		local oks, _, id = pcall(pm.GetCurrentSkillPower, pm)
		if not oks or type(id) ~= "string" then
			return nil
		end
		local skills = STRINGS and STRINGS.ITEMS and STRINGS.ITEMS.POWERS and STRINGS.ITEMS.POWERS.SKILL
		local entry = skills and skills[id]
		local name = entry and entry.name
		-- Skip "[TEMP] ..." and names with an unfilled {name.x}.
		if type(name) ~= "string" or name == "" or name:find("[", 1, true) or name:find("{", 1, true) then
			return nil
		end
		return Row("<p bind='Controls.Digital.SKILL' color=LIGHT_TEXT>", name)
	end

	-- The given player, or else the first local player (pause can open without one).
	local function LocalPlayer(player)
		if player then
			return player
		end
		local all = rawget(_G, "AllPlayers")
		if all then
			for _, p in ipairs(all) do
				if p:IsValid() and p:IsLocal() then
					return p
				end
			end
		end
		return nil
	end

	local function AddComboPanel(screen, player)
		if not CONFIG.SHOW_COMBO_LIST or screen.weapon_overhead_combos then
			return
		end
		player = LocalPlayer(player)
		local inventory = player and player.components and player.components.inventory
		local weapon_type = inventory and inventory:GetEquippedWeaponType()
		local build = weapon_type and COMBOS[weapon_type]
		if not build then
			return
		end

		local width = CONFIG.COMBO_WIDTH
		local pad = 40
		local root = screen:AddChild(Widget("WeaponOverheadCombos"))
		root:SetOwningPlayer(player)
		root:SetClickable(false)

		local bg = NewSquare(root, { 0, 0, 0, CONFIG.COMBO_BG_ALPHA })
		local content = root:AddChild(Widget())

		local weapon_name = AttackName("weapon_" .. weapon_type:lower(), weapon_type)
		local title = content:AddChild(Text(FONTFACE.DEFAULT, CONFIG.COMBO_FONT_SIZE * 1.3, "", UICOLORS.LIGHT_TEXT_TITLE))
		title:LeftAlign()
		title:SetAutoSize(width)
		title:SetText(weapon_name .. " - combos")

		local body = content:AddChild(Text(FONTFACE.DEFAULT, CONFIG.COMBO_FONT_SIZE, "", UICOLORS.LIGHT_TEXT))
		body:OverrideLineHeightScale(1.15)
		body:LeftAlign()
		body:SetAutoSize(width)
		local lines = build(player)
		local skill_line = SkillLine(player)
		if skill_line then
			lines[#lines + 1] = Header("SKILL")
			lines[#lines + 1] = skill_line
		end
		body:SetText(table.concat(lines, "\n"))
		body:LayoutBounds("left", "below", title)
		body:Offset(0, -20)

		local w, h = content:GetSize()
		bg:SetSize(w + pad * 2, h + pad * 2)
		bg:LayoutBounds("center", "center", content)

		-- The panel sits just above the buttons at the bottom left and grows upward.
		-- If it would reach the share code / Discord boxes at the top (or the edge of
		-- the screen), it is scaled down until it fits.
		local scale = CONFIG.COMBO_SCALE
		local anchor = screen.closeButton
		if anchor then
			local screen_h = rawget(_G, "RES_Y") or (screen.bg and select(2, screen.bg:GetSize())) or 2160
			local _, btn_h = anchor:GetSize()
			local top_h = 0
			local joincode, discord = screen.online_joincode_button, screen.discord_sharing_setting
			if joincode then
				top_h = math.max(top_h, (select(2, joincode:GetSize())) or 0)
			end
			if discord then
				top_h = math.max(top_h, (select(2, discord:GetSize())) or 0)
			end
			local reserved_top = top_h > 0 and (top_h + 80) or 40
			local reserved_bottom = (btn_h or 120) + 110 + CONFIG.COMBO_Y
			local room = screen_h - reserved_top - reserved_bottom
			local panel_h = h + pad * 2
			if room > 200 and panel_h * scale > room then
				scale = room / panel_h
			end
			root:SetScale(scale)
			root:LayoutBounds("left", "above", anchor)
			root:Offset(CONFIG.COMBO_X, CONFIG.COMBO_Y)
		elseif screen.bg then
			root:SetScale(scale)
			root:LayoutBounds("left", "center", screen.bg)
			root:Offset(60, 80)
		end
		screen.weapon_overhead_combos = root
	end

	---------------------------------------------------------------------------
	-- Options: a button in the pause screen opens a dialog with one checkbox per
	-- feature. A change applies immediately and is saved in its own small file,
	-- so a new version of this script does not overwrite your choices.
	-- Positions and sizes stay in CONFIG at the top of this file.

	local OPTIONS_FILE = "weapon_overhead_options.txt"
	local OPTIONS = {
		{ id = "greatsword", label = "Greatsword meter", keys = { "ENABLE_GREATSWORD" } },
		{ id = "cannon", label = "Cannon shots", keys = { "ENABLE_CANNON" } },
		{ id = "bow", label = "Bow timing", keys = { "ENABLE_BOW" } },
		{ id = "striker", label = "Striker balls", keys = { "ENABLE_STRIKER" } },
		{ id = "hammer", label = "Hammer charge", keys = { "ENABLE_HAMMER" } },
		{ id = "town", label = "Show in town", keys = { "SHOW_IN_TOWN" } },
		{ id = "ownonly", label = "Only on my character", keys = { "ONLY_LOCAL_PLAYERS" } },
		{ id = "moves", label = "Attack names", keys = { "SHOW_MOVE_NAMES" } },
		{ id = "skills", label = "Skill row", keys = { "SHOW_SKILL_STOCKS", "SHOW_SKILL_TIMERS", "SHOW_SKILL_READY",
			"SHOW_SKILL_CHARGE", "SHOW_GREATSWORD_VARIANTS" } },
		{ id = "dodge", label = "Dodge bar", keys = { "SHOW_DODGE" } },
		{ id = "lowhealth", label = "Low health glow", keys = { "SHOW_LOW_HEALTH" } },
		{ id = "fade", label = "Fade when idle", keys = { "IDLE_FADE" } },
		{ id = "combos", label = "Combo list (this screen)", keys = { "SHOW_COMBO_LIST" } },
	}

	local function OptionValue(opt)
		return CONFIG[opt.keys[1]] and true or false
	end

	local function SetOption(opt, value)
		for _, key in ipairs(opt.keys) do
			CONFIG[key] = value and true or false
		end
	end

	local function SaveOptions()
		local lines = {}
		for _, opt in ipairs(OPTIONS) do
			lines[#lines + 1] = opt.id .. "=" .. (OptionValue(opt) and "1" or "0")
		end
		local oks, errs = pcall(function()
			TheSim:SetPersistentString(OPTIONS_FILE, table.concat(lines, "\n"), false)
		end)
		if not oks then
			Log("could not save options:", errs)
		end
	end

	local function LoadOptions()
		pcall(function()
			TheSim:GetPersistentString(OPTIONS_FILE, function(success, str)
				if not success or type(str) ~= "string" then
					return
				end
				for id, value in str:gmatch("([%w_]+)=([01])") do
					for _, opt in ipairs(OPTIONS) do
						if opt.id == id then
							SetOption(opt, value == "1")
						end
					end
				end
			end)
		end)
	end

	-- Let every overhead widget pick up changed options right away.
	local function RefreshAllWidgets()
		local all = rawget(_G, "AllPlayers")
		if not all then
			return
		end
		for _, p in ipairs(all) do
			local widget = p.follow_ui and p.follow_ui.weapon_overhead
			if widget then
				widget:Poke()
				widget:SafeRefresh()
			end
		end
	end

	local function OpenOptions(screen, player, button)
		local ConfirmDialog = require("screens.dialogs.confirmdialog")
		local CheckBox = require("widgets.checkbox")
		player = LocalPlayer(player)

		local dialog
		local function Close()
			SaveOptions()
			RefreshAllWidgets()
			TheFrontEnd:PopScreen(dialog)
			-- The combo list lives on the pause screen: add or remove it to match.
			if screen.weapon_overhead_combos and not CONFIG.SHOW_COMBO_LIST then
				screen.weapon_overhead_combos:Remove()
				screen.weapon_overhead_combos = nil
			elseif CONFIG.SHOW_COMBO_LIST then
				AddComboPanel(screen, player)
			end
		end

		dialog = ConfirmDialog(player, nil, true, MOD_NAME, "Changes are saved automatically.")
		dialog:SetMinWidth(1100)
		dialog:HideArrow()
		dialog:HideNoButton()
		dialog:CenterButtons()
		dialog:SetOnDoneFn(Close)
		dialog:SetCloseButton(Close)

		-- Two columns of checkboxes.
		local half = math.ceil(#OPTIONS / 2)
		local columns = {}
		for c = 1, 2 do
			columns[c] = dialog.contents:AddChild(Widget())
		end
		for i, opt in ipairs(OPTIONS) do
			local box = columns[i <= half and 1 or 2]:AddChild(CheckBox())
			box:SetSize(60, 60)
			box:SetTextSize(54)
			box:SetTextWidth(430)
			box:SetText(opt.label)
			box:SetValue(OptionValue(opt), true)
			box:SetOnChangedFn(function(value)
				SetOption(opt, value)
				RefreshAllWidgets()
			end)
		end
		columns[1]:LayoutChildrenInColumn(8, "left")
		columns[2]:LayoutChildrenInColumn(8, "left")
		columns[2]:LayoutBounds("after", "top", columns[1])
		columns[2]:Offset(80, 0)
		dialog.contents:Show()
		-- Without an anchor widget the dialog does not lay itself out when it opens,
		-- so do it here, now that the checkboxes are in.
		dialog:_LayoutDialog()

		TheFrontEnd:PushScreen(dialog)
		-- So a gamepad comes back to our button when the dialog closes.
		screen.last_focus = button
	end

	local function AddOptionsButton(screen, player)
		if not screen.bottom_left or not screen.manageMPButton then
			return
		end
		local templates = require("widgets.ftf.templates")
		local button = screen.bottom_left:AddChild(templates.Button(MOD_NAME))
		button:SetSecondary()
		button:SetOnClick(function()
			local ok4, err4 = xpcall(function() OpenOptions(screen, player, button) end, debug.traceback)
			if not ok4 then
				Log("Options error:", err4)
			end
		end)
		button:LayoutBounds("after", "center", screen.manageMPButton)
		button:Offset(20, 0)
		screen.weapon_overhead_options_button = button
	end

	LoadOptions()

	local okp, PauseScreen = pcall(require, "screens.pausescreen")
	if okp and type(PauseScreen) == "table" and PauseScreen._ctor then
		local old_pause_ctor = PauseScreen._ctor
		PauseScreen._ctor = function(self, player, ...)
			old_pause_ctor(self, player, ...)
			local ok3, err3 = xpcall(function() AddComboPanel(self, player) end, debug.traceback)
			if not ok3 then
				Log("ComboPanel error:", err3)
			end
			ok3, err3 = xpcall(function() AddOptionsButton(self, player) end, debug.traceback)
			if not ok3 then
				Log("OptionsButton error:", err3)
			end
		end

		-- Let our button slide in together with the game's own buttons.
		local old_animate_in = PauseScreen.AnimateIn
		if old_animate_in then
			PauseScreen.AnimateIn = function(self, ...)
				old_animate_in(self, ...)
				local button = self.weapon_overhead_options_button
				if not button then
					return
				end
				local ok5, err5 = xpcall(function()
					local x, y = button:GetPosition()
					button:SetMultColorAlpha(0)
					self:RunUpdater(Updater.Series({
						Updater.Wait(0.4),
						Updater.Parallel({
							Updater.Ease(function(v) button:SetMultColorAlpha(v) end, 0, 1, 0.1, easing.inOutQuad),
							Updater.Ease(function(v) button:SetPosition(v, y) end, x - 40, x, 0.2, easing.inOutQuad),
						}),
					}))
				end, debug.traceback)
				if not ok5 then
					button:SetMultColorAlpha(1)
					Log("OptionsButton animation error:", err5)
				end
			end
		end
	else
		Log("pausescreen not found; combo list and options disabled")
	end

	-- Players already attached to the HUD (if this script is loaded later).
	local function AttachAll()
		local players = rawget(_G, "AllPlayers")
		if players then
			for _, player in ipairs(players) do
				Attach(player)
			end
		end
	end
	AttachAll()

	-- In a hosted game your player can already be on the HUD but not yet in the
	-- player list when this script loads, so the pass above misses it. Keep
	-- checking; Attach does nothing for a player that already has the display.
	local ticker = rawget(_G, "TheDungeon") or rawget(_G, "TheWorld")
	if ticker and ticker.DoPeriodicTask then
		ticker:DoPeriodicTask(1, AttachAll)
	end

	Log("loaded")
end, debug.traceback)

if not ok then
	Log("ERROR while loading:", err)
end
