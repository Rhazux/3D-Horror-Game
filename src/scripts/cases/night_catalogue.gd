extends RefCounted
## N9 shift files. Public observations are authored here, decisions live in the grader.
## [asset, title, question, alternatives, apparatus, answer-bearing cue groups,
##  tape room, control room, register room, station room, hook, control, route, observation, finding]
const KEYS:=["round","pane","wheels","splice","carbon","blackout","weight","strap","gate","door","practice","hook"]
const METHODS:={"light":"Use the flashlight (1, F) and press E to test the mechanism.",
	"frame":"Take out the camera (4) and photograph the detail with E.",
	"lift":"Use tweezers (5) and lift the retaining strip with E."}

static func file(index:int,b:bool)->Dictionary:
	var k:String=KEYS[index]
	var row:Array
	match k:
		"round":
			row=["The quiet bed","Could Nora have been at bed four when the door opened at 22:10:00?",
				["No, she could not reach the bed","Yes, she was seen there"],"light",[[3],[4,5,6]],"S","A","R","X",
				"The bell went quiet. The porter wrote down an arrival. What did the desk actually confirm?",
				["Line calibration","Paired pulses • A 22:00:00 / B 22:02:00 and A 22:12:00 / B 22:14:00. No adjustment or drift.",
				"Desk, bedside and Room 104 door sensor use A. Departure at 22:10:00. Desk mute 22:09:13. Bedside reset "+("22:09:56." if b else "22:10:29.")],
				["Porter’s carbon","22:09:25 A • I put the parcel into "+("the relief nurse’s" if b else "Nora Vale’s")+" hands at reception. The courier knew her and countersigned in person.",
				("Repair passed at 22:05. Passage open. Screen removed. From inside 104 I watched Nora’s face at bed four without interruption, 22:09:52–22:10:08 A. We trained together. Signed, ward sister." if b else "The short passage was locked until 22:20. Both seals intact. On the only detour the two safety locks run in series for 30 s then 25 s. Neither can be skipped.")],
				["Bed four • call unit","Desk mute silences the buzzer. The amber signal stays on. Only the lever beside the bed clears it."],
				("The witness saw Nora before and after the sensor fired. The local lever agrees. The call alone only promised a visit." if b else "Even ignoring walking, 22:09:25 plus 55 seconds is 22:10:20. Quiet at the desk cannot place Nora at the bed.")+" B was two minutes fast. The promise came at 22:09:10 A."]
		"pane":
			row=["The white cuff","Where was the coat when the porter saw it?",["Beside the ward","Beside reception"],"frame",[[3],[5]],"A","S","T","R",
				"A porter says he saw a coat leaving. The original photograph shows two similar panes.",
				["Glazier’s invoice","Only pane "+("II" if b else "I")+" retained its silver backing. The other was replaced with clear glass.","The panes have not moved since the repair. Only a reflection reverses the printed bag."],
				["Curtain photograph","The open curtain exposes both panes but hides the passage between them.","Porter on the cross, eyes at 1.65 m. No direct view behind either screen. Repeat the exposure from the same mark."],
				["Sightline negative","At the porter’s mark, pane I faces the ward. Pane II faces reception. The blind spot runs between the two."],
				"The reversed lettering selects the silvered pane. Its angle places the coat. It cannot identify the wearer."]
		"wheels":
			row=["The night return","Which trolley supplied the tray signed in after midnight?",["Upper floor trolley","Ground floor trolley"],"lift",[[3],[5]],"T","R","A","L",
				"One signature was taken for a return. Did the nurse receive the whole trolley?",
				["Night receipts","23:58 • white wrapper. 00:01 next day • blue wrapper, countersigned. Seal intact.","Tray catches were sealed to their original frames before the shift. Both seals survived removal. Blue wrapper carries die "+("J." if b else "K.")],
				["Wheel inspection","The squeaking trolley stayed upstairs. The quiet trolley stayed downstairs.","K was fitted to the squeaking frame and J to the quiet one. One detachable tray per frame."],
				["Retaining plate","Beneath the blue seal, the cut matches die "+("J" if b else "K")+". The seal passes through the tray tab only."],
				"The witness handled a tray. The date picks the blue wrapper, the tab identifies its frame. Neither trolley had to change floors."]
		"splice":
			row=["A second bow","What made the pianist stand twice?",["A repeated strip","A second take"],"lift",[[3],[5]],"S","A","R","L",
				"The projectionist was blamed for running the film back.",
				["Cutting notes","Camera originals carry successive edge marks. Duplicates preserve the source mark.","A second take starts on a new number. All joins were inspected after the show."],
				["Projector log","The footage counter advances only during forward travel and reverses on wind-back.","First bow • camera mark 41. No counter reset. A join follows the first bow."],
				["Splice cover","The strip under the second bow carries camera mark "+("42." if b else "41.")],
				"The counter kept advancing. Compare the second camera mark to the first to separate a duplicate from another take."]
		"carbon":
			row=["The purple slip","How many refunds were actually paid?",["One","Two"],"frame",[[3],[5]],"R","A","S","O",
				"Two slips for one seat were pinned together after the late show.",
				["Till instructions","Purple paper takes transfers. It can also be fed through separately.","Each payment punches a fresh serial through every sheet in the till."],
				["Refund diary","The top slip has punch 19. One payment per unique serial, even if a seat was resold.","No voids. The next serial after 19 is 20. Both slips are on the contact sheet."],
				["Punch enlargement","The lower purple slip reads "+("20." if b else "19.")],
				"Two sheets for one seat need not mean two payments. Compare the punch on the purple copy to the first."]
		"blackout":
			row=["Exit lights","Which supply lit the steps during the test?",["Reserve cell","Second mains feed"],"light",[[4],[5]],"T","S","R","X",
				"The curtain vanished but someone could still read a step number.",
				["Wiring card","Isolation cuts the stage only. The aisle selector takes one of two independent feeds.","Top contact • cell. Bottom contact • second mains. The cover has been sealed since installation."],
				["Maintenance book","Both standby lines tested live before the show. No automatic transfer.","Only the selected contact can light the numbers. Test the switch under the aisle cover."],
				["Aisle selector","The "+("bottom" if b else "top")+" contact closes when the test load is applied."],
				"The surviving number means the aisle was live. Only the contact test distinguishes the two remaining supplies."]
		"weight":
			row=["Hold the van","Was the bag itself over the limit?",["Within limit","Over limit"],"light",[[3],[5]],"S","A","T","O",
				"The needle was above zero before the bag was even loaded.",
				["Weighing ticket","Gross 21 kg. Carrier maximum 20 kg net, inclusive.","The original pan is still wired to the scales. Each division on the outer ring is one kg."],
				["Scale service","There are two concentric scales. The operator dictated the inner reading, including the empty pan.","Each inner division equals "+("a quarter of one" if b else "one")+" outer division. Calibration intact."],
				["Scale stop","The empty pan rests at the second inner division and returns there under test."],
				"Subtract the empty pan in kilograms. The inner and outer divisions must be compared before using the limit."]
		"strap":
			row=["Under the buckle","Where did the missing sack belong?",["Local round","Coastal route"],"lift",[[3],[4,5]],"L","S","A","X",
				"A loose strap has brought two claims for one sack.",
				["Route stamps","White lining means the strap can be removed. Exterior blue labels belong to straps.","The permanent punch inside the seam travels with the sack."],
				["Dispatch ledger","Local • three holes. Coast • two holes.","No rebagging. One mark on the fabric, a second mark on the outside label."],
				["Buckled seam","Under the buckle the white lining lifts away. The fabric has "+("two" if b else "three")+" punched holes."],
				"The removable strap can travel on another bag. Match the fabric punch to the dispatch ledger."]
		"gate":
			row=["Clear to go","What did the green light actually confirm?",["Weighing complete","Vehicle passed the gate"],"frame",[[4],[6]],"T","R","S","A",
				"The driver was cleared. The supervisor counted a departure.",
				["Wiring change","Green indicator beside the scale • cable A. Outside repeater • cable B.","The circuit was rerouted at noon. Refer to the dated panel image, not the painted labels."],
				["Engineer’s report","Terminal 5 follows the axle sensor beyond the barrier. Terminal 3 follows the weigh printer.","Tested before and after the shift. Both switches work."],
				["Dated panel image","After the refit, A goes to terminal "+("5 and B to 3." if b else "3 and B to 5.")],
				"The witness saw the inside lamp. Follow A to its actual switch, rather than assuming a lamp means a departure."]
		"door":
			row=["Both hands full","Could one person prop the door with a foot?",["Yes, the foot catch held","No, another hand was needed"],"light",[[3],[4]],"S","T","R","O",
				"The cleaner remembers one person carrying the flowers. Both hands were occupied.",
				["Door repair","The heavy leaf closes under spring pressure. The foot catch is the only hold-open device.","The iron bar requires a hand unless the catch locks. A kick alone releases it."],
				["Sexton’s diary","No wedges. The flowers passed through before repairs. The service seal on the old assembly is intact.","Use the lower stop at full load. An unloaded test is unreliable."],
				["Spring stop","Under load, the lower catch "+("slips back immediately." if b else "locks until released.")],
				"Hands were occupied. Test whether the foot catch was enough. Needing help does not identify a helper."]
		"practice":
			row=["The same cough","What did the microphone capture?",["Live singers","Yesterday’s rehearsal"],"frame",[[3],[4]],"T","A","S","R",
				"The same page, the same cough and a falling book. Was anyone singing tonight?",
				["Patch diagram","Input L • live choir. Input P • yesterday’s uncut practice reel.","The witness listened on the monitor line. Only one input reaches the monitor at a time."],
				["Sacristan’s note","A cough and a dropped book were both on yesterday’s reel. That alone cannot rule out a repeat.","The timed contact sheet covers the whole call. Read the monitor selector, not the red power bulb."],
				["Monitor photograph","The marked pointer stayed on "+("P." if b else "L.")],
				"A familiar sound is not a date. The selected input determines which performance reached the listener."]
		"hook":
			row=["The brass hook","What did the returned key actually open?",["Gallery","Vestry"],"lift",[[3],[4,5]],"R","T","A","L",
				"The cleaner signed for the gallery key. The brass hooks had been moved.",
				["Joiner’s docket","Painted labels came off for polishing. Square heads were reused.","Only the cut below the collar distinguishes the two lock families."],
				["Lock register","Gallery • deep V. Vestry • shallow U. One original of each.","The porter sealed both hooks before any key could be removed. Match shape and position to the call."],
				["Key collar","Under Gallery, the square-headed key has a "+("shallow U." if b else "deep V.")],
				"The call identifies the hook and head. The cut under the collar identifies the lock."]
	return {"asset":k,"title":row[0],"question":row[1],"options":row[2],"method":row[3],"quotes":row[4],
		"mic":row[5],"control":row[6],"register":row[7],"bench":row[8],"hook":row[9],
		"rules":row[10],"movement":row[11],"test":row[12],"explanation":row[13]}
