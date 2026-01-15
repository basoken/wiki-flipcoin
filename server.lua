local QBCore = exports['qb-core']:GetCoreObject()

local validCoins = {
    ['Yazı'] = 1,
    ['Tura'] = 2,
}

local function sanitizeBet(rawBet)
    local parsed = tonumber(rawBet)
    if not parsed or parsed <= 0 then return nil end
    return math.floor(parsed)
end

RegisterNetEvent('flipcoin:bet', function(coin, bet)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)
    if not player then return end

    local betAmount = sanitizeBet(bet)
    local minBet = Config.FlipCoin.MinBet or 1
    local maxBet = Config.FlipCoin.MaxBet or minBet
    local multiplier = Config.FlipCoin.WinMultiplier or 1.5
    local playerChoice = validCoins[coin]

    if not betAmount or betAmount < minBet or betAmount > maxBet then
        TriggerClientEvent('QBCore:Notify', src, ('Bahis miktarı %d - %d arasında olmalı.'):format(minBet, maxBet), 'error')
        return
    end

    if not playerChoice then
        TriggerClientEvent('QBCore:Notify', src, 'Geçersiz seçim.', 'error')
        return
    end

    if not player.Functions.RemoveMoney('cash', betAmount, "flipcoin-bet") then
        TriggerClientEvent('QBCore:Notify', src, 'Yeterli paranız yok!', 'error')
        return
    end

    local result = math.random(1, 2)
    local win = (result == playerChoice)
    local payout = win and math.floor(betAmount * multiplier) or 0
    local resultText = (result == 1) and "Yazı" or "Tura"

    if win and payout > 0 then
        local charinfo = player.PlayerData.charinfo or {}
        player.Functions.AddMoney('cash', payout, "flipcoin-win")
        print(("Flipcoin: %s %s oyuncusu %d₺ kazandı"):format(
            charinfo.firstname or player.PlayerData.name or 'Bilinmiyor',
            charinfo.lastname or '',
            payout
        ))
    end

    TriggerClientEvent('flipcoin:result', src, {
        result = resultText,
        win = win,
        amount = payout
    })
end)
