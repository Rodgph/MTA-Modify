-- Compare ordinary streamed objects against an in-bounds control before changing engine limits.
local points = {{0,0},{3100,0},{6000,0},{10000,0},{-10000,0},{0,10000},{0,-10000},
                {10000,10000},{-10000,10000},{-10000,-10000},{10000,-10000}}
local sessions = {}
local dimension = 2026
for _, point in ipairs(points) do
    local pad = createObject(3095, point[1], point[2], 100)
    if pad then
        setElementDimension(pad, dimension)
        setElementFrozen(pad, true)
    end
end

local function finish(p)
    local s = sessions[p]
    if not s then return end
    sessions[p] = nil
    if isTimer(s.timer) then killTimer(s.timer) end
    setElementDimension(p, s.dim)
    setElementPosition(p, s.x,s.y,s.z)
    setPedRotation(p,s.rot)
    setCameraTarget(p,p)
    outputChatBox(("Mapa 20 km | %d/%d pontos confirmados."):format(s.ok,#points),p,90,220,200)
    outputServerLog(("emi_world total %d/%d"):format(s.ok,#points))
end

local function step(p)
    local s = sessions[p]
    if not s then return end
    s.i = s.i + 1
    local point = points[s.i]
    if not point then return finish(p) end
    setElementPosition(p,point[1],point[2],103)
    setElementVelocity(p,0,0,0)
    triggerClientEvent(p,"emi:sample",resourceRoot,s.i,#points,point[1],point[2])
    -- A missing client reply must never strand a player in the test dimension.
    s.timer = setTimer(function()
        outputServerLog("emi_world timeout "..s.i)
        finish(p)
    end,8000,1)
end

local function begin(p)
    if getElementType(p) ~= "player" or sessions[p] then return end
    if isPedDead(p) or isPedInVehicle(p) or getElementInterior(p) ~= 0 then
        return outputChatBox("Inicie o teste a pé e ao ar livre.",p)
    end
    local x,y,z = getElementPosition(p)
    sessions[p] = {x=x,y=y,z=z,rot=getPedRotation(p),dim=getElementDimension(p),i=0,ok=0}
    setElementDimension(p,dimension)
    step(p)
end

addEvent("emi:result",true)
addEventHandler("emi:result",resourceRoot,function(i,x,y,z,cam,ground)
    local p = client
    local s = sessions[p]
    if not s or source ~= resourceRoot or s.i ~= i or not isTimer(s.timer) then return end
    for _,v in ipairs({x or false,y or false,z or false,cam or false}) do
        if type(v) ~= "number" then return end
    end
    killTimer(s.timer)
    local a,b,c = getElementPosition(p)
    local tx,ty = unpack(points[i])
    local pass = ground == true and cam < 20 and math.abs(x-tx)<3 and math.abs(y-ty)<3
        and math.abs(z-101)<2 and getDistanceBetweenPoints3D(a,b,c,x,y,z)<2
    if pass then s.ok=s.ok+1 end
    outputServerLog(("emi_world %s target=%d,%d client=%.1f,%.1f,%.1f server=%.1f,%.1f,%.1f camera=%.1f ground=%s")
        :format(pass and "OK" or "FAIL",tx,ty,x,y,z,a,b,c,cam,tostring(ground)))
    step(p)
end)
addCommandHandler("mapa20",function(p)
    if sessions[p] then finish(p) else begin(p) end
end)
addEventHandler("onPlayerQuit",root,function()
    local s=sessions[source]
    if s and isTimer(s.timer) then killTimer(s.timer) end
    sessions[source]=nil
end)
addEventHandler("onPlayerWasted",root,function() finish(source) end)
addEventHandler("onResourceStop",resourceRoot,function()
    for p in pairs(sessions) do finish(p) end
end)

-- A local, single-use flag allows unattended validation after restarting the development server.
addEventHandler("onPlayerResourceStart",root,function(res)
    if res == getThisResource() and fileExists("run.once") and fileDelete("run.once") then
        setTimer(function(p) if isElement(p) then begin(p) end end,3000,1,source)
    end
end)
