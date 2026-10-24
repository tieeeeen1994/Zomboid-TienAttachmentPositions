-- Mock of the Java side the mod touches. mode: "sp", "server" or "client".
local mode = ...
TAP_EN = TAP_EN or "../../Contents/mods/TienAttachmentPositions/42/media/lua/shared/Translate/EN/IG_UI.json"
M = { mode = mode, out = {}, packets = {}, errors = {}, now = 0, locals = {}, online = {}, logs = {} }
math.atan2 = math.atan2 or function(y, x) return math.atan(y, x) end

local realPrint = print
print = function(...) local t = {} for i = 1, select("#", ...) do t[#t + 1] = tostring(select(i, ...)) end M.logs[#M.logs + 1] = table.concat(t, " ") end

local function newEvent()
    local e = { fns = {} }
    function e.Add(f) table.insert(e.fns, f) end
    function e.Remove(f) for i, g in ipairs(e.fns) do if g == f then table.remove(e.fns, i) return end end end
    function e.fire(...) for _, f in ipairs(e.fns) do f(...) end end
    return e
end
Events = setmetatable({}, { __index = function(t, k) local e = newEvent() rawset(t, k, e) return e end })

local function vec3(x, y, z)
    local v = { X = x or 0, Y = y or 0, Z = z or 0 }
    function v:x() return self.X end
    function v:y() return self.Y end
    function v:z() return self.Z end
    function v:set(a, b, c) self.X, self.Y, self.Z = a, b, c end
    return v
end

ModelAttachment = { new = function(id)
    local a = { id = id, off = vec3(), rot = vec3(), scale = 1, zoff = 0, uc = false }
    function a:getId() return self.id end
    function a:getOffset() return self.off end
    function a:getRotate() return self.rot end
    function a:getScale() return self.scale end
    function a:setScale(s) self.scale = s end
    function a:getBone() return self.bone end
    function a:setBone(b) self.bone = b end
    function a:getZOffset() return self.zoff end
    function a:setZOffset(z) self.zoff = z end
    function a:isUpdateConstraint() return self.uc end
    function a:setUpdateConstraint(b) self.uc = b end
    function a:getCanAttach() return self.can end
    function a:setCanAttach(c) self.can = c end
    return a
end }

local function jlist(t)
    local l = { t = t or {} }
    function l:size() return #self.t end
    function l:get(i) return self.t[i + 1] end
    return l
end

local function modelScript(name, static)
    local ms = { key = name, name = name, static = static, list = {}, byId = {} }
    function ms:getName() return self.name end
    function ms:isStatic() return self.static end
    function ms:getAttachmentCount() return #self.list end
    function ms:getAttachment(i) return self.list[i + 1] end
    function ms:getAttachmentById(id) return self.byId[id] end
    function ms:addAttachment(a) table.insert(self.list, a) self.byId[a:getId()] = a return a end
    return ms
end

local function point(ms, id, bone, o, r, s)
    local a = ModelAttachment.new(id)
    a:setBone(bone)
    a:getOffset():set(o[1], o[2], o[3])
    a:getRotate():set(r[1], r[2], r[3])
    a:setScale(s or 1)
    ms:addAttachment(a)
end

M.female = modelScript("FemaleBody", true)
M.male = modelScript("MaleBody", true)
M.knifeModel = modelScript("Knife", true)
-- Merged script blocks reset the body scripts: static again and the name nulled (ModelScript.reset).
M.female.name = nil
M.male.name = nil
point(M.female, "belt_left", "Bip01_Pelvis", { 0.1, 0.2, 0.3 }, { 10, 20, 30 })
point(M.male, "belt_left", "Bip01_Pelvis", { 0.11, 0.21, 0.31 }, { 11, 21, 31 })
point(M.female, "ShoulderHolster", "Bip01_Spine", { 0, 0, 0 }, { 0, 0, 0 })
point(M.female, "Alicepack_ulmask", "Bip01_Spine", { 0.5, 0, 0 }, { 0, 90, 0 })
point(M.female, "walkie_belt_left", "Bip01_Pelvis", { 0.2, 0, 0 }, { 0, 0, 0 })
point(M.female, "rifle_back", "Bip01_Spine", { 0, 0.3, 0 }, { 0, 0, 0 })
point(M.female, "rifle_back_bag", "Bip01_Spine", { 0, 0.4, 0 }, { 0, 0, 0 })
point(M.female, "sling_rifle", "Bip01_Spine", { 0, 0.5, 0 }, { 0, 0, 0 })
point(M.female, "sling_bag", "Bip01_Spine", { 0, 0.6, 0 }, { 0, 0, 0 })
point(M.knifeModel, "belt_left", nil, { 0.01, 0.02, 0.03 }, { 1, 2, 3 }, 0.5)
local scripts = jlist({ M.female, M.male, M.knifeModel })
getScriptManager = function() return { getAllModelScripts = function() return scripts end, getModelScript = function(_, n) for _, s in ipairs(scripts.t) do if s.key == n then return s end end return nil end } end

local function location(id)
    local l = { id = id }
    function l:getId() return self.id end
    function l:getAttachmentName() return self.att end
    function l:setAttachmentName(a) self.att = a end
    return l
end
M.group = { locs = {} }
local group = M.group
function group:size() return #self.locs end
function group:getLocationByIndex(i) return self.locs[i + 1] end
function group:getLocation(id) for _, l in ipairs(self.locs) do if l.id == id then return l end end return nil end
function group:getOrCreateLocation(id) local l = self:getLocation(id) if not l then l = location(id) table.insert(self.locs, l) end return l end
AttachedLocations = { getGroup = function() return group end }
group:getOrCreateLocation("Belt Left"):setAttachmentName("belt_left")
group:getOrCreateLocation("Belt Left Upside"):setAttachmentName("belt_left")
group:getOrCreateLocation("Holster Shoulder"):setAttachmentName("ShoulderHolster")
group:getOrCreateLocation("bowtie"):setAttachmentName("bowtie")
group:getOrCreateLocation("AlicepackulMask"):setAttachmentName("Alicepack_ulmask")
group:getOrCreateLocation("Walkie Belt Left"):setAttachmentName("walkie_belt_left")
group:getOrCreateLocation("Rifle On Back"):setAttachmentName("rifle_back")
group:getOrCreateLocation("Rifle On Back with Bag"):setAttachmentName("rifle_back_bag")
group:getOrCreateLocation("Sling Rifle Back"):setAttachmentName("sling_rifle")
group:getOrCreateLocation("Sling Rifle Bag"):setAttachmentName("sling_bag")
ISHotbarAttachDefinition = {
    { type = "SmallBeltLeft", name = "Belt Left", attachments = { Knife = "Belt Left Upside", Hammer = "Belt Left",
        Walkie = "Walkie Belt Left", Odd = "Holster Shoulder", Gone = "No Such Location" } },
    { type = "Back", name = "Back", attachments = { Rifle = "Rifle On Back" } },
    { type = "SlingBack", name = "Sling (Back)", attachments = { Rifle = "Sling Rifle Back" } },
    -- Alice's Weapon Sling adds its bag spots to vanilla's Back replacement under suffixed keys.
    replacements = { { type = "Bag", name = "Back", replacement = { Rifle = "Rifle On Back with Bag", Guitar = "null",
        RifleAliceSling = "Sling Rifle Bag" } } },
}

ResourceLocation = { of = function(id) return { path = id:lower() } end }
-- Body locations: a registry keyed by lowercase id (base ids without a namespace) and the Human group, where Jacket
-- hides ShoulderHolster as in vanilla's BodyLocations.lua.
M.bodyLocs = { shoulderholster = { name = "ShoulderHolster" }, jacket = { name = "Jacket" } }
ItemBodyLocation = {
    get = function(rl) return M.bodyLocs[rl.path] end,
    register = function(id)
        local path = id:lower()
        if not path:find(":", 1, true) then error("Default namespace 'base:" .. path .. "' is not allowed!") end
        if M.bodyLocs[path] then error("Tried to register duplicate object: " .. path) end
        M.bodyLocs[path] = { name = id }
        return M.bodyLocs[path]
    end,
}
local function bodyLocation(id)
    local l = { id = id, hides = {} }
    function l:getId() return self.id end
    function l:isHideModel(other) for _, h in ipairs(self.hides) do if h == other then return true end end return false end
    function l:setHideModel(other) if not self:isHideModel(other) then table.insert(self.hides, other) end return self end
    return l
end
M.bodyGroup = { locs = {} }
local bodyGroup = M.bodyGroup
function bodyGroup:size() return #self.locs end
function bodyGroup:getLocationByIndex(i) return self.locs[i + 1] end
function bodyGroup:getLocation(id) for _, l in ipairs(self.locs) do if l.id == id then return l end end return nil end
function bodyGroup:getOrCreateLocation(id) local l = self:getLocation(id) if not l then l = bodyLocation(id) table.insert(self.locs, l) end return l end
-- What ModelManager.shouldHideModel asks: is the point's name a group location that a worn location hides?
function M.hiddenBy(pointName, wornId)
    local loc = M.bodyLocs[pointName:lower()]
    local worn = bodyGroup:getLocation(M.bodyLocs[wornId:lower()])
    return loc ~= nil and bodyGroup:getLocation(loc) ~= nil and worn ~= nil and worn:isHideModel(loc)
end
bodyGroup:getOrCreateLocation(M.bodyLocs.shoulderholster)
bodyGroup:getOrCreateLocation(M.bodyLocs.jacket):setHideModel(M.bodyLocs.shoulderholster)
BodyLocations = { getGroup = function() return bodyGroup end }

local index = {}
IsoPlayer = { class = "IsoPlayerClass" }
__classmetatables = { IsoPlayerClass = { __index = index } }

local function attachedItems()
    local ai = { items = {} }
    function ai:size() return #self.items end
    function ai:get(i) local e = self.items[i + 1] return { getLocation = function() return e.loc end, getItem = function() return e.item end } end
    function ai:getLocation(item) for _, e in ipairs(self.items) do if e.item == item then return e.loc end end return nil end
    return ai
end

-- What Java's IsoGameCharacter.setAttachedItem does, called from Java packet handlers (never through the Lua wrapper).
function M.javaSet(self, loc, item)
    if not group:getLocation(loc) then error("no such location \"" .. tostring(loc) .. "\"") end
    local items = self.ai.items
    for i = #items, 1, -1 do if items[i].loc == loc then table.remove(items, i) end end
    if item then
        for i = #items, 1, -1 do if items[i].item == item then table.remove(items, i) end end
        table.insert(items, { loc = loc, item = item })
    end
    self.resets = self.resets + 1
    if M.mode == "client" and self.localP then table.insert(M.packets, { user = self.user, loc = loc, item = item and item.id or nil }) end
end
index.setAttachedItem = function(self, loc, item) return M.javaSet(self, loc, item) end
index.getAttachedItem = function(self, loc)
    if loc == nil then error("locationId is null") end
    if not group:getLocation(loc) then error("no such location \"" .. tostring(loc) .. "\"") end
    for _, e in ipairs(self.ai.items) do if e.loc == loc then return e.item end end
    return nil
end
M.index = index

local pmethods = {
    getUsername = function(s) return s.user end,
    isLocalPlayer = function(s) return s.localP end,
    getPlayerNum = function(s) return 0 end,
    getOnlineID = function(s) return s.onlineID or 0 end,
    getAttachedItems = function(s) return s.ai end,
    resetModelNextFrame = function(s) s.resets = s.resets + 1 end,
}
function M.player(user, isLocal)
    local p = { user = user, localP = isLocal, ai = attachedItems(), resets = 0 }
    return setmetatable(p, { __index = function(_, k) return index[k] or pmethods[k] end })
end
function M.item(id, slot)
    return { isItem = true, id = id, getDisplayName = function() return "Item " .. id end,
        getAttachedSlotType = function() return slot end }
end
function M.locs(p) local t = {} for _, e in ipairs(p.ai.items) do t[#t + 1] = e.loc .. "=" .. tostring(e.item and e.item.id) end table.sort(t) return table.concat(t, ",") end

instanceof = function(o, cls)
    if cls == "InventoryItem" then return type(o) == "table" and o.isItem == true end
    return false
end
isClient = function() return mode == "client" end
isServer = function() return mode == "server" end
getNumActivePlayers = function() return #M.locals end
getSpecificPlayer = function(i) return M.locals[i + 1] end
getOnlinePlayers = function() if mode == "sp" then return nil end return jlist(M.online) end
getTimestampMs = function() return M.now end
sendClientCommand = function(player, module, command, args) table.insert(M.out, { kind = "c", user = player.user, module = module, command = command, args = args }) end
sendServerCommand = function(a, b, c, d)
    if type(a) == "string" then table.insert(M.out, { kind = "s", module = a, command = b, args = c })
    else table.insert(M.out, { kind = "s", to = a.user, module = b, command = c, args = d }) end
end
local moddata = {}
ModData = { getOrCreate = function(k) moddata[k] = moddata[k] or {} return moddata[k] end }
M.moddata = moddata
local EN = {}
do
    local fh = io.open(TAP_EN, "r")
    if fh then for k, v in fh:read("a"):gmatch('"([%w_]+)":%s*"(.-)"') do EN[k] = v end fh:close() end
end
getText = function(k) return EN[k] or k end
getTextOrNull = function() return nil end
require = function() end
