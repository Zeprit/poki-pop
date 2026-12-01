image_blend = merge_color(c_white, c_dkgray, 0.8*dark);

if (keyboard_check(vk_space)){
	if (sprite_index == sPlayerWalk){
		sprite_index = sPlayerHide;
		image_index = 0;
	}else{
		if (dark < 1){ dark += 0.05; }
		if (image_index >= 26){
			image_index = 26;
		}
	}
}else{
	if (sprite_index == sPlayerHide){
		if (image_index >= 4) && (image_index < 27){ image_index = 27; }
		else if (image_index < 4){ sprite_index = sPlayerWalk; image_index = 0; }
		else if (image_index >= 34){ sprite_index = sPlayerWalk; image_index = 0; }
	}
	if (dark > 0){ dark -= 0.05; }
}

if (keyboard_check_pressed(ord("2"))){ room = Room2; }