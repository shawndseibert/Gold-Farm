-- Mailbox gold and current auction listings.
-- Inbox totals are readable at a mailbox. Owned auctions are readable at the auction house.
local _, ns = ...

local function AsMoney(value)
    if type(value) == "number" then
        return value
    end
    return tonumber(value) or 0
end

local function Ledger()
    local db = ns.db
    if not db.ledger then
        db.ledger = {}
    end
    return db.ledger
end

function ns:ReadMailbox()
    if not self.mailOpen then
        return
    end

    local shown, total = GetInboxNumItems()
    shown = shown or 0
    total = total or shown

    local waiting = 0
    local sold = 0
    local pending = 0
    for index = 1, shown do
        local _, _, _, _, money = GetInboxHeaderInfo(index)
        money = AsMoney(money)
        waiting = waiting + money

        local isInvoice = select(5, GetInboxText(index))
        if isInvoice then
            local invoiceType = GetInboxInvoiceInfo(index)
            if invoiceType == "seller" then
                sold = sold + money
            elseif invoiceType == "seller_temp_invoice" then
                pending = pending + 1
            end
        end
    end

    local ledger = Ledger()
    ledger.mailWaiting = waiting
    ledger.soldWaiting = sold
    ledger.pendingSales = pending
    ledger.mailPartial = total > shown
    ledger.mailCheckedAt = GetServerTime()
end

function ns:QueryListedAuctions(tries)
    tries = tries or 0
    if not self.ahOpen then
        return
    end
    if (self:IsScanning() or not C_AuctionHouse.IsThrottledMessageSystemReady()) and tries < 20 then
        C_Timer.After(1, function()
            ns:QueryListedAuctions(tries + 1)
        end)
        return
    end
    if not C_AuctionHouse.IsThrottledMessageSystemReady() then
        return
    end
    C_AuctionHouse.QueryOwnedAuctions({
        { sortOrder = Enum.AuctionHouseSortOrder.Buyout, reverseSort = false },
    })
end

function ns:ReadListedAuctions()
    if not self.ahOpen then
        return
    end

    local count = 0
    local potential = 0
    local owned = C_AuctionHouse.GetNumOwnedAuctions() or 0
    for index = 1, owned do
        local info = C_AuctionHouse.GetOwnedAuctionInfo(index)
        if info and info.status == Enum.AuctionStatus.Active then
            count = count + 1
            local buyout = AsMoney(info.buyoutAmount)
            if buyout > 0 then
                potential = potential + math.floor(buyout * (1 - ns.AH_CUT))
            end
        end
    end

    local ledger = Ledger()
    ledger.listedCount = count
    ledger.listedPotential = potential
    ledger.listedCheckedAt = GetServerTime()
end

function ns:LedgerRows()
    local ledger = Ledger()
    local rows = {}

    if ledger.mailCheckedAt and ledger.mailCheckedAt > 0 then
        rows[#rows + 1] = { label = "Mail waiting", value = self:MoneyText(ledger.mailWaiting or 0) }
        rows[#rows + 1] = { label = "From auction sales", value = self:MoneyText(ledger.soldWaiting or 0) }
        if (ledger.pendingSales or 0) > 0 then
            rows[#rows + 1] = {
                label = "Sales still pending",
                value = tostring(ledger.pendingSales),
            }
        end
        if ledger.mailPartial then
            rows[#rows + 1] = { label = "Mail", value = "More mail is not loaded yet" }
        end
    elseif HasNewMail() then
        rows[#rows + 1] = { label = "Mail", value = "New mail. Open a mailbox to total it." }
    else
        rows[#rows + 1] = { label = "Mail", value = "Open a mailbox to total waiting gold." }
    end

    if ledger.listedCheckedAt and ledger.listedCheckedAt > 0 then
        rows[#rows + 1] = { label = "Listed auctions", value = tostring(ledger.listedCount or 0) }
        rows[#rows + 1] = { label = "If they sell", value = self:MoneyText(ledger.listedPotential or 0) .. " after the cut" }
    else
        rows[#rows + 1] = { label = "Listed auctions", value = "Open the auction house to total them." }
    end

    return rows
end

function ns:LedgerText()
    local ledger = Ledger()
    local mailLine
    if ledger.mailCheckedAt and ledger.mailCheckedAt > 0 then
        mailLine = string.format(
            "Mail: %s waiting, %s from sales",
            self:MoneyText(ledger.mailWaiting or 0),
            self:MoneyText(ledger.soldWaiting or 0)
        )
        if (ledger.pendingSales or 0) > 0 then
            mailLine = mailLine .. string.format("    %d sale%s pending", ledger.pendingSales, ledger.pendingSales == 1 and "" or "s")
        end
        if ledger.mailPartial then
            mailLine = mailLine .. "    More mail not loaded yet"
        end
    elseif HasNewMail() then
        mailLine = "Mail: new mail waiting. Open a mailbox to total it."
    else
        mailLine = "Mail: open a mailbox to see waiting gold."
    end

    local listedLine
    if ledger.listedCheckedAt and ledger.listedCheckedAt > 0 then
        listedLine = string.format(
            "Listed: %d, potential %s after cut",
            ledger.listedCount or 0,
            self:MoneyText(ledger.listedPotential or 0)
        )
    else
        listedLine = "Listed: open the auction house to see potential earnings."
    end

    return mailLine, listedLine
end
