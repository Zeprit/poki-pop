
if (cSpd > 0) && !((image_index >= 60) && (image_index < 87)){
	cSpd -= 0.05;
}

x += cSpd;

if (keyboard_check(vk_space)){
	if (image_index >= 59) && (image_index < 62){ image_index = 59; }
	else if (image_index >= 62){ image_index = 0; }
}else{
	if (image_index < 5){ image_index = 0; }
	else if (image_index <= 60){ image_index = 60; if (canBoost <= 0){ cSpd += 3; canBoost = 3; } }
	else if (image_index >= 120){ image_index = 0; }
}

if (canBoost > 0){ canBoost--; }

if (keyboard_check_pressed(ord("1"))){ room = Room1; }
if (keyboard_check_pressed(ord("3"))){ room = Room3; }