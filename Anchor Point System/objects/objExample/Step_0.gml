/// @description 
x+= .1;
image_angle += 1;

var _dust = {
	image_xscale: 3,
	image_yscale: 3,
	hspeed: -1.05,
	vspeed: -random(.5),
	maxLife: 60,
	image_angle: random(360)
}

if(sprite_is_on_frame(3)){
	var _anchor = anchors.getAnchor(id, "dust", true);	
	instance_create_depth(_anchor.x, _anchor.y, depth+1, objPixelParticle, _dust);
}

if(sprite_is_on_frame(7)){
	var _anchor = anchors.getAnchor(id, "dust", false);	
	instance_create_depth(_anchor.x,_anchor.y, depth-1, objPixelParticle, _dust);
}
