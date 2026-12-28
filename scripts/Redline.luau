-- Redline Automotive Overhaul 1.0.9 | Copyright (c) 2026 ywsav (Aries). All rights reserved.
-- Official author: ywsav. No reuploads, edits for release, or reuse in other mods without permission. See LICENSE.txt.
-- Redline Suite 1.0.9. Settings revision 8. VISE Extensions and VISE Plugins share one settings owner. No window, cursor or key bindings.
local bus,db=vise.events,vise.storage
if not (bus and bus.on and bus.emit) then
    vise.log("[Redline] Event bus unavailable. Component defaults active.")
    return
end
local key="redline.suite.v1"
local rows={
    "Launch control pops", "Lift-off pops and anti-lag", "Exhaust flames", "Traffic pops",
    "Downshift rev-match blips", "Engine running sound", "Engine starts", "Lift and shift accents", "Electric motors",
    "Turbo whistle and spool", "Blow-off valve", "Supercharger whine", "Exhaust burble",
    "Turbo flutter", "Shift pops", "Rev limiter pops", "Big flames", "EV intake sound",
}
local order={1,2,15,16,13,3,17,4,5,6,7,8,9,18,10,11,14,12}
-- Preserve the original 17 settings and event layout, including on rollback.
local airKey="redline.evair.v1"
local defaults,off="11110"..string.rep("1",12).."0",string.rep("0",#rows)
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
local compatKey="redline.compat.v1"
local read,value=pcall(function() return db.get(compatKey) end)
local compat=(read and (value=="1" or value=="2")) and tonumber(value) or 0
local dirtyMode,detected,external=false,false,false
local modes={"Auto","Share","Full"}
local function sharing() return compat==1 or (compat==0 and (detected or external)) end
local function compatLabel()
    return "Exhaust compatibility - "..modes[compat+1]..(sharing() and " (sharing)" or "")
end
local function setMode(n)
    if n==compat then return end
    compat,dirtyMode,send,changed=n,true,true,true
end
local function notice(msg)
    vise.log("[Redline] "..msg)
    local ui=vise.gameui
    if ui and type(ui.notice)=="function" and type(ui.available)=="function" then
        local ok,ready=pcall(ui.available)
        if ok and ready then pcall(ui.notice,"toast","Redline",msg,nil,5) end
    end
end
bus.on("redline.backfire",function(found)
    if type(found)~="boolean" or external==found then return end
    external,send,changed=found,true,true
    if found then notice(sharing() and "Backfire.asi detected. Redline exhaust effects held." or "Backfire.asi detected. Full mode allows overlapping exhaust.") end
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
    if bit32.band(n,4)~=0 then table.insert(missing,"suite files") end
    notice("Check "..table.concat(missing,", ")..". Install the latest full Redline download.")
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
            notice(sharing() and "KZIOX detected. Redline exhaust and turbo effects held." or "KZIOX detected. Full mode allows overlapping effects.")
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
local titles={"Exhaust heat glow","Hot exhaust smoke","Engine and starts","Player pops","Turbo spool","Supercharger","Blow-off and flutter","Downshift blips"}
local function valid(v) return type(v)=="string" and #v==8 and v:match("^[01][01][0-9A]+$") end
local loaded,preset=pcall(function() return db.get(mixKey) end)
local mix,saveMix=loaded and valid(preset) and preset or normal,false
-- Volume is independent of Enable Redline, top speed, heat and the component mix.
local levelKey="redline.level.v1"
local readLevel,savedLevel=pcall(function() return db.get(levelKey) end)
local level=readLevel and type(savedLevel)=="string" and savedLevel:match("^[0-9A]$") or "A"
local saveLevel,resetId=false,nil
local function levelLabel() return "Redline volume - "..(10*tonumber(level,16)).."%" end
local function setLevel(v)
    if type(v)~="string" or not v:match("^[0-9A]$") or level==v then return end
    level,saveLevel,send,changed=v,true,true,true
end
bus.on("redline.editlevel",setLevel)
bus.on("redline.resetvolume",function(id)
    if type(id)~="string" or #id~=16 or not id:match("^[0-9A-F]+$") then return end
    local ok,prior=pcall(function() return db.get("redline.lastVolumeReset") end)
    if ok and prior==id then pcall(bus.emit,"redline.boost","K"..id) return end
    level,saveLevel,resetId="A",true,id
    mix,saveMix,changed,send=mix:sub(1,2).."AAAAAA",true,true,true
end)
local function setMix(i,v)
    if mix:sub(i,i)==v then return end
    mix=mix:sub(1,i-1)..v..mix:sub(i+1)
    changed,send,saveMix=true,true,true
end
local function mixLabel(i)
    return titles[i].." volume - "..tostring(tonumber(mix:sub(i,i),16)*10).."%"
end
bus.on("redline.editmix",function(v)
    if type(v)~="string" or #v~=8 or not v:match("^[01.][01.][0-9A.]+$") then return end
    for i=1,8 do
        local code=v:sub(i,i)
        if code~="." then setMix(i,code) end
    end
end)
local function publish(bits,reset)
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
    setLevel("A")
    mix,saveMix,changed=normal,true,true
    setMode(0)
    flags,master,send,save,saveAir=defaults,true,true,true,true
end


local bridge,page
local failures,retry=0,0
local function snapshot()
    return "R"..(master and "1" or "0")..flags
end

-- Only edited fields cross from the native Pause page. Keep other mods' events
-- and any unrelated edits made through Extensions while paused intact.
bus.on("redline.edit",function(mask)
    if type(mask)~="string" then return end
    local mode=nil
    if (#mask==#rows+3 or #mask==#rows+2) and mask:match("^C[012]") then
        mode=tonumber(mask:sub(2,2))
        mask=mask:sub(3)
    end
    if #mask==18 then mask=mask.."." end -- previous panel, no EV field
    if #mask~=#rows+1 or not mask:match("^[01.]+$") then return end
    if mode then setMode(mode) end
    for i=0,#rows do
        local v=mask:sub(i+1,i+1)
        if v~="." then change(i,v=="1") end
    end
    changed,send=true,true
end)

-- The VISE library aggregates other add-ons and routes by unique menu id.
local function extensions()
    if not (vise.menu and vise.menu.sync and vise.menu.poll_cmd) then return false end
    local lib=require("menu_bridge")
    local candidate=lib.new()
    if type(candidate._shared)~="table" then return false end
    local p=candidate:add_menu("ywsav.redline","Redline Suite","Engine, exhaust, rev matching and boost")
    p:add_toggle("master","Enable Redline","Keep individual choices when off.",master,function(v) change(0,v) end)
    for _,i in order do
        p:add_toggle("option"..i,rows[i],i==18 and "Optional air sound under load. Requires Electric motors." or "",enabled(i),function(v) change(i,v) end)
    end
    p:add_action("level",levelLabel(),"Redline audio only. Lower by 10%, then wrap to 100%. Use VISE Plugins for left and right.",function()
        setLevel(string.format("%X",(tonumber(level,16)+10)%11))
    end)
    for i=1,8 do
        local id="mix"..i
        if i<=2 then
            p:add_toggle(id,titles[i],"Requires Exhaust flames. Pops stay independent.",mix:sub(i,i)=="1",function(v) setMix(i,v and "1" or "0") end)
        else
            p:add_action(id,mixLabel(i),"Select to lower by 10%. Wraps to 100% after mute. Use VISE Plugins for sliders.",function()
                setMix(i,string.format("%X",(tonumber(mix:sub(i,i),16)+10)%11))
            end)
        end
    end
    p:add_action("compat",compatLabel(),"Auto detects KZIOX and Backfire.asi. Share holds exhaust and turbo. Full uses your saved choices.",function()
        setMode((compat+1)%3)
    end)
    p:add_action("reset","Restore defaults","Reset settings. Downshift blips and EV intake default to off.",function()
        restore()
        p:set_toggle("master",true)
        for _,i in order do p:set_toggle("option"..i,enabled(i)) end
    end)
    bridge,page=candidate,p
    return candidate:sync(true)
end

local function mount()
    initialized=true
    local ok,result=pcall(extensions)
    if ok and result then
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
    if interactive<=0 and not isPaused and not changed and failures==0 and not send then
        menuDelay-=elapsed
        if menuDelay>.00001 then return end
        menuDelay=1/30
    else
        menuDelay=0
    end
    local cmd=bridge:poll()
    if cmd or changed then interactive=2 end
    if changed then
        page:set_label("compat",compatLabel())
        page:set_label("level",levelLabel())
        page:set_toggle("master",master)
        for _,i in order do page:set_toggle("option"..i,enabled(i)) end
        for i=1,8 do
            if i<=2 then page:set_toggle("mix"..i,mix:sub(i,i)=="1")
            else page:set_label("mix"..i,mixLabel(i)) end
        end
        changed=false
    end
    if failures>0 or (cmd and cmd.menu_id==page.id) or bridge:is_dirty() then
        assert(bridge:sync(true),"extension sync failed")
        if failures>0 then vise.log("[Redline] VISE Extensions & Custom Menus > Redline Suite") end
        failures=0
    end
end

-- Read only. Let the game handle Escape and controller Start normally.
local suspended,previous,still,grace=false,nil,0,0
local unsupported={}
local function hit(fn,name)
    if not fn or unsupported[name] then return false end
    local ok,pressed=pcall(fn,name)
    if not ok then unsupported[name]=true end
    return ok and pressed==true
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
        local ok,value=pcall(native.call,"MISC::_GET_PAUSE_STATE_FLAGS","->i32")
        if ok and type(value)=="number" and bit32.band(value,3)~=0 then halt=true end
        local valid,stamp=pcall(native.call,"0x582C0998B0981713","->i32")
        if valid and type(stamp)=="number" and stamp~=0 and stamp==previous then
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
    if scan<=#times then scanStartup(dt) end
    if master or suspended then pauseStep(dt) end
    if not initialized then mount()
    elseif bridge then
        if retry>0 then
            retry=math.max(0,retry-math.max(0,dt or 0))
        elseif not pcall(poll,dt,suspended) then
            failures+=1
            retry=failures
            if failures>=4 then
                bridge=nil
                vise.log("[Redline] Extensions unavailable. Retaining choices and the pause link.")
            end
        end
    end
    if not send then return end
    send=false
    announce()
    pcall(bus.emit,"redline.panel","C"..tostring(compat)..((detected or external) and "1" or "0"))
    pcall(bus.emit,"redline.panel","G"..level)
    pcall(bus.emit,"redline.panel","M"..mix)
    pcall(bus.emit,"redline.panel",snapshot())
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
        local value=snapshot():sub(1,19)
        local written=pcall(function() db.set(key,value) assert(db.get(key)==value) end)
        vise.log(written and "[Redline] Saved "..value or "[Redline] Applied for this session only")
    end
end)
vise.on_unload(function(reason)
    pcall(bus.emit,"redline.panel","U")
    suspended=false
    announce()
    pcall(publish,defaults,true)
end)
vise.log("[Redline] Suite 1.0.9 ready (dual menu)")
