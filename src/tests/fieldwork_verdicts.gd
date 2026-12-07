extends SceneTree
# File deliberately incomplete and mistaken drafts in the two published cases.
# Full supported answers and walking routes are covered by district_walk.
var game
var failures:Array[String]=[]

func _initialize():run.call_deferred()

func check(ok:bool,reason:String):
	if not ok:
		failures.append(reason)
		push_error(reason)

func run():
	game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for code in ["SF2-22-00000","SF2-32-00000"]:
		for wrong in [true,false]:
			game.depart(code)
			while game.ui.page!="Opening file":await process_frame
			game.free_look()
			for id in ["roster","copy","letter"]:
				game.interact(id)
				game.free_look()
			var c:Dictionary=game.c
			if wrong:
				# Only the attendance roll is attached; it puts an innocent person in the building.
				game.run.draft[0]=c.holding
				game.run.links[0]=["roster"]
			game.run.draft[2]=c.interval
			game.run.links[2]=["copy"]
			game.run.draft[3]=c.story.motive
			game.run.links[3]=["letter"]
			var prior_credits:int=game.state.credits
			var prior_count:int=game.state.archive.size()
			game.interact("exit")
			game.ui.go("Confirm submission")
			game.ui.submit()
			var result:Dictionary=game.last_result
			check(result.code==code and result.score==1,"Unexpected case or score")
			check(result.rows[0].state==("Incorrect" if wrong else "Unanswered"),"Identity feedback")
			check(result.rows[1].state=="Unanswered","Place feedback")
			check(result.rows[2].state=="Correct, insufficient support" and not result.rows[2].assessment.is_empty(),"Missing independent clock explanation")
			check(result.rows[3].state=="Supported" and result.reward==20,"Motive feedback or reward")
			check(game.state.credits==prior_credits+20 and game.state.archive.size()==prior_count+1,"Duplicate reward or attempt")
			game.office()
			game.interact("folder")
			check(game.ui.archive_item.rows==result.rows and game.ui.archive_item.run==result.run,"Archived rows differ")
			game.free_look()
	print("FIELD REPORT VARIANTS 4 submissions, ",failures.size()," failures")
	game.queue_free()
	for i in 5:await process_frame
	quit(0 if failures.is_empty() else 1)
