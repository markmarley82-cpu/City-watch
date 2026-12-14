extends SceneTree
# The Dock Warehouse crates were redrawn clear of the keeper (#492), so there is no overlap left to test there.
const FOCUS := {
 "lm-curry-gardens-1": Vector2(580,510),
 "lm-coffee-house-1": Vector2(950,380),
 "lm-shop-smithy-3": Vector2(1525,748),
}
var failures := 0
var checks := 0
var chunks := 0
var seen := {}
func ok(b: bool, why: String):
 checks += 1
 if not b:
  failures += 1
  print("FAIL|",why)
func read(p: String):
 return JSON.parse_string(FileAccess.get_file_as_string(p))
func _initialize():
 await process_frame
 var cli := OS.get_cmdline_user_args()
 var baseline := "--baseline" in cli
 var full := "--all" in cli
 var room_path := "res://scripts/room.gd"
 for v in cli:
  if v.ends_with(".gd"): room_path = v
 var room_type = load(room_path)
 var game = root.get_node("Game")
 game.save_path = "user://keeper-hover-qa.json"
 game.reset()
 game.state["recruit"] = {"name":"QA","look":"human"}
 var shapes = read("res://data/hover-shapes.json")
 var rooms = read("res://data/rooms.json").rooms
 var variant_n := 0
 for d in rooms:
  var targets := []
  for s in d.hotspots:
   if s.kind != "examine": continue
   var k := str(d.id)+"--"+str(s.id)
   if not shapes.has(k): k = str(s.id)
   if shapes.has(k) and (full or FOCUS.has(k)): targets.append(s)
  if targets.is_empty(): continue
  for clock in [720.0,1380.0]:
   variant_n += 1
   game.state["clock"] = clock
   var r = room_type.new()
   root.add_child(r)
   r.set_process(false)
   r.build(d)
   if r.player == null:
    ok(false,str(d.id)+" room did not load")
    r.free()
    continue
   for s in targets:
    var k: String = r._hover_key(s.id)
    seen[k] = true
    var parts: Array = r._hover_polygons(s.id)
    var armed := 0
    var fixed_part := false
    for part in parts:
     var box := Rect2(part[0],Vector2.ZERO)
     for point in part: box = box.expand(point)
     var focus_hit := FOCUS.has(k) and box.has_point(FOCUS[k])
     var points: Array[Vector2] = []
     if focus_hit:
      for y in range(floori(box.position.y),ceili(box.end.y)+1,2):
       for x in range(floori(box.position.x),ceili(box.end.x)+1,2):
        points.append(Vector2(x,y))
     else:
      for y in range(1,12):
       for x in range(1,12):
        points.append(box.position+Vector2(x*box.size.x/12.0,y*box.size.y/12.0))
     var fired := false
     var clear_hit = null
     for at in points:
      if not Geometry2D.is_point_in_polygon(at,part): continue
      if focus_hit and not r._on_keeper(at): continue
      r._tick_hover(0,at,Vector2(240,240))
      if r._lit_outline != null and r._outlines.get(k)==r._lit_outline:
       fired = true
       clear_hit = at
       break
     if fired: armed += 1
     if focus_hit:
      fixed_part = fired
      print("PART|",d.id,"|",k,"|",clock,"|",clear_hit)
      ok(fired,k+" originally blocked polygon lights on the transparent part of the keeper box")
      if fired:
       r._tick_hover(0,clear_hit,Vector2(240,240))
       r._tick_hover(1.05,clear_hit,Vector2(240,240))
       ok(r._hover_tip.visible and r._hover_title.text==s.title,k+" correct text tip")
       r.case_spots[s.id] = {"test":true}
       r._tick_hover(0,clear_hit,Vector2(240,240))
       ok(r._lit_outline == null,k+" actual case leads outrank flavour")
       r.case_spots.erase(s.id)
       r._tick_hover(0,clear_hit,Vector2(240,240))
       r._tick_hover(0,Vector2(-900,-900),Vector2.ZERO)
       ok(r._lit_outline == null and not r._hover_tip.visible,k+" moving the pointer away clears the outline and tip")
    ok(armed>0,k+" at least one part lights")
    if FOCUS.has(k):
     ok(fixed_part,k+" all intended recovery checks applicable and passed")
   if d.get("npc")!=null and d.hotspots.any(func(s): return s.kind=="talk"):
    var feet: Vector2 = r._px(d.npc.position)
    var inside = null
    for dy in range(-roundi(r.human_height),-10,5):
     for dx in range(-roundi(r.human_height*.25),roundi(r.human_height*.25),5):
      var p: Vector2 = feet+Vector2(dx,dy)
      if r._on_keeper(p) and (baseline or r._hover_on_keeper(p)):
       inside = p
       break
     if inside != null: break
    if inside != null:
     r._tick_hover(0,inside,Vector2(240,240))
     ok(r._lit_outline==null,str(d.id)+" visible keeper does not show prop highlight")
     var picked = r._click_spot(inside)
     ok(picked!=null and picked.kind=="talk",str(d.id)+" keeper click still talks")
   r.free()
   if variant_n%8==0: await process_frame
 if full:
  for k in shapes: ok(seen.has(k),k+" visited")
 print("RESULT|",seen.size()," outlines|",variant_n," room/light runs|",checks," checks|",failures," failed")
 quit(0 if failures==0 else 1)
