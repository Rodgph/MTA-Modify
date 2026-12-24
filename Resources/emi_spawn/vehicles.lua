-- Keep one exploration vehicle per player so switching models leaves no debris.
local owned = {}
local function clearVehicle(player)
    local vehicle = owned[player]
    owned[player] = nil
    if isElement(vehicle) then destroyElement(vehicle) end
end

addEventHandler("onPlayerQuit", root, function()
    clearVehicle(source)
end)

local function message(player, text)
    outputChatBox("[Garagem] " .. text, player, 95, 225, 210)
end

local function spawnVehicle(player, command, ...)
    if getElementType(player) ~= "player" or isPedDead(player) then return end
    local name = table.concat({...}, " ")
    local model = name == "" and 411 or tonumber(name) or getVehicleModelFromName(name)
    if not model or model < 400 or model > 611 or model % 1 ~= 0 then
        return message(player, "Use /veh, /veh 411 ou /veh Buffalo.")
    end
    local kind = getVehicleType(model)
    if not kind or kind == "Trailer" or kind == "Train" then
        return message(player, "Escolha um veículo dirigível fora dos trilhos.")
    end

    local current = getPedOccupiedVehicle(player)
    local x, y, z = getElementPosition(player)
    local _, _, heading = getElementRotation(current or player)
    -- Leave room when exiting a vehicle that will stay in the world.
    if current and current ~= owned[player] then
        x = x - 6 * math.sin(math.rad(heading))
        y = y + 6 * math.cos(math.rad(heading))
    end
    local vehicle = createVehicle(model, x, y, z + 0.6, 0, 0, heading)
    if not vehicle then return message(player, "Não consegui criar esse veículo.") end
    setElementInterior(vehicle, getElementInterior(player))
    setElementDimension(vehicle, getElementDimension(player))
    if current then removePedFromVehicle(player) end
    if not warpPedIntoVehicle(player, vehicle, 0) then
        destroyElement(vehicle)
        return message(player, "Tente de novo em uma área livre.")
    end
    clearVehicle(player)
    owned[player] = vehicle
    setVehicleEngineState(vehicle, true)
    message(player, getVehicleName(vehicle) .. " pronto! /dv para remover.")
end

addCommandHandler("veh", spawnVehicle)
addCommandHandler("dv", function(player)
    if not isElement(owned[player]) then return message(player, "Use /veh para criar um veículo.") end
    clearVehicle(player)
    message(player, "Veículo removido.")
end)
