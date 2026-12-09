# SPDX-License-Identifier: GPL-3.0-or-later
"""The lands. Each has a map in src/, and the generators make its own pictures, names and so on when LAND is its number.
tools/build.py builds the game for each, and works out what has to change in memory when you sail to it."""
LAND=0
MAPS=['map.txt','desert.txt','north.txt','ash.txt','realm.txt']
NSEA=4        # those that ships go to. The last, the Shadow Realm, has no towns or quests, and what's been seen of it isn't saved
NAMES=['GREEN ISLE','BURNING SANDS','FROZEN NORTH','ASHLANDS','SHADOW REALM']
