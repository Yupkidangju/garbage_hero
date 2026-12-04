extends Control

const S = preload("res://scripts/hud_style.gd")
var text_scale := 1.0
var header_node: Control
var footer_node: Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func header_extent() -> float:
	if is_instance_valid(header_node) and header_node.size.y > 0.0:
		return clampf((header_node.get_global_rect().end.y - get_global_rect().position.y) + 6.0, 48.0, maxf(48.0, size.y * 0.45))
	return roundf(62.0 + 26.0 * (text_scale - 1.0))

func footer_extent() -> float:
	if is_instance_valid(footer_node) and footer_node.size.y > 0.0:
		return clampf((get_global_rect().end.y - footer_node.get_global_rect().position.y) + 4.0, 32.0, maxf(32.0, size.y * 0.45))
	return roundf(45.0 + 18.0 * (text_scale - 1.0))

func _draw() -> void:
	var header_h := header_extent()
	var footer_h := footer_extent()
	draw_rect(Rect2(2,2,size.x-4,header_h),Color("#233c3e"))
	draw_rect(Rect2(2,header_h+2,size.x-4,1),S.BRASS.darkened(0.3))
	if get_viewport_rect().size.x>=1050 and get_viewport_rect().size.y>=620:
		var rail_top := header_h + 10.0
		var rail_h := maxf(0.0, size.y - rail_top - footer_h)
		draw_rect(Rect2(4,rail_top,82,rail_h),Color("#101f28"))
		draw_line(Vector2(91,rail_top+6.0),Vector2(91,maxf(rail_top+6.0, size.y-footer_h-4.0)),S.BRASS.darkened(0.48),1,true)
	var panel := S.texture("res://assets/ui/workshop_panel.png")
	if panel:
		draw_texture_rect(panel,Rect2(Vector2.ZERO,size),false,Color(1,1,1,0.24))
	var frame := S.texture("res://assets/ui/workshop_frame.png")
	if frame:
		# 그림은 가장자리 재료감에만 사용하고 본문 대비를 보존한다.
		draw_texture_rect_region(frame,Rect2(0,0,size.x,7),Rect2(0,0,frame.get_width(),32),Color(1,1,1,0.65))
	for at in [Vector2(7,7),Vector2(size.x-7,7),Vector2(7,size.y-7),size-Vector2(7,7)]:
		draw_circle(at,2.1,S.BRASS,true,-1,true)
		draw_line(at-Vector2(1,0),at+Vector2(1,0),S.DEEP,0.8,true)
	for corner in [Vector2(16,16),Vector2(size.x-16,size.y-16)]:
		draw_arc(corner,13,0,TAU,24,Color(S.BRASS,0.35),1,true)
		draw_arc(corner,21,0,TAU,32,Color(S.BRASS,0.13),1,true)
	draw_line(Vector2(19,2),Vector2(size.x*0.31,2),S.GOLD,1.5,true)
	draw_line(Vector2(size.x*0.69,size.y-2),size-Vector2(19,2),S.BRASS,1.2,true)
