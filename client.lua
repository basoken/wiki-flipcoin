local QBCore = exports['qb-core']:GetCoreObject()
local isPanelOpen = false
local inMarker = false
local lastWinAmount = 0

local markerData = Config.FlipCoin.Marker

local function SetDisplay(bool)
    isPanelOpen = bool
    SetNuiFocus(bool, bool)
    SendNUIMessage({ type = "ui", display = bool, multiplier = Config.FlipCoin.WinMultiplier, minBet = Config.FlipCoin.MinBet })
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local playerCoords = GetEntityCoords(PlayerPedId())
        local dist = #(playerCoords - markerData.coords)
        local showHelpText = false
        if dist < markerData.drawDistance then
            DrawMarker(
                markerData.type,
                markerData.coords.x, markerData.coords.y, markerData.coords.z - 0.97,
                0, 0, 0, 0, 0, 0,
                markerData.radius, markerData.radius, 1.0,
                markerData.color.r, markerData.color.g, markerData.color.b, markerData.color.a,
                false, true, 2, nil, nil, false
            )
        end
        if dist < markerData.radius then
            if not inMarker then inMarker = true end
            showHelpText = true
            if IsControlJustReleased(0, 38) and not isPanelOpen then
                if not IsPedInAnyVehicle(PlayerPedId(), false) then
                    SetDisplay(true)
                    showHelpText = false
                else
                    QBCore.Functions.Notify('Araç içindeyken paneli açamazsınız!', 'error')
                end
            end
        else
            if inMarker then
                inMarker = false
                if isPanelOpen then
                    SetDisplay(false)
                end
            end
            showHelpText = false
        end
        if showHelpText then
            SetTextComponentFormat("STRING")
            AddTextComponentString("Paneli açmak için ~INPUT_CONTEXT~ tuşuna basınız")
            DisplayHelpTextFromStringLabel(0, 0, 1, -1)
        end
    end
end)

local PlayerData = {}

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    PlayerData.job = job
end)

RegisterNUICallback('close', function(_, cb)
    SetDisplay(false)
    cb('ok')
end)

RegisterNUICallback('playGame', function(data, cb)
    local Player = QBCore.Functions.GetPlayerData()
    local bet = tonumber(data.bet)
    local coin = data.coin
    if not coin or coin == "" then
        QBCore.Functions.Notify('Lütfen para yönü seçiniz!', 'error')
        cb(false)
        return
    end
    if bet == nil or bet < Config.FlipCoin.MinBet then
        QBCore.Functions.Notify('Bahis miktarı en az ' .. Config.FlipCoin.MinBet .. ' olmalı', 'error')
        cb(false)
        return
    end
    if Player.money.cash < bet then
        QBCore.Functions.Notify('Yeterli paranız yok!', 'error')
        cb(false)
        return
    end
    TriggerServerEvent('flipcoin:bet', coin, bet)
    cb(true)
end)

RegisterNUICallback('notify', function(data, cb)
    QBCore.Functions.Notify(data.text, data.type or 'primary')
    cb('ok')
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if isPanelOpen and IsControlJustReleased(0, 322) then
            SetDisplay(false)
        end
    end
end)

RegisterNetEvent('flipcoin:result', function(data)
    if not data then return end
    local result = data.result
    local win = data.win
    local amount = data.amount or 0
    lastWinAmount = win and amount or 0
    SendNUIMessage({
        type = "showFlip",
        result = result,
        win = win,
        amount = amount
    })
    Citizen.SetTimeout(3000, function()
        if win then
            QBCore.Functions.Notify("Tebrikler! " .. amount .. "₺ kazandınız!", "success")
        else
            QBCore.Functions.Notify("Üzgünüz! Kaybettiniz.", "error")
        end
    end)
end)

RegisterNUICallback('addWin', function(_, cb)
    if lastWinAmount > 0 then
        TriggerServerEvent('flipcoin:addWin', lastWinAmount)
        lastWinAmount = 0
    end
    cb('ok')
end)
