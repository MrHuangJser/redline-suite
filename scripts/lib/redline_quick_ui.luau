-- Redline Suite Live In-Car Native-Sprite Quick Menu (`scripts/lib/redline_quick_ui.luau`)
-- Renders a 6-tab GTA VI native-sprite `ui_kit.page` overlay while driving without
-- pausing engine or traffic audio. Shares a single settings owner with `Redline.luau`.

local QuickUI = {}
QuickUI.__index = QuickUI

local function hasNonAscii(s)
    if type(s) ~= "string" then
        return false
    end
    for i = 1, #s do
        if string.byte(s, i) >= 0x80 then
            return true
        end
    end
    return false
end

local function loadUiKit()
    local ok, kit = pcall(require, "ui_kit")
    if ok
        and type(kit) == "table"
        and type(kit.page) == "function"
        and type(kit.tick) == "function"
        and type(kit.is_open) == "function"
        and type(kit.toggle_open) == "function"
        and type(kit.toggle) == "function"
        and type(kit.slider) == "function"
        and type(kit.choice) == "function"
        and type(kit.action) == "function"
    then
        return kit
    end
    return nil
end

function QuickUI.new(host)
    if type(host) ~= "table" then
        return nil
    end
    local UI = loadUiKit()
    if UI == nil then
        return nil
    end

    local self = setmetatable({}, QuickUI)
    self._ui = UI
    self._host = host
    self._rows = {}
    self._dirty = true
    self._tail = 0
    self._warmedLocales = {}
    self._langCodes = {}

    local t = host.t

    local function styleOptions(idx, count)
        local out = {}
        for opt = 1, count do
            out[opt] = t("style_" .. idx .. "_opt_" .. opt)
        end
        return out
    end

    local function trafficOptions(prefix, count)
        local out = {}
        for opt = 1, count do
            out[opt] = t(prefix .. "_opt_" .. opt)
        end
        return out
    end

    local function compatOptions()
        return {
            t("compat_mode_1"),
            t("compat_mode_2"),
            t("compat_mode_3"),
        }
    end

    local function langOptions()
        local i18n = host.i18n
        local active = host.getActiveLocale()
        local activeName = (i18n.LOCALE_NAMES and i18n.LOCALE_NAMES[active]) or active
        local codes = { "auto" }
        local labels = { t("lang_auto_opt", activeName) }
        for _, code in ipairs(i18n.ORDER or { "en" }) do
            table.insert(codes, code)
            local display = (i18n.LOCALE_NAMES and i18n.LOCALE_NAMES[code]) or code
            table.insert(labels, display)
        end
        self._langCodes = codes
        return labels
    end

    local function langIndex()
        local cur = host.getLangSetting()
        for i, code in ipairs(self._langCodes) do
            if code == cur then
                return i
            end
        end
        return 1
    end

    local function headerRow(id, label)
        return { kind = "header", id = id, label = label }
    end

    local function optToggle(id, idx, descKey)
        local desc = if descKey then t(descKey) else ""
        return UI.toggle(t("row_" .. idx), host.getOption(idx), function(v)
            host.setOption(idx, v)
            self:sync()
        end, { id = id, detail = if desc ~= "" then { body = desc } else nil })
    end

    local function styleToggle(id, idx)
        return UI.toggle(t("style_" .. idx), host.getStyle(idx) ~= 0, function(v)
            host.setStyle(idx, if v then 1 else 0)
            self:sync()
        end, { id = id, detail = { body = t("style_" .. idx .. "_desc") } })
    end

    local function styleChoice(id, idx, count)
        return UI.choice(t("style_" .. idx), styleOptions(idx, count), host.getStyle(idx) + 1, function(_text, optIdx)
            host.setStyle(idx, math.clamp(optIdx - 1, 0, count - 1))
            self:sync()
        end, { id = id, detail = { body = t("style_" .. idx .. "_desc") } })
    end

    local function mixSlider(id, idx)
        return UI.slider(t("mix_" .. idx), {
            id = id,
            min = 0,
            max = 100,
            step = 10,
            value = host.getMixPercent(idx),
            format = "%d%%",
            detail = { body = t("mix_slider_desc") },
        }, function(v)
            host.setMixPercent(idx, v)
            self:sync()
        end)
    end

    local function mixToggle(id, idx)
        return UI.toggle(t("mix_" .. idx), host.getMixBool(idx), function(v)
            host.setMixBool(idx, v)
            self:sync()
        end, { id = id, detail = { body = t("mix_heat_desc") } })
    end

    local tv, tc, tr, ts = host.getTraffic()

    -- Tab 1: Overview & Volume (9 controls)
    local tab1Rows = {
        headerRow("hdr_suite", t("section_suite")),
        UI.toggle(t("master_label"), host.getMaster(), function(v)
            host.setMaster(v)
            self:sync()
        end, { id = "master", detail = { body = t("master_desc") } }),
        styleChoice("style1", 1, 4),
        headerRow("hdr_levels", t("group_1")),
        UI.slider(t("level_label"), {
            id = "level",
            min = 0,
            max = 100,
            step = 10,
            value = host.getLevelPercent(),
            format = "%d%%",
            detail = { body = t("level_slider_desc") },
        }, function(v)
            host.setLevelPercent(v)
            self:sync()
        end),
        mixSlider("mix3", 3),
        mixSlider("mix4", 4),
        mixSlider("mix5", 5),
        mixSlider("mix6", 6),
        mixSlider("mix7", 7),
        mixSlider("mix8", 8),
    }

    -- Tab 2: Traffic Audio (4 controls)
    local tab2Rows = {
        UI.slider(t("traffic_vol_label"), {
            id = "traffic_vol",
            min = 0,
            max = 100,
            step = 10,
            value = tv,
            format = "%d%%",
            detail = { body = t("traffic_vol_desc") },
        }, function(v)
            host.setTraffic(v, nil, nil, nil)
            self:sync()
        end),
        UI.choice(t("traffic_cabin_label"), trafficOptions("traffic_cabin", 4), tc + 1, function(_text, idx)
            host.setTraffic(nil, idx - 1, nil, nil)
            self:sync()
        end, { id = "traffic_cabin", disabled = (tv <= 0), detail = { body = t("traffic_cabin_desc") } }),
        UI.choice(t("traffic_range_label"), trafficOptions("traffic_range", 3), tr + 1, function(_text, idx)
            host.setTraffic(nil, nil, idx - 1, nil)
            self:sync()
        end, { id = "traffic_range", disabled = (tv <= 0), detail = { body = t("traffic_range_desc") } }),
        UI.choice(t("traffic_soft_label"), trafficOptions("traffic_soft", 3), ts + 1, function(_text, idx)
            host.setTraffic(nil, nil, nil, idx - 1)
            self:sync()
        end, { id = "traffic_soft", disabled = (tv <= 0), detail = { body = t("traffic_soft_desc") } }),
    }

    -- Tab 3: Engine & Shifts (8 controls)
    local tab3Rows = {
        optToggle("option6", 6, nil),
        optToggle("option7", 7, nil),
        optToggle("option8", 8, nil),
        optToggle("option5", 5, nil),
        styleChoice("style4", 4, 3),
        styleToggle("style11", 11),
        optToggle("option9", 9, nil),
        UI.toggle(t("row_18"), host.getOption(18), function(v)
            host.setOption(18, v)
            self:sync()
        end, { id = "option18", disabled = not host.getOption(9), detail = { body = t("row_18_desc") } }),
    }

    -- Tab 4: Exhaust & Flames (14 controls)
    local tab4Rows = {
        headerRow("hdr_pops", t("group_3")),
        optToggle("option1", 1, "row_1_desc"),
        optToggle("option2", 2, nil),
        optToggle("option15", 15, nil),
        optToggle("option16", 16, nil),
        optToggle("option13", 13, nil),
        optToggle("option4", 4, nil),
        headerRow("hdr_flames", t("group_4")),
        optToggle("option3", 3, nil),
        optToggle("option17", 17, nil),
        mixToggle("mix1", 1),
        mixToggle("mix2", 2),
        styleChoice("style2", 2, 7),
        styleChoice("style3", 3, 4),
        UI.toggle(t("flamecontact_label"), host.getContact(), function(v)
            host.setContact(v)
            self:sync()
        end, { id = "flamecontact", detail = { body = t("flamecontact_desc") } }),
        styleToggle("style10", 10),
    }

    -- Tab 5: Boost & Street (9 controls)
    local tab5Rows = {
        headerRow("hdr_boost", t("group_5")),
        optToggle("option10", 10, nil),
        optToggle("option11", 11, nil),
        optToggle("option14", 14, nil),
        optToggle("option12", 12, nil),
        headerRow("hdr_street", t("group_6")),
        styleToggle("style5", 5),
        styleToggle("style8", 8),
        styleToggle("style9", 9),
        styleToggle("style6", 6),
        styleToggle("style7", 7),
    }

    -- Tab 6: System (4 controls)
    local initialLangOpts = langOptions()
    local tab6Rows = {
        styleToggle("style12", 12),
        UI.choice(t("compat_label"), compatOptions(), host.getCompat() + 1, function(_text, idx)
            host.setCompat(idx - 1)
            self:sync()
        end, { id = "compat", detail = { body = t("compat_desc") } }),
        UI.choice(t("lang_label"), initialLangOpts, langIndex(), function(_text, idx)
            local code = self._langCodes[idx] or "auto"
            host.setLangSetting(code)
            self:refresh_locale()
            self:sync()
        end, { id = "lang", detail = { body = t("lang_desc") } }),
        UI.action(t("reset_label"), function()
            host.restore()
            self:refresh_locale()
            self:sync()
        end, { id = "reset", detail = { body = t("reset_desc") } }),
    }

    self._page = UI.page({
        title = t("menu_title"),
        backdrop = true,
        hints = {
            { "tab_left", t("quick_hint_tabs") },
            { "left", t("quick_hint_adjust") },
            { "accept", t("quick_hint_select") },
        },
        tabs = {
            { name = t("tab_1"), rows = tab1Rows },
            { name = t("tab_2"), rows = tab2Rows },
            { name = t("tab_3"), rows = tab3Rows },
            { name = t("tab_4"), rows = tab4Rows },
            { name = t("tab_5"), rows = tab5Rows },
            { name = t("tab_6"), rows = tab6Rows },
        },
        on_open = function()
            self:prewarm_glyphs()
            self:refresh_locale()
            self:sync()
        end,
        on_close = function()
            self._tail = math.max(self._tail, 0.5)
        end,
    })

    -- UI.page / Pause.new clones every row spec into new tables.
    -- Index the live row tables inside each tab's list by `id` so updates mutate
    -- what `ui_kit` actually renders.
    for _, tab in ipairs(self._page.tabs or {}) do
        local list = tab.list
        if list ~= nil and type(list.rows) == "table" then
            for _, r in ipairs(list.rows) do
                if type(r) == "table" and type(r.id) == "string" then
                    self._rows[r.id] = r
                end
            end
        end
    end

    self._helpers = {
        styleOptions = styleOptions,
        trafficOptions = trafficOptions,
        compatOptions = compatOptions,
        langOptions = langOptions,
        langIndex = langIndex,
    }

    self:prewarm_glyphs()
    self:refresh_locale()
    self:sync()
    return self
end

function QuickUI:prewarm_glyphs()
    local needText = self._ui.need_text
    if type(needText) ~= "function" then
        return
    end
    local i18n = self._host.i18n
    local active = self._host.getActiveLocale()

    -- Always pre-warm non-ASCII locale display names (e.g. "简体中文") so the
    -- Language selector renders cleanly even when the UI is currently in English.
    if not self._warmedLocales._names and type(i18n.LOCALE_NAMES) == "table" then
        self._warmedLocales._names = true
        local names = {}
        for _, name in pairs(i18n.LOCALE_NAMES) do
            if hasNonAscii(name) then
                table.insert(names, name)
            end
        end
        if #names > 0 then
            pcall(needText, table.concat(names, "\n"))
        end
    end

    if self._warmedLocales[active] then
        return
    end
    local catalog = i18n.LOCALES and i18n.LOCALES[active]
    if type(catalog) ~= "table" then
        return
    end
    local chunks = {}
    for _, v in pairs(catalog) do
        if hasNonAscii(v) then
            table.insert(chunks, v)
        end
    end
    self._warmedLocales[active] = true
    if #chunks > 0 then
        pcall(needText, table.concat(chunks, "\n"))
    end
end

function QuickUI:refresh_locale()
    local page = self._page
    local R = self._rows
    local t = self._host.t
    local H = self._helpers

    self:prewarm_glyphs()

    page.title = t("menu_title")
    page.extra_hints = {
        { "tab_left", t("quick_hint_tabs") },
        { "left", t("quick_hint_adjust") },
        { "accept", t("quick_hint_select") },
    }
    for i = 1, 6 do
        if page.tabs[i] ~= nil then
            page.tabs[i].name = t("tab_" .. i)
        end
    end

    local function setRow(id, label, body)
        local r = R[id]
        if r == nil then
            return
        end
        r.label = label
        if body ~= nil then
            if body ~= "" then
                r.detail = { body = body }
            else
                r.detail = nil
            end
        end
    end

    -- Section headers
    setRow("hdr_suite", t("section_suite"), nil)
    setRow("hdr_levels", t("group_1"), nil)
    setRow("hdr_pops", t("group_3"), nil)
    setRow("hdr_flames", t("group_4"), nil)
    setRow("hdr_boost", t("group_5"), nil)
    setRow("hdr_street", t("group_6"), nil)

    -- Tab 1
    setRow("master", t("master_label"), t("master_desc"))
    setRow("style1", t("style_1"), t("style_1_desc"))
    if R.style1 then R.style1.options = H.styleOptions(1, 4) end
    setRow("level", t("level_label"), t("level_slider_desc"))
    for i = 3, 8 do
        setRow("mix" .. i, t("mix_" .. i), t("mix_slider_desc"))
    end

    -- Tab 2
    setRow("traffic_vol", t("traffic_vol_label"), t("traffic_vol_desc"))
    setRow("traffic_cabin", t("traffic_cabin_label"), t("traffic_cabin_desc"))
    if R.traffic_cabin then R.traffic_cabin.options = H.trafficOptions("traffic_cabin", 4) end
    setRow("traffic_range", t("traffic_range_label"), t("traffic_range_desc"))
    if R.traffic_range then R.traffic_range.options = H.trafficOptions("traffic_range", 3) end
    setRow("traffic_soft", t("traffic_soft_label"), t("traffic_soft_desc"))
    if R.traffic_soft then R.traffic_soft.options = H.trafficOptions("traffic_soft", 3) end

    -- Tab 3..5 options
    for i = 1, 18 do
        local desc = if i == 1 then t("row_1_desc") elseif i == 18 then t("row_18_desc") else ""
        setRow("option" .. i, t("row_" .. i), desc)
    end

    -- Mix heat toggles
    setRow("mix1", t("mix_1"), t("mix_heat_desc"))
    setRow("mix2", t("mix_2"), t("mix_heat_desc"))

    -- Remaining styles
    local styleCounts = { [2] = 7, [3] = 4, [4] = 3 }
    for i = 2, 12 do
        setRow("style" .. i, t("style_" .. i), t("style_" .. i .. "_desc"))
        local cnt = styleCounts[i]
        if cnt and R["style" .. i] then
            R["style" .. i].options = H.styleOptions(i, cnt)
        end
    end
    setRow("flamecontact", t("flamecontact_label"), t("flamecontact_desc"))

    -- Tab 6
    local compatSuffix = if self._host.isSharing() then t("compat_sharing") else ""
    setRow("compat", t("compat_label") .. compatSuffix, t("compat_desc"))
    if R.compat then R.compat.options = H.compatOptions() end
    setRow("lang", t("lang_label"), t("lang_desc"))
    if R.lang then R.lang.options = H.langOptions() end
    setRow("reset", t("reset_label"), t("reset_desc"))
end

function QuickUI:sync()
    local R = self._rows
    local host = self._host
    local H = self._helpers

    if R.master then R.master.value = host.getMaster() == true end
    if R.level then R.level.value = math.clamp(host.getLevelPercent(), 0, 100) end
    for i = 1, 2 do
        local r = R["mix" .. i]
        if r then r.value = host.getMixBool(i) == true end
    end
    for i = 3, 8 do
        local r = R["mix" .. i]
        if r then r.value = math.clamp(host.getMixPercent(i), 0, 100) end
    end
    for i = 1, 18 do
        local r = R["option" .. i]
        if r then r.value = host.getOption(i) == true end
    end
    if R.option18 then
        R.option18.disabled = not (host.getOption(9) == true)
    end
    for i = 1, 12 do
        local r = R["style" .. i]
        if r then
            if r.kind == "choice" then
                r.index = math.clamp(host.getStyle(i) + 1, 1, math.max(1, #(r.options or {})))
            else
                r.value = host.getStyle(i) ~= 0
            end
        end
    end
    if R.flamecontact then R.flamecontact.value = host.getContact() == true end

    local tv, tc, tr, ts = host.getTraffic()
    local trafficMuted = tv <= 0
    if R.traffic_vol then R.traffic_vol.value = math.clamp(tv, 0, 100) end
    if R.traffic_cabin then
        R.traffic_cabin.index = math.clamp(tc + 1, 1, 4)
        R.traffic_cabin.disabled = trafficMuted
    end
    if R.traffic_range then
        R.traffic_range.index = math.clamp(tr + 1, 1, 3)
        R.traffic_range.disabled = trafficMuted
    end
    if R.traffic_soft then
        R.traffic_soft.index = math.clamp(ts + 1, 1, 3)
        R.traffic_soft.disabled = trafficMuted
    end

    if R.compat then
        local t = host.t
        local suffix = if host.isSharing() then t("compat_sharing") else ""
        R.compat.label = t("compat_label") .. suffix
        R.compat.index = math.clamp(host.getCompat() + 1, 1, 3)
    end
    if R.lang then
        R.lang.options = H.langOptions()
        R.lang.index = H.langIndex()
    end
    self._dirty = false
end

function QuickUI:mark_dirty()
    self._dirty = true
end

function QuickUI:is_open()
    return self._ui.is_open(self._page) == true
end

function QuickUI:open()
    if not self:is_open() then
        self:refresh_locale()
        self:sync()
        self._page:open()
    end
end

function QuickUI:close()
    if self:is_open() then
        self._page:close()
        self._tail = math.max(self._tail, 0.5)
    end
end

function QuickUI:toggle(isPaused)
    if self:is_open() then
        self:close()
    elseif not isPaused then
        self:open()
    end
end

function QuickUI:tick(dt, isPaused)
    local open = self:is_open()
    if isPaused and open then
        self:close()
        open = false
    end
    if open then
        if self._dirty then
            self:refresh_locale()
            self:sync()
        end
        self._tail = 0.5
        self._ui.tick(dt)
    elseif self._tail > 0 then
        self._tail = math.max(0, self._tail - math.max(0, tonumber(dt) or (1 / 30)))
        self._ui.tick(dt)
    end
end

function QuickUI:destroy()
    if self:is_open() then
        self._page:close()
    end
    if type(self._ui.close_all) == "function" and self._ui.busy and self._ui.busy() then
        self._ui.close_all()
    end
    self._tail = 0
end

return QuickUI
