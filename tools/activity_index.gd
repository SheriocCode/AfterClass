extends RefCounted
# Source only. The guide, prompts and traceability matrix use the same text.
const Trail=preload("res://scripts/chapters/paper_trail.gd")
const Pack=preload("res://tools/manifest.gd")
const Book=preload("res://scripts/chapters/timetable.gd")
const SOURCE="res://docs/编写/试玩说明底稿.txt"
const GUIDE="res://docs/试玩说明.txt"
const OUTPUT="res://docs/玩法与回响.md"
const FIELDS=["id","entry","spot","where","by","title","voice","find","hands","when","echo","script","qa","later"]
var failures=[]
var by_entry={}
var total=0
var pointed=0
var index=PackedStringArray()
var guide=""
var code={}
var direct={}

func require(ok,what):
	if not ok:failures.append(what)
	return ok

func file_text(path):
	if not code.has(path):
		code[path]=FileAccess.get_file_as_string("res://"+path).replace("\r","")
	return code[path]

func chapter(p):
	for j in Book.CHAPTERS.size():
		if p.entry in Book.CHAPTERS[j].split(" "):return Book.CONTENTS[j][1]+" · "+Book.CONTENTS[j][2]
	return ""

func title(p):
	var here=Trail.position(p)
	var tag="回家路上" if Trail.family(p) else "课间纸条"
	if here>=Trail.PER_PAGE:tag+="　第%d页"%(floori(here/float(Trail.PER_PAGE))+1)
	return "%s　%d　%s"%[tag,(here+1)%Trail.PER_PAGE,Trail.PILES[p].name]

func scan(s,phases):
	var seen={}
	var labels={}
	var keys={}
	var checks=[]
	var sources=[]
	Pack.scan("scripts","gd",sources)
	for file in sources:
		if file!="scripts/chapters/paper_trail.gd":checks.append(file_text(file))
	var corpus="\n".join(checks)
	var figures=file_text("scripts/ui/paper_figures.gd").split("func sheet(id):")[-1]
	for bundle in [Trail.SCHOOL,Trail.FAMILY]:
		require(not bundle.is_empty(),"Empty map packet")
		for i in range(0,bundle.size(),Trail.PER_PAGE):
			require(bundle.slice(i,i+Trail.PER_PAGE).size() in range(1,11),"Number shortcuts missing from map sheet")
	for i in Trail.PILES.size():
		var pile=Trail.PILES[i]
		require(pile.notes.size() in range(1,7),"No room on the paper for "+pile.name)
		for p in pile.notes:
			total+=1
			if not require(p.has_all(FIELDS) and p.size()==FIELDS.size()+int(p.has("via")),pile.name+" / changes to paper fields"):continue
			var tag=pile.name+" / "+str(p.id)+" "
			require(p.id.is_valid_identifier() and not seen.has(p.id) and not labels.has(p.title),tag+"repeated slip")
			seen[p.id]=true
			labels[p.title]=true
			require(phases.has(p.entry) and (p.entry=="stop" or Book.PAGES.has(p.entry)),tag+"not a save or guest entrance")
			require(p.spot=="" or s.points.has(p.spot),tag+"unknown spot "+p.spot)
			if p.has("via"):require(s.points.has(p.via) and p.via!=p.spot and p.spot!="",tag+"invalid intermediate stop")
			if p.spot!="":pointed+=1
			require(not keys.has([p.entry,p.spot]),tag+"same entry and gesture twice")
			keys[[p.entry,p.spot]]=true
			require(p.hands.size()==2 and p.voice.size()==2,tag+"expected two lines")
			for key in FIELDS:
				if key=="spot":continue
				var values=p[key] if key in ["hands","voice"] else [p[key]]
				for txt in values:
					require(txt is String and txt!="" and not txt.contains("|") and not txt.contains("\n"),tag+"bad text in "+key)
			require(p.when.is_valid_identifier() and (s.lines.has(p.when) or corpus.contains('"'+p.when+'"') or corpus.contains("."+p.when)),tag+"unknown record "+p.when)
			require(figures.contains('"'+p.id+'"'),tag+"missing diagram")
			var path="scripts/"+p.script+".gd"
			require(not p.script.contains("..") and FileAccess.file_exists("res://"+path),tag+"check script "+path)
			require(p.qa.is_valid_identifier() and FileAccess.file_exists("res://tests/"+p.qa+".gd"),tag+"check tests/"+p.qa+".gd")
			if not by_entry.has(p.entry):by_entry[p.entry]=[]
			by_entry[p.entry].append(p)
	var raw=file_text(SOURCE.trim_prefix("res://"))
	var inserts={"version":Pack.VERSION,"notes":playbook() if failures.is_empty() else "",
		"school_keys":pile_keys(Trail.SCHOOL),"family_keys":pile_keys(Trail.FAMILY)}
	for field in inserts:
		var placeholder="{{"+field+"}}"
		require(raw.count(placeholder)==1,"Bad guide placeholder "+placeholder)
		raw=raw.replace(placeholder,inserts[field])
	require(not "{{" in raw,"Unsubstituted guide placeholder")
	if failures.is_empty():
		guide=raw.strip_edges()+"\n"
		write_index(s)

func pile_keys(bundle):
	if bundle.size()>Trail.PER_PAGE:return "PgUp / PgDn 翻页，每页按 1 至 9 或 0"
	match bundle.size():
		1:return "按 1"
		10:return "按 1 至 9 或 0"
		_:return "按 1 至 "+str(bundle.size())

func playbook():
	var rows=PackedStringArray()
	for i in Trail.PILES.size():
		if i:rows.append("")
		rows.append(title(i))
		var j=0
		for p in Trail.PILES[i].notes:
			j+=1
			rows.append("  %d　%s　·　%s　 /　%s"%[j,p.title,p.where,chapter(p)])
			rows.append("     "+p.find)
			rows.append("     "+" ".join(p.hands))
	return "\n".join(rows)

func label(path,words=""):
	return "["+(words if words!="" else path.get_file().get_basename())+"](../"+path+")"

func str_for(id):
	var items=[]
	for p in by_entry.get(id,[]):items.append(p.title)
	return "、".join(items)

func collect(site,s,bundle):
	for owner in [s.origins,s.landmarks,s.extensions]:
		if owner.has(site):bundle[owner[site]]=true

func chapter_files(ids,s):
	# Scene owners are authoritative. Include files directly loaded by each
	# owner's script, but don't expand shared utility layers recursively.
	var bundle={}
	for id in ids:
		collect(id,s,bundle)
		for p in by_entry.get(id,[]):
			bundle["scripts/"+p.script+".gd"]=true
			if p.has("via"):collect(p.via,s,bundle)
			collect(p.spot,s,bundle)
	var path=RegEx.new()
	path.compile('preload\\("res://(scripts/[A-Za-z_0-9/]+\\.gd)"\\)')
	for item in bundle.keys():
		if not direct.has(item):
			direct[item]=[]
			for hit in path.search_all(file_text(item)):
				var next=hit.get_string(1)
				if next.get_file() not in ["timetable.gd","atlas_data.gd","things.gd","memory.gd","scenario.gd","paper_ink.gd","doodles.gd"]:
					direct[item].append(next)
		for related in direct[item]:bundle[related]=true
	var paths=bundle.keys()
	paths.sort()
	var list=[]
	for item in paths:list.append(label(item))
	return " · ".join(list)

func write_index(s):
	index.append("# 放学以后 · 玩法与回响")
	index.append("")
	index.append("含剧透。共 %d 张纸条，%d 处可指方向。同一场戏可以有几张纸条。数量包括短动作和长玩法，不能当作通关任务数。"%[total,pointed])
	index.append("")
	index.append("按 M、V，Tab 换册，PgUp / PgDn 翻页。数字选本页的一摞，上下选一张。E 从场景入口读，R 带着当时的书签读。两种都不改正式进度。人在现场时按 H 留在本段，照提示自己找。书签保存到达时的状态，未必保留这一刻正在做的动作。")
	index.append("")
	index.append("登记和文案在[纸条原稿](../scripts/chapters/paper_trail.gd)。[地图](../scripts/ui/invitations.gd)和[图案](../scripts/ui/paper_figures.gd)在游戏里使用同一编号。操作说明见[随包说明](试玩说明.txt)。[入口回归](../tests/invitations.gd)逐张检查到场、方向、回读和存档隔离。")
	index.append("")
	index.append("“留字”是决定纸上有没有后来一句话的字段。一个手势可能有多个结果，这一列只给出查找的起点。每个分支的台词和转场见[场次与分歧](场次与分歧.md)，口袋动作见[章节索引](章节索引.md)。")
	for i in Trail.PILES.size():
		index.append("")
		index.append("## "+title(i))
		index.append("")
		index.append("| 纸条 | 谁写的 | 进场与方向 | 如何找到 | 留字 | 实现 | 复查 |")
		index.append("| --- | --- | --- | --- | --- | --- | --- |")
		var j=0
		for p in Trail.PILES[i].notes:
			j+=1
			var start=label(s.landmarks[p.entry],p.entry)
			if p.has("via"):start+=" → "+label(s.landmarks[p.via],p.via)
			if p.spot=="":start+=" / 自己找"
			elif p.spot!=p.entry:start+=" → "+label(s.landmarks[p.spot],p.spot)
			index.append("| %d · %s | %s | %s | %s | `%s` | %s | %s |"%[j,p.title,p.by,start,p.find,p.when,label("scripts/"+p.script+".gd"),label("tests/"+p.qa+".gd")])
		index.append("")
		index.append("| 互动 | 手上的动作 | 会留下什么 |")
		index.append("| --- | --- | --- |")
		for p in Trail.PILES[i].notes:
			index.append("| %s · %s | %s | %s |"%[p.title,p.where,"".join(p.hands),p.later])
	index.append("")
	index.append("## 维护")
	index.append("")
	index.append("先改原稿，再用[发布工具](../tools/release.ps1)的 `-UpdateDocs` 重建。提交前用 `-CheckDocs` 校对。若新增的是分路，还需把进出路口、状态变化、跳过后的反应和恢复方法写进[流程检查](../tools/plot_index.gd)和相应测试。细节见[开发与发布](开发与发布.md)。")
