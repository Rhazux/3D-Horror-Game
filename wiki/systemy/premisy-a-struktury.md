---
title: Premisy a důkazní struktury (v3)
date: 2026-12-09
tags: [systemy, generator, v0-14, spoiler]
aliases: [Premisy, Struktury uvažování]
---

# Premisy a důkazní struktury (v3)

Šestnáct premis, čtyři pro každou budovu (`PREMISES` v `nc_data_v3.gd`). Premisa určuje roli oběti, motiv, důvod znovuotevření, původní mylnou teorii a důsledek. Z premisy a obtížnosti se vybere struktura, která nese důkaz.

| Budova | Premisy |
|---|---|
| St. Anne’s Hospital | altered drug register · concealed error · missing patient property · gap at handover |
| Greywick Picture House | edited reel · blackmail backstage · forged safety check · last night’s takings |
| North Quay Sorting Office | diverted registered parcel · swapped labels · altered weighbill · handover at the ramp |
| Blackthorn Chapel | stolen collection · missing register page · disputed bequest · repair cover-up |

## Struktury

| Struktura | Co hráč dělá | Chybná domněnka, kterou hra vysvětlí |
|---|---|---|
| chain (řetězec předání) | otisk na pouzdře → výdejka → vrácení → sešit vrátnice | otisk = čin |
| clock (srovnání hodin) | dvě kamery, jedna společná událost, seřízení hodin | nesrovnaný záznam dává opačné alibi |
| copy (originál × upravená kopie) | vázaný originál výdejní knihy, kopie přepsaná fialovou tužkou, seznam průkazů | kopie mluví pravdu |
| witness (omezený výhled) | svědek viděl osobu jen na rohu chodby, nákres výhledu, pracovní list | „šel k těm dveřím“ = vešel |
| blood (přítomnost × čin) | cizí krev sedí na dvojici, alibi jednoho | shoda krve = vina |
| moved (přesun těla) | málo krve u těla, vlečné stopy, krev oběti jinde | místo nálezu = místo činu |
| order (pořadí z více záznamů) | čas nálezu, přerušený hovor, seřízené hodiny ústředny | čas nálezu = čas činu |

Generátor (`nc_gen_v3.gd`) nejdřív zvolí události a čas, z nich skládá záznamy. Kontrola `validate` ověří: jediné řešení z celého spisu, mezistavy struktury **bez** charakteristik, trasu jen přes charakteristiky, to že nespojené stopy nikoho nevylučují, a že se neaktivní osoby nikde neobjeví.

**New Case** si pamatuje posledních osm spisů (`case_history_v3.json`) a vyhýbá se stejné premise, pachateli, struktuře a oběti. Historie mění jen to, jaký kód se nabídne; tentýž kód otevře vždy tentýž spis.

Related: [Registr osob](registr-osob-a-charakteristiky.md), [Důkazy a obrat](dukazy-a-obrat.md)
