extends RefCounted

const Paper:=preload("res://scripts/cases/case_paper_ui.gd")
const Preview:=preload("res://scripts/cases/kit_preview.gd")
const Badge:=preload("res://scripts/cases/service_badge.gd")
const METHODS:={
	2:["torch","Tilt the beam with R to pick out a raised mark. Compare two reels and loop a passage in AP-2."],
	3:["camera","Keep the first outline in the viewfinder while you line up a second photograph."],
	4:["ls3","Keep a second working time alongside the original clock."],
	5:["print","Turn a print to compare the direction of its ridges."],
	6:["sample","Lay two sample records next to one another."],
	7:["tweezers","Check the direction of fibres on the lift."],
	8:["ls3","Trace a second route without erasing the first."],
	9:["camera","Review your photographs together on one sheet."],
	10:["ls3","Write down two versions of the same event."],
	12:["ap2","Arrange your marked passages in listening order."],
	15:["ls3","Align overlapping details on the light table."],
	20:["ls3","Review your two accounts at the reconstruction table."],
	25:["ls3","Start from your own working template."]
}

static func mount(host:VBoxContainer,office)->void:
	var wallet:=Career.load_profile()
	var info:=Career.progress(wallet)
	var spread:=HBoxContainer.new()
	spread.add_theme_constant_override("separation",18)
	host.add_child(spread)
	var pages:=[]
	for i in 2:
		var leaf:=Paper.panel(Paper.PAPER if i==0 else Color("#f0e9d7"),Color("#826342"),20,1)
		spread.add_child(leaf)
		var col:=VBoxContainer.new()
		col.custom_minimum_size.x=455
		col.add_theme_constant_override("separation",10)
		leaf.add_child(col)
		pages.append(col)
	var left:VBoxContainer=pages[0]
	var right:VBoxContainer=pages[1]
	left.add_child(Paper.lbl("Service Record",37,Paper.GREEN,"title"))
	var badge:=Badge.new()
	left.add_child(badge)
	badge.refresh(wallet,454,GameState.text_large)
	left.add_child(Paper.rule())
	if wallet.get("read_only",false):
		left.add_child(Paper.lbl("Account unavailable. Check your profile before making a purchase.",22,Paper.RED,"semi",true))
		return
	var cash:=Career.credits(wallet)
	left.add_child(Paper.lbl("%d XP total     ·     %d cases closed"%[info.xp,wallet.get("closures",{}).size()],24,Paper.INK,"semi",true))
	left.add_child(Paper.lbl("Wallet     %d Coins     ·     Held     %d"%[wallet.coins,Career._reserved(wallet)],22,Paper.INK,"body",true))
	left.add_child(Paper.lbl("Available now     %d Coins"%cash,25,Paper.GREEN,"semi",true))
	left.add_child(Paper.rule())
	var latest:Dictionary={}
	for receipt in wallet.get("claimed",{}).values():
		if receipt is Dictionary and str(receipt.get("at",""))>str(latest.get("at","")):latest=receipt
	var caption:="File your report at the exit. Support each answer with the original records."
	if not latest.is_empty():
		caption="Last report    %s\n+%d XP      +%d Coins"%[latest.get("code",""),latest.get("xp",0),latest.get("coins",0)]
	left.add_child(Paper.lbl(caption,21,Paper.INK_BLUE,"body",true))
	var toggle:=Paper.button("",20)
	var mode:=func():
		toggle.text="Office badge    ·    "+["Always","After changes","Hidden"][office.badge_style]
	mode.call()
	toggle.pressed.connect(func():
		office.badge_style=(office.badge_style+1)%3
		var config:=ConfigFile.new()
		config.set_value("display","badge",office.badge_style)
		if config.save(DataDir.p("office.cfg"))!=OK:toggle.tooltip_text="Could not save this setting."
		office.badge_state=""
		mode.call())
	left.add_child(toggle)
	var next:=int(info.level)+1
	var spec:Array=METHODS.get(next,["ls3","Inspect your service record and the letters from completed cases at the evidence wall."])
	right.add_child(Paper.lbl("NEXT   /   %d XP remaining"%info.remaining if next<=30 else "SERVICE CHRONICLE",20,Paper.AMBER,"type"))
	right.add_child(Paper.lbl(Career.milestone(mini(next,30)),28,Paper.GREEN,"semi",true))
	var sample:=Preview.new()
	sample.custom_minimum_size=Vector2(385,202)
	right.add_child(sample)
	sample.inspect_item(spec[0],Career.active_skin(wallet,spec[0]))
	right.add_child(Paper.lbl(spec[1],20,Paper.INK,"body",true))
	var trial:=Paper.button("Try at the workbench" if next<=30 else "Open the evidence wall",22,true)
	right.add_child(trial)
	trial.pressed.connect(func():
		office.close_page()
		if next>30:office.open_station("wall")
		else:office._show_workshop("try"))
