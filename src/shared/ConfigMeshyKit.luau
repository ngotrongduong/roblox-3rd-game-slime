--!strict
-- The owner's Meshy pieces, read as part of Config.LibraryKit (its Textures and Props). He sends them as sheet models,
-- many props in one file; tools/blender/meshy_sheet_split.py cuts each sheet into its pieces (tools/blender/meshy_sheets.json
-- names them) and prints these lines into the sheet's pieces.json. Every piece is painted by its sheet's own picture, has
-- its front to -Z and is held by the middle of its foot, of its back (what hangs on a wall) or of its top (what hangs from
-- a beam). `mesh = 0` and an empty picture until he imports the sheet's <key>_pieces.glb: until then whoever asks for the
-- piece builds its stand-in. The list grows with every sheet, which is why it has a file of its own.
return {
	Textures = {
		MeshyGranary = "rbxassetid://90548806658369", -- art/models/granary/meshy
		MeshyKitchen = "rbxassetid://80581701858895", -- art/models/kitchen/meshy
		-- art/models/props/meshy/<village, stall, stallitems, kitchenkit, flowerpots, environment, restaurant>
		MeshyVillage = "rbxassetid://112456004124087",
		MeshyStall = "rbxassetid://85643328564965",
		MeshyStallItems = "rbxassetid://76236683987791",
		MeshyKitchenKit = "rbxassetid://138673981222555",
		MeshyFlowerPots = "rbxassetid://120822580306566",
		MeshyEnvironment = "rbxassetid://74604300726824",
		MeshyRestaurant = "rbxassetid://101810638561973",
		MeshyWindows = "rbxassetid://92100808843642", -- art/models/windows/meshy
		-- art/models/windows/meshy/Window_Log_toned.png: the owner's Window_Log with its wood toned to the hamlet's
		-- timber (his note, 2026-11-18: the frames' colour was off from the house)
		MeshyWindowLog = "rbxassetid://82066083972865",
		-- art/models/village_props/<sheet>/<piece>.glb: one picture a prop
		MeshyPropLampWood = "rbxassetid://123812703228454",
		MeshyPropLampPainted = "rbxassetid://129372418162700",
		MeshyPropLampStone = "rbxassetid://84444561402260",
		MeshyPropLampTech = "rbxassetid://118097962402456",
		MeshyPropLampRoyal = "rbxassetid://108359710889598",
		MeshyPropPotClay = "rbxassetid://83809603832059",
		MeshyPropPotBarrel = "rbxassetid://123701254280687",
		MeshyPropPotStone = "rbxassetid://94099673257689",
		MeshyPropPotCrown = "rbxassetid://72816322621237",
		MeshyPropPotUrn = "rbxassetid://136788428450221",
		MeshyPropPlanterWood = "rbxassetid://116784483657625",
		MeshyPropPlanterRiveted = "rbxassetid://117060904170959",
		MeshyPropPlanterStone = "rbxassetid://102431903289458",
		MeshyPropPlanterCrown = "rbxassetid://72912910076491",
		MeshyPropPlanterRoyal = "rbxassetid://73426180046828",
		MeshyPropCartBarrow = "rbxassetid://98408492690079",
		MeshyPropCartAwning = "rbxassetid://103641125781183",
		MeshyPropCartRoofed = "rbxassetid://74793766166397",
		MeshyPropCartGlass = "rbxassetid://115560233800884",
		MeshyPropCartRoyal = "rbxassetid://84665065164381",
		MeshyPropSignHat = "rbxassetid://129073653603360",
		MeshyPropSignSpoon = "rbxassetid://84183069136022",
		MeshyPropBannerRedHat = "rbxassetid://115434684184598",
		MeshyPropBannerBlueSpoon = "rbxassetid://110380571533052",
		MeshyPropEmblemChefSlime = "rbxassetid://83385287911274",
		MeshyPropEmblemSpoonRibbon = "rbxassetid://118589716494582",
		MeshyPropFinialBell = "rbxassetid://83993940987629",
		MeshyPropWindowRoofed = "rbxassetid://113763291436780",
		MeshyPropWindowArch = "rbxassetid://76426483395830",
		MeshyPropWindowShutters = "rbxassetid://91696285742925",
		MeshyPropWindowPlain = "rbxassetid://78364851291282",
		MeshyPropFenceRail = "rbxassetid://81531526273655",
		MeshyPropFencePicket = "rbxassetid://81531526273655",
		MeshyPropFenceStone = "rbxassetid://86229229368446",
		MeshyPropFenceIron = "rbxassetid://86229229368446",
		MeshyPropFenceRoyal = "rbxassetid://137066427762089",
		MeshyPropFenceRailOpen = "rbxassetid://81531526273655",
		MeshyPropFencePicketOpen = "rbxassetid://81531526273655",
		MeshyPropFenceStoneOpen = "rbxassetid://86229229368446",
		MeshyPropFenceIronOpen = "rbxassetid://86229229368446",
		MeshyPropFenceRoyalOpen = "rbxassetid://137066427762089",
		MeshyPropFenceRailBare = "rbxassetid://81531526273655",
		MeshyPropFencePicketBare = "rbxassetid://81531526273655",
		MeshyPropFenceStoneBare = "rbxassetid://86229229368446",
		MeshyPropFenceIronBare = "rbxassetid://86229229368446",
		MeshyPropFenceRoyalBare = "rbxassetid://137066427762089",
		MeshyPropGateThatch = "rbxassetid://109784444770973",
		MeshyPropGateTiled = "rbxassetid://114179421534367",
		MeshyPropGateVine = "rbxassetid://93018034311934",
		MeshyPropGateTech = "rbxassetid://119407664355559",
		MeshyPropGateRoyal = "rbxassetid://102434174046420",
	},
	Props = {
		-- granary (2026-11-16)
		SlimeStatue_Gold = {
			{ mesh = 104265732980655, tex = "MeshyGranary", size = { 2, 2.202, 1.967 }, at = { 0, 1.101, 0 } },
		},
		Crest_Gold = {
			{ mesh = 107860058069548, tex = "MeshyGranary", size = { 2.03, 2, 0.269 }, at = { 0, 0, -0.135 } },
		},
		ThatchRoof_Gable = {
			{ mesh = 119978609850134, tex = "MeshyGranary", size = { 2, 1.387, 2.13 }, at = { 0, 0.693, 0 } },
		},
		ThatchCap_Tower = {
			{ mesh = 133260008399407, tex = "MeshyGranary", size = { 2, 1.772, 1.962 }, at = { 0, 0.886, 0 } },
		},
		ThatchCap_Silo = {
			{ mesh = 112869686444086, tex = "MeshyGranary", size = { 2, 1.389, 2 }, at = { 0, 0.695, 0 } },
		},
		WallLantern_Iron = {
			{ mesh = 101141764729404, tex = "MeshyGranary", size = { 1.053, 2.2, 1.916 }, at = { 0, 0, -0.958 } },
		},
		HangingSack_Beam = {
			{ mesh = 98247736016515, tex = "MeshyGranary", size = { 1.607, 3.4, 2.591 }, at = { 0, 0, -1.295 } },
		},
		Ivy_Corner = {
			{ mesh = 118368205630333, tex = "MeshyGranary", size = { 5.824, 6, 2.723 }, at = { 0, 0, -1.361 } },
		},
		-- kitchen (2026-11-16)
		ChefEmblem_Plaque = {
			{ mesh = 118970894093128, tex = "MeshyKitchen", size = { 4.605, 4.8, 1.621 }, at = { 0, 0, -0.811 } },
		},
		ChefHat_White = {
			{ mesh = 131099791206267, tex = "MeshyKitchen", size = { 2.067, 1.9, 0.944 }, at = { 0, 0.95, 0 } },
		},
		Laurel_Gold = {
			{ mesh = 73472089506854, tex = "MeshyKitchen", size = { 5.273, 4.4, 0.684 }, at = { 0, 0, -0.342 } },
		},
		PotRack_Iron = {
			{ mesh = 111990820052564, tex = "MeshyKitchen", size = { 4.543, 3, 1.011 }, at = { 0, -1.5, 0 } },
		},
		-- village (the second delivery, 2026-11-16; its wall lantern, hoist sack and ivy corner lost to the granary's)
		CrateStack_Wood = {
			{
				mesh = 101790021457331,
				tex = "MeshyVillage",
				size = { 4.483, 4.200, 3.007 },
				at = { 0.000, 2.100, 0.000 },
			},
		},
		Barrel_Oak = {
			{
				mesh = 105934255568869,
				tex = "MeshyVillage",
				size = { 2.965, 3.200, 2.999 },
				at = { 0.000, 1.600, 0.000 },
			},
		},
		HayBales_Stack = {
			{
				mesh = 109788055060467,
				tex = "MeshyVillage",
				size = { 3.917, 3.600, 3.516 },
				at = { 0.000, 1.800, 0.000 },
			},
		},
		GrainSacks_Pair = {
			{
				mesh = 124285007536478,
				tex = "MeshyVillage",
				size = { 3.691, 3.000, 3.110 },
				at = { 0.000, 1.500, 0.000 },
			},
		},
		Banner_SlimeBlue = {
			{
				mesh = 103113095973790,
				tex = "MeshyVillage",
				size = { 3.618, 5.000, 1.326 },
				at = { 0.000, 0.000, -0.663 },
			},
		},
		FlowerBox_Trough = {
			{
				mesh = 104139036562981,
				tex = "MeshyVillage",
				size = { 4.000, 2.785, 2.131 },
				at = { 0.000, 1.393, 0.000 },
			},
		},
		RopeHook_Coil = {
			{
				mesh = 100059307546459,
				tex = "MeshyVillage",
				size = { 1.681, 3.000, 2.194 },
				at = { 0.000, 0.000, -1.097 },
			},
		},
		HangingSign_Blank = {
			{
				mesh = 80167563067091,
				tex = "MeshyVillage",
				size = { 0.774, 3.600, 3.536 },
				at = { 0.000, 0.000, -1.768 },
			},
		},
		Topiary_StonePlanter = {
			{
				mesh = 91700417008598,
				tex = "MeshyVillage",
				size = { 2.620, 5.000, 2.692 },
				at = { 0.000, 2.500, 0.000 },
			},
		},
		GooTank_Glass = {
			{
				mesh = 87582617413262,
				tex = "MeshyVillage",
				size = { 2.770, 4.500, 2.815 },
				at = { 0.000, 2.250, 0.000 },
			},
		},
		PipeValve_Copper = {
			{
				mesh = 82361216314241,
				tex = "MeshyVillage",
				size = { 3.513, 3.500, 1.534 },
				at = { 0.000, 0.000, -0.767 },
			},
		},
		FlowerUrn_Gold = {
			{
				mesh = 123008958876878,
				tex = "MeshyVillage",
				size = { 3.097, 3.600, 2.916 },
				at = { 0.000, 1.800, 0.000 },
			},
		},
		SlimeCrest_Laurel = {
			{
				mesh = 136478769072337,
				tex = "MeshyVillage",
				size = { 3.404, 4.000, 1.192 },
				at = { 0.000, 0.000, -0.596 },
			},
		},
		-- stall
		Stall_Thatch = {
			{
				mesh = 113023670430756,
				tex = "MeshyStall",
				size = { 9.177, 7.000, 6.738 },
				at = { 0.000, 3.500, 0.000 },
			},
		},
		Stall_RedStripe = {
			{
				mesh = 125860524054664,
				tex = "MeshyStall",
				size = { 9.808, 6.500, 6.158 },
				at = { 0.000, 3.250, 0.000 },
			},
		},
		Stall_BlueStripe = {
			{ mesh = 96440877791766, tex = "MeshyStall", size = { 8.497, 6.500, 6.141 }, at = { 0.000, 3.250, 0.000 } },
		},
		Canopy_Glass = {
			{
				mesh = 129504988230657,
				tex = "MeshyStall",
				size = { 8.305, 6.500, 5.493 },
				at = { 0.000, 3.250, 0.000 },
			},
		},
		ParasolTable_Red = {
			{ mesh = 80855009195407, tex = "MeshyStall", size = { 6.676, 8.000, 6.464 }, at = { 0.000, 4.000, 0.000 } },
		},
		ParasolTable_Blue = {
			{
				mesh = 128632583534805,
				tex = "MeshyStall",
				size = { 6.520, 8.000, 6.876 },
				at = { 0.000, 4.000, 0.000 },
			},
		},
		ParasolTable_Cream = {
			{
				mesh = 134478945124420,
				tex = "MeshyStall",
				size = { 6.707, 8.000, 6.928 },
				at = { 0.000, 4.000, 0.000 },
			},
		},
		RoseArch_Garden = {
			{
				mesh = 133359804541139,
				tex = "MeshyStall",
				size = { 8.701, 8.000, 3.352 },
				at = { 0.000, 4.000, 0.000 },
			},
		},
		Trellis_Ivy = {
			{
				mesh = 72933604383811,
				tex = "MeshyStall",
				size = { 4.473, 6.000, 2.107 },
				at = { 0.000, 0.000, -1.054 },
			},
		},
		-- stallitems
		Shelf_Jars = {
			{
				mesh = 128169712919989,
				tex = "MeshyStallItems",
				size = { 4.517, 4.500, 2.554 },
				at = { 0.000, 2.250, 0.000 },
			},
		},
		Shelf_Vegetables = {
			{
				mesh = 93855170251453,
				tex = "MeshyStallItems",
				size = { 4.837, 4.500, 4.013 },
				at = { 0.000, 2.250, 0.000 },
			},
		},
		PicnicTable_Checked = {
			{
				mesh = 75938715684428,
				tex = "MeshyStallItems",
				size = { 5.971, 4.200, 6.911 },
				at = { 0.000, 2.100, 0.000 },
			},
		},
		RoundTable_Lantern = {
			{
				mesh = 82045052193354,
				tex = "MeshyStallItems",
				size = { 5.537, 4.400, 4.694 },
				at = { 0.000, 2.200, 0.000 },
			},
		},
		BarrelStack_Three = {
			{
				mesh = 121491708206172,
				tex = "MeshyStallItems",
				size = { 5.269, 4.600, 7.552 },
				at = { 0.000, 2.300, 0.000 },
			},
		},
		GrainSacks_Open = {
			{
				mesh = 90551102085632,
				tex = "MeshyStallItems",
				size = { 4.574, 3.000, 3.480 },
				at = { 0.000, 1.500, 0.000 },
			},
		},
		AppleCrate_Full = {
			{
				mesh = 85633537847460,
				tex = "MeshyStallItems",
				size = { 2.051, 2.200, 2.099 },
				at = { 0.000, 1.100, 0.000 },
			},
		},
		SausageRack_Wood = {
			{
				mesh = 104069984086473,
				tex = "MeshyStallItems",
				size = { 5.116, 4.500, 1.485 },
				at = { 0.000, 2.250, 0.000 },
			},
		},
		FishRack_Wood = {
			{
				mesh = 109664546886587,
				tex = "MeshyStallItems",
				size = { 3.992, 4.500, 1.280 },
				at = { 0.000, 2.250, 0.000 },
			},
		},
		-- kitchenkit
		Oven_Stone = {
			{
				mesh = 118161059657906,
				tex = "MeshyKitchenKit",
				size = { 6.570, 8.000, 5.122 },
				at = { 0.000, 4.000, 0.000 },
			},
		},
		Oven_Brick = {
			{
				mesh = 93825525272178,
				tex = "MeshyKitchenKit",
				size = { 4.532, 7.000, 4.396 },
				at = { 0.000, 3.500, 0.000 },
			},
		},
		CauldronFrame_Fire = {
			{
				mesh = 94344830490065,
				tex = "MeshyKitchenKit",
				size = { 6.555, 5.500, 2.686 },
				at = { 0.000, 2.750, 0.000 },
			},
		},
		Stove_IronRack = {
			{
				mesh = 100429478048668,
				tex = "MeshyKitchenKit",
				size = { 7.524, 7.000, 3.667 },
				at = { 0.000, 3.500, 0.000 },
			},
		},
		Counter_Bottles = {
			{
				mesh = 86223747265210,
				tex = "MeshyKitchenKit",
				size = { 7.000, 5.148, 4.739 },
				at = { 0.000, 2.574, 0.000 },
			},
		},
		PanRack_Copper = {
			{
				mesh = 140626198871973,
				tex = "MeshyKitchenKit",
				size = { 5.000, 2.457, 1.523 },
				at = { 0.000, -1.229, 0.000 },
			},
		},
		PlateTable_Wood = {
			{
				mesh = 125459949167047,
				tex = "MeshyKitchenKit",
				size = { 6.000, 2.143, 4.238 },
				at = { 0.000, 1.072, 0.000 },
			},
		},
		-- flowerpots
		FlowerBox_Pink = {
			{
				mesh = 118280081785885,
				tex = "MeshyFlowerPots",
				size = { 3.600, 2.357, 3.011 },
				at = { 0.000, 1.178, 0.000 },
			},
		},
		FlowerBox_Yellow = {
			{
				mesh = 88477411418307,
				tex = "MeshyFlowerPots",
				size = { 3.600, 2.639, 3.028 },
				at = { 0.000, 1.319, 0.000 },
			},
		},
		PlanterBox_Vines = {
			{
				mesh = 136912029331155,
				tex = "MeshyFlowerPots",
				size = { 3.600, 2.911, 4.141 },
				at = { 0.000, 1.456, 0.000 },
			},
		},
		HangingBasket_Pink = {
			{
				mesh = 98559679922309,
				tex = "MeshyFlowerPots",
				size = { 3.137, 4.000, 3.235 },
				at = { 0.000, -2.000, 0.000 },
			},
		},
		BushPot_Round = {
			{
				mesh = 97333315098635,
				tex = "MeshyFlowerPots",
				size = { 2.556, 3.200, 2.546 },
				at = { 0.000, 1.600, 0.000 },
			},
		},
		ConePot_Topiary = {
			{
				mesh = 88020327370899,
				tex = "MeshyFlowerPots",
				size = { 2.252, 4.400, 2.252 },
				at = { 0.000, 2.200, 0.000 },
			},
		},
		Urn_WhiteFlowers = {
			{
				mesh = 136390377066723,
				tex = "MeshyFlowerPots",
				size = { 2.936, 3.200, 3.164 },
				at = { 0.000, 1.600, 0.000 },
			},
		},
		Urn_BlueFlowers = {
			{
				mesh = 133186333693186,
				tex = "MeshyFlowerPots",
				size = { 3.230, 3.200, 3.220 },
				at = { 0.000, 1.600, 0.000 },
			},
		},
		Urn_PinkFlowers = {
			{
				mesh = 107164202633551,
				tex = "MeshyFlowerPots",
				size = { 2.895, 3.600, 2.958 },
				at = { 0.000, 1.800, 0.000 },
			},
		},
		Urn_MixedFlowers = {
			{
				mesh = 77829193061944,
				tex = "MeshyFlowerPots",
				size = { 3.725, 3.200, 3.735 },
				at = { 0.000, 1.600, 0.000 },
			},
		},
		-- environment
		LampPost_Single = {
			{
				mesh = 125886228764779,
				tex = "MeshyEnvironment",
				size = { 5.430, 9.000, 2.604 },
				at = { 0.000, 4.500, 0.000 },
			},
		},
		Fence_WoodX = {
			{
				mesh = 74922221897615,
				tex = "MeshyEnvironment",
				size = { 5.470, 3.200, 0.903 },
				at = { 0.000, 1.600, 0.000 },
			},
		},
		LampPost_Triple = {
			{
				mesh = 103321161270152,
				tex = "MeshyEnvironment",
				size = { 6.909, 9.500, 2.217 },
				at = { 0.000, 4.750, 0.000 },
			},
		},
		Pillar_Lantern = {
			{
				mesh = 96982758101075,
				tex = "MeshyEnvironment",
				size = { 1.973, 5.400, 2.044 },
				at = { 0.000, 2.700, 0.000 },
			},
		},
		Pillar_GoldCap = {
			{
				mesh = 115869448833066,
				tex = "MeshyEnvironment",
				size = { 1.728, 4.500, 1.737 },
				at = { 0.000, 2.250, 0.000 },
			},
		},
		Wall_StonePosts = {
			{
				mesh = 79995891286630,
				tex = "MeshyEnvironment",
				size = { 6.782, 3.600, 1.598 },
				at = { 0.000, 1.800, 0.000 },
			},
		},
		Brazier_Fire = {
			{
				mesh = 122676103087072,
				tex = "MeshyEnvironment",
				size = { 2.819, 4.000, 2.819 },
				at = { 0.000, 2.000, 0.000 },
			},
		},
		Fountain_Tiered = {
			{
				mesh = 125339876375496,
				tex = "MeshyEnvironment",
				size = { 7.606, 6.500, 7.629 },
				at = { 0.000, 3.250, 0.000 },
			},
		},
		Bunting_Posts = {
			{
				mesh = 77618588309324,
				tex = "MeshyEnvironment",
				size = { 8.075, 4.600, 1.318 },
				at = { 0.000, 2.300, 0.000 },
			},
		},
		-- restaurant (the two signs lie flat: their board faces -Z and their post stands at one side)
		Sign_ChefShield = {
			{
				mesh = 79777727626921,
				tex = "MeshyRestaurant",
				size = { 6.639, 5.000, 0.941 },
				at = { 0.000, 0.000, -0.470 },
			},
		},
		Sign_OvalBlank = {
			{
				mesh = 102943997284469,
				tex = "MeshyRestaurant",
				size = { 5.370, 5.000, 0.883 },
				at = { 0.000, 0.000, -0.441 },
			},
		},
		Banner_ChefRed = {
			{
				mesh = 99095473831240,
				tex = "MeshyRestaurant",
				size = { 3.273, 5.000, 0.818 },
				at = { 0.000, 0.000, -0.409 },
			},
		},
		Banner_Blue = {
			{
				mesh = 134338934051779,
				tex = "MeshyRestaurant",
				size = { 3.198, 5.000, 0.775 },
				at = { 0.000, 0.000, -0.387 },
			},
		},
		ChefCrest_Slime = {
			{
				mesh = 124990619891752,
				tex = "MeshyRestaurant",
				size = { 5.189, 4.400, 1.411 },
				at = { 0.000, 0.000, -0.706 },
			},
		},
		ChefCrest_Ribbon = {
			{
				mesh = 72334803128436,
				tex = "MeshyRestaurant",
				size = { 5.891, 3.400, 1.638 },
				at = { 0.000, 0.000, -0.819 },
			},
		},
		Finial_GoldStone = {
			{
				mesh = 139502653787484,
				tex = "MeshyRestaurant",
				size = { 1.889, 2.600, 1.889 },
				at = { 0.000, 1.300, 0.000 },
			},
		},
		Dormer_RedRoof = {
			{
				mesh = 79618188809926,
				tex = "MeshyRestaurant",
				size = { 5.357, 5.000, 5.619 },
				at = { 0.000, 0.000, -2.810 },
			},
		},
		Window_Arched = {
			{
				mesh = 87381471674360,
				tex = "MeshyRestaurant",
				size = { 3.969, 4.400, 3.335 },
				at = { 0.000, 0.000, -1.668 },
			},
		},
		Window_Shutters = {
			{
				mesh = 108904435396619,
				tex = "MeshyRestaurant",
				size = { 4.229, 4.200, 2.929 },
				at = { 0.000, 0.000, -1.464 },
			},
		},
		Window_Plain = {
			{
				mesh = 82017221291558,
				tex = "MeshyRestaurant",
				size = { 3.095, 3.600, 1.283 },
				at = { 0.000, 0.000, -0.642 },
			},
		},
		-- the owner's five windows, one an era (2026-11-18: "dùng chúng thay thế cho toàn bộ hệ thống cửa sổ cho các tòa
		-- nhà"): a log frame lashed with rope, green-painted timber with gold studs, a stone arch, riveted iron with a
		-- gear, marble with columns and a crown. Their panes are opened (his note, 2026-11-19: to be seen through from
		-- outside and inside): tools/blender/window_glass.py takes the lit pane and the back out (frames_pieces.glb)
		Window_Log = {
			{
				mesh = 117664464017399,
				tex = "MeshyWindowLog",
				size = { 3.419, 3.000, 0.935 },
				at = { 0.000, 0.000, -0.468 },
			},
		},
		Window_Green = {
			{
				mesh = 71594518990669,
				tex = "MeshyWindows",
				size = { 3.338, 3.000, 1.096 },
				at = { 0.000, 0.000, -0.548 },
			},
		},
		Window_StoneArch = {
			{
				mesh = 109170752670108,
				tex = "MeshyWindows",
				size = { 2.892, 3.000, 0.849 },
				at = { 0.000, 0.000, -0.425 },
			},
		},
		Window_Iron = {
			{
				mesh = 83261378788819,
				tex = "MeshyWindows",
				size = { 2.895, 3.000, 0.673 },
				at = { 0.000, 0.000, -0.337 },
			},
		},
		Window_Marble = {
			{
				mesh = 104869969807783,
				tex = "MeshyWindows",
				size = { 3.053, 3.000, 0.632 },
				at = { 0.000, 0.000, -0.316 },
			},
		},
		-- the glass in each window's opening (his notes, 2026-11-19: the panes are to be glass, seen through): a thin plate
		-- where the lit pane was, under the mullions, tools/blender/window_glass.py; Config.LibraryKit.WindowGlass
		Window_Log_Glass = {
			{ mesh = 82646237652432, tex = "", size = { 1.926, 1.453, 0.031 }, at = { 0.006, 0.044, -0.227 } },
		},
		Window_Green_Glass = {
			{ mesh = 92052119515307, tex = "", size = { 1.886, 1.478, 0.037 }, at = { 0.037, 0.077, -0.230 } },
		},
		Window_StoneArch_Glass = {
			{ mesh = 123125170368216, tex = "", size = { 1.437, 1.699, 0.020 }, at = { -0.005, -0.181, -0.071 } },
		},
		Window_Iron_Glass = {
			{ mesh = 126108333664678, tex = "", size = { 1.543, 1.331, 0.073 }, at = { -0.013, -0.311, -0.174 } },
		},
		Window_Marble_Glass = {
			{ mesh = 114591915852374, tex = "", size = { 1.424, 1.657, 0.091 }, at = { -0.022, -0.219, -0.110 } },
		},
		-- two plain windows in the era's own timber where an arch reads wrong, in a square timber frame (the owner,
		-- 2026-11-19: "làm cửa sổ hình vuông hoặc tròn sẽ đẹp hơn"): no picture, painted L.beam by the module, their glass
		-- beside them as his windows have; tools/blender/window_framed.py
		Window_Square = {
			{ mesh = 115918593642666, tex = "", size = { 3.100, 2.980, 0.660 }, at = { 0.000, -0.010, -0.330 } },
		},
		Window_Square_Glass = {
			{ mesh = 129770197793124, tex = "", size = { 1.960, 1.960, 0.020 }, at = { 0.000, 0.000, -0.180 } },
		},
		Window_Round = {
			{ mesh = 137497244221252, tex = "", size = { 3.000, 3.000, 0.490 }, at = { 0.000, 0.000, -0.245 } },
		},
		Window_Round_Glass = {
			{ mesh = 114403857812270, tex = "", size = { 2.260, 2.260, 0.020 }, at = { 0.000, 0.000, -0.180 } },
		},
		-- OUR WINDOWS: his five era windows remade by us (the owner, 2026-11-19: "thay cho toàn bộ những khung cửa sổ cũ
		-- tôi đưa cho bạn bằng khung bạn dựng đi"), each the window itself, its _Frame, its _Trim (rope or gold) and its
		-- _Glass, painted by the module; each keeps his window's opening, so it takes his place at his scale.
		-- tools/blender/window_framed.py
		Window_Lashed = {
			{ mesh = 114046425215959, tex = "", size = { 1.900, 1.430, 0.200 }, at = { 0.000, 0.045, -0.100 } },
		},
		Window_Lashed_Frame = {
			{ mesh = 79170762275672, tex = "", size = { 3.320, 2.520, 0.519 }, at = { 0.000, 0.040, -0.275 } },
		},
		Window_Lashed_Trim = {
			{ mesh = 129484402080962, tex = "", size = { 2.870, 2.420, 0.425 }, at = { 0.000, 0.035, -0.400 } },
		},
		Window_Lashed_Glass = {
			{ mesh = 84957567199202, tex = "", size = { 1.760, 1.290, 0.020 }, at = { 0.000, 0.045, -0.100 } },
		},
		Window_Painted = {
			{ mesh = 131568812639634, tex = "", size = { 1.800, 1.450, 0.200 }, at = { 0.000, 0.075, -0.100 } },
		},
		Window_Painted_Frame = {
			{ mesh = 122209642389574, tex = "", size = { 3.600, 2.720, 0.560 }, at = { 0.000, 0.000, -0.280 } },
		},
		Window_Painted_Trim = {
			{ mesh = 73155614708806, tex = "", size = { 2.881, 2.301, 0.200 }, at = { 0.000, 0.090, -0.340 } },
		},
		Window_Painted_Glass = {
			{ mesh = 135691977074095, tex = "", size = { 1.660, 1.310, 0.020 }, at = { 0.000, 0.075, -0.100 } },
		},
		Window_Arch = {
			{ mesh = 122442667393088, tex = "", size = { 1.400, 1.690, 0.240 }, at = { 0.000, -0.185, -0.140 } },
		},
		Window_Arch_Frame = {
			{ mesh = 86376527431033, tex = "", size = { 2.720, 2.630, 0.620 }, at = { 0.000, -0.015, -0.310 } },
		},
		Window_Arch_Trim = {
			{ mesh = 110401395450806, tex = "", size = { 1.347, 2.113, 0.530 }, at = { 0.000, 0.053, -0.465 } },
		},
		Window_Arch_Glass = {
			{ mesh = 92274662957994, tex = "", size = { 1.240, 1.530, 0.020 }, at = { 0.000, -0.185, -0.130 } },
		},
		Window_Riveted = {
			{ mesh = 94902535473843, tex = "", size = { 1.480, 1.320, 0.200 }, at = { 0.000, -0.310, -0.100 } },
		},
		Window_Riveted_Frame = {
			{ mesh = 95151926365366, tex = "", size = { 2.640, 2.060, 0.420 }, at = { 0.000, -0.260, -0.210 } },
		},
		Window_Riveted_Trim = {
			{ mesh = 105016348577484, tex = "", size = { 2.085, 2.541, 0.370 }, at = { 0.000, 0.098, -0.285 } },
		},
		Window_Riveted_Glass = {
			{ mesh = 71911357466259, tex = "", size = { 1.360, 1.200, 0.020 }, at = { 0.000, -0.310, -0.100 } },
		},
		Window_Palace = {
			{ mesh = 85558764013806, tex = "", size = { 1.360, 1.630, 0.200 }, at = { 0.000, -0.215, -0.100 } },
		},
		Window_Palace_Frame = {
			{ mesh = 111970113279738, tex = "", size = { 3.200, 2.990, 0.500 }, at = { 0.000, 0.045, -0.250 } },
		},
		Window_Palace_Trim = {
			{ mesh = 118392791007455, tex = "", size = { 3.080, 2.570, 0.480 }, at = { 0.000, 0.255, -0.240 } },
		},
		Window_Palace_Glass = {
			{ mesh = 128430853504469, tex = "", size = { 1.240, 1.510, 0.020 }, at = { 0.000, -0.215, -0.100 } },
		},
		-- THE LANDMARKS' BODIES FROM BLENDER (the owner, 2026-11-17: every building rebuilt in Blender): an era's whole
		-- shell, one mesh a material, painted by the game. tools/blender/landmark_bodies.py prints these rows; they are
		-- here because this list, not Config's, is the one with room to grow. Held by the middle of the front wall's foot.
		GranaryBody1_Stone = {
			{ mesh = 96844837701596, tex = "", size = { 25.15, 1.75, 25.34 }, at = { -3.775, 0.875, 6.93 } },
		},
		GranaryBody1_Plaster = { { mesh = 128436232758792, tex = "", size = { 17, 18.43, 18 }, at = { 0, 10.965, 9 } } },
		GranaryBody1_Timber = {
			{ mesh = 78492725220001, tex = "", size = { 25.2, 20.98, 22.61 }, at = { -3.62, 10.49, 7.195 } },
		},
		GranaryBody1_Thatch = {
			{ mesh = 71871306304741, tex = "", size = { 27.93, 12.755, 21.68 }, at = { -3.175, 10.072, 9 } },
		},
		GranaryBody1_Planks = {
			{ mesh = 126955844369428, tex = "", size = { 9.619, 10.07, 22.358 }, at = { 0, 6.265, 7.091 } },
		},
		GranaryBody1_Iron = {
			{ mesh = 140500040760613, tex = "", size = { 25.432, 19.506, 22.24 }, at = { -3.62, 10.82, 7.476 } },
		},
		-- (the hamlet's silo, held by the middle of its foot)
		GranarySilo1_Stone = { { mesh = 72053765471832, tex = "", size = { 6.054, 1.7, 6.054 }, at = { 0, 0.875, 0 } } },
		GranarySilo1_Timber = {
			{ mesh = 102612896962262, tex = "", size = { 5.58, 12.93, 5.58 }, at = { 0, 8.215, 0 } },
		},
		GranarySilo1_Planks = {
			{ mesh = 80715879197518, tex = "", size = { 5.326, 12.65, 5.326 }, at = { 0, 8.075, 0 } },
		},
		GranarySilo1_Iron = {
			{ mesh = 92212651702696, tex = "", size = { 5.54, 12.45, 5.54 }, at = { 0, 8.075, 0 } },
		},
		GranarySilo1_Rivet = {
			{ mesh = 71634577329851, tex = "", size = { 5.796, 12.271, 5.796 }, at = { 0, 8.2, 0 } },
		},
		-- (eras 2 to 5: a mesh is one colour field of the module's Look; two fields of one colour share a mesh. Era 2
		-- remodelled 2026-11-18: its own builder, `granary2`, and a silo on stilts)
		GranaryBody2_Stone = {
			{ mesh = 80359183446912, tex = "", size = { 37.05, 2.2, 29.44 }, at = { 1.275, 1.1, 8.18 } },
		},
		GranaryBody2_Wall = {
			{ mesh = 121574981423925, tex = "", size = { 29.5, 25.964, 21 }, at = { 4.75, 15.182, 10.5 } },
		},
		GranaryBody2_Beam = {
			{ mesh = 120723876474943, tex = "", size = { 31.6, 19.693, 22.774 }, at = { 4.6, 11.046, 10.903 } },
		},
		GranaryBody2_Board = {
			{ mesh = 99428608963191, tex = "", size = { 18.9, 18.964, 9 }, at = { 0, 19.482, 7.2 } },
		},
		GranaryBody2_Surround = {
			{ mesh = 89889363039173, tex = "", size = { 20.387, 11, 21.937 }, at = { -0.194, 5.5, 10.419 } },
		},
		GranaryBody2_Roof = {
			{ mesh = 87089078536768, tex = "", size = { 38.31, 16.563, 24.872 }, at = { 1.439, 13.734, 10.978 } },
		},
		GranaryBody2_Door = {
			{ mesh = 85759246444264, tex = "", size = { 23.117, 22.2, 27.886 }, at = { -5.81, 11.8, 9.067 } },
		},
		GranaryBody2_Band = {
			{ mesh = 108853193117402, tex = "", size = { 37.154, 26.477, 26.284 }, at = { 1.507, 15.318, 8.442 } },
		},
		GranaryBody2_TowerCap = {
			{ mesh = 84710922560438, tex = "", size = { 9.5, 4.72, 9.5 }, at = { 0, 31.324, 7.2 } },
		},
		-- (the village's silo on its stilts, held by the middle of its foot)
		GranarySilo2_Stone = { { mesh = 75400572573394, tex = "", size = { 7.3, 0.6, 7.3 }, at = { 0, 0.3, 0 } } },
		GranarySilo2_Timber = {
			{ mesh = 122231530511521, tex = "", size = { 7.22, 22.3, 7.22 }, at = { 0, 11.75, 0 } },
		},
		GranarySilo2_Planks = {
			{ mesh = 124221633964848, tex = "", size = { 6.929, 9.8, 6.929 }, at = { 0, 17.7, 0 } },
		},
		GranarySilo2_Iron = { { mesh = 117268916789776, tex = "", size = { 7.16, 9.6, 7.16 }, at = { 0, 17.7, 0 } } },
		GranarySilo2_Rivet = {
			{ mesh = 114087685314850, tex = "", size = { 7.46, 7.509, 7.46 }, at = { 0, 16.75, 0 } },
		},
		-- (the town's, remodelled 2026-11-19 on its four-side sheet: granary3, its own builder)
		GranaryBody3_Stone = {
			{ mesh = 102137715770670, tex = "", size = { 37.05, 1.2, 30.14 }, at = { -0.725, 0.6, 9.63 } },
		},
		GranaryBody3_Wall = {
			{ mesh = 78343313160810, tex = "", size = { 28.5, 23.148, 23 }, at = { 3.25, 14.574, 11.5 } },
		},
		GranaryBody3_Lower = {
			{ mesh = 136614322741522, tex = "", size = { 28.7, 8.4, 23.2 }, at = { 3.25, 5.4, 11.5 } },
		},
		GranaryBody3_Beam = {
			{ mesh = 136670665592294, tex = "", size = { 37.346, 26.248, 24.624 }, at = { -0.689, 13.824, 11.172 } },
		},
		GranaryBody3_Surround = {
			{ mesh = 102495379352700, tex = "", size = { 22.44, 9.54, 23.97 }, at = { 0, 4.8, 11.335 } },
		},
		GranaryBody3_Roof = {
			{ mesh = 87587845554362, tex = "", size = { 38.258, 25.065, 25.809 }, at = { -0.577, 18.335, 11.351 } },
		},
		GranaryBody3_Door = {
			{ mesh = 122180940843956, tex = "", size = { 8.915, 5.849, 26.933 }, at = { 0, 4.155, 9.674 } },
		},
		GranaryBody3_Band = {
			{ mesh = 125503640782019, tex = "", size = { 37.174, 24.683, 27.201 }, at = { -0.503, 14.199, 9.983 } },
		},
		-- (the town's silo in its timber frame, and its corner tower, each held by the middle of its foot)
		GranarySilo3_Stone = { { mesh = 80889358844547, tex = "", size = { 7, 22.1, 7 }, at = { 0, 11.05, 0 } } },
		GranarySilo3_Timber = { { mesh = 96338837315154, tex = "", size = { 6.8, 8.1, 6.8 }, at = { 0, 4.65, 0 } } },
		GranarySilo3_Planks = { { mesh = 94619546868262, tex = "", size = { 5.7, 21.6, 5.7 }, at = { 0, 10.8, 0 } } },
		GranarySilo3_Iron = {
			{ mesh = 126086590883841, tex = "", size = { 7.08, 15.193, 7.08 }, at = { 0, 12.204, 0 } },
		},
		GranarySilo3_Gold = { { mesh = 133437292125760, tex = "", size = { 6.3, 0.7, 6.3 }, at = { 0, 11.25, 0 } } },
		GranaryTurret3_Stone = { { mesh = 100274932295097, tex = "", size = { 7.8, 17.9, 7.8 }, at = { 0, 10.15, 0 } } },
		GranaryTurret3_Plaster = {
			{ mesh = 133392139450496, tex = "", size = { 8.1, 19.5, 8.1 }, at = { 0, 9.75, 0 } },
		},
		GranaryTurret3_Timber = { { mesh = 113421593735216, tex = "", size = { 7.1, 14.76, 7.1 }, at = { 0, 8.7, 0 } } },
		GranaryBody4_Stone = {
			{ mesh = 129011809924022, tex = "", size = { 41.19, 2.65, 30.64 }, at = { 1.345, 1.325, 8.18 } },
		},
		GranaryBody4_Beam = {
			{ mesh = 102975304941219, tex = "", size = { 44.437, 28.52, 28.841 }, at = { 0.082, 14.96, 9.129 } },
		},
		GranaryBody4_Roof = {
			{ mesh = 95469043129751, tex = "", size = { 32.743, 14.406, 24.4 }, at = { -3.288, 13.818, 11.2 } },
		},
		GranaryBody4_Door = {
			{ mesh = 135756370180534, tex = "", size = { 12.905, 8.45, 27.607 }, at = { 0, 5.455, 8.337 } },
		},
		GranaryBody4_Band = {
			{ mesh = 127407555819927, tex = "", size = { 41.49, 22.535, 24.36 }, at = { 1.655, 17.845, 11 } },
		},
		GranarySilo4_Stone = { { mesh = 82331102641863, tex = "", size = { 7.2, 0.6, 7.2 }, at = { 0, 0.3, 0 } } },
		GranarySilo4_Iron = { { mesh = 105513514494016, tex = "", size = { 7, 15.4, 7 }, at = { 0, 8.3, 0 } } },
		GranarySilo4_Gold = {
			{ mesh = 118466256822326, tex = "", size = { 7.141, 14.719, 7.141 }, at = { 0, 8.445, 0 } },
		},
		GranaryPipes4_Copper = {
			{ mesh = 109878293942368, tex = "", size = { 16.403, 4.002, 3.3 }, at = { -15.358, 17.359, 22.29 } },
		},
		GranaryPipes4_Gold = {
			{ mesh = 122772938303749, tex = "", size = { 16.938, 4.43, 3.41 }, at = { -15.379, 17.299, 22.085 } },
		},
		GranaryBody5_Stone = {
			{ mesh = 127773394794577, tex = "", size = { 40.37, 1.2, 27.12 }, at = { 1.135, 0.6, 8.76 } },
		},
		GranaryBody5_Wall = {
			{ mesh = 119235504385582, tex = "", size = { 39.72, 24.56, 23.87 }, at = { 1.36, 13.48, 10.365 } },
		},
		GranaryBody5_Beam = {
			{ mesh = 137285883292440, tex = "", size = { 40.65, 26.31, 24.65 }, at = { 1.325, 13.155, 10.325 } },
		},
		GranaryBody5_Board = {
			{ mesh = 115915629704924, tex = "", size = { 40.93, 24.72, 25.05 }, at = { 1.2, 13.38, 10.625 } },
		},
		GranaryBody5_Roof = {
			{ mesh = 132193206804978, tex = "", size = { 40.888, 12.385, 24.1 }, at = { 1.214, 13.135, 11 } },
		},
		GranaryBody5_Door = {
			{ mesh = 95416147398650, tex = "", size = { 11.972, 8.44, 21.333 }, at = { 0, 5.46, 11.473 } },
		},
		GranaryBody5_Glass = {
			{ mesh = 99059005703440, tex = "", size = { 5.872, 1.9, 7.766 }, at = { -6.447, 18.75, 15 } },
		},
		GranarySilo5_Stone = { { mesh = 89496869941819, tex = "", size = { 8.1, 1, 8.1 }, at = { 0, 0.5, 0 } } },
		GranarySilo5_Planks = { { mesh = 86490665067389, tex = "", size = { 6, 14.1, 6 }, at = { 0, 8.05, 0 } } },
		GranarySilo5_Iron = { { mesh = 108550478879229, tex = "", size = { 8.34, 14.7, 8.34 }, at = { 0, 8.65, 0 } } },
		GranarySilo5_Gold = { { mesh = 106152511359314, tex = "", size = { 8.16, 14.5, 8.16 }, at = { 0, 8.25, 0 } } },
		-- The Kitchen's five era bodies (tools/blender/landmark_bodies.py: `kitchen1` for era 1, `kitchen_set` for the
		-- rest), and era 1's four parts a level switches: the open truss of its first levels, the plaster gable that
		-- closes it, the chimney's upper stack, the straw lean-to.
		KitchenBody1_Stone = {
			{ mesh = 122897613041463, tex = "", size = { 27.4, 0.24, 26.7 }, at = { 0, 0.12, 8.35 } },
		},
		KitchenBody1_Wall = {
			{ mesh = 115229326832623, tex = "", size = { 28.6, 28.674, 27.3 }, at = { 0, 15.237, 8.65 } },
		},
		KitchenBody1_Lower = {
			{ mesh = 91252609792223, tex = "", size = { 28.7, 24.624, 27.65 }, at = { 0, 13.212, 8.775 } },
		},
		KitchenBody1_Beam = {
			{ mesh = 70464440717045, tex = "", size = { 29.72, 34.02, 32.5 }, at = { 0, 17.01, 8.65 } },
		},
		KitchenBody1_Roof = {
			{ mesh = 92586387520059, tex = "", size = { 35.458, 16.128, 34.38 }, at = { 0, 25.056, 8.65 } },
		},
		KitchenBody1_Chimney = {
			{ mesh = 72881670362249, tex = "", size = { 29.578, 33.32, 12.743 }, at = { 9.389, 16.66, 15.349 } },
		},
		KitchenBody1_Iron = {
			{ mesh = 70858506198458, tex = "", size = { 14.599, 24.688, 19.534 }, at = { 0, 14.464, 13.255 } },
		},
		KitchenBody2_Stone = {
			{ mesh = 80488242027713, tex = "", size = { 30.95, 1.8, 34.8 }, at = { 0.275, 0.9, 11.5 } },
		},
		KitchenBody2_Wall = {
			{ mesh = 92113048302326, tex = "", size = { 30.05, 29.608, 33.7 }, at = { 0.725, 15.044, 11.5 } },
		},
		KitchenBody2_Lower = {
			{ mesh = 114356772239682, tex = "", size = { 27.5, 30.351, 34.8 }, at = { 0, 15.416, 11.5 } },
		},
		KitchenBody2_Beam = {
			{ mesh = 118663388458526, tex = "", size = { 30.052, 30.588, 34.452 }, at = { 0, 15.294, 11.5 } },
		},
		KitchenBody2_Roof = {
			{ mesh = 83210230238302, tex = "", size = { 32.219, 15.54, 39.468 }, at = { 0, 25.198, 11.5 } },
		},
		KitchenBody2_Shutters = {
			{ mesh = 93808763912086, tex = "", size = { 25.545, 27.995, 34.788 }, at = { -1.938, 16.074, 11.5 } },
		},
		KitchenBody2_Chimney = {
			{ mesh = 138098306348465, tex = "", size = { 6.579, 37.25, 7.579 }, at = { 18.9, 18.675, 7.3 } },
		},
		KitchenBody2_Cap = {
			{ mesh = 139558790385126, tex = "", size = { 7.6, 35.57, 8.6 }, at = { 18.9, 17.785, 7.3 } },
		},
		KitchenLean2_Stone = {
			{ mesh = 85436743655321, tex = "", size = { 12.3, 0.6, 16.8 }, at = { -21.05, 0.3, 1 } },
		},
		KitchenLean2_Lower = {
			{ mesh = 79926311102430, tex = "", size = { 14.204, 14.972, 16 }, at = { -21.402, 8.086, 1 } },
		},
		KitchenLean2_Roof = {
			{ mesh = 133820782117546, tex = "", size = { 14.971, 5.933, 16.4 }, at = { -21.608, 14.199, 1 } },
		},
		KitchenLean2_Shutters = {
			{ mesh = 106396950314487, tex = "", size = { 10.488, 3.64, 15.225 }, at = { -21.744, 11.429, 1.022 } },
		},
		KitchenAwning2_Roof = {
			{ mesh = 139977493233478, tex = "", size = { 14.56, 5.2, 17.12 }, at = { -21.58, 14, 1 } },
		},
		KitchenAwning2_Cap = {
			{ mesh = 111122202312161, tex = "", size = { 14.56, 5.2, 17.12 }, at = { -21.58, 14, 1 } },
		},
		KitchenWing2_Stone = {
			{ mesh = 85870494536569, tex = "", size = { 8.7, 1.8, 15.6 }, at = { -19.25, 0.9, 17.9 } },
		},
		KitchenWing2_Wall = {
			{ mesh = 85156172683168, tex = "", size = { 9.225, 24.082, 15.6 }, at = { -18.8, 13.841, 17.9 } },
		},
		KitchenWing2_Beam = {
			{ mesh = 100818802184397, tex = "", size = { 10.532, 24.703, 16.452 }, at = { -18.8, 14.151, 17.9 } },
		},
		KitchenWing2_Roof = {
			{ mesh = 124048297279144, tex = "", size = { 11.334, 6.467, 17.269 }, at = { -19.303, 25.103, 17.9 } },
		},
		KitchenWing2_Shutters = {
			{ mesh = 98280305839505, tex = "", size = { 0.47, 4.429, 16.788 }, at = { -18.8, 23.891, 17.9 } },
		},
		KitchenDormer2_Wall = { { mesh = 106963641772226, tex = "", size = { 20, 6.553, 7 }, at = { 0, 25.476, 3.4 } } },
		KitchenDormer2_Beam = {
			{ mesh = 135926876088725, tex = "", size = { 21.452, 6.335, 8.452 }, at = { 0, 26.068, 3.4 } },
		},
		KitchenDormer2_Roof = {
			{ mesh = 86477514616598, tex = "", size = { 21.359, 4.882, 9.376 }, at = { 0, 28.108, 3.4 } },
		},
		KitchenDormer2_Shutters = {
			{ mesh = 139442173855237, tex = "", size = { 21.788, 3.7, 6.77 }, at = { 0, 27.126, 3.4 } },
		},
		KitchenBody3_Stone = {
			{ mesh = 102834215705425, tex = "", size = { 43.1, 0.24, 34.4 }, at = { -1.85, 0.12, 12.2 } },
		},
		KitchenBody3_Wall = {
			{ mesh = 126300725087509, tex = "", size = { 44.3, 17.425, 35 }, at = { -1.85, 22.113, 12.5 } },
		},
		KitchenBody3_Lower = {
			{ mesh = 74939274905978, tex = "", size = { 44.9, 14.5, 35.6 }, at = { -1.85, 7.25, 12.5 } },
		},
		KitchenBody3_Beam = {
			{ mesh = 109865921448480, tex = "", size = { 46.001, 30.603, 36.452 }, at = { -1.725, 16.301, 12.5 } },
		},
		KitchenBody3_Board = {
			{ mesh = 76401821911440, tex = "", size = { 37.315, 31.263, 36.8 }, at = { -4.743, 15.871, 12.5 } },
		},
		KitchenBody3_Roof = {
			{ mesh = 97790840188418, tex = "", size = { 46.996, 20.584, 38.671 }, at = { -1.85, 23.656, 12.5 } },
		},
		KitchenBody3_Frame = {
			{ mesh = 95584859417626, tex = "", size = { 36.72, 9.853, 36 }, at = { -6.06, 11.167, 12.483 } },
		},
		KitchenBody3_Chimney = {
			{ mesh = 99507600432329, tex = "", size = { 6.95, 37.3, 9.6 }, at = { 23.625, 18.65, 7.4 } },
		},
		KitchenBody3_Cap = {
			{ mesh = 135615720114344, tex = "", size = { 29.85, 36.2, 27.619 }, at = { 12.375, 19.6, 16.21 } },
		},
		KitchenBody3_Iron = {
			{ mesh = 105516566983254, tex = "", size = { 45.129, 29.458, 36.788 }, at = { -2.329, 16.32, 12.5 } },
		},
		KitchenTurret3_Beam = {
			{ mesh = 133441567336452, tex = "", size = { 8.1, 9.071, 8.1 }, at = { 27, 23.415, 3.3 } },
		},
		KitchenTurret3_Board = {
			{ mesh = 121557867129160, tex = "", size = { 8.247, 5.3, 8.247 }, at = { 27, 24.95, 3.3 } },
		},
		KitchenTurret3_Roof = {
			{ mesh = 111760226350644, tex = "", size = { 9.948, 5.4, 9.948 }, at = { 27, 30.6, 3.3 } },
		},
		KitchenTurret3_Glass = {
			{ mesh = 85448762941713, tex = "", size = { 7.43, 2.9, 7.43 }, at = { 27, 25.35, 3.3 } },
		},
		KitchenTurret3_Gold = {
			{ mesh = 112640124475150, tex = "", size = { 8.136, 16.47, 8.136 }, at = { 27, 27.565, 3.3 } },
		},
		-- (kitchen4's rebuild, 2026-11-23: every slot is new, uploaded by the owner)
		KitchenBody4_Stone = {
			{ mesh = 101757044120709, tex = "", size = { 27.4, 0.24, 35.4 }, at = { 0, 0.12, 12.7 } },
		},
		KitchenBody4_Wall = {
			{ mesh = 139164483292992, tex = "", size = { 28.6, 13.3, 34.5 }, at = { 0, 20.05, 13.15 } },
		},
		KitchenBody4_Lower = { { mesh = 84788976372726, tex = "", size = { 28.8, 13.4, 36.2 }, at = { 0, 6.7, 13 } } },
		KitchenBody4_Beam = {
			{ mesh = 77970785171495, tex = "", size = { 30.2, 27.1, 37.452 }, at = { 0, 13.55, 13 } },
		},
		KitchenBody4_Board = { { mesh = 91636761466613, tex = "", size = { 3.9, 3.8, 0.12 }, at = { 0, 3.4, 30.84 } } },
		KitchenBody4_Roof = {
			{ mesh = 127954031329561, tex = "", size = { 9.839, 4.207, 33.275 }, at = { 0, 25.215, 13 } },
		},
		KitchenBody4_Frame = {
			{ mesh = 133331009369165, tex = "", size = { 29.2, 10.145, 36.717 }, at = { 0, 5.073, 13.058 } },
		},
		KitchenBody4_Glass = { { mesh = 109911593058643, tex = "", size = { 8.6, 2.9, 32 }, at = { 0, 21.35, 13 } } },
		KitchenBody4_Shutters = {
			{ mesh = 80075386532766, tex = "", size = { 4.2, 8.56, 0.36 }, at = { 0, 4.52, 30.68 } },
		},
		KitchenBody4_Chimney = { { mesh = 73135700522509, tex = "", size = { 7, 30, 7.8 }, at = { 17, 15, 16 } } },
		KitchenBody4_Cap = {
			{ mesh = 99047252479352, tex = "", size = { 20.18, 26.057, 19.019 }, at = { 10.61, 16.172, 21.51 } },
		},
		KitchenBody4_Gold = {
			{ mesh = 80664886424117, tex = "", size = { 5.25, 0.6, 6.1 }, at = { 16.625, 28.1, 16 } },
		},
		KitchenBody4_Iron = {
			{ mesh = 105202548177687, tex = "", size = { 30.388, 25.533, 37.788 }, at = { 0, 14.357, 13 } },
		},
		KitchenBody5_Stone = {
			{ mesh = 109826536657388, tex = "", size = { 29.2, 13.08, 40.6 }, at = { 0, 6.54, 15 } },
		},
		KitchenBody5_Wall = {
			{ mesh = 139444288680724, tex = "", size = { 48.17, 22.226, 42.07 }, at = { -9.285, 11.113, 14.465 } },
		},
		KitchenBody5_Beam = {
			{ mesh = 91596402814431, tex = "", size = { 55.45, 29.2, 42.65 }, at = { -6.075, 14.6, 14.325 } },
		},
		KitchenBody5_Shutters = {
			{ mesh = 135033329475921, tex = "", size = { 3.96, 6.7, 0.16 }, at = { 0, 3.65, 35.08 } },
		},
		KitchenBody5_Gold = {
			{ mesh = 127570147551060, tex = "", size = { 55.4, 28.15, 42.65 }, at = { -6, 15.375, 14.325 } },
		},
		KitchenBody5_Roof = {
			{ mesh = 73225229298445, tex = "", size = { 29.709, 8.117, 41.505 }, at = { 0, 18.869, 14.802 } },
		},
		KitchenBody5_Chimney = {
			{ mesh = 124425668981993, tex = "", size = { 7.5, 25.8, 7.5 }, at = { 17.6, 14.8, 10 } },
		},
		KitchenBody5_Cap = {
			{ mesh = 128596943226451, tex = "", size = { 8, 29.9, 8 }, at = { 17.6, 14.95, 10 } },
		},
		KitchenTruss1_Beam = {
			{ mesh = 70903884447529, tex = "", size = { 15.786, 9.534, 0.591 }, at = { 0, 24.067, -5.193 } },
		},
		KitchenTruss1_Iron = {
			{ mesh = 76480229729176, tex = "", size = { 16.959, 6.909, 0.31 }, at = { -0.021, 21.65, -5.567 } },
		},
		KitchenGable1_Wall = {
			{ mesh = 113476288918674, tex = "", size = { 22.831, 10.274, 0.6 }, at = { 0, 24.437, -4.7 } },
		},
		KitchenGable1_Lower = {
			{ mesh = 140256537647414, tex = "", size = { 4.5, 5.524, 0.35 }, at = { 0, 22.762, -5.125 } },
		},
		KitchenGable1_Beam = {
			{ mesh = 120536017321545, tex = "", size = { 7.3, 9.534, 0.548 }, at = { 0, 24.067, -5.174 } },
		},
		KitchenGable1_Iron = {
			{ mesh = 71418821858724, tex = "", size = { 6.989, 8.613, 0.172 }, at = { -0.021, 22.502, -5.636 } },
		},
		KitchenStack1_Chimney = {
			{ mesh = 135815566662478, tex = "", size = { 8.889, 6.05, 8.911 }, at = { 19.44, 36.345, 13.997 } },
		},
		-- (era 1's straw lean-to over the table, its stone pads, posts and braces)
		KitchenLean1_Stone = {
			{ mesh = 110058198865319, tex = "", size = { 8.2, 0.5, 14.6 }, at = { -20.8, 0.25, 2.4 } },
		},
		KitchenLean1_Beam = {
			{ mesh = 87513943662469, tex = "", size = { 12.557, 13.644, 14.6 }, at = { -20.578, 7.322, 2.4 } },
		},
		KitchenLean1_Roof = {
			{ mesh = 75578939137799, tex = "", size = { 13.908, 7.037, 15 }, at = { -20.886, 11.832, 2.4 } },
		},
		-- The Garden's house as Blender bodies (tools/blender/landmark_bodies.py): one body an era, and the pieces a
		-- level switches (era 1's open truss, closed gable and lean-to; era 3's roof, or its upper storey under it).
		GardenBody1_Stone = {
			{ mesh = 83448912549865, tex = "", size = { 11.5, 0.97, 10.7 }, at = { 0, 0.685, 23.5 } },
		},
		GardenBody1_Wall = {
			{ mesh = 91181303677051, tex = "", size = { 10.8, 6.64, 8.9 }, at = { 0, 5.93, 24.05 } },
		},
		GardenBody1_Lower = {
			{ mesh = 84002250402481, tex = "", size = { 10.9, 4.58, 10.11 }, at = { 0, 2.49, 23.505 } },
		},
		GardenBody1_Beam = {
			{ mesh = 124597573793593, tex = "", size = { 11.445, 9.05, 10.645 }, at = { 0, 4.725, 23.5 } },
		},
		GardenBody1_Iron = {
			{ mesh = 121265719350406, tex = "", size = { 5.785, 6.613, 0.361 }, at = { 0.011, 5.523, 28.728 } },
		},
		GardenBody1_Board = {
			{ mesh = 131843267458424, tex = "", size = { 2.4, 3.03, 0.16 }, at = { 0, 2.615, 28.58 } },
		},
		GardenBody1_Roof = {
			{ mesh = 124594201465347, tex = "", size = { 13.98, 6.713, 13.18 }, at = { 0, 8.423, 23.5 } },
		},
		GardenBody2_Wall = {
			{ mesh = 124142725227526, tex = "", size = { 13, 11.551, 10 }, at = { 0, 5.976, 23.5 } },
		},
		GardenBody2_Beam = {
			{ mesh = 113068877447428, tex = "", size = { 14.6, 11.551, 10.9 }, at = { 0, 5.976, 23.45 } },
		},
		GardenBody2_Gold = {
			{ mesh = 121732503290757, tex = "", size = { 0.18, 0.18, 0.14 }, at = { 0.55, 1.71, 28.63 } },
		},
		GardenBody2_Board = {
			{ mesh = 90461651502074, tex = "", size = { 10.01, 4.8, 10.42 }, at = { -4.155, 2.6, 23.45 } },
		},
		GardenBody2_Roof = {
			{ mesh = 117679135154925, tex = "", size = { 15.198, 6.744, 11.8 }, at = { 0, 9.928, 23.5 } },
		},
		GardenBody2_Glass = {
			{ mesh = 94642517240914, tex = "", size = { 0.9, 0.8, 0.04 }, at = { 0, 2.6, 28.58 } },
		},
		GardenBody2_Iron = {
			{ mesh = 75516686218268, tex = "", size = { 4.517, 4.608, 10.972 }, at = { 0.011, 9.273, 23.5 } },
		},
		GardenDormer2_Wall = {
			{ mesh = 88013307743544, tex = "", size = { 3.2, 1.002, 1.9 }, at = { 3.12, 9.251, 21.44 } },
		},
		GardenDormer2_Beam = {
			{ mesh = 129296218105970, tex = "", size = { 3.6, 2.727, 2.8 }, at = { 3.32, 8.764, 21.44 } },
		},
		GardenDormer2_Roof = {
			{ mesh = 95064670765565, tex = "", size = { 3.518, 1.723, 3.526 }, at = { 3.472, 10.012, 21.44 } },
		},
		GardenDormer2_Glass = {
			{ mesh = 98214318185459, tex = "", size = { 0.06, 0.95, 1.24 }, at = { 4.45, 8.775, 21.44 } },
		},
		GardenDormer2_Iron = {
			{ mesh = 76914470407603, tex = "", size = { 0.096, 0.228, 0.217 }, at = { 5.158, 9.94, 21.429 } },
		},
		GardenBody3_Stone = {
			{ mesh = 92886468373872, tex = "", size = { 18.16, 0.8, 10.4 }, at = { -1.68, 0.6, 23.5 } },
		},
		GardenBody3_Lower = {
			{ mesh = 87863506517725, tex = "", size = { 17.9, 5.4, 10.2 }, at = { -1.65, 2.9, 23.5 } },
		},
		GardenBody3_Gold = {
			{ mesh = 99973183576099, tex = "", size = { 0.18, 0.18, 0.14 }, at = { -0.54, 1.79, 28.63 } },
		},
		GardenBody3_Board = {
			{ mesh = 121712529278101, tex = "", size = { 1.64, 2.97, 0.26 }, at = { 0, 1.685, 28.53 } },
		},
		GardenBody3_Roof = {
			{ mesh = 70497758932240, tex = "", size = { 4.131, 1.355, 8.6 }, at = { -9.182, 3.436, 23.9 } },
		},
		GardenBody3_Frame = {
			{ mesh = 81341000350899, tex = "", size = { 14.64, 4.77, 10.74 }, at = { 0, 3.215, 23.45 } },
		},
		GardenBody4_Stone = {
			{ mesh = 135764652125517, tex = "", size = { 19.4, 1.1, 11 }, at = { 0, 0.75, 23.5 } },
		},
		GardenBody4_Wall = {
			{ mesh = 106462204922340, tex = "", size = { 18, 10.4, 10.02 }, at = { 0, 6.4, 23.56 } },
		},
		GardenBody4_Beam = {
			{ mesh = 105509384905384, tex = "", size = { 19.452, 11.7, 11.452 }, at = { 0, 6.05, 23.5 } },
		},
		GardenBody4_Gold = {
			{ mesh = 140459674597062, tex = "", size = { 19.652, 12.55, 12.151 }, at = { 0, 7.975, 23.5 } },
		},
		GardenBody4_Board = {
			{ mesh = 90163460597004, tex = "", size = { 3.4, 4.2, 0.25 }, at = { 0, 2.3, 28.375 } },
		},
		GardenBody4_Iron = {
			{ mesh = 76535662251546, tex = "", size = { 19.62, 7.547, 11.62 }, at = { 0, 7.1, 23.5 } },
		},
		GardenBody4_Copper = {
			{ mesh = 102517912491266, tex = "", size = { 13.333, 1.582, 0.56 }, at = { 0, 10.225, 23.5 } },
		},
		GardenBody5_Stone = {
			{ mesh = 135178785954180, tex = "", size = { 20.6, 6.8, 12.8 }, at = { 0, 3.6, 22 } },
		},
		GardenBody5_Wall = {
			{ mesh = 134326055838864, tex = "", size = { 20, 12.318, 12.55 }, at = { 0, 6.359, 22.375 } },
		},
		GardenBody5_Beam = {
			{ mesh = 139481083427214, tex = "", size = { 20.2, 7.75, 10.6 }, at = { 0, 4.075, 23.5 } },
		},
		GardenBody5_Gold = {
			{ mesh = 135580260810596, tex = "", size = { 20.84, 12.881, 13.44 }, at = { 0, 6.64, 22.55 } },
		},
		GardenBody5_Roof = {
			{ mesh = 93604227840945, tex = "", size = { 13.321, 3.868, 13 }, at = { 0, 11.093, 22.55 } },
		},
		GardenBody5_Glass = {
			{ mesh = 121084331684782, tex = "", size = { 20.12, 3.2, 5.21 }, at = { 0, 3.9, 25.555 } },
		},
		GardenTruss1_Beam = {
			{ mesh = 125981403511340, tex = "", size = { 7.49, 2.64, 0.443 }, at = { 0, 7.93, 18.399 } },
		},
		GardenTruss1_Iron = {
			{ mesh = 70513081039816, tex = "", size = { 5.785, 2.709, 0.096 }, at = { -0.011, 7.475, 18.139 } },
		},
		GardenGable1_Wall = {
			{ mesh = 95606210898018, tex = "", size = { 6.9, 2.64, 0.6 }, at = { 0, 7.93, 18.8 } },
		},
		GardenGable1_Beam = {
			{ mesh = 81236689695832, tex = "", size = { 7.49, 2.64, 0.423 }, at = { 0, 7.93, 18.389 } },
		},
		GardenGable1_Iron = {
			{ mesh = 106150153389069, tex = "", size = { 5.785, 2.709, 0.096 }, at = { -0.011, 7.475, 18.139 } },
		},
		GardenLean1_Beam = {
			{ mesh = 101985884832624, tex = "", size = { 0.703, 3.6, 9.2 }, at = { -9.061, 2, 23.8 } },
		},
		GardenLean1_Roof = {
			{ mesh = 81522070041055, tex = "", size = { 5.088, 2.446, 9.4 }, at = { -7.646, 4.477, 23.8 } },
		},
		GardenRoof3_Wall = {
			{ mesh = 88240504112165, tex = "", size = { 11.8, 4.114, 10 }, at = { 0, 6.757, 23.5 } },
		},
		GardenRoof3_Beam = {
			{ mesh = 72501012142776, tex = "", size = { 12.6, 3.484, 10.8 }, at = { 0, 7.072, 23.5 } },
		},
		GardenRoof3_Roof = {
			{ mesh = 97987044721039, tex = "", size = { 15.699, 5.895, 11.123 }, at = { 0, 6.902, 23.5 } },
		},
		GardenRoof3_Iron = {
			{ mesh = 77205427468240, tex = "", size = { 12.772, 3.347, 10.972 }, at = { 0, 7.009, 23.5 } },
		},
		-- (the stone cornice under the eaves where the roof sits on the stone walls: no timber on masonry, 2026-11-22)
		GardenRoof3_Frame = {
			{ mesh = 80420379312567, tex = "", size = { 15.2, 0.474, 10.8 }, at = { 0, 3.663, 23.5 } },
		},
		GardenStorey3_Wall = {
			{ mesh = 106377570307810, tex = "", size = { 15, 7.414, 10.8 }, at = { 0, 8.907, 23.3 } },
		},
		GardenStorey3_Beam = {
			{ mesh = 124794774575758, tex = "", size = { 15.8, 7.944, 11.6 }, at = { 0, 8.642, 23.3 } },
		},
		GardenStorey3_Board = {
			{ mesh = 115534988145863, tex = "", size = { 14.8, 1.266, 0.733 }, at = { 0, 4.175, 18.275 } },
		},
		GardenStorey3_Roof = {
			{ mesh = 81429175909351, tex = "", size = { 16.288, 5.887, 11.923 }, at = { 0, 10.706, 23.3 } },
		},
		GardenStorey3_Iron = {
			{ mesh = 140557096309596, tex = "", size = { 13.372, 3.887, 11.772 }, at = { 0, 10.539, 23.3 } },
		},
		-- The Breeding House's hall as Blender bodies (tools/blender/landmark_bodies.py): a body an era with its side
		-- rooms, and the pieces a level switches (era 1's truss, gable, lean-to and chimney; era 2's right wing; era
		-- 3's roof or its storey).
		BreedingBody1_Stone = {
			{ mesh = 111517571663516, tex = "", size = { 14.697, 1.05, 11.697 }, at = { 0, 0.925, 25.5 } },
		},
		BreedingBody1_Wall = {
			{ mesh = 81936833565920, tex = "", size = { 14, 9.35, 10 }, at = { 0, 7.025, 26 } },
		},
		BreedingBody1_Lower = {
			{ mesh = 116351938853718, tex = "", size = { 14.1, 3.7, 10.06 }, at = { 0, 2.25, 26.03 } },
		},
		BreedingBody1_Beam = {
			{ mesh = 90433339510023, tex = "", size = { 14.64, 11.3, 11.64 }, at = { 0, 6.05, 25.5 } },
		},
		BreedingBody1_Gold = {
			{ mesh = 133418570868322, tex = "", size = { 0.36, 0.342, 0.087 }, at = { -0.62, 2.3, 31.12 } },
		},
		BreedingBody1_Board = {
			{ mesh = 76220273469406, tex = "", size = { 1.84, 2.4, 0.16 }, at = { 0, 2.4, 31.08 } },
		},
		BreedingBody1_Roof = {
			{ mesh = 87126248992958, tex = "", size = { 18.68, 6.07, 13.726 }, at = { 0, 10.415, 25.5 } },
		},
		BreedingBody1_Iron = {
			{ mesh = 95447622241508, tex = "", size = { 5.244, 3.769, 0.23 }, at = { 0.013, 8.806, 31.303 } },
		},
		BreedingBody2_Stone = {
			{ mesh = 109372288813575, tex = "", size = { 3.2, 0.42, 3.2 }, at = { 10.7, 11.99, 26 } },
		},
		BreedingBody2_Wall = {
			{ mesh = 107075949492767, tex = "", size = { 23.6, 13.85, 11 }, at = { 3.6, 7.325, 25.5 } },
		},
		BreedingBody2_Lower = {
			{ mesh = 138645822670813, tex = "", size = { 22.7, 11.4, 10.1 }, at = { 4.15, 6.1, 26.15 } },
		},
		BreedingBody2_Beam = {
			{ mesh = 100314652686521, tex = "", size = { 25.25, 13.85, 11.9 }, at = { 3.175, 7.325, 25.45 } },
		},
		BreedingBody2_Gold = {
			{ mesh = 112225275010318, tex = "", size = { 0.2, 0.2, 0.14 }, at = { -0.8, 2.05, 31.13 } },
		},
		BreedingBody2_Roof = {
			{ mesh = 100541076988021, tex = "", size = { 26.233, 10.533, 12.8 }, at = { 3.229, 9.966, 25.5 } },
		},
		BreedingBody2_Frame = {
			{ mesh = 87284807620531, tex = "", size = { 21.85, 0.8, 6.75 }, at = { 4.775, 2.85, 27.925 } },
		},
		BreedingBody2_Iron = {
			{ mesh = 123372237318679, tex = "", size = { 6.244, 6.644, 11.996 }, at = { -0.013, 10.744, 25.5 } },
		},
		BreedingBody2_Shutters = {
			{ mesh = 121009877870223, tex = "", size = { 16.896, 7.2, 11.408 }, at = { 0, 4, 25.456 } },
		},
		BreedingBody3_Wall = {
			{ mesh = 139594208382566, tex = "", size = { 22.8, 8.634, 11 }, at = { -2.8, 4.717, 25.5 } },
		},
		BreedingBody3_Lower = {
			{ mesh = 71265712208653, tex = "", size = { 29.447, 14.4, 11.56 }, at = { 0.243, 7.6, 25.5 } },
		},
		BreedingBody3_Beam = {
			{ mesh = 133923749964582, tex = "", size = { 23.65, 7.334, 11.8 }, at = { -2.825, 5.367, 25.5 } },
		},
		BreedingBody3_Board = {
			{ mesh = 87615478683930, tex = "", size = { 2.04, 4.12, 0.26 }, at = { 0, 2.46, 31.03 } },
		},
		BreedingBody3_Roof = {
			{ mesh = 101563494201663, tex = "", size = { 6.986, 4.449, 10.478 }, at = { -11.4, 7.738, 25.85 } },
		},
		BreedingBody3_Frame = {
			{ mesh = 78823640896836, tex = "", size = { 20.32, 13.19, 11.74 }, at = { 4.76, 8.625, 25.45 } },
		},
		BreedingBody3_Gold = {
			{ mesh = 126949074269332, tex = "", size = { 0.18, 0.18, 0.14 }, at = { -0.54, 1.99, 31.13 } },
		},
		BreedingBody3_Iron = {
			{ mesh = 93147912024772, tex = "", size = { 5.51, 3.139, 10.296 }, at = { -11.4, 7.37, 25.85 } },
		},
		BreedingBody4_Stone = {
			{ mesh = 86085326020377, tex = "", size = { 23.96, 9.9, 11.721 }, at = { 3.62, 5.35, 25.5 } },
		},
		BreedingBody4_Wall = {
			{ mesh = 94725547716096, tex = "", size = { 16, 7.2, 11 }, at = { 0, 5, 25.5 } },
		},
		BreedingBody4_Lower = {
			{ mesh = 124869573891899, tex = "", size = { 23.72, 1.4, 11.44 }, at = { 3.64, 1.1, 25.5 } },
		},
		BreedingBody4_Beam = {
			{ mesh = 74105940678957, tex = "", size = { 23.77, 7.82, 11.9 }, at = { 3.465, 5.09, 25.47 } },
		},
		BreedingBody4_Gold = {
			{ mesh = 132786606883942, tex = "", size = { 17.6, 3.45, 11.885 }, at = { 6.8, 3.525, 25.192 } },
		},
		BreedingBody4_Roof = {
			{ mesh = 75436718804067, tex = "", size = { 4.33, 1.719, 5.9 }, at = { 10.175, 4.44, 27.35 } },
		},
		BreedingBody4_Frame = {
			{ mesh = 123954075355795, tex = "", size = { 4.15, 9.3, 4.94 }, at = { 10.075, 5.05, 27.35 } },
		},
		BreedingBody4_Shutters = {
			{ mesh = 73901742853352, tex = "", size = { 7.6, 5.06, 11.38 }, at = { 0, 2.97, 25.39 } },
		},
		BreedingBody4_Iron = {
			{ mesh = 100150868790810, tex = "", size = { 23.974, 7.635, 12.104 }, at = { 3.465, 5.284, 25.47 } },
		},
		BreedingBody5_Stone = {
			{ mesh = 122335954051646, tex = "", size = { 35.64, 7.4, 11.6 }, at = { 2.52, 4.1, 25.5 } },
		},
		BreedingBody5_Wall = {
			{ mesh = 127339976695914, tex = "", size = { 35.04, 15.5, 13 }, at = { 2.52, 8.15, 24.5 } },
		},
		BreedingBody5_Beam = {
			{ mesh = 71790837186107, tex = "", size = { 30.28, 8.03, 10.62 }, at = { 0, 5.135, 25.19 } },
		},
		BreedingBody5_Gold = {
			{ mesh = 133290138772178, tex = "", size = { 35.66, 15.52, 14.74 }, at = { 2.41, 8.16, 24.5 } },
		},
		BreedingBody5_Roof = {
			{ mesh = 95249076100108, tex = "", size = { 20.89, 4.784, 14.7 }, at = { 0, 12.508, 24.5 } },
		},
		BreedingBody5_Glass = {
			{ mesh = 70394029696957, tex = "", size = { 30.12, 4.9, 6.01 }, at = { 0, 4.95, 28.055 } },
		},
		BreedingTruss1_Beam = {
			{ mesh = 93952831141617, tex = "", size = { 14.397, 4.3, 0.57 }, at = { 0, 9.55, 19.965 } },
		},
		BreedingTruss1_Iron = {
			{ mesh = 127601778369495, tex = "", size = { 5.744, 2.354, 0.108 }, at = { -0.013, 9.324, 19.636 } },
		},
		BreedingGable1_Wall = {
			{ mesh = 122745326174084, tex = "", size = { 10.033, 3.05, 0.6 }, at = { 0, 10.175, 20.3 } },
		},
		BreedingGable1_Beam = {
			{ mesh = 130457211021732, tex = "", size = { 14.397, 4.3, 0.57 }, at = { 0, 9.55, 19.965 } },
		},
		BreedingGable1_Iron = {
			{ mesh = 112328273224896, tex = "", size = { 5.744, 2.354, 0.108 }, at = { -0.013, 9.324, 19.636 } },
		},
		BreedingLean1_Stone = {
			{ mesh = 80451887551591, tex = "", size = { 1.45, 0.8, 10 }, at = { 13.025, 0.8, 25.85 } },
		},
		BreedingLean1_Wall = {
			{ mesh = 91044571412777, tex = "", size = { 6.4, 4.61, 9.3 }, at = { 10.2, 4.655, 25.85 } },
		},
		BreedingLean1_Lower = {
			{ mesh = 123518816391602, tex = "", size = { 6.45, 1.57, 9.4 }, at = { 10.225, 1.585, 25.85 } },
		},
		BreedingLean1_Beam = {
			{ mesh = 99439232331897, tex = "", size = { 6.72, 4.4, 9.94 }, at = { 10.36, 2.6, 25.85 } },
		},
		BreedingLean1_Roof = {
			{ mesh = 77330716668551, tex = "", size = { 7.698, 3.084, 10.5 }, at = { 10.691, 6.039, 25.85 } },
		},
		BreedingChimney1_Stone = {
			{ mesh = 75923586719600, tex = "", size = { 3.9, 12.64, 3.9 }, at = { 10.9, 6.72, 25.5 } },
		},
		BreedingChimney1_Iron = {
			{ mesh = 75963941107111, tex = "", size = { 2, 0.6, 2 }, at = { 10.9, 13.3, 25.5 } },
		},
		BreedingWing2_Wall = {
			{ mesh = 123831803536277, tex = "", size = { 4.6, 6.287, 9.3 }, at = { -10.5, 3.544, 25.85 } },
		},
		BreedingWing2_Beam = {
			{ mesh = 123637318672290, tex = "", size = { 5.8, 6.287, 10.1 }, at = { -10.5, 3.544, 25.85 } },
		},
		BreedingWing2_Shutters = {
			{ mesh = 127588355081008, tex = "", size = { 1.198, 3.757, 9.796 }, at = { -12.449, 3.029, 25.85 } },
		},
		BreedingWing2_Roof = {
			{ mesh = 122415678031035, tex = "", size = { 5.338, 2.462, 10.7 }, at = { -11.104, 6.333, 25.85 } },
		},
		BreedingWing2_Frame = {
			{ mesh = 132324160663267, tex = "", size = { 2.8, 0.35, 0.35 }, at = { -10.5, 2.125, 21.075 } },
		},
		BreedingRoof3_Wall = {
			{ mesh = 82213934177070, tex = "", size = { 15.2, 3.617, 11 }, at = { 0, 10.208, 25.5 } },
		},
		BreedingRoof3_Beam = {
			{ mesh = 73270256786481, tex = "", size = { 16, 4.733, 11.8 }, at = { 0, 9.651, 25.5 } },
		},
		BreedingRoof3_Roof = {
			{ mesh = 94185409615078, tex = "", size = { 18.348, 5.462, 12.373 }, at = { 0, 10.352, 25.5 } },
		},
		BreedingRoof3_Iron = {
			{ mesh = 80855262809074, tex = "", size = { 16.196, 3.419, 11.996 }, at = { 0, 10.191, 25.5 } },
		},
		BreedingStorey3_Wall = {
			{ mesh = 74984127114820, tex = "", size = { 17.8, 7.317, 11.8 }, at = { 0, 12.558, 25.3 } },
		},
		BreedingStorey3_Beam = {
			{ mesh = 112095830566815, tex = "", size = { 18.6, 8.717, 12.6 }, at = { 0, 11.858, 25.3 } },
		},
		BreedingStorey3_Board = {
			{ mesh = 111144998936055, tex = "", size = { 17.6, 1.312, 0.734 }, at = { 0, 7, 19.775 } },
		},
		BreedingStorey3_Roof = {
			{ mesh = 118624946284300, tex = "", size = { 18.916, 5.446, 13.156 }, at = { 0, 14.56, 25.3 } },
		},
		BreedingStorey3_Iron = {
			{ mesh = 106696418490943, tex = "", size = { 16.796, 3.419, 12.796 }, at = { 0, 14.391, 25.3 } },
		},
		-- the Training Hall's Blender bodies (tools/blender/landmark_bodies.py): the hall of each era, the tower at its
		-- two heights, and the pieces a level switches
		TrainingBody1_Stone = {
			{ mesh = 85748676884345, tex = "", size = { 20.714, 1, 13.914 }, at = { 0, 0.9, 24 } },
		},
		TrainingBody1_Wall = {
			{ mesh = 72065424922739, tex = "", size = { 20.1, 11.53, 12.25 }, at = { 0, 7.065, 24.525 } },
		},
		TrainingBody1_Lower = {
			{ mesh = 132372691431832, tex = "", size = { 2.66, 4.35, 0.36 }, at = { 0, 2.575, 30.48 } },
		},
		TrainingBody1_Beam = {
			{ mesh = 85633772612291, tex = "", size = { 20.7, 12.8, 13.9 }, at = { 0, 6.8, 24 } },
		},
		TrainingBody1_Gold = {
			{ mesh = 81970226459837, tex = "", size = { 0.52, 0.495, 0.104 }, at = { -0.65, 2.4, 30.72 } },
		},
		TrainingBody1_Board = {
			{ mesh = 90426340802386, tex = "", size = { 2.6, 9.95, 0.26 }, at = { 0, 6.275, 30.63 } },
		},
		TrainingBody1_Roof = {
			{ mesh = 113740934704309, tex = "", size = { 23.08, 9.287, 15.831 }, at = { 0, 11.056, 24 } },
		},
		TrainingBody1_Iron = {
			{ mesh = 123743399690976, tex = "", size = { 10.14, 4.834, 0.13 }, at = { 0.016, 9.862, 31.005 } },
		},
		TrainingBody2_Stone = {
			{ mesh = 97475346118305, tex = "", size = { 22.2, 0.25, 14.2 }, at = { 0, 0.475, 24 } },
		},
		TrainingBody2_Wall = {
			{ mesh = 119509567029464, tex = "", size = { 21.2, 13.772, 13.2 }, at = { 0, 7.286, 24 } },
		},
		TrainingBody2_Beam = {
			{ mesh = 139167697550726, tex = "", size = { 22.9, 13.772, 14.2 }, at = { 0, 7.286, 23.95 } },
		},
		TrainingBody2_Roof = {
			{ mesh = 75415180273011, tex = "", size = { 23.737, 8.012, 15 }, at = { 0, 11.179, 24 } },
		},
		TrainingBody2_Gold = {
			{ mesh = 133174974951399, tex = "", size = { 2, 1.54, 0.122 }, at = { 0, 2.07, 30.711 } },
		},
		TrainingBody2_Shutters = {
			{ mesh = 116233100339604, tex = "", size = { 2.2, 3.6, 0.22 }, at = { 0, 2.2, 30.61 } },
		},
		TrainingBody2_Iron = {
			{ mesh = 124675747701974, tex = "", size = { 7.895, 6.888, 14.341 }, at = { -0.016, 10.589, 24 } },
		},
		TrainingBody3_Stone = {
			{ mesh = 110306374393720, tex = "", size = { 23.7, 0.94, 15.5 }, at = { 0, 0.9, 23.1 } },
		},
		TrainingBody3_Lower = {
			{ mesh = 123945048150196, tex = "", size = { 23.8, 7.3, 15.42 }, at = { 0, 4.05, 23.01 } },
		},
		TrainingBody3_Frame = {
			{ mesh = 95909718286360, tex = "", size = { 23.96, 7.27, 15.73 }, at = { 0, 4.065, 23.085 } },
		},
		TrainingBody3_Board = {
			{ mesh = 100464906508366, tex = "", size = { 2.24, 4.02, 0.2 }, at = { 0, 2.41, 30.6 } },
		},
		TrainingBody3_Iron = {
			{ mesh = 96411518470588, tex = "", size = { 2.12, 2.37, 0.133 }, at = { 0, 2.135, 30.717 } },
		},
		TrainingBody4_Stone = {
			{ mesh = 123440839848257, tex = "", size = { 23.4, 6.67, 13.8 }, at = { 0, 3.765, 24 } },
		},
		TrainingBody4_Wall = {
			{ mesh = 122502772847824, tex = "", size = { 22.8, 7.348, 13.1 }, at = { 0, 10.774, 24 } },
		},
		TrainingBody4_Lower = {
			{ mesh = 110612178047915, tex = "", size = { 23.72, 5.85, 14.07 }, at = { 0, 3.325, 24.025 } },
		},
		TrainingBody4_Beam = {
			{ mesh = 137099936595234, tex = "", size = { 23.64, 14.268, 14.04 }, at = { 0, 7.534, 24 } },
		},
		TrainingBody4_Gold = {
			{ mesh = 82664752290811, tex = "", size = { 0.36, 0.342, 0.069 }, at = { -0.5, 2.3, 30.72 } },
		},
		TrainingBody4_Board = {
			{ mesh = 72722419010612, tex = "", size = { 2.6, 2.24, 0.11 }, at = { 0, 2.3, 30.705 } },
		},
		TrainingBody4_Frame = {
			{ mesh = 86053543924172, tex = "", size = { 23.4, 13.348, 14.25 }, at = { 0, 8.074, 23.975 } },
		},
		TrainingBody4_Shutters = {
			{ mesh = 126220922961808, tex = "", size = { 22.6, 6.3, 13.59 }, at = { 0, 3.55, 23.895 } },
		},
		TrainingBody4_Iron = {
			{ mesh = 127109759223481, tex = "", size = { 23.892, 13.381, 14.452 }, at = { 0, 8.104, 24 } },
		},
		TrainingBody5_Stone = {
			{ mesh = 73185451459027, tex = "", size = { 31.3, 6.72, 13.83 }, at = { -2.99, 3.76, 23.985 } },
		},
		TrainingBody5_Wall = {
			{ mesh = 83111030341305, tex = "", size = { 30.72, 17, 15.2 }, at = { -2.96, 8.9, 23 } },
		},
		TrainingBody5_Beam = {
			{ mesh = 80562515597746, tex = "", size = { 25.12, 6.9, 11.22 }, at = { 0, 4.7, 22.89 } },
		},
		TrainingBody5_Gold = {
			{ mesh = 80403530263838, tex = "", size = { 31.15, 16.7, 15.97 }, at = { -2.875, 8.75, 23.035 } },
		},
		TrainingBody5_Glass = { { mesh = 81909712033192, tex = "", size = { 14.9, 3.2, 0.72 }, at = { 0, 5.3, 30.3 } } },
		TrainingBody5_Shutters = {
			{ mesh = 103639335518654, tex = "", size = { 2.2, 4.2, 0.18 }, at = { 0, 2.5, 30.67 } },
		},
		TrainingTruss1_Beam = {
			{ mesh = 74755206290574, tex = "", size = { 20.414, 6.4, 0.95 }, at = { 0, 10, 17.525 } },
		},
		TrainingTruss1_Iron = {
			{ mesh = 71460409531242, tex = "", size = { 8.34, 3.326, 0.13 }, at = { -0.016, 9.108, 16.995 } },
		},
		TrainingGable1_Wall = {
			{ mesh = 81070094362302, tex = "", size = { 14.567, 4.88, 0.65 }, at = { 0, 10.39, 17.675 } },
		},
		TrainingGable1_Beam = {
			{ mesh = 140021589653654, tex = "", size = { 20.414, 6.4, 0.95 }, at = { 0, 10, 17.525 } },
		},
		TrainingGable1_Iron = {
			{ mesh = 93899985532564, tex = "", size = { 8.34, 0.31, 0.13 }, at = { -0.016, 10.616, 16.995 } },
		},
		TrainingLookout1_Stone = {
			{ mesh = 76524042324865, tex = "", size = { 6.7, 0.8, 6.7 }, at = { -14.6, 0.8, 20.7 } },
		},
		TrainingLookout1_Beam = {
			{ mesh = 126244497266495, tex = "", size = { 6.127, 13.532, 6.129 }, at = { -14.6, 7.934, 20.7 } },
		},
		TrainingLookout1_Board = {
			{ mesh = 123138769771474, tex = "", size = { 6.293, 12.846, 6.293 }, at = { -14.6, 7.44, 20.7 } },
		},
		TrainingCabin1_Beam = {
			{ mesh = 84711991198147, tex = "", size = { 5.3, 7.45, 5.3 }, at = { -14.6, 18.425, 20.7 } },
		},
		TrainingCabin1_Roof = {
			{ mesh = 101976357518122, tex = "", size = { 8.98, 3.987, 8.98 }, at = { -14.6, 18.106, 20.7 } },
		},
		TrainingCabin1_Glass = {
			{ mesh = 129867353679448, tex = "", size = { 1.7, 1.1, 1.7 }, at = { -14.6, 15.45, 20.7 } },
		},
		TrainingTower2_Stone = {
			{ mesh = 130211640245822, tex = "", size = { 5.9, 0.9, 5.9 }, at = { -14.1, 0.85, 20.7 } },
		},
		TrainingTower2_Wall = {
			{ mesh = 120497275847214, tex = "", size = { 5.5, 13, 5.5 }, at = { -14.1, 7.8, 20.7 } },
		},
		TrainingTower2_Beam = {
			{ mesh = 75698980557048, tex = "", size = { 6.7, 12.73, 6.7 }, at = { -14.1, 7.635, 20.7 } },
		},
		TrainingTower2_Board = {
			{ mesh = 116399910278704, tex = "", size = { 6.4, 0.4, 6.4 }, at = { -14.1, 14, 20.7 } },
		},
		TrainingTower2_Roof = {
			{ mesh = 112819910532487, tex = "", size = { 7.884, 3.18, 7.884 }, at = { -14.1, 15.247, 20.7 } },
		},
		TrainingTall2_Stone = {
			{ mesh = 130211640245822, tex = "", size = { 5.9, 0.9, 5.9 }, at = { -14.1, 0.85, 20.7 } },
		},
		TrainingTall2_Wall = { { mesh = 99197202874527, tex = "", size = { 5.5, 16, 5.5 }, at = { -14.1, 9.3, 20.7 } } },
		TrainingTall2_Beam = {
			{ mesh = 96332456831602, tex = "", size = { 6.7, 15.723, 6.7 }, at = { -14.1, 9.139, 20.7 } },
		},
		TrainingTall2_Board = {
			{ mesh = 131711114664121, tex = "", size = { 6.4, 0.4, 6.4 }, at = { -14.1, 17, 20.7 } },
		},
		TrainingTall2_Roof = {
			{ mesh = 91246777887089, tex = "", size = { 7.884, 3.18, 7.884 }, at = { -14.1, 18.247, 20.7 } },
		},
		TrainingTower3_Stone = {
			{ mesh = 128110646828359, tex = "", size = { 5.521, 0.93, 6.302 }, at = { -14.019, 0.9, 20.7 } },
		},
		TrainingTower3_Lower = {
			{ mesh = 80792394563608, tex = "", size = { 6.72, 12.93, 6.72 }, at = { -13.7, 6.865, 20.7 } },
		},
		TrainingTower3_Frame = {
			{ mesh = 105194631772493, tex = "", size = { 6.88, 1.95, 6.88 }, at = { -13.7, 12.475, 20.7 } },
		},
		TrainingTall3_Stone = {
			{ mesh = 128110646828359, tex = "", size = { 5.521, 0.93, 6.302 }, at = { -14.019, 0.9, 20.7 } },
		},
		TrainingTall3_Lower = {
			{ mesh = 81000737256081, tex = "", size = { 6.72, 17.5, 6.72 }, at = { -13.7, 9.15, 20.7 } },
		},
		TrainingTall3_Frame = {
			{ mesh = 93347238380836, tex = "", size = { 6.88, 1.95, 6.88 }, at = { -13.7, 16.075, 20.7 } },
		},
		TrainingTower4_Stone = {
			{ mesh = 103525950219326, tex = "", size = { 6.08, 1.12, 6.08 }, at = { -14.6, 0.96, 20.7 } },
		},
		TrainingTower4_Lower = {
			{ mesh = 115631462570347, tex = "", size = { 5.44, 15.3, 5.44 }, at = { -14.6, 8.95, 20.7 } },
		},
		TrainingTower4_Beam = {
			{ mesh = 131232025211306, tex = "", size = { 5.72, 13.2, 5.72 }, at = { -14.6, 10, 20.7 } },
		},
		TrainingTower4_Gold = {
			{ mesh = 97622250431934, tex = "", size = { 5.625, 13.047, 5.625 }, at = { -14.6, 10, 20.7 } },
		},
		TrainingTall4_Stone = {
			{ mesh = 103525950219326, tex = "", size = { 6.08, 1.12, 6.08 }, at = { -14.6, 0.96, 20.7 } },
		},
		TrainingTall4_Lower = {
			{ mesh = 90072828685909, tex = "", size = { 5.72, 15.33, 5.72 }, at = { -14.6, 8.965, 20.7 } },
		},
		TrainingTall4_Beam = {
			{ mesh = 138038601527567, tex = "", size = { 5.72, 12.22, 5.72 }, at = { -14.6, 9.51, 20.7 } },
		},
		TrainingTall4_Gold = {
			{ mesh = 128760072309758, tex = "", size = { 5.625, 6.647, 5.625 }, at = { -14.6, 6.8, 20.7 } },
		},
		TrainingRoof3_Wall = {
			{ mesh = 120655327566197, tex = "", size = { 22, 5.15, 13.2 }, at = { 0, 10.275, 24 } },
		},
		TrainingRoof3_Beam = {
			{ mesh = 90315710814253, tex = "", size = { 22.9, 5.701, 14 }, at = { 0, 10, 24 } },
		},
		TrainingRoof3_Roof = {
			{ mesh = 107095873879202, tex = "", size = { 23.532, 6.124, 14.304 }, at = { 0, 10.811, 24 } },
		},
		TrainingRoof3_Iron = {
			{ mesh = 130043020365603, tex = "", size = { 7.926, 4.961, 14.241 }, at = { 0, 10.25, 24 } },
		},
		TrainingStorey3_Wall = {
			{ mesh = 118054201013845, tex = "", size = { 22, 8, 13.2 }, at = { 0, 12.15, 24 } },
		},
		TrainingStorey3_Beam = {
			{ mesh = 110193886468370, tex = "", size = { 22.9, 8.45, 14 }, at = { 0, 11.925, 24 } },
		},
		TrainingStorey3_Roof = {
			{ mesh = 80899835421887, tex = "", size = { 23.532, 6.124, 14.304 }, at = { 0, 14.111, 24 } },
		},
		TrainingStorey3_Iron = {
			{ mesh = 137152932414171, tex = "", size = { 7.926, 5.211, 14.241 }, at = { 0, 13.425, 24 } },
		},
		TrainingRoof5_Wall = {
			{ mesh = 92410567546789, tex = "", size = { 15.669, 3.25, 15.2 }, at = { 0, 11.525, 23 } },
		},
		TrainingRoof5_Gold = {
			{ mesh = 117817968473605, tex = "", size = { 20.564, 5.068, 16.94 }, at = { 0, 11.38, 23 } },
		},
		TrainingRoof5_Roof = {
			{ mesh = 128353454688045, tex = "", size = { 20.1, 5.103, 16.9 }, at = { 0, 11.648, 23 } },
		},
		TrainingVault5_Stone = {
			{ mesh = 112008455491527, tex = "", size = { 18.46, 0.31, 11.86 }, at = { 0, 10.025, 24.7 } },
		},
		TrainingVault5_Wall = {
			{ mesh = 115752264773303, tex = "", size = { 15.669, 3.25, 3.4 }, at = { 0, 11.525, 17.1 } },
		},
		TrainingVault5_Gold = {
			{ mesh = 100517943520985, tex = "", size = { 20.564, 7.308, 16.02 }, at = { 0, 12.5, 22.54 } },
		},
		TrainingVault5_Roof = {
			{ mesh = 140406741628225, tex = "", size = { 20.1, 6.763, 15.95 }, at = { 0, 12.478, 22.525 } },
		},
		DockBody1_Wall = {
			{ mesh = 111130199913009, tex = "", size = { 15.3, 11.378, 9.4 }, at = { -2, 6.089, 34.35 } },
		},
		DockBody1_Lower = {
			{ mesh = 115458509393494, tex = "", size = { 2.1, 3.4, 0.36 }, at = { -2, 2.1, 38.88 } },
		},
		DockBody1_Beam = {
			{ mesh = 109522194420832, tex = "", size = { 16.037, 15.617, 11.1 }, at = { -2, 4.808, 33.8 } },
		},
		DockBody1_Board = {
			{ mesh = 113154556228459, tex = "", size = { 2, 2.65, 0.16 }, at = { -2, 2.025, 39.08 } },
		},
		DockBody1_Roof = {
			{ mesh = 107228833761242, tex = "", size = { 19.42, 8.3, 13.958 }, at = { -2, 9.25, 33.8 } },
		},
		DockBody1_Gold = { { mesh = 128100832726735, tex = "", size = { 0.4, 0.4, 0.38 }, at = { -1.25, 1.85, 39.2 } } },
		DockBody1_Iron = {
			{ mesh = 122385298322652, tex = "", size = { 6.775, 3.397, 0.102 }, at = { -1.988, 7.703, 39.391 } },
		},
		DockBody2_Stone = {
			{ mesh = 71377794617614, tex = "", size = { 17.26, 0.25, 11.46 }, at = { -2, 0.475, 33.8 } },
		},
		DockBody2_Wall = { { mesh = 129825541059672, tex = "", size = { 16, 13.26, 10.4 }, at = { -2, 7.03, 33.8 } } },
		DockBody2_Beam = {
			{ mesh = 93134607470908, tex = "", size = { 19.1, 13.26, 11.4 }, at = { -2, 7.03, 33.8 } },
		},
		DockBody2_Gold = {
			{ mesh = 140326582111429, tex = "", size = { 0.44, 0.44, 0.418 }, at = { -0.96, 2.6, 39.2 } },
		},
		DockBody2_Board = {
			{ mesh = 83063522187771, tex = "", size = { 3, 4.7, 0.22 }, at = { -2, 2.75, 39.01 } },
		},
		DockBody2_Roof = {
			{ mesh = 81940434700609, tex = "", size = { 19.939, 7.702, 12.2 }, at = { -2, 10.767, 33.8 } },
		},
		DockBody2_Iron = {
			{ mesh = 86414416652378, tex = "", size = { 7.03, 6.022, 11.583 }, at = { -2.012, 10.215, 33.8 } },
		},
		DockBody3_Stone = { { mesh = 122748204145643, tex = "", size = { 16.9, 0.94, 10.9 }, at = { -2, 0.9, 33.8 } } },
		DockBody3_Lower = {
			{ mesh = 139736877672652, tex = "", size = { 16.64, 6.7, 10.64 }, at = { -2, 3.75, 33.8 } },
		},
		DockBody3_Frame = {
			{ mesh = 130612753584099, tex = "", size = { 17.1, 6.67, 11.17 }, at = { -2, 3.765, 33.765 } },
		},
		DockBody3_Board = { { mesh = 72544108307979, tex = "", size = { 2.24, 4.02, 0.2 }, at = { -2, 2.41, 39 } } },
		DockBody3_Iron = {
			{ mesh = 101454321109575, tex = "", size = { 2.12, 2.37, 0.133 }, at = { -2, 2.135, 39.117 } },
		},
		DockBody4_Stone = { { mesh = 79921730842401, tex = "", size = { 17.621, 0.9, 11.4 }, at = { -2, 0.85, 33.6 } } },
		DockBody4_Wall = { { mesh = 77243633013261, tex = "", size = { 16.8, 4.6, 10.3 }, at = { -2, 9.1, 33.8 } } },
		DockBody4_Lower = {
			{ mesh = 102808280427705, tex = "", size = { 17.621, 6.4, 11.29 }, at = { -2, 3.6, 33.765 } },
		},
		DockBody4_Beam = {
			{ mesh = 114838643118043, tex = "", size = { 17.76, 11.4, 11.24 }, at = { -1.94, 6.1, 33.8 } },
		},
		DockBody4_Gold = {
			{ mesh = 86480298522300, tex = "", size = { 0.36, 0.342, 0.069 }, at = { -2.5, 2.3, 39.12 } },
		},
		DockBody4_Board = { { mesh = 88708187234266, tex = "", size = { 13.84, 5.5, 0.9 }, at = { -2, 3.15, 38.71 } } },
		DockBody4_Frame = {
			{ mesh = 121188867459671, tex = "", size = { 17.521, 4.3, 2.38 }, at = { -2, 5.15, 29.21 } },
		},
		DockBody4_Shutters = {
			{ mesh = 130174174014002, tex = "", size = { 16.6, 5.5, 0.79 }, at = { -2, 3.15, 38.695 } },
		},
		DockBody4_Iron = {
			{ mesh = 129208293508395, tex = "", size = { 17.252, 8.237, 11.339 }, at = { -2, 7.773, 33.758 } },
		},
		DockBody5_Stone = {
			{ mesh = 107466676719141, tex = "", size = { 17.4, 1.55, 10.87 }, at = { -2, 0.575, 33.865 } },
		},
		DockBody5_Wall = { { mesh = 112900456241832, tex = "", size = { 18.1, 11, 10.85 }, at = { -2, 5.9, 33.575 } } },
		DockBody5_Beam = {
			{ mesh = 81674476818471, tex = "", size = { 17.24, 9.47, 10.66 }, at = { -2, 6.085, 33.81 } },
		},
		DockBody5_Gold = {
			{ mesh = 113494114820213, tex = "", size = { 17.52, 10.97, 11.02 }, at = { -2, 5.885, 33.91 } },
		},
		DockBody5_Glass = { { mesh = 71586637881977, tex = "", size = { 13.9, 3.2, 0.72 }, at = { -2, 5.3, 38.7 } } },
		DockBody5_Shutters = {
			{ mesh = 109782581904315, tex = "", size = { 2.2, 4.2, 0.18 }, at = { -2, 2.5, 39.07 } },
		},
		DockTruss1_Beam = {
			{ mesh = 119786245100240, tex = "", size = { 15.614, 7.2, 0.95 }, at = { -2, 9.1, 28.725 } },
		},
		DockTruss1_Iron = {
			{ mesh = 84285012542891, tex = "", size = { 8.575, 2.56, 0.102 }, at = { -2.012, 7.284, 28.209 } },
		},
		DockGable1_Iron = {
			{ mesh = 78710388103179, tex = "", size = { 8.575, 0.242, 0.102 }, at = { -2.012, 8.443, 28.209 } },
		},
		DockGable1_Wall = {
			{ mesh = 99476205657535, tex = "", size = { 11.242, 5.227, 0.65 }, at = { -2, 9.164, 28.875 } },
		},
		DockGable1_Beam = {
			{ mesh = 79561778166492, tex = "", size = { 15.614, 7.117, 0.95 }, at = { -2, 9.058, 28.725 } },
		},
		DockRoof3_Wall = {
			{ mesh = 140376438662473, tex = "", size = { 16.4, 5.6, 10.4 }, at = { -2, 9.9, 33.8 } },
		},
		DockRoof3_Beam = {
			{ mesh = 139955432087947, tex = "", size = { 17.3, 6.295, 11.2 }, at = { -2, 9.552, 33.8 } },
		},
		DockRoof3_Roof = {
			{ mesh = 84612735949228, tex = "", size = { 18.065, 6.528, 11.423 }, at = { -2, 10.38, 33.8 } },
		},
		DockRoof3_Iron = {
			{ mesh = 106982747962278, tex = "", size = { 5.854, 5.317, 11.383 }, at = { -2, 9.863, 33.8 } },
		},
		DockStorey3_Wall = {
			{ mesh = 71773770326073, tex = "", size = { 16.4, 8.05, 10.4 }, at = { -2, 11.575, 33.8 } },
		},
		DockStorey3_Beam = {
			{ mesh = 97693367812555, tex = "", size = { 17.3, 8.5, 11.2 }, at = { -2, 11.35, 33.8 } },
		},
		DockStorey3_Roof = {
			{ mesh = 94402935124303, tex = "", size = { 18.065, 6.528, 11.423 }, at = { -2, 13.28, 33.8 } },
		},
		DockStorey3_Iron = {
			{ mesh = 104743988319477, tex = "", size = { 5.854, 5.567, 11.383 }, at = { -2, 12.638, 33.8 } },
		},
		DockRoof5_Wall = {
			{ mesh = 96303292779701, tex = "", size = { 14.501, 4.316, 10.7 }, at = { -2, 13.558, 33.65 } },
		},
		DockRoof5_Gold = {
			{ mesh = 100911560045500, tex = "", size = { 18.68, 6.223, 12.44 }, at = { -2, 13.35, 33.65 } },
		},
		DockRoof5_Roof = {
			{ mesh = 139334617074336, tex = "", size = { 18.133, 6.262, 12.4 }, at = { -2, 13.669, 33.65 } },
		},
		DockVault5_Wall = {
			{ mesh = 129326257689039, tex = "", size = { 14.501, 4.316, 2.6 }, at = { -2, 13.558, 29.6 } },
		},
		DockVault5_Gold = {
			{ mesh = 116696464332672, tex = "", size = { 18.68, 7.366, 11.67 }, at = { -2, 13.921, 33.265 } },
		},
		DockVault5_Roof = {
			{ mesh = 136951782889707, tex = "", size = { 18.133, 6.772, 11.55 }, at = { -2, 13.924, 33.225 } },
		},
		DockLight1_Stone = { { mesh = 101383843333748, tex = "", size = { 6.6, 3.82, 6.6 }, at = { 12, -1.09, 32.5 } } },
		DockLight1_Frame = { { mesh = 94270040683109, tex = "", size = { 6.68, 0.3, 6.68 }, at = { 12, 0.95, 32.5 } } },
		DockLight1_White = { { mesh = 116611253694933, tex = "", size = { 5, 11.1, 5 }, at = { 12, 6.65, 32.5 } } },
		DockLight1_Red = { { mesh = 101396714478634, tex = "", size = { 4.28, 2.22, 4.28 }, at = { 12, 8.87, 32.5 } } },
		DockLight2_Stone = { { mesh = 101383843333748, tex = "", size = { 6.6, 3.82, 6.6 }, at = { 12, -1.09, 32.5 } } },
		DockLight2_Frame = { { mesh = 94270040683109, tex = "", size = { 6.68, 0.3, 6.68 }, at = { 12, 0.95, 32.5 } } },
		DockLight2_White = { { mesh = 116611253694933, tex = "", size = { 5, 11.1, 5 }, at = { 12, 6.65, 32.5 } } },
		DockLight2_Red = { { mesh = 101396714478634, tex = "", size = { 4.28, 2.22, 4.28 }, at = { 12, 8.87, 32.5 } } },
		DockLight3_Stone = {
			{ mesh = 88884915190030, tex = "", size = { 6.715, 17.8, 6.715 }, at = { 12, 5.9, 32.5 } },
		},
		DockLight3_Lower = {
			{ mesh = 70490822860941, tex = "", size = { 5.186, 13.63, 5.157 }, at = { 12, 7.95, 32.558 } },
		},
		DockLight3_Frame = {
			{ mesh = 86083372688299, tex = "", size = { 6.68, 14, 6.68 }, at = { 12, 7.8, 32.5 } },
		},
		DockLight4_Stone = { { mesh = 138494918188003, tex = "", size = { 5, 16.3, 5 }, at = { 12, 9.25, 32.5 } } },
		DockLight4_Lower = { { mesh = 101383843333748, tex = "", size = { 6.6, 3.82, 6.6 }, at = { 12, -1.09, 32.5 } } },
		DockLight4_Gold = {
			{ mesh = 126730375881863, tex = "", size = { 6.68, 14.424, 6.68 }, at = { 12, 8.012, 32.5 } },
		},
		DockLight4_Board = {
			{ mesh = 116179569578434, tex = "", size = { 5.149, 16.315, 5.149 }, at = { 12, 9.25, 32.5 } },
		},
		DockLight5_Stone = { { mesh = 101383843333748, tex = "", size = { 6.6, 3.82, 6.6 }, at = { 12, -1.09, 32.5 } } },
		DockLight5_Wall = { { mesh = 117915644230163, tex = "", size = { 5, 18.9, 5 }, at = { 12, 10.55, 32.5 } } },
		DockLight5_Gold = {
			{ mesh = 96937875110711, tex = "", size = { 6.68, 16.957, 6.68 }, at = { 12, 9.279, 32.5 } },
		},
		DockTall2_Stone = { { mesh = 101383843333748, tex = "", size = { 6.6, 3.82, 6.6 }, at = { 12, -1.09, 32.5 } } },
		DockTall2_Frame = { { mesh = 94270040683109, tex = "", size = { 6.68, 0.3, 6.68 }, at = { 12, 0.95, 32.5 } } },
		DockTall2_White = { { mesh = 101558919991893, tex = "", size = { 5, 13.7, 5 }, at = { 12, 7.95, 32.5 } } },
		DockTall2_Red = { { mesh = 76628018186178, tex = "", size = { 4.6, 6.85, 4.6 }, at = { 12, 9.092, 32.5 } } },
		DockTall3_Stone = {
			{ mesh = 100250067344264, tex = "", size = { 6.715, 20.4, 6.715 }, at = { 12, 7.2, 32.5 } },
		},
		DockTall3_Lower = {
			{ mesh = 128085346985041, tex = "", size = { 5.209, 16.23, 5.172 }, at = { 12, 9.25, 32.555 } },
		},
		DockTall3_Frame = {
			{ mesh = 100877594127135, tex = "", size = { 6.68, 16.6, 6.68 }, at = { 12, 9.1, 32.5 } },
		},
		DockTall4_Stone = { { mesh = 117915644230163, tex = "", size = { 5, 18.9, 5 }, at = { 12, 10.55, 32.5 } } },
		DockTall4_Lower = { { mesh = 101383843333748, tex = "", size = { 6.6, 3.82, 6.6 }, at = { 12, -1.09, 32.5 } } },
		DockTall4_Gold = {
			{ mesh = 109164046362275, tex = "", size = { 6.68, 16.99, 6.68 }, at = { 12, 9.295, 32.5 } },
		},
		DockTall4_Board = {
			{ mesh = 137966110430542, tex = "", size = { 5.17, 18.913, 5.17 }, at = { 12, 10.55, 32.5 } },
		},
		DockTall5_Stone = { { mesh = 101383843333748, tex = "", size = { 6.6, 3.82, 6.6 }, at = { 12, -1.09, 32.5 } } },
		DockTall5_Wall = { { mesh = 98770249181489, tex = "", size = { 5, 21.5, 5 }, at = { 12, 11.85, 32.5 } } },
		DockTall5_Gold = {
			{ mesh = 134345513952006, tex = "", size = { 6.68, 19.531, 6.68 }, at = { 12, 10.566, 32.5 } },
		},
		-- the era props from the owner's five sheets (docs/areas/village-v2/hard-pieces.md, "Era props"), one
		-- Meshy model a file, each at its real size: lamp posts, flower pots, planters and carts by era (1 to 5),
		-- and the kitchen's signs, banners, emblems, bell finial and windows
		PropLampWood = {
			{ mesh = 86856130184595, tex = "MeshyPropLampWood", size = { 4.44, 9.0, 1.685 }, at = { 0, 4.5, 0 } },
		},
		PropLampPainted = {
			{ mesh = 129933474005649, tex = "MeshyPropLampPainted", size = { 3.962, 9.0, 2.212 }, at = { 0, 4.5, 0 } },
		},
		PropLampStone = {
			{ mesh = 91416504807928, tex = "MeshyPropLampStone", size = { 3.982, 9.0, 2.032 }, at = { 0, 4.5, 0 } },
		},
		PropLampTech = {
			{ mesh = 120234992764654, tex = "MeshyPropLampTech", size = { 4.343, 9.0, 2.386 }, at = { 0, 4.5, 0 } },
		},
		PropLampRoyal = {
			{ mesh = 103322719264901, tex = "MeshyPropLampRoyal", size = { 4.283, 9.0, 2.61 }, at = { 0, 4.5, 0 } },
		},
		PropPotClay = {
			{ mesh = 126944011120991, tex = "MeshyPropPotClay", size = { 2.643, 3.0, 2.22 }, at = { 0, 1.5, 0 } },
		},
		PropPotBarrel = {
			{ mesh = 76737300177826, tex = "MeshyPropPotBarrel", size = { 2.835, 3.0, 2.543 }, at = { 0, 1.5, 0 } },
		},
		PropPotStone = {
			{ mesh = 79145882811783, tex = "MeshyPropPotStone", size = { 2.754, 3.0, 2.8 }, at = { 0, 1.5, 0 } },
		},
		PropPotCrown = {
			{ mesh = 107813774379671, tex = "MeshyPropPotCrown", size = { 2.325, 3.0, 2.731 }, at = { 0, 1.5, 0 } },
		},
		PropPotUrn = {
			{ mesh = 85798288086836, tex = "MeshyPropPotUrn", size = { 2.76, 3.0, 2.12 }, at = { 0, 1.5, 0 } },
		},
		PropPlanterWood = {
			{ mesh = 72226167645727, tex = "MeshyPropPlanterWood", size = { 5.0, 3.13, 2.634 }, at = { 0, 1.565, 0 } },
		},
		PropPlanterRiveted = {
			{
				mesh = 135685617766862,
				tex = "MeshyPropPlanterRiveted",
				size = { 5.0, 2.963, 3.261 },
				at = { 0, 1.482, 0 },
			},
		},
		PropPlanterStone = {
			{
				mesh = 119062814579270,
				tex = "MeshyPropPlanterStone",
				size = { 5.0, 3.328, 2.707 },
				at = { 0, 1.664, 0 },
			},
		},
		PropPlanterCrown = {
			{
				mesh = 111417537399714,
				tex = "MeshyPropPlanterCrown",
				size = { 5.0, 3.351, 3.163 },
				at = { 0, 1.675, 0 },
			},
		},
		PropPlanterRoyal = {
			{
				mesh = 100506656246233,
				tex = "MeshyPropPlanterRoyal",
				size = { 5.0, 3.305, 3.061 },
				at = { 0, 1.653, 0 },
			},
		},
		PropCartBarrow = {
			{ mesh = 82481212504853, tex = "MeshyPropCartBarrow", size = { 6.0, 4.473, 3.546 }, at = { 0, 2.236, 0 } },
		},
		PropCartAwning = {
			{ mesh = 128306496449589, tex = "MeshyPropCartAwning", size = { 5.268, 6.0, 3.534 }, at = { 0, 3.0, 0 } },
		},
		PropCartRoofed = {
			{ mesh = 88383033923066, tex = "MeshyPropCartRoofed", size = { 5.484, 6.0, 3.725 }, at = { 0, 3.0, 0 } },
		},
		PropCartGlass = {
			{ mesh = 73336596501639, tex = "MeshyPropCartGlass", size = { 4.079, 6.0, 5.859 }, at = { 0, 3.0, 0 } },
		},
		PropCartRoyal = {
			{ mesh = 113739557168465, tex = "MeshyPropCartRoyal", size = { 5.003, 6.0, 3.56 }, at = { 0, 3.0, 0 } },
		},
		PropSignHat = {
			{ mesh = 136072162354152, tex = "MeshyPropSignHat", size = { 3.887, 4.0, 1.358 }, at = { 0, 0, -0.679 } },
		},
		PropSignSpoon = {
			{ mesh = 75333210131497, tex = "MeshyPropSignSpoon", size = { 3.659, 4.0, 0.798 }, at = { 0, 0, -0.399 } },
		},
		PropBannerRedHat = {
			{
				mesh = 135504829590961,
				tex = "MeshyPropBannerRedHat",
				size = { 3.396, 5.0, 0.695 },
				at = { 0, 0, -0.347 },
			},
		},
		PropBannerBlueSpoon = {
			{
				mesh = 74786764831888,
				tex = "MeshyPropBannerBlueSpoon",
				size = { 3.16, 5.0, 0.757 },
				at = { 0, 0, -0.379 },
			},
		},
		PropEmblemChefSlime = {
			{
				mesh = 120274170450449,
				tex = "MeshyPropEmblemChefSlime",
				size = { 3.5, 3.391, 0.505 },
				at = { 0, 0, -0.253 },
			},
		},
		PropEmblemSpoonRibbon = {
			{
				mesh = 83056940708171,
				tex = "MeshyPropEmblemSpoonRibbon",
				size = { 3.5, 2.386, 0.764 },
				at = { 0, 0, -0.382 },
			},
		},
		PropFinialBell = {
			{ mesh = 114469589951104, tex = "MeshyPropFinialBell", size = { 1.889, 3.0, 1.921 }, at = { 0, 1.5, 0 } },
		},
		PropWindowRoofed = {
			{
				mesh = 139615518756868,
				tex = "MeshyPropWindowRoofed",
				size = { 4.299, 5.0, 3.89 },
				at = { 0, 0, -1.945 },
			},
		},
		PropWindowArch = {
			{
				mesh = 106064499305476,
				tex = "MeshyPropWindowArch",
				size = { 4.167, 5.0, 2.159 },
				at = { 0, 0, -1.079 },
			},
		},
		PropWindowShutters = {
			{
				mesh = 100868589512475,
				tex = "MeshyPropWindowShutters",
				size = { 5.285, 5.0, 2.225 },
				at = { 0, 0, -1.113 },
			},
		},
		PropWindowPlain = {
			{
				mesh = 70469122829091,
				tex = "MeshyPropWindowPlain",
				size = { 4.397, 5.0, 1.263 },
				at = { 0, 0, -0.631 },
			},
		},
		-- the yards' fences and gates from the owner's two sheets (hard-pieces.md, "Fences and gates"), one an era, worn
		-- by server/YardKit: a fence section, the same with its start post cut off (Open) and with both cut off (Bare, the
		-- last of a run to a gate; tools/blender/fence_open.py), a gate stretched a little wider than drawn so its way
		-- through is about 4.5 studs
		PropFenceRail = {
			{ mesh = 136381935525941, tex = "MeshyPropFenceRail", size = { 5.224, 3.2, 1.292 }, at = { 0, 1.6, 0 } },
		},
		PropFencePicket = {
			{ mesh = 137024691643626, tex = "MeshyPropFencePicket", size = { 5.408, 3.4, 0.863 }, at = { 0, 1.7, 0 } },
		},
		PropFenceStone = {
			{ mesh = 133983414737798, tex = "MeshyPropFenceStone", size = { 5.605, 3.4, 1.423 }, at = { 0, 1.7, 0 } },
		},
		PropFenceIron = {
			{ mesh = 92407756032764, tex = "MeshyPropFenceIron", size = { 6.12, 3.8, 1.2 }, at = { 0, 1.9, 0 } },
		},
		PropFenceRoyal = {
			{ mesh = 75832644197057, tex = "MeshyPropFenceRoyal", size = { 6.6, 4.2, 1.876 }, at = { 0, 2.1, 0 } },
		},
		PropFenceRailOpen = {
			{
				mesh = 129714806064580,
				tex = "MeshyPropFenceRailOpen",
				size = { 4.181, 3.2, 1.292 },
				at = { 0, 1.6, 0 },
			},
		},
		PropFencePicketOpen = {
			{
				mesh = 117288034475546,
				tex = "MeshyPropFencePicketOpen",
				size = { 4.439, 3.4, 0.863 },
				at = { 0, 1.7, 0 },
			},
		},
		PropFenceStoneOpen = {
			{
				mesh = 120638210987801,
				tex = "MeshyPropFenceStoneOpen",
				size = { 4.261, 3.4, 1.423 },
				at = { 0, 1.7, 0 },
			},
		},
		PropFenceIronOpen = {
			{ mesh = 130638048128656, tex = "MeshyPropFenceIronOpen", size = { 4.901, 3.8, 1.2 }, at = { 0, 1.9, 0 } },
		},
		PropFenceRoyalOpen = {
			{
				mesh = 129324322220483,
				tex = "MeshyPropFenceRoyalOpen",
				size = { 5.145, 4.2, 1.876 },
				at = { 0, 2.1, 0 },
			},
		},
		PropFenceRailBare = {
			{
				mesh = 125303463942161,
				tex = "MeshyPropFenceRailBare",
				size = { 3.138, 2.616, 1.222 },
				at = { 0, 1.308, 0 },
			},
		},
		PropFencePicketBare = {
			{
				mesh = 116545450601429,
				tex = "MeshyPropFencePicketBare",
				size = { 3.462, 2.757, 0.467 },
				at = { 0, 1.383, 0 },
			},
		},
		PropFenceStoneBare = {
			{
				mesh = 112715886436414,
				tex = "MeshyPropFenceStoneBare",
				size = { 2.917, 2.276, 1.054 },
				at = { 0, 1.138, 0 },
			},
		},
		PropFenceIronBare = {
			{
				mesh = 83978408655740,
				tex = "MeshyPropFenceIronBare",
				size = { 3.674, 2.699, 0.876 },
				at = { 0, 1.349, 0 },
			},
		},
		PropFenceRoyalBare = {
			{
				mesh = 118727669765170,
				tex = "MeshyPropFenceRoyalBare",
				size = { 3.697, 2.793, 1.876 },
				at = { 0, 1.39, 0 },
			},
		},
		PropGateThatch = {
			{ mesh = 89726036521127, tex = "MeshyPropGateThatch", size = { 11.5, 10, 3.6 }, at = { 0, 5, 0 } },
		},
		PropGateTiled = {
			{ mesh = 117325158667770, tex = "MeshyPropGateTiled", size = { 11.5, 10, 4.1 }, at = { 0, 5, 0 } },
		},
		PropGateVine = {
			{ mesh = 82386161015183, tex = "MeshyPropGateVine", size = { 12.5, 10.5, 4.15 }, at = { 0, 5.25, 0 } },
		},
		PropGateTech = {
			{ mesh = 98183174911096, tex = "MeshyPropGateTech", size = { 12, 11, 4.09 }, at = { 0, 5.5, 0 } },
		},
		PropGateRoyal = {
			{ mesh = 109512480535906, tex = "MeshyPropGateRoyal", size = { 15, 12, 4.26 }, at = { 0, 6, 0 } },
		},
	},
}
