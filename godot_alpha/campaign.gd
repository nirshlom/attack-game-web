extends RefCounted

const MISSIONS := [
	{
		"title": "The Nest", "objective": "Clear the nest", "difficulty": "easy",
		"start": Vector2(170, 650), "speed": 15.0, "spread": 0.13,
		"guards": [Vector2(978, 245), Vector2(1075, 440)],
		"cover": [Rect2(630, 123, 220, 149), Rect2(704, 496, 176, 51),
			Rect2(389, 273, 61, 93), Rect2(467, 627, 85, 53), Rect2(947, 620, 96, 45)],
		"trees": [Vector2(96, 140), Vector2(283, 137), Vector2(525, 117), Vector2(1153, 133),
			Vector2(1189, 304), Vector2(104, 420), Vector2(299, 533), Vector2(584, 707), Vector2(1165, 707)],
		"shelters": [], "mine_positions": []
	},
	{
		"supply_shelter": 1,
		"ground": Color("626744"), "outpost_palette": true,
		"title": "The Outpost", "objective": "Clear the four-person outpost", "difficulty": "medium",
		"start": Vector2(140, 660), "speed": 15.0, "spread": 0.11,
		"guards": [Vector2(930, 170), Vector2(1070, 350), Vector2(950, 560), Vector2(720, 300)],
		"cover": [
			Rect2(560, 100, 210, 140),
			Rect2(600, 480, 180, 44),
			Rect2(340, 240, 52, 78),
			Rect2(390, 620, 80, 50),
			Rect2(880, 610, 90, 42),
			Rect2(420, 360, 110, 32),
			Rect2(820, 300, 48, 78)
		],
		"trees": [
			Vector2(72, 105), Vector2(212, 103), Vector2(394, 88), Vector2(865, 100),
			Vector2(892, 228), Vector2(78, 315), Vector2(224, 400), Vector2(438, 530), Vector2(874, 530),
			Vector2(300, 110), Vector2(510, 80), Vector2(1040, 260), Vector2(1180, 160),
			Vector2(1140, 420), Vector2(1200, 740), Vector2(640, 720), Vector2(260, 740), Vector2(90, 560)
		],
		"shelters": [
			Rect2(1010, 100, 150, 110),
			Rect2(1020, 600, 180, 100)
		],
		"mine_positions": [
			Vector2(300, 560), Vector2(520, 300), Vector2(840, 450), Vector2(1050, 420),
			Vector2(270, 360), Vector2(780, 270)
		]
	},
	{
		"title": "Relay Yard", "objective": "Secure the relay yard", "difficulty": "hard",
		"start": Vector2(96, 410), "speed": 20.0, "spread": 0.09, "ground": Color("394035"),
		"sections": [
			{"name": "Cable Depot", "guards": [Vector2(690, 220), Vector2(840, 460), Vector2(1040, 620), Vector2(820, 685)],
				"cover": [Rect2(305, 170, 85, 160), Rect2(490, 490, 150, 62), Rect2(850, 295, 135, 60)],
				"trees": [Vector2(200, 680), Vector2(1040, 145)], "shelters": [Rect2(620, 610, 155, 85)]},
			{"name": "Switchyard", "guards": [Vector2(580, 325), Vector2(915, 185), Vector2(1040, 520), Vector2(710, 610)],
				"cover": [Rect2(360, 240, 95, 140), Rect2(590, 405, 150, 55), Rect2(835, 435, 90, 160)],
				"trees": [Vector2(200, 135), Vector2(1070, 710)], "mine_positions": [Vector2(490, 550), Vector2(810, 270)]},
			{"name": "Mast Yard", "guards": [Vector2(540, 200), Vector2(685, 640), Vector2(925, 310), Vector2(1010, 585), Vector2(1090, 175)],
				"cover": [Rect2(325, 470, 100, 110), Rect2(690, 230, 95, 170), Rect2(805, 560, 125, 55)],
				"shelters": [Rect2(345, 145, 125, 85)], "mine_positions": [Vector2(520, 385), Vector2(980, 445)]}
		]
	},
	{
		"title": "Last Signal", "objective": "Restore the beacon", "difficulty": "expert",
		"start": Vector2(96, 410), "speed": 25.0, "spread": 0.07, "ground": Color("2e3943"),
		"sections": [
			{"name": "Gate Court", "guards": [Vector2(565, 240), Vector2(650, 630), Vector2(905, 425), Vector2(1070, 210), Vector2(815, 685)],
				"cover": [Rect2(260, 210, 76, 185), Rect2(440, 510, 145, 50), Rect2(720, 320, 100, 145)],
				"shelters": [Rect2(920, 555, 150, 110)], "mine_positions": [Vector2(440, 335), Vector2(745, 545)]},
			{"name": "Generator Court", "guards": [Vector2(540, 540), Vector2(665, 185), Vector2(925, 360), Vector2(1060, 685), Vector2(750, 690)],
				"cover": [Rect2(355, 275, 110, 145), Rect2(590, 440, 90, 110), Rect2(805, 215, 130, 65), Rect2(880, 585, 124, 50)],
				"trees": [Vector2(175, 660), Vector2(1070, 140)], "mine_positions": [Vector2(460, 625), Vector2(785, 395)]},
			{"name": "Beacon Court", "guards": [Vector2(550, 190), Vector2(710, 640), Vector2(885, 410), Vector2(1085, 235), Vector2(1000, 690)],
				"cover": [Rect2(280, 475, 105, 120), Rect2(485, 290, 150, 65), Rect2(730, 445, 80, 100), Rect2(950, 555, 125, 65)],
				"shelters": [Rect2(745, 130, 130, 90)], "mine_positions": [Vector2(410, 380), Vector2(635, 570), Vector2(1020, 460)],
				"beacon": true}
		]
	}
]
