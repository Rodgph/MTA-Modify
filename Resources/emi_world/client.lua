-- Measure where the client actually landed instead of trusting a server teleport.
addEvent("emi:sample",true)
addEventHandler("emi:sample",resourceRoot,function(i,count,tx,ty)
    outputChatBox(("Mapa 20 km | %d/%d | X %d  Y %d | /mapa20 para parar"):format(i,count,tx,ty),90,220,200)
    -- A local pad bypasses network streaming. Compare it with the server pad at the same distance.
    local probe = createObject(3095, tx + 12, ty, 100)
    if probe then
        setElementDimension(probe, 2026)
        setElementFrozen(probe, true)
    end
    setTimer(function()
        local x,y,z = getElementPosition(localPlayer)
        local a,b,c = getCameraMatrix()
        -- Compare the legacy floor query with physical contact without changing the pass criteria.
        local _,_,vz = getElementVelocity(localPlayer)
        local floor = getGroundPosition(x,y,z)
        local contact = getPedContactElement(localPlayer)
        local _,_,_,hitZ = processLineOfSight(x,y,z+1,x,y,z-3,false,false,false,true,false)
        outputConsole(("emi_floor %d,%d z=%.5f floor=%s ray=%s vz=%.5f contact=%s standing=%s"):format(
            tx,ty,z,tostring(floor),tostring(hitZ),vz,tostring(contact and getElementModel(contact)),tostring(isPedOnGround(localPlayer,true))))
        local function inspect(px)
            local hit,_,_,_,obj = processLineOfSight(px,ty,106,px,ty,96,false,false,false,true,false)
            if not hit then return "miss" end
            return isElement(obj) and getElementModel(obj)==3095 and "pad" or "other"
        end
        outputConsole(("emi_probe %d,%d server=%s local=%s"):format(tx,ty,inspect(tx),probe and inspect(tx+12) or "error"))
        if isElement(probe) then destroyElement(probe) end
        triggerServerEvent("emi:result",resourceRoot,i,x,y,z,getDistanceBetweenPoints3D(x,y,z,a,b,c),isPedOnGround(localPlayer))
    end,2500,1)
end)
