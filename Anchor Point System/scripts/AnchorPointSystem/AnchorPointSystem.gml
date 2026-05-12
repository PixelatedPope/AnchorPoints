/*

	Data Map
	__iLibrary{
		sprite_index: {
			sprite_index: <asset index>
			frames: [
				{
					front:
						{
							type: {x, y, angle, color, xscale, yscale, alpha}
						}
					,
					back:
						{
							type: {x, y, angle, color, xscale, yscale, alpha}
						}
					,
				}
			]
		}
	}

*/


function AnchorPointSystem(_tag) constructor {
  __iLibrary = {};
	
	static __iInvalidFrame = {
		x: -99999999, 
		y: -99999999,
		angle: 0,
		color: c_white,
		alpha: 1,
		xscale: 1,
		yscale: 1
	}
	
	static array_at = function(_arr, _index){
		if(_index < 0 || _index >= array_length(_arr)) return undefined;
		
		return _arr[_index];
	}
	
	static getAnchor = function(_options, _type, _front = true){
		var _sprite = _options.sprite_index;
		var _image = _options[$ "image_index"] ?? 0;
		var _x = _options.x;
		var _y = _options.y;
		var _xscale = _options[$ "image_xscale"] ?? 1;
		var _yscale = _options[$ "image_yscale"] ?? 1;
		var _angle = _options[$ "image_angle"] ?? 0;
		
		
    var _spr = __iLibrary[$ _sprite];
    if(_spr == undefined || floor(_image) >= array_length(_spr.frames)) return __iInvalidFrame;
		
    var _frame = _spr.frames[floor(_image)];
    if(_frame == undefined) return __iInvalidFrame;
    
    var _anchors = _front ? _frame.front : _frame.back;
		
		var _anchor = variable_clone(_anchors[$ _type]);
		
		if(_anchor == undefined) return __iInvalidFrame;
		
		_anchor.xscale *= _xscale;	
		_anchor.yscale *= _yscale;
		
		if(_angle != 0) {
			var _offx = _anchor.x;
			var _offy = _anchor.y;
			_anchor.x = _x + lengthdir_x(_offx * _xscale, _angle) + lengthdir_x(_offy * _yscale, _angle - 90);
			_anchor.y = _y + lengthdir_y(_offx * _xscale, _angle) + lengthdir_y(_offy * _yscale, _angle - 90);
			
			_anchor.angle += _angle;
		} else {
			_anchor.x = _x + _anchor.x* _xscale;
			_anchor.y = _y + _anchor.y* _yscale;
		}
		
		return _anchor;
  }
	
	static __iParseAnchors = function(_seq) {
	  var _back = true;
	  var _anchorEntry = { 
	    sprite_index: undefined, 
	    frames: array_create_ext(_seq.length, function(){ return {front: {}, back: {}}})
	  };
  
		
	  for(var _i = 0; _i < array_length(_seq.tracks); _i++) {
	    var _track = _seq.tracks[_i];
	    var _name = _track.name;
    
	    var _sprite = asset_get_index(_name);
	    if(sprite_exists(_sprite)) {
	      //Skip the sprite track and switch to back layer
	      _anchorEntry.sprite_index = _sprite;
	      _back = false;
	      continue;
	    }
    
	    __iGetData(_track, _seq.length, _name, _anchorEntry, _back);
	  }
  
	  return _anchorEntry;
	}

	static __iGetData = function(_track, _length, _type, _anchorEntry, _back) {
		
		var _scales =	_track.tracks[0].keyframes;
		var _rotations =	_track.tracks[1].keyframes;
	  var _positions = _track.tracks[2].keyframes;
		//3 = origin - not supported
		var _blends = _track.tracks[4].keyframes; //TODO: Sometimes blend is undefined
		 
		var _prev_pos, _prev_scale, _prev_rot, _prev_blend = undefined;
	  for(var _frame = 0; _frame < _length; _frame++) {
			var _anchor = variable_clone(__iInvalidFrame);
			
	    var _pos = array_at(_positions, _frame);
			var _scale = array_at(_scales, _frame);
			var _rot = array_at(_rotations, _frame);
			var _blend = array_at(_blends, _frame);
			
			if(_pos != undefined) {
				_prev_pos = _pos;
				_anchor.x = _pos.channels[0].value
				_anchor.y = _pos.channels[1].value;
			} else {
				_anchor.x = _prev_pos.channels[0].value
				_anchor.y = _prev_pos.channels[1].value;
			}
			
			if(_scale != undefined) {
				_prev_scale = _scale;
				_anchor.xscale = _scale.channels[0].value
				_anchor.yscale = _scale.channels[1].value	
			} else {
				_anchor.xscale = _prev_scale.channels[0].value
				_anchor.yscale = _prev_scale.channels[1].value	
			}
			
			if(_rot != undefined) {
				_prev_rot = _rot;
				_anchor.angle = _rot.channels[0].value
			} else {
				_anchor.angle = _prev_rot.channels[0].value
			}
			
			
			if(_blend != undefined) {
				_prev_blend = _blend;
				_anchor.color = make_color_rgb(_blend.channels[0].color[1] *255, _blend.channels[0].color[2] *255, _blend.channels[0].color[3] *255)
				_anchor.alpha = _blend.channels[0].color[0];
				
			} else if(_prev_blend != undefined){
				_anchor.color = make_color_rgb(_prev_blend.channels[0].color[1] *255, _prev_blend.channels[0].color[2] *255, _prev_blend.channels[0].color[3] *255)
				_anchor.alpha = _prev_blend.channels[0].color[0];
			}
    
	    _anchorEntry.frames[_frame][$ _back ? "back" : "front"][$ _type] = _anchor;
	  }  
	}
	
	
	//Compile all of the anchor data and cache it.
  var _sequences = tag_get_asset_ids(_tag, asset_sequence);
  for(var _i = 0; _i < array_length(_sequences) ; _i++) {
    var _anchors = __iParseAnchors(sequence_get(_sequences[_i]));
    __iLibrary[$ _anchors.sprite_index] = _anchors;
  }
}








