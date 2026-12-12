--!strict
-- Display data in the same order as docs/NORMAL_FORM_MOVESETS.md.
local kits: {[string]: {index: number, special: string, color: Color3, moves: {string}}} = {
	["Heatblast"] = { index = 1, special = "Fire Surf", color = Color3.fromHex("FF9C27"), moves = { "Fireball", "Flame Burst", "Jet Dash", "Flame Pillar", "Firebreak" } },
	["Four Arms"] = { index = 2, special = "Heavy Lift", color = Color3.fromHex("FF5151"), moves = { "Four-Hit Rush", "Twin Uppercut", "Thunderclap", "Seismic Slam", "Grab and Toss" } },
	["XLR8"] = { index = 3, special = "Ultra Speed", color = Color3.fromHex("4BEDFF"), moves = { "Quick Step", "Passing Strike", "Vortex Run", "Redline Rush", "Skid Sweep" } },
	["Diamondhead"] = { index = 4, special = "Crystal Architect", color = Color3.fromHex("48F8C3"), moves = { "Shard Volley", "Blade Sweep", "Ricochet Shard", "Fault Spire", "Crystal Vise" } },
	["Cannonbolt"] = { index = 5, special = "Roll Up", color = Color3.fromHex("FFD44B"), moves = { "Bank Shot", "Shell Hop", "Brake Spin", "Wrecking Run", "Drop Ball" } },
	["Rath"] = { index = 6, special = "Let Me Tell Ya!", color = Color3.fromHex("FF842B"), moves = { "Claw Rake", "Pounce", "Shoulder Check", "Grapple Slam", "Flying Elbow" } },
	["Humungousaur"] = { index = 7, special = "Growth Spurt", color = Color3.fromHex("EFA95F"), moves = { "Tail Sweep", "Boulder Pitch", "Shoulder Drive", "Fault Line", "Overhead Crush" } },
	["Swampfire"] = { index = 8, special = "Replant", color = Color3.fromHex("A7E548"), moves = { "Flame Stream", "Vine Lash", "Seed Pods", "Root Snare", "Bog Flare" } },
	["Big Chill"] = { index = 9, special = "Phase Flight", color = Color3.fromHex("63C3FF"), moves = { "Frost Breath", "Icicle Fan", "Cold Front", "Deep Freeze", "Icefall" } },
	["Echo Echo"] = { index = 10, special = "Split Chorus", color = Color3.fromHex("9EEBFF"), moves = { "Sonic Ping", "Cone Shout", "Returning Echo", "Cross Chorus", "Resonance Mine" } },
	["Lodestar"] = { index = 11, special = "Magnetic Lift", color = Color3.fromHex("FFDE43"), moves = { "Iron Disc", "Magnetic Recall", "Scrap Screen", "Rail Shot", "Magnetic Clamp" } },
	["Ghostfreak"] = { index = 12, special = "Possession", color = Color3.fromHex("BD99FF"), moves = { "Fade", "Ghost Glide", "Spectral Swipe", "Haunting Grasp", "Phantom Rush" } },
	["Jetray"] = { index = 13, special = "Afterburner", color = Color3.fromHex("FF565F"), moves = { "Eye Bolts", "Tail Bolt", "Banking Dive", "Strafing Run", "Focused Neuroshock" } },
	["Chromastone"] = { index = 14, special = "Prism Aegis", color = Color3.fromHex("FF6DCF"), moves = { "Prism Bolt", "Spectrum Fan", "Prism Dash", "Refraction Cross", "Spectrum Burst" } },
	["Feedback"] = { index = 15, special = "Catch and Return", color = Color3.fromHex("89BCFF"), moves = { "Spark Shot", "Cable Lash", "Arc Relay", "Plug In", "Return Surge" } },
	["Gravattack"] = { index = 16, special = "Gravity Shift", color = Color3.fromHex("F88753"), moves = { "Gravity Well", "Repulse", "Orbiting Rubble", "Gravity Press", "Slingshot" } },
	["Clockwork"] = { index = 17, special = "Time Anchor", color = Color3.fromHex("FFD35D"), moves = { "Time Ray", "Pendulum Sweep", "Fast Forward", "Stasis Dial", "Afterstrike" } },
	["Way Big"] = { index = 18, special = "Cosmic Ray", color = Color3.fromHex("FF545C"), moves = { "Giant Sweep", "Quake Stomp", "Titan Toss" } },
	["Atomix"] = { index = 19, special = "Reactor Overdrive", color = Color3.fromHex("ACFF3F"), moves = { "Atom Bolt", "Reactor Pulse", "Jet Ascent", "Fusion Sphere", "Core Sweep" } },
	["Alien X"] = { index = 20, special = "Space Fold", color = Color3.fromHex("D6CDFF"), moves = { "Starbolt", "Pocket Stasis", "Celestial Lift", "Spatial Collapse", "Celestial Verdict" } },
}
return table.freeze(kits)
