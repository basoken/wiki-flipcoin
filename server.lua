local QBCore = exports['qb-core']:GetCoreObject()

RegisterNetEvent('flipcoin:bet', function(coin, bet)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    if Player.Functions.RemoveMoney('cash', bet, "flipcoin-bet") then
        local result = math.random(1, 2)
        local resultText = (result == 1) and "Yazı" or "Tura"
        local playerChoice = (coin == "Yazı") and 1 or 2
        local win = (result == playerChoice)
        local payout = win and math.floor(bet * Config.FlipCoin.WinMultiplier) or 0
        TriggerClientEvent('flipcoin:result', src, { result = resultText, win = win, amount = payout })
    else
        TriggerClientEvent('QBCore:Notify', src, 'Yeterli paranız yok!', 'error')
    end
end)

RegisterNetEvent('flipcoin:addWin', function(amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player and amount and amount > 0 then
        Player.Functions.AddMoney('cash', amount, "flipcoin-win")
        print(("Flipcoin: %s oyuncusu %d₺ kazandı"):format(Player.PlayerData.charinfo.firstname, amount))
    end
end)
