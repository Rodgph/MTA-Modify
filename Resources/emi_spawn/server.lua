-- Keep exploration independent of the freeroam gamemode and its spawn menu.
local function spawnAtGrove(player)
    if not spawnPlayer(player, 2495.3, -1687.5, 13.6, 90, 0, 0, 0) then
        outputDebugString("emi_spawn: spawnPlayer failed", 1)
        return
    end
    setCameraTarget(player, player)
    fadeCamera(player, true, 0.5)
    outputServerLog("emi_spawn: " .. getPlayerName(player) .. " - Grove Street")
end

addEventHandler("onPlayerJoin", root, function()
    spawnAtGrove(source)
end)

-- Restarting the resource should also recover players stuck on a black screen.
addEventHandler("onResourceStart", resourceRoot, function()
    for _, player in ipairs(getElementsByType("player")) do
        spawnAtGrove(player)
    end
end)

addEventHandler("onPlayerWasted", root, function()
    setTimer(function(player)
        if isElement(player) and isPedDead(player) then
            spawnAtGrove(player)
        end
    end, 3000, 1, source)
end)

addCommandHandler("spawn", spawnAtGrove)
