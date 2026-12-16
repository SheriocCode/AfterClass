extends RefCounted
# Source-only tool. Keep a distinction between an entire speaker|line,
# a pair of literals, the words alone, a decision and a formatted line.
# Never claim that an identical line proves which call site fired.
var by_line={}
var by_text={}
var pairs={}
var catalog={}
var replies={}
var invalid=[]
var used={}
var detail={}
var count={"dialogue":0,"pair":0,"words":0,"template":0,"choice":0}
var quoted=RegEx.new()

func add(table,key,where):
	if not table.has(key):table[key]=[]
	if where not in table[key]:table[key].append(where)

func scan_text(path):
	var script=FileAccess.get_file_as_string("res://"+path)
	var lines=script.split("\n")
	var has_patterns=script.contains("const LINE_VARIANTS=")
	for i in lines.size():
		var line=lines[i]
		if line.strip_edges().begins_with("#"):continue
		var tokens=quoted.search_all(line)
		if tokens.is_empty():continue
		var at=path+":"+str(i+1)
		var prev=""
		for hit in tokens:
			var words=hit.get_string(1)
			if words.contains("|"):
				if words.count("|")==1 and not words.contains("%s"):add(by_line,words,at)
			elif words!="":
				add(by_text,words,at)
				if prev!="":add(pairs,prev+"|"+words,at)
			prev=words
	if has_patterns:
		var patterns=load("res://"+path).get_script_constant_map().get("LINE_VARIANTS",{})
		for name in patterns:
			var rule=patterns[name]
			if not rule is Array or rule.size()!=2 or not rule[0] is String or not rule[1] is Array or rule[0].count("|")!=1 or rule[0].count("%s")!=1:
				invalid.append("Malformed line template "+path+" / "+name)
				continue
			var address=""
			for i in lines.size():
				if lines[i].contains('"'+rule[0]+'"'):address=path+":"+str(i+1)
			if address=="":invalid.append("Template must be a literal "+path+" / "+name)
			for value in rule[1]:
				if value=="":continue
				var rendered=rule[0]%value
				if catalog.has(rendered):invalid.append("Ambiguous line template "+rendered)
				catalog[rendered]={"format":rule[0],"value":value,"location":address,"field":name}

func pick(key,text,mode,links):
	if links.is_empty():
		invalid.append("No "+mode+" source for "+key)
		return
	used[key]=links
	detail[key]=text
	detail[key].kind=mode
	count[mode]+=1

func setup(scene,files):
	quoted.compile('"([^"\\n]*)"')
	for path in files:
		if path.begins_with("scripts/") and path.ends_with(".gd"):scan_text(path)
	# Choices need both authored options. A replay of the same words in a
	# notebook is not the script that leads to the next scene.
	for id in scene.lines:
		var cue=""
		for row in scene.lines[id]:
			if row is String and not row.begins_with("!"):cue=row
			if not row is Array or row.size()!=4:continue
			var k=row[0]+"|"+row[1]
			var at=[]
			for path in pairs.get(k,[]):
				if path.get_slice(":",0) in [scene.origins[id],scene.extensions.get(id,"")]:at.append(path)
			# Long options may be broken across two lines of the same scene.
			if at.is_empty():
				for path in by_text.get(row[0],[]):
					var dest=path.get_slice(":",0)
					if not dest in [scene.origins[id],scene.extensions.get(id,"")]:continue
					for other in by_text.get(row[1],[]):
						if dest==other.get_slice(":",0) and absi(path.get_slice(":",1).to_int()-other.get_slice(":",1).to_int())<=2:
							at.append(path)
							if path!=other:at.append(other)
			var links=[]
			for target in row.slice(2):
				var start=""
				var commands=[]
				for line in scene.lines[target]:
					if not line is String:continue
					if line.begins_with("!"):commands.append(line)
					elif start=="":start=line
				links.append({"id":target,"file":scene.origins[target],"lead":start,"actions":commands})
			if not replies.has(k):replies[k]=[]
			replies[k].append({"from":id,"at":at,"to":links,"prompt":cue})
			if at.is_empty():invalid.append("Missing decision "+id)

func index(row):
	var who=row[2]
	var words=row[3]
	var key=who+"|"+words
	if row.size()==5:
		var from_choice=replies.get("|".join(row[4]),[])
		var links=[]
		for where in from_choice:
			for loc in where.at:
				if loc not in links:links.append(loc)
		pick(key+"|?"+"|".join(row[4]),{"decisions":from_choice},"choice",links)
	elif by_line.has(key):pick(key,{},"dialogue",by_line[key])
	elif catalog.has(key):
		var label=catalog[key]
		pick(key,{"pattern":label.format,"value":label.value,"field":label.field},"template",[label.location])
	elif pairs.has(key):pick(key,{},"pair",pairs[key])
	else:pick(key,{},"words",by_text.get(words,[]))
