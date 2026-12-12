--!strict
-- Display data in the same order as docs/NORMAL_FORM_MOVESETS.md.
local kits: {[string]: {color: Color3, moves: {string}}} = {
	["Heatblast"] = { color = Color3.fromHex("FF9C27"), moves = { "Fireball", "Flame Burst", "Jet Dash", "Flame Pillar", "Firebreak" } },
	["Four Arms"] = { color = Color3.fromHex("FF5151"), moves = { "Four-Hit Rush", "Twin Uppercut", "Thunderclap", "Seismic Slam", "Grab and Toss" } },
	["XLR8"] = { color = Color3.fromHex("4BEDFF"), moves = { "Quick Step", "Passing Strike", "Vortex Run", "Redline Rush", "Skid Sweep" } },
	["Diamondhead"] = { color = Color3.fromHex("48F8C3"), moves = { "Shard Volley", "Blade Sweep", "Ricochet Shard", "Fault Spire", "Crystal Vise" } },
	["Cannonbolt"] = { color = Color3.fromHex("FFD44B"), moves = { "Bank Shot", "Shell Hop", "Brake Spin", "Wrecking Run", "Drop Ball" } },
	["Rath"] = { color = Color3.fromHex("FF842B"), moves = { "Claw Rake", "Pounce", "Shoulder Check", "Grapple Slam", "Flying Elbow" } },
	["Humungousaur"] = { color = Color3.fromHex("EFA95F"), moves = { "Tail Sweep", "Boulder Pitch", "Shoulder Drive", "Fault Line", "Overhead Crush" } },
	["Swampfire"] = { color = Color3.fromHex("A7E548"), moves = { "Flame Stream", "Vine Lash", "Seed Pods", "Root Snare", "Bog Flare" } },
	["Big Chill"] = { color = Color3.fromHex("63C3FF"), moves = { "Frost Breath", "Icicle Fan", "Cold Front", "Deep Freeze", "Icefall" } },
	["Echo Echo"] = { color = Color3.fromHex("9EEBFF"), moves = { "Sonic Ping", "Cone Shout", "Returning Echo", "Cross Chorus", "Resonance Mine" } },
	["Lodestar"] = { color = Color3.fromHex("FFDE43"), moves = { "Iron Disc", "Magnetic Recall", "Scrap Screen", "Rail Shot", "Magnetic Clamp" } },
	["Ghostfreak"] = { color = Color3.fromHex("BD99FF"), moves = { "Fade", "Ghost Glide", "Spectral Swipe", "Haunting Grasp", "Phantom Rush" } },
	["Jetray"] = { color = Color3.fromHex("FF565F"), moves = { "Eye Bolts", "Tail Bolt", "Banking Dive", "Strafing Run", "Focused Neuroshock" } },
	["Chromastone"] = { color = Color3.fromHex("FF6DCF"), moves = { "Prism Bolt", "Spectrum Fan", "Prism Dash", "Refraction Cross", "Spectrum Burst" } },
	["Feedback"] = { color = Color3.fromHex("89BCFF"), moves = { "Spark Shot", "Cable Lash", "Arc Relay", "Plug In", "Return Surge" } },
	["Gravattack"] = { color = Color3.fromHex("F88753"), moves = { "Gravity Well", "Repulse", "Orbiting Rubble", "Gravity Press", "Slingshot" } },
	["Clockwork"] = { color = Color3.fromHex("FFD35D"), moves = { "Time Ray", "Pendulum Sweep", "Fast Forward", "Stasis Dial", "Afterstrike" } },
	["Way Big"] = { color = Color3.fromHex("FF545C"), moves = { "Giant Sweep", "Quake Stomp", "Titan Toss" } },
	["Atomix"] = { color = Color3.fromHex("ACFF3F"), moves = { "Atom Bolt", "Reactor Pulse", "Jet Ascent", "Fusion Sphere", "Core Sweep" } },
	["Alien X"] = { color = Color3.fromHex("D6CDFF"), moves = { "Starbolt", "Pocket Stasis", "Celestial Lift", "Spatial Collapse", "Celestial Verdict" } },
}
return table.freeze(kits)
