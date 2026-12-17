# RaidLootDPS

## 0.25.0 — 2026-12-17

- Update single-target Enhancement gear, tooltips and talent advice for short and long fights. Match local swap results by equipment, enchants, build and scenario.
- Rank raid drops using 381 comparisons across 27 simulated BiS profiles, with a minimum gain of 0.3%. Show the comparison item, keep BiS labels separate from measured gains, and leave player estimates in the optional raid member view.

## 0.24.0 — 2026-12-16

- Add 81 instance sets for 27 simulated profiles. Filter BiS by Barrow Deeps, Hyjal or Onyxia. Compare the best tested instance set with the drops needed for the overall set. Use `/rld barrow` for direct access.
- Compare 208 distinct trinkets across the supported profiles in a searchable list for both slots, including non-raid items, zero gains and downgrades. Use `/rld schmuck` or `/rld trinkets`. Local Shaman simulations can show the best swap for each saved set.
- Dim completed quest rewards missing from checked inventory. Owned items keep their normal appearance. Optional Syndicator integration reads the current character's bank and mail.
- Label single-target, AoE and healing sets in gear views, raid loot and tooltips. Compare Enhancement weapons by target count without switching scenarios.
- Highlight equipped enchants in green and saved Enhancement-only matches in blue in both enchant views.
- Show bag and bank quantities for each enchant material. Filter the enchant list and slot winners by availability. An asterisk marks saved bank balances.
- Show Auctionator costs for missing quantities per material and per enchant. Sort by remaining cost in either direction, with incomplete estimates last.

## 0.23.3 — 2026-12-16

- Open the simulation browser on the detected specialization for every class, including Elemental and Restoration Shamans. Enhancement remains the Shaman fallback when talents cannot be read.
- Clarify class coverage in the addon list and prepare automated WoW Forever packaging.

## 0.23.2 — 2026-12-16

First GitHub release for WoW Forever 1.60.1 (Interface 16001).

- Browse 27 simulated reference profiles with BiS sets, individual gear swaps, talent codes and stat weights from WoWSims Forever 1.0.71.
- See BiS and upgrade information in item tooltips, including previews in the simulation browser. Raid loot popups support token rewards and queue drops during combat.
- Compare Enhancement, Elemental and Restoration Shaman sets with profession, armor and PvP filters.
- Review Enhancement talent recommendations with Improved Ghost Wolf and Spirit Weapons. Close results favor less mana downtime.
- View Restoration Druid guide suggestions separately from simulated results.

The local simulation companion is separate. Personal simulations and exact raid member comparisons require that service. Healing values include overhealing. Tank rankings measure damage taken.
