--!strict
-- Sound ids for Config.Sound (docs/SOUND.md section 8). Every id is a recorded sound from Roblox's licensed
-- libraries: ProSoundEffects (effects, ambience), APM Music and DistroKid (music, stingers).
-- A comment above each key names the recordings and their lengths. Keys are grouped as in the doc.

return {
	-- The mix (docs/SOUND.md sections 3, 7): read by client/SoundKit and client/SoundScape.
	Mix = {
		-- SoundGroups under SoundService: music sits under the world; the screens are quieter than the fights
		Groups = { Master = 1, Music = 0.32, Ambience = 0.45, World = 0.7, Combat = 0.75, Ui = 0.55 },
		-- a light compressor on Master keeps peaks even on phone speakers
		Compressor = { Threshold = -14, Ratio = 3, Attack = 0.01, Release = 0.2, GainMakeup = 0 },
		MusicFade = 3, -- seconds a track crossfades over
		Rest = { 20, 50 }, -- seconds of quiet between two place tracks (the ambience carries it)
		BedFade = 4, -- seconds two takes of a bed (or two beds) crossfade over, so a seam is never heard
		Duck = { Amount = 0.35, Down = 0.15, Hold = 0.6, Up = 1.2 }, -- music volume x Amount for a breath
		CritDuck = 0.35, -- seconds a crit ducks the music: only a short breath
		MaxVoices = 24, -- one-shots at once; a new one is dropped when full
		HearRange = 140, -- studs from the camera past which a positional one-shot is not played
		PitchJitter = 0.04, -- +-4 %: never the same twice
		VolumeJitter = 0.1, -- +-10 %
		Cooldown = 0.06, -- default seconds between two plays of one cue (stops a batch stacking one sound)
		MinDistance = 8, -- default roll-off: full within this, silent at MaxDistance (InverseTapered)
		MaxDistance = 110,
		Volume = 0.6, -- default volume of a cue
		Tick = 0.5, -- SoundScape's look at where the player is, seconds
		Calls = { 8, 25 }, -- seconds between two calls of a place
		CallDistance = { 25, 60 }, -- studs from the camera a call comes from, in a random direction (so it pans)
		CallVolume = 0.35,
		BedVolume = 0.5,
		StingerVolume = 0.6,
		MusicVolume = 0.6,
		Longest = 8, -- seconds a one-shot may last before it fades out (a long take, the Arena's cheer)
		CheerSeconds = { 6, 3 }, -- the Arena crowd's cheer on a win, on a loss (a loss is shorter)
		CheerVolume = { 0.8, 0.45 },
		-- the nearest few positional loops near the camera, how loud, and how far each kind carries (studs)
		Loops = {
			Max = 6,
			-- sources of one kind closer than this are one (a fountain's jets, a campfire's lights)
			Merge = 25,
			Volume = 0.5,
			Range = {
				river = 120,
				waterfall = 170,
				sea = 150,
				fountain = 50,
				pond = 40,
				mill = 60,
				fire = 40,
				torch = 28,
				forge = 60,
				crowd = 90,
				flag = 35,
				portal = 50,
			},
		},
		SwingLead = 0.12, -- seconds before the strike its whoosh starts, so the whoosh peaks as it lands
		VoiceChance = 0.34, -- a monster's attack voices now and then (about one in three)
		VoiceCooldown = 3, -- seconds one monster stays quiet after a voice
		WorkCooldown = 2.5, -- seconds one slime's work or eating sound waits before the next (a busy farm stays calm)
		PlopDelay = 0.6, -- seconds from a rod's cast to its bobber landing
		RevealDelay = 0.8, -- seconds from an upgrade's start to its reward jingle (the pieces fade in meanwhile)
		-- an egg's cracks through its shaking, more the rarer it is; the stinger of an own hatch by kind (plain: none)
		EggCracks = { plain = 1, material = 2, dual = 3, secret = 4 },
		HatchStingers = { dual = "dual", secret = "secret", material = "new_slime" },
	},

	-- Where a key differs from its prefix's default (group, volume, cooldown, MinDistance, MaxDistance).
	-- Prefix groups: SoundRules.Groups.
	Cues = {
		["hit.crit"] = { Volume = 0.75 },
		["voice.boss"] = { Volume = 0.9, MaxDistance = 240, Cooldown = 2 },
		["fight.start"] = { Volume = 0.7, MaxDistance = 200, Cooldown = 1 },
		["fight.wave"] = { Volume = 0.7, Group = "Ui", Cooldown = 1 },
		["fight.boss"] = { Volume = 0.8, Group = "Ui", Cooldown = 1 },
		["impact.meteor"] = { Volume = 0.85, MaxDistance = 200 },
		["impact.explosion"] = { Volume = 0.75, MaxDistance = 160 },
		["land.heavy"] = { Volume = 0.7 },
		eat = { Volume = 0.4, MaxDistance = 45, MinDistance = 6 },
		chop = { Volume = 0.4, MaxDistance = 45, MinDistance = 6 },
		sizzle = { Volume = 0.35, MaxDistance = 45, MinDistance = 6 },
		["train.hit"] = { Volume = 0.45, MaxDistance = 45, MinDistance = 6 },
		dig = { Volume = 0.4, MaxDistance = 45, MinDistance = 6 },
		plant = { Volume = 0.4, MaxDistance = 45, MinDistance = 6 },
		water = { Volume = 0.35, MaxDistance = 45, MinDistance = 6 },
		harvest = { Volume = 0.4, MaxDistance = 45, MinDistance = 6 },
		["fish.cast"] = { Volume = 0.4, MaxDistance = 45, MinDistance = 6 },
		["fish.plop"] = { Volume = 0.4, MaxDistance = 45, MinDistance = 6 },
		["fish.reel"] = { Volume = 0.35, MaxDistance = 45, MinDistance = 6 },
		["fish.catch"] = { Volume = 0.45, MaxDistance = 45, MinDistance = 6 },
		breed = { Volume = 0.45, MaxDistance = 60, Cooldown = 2 },
		["egg.crack"] = { Volume = 0.6, Cooldown = 0.15 },
		["wheel.tick"] = { Volume = 0.35, Cooldown = 0.03 },
		["ui.tab"] = { Volume = 0.35 },
		upgrade = { Volume = 0.6, Group = "Ui", Steady = true, Cooldown = 0.5 },
		toast = { Volume = 0.35, Cooldown = 0.3 },
		cheer = { Volume = 0.55, MaxDistance = 160, Cooldown = 2 },
		page = { Volume = 0.45, Cooldown = 0.15 },
	},

	-- A skill's element (its charge, release and hit cues: SoundRules.Elements). Monster specials go by their map and
	-- kind (SoundRules.skillCues).
	Elements = {
		arcane_barrage = "arcane",
		arcane_lance = "arcane",
		frost_burst = "ice",
		meteor = "fire",
		sanctuary = "holy",
		healing_ring = "holy",
		ward = "holy",
		mend = "holy",
		squad_tonic = "holy",
		acid_rain = "acid",
		catalyst_cloud = "acid",
		cursed_flask = "dark",
		whirlwind = "wind",
		area_slash = "wind",
		arrow_volley = "volley",
		arrow_rain = "volley",
		piercing_shot = "volley",
		snare_arrow = "volley",
		shield_wall = "guard",
		bulwark = "guard",
		taunt = "guard",
		shield_bash = "guard",
		dash_strike = "war",
		breaker_strike = "war",
		-- the weapons' own skills (Config.Classes.Weapons), by their weapon's theme
		iron_breaker = "war",
		rune_cleave = "arcane",
		rune_sever = "arcane",
		daylight_arc = "holy",
		daybreak = "holy",
		dawn_tempest = "holy",
		flare_sweep = "fire",
		sunsplitter = "fire",
		solar_storm = "fire",
		iron_bash = "slam",
		frost_bash = "ice",
		warden_wall = "ice",
		sticky_slam = "acid",
		goo_wall = "acid",
		goo_fortress = "acid",
		crown_bash = "guard",
		royal_guard = "holy",
		bastion_of_kings = "holy",
		iron_volley = "volley",
		whirling_volley = "wind",
		whisper_snare = "wind",
		shooting_stars = "arcane",
		star_pin = "arcane",
		starfall = "arcane",
		lunar_volley = "dark",
		moon_snare = "dark",
		moonfall = "dark",
		chill_burst = "ice",
		prism_frost = "ice",
		prism_lance = "holy",
		void_frost = "dark",
		void_lance = "dark",
		comet = "fire",
		astral_frost = "ice",
		astral_lance = "arcane",
		astral_meteor = "arcane",
		healing_circle = "heal",
		moonlit_ring = "arcane",
		enchanted_ward = "arcane",
		petal_ring = "nature",
		petal_ward = "nature",
		lifebloom_sanctuary = "nature",
		spring_ring = "nature",
		bark_ward = "nature",
		everbloom_grove = "nature",
		iron_tonic = "war",
		fizz_tonic = "acid",
		hex_flask = "dark",
		philosophers_draught = "holy",
		gilded_curse = "dark",
		transmutation = "fire",
		grand_tonic = "arcane",
		grand_hex = "dark",
		grand_catalyst = "acid",
		splitting_chop = "war",
		frost_cleave = "ice",
		glacier_split = "ice",
		hunters_volley = "volley",
		blaze_volley = "fire",
		cinder_pin = "fire",
		quartz_ward = "arcane",
		rose_ring = "heal",
		crystal_stasis = "arcane",
	},
	-- A skill whose landing is its own sound.
	Impacts = {
		meteor = "impact.meteor",
		comet = "impact.meteor",
		astral_meteor = "impact.meteor",
		solar_storm = "impact.explosion",
		starfall = "impact.explosion",
		moonfall = "impact.explosion",
		transmutation = "impact.explosion",
		grand_catalyst = "impact.explosion",
		bastion_of_kings = "impact.ground",
		goo_fortress = "impact.ground",
		crown_bash = "impact.ground",
		everbloom_grove = "impact.ground",
	},

	-- A monster's voice (Config.Dungeon.Fx.Monsters id -> voice.<kind>); any not listed is a slime.
	Voices = {
		green_boar = "beast",
		dark_bear = "beast",
		lava_bull = "beast",
		dark_fox = "beast",
		lava_wolf = "beast",
		ice_mammoth = "big",
		ice_yeti = "big",
		lava_golem = "big",
		dark_hare = "small",
		ice_fox = "small",
		ice_leopard = "small",
		green_sprout = "small",
		green_bristle = "small",
		green_bee = "insect",
		green_moth = "insect",
		lava_phoenix = "bird",
		dark_bat = "bird",
		dark_totem = "stone",
		lava_tortoise = "stone",
		green_snail = "stone",
		ice_golem = "ice",
		ice_wisp = "ice",
		ice_sleet = "ice",
		ice_penguin = "ice",
		lava_newt = "fire",
		lava_drake = "fire",
		lava_cinder = "fire",
		green_dandelion = "plant",
		green_turtle = "plant",
		dark_deer = "plant",
		dark_wyrm = "plant",
		dark_sporepop = "slime",
	},

	-- Music: three full tracks each (90 s or more), real instruments.
	Music = {
		-- Village Day 134s, Landscape Garden 99s, Village Jig 143s
		village_day = { 1845197284, 1845208804, 95631966166002 },
		-- Wildflower Waltz Folk Harp 110s, Summer Bower Quietude 150s, Gentle Kindness Piano Only 126s
		village_night = { 87206063742361, 90508505081239, 9046884738 },
		-- Dragon's Breath Inn 138s, The Bard Who Never Left the Tavern 139s, Medieval Castle 92s
		market = { 126739564081315, 117317104791371, 1839906422 },
		-- Rolling Fields 162s, Green Valley Scene 248s, Pastures Green 135s
		meadow = { 118810872212021, 1837598975, 130182237855242 },
		-- The Magical Forest 2 190s, The Enchanted Forest 107s, The Magic That Is the Forest 154s
		mushroom = { 1837134720, 1837211641, 1840033883 },
		-- Celtic Fire 173s, Sands Of Time Underscore 156s, Fateful Moment 135s
		ember = { 1842453359, 1842872186, 1842868825 },
		-- Eternal Ice 201s, Cold Winter 141s, Cold Light 147s
		frost = { 9042042581, 9048463752, 1838009757 },
		-- Majestic Beauty 155s, Shining Sky Alternate 184s, Ocean Sunrise 225s
		heart = { 9043248931, 9046467963, 9048793804 },
		-- Mischievous Elves 125s, Forest Chase 99s, Mischievous Creature 125s
		dungeon_meadow = { 1841594035, 1845205138, 1843503172 },
		-- Haunted Forest 132s, Lair of the Wizard 138s, Dark Forest A 140s
		dungeon_mushroom = { 1841595283, 1841594242, 1848132434 },
		-- Ghastly Unknown Underscore 147s, Intruder 123s, Onslaught 94s
		dungeon_lava = { 1843501883, 1842871662, 1842868526 },
		-- Ice Palace 138s, Cobble Together 180s, Mystic Corridor 142s
		dungeon_ice = { 1841593852, 1838732764, 1843502206 },
		-- Fight A 125s, Fight C 125s, Unconditional 119s
		fight = { 1847839454, 1847839492, 1837463064 },
		-- East Epic Battle 133s, Battle Of Wonderland 172s, Epic Battle Momentum 218s
		boss = { 9042561127, 1845108839, 93280557270748 },
		-- Darkness On The Edge Of Time 131s, Ultimate Icon Underscore 114s (choir), Final Strike 129s
		mega = { 1848159249, 1837946107, 1836763514 },
		-- Frontiers Underscore 130s, Heroic Combat 174s, Heroic Battle 108s
		arena = { 1842961239, 1839526371, 1837222909 },
		-- The bandstand's concert (near the stage while a show runs): Happy Moves 137s (dance pop), Count Me In (e) 104s
		-- (indie dance), Sax'n Roll 179s (rock and roll)
		concert = { 1842185278, 1837748133, 9043855320 },
	},

	-- Stingers: 3-12 s, orchestral.
	Stingers = {
		-- Victory Fanfare Sting 10s, Victory Is Ours 7s, Olympic Victory 10s
		victory = { 1836473422, 1844220041, 9043656146 },
		-- Seconds Til Defeat 4s, Sitting with Sadness 10s
		defeat = { 9045918379, 9048278630 },
		-- Race to the End sting 11s, Brute Force Sting 3 6s
		boss_arrive = { 9045931290, 1837950656 },
		-- Mysterious Discovery Sting 11s, White Owl Tag2 7s
		secret = { 9041717269, 9048757954 },
		-- Playful Discovery 6s, New Discovery 4s
		dual = { 1841840839, 1837765739 },
		-- Ready for Victory 8s, Power To Achieve Sting 10s
		level_up = { 9043754128, 1836468911 },
		-- Triumphant Fanfare 11s and 5s
		jackpot = { 1845366156, 1845287239 },
		-- Delightful Discovery 2 10s, Small Discoveries (b) 4s
		new_slime = { 9038675607, 9040172806 },
	},

	-- Ambience beds: two steady recordings of 36 s or more each.
	Beds = {
		-- Neighborhood Birds 1 46s, Birds Park 2 57s
		village_day = { 9112835056, 9113444360 },
		-- Crickets Night 3 64s, Crickets Night 1 56s
		village_night = { 9112764573, 9112765304 },
		-- Mountain Birds 2 40s, Rural Daytime Ext Birds 96s
		meadow_day = { 9112832297, 9118752861 },
		-- Farmland Presence 2 70s, Crickets Night 2 51s
		meadow_night = { 9112777821, 9112764806 },
		-- Forest Ambience 2 57s, Jungle Dawn 2 46s
		mushroom_day = { 9112781689, 9112806209 },
		-- Jungle Frogs 3 50s, Jungle Insects 2 52s
		mushroom_night = { 9112808138, 9114894515 },
		-- Lava Fire Deep Rumbling 2, 42s and 53s
		ember = { 9112822943, 9112823229 },
		-- Desert Wind Whistley Light Gusts 2 92s, Desert Wind Whistley Light Gusts 1 37s
		frost_day = { 9114057128, 9114057104 },
		-- Timber Wolves Small Pack Sustained Howling 1 54s, Large Pack 2 62s (wolf voices, not pure wind)
		frost_night = { 9120052716, 9120051995 },
		-- Convict Lake 1 36s, Convict Lake 2 45s
		heart = { 9112761455, 9112761578 },
		-- Outdoor Walla 2 71s, Western Town 4 36s
		market_day = { 9112841064, 9112903933 },
		-- Small Town Ambience 1 36s, Crickets Distant City Rumble 1 55s
		market_night = { 9112874053, 9112764346 },
		-- Stadium Crowd 2 51s and 74s
		arena = { 9119562311, 9119562527 },
	},

	-- Calls: single sounds, 1-6 s.
	Calls = {
		-- Free CC0 BigSoundBank: bsb_robin1, bsb_robin2, bsb_robin5, bsb_blackbird5, bsb_blackcap1
		birds = { 93976173389703, 123723950700327, 80732099986794, 100470893192652, 99233935211744 },
		-- Owl Hooting Reverberant Several 1, 2, 3 (5-6s)
		owl = { 9117181540, 9117181886, 9117181875 },
		-- Raven 11 1s, 3, 4, 1, 2 2s, 12 3s
		crow = { 9118066964, 9118066014, 9118066001, 9118065622, 9118065645, 9118067222 },
		-- Free CC0 BigSoundBank: bsb_gust_a/b/c/d (real wind, shaped into single gusts)
		gust = { 91445364257715, 102664667824951, 74258175459970, 111644819132993 },
		-- Free CC0: oga_croak1, oga_croak3, oga_croak4 (OpenGameArt Frog Croaks), bsb_one_frog
		frog = { 134705640053584, 114059126186395, 81135519890887, 121865183596234 },
		-- Wood Door Creak Squeak 2 2s, Wood Strain Stress Creaking 6s, Wood Crack Thick Splintering 6s,
		-- Wood Groan Creak 1s, Bow Stretches Wood Creaking 1s
		forest = { 9120839010, 9126282474, 9126239755, 9120881979, 9125407481 },
	},

	-- Positional loops: 20 s or more.
	Loops = {
		-- Stream Small River 1 27s, 2 36s
		river = { 9119647236, 9119647238 },
		-- Waterfall Steady Stream 2 37s, Waterfall Heavy Water Flow 2 61s
		waterfall = { 9120552671, 9120551672 },
		-- Surf Medium Moderate Air Tide Rollup 3 57s, Surf Ocean Wave Impact On Zuma Beach 4 40s
		sea = { 9119676800, 9119677305 },
		-- Water Fountain 1 36s, 2 46s
		fountain = { 9120557629, 9120557693 },
		-- Calm Water Lap 1 44s, Active Water Lap 3 48s
		pond = { 9113665479, 9112737853 },
		-- Free CC0 BigSoundBank: bsb_watermill_a, bsb_watermill_b (Watermill, two 40s cuts)
		mill = { 75517427340651, 105939188903057 },
		-- Fireplace Constant Burning Flame 1 36s, 4 43s
		fire = { 9112780193, 9112780462 },
		-- Wind Whipped Fire 1 36s, 2 42s
		torch = { 9112906396, 9112906577 },
		-- Free CC0 BigSoundBank: bsb_branching_fire, bsb_wood_stove (roaring fire, two 30s cuts)
		forge = { 132953785268145, 116425065693594 },
		-- Fight Crowd Walla 3 66s, Fight Crowd 2 36s, Crowd Cheer And Applause 2 80s
		crowd = { 9112780037, 9112779997, 9112766203 },
		-- Giant Flag Flap 2 27s, Flag Flap Pitched Down 4 27s
		flag = { 9114576083, 9114461977 },
		-- Magic Glow Constant Deep Ticking Bassy Hum 2 21s, Magic Glow Constant Pulsing Warbled Hum 41s
		portal = { 9116389876, 9125636599 },
	},

	-- One-shot effects, short and dry unless noted.
	Fx = {
		-- The concert's crowd cheering at a peak of the show: Wrestling Crowd 1 5s, 4 4s, 6 5s, 3 4s
		cheer = { 9120974911, 9120974402, 9120974515, 9120974378 },
		-- Swings
		-- Sword Swish 201, 301, Sword Whip 101, Whoosh Thick Quick 2, Swish Med High End Sharp Swords
		["swing.sword"] = { 9119749044, 9119749139, 9119750537, 9120742716, 9126014082 },
		-- Whoosh Heavy Punches 11, 8, 9, Web Whoosh Fast Heavy 1, Sword Whip 601
		["swing.heavy"] = { 9120729647, 9120729412, 9120729583, 9120629501, 9119751891 },
		-- Whoosh Heavy Punches 6, Static Whoosh Thick Heavy 2, Whoosh Giant Swish By 6
		["swing.shield"] = { 9120729337, 9119594493, 9120720141 },
		-- Bow Stretches Wood Creaking Ripping Tearing, five takes
		["bow.draw"] = { 9125407481, 9125406760, 9125405369, 9125406910, 9125407239 },
		-- Free CC0: oga_longbow (English Longbow Shoot), oga_recurve (Scythian Recurve Shoot), bsb_archery, oga_longbow_hi (longbow pitched up)
		["bow.release"] = { 131724061756019, 122817274852641, 119282135080860, 135659069747084 },
		-- Dowel Swish Bamboo Thick, four takes
		["swing.staff"] = { 9125496397, 9125496394, 9125495641, 9125495901 },
		-- Magic Zoom Up Sharp Tubular Whoosh, four takes
		["cast.focus"] = { 9125648149, 9125647922, 9125648137, 9125647528 },
		-- Free CC0 BigSoundBank: bsb_whoosh4, bsb_whoosh7, bsb_whoosh8
		["throw.kit"] = { 133903037390735, 78961672481430, 103600935625223 },
		-- Whoosh By Fast Airy Swooshing Whipping Thuds x4, Jump Swish 1
		["swing.body"] = { 9126229280, 9126229490, 9126229255, 9126229005, 9114890978 },

		-- Hits
		-- Sword Hit 1-4, Knife Slicing Flesh, Stab Twice 1
		["hit.slash"] = { 9119746598, 9119746592, 9119746759, 9119746751, 9125619609, 9119560786 },
		-- Body Hit Wet 18, 9, 16, 21, 10
		["hit.squish"] = { 9113519573, 9113519041, 9113520310, 9113520610, 9113520080 },
		-- Arrow In And Hit 19, 14, 4, 11
		["hit.pierce"] = { 9113161857, 9113160887, 9113160396, 9113162461 },
		-- Body Hits 7, 8, 6, 10
		["hit.blunt"] = { 9113502495, 9113502506, 9113506634, 9113502635 },
		-- Magic Burst 5, 2, 3, 4, Tonal Impact 2
		["hit.magic"] = { 9116385087, 9116384799, 9116385056, 9116385079, 9120113588 },
		-- Pyro Fire Ball Burst 1-4
		["hit.fire"] = { 9117985343, 9117985472, 9117985469, 9117985663 },
		-- Ice Hammer Hitting Large Chunks 11, 10, Ice Block Drop To Concrete Shatter 1, 9
		["hit.ice"] = { 9114865639, 9114865628, 9114855626, 9114856749 },
		-- Termite Sprays Acid Hissing Bursts 2, 3, 1, 3
		["hit.acid"] = { 9119991930, 9119991802, 9119991799, 9119992314 },
		-- Magic Glows Soft Clusters Of Chiming Hits 1, 4, 2, Tonal Impact 1
		["hit.holy"] = { 9116394545, 9116395089, 9116394876, 9120113574 },
		-- Sharp Punch 1, 2, 3, 5, Boxing Hits 19
		["hit.crit"] = { 9119060951, 9119061110, 9119061271, 9119061383, 9113566123 },
		-- Shield Clang 1, 2, Shield Impacts 2, 9, 11
		["hit.guard"] = { 9119072660, 9119072674, 9119072899, 9119073323, 9119073573 },
		-- Rock Impacts 5, 4, 3, 6, 12
		["hit.stone"] = { 9118630399, 9118630389, 9118628374, 9118630765, 9118631275 },

		-- Skill charges
		-- Magic Whooshes Growly x3 (2s), Synth Power Up Rise 1
		["charge.arcane"] = { 9125646252, 9125645963, 9125646242, 9119816241 },
		-- Fireball Pass By 1 4s, Fireball Burning Whoosh By 1 6s, 5s
		["charge.fire"] = { 9114428740, 9114428742, 9114428748 },
		-- Ice Freeze Large Piece Crackles 6s, 2s, 6s, Ice Crackle Large Block Cracks 1 4s
		["charge.ice"] = { 9125611312, 9125611419, 9125611291, 9114858583 },
		-- Magical Exit Sparkling Pass Bys, three takes 4s
		["charge.holy"] = { 9125635430, 9125635650, 9125635426 },
		-- Bubble Magic Many Gurgly Floating By x3 (3s), Bubbles Big Deep Bloop Swells 4s
		["charge.acid"] = { 9125408740, 9125408763, 9125409068, 9125337817 },
		-- Free CC0 BigSoundBank: bsb_shrub_rustle, bsb_tree_creak, bsb_tall_grass (swelled)
		["charge.nature"] = { 104249974787487, 71567464568217, 97192192032468 },
		-- Free CC0 BigSoundBank: bsb_thunder2_low, bsb_thunder3_low, bsb_drone_low (low rumble, swelled)
		["charge.dark"] = { 111586451299956, 116902638816382, 124939605129372 },
		-- Blade On Blade Metal Shing Scrape 12, 11, Shing Ringy 2, 4, 1
		["charge.war"] = { 9113450910, 9113450908, 9119076600, 9119076918, 9119076604 },
		-- Manacles Metal Clangs 3, 4, Chains And Metal Impacts 4
		["charge.guard"] = { 9116460113, 9116460140, 9113764330 },

		-- Skill releases
		-- Magic Burst 1, 2, 3 (3-4s)
		["release.arcane"] = { 9116384485, 9116384473, 9116384483 },
		-- Pyro Fire Ball Burst 5, 6, 7, 2
		["release.fire"] = { 9117985841, 9117985933, 9117985848, 9117985472 },
		-- Ice Block Drop To Concrete Shatter 1, Ice Break Small Pieces, Ice Cracks 2
		["release.ice"] = { 9114855870, 9125610574, 9114858761 },
		-- Magic Glows Soft Clusters Of Chiming Hits 5, 3, 6
		["release.holy"] = { 9116395085, 9116394756, 9116395179 },
		-- Water Burst Out Of Liquid Splashing x2 (5s), Splash Deep Thunking Impact 3
		["release.acid"] = { 9126173489, 9126173487, 9119478389 },
		-- Wood Crack Snapping Splintering 1 4s, Branch Snap 7, 1, 5
		["release.nature"] = { 9120827162, 9113582284, 9113581977, 9113582134 },
		-- Free CC0 BigSoundBank: bsb_dark_a, bsb_dark_b, bsb_dark_c (pitched-down whoosh over thunder)
		["release.dark"] = { 104872431756840, 93383428986445, 139261397723693 },
		-- Free CC0 BigSoundBank: bsb_whirl_a (slowed whoosh over wind), bsb_whirl_b, bsb_whirl_c
		["release.wind"] = { 120634903613828, 74456257705674, 104801702413455 },
		-- Arrow By And Hit 16, Arrow Pass Bys Zooming Past 8, Arrow Out Whooshing Pass By 1, Arrow By And Hit 11
		["release.volley"] = { 9113158729, 9113168252, 9113166206, 9113158358 },

		-- Skill impacts
		-- Mortar Explosion 3, 5, 4, Explosions 2, Dirt Explosion 3
		["impact.explosion"] = { 9116973611, 9116973607, 9116973593, 9114362625, 9114086455 },
		-- Shale Break Low End Crackling Rock 3, Rocks Movement 3, Rock Drop On Concrete 5, Big Rock Hits Dirt 3,
		-- Cinder Block Impact 16
		["impact.ground"] = { 9119049891, 9118691236, 9118587716, 9113436467, 9113806887 },
		-- Ice Block Drop To Concrete Shatter 1-4
		["impact.shatter"] = { 9114855870, 9114856215, 9114856300, 9114856304 },
		-- Water Splash Big Water Splash Dive In 1, 3, 4, 5
		["impact.splash"] = { 9120585252, 9120585530, 9120585539, 9120585562 },
		-- Artillery Distant 2 7s, Explosions 7, Earthquake Explosion 1 6s, Massive Footstep Impact 21
		["impact.meteor"] = { 9113169432, 9114362918, 9114224721, 9116478373 },

		-- Skill effects
		-- Fairy Dust 1 4s, Magical Exit Sparkling Pass Bys 3s, Magic Glows Soft Clusters 7
		heal = { 9114369623, 9125635297, 9116395424 },
		-- Power Up Sweeteners 3, 12, 17, 14
		buff = { 9117887138, 9117886252, 9117886786, 9117885276 },
		-- Free CC0 BigSoundBank: bsb_hiss_a, bsb_hiss_b, bsb_hiss_c (steam hiss pitched down)
		curse = { 91451058044706, 93726422173131, 102846304693240 },
		-- Magic Glow Short Pulsing Bursts x3, Magic Tone Sharp Synthesized Ringing Bursts
		shield = { 9116393512, 9116393765, 9116393589, 9125643572 },
		-- Shield Clang 1, Shield Impacts 2 2s, Shield Impacts 14 3s
		taunt = { 9119072660, 9119074309, 9119075384 },
		-- Free CC0 BigSoundBank: bsb_bronze_bell, bsb_small_bell (both with vibrato), bsb_chimes_dream
		stun = { 93161636486775, 129231945398016, 130429307877931 },
		-- Ice Cracks 2, Ice Crackle Large Block Cracks 1, Ice Freeze Large Piece Crackles 6s
		slow = { 9114858761, 9114858583, 9125611312 },

		-- Motion
		-- Ninja Robe Swish Cloth Flaps, five takes
		dodge = { 9125715516, 9125715306, 9125715696, 9125716123, 9125715441 },
		-- Body Fall 1, Donkey Body Fall 3, Body Fall Wood 1, Body Fall Thud 2, Body Fall Gooshy Mud 3
		fall = { 9113469292, 9114126678, 9113481039, 9113480915, 9113469906 },
		-- Massive Footstep Impact 11, 15, 21
		["land.heavy"] = { 9116477339, 9116479837, 9116478373 },

		-- Voices
		-- Goliath Vocal Deep Growling Voice 22, 21, 46, 15, Tiger Growls 2, Bull Bellows 8, 4
		["voice.beast"] = { 9114628818, 9114628620, 9114630281, 9114628113, 9120038597, 9113626097, 9113625924 },
		-- Elephant Group 12 6s, 18 3s, Bull Bellows 1 6s, Lion Roar Growl Low Rumble Reverberant 2
		["voice.big"] = { 9114296603, 9114296987, 9113628674, 9116301007 },
		-- Wolf Snarl 1, 2, Wolf Growl 3, Goblin Growl 1
		["voice.small"] = { 9120790555, 9120790847, 9120788137, 9114624345 },
		-- Individual Flies Buzz 11, 1, 8, Bee Various Buzzing Actions 5
		["voice.insect"] = { 9114870434, 9114869925, 9114870242, 9113414329 },
		-- Hawk Bird Screeching Calls x2, Prehistoric Bird 1, 4, Pterodactyl Dressed Screams 17
		["voice.bird"] = { 9125598512, 9125598509, 9117889959, 9117890291, 9113981782 },
		-- Rock Scrape Deep Grinding Impacts 3, 25, 27, 17
		["voice.stone"] = { 9118664620, 9118667548, 9118667571, 9118666839 },
		-- Free CC0 BigSoundBank: bsb_ice_groan_a/b/c (cracking ice pitched down, a with tree creak)
		["voice.ice"] = { 90051424368211, 76135175601445, 71283029326090 },
		-- Fire Whoosh 4 6s, Fire Burst 2 6s, Fireball Burning Whoosh By 2
		["voice.fire"] = { 9114439216, 9114431677, 9114428748 },
		-- Wood Creaks 23, Wood Strain Stress Metal Creaking 6s, Wood Door Creak Squeak 1 5s
		["voice.plant"] = { 9120834706, 9126282474, 9120838740 },
		-- Tentacle Slime 1-4, Goo 2 5s, Goo 1 3s
		["voice.slime"] = { 9119990452, 9119990528, 9119990151, 9119990321, 9114631765, 9114631769 },
		-- Giant Crab Monster Roars 1 6s, Thunder With Lion Roar Searing Blast 6 6s and 4s, Lion Roar Short Attack,
		-- Giant Crab Monster Roar Growl 2 5s
		["voice.boss"] = { 9113987603, 9120029810, 9126101506, 9125629454, 9113980512 },

		-- Flow
		-- Free CC0 BigSoundBank: bsb_bass_tom_a, bsb_bass_tom_b, bsb_medium_tom (toms pitched down into war drums)
		["fight.start"] = { 83940205086718, 106977246946180, 81475126423826 },
		-- Horn Blow 6 6s, 12 4s, 1 6s
		["fight.wave"] = { 9114820307, 9114821239, 9114819248 },
		-- Gong Hit Resonant Trail 1 7s, Gong Chinese Style Single Hits 7s, Resonant Trail 2, 3
		["fight.boss"] = { 9114630316, 9125585534, 9114630421, 9114630450 },
		-- Body Fall Thud 1, Body Fall Wood 2, Body Fall Wood 1
		["fight.squad_fall"] = { 9113480917, 9113481839, 9113481039 },
		-- Coins Drop Wood Table 6, 4, 1
		["fight.loot"] = { 9113849011, 9113848943, 9113848780 },

		-- Farm and village
		-- Crack Egg Crunchy 11, 9, 6, 4, 15
		["egg.crack"] = { 9113959343, 9113959332, 9113959071, 9113958797, 9113959737 },
		-- Crack Egg Crunchy 3 4s, 7 4s, 5 3s, Plastic Cracking 5 4s
		["egg.burst"] = { 9113958787, 9113959106, 9113958805, 9117459499 },
		-- Magic Glows Soft Clusters Of Chiming Hits 1, 2, 3, Fairy Dust 1
		["hatch.sparkle"] = { 9116394545, 9116394876, 9116394756, 9114369623 },
		-- Synth Chime Single Synth Tone x2, Magic Glows Soft Clusters 4, Synth Sparkle Tone Bell Ding
		breed = { 9119802022, 9119802009, 9116395089, 9126073001 },
		-- Pig Gross Effects 4 3s, 2, Eating Chips 1 5s, Oral Foley Mouth Clicks 19
		eat = { 9117343123, 9117342888, 9114224859, 9117165467 },
		-- Free CC0 BigSoundBank: bsb_cast_a/b/c (whoosh or whip crack with fishing reel line)
		["fish.cast"] = { 119795585516606, 97702127103389, 110417893108515 },
		-- Water Drips Water Plops Into Plastic Tray x4
		["fish.plop"] = { 9120544295, 9120544548, 9120544541, 9120544305 },
		-- Fishing Reel 6, 5, 4, 2
		["fish.reel"] = { 9114452629, 9114451733, 9114452858, 9114451552 },
		-- Splash Thunking Impact 1, 5, Water Movement Body Out Of Liquid 1, Splash Deep Thunking Impact 3
		["fish.catch"] = { 9119481909, 9119482201, 9120573000, 9119478389 },
		-- Free CC0 BigSoundBank: bsb_dig_a/b/c/d (Dig With a Shovel, four strokes)
		dig = { 99581558124794, 140095025065886, 122774030808864, 84634077823059 },
		-- Dirt Throw 2, Prop Dirt Drag 2, Prop Dirt Drag 1
		plant = { 9114116826, 9117932499, 9117932477 },
		-- Watering Can Slosh Constant 5, 3, 10, 2
		water = { 9120565938, 9120565787, 9120566187, 9120565620 },
		-- Free CC0 BigSoundBank: bsb_pull_a/b/c (root snap over grass rustle; no real pulled-vegetable recording found)
		harvest = { 133575353798237, 115079958158601, 101363046873441 },
		-- Wood Chopping Exterior Single Hits 4, Wood Impacts 13, Grill Hits Metal Spatula On Skillet, Pot Lid Hit 12
		chop = { 9120809783, 9120916820, 9125595336, 9116661148 },
		-- Free CC0 BigSoundBank: bsb_fry_a, bsb_fry_b (frying pan), bsb_pan_rissole
		sizzle = { 140725573511719, 78292222683888, 86125083386446 },
		-- Punching Bag Hits 22, 20, 14, 7, 3
		["train.hit"] = { 9117969420, 9117969314, 9117968656, 9117967965, 9117967642 },
		-- ONE short reward jingle for every building upgrade, never another take (the owner, 2026-11-26: a different
		-- sound each upgrade was chaos): Kenney Music Jingles, pizzicato 02, 1 s, CC0 (art/sounds/SOURCES.md)
		upgrade = { 70495962085235 },

		-- Screens
		-- Scrapbook Close 5, Scrapbook Placing On Table Turning Pages 7, Scrapbook Open And Turn Pages 2, Cardboard Carton 1
		["book.open"] = { 9118833698, 9118837363, 9118835414, 9113721446 },
		-- Scrapbook Open And Turn Pages 6, 10, 5, 12, 13
		page = { 9118835650, 9118836085, 9118835637, 9118836218, 9118836375 },
		-- Free CC0 Kenney RPG Audio: kenney_handleCoins, kenney_handleCoins2, kenney_handleSmallLeather
		buy = { 102036650451459, 108931649096630, 122406105026517 },
		-- Wooden Chest Open Close Cedar Box 5, 1, 3, 13, 2
		chest = { 9120873624, 9120873380, 9120872773, 9120873199, 9120872602 },
		-- Metal Ratchet Small Ratchet Clicks 13, 14
		["wheel.tick"] = { 9116785204, 9116785547 },
		-- Whoosh Slam Whoosh Bys Doppler, Whoosh Thick Quick 2, Swoosh Pack
		travel = { 9126234246, 9120742716, 9119738004 },
		-- Paper Movement Cu Handling Grabs Flips Waving, three takes
		["ui.open"] = { 9125722074, 9125722099, 9125723592 },
		-- Paper Movement Cu Handling Grabs Flips Waving x2, Paper Movement Pulling From Holder 12
		["ui.close"] = { 9125722929, 9125722939, 9117230665 },
		-- Aluminum Swishes With Holes Singles 8, 11, 9
		["ui.tab"] = { 9113100782, 9113101914, 9113101851 },
		-- Wood Knock Knocking On Wooden Door Hits 3, 6, 4, 7
		["ui.denied"] = { 9120918417, 9120918534, 9120918492, 9120918608 },
		-- Small Bubbles Water Surface Float Up Pop 5, 6, 3, 7
		toast = { 9112872239, 9112872244, 9112872058, 9112872235 },
	},
}
