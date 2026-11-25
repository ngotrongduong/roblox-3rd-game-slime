--!strict
-- Config.LibraryKit, in a file of its own: Studio refuses a script of 200000 characters or more, so Config's
-- biggest blocks live apart. Config.luau requires this file; the game reads it as Config.LibraryKit (its notes are there).

local Kit = {
	Textures = {
		F = "rbxassetid://88131378238308", -- wood (T_Trim_Furniture, art/models/props/quaternius)
		M = "rbxassetid://71855764790861", -- iron
		-- the produce (apples, carrots) is painted in the mesh's own vertex colours: the trim sheet over them read black
		P = "",
		C = "rbxassetid://71397049359621", -- cloth
	},
	Props = {
		Barrel = {
			{ mesh = 136375007718158, tex = "F", size = { 2.784, 3.592, 2.784 }, at = { 0, 1.796, 0 } },
			{ mesh = 127037148208044, tex = "M", size = { 2.792, 2.334, 2.792 }, at = { 0, 1.751, 0 } },
		},
		Barrel_Apples = {
			{ mesh = 132533726279302, tex = "F", size = { 2.784, 3.592, 2.784 }, at = { 0, 1.796, 0 } },
			{ mesh = 131374859428781, tex = "M", size = { 2.792, 2.334, 2.792 }, at = { 0, 1.751, 0 } },
			{ mesh = 78986540689423, tex = "P", size = { 1.733, 0.95, 1.773 }, at = { 0.002, 3.032, -0.014 } },
		},
		Bench = {
			{ mesh = 82983925864215, tex = "F", size = { 11.107, 2.133, 2.137 }, at = { 0, 1.066, 0 } },
			{ mesh = 140163533106589, tex = "M", size = { 7.356, 0.115, 1.409 }, at = { 0, 1.998, 0.025 } },
		},
		Bucket_Wooden_1 = {
			{ mesh = 132508416890620, tex = "F", size = { 1.502, 1.171, 1.462 }, at = { 0.005, 0.586, -0.036 } },
			{ mesh = 81812337491409, tex = "M", size = { 1.736, 0.135, 0.846 }, at = { 0, 1.041, 0.344 } },
		},
		Cauldron = {
			{ mesh = 137876148545744, tex = "M", size = { 3.956, 3.262, 3.776 }, at = { 0, 1.631, 0 } },
		},
		Crate_Wooden = {
			{ mesh = 131790322916575, tex = "F", size = { 3.369, 3.52, 3.425 }, at = { 0, 1.862, -0.008 } },
			{ mesh = 105661159718332, tex = "M", size = { 3.253, 3.724, 3.633 }, at = { -0.019, 1.862, 0 } },
		},
		FarmCrate_Apple = {
			{ mesh = 94764161420810, tex = "F", size = { 2.855, 0.975, 1.588 }, at = { 0, 0.488, 0 } },
			{ mesh = 75018336870446, tex = "M", size = { 2.32, 0.755, 1.657 }, at = { 0.005, 0.51, 0 } },
			{ mesh = 109037019181785, tex = "P", size = { 2.25, 0.784, 1.426 }, at = { -0.013, 0.411, -0.011 } },
		},
		FarmCrate_Carrot = {
			{ mesh = 131712433745343, tex = "P", size = { 2.662, 0.942, 2.206 }, at = { 0.05, 1.175, 0.031 } },
			{ mesh = 126065041271513, tex = "F", size = { 2.855, 0.975, 1.588 }, at = { 0, 0.488, -0.306 } },
			{ mesh = 123714214047372, tex = "M", size = { 2.32, 0.755, 1.657 }, at = { 0.005, 0.51, -0.306 } },
		},
		FarmCrate_Empty = {
			{ mesh = 100028304019085, tex = "F", size = { 2.855, 0.975, 1.588 }, at = { 0, 0.488, 0 } },
			{ mesh = 109150201003884, tex = "M", size = { 2.32, 0.755, 1.657 }, at = { 0.005, 0.51, 0 } },
		},
		Lantern_Wall = {
			{ mesh = 85249417263972, tex = "M", size = { 1.429, 5.348, 5.209 }, at = { 0, 2.674, 0 } },
		},
		Stall_Cart_Empty = {
			{ mesh = 133346702422863, tex = "M", size = { 7.31, 7.868, 4.239 }, at = { -2.386, 3.934, 0 } },
			{ mesh = 114639508008462, tex = "F", size = { 12.063, 10.297, 4.076 }, at = { 0.01, 5.156, 0 } },
			{ mesh = 73567020016753, tex = "C", size = { 7.267, 3.324, 3.756 }, at = { -2.386, 8.865, -0.035 } },
		},
		Stall_Empty = {
			{ mesh = 70775102318080, tex = "M", size = { 7.379, 2.449, 3.277 }, at = { 0, 2.219, 0.036 } },
			{ mesh = 127707752377149, tex = "F", size = { 7.311, 10.308, 3.491 }, at = { 0, 5.154, 0.02 } },
			{ mesh = 140105739714888, tex = "C", size = { 7.297, 6.588, 3.729 }, at = { 0, 7.215, 0 } },
		},
		Stool = {
			{ mesh = 97282599980451, tex = "F", size = { 1.898, 2.355, 1.898 }, at = { 0, 1.177, 0 } },
		},
		Table_Large = {
			{ mesh = 72020217389011, tex = "F", size = { 11.394, 3.246, 4.353 }, at = { 0, 1.623, 0.017 } },
			{ mesh = 72743792577672, tex = "M", size = { 8.707, 0.318, 4.376 }, at = { 0, 3.095, -0.005 } },
		},
		-- The dungeon meadow's scenery (Quaternius' Ultimate Nature Pack, recoloured in its vertex colours by
		-- tools/library/fbx_to_glb.py, packed into one file by combine_glb.py and imported by the owner, 2026-11-08).
		BirchTree_1 = {
			{ mesh = 139444343818531, tex = "P", size = { 1.702, 3.568, 2.428 }, at = { 0, 1.784, 0 } },
		},
		BushBerries_1 = {
			{ mesh = 98755479798740, tex = "P", size = { 1.392, 1.266, 1.716 }, at = { 0, 0.633, 0 } },
		},
		Bush_1 = {
			{ mesh = 115781284840420, tex = "P", size = { 1.328, 1.242, 1.69 }, at = { 0, 0.621, 0 } },
		},
		Bush_2 = {
			{ mesh = 106685108364171, tex = "P", size = { 1.346, 1.111, 1.328 }, at = { 0, 0.555, 0 } },
		},
		CommonTree_1 = {
			{ mesh = 103359265744370, tex = "P", size = { 1.886, 2.477, 2.741 }, at = { 0, 1.238, 0 } },
		},
		CommonTree_2 = {
			{ mesh = 119490308149469, tex = "P", size = { 1.659, 3.092, 2.508 }, at = { 0, 1.546, 0 } },
		},
		CommonTree_3 = {
			{ mesh = 126889590117941, tex = "P", size = { 1.277, 3.438, 1.521 }, at = { 0, 1.719, 0 } },
		},
		CommonTree_4 = {
			{ mesh = 136184488317389, tex = "P", size = { 1.567, 2.781, 1.801 }, at = { 0, 1.39, 0 } },
		},
		CommonTree_5 = {
			{ mesh = 137764274843200, tex = "P", size = { 1.28, 2.535, 2.246 }, at = { 0, 1.267, 0 } },
		},
		Flowers = {
			{ mesh = 134067909108589, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_Gold = {
			{ mesh = 127315168636363, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_Pink = {
			{ mesh = 90565517534449, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_White = {
			{ mesh = 83992252834730, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		PineTree_2 = {
			{ mesh = 70532459082860, tex = "P", size = { 1.784, 3.568, 1.955 }, at = { 0, 1.784, 0 } },
		},
		PineTree_4 = {
			{ mesh = 114815845598921, tex = "P", size = { 1.248, 3.345, 1.38 }, at = { 0, 1.672, 0 } },
		},
		Rock_1 = {
			{ mesh = 119572610685766, tex = "P", size = { 0.485, 0.878, 0.467 }, at = { 0, 0.439, 0 } },
		},
		Rock_2 = {
			{ mesh = 115963105141504, tex = "P", size = { 0.561, 0.646, 0.565 }, at = { 0, 0.323, 0 } },
		},
		Rock_3 = {
			{ mesh = 95882723669756, tex = "P", size = { 0.738, 0.676, 0.803 }, at = { 0, 0.338, 0 } },
		},
		Rock_4 = {
			{ mesh = 116688203820067, tex = "P", size = { 0.744, 0.784, 1.251 }, at = { 0, 0.392, 0 } },
		},
		Rock_5 = {
			{ mesh = 92356299110908, tex = "P", size = { 0.663, 0.653, 0.915 }, at = { 0, 0.326, 0 } },
		},
		Rock_Moss_1 = {
			{ mesh = 120420035752313, tex = "P", size = { 0.485, 0.95, 0.467 }, at = { 0, 0.475, 0 } },
		},
		Rock_Moss_3 = {
			{ mesh = 114892369901374, tex = "P", size = { 0.738, 0.557, 0.803 }, at = { 0, 0.278, 0 } },
		},
		TreeStump = {
			{ mesh = 77391363848171, tex = "P", size = { 1.36, 0.622, 1.031 }, at = { 0, 0.311, 0 } },
		},
		TreeStump_Moss = {
			{ mesh = 73489273110803, tex = "P", size = { 1.36, 0.622, 1.031 }, at = { 0, 0.311, 0 } },
		},
		WoodLog = {
			{ mesh = 120837366948236, tex = "P", size = { 0.633, 0.748, 2.67 }, at = { 0, 0.374, 0 } },
		},
		WoodLog_Moss = {
			{ mesh = 111123259457669, tex = "P", size = { 0.894, 0.688, 2.67 }, at = { 0, 0.344, 0 } },
		},
		-- The Mushroom Grove's scenery (tools/library/build_grove.ps1: the recoloured Quaternius pieces and the procedural
		-- mushrooms, roots and stones, one file MushroomProps.glb, imported by the owner, 2026-11-08).
		Arch_Round_Grove = {
			{ mesh = 88178210630935, tex = "P", size = { 3.092, 3.533, 0.491 }, at = { 0, 1.766, 0 } },
		},
		Bricks_Grove = {
			{ mesh = 107984017723307, tex = "P", size = { 1.824, 0.546, 1.610 }, at = { 0, 0.273, 0 } },
		},
		Bush_1_Grove = {
			{ mesh = 93520277136821, tex = "P", size = { 1.332, 1.228, 1.690 }, at = { 0, 0.614, 0 } },
		},
		Bush_2_Grove = {
			{ mesh = 130082336287283, tex = "P", size = { 1.346, 1.111, 1.328 }, at = { 0, 0.555, 0 } },
		},
		Column_Round_Grove = {
			{ mesh = 100390927091504, tex = "P", size = { 0.659, 3.990, 0.659 }, at = { 0, 1.995, 0 } },
		},
		Column_Round_Short_Grove = {
			{ mesh = 102096065413340, tex = "P", size = { 0.489, 1.830, 0.489 }, at = { 0, 0.915, 0 } },
		},
		CommonTree_2_Grove = {
			{ mesh = 124286681619024, tex = "P", size = { 1.659, 3.092, 2.508 }, at = { 0, 1.546, 0 } },
		},
		CommonTree_Dead_3_Grove = {
			{ mesh = 136066234974098, tex = "P", size = { 0.638, 3.002, 0.813 }, at = { 0, 1.501, 0 } },
		},
		CommonTree_Dead_4_Grove = {
			{ mesh = 71567418145919, tex = "P", size = { 0.819, 2.369, 1.084 }, at = { 0, 1.185, 0 } },
		},
		Flowers_GroveBlue = {
			{ mesh = 114126707411773, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_GrovePink = {
			{ mesh = 114446490885346, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_GrovePurple = {
			{ mesh = 136034666784827, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		GroveBlock_1 = {
			{ mesh = 136498865034717, tex = "P", size = { 1.704, 1.114, 1.456 }, at = { 0, 0.557, 0 } },
		},
		GroveBlock_2 = {
			{ mesh = 107270301683421, tex = "P", size = { 1.239, 0.813, 1.181 }, at = { 0, 0.407, 0 } },
		},
		GroveRoot_1 = {
			{ mesh = 130947608834036, tex = "P", size = { 5.393, 1.532, 1.876 }, at = { 0, 0.766, 0 } },
		},
		GroveRoot_2 = {
			{ mesh = 82174900626929, tex = "P", size = { 7.019, 2.172, 2.459 }, at = { 0, 1.086, 0 } },
		},
		GroveRoot_3 = {
			{ mesh = 129653513206045, tex = "P", size = { 4.356, 1.191, 1.554 }, at = { 0, 0.595, 0 } },
		},
		GroveRoot_4 = {
			{ mesh = 72693051242033, tex = "P", size = { 8.033, 2.317, 2.749 }, at = { 0, 1.158, 0 } },
		},
		GroveRoot_5 = {
			{ mesh = 124430086850497, tex = "P", size = { 3.672, 1.704, 1.581 }, at = { 0, 0.852, 0 } },
		},
		GroveSlab_1 = {
			{ mesh = 105908454229057, tex = "P", size = { 1.054, 3.240, 0.589 }, at = { 0, 1.620, 0 } },
		},
		GroveSlab_2 = {
			{ mesh = 100988617531247, tex = "P", size = { 1.311, 2.415, 0.774 }, at = { 0, 1.207, 0 } },
		},
		GroveSlab_3 = {
			{ mesh = 71093832379376, tex = "P", size = { 0.967, 2.000, 0.962 }, at = { 0, 1.000, 0 } },
		},
		MushBig_Blue = {
			{ mesh = 105249084598537, tex = "P", size = { 3.439, 4.350, 3.389 }, at = { 0, 2.175, 0 } },
		},
		MushBig_Purple = {
			{ mesh = 84378256361786, tex = "P", size = { 3.752, 4.800, 3.867 }, at = { 0, 2.400, 0 } },
		},
		MushBig_Teal = {
			{ mesh = 113976765253227, tex = "P", size = { 3.113, 4.050, 3.136 }, at = { 0, 2.025, 0 } },
		},
		MushGlow_Blue_1 = {
			{ mesh = 113399732892887, tex = "P", size = { 1.004, 1.370, 0.980 }, at = { 0, 0.685, 0 } },
		},
		MushGlow_Blue_2 = {
			{ mesh = 101534783014598, tex = "P", size = { 0.844, 0.940, 0.799 }, at = { 0, 0.470, 0 } },
		},
		MushGlow_Pink_1 = {
			{ mesh = 107114224793779, tex = "P", size = { 1.004, 1.370, 0.980 }, at = { 0, 0.685, 0 } },
		},
		MushGlow_Pink_2 = {
			{ mesh = 84776363110484, tex = "P", size = { 0.844, 0.940, 0.799 }, at = { 0, 0.470, 0 } },
		},
		MushGlow_Purple_1 = {
			{ mesh = 103669983144973, tex = "P", size = { 1.004, 1.370, 0.980 }, at = { 0, 0.685, 0 } },
		},
		MushGlow_Purple_2 = {
			{ mesh = 120063581041886, tex = "P", size = { 0.844, 0.940, 0.799 }, at = { 0, 0.470, 0 } },
		},
		Plant_1_Grove = {
			{ mesh = 128405745871615, tex = "P", size = { 1.188, 0.505, 0.940 }, at = { 0, 0.252, 0 } },
		},
		Plant_3_Grove = {
			{ mesh = 122612462968813, tex = "P", size = { 1.072, 0.941, 0.973 }, at = { 0, 0.470, 0 } },
		},
		Plant_4_Grove = {
			{ mesh = 124134557917628, tex = "P", size = { 1.903, 0.800, 2.112 }, at = { 0, 0.400, 0 } },
		},
		Rock_6_Grove = {
			{ mesh = 119017456110249, tex = "P", size = { 0.912, 0.708, 1.142 }, at = { 0, 0.354, 0 } },
		},
		Rock_7_Grove = {
			{ mesh = 126785006935665, tex = "P", size = { 0.876, 0.849, 1.098 }, at = { 0, 0.425, 0 } },
		},
		Rock_Moss_1_Grove = {
			{ mesh = 123370299800741, tex = "P", size = { 0.485, 0.950, 0.467 }, at = { 0, 0.475, 0 } },
		},
		Rock_Moss_2_Grove = {
			{ mesh = 95410338686555, tex = "P", size = { 0.613, 0.692, 0.650 }, at = { 0, 0.346, 0 } },
		},
		Rock_Moss_4_Grove = {
			{ mesh = 121138786250161, tex = "P", size = { 0.744, 0.784, 1.251 }, at = { 0, 0.392, 0 } },
		},
		Rock_Moss_5_Grove = {
			{ mesh = 109806645878392, tex = "P", size = { 0.663, 0.577, 0.915 }, at = { 0, 0.288, 0 } },
		},
		Rock_Moss_7_Grove = {
			{ mesh = 139912600194223, tex = "P", size = { 0.876, 0.774, 1.098 }, at = { 0, 0.387, 0 } },
		},
		Wall_Broken_Grove = {
			{ mesh = 82561138554681, tex = "P", size = { 1.988, 1.947, 0.286 }, at = { 0, 0.974, 0 } },
		},
		Wall_Double_Broken_Grove = {
			{ mesh = 103302874853166, tex = "P", size = { 1.989, 0.986, 0.566 }, at = { 0, 0.493, 0 } },
		},
		Wall_Half_Grove = {
			{ mesh = 130165192026734, tex = "P", size = { 0.996, 2.001, 0.286 }, at = { 0, 1.000, 0 } },
		},
		Willow_1_Grove = {
			{ mesh = 76034894423338, tex = "P", size = { 1.433, 2.830, 2.555 }, at = { 0, 1.415, 0 } },
		},
		Willow_3_Grove = {
			{ mesh = 135483415854515, tex = "P", size = { 1.306, 2.347, 1.986 }, at = { 0, 1.173, 0 } },
		},
		Willow_Dead_1_Grove = {
			{ mesh = 118235263036754, tex = "P", size = { 0.498, 2.692, 1.812 }, at = { 0, 1.346, 0 } },
		},
		Willow_Dead_3_Grove = {
			{ mesh = 117932356743380, tex = "P", size = { 0.311, 1.906, 1.578 }, at = { 0, 0.953, 0 } },
		},
		-- Ember Lava's (art/library/converted/LavaProps.glb, re-imported 2026-11-09 for round 4)
		LavaBoulder_1 = {
			{ mesh = 136262590650396, tex = "P", size = { 1.692, 1.175, 2.104 }, at = { 0, 0.588, 0 } },
		},
		LavaBoulder_2 = {
			{ mesh = 133160707813778, tex = "P", size = { 1.797, 1.150, 2.711 }, at = { 0, 0.575, 0 } },
		},
		LavaBoulder_3 = {
			{ mesh = 110064537160234, tex = "P", size = { 2.168, 1.515, 2.170 }, at = { 0, 0.757, 0 } },
		},
		LavaFissure_1 = {
			{ mesh = 105394039797071, tex = "P", size = { 24.179, 0.300, 16.161 }, at = { 0, 0.150, 0 } },
		},
		LavaFissure_2 = {
			{ mesh = 125002752972030, tex = "P", size = { 26.336, 0.300, 13.860 }, at = { 0, 0.150, 0 } },
		},
		LavaFissure_3 = {
			{ mesh = 76556525121560, tex = "P", size = { 21.973, 0.300, 9.718 }, at = { 0, 0.150, 0 } },
		},
		LavaFissure_4 = {
			{ mesh = 134812736660128, tex = "P", size = { 28.332, 0.300, 20.371 }, at = { 0, 0.150, 0 } },
		},
		LavaLedge_1 = {
			{ mesh = 96780386446623, tex = "P", size = { 12.838, 4.062, 10.340 }, at = { 0, 2.031, 0 } },
		},
		LavaLedge_2 = {
			{ mesh = 86199735009200, tex = "P", size = { 11.596, 2.992, 10.281 }, at = { 0, 1.496, 0 } },
		},
		LavaLedge_3 = {
			{ mesh = 88768925313860, tex = "P", size = { 12.890, 4.062, 11.813 }, at = { 0, 2.031, 0 } },
		},
		LavaMass_1 = {
			{ mesh = 126158809574000, tex = "P", size = { 18.216, 8.556, 17.550 }, at = { 0, 4.278, 0 } },
		},
		LavaMass_2 = {
			{ mesh = 130222315037742, tex = "P", size = { 23.436, 8.320, 23.218 }, at = { 0, 4.160, 0 } },
		},
		LavaMass_3 = {
			{ mesh = 103337344761113, tex = "P", size = { 20.244, 9.055, 20.720 }, at = { 0, 4.527, 0 } },
		},
		LavaMass_4 = {
			{ mesh = 106613319552706, tex = "P", size = { 25.374, 7.604, 23.051 }, at = { 0, 3.802, 0 } },
		},
		LavaPeak_1 = {
			{ mesh = 74436766905220, tex = "P", size = { 10.152, 10.000, 8.059 }, at = { 0, 5.000, 0 } },
		},
		LavaPeak_2 = {
			{ mesh = 122599360401308, tex = "P", size = { 8.824, 10.000, 7.597 }, at = { 0, 5.000, 0 } },
		},
		LavaPeak_3 = {
			{ mesh = 133363040217282, tex = "P", size = { 10.911, 10.000, 7.136 }, at = { 0, 5.000, 0 } },
		},
		LavaPlate_1 = {
			{ mesh = 96189998264266, tex = "P", size = { 11.186, 0.255, 7.283 }, at = { 0, 0.128, 0 } },
		},
		LavaPlate_2 = {
			{ mesh = 122436832985513, tex = "P", size = { 11.081, 0.255, 7.896 }, at = { 0, 0.128, 0 } },
		},
		LavaPlate_3 = {
			{ mesh = 78772015733558, tex = "P", size = { 11.934, 0.255, 8.526 }, at = { 0, 0.128, 0 } },
		},
		LavaPool_1 = {
			{ mesh = 140207913557398, tex = "P", size = { 12.228, 0.550, 7.915 }, at = { 0, 0.275, 0 } },
		},
		LavaPool_2 = {
			{ mesh = 116477501453488, tex = "P", size = { 9.730, 0.550, 8.216 }, at = { 0, 0.275, 0 } },
		},
		LavaPool_3 = {
			{ mesh = 131177167201142, tex = "P", size = { 10.849, 0.550, 10.614 }, at = { 0, 0.275, 0 } },
		},
		LavaPool_4 = {
			{ mesh = 104916821881907, tex = "P", size = { 9.630, 0.550, 6.481 }, at = { 0, 0.275, 0 } },
		},
		LavaStump_1 = {
			{ mesh = 115679444372201, tex = "P", size = { 7.241, 7.591, 8.145 }, at = { 0, 3.796, 0 } },
		},
		LavaStump_2 = {
			{ mesh = 79703866409281, tex = "P", size = { 8.047, 7.169, 7.848 }, at = { 0, 3.584, 0 } },
		},
		LavaStump_3 = {
			{ mesh = 72455173056730, tex = "P", size = { 8.179, 7.469, 5.544 }, at = { 0, 3.735, 0 } },
		},
		Rock_1_Lava = {
			{ mesh = 98962634157089, tex = "P", size = { 0.485, 0.878, 0.467 }, at = { 0, 0.439, 0 } },
		},
		Rock_2_Lava = {
			{ mesh = 134260206375231, tex = "P", size = { 0.561, 0.646, 0.565 }, at = { 0, 0.323, 0 } },
		},
		Rock_3_Lava = {
			{ mesh = 84716651710154, tex = "P", size = { 0.738, 0.676, 0.803 }, at = { 0, 0.338, 0 } },
		},
		Rock_4_Lava = {
			{ mesh = 93042374472366, tex = "P", size = { 0.744, 0.784, 1.251 }, at = { 0, 0.392, 0 } },
		},
		Rock_5_Lava = {
			{ mesh = 101777159754433, tex = "P", size = { 0.663, 0.653, 0.915 }, at = { 0, 0.327, 0 } },
		},
		-- Frozen Ice's (art/library/converted/IceProps.glb, re-imported 2026-11-09 with the round-4 meshes)
		Bush_Snow_1_Ice = {
			{ mesh = 109629374321597, tex = "P", size = { 1.384, 1.271, 1.776 }, at = { 0, 0.635, 0 } },
		},
		Bush_Snow_2_Ice = {
			{ mesh = 86315062307433, tex = "P", size = { 1.362, 1.158, 1.359 }, at = { 0, 0.579, 0 } },
		},
		CommonTree_Dead_Snow_3_Ice = {
			{ mesh = 82596345673035, tex = "P", size = { 0.638, 3.002, 0.813 }, at = { 0, 1.501, 0 } },
		},
		CommonTree_Dead_Snow_4_Ice = {
			{ mesh = 84757499741988, tex = "P", size = { 0.819, 2.370, 1.082 }, at = { 0, 1.185, 0 } },
		},
		IceBank_1 = {
			{ mesh = 126232137183409, tex = "P", size = { 7.808, 2.073, 3.836 }, at = { 0, 1.036, 0 } },
		},
		IceBank_2 = {
			{ mesh = 117918765199226, tex = "P", size = { 6.870, 1.945, 3.918 }, at = { 0, 0.973, 0 } },
		},
		IceBank_3 = {
			{ mesh = 76169625155685, tex = "P", size = { 8.528, 2.175, 3.460 }, at = { 0, 1.087, 0 } },
		},
		IceBank_4 = {
			{ mesh = 90667313993296, tex = "P", size = { 5.530, 1.415, 5.321 }, at = { 0, 0.708, 0 } },
		},
		IceBoulder_1 = {
			{ mesh = 88854164745033, tex = "P", size = { 1.966, 1.172, 1.901 }, at = { 0, 0.586, 0 } },
		},
		IceBoulder_2 = {
			{ mesh = 74384128659852, tex = "P", size = { 1.969, 1.068, 2.438 }, at = { 0, 0.534, 0 } },
		},
		IceBoulder_3 = {
			{ mesh = 88280603186113, tex = "P", size = { 2.013, 1.493, 1.967 }, at = { 0, 0.747, 0 } },
		},
		IceCliff_1 = {
			{ mesh = 136765315852170, tex = "P", size = { 23.285, 14.000, 23.165 }, at = { 0, 7.000, 0 } },
		},
		IceCliff_2 = {
			{ mesh = 86644216872883, tex = "P", size = { 20.214, 12.000, 18.188 }, at = { 0, 6.000, 0 } },
		},
		IceCliff_3 = {
			{ mesh = 101552065135755, tex = "P", size = { 25.765, 15.000, 24.138 }, at = { 0, 7.500, 0 } },
		},
		IceCliff_4 = {
			{ mesh = 121018561671771, tex = "P", size = { 18.702, 11.500, 17.510 }, at = { 0, 5.750, 0 } },
		},
		IceCrack_1 = {
			{ mesh = 80188698455799, tex = "P", size = { 10.816, 0.080, 2.675 }, at = { 0, 0.040, 0 } },
		},
		IceCrack_2 = {
			{ mesh = 125015794177127, tex = "P", size = { 10.300, 0.080, 10.097 }, at = { 0, 0.040, 0 } },
		},
		IceCrack_3 = {
			{ mesh = 118693035256664, tex = "P", size = { 7.113, 0.080, 3.679 }, at = { 0, 0.040, 0 } },
		},
		IceCrack_4 = {
			{ mesh = 75168936759383, tex = "P", size = { 8.833, 0.080, 5.498 }, at = { 0, 0.040, 0 } },
		},
		IceCrystalHero_1 = {
			{ mesh = 125946448278090, tex = "P", size = { 8.410, 13.000, 7.882 }, at = { 0, 6.500, 0 } },
		},
		IceCrystalHero_2 = {
			{ mesh = 116420020984836, tex = "P", size = { 10.542, 14.000, 9.284 }, at = { 0, 7.000, 0 } },
		},
		IceCrystalHero_3 = {
			{ mesh = 126132487068728, tex = "P", size = { 7.520, 12.000, 7.977 }, at = { 0, 6.000, 0 } },
		},
		IceCrystalHero_4 = {
			{ mesh = 83385289318042, tex = "P", size = { 9.172, 13.000, 9.254 }, at = { 0, 6.500, 0 } },
		},
		IceCrystalMid_1 = {
			{ mesh = 124279069887716, tex = "P", size = { 3.495, 5.600, 3.897 }, at = { 0, 2.800, 0 } },
		},
		IceCrystalMid_2 = {
			{ mesh = 71623198352085, tex = "P", size = { 4.290, 6.200, 4.206 }, at = { 0, 3.100, 0 } },
		},
		IceCrystalMid_3 = {
			{ mesh = 82677496730144, tex = "P", size = { 3.779, 5.000, 3.841 }, at = { 0, 2.500, 0 } },
		},
		IceCrystalSmall_1 = {
			{ mesh = 138906445335210, tex = "P", size = { 2.736, 2.600, 0.946 }, at = { 0, 1.300, 0 } },
		},
		IceCrystalSmall_2 = {
			{ mesh = 73730997728307, tex = "P", size = { 1.715, 2.200, 2.374 }, at = { 0, 1.100, 0 } },
		},
		IceCrystalSmall_3 = {
			{ mesh = 77409621367242, tex = "P", size = { 1.249, 2.800, 3.282 }, at = { 0, 1.400, 0 } },
		},
		IceCrystal_1 = {
			{ mesh = 102454138987518, tex = "P", size = { 5.001, 7.000, 5.169 }, at = { 0, 3.500, 0 } },
		},
		IceCrystal_2 = {
			{ mesh = 130730608318344, tex = "P", size = { 4.797, 8.500, 5.955 }, at = { 0, 4.250, 0 } },
		},
		IceCrystal_3 = {
			{ mesh = 85632430791895, tex = "P", size = { 3.698, 6.000, 4.221 }, at = { 0, 3.000, 0 } },
		},
		IceCrystal_4 = {
			{ mesh = 133922013551164, tex = "P", size = { 6.415, 9.000, 2.708 }, at = { 0, 4.500, 0 } },
		},
		IceFar_1 = {
			{ mesh = 133913939139370, tex = "P", size = { 200.000, 40.000, 70.000 }, at = { 0, 20.000, 0 } },
		},
		IceFar_2 = {
			{ mesh = 73970256829534, tex = "P", size = { 210.000, 38.000, 70.000 }, at = { 0, 19.000, 0 } },
		},
		IceFar_3 = {
			{ mesh = 90655589383930, tex = "P", size = { 190.000, 42.000, 66.000 }, at = { 0, 21.000, 0 } },
		},
		IceFence_1 = {
			{ mesh = 102744608904169, tex = "P", size = { 5.300, 1.888, 0.595 }, at = { 0, 0.944, 0 } },
		},
		IceFence_2 = {
			{ mesh = 81600390306724, tex = "P", size = { 7.700, 1.865, 0.625 }, at = { 0, 0.932, 0 } },
		},
		IceFence_3 = {
			{ mesh = 124359585247892, tex = "P", size = { 2.900, 1.639, 0.544 }, at = { 0, 0.820, 0 } },
		},
		IceFrostBush_1 = {
			{ mesh = 125630450988296, tex = "P", size = { 4.151, 3.169, 4.480 }, at = { 0, 1.585, 0 } },
		},
		IceFrostBush_2 = {
			{ mesh = 73281625371297, tex = "P", size = { 4.079, 3.231, 4.332 }, at = { 0, 1.615, 0 } },
		},
		IceFrostBush_3 = {
			{ mesh = 91423953440207, tex = "P", size = { 4.838, 3.426, 4.356 }, at = { 0, 1.713, 0 } },
		},
		IceGrove_1 = {
			{ mesh = 107641632480211, tex = "P", size = { 11.239, 13.680, 10.221 }, at = { 0, 6.840, 0 } },
		},
		IceGrove_2 = {
			{ mesh = 123912489338479, tex = "P", size = { 11.276, 13.680, 10.314 }, at = { 0, 6.840, 0 } },
		},
		IceGrove_3 = {
			{ mesh = 114047785465322, tex = "P", size = { 9.548, 13.680, 11.849 }, at = { 0, 6.840, 0 } },
		},
		IceGrove_4 = {
			{ mesh = 88043783625549, tex = "P", size = { 11.079, 13.680, 11.093 }, at = { 0, 6.840, 0 } },
		},
		IceMound_1 = {
			{ mesh = 105548164034361, tex = "P", size = { 12.448, 2.363, 10.555 }, at = { 0, 1.181, 0 } },
		},
		IceMound_2 = {
			{ mesh = 134531357117045, tex = "P", size = { 15.390, 2.524, 13.671 }, at = { 0, 1.262, 0 } },
		},
		IceMound_3 = {
			{ mesh = 115093632959818, tex = "P", size = { 10.837, 2.807, 10.751 }, at = { 0, 1.403, 0 } },
		},
		IceMound_4 = {
			{ mesh = 71420473578672, tex = "P", size = { 13.411, 2.822, 12.015 }, at = { 0, 1.411, 0 } },
		},
		IcePatch_1 = {
			{ mesh = 101416279151980, tex = "P", size = { 10.391, 0.070, 10.050 }, at = { 0, 0.035, 0 } },
		},
		IcePatch_2 = {
			{ mesh = 114447597202875, tex = "P", size = { 12.363, 0.070, 11.291 }, at = { 0, 0.035, 0 } },
		},
		IcePatch_3 = {
			{ mesh = 112796256787864, tex = "P", size = { 10.415, 0.070, 8.727 }, at = { 0, 0.035, 0 } },
		},
		IceRidge_1 = {
			{ mesh = 98333394082224, tex = "P", size = { 34.000, 20.000, 22.000 }, at = { 0, 10.000, 0 } },
		},
		IceRidge_2 = {
			{ mesh = 107335280544453, tex = "P", size = { 36.000, 22.000, 24.000 }, at = { 0, 11.000, 0 } },
		},
		IceRidge_3 = {
			{ mesh = 138555956000103, tex = "P", size = { 32.000, 18.000, 20.000 }, at = { 0, 9.000, 0 } },
		},
		IceRidge_4 = {
			{ mesh = 131746644540245, tex = "P", size = { 38.000, 21.000, 24.000 }, at = { 0, 10.500, 0 } },
		},
		IceRidge_5 = {
			{ mesh = 113068332518628, tex = "P", size = { 30.000, 17.000, 20.000 }, at = { 0, 8.500, 0 } },
		},
		IceRock_1 = {
			{ mesh = 79678896022977, tex = "P", size = { 17.430, 10.014, 17.806 }, at = { 0, 5.007, 0 } },
		},
		IceRock_2 = {
			{ mesh = 93787167744071, tex = "P", size = { 20.489, 7.676, 19.506 }, at = { 0, 3.838, 0 } },
		},
		IceRock_3 = {
			{ mesh = 86329577672340, tex = "P", size = { 19.554, 10.282, 21.045 }, at = { 0, 5.141, 0 } },
		},
		IceRock_4 = {
			{ mesh = 87033316848003, tex = "P", size = { 15.966, 9.448, 18.858 }, at = { 0, 4.724, 0 } },
		},
		IceShard_1 = {
			{ mesh = 118215808168269, tex = "P", size = { 5.380, 5.200, 4.631 }, at = { 0, 2.600, 0 } },
		},
		IceShard_2 = {
			{ mesh = 124019687786895, tex = "P", size = { 5.393, 5.200, 5.072 }, at = { 0, 2.600, 0 } },
		},
		IceShard_3 = {
			{ mesh = 107126844783500, tex = "P", size = { 4.208, 5.200, 5.031 }, at = { 0, 2.600, 0 } },
		},
		IceShrub_1 = {
			{ mesh = 77679941456915, tex = "P", size = { 6.531, 3.946, 6.370 }, at = { 0, 1.973, 0 } },
		},
		IceShrub_2 = {
			{ mesh = 115000926197297, tex = "P", size = { 6.417, 4.078, 6.204 }, at = { 0, 2.039, 0 } },
		},
		IceSprig_1 = {
			{ mesh = 83224760780086, tex = "P", size = { 3.126, 4.022, 3.455 }, at = { 0, 2.011, 0 } },
		},
		IceSprig_2 = {
			{ mesh = 94911508092213, tex = "P", size = { 3.696, 3.945, 3.495 }, at = { 0, 1.972, 0 } },
		},
		IceSprig_3 = {
			{ mesh = 102700511981081, tex = "P", size = { 2.961, 3.572, 2.818 }, at = { 0, 1.786, 0 } },
		},
		PineTree_Snow_1_Ice = {
			{ mesh = 125182804674344, tex = "P", size = { 1.951, 2.700, 1.802 }, at = { 0, 1.350, 0 } },
		},
		PineTree_Snow_2_Ice = {
			{ mesh = 110668183415234, tex = "P", size = { 1.784, 3.568, 1.951 }, at = { 0, 1.784, 0 } },
		},
		PineTree_Snow_4_Ice = {
			{ mesh = 82081149381174, tex = "P", size = { 1.242, 3.345, 1.379 }, at = { 0, 1.673, 0 } },
		},
		PineTree_Snow_5_Ice = {
			{ mesh = 109342342407495, tex = "P", size = { 1.460, 2.695, 1.326 }, at = { 0, 1.347, 0 } },
		},
		Rock_Snow_1_Ice = {
			{ mesh = 95597779943119, tex = "P", size = { 0.485, 0.984, 0.467 }, at = { 0, 0.492, 0 } },
		},
		Rock_Snow_3_Ice = {
			{ mesh = 138690893762289, tex = "P", size = { 0.738, 0.579, 0.803 }, at = { 0, 0.289, 0 } },
		},
		Rock_Snow_4_Ice = {
			{ mesh = 136361339169131, tex = "P", size = { 0.744, 0.798, 1.251 }, at = { 0, 0.399, 0 } },
		},
		Rock_Snow_5_Ice = {
			{ mesh = 95003282720416, tex = "P", size = { 0.663, 0.606, 0.915 }, at = { 0, 0.303, 0 } },
		},
		Rock_Snow_6_Ice = {
			{ mesh = 87595149976287, tex = "P", size = { 0.909, 0.737, 1.142 }, at = { 0, 0.368, 0 } },
		},
		TreeStump_Snow_Ice = {
			{ mesh = 106845180938282, tex = "P", size = { 1.360, 0.622, 1.031 }, at = { 0, 0.311, 0 } },
		},
		Willow_Dead_Snow_1_Ice = {
			{ mesh = 94801897905922, tex = "P", size = { 0.498, 2.692, 1.808 }, at = { 0, 1.346, 0 } },
		},
		Willow_Dead_Snow_3_Ice = {
			{ mesh = 133980749855049, tex = "P", size = { 0.301, 1.906, 1.578 }, at = { 0, 0.953, 0 } },
		},
		Willow_Dead_Snow_4_Ice = {
			{ mesh = 81598078693718, tex = "P", size = { 1.010, 2.719, 2.588 }, at = { 0, 1.359, 0 } },
		},
		WoodLog_Snow_Ice = {
			{ mesh = 118142207603457, tex = "P", size = { 0.627, 0.586, 2.494 }, at = { 0, 0.293, 0 } },
		},
		-- The Granary's hard shapes (tools/blender/granary_pieces.py, art/models/granary/blender; the list is
		-- docs/areas/village-v2/hard-pieces.md): one colour slot a prop, no picture, painted by server/Granary. A mesh of 0
		-- is not uploaded yet: the Granary then keeps its stand-in of parts. `at` is from where the Granary holds the piece
		-- (the middle of its own foot; the elbow by its corner, the gear by its middle).
		ConeRoof_Tiles = { { mesh = 130017263319172, tex = "", size = { 2, 1.3, 2 }, at = { 0, 0.65, 0 } } },
		ConeRoof_Finial = { { mesh = 98546825835580, tex = "", size = { 0.22, 0.24, 0.22 }, at = { 0, 0.12, 0 } } },
		GlassDome_Glass = { { mesh = 136352181387433, tex = "", size = { 2, 1, 2 }, at = { 0, 0.5, 0 } } },
		GlassDome_Frame = { { mesh = 110962289134561, tex = "", size = { 2.12, 1.045, 2.12 }, at = { 0, 0.522, 0 } } },
		GlassDome_Finial = { { mesh = 98529564553237, tex = "", size = { 0.2, 0.37, 0.2 }, at = { 0, 0.185, 0 } } },
		RoyalDome_Shell = { { mesh = 87256337293453, tex = "", size = { 2, 1.17, 2 }, at = { 0, 0.635, 0 } } },
		RoyalDome_Gold = { { mesh = 95917356110227, tex = "", size = { 2.14, 1.95, 2.14 }, at = { 0, 0.975, 0 } } },
		Column_Base = { { mesh = 116795160851499, tex = "", size = { 1.3, 0.45, 1.3 }, at = { 0, 0.225, 0 } } },
		Column_Capital = { { mesh = 127228979168042, tex = "", size = { 1.42, 0.7, 1.42 }, at = { 0, 0.35, 0 } } },
		Balustrade_Run = { { mesh = 134564110139883, tex = "", size = { 4, 1.1, 0.35 }, at = { 0, 0.55, 0 } } },
		Balustrade_Post = { { mesh = 97676975648105, tex = "", size = { 0.6, 1.3, 0.6 }, at = { 0, 0.65, 0 } } },
		Balustrade_Urn = { { mesh = 137628397632669, tex = "", size = { 0.4, 0.5, 0.4 }, at = { 0, 0.25, 0 } } },
		Pipe_Elbow = { { mesh = 92598710660955, tex = "", size = { 1.06, 1.06, 0.685 }, at = { 0.17, 0.17, 0 } } },
		Gear_Wheel = { { mesh = 79217322052881, tex = "", size = { 1.994, 1.994, 0.46 }, at = { 0, 0, 0 } } },
		-- the Kitchen's two, painted by server/Kitchen
		ChimneyCrown_Gold = { { mesh = 102649343939594, tex = "", size = { 2.14, 1.136, 2.14 }, at = { 0, 0.568, 0 } } },
		VentHood_Copper = { { mesh = 110062836024957, tex = "", size = { 2.08, 0.75, 2.08 }, at = { 0, 0.375, 0 } } },
		-- the Garden's two (the wheel is held at its hub, the hoop at the middle of its foot)
		WindWheel_Blades = { { mesh = 130921108933275, tex = "", size = { 1.96, 1.96, 0.192 }, at = { 0, 0, 0.004 } } },
		IrrigationArch_Copper = {
			{ mesh = 117821427646952, tex = "", size = { 2.17, 1.042, 0.19 }, at = { 0, 0.521, 0 } },
		},
		-- the Breeding House's two, painted by server/BreedingHouse (the egg is held at the middle of its foot, the
		-- heart at its middle)
		EggDome_Shell = { { mesh = 94059752117520, tex = "", size = { 2, 1.9, 2 }, at = { 0, 0.95, 0 } } },
		EggDome_Spots = {
			{ mesh = 116017624112093, tex = "", size = { 1.957, 1.267, 1.948 }, at = { -0.003, 1.035, -0.004 } },
		},
		EggDome_Ribs = { { mesh = 73371878916612, tex = "", size = { 2.1, 1.862, 2.1 }, at = { 0, 0.916, 0 } } },
		EggDome_Bands = { { mesh = 94619901701614, tex = "", size = { 2.12, 1.65, 2.12 }, at = { 0, 1.075, 0 } } },
		HeartEmblem_Rim = { { mesh = 82531523818942, tex = "", size = { 2.02, 1.845, 0.3 }, at = { 0, -0.003, 0 } } },
		HeartEmblem_Heart = { { mesh = 95188600262517, tex = "", size = { 1.8, 1.625, 0.44 }, at = { 0, -0.003, 0 } } },
		HeartEmblem_Egg = { { mesh = 87029284867655, tex = "", size = { 0.808, 1, 0.54 }, at = { 0, 0.06, 0 } } },
		-- the Training Hall's one, painted by server/TrainingHall (a shield one stud in radius, held at its middle, the
		-- crossed swords on its front)
		ShieldEmblem_Disc = { { mesh = 107244292759568, tex = "", size = { 1.72, 1.72, 0.4 }, at = { 0, 0, 0 } } },
		ShieldEmblem_Rim = { { mesh = 121852647378034, tex = "", size = { 2, 2, 0.36 }, at = { 0, 0, 0 } } },
		ShieldEmblem_Blades = {
			{ mesh = 107735602486578, tex = "", size = { 1.704, 1.283, 0.15 }, at = { 0, 0.21, -0.28 } },
		},
		ShieldEmblem_Hilts = {
			{ mesh = 94017421951329, tex = "", size = { 1.739, 0.732, 0.16 }, at = { 0, -0.504, -0.28 } },
		},
		-- the Dock's fish (Boathouse.luau)
		FishEmblem_Disc = { { mesh = 107244292759568, tex = "", size = { 1.72, 1.72, 0.4 }, at = { 0, 0, 0 } } },
		FishEmblem_Rim = { { mesh = 121852647378034, tex = "", size = { 2, 2, 0.36 }, at = { 0, 0, 0 } } },
		FishEmblem_Fish = {
			{ mesh = 104108967528532, tex = "", size = { 1.32, 0.84, 0.28 }, at = { -0.04, 0.02, -0.24 } },
		},
		FishEmblem_Eye = {
			{ mesh = 95038916372153, tex = "", size = { 0.114, 0.12, 0.115 }, at = { 0.42, 0.07, -0.358 } },
		},
		-- the garden's tool stores of eras 4 and 5: whole small buildings from Blender, one mesh a material
		ToolStoreTech_Plinth = { { mesh = 84599544983246, tex = "", size = { 10.6, 0.8, 8.6 }, at = { 0, 0.4, 0 } } },
		ToolStoreTech_Brick = { { mesh = 120834039442078, tex = "", size = { 9.2, 5, 7.2 }, at = { 0, 3.3, 0 } } },
		ToolStoreTech_Glass = {
			{ mesh = 97235304546928, tex = "", size = { 9, 6.04, 7.88 }, at = { 0, 5.37, -0.44 } },
		},
		ToolStoreTech_Frame = {
			{ mesh = 99641835007724, tex = "", size = { 11.41, 10.6, 9.447 }, at = { 0, 5.3, 0 } },
		},
		ToolStoreTech_Roof = {
			{ mesh = 124890735574936, tex = "", size = { 10.9, 3.409, 8.933 }, at = { 0, 8.204, 0 } },
		},
		ToolStoreTech_Gold = {
			{ mesh = 134978011511880, tex = "", size = { 10.985, 11.661, 9.492 }, at = { 0, 6.359, -0.254 } },
		},
		ToolStoreTech_Copper = {
			{ mesh = 137887959400106, tex = "", size = { 5.98, 8.5, 6.581 }, at = { -2.56, 6.35, -1.12 } },
		},
		ToolStoreTech_Door = {
			{ mesh = 107747949715685, tex = "", size = { 3.2, 5.2, 0.3 }, at = { 0, 2.6, -4.05 } },
		},
		ToolStoreRoyal_Marble = {
			{ mesh = 112907389740034, tex = "", size = { 10.6, 8.95, 9.35 }, at = { 0, 4.475, -0.375 } },
		},
		ToolStoreRoyal_Gold = {
			{ mesh = 102131852145448, tex = "", size = { 10.7, 12.5, 9.9 }, at = { 0, 6.25, -0.65 } },
		},
		ToolStoreRoyal_Roof = {
			{ mesh = 94441673358978, tex = "", size = { 10, 3.407, 8.725 }, at = { 0, 8.653, -0.438 } },
		},
		ToolStoreRoyal_Glass = {
			{ mesh = 136223009795590, tex = "", size = { 6.27, 5.1, 0.6 }, at = { -0.335, 2.55, -3.8 } },
		},
		YardHoist_Iron = {
			{ mesh = 112246422385103, tex = "", size = { 1.084, 9.7, 8.602 }, at = { 0, 5.65, -3.759 } },
		},
		YardHoist_Rope = {
			{ mesh = 92213334146875, tex = "", size = { 0.52, 2.11, 0.495 }, at = { 0, 7.435, -7.7 } },
		},
		YardHoist_Sack = {
			{ mesh = 135558810779499, tex = "", size = { 1.72, 1.9, 1.341 }, at = { 0, 5.85, -7.7 } },
		},
		YardHoist_Stone = {
			{ mesh = 108675970774496, tex = "", size = { 2, 0.8, 2 }, at = { 0, 0.4, 0 } },
		},
		YardHoist_Timber = {
			{ mesh = 125745038458313, tex = "", size = { 1, 9.44, 9.4 }, at = { 0, 5.52, -4 } },
		},
		StoreHutRoyal_Door = {
			{ mesh = 102164552835814, tex = "", size = { 3.3, 4.8, 0.14 }, at = { 0, 2.9, -1.99 } },
		},
		StoreHutRoyal_Gold = {
			{ mesh = 134048301496720, tex = "", size = { 7.92, 9.53, 4.92 }, at = { 0, 5.265, 0 } },
		},
		StoreHutRoyal_Marble = {
			{ mesh = 88940817476779, tex = "", size = { 8.2, 7.15, 5.2 }, at = { 0, 3.575, 0 } },
		},
		StoreHutRoyal_Roof = {
			{ mesh = 116378193834591, tex = "", size = { 8.1, 1.915, 5.136 }, at = { 0, 8.058, 0 } },
		},
		PicnicTable_Frame = {
			{ mesh = 77540368165045, tex = "", size = { 3.44, 2.456, 3.8 }, at = { 0, 1.17, 0 } },
		},
		PicnicTable_Planks = {
			{ mesh = 116113889373116, tex = "", size = { 4.8, 1.175, 3.52 }, at = { 0, 1.913, 0 } },
		},
		PicnicTable_Pole = {
			{ mesh = 83756614718093, tex = "", size = { 4.092, 6.23, 4.092 }, at = { 0, 3.115, 0 } },
		},
		PicnicTable_Shade = {
			{ mesh = 116073226352678, tex = "", size = { 4.527, 1.372, 4.527 }, at = { 0, 5.114, 0 } },
		},
		-- the Kitchen's interior (tools/blender/kitchen_interior.py, worn by KitchenStages): the cooks' hobs, the prep
		-- tables and the wall shelves of each era
		KitchenHob2_Body = {
			{ mesh = 139358221097817, tex = "", size = { 3.4, 2.7, 2.6 }, at = { 0, 1.35, 0 } },
		},
		KitchenHob2_Food = {
			{ mesh = 100841238118261, tex = "", size = { 0.85, 0.04, 0.85 }, at = { -0.8, 3.73, 0.05 } },
		},
		KitchenHob2_Glow = {
			{ mesh = 86451727010907, tex = "", size = { 2.52, 2.69, 1.83 }, at = { 0, 1.695, -0.405 } },
		},
		KitchenHob2_Iron = {
			{ mesh = 113244452574507, tex = "", size = { 2.92, 3.5, 2.08 }, at = { -0.04, 1.99, -0.37 } },
		},
		KitchenHob2_Pot = {
			{ mesh = 80663804085255, tex = "", size = { 1.08, 0.7, 1.08 }, at = { -0.8, 3.51, 0.05 } },
		},
		KitchenHob2_Top = {
			{ mesh = 130260211017440, tex = "", size = { 3.56, 0.3, 2.76 }, at = { 0, 2.85, 0 } },
		},
		KitchenHob3_Body = {
			{ mesh = 139358221097817, tex = "", size = { 3.4, 2.7, 2.6 }, at = { 0, 1.35, 0 } },
		},
		KitchenHob3_Food = {
			{ mesh = 100841238118261, tex = "", size = { 0.85, 0.04, 0.85 }, at = { -0.8, 3.73, 0.05 } },
		},
		KitchenHob3_Glow = {
			{ mesh = 80683635756746, tex = "", size = { 2.52, 2.72, 1.87 }, at = { 0, 1.68, -0.425 } },
		},
		KitchenHob3_Iron = {
			{ mesh = 79867107637872, tex = "", size = { 2.92, 3.34, 2.116 }, at = { -0.04, 2.07, -0.388 } },
		},
		KitchenHob3_Pot = {
			{ mesh = 80663804085255, tex = "", size = { 1.08, 0.7, 1.08 }, at = { -0.8, 3.51, 0.05 } },
		},
		KitchenHob3_Top = {
			{ mesh = 130260211017440, tex = "", size = { 3.56, 0.3, 2.76 }, at = { 0, 2.85, 0 } },
		},
		KitchenHob3_Trim = {
			{ mesh = 136998929821874, tex = "", size = { 3.2, 0.95, 0.352 }, at = { 0, 2.185, -1.476 } },
		},
		KitchenHob4_Body = {
			{ mesh = 112877497568858, tex = "", size = { 3.4, 2.7, 2.895 }, at = { 0, 1.35, -0.147 } },
		},
		KitchenHob4_Food = {
			{ mesh = 100966043685897, tex = "", size = { 0.646, 0.04, 0.646 }, at = { -0.8, 3.73, 0.55 } },
		},
		KitchenHob4_Glow = {
			{ mesh = 124063793367385, tex = "", size = { 2.4, 3.1, 2.45 }, at = { 0, 2.2, -0.155 } },
		},
		KitchenHob4_Iron = {
			{ mesh = 130788017317708, tex = "", size = { 2.68, 3.34, 2.37 }, at = { -0.04, 2.07, -0.185 } },
		},
		KitchenHob4_Pot = {
			{ mesh = 90856366115534, tex = "", size = { 0.821, 0.7, 0.821 }, at = { -0.8, 3.51, 0.55 } },
		},
		KitchenHob4_Top = {
			{ mesh = 134847805369892, tex = "", size = { 3.56, 1.2, 2.76 }, at = { 0, 3.3, 0 } },
		},
		KitchenHob4_Trim = {
			{ mesh = 103230019634976, tex = "", size = { 2.66, 0.26, 0.18 }, at = { 0, 2.52, -1.41 } },
		},
		KitchenHob5_Body = {
			{ mesh = 79004820511181, tex = "", size = { 3.4, 2.4, 2.6 }, at = { 0, 1.5, 0 } },
		},
		KitchenHob5_Food = {
			{ mesh = 100966043685897, tex = "", size = { 0.646, 0.04, 0.646 }, at = { -0.8, 3.73, 0.55 } },
		},
		KitchenHob5_Glow = {
			{ mesh = 90341178566868, tex = "", size = { 2.18, 0.05, 1.63 }, at = { 0, 3.015, 0.025 } },
		},
		KitchenHob5_Iron = {
			{ mesh = 138140579886853, tex = "", size = { 2.484, 0.67, 1.658 }, at = { -0.138, 3.405, 0.025 } },
		},
		KitchenHob5_Pot = {
			{ mesh = 128871610066312, tex = "", size = { 2.84, 1.5, 0.06 }, at = { 0, 1.4, -1.37 } },
		},
		KitchenHob5_Top = {
			{ mesh = 134847805369892, tex = "", size = { 3.56, 1.2, 2.76 }, at = { 0, 3.3, 0 } },
		},
		KitchenHob5_Trim = {
			{ mesh = 82892041988467, tex = "", size = { 3.5, 3.86, 3.022 }, at = { 0, 1.93, -0.161 } },
		},
		KitchenTable1_Board = {
			{ mesh = 122643559365307, tex = "", size = { 1.5, 0.185, 0.95 }, at = { 0.9, 3.092, -0.1 } },
		},
		KitchenTable1_Body = {
			{ mesh = 100030110638473, tex = "", size = { 4.1, 2.834, 2.2 }, at = { 0, 1.383, 0 } },
		},
		KitchenTable1_Food = {
			{ mesh = 136394889209301, tex = "", size = { 0.623, 0.18, 0.336 }, at = { 0.661, 3.22, -0.29 } },
		},
		KitchenTable1_Iron = {
			{ mesh = 79012787357160, tex = "", size = { 0.7, 0.04, 0.12 }, at = { 1.25, 3.14, 0.15 } },
		},
		KitchenTable1_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable1_Top = {
			{ mesh = 120861482516404, tex = "", size = { 5, 0.2, 2.36 }, at = { 0, 2.9, 0 } },
		},
		KitchenTable2_Board = {
			{ mesh = 122643559365307, tex = "", size = { 1.5, 0.185, 0.95 }, at = { 0.9, 3.092, -0.1 } },
		},
		KitchenTable2_Body = {
			{ mesh = 114155627225904, tex = "", size = { 4.7, 3.4, 2.1 }, at = { 0, 1.7, 0 } },
		},
		KitchenTable2_Food = {
			{ mesh = 136394889209301, tex = "", size = { 0.623, 0.18, 0.336 }, at = { 0.661, 3.22, -0.29 } },
		},
		KitchenTable2_Iron = {
			{ mesh = 131189460549740, tex = "", size = { 2.77, 0.68, 1.351 }, at = { 0.215, 2.82, -0.465 } },
		},
		KitchenTable2_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable2_Top = {
			{ mesh = 133876231959300, tex = "", size = { 5, 0.2, 2.4 }, at = { 0, 2.9, 0 } },
		},
		KitchenTable2_Trim = {
			{ mesh = 130515089938438, tex = "", size = { 3.8, 0.36, 0.06 }, at = { 0, 2.55, -1.02 } },
		},
		KitchenTable3_Board = {
			{ mesh = 72955873932403, tex = "", size = { 4, 2.56, 1.3 }, at = { 0, 1.905, 0 } },
		},
		KitchenTable3_Body = {
			{ mesh = 131760552521663, tex = "", size = { 4.75, 3.4, 2.15 }, at = { 0, 1.7, 0 } },
		},
		KitchenTable3_Food = {
			{ mesh = 72107297559412, tex = "", size = { 2.743, 2.13, 0.755 }, at = { -0.399, 2.245, -0.08 } },
		},
		KitchenTable3_Iron = {
			{ mesh = 88035978956625, tex = "", size = { 1.84, 2.11, 1.6 }, at = { 1.82, 2.105, 0 } },
		},
		KitchenTable3_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable3_Top = {
			{ mesh = 77300063264678, tex = "", size = { 5, 0.6, 2.4 }, at = { 0, 2.7, 0 } },
		},
		KitchenTable4_Board = {
			{ mesh = 122643559365307, tex = "", size = { 1.5, 0.185, 0.95 }, at = { 0.9, 3.092, -0.1 } },
		},
		KitchenTable4_Body = {
			{ mesh = 121633752104492, tex = "", size = { 4.8, 2.725, 2.2 }, at = { 0, 1.362, 0 } },
		},
		KitchenTable4_Food = {
			{ mesh = 136394889209301, tex = "", size = { 0.623, 0.18, 0.336 }, at = { 0.661, 3.22, -0.29 } },
		},
		KitchenTable4_Iron = {
			{ mesh = 87932439542311, tex = "", size = { 4.94, 3.16, 2.34 }, at = { 0, 1.58, 0 } },
		},
		KitchenTable4_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable4_Top = {
			{ mesh = 94689606597705, tex = "", size = { 5, 0.16, 2.4 }, at = { 0, 2.92, 0 } },
		},
		KitchenTable4_Trim = {
			{ mesh = 118103840803200, tex = "", size = { 5.04, 2.76, 2.44 }, at = { 0, 2.02, 0 } },
		},
		KitchenTable5_Board = {
			{ mesh = 122643559365307, tex = "", size = { 1.5, 0.185, 0.95 }, at = { 0.9, 3.092, -0.1 } },
		},
		KitchenTable5_Body = {
			{ mesh = 120906468420105, tex = "", size = { 4.8, 2.4, 2.36 }, at = { 0, 1.5, 0 } },
		},
		KitchenTable5_Food = {
			{ mesh = 136394889209301, tex = "", size = { 0.623, 0.18, 0.336 }, at = { 0.661, 3.22, -0.29 } },
		},
		KitchenTable5_Iron = {
			{ mesh = 79012787357160, tex = "", size = { 0.7, 0.04, 0.12 }, at = { 1.25, 3.14, 0.15 } },
		},
		KitchenTable5_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable5_Top = {
			{ mesh = 99472813110807, tex = "", size = { 5.1, 0.24, 2.5 }, at = { 0, 2.88, 0 } },
		},
		KitchenTable5_Trim = {
			{ mesh = 70395040910259, tex = "", size = { 5, 3.4, 2.4 }, at = { 0, 1.7, 0 } },
		},
		KitchenShelf1_Body = {
			{ mesh = 108316049249505, tex = "", size = { 3.2, 4.2, 0.855 }, at = { 0, 2.5, 0.123 } },
		},
		KitchenShelf1_Food = {
			{ mesh = 81420048536656, tex = "", size = { 0.84, 0.44, 0.381 }, at = { 1.4, 2.85, 0 } },
		},
		KitchenShelf1_Jars = {
			{ mesh = 99431715120458, tex = "", size = { 3.26, 2.3, 0.704 }, at = { 0.022, 3.43, 0 } },
		},
		KitchenShelf1_Top = {
			{ mesh = 82841968105862, tex = "", size = { 4, 1.86, 0.9 }, at = { 0, 3.05, 0 } },
		},
		KitchenShelf1_Trim = {
			{ mesh = 118049304103792, tex = "", size = { 0.9, 0.5, 0.7 }, at = { 1.4, 2.55, 0 } },
		},
		KitchenShelf2_Body = {
			{ mesh = 95088579273505, tex = "", size = { 4.2, 5.57, 1.15 }, at = { 0, 2.785, 0.025 } },
		},
		KitchenShelf2_Jars = {
			{ mesh = 99259852627945, tex = "", size = { 2.44, 0.4, 0.44 }, at = { 0, 2.96, -0.1 } },
		},
		KitchenShelf2_Plates = {
			{ mesh = 71237791435330, tex = "", size = { 3.8, 2, 0.05 }, at = { 0, 4.52, 0.255 } },
		},
		KitchenShelf2_Top = {
			{ mesh = 86418059693524, tex = "", size = { 4.2, 2.1, 1.25 }, at = { 0, 3.65, -0.05 } },
		},
		KitchenShelf2_Trim = {
			{ mesh = 101988781447641, tex = "", size = { 3.5, 2, 0.179 }, at = { 0, 1.3, -0.63 } },
		},
		KitchenShelf3_Body = {
			{ mesh = 123367670102585, tex = "", size = { 4, 5.6, 1.1 }, at = { 0, 2.8, 0 } },
		},
		KitchenShelf3_Food = {
			{ mesh = 98354252253545, tex = "", size = { 2.5, 0.33, 1.2 }, at = { -0.35, 2.135, 0 } },
		},
		KitchenShelf3_Jars = {
			{ mesh = 88114511525195, tex = "", size = { 3.26, 2.15, 0.66 }, at = { 0, 4.595, 0 } },
		},
		KitchenShelf3_Top = {
			{ mesh = 81988681486005, tex = "", size = { 4, 4.79, 1.1 }, at = { 0, 2.675, 0 } },
		},
		KitchenShelf3_Trim = {
			{ mesh = 70574163160510, tex = "", size = { 2.371, 0.6, 0.571 }, at = { -0.3, 0.72, 0 } },
		},
		KitchenShelf4_Body = {
			{ mesh = 117343780256131, tex = "", size = { 4, 5.6, 1.1 }, at = { 0, 2.8, 0 } },
		},
		KitchenShelf4_Glow = {
			{ mesh = 136205009761780, tex = "", size = { 3.35, 2.3, 0.5 }, at = { 0.025, 3.15, 0 } },
		},
		KitchenShelf4_Jars = {
			{ mesh = 102072322304560, tex = "", size = { 3.2, 4.78, 1.08 }, at = { 0, 2.85, 0 } },
		},
		KitchenShelf4_Trim = {
			{ mesh = 99633278706792, tex = "", size = { 3.8, 4.7, 0.795 }, at = { 0, 2.845, -0.127 } },
		},
		KitchenShelf5_Body = {
			{ mesh = 80588854135379, tex = "", size = { 4, 5.55, 1.18 }, at = { 0, 2.775, -0.04 } },
		},
		KitchenShelf5_Jars = {
			{ mesh = 88860152408723, tex = "", size = { 2.884, 1.65, 0.732 }, at = { 0, 3.585, 0.046 } },
		},
		KitchenShelf5_Plates = {
			{ mesh = 85953349026690, tex = "", size = { 3.5, 0.8, 0.05 }, at = { 0, 5.18, 0.225 } },
		},
		KitchenShelf5_Top = {
			{ mesh = 93703184366704, tex = "", size = { 4.2, 2.16, 1.25 }, at = { 0, 3.68, -0.05 } },
		},
		KitchenShelf5_Trim = {
			{ mesh = 74583660752869, tex = "", size = { 4.3, 5.68, 1.339 }, at = { 0, 2.84, -0.07 } },
		},
		-- the Granary's inside and yard, an era each (tools/blender/granary_interior.py, 2026-11-24)
		GranaryBin1_Grain = {
			{ mesh = 123859492338966, tex = "", size = { 3.35, 0.8, 2.663 }, at = { 0, 3.15, 0 } },
		},
		GranaryBin1_Sack = {
			{ mesh = 79361590629818, tex = "", size = { 1, 1.54, 1 }, at = { 2.35, 0.77, -0.6 } },
		},
		GranaryBin1_Trim = {
			{ mesh = 103610341909043, tex = "", size = { 3.4, 2.32, 2.92 }, at = { 0, 1.55, 0 } },
		},
		GranaryBin1_Wood = {
			{ mesh = 129353017969926, tex = "", size = { 3.62, 3.539, 2.82 }, at = { 0, 1.77, 0 } },
		},
		GranaryBin2_Grain = {
			{ mesh = 89848226411268, tex = "", size = { 3.3, 0.6, 2.591 }, at = { 0, 3.2, -0.046 } },
		},
		GranaryBin2_Iron = {
			{ mesh = 109018806813649, tex = "", size = { 0.3, 0.45, 0.08 }, at = { 0, 2.65, -1.46 } },
		},
		GranaryBin2_Trim = {
			{ mesh = 132120519654338, tex = "", size = { 3.72, 3.12, 2.92 }, at = { 0, 1.56, 0 } },
		},
		GranaryBin2_Wood = {
			{ mesh = 84937113307313, tex = "", size = { 3.6, 5.775, 3.903 }, at = { 0, 2.888, 0.472 } },
		},
		GranaryBin3_Grain = {
			{ mesh = 84316943051337, tex = "", size = { 3.3, 3.3, 3.8 }, at = { 0, 2.5, -0.65 } },
		},
		GranaryBin3_Iron = {
			{ mesh = 75587278495241, tex = "", size = { 3.64, 1.84, 2.972 }, at = { 0, 2.05, 0 } },
		},
		GranaryBin3_Sack = {
			{ mesh = 77586141717821, tex = "", size = { 0.84, 0.935, 0.84 }, at = { 0, 0.468, -2.25 } },
		},
		GranaryBin3_Stone = {
			{ mesh = 106254313610061, tex = "", size = { 3.8, 0.6, 3 }, at = { 0, 0.3, 0 } },
		},
		GranaryBin3_Wood = {
			{ mesh = 83106312344255, tex = "", size = { 3.62, 3.287, 3.475 }, at = { 0, 2.157, -0.328 } },
		},
		GranaryBin4_Iron = {
			{ mesh = 116957314241290, tex = "", size = { 2.623, 3.619, 2.796 }, at = { 0, 1.791, 0.087 } },
		},
		GranaryBin4_Sack = {
			{ mesh = 71682587925377, tex = "", size = { 0.6, 0.275, 0.6 }, at = { 0, 0.138, 0 } },
		},
		GranaryBin4_Trim = {
			{ mesh = 114537914263519, tex = "", size = { 2.82, 2.65, 2.82 }, at = { 0, 3.025, 0 } },
		},
		GranaryBin4_Wood = {
			{ mesh = 95720671084206, tex = "", size = { 2.7, 3.65, 2.7 }, at = { 0, 2.125, 0 } },
		},
		GranaryBin5_Grain = {
			{ mesh = 115720169602950, tex = "", size = { 1.1, 0.4, 1.046 }, at = { 0, 0.2, -1.95 } },
		},
		GranaryBin5_Stone = {
			{ mesh = 80827800416145, tex = "", size = { 3, 3.2, 3 }, at = { 0, 1.6, 0 } },
		},
		GranaryBin5_Trim = {
			{ mesh = 139482705725538, tex = "", size = { 3.08, 3.693, 3.449 }, at = { 0, 2.604, -0.185 } },
		},
		GranaryRack1_Goods = {
			{ mesh = 134312603708277, tex = "", size = { 3.4, 2, 1 }, at = { 0.2, 3.06, -0.05 } },
		},
		GranaryRack1_Jars = {
			{ mesh = 124864427427002, tex = "", size = { 2.316, 2.24, 0.616 }, at = { -0.55, 3.18, -0.05 } },
		},
		GranaryRack1_Sack = {
			{ mesh = 91544570661762, tex = "", size = { 3.12, 4.025, 0.84 }, at = { -0.14, 2.473, 0 } },
		},
		GranaryRack1_Top = {
			{ mesh = 130471030638789, tex = "", size = { 4.4, 3.32, 1.18 }, at = { 0, 2, 0 } },
		},
		GranaryRack1_Wood = {
			{ mesh = 98886045552729, tex = "", size = { 4.32, 4.6, 1.22 }, at = { 0, 2.3, 0 } },
		},
		GranaryRack2_Goods = {
			{ mesh = 108749132841420, tex = "", size = { 2.975, 3.2, 0.95 }, at = { 0.012, 1.96, -0.05 } },
		},
		GranaryRack2_Jars = {
			{ mesh = 122983319868412, tex = "", size = { 3.55, 2.95, 0.55 }, at = { 0, 3.035, 0 } },
		},
		GranaryRack2_Sack = {
			{ mesh = 95524988819800, tex = "", size = { 1.5, 0.576, 0.72 }, at = { -0.8, 3.048, 0 } },
		},
		GranaryRack2_Top = {
			{ mesh = 81079389614154, tex = "", size = { 4.2, 3.7, 1.2 }, at = { 0, 2.1, 0 } },
		},
		GranaryRack2_Trim = {
			{ mesh = 140246244945537, tex = "", size = { 4.2, 3.76, 1.095 }, at = { 0, 2.1, -0.092 } },
		},
		GranaryRack2_Wood = {
			{ mesh = 98841421793491, tex = "", size = { 4.6, 4.79, 1.4 }, at = { 0, 2.395, 0 } },
		},
		GranaryRack3_Goods = {
			{ mesh = 73213681213328, tex = "", size = { 3.777, 2.45, 1.04 }, at = { 0, 2.995, -0.05 } },
		},
		GranaryRack3_Jars = {
			{ mesh = 79930916983128, tex = "", size = { 3.861, 0.9, 0.528 }, at = { 0.003, 2.22, -0.05 } },
		},
		GranaryRack3_Sack = {
			{ mesh = 97756328176300, tex = "", size = { 3.727, 1.155, 0.9 }, at = { 0, 0.797, -0.05 } },
		},
		GranaryRack3_Top = {
			{ mesh = 92816909251352, tex = "", size = { 4.4, 4.71, 1.3 }, at = { 0, 2.435, 0 } },
		},
		GranaryRack3_Trim = {
			{ mesh = 125557836058535, tex = "", size = { 3.837, 0.728, 1.01 }, at = { 0, 3.745, -0.05 } },
		},
		GranaryRack3_Wood = {
			{ mesh = 99928198140306, tex = "", size = { 4.4, 4.8, 1.3 }, at = { 0, 2.4, 0 } },
		},
		GranaryRack4_Goods = {
			{ mesh = 126744693646834, tex = "", size = { 4, 4.4, 1.15 }, at = { 0, 2.2, 0 } },
		},
		GranaryRack4_Sack = {
			{ mesh = 75000859540778, tex = "", size = { 3.4, 0.544, 0.68 }, at = { 0, 0.512, 0 } },
		},
		GranaryRack4_Top = {
			{ mesh = 99913519291791, tex = "", size = { 4.1, 3.19, 1.1 }, at = { 0, 3.345, 0 } },
		},
		GranaryRack4_Trim = {
			{ mesh = 72272950272798, tex = "", size = { 4.38, 4.9, 1.28 }, at = { 0, 2.45, 0 } },
		},
		GranaryRack4_Wood = {
			{ mesh = 103161954704324, tex = "", size = { 4.3, 3.37, 1.24 }, at = { 0, 3.225, 0 } },
		},
		GranaryRack5_Glow = {
			{ mesh = 107470603503531, tex = "", size = { 3.52, 0.77, 0.52 }, at = { 0, 2.915, 0.27 } },
		},
		GranaryRack5_Top = {
			{ mesh = 85696747379810, tex = "", size = { 4.6, 2.12, 1.42 }, at = { 0, 3.45, -0.03 } },
		},
		GranaryRack5_Trim = {
			{ mesh = 76414306636377, tex = "", size = { 4.7, 5, 1.539 }, at = { 0, 2.5, -0.07 } },
		},
		GranaryRack5_Wood = {
			{ mesh = 116134136019574, tex = "", size = { 4.4, 4.9, 1.38 }, at = { 0, 2.45, -0.04 } },
		},
		GranaryScale1_Iron = {
			{ mesh = 86981997638314, tex = "", size = { 2.757, 2.638, 0.06 }, at = { 0, 2.881, 0 } },
		},
		GranaryScale1_Sack = {
			{ mesh = 123576041028105, tex = "", size = { 0.56, 0.55, 0.56 }, at = { -1.05, 1.705, 0 } },
		},
		GranaryScale1_Stone = {
			{ mesh = 122007481911892, tex = "", size = { 0.36, 0.3, 0.3 }, at = { 1.05, 1.57, 0 } },
		},
		GranaryScale1_Wood = {
			{ mesh = 130608985117022, tex = "", size = { 2.94, 4.385, 2.298 }, at = { 0, 2.15, -0.346 } },
		},
		GranaryScale2_Iron = {
			{ mesh = 105454291695799, tex = "", size = { 1.1, 1.1, 0.252 }, at = { 0, 2.9, 0.544 } },
		},
		GranaryScale2_Sack = {
			{ mesh = 120390203826922, tex = "", size = { 0.84, 0.99, 0.84 }, at = { 0.2, 0.945, -0.3 } },
		},
		GranaryScale2_Trim = {
			{ mesh = 107297423866455, tex = "", size = { 1.94, 3.19, 1.88 }, at = { 0, 1.985, -0.01 } },
		},
		GranaryScale2_Wood = {
			{ mesh = 102974320272109, tex = "", size = { 2, 2.96, 1.9 }, at = { 0, 1.52, -0.05 } },
		},
		GranaryScale3_Iron = {
			{ mesh = 140430029439116, tex = "", size = { 2.35, 2.6, 2.07 }, at = { 0.125, 1.3, -0.015 } },
		},
		GranaryScale3_Sack = {
			{ mesh = 76154907025305, tex = "", size = { 0.76, 0.88, 0.76 }, at = { -0.3, 0.87, -0.35 } },
		},
		GranaryScale3_Trim = {
			{ mesh = 84971948702595, tex = "", size = { 3.06, 2.56, 0.78 }, at = { -0.12, 1.28, 0.49 } },
		},
		GranaryScale3_Wood = {
			{ mesh = 135559197963792, tex = "", size = { 1.9, 0.78, 1.5 }, at = { 0, 0.74, -0.2 } },
		},
		GranaryScale4_Glow = {
			{ mesh = 111021456402428, tex = "", size = { 0.72, 0.34, 0.04 }, at = { 0.9, 3.25, 0.76 } },
		},
		GranaryScale4_Grain = {
			{ mesh = 81944988581234, tex = "", size = { 0.6, 0.18, 0.6 }, at = { -0.1, 1.19, -0.25 } },
		},
		GranaryScale4_Iron = {
			{ mesh = 72055648045669, tex = "", size = { 0.9, 3.525, 0.2 }, at = { 0.9, 1.763, 0.87 } },
		},
		GranaryScale4_Sack = {
			{ mesh = 137386611403965, tex = "", size = { 1, 1, 0.8 }, at = { -0.1, 0.66, -0.25 } },
		},
		GranaryScale4_Trim = {
			{ mesh = 111627005941562, tex = "", size = { 2.22, 1.04, 1.82 }, at = { 0, 0.52, -0.2 } },
		},
		GranaryScale4_Wood = {
			{ mesh = 115107896552450, tex = "", size = { 2.2, 0.16, 1.8 }, at = { 0, 0.08, -0.2 } },
		},
		GranaryScale5_Glow = {
			{ mesh = 96689549553161, tex = "", size = { 0.36, 0.48, 0.312 }, at = { -1.1, 2.61, 0 } },
		},
		GranaryScale5_Stone = {
			{ mesh = 115752489260644, tex = "", size = { 1.5, 1.85, 1.5 }, at = { 0, 0.925, 0 } },
		},
		GranaryScale5_Trim = {
			{ mesh = 101556148452282, tex = "", size = { 3, 2.24, 0.8 }, at = { 0, 2.97, 0 } },
		},
		HoistJib_Iron = {
			{ mesh = 109812189132310, tex = "", size = { 0.91, 2.7, 2.12 }, at = { 0.345, 2.22, -1 } },
		},
		HoistJib_Wood = {
			{ mesh = 104064671012381, tex = "", size = { 0.96, 4, 2.35 }, at = { 0.08, 2, -0.775 } },
		},
		HoistSack_Iron = {
			{ mesh = 105409754141280, tex = "", size = { 0.239, 0.56, 0.104 }, at = { 0.001, -0.26, 0 } },
		},
		HoistSack_Rope = {
			{ mesh = 76535862109628, tex = "", size = { 0.44, 0.18, 0.44 }, at = { 0, -0.53, 0 } },
		},
		HoistSack_Sack = {
			{ mesh = 133201755942403, tex = "", size = { 1.1, 1.485, 1.1 }, at = { 0, -1.257, 0 } },
		},
		StoreTote_Box = {
			{ mesh = 139593783816087, tex = "", size = { 1.5, 0.84, 1.1 }, at = { 0, 0.42, 0 } },
		},
		StoreTote_Goods = {
			{ mesh = 88884510378358, tex = "", size = { 1.345, 0.6, 0.845 }, at = { 0.025, 0.89, -0.025 } },
		},
		StoreTote_Trim = {
			{ mesh = 90161253205895, tex = "", size = { 1.58, 0.35, 1.18 }, at = { 0, 0.725, 0 } },
		},
		YardShelter1_Hay = {
			{ mesh = 132621504619700, tex = "", size = { 6.05, 1.89, 3.386 }, at = { 0.05, 0.945, -0.268 } },
		},
		YardShelter1_Roof = {
			{ mesh = 132211993505664, tex = "", size = { 7.7, 3.382, 6.219 }, at = { 0, 5.399, 0 } },
		},
		YardShelter1_Trim = {
			{ mesh = 116369355503273, tex = "", size = { 5.46, 1.92, 2.38 }, at = { 0.05, 0.945, 0.25 } },
		},
		YardShelter1_Wood = {
			{ mesh = 72424916451563, tex = "", size = { 6.82, 6.237, 4.22 }, at = { 0, 3.112, 0 } },
		},
		YardShelter2_Iron = {
			{ mesh = 101495910854610, tex = "", size = { 0.3, 0.4, 0.4 }, at = { 3.75, 1.1, -1 } },
		},
		YardShelter2_Roof = {
			{ mesh = 91710094130884, tex = "", size = { 7.6, 1.712, 5.459 }, at = { 0, 5.35, -0.1 } },
		},
		YardShelter2_Sack = {
			{ mesh = 112104903792786, tex = "", size = { 5.15, 3.195, 0.9 }, at = { -0.025, 1.597, 1.4 } },
		},
		YardShelter2_Trim = {
			{ mesh = 104794630886938, tex = "", size = { 7.74, 6.373, 5.496 }, at = { 0, 3.187, -0.1 } },
		},
		YardShelter2_Wood = {
			{ mesh = 116758855245528, tex = "", size = { 7.18, 5.596, 4.11 }, at = { 0.23, 2.798, 0.005 } },
		},
		YardShelter3_Brick = {
			{ mesh = 136368340469163, tex = "", size = { 7, 4.6, 4.4 }, at = { 0, 2.7, 0 } },
		},
		YardShelter3_Roof = {
			{ mesh = 124006734219184, tex = "", size = { 7.9, 2.089, 5.3 }, at = { 0, 6.065, 0 } },
		},
		YardShelter3_Sack = {
			{ mesh = 79913184987991, tex = "", size = { 2.08, 0.825, 0.68 }, at = { -1.3, 0.813, 1.35 } },
		},
		YardShelter3_Stone = {
			{ mesh = 87854824801611, tex = "", size = { 7.5, 7.21, 4.9 }, at = { 0, 3.605, 0 } },
		},
		YardShelter3_Wood = {
			{ mesh = 74677778230327, tex = "", size = { 3.15, 1.02, 0.9 }, at = { 0, 0.91, -1.85 } },
		},
		YardShelter4_Iron = {
			{ mesh = 134382711659117, tex = "", size = { 7.1, 5.4, 5.204 }, at = { 0, 2.7, -0.352 } },
		},
		YardShelter4_Roof = {
			{ mesh = 118484112385891, tex = "", size = { 7.356, 0.839, 5.618 }, at = { 0, 5.11, -0.1 } },
		},
		YardShelter4_Sack = {
			{ mesh = 96718618532474, tex = "", size = { 2.7, 1.1, 1 }, at = { -0.7, 0.55, 0.95 } },
		},
		YardShelter4_Stone = {
			{ mesh = 101323291277188, tex = "", size = { 6.1, 3.88, 0.1 }, at = { 0, 2.02, 1.9 } },
		},
		YardShelter4_Trim = {
			{ mesh = 130803999869830, tex = "", size = { 7.74, 5.6, 5.683 }, at = { 0, 2.8, -0.118 } },
		},
		-- the Garden's plants, pots, trellises, tools and shed, an era each (tools/blender/garden_interior.py, 2026-11-24)
		FruitTree1_Bark = {
			{ mesh = 74600753214547, tex = "", size = { 4.873, 8.321, 4.878 }, at = { 0.141, 4.161, 0.001 } },
		},
		FruitTree1_Fruit = {
			{ mesh = 114766819995691, tex = "", size = { 8.55, 11.506, 8.675 }, at = { 0.448, 6.069, 0.264 } },
		},
		FruitTree1_Leaf = {
			{ mesh = 124757660678815, tex = "", size = { 9.432, 5.932, 9.231 }, at = { 0.156, 9.682, 0.193 } },
		},
		FruitTree1_Leaf2 = {
			{ mesh = 110930583708170, tex = "", size = { 9.131, 3.235, 8.372 }, at = { 0.026, 8.567, -0.006 } },
		},
		FruitTree1_Straw = {
			{ mesh = 127895103397495, tex = "", size = { 1.487, 1.301, 1.414 }, at = { -1.716, 0.651, -2.002 } },
		},
		FruitTree1_Wood = {
			{ mesh = 137932578674369, tex = "", size = { 2.462, 8.322, 2.312 }, at = { 2.221, 4.146, -1.148 } },
		},
		FruitTree2_Bark = {
			{ mesh = 92447668236350, tex = "", size = { 4.384, 8.597, 4.388 }, at = { -0.001, 4.298, 0.001 } },
		},
		FruitTree2_Fruit = {
			{ mesh = 74333183192453, tex = "", size = { 8.144, 4.784, 8.077 }, at = { 0.011, 9.611, 0.116 } },
		},
		FruitTree2_Leaf = {
			{ mesh = 94035766971662, tex = "", size = { 8.44, 5.227, 8.349 }, at = { 0.007, 10.016, 0.1 } },
		},
		FruitTree2_Leaf2 = {
			{ mesh = 137694164721941, tex = "", size = { 7.8, 3.022, 8.2 }, at = { -0.014, 8.857, 0.138 } },
		},
		FruitTree2_Trim = {
			{ mesh = 137812911937748, tex = "", size = { 2.358, 2.86, 2.479 }, at = { 0.044, 1.43, 0.044 } },
		},
		FruitTree3_Bark = {
			{ mesh = 105201245057162, tex = "", size = { 4.818, 8.498, 4.828 }, at = { -0.001, 4.878, 0.002 } },
		},
		FruitTree3_Fruit = {
			{ mesh = 97740281263470, tex = "", size = { 8.63, 5.149, 9.61 }, at = { 0.131, 10.332, 0.127 } },
		},
		FruitTree3_Iron = {
			{ mesh = 135855178600050, tex = "", size = { 2.46, 3.432, 2.285 }, at = { 0, 2.345, 0 } },
		},
		FruitTree3_Leaf = {
			{ mesh = 93993567591749, tex = "", size = { 9.698, 5.951, 9.856 }, at = { 0.012, 10.873, 0.147 } },
		},
		FruitTree3_Leaf2 = {
			{ mesh = 128956123477039, tex = "", size = { 8.82, 3.705, 9.404 }, at = { -0.117, 9.54, 0.109 } },
		},
		FruitTree3_Soil = {
			{ mesh = 130925212920467, tex = "", size = { 6.292, 0.686, 6.292 }, at = { 0, 0.343, 0 } },
		},
		FruitTree3_Stone = {
			{ mesh = 133022057597642, tex = "", size = { 8.841, 0.801, 8.841 }, at = { 0, 0.4, 0 } },
		},
		FruitTree4_Bark = {
			{ mesh = 117510767376883, tex = "", size = { 4.168, 4.914, 4.184 }, at = { 0.005, 5.26, 0.004 } },
		},
		FruitTree4_Fruit = {
			{ mesh = 80616028754901, tex = "", size = { 8.155, 4.826, 8.036 }, at = { 0.324, 8.572, -0.018 } },
		},
		FruitTree4_Glass = {
			{ mesh = 102415625013336, tex = "", size = { 4.118, 3.375, 4.118 }, at = { 0, 2.889, 0 } },
		},
		FruitTree4_Glow = {
			{ mesh = 78197560071777, tex = "", size = { 0.155, 0.172, 0.163 }, at = { 1.438, 4.662, -0.858 } },
		},
		FruitTree4_Iron = {
			{ mesh = 106414088450943, tex = "", size = { 4.176, 4.29, 4.176 }, at = { 0, 2.145, 0 } },
		},
		FruitTree4_Leaf = {
			{ mesh = 108374194796070, tex = "", size = { 8.407, 5.335, 8.205 }, at = { 0.302, 8.878, -0.017 } },
		},
		FruitTree4_Leaf2 = {
			{ mesh = 97135544223719, tex = "", size = { 7.655, 2.858, 7.287 }, at = { -0.287, 7.945, -0.039 } },
		},
		FruitTree4_Soil = {
			{ mesh = 88342145209211, tex = "", size = { 3.775, 0.257, 3.775 }, at = { 0, 2.703, 0 } },
		},
		FruitTree4_Trim = {
			{ mesh = 135644637620002, tex = "", size = { 3.379, 1.041, 2.528 }, at = { 0.426, 2.511, 0 } },
		},
		FruitTree5_Bark = {
			{ mesh = 95270669571189, tex = "", size = { 3.818, 4.523, 3.828 }, at = { -0.001, 4.492, 0.002 } },
		},
		FruitTree5_Fruit = {
			{ mesh = 105047704816759, tex = "", size = { 6.743, 4.615, 6.471 }, at = { -0.007, 7.588, -0.178 } },
		},
		FruitTree5_Leaf = {
			{ mesh = 73149502102924, tex = "", size = { 7.095, 5.154, 6.976 }, at = { -0.039, 8.075, -0.032 } },
		},
		FruitTree5_Leaf2 = {
			{ mesh = 131122260279338, tex = "", size = { 6.911, 2.859, 6.34 }, at = { -0.021, 7.005, -0.059 } },
		},
		FruitTree5_Soil = {
			{ mesh = 114804757813782, tex = "", size = { 3.318, 0.114, 3.234 }, at = { 0, 2.288, 0 } },
		},
		FruitTree5_Stone = {
			{ mesh = 100115691598853, tex = "", size = { 4.004, 2.059, 3.904 }, at = { 0, 1.316, 0 } },
		},
		FruitTree5_Trim = {
			{ mesh = 111540612010273, tex = "", size = { 4.118, 2.431, 4.015 }, at = { 0, 1.215, 0 } },
		},
		PotGroup1_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup1_Leaf = {
			{ mesh = 110038489024169, tex = "", size = { 2.976, 0.824, 2.044 }, at = { -0.088, 1.599, -0.533 } },
		},
		PotGroup1_Leaf2 = {
			{ mesh = 121699745403445, tex = "", size = { 3.057, 0.983, 2.087 }, at = { -0.108, 1.443, -0.801 } },
		},
		PotGroup1_Pot = {
			{ mesh = 99625151805284, tex = "", size = { 3.982, 1.716, 2.596 }, at = { -0.08, 0.858, -0.314 } },
		},
		PotGroup1_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup1_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup2_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup2_Leaf = {
			{ mesh = 128542788722217, tex = "", size = { 3.031, 1.012, 1.857 }, at = { -0.13, 1.47, -0.311 } },
		},
		PotGroup2_Leaf2 = {
			{ mesh = 93823033026120, tex = "", size = { 3.009, 1.004, 1.691 }, at = { -0.116, 1.456, -0.53 } },
		},
		PotGroup2_Pot = {
			{ mesh = 138521761569805, tex = "", size = { 3.755, 1.441, 2.394 }, at = { -0.064, 0.721, -0.342 } },
		},
		PotGroup2_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup2_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup2_Trim = {
			{ mesh = 127034131021307, tex = "", size = { 3.982, 1.716, 2.596 }, at = { -0.08, 0.858, -0.314 } },
		},
		PotGroup3_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup3_Leaf = {
			{ mesh = 137530053638381, tex = "", size = { 3.035, 0.807, 2.168 }, at = { -0.1, 1.59, -0.471 } },
		},
		PotGroup3_Leaf2 = {
			{ mesh = 85277661673714, tex = "", size = { 3.013, 0.954, 2.035 }, at = { -0.135, 1.429, -0.828 } },
		},
		PotGroup3_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup3_Stone = {
			{ mesh = 120607921074882, tex = "", size = { 3.982, 1.716, 2.596 }, at = { -0.08, 0.858, -0.314 } },
		},
		PotGroup3_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup4_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup4_Glass = {
			{ mesh = 82886682401580, tex = "", size = { 3.982, 1.327, 2.596 }, at = { -0.08, 1.052, -0.314 } },
		},
		PotGroup4_Iron = {
			{ mesh = 119238316951434, tex = "", size = { 3.755, 1.441, 2.394 }, at = { -0.064, 0.721, -0.342 } },
		},
		PotGroup4_Leaf = {
			{ mesh = 130052088150932, tex = "", size = { 3.178, 1.031, 1.765 }, at = { -0.118, 1.479, -0.357 } },
		},
		PotGroup4_Leaf2 = {
			{ mesh = 87314647398369, tex = "", size = { 3.043, 1.035, 1.679 }, at = { -0.105, 1.472, -0.536 } },
		},
		PotGroup4_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup4_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup5_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup5_Leaf = {
			{ mesh = 99381536183884, tex = "", size = { 2.987, 0.82, 2.149 }, at = { -0.077, 1.597, -0.479 } },
		},
		PotGroup5_Leaf2 = {
			{ mesh = 118195154521172, tex = "", size = { 2.982, 0.908, 2.203 }, at = { -0.139, 1.406, -0.742 } },
		},
		PotGroup5_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup5_Stone = {
			{ mesh = 119238316951434, tex = "", size = { 3.755, 1.441, 2.394 }, at = { -0.064, 0.721, -0.342 } },
		},
		PotGroup5_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup5_Trim = {
			{ mesh = 129066005289478, tex = "", size = { 3.982, 1.716, 2.596 }, at = { -0.08, 0.858, -0.314 } },
		},
		BushPot1_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot1_Leaf = {
			{ mesh = 110621740639893, tex = "", size = { 3.159, 2.806, 3.075 }, at = { -0.027, 3.319, -0.009 } },
		},
		BushPot1_Leaf2 = {
			{ mesh = 104478842541595, tex = "", size = { 2.315, 2.315, 2.315 }, at = { 0, 3.146, 0 } },
		},
		BushPot1_Pot = {
			{ mesh = 140636419422623, tex = "", size = { 2.78, 2.002, 2.644 }, at = { 0, 1.001, 0 } },
		},
		BushPot1_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot2_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot2_Leaf = {
			{ mesh = 123795383227245, tex = "", size = { 3.206, 2.731, 3.091 }, at = { 0.032, 3.377, 0.093 } },
		},
		BushPot2_Leaf2 = {
			{ mesh = 104478842541595, tex = "", size = { 2.315, 2.315, 2.315 }, at = { 0, 3.146, 0 } },
		},
		BushPot2_Pot = {
			{ mesh = 132782997248886, tex = "", size = { 2.394, 1.682, 2.277 }, at = { 0, 0.841, 0 } },
		},
		BushPot2_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot2_Trim = {
			{ mesh = 131035234640386, tex = "", size = { 2.78, 2.002, 2.644 }, at = { 0, 1.001, 0 } },
		},
		BushPot3_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot3_Leaf = {
			{ mesh = 139100763137736, tex = "", size = { 3.154, 2.655, 2.974 }, at = { 0.048, 3.366, -0.012 } },
		},
		BushPot3_Leaf2 = {
			{ mesh = 104478842541595, tex = "", size = { 2.315, 2.315, 2.315 }, at = { 0, 3.146, 0 } },
		},
		BushPot3_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot3_Stone = {
			{ mesh = 125544159152421, tex = "", size = { 2.78, 2.002, 2.644 }, at = { 0, 1.001, 0 } },
		},
		BushPot4_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot4_Glass = {
			{ mesh = 117252105126686, tex = "", size = { 2.78, 1.201, 2.644 }, at = { 0, 1.401, 0 } },
		},
		BushPot4_Iron = {
			{ mesh = 72248590922681, tex = "", size = { 2.394, 1.682, 2.277 }, at = { 0, 0.841, 0 } },
		},
		BushPot4_Leaf = {
			{ mesh = 90768243864777, tex = "", size = { 3.103, 2.711, 2.96 }, at = { -0.08, 3.313, -0.015 } },
		},
		BushPot4_Leaf2 = {
			{ mesh = 104478842541595, tex = "", size = { 2.315, 2.315, 2.315 }, at = { 0, 3.146, 0 } },
		},
		BushPot4_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot5_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot5_Leaf = {
			{ mesh = 132361165995164, tex = "", size = { 3.257, 2.435, 3.172 }, at = { 0.143, 3.421, -0.083 } },
		},
		BushPot5_Leaf2 = {
			{ mesh = 95174136830458, tex = "", size = { 2.974, 2.402, 2.829 }, at = { 0, 3.432, 0 } },
		},
		BushPot5_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot5_Stone = {
			{ mesh = 72248590922681, tex = "", size = { 2.394, 1.682, 2.277 }, at = { 0, 0.841, 0 } },
		},
		BushPot5_Trim = {
			{ mesh = 98272799171890, tex = "", size = { 2.78, 2.002, 2.644 }, at = { 0, 1.001, 0 } },
		},
		VineTrellis1_Bark = {
			{ mesh = 137268187174737, tex = "", size = { 3.037, 6.023, 0.088 }, at = { 0.083, 4.141, -0.136 } },
		},
		VineTrellis1_Bloom = {
			{ mesh = 110565941367192, tex = "", size = { 2.661, 1.256, 0.174 }, at = { 0.055, 6.328, -0.186 } },
		},
		VineTrellis1_Leaf = {
			{ mesh = 125640865197059, tex = "", size = { 3.302, 5.721, 0.068 }, at = { 0.063, 4.48, -0.166 } },
		},
		VineTrellis1_Leaf2 = {
			{ mesh = 132294615216631, tex = "", size = { 3.614, 5.183, 0.068 }, at = { 0.076, 4.668, -0.166 } },
		},
		VineTrellis1_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis1_Wood = {
			{ mesh = 124418603860137, tex = "", size = { 3.432, 7.436, 1.144 }, at = { 0, 3.718, 0 } },
		},
		VineTrellis2_Bark = {
			{ mesh = 105924484885054, tex = "", size = { 3.037, 5.889, 0.074 }, at = { 0.083, 4.074, -0.129 } },
		},
		VineTrellis2_Bloom = {
			{ mesh = 87660141496072, tex = "", size = { 2.459, 3.259, 0.139 }, at = { 0.287, 4.685, -0.293 } },
		},
		VineTrellis2_Leaf = {
			{ mesh = 88536406309817, tex = "", size = { 3.304, 5.686, 0.068 }, at = { 0.127, 4.448, -0.166 } },
		},
		VineTrellis2_Leaf2 = {
			{ mesh = 138853031734633, tex = "", size = { 3.631, 5.13, 0.068 }, at = { 0.087, 4.702, -0.166 } },
		},
		VineTrellis2_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis2_Straw = {
			{ mesh = 124885675679697, tex = "", size = { 2.207, 3.004, 0.069 }, at = { 0.273, 4.685, -0.32 } },
		},
		VineTrellis2_Trim = {
			{ mesh = 80009124541061, tex = "", size = { 3.489, 0.286, 0.034 }, at = { 0, 0.858, -0.586 } },
		},
		VineTrellis2_Wood = {
			{ mesh = 76326228124589, tex = "", size = { 3.432, 7.436, 1.144 }, at = { 0, 3.718, 0 } },
		},
		VineTrellis3_Bark = {
			{ mesh = 105924484885054, tex = "", size = { 3.037, 5.889, 0.074 }, at = { 0.083, 4.074, -0.129 } },
		},
		VineTrellis3_Bloom = {
			{ mesh = 80670802832118, tex = "", size = { 2.904, 3.046, 0.109 }, at = { 0.291, 5.541, -0.2 } },
		},
		VineTrellis3_Iron = {
			{ mesh = 75634678774627, tex = "", size = { 2.946, 6.877, 0.644 }, at = { 0, 3.439, -0.281 } },
		},
		VineTrellis3_Leaf = {
			{ mesh = 103172584355357, tex = "", size = { 3.24, 5.662, 0.058 }, at = { 0.088, 4.463, -0.165 } },
		},
		VineTrellis3_Leaf2 = {
			{ mesh = 86497849258561, tex = "", size = { 3.557, 5.186, 0.093 }, at = { 0.093, 4.698, -0.182 } },
		},
		VineTrellis3_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis3_Stone = {
			{ mesh = 87576152560123, tex = "", size = { 3.432, 1.144, 1.144 }, at = { 0, 0.572, 0 } },
		},
		VineTrellis3_Wood = {
			{ mesh = 135898089338791, tex = "", size = { 3.289, 6.349, 0.2 }, at = { 0, 4.261, 0 } },
		},
		VineTrellis4_Bark = {
			{ mesh = 105924484885054, tex = "", size = { 3.037, 5.889, 0.074 }, at = { 0.083, 4.074, -0.129 } },
		},
		VineTrellis4_Bloom = {
			{ mesh = 97593067571233, tex = "", size = { 2.279, 4.351, 0.17 }, at = { 0.435, 5.143, -0.296 } },
		},
		VineTrellis4_Glass = {
			{ mesh = 86841149685909, tex = "", size = { 3.461, 0.229, 0.034 }, at = { 0, 0.572, -0.586 } },
		},
		VineTrellis4_Glow = {
			{ mesh = 96613263471142, tex = "", size = { 1.943, 4.005, 0.091 }, at = { 0.417, 5.142, -0.32 } },
		},
		VineTrellis4_Iron = {
			{ mesh = 81599869548288, tex = "", size = { 3.432, 7.436, 1.144 }, at = { 0, 3.718, 0 } },
		},
		VineTrellis4_Leaf = {
			{ mesh = 118740957380232, tex = "", size = { 3.222, 5.704, 0.068 }, at = { 0.066, 4.499, -0.166 } },
		},
		VineTrellis4_Leaf2 = {
			{ mesh = 123548428538302, tex = "", size = { 3.631, 5.251, 0.068 }, at = { 0.079, 4.714, -0.166 } },
		},
		VineTrellis4_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis5_Bark = {
			{ mesh = 73835695742402, tex = "", size = { 3.037, 5.889, 0.088 }, at = { 0.083, 4.074, -0.136 } },
		},
		VineTrellis5_Bloom = {
			{ mesh = 86005116102909, tex = "", size = { 2.661, 1.256, 0.174 }, at = { 0.055, 6.013, -0.186 } },
		},
		VineTrellis5_Leaf = {
			{ mesh = 86834091141451, tex = "", size = { 3.234, 5.718, 0.068 }, at = { 0.131, 4.491, -0.166 } },
		},
		VineTrellis5_Leaf2 = {
			{ mesh = 95935869225738, tex = "", size = { 3.67, 5.221, 0.068 }, at = { 0.099, 4.691, -0.166 } },
		},
		VineTrellis5_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis5_Stone = {
			{ mesh = 116133897057742, tex = "", size = { 3.432, 7.121, 1.144 }, at = { 0, 3.561, 0 } },
		},
		VineTrellis5_Trim = {
			{ mesh = 72249121494555, tex = "", size = { 3.546, 7.322, 0.772 }, at = { 0, 3.79, -0.229 } },
		},
		GrapeBunch_Bark = {
			{ mesh = 72878570450682, tex = "", size = { 0.188, 0.611, 0.063 }, at = { -0.063, 0.105, 0 } },
		},
		GrapeBunch_Fruit = {
			{ mesh = 102828846530615, tex = "", size = { 0.518, 1.144, 0.525 }, at = { 0.007, -0.744, 0 } },
		},
		GrapeBunch_Leaf = {
			{ mesh = 79022478988920, tex = "", size = { 0.941, 0.262, 0.057 }, at = { 0, 0.069, 0 } },
		},
		GrapeBunch_Leaf2 = {
			{ mesh = 79824617847042, tex = "", size = { 1.002, 0.398, 0.057 }, at = { 0, 0.091, 0 } },
		},
		PottingBench1_Iron = {
			{ mesh = 105508052158071, tex = "", size = { 0.229, 0.054, 0.772 }, at = { 2.717, 2.656, -0.443 } },
		},
		PottingBench1_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench1_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench1_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench1_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench1_Wood = {
			{ mesh = 112626533053888, tex = "", size = { 6.864, 5.434, 1.995 }, at = { 0, 2.717, 0.011 } },
		},
		PottingBench2_Iron = {
			{ mesh = 105508052158071, tex = "", size = { 0.229, 0.054, 0.772 }, at = { 2.717, 2.656, -0.443 } },
		},
		PottingBench2_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench2_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench2_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench2_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench2_Trim = {
			{ mesh = 132802650614554, tex = "", size = { 6.578, 1.373, 0.071 }, at = { 0, 4.29, 0.143 } },
		},
		PottingBench2_Wood = {
			{ mesh = 112626533053888, tex = "", size = { 6.864, 5.434, 1.995 }, at = { 0, 2.717, 0.011 } },
		},
		PottingBench3_Iron = {
			{ mesh = 131348918379604, tex = "", size = { 5.448, 2.47, 1.687 }, at = { 0.107, 3.566, 0.014 } },
		},
		PottingBench3_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench3_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench3_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench3_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench3_Wood = {
			{ mesh = 112626533053888, tex = "", size = { 6.864, 5.434, 1.995 }, at = { 0, 2.717, 0.011 } },
		},
		PottingBench4_Glow = {
			{ mesh = 123154883706109, tex = "", size = { 6.006, 0.057, 0.114 }, at = { 0, 4.748, 0.458 } },
		},
		PottingBench4_Iron = {
			{ mesh = 114813716649353, tex = "", size = { 6.864, 5.434, 2.016 }, at = { 0, 2.717, 0.007 } },
		},
		PottingBench4_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench4_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench4_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench4_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench4_Wood = {
			{ mesh = 109742251990924, tex = "", size = { 0.086, 0.086, 0.4 }, at = { 2.717, 2.66, 0.143 } },
		},
		PottingBench5_Iron = {
			{ mesh = 105508052158071, tex = "", size = { 0.229, 0.054, 0.772 }, at = { 2.717, 2.656, -0.443 } },
		},
		PottingBench5_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench5_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench5_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench5_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench5_Stone = {
			{ mesh = 131572442696958, tex = "", size = { 6.864, 4.633, 2.016 }, at = { 0, 3.117, 0.007 } },
		},
		PottingBench5_Trim = {
			{ mesh = 114748543052477, tex = "", size = { 6.635, 5.434, 1.897 }, at = { 0, 2.717, 0.024 } },
		},
		PottingBench5_Wood = {
			{ mesh = 109742251990924, tex = "", size = { 0.086, 0.086, 0.4 }, at = { 2.717, 2.66, 0.143 } },
		},
		GardenTools1_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools1_Iron = {
			{ mesh = 88442661007687, tex = "", size = { 3.462, 2.073, 0.762 }, at = { -0.015, 1.037, -0.286 } },
		},
		GardenTools1_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools1_Wood = {
			{ mesh = 137435289295408, tex = "", size = { 4.29, 5.608, 1.661 }, at = { 0, 2.788, -0.012 } },
		},
		GardenTools2_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools2_Iron = {
			{ mesh = 88442661007687, tex = "", size = { 3.462, 2.073, 0.762 }, at = { -0.015, 1.037, -0.286 } },
		},
		GardenTools2_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools2_Trim = {
			{ mesh = 116604399002020, tex = "", size = { 4.29, 0.586, 0.243 }, at = { 0, 5.341, -0.021 } },
		},
		GardenTools2_Wood = {
			{ mesh = 125399169933141, tex = "", size = { 4.233, 5.72, 1.602 }, at = { 0, 2.86, 0 } },
		},
		GardenTools3_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools3_Iron = {
			{ mesh = 138128426784907, tex = "", size = { 3.462, 5.234, 0.762 }, at = { -0.015, 2.617, -0.286 } },
		},
		GardenTools3_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools3_Wood = {
			{ mesh = 108968288505084, tex = "", size = { 4.29, 5.72, 1.602 }, at = { 0, 2.86, 0 } },
		},
		GardenTools4_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools4_Iron = {
			{ mesh = 113510990647922, tex = "", size = { 4.29, 5.72, 1.602 }, at = { 0, 2.86, 0 } },
		},
		GardenTools4_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools4_Trim = {
			{ mesh = 119546182549831, tex = "", size = { 3.462, 5.505, 0.762 }, at = { -0.015, 2.753, -0.286 } },
		},
		GardenTools5_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools5_Stone = {
			{ mesh = 109019118658949, tex = "", size = { 4.633, 5.434, 0.629 }, at = { 0, 2.717, 0 } },
		},
		GardenTools5_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools5_Trim = {
			{ mesh = 114496517431285, tex = "", size = { 4.301, 5.834, 0.796 }, at = { 0, 2.917, -0.269 } },
		},
		GardenShed1_Bark = {
			{ mesh = 79528603578405, tex = "", size = { 10.622, 6.035, 8.151 }, at = { 0, 3.632, -0.071 } },
		},
		GardenShed1_Iron = {
			{ mesh = 83879014440503, tex = "", size = { 3.351, 4.991, 0.865 }, at = { 3.043, 2.438, -4.998 } },
		},
		GardenShed1_Stone = {
			{ mesh = 83808482753194, tex = "", size = { 12.115, 0.4, 10.399 }, at = { -0, 0.2, -0 } },
		},
		GardenShed1_Straw = {
			{ mesh = 107266893268470, tex = "", size = { 12.82, 5.903, 10.296 }, at = { 0, 8.903, 0 } },
		},
		GardenShed1_Wood = {
			{ mesh = 99442380020611, tex = "", size = { 11.435, 11.368, 12.204 }, at = { -0.169, 5.756, -1.526 } },
		},
		VineCanopy_Leaf = {
			{ mesh = 115880895977415, tex = "", size = { 6.053, 0.725, 7.361 }, at = { 0.056, 0.693, -0.066 } },
		},
		VineCanopy_Leaf2 = {
			{ mesh = 73323277174396, tex = "", size = { 5.723, 0.773, 6.464 }, at = { 0.005, 0.694, 0.006 } },
		},
		VineCanopy_Wood = {
			{ mesh = 79475742037406, tex = "", size = { 5.213, 0.354, 6.883 }, at = { 0.023, 0.292, 0.001 } },
		},
		HerbRack_Bloom = {
			{ mesh = 102826972058854, tex = "", size = { 2.356, 0.936, 0.304 }, at = { 0.346, -0.55, -0.001 } },
		},
		HerbRack_Leaf = {
			{ mesh = 97504661381993, tex = "", size = { 2.98, 0.936, 0.311 }, at = { -0.035, -0.55, -0 } },
		},
		HerbRack_Straw = {
			{ mesh = 93945704171012, tex = "", size = { 3.043, 1.011, 0.299 }, at = { 0, -0.506, 0.01 } },
		},
		HerbRack_Wood = {
			{ mesh = 90685782224055, tex = "", size = { 3.638, 0.172, 0.129 }, at = { 0, 0, 0 } },
		},
		-- the Garden's water chutes, eras 3-5 (garden_interior.py; origin = tower wall foot, -Z runs out to the basin)
		WaterChute3_Iron = {
			{ mesh = 111835693796784, tex = "", size = { 3.861, 8.219, 7.532 }, at = { 0, 8.303, -3.766 } },
		},
		WaterChute3_Stone = {
			{ mesh = 108285831007303, tex = "", size = { 3.718, 9.152, 7.646 }, at = { 0, 4.591, -3.823 } },
		},
		WaterChute3_Water = {
			{ mesh = 81193897765115, tex = "", size = { 2.288, 9.364, 7.403 }, at = { 0, 7.227, -5.328 } },
		},
		WaterChute4_Brass = {
			{ mesh = 124450198842612, tex = "", size = { 3.947, 7.532, 7.639 }, at = { 0, 8.995, -4.02 } },
		},
		WaterChute4_Copper = {
			{ mesh = 129578065750504, tex = "", size = { 1.716, 1.716, 1.83 }, at = { 0, 11.697, -0.915 } },
		},
		WaterChute4_Iron = {
			{ mesh = 100546880588653, tex = "", size = { 3.947, 8.457, 6.807 }, at = { 0, 4.204, -3.36 } },
		},
		WaterChute4_Steel = {
			{ mesh = 96306717199231, tex = "", size = { 3.718, 5.215, 6.376 }, at = { 0, 6.626, -4.52 } },
		},
		WaterChute4_Water = {
			{ mesh = 81193897765115, tex = "", size = { 2.288, 9.364, 7.403 }, at = { 0, 7.227, -5.328 } },
		},
		WaterChute5_Gold = {
			{ mesh = 84144088084390, tex = "", size = { 3.947, 10.127, 7.757 }, at = { 0, 8.495, -3.878 } },
		},
		WaterChute5_Marble = {
			{ mesh = 103879249092745, tex = "", size = { 3.718, 13.413, 7.642 }, at = { 0, 6.707, -3.821 } },
		},
		WaterChute5_Water = {
			{ mesh = 81193897765115, tex = "", size = { 2.288, 9.364, 7.403 }, at = { 0, 7.227, -5.328 } },
		},
		-- The Breeding House's own things per era (tools/blender/breeding_interior.py): BreedNest, FeedStation, EggCare, SlimeBed, WarmLamp, WaterTrough, EggShelf, NurseryBed, BroodShelter, Incubator 1-5
		BreedNest1_Rope = {
			{ mesh = 79161213515992, tex = "", size = { 5.634, 0.615, 5.358 }, at = { 0, 1.308, 0 } },
		},
		BreedNest1_Straw = {
			{ mesh = 77351854627535, tex = "", size = { 5.548, 1.144, 5.548 }, at = { 0, 1.001, 0 } },
		},
		BreedNest1_Wood = {
			{ mesh = 110912261016719, tex = "", size = { 5.933, 1.741, 5.755 }, at = { 0, 0.87, -0.018 } },
		},
		BreedNest2_Cushion = {
			{ mesh = 78304391427174, tex = "", size = { 4.576, 0.887, 4.576 }, at = { 0, 1.187, 0 } },
		},
		BreedNest2_Paint = {
			{ mesh = 97342186528088, tex = "", size = { 5.72, 0.458, 5.72 }, at = { 0, 0.229, 0 } },
		},
		BreedNest2_Rope = {
			{ mesh = 75735528334516, tex = "", size = { 5.606, 0.172, 5.331 }, at = { 0, 1.144, 0 } },
		},
		BreedNest2_Straw = {
			{ mesh = 74353181980292, tex = "", size = { 5.548, 1.087, 5.548 }, at = { 0, 1.001, 0 } },
		},
		BreedNest2_Trim = {
			{ mesh = 87720961020826, tex = "", size = { 5.949, 0.286, 5.949 }, at = { 0, 0.257, 0 } },
		},
		BreedNest3_Iron = {
			{ mesh = 134663822492607, tex = "", size = { 6.086, 0.229, 6.086 }, at = { 0, 0.829, 0 } },
		},
		BreedNest3_Stone = {
			{ mesh = 119905951263688, tex = "", size = { 5.91, 1.573, 5.91 }, at = { 0, 0.786, 0 } },
		},
		BreedNest3_Straw = {
			{ mesh = 116069982080239, tex = "", size = { 4.519, 0.944, 4.519 }, at = { 0, 1.044, 0 } },
		},
		BreedNest4_Brass = {
			{ mesh = 100117647209183, tex = "", size = { 5.696, 0.992, 5.696 }, at = { 0, 1.063, 0 } },
		},
		BreedNest4_Goo = {
			{ mesh = 108316595601808, tex = "", size = { 5.691, 0.286, 5.413 }, at = { 0, 0.887, 0 } },
		},
		BreedNest4_Iron = {
			{ mesh = 76351958072374, tex = "", size = { 5.262, 0.372, 5.262 }, at = { 0, 0.186, 0 } },
		},
		BreedNest4_Steel = {
			{ mesh = 85382482243883, tex = "", size = { 5.606, 1.087, 5.606 }, at = { 0, 0.887, 0 } },
		},
		BreedNest5_Cushion = {
			{ mesh = 128659018791640, tex = "", size = { 4.576, 0.829, 4.576 }, at = { 0, 1.187, 0 } },
		},
		BreedNest5_Gold = {
			{ mesh = 72467486337042, tex = "", size = { 5.949, 1.63, 5.949 }, at = { 0, 0.844, 0 } },
		},
		BreedNest5_Marble = {
			{ mesh = 121450726419000, tex = "", size = { 5.72, 1.544, 5.72 }, at = { 0, 0.772, 0 } },
		},
		FeedStation1_Rope = {
			{ mesh = 126179532972214, tex = "", size = { 1.447, 1.467, 1.376 }, at = { -0.715, 2.341, 0 } },
		},
		FeedStation1_Straw = {
			{ mesh = 96607739941283, tex = "", size = { 3.05, 2.145, 1.144 }, at = { 0.238, 1.444, 0 } },
		},
		FeedStation1_Wood = {
			{ mesh = 105787430415822, tex = "", size = { 3.975, 2.488, 2.517 }, at = { 0.014, 1.244, 0 } },
		},
		FeedStation2_Hay = {
			{ mesh = 119536135051574, tex = "", size = { 3.146, 1.73, 1.306 }, at = { 0, 2.71, 0.167 } },
		},
		FeedStation2_Paint = {
			{ mesh = 76211256465137, tex = "", size = { 3.461, 3.502, 1.565 }, at = { 0, 1.751, 0.103 } },
		},
		FeedStation2_Trim = {
			{ mesh = 77379870536848, tex = "", size = { 3.546, 2.159, 1.58 }, at = { 0, 2.553, 0.111 } },
		},
		FeedStation3_Iron = {
			{ mesh = 109005781544786, tex = "", size = { 3.003, 3.146, 2.127 }, at = { 0, 1.573, 0.317 } },
		},
		FeedStation3_Stone = {
			{ mesh = 108284802671834, tex = "", size = { 3.432, 3.489, 2.055 }, at = { 0, 1.745, 0.313 } },
		},
		FeedStation3_Straw = {
			{ mesh = 103138547719783, tex = "", size = { 2.86, 0.572, 0.858 }, at = { 0, 0.629, 0 } },
		},
		FeedStation4_Brass = {
			{ mesh = 83260889120575, tex = "", size = { 2.989, 3.5, 2.557 }, at = { -0.007, 1.911, 0.343 } },
		},
		FeedStation4_Copper = {
			{ mesh = 111849740995396, tex = "", size = { 0.533, 0.926, 0.457 }, at = { 0.945, 1.607, 0.171 } },
		},
		FeedStation4_Glass = {
			{ mesh = 136256528241895, tex = "", size = { 0.572, 0.972, 0.086 }, at = { 0, 1.773, -0.143 } },
		},
		FeedStation4_Goo = {
			{ mesh = 106077152508637, tex = "", size = { 0.372, 0.744, 0.071 }, at = { 0, 1.773, -0.2 } },
		},
		FeedStation4_Iron = {
			{ mesh = 85194231159169, tex = "", size = { 2.86, 0.057, 0.686 }, at = { 0, 1.001, -0.229 } },
		},
		FeedStation4_Steel = {
			{ mesh = 78957198813241, tex = "", size = { 3.432, 2.431, 1.738 }, at = { 0, 1.215, 0.154 } },
		},
		FeedStation5_Gold = {
			{ mesh = 81181299759421, tex = "", size = { 3.661, 3.318, 3.569 }, at = { 0, 2.059, 0 } },
		},
		FeedStation5_Goo = {
			{ mesh = 120005444212520, tex = "", size = { 2.917, 2.208, 2.844 }, at = { 0, 2.133, 0 } },
		},
		FeedStation5_Marble = {
			{ mesh = 90441861584380, tex = "", size = { 3.546, 2.746, 3.457 }, at = { 0, 1.373, 0 } },
		},
		EggCare1_Egg = {
			{ mesh = 99897654409613, tex = "", size = { 1.131, 0.858, 1.158 }, at = { 0.027, 2.545, 0 } },
		},
		EggCare1_Rope = {
			{ mesh = 133566827845267, tex = "", size = { 2.219, 0.103, 2.111 }, at = { 0, 2.46, 0 } },
		},
		EggCare1_Straw = {
			{ mesh = 116465715106249, tex = "", size = { 2.231, 1.361, 2.122 }, at = { 0, 2.568, 0 } },
		},
		EggCare1_Wood = {
			{ mesh = 122984510859345, tex = "", size = { 2.048, 1.906, 1.585 }, at = { 0, 0.934, -0.007 } },
		},
		EggCare2_Egg = {
			{ mesh = 131437334604155, tex = "", size = { 1.947, 0.744, 1.288 }, at = { 0.027, 2.317, 0 } },
		},
		EggCare2_Hay = {
			{ mesh = 104608525268772, tex = "", size = { 2.345, 0.143, 1.544 }, at = { 0, 1.888, 0 } },
		},
		EggCare2_Paint = {
			{ mesh = 89062804098567, tex = "", size = { 2.574, 2.417, 1.73 }, at = { 0, 1.208, 0 } },
		},
		EggCare2_Trim = {
			{ mesh = 73800096744972, tex = "", size = { 2.688, 1.23, 1.802 }, at = { 0, 2.388, 0 } },
		},
		EggCare3_Egg = {
			{ mesh = 97582976219160, tex = "", size = { 1.318, 0.744, 1.688 }, at = { 0.027, 2.031, 0 } },
		},
		EggCare3_Iron = {
			{ mesh = 131726482691519, tex = "", size = { 2.503, 3.038, 4.261 }, at = { 0, 1.57, 0.815 } },
		},
		EggCare3_Straw = {
			{ mesh = 127096635692477, tex = "", size = { 1.659, 0.172, 2.688 }, at = { 0, 1.573, 0 } },
		},
		EggCare3_Wood = {
			{ mesh = 79602108690805, tex = "", size = { 1.859, 2.079, 3.287 }, at = { 0, 1.02, -0.213 } },
		},
		EggCare4_Brass = {
			{ mesh = 78096649541140, tex = "", size = { 2.043, 1.888, 1.047 }, at = { -0.214, 2.265, -0.312 } },
		},
		EggCare4_Egg = {
			{ mesh = 78464965668410, tex = "", size = { 2.062, 0.858, 0.544 }, at = { 0.085, 2.889, -0.286 } },
		},
		EggCare4_Glow = {
			{ mesh = 80757826281875, tex = "", size = { 0.515, 0.086, 0.029 }, at = { -0.429, 3.203, 0.443 } },
		},
		EggCare4_Goo = {
			{ mesh = 80430621279111, tex = "", size = { 1.716, 0.858, 0.034 }, at = { 0, 3.089, 0.463 } },
		},
		EggCare4_Iron = {
			{ mesh = 71375079620040, tex = "", size = { 2.774, 2.288, 1.63 }, at = { 0, 1.144, 0 } },
		},
		EggCare4_Steel = {
			{ mesh = 78488366805514, tex = "", size = { 2.86, 2.66, 1.716 }, at = { 0, 2.331, 0 } },
		},
		EggCare5_Cushion = {
			{ mesh = 95890143452048, tex = "", size = { 1.945, 0.286, 1.85 }, at = { 0, 2.031, 0 } },
		},
		EggCare5_Egg = {
			{ mesh = 124323898668625, tex = "", size = { 1.154, 0.669, 1.128 }, at = { 0.049, 2.394, 0.078 } },
		},
		EggCare5_Glass = {
			{ mesh = 92707364887988, tex = "", size = { 2.574, 1.373, 2.574 }, at = { 0, 2.574, 0 } },
		},
		EggCare5_Gold = {
			{ mesh = 137135376989665, tex = "", size = { 2.774, 3.489, 2.774 }, at = { 0, 1.702, 0 } },
		},
		EggCare5_Marble = {
			{ mesh = 116923252068526, tex = "", size = { 2.688, 0.315, 2.688 }, at = { 0, 1.73, 0 } },
		},
		SlimeBed1_Rope = {
			{ mesh = 94762831808302, tex = "", size = { 5.583, 1.664, 4.382 }, at = { 0, 1.118, 0 } },
		},
		SlimeBed1_Straw = {
			{ mesh = 116890764277807, tex = "", size = { 5.299, 1.888, 3.384 }, at = { 0, 0.944, -0.157 } },
		},
		SlimeBed1_Wood = {
			{ mesh = 117684753593065, tex = "", size = { 5.863, 0.911, 4.605 }, at = { 0, 0.531, 0 } },
		},
		SlimeBed2_Cushion = {
			{ mesh = 98628583403284, tex = "", size = { 5.262, 1.144, 3.832 }, at = { 0, 1.344, -0.057 } },
		},
		SlimeBed2_Paint = {
			{ mesh = 128966569360735, tex = "", size = { 5.72, 2.231, 4.29 }, at = { 0, 1.115, 0 } },
		},
		SlimeBed2_Trim = {
			{ mesh = 129934478954521, tex = "", size = { 5.72, 1.544, 4.354 }, at = { 0, 1.573, 0.054 } },
		},
		SlimeBed3_Cloth = {
			{ mesh = 88274858143913, tex = "", size = { 3.89, 0.257, 2.917 }, at = { 0, 1.559, 0 } },
		},
		SlimeBed3_Iron = {
			{ mesh = 129519733141434, tex = "", size = { 5.892, 0.314, 4.419 }, at = { 0, 1.587, 0 } },
		},
		SlimeBed3_Stone = {
			{ mesh = 72898492602720, tex = "", size = { 5.72, 1.83, 4.29 }, at = { 0, 0.915, 0 } },
		},
		SlimeBed4_Brass = {
			{ mesh = 87936469928238, tex = "", size = { 5.788, 1.129, 4.369 }, at = { 0, 1.277, -0.025 } },
		},
		SlimeBed4_Cushion = {
			{ mesh = 89543276974495, tex = "", size = { 5.32, 0.629, 3.89 }, at = { 0, 1.487, 0 } },
		},
		SlimeBed4_Goo = {
			{ mesh = 70518421993485, tex = "", size = { 5.806, 0.114, 4.376 }, at = { 0, 0.972, 0 } },
		},
		SlimeBed4_Iron = {
			{ mesh = 136179438564231, tex = "", size = { 5.491, 0.572, 4.061 }, at = { 0, 0.286, 0 } },
		},
		SlimeBed4_Steel = {
			{ mesh = 118497743601499, tex = "", size = { 5.72, 1.43, 4.29 }, at = { 0, 1.287, 0 } },
		},
		SlimeBed5_Cloud = {
			{ mesh = 122820904057847, tex = "", size = { 5.721, 1.23, 4.029 }, at = { -0.072, 1.416, -0.029 } },
		},
		SlimeBed5_Cushion = {
			{ mesh = 119495552770111, tex = "", size = { 3.764, 0.715, 2.576 }, at = { -0.099, 1.931, 0 } },
		},
		SlimeBed5_Gold = {
			{ mesh = 122650097560890, tex = "", size = { 2.443, 2.102, 2.203 }, at = { 0.008, 1.094, 0 } },
		},
		SlimeBed5_Marble = {
			{ mesh = 71305693952965, tex = "", size = { 2.174, 0.801, 2.067 }, at = { 0, 0.4, 0 } },
		},
		WarmLamp1_Glow = {
			{ mesh = 134140935941896, tex = "", size = { 0.372, 0.429, 0.322 }, at = { 1.43, 5.205, 0 } },
		},
		WarmLamp1_Iron = {
			{ mesh = 99555486199258, tex = "", size = { 0.686, 1.973, 0.594 }, at = { 1.43, 5.734, 0 } },
		},
		WarmLamp1_Rope = {
			{ mesh = 101618680957010, tex = "", size = { 0.069, 0.543, 0.069 }, at = { 1.43, 5.934, 0 } },
		},
		WarmLamp1_Wood = {
			{ mesh = 88798975166384, tex = "", size = { 2.728, 6.435, 2.288 }, at = { 0.22, 3.217, 0 } },
		},
		WarmLamp2_Glow = {
			{ mesh = 123517787078168, tex = "", size = { 0.372, 0.429, 0.322 }, at = { 1.287, 5.863, 0 } },
		},
		WarmLamp2_Paint = {
			{ mesh = 131832666699421, tex = "", size = { 3.386, 6.372, 2.285 }, at = { 0.492, 3.186, 0 } },
		},
		WarmLamp2_Trim = {
			{ mesh = 86445853460113, tex = "", size = { 3.403, 6.435, 2.339 }, at = { 0.472, 3.275, 0 } },
		},
		WarmLamp3_Glow = {
			{ mesh = 74172709445429, tex = "", size = { 0.572, 0.629, 0.057 }, at = { 0, 1.83, -1.035 } },
		},
		WarmLamp3_Iron = {
			{ mesh = 136293420710476, tex = "", size = { 2.288, 5.434, 2.288 }, at = { 0, 3.689, 0 } },
		},
		WarmLamp3_Stone = {
			{ mesh = 84835012294115, tex = "", size = { 2.288, 0.972, 2.288 }, at = { 0, 0.486, 0 } },
		},
		WarmLamp4_Brass = {
			{ mesh = 73948425062642, tex = "", size = { 2.059, 6.26, 2.748 }, at = { 0, 3.234, -0.471 } },
		},
		WarmLamp4_Copper = {
			{ mesh = 111085588714845, tex = "", size = { 0.147, 5.454, 0.366 }, at = { 0.252, 3.279, -0.143 } },
		},
		WarmLamp4_Glow = {
			{ mesh = 98782084814487, tex = "", size = { 0.561, 2.224, 0.517 }, at = { -0.12, 5.08, -0.796 } },
		},
		WarmLamp4_Goo = {
			{ mesh = 112592341618651, tex = "", size = { 0.944, 0.629, 0.034 }, at = { 0, 3.861, -0.529 } },
		},
		WarmLamp4_Steel = {
			{ mesh = 117852378581840, tex = "", size = { 2.288, 6.292, 2.176 }, at = { 0, 3.146, 0 } },
		},
		WarmLamp5_Glow = {
			{ mesh = 120879269009259, tex = "", size = { 0.858, 1.43, 0.743 }, at = { 0, 5.863, 0 } },
		},
		WarmLamp5_Gold = {
			{ mesh = 115260314696587, tex = "", size = { 2.431, 6.664, 2.312 }, at = { 0, 3.403, 0 } },
		},
		WarmLamp5_Marble = {
			{ mesh = 76101766804062, tex = "", size = { 2.288, 4.633, 2.176 }, at = { 0, 2.317, 0 } },
		},
		WaterTrough1_Rope = {
			{ mesh = 126194809108329, tex = "", size = { 4.782, 1.3, 1.78 }, at = { 0, 0.692, 0 } },
		},
		WaterTrough1_Water = {
			{ mesh = 104830980237922, tex = "", size = { 5.262, 0.444, 1.059 }, at = { 0, 0.743, 0 } },
		},
		WaterTrough1_Wood = {
			{ mesh = 82248582090908, tex = "", size = { 5.72, 1.344, 1.602 }, at = { 0, 0.672, 0 } },
		},
		WaterTrough2_Paint = {
			{ mesh = 84306207266870, tex = "", size = { 5.72, 1.716, 1.716 }, at = { 0, 0.858, 0 } },
		},
		WaterTrough2_Trim = {
			{ mesh = 88925151725664, tex = "", size = { 5.749, 1.716, 1.83 }, at = { 0, 0.858, 0 } },
		},
		WaterTrough2_Water = {
			{ mesh = 75295083360396, tex = "", size = { 5.32, 1.03, 1.201 }, at = { 0, 1.03, 0 } },
		},
		WaterTrough3_Iron = {
			{ mesh = 118175690371126, tex = "", size = { 3.604, 1.294, 1.899 }, at = { 0, 1.105, 0 } },
		},
		WaterTrough3_Stone = {
			{ mesh = 105562082616021, tex = "", size = { 5.72, 1.716, 1.716 }, at = { 0, 0.858, 0 } },
		},
		WaterTrough3_Water = {
			{ mesh = 97201455399905, tex = "", size = { 5.148, 0.801, 1.144 }, at = { 0, 0.858, 0 } },
		},
		WaterTrough4_Brass = {
			{ mesh = 84169524404256, tex = "", size = { 6.416, 0.858, 1.888 }, at = { 0.348, 1.287, 0 } },
		},
		WaterTrough4_Iron = {
			{ mesh = 85427527125917, tex = "", size = { 4.862, 0.415, 1.544 }, at = { 0, 0.207, 0 } },
		},
		WaterTrough4_Steel = {
			{ mesh = 82657397506758, tex = "", size = { 5.72, 1.258, 1.716 }, at = { 0, 1.03, 0 } },
		},
		WaterTrough4_Water = {
			{ mesh = 109983050516516, tex = "", size = { 5.434, 0.858, 1.144 }, at = { 0, 1.03, 0 } },
		},
		WaterTrough5_Gold = {
			{ mesh = 104142940594171, tex = "", size = { 6.412, 1.127, 1.888 }, at = { -0.203, 1.421, 0 } },
		},
		WaterTrough5_Marble = {
			{ mesh = 107684639682594, tex = "", size = { 5.72, 1.63, 1.716 }, at = { 0, 0.93, 0 } },
		},
		WaterTrough5_Water = {
			{ mesh = 122829123628944, tex = "", size = { 5.377, 0.858, 1.201 }, at = { 0, 1.001, 0 } },
		},
		EggShelf1_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf1_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf1_Rope = {
			{ mesh = 80053327245248, tex = "", size = { 8.494, 2.116, 0.043 }, at = { 0, 3.861, -0.729 } },
		},
		EggShelf1_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		EggShelf1_Wood = {
			{ mesh = 91381583320033, tex = "", size = { 8.866, 6.321, 1.602 }, at = { 0, 3.16, 0 } },
		},
		EggShelf2_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf2_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf2_Paint = {
			{ mesh = 108739419872416, tex = "", size = { 8.58, 6.292, 1.43 }, at = { 0, 3.146, 0 } },
		},
		EggShelf2_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		EggShelf2_Trim = {
			{ mesh = 113762446607377, tex = "", size = { 8.866, 6.364, 1.659 }, at = { 0, 3.182, 0 } },
		},
		EggShelf3_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf3_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf3_Iron = {
			{ mesh = 92831777514869, tex = "", size = { 8.637, 4.622, 1.119 }, at = { 0, 2.508, -0.187 } },
		},
		EggShelf3_Stone = {
			{ mesh = 96508457495828, tex = "", size = { 8.58, 6.349, 1.602 }, at = { 0, 3.175, 0 } },
		},
		EggShelf3_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		EggShelf4_Brass = {
			{ mesh = 133997270719943, tex = "", size = { 8.397, 5.257, 0.063 }, at = { -0.005, 3.146, -0.758 } },
		},
		EggShelf4_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf4_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf4_Goo = {
			{ mesh = 125286030512069, tex = "", size = { 7.436, 3.618, 0.114 }, at = { 0, 2.86, -0.429 } },
		},
		EggShelf4_Iron = {
			{ mesh = 92642263645190, tex = "", size = { 8.294, 6.006, 0.072 }, at = { 0, 3.146, 0.658 } },
		},
		EggShelf4_Steel = {
			{ mesh = 118720662034369, tex = "", size = { 8.58, 6.321, 1.487 }, at = { 0, 3.16, 0 } },
		},
		EggShelf4_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		EggShelf5_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf5_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf5_Glass = {
			{ mesh = 126942858774604, tex = "", size = { 7.951, 4.976, 0.023 }, at = { 0, 3.146, -0.738 } },
		},
		EggShelf5_Gold = {
			{ mesh = 125185129805650, tex = "", size = { 8.828, 6.02, 0.882 }, at = { 0, 3.539, -0.334 } },
		},
		EggShelf5_Marble = {
			{ mesh = 136635129926522, tex = "", size = { 8.58, 6.292, 1.487 }, at = { 0, 3.146, 0 } },
		},
		EggShelf5_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		NurseryBed1_Egg = {
			{ mesh = 95516169755684, tex = "", size = { 1.49, 0.744, 0.544 }, at = { 0.027, 1.23, 0 } },
		},
		NurseryBed1_Rope = {
			{ mesh = 109059310404415, tex = "", size = { 4.576, 1.43, 4.352 }, at = { 0, 0.715, 0 } },
		},
		NurseryBed1_Straw = {
			{ mesh = 84136566265988, tex = "", size = { 3.89, 1.144, 3.699 }, at = { 0, 0.858, 0 } },
		},
		NurseryBed2_Cushion = {
			{ mesh = 133709489521410, tex = "", size = { 4.004, 1.058, 4.004 }, at = { 0, 0.958, 0 } },
		},
		NurseryBed2_Egg = {
			{ mesh = 138316536952271, tex = "", size = { 1.49, 0.744, 0.544 }, at = { 0.027, 1.287, 0 } },
		},
		NurseryBed2_Paint = {
			{ mesh = 109058715577377, tex = "", size = { 4.576, 1.316, 4.576 }, at = { 0, 0.772, 0 } },
		},
		NurseryBed2_Trim = {
			{ mesh = 87845453400353, tex = "", size = { 4.519, 1.602, 4.519 }, at = { 0, 0.744, 0 } },
		},
		NurseryBed3_Egg = {
			{ mesh = 135094105436074, tex = "", size = { 1.49, 0.744, 0.544 }, at = { 0.027, 1.173, 0 } },
		},
		NurseryBed3_Stone = {
			{ mesh = 80100687467953, tex = "", size = { 4.69, 1.301, 4.69 }, at = { 0, 0.651, 0 } },
		},
		NurseryBed3_Straw = {
			{ mesh = 123609821714743, tex = "", size = { 3.775, 1.001, 3.59 }, at = { 0, 0.644, 0 } },
		},
		NurseryBed4_Brass = {
			{ mesh = 92728100173758, tex = "", size = { 4.543, 0.551, 4.347 }, at = { 0, 1.497, 0 } },
		},
		NurseryBed4_Egg = {
			{ mesh = 96854508184319, tex = "", size = { 1.49, 0.744, 0.544 }, at = { 0.027, 1.301, 0 } },
		},
		NurseryBed4_Goo = {
			{ mesh = 102467018346694, tex = "", size = { 2.688, 0.472, 2.688 }, at = { 0, 0.694, 0 } },
		},
		NurseryBed4_Iron = {
			{ mesh = 76690889149721, tex = "", size = { 2.346, 0.8, 2.346 }, at = { 0, 0.372, 0 } },
		},
		NurseryBed4_Steel = {
			{ mesh = 84873994163014, tex = "", size = { 4.462, 1.087, 4.462 }, at = { 0, 1.115, 0 } },
		},
		NurseryBed5_Cushion = {
			{ mesh = 110044574882100, tex = "", size = { 3.432, 0.715, 3.432 }, at = { 0, 1.215, 0 } },
		},
		NurseryBed5_Egg = {
			{ mesh = 132104892279651, tex = "", size = { 1.438, 0.669, 0.49 }, at = { 0.025, 1.364, 0 } },
		},
		NurseryBed5_Gold = {
			{ mesh = 127446242762947, tex = "", size = { 4.29, 1.716, 4.29 }, at = { 0, 0.858, 0 } },
		},
		NurseryBed5_Marble = {
			{ mesh = 119896262787217, tex = "", size = { 4.462, 1.087, 4.462 }, at = { 0, 1.058, 0 } },
		},
		BroodShelter1_Rope = {
			{ mesh = 127532531355383, tex = "", size = { 9.141, 3.819, 7.425 }, at = { 0, 8.579, 0 } },
		},
		BroodShelter1_Straw = {
			{ mesh = 101877772511339, tex = "", size = { 10.868, 3.661, 9.266 }, at = { 0, 8.694, 0 } },
		},
		BroodShelter1_Wood = {
			{ mesh = 108220704804183, tex = "", size = { 9.724, 9.531, 8.126 }, at = { 0, 4.764, 0 } },
		},
		BroodShelter2_Paint = {
			{ mesh = 98526092705007, tex = "", size = { 9.724, 7.35, 7.493 }, at = { 0, 3.675, 0 } },
		},
		BroodShelter2_Shingle = {
			{ mesh = 137604147442408, tex = "", size = { 10.01, 3.037, 8.58 }, at = { 0, 8.383, 0 } },
		},
		BroodShelter2_Trim = {
			{ mesh = 72107027426301, tex = "", size = { 10.41, 9.804, 7.55 }, at = { 0, 5.474, 0 } },
		},
		BroodShelter3_Iron = {
			{ mesh = 88684742268737, tex = "", size = { 9.724, 4.26, 8.008 }, at = { 0, 4.919, 0 } },
		},
		BroodShelter3_Stone = {
			{ mesh = 80142946000973, tex = "", size = { 10.296, 10.311, 8.294 }, at = { 0, 5.156, 0 } },
		},
		BroodShelter3_Tiles = {
			{ mesh = 127843878761692, tex = "", size = { 10.01, 3.037, 8.58 }, at = { 0, 8.383, 0 } },
		},
		BroodShelter3_Wood = {
			{ mesh = 127607708156725, tex = "", size = { 9.724, 0.572, 7.436 }, at = { 0, 6.978, 0 } },
		},
		BroodShelter4_Brass = {
			{ mesh = 78497598164586, tex = "", size = { 10.643, 10.096, 7.686 }, at = { 0, 5.334, 0 } },
		},
		BroodShelter4_Glass = {
			{ mesh = 88558932815327, tex = "", size = { 9.381, 3.06, 8.58 }, at = { 0, 8.623, 0 } },
		},
		BroodShelter4_Glow = {
			{ mesh = 111905343626478, tex = "", size = { 9.152, 0.086, 0.172 }, at = { 0, 9.581, 0 } },
		},
		BroodShelter4_Iron = {
			{ mesh = 85236865862701, tex = "", size = { 9.552, 0.286, 7.836 }, at = { 0, 0.143, 0 } },
		},
		BroodShelter4_Steel = {
			{ mesh = 103462023378147, tex = "", size = { 10.01, 10.039, 8.677 }, at = { 0, 5.019, 0 } },
		},
		BroodShelter5_Glass = {
			{ mesh = 88825970440215, tex = "", size = { 10.01, 3.06, 8.58 }, at = { 0, 8.509, 0 } },
		},
		BroodShelter5_Gold = {
			{ mesh = 82432417807156, tex = "", size = { 10.791, 9.81, 8.815 }, at = { 0, 5.534, 0.011 } },
		},
		BroodShelter5_Marble = {
			{ mesh = 80986139021949, tex = "", size = { 10.296, 7.436, 8.58 }, at = { 0, 3.718, 0 } },
		},
		Incubator1_Brass = {
			{ mesh = 103511758898569, tex = "", size = { 1.745, 4.29, 1.702 }, at = { 0.043, 3.289, -0.393 } },
		},
		Incubator1_Glass = {
			{ mesh = 104824796597478, tex = "", size = { 2.322, 1.602, 1.75 }, at = { 0, 3.661, 0 } },
		},
		Incubator1_Glow = {
			{ mesh = 116346975378261, tex = "", size = { 1.459, 4.133, 1.416 }, at = { 0.086, 3.31, -0.579 } },
		},
		Incubator1_Rope = {
			{ mesh = 92279155288640, tex = "", size = { 0.245, 4.794, 1.569 }, at = { 0.787, 2.678, 1.04 } },
		},
		Incubator1_Straw = {
			{ mesh = 129136541690702, tex = "", size = { 1.859, 0.186, 1.768 }, at = { 0, 2.781, 0 } },
		},
		Incubator1_Wood = {
			{ mesh = 103678234361133, tex = "", size = { 3.032, 5.034, 2.46 }, at = { 0, 2.517, 0 } },
		},
		Incubator2_Brass = {
			{ mesh = 76984086805541, tex = "", size = { 0.915, 2.35, 3.232 }, at = { -0.372, 1.461, 0.129 } },
		},
		Incubator2_Cushion = {
			{ mesh = 116879078159231, tex = "", size = { 1.716, 0.114, 1.632 }, at = { 0, 2.746, 0 } },
		},
		Incubator2_Glass = {
			{ mesh = 125959492810726, tex = "", size = { 2.059, 1.83, 1.958 }, at = { 0, 3.661, 0 } },
		},
		Incubator2_Glow = {
			{ mesh = 128679594750006, tex = "", size = { 1.459, 0.486, 0.057 }, at = { 0.086, 1.487, -1.516 } },
		},
		Incubator2_Paint = {
			{ mesh = 94660457728262, tex = "", size = { 2.86, 2.402, 2.86 }, at = { 0, 1.487, 0 } },
		},
		Incubator2_Trim = {
			{ mesh = 129567782713076, tex = "", size = { 3.032, 5.463, 3.032 }, at = { 0, 2.703, 0 } },
		},
		Incubator3_Copper = {
			{ mesh = 120959698911515, tex = "", size = { 2.86, 4.29, 2.86 }, at = { 0, 2.431, 0 } },
		},
		Incubator3_Glass = {
			{ mesh = 123286040799336, tex = "", size = { 2.059, 1.544, 1.958 }, at = { 0, 3.518, 0 } },
		},
		Incubator3_Glow = {
			{ mesh = 123968572245555, tex = "", size = { 1.459, 0.486, 0.057 }, at = { 0.086, 1.487, -1.544 } },
		},
		Incubator3_Iron = {
			{ mesh = 101134209681024, tex = "", size = { 3.152, 5.434, 3.06 }, at = { 0, 2.717, 0 } },
		},
		Incubator3_Straw = {
			{ mesh = 71742646418786, tex = "", size = { 1.716, 0.114, 1.632 }, at = { 0, 2.746, 0 } },
		},
		Incubator4_Brass = {
			{ mesh = 131777824000823, tex = "", size = { 1.087, 2.488, 2.033 }, at = { 0, 3.16, -0.499 } },
		},
		Incubator4_Cushion = {
			{ mesh = 116879078159231, tex = "", size = { 1.716, 0.114, 1.632 }, at = { 0, 2.746, 0 } },
		},
		Incubator4_Glass = {
			{ mesh = 83900690966680, tex = "", size = { 2.059, 1.687, 1.958 }, at = { 0, 3.589, 0 } },
		},
		Incubator4_Glow = {
			{ mesh = 95191395325717, tex = "", size = { 0.715, 4.681, 1.625 }, at = { 0, 3.194, -0.738 } },
		},
		Incubator4_Goo = {
			{ mesh = 92935231459202, tex = "", size = { 1.946, 3.49, 2.44 }, at = { 0.372, 2.918, -0.262 } },
		},
		Incubator4_Iron = {
			{ mesh = 94119648453033, tex = "", size = { 2.854, 4.404, 3.318 }, at = { 0, 2.202, 0.2 } },
		},
		Incubator4_Steel = {
			{ mesh = 130659313154665, tex = "", size = { 2.748, 5.148, 2.748 }, at = { 0, 2.86, 0 } },
		},
		Incubator5_Cushion = {
			{ mesh = 116879078159231, tex = "", size = { 1.716, 0.114, 1.632 }, at = { 0, 2.746, 0 } },
		},
		Incubator5_Glass = {
			{ mesh = 103994771240443, tex = "", size = { 2.059, 1.888, 1.958 }, at = { 0, 3.689, 0 } },
		},
		Incubator5_Glow = {
			{ mesh = 101175490988281, tex = "", size = { 1.459, 0.486, 0.057 }, at = { 0.086, 1.487, -1.487 } },
		},
		Incubator5_Gold = {
			{ mesh = 126344790232049, tex = "", size = { 3.032, 5.491, 3.217 }, at = { 0, 2.746, 0.136 } },
		},
		Incubator5_Marble = {
			{ mesh = 132010110749592, tex = "", size = { 2.86, 2.402, 2.72 }, at = { 0, 1.487, 0 } },
		},
		-- the Training Hall's training ground, one of each kind an era (tools/blender/training_interior.py, training_rows.txt)
		AgilityRig1_Rope = {
			{ mesh = 106667216355752, tex = "", size = { 4.662, 0.086, 13.478 }, at = { 0, 1.287, 0 } },
		},
		AgilityRig1_Rubber = {
			{ mesh = 83499205626522, tex = "", size = { 4.004, 0.744, 13.044 }, at = { 0, 0.372, 0 } },
		},
		AgilityRig1_Wood = {
			{ mesh = 82132996680768, tex = "", size = { 4.562, 1.43, 13.415 }, at = { 0, 0.715, -0.014 } },
		},
		AgilityRig2_Paint = {
			{ mesh = 134126662011324, tex = "", size = { 4.805, 2.174, 12.87 }, at = { 0, 1.087, 0 } },
		},
		AgilityRig2_Trim = {
			{ mesh = 131660532786204, tex = "", size = { 4.088, 0.458, 8.752 }, at = { 0, 2.116, 0 } },
		},
		AgilityRig3_Canvas = {
			{ mesh = 119839384905332, tex = "", size = { 4.004, 0.172, 12.87 }, at = { 0, 0.086, 0 } },
		},
		AgilityRig3_Iron = {
			{ mesh = 130238395096449, tex = "", size = { 0.549, 0.415, 11.554 }, at = { 0, 1.237, 0 } },
		},
		AgilityRig3_Leather = {
			{ mesh = 104054624105938, tex = "", size = { 3.718, 0.029, 12.813 }, at = { 0, 0.186, 0 } },
		},
		AgilityRig3_Stone = {
			{ mesh = 140724259576430, tex = "", size = { 1.03, 0.915, 10.754 }, at = { 0, 0.629, 0 } },
		},
		AgilityRig3_Wood = {
			{ mesh = 114166915563119, tex = "", size = { 0.343, 0.343, 11.44 }, at = { 0, 1.258, 0 } },
		},
		AgilityRig4_Brass = {
			{ mesh = 123276298870856, tex = "", size = { 4.748, 5.727, 0.581 }, at = { 0, 4.573, 5.515 } },
		},
		AgilityRig4_Copper = {
			{ mesh = 101867136325601, tex = "", size = { 2.72, 5.623, 0.248 }, at = { -0.038, 4.081, 5.348 } },
		},
		AgilityRig4_Cushion = {
			{ mesh = 115931044704058, tex = "", size = { 4.576, 0.686, 11.84 }, at = { 0, 0.343, -0.515 } },
		},
		AgilityRig4_Glow = {
			{ mesh = 129687072253395, tex = "", size = { 4.462, 6.578, 0.034 }, at = { 0, 3.718, 5.391 } },
		},
		AgilityRig4_Goo = {
			{ mesh = 98963993841988, tex = "", size = { 2.111, 5.623, 0.248 }, at = { -0.732, 3.641, 5.348 } },
		},
		AgilityRig4_Iron = {
			{ mesh = 92953350725439, tex = "", size = { 4.462, 0.114, 0.458 }, at = { 0, 0.057, 6.349 } },
		},
		AgilityRig4_Red = {
			{ mesh = 115547486424058, tex = "", size = { 1.893, 3.863, 0.248 }, at = { -0.721, 4.081, 5.348 } },
		},
		AgilityRig4_Steel = {
			{ mesh = 94786104935157, tex = "", size = { 4.576, 7.293, 1.143 }, at = { 0, 3.647, 5.977 } },
		},
		AgilityRig5_Gold = {
			{ mesh = 127473474348839, tex = "", size = { 4.404, 5.248, 11.783 }, at = { 0, 3.239, 0 } },
		},
		AgilityRig5_Marble = {
			{ mesh = 125511702828713, tex = "", size = { 4.862, 6.578, 12.012 }, at = { 0, 3.289, 0 } },
		},
		ArcheryButt1_Red = {
			{ mesh = 97849866080948, tex = "", size = { 2.574, 2.574, 0.2 }, at = { 0, 3.718, -0.529 } },
		},
		ArcheryButt1_Rope = {
			{ mesh = 75314699545124, tex = "", size = { 3.546, 3.457, 0.572 }, at = { 0, 3.718, 0 } },
		},
		ArcheryButt1_Straw = {
			{ mesh = 96234171079457, tex = "", size = { 3.432, 3.346, 0.858 }, at = { 0, 3.718, 0 } },
		},
		ArcheryButt1_White = {
			{ mesh = 114224801611116, tex = "", size = { 2.059, 2.059, 0.086 }, at = { 0, 3.718, -0.558 } },
		},
		ArcheryButt1_Wood = {
			{ mesh = 84686572058738, tex = "", size = { 3.36, 3.893, 2.786 }, at = { 0, 1.953, 0.851 } },
		},
		ArcheryButt2_Paint = {
			{ mesh = 97036549449229, tex = "", size = { 3.432, 5.433, 2.812 }, at = { 0, 2.717, 0.85 } },
		},
		ArcheryButt2_Red = {
			{ mesh = 136386803879793, tex = "", size = { 2.86, 2.86, 0.2 }, at = { 0, 3.718, -0.272 } },
		},
		ArcheryButt2_Trim = {
			{ mesh = 139418579811256, tex = "", size = { 3.546, 5.491, 0.715 }, at = { 0, 2.746, -0.157 } },
		},
		ArcheryButt2_White = {
			{ mesh = 135919022282727, tex = "", size = { 2.288, 2.288, 0.086 }, at = { 0, 3.718, -0.3 } },
		},
		ArcheryButt3_Iron = {
			{ mesh = 135716031887849, tex = "", size = { 4.233, 4.822, 1.378 }, at = { 0, 3.063, 0.518 } },
		},
		ArcheryButt3_Red = {
			{ mesh = 119471794658369, tex = "", size = { 2.574, 2.574, 0.2 }, at = { 0, 3.718, -0.472 } },
		},
		ArcheryButt3_Stone = {
			{ mesh = 130267713483331, tex = "", size = { 4.576, 0.686, 1.716 }, at = { 0, 0.343, 0.429 } },
		},
		ArcheryButt3_Straw = {
			{ mesh = 79837171738048, tex = "", size = { 3.432, 3.346, 0.744 }, at = { 0, 3.718, 0 } },
		},
		ArcheryButt3_White = {
			{ mesh = 75627886418473, tex = "", size = { 2.059, 2.059, 0.086 }, at = { 0, 3.718, -0.5 } },
		},
		ArcheryButt4_Brass = {
			{ mesh = 90804115331922, tex = "", size = { 4.133, 5.131, 1.452 }, at = { 0.007, 2.909, 0.429 } },
		},
		ArcheryButt4_Canvas = {
			{ mesh = 107813355298022, tex = "", size = { 3.432, 3.346, 0.686 }, at = { 0, 3.718, 0 } },
		},
		ArcheryButt4_Copper = {
			{ mesh = 95845133353843, tex = "", size = { 0.673, 2.829, 0.364 }, at = { 0.862, 1.753, 0.445 } },
		},
		ArcheryButt4_Glow = {
			{ mesh = 125952730510446, tex = "", size = { 0.515, 0.515, 0.029 }, at = { 0, 3.718, -0.529 } },
		},
		ArcheryButt4_Goo = {
			{ mesh = 126225647978052, tex = "", size = { 4.09, 2.288, 0.034 }, at = { 0, 2.002, -0.134 } },
		},
		ArcheryButt4_Red = {
			{ mesh = 89027561894692, tex = "", size = { 2.574, 2.574, 0.143 }, at = { 0, 3.718, -0.415 } },
		},
		ArcheryButt4_Steel = {
			{ mesh = 73598335508869, tex = "", size = { 4.576, 5.434, 1.716 }, at = { 0, 2.717, 0.429 } },
		},
		ArcheryButt4_White = {
			{ mesh = 89133555316160, tex = "", size = { 2.059, 2.059, 0.086 }, at = { 0, 3.718, -0.472 } },
		},
		ArcheryButt5_Gold = {
			{ mesh = 91348437067348, tex = "", size = { 4.576, 5.32, 0.852 }, at = { 0, 2.889, -0.169 } },
		},
		ArcheryButt5_Marble = {
			{ mesh = 107698972899334, tex = "", size = { 4.633, 3.718, 1.716 }, at = { 0, 1.859, 0.286 } },
		},
		ArcheryButt5_Red = {
			{ mesh = 124666438990074, tex = "", size = { 2.86, 2.86, 0.2 }, at = { 0, 3.718, -0.443 } },
		},
		ArcheryButt5_Straw = {
			{ mesh = 107813355298022, tex = "", size = { 3.432, 3.346, 0.686 }, at = { 0, 3.718, 0 } },
		},
		ArcheryButt5_White = {
			{ mesh = 120528005146537, tex = "", size = { 2.288, 2.288, 0.086 }, at = { 0, 3.718, -0.472 } },
		},
		Bleacher1_Rope = {
			{ mesh = 114368705991578, tex = "", size = { 10.782, 2.574, 6.141 }, at = { 0, 1.873, 0 } },
		},
		Bleacher1_Wood = {
			{ mesh = 72669382817108, tex = "", size = { 11.44, 3.718, 6.75 }, at = { 0, 1.859, 0 } },
		},
		Bleacher2_Cushion = {
			{ mesh = 87350589871443, tex = "", size = { 10.582, 2.66, 5.434 }, at = { 0, 2.56, -0.572 } },
		},
		Bleacher2_Paint = {
			{ mesh = 95116285310040, tex = "", size = { 11.44, 3.718, 6.864 }, at = { 0, 1.859, 0 } },
		},
		Bleacher2_Trim = {
			{ mesh = 103039139470974, tex = "", size = { 11.44, 2.66, 4.662 }, at = { 0, 2.402, -1.13 } },
		},
		Bleacher3_Iron = {
			{ mesh = 109527596217991, tex = "", size = { 11.503, 2.66, 6.292 }, at = { 0, 2.131, 0 } },
		},
		Bleacher3_Stone = {
			{ mesh = 131869062711852, tex = "", size = { 11.44, 3.575, 6.864 }, at = { 0, 1.788, 0 } },
		},
		Bleacher3_Wood = {
			{ mesh = 86474762680461, tex = "", size = { 11.326, 2.631, 6.635 }, at = { 0, 2.402, -0.029 } },
		},
		Bleacher4_Brass = {
			{ mesh = 78258548939366, tex = "", size = { 11.411, 5.124, 6.569 }, at = { 0, 3.792, 0.076 } },
		},
		Bleacher4_Glow = {
			{ mesh = 103583816434792, tex = "", size = { 11.154, 2.545, 4.61 }, at = { 0, 2.302, -1.087 } },
		},
		Bleacher4_Steel = {
			{ mesh = 95116285310040, tex = "", size = { 11.44, 3.718, 6.864 }, at = { 0, 1.859, 0 } },
		},
		Bleacher5_Cushion = {
			{ mesh = 87350589871443, tex = "", size = { 10.582, 2.66, 5.434 }, at = { 0, 2.56, -0.572 } },
		},
		Bleacher5_Gold = {
			{ mesh = 121280531412363, tex = "", size = { 11.44, 5.577, 6.841 }, at = { 0, 3.675, -0.046 } },
		},
		Bleacher5_Marble = {
			{ mesh = 81154865722000, tex = "", size = { 11.44, 3.718, 6.864 }, at = { 0, 1.859, 0 } },
		},
		GearShed1_Rope = {
			{ mesh = 72797348983434, tex = "", size = { 5.823, 1.83, 5.208 }, at = { 0, 8.366, 0 } },
		},
		GearShed1_Straw = {
			{ mesh = 81019316295285, tex = "", size = { 8.866, 2.779, 7.436 }, at = { 0, 7.781, 0 } },
		},
		GearShed1_Wood = {
			{ mesh = 104988487620309, tex = "", size = { 7.832, 8.437, 6.178 }, at = { 0, 4.219, 0 } },
		},
		GearShed2_Paint = {
			{ mesh = 80560146932128, tex = "", size = { 7.436, 8.752, 5.72 }, at = { 0, 4.376, 0 } },
		},
		GearShed2_Shingle = {
			{ mesh = 113970513204182, tex = "", size = { 8.294, 2.437, 6.864 }, at = { 0, 7.705, 0 } },
		},
		GearShed2_Trim = {
			{ mesh = 90539304203019, tex = "", size = { 8.58, 9.211, 7.027 }, at = { 0, 4.605, 0 } },
		},
		GearShed2_Wood = {
			{ mesh = 92880219782853, tex = "", size = { 6.864, 5.92, 5.148 }, at = { 0, 2.96, 0 } },
		},
		GearShed3_Clay = {
			{ mesh = 80560146932128, tex = "", size = { 7.436, 8.752, 5.72 }, at = { 0, 4.376, 0 } },
		},
		GearShed3_Iron = {
			{ mesh = 78400496266741, tex = "", size = { 0.149, 4.176, 2.495 }, at = { 1.258, 3.003, -1.326 } },
		},
		GearShed3_Stone = {
			{ mesh = 82710989431960, tex = "", size = { 8.58, 9.232, 5.949 }, at = { 0, 4.616, -0.029 } },
		},
		GearShed3_Tiles = {
			{ mesh = 104057503197469, tex = "", size = { 8.294, 2.437, 6.864 }, at = { 0, 7.705, 0 } },
		},
		GearShed3_Wood = {
			{ mesh = 71130857297273, tex = "", size = { 0.143, 5.777, 2.717 }, at = { 1.358, 3.032, -1.215 } },
		},
		GearShed4_Brass = {
			{ mesh = 124685643151811, tex = "", size = { 8.976, 8.419, 5.834 }, at = { 0, 5, 0 } },
		},
		GearShed4_Glass = {
			{ mesh = 137764873516430, tex = "", size = { 7.264, 3.432, 5.548 }, at = { 0, 4.862, 0 } },
		},
		GearShed4_Glow = {
			{ mesh = 75219151761403, tex = "", size = { 2.288, 0.143, 0.034 }, at = { 0, 6.292, -2.849 } },
		},
		GearShed4_Steel = {
			{ mesh = 120402920622031, tex = "", size = { 8.294, 8.923, 6.864 }, at = { 0, 4.462, 0 } },
		},
		GearShed5_Glass = {
			{ mesh = 140462025413560, tex = "", size = { 8.294, 2.437, 6.864 }, at = { 0, 7.705, 0 } },
		},
		GearShed5_Gold = {
			{ mesh = 113246985704075, tex = "", size = { 8.976, 9.324, 7.064 }, at = { 0, 4.662, 0 } },
		},
		GearShed5_Marble = {
			{ mesh = 78981461298802, tex = "", size = { 8.065, 8.752, 6.349 }, at = { 0, 4.376, 0 } },
		},
		GearShed5_Wood = {
			{ mesh = 71130857297273, tex = "", size = { 0.143, 5.777, 2.717 }, at = { 1.358, 3.032, -1.215 } },
		},
		GearStand1_Rope = {
			{ mesh = 86952255266109, tex = "", size = { 4.033, 3.269, 1.741 }, at = { 0.243, 2.006, 0 } },
		},
		GearStand1_Straw = {
			{ mesh = 134724514685872, tex = "", size = { 1.544, 0.172, 1.469 }, at = { -0.858, 1.802, 0 } },
		},
		GearStand1_Wood = {
			{ mesh = 119275306793244, tex = "", size = { 4.004, 3.804, 1.741 }, at = { 0.229, 1.902, 0 } },
		},
		GearStand2_Cloth = {
			{ mesh = 96330471717822, tex = "", size = { 1.258, 1.227, 0.114 }, at = { 0, 3.003, -0.057 } },
		},
		GearStand2_Paint = {
			{ mesh = 120996750419083, tex = "", size = { 4.462, 4.29, 2.002 }, at = { 0, 2.145, 0 } },
		},
		GearStand2_Trim = {
			{ mesh = 82014442893208, tex = "", size = { 4.404, 2.214, 0.424 }, at = { 0, 3.469, -0.069 } },
		},
		GearStand3_Iron = {
			{ mesh = 112906352972273, tex = "", size = { 2.082, 4.69, 0.949 }, at = { 0, 2.803, -0.015 } },
		},
		GearStand3_Leather = {
			{ mesh = 86272994988136, tex = "", size = { 1.373, 2.131, 0.874 }, at = { 0, 3.554, -0.006 } },
		},
		GearStand3_Stone = {
			{ mesh = 124153385398945, tex = "", size = { 2.002, 0.458, 1.716 }, at = { 0, 0.229, 0 } },
		},
		GearStand4_Brass = {
			{ mesh = 138872523089284, tex = "", size = { 1.945, 3.699, 0.767 }, at = { 0, 2.269, -0.145 } },
		},
		GearStand4_Cushion = {
			{ mesh = 137064210605459, tex = "", size = { 4.385, 0.572, 0.495 }, at = { 0, 3.432, -0.543 } },
		},
		GearStand4_Glow = {
			{ mesh = 89007712978145, tex = "", size = { 0.629, 0.772, 0.445 }, at = { 0, 4.833, -0.169 } },
		},
		GearStand4_Goo = {
			{ mesh = 128267899410908, tex = "", size = { 0.429, 0.429, 0.086 }, at = { 0, 3.289, -0.472 } },
		},
		GearStand4_Steel = {
			{ mesh = 136159131157753, tex = "", size = { 3.534, 5.119, 2.288 }, at = { 0, 2.56, 0 } },
		},
		GearStand5_Cloth = {
			{ mesh = 108280269200708, tex = "", size = { 2.161, 0.46, 0.103 }, at = { 0, 4.302, -0.329 } },
		},
		GearStand5_Gold = {
			{ mesh = 95385380671593, tex = "", size = { 3.718, 5.434, 0.652 }, at = { 0, 3.003, -0.555 } },
		},
		GearStand5_Marble = {
			{ mesh = 103678946914758, tex = "", size = { 4.004, 5.72, 1.716 }, at = { 0, 2.86, 0 } },
		},
		HallRack1_Iron = {
			{ mesh = 96555267555318, tex = "", size = { 1.401, 0.686, 0.257 }, at = { -1.43, 5.377, 0 } },
		},
		HallRack1_Rope = {
			{ mesh = 93263898840080, tex = "", size = { 5.354, 3.306, 0.808 }, at = { 0, 3.718, 0.152 } },
		},
		HallRack1_Wood = {
			{ mesh = 130261248489323, tex = "", size = { 5.262, 6.006, 1.144 }, at = { 0, 3.003, 0 } },
		},
		HallRack2_Iron = {
			{ mesh = 96555267555318, tex = "", size = { 1.401, 0.686, 0.257 }, at = { -1.43, 5.377, 0 } },
		},
		HallRack2_Leather = {
			{ mesh = 98063405055230, tex = "", size = { 0.727, 0.558, 0.093 }, at = { 0.257, 3.84, -0.005 } },
		},
		HallRack2_Paint = {
			{ mesh = 76702355951985, tex = "", size = { 5.262, 6.006, 1.144 }, at = { 0, 3.003, 0 } },
		},
		HallRack2_Rope = {
			{ mesh = 138606183762817, tex = "", size = { 0.046, 3.306, 0.046 }, at = { 1.467, 3.718, -0.229 } },
		},
		HallRack2_Trim = {
			{ mesh = 108720027039745, tex = "", size = { 5.234, 5.734, 0.844 }, at = { 0, 2.867, 0.136 } },
		},
		HallRack2_Wood = {
			{ mesh = 91849276337246, tex = "", size = { 4.064, 4.857, 0.323 }, at = { -0.03, 2.943, -0.11 } },
		},
		HallRack3_Iron = {
			{ mesh = 77543076009885, tex = "", size = { 5.262, 5.663, 1.144 }, at = { 0, 3.175, 0 } },
		},
		HallRack3_Leather = {
			{ mesh = 98063405055230, tex = "", size = { 0.727, 0.558, 0.093 }, at = { 0.257, 3.84, -0.005 } },
		},
		HallRack3_Rope = {
			{ mesh = 138606183762817, tex = "", size = { 0.046, 3.306, 0.046 }, at = { 1.467, 3.718, -0.229 } },
		},
		HallRack3_Stone = {
			{ mesh = 103174862142399, tex = "", size = { 5.434, 0.343, 0.858 }, at = { 0, 0.172, 0.143 } },
		},
		HallRack3_Wood = {
			{ mesh = 108963341897801, tex = "", size = { 4.064, 4.857, 0.323 }, at = { -0.03, 2.943, -0.11 } },
		},
		HallRack4_Brass = {
			{ mesh = 78198492690026, tex = "", size = { 4.991, 4.015, 0.458 }, at = { -0.007, 3.083, -0.057 } },
		},
		HallRack4_Glow = {
			{ mesh = 119736197280039, tex = "", size = { 4.29, 0.034, 0.229 }, at = { 0, 5.568, 0.114 } },
		},
		HallRack4_Leather = {
			{ mesh = 98063405055230, tex = "", size = { 0.727, 0.558, 0.093 }, at = { 0.257, 3.84, -0.005 } },
		},
		HallRack4_Rope = {
			{ mesh = 138606183762817, tex = "", size = { 0.046, 3.306, 0.046 }, at = { 1.467, 3.718, -0.229 } },
		},
		HallRack4_Steel = {
			{ mesh = 80325513294223, tex = "", size = { 5.262, 6.006, 1.144 }, at = { 0, 3.003, 0 } },
		},
		HallRack4_Wood = {
			{ mesh = 108963341897801, tex = "", size = { 4.064, 4.857, 0.323 }, at = { -0.03, 2.943, -0.11 } },
		},
		HallRack5_Cloth = {
			{ mesh = 98063405055230, tex = "", size = { 0.727, 0.558, 0.093 }, at = { 0.257, 3.84, -0.005 } },
		},
		HallRack5_Gold = {
			{ mesh = 81515575951451, tex = "", size = { 5.234, 5.877, 0.844 }, at = { 0, 2.939, 0.136 } },
		},
		HallRack5_Marble = {
			{ mesh = 76702355951985, tex = "", size = { 5.262, 6.006, 1.144 }, at = { 0, 3.003, 0 } },
		},
		HallRack5_Rope = {
			{ mesh = 138606183762817, tex = "", size = { 0.046, 3.306, 0.046 }, at = { 1.467, 3.718, -0.229 } },
		},
		HallRack5_Wood = {
			{ mesh = 94061479261579, tex = "", size = { 1.264, 4.519, 0.114 }, at = { -1.43, 2.774, -0.006 } },
		},
		PunchBag1_Leather = {
			{ mesh = 78285421230873, tex = "", size = { 1.144, 2.86, 1.088 }, at = { 0, 3.575, -0.429 } },
		},
		PunchBag1_Rope = {
			{ mesh = 101835907650926, tex = "", size = { 1.23, 4.133, 3.03 }, at = { 0, 4.755, 0.501 } },
		},
		PunchBag1_Wood = {
			{ mesh = 83458849280931, tex = "", size = { 4.004, 6.864, 4.004 }, at = { 0, 3.432, 0 } },
		},
		PunchBag2_Iron = {
			{ mesh = 97126547938102, tex = "", size = { 0.858, 1.459, 0.858 }, at = { 0, 5.734, -0.429 } },
		},
		PunchBag2_Leather = {
			{ mesh = 78285421230873, tex = "", size = { 1.144, 2.86, 1.088 }, at = { 0, 3.575, -0.429 } },
		},
		PunchBag2_Paint = {
			{ mesh = 94648270592594, tex = "", size = { 4.004, 6.807, 4.004 }, at = { 0, 3.403, 0 } },
		},
		PunchBag2_Trim = {
			{ mesh = 99202688849322, tex = "", size = { 3.529, 6.637, 3.702 }, at = { 0, 3.546, 0.094 } },
		},
		PunchBag3_Iron = {
			{ mesh = 111224795376787, tex = "", size = { 3.718, 6.292, 3.861 }, at = { 0, 3.718, 0.072 } },
		},
		PunchBag3_Leather = {
			{ mesh = 78285421230873, tex = "", size = { 1.144, 2.86, 1.088 }, at = { 0, 3.575, -0.429 } },
		},
		PunchBag3_Stone = {
			{ mesh = 108577371954321, tex = "", size = { 4.118, 0.801, 4.204 }, at = { 0, 0.4, 0.043 } },
		},
		PunchBag4_Brass = {
			{ mesh = 83092563385361, tex = "", size = { 3.587, 6.276, 3.742 }, at = { 0.008, 3.367, 0.074 } },
		},
		PunchBag4_Goo = {
			{ mesh = 93547287230056, tex = "", size = { 0.114, 4.576, 0.034 }, at = { 0, 3.432, 1.539 } },
		},
		PunchBag4_Leather = {
			{ mesh = 78285421230873, tex = "", size = { 1.144, 2.86, 1.088 }, at = { 0, 3.575, -0.429 } },
		},
		PunchBag4_Steel = {
			{ mesh = 81893320469599, tex = "", size = { 4.004, 6.864, 4.004 }, at = { 0, 3.432, 0 } },
		},
		PunchBag5_Cloth = {
			{ mesh = 78285421230873, tex = "", size = { 1.144, 2.86, 1.088 }, at = { 0, 3.575, -0.429 } },
		},
		PunchBag5_Gold = {
			{ mesh = 126222627152608, tex = "", size = { 1.23, 6.077, 3.016 }, at = { 0, 3.825, 0.494 } },
		},
		PunchBag5_Marble = {
			{ mesh = 136991157601300, tex = "", size = { 4.004, 6.464, 3.575 }, at = { 0, 3.232, 0.358 } },
		},
		RestStation1_Canvas = {
			{ mesh = 132698149390246, tex = "", size = { 1.001, 0.143, 0.858 }, at = { -1.573, 1.358, 0 } },
		},
		RestStation1_Rope = {
			{ mesh = 98659331328657, tex = "", size = { 1.258, 1.476, 1.148 }, at = { 2.145, 0.978, 0 } },
		},
		RestStation1_Water = {
			{ mesh = 140267494880245, tex = "", size = { 1.001, 0.086, 0.952 }, at = { 2.145, 0.787, 0 } },
		},
		RestStation1_Wood = {
			{ mesh = 108792398634040, tex = "", size = { 5.491, 1.794, 1.197 }, at = { 0.029, 0.897, 0 } },
		},
		RestStation2_Cushion = {
			{ mesh = 119704708430951, tex = "", size = { 3.432, 0.143, 0.972 }, at = { -0.858, 1.373, -0.315 } },
		},
		RestStation2_Glass = {
			{ mesh = 135123088690489, tex = "", size = { 0.972, 1.201, 0.925 }, at = { 2.145, 2.603, 0 } },
		},
		RestStation2_Paint = {
			{ mesh = 89380307830905, tex = "", size = { 5.434, 2.574, 1.43 }, at = { 0, 1.287, -0.143 } },
		},
		RestStation2_Trim = {
			{ mesh = 122486462185965, tex = "", size = { 5.491, 3.432, 1.343 }, at = { 0.029, 1.716, -0.042 } },
		},
		RestStation2_Water = {
			{ mesh = 84813573023374, tex = "", size = { 0.887, 0.744, 0.843 }, at = { 2.145, 2.431, 0 } },
		},
		RestStation3_Cloth = {
			{ mesh = 99508965351861, tex = "", size = { 1.144, 0.915, 1.659 }, at = { -1.716, 1.888, -0.086 } },
		},
		RestStation3_Iron = {
			{ mesh = 88610695367173, tex = "", size = { 4.965, 1.962, 1.825 }, at = { 0.005, 1.153, 0 } },
		},
		RestStation3_Leather = {
			{ mesh = 101862708467536, tex = "", size = { 5.205, 0.343, 1.716 }, at = { 0, 2.259, 0 } },
		},
		RestStation3_Stone = {
			{ mesh = 122877845838666, tex = "", size = { 5.034, 0.172, 1.888 }, at = { 0, 0.086, 0 } },
		},
		RestStation3_Wood = {
			{ mesh = 123473293066725, tex = "", size = { 5.434, 0.086, 1.888 }, at = { 0, 2.045, 0 } },
		},
		RestStation4_Brass = {
			{ mesh = 124922957627155, tex = "", size = { 5.418, 0.458, 3.363 }, at = { -0.122, 2.059, 0 } },
		},
		RestStation4_Copper = {
			{ mesh = 113555885801615, tex = "", size = { 0.669, 2.121, 0.218 }, at = { -2.418, 1.633, 0 } },
		},
		RestStation4_Glass = {
			{ mesh = 94355232152236, tex = "", size = { 2.578, 0.229, 1.373 }, at = { 0.288, 1.816, -0.07 } },
		},
		RestStation4_Glow = {
			{ mesh = 122246645524976, tex = "", size = { 1.144, 0.086, 0.034 }, at = { 0, 0.572, -2.437 } },
		},
		RestStation4_Goo = {
			{ mesh = 123647128223375, tex = "", size = { 5.058, 0.229, 3.287 }, at = { 0, 1.316, 0 } },
		},
		RestStation4_Iron = {
			{ mesh = 72092748325918, tex = "", size = { 3.832, 0.229, 2.116 }, at = { 0, 0.114, 0 } },
		},
		RestStation4_Steel = {
			{ mesh = 119565763900495, tex = "", size = { 5.097, 2.231, 4.087 }, at = { 0, 1.115, -0.387 } },
		},
		RestStation4_Water = {
			{ mesh = 86578896221201, tex = "", size = { 4.44, 0.086, 2.886 }, at = { 0, 1.759, 0 } },
		},
		RestStation5_Cushion = {
			{ mesh = 95844566866589, tex = "", size = { 2.402, 0.172, 2.402 }, at = { 0, 0.944, 0 } },
		},
		RestStation5_Glass = {
			{ mesh = 129937171780109, tex = "", size = { 2.574, 4.504, 2.574 }, at = { 0, 3.039, 0 } },
		},
		RestStation5_Glow = {
			{ mesh = 111213643921909, tex = "", size = { 5.348, 1.544, 0.594 }, at = { 0, 3.289, 0 } },
		},
		RestStation5_Gold = {
			{ mesh = 118899772678003, tex = "", size = { 5.491, 5.448, 3.575 }, at = { 0, 2.996, 0 } },
		},
		RestStation5_Marble = {
			{ mesh = 139685003498886, tex = "", size = { 5.548, 2.946, 3.432 }, at = { 0, 1.473, 0 } },
		},
		StrengthRig1_Rope = {
			{ mesh = 88555904614889, tex = "", size = { 5.039, 0.666, 0.463 }, at = { 0, 2.461, 0 } },
		},
		StrengthRig1_Stone = {
			{ mesh = 84445414694890, tex = "", size = { 6.076, 3.132, 2.203 }, at = { 0.012, 1.566, -0.691 } },
		},
		StrengthRig1_Wood = {
			{ mesh = 99978675360151, tex = "", size = { 6.006, 2.887, 2.86 }, at = { 0, 1.443, 0 } },
		},
		StrengthRig2_Iron = {
			{ mesh = 86951523715030, tex = "", size = { 6.006, 1.714, 0.229 }, at = { 0, 2.474, -0.458 } },
		},
		StrengthRig2_Paint = {
			{ mesh = 117616840944605, tex = "", size = { 5.148, 3.89, 3.146 }, at = { 0, 1.945, 0.143 } },
		},
		StrengthRig2_Trim = {
			{ mesh = 116578472911264, tex = "", size = { 5.119, 3.332, 1.301 }, at = { 0, 2.467, -0.379 } },
		},
		StrengthRig3_Iron = {
			{ mesh = 75315360100699, tex = "", size = { 5.977, 2.517, 2.288 }, at = { 0, 1.602, 0 } },
		},
		StrengthRig3_Stone = {
			{ mesh = 85674356525564, tex = "", size = { 6.349, 0.343, 2.574 }, at = { 0, 0.172, 0 } },
		},
		StrengthRig4_Brass = {
			{ mesh = 89426425621737, tex = "", size = { 5.148, 4.118, 3.557 }, at = { 0, 2.231, 0.291 } },
		},
		StrengthRig4_Cushion = {
			{ mesh = 137947362269464, tex = "", size = { 0.915, 0.286, 3.146 }, at = { 0, 1.344, -0.143 } },
		},
		StrengthRig4_Goo = {
			{ mesh = 75978866541445, tex = "", size = { 3.26, 2.288, 0.034 }, at = { 0, 2.288, 0.995 } },
		},
		StrengthRig4_Iron = {
			{ mesh = 123597679914475, tex = "", size = { 4.862, 0.972, 0.972 }, at = { 0, 3.146, 0.887 } },
		},
		StrengthRig4_Steel = {
			{ mesh = 109349336961607, tex = "", size = { 6.006, 4.118, 3.718 }, at = { 0, 2.059, 0.286 } },
		},
		StrengthRig5_Gold = {
			{ mesh = 78625444688334, tex = "", size = { 5.72, 6.078, 1.999 }, at = { 0, 3.067, -0.659 } },
		},
		StrengthRig5_Goo = {
			{ mesh = 75057742314574, tex = "", size = { 0.572, 0.572, 0.1 }, at = { 0, 0.4, -1.594 } },
		},
		StrengthRig5_Marble = {
			{ mesh = 128844234805985, tex = "", size = { 5.72, 6.292, 3.146 }, at = { 0, 3.146, 0 } },
		},
		TrainDummy1_Canvas = {
			{ mesh = 98845890073661, tex = "", size = { 0.858, 1.173, 0.801 }, at = { 0, 4.876, 0 } },
		},
		TrainDummy1_Red = {
			{ mesh = 115571785868026, tex = "", size = { 0.801, 0.801, 0.2 }, at = { 0, 3.203, -0.501 } },
		},
		TrainDummy1_Rope = {
			{ mesh = 93150610980419, tex = "", size = { 3.518, 2.671, 0.811 }, at = { 0, 3.915, 0 } },
		},
		TrainDummy1_Straw = {
			{ mesh = 122010532037342, tex = "", size = { 4.576, 1.945, 0.972 }, at = { 0, 3.203, 0 } },
		},
		TrainDummy1_White = {
			{ mesh = 95808232973535, tex = "", size = { 0.641, 0.641, 0.086 }, at = { 0, 3.203, -0.529 } },
		},
		TrainDummy1_Wood = {
			{ mesh = 99499807182764, tex = "", size = { 2.86, 4.29, 2.86 }, at = { 0, 2.145, 0 } },
		},
		TrainDummy2_Cushion = {
			{ mesh = 78084920593526, tex = "", size = { 4.564, 2.974, 0.961 }, at = { 0, 3.718, 0 } },
		},
		TrainDummy2_Paint = {
			{ mesh = 112694052760334, tex = "", size = { 4.004, 4.29, 2.402 }, at = { 0, 2.145, 0 } },
		},
		TrainDummy2_Red = {
			{ mesh = 115571785868026, tex = "", size = { 0.801, 0.801, 0.2 }, at = { 0, 3.203, -0.501 } },
		},
		TrainDummy2_Trim = {
			{ mesh = 115756867311783, tex = "", size = { 2.545, 5.334, 2.545 }, at = { 0, 2.71, 0 } },
		},
		TrainDummy2_White = {
			{ mesh = 95808232973535, tex = "", size = { 0.641, 0.641, 0.086 }, at = { 0, 3.203, -0.529 } },
		},
		TrainDummy3_Clay = {
			{ mesh = 114272460766523, tex = "", size = { 1.716, 1.201, 1.716 }, at = { 0, 0.601, 0 } },
		},
		TrainDummy3_Iron = {
			{ mesh = 124051678515357, tex = "", size = { 4.605, 3.947, 0.915 }, at = { 0, 3.403, 0 } },
		},
		TrainDummy3_Leather = {
			{ mesh = 72339185568105, tex = "", size = { 0.762, 0.801, 0.724 }, at = { 0, 4.69, 0 } },
		},
		TrainDummy3_Red = {
			{ mesh = 110051015398299, tex = "", size = { 0.801, 0.801, 0.2 }, at = { 0, 3.146, -0.415 } },
		},
		TrainDummy3_Stone = {
			{ mesh = 103022942652358, tex = "", size = { 1.888, 0.229, 1.888 }, at = { 0, 1.316, 0 } },
		},
		TrainDummy3_White = {
			{ mesh = 114822013418716, tex = "", size = { 0.641, 0.641, 0.086 }, at = { 0, 3.146, -0.443 } },
		},
		TrainDummy3_Wood = {
			{ mesh = 117080947361119, tex = "", size = { 4.462, 1.602, 0.515 }, at = { 0, 3.203, -0.057 } },
		},
		TrainDummy4_Brass = {
			{ mesh = 122649164949613, tex = "", size = { 3.165, 5.177, 1.721 }, at = { 0, 2.789, 0 } },
		},
		TrainDummy4_Glow = {
			{ mesh = 112688426763897, tex = "", size = { 0.515, 0.114, 0.034 }, at = { 0, 4.69, -0.346 } },
		},
		TrainDummy4_Red = {
			{ mesh = 139630916147789, tex = "", size = { 0.801, 0.801, 0.2 }, at = { 0, 3.146, -0.472 } },
		},
		TrainDummy4_Steel = {
			{ mesh = 134526432676959, tex = "", size = { 4.69, 5.034, 2.288 }, at = { 0, 2.517, 0 } },
		},
		TrainDummy4_White = {
			{ mesh = 75301767323284, tex = "", size = { 0.641, 0.641, 0.086 }, at = { 0, 3.146, -0.5 } },
		},
		TrainDummy5_Gold = {
			{ mesh = 134086401240844, tex = "", size = { 4.004, 5.248, 2.717 }, at = { 0, 2.81, 0 } },
		},
		TrainDummy5_Goo = {
			{ mesh = 83241976734155, tex = "", size = { 0.315, 0.315, 0.315 }, at = { 0, 2.517, -0.372 } },
		},
		TrainDummy5_Marble = {
			{ mesh = 119225313558899, tex = "", size = { 4.633, 5.062, 2.574 }, at = { 0, 2.531, 0 } },
		},
		TrainDummy5_Red = {
			{ mesh = 115571785868026, tex = "", size = { 0.801, 0.801, 0.2 }, at = { 0, 3.203, -0.501 } },
		},
		TrainDummy5_White = {
			{ mesh = 95808232973535, tex = "", size = { 0.641, 0.641, 0.086 }, at = { 0, 3.203, -0.529 } },
		},
		BaitShed1_Canvas = {
			{ mesh = 104603105109049, tex = "", size = { 5.434, 0.709, 1.605 }, at = { -1.359, 5.348, -4.505 } },
		},
		BaitShed1_Clay = {
			{ mesh = 86609858183366, tex = "", size = { 1.745, 0.572, 0.059 }, at = { -1.559, 6.235, -3.818 } },
		},
		BaitShed1_Rope = {
			{ mesh = 95835234348916, tex = "", size = { 5.823, 4.334, 8.653 }, at = { 0, 8.709, 0 } },
		},
		BaitShed1_Straw = {
			{ mesh = 119482808582214, tex = "", size = { 9.438, 4.183, 8.58 }, at = { 0, 8.824, 0 } },
		},
		BaitShed1_Wood = {
			{ mesh = 75278138151833, tex = "", size = { 8.976, 9.867, 8.837 }, at = { 0, 4.933, -0.472 } },
		},
		BaitShed2_Cloth = {
			{ mesh = 86609858183366, tex = "", size = { 1.745, 0.572, 0.059 }, at = { -1.559, 6.235, -3.818 } },
		},
		BaitShed2_Paint = {
			{ mesh = 112282809269417, tex = "", size = { 8.58, 10.01, 7.436 }, at = { 0, 5.005, 0 } },
		},
		BaitShed2_Tiles = {
			{ mesh = 126347815565648, tex = "", size = { 9.152, 3.419, 8.294 }, at = { 0, 8.529, 0 } },
		},
		BaitShed2_Trim = {
			{ mesh = 94476323373031, tex = "", size = { 9.438, 10.555, 9.836 }, at = { 0, 5.278, -0.389 } },
		},
		BaitShed2_Wood = {
			{ mesh = 106162209178652, tex = "", size = { 8.294, 6.149, 7.15 }, at = { 0, 3.075, 0 } },
		},
		BaitShed3_Cloth = {
			{ mesh = 104603105109049, tex = "", size = { 5.434, 0.709, 1.605 }, at = { -1.359, 5.348, -4.505 } },
		},
		BaitShed3_Iron = {
			{ mesh = 115776792319847, tex = "", size = { 4.696, 4.519, 1.922 }, at = { -0.546, 3.175, -2.82 } },
		},
		BaitShed3_Steel = {
			{ mesh = 86609858183366, tex = "", size = { 1.745, 0.572, 0.059 }, at = { -1.559, 6.235, -3.818 } },
		},
		BaitShed3_Stone = {
			{ mesh = 126809271009635, tex = "", size = { 8.637, 11.898, 8.637 }, at = { 0, 5.949, -0.572 } },
		},
		BaitShed3_Tiles = {
			{ mesh = 140528757879831, tex = "", size = { 9.438, 4.484, 8.294 }, at = { 0, 8.996, 0 } },
		},
		BaitShed3_Wood = {
			{ mesh = 84262966624524, tex = "", size = { 7.079, 6.95, 4.061 }, at = { 0.536, 3.475, -3.175 } },
		},
		BaitShed4_Brass = {
			{ mesh = 123156372589645, tex = "", size = { 8.609, 5.802, 7.836 }, at = { 0, 3.691, 0 } },
		},
		BaitShed4_Copper = {
			{ mesh = 87336685352150, tex = "", size = { 0.686, 3.003, 0.594 }, at = { 3.432, 10.082, 2.574 } },
		},
		BaitShed4_Glass = {
			{ mesh = 104603105109049, tex = "", size = { 5.434, 0.709, 1.605 }, at = { -1.359, 5.348, -4.505 } },
		},
		BaitShed4_Glow = {
			{ mesh = 84165151097559, tex = "", size = { 2.288, 0.143, 0.034 }, at = { 2.788, 6.635, -3.747 } },
		},
		BaitShed4_Goo = {
			{ mesh = 121300298121077, tex = "", size = { 3.649, 4.848, 7.137 }, at = { -2.511, 4.097, -0.279 } },
		},
		BaitShed4_Steel = {
			{ mesh = 108714442603441, tex = "", size = { 9.152, 10.208, 9.181 }, at = { 0, 5.104, -0.3 } },
		},
		BaitShed5_Egg2 = {
			{ mesh = 104603105109049, tex = "", size = { 5.434, 0.709, 1.605 }, at = { -1.359, 5.348, -4.505 } },
		},
		BaitShed5_Glass = {
			{ mesh = 101137198706950, tex = "", size = { 9.152, 3.747, 8.866 }, at = { 0, 8.88, 0 } },
		},
		BaitShed5_Gold = {
			{ mesh = 118550115620975, tex = "", size = { 9.785, 11.068, 9.409 }, at = { 0, 5.534, -0.186 } },
		},
		BaitShed5_Marble = {
			{ mesh = 97840265532228, tex = "", size = { 9.266, 10.582, 8.122 }, at = { 0, 5.291, 0 } },
		},
		BaitShed5_Wood = {
			{ mesh = 78516942314790, tex = "", size = { 0.114, 6.006, 2.288 }, at = { 1.659, 3.146, -2.288 } },
		},
		BoatRepair1_Bark = {
			{ mesh = 100418360704600, tex = "", size = { 0.458, 0.223, 1.13 }, at = { -3.718, 0.172, -2.71 } },
		},
		BoatRepair1_Clay = {
			{ mesh = 86232040117076, tex = "", size = { 0.744, 0.944, 0.744 }, at = { 4.004, 0.472, -2.288 } },
		},
		BoatRepair1_Red = {
			{ mesh = 130034147175252, tex = "", size = { 0.658, 0.043, 0.658 }, at = { 4.004, 0.508, -2.288 } },
		},
		BoatRepair1_Rope = {
			{ mesh = 76715126896872, tex = "", size = { 4.29, 1.683, 3.867 }, at = { 0, 2.643, 0 } },
		},
		BoatRepair1_Wood = {
			{ mesh = 77947891087643, tex = "", size = { 10.296, 3.556, 3.792 }, at = { 0, 1.74, 0 } },
		},
		BoatRepair2_Bark = {
			{ mesh = 100418360704600, tex = "", size = { 0.458, 0.223, 1.13 }, at = { -3.718, 0.172, -2.71 } },
		},
		BoatRepair2_Egg2 = {
			{ mesh = 122468082133128, tex = "", size = { 10.296, 1.788, 3.718 }, at = { 0, 2.696, 0 } },
		},
		BoatRepair2_Paint = {
			{ mesh = 98119487454773, tex = "", size = { 5.777, 1.84, 3.792 }, at = { 0, 0.882, 0 } },
		},
		BoatRepair2_Red = {
			{ mesh = 130034147175252, tex = "", size = { 0.658, 0.043, 0.658 }, at = { 4.004, 0.508, -2.288 } },
		},
		BoatRepair2_Trim = {
			{ mesh = 119174126469429, tex = "", size = { 9.152, 3.739, 4.593 }, at = { 0, 1.87, -0.363 } },
		},
		BoatRepair3_Bark = {
			{ mesh = 100418360704600, tex = "", size = { 0.458, 0.223, 1.13 }, at = { -3.718, 0.172, -2.71 } },
		},
		BoatRepair3_Iron = {
			{ mesh = 117178870894154, tex = "", size = { 9.152, 3.556, 4.593 }, at = { 0, 1.74, -0.363 } },
		},
		BoatRepair3_Red = {
			{ mesh = 130034147175252, tex = "", size = { 0.658, 0.043, 0.658 }, at = { 4.004, 0.508, -2.288 } },
		},
		BoatRepair3_Stone = {
			{ mesh = 94030615820847, tex = "", size = { 6.006, 0.229, 4.118 }, at = { 0, 0.114, 0 } },
		},
		BoatRepair3_Wood = {
			{ mesh = 79222029988412, tex = "", size = { 10.296, 1.534, 3.718 }, at = { 0, 2.569, 0 } },
		},
		BoatRepair4_Bark = {
			{ mesh = 88171589376979, tex = "", size = { 0.103, 0.109, 1.001 }, at = { -3.713, 0.114, -2.646 } },
		},
		BoatRepair4_Brass = {
			{ mesh = 110160358147560, tex = "", size = { 7.866, 3.604, 4.593 }, at = { 0.443, 1.802, -0.363 } },
		},
		BoatRepair4_Goo = {
			{ mesh = 123513601434722, tex = "", size = { 9.152, 3.411, 2.717 }, at = { 0, 2.191, -1.258 } },
		},
		BoatRepair4_Iron = {
			{ mesh = 123439301988903, tex = "", size = { 0.458, 0.223, 0.257 }, at = { -3.718, 0.172, -3.146 } },
		},
		BoatRepair4_Steel = {
			{ mesh = 124437039834913, tex = "", size = { 10.296, 3.754, 3.792 }, at = { 0, 1.839, 0 } },
		},
		BoatRepair5_Bark = {
			{ mesh = 88171589376979, tex = "", size = { 0.103, 0.109, 1.001 }, at = { -3.713, 0.114, -2.646 } },
		},
		BoatRepair5_Gold = {
			{ mesh = 100055254097441, tex = "", size = { 10.281, 4.176, 4.593 }, at = { -0.565, 2.088, -0.363 } },
		},
		BoatRepair5_Iron = {
			{ mesh = 123439301988903, tex = "", size = { 0.458, 0.223, 0.257 }, at = { -3.718, 0.172, -3.146 } },
		},
		BoatRepair5_Marble = {
			{ mesh = 126872202625578, tex = "", size = { 10.296, 3.373, 3.792 }, at = { 0, 1.649, 0 } },
		},
		BoatRepair5_Red = {
			{ mesh = 130034147175252, tex = "", size = { 0.658, 0.043, 0.658 }, at = { 4.004, 0.508, -2.288 } },
		},
		Bollard1_Rope = {
			{ mesh = 93289381870242, tex = "", size = { 1.562, 1.859, 1.542 }, at = { 0.152, 0.901, -0.172 } },
		},
		Bollard1_Wood = {
			{ mesh = 82693192133194, tex = "", size = { 0.972, 2.174, 0.972 }, at = { 0, 1.087, 0 } },
		},
		Bollard2_Paint = {
			{ mesh = 114255689389580, tex = "", size = { 1.144, 2.116, 1.088 }, at = { 0, 1.058, 0 } },
		},
		Bollard2_Rope = {
			{ mesh = 84293667395170, tex = "", size = { 1.501, 0.786, 1.229 }, at = { 0.193, 0.379, -0.084 } },
		},
		Bollard2_Trim = {
			{ mesh = 85777454945912, tex = "", size = { 1.287, 1.745, 1.224 }, at = { 0, 0.915, 0 } },
		},
		Bollard3_Iron = {
			{ mesh = 130707508603180, tex = "", size = { 1.373, 1.83, 1.306 }, at = { 0, 1.201, 0 } },
		},
		Bollard3_Rope = {
			{ mesh = 79063163621910, tex = "", size = { 1.429, 1.015, 1.161 }, at = { 0.228, 0.722, -0.118 } },
		},
		Bollard3_Stone = {
			{ mesh = 72692296183000, tex = "", size = { 1.602, 0.286, 1.602 }, at = { 0, 0.143, 0 } },
		},
		Bollard4_Brass = {
			{ mesh = 104138446010150, tex = "", size = { 1.716, 1.945, 1.716 }, at = { 0, 1.144, 0 } },
		},
		Bollard4_Goo = {
			{ mesh = 115288554070203, tex = "", size = { 1.001, 0.114, 1.001 }, at = { 0, 0.858, 0 } },
		},
		Bollard4_Rope = {
			{ mesh = 126795655232928, tex = "", size = { 1.505, 1.416, 1.386 }, at = { 0.181, 0.694, -0.149 } },
		},
		Bollard4_Steel = {
			{ mesh = 92783019339866, tex = "", size = { 1.602, 1.773, 1.602 }, at = { 0, 0.887, 0 } },
		},
		Bollard5_Gold = {
			{ mesh = 128227752529755, tex = "", size = { 1.613, 2.122, 1.613 }, at = { 0, 1.17, 0 } },
		},
		Bollard5_Marble = {
			{ mesh = 111066620383630, tex = "", size = { 1.487, 1.716, 1.487 }, at = { 0, 0.858, 0 } },
		},
		Bollard5_Rope = {
			{ mesh = 113191413323752, tex = "", size = { 1.492, 0.901, 1.312 }, at = { 0.189, 0.436, -0.126 } },
		},
		CrateStack1_Rope = {
			{ mesh = 138644397761036, tex = "", size = { 5.228, 2.86, 1.909 }, at = { 0.017, 1.813, -0.004 } },
		},
		CrateStack1_Wood = {
			{ mesh = 89971034535975, tex = "", size = { 5.148, 3.518, 2.002 }, at = { 0, 1.759, 0 } },
		},
		CrateStack2_Paint = {
			{ mesh = 130034885031794, tex = "", size = { 4.147, 3.289, 1.827 }, at = { -0.5, 1.873, 0 } },
		},
		CrateStack2_Trim = {
			{ mesh = 91990617331378, tex = "", size = { 5.161, 2.746, 1.9 }, at = { -0.017, 1.87, 0 } },
		},
		CrateStack2_Wood = {
			{ mesh = 93139540825462, tex = "", size = { 4.862, 2.717, 2.002 }, at = { 0.143, 1.359, 0 } },
		},
		CrateStack3_Iron = {
			{ mesh = 130832337876755, tex = "", size = { 5.161, 2.86, 1.908 }, at = { -0.017, 1.813, -0.004 } },
		},
		CrateStack3_Wood = {
			{ mesh = 105760586125852, tex = "", size = { 5.148, 3.518, 2.002 }, at = { 0, 1.759, 0 } },
		},
		CrateStack4_Brass = {
			{ mesh = 86182787136613, tex = "", size = { 5.188, 2.746, 1.9 }, at = { -0.003, 1.87, 0 } },
		},
		CrateStack4_Glow = {
			{ mesh = 121795552312989, tex = "", size = { 0.286, 0.114, 0.079 }, at = { -0.429, 2.86, -0.801 } },
		},
		CrateStack4_Goo = {
			{ mesh = 140202023385625, tex = "", size = { 4.16, 1.502, 0.838 }, at = { -0.208, 2.138, -0.476 } },
		},
		CrateStack4_Steel = {
			{ mesh = 111603804905981, tex = "", size = { 5.148, 3.518, 1.827 }, at = { 0, 1.759, 0 } },
		},
		CrateStack4_Wood = {
			{ mesh = 87647294156766, tex = "", size = { 4.004, 0.229, 2.002 }, at = { -0.286, 0.114, 0 } },
		},
		CrateStack5_Gold = {
			{ mesh = 85224832688001, tex = "", size = { 4.676, 3.017, 1.802 }, at = { 0.064, 1.737, -0.014 } },
		},
		CrateStack5_Marble = {
			{ mesh = 127701175413671, tex = "", size = { 5.148, 3.489, 2.002 }, at = { 0, 1.745, 0 } },
		},
		DockLamp1_Glow = {
			{ mesh = 84565455198819, tex = "", size = { 0.343, 0.343, 0.343 }, at = { 1.087, 7.007, 0 } },
		},
		DockLamp1_Iron = {
			{ mesh = 91554936964090, tex = "", size = { 0.686, 1.444, 0.686 }, at = { 1.087, 7.243, 0 } },
		},
		DockLamp1_Rope = {
			{ mesh = 100391365141257, tex = "", size = { 0.578, 0.092, 0.5 }, at = { 0, 5.72, 0 } },
		},
		DockLamp1_Wood = {
			{ mesh = 77253768817816, tex = "", size = { 1.659, 7.236, 1.144 }, at = { 0.257, 3.618, 0 } },
		},
		DockLamp2_Glass = {
			{ mesh = 97427060926403, tex = "", size = { 0.684, 0.629, 0.684 }, at = { 0, 7.894, 0 } },
		},
		DockLamp2_Glow = {
			{ mesh = 94448390256177, tex = "", size = { 0.446, 0.446, 0.446 }, at = { 0, 7.836, 0 } },
		},
		DockLamp2_Paint = {
			{ mesh = 132167824589617, tex = "", size = { 1.254, 7.436, 1.03 }, at = { 0, 3.718, 0 } },
		},
		DockLamp2_Trim = {
			{ mesh = 116449489076135, tex = "", size = { 1.144, 8.151, 1.144 }, at = { 0, 4.633, 0 } },
		},
		DockLamp3_Glass = {
			{ mesh = 108257739475960, tex = "", size = { 0.579, 0.858, 0.579 }, at = { 1.03, 7.15, 0 } },
		},
		DockLamp3_Glow = {
			{ mesh = 126311631044195, tex = "", size = { 0.378, 0.378, 0.378 }, at = { 1.03, 7.093, 0 } },
		},
		DockLamp3_Iron = {
			{ mesh = 71560425426557, tex = "", size = { 1.802, 7.508, 0.801 }, at = { 0.5, 4.326, 0 } },
		},
		DockLamp3_Stone = {
			{ mesh = 118274401434365, tex = "", size = { 1.144, 0.572, 1.144 }, at = { 0, 0.286, 0 } },
		},
		DockLamp4_Brass = {
			{ mesh = 105687430170061, tex = "", size = { 0.446, 0.103, 0.446 }, at = { 0, 6.864, 0 } },
		},
		DockLamp4_Copper = {
			{ mesh = 77735503916989, tex = "", size = { 0.915, 0.343, 0.87 }, at = { 0.858, 8.18, 0 } },
		},
		DockLamp4_Glass = {
			{ mesh = 134004807218762, tex = "", size = { 0.801, 0.715, 0.762 }, at = { 0.858, 7.651, 0 } },
		},
		DockLamp4_Glow = {
			{ mesh = 129392210233707, tex = "", size = { 0.458, 0.458, 0.458 }, at = { 0.858, 7.665, 0 } },
		},
		DockLamp4_Goo = {
			{ mesh = 84218710769438, tex = "", size = { 1.323, 6.106, 0.816 }, at = { 0.626, 4.626, 0 } },
		},
		DockLamp4_Steel = {
			{ mesh = 109371686970447, tex = "", size = { 1.462, 7.786, 1.144 }, at = { 0.159, 3.893, 0 } },
		},
		DockLamp5_Glow = {
			{ mesh = 114107200129362, tex = "", size = { 0.762, 0.801, 0.724 }, at = { 0, 7.951, 0 } },
		},
		DockLamp5_Gold = {
			{ mesh = 102709663602256, tex = "", size = { 1.373, 8.194, 1.373 }, at = { 0, 4.655, 0 } },
		},
		DockLamp5_Marble = {
			{ mesh = 109755993809569, tex = "", size = { 1.258, 7.207, 1.258 }, at = { 0, 3.604, 0 } },
		},
		FishCounter1_Bark = {
			{ mesh = 93876577386566, tex = "", size = { 1.43, 0.143, 1.03 }, at = { 1.001, 2.774, -0.143 } },
		},
		FishCounter1_Clay = {
			{ mesh = 81288280647457, tex = "", size = { 3.135, 0.232, 0.705 }, at = { -0.32, 2.881, -0.003 } },
		},
		FishCounter1_Cloud = {
			{ mesh = 103256596595929, tex = "", size = { 2.059, 0.243, 1.03 }, at = { -1.144, 2.896, 0 } },
		},
		FishCounter1_Rope = {
			{ mesh = 97060123014611, tex = "", size = { 4.278, 1.553, 1.336 }, at = { -0.338, 0.98, -0.296 } },
		},
		FishCounter1_Steel = {
			{ mesh = 123068175524512, tex = "", size = { 0.572, 0.034, 0.072 }, at = { 1.43, 2.817, 0 } },
		},
		FishCounter1_Wood = {
			{ mesh = 113315707512040, tex = "", size = { 5.148, 2.895, 2.016 }, at = { 0, 1.441, -0.007 } },
		},
		FishCounter2_Bark = {
			{ mesh = 93876577386566, tex = "", size = { 1.43, 0.143, 1.03 }, at = { 1.001, 2.774, -0.143 } },
		},
		FishCounter2_Brass = {
			{ mesh = 88761186321535, tex = "", size = { 1.544, 0.286, 0.057 }, at = { -0.715, 1.43, -0.958 } },
		},
		FishCounter2_Clay = {
			{ mesh = 90093567276849, tex = "", size = { 0.675, 0.103, 0.168 }, at = { 0.909, 2.817, -0.257 } },
		},
		FishCounter2_Cloth = {
			{ mesh = 77684675481567, tex = "", size = { 1.535, 0.103, 0.705 }, at = { -1.12, 2.946, -0.003 } },
		},
		FishCounter2_Cloud = {
			{ mesh = 103256596595929, tex = "", size = { 2.059, 0.243, 1.03 }, at = { -1.144, 2.896, 0 } },
		},
		FishCounter2_Paint = {
			{ mesh = 86263674670207, tex = "", size = { 5.048, 2.574, 1.83 }, at = { -0.05, 1.287, 0 } },
		},
		FishCounter2_Steel = {
			{ mesh = 123068175524512, tex = "", size = { 0.572, 0.034, 0.072 }, at = { 1.43, 2.817, 0 } },
		},
		FishCounter2_Trim = {
			{ mesh = 89120459829370, tex = "", size = { 5.148, 2.686, 2.002 }, at = { 0, 1.546, 0 } },
		},
		FishCounter3_Bark = {
			{ mesh = 93876577386566, tex = "", size = { 1.43, 0.143, 1.03 }, at = { 1.001, 2.774, -0.143 } },
		},
		FishCounter3_Clay = {
			{ mesh = 90093567276849, tex = "", size = { 0.675, 0.103, 0.168 }, at = { 0.909, 2.817, -0.257 } },
		},
		FishCounter3_Cloud = {
			{ mesh = 103256596595929, tex = "", size = { 2.059, 0.243, 1.03 }, at = { -1.144, 2.896, 0 } },
		},
		FishCounter3_Iron = {
			{ mesh = 100405902620577, tex = "", size = { 4.776, 2.574, 1.922 }, at = { 0, 1.287, 0 } },
		},
		FishCounter3_Steel = {
			{ mesh = 95080128656177, tex = "", size = { 4.004, 0.295, 1.201 }, at = { -0.286, 2.85, 0 } },
		},
		FishCounter3_Stone = {
			{ mesh = 116154528520223, tex = "", size = { 5.148, 0.114, 2.002 }, at = { 0, 2.66, 0 } },
		},
		FishCounter3_Wood = {
			{ mesh = 137838659075955, tex = "", size = { 4.104, 1.001, 1.43 }, at = { -0.236, 0.501, 0 } },
		},
		FishCounter4_Bark = {
			{ mesh = 104767910517880, tex = "", size = { 0.286, 0.057, 0.086 }, at = { 1.087, 2.817, 0 } },
		},
		FishCounter4_Brass = {
			{ mesh = 130096651138436, tex = "", size = { 1.029, 2.631, 1.029 }, at = { 1.287, 1.519, -0.143 } },
		},
		FishCounter4_Clay = {
			{ mesh = 81288280647457, tex = "", size = { 3.135, 0.232, 0.705 }, at = { -0.32, 2.881, -0.003 } },
		},
		FishCounter4_Cloud = {
			{ mesh = 103256596595929, tex = "", size = { 2.059, 0.243, 1.03 }, at = { -1.144, 2.896, 0 } },
		},
		FishCounter4_Copper = {
			{ mesh = 85057106232728, tex = "", size = { 0.577, 2.121, 0.143 }, at = { 2.29, 1.347, -0.286 } },
		},
		FishCounter4_Glass = {
			{ mesh = 131695169740675, tex = "", size = { 2.86, 0.086, 1.43 }, at = { -0.858, 2.731, 0 } },
		},
		FishCounter4_Goo = {
			{ mesh = 85279999849519, tex = "", size = { 3.289, 2.331, 1.979 }, at = { -1.072, 3.125, 0.069 } },
		},
		FishCounter4_Steel = {
			{ mesh = 73564261297357, tex = "", size = { 5.165, 3.947, 2.002 }, at = { -0.009, 1.973, 0 } },
		},
		FishCounter4_Wood = {
			{ mesh = 86590689260859, tex = "", size = { 1.43, 0.086, 1.03 }, at = { 1.001, 2.746, -0.143 } },
		},
		FishCounter5_Bark = {
			{ mesh = 93876577386566, tex = "", size = { 1.43, 0.143, 1.03 }, at = { 1.001, 2.774, -0.143 } },
		},
		FishCounter5_Clay = {
			{ mesh = 90093567276849, tex = "", size = { 0.675, 0.103, 0.168 }, at = { 0.909, 2.817, -0.257 } },
		},
		FishCounter5_Cloud = {
			{ mesh = 103256596595929, tex = "", size = { 2.059, 0.243, 1.03 }, at = { -1.144, 2.896, 0 } },
		},
		FishCounter5_Glow = {
			{ mesh = 119423092648897, tex = "", size = { 0.4, 0.4, 0.4 }, at = { -2.431, 4.147, 0.858 } },
		},
		FishCounter5_Gold = {
			{ mesh = 74597432397417, tex = "", size = { 5.148, 4.004, 1.965 }, at = { 0, 2.002, -0.053 } },
		},
		FishCounter5_Marble = {
			{ mesh = 119903488359992, tex = "", size = { 5.148, 2.717, 2.002 }, at = { 0, 1.359, 0 } },
		},
		FishCounter5_Steel = {
			{ mesh = 123068175524512, tex = "", size = { 0.572, 0.034, 0.072 }, at = { 1.43, 2.817, 0 } },
		},
		NetDryRack1_Clay = {
			{ mesh = 87239131462322, tex = "", size = { 7.022, 0.315, 0.236 }, at = { -0.343, 2.86, -0.506 } },
		},
		NetDryRack1_Rope = {
			{ mesh = 82594592225500, tex = "", size = { 8.5, 3.558, 0.792 }, at = { 0, 4.619, -0.15 } },
		},
		NetDryRack1_Wood = {
			{ mesh = 78297607526459, tex = "", size = { 9.152, 7.173, 1.144 }, at = { 0, 3.587, 0 } },
		},
		NetDryRack2_Paint = {
			{ mesh = 71718452716611, tex = "", size = { 8.58, 7.007, 1.256 }, at = { 0, 3.503, 0 } },
		},
		NetDryRack2_Red = {
			{ mesh = 123475821862175, tex = "", size = { 6.12, 0.315, 0.236 }, at = { -0.365, 2.86, -0.506 } },
		},
		NetDryRack2_Rope = {
			{ mesh = 113197722312425, tex = "", size = { 6.618, 3.558, 0.08 }, at = { 0, 4.619, -0.506 } },
		},
		NetDryRack2_Trim = {
			{ mesh = 122284616438744, tex = "", size = { 8.58, 7.322, 0.572 }, at = { 0, 3.661, 0 } },
		},
		NetDryRack3_Iron = {
			{ mesh = 109920326241186, tex = "", size = { 9.152, 6.621, 0.292 }, at = { 0, 3.997, 0 } },
		},
		NetDryRack3_Rope = {
			{ mesh = 140437876401235, tex = "", size = { 7.476, 3.558, 0.08 }, at = { 0, 4.619, -0.506 } },
		},
		NetDryRack3_Stone = {
			{ mesh = 83613774377002, tex = "", size = { 8.866, 0.686, 1.144 }, at = { 0, 0.343, 0 } },
		},
		NetDryRack3_Wood = {
			{ mesh = 87239131462322, tex = "", size = { 7.022, 0.315, 0.236 }, at = { -0.343, 2.86, -0.506 } },
		},
		NetDryRack4_Brass = {
			{ mesh = 134739789823448, tex = "", size = { 8.828, 0.286, 0.4 }, at = { 0, 6.578, 0 } },
		},
		NetDryRack4_Copper = {
			{ mesh = 138232079820882, tex = "", size = { 6.332, 3.558, 0.08 }, at = { 0, 4.619, -0.506 } },
		},
		NetDryRack4_Glow = {
			{ mesh = 114823453386637, tex = "", size = { 8.008, 0.057, 0.034 }, at = { 0, 6.578, -0.129 } },
		},
		NetDryRack4_Goo = {
			{ mesh = 77985524516193, tex = "", size = { 7.522, 2.86, 0.481 }, at = { 0, 3.718, -0.384 } },
		},
		NetDryRack4_Steel = {
			{ mesh = 124838127368034, tex = "", size = { 8.58, 7.007, 1.343 }, at = { 0, 3.503, 0 } },
		},
		NetDryRack5_Egg2 = {
			{ mesh = 140437876401235, tex = "", size = { 7.476, 3.558, 0.08 }, at = { 0, 4.619, -0.506 } },
		},
		NetDryRack5_Gold = {
			{ mesh = 102693386062264, tex = "", size = { 9.152, 6.807, 1.025 }, at = { 0, 3.747, -0.112 } },
		},
		NetDryRack5_Marble = {
			{ mesh = 81761513341451, tex = "", size = { 9.438, 6.921, 0.87 }, at = { 0, 3.461, 0 } },
		},
		OarRack1_Bark = {
			{ mesh = 122878309698249, tex = "", size = { 3.001, 5.007, 0.187 }, at = { 0, 2.788, 0.019 } },
		},
		OarRack1_Rope = {
			{ mesh = 135886630092652, tex = "", size = { 3.1, 0.807, 0.208 }, at = { 0, 0.632, 0 } },
		},
		OarRack1_Wood = {
			{ mesh = 77060809549094, tex = "", size = { 4.576, 6.864, 0.858 }, at = { 0, 3.432, 0 } },
		},
		OarRack2_Egg2 = {
			{ mesh = 88703512722369, tex = "", size = { 1.516, 1.721, 0.486 }, at = { 0, 5.861, 0.086 } },
		},
		OarRack2_Paint = {
			{ mesh = 92173895816708, tex = "", size = { 4.347, 6.292, 0.858 }, at = { 0, 3.146, 0 } },
		},
		OarRack2_Trim = {
			{ mesh = 102476053516147, tex = "", size = { 4.404, 6.793, 0.781 }, at = { 0, 3.468, -0.061 } },
		},
		OarRack3_Bark = {
			{ mesh = 122878309698249, tex = "", size = { 3.001, 5.007, 0.187 }, at = { 0, 2.788, 0.019 } },
		},
		OarRack3_Iron = {
			{ mesh = 130273478663525, tex = "", size = { 4.341, 6.554, 1.252 }, at = { 0, 3.601, 0 } },
		},
		OarRack3_Rope = {
			{ mesh = 135886630092652, tex = "", size = { 3.1, 0.807, 0.208 }, at = { 0, 0.632, 0 } },
		},
		OarRack3_Stone = {
			{ mesh = 72296007144101, tex = "", size = { 4.29, 0.343, 0.972 }, at = { 0, 0.172, 0 } },
		},
		OarRack3_Wood = {
			{ mesh = 105955185018015, tex = "", size = { 2.946, 2.293, 0.486 }, at = { 0, 5.718, 0.086 } },
		},
		OarRack4_Brass = {
			{ mesh = 95126433721730, tex = "", size = { 4.341, 3.704, 0.484 }, at = { 0, 2.081, -0.138 } },
		},
		OarRack4_Goo = {
			{ mesh = 99865738332850, tex = "", size = { 3.718, 6.778, 0.643 }, at = { 0, 3.489, -0.187 } },
		},
		OarRack4_Steel = {
			{ mesh = 92566557507625, tex = "", size = { 4.319, 6.864, 0.972 }, at = { 0, 3.432, 0 } },
		},
		OarRack5_Gold = {
			{ mesh = 138825797758640, tex = "", size = { 4.868, 6.735, 0.887 }, at = { 0, 3.511, -0.094 } },
		},
		OarRack5_Marble = {
			{ mesh = 73555940102152, tex = "", size = { 4.919, 5.292, 1.03 }, at = { 0, 2.646, 0 } },
		},
		OarRack5_Wood = {
			{ mesh = 105955185018015, tex = "", size = { 2.946, 2.293, 0.486 }, at = { 0, 5.718, 0.086 } },
		},
		TrapStack1_Clay = {
			{ mesh = 85951698054919, tex = "", size = { 0.744, 0.744, 0.744 }, at = { -0.286, 3.175, 0 } },
		},
		TrapStack1_Rope = {
			{ mesh = 109895617734333, tex = "", size = { 2.591, 2.773, 1.547 }, at = { 0, 1.687, -0.101 } },
		},
		TrapStack1_Wood = {
			{ mesh = 84433285918244, tex = "", size = { 3.575, 2.889, 1.773 }, at = { 0, 1.444, 0 } },
		},
		TrapStack2_Paint = {
			{ mesh = 79803091560596, tex = "", size = { 3.375, 2.631, 1.43 }, at = { 0, 1.573, 0 } },
		},
		TrapStack2_Red = {
			{ mesh = 85951698054919, tex = "", size = { 0.744, 0.744, 0.744 }, at = { -0.286, 3.175, 0 } },
		},
		TrapStack2_Rope = {
			{ mesh = 88922539187851, tex = "", size = { 1.222, 2.55, 0.901 }, at = { 0.288, 1.798, -0.424 } },
		},
		TrapStack2_Trim = {
			{ mesh = 103234504022614, tex = "", size = { 2.591, 2.583, 1.433 }, at = { 0, 1.592, -0.044 } },
		},
		TrapStack2_White = {
			{ mesh = 75770127355588, tex = "", size = { 0.858, 0.114, 0.858 }, at = { -0.286, 3.175, 0 } },
		},
		TrapStack2_Wood = {
			{ mesh = 136789925358280, tex = "", size = { 3.575, 0.257, 1.773 }, at = { 0, 0.129, 0 } },
		},
		TrapStack3_Iron = {
			{ mesh = 127581406530384, tex = "", size = { 3.461, 2.657, 1.516 }, at = { 0, 1.586, 0 } },
		},
		TrapStack3_Red = {
			{ mesh = 85951698054919, tex = "", size = { 0.744, 0.744, 0.744 }, at = { -0.286, 3.175, 0 } },
		},
		TrapStack3_Rope = {
			{ mesh = 88922539187851, tex = "", size = { 1.222, 2.55, 0.901 }, at = { 0.288, 1.798, -0.424 } },
		},
		TrapStack3_Wood = {
			{ mesh = 136789925358280, tex = "", size = { 3.575, 0.257, 1.773 }, at = { 0, 0.129, 0 } },
		},
		TrapStack4_Brass = {
			{ mesh = 119346936779914, tex = "", size = { 2.591, 2.583, 1.381 }, at = { 0, 1.592, -0.019 } },
		},
		TrapStack4_Glow = {
			{ mesh = 85951698054919, tex = "", size = { 0.744, 0.744, 0.744 }, at = { -0.286, 3.175, 0 } },
		},
		TrapStack4_Goo = {
			{ mesh = 114383630047974, tex = "", size = { 2.574, 0.114, 0.034 }, at = { 0, 0.686, -0.749 } },
		},
		TrapStack4_Rope = {
			{ mesh = 88922539187851, tex = "", size = { 1.222, 2.55, 0.901 }, at = { 0.288, 1.798, -0.424 } },
		},
		TrapStack4_Steel = {
			{ mesh = 79803091560596, tex = "", size = { 3.375, 2.631, 1.43 }, at = { 0, 1.573, 0 } },
		},
		TrapStack4_Wood = {
			{ mesh = 136789925358280, tex = "", size = { 3.575, 0.257, 1.773 }, at = { 0, 0.129, 0 } },
		},
		TrapStack5_Gold = {
			{ mesh = 133030562441537, tex = "", size = { 3.461, 3.289, 1.516 }, at = { 0, 1.902, 0 } },
		},
		TrapStack5_Marble = {
			{ mesh = 136789925358280, tex = "", size = { 3.575, 0.257, 1.773 }, at = { 0, 0.129, 0 } },
		},
		TrapStack5_Rope = {
			{ mesh = 88922539187851, tex = "", size = { 1.222, 2.55, 0.901 }, at = { 0.288, 1.798, -0.424 } },
		},
		Workbench1_Bark = {
			{ mesh = 85905479192645, tex = "", size = { 4.126, 2.09, 1.144 }, at = { 0.49, 1.871, 0.372 } },
		},
		Workbench1_Rope = {
			{ mesh = 106779024567657, tex = "", size = { 0.412, 0.069, 2.073 }, at = { 2.574, 2.288, 0 } },
		},
		Workbench1_Wood = {
			{ mesh = 85988476532796, tex = "", size = { 6.038, 3.146, 2.288 }, at = { -0.159, 1.573, 0 } },
		},
		Workbench2_Bark = {
			{ mesh = 106211671129297, tex = "", size = { 3.64, 0.198, 1.092 }, at = { 0.733, 2.817, 0.398 } },
		},
		Workbench2_Brass = {
			{ mesh = 83209367532489, tex = "", size = { 0.458, 1.23, 0.057 }, at = { -1.43, 1.287, -1.047 } },
		},
		Workbench2_Iron = {
			{ mesh = 91050650712295, tex = "", size = { 1.033, 0.415, 0.572 }, at = { -2.662, 2.939, -0.858 } },
		},
		Workbench2_Paint = {
			{ mesh = 75162324799142, tex = "", size = { 5.72, 2.717, 2.288 }, at = { 0, 1.359, 0 } },
		},
		Workbench2_Trim = {
			{ mesh = 115141192654557, tex = "", size = { 2.002, 2.002, 0.034 }, at = { -1.43, 1.287, -1.018 } },
		},
		Workbench3_Bark = {
			{ mesh = 85905479192645, tex = "", size = { 4.126, 2.09, 1.144 }, at = { 0.49, 1.871, 0.372 } },
		},
		Workbench3_Iron = {
			{ mesh = 102088069125864, tex = "", size = { 6.038, 3.146, 2.42 }, at = { -0.159, 1.573, -0.023 } },
		},
		Workbench3_Stone = {
			{ mesh = 103274047179244, tex = "", size = { 5.606, 0.858, 2.288 }, at = { 0, 0.429, 0 } },
		},
		Workbench3_Wood = {
			{ mesh = 86608137002586, tex = "", size = { 5.72, 0.172, 2.288 }, at = { 0, 2.631, 0 } },
		},
		Workbench4_Bark = {
			{ mesh = 98554687749801, tex = "", size = { 4.126, 2.072, 0.967 }, at = { 0.49, 1.863, 0.283 } },
		},
		Workbench4_Brass = {
			{ mesh = 91792012177956, tex = "", size = { 5.953, 3.146, 2.259 }, at = { -0.202, 1.573, -0.014 } },
		},
		Workbench4_Glow = {
			{ mesh = 120661545996564, tex = "", size = { 5.434, 0.086, 0.034 }, at = { 0, 2.488, -1.058 } },
		},
		Workbench4_Goo = {
			{ mesh = 98006546935077, tex = "", size = { 3.432, 0.086, 0.034 }, at = { 0, 1.287, -1.018 } },
		},
		Workbench4_Iron = {
			{ mesh = 130889123938231, tex = "", size = { 0.229, 0.198, 0.458 }, at = { -0.972, 2.817, 0.715 } },
		},
		Workbench4_Steel = {
			{ mesh = 133102862822945, tex = "", size = { 5.72, 2.717, 2.288 }, at = { 0, 1.359, 0 } },
		},
		Workbench5_Bark = {
			{ mesh = 98554687749801, tex = "", size = { 4.126, 2.072, 0.967 }, at = { 0.49, 1.863, 0.283 } },
		},
		Workbench5_Gold = {
			{ mesh = 111390376628166, tex = "", size = { 6.038, 3.026, 2.179 }, at = { -0.159, 1.633, -0.089 } },
		},
		Workbench5_Iron = {
			{ mesh = 130889123938231, tex = "", size = { 0.229, 0.198, 0.458 }, at = { -0.972, 2.817, 0.715 } },
		},
		Workbench5_Marble = {
			{ mesh = 74304142343118, tex = "", size = { 5.834, 2.717, 2.288 }, at = { 0, 1.359, 0 } },
		},
		-- the Keeper's Cottage, one body an era (tools/blender/hamlet_cottage.py; mesh = 0 until uploaded)
		Cottage1_Bark = {
			{ mesh = 87177733861087, tex = "", size = { 16.7, 6.9, 1.02 }, at = { 0, 3.95, -0.49 } },
		},
		Cottage1_Bloom = {
			{ mesh = 74196955576405, tex = "", size = { 15.193, 0.6, 0.571 }, at = { 0.029, 2.75, -0.55 } },
		},
		Cottage1_Glow = {
			{ mesh = 121862936864775, tex = "", size = { 16.1, 14.725, 3.255 }, at = { 0, 10.088, -1.628 } },
		},
		Cottage1_Iron = {
			{ mesh = 138163819786364, tex = "", size = { 5.907, 11.186, 2.91 }, at = { -0.027, 12.993, -1.845 } },
		},
		Cottage1_Leaf = {
			{ mesh = 84414743886276, tex = "", size = { 16.5, 0.3, 0.8 }, at = { 0, 2.45, -0.5 } },
		},
		Cottage1_Paint = {
			{ mesh = 103542178613762, tex = "", size = { 22.88, 23.065, 33.6 }, at = { 0, 11.533, 11.8 } },
		},
		Cottage1_Stone = {
			{ mesh = 76316742788495, tex = "", size = { 26.58, 30.02, 34.5 }, at = { 1.55, 15.01, 11.65 } },
		},
		Cottage1_Straw = {
			{ mesh = 139076878275727, tex = "", size = { 28.18, 20.227, 37.766 }, at = { 0, 15.587, 13.083 } },
		},
		Cottage1_Wood = {
			{ mesh = 104182960382574, tex = "", size = { 23.88, 22.982, 35.95 }, at = { 0, 11.491, 12.775 } },
		},
		Cottage2_Bark = {
			{ mesh = 87177733861087, tex = "", size = { 16.7, 6.9, 1.02 }, at = { 0, 3.95, -0.49 } },
		},
		Cottage2_Bloom = {
			{ mesh = 74196955576405, tex = "", size = { 15.193, 0.6, 0.571 }, at = { 0.029, 2.75, -0.55 } },
		},
		Cottage2_Clay = {
			{ mesh = 82747810274650, tex = "", size = { 3.4, 29.4, 3.5 }, at = { 12.99, 14.7, 8.6 } },
		},
		Cottage2_Egg2 = {
			{ mesh = 138159562744938, tex = "", size = { 27.156, 25.763, 36.429 }, at = { 0, 12.882, 12.615 } },
		},
		Cottage2_Glow = {
			{ mesh = 121862936864775, tex = "", size = { 16.1, 14.725, 3.255 }, at = { 0, 10.088, -1.628 } },
		},
		Cottage2_Iron = {
			{ mesh = 135637562949051, tex = "", size = { 0.6, 2.5, 0.6 }, at = { 0, 8.65, -3 } },
		},
		Cottage2_Leaf = {
			{ mesh = 84414743886276, tex = "", size = { 16.5, 0.3, 0.8 }, at = { 0, 2.45, -0.5 } },
		},
		Cottage2_Paint = {
			{ mesh = 125411642253349, tex = "", size = { 22.96, 23.933, 33.6 }, at = { 0, 11.966, 11.8 } },
		},
		Cottage2_Stone = {
			{ mesh = 123117593740418, tex = "", size = { 26.58, 30.02, 34.5 }, at = { 1.55, 15.01, 11.65 } },
		},
		Cottage3_Bark = {
			{ mesh = 87177733861087, tex = "", size = { 16.7, 6.9, 1.02 }, at = { 0, 3.95, -0.49 } },
		},
		Cottage3_Bloom = {
			{ mesh = 74196955576405, tex = "", size = { 15.193, 0.6, 0.571 }, at = { 0.029, 2.75, -0.55 } },
		},
		Cottage3_Glow = {
			{ mesh = 103265610740758, tex = "", size = { 19.8, 14.725, 8.955 }, at = { -1.85, 10.088, 1.222 } },
		},
		Cottage3_Iron = {
			{ mesh = 138163819786364, tex = "", size = { 5.907, 11.186, 2.91 }, at = { -0.027, 12.993, -1.845 } },
		},
		Cottage3_Leaf = {
			{ mesh = 84414743886276, tex = "", size = { 16.5, 0.3, 0.8 }, at = { 0, 2.45, -0.5 } },
		},
		Cottage3_Paint = {
			{ mesh = 128083928901844, tex = "", size = { 23.59, 16.433, 33.6 }, at = { -0.355, 15.716, 11.8 } },
		},
		Cottage3_Stone = {
			{ mesh = 129218768587865, tex = "", size = { 26.58, 30.02, 34.5 }, at = { 1.55, 15.01, 11.65 } },
		},
		Cottage3_Tiles = {
			{ mesh = 121937773940220, tex = "", size = { 27.274, 18.946, 36.593 }, at = { 0, 16.341, 12.696 } },
		},
		Cottage3_Wood = {
			{ mesh = 77919712953310, tex = "", size = { 24.11, 23.286, 34.3 }, at = { -0.115, 12.093, 11.95 } },
		},
		Cottage4_Bark = {
			{ mesh = 130640707055195, tex = "", size = { 10.15, 6.9, 1.02 }, at = { 3.275, 3.95, -0.49 } },
		},
		Cottage4_Bloom = {
			{ mesh = 96647827601007, tex = "", size = { 1.993, 0.6, 0.571 }, at = { 6.629, 2.75, -0.55 } },
		},
		Cottage4_Brass = {
			{ mesh = 87138430167099, tex = "", size = { 17.82, 18.566, 11.214 }, at = { 5.93, 20.737, 4.893 } },
		},
		Cottage4_Clay = {
			{ mesh = 139152214540517, tex = "", size = { 26.17, 29.4, 33.6 }, at = { 1.605, 14.7, 11.8 } },
		},
		Cottage4_Copper = {
			{ mesh = 114747659757187, tex = "", size = { 2.78, 10.158, 7.101 }, at = { 12.035, 13.779, 5.29 } },
		},
		Cottage4_Glass = {
			{ mesh = 86972721389127, tex = "", size = { 26.125, 7, 4.694 }, at = { 1.788, 4.9, -1.222 } },
		},
		Cottage4_Glow = {
			{ mesh = 112868092755164, tex = "", size = { 9.65, 14.725, 3.255 }, at = { 3.225, 10.088, -1.628 } },
		},
		Cottage4_Goo = {
			{ mesh = 73084720668939, tex = "", size = { 25.505, 4.8, 4.087 }, at = { 1.847, 4.1, -1.288 } },
		},
		Cottage4_Iron = {
			{ mesh = 124940861926893, tex = "", size = { 26.89, 23.736, 34.3 }, at = { 1.505, 11.868, 11.95 } },
		},
		Cottage4_Leaf = {
			{ mesh = 114848215614561, tex = "", size = { 3.3, 0.3, 0.8 }, at = { 6.6, 2.45, -0.5 } },
		},
		Cottage4_Steel = {
			{ mesh = 112027053411455, tex = "", size = { 26.356, 18.895, 36.029 }, at = { 0, 16.315, 12.415 } },
		},
		Cottage4_Stone = {
			{ mesh = 130412287347200, tex = "", size = { 23.48, 1.4, 34.5 }, at = { 0, 0.7, 11.65 } },
		},
		Cottage5_Bark = {
			{ mesh = 87177733861087, tex = "", size = { 16.7, 6.9, 1.02 }, at = { 0, 3.95, -0.49 } },
		},
		Cottage5_Bloom = {
			{ mesh = 74196955576405, tex = "", size = { 15.193, 0.6, 0.571 }, at = { 0.029, 2.75, -0.55 } },
		},
		Cottage5_Egg2 = {
			{ mesh = 77022231367281, tex = "", size = { 25.956, 23.832, 35.829 }, at = { 0, 18.784, 12.315 } },
		},
		Cottage5_Glow = {
			{ mesh = 110998210257513, tex = "", size = { 19.053, 16.425, 10.916 }, at = { -1.477, 10.937, 2.203 } },
		},
		Cottage5_Gold = {
			{ mesh = 97253392874736, tex = "", size = { 26.83, 29.435, 32.6 }, at = { 1.425, 17.182, 13 } },
		},
		Cottage5_Leaf = {
			{ mesh = 84414743886276, tex = "", size = { 16.5, 0.3, 0.8 }, at = { 0, 2.45, -0.5 } },
		},
		Cottage5_Marble = {
			{ mesh = 129499244329748, tex = "", size = { 26.78, 29.4, 34.85 }, at = { 1.3, 14.7, 11.825 } },
		},
		WaterTower1_Bark = {
			{ mesh = 75078957062844, tex = "", size = { 1.6, 25.3, 0.4 }, at = { 5.4, 13.15, -0.95 } },
		},
		WaterTower1_Copper = {
			{ mesh = 102556376461712, tex = "", size = { 0.6, 21.8, 7.913 }, at = { -5.2, 14.4, 0.606 } },
		},
		WaterTower1_Gold = {
			{ mesh = 76632764948994, tex = "", size = { 1.3, 22.13, 7.688 }, at = { -5.2, 14.515, 0.344 } },
		},
		WaterTower1_Iron = {
			{ mesh = 84839002213055, tex = "", size = { 13.386, 29.17, 14.893 }, at = { 0, 18.415, 6.396 } },
		},
		WaterTower1_Stone = {
			{ mesh = 114528541484578, tex = "", size = { 14.3, 2, 19.1 }, at = { 0, 1, 4.75 } },
		},
		WaterTower1_Straw = {
			{ mesh = 101758736002847, tex = "", size = { 15.36, 4.2, 15.36 }, at = { 0, 35.1, 7.15 } },
		},
		WaterTower1_Wood = {
			{ mesh = 137347397705110, tex = "", size = { 15.8, 33.471, 15.8 }, at = { 0, 17.564, 7.15 } },
		},
		WaterTower2_Bark = {
			{ mesh = 75078957062844, tex = "", size = { 1.6, 25.3, 0.4 }, at = { 5.4, 13.15, -0.95 } },
		},
		WaterTower2_Copper = {
			{ mesh = 102556376461712, tex = "", size = { 0.6, 21.8, 7.913 }, at = { -5.2, 14.4, 0.606 } },
		},
		WaterTower2_Egg2 = {
			{ mesh = 134553171531391, tex = "", size = { 15.8, 36.391, 15.8 }, at = { 0, 19.025, 7.15 } },
		},
		WaterTower2_Gold = {
			{ mesh = 120485758653728, tex = "", size = { 13.386, 29.11, 17.343 }, at = { 0, 18.005, 5.171 } },
		},
		WaterTower2_Iron = {
			{ mesh = 93311330199835, tex = "", size = { 11.3, 15.4, 2.379 }, at = { 0.25, 12.5, 0.139 } },
		},
		WaterTower2_Paint = {
			{ mesh = 79318782601380, tex = "", size = { 15.44, 11.4, 15.44 }, at = { 0, 28.6, 7.15 } },
		},
		WaterTower2_Stone = {
			{ mesh = 114528541484578, tex = "", size = { 14.3, 2, 19.1 }, at = { 0, 1, 4.75 } },
		},
		WaterTower3_Bark = {
			{ mesh = 77606378383970, tex = "", size = { 7.898, 25.8, 1.542 }, at = { 1.999, 12.9, 0.841 } },
		},
		WaterTower3_Copper = {
			{ mesh = 130684069928971, tex = "", size = { 0.6, 21.8, 5.166 }, at = { -5.2, 14.4, 1.98 } },
		},
		WaterTower3_Gold = {
			{ mesh = 133014237152729, tex = "", size = { 1.3, 22.13, 4.941 }, at = { -5.2, 14.515, 1.717 } },
		},
		WaterTower3_Iron = {
			{ mesh = 88788709860251, tex = "", size = { 12.751, 32.1, 13.603 }, at = { 0, 16.95, 6.724 } },
		},
		WaterTower3_Stone = {
			{ mesh = 136961584548981, tex = "", size = { 15.1, 22.2, 16.753 }, at = { 0, 11.1, 6.323 } },
		},
		WaterTower3_Tiles = {
			{ mesh = 116313836870365, tex = "", size = { 15.2, 3.97, 15.2 }, at = { 0, 35.235, 7.15 } },
		},
		WaterTower3_Wood = {
			{ mesh = 93297092902551, tex = "", size = { 15.8, 15.849, 15.8 }, at = { 0, 26.376, 7.15 } },
		},
		WaterTower4_Bark = {
			{ mesh = 75078957062844, tex = "", size = { 1.6, 25.3, 0.4 }, at = { 5.4, 13.15, -0.95 } },
		},
		WaterTower4_Brass = {
			{ mesh = 87823795853720, tex = "", size = { 13.867, 33.065, 17.584 }, at = { 0, 19.142, 5.292 } },
		},
		WaterTower4_Copper = {
			{ mesh = 102687655036566, tex = "", size = { 10.783, 33.7, 13.238 }, at = { -0.097, 20.35, 3.281 } },
		},
		WaterTower4_Glass = {
			{ mesh = 87525267967345, tex = "", size = { 2.433, 6.8, 1.069 }, at = { -2.49, 28.4, 1.138 } },
		},
		WaterTower4_Goo = {
			{ mesh = 101912363470136, tex = "", size = { 2.505, 6.8, 1.244 }, at = { -2.423, 28.4, 1.299 } },
		},
		WaterTower4_Iron = {
			{ mesh = 94712895987933, tex = "", size = { 15.8, 32.391, 16.1 }, at = { 0, 17.025, 7 } },
		},
		WaterTower4_Marble = {
			{ mesh = 121786888552120, tex = "", size = { 2.297, 6.1, 1.296 }, at = { 2.324, 28.3, 1.539 } },
		},
		WaterTower4_Steel = {
			{ mesh = 81983661082511, tex = "", size = { 12.3, 2.9, 12.3 }, at = { 0, 34.55, 7.15 } },
		},
		WaterTower4_Stone = {
			{ mesh = 114528541484578, tex = "", size = { 14.3, 2, 19.1 }, at = { 0, 1, 4.75 } },
		},
		WaterTower5_Bark = {
			{ mesh = 75078957062844, tex = "", size = { 1.6, 25.3, 0.4 }, at = { 5.4, 13.15, -0.95 } },
		},
		WaterTower5_Egg2 = {
			{ mesh = 90294218593863, tex = "", size = { 13, 10.1, 13.09 }, at = { 0, 31.75, 7.105 } },
		},
		WaterTower5_Gold = {
			{ mesh = 91981606583023, tex = "", size = { 15.84, 36.88, 18.57 }, at = { 0, 18.76, 5.785 } },
		},
		WaterTower5_Iron = {
			{ mesh = 104553877549687, tex = "", size = { 11.3, 15.4, 1.85 }, at = { 0.25, 12.5, -0.125 } },
		},
		WaterTower5_Marble = {
			{ mesh = 124329161853649, tex = "", size = { 15.8, 34.3, 19.85 }, at = { 0, 17.15, 5.125 } },
		},
	},
	-- how long a stage waits for the meshes before it leaves a library prop out (seconds)
	WaitSeconds = 15,
	-- the glass in the opened pane of each of the owner's windows (his notes, 2026-11-19: "có thể nhìn xuyên qua các ô
	-- kính, không cần giữ tông màu vàng nữa ... từ bên ngoài hay bên trong"): wherever one of them is placed its
	-- <name>_Glass (ConfigMeshyKit) lies in the opening, clear where the wall behind is opened (Architecture), dark where
	-- nothing can be seen through (a solid wall behind)
	WindowGlass = {
		Windows = {
			Window_Log = true,
			Window_Green = true,
			Window_StoneArch = true,
			Window_Iron = true,
			Window_Marble = true,
			Window_Square = true, -- (and the two plain ones in the era's timber: tools/blender/window_framed.py)
			Window_Round = true,
			-- (his five remade by us in timber, stone, iron, rope and gold: the same file)
			Window_Lashed = true,
			Window_Painted = true,
			Window_Arch = true,
			Window_Riveted = true,
			Window_Palace = true,
		},
		Clear = { Colour = { 200, 228, 245 }, Transparency = 0.5, Reflectance = 0.3 },
		Blind = { Colour = { 60, 80, 100 }, Transparency = 0.15, Reflectance = 0.4 },
	},
}

-- (the village fair's Blender pieces, a file of their own for Studio's script size limit)
local fair = if script then require(script.Parent.ConfigFairKit) else require("./ConfigFairKit")
for name, rows in fair do
	(Kit.Props :: any)[name] = rows
end
-- (the civic buildings' Blender bodies: town hall, inn, bandstand, forge; the same reason)
local civic = if script then require(script.Parent.ConfigCivicKit) else require("./ConfigCivicKit")
for name, rows in civic do
	(Kit.Props :: any)[name] = rows
end
-- (the Polyfork models the owner approved for the village, 2026-11-25: benches, a well, flowers, pond plants, trees)
local polyfork = if script then require(script.Parent.ConfigPolyforkKit) else require("./ConfigPolyforkKit")
for name, rows in polyfork do
	(Kit.Props :: any)[name] = rows
end

return Kit
