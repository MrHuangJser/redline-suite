-- Redline Automotive Overhaul 1.1.0 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
-- Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
-- Redline Suite 1.1.0. Settings revision 9. VISE Extensions and VISE Plugins share one settings owner. No window, cursor or key bindings.
local bus,db=vise.events,vise.storage
if not (bus and bus.on and bus.emit) then
    vise.log("[Redline] Event bus unavailable. Component defaults active.")
    return
end
local okI18n,i18n=pcall(require,"redline_i18n")
if not (okI18n and type(i18n)=="table" and type(i18n.t)=="function") then
    local fallback={
        menu_title="Redline Suite",menu_desc="Engine, exhaust, rev matching and boost",toast_title="Redline",
        master_label="Enable Redline",master_desc="Keep individual choices when off.",
        row_1="Launch control pops",row_2="Lift-off pops and anti-lag",row_3="Exhaust flames",row_4="Traffic pops",
        row_5="Downshift rev-match blips",row_6="Engine running sound",row_7="Engine starts",row_8="Lift and shift accents",row_9="Electric motors",
        row_10="Turbo whistle and spool",row_11="Blow-off valve",row_12="Supercharger whine",row_13="Exhaust burble",
        row_14="Turbo flutter",row_15="Shift pops",row_16="Rev limiter pops",row_17="Big flames",row_18="EV intake sound",
        row_1_desc="Stopped with a tuned exhaust, hold brake, throttle and handbrake together (L2 + R2 + X on PlayStation). Handbrake + throttle alone free-revs.",
        row_18_desc="Optional air sound under load. Requires Electric motors.",
        level_fmt="Redline volume - {1}%",level_label="Redline volume",
        level_desc="Redline audio only. Lower by 10%, then wrap to 100%. Use VISE Plugins for left and right.",
        level_slider_desc="Master volume scale for Redline Suite audio only. Does not change game audio.",
        mix_1="Exhaust heat glow",mix_2="Hot exhaust smoke",mix_3="Engine and starts",mix_4="Player pops",
        mix_5="Turbo spool",mix_6="Supercharger",mix_7="Blow-off and flutter",mix_8="Downshift blips",
        mix_heat_desc="Requires Exhaust flames. Pops stay independent.",mix_vol_fmt="{1} volume - {2}%",
        mix_vol_desc="Select to lower by 10%. Wraps to 100% after mute. Use VISE Plugins for sliders.",
        mix_slider_desc="Adjust this component's mix level independently (0% mutes, 100% is default).",
        style_fmt="{1} - {2}",opt_off="Off",opt_on="On",
        style_1="Drive mode",style_1_opt_1="Street",style_1_opt_2="Quiet",style_1_opt_3="Race",style_1_opt_4="Show",
        style_1_desc="Street keeps your mix. Quiet holds pops. Show unlocks optional events.",
        style_2="Flame color",style_2_opt_1="Fitted",style_2_opt_2="Amber",style_2_opt_3="Blue",style_2_opt_4="Violet",style_2_opt_5="Red",style_2_opt_6="Green",style_2_opt_7="White",
        style_2_desc="Player flames only. Nitrous keeps its blue tint.",
        style_3="Flame size",style_3_opt_1="Normal",style_3_opt_2="Small",style_3_opt_3="Medium",style_3_opt_4="Large",
        style_3_desc="Player only. Heat, traffic and frame protection stay independent.",
        style_4="Engine character",style_4_opt_1="Auto",style_4_opt_2="Touring",style_4_opt_3="Sport",
        style_4_desc="Changes the engine load blend. No changes to power or gear ratios.",
        style_5="Crowd reactions",style_5_desc="Bystanders may watch, film, approach, cheer or disapprove.",
        style_6="Noise warnings",style_6_desc="Nearby officers can warn you after repeated loud events.",
        style_7="One star after warning",style_7_desc="Show only. Requires a visible warning and repeated noise.",
        style_8="Rev replies",style_8_desc="Show mode. Rev and release beside slow traffic. A nearby driver can rev back. Requires engine audio.",
        style_9="Parked alarms",style_9_desc="Show mode. Loud revs or pops near empty parked cars can set off several alarms.",
        style_10="Nitrous effects",style_10_desc="Requires fitted NOS. Follows burble and flame switches.",
        style_11="Room reflections",style_11_desc="Engine reflections in covered spaces. Changes apply on resume.",
        style_12="Add-on matching",style_12_desc="Only exact known aliases. Unknown vehicles keep original audio.",
        flamecontact_label="Ignite pedestrians on repeated hits",
        flamecontact_desc="Show only. Two large bursts must hit the same pedestrian. Fire can cause harm and attract police.",
        group_1="Audio levels",group_2="Engine and shifts",group_3="Pops and exhaust",group_4="Flames and heat",
        group_5="Turbo and supercharger",group_6="Street reactions",group_7="Compatibility and reset",group_8="Traffic audio",
        section_suite="Suite",
        section_fmt="{1}  >",section_desc="Open Redline settings.",
        home_root="<  Redline Suite",home_fmt="<  Redline Suite  /  {1}",home_desc="Return to all sections.",
        next_label="Next setting",next_fmt="Next setting  ({1}/{2})",next_desc="Cycle through settings when VISE is nearly full.",
        traffic_vol_fmt="Traffic engine volume - {1}%",traffic_vol_label="Traffic engine volume",
        traffic_vol_desc="Controls synthesized engine tone volume on nearby NPC traffic vehicles. 0% disables ambient traffic engine audio completely; 50% is the balanced default.",
        traffic_cabin_label="Traffic cabin insulation",
        traffic_cabin_opt_1="Off",traffic_cabin_opt_2="Light",traffic_cabin_opt_3="Balanced",traffic_cabin_opt_4="Heavy",
        traffic_cabin_desc="Reduces surrounding traffic engine volume while driving inside your own vehicle, with stronger insulation in first-person cockpit view so your own engine stays clear.",
        traffic_range_label="Traffic audible range",
        traffic_range_opt_1="Near (16 m)",traffic_range_opt_2="Balanced (24 m)",traffic_range_opt_3="Far (34 m)",
        traffic_range_desc="Sets how far nearby traffic engine audio reaches and how quickly distant cars fade out. Near keeps busy intersections tight; Far widens street presence.",
        traffic_soft_label="Traffic tone softness",
        traffic_soft_opt_1="Crisp (Raw)",traffic_soft_opt_2="Natural",traffic_soft_opt_3="Soft",
        traffic_soft_desc="Smooths high-frequency exhaust harshness on everyday stock commuters while letting modified sports traffic retain a more distinct mechanical note.",
        tab_1="Overview & Volume",tab_2="Traffic Audio",tab_3="Engine & Shifts",
        tab_4="Exhaust & Flames",tab_5="Boost & Street",tab_6="System",
        compat_label="Exhaust compatibility",
        compat_mode_1="Auto",compat_mode_2="Share",compat_mode_3="Full",compat_sharing=" (sharing)",
        compat_fmt="Exhaust compatibility - {1}{2}",
        compat_desc="Auto detects KZIOX and Backfire.asi. Share holds exhaust and turbo. Full uses your saved choices.",
        lang_label="Language",lang_auto_opt="Auto ({1})",
        lang_auto_fmt="Language - Auto ({1})",lang_explicit_fmt="Language - {1}",
        lang_desc="Auto follows VISE or game language (defaults to English). Select to switch.",
        pause_top_label="Show in Pause Menu",
        pause_top_desc="Pin Redline Suite directly on the top-level Pause Menu in addition to VISE Plugins.",
        quick_hint_tabs="Switch Tab",quick_hint_adjust="Adjust",quick_hint_select="Select",quick_hint_close="Close",
        quick_footer="Live In-Car Quick Menu (Ctrl+F7)",
        reset_label="Restore defaults",reset_desc="Reset settings. Downshift blips and EV intake default to off.",
        notice_backfire_held="Backfire.asi detected. Redline exhaust effects held.",
        notice_backfire_full="Backfire.asi detected. Full mode allows overlapping exhaust.",
        notice_kziox_held="KZIOX detected. Redline exhaust and turbo effects held.",
        notice_kziox_full="KZIOX detected. Full mode allows overlapping effects.",
        install_suite_files="suite files",install_sep=", ",
        notice_install_fmt="Check {1}. Install the latest full Redline download.",
    }
    i18n={
        ORDER={"en"},LOCALE_NAMES={en="English"},LOCALES={en=fallback},
        normalize=function(tag) return tag=="auto" and "auto" or tag=="en" and "en" or nil end,
        detect_game_locale=function() return nil end,
        resolve=function() return "en" end,
        set_locale=function() return "en" end,
        get_locale=function() return "en" end,
        t=function(k,...)
            local s=fallback[k] or tostring(k)
            if select("#",...)==0 then return s end
            local a={...}
            return (s:gsub("{([1-9])}",function(idx) return tostring(a[tonumber(idx)] or "") end))
        end,
    }
end
local t=i18n.t
local langKey="redline.lang.v1"
local readLang,savedLang=pcall(function() return db.get(langKey) end)
local langSetting="auto"
if readLang and type(savedLang)=="string" and savedLang~="" then
    local norm=i18n.normalize(savedLang)
    if norm=="auto" or (norm and i18n.resolve(norm,nil,nil)==norm) then langSetting=norm end
end
local hostLang,gameLang=nil,i18n.detect_game_locale()
local activeLocale=i18n.set_locale(i18n.resolve(langSetting,hostLang,gameLang))
local loggedAutoLang=activeLocale
local saveLang,localeDirty=false,false
local nativeReadySeen=gameLang~=nil
local langPollTimer=0
local function langLabel()
    local display=i18n.LOCALE_NAMES[activeLocale] or activeLocale
    if langSetting=="auto" then return t("lang_auto_fmt",display) end
    local explicitName=i18n.LOCALE_NAMES[langSetting] or display
    return t("lang_explicit_fmt",explicitName)
end

local rowCount=18
local key="redline.suite.v1"
local order={1,2,15,16,13,3,17,4,5,6,7,8,9,18,10,11,14,12}
local function rowLabel(i) return t("row_"..i) end
local function rowDesc(i) return i==1 and t("row_1_desc") or i==18 and t("row_18_desc") or "" end
-- Preserve the original 17 settings and event layout, including on rollback.
local airKey="redline.evair.v1"
local defaults,off="11110"..string.rep("1",12).."0",string.rep("0",rowCount)
local flags,master=defaults,true
local ok,saved=pcall(function() return db.get(key) end)
if ok and type(saved)=="string" and #saved==19 and saved:match("^R[01]+$") then
    master=saved:sub(2,2)=="1"
    flags=saved:sub(3).."0"
end
local readAir,savedAir=pcall(function() return db.get(airKey) end)
if readAir and savedAir=="1" then flags=flags:sub(1,17).."1" end
local saveAir=false
local send,save=true,false
local initialized,changed=false,false
local function syncResolvedLocale()
    local nextLocale=i18n.set_locale(i18n.resolve(langSetting,hostLang,gameLang))
    if nextLocale~=activeLocale then
        activeLocale=nextLocale
        localeDirty,changed,send=true,true,true
        if langSetting=="auto" and activeLocale~=loggedAutoLang then
            loggedAutoLang=activeLocale
            vise.log("[Redline] Language auto -> "..activeLocale)
        end
    end
end
local function setLangSetting(value)
    local norm=i18n.normalize(value)
    if not norm then return end
    if norm~="auto" and i18n.resolve(norm,nil,nil)~=norm then return end
    if norm==langSetting then return end
    langSetting=norm
    local nextLocale=i18n.set_locale(i18n.resolve(langSetting,hostLang,gameLang))
    if nextLocale~=activeLocale then
        activeLocale=nextLocale
        localeDirty=true
    end
    loggedAutoLang=activeLocale
    saveLang,changed,send=true,true,true
end
local function cycleLang()
    local choices={"auto"}
    for _,code in i18n.ORDER do table.insert(choices,code) end
    local idx=1
    for i,code in choices do
        if code==langSetting then idx=i break end
    end
    setLangSetting(choices[idx%#choices+1])
end
bus.on("redline.lang.host",function(raw)
    if raw~=nil and type(raw)~="string" then return end
    local nextHost=(type(raw)=="string" and raw~="") and i18n.normalize(raw) or nil
    if nextHost=="auto" then nextHost=nil end
    if nextHost==hostLang then return end
    hostLang=nextHost
    syncResolvedLocale()
end)
bus.on("redline.editlang",function(raw)
    if type(raw)~="string" or raw=="" then return end
    if raw=="next" or raw=="+" then cycleLang() else setLangSetting(raw) end
end)

local compatKey="redline.compat.v1"
local read,value=pcall(function() return db.get(compatKey) end)
local compat=(read and (value=="1" or value=="2")) and tonumber(value) or 0
local dirtyMode,detected,external=false,false,false
local function sharing() return compat==1 or (compat==0 and (detected or external)) end
local function compatLabel()
    local modeText=t("compat_mode_"..(compat+1))
    return t("compat_fmt",modeText,sharing() and t("compat_sharing") or "")
end
local function setMode(n)
    if n==compat then return end
    compat,dirtyMode,send,changed=n,true,true,true
end
local function notice(msg)
    vise.log("[Redline] "..msg)
    local ui=vise.gameui
    if ui and type(ui.notice)=="function" and type(ui.available)=="function" then
        local okUi,ready=pcall(ui.available)
        if okUi and ready then pcall(ui.notice,"toast",t("toast_title"),msg,nil,5) end
    end
end
bus.on("redline.backfire",function(found)
    if type(found)~="boolean" or external==found then return end
    external,send,changed=found,true,true
    if found then notice(sharing() and t("notice_backfire_held") or t("notice_backfire_full")) end
end)
local reported=false
bus.on("redline.install",function(result)
    if reported or type(result)~="string" or not result:match("^I[0-7]$") then return end
    reported=true
    local n=tonumber(result:sub(2))
    if n==0 then return end
    local missing={}
    if bit32.band(n,1)~=0 then table.insert(missing,"EngineToneAudio") end
    if bit32.band(n,2)~=0 then table.insert(missing,"OverrunAudio") end
    if bit32.band(n,4)~=0 then table.insert(missing,t("install_suite_files")) end
    notice(t("notice_install_fmt",table.concat(missing,t("install_sep"))))
end)
local elapsed,scan=0,1
local times={0,1,5}
local function inspect()
    local list=vise.perf.stats().scripts
    if type(list)~="table" then return nil end
    for _,row in list do
        if type(row)=="table" and type(row.name)=="string" then
            local path=row.name:lower():gsub("\\","/")
            local leaf=path:match("([^/]+)$") or ""
            if leaf=="kz_exhaust" or leaf=="kz_exhaust.luau" or leaf=="kz_exhaust.lua" then return true end
        end
    end
    return false
end
local function scanStartup(dt)
    elapsed+=math.max(0,dt or 0)
    if elapsed<times[scan] then return end
    scan+=1
    local valid,found=pcall(inspect)
    if valid and found~=nil and found~=detected then
        detected,send,changed=found,true,true
        if found then
            scan=#times+1
            notice(sharing() and t("notice_kziox_held") or t("notice_kziox_full"))
        end
    end
    if scan>#times and not detected then
        vise.log(valid and found~=nil and "[Redline] No kz_exhaust entry in startup script list." or "[Redline] Script list unavailable. Use Share for another exhaust mod.")
    end
end
local function refresh() send=true end
bus.on("redline.request",refresh)
bus.on("overrun.renderer",refresh)
-- Keep the original toggle protocol intact. Each gain is 0..10, with A = approved mix.
local mixKey,normal="redline.mix.v1","11AAAAAA"
local function mixTitle(i) return t("mix_"..i) end
local function valid(v) return type(v)=="string" and #v==8 and v:match("^[01][01][0-9A]+$") end
local loaded,preset=pcall(function() return db.get(mixKey) end)
local mix,saveMix=loaded and valid(preset) and preset or normal,false
-- Volume is independent of Enable Redline, top speed, heat and the component mix.
local levelKey="redline.level.v1"
local readLevel,savedLevel=pcall(function() return db.get(levelKey) end)
local level=readLevel and type(savedLevel)=="string" and savedLevel:match("^[0-9A]$") or "A"
local saveLevel,resetId=false,nil
local function levelLabel() return t("level_fmt",10*tonumber(level,16)) end
local function setLevel(v)
    if type(v)~="string" or not v:match("^[0-9A]$") or level==v then return end
    level,saveLevel,send,changed=v,true,true,true
end
bus.on("redline.editlevel",setLevel)
bus.on("redline.resetvolume",function(id)
    if type(id)~="string" or #id~=16 or not id:match("^[0-9A-F]+$") then return end
    local okPrior,prior=pcall(function() return db.get("redline.lastVolumeReset") end)
    if okPrior and prior==id then pcall(bus.emit,"redline.boost","K"..id) return end
    level,saveLevel,resetId="A",true,id
    mix,saveMix,changed,send=mix:sub(1,2).."AAAAAA",true,true,true
end)
local function setMix(i,v)
    if mix:sub(i,i)==v then return end
    mix=mix:sub(1,i-1)..v..mix:sub(i+1)
    changed,send,saveMix=true,true,true
end
local function mixLabel(i)
    return t("mix_vol_fmt",mixTitle(i),tostring(tonumber(mix:sub(i,i),16)*10))
end
bus.on("redline.editmix",function(v)
    if type(v)~="string" or #v~=8 or not v:match("^[01.][01.][0-9A.]+$") then return end
    for i=1,8 do
        local code=v:sub(i,i)
        if code~="." then setMix(i,code) end
    end
end)
-- Versioned separately so older builds never misread style values as switches.
local styleOptionCounts={4,7,4,3,2,2,2,2,2,2,2,2}
local styleCount=#styleOptionCounts
local styleKey,standard="redline.style.v1","000011000111"
local style,styleSave=standard,false
local function setStyle(edit,opening)
    if type(edit)~="string" or #edit~=styleCount then return end
    local result=style
    for i,count in styleOptionCounts do
        local c=edit:sub(i,i)
        if c~="." or opening then
            local n=c:match("^%d$") and tonumber(c) or nil
            if not n or n>=count then return end
            result=result:sub(1,i-1)..c..result:sub(i+1)
        end
    end
    if result==style then return end
    style=result
    if not opening then styleSave,send,changed=true,true,true end
end
local loadedStyle,priorStyle=pcall(function()return db.get(styleKey)end)
if loadedStyle then setStyle(priorStyle,true) end
local function styleOptionLabel(i,optIndex)
    if i<=4 then return t("style_"..i.."_opt_"..optIndex) end
    return optIndex==1 and t("opt_off") or t("opt_on")
end
local function styleLabel(i)
    local idx=tonumber(style:sub(i,i))+1
    return t("style_fmt",t("style_"..i),styleOptionLabel(i,idx))
end
local function styleDesc(i) return t("style_"..i.."_desc") end
bus.on("redline.editstyle",function(edit)setStyle(edit,false)end)
local fireKey="redline.contact.v1"
local readFire,storedFire=pcall(function()return db.get(fireKey) end)
local contact,saveContact=readFire and storedFire=="1",false
local trafficKey="redline.traffic.v1"
local TRAFFIC_CABIN={{1.00,0.85},{0.75,0.55},{0.55,0.38},{0.35,0.22}}
local TRAFFIC_RANGE={{16,18,2.6},{24,26,2.2},{34,36,1.8}}
local TRAFFIC_SOFT={{0.00,0.00},{0.38,0.18},{0.58,0.32}}
local trafficVol,trafficCabin,trafficRange,trafficSoft=50,2,1,1
local saveTraffic=false
local function trafficSnapshot()
    return string.format("%d,%d,%d,%d",trafficVol,trafficCabin,trafficRange,trafficSoft)
end
local function trafficEnginePayload(useDefaults,isMaster)
    local vol=useDefaults and 50 or (isMaster and trafficVol or 0)
    local ci=useDefaults and 2 or trafficCabin
    local ri=useDefaults and 1 or trafficRange
    local si=useDefaults and 1 or trafficSoft
    local tVol=(vol/100)*0.50
    local cp=TRAFFIC_CABIN[ci+1] or TRAFFIC_CABIN[3]
    local rp=TRAFFIC_RANGE[ri+1] or TRAFFIC_RANGE[2]
    local sp=TRAFFIC_SOFT[si+1] or TRAFFIC_SOFT[2]
    return string.format("%.3f,%.3f,%.3f,%d,%d,%.2f,%.3f,%.3f",
        tVol,cp[1],cp[2],rp[1],rp[2],rp[3],sp[1],sp[2])
end
local function parseTrafficField(tok,minV,maxV,cur,allowWildcard)
    if allowWildcard and tok=="." then return cur end
    if type(tok)~="string" or not tok:match("^%d+$") then return nil end
    local n=tonumber(tok)
    if not n or n<minV or n>maxV then return nil end
    return n
end
local function applyTrafficString(raw,opening)
    if type(raw)~="string" then return end
    local a,b,c,d=raw:match("^([^,]+),([^,]+),([^,]+),([^,]+)$")
    if not a then return end
    local wild=not opening
    local nv=parseTrafficField(a,0,100,trafficVol,wild)
    local nc=parseTrafficField(b,0,3,trafficCabin,wild)
    local nr=parseTrafficField(c,0,2,trafficRange,wild)
    local ns=parseTrafficField(d,0,2,trafficSoft,wild)
    if nv==nil or nc==nil or nr==nil or ns==nil then return end
    if nv==trafficVol and nc==trafficCabin and nr==trafficRange and ns==trafficSoft then return end
    trafficVol,trafficCabin,trafficRange,trafficSoft=nv,nc,nr,ns
    if not opening then saveTraffic,send,changed=true,true,true end
end
local function setTraffic(vol,cabin,range,soft)
    local nv=vol~=nil and math.clamp(math.floor(vol+0.5),0,100) or trafficVol
    local nc=cabin~=nil and math.clamp(math.floor(cabin+0.5),0,3) or trafficCabin
    local nr=range~=nil and math.clamp(math.floor(range+0.5),0,2) or trafficRange
    local ns=soft~=nil and math.clamp(math.floor(soft+0.5),0,2) or trafficSoft
    if nv==trafficVol and nc==trafficCabin and nr==trafficRange and ns==trafficSoft then return end
    trafficVol,trafficCabin,trafficRange,trafficSoft=nv,nc,nr,ns
    saveTraffic,send,changed=true,true,true
end
local readTraffic,savedTraffic=pcall(function() return db.get(trafficKey) end)
if readTraffic then applyTrafficString(savedTraffic,true) end
local function trafficVolLabel() return t("traffic_vol_fmt",trafficVol) end
local function trafficCabinLabel() return t("style_fmt",t("traffic_cabin_label"),t("traffic_cabin_opt_"..(trafficCabin+1))) end
local function trafficRangeLabel() return t("style_fmt",t("traffic_range_label"),t("traffic_range_opt_"..(trafficRange+1))) end
local function trafficSoftLabel() return t("style_fmt",t("traffic_soft_label"),t("traffic_soft_opt_"..(trafficSoft+1))) end
bus.on("redline.edittraffic",function(raw) applyTrafficString(raw,false) end)
bus.on("redline.editcontact",function(raw)
    local v=nil
    if raw=="1" or raw==true then v=true
    elseif raw=="0" or raw==false then v=false end
    if v~=nil and contact~=v then contact,saveContact,send,changed=v,true,true,true end
end)
local function publish(bits,reset)
    local effective=reset and standard or style
    local selected=effective:sub(1,1)
    if not reset and not master then effective="000000000000"
    elseif selected=="1" or (sharing() and not reset) then
        effective=effective:sub(1,4).."000000"..effective:sub(11)
        if selected=="1" then bits="0000".."0"..bits:sub(6,7).."0"..bits:sub(9,12).."00000"..bits:sub(18) end
    elseif selected~="3" then
        effective=effective:sub(1,6).."000"..effective:sub(10)
    elseif bits:sub(2,2)~="1" then
        effective=effective:sub(1,6).."0"..effective:sub(8)
    end
    if effective:sub(6,6)=="0" then effective=effective:sub(1,6).."0"..effective:sub(8) end
    bus.emit("redline.style",effective)
    bus.emit("redline.contact",not reset and master and contact and not sharing() and selected=="3"
        and bits:sub(3,3)=="1" and bits:sub(17,17)=="1" and "1" or "0")
    local v=reset and normal or mix
    local scale=reset and "A" or level
    bus.emit("redline.level",scale)
    bus.emit("redline.boost","G"..scale)
    bus.emit("enginetone.motion","G"..scale..v:sub(3,3))
    bus.emit("redline.mix",v)
    bus.emit("redline.boost","V"..v:sub(5))
    bus.emit("redline.options",bits:sub(1,17))
    -- Only the optional EV air layer. The synth ramps it without restarting the motor.
    bus.emit("enginetone.motion",(bits:sub(9,9)=="1" and bits:sub(18,18)=="1") and "A1" or "A0")
    bus.emit("redline.boost","B"..bits:sub(10,14))
    bus.emit("redline.traffic",trafficEnginePayload(reset==true,master))
end
local function enabled(i)
    if i==0 then return master end
    return flags:sub(i,i)=="1"
end
local function change(i,on)
    if type(on)~="boolean" or on==enabled(i) then return end
    if i==0 then master=on else
        flags=flags:sub(1,i-1)..(on and "1" or "0")..flags:sub(i+1)
    end
    send=true
    if i==18 then saveAir=true else save=true end
end
local function restore()
    contact,saveContact=false,true
    trafficVol,trafficCabin,trafficRange,trafficSoft,saveTraffic=50,2,1,1,true
    setStyle(standard,false)
    setLevel("A")
    mix,saveMix,changed=normal,true,true
    setMode(0)
    flags,master,send,save,saveAir=defaults,true,true,true,true
end
bus.on("redline.editreset",function(raw)
    if raw=="1" or raw==true then restore() end
end)


local menuLib,bridge,page
local failures,retry=0,0
local function snapshot()
    return "R"..(master and "1" or "0")..flags
end

-- Only edited fields cross from the native Pause page. Keep other mods' events
-- and any unrelated edits made through Extensions while paused intact.
bus.on("redline.edit",function(mask)
    if type(mask)~="string" then return end
    local mode=nil
    if (#mask==rowCount+3 or #mask==rowCount+2) and mask:match("^C[012]") then
        mode=tonumber(mask:sub(2,2))
        mask=mask:sub(3)
    end
    if #mask==18 then mask=mask.."." end -- previous panel, no EV field
    if #mask~=rowCount+1 or not mask:match("^[01.]+$") then return end
    if mode then setMode(mode) end
    for i=0,rowCount do
        local v=mask:sub(i+1,i+1)
        if v~="." then change(i,v=="1") end
    end
    changed,send=true,true
end)

-- The VISE library aggregates other add-ons and routes by unique menu id.
-- Only publish the visible Redline rows. VISE combines all scripts into
-- one bounded document. Keep all 43 original callbacks and setting IDs.
local compact,showRows,activeSection=false,nil,0
local groupItems={
    {"level","mix3","mix4","mix5","mix6","mix7","mix8"},
    {"option6","option7","option8","option5","style4","style11","option9","option18"},
    {"option1","option2","option15","option16","option13","option4"},
    {"option3","option17","mix1","mix2","style2","style3","flamecontact","style10"},
    {"option10","option11","option14","option12"},
    {"style5","style8","style9","style6","style7"},
    {"style12","compat","lang","reset"},
    {"traffic_vol","traffic_cabin","traffic_range","traffic_soft"},
}
local function organize(p)
    if type(p._items)~="table" or type(p._items_by_id)~="table" then return end
    local all=p._items_by_id
    local home={"master","style1"}
    local flat=table.clone(home)
    local pos=1
    for i,items in groupItems do
        local sectionId="section"..i
        table.insert(home,sectionId)
        for _,itemId in items do table.insert(flat,itemId) end
        p:add_action(sectionId,t("section_fmt",t("group_"..i)),t("section_desc"),function() showRows(i) end)
    end
    p:add_action("home",t("home_root"),t("home_desc"),function() showRows(0) end)
    p:add_action("next",t("next_label"),t("next_desc"),function()
        pos=pos%#flat+1
        showRows(0)
    end)
    showRows=function(i)
        activeSection=i
        local visible={}
        if compact then
            visible[1]=all.next
            visible[2]=all[flat[pos]]
            p:set_label("next",t("next_fmt",pos,#flat))
        elseif i==0 then
            for _,id in home do table.insert(visible,(assert(all[id]))) end
        else
            local items=groupItems[i]
            p:set_label("home",t("home_fmt",t("group_"..i)))
            visible[1]=all.home
            for _,itemId in items do table.insert(visible,(assert(all[itemId]))) end
        end
        -- The dispatch index stays intact, including hidden rows for edits
        -- from Pause and the quick menu. Never mutate the shared page list.
        p._items=visible
    end
    showRows(0)
end
local function sanitizeText(raw,cap)
    if menuLib and type(menuLib.sanitize_text)=="function" then
        return menuLib.sanitize_text(raw,cap)
    end
    return raw
end
local function setItemText(p,id,label,desc)
    p:set_label(id,label)
    local item=p._items_by_id and p._items_by_id[id]
    if item and desc~=nil then
        local cleanDesc=sanitizeText(desc,240)
        if item.description~=cleanDesc then
            item.description=cleanDesc
            bridge._dirty=true
        end
    end
end
local function refreshPageLocale()
    if not (bridge and page) then return end
    page.title=sanitizeText(t("menu_title"),80)
    page.description=sanitizeText(t("menu_desc"),240)
    setItemText(page,"master",t("master_label"),t("master_desc"))
    for _,i in order do
        setItemText(page,"option"..i,rowLabel(i),rowDesc(i))
    end
    setItemText(page,"level",levelLabel(),t("level_desc"))
    for i=1,8 do
        if i<=2 then
            setItemText(page,"mix"..i,mixTitle(i),t("mix_heat_desc"))
        else
            setItemText(page,"mix"..i,mixLabel(i),t("mix_vol_desc"))
        end
    end
    for i=1,styleCount do
        setItemText(page,"style"..i,styleLabel(i),styleDesc(i))
    end
    setItemText(page,"flamecontact",t("flamecontact_label"),t("flamecontact_desc"))
    setItemText(page,"traffic_vol",trafficVolLabel(),t("traffic_vol_desc"))
    setItemText(page,"traffic_cabin",trafficCabinLabel(),t("traffic_cabin_desc"))
    setItemText(page,"traffic_range",trafficRangeLabel(),t("traffic_range_desc"))
    setItemText(page,"traffic_soft",trafficSoftLabel(),t("traffic_soft_desc"))
    setItemText(page,"compat",compatLabel(),t("compat_desc"))
    setItemText(page,"lang",langLabel(),t("lang_desc"))
    setItemText(page,"reset",t("reset_label"),t("reset_desc"))
    for i=1,#groupItems do
        setItemText(page,"section"..i,t("section_fmt",t("group_"..i)),t("section_desc"))
    end
    setItemText(page,"home",t("home_root"),t("home_desc"))
    setItemText(page,"next",t("next_label"),t("next_desc"))
    if showRows then showRows(activeSection) end
    bridge._dirty=true
end
local function syncPage()
    if bridge:sync(true) then return true end
    if showRows and not compact then
        compact=true
        showRows(0)
        if bridge:sync(true) then
            vise.log("[Redline] VISE Extensions compact mode (shared capacity)")
            return true
        end
    end
    return false
end
local function extensions()
    if not (vise.menu and vise.menu.sync and vise.menu.poll_cmd) then return false end
    local lib=require("menu_bridge")
    local candidate=lib.new()
    if type(candidate._shared)~="table" then return false end
    local p=candidate:add_menu("ywsav.redline",t("menu_title"),t("menu_desc"))
    p:add_toggle("master",t("master_label"),t("master_desc"),master,function(v) change(0,v) end)
    for _,i in order do
        p:add_toggle("option"..i,rowLabel(i),rowDesc(i),enabled(i),function(v) change(i,v) end)
    end
    p:add_action("level",levelLabel(),t("level_desc"),function()
        setLevel(string.format("%X",(tonumber(level,16)+10)%11))
    end)
    for i=1,8 do
        local id="mix"..i
        if i<=2 then
            p:add_toggle(id,mixTitle(i),t("mix_heat_desc"),mix:sub(i,i)=="1",function(v) setMix(i,v and "1" or "0") end)
        else
            p:add_action(id,mixLabel(i),t("mix_vol_desc"),function()
                setMix(i,string.format("%X",(tonumber(mix:sub(i,i),16)+10)%11))
            end)
        end
    end
    for i,count in styleOptionCounts do
        p:add_action("style"..i,styleLabel(i),styleDesc(i),function()
            local nextValue=(tonumber(style:sub(i,i))+1)%count
            setStyle(style:sub(1,i-1)..nextValue..style:sub(i+1),false)
        end)
    end
    p:add_toggle("flamecontact",t("flamecontact_label"),t("flamecontact_desc"),contact,function(v)
        if type(v)=="boolean" and contact~=v then contact,saveContact,send,changed=v,true,true,true end
    end)
    p:add_action("traffic_vol",trafficVolLabel(),t("traffic_vol_desc"),function()
        local step=math.floor(trafficVol/10+0.5)
        setTraffic(((step+10)%11)*10,nil,nil,nil)
    end)
    p:add_action("traffic_cabin",trafficCabinLabel(),t("traffic_cabin_desc"),function()
        setTraffic(nil,(trafficCabin+1)%4,nil,nil)
    end)
    p:add_action("traffic_range",trafficRangeLabel(),t("traffic_range_desc"),function()
        setTraffic(nil,nil,(trafficRange+1)%3,nil)
    end)
    p:add_action("traffic_soft",trafficSoftLabel(),t("traffic_soft_desc"),function()
        setTraffic(nil,nil,nil,(trafficSoft+1)%3)
    end)
    p:add_action("compat",compatLabel(),t("compat_desc"),function()
        setMode((compat+1)%3)
    end)
    p:add_action("lang",langLabel(),t("lang_desc"),cycleLang)
    p:add_action("reset",t("reset_label"),t("reset_desc"),function()
        restore()
        p:set_toggle("master",true)
        for _,i in order do p:set_toggle("option"..i,enabled(i)) end
    end)
    organize(p)
    menuLib,bridge,page=lib,candidate,p
    localeDirty,changed=false,false
    return syncPage()
end

local function mount()
    initialized=true
    local okExt,result=pcall(extensions)
    if okExt and result then
        vise.log("[Redline] VISE Extensions & Custom Menus > Redline Suite")
    elseif bridge then
        failures,retry=1,1
        vise.log("[Redline] VISE Extensions busy. Retrying the existing page.")
    else
        vise.log("[Redline] Extensions unavailable. Keeping the pause link and saved choices.")
    end
end
local menuDelay,interactive=0,1
local function poll(dt,isPaused)
    -- The bridge retains its last command. Read it at most 30 times/sec while
    -- idle and on every tick for two seconds after an interaction.
    local elapsed=math.max(0,tonumber(dt) or 0)
    interactive-=elapsed
    if interactive<=0 and not isPaused and not changed and not localeDirty and failures==0 and not send then
        menuDelay-=elapsed
        if menuDelay>.00001 then return end
        menuDelay=1/30
    else
        menuDelay=0
    end
    local cmd=bridge:poll()
    if cmd or changed or localeDirty then interactive=2 end
    if localeDirty then
        refreshPageLocale()
        localeDirty=false
    end
    if changed then
        for i=1,styleCount do page:set_label("style"..i,styleLabel(i)) end
        page:set_label("compat",compatLabel())
        page:set_label("lang",langLabel())
        page:set_label("level",levelLabel())
        page:set_label("traffic_vol",trafficVolLabel())
        page:set_label("traffic_cabin",trafficCabinLabel())
        page:set_label("traffic_range",trafficRangeLabel())
        page:set_label("traffic_soft",trafficSoftLabel())
        page:set_toggle("master",master)
        page:set_toggle("flamecontact",contact)
        for _,i in order do page:set_toggle("option"..i,enabled(i)) end
        for i=1,8 do
            if i<=2 then page:set_toggle("mix"..i,mix:sub(i,i)=="1")
            else page:set_label("mix"..i,mixLabel(i)) end
        end
        changed=false
    end
    if failures>0 or (cmd and cmd.menu_id==page.id) or bridge:is_dirty() then
        assert(syncPage(),"extension sync failed")
        if failures>0 then vise.log("[Redline] VISE Extensions & Custom Menus > Redline Suite") end
        failures=0
    end
end

-- Read only. Let the game handle Escape and controller Start normally.
local suspended,previous,still,grace=false,nil,0,0
local quickUi=nil
do
    local okQuick,QuickUI=pcall(require,"redline_quick_ui")
    if okQuick and type(QuickUI)=="table" and type(QuickUI.new)=="function" then
        local okInst,inst=pcall(QuickUI.new,{
            i18n=i18n,
            t=t,
            getActiveLocale=function() return activeLocale end,
            getLangSetting=function() return langSetting end,
            setLangSetting=setLangSetting,
            getMaster=function() return master end,
            setMaster=function(v) change(0,v) changed=true end,
            getOption=function(i) return enabled(i) end,
            setOption=function(i,v) change(i,v) changed=true end,
            getLevelPercent=function() return 10*tonumber(level,16) end,
            setLevelPercent=function(pct)
                local step=math.clamp(math.floor(pct/10+0.5),0,10)
                setLevel(string.format("%X",step))
            end,
            getMixBool=function(i) return mix:sub(i,i)=="1" end,
            setMixBool=function(i,v) setMix(i,v and "1" or "0") end,
            getMixPercent=function(i) return 10*tonumber(mix:sub(i,i),16) end,
            setMixPercent=function(i,pct)
                local step=math.clamp(math.floor(pct/10+0.5),0,10)
                setMix(i,string.format("%X",step))
            end,
            getStyle=function(i) return tonumber(style:sub(i,i)) or 0 end,
            setStyle=function(i,val)
                setStyle(style:sub(1,i-1)..tostring(val)..style:sub(i+1),false)
            end,
            getContact=function() return contact end,
            setContact=function(v)
                if type(v)=="boolean" and contact~=v then contact,saveContact,send,changed=v,true,true,true end
            end,
            getTraffic=function() return trafficVol,trafficCabin,trafficRange,trafficSoft end,
            setTraffic=setTraffic,
            getCompat=function() return compat end,
            setCompat=setMode,
            isSharing=sharing,
            restore=restore,
        })
        if okInst and inst then
            quickUi=inst
            vise.log("[Redline] Native-sprite ui_kit quick menu ready (Ctrl+F7)")
        end
    end
end
bus.on("redline.quickmenu",function()
    if quickUi then quickUi:toggle(suspended) end
end)
local unsupported={}
local function hit(fn,name)
    if not fn or unsupported[name] then return false end
    local okHit,pressed=pcall(fn,name)
    if not okHit then unsupported[name]=true end
    return okHit and pressed==true
end
local function announce()
    pcall(bus.emit,"redline.boost",suspended and "H" or "R")
    pcall(bus.emit,"redline.pause",suspended)
end
local function pauseStep(dt)
    local input,native=vise.input,vise.native
    local elapsed=type(dt)=="number" and dt or 0
    local edge=input and (hit(input.pad_just_pressed,"START") or hit(input.just_pressed,"ESCAPE")
        or hit(input.pad_is_down,"START") or hit(input.is_down,"ESCAPE"))
    grace=edge and .18 or math.max(0,grace-math.max(0,elapsed))
    local halt=elapsed<=0 or grace>0
    if native and native.available() then
        local okPause,pauseVal=pcall(native.call,"MISC::_GET_PAUSE_STATE_FLAGS","->i32")
        if okPause and type(pauseVal)=="number" and bit32.band(pauseVal,3)~=0 then halt=true end
        local validStamp,stamp=pcall(native.call,"0x582C0998B0981713","->i32")
        if validStamp and type(stamp)=="number" and stamp~=0 and stamp==previous then
            still+=math.max(0,elapsed)
            halt=halt or still>=.08
        else
            previous,still=stamp,0
        end
    end
    if halt~=suspended then
        suspended=halt
        if not send then announce() end
    end
end
vise.on_tick(function(dt)
    local stepDt=math.max(0,tonumber(dt) or 0)
    if not nativeReadySeen and vise.native and vise.native.available() then
        nativeReadySeen=true
        langPollTimer=0
        local detectedLang=i18n.detect_game_locale()
        if detectedLang~=gameLang then
            gameLang=detectedLang
            syncResolvedLocale()
        end
    elseif langSetting=="auto" and nativeReadySeen then
        langPollTimer+=stepDt
        if langPollTimer>=5 then
            langPollTimer=0
            local detectedLang=i18n.detect_game_locale()
            if detectedLang~=gameLang then
                gameLang=detectedLang
                syncResolvedLocale()
            end
        end
    end
    if scan<=#times then scanStartup(dt) end
    if master or suspended or (quickUi and quickUi:is_open()) then pauseStep(dt) end
    if quickUi and (changed or localeDirty) then quickUi:mark_dirty() end
    if not initialized then mount()
    elseif bridge then
        if retry>0 then
            retry=math.max(0,retry-stepDt)
        elseif not pcall(poll,dt,suspended) then
            failures+=1
            retry=failures
            if failures>=4 then
                bridge=nil
                vise.log("[Redline] Extensions unavailable. Use Pause > VISE Plugins > Redline Suite.")
            end
        end
    end
    if quickUi then
        if changed or localeDirty then quickUi:mark_dirty() end
        quickUi:tick(stepDt,suspended)
    end
    if not send then return end
    send=false
    announce()
    pcall(bus.emit,"redline.lang",activeLocale)
    pcall(bus.emit,"redline.panel","L"..activeLocale)
    pcall(bus.emit,"redline.panel","N"..langSetting)
    pcall(bus.emit,"redline.panel","C"..tostring(compat)..((detected or external) and "1" or "0"))
    pcall(bus.emit,"redline.panel","G"..level)
    pcall(bus.emit,"redline.panel","M"..mix)
    pcall(bus.emit,"redline.panel","D"..style)
    pcall(bus.emit,"redline.panel","F"..(contact and "1" or "0"))
    pcall(bus.emit,"redline.panel","T"..trafficSnapshot())
    pcall(bus.emit,"redline.panel",snapshot())
    if saveLang then
        saveLang=false
        local storedLang=pcall(function()assert(db.set(langKey,langSetting)~=false and db.get(langKey)==langSetting)end)
        vise.log("[Redline] Language "..langSetting.." -> "..activeLocale..(storedLang and " saved" or " session only"))
    end
    if saveContact then
        saveContact=false
        local contactVal=contact and "1" or "0"
        local storedContact=pcall(function()assert(db.set(fireKey,contactVal)~=false and db.get(fireKey)==contactVal)end)
        vise.log("[Redline] Show flame contact "..contactVal..(storedContact and " saved" or " session only"))
    end
    if saveTraffic then
        saveTraffic=false
        local trafficVal=trafficSnapshot()
        local storedTraffic=pcall(function()assert(db.set(trafficKey,trafficVal)~=false and db.get(trafficKey)==trafficVal)end)
        vise.log("[Redline] Traffic audio "..trafficVal..(storedTraffic and " saved" or " session only"))
    end
    if styleSave then
        styleSave=false
        local success=pcall(function()assert(db.set(styleKey,style)~=false and db.get(styleKey)==style)end)
        vise.log("[Redline] "..styleLabel(1).." "..style..(success and " saved" or " session only"))
    end
    local stored=true
    if saveLevel then
        saveLevel=false
        stored=pcall(function() assert(db.set(levelKey,level)~=false and db.get(levelKey)==level) end)
        vise.log("[Redline] "..levelLabel()..(stored and " saved" or " session only"))
    end
    if saveMix then
        saveMix=false
        local written=pcall(function() assert(db.set(mixKey,mix)~=false and db.get(mixKey)==mix) end)
        stored=stored and written
        vise.log("[Redline] Mixer "..mix..(written and " saved" or " session only"))
    end
    if resetId then
        local id=resetId
        resetId=nil
        local k="redline.lastVolumeReset"
        if stored and pcall(function() assert(db.set(k,id)~=false and db.get(k)==id) end) then
            pcall(bus.emit,"redline.boost","K"..id)
        else
            vise.log("[Redline] Audio reset could not be saved. Manager request remains pending.")
        end
    end
    local bits=master and flags or off
    if sharing() then bits="0000"..bits:sub(5,9).."00"..bits:sub(12,12).."00000"..bits:sub(18,18) end
    if not pcall(publish,bits) then
        vise.log("[Redline] Settings event failed")
        return
    end
    if dirtyMode then
        dirtyMode=false
        local selected=tostring(compat)
        local written=pcall(function() db.set(compatKey,selected) assert(db.get(compatKey)==selected) end)
        vise.log("[Redline] "..compatLabel()..(written and " saved" or " session only"))
    end
    if saveAir then
        saveAir=false
        local v=flags:sub(18,18)
        local written=pcall(function() db.set(airKey,v) assert(db.get(airKey)==v) end)
        vise.log("[Redline] EV intake "..(v=="1" and "ON" or "OFF")..(written and " saved" or " session only"))
    end
    if save then
        save=false
        local savedValue=snapshot():sub(1,19)
        local written=pcall(function() db.set(key,savedValue) assert(db.get(key)==savedValue) end)
        vise.log(written and "[Redline] Saved "..savedValue or "[Redline] Applied for this session only")
    end
end)
vise.on_unload(function(reason)
    if quickUi then pcall(function() quickUi:destroy() end) end
    pcall(bus.emit,"redline.panel","U")
    suspended=false
    announce()
    pcall(publish,defaults,true)
end)
vise.log("[Redline] Suite 1.1.0 ready (dual menu)")
