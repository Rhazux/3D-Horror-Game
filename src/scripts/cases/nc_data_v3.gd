extends RefCounted
## Data for generator version 3 (codes N??3-…). Authored in English.
## The twenty people, their names and their three characteristics are a fixed
## catalogue (catalog_version 1). A case borrows identities from it; it never
## assigns a different name or signature to the same person_id.

const GEN_VERSION := 3
const CATALOG_ID := "odlozene_spisy_fixed_people"
const CATALOG_VERSION := 1

## Six working characteristics. A code is shared by ten people; three codes
## together identify one person. Finding a characteristic is not proof of guilt.
const TRAITS := {
	"A": {"id": "twin_notch_tool_mark", "name": "Twin-Notch Tool Mark", "method": "photo",
		"what": "Two parallel notches pressed into a lock, latch or edge by the same flat tool.",
		"valid": "Both notches, the same spacing between them and the same angled shoulder on each notch.",
		"similar": "A single scratch, a screwdriver slip or a worn keyhole can look like a notch. One notch alone is not a match.",
		"action": "Examine the recorded close-up. Compare the spacing and shoulder of both notches with the reference relief."},
	"B": {"id": "waxed_cord", "name": "Waxed Cord", "method": "sample",
		"what": "Three-ply cotton cord with a brown wax coating, used to tie bundles and parcels.",
		"valid": "Three plies twisted to the right, wax filling the grooves and a waxy sheen where it was knotted.",
		"similar": "Plain string, parcel twine and bootlaces can be the same colour. Colour alone is not a match.",
		"action": "Take a fragment with tweezers and compare its twist and coating with the reference."},
	"C": {"id": "blue_wool_fibres", "name": "Blue Wool Fibres", "method": "sample",
		"what": "Short navy wool fibres with scaly surfaces, shed by a heavy knitted garment.",
		"valid": "Visible scales along each fibre under magnification and the same dyed core.",
		"similar": "Blue cotton, nylon carpet and uniform serge are also blue. Blue colour alone does not match.",
		"action": "Lift the fibres with tape, magnify them and compare the scale pattern with the reference."},
	"D": {"id": "diagonal_tape_cut", "name": "Diagonal Tape Cut", "method": "photo",
		"what": "Brown paper tape cut at a sharp diagonal and laid in two overlapping strips.",
		"valid": "A clean diagonal end at about forty-five degrees and a second strip overlapping the first.",
		"similar": "Torn tape has a ragged end. A square cut or a single strip is not this characteristic.",
		"action": "Photograph both tape ends and compare the cut and the overlap with the reference."},
	"E": {"id": "violet_copying_ink", "name": "Violet Copying Ink", "method": "compare",
		"what": "Violet aniline ink from a copying pencil that bleeds slightly into damp paper.",
		"valid": "Violet strokes with a feathered edge in the original and the same alteration in its carbon copy.",
		"similar": "Ordinary purple biro has a hard edge. Colour alone is not a full analysis of the ink.",
		"action": "Read the original beside its copy and compare the altered entry with the reference sample."},
	"F": {"id": "clipped_document_corner", "name": "Clipped Document Corner", "method": "turn",
		"what": "A page corner removed with scissors in one straight cut, taking a number or a signature with it.",
		"valid": "One straight cut across the corner, the same on the front and the back, often matching a missing piece.",
		"similar": "A torn or dog-eared corner is not a clipped corner. Check both sides and the edge.",
		"action": "Turn the document over, look at the edge on both sides and compare it with the reference."},
}
const TRAIT_ORDER := ["A", "B", "C", "D", "E", "F"]

## The fixed registry. Order here is not identity: ids are explicit.
## role: a stable occupation that makes sense in every building.
const PEOPLE := [
	{"id": "person_01", "name": "James Parker", "g": "m", "sig": ["A", "B", "C"], "role": "Locksmith", "bio": "Independent locksmith who services cabinets, safes and door furniture for public buildings."},
	{"id": "person_02", "name": "Oliver Hayes", "g": "m", "sig": ["A", "B", "D"], "role": "Electrician", "bio": "Electrician with the district works department, called out to faults in old wiring."},
	{"id": "person_03", "name": "Henry Collins", "g": "m", "sig": ["A", "B", "E"], "role": "Insurance assessor", "bio": "Assessor for a regional insurer who inspects losses, damage and stock claims."},
	{"id": "person_04", "name": "William Mercer", "g": "m", "sig": ["A", "B", "F"], "role": "Removals foreman", "bio": "Foreman of a removals firm that clears and moves furniture, files and equipment."},
	{"id": "person_05", "name": "George Foster", "g": "m", "sig": ["A", "C", "D"], "role": "Security patrolman", "bio": "Night patrolman for a security agency that checks locked buildings on a fixed round."},
	{"id": "person_06", "name": "Samuel Bennett", "g": "m", "sig": ["A", "C", "E"], "role": "Council auditor", "bio": "County council auditor who checks registers, cash books and inventories."},
	{"id": "person_07", "name": "Daniel Brooks", "g": "m", "sig": ["A", "C", "F"], "role": "Courier", "bio": "Courier who collects and delivers sealed packages between public offices."},
	{"id": "person_08", "name": "Arthur Wells", "g": "m", "sig": ["A", "D", "E"], "role": "Heating engineer", "bio": "Heating engineer who maintains boilers, radiators and pipe runs in old buildings."},
	{"id": "person_09", "name": "Thomas Fletcher", "g": "m", "sig": ["A", "D", "F"], "role": "Building inspector", "bio": "District building inspector who signs off repairs and closures."},
	{"id": "person_10", "name": "Edward Price", "g": "m", "sig": ["A", "E", "F"], "role": "Solicitor’s clerk", "bio": "Clerk to a firm of solicitors who serves papers and collects signed documents."},
	{"id": "person_11", "name": "Charlotte Mason", "g": "f", "sig": ["B", "C", "D"], "role": "Cleaning supervisor", "bio": "Supervisor for a contract cleaning firm that works evenings in public buildings."},
	{"id": "person_12", "name": "Amelia Reed", "g": "f", "sig": ["B", "C", "E"], "role": "Bookkeeper", "bio": "Freelance bookkeeper who keeps accounts for small institutions and charities."},
	{"id": "person_13", "name": "Eleanor Blake", "g": "f", "sig": ["B", "C", "F"], "role": "Photographer", "bio": "Commercial photographer who documents buildings, events and insurance damage."},
	{"id": "person_14", "name": "Grace Turner", "g": "f", "sig": ["B", "D", "E"], "role": "Telephone engineer", "bio": "Engineer for the telephone exchange who repairs lines and switchboards."},
	{"id": "person_15", "name": "Hannah Dawson", "g": "f", "sig": ["B", "D", "F"], "role": "Dispatcher", "bio": "Dispatcher for a delivery firm who books collections and signs for goods."},
	{"id": "person_16", "name": "Lucy Morgan", "g": "f", "sig": ["B", "E", "F"], "role": "Archivist", "bio": "Archivist at the county record office who collects and catalogues old registers."},
	{"id": "person_17", "name": "Alice Carter", "g": "f", "sig": ["C", "D", "E"], "role": "Catering supervisor", "bio": "Catering supervisor who runs kitchens and refreshment counters on contract."},
	{"id": "person_18", "name": "Sophie Hughes", "g": "f", "sig": ["C", "D", "F"], "role": "Upholsterer", "bio": "Upholsterer and textile restorer who repairs seats, curtains and hangings."},
	{"id": "person_19", "name": "Emma Wilson", "g": "f", "sig": ["C", "E", "F"], "role": "First-aid volunteer", "bio": "Volunteer first-aid attendant who covers evening events and late shifts."},
	{"id": "person_20", "name": "Victoria Lawson", "g": "f", "sig": ["D", "E", "F"], "role": "Property manager", "bio": "Property manager who handles leases, inspections and keys for the district."},
]

## Keyed by pavilion so the order of the dispatch photographs cannot change a visit.
const PRESENCE := {
	"Locksmith": {
		"prijem": "refitting the drug cabinet locks in the ward",
		"provoz": "changing the box-office cash drawer lock",
		"zasobovani": "servicing the registered-mail cage",
		"hudba": "replacing the lock on the vestry safe",
	},
	"Electrician": {
		"prijem": "tracing a fault on the ward emergency lights",
		"provoz": "checking the projector supply",
		"zasobovani": "rewiring the sorting-frame lamps",
		"hudba": "repairing the chancel lighting circuit",
	},
	"Insurance assessor": {
		"prijem": "assessing water damage in the records room",
		"provoz": "inspecting fire damage in the projection booth",
		"zasobovani": "assessing a claim for lost registered mail",
		"hudba": "valuing the silver after an earlier theft",
	},
	"Removals foreman": {
		"prijem": "moving filing cabinets out of the old wing",
		"provoz": "removing seats from the back stalls",
		"zasobovani": "clearing old sorting frames from the loading bay",
		"hudba": "moving pews for the floor repair",
	},
	"Security patrolman": {
		"prijem": "on the agency’s night round",
		"provoz": "on the agency’s night round",
		"zasobovani": "on the agency’s night round",
		"hudba": "on the agency’s night round",
	},
	"Council auditor": {
		"prijem": "auditing the drug register",
		"provoz": "auditing the box-office takings",
		"zasobovani": "auditing the registered-mail ledger",
		"hudba": "auditing the collection accounts",
	},
	"Courier": {
		"prijem": "collecting sealed pathology samples",
		"provoz": "delivering the reels for the last programme",
		"zasobovani": "bringing late registered bags from the station",
		"hudba": "delivering the diocesan post",
	},
	"Heating engineer": {
		"prijem": "bleeding the radiators on the ward",
		"provoz": "repairing the auditorium radiators",
		"zasobovani": "repairing the heating in the sorting hall",
		"hudba": "lighting the chapel boiler",
	},
	"Building inspector": {
		"prijem": "inspecting the old wing before its closure",
		"provoz": "inspecting the fire exits",
		"zasobovani": "inspecting the loading bay roof",
		"hudba": "inspecting the tower repairs",
	},
	"Solicitor’s clerk": {
		"prijem": "collecting a signed statement from the ward office",
		"provoz": "collecting the lease papers from the manager",
		"zasobovani": "serving papers on the office manager",
		"hudba": "collecting papers about a disputed bequest",
	},
	"Cleaning supervisor": {
		"prijem": "supervising the evening cleaning crew",
		"provoz": "cleaning the auditorium after the last showing",
		"zasobovani": "supervising the cleaning crew in the sorting hall",
		"hudba": "cleaning after the evening service",
	},
	"Bookkeeper": {
		"prijem": "balancing the ward petty cash",
		"provoz": "balancing the week’s takings",
		"zasobovani": "checking the postage accounts",
		"hudba": "balancing the parish accounts",
	},
	"Photographer": {
		"prijem": "photographing the old wing for the closure report",
		"provoz": "photographing the auditorium for the sale brochure",
		"zasobovani": "photographing storm damage at the loading bay",
		"hudba": "photographing the stained glass for the restoration fund",
	},
	"Telephone engineer": {
		"prijem": "repairing the ward switchboard",
		"provoz": "repairing the box-office telephone",
		"zasobovani": "repairing the sorting-office switchboard",
		"hudba": "fitting a telephone in the vestry",
	},
	"Dispatcher": {
		"prijem": "checking a disputed delivery of supplies",
		"provoz": "booking the return of the film reels",
		"zasobovani": "covering the night dispatch desk",
		"hudba": "booking the collection of the old pews",
	},
	"Archivist": {
		"prijem": "collecting old ward registers for the record office",
		"provoz": "collecting the old programme books",
		"zasobovani": "collecting old delivery ledgers",
		"hudba": "collecting the parish registers for safekeeping",
	},
	"Catering supervisor": {
		"prijem": "running the night canteen",
		"provoz": "running the refreshment counter",
		"zasobovani": "running the night canteen",
		"hudba": "serving refreshments after the evening service",
	},
	"Upholsterer": {
		"prijem": "repairing the curtains in the ward",
		"provoz": "repairing the auditorium seats",
		"zasobovani": "repairing the canvas sack trolleys",
		"hudba": "repairing the kneelers and altar hangings",
	},
	"First-aid volunteer": {
		"prijem": "covering the late shift in the waiting room",
		"provoz": "covering the late showing",
		"zasobovani": "covering the night shift first-aid post",
		"hudba": "covering the evening concert",
	},
	"Property manager": {
		"prijem": "showing the old wing to a prospective tenant",
		"provoz": "inspecting the building for the new lease",
		"zasobovani": "inspecting the empty upper floor",
		"hudba": "inspecting the vestry flat",
	},
}

## Victims: a separate registry. Never part of the suspect catalogue.
const VICTIMS := [
	["Margaret Ellison", "f"], ["Robert Kendall", "m"], ["Dorothy Ashworth", "f"], ["Frank Whitmore", "m"],
	["Irene Holloway", "f"], ["Walter Pemberton", "m"], ["Joan Radcliffe", "f"], ["Harold Thornton", "m"],
	["Edith Calloway", "f"], ["Leonard Ashby", "m"], ["Vera Lockwood", "f"], ["Stanley Cartwright", "m"],
	["Mabel Fairbrother", "f"], ["Cyril Haddon", "m"], ["Nora Gilchrist", "f"], ["Percy Wainwright", "m"],
]
## Named officials who wrote records. Separate from suspects and victims.
const STAFF := [
	["Agnes Pollard", "f", "the porter"], ["Bernard Croft", "m", "the night guard"], ["Winifred Hale", "f", "the duty clerk"],
	["Reginald Moss", "m", "the caretaker"], ["Ivy Sutcliffe", "f", "the night porter"], ["Douglas Kerr", "m", "the shift supervisor"],
	["Phyllis Garnett", "f", "the stores clerk"], ["Norman Tate", "m", "the duty foreman"],
]
const DATES := ["14 October 1996", "3 November 1994", "21 February 1998", "9 December 1995", "17 March 1997", "28 September 1993", "11 January 1999", "6 April 1992"]

## Four addresses. Room roles match the physical rooms that case_level builds.
const MAPS := [
	{"id": "prijem", "name": "St. Anne’s Hospital", "kind": "hospital",
		"rooms": {"V": "Reception", "R": "Corridor A", "S": "Nurses’ station", "O": "Examination room", "L": "Theatre annexe", "A": "Medical records", "T": "Linen store", "X": "Room 104"},
		"items": [["torch", "a heavy service torch"], ["wrench", "a pipe wrench"], ["stand", "a steel drip stand"], ["case", "a metal key case"]],
		"lodge": "R", "keyroom": "S"},
	{"id": "provoz", "name": "Greywick Picture House", "kind": "cinema",
		"rooms": {"V": "Staff entrance", "R": "Box office", "S": "Projection booth", "O": "Manager’s office", "L": "Rewind room", "A": "Film store", "T": "Plant room", "X": "Auditorium"},
		"items": [["torch", "a heavy usher’s torch"], ["crank", "a projector crank handle"], ["canister", "a steel film canister"], ["stanchion", "a brass stanchion post"]],
		"lodge": "R", "keyroom": "R"},
	{"id": "zasobovani", "name": "North Quay Sorting Office", "kind": "sorting",
		"rooms": {"V": "Staff entrance", "R": "Goods reception", "S": "Supervisor’s office", "O": "Sorting hall", "L": "Registered-mail cage", "A": "Delivery records", "T": "Tool store", "X": "Loading bay"},
		"items": [["torch", "a heavy service torch"], ["weight", "a cast-iron scale weight"], ["hook", "a steel sack hook"], ["wrench", "a pipe wrench"]],
		"lodge": "R", "keyroom": "S"},
	{"id": "hudba", "name": "Blackthorn Chapel", "kind": "chapel",
		"rooms": {"V": "Porch", "R": "Vestry", "S": "Choir room", "O": "Side chapel", "L": "Sacristy", "A": "Parish archive", "T": "Organ loft", "X": "Nave"},
		"items": [["torch", "a heavy service torch"], ["candlestick", "a brass altar candlestick"], ["bar", "an iron door bar"], ["hammer", "an organ tuning hammer"]],
		"lodge": "R", "keyroom": "R"},
]

## Sixteen premises (four per map). Each changes what happened, who had a
## reason to lie and which structure carries the proof.
## structures: chain = key handover chain, clock = two clocks, copy = original vs
## altered copy, witness = limited view, blood = presence or act, moved = body moved,
## order = event order from several records.
const PREMISES := [
	# ---- St. Anne's Hospital
	{"map": 0, "id": "drug_register", "title": "The altered drug register", "victim_role": "ward sister", "structures": ["copy", "chain", "order"],
		"motive": "The night’s entries in the controlled-drug register had been altered, and {victim} had started asking who signed them.",
		"reason": "A pharmacist comparing old registers for an inquiry found that the carbon copy and the original of that night disagree.",
		"original": "At the time the ward suspected {theory}, who had signed the register that evening and could not say where the missing ampoules went.",
		"consequence": "The inquiry closed the old drug-register file with the right name on it."},
	{"map": 0, "id": "concealed_error", "title": "The concealed error", "victim_role": "duty registrar", "structures": ["clock", "witness", "moved"],
		"motive": "{victim} intended to report a fatal error that someone on the ward wanted kept out of the notes.",
		"reason": "A nurse who left the hospital years ago wrote that the times in the night report were changed afterwards.",
		"original": "The first report blamed {theory}, who had argued with {victim} about the notes that evening.",
		"consequence": "The family of the patient finally received an honest account of that night."},
	{"map": 0, "id": "patient_property", "title": "The missing patient property", "victim_role": "ward porter", "structures": ["chain", "blood", "witness"],
		"motive": "{victim} had found that a patient’s valuables had left the property safe without a signature.",
		"reason": "A watch listed in the patient’s property book turned up in an auction catalogue.",
		"original": "Suspicion fell on {theory}, who had been seen near the property safe earlier that evening.",
		"consequence": "The patient’s family recovered the watch and the record of how it went missing."},
	{"map": 0, "id": "handover_gap", "title": "The gap at handover", "victim_role": "night sister", "structures": ["order", "clock", "copy"],
		"motive": "During the power cut at shift handover {victim} saw someone leave the records room with a folder.",
		"reason": "The hospital’s closure survey found two different handover books for the same night.",
		"original": "The ward assumed {theory} had used the power cut, because the handover book showed nobody else on the corridor.",
		"consequence": "The closure survey recorded what really happened during the handover."},
	# ---- Greywick Picture House
	{"map": 1, "id": "film_record", "title": "The edited reel", "victim_role": "projectionist", "structures": ["copy", "clock", "order"],
		"motive": "{victim} kept the booth log and had noticed that the reel record for the last programme had been edited.",
		"reason": "A film society restoring the last programme found a splice that does not match the booth log.",
		"original": "The manager told the police that {theory} had been alone in the booth that night.",
		"consequence": "The film society published the true account with the restored programme."},
	{"map": 1, "id": "backstage_blackmail", "title": "Blackmail backstage", "victim_role": "stage manager", "structures": ["witness", "blood", "chain"],
		"motive": "{victim} was being paid to keep quiet about letters hidden behind the stage.",
		"reason": "Letters found in the walls during demolition survey work mention payments for silence.",
		"original": "At the time {theory} was thought to be the blackmailer and the obvious suspect.",
		"consequence": "The letters went to the archive with an explanation of who wrote them and why."},
	{"map": 1, "id": "safety_check", "title": "The forged safety check", "victim_role": "duty manager", "structures": ["chain", "copy", "moved"],
		"motive": "{victim} refused to sign a safety check on the projector that had never been carried out.",
		"reason": "The licensing authority found the same inspection signed twice in two different hands.",
		"original": "The licensing file named {theory}, whose signature is on the inspection sheet.",
		"consequence": "The licensing authority corrected the record of the inspection."},
	{"map": 1, "id": "last_takings", "title": "The last night’s takings", "victim_role": "cashier", "structures": ["clock", "order", "blood"],
		"motive": "{victim} counted the takings of the last showing twice and the totals did not match.",
		"reason": "A bank bag with that night’s date was found under the box-office floor.",
		"original": "The manager believed {theory}, who carried the bank bag, had taken the missing money.",
		"consequence": "The bank bag went back to the archive with the right account of that night."},
	# ---- North Quay Sorting Office
	{"map": 2, "id": "diverted_parcel", "title": "The diverted registered parcel", "victim_role": "night supervisor", "structures": ["chain", "copy", "witness"],
		"motive": "{victim} traced a registered parcel that had been signed out to the wrong bag.",
		"reason": "An addressee’s grandson found the original registered slip in a family file and asked why the parcel never arrived.",
		"original": "The office blamed {theory}, whose bag code appears on the diverted parcel.",
		"consequence": "The addressee’s family learned where the parcel went and who sent it there."},
	{"map": 2, "id": "swapped_labels", "title": "The swapped labels", "victim_role": "sorting clerk", "structures": ["copy", "order", "moved"],
		"motive": "{victim} noticed that two sacks had swapped labels between sorting and loading.",
		"reason": "Two sacks with each other’s labels were found sealed in the old despatch store.",
		"original": "The labels were in {theory}’s handwriting, so the office looked no further.",
		"consequence": "The sacks were opened and the record of the night was corrected."},
	{"map": 2, "id": "weighbill", "title": "The altered weighbill", "victim_role": "weighbridge clerk", "structures": ["clock", "copy", "blood"],
		"motive": "{victim} found a weighbill that had been altered to hide a missing sack.",
		"reason": "An audit of old weighbills found that the copy and the original disagree by one sack.",
		"original": "{theory} signed the weighbill, so the auditors of the time named them.",
		"consequence": "The audit file now records the altered weighbill correctly."},
	{"map": 2, "id": "ramp_handover", "title": "The handover at the ramp", "victim_role": "loading foreman", "structures": ["witness", "chain", "order"],
		"motive": "{victim} refused to hand mail bags to a van that was not on the schedule.",
		"reason": "The van driver’s logbook from that night surfaced in a house clearance.",
		"original": "The foreman’s colleagues blamed {theory}, who was on the ramp when the van arrived.",
		"consequence": "The logbook and the corrected handover record went to the postal museum."},
	# ---- Blackthorn Chapel
	{"map": 3, "id": "collection", "title": "The stolen collection", "victim_role": "churchwarden", "structures": ["chain", "blood", "witness"],
		"motive": "{victim} counted the collection and found that the sealed bags had been opened.",
		"reason": "Restorers found offering envelopes from that night hidden behind the organ.",
		"original": "The parish quietly blamed {theory}, who had carried the collection to the vestry.",
		"consequence": "The parish wrote the name of the real thief into its records."},
	{"map": 3, "id": "parish_register", "title": "The missing register page", "victim_role": "verger", "structures": ["copy", "order", "clock"],
		"motive": "{victim} discovered that a page had been cut from the burial register.",
		"reason": "A family historian found the missing entry in the diocesan transcript.",
		"original": "The verger’s notes pointed to {theory}, who had borrowed the register that week.",
		"consequence": "The diocesan transcript and the parish register now agree again."},
	{"map": 3, "id": "bequest", "title": "The disputed bequest", "victim_role": "parish treasurer", "structures": ["copy", "witness", "moved"],
		"motive": "{victim} held the only signed copy of a bequest that would have given the chapel a house.",
		"reason": "A solicitor’s file shows that the signed copy was in the vestry safe the night it vanished.",
		"original": "The parish suspected {theory}, who stood to lose most from the bequest.",
		"consequence": "The bequest was finally read as it was written."},
	{"map": 3, "id": "repair_cover", "title": "The repair cover-up", "victim_role": "organist", "structures": ["clock", "chain", "blood"],
		"motive": "{victim} saw that the tower repair had been paid for twice and threatened to tell the diocese.",
		"reason": "Tower scaffolding records show work billed for a night when the tower was locked.",
		"original": "The repair committee blamed {theory}, who held the tower key that week.",
		"consequence": "The diocese corrected the repair accounts and the record of the organist’s death."},
]

## Structures as mechanisms in the generator.
const STRUCT_MECH := {"chain": "otisk", "clock": "synchronizace", "copy": "cislo", "witness": "witness", "blood": "krev", "moved": "", "order": ""}

## Alibi sources per building. {from} {to} {names}.
const ALIBI := [
	[
		["calls", "Switchboard call log", "Line 12 was engaged from {from} to {to}. Caller or callers: {names}. The operator confirms the voices against the names.", "the hospital switchboard"],
		["patrol", "Basement patrol log", "Basement and boiler room patrol, {from} to {to}. Each checkpoint reader logged a visit. Signed by {names}.", "the patrol log"],
		["treatment", "Casualty treatment record", "{from} to {to}: treatment of a cut hand in casualty. Patients: {names}. Signed by the attending doctor.", "casualty"],
		["lift", "Works department job sheet", "Lift repair on the third floor, {from} to {to}. Worked without a break: {names}. Checked by the foreman.", "the works department"],
		["ambulance", "Ambulance run sheet", "Run to the county hospital and back, {from} to {to}. On board: {names}.", "ambulance control"],
		["meeting", "Night meeting attendance", "Night staff meeting in the boardroom, {from} to {to}, door locked from inside. Present: {names}.", "the board secretary"],
		["stock", "Pharmacy stock-take sheet", "Stock-take in the locked pharmacy, {from} to {to}. Counted by: {names}.", "the pharmacy"],
	],
	[
		["calls", "Box-office telephone log", "The box-office line was engaged from {from} to {to}. On the line: {names}. The exchange confirms the call.", "the telephone exchange"],
		["patrol", "Fire watch log", "Fire watch round of the circle and stairs, {from} to {to}, each door clock punched. Signed by {names}.", "the fire watch"],
		["showing", "Usher rota for the late showing", "Ushering in the stalls during the late showing, {from} to {to}, in view of the audience. On duty: {names}.", "the duty manager"],
		["repair", "Seat repair job sheet", "Repairing seats in the front circle, {from} to {to}, with the house lights up. Worked: {names}.", "the maintenance book"],
		["bank", "Night safe receipt", "Night safe deposit at the bank on Market Street, {from} to {to} including the walk. Signed: {names}.", "the bank"],
		["meeting", "Staff meeting minutes", "Staff meeting in the café, {from} to {to}. Present: {names}.", "the minute book"],
		["cafe", "Café till roll", "Serving at the café counter, {from} to {to}, a sale rung up every few minutes. Till operator: {names}.", "the café till"],
	],
	[
		["calls", "Switchboard call log", "Line 3 was engaged from {from} to {to}. On the line: {names}. The exchange confirms the call.", "the telephone exchange"],
		["patrol", "Yard patrol log", "Yard and fence patrol, {from} to {to}. Each gate clock punched. Signed by {names}.", "the patrol log"],
		["van", "Van run sheet", "Collection run to the railway station and back, {from} to {to}. In the van: {names}.", "the transport office"],
		["frames", "Sorting frame rota", "Sorting at frame 6 in full view of the hall, {from} to {to}. At the frame: {names}.", "the hall supervisor"],
		["weigh", "Weighbridge ticket book", "Weighing outgoing mail at the weighbridge, {from} to {to}, a ticket every few minutes. Weighed by: {names}.", "the weighbridge"],
		["meeting", "Union meeting attendance", "Union branch meeting in the canteen, {from} to {to}. Present: {names}.", "the branch secretary"],
		["canteen", "Canteen till roll", "Serving at the canteen counter, {from} to {to}. Till operator: {names}.", "the canteen till"],
	],
	[
		["calls", "Vicarage telephone log", "The vestry line was engaged from {from} to {to}. On the line: {names}. The exchange confirms the call.", "the telephone exchange"],
		["choir", "Choir practice register", "Choir practice in the hall next door, {from} to {to}, register taken at both ends. Present: {names}.", "the choirmaster"],
		["concert", "Concert stewarding rota", "Stewarding the concert in the church hall, {from} to {to}, in view of the audience. On duty: {names}.", "the concert secretary"],
		["bells", "Bell-ringing log", "Practice on the bells, {from} to {to}, the tower door locked behind the band. Ringing: {names}.", "the tower captain"],
		["meeting", "Parish council minutes", "Parish council meeting in the hall, {from} to {to}. Present: {names}.", "the parish clerk"],
		["visit", "Hospital visiting book", "Visiting a parishioner at the cottage hospital, {from} to {to}. Signed in and out: {names}.", "the cottage hospital"],
		["tea", "Tea rota", "Serving tea after the concert, {from} to {to}. At the urn: {names}.", "the concert secretary"],
	],
]

## Where each characteristic shows up, per building: trace text and the
## record that connects it to the attack.
const TRACES := {
	"A": [["the latch of the drug cabinet", "the latch"], ["the lock of the projection-booth door", "the lock"], ["the hasp of the registered-mail cage", "the hasp"], ["the lock of the vestry safe", "the lock"]],
	"B": [["a cord tying the bundle of drug cards", "the cord"], ["a cord tying a bundle of letters", "the cord"], ["a cord on a sealed mail bag", "the cord"], ["a cord on the bundle of offering envelopes", "the cord"]],
	"C": [["fibres caught on the splintered door frame", "the fibres"], ["fibres caught on a broken seat spring", "the fibres"], ["fibres caught on the sack trolley handle", "the fibres"], ["fibres caught on the pew end", "the fibres"]],
	"D": [["tape resealing the property envelope", "the tape"], ["tape holding a spliced reel tin shut", "the tape"], ["tape resealing a registered packet", "the tape"], ["tape resealing the collection bag", "the tape"]],
	"E": [["an altered entry in the night book", "the entry"], ["an altered entry in the booth log", "the entry"], ["an altered entry in the registered ledger", "the entry"], ["an altered entry in the service register", "the entry"]],
	"F": [["a clipped corner on the handover sheet", "the sheet"], ["a clipped corner on the inspection sheet", "the sheet"], ["a clipped corner on the weighbill", "the weighbill"], ["a clipped corner on the register page", "the page"]],
}
## Where an unrelated, ordinary example of a characteristic sits in the building.
const AMBIENT := {
	"A": ["an old latch in the cleaner’s cupboard", "an old lock in the plant room", "an old hasp in the tool store", "an old lock on the coke store"],
	"B": ["cord on a parcel of old linen", "cord on a bundle of old posters", "cord on a bale of spare sacks", "cord on a bundle of old hymn books"],
	"C": ["fibres on a coat hook in the staff room", "fibres on the cloakroom rail", "fibres on the locker room bench", "fibres on the choir robe rail"],
	"D": ["tape on a repaired light switch cover", "tape on a repaired poster frame", "tape on a repaired sorting slot", "tape on a repaired hymn board"],
	"E": ["a copying-pencil note on a laundry list", "a copying-pencil note on a stock list", "a copying-pencil note on a canteen list", "a copying-pencil note on a flower rota"],
	"F": ["a clipped corner on an old timetable", "a clipped corner on a used ticket stub", "a clipped corner on an old rota", "a clipped corner on an old notice"],
}
