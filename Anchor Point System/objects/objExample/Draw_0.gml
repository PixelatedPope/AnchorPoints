/// @description 
anchor_alpha = approach(anchor_alpha, keyboard_check(vk_space) ? 1 : 0, .05);

var _bladeBack = anchors.getAnchor(id, "blade", false);
draw_sprite_ext(sprOrigin, 
	0, 
	_bladeBack.x, 
	_bladeBack.y, 
	_bladeBack.xscale, 
	_bladeBack.yscale, 
	_bladeBack.angle, 
	_bladeFront.color, 
	_bladeFront.alpha * anchor_alpha);

draw_self();

var _bladeFront = anchors.getAnchor(id, "blade", true);
draw_sprite_ext(sprOrigin, 
	0, 
	_bladeFront.x,
	_bladeFront.y,
	_bladeFront.xscale, 
	_bladeFront.yscale, 
	_bladeFront.angle, 
	_bladeFront.color, 
	_bladeFront.alpha * anchor_alpha);
	
var _eye = anchors.getAnchor(id, "eyes", true);
draw_sprite_ext(sprOrigin, 
	0, 
	_eye.x, 
	_eye.y, 
	_eye.xscale, 
	_eye.yscale, 
	_eye.angle, 
	_eye.color, 
	_eye.alpha * anchor_alpha);
