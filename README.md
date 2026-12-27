# Gold Farm

![Gold Farm logo](Logo.png)

Personal gold-per-hour advisor for **WoW: Forever** (Interface `16001`).

Gold Farm reads your character, prices the auction house you are standing at, and ranks farms you can actually run. If AHDB is loaded, Gold Farm uses that scan instead of starting a second one. Gold Farm is the "what should I do this hour" layer.

The AddOns folder stays `Gild` so the local install and saved scans in `GildDB` keep working. In game the addon is named Gold Farm.

## Install with WowUp-CF

WowUp-CF lives in `C:\Users\seiborg\AppData\Local\Programs\wowup-cf`. That folder is the manager. Forever addons go in:

```
E:\World of Warcraft\_forever_\Interface\AddOns\Gild
```

Run `Install-WowUp.ps1` to link that folder to this workspace. Saved edits are what Forever loads. In game, `/reload` picks them up.

WowUp lists a linked folder only when **Options**, **Application**, **Enable Symlink Support** is on. Then use **My Addons**, **Re-Scan Folders**.

## Update with WowUp-CF

WowUp updates an addon from a release source. `Package-WowUp.ps1` builds `dist\Gild-<version>-forever.zip`. The public release lives at https://github.com/shawndseibert/Gold-Farm. In WowUp use **Get Addons**, **Install from URL**, and paste that repository URL. Later versions show up under **Check Updates**.

Local testing still uses the linked folder. Keep that local copy ignored in WowUp so an update check does not replace the link.

## Use

1. Open Gold Farm from OneForAll's plugins tab, the minimap AddOns menu, the Gold Farm logo, or `/gf`. Right-click OneForAll's info bar, open **Other addons**, and tick **Gold Farm** to show projected gold and gold per hour. Click that value to open or close Gold Farm. Drag the logo wherever you want. `/gf coin` puts it back on the right edge.
2. Open your faction auction house. If AHDB is loaded, Gold Farm waits for that scan and prices from it. Otherwise Gold Farm starts its own scan.
3. Click **Scan AH** or type `/gf scan` to scan again.
4. Forever allows one full scan about every 15 minutes, shared by every addon. If AHDB or OneForAll already started that scan, Gold Farm reads the same list and does not start another.

The hero card is the best current option for this character. A farm only appears when this character has the profession skill, the level, and, for a kill farm, can fight the mobs. Gold per hour is an estimate: a stable auction price, mixed from the scan median and the sell-soon wall, after the 5% faction cut, or the vendor price if that pays more. That price is times how many of that item the camp can actually produce, then reduced when that item sells slowly. If the sell-soon wall crashes, ranking follows the crash. If it spikes, ranking stays on the mix. Cloth and other drop farms use the Questie drop chance and spawn count. Herbs and ore use the node count in that zone. Common herbs count the 17 December doubling. Black Lotus keeps the scarce catalog count. A cheap cloth that drops often can beat a dearer item that rarely drops. A cheaper item that sells at once can beat a dearer item that sits. It is not gold already waiting in a bag or mailbox. Herbalism, mining, skinning, cloth, and fishing all use the same ranking. A kill farm counts the named item and the other recorded Questie drops from those same mobs. A zone grind can rank above a single-item farm when those combined drops pay more. The grind estimate uses recorded Questie drop chances. Wetlands raptors still count Medium Leather and Raptor Eggs. Kill pace uses character level against the mob levels, specialization role, and run speed. Local NPC data has spawn counts and levels. It does not store respawn timers. While a merchant or the auction house is open, Gold Farm washes bag slots gold or red, including Bagnon bags. Gold means sell that item on the auction house. Red means vendor it. Chat also prints how many bag slots to sell and how many to vendor. An unbound item flashes red when the vendor pays at least as much as the auction sell-soon price after the 5% cut, and gold when the auction house pays more. A bound item the vendor will buy flashes red because it cannot be auctioned. Quest items and keys stay unmarked. Unbound items with no auction price on the last scan stay unmarked. Ctrl-Right-Click a bag item to ignore it, so a carried knife, food, reagent, or arrows stay out of the sale marks and the sell advice. The same click stops ignoring that item. The bag settings gear lists ignored items, and clicking one starts advising it again. The flashes stop when the merchant or auction house closes, unless the away toggle is on. The Session tab tracks this play stretch: projected haul by skinning, fishing, herbalism, mining, cloth, and other loot, plus coin, quest gold, repairs, buys, and auction fees. Best pickups lists the three session items still in your bags with the highest projected value. Haul, trade rows, and those pickups drop when that loot is sold, banked, or listed. Vendor gold and mail gold move into the session total. Projected gold includes unsold loot. Cash gained is the change in your purse. A gain reads as ahead. A loss reads as behind. The Session tab has a Reset session button. Click it, then click Confirm reset, to start a new session. Sellable items already in your bags are counted in that new session. The session also resets after 4 hours logged out. Farm ranking does not use the session. Click the top banner to collapse or expand the panel. The collapse button does the same. Collapse shrinks the panel from the bottom and leaves the top banner. The collapsed banner fades out at the bottom, keeps a border on the top and sides, and shows the live session gold, gold per hour, and ahead or behind. That collapsed banner comes back the next time you log in, and it shows the Gold Farm logo in place of the title. Click the banner again to open the full panel. Light Leather counts toward Skinning even when that leather is not one of the ranked farms. Raw fish and other fishing catches count toward Fishing. Bread and other food stay in Other loot. The Flips tab, Auction House Flip, lists the current flips with item icons, buy price, the sell-soon price after the cut, profit, listed supply, and sale speed. The list scrolls. A flip has to beat the price buyers can already pay, not a higher market average. A scan cannot see completed sales, so sell time stays unknown until a second full scan shows how many units left the listings.

The card shows the farm item with its bag icon. Hover the icon for the same item tooltip as a bag. Shift-click an item icon to paste the link into chat. If the Auction House Buy tab is open and chat is closed, shift-click puts the item name in the Auction House search. A kill farm then lists the best mobs, each with a portrait, the farm items that mob yields, and the Questie drop chance when the local Forever table has one. A missing chance is marked unknown. Skinning leather is marked skinned, because the stored leather number is a loot chance, not the skinning yield. Skinning camps list the beasts you can actually hunt, ordered by how many spawn in the zone. The hourly gold uses the latest full auction scan. The earlier 66 gold figure came from a partial list of 2,048 auctions. Gather farms name the node when Gold Farm knows it. The card also lists the three steps for that farm. **Take me there** opens the zone map, lists the camps from the local spawn data, and pins the next camp each time you click it. A fishing pin sits on a known pool in that zone. If Gold Farm has no spot for the farm, it clears the previous pin so an older marker does not stay on the map. Click a row to guide that farm. The other top farms stay listed, including #1, so you can click back. `/gf go` does the same for the selected farm.

Open a mailbox to total gold waiting there, including auction sales that have not been collected. Open the auction house to total what is still listed and the potential earnings after the house cut. Gold Farm keeps the last checked amounts until the next visit.

## What stays local

Auction scans cannot see completed sales. Listed quantity is supply, not demand. After a second full scan, a drop in listed quantity is only a lower bound on turnover, because new listings can arrive in the same window. Farm ranking does not use your own farming session. The Session tab does measure that session. Reset session starts a new one and counts the sellable items already in your bags. The session also resets after 4 hours logged out. Prices are stored per region + ruleset/realm + faction in `GildDB`.

## Commands

- `/gf` toggle the window (`/goldfarm` and `/gild` do the same)
- `/gf scan` full auction scan
- `/gf go` open the map and guide the selected farm
- `/gf coin` reset the gold coin position
- `/gf ahf` open the Auction House Flip tab
- `/gf session` open the Session tab
- `/gf mini` collapse the panel into the session widget
- Ctrl-Right-Click a bag item to ignore or un-ignore it for sale advice
- Click the top banner to collapse or expand Gold Farm
- Opening the auction house starts a scan, or uses the AHDB scan when that addon is loaded
