# RaidLootDPS

When a boss drops an item, hover over it to see which specializations want it. RaidLootDPS separates **best-in-slot gear** from **immediate upgrades** so you can spot a set piece worth keeping even when equipping it today would lower your damage.

Built for **WoW Forever**. The interface is primarily in German.

## During a raid

- See which specializations use an item in a simulated BiS set and compare estimated gains against reference gear.
- Review multiple drops after combat. Token comparisons pick the best reward for each specialization.
- Inspect level 60 raid members or optionally use LFL gear data. The addon labels estimates and incomplete comparisons. It does not award loot or automatically send chat messages.
- Ctrl-click an item in the lists to try it on.

## Plan your gear

Browse 27 simulated profiles across nine classes, including talent codes, gear by slot, single-item comparisons and stat weights. Restoration Druids have separate guide suggestions and a limited healing model. Shamans get additional tools for comparing saved sets, professions, PvP eligibility and talent changes.

Compare both trinket slots, including non-raid gear. Filter BiS lists by Barrow Deeps, Hyjal or Onyxia. Check quest rewards against your inventory. The Shaman enchant list also shows missing materials and Auctionator costs.

## Getting started

| Command | Opens or toggles |
| --- | --- |
| `/rld sims` | BiS sets, swaps, stat weights and talents |
| `/rld trinkets` | Trinket swaps by slot |
| `/rld barrow` | Barrow Deeps gear by slot |
| `/rld raid` | Raid loot priorities and item search |
| `/rld raidloot` | Raid-wide drop alerts |
| `/rld bisloot` | Loot popups |
| `/rld scan off` | Disable raid inspection |
| `/rld skill enh` | Enhancement Shaman talent advice |

## How to read the numbers

The included reference profiles use [WoWSims Forever](https://github.com/wowsims/forever) 1.0.71. DPS profiles measure damage, healer profiles include overhealing, and tank profiles prioritize reduced damage taken. Small differences can be simulation noise. Reference gains do not predict the exact improvement for a specific player.

**No external program is needed for the included lists and tooltips.** Personal resimulation and exact raid-member simulations require a separate local companion that is not included in this download. If you already use that companion, back up your generated results before updating.

Auctionator, Syndicator and LFL are optional. [Source code](https://github.com/Koruyo/RaidLootDPS) · [Report a problem](https://github.com/Koruyo/RaidLootDPS/issues)
