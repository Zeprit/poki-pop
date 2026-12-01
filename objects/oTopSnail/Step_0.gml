
#region SLOW DOWN
if (slowTime > 0){ slowTime--; }
else{
	//uitglijden ipv hard stoppen
	cSpd *= 0.95;
	if (cSpd < 0.05){ cSpd = 0; }
}
#endregion

#region DRAG
if (mouse_check_button_pressed(mb_left)){
	mouseStartX = mouse_x;
	mouseStartY = mouse_y;
}

dragPower = 0;
if (mouse_check_button(mb_left)) && (mouseStartX != -1){
	var _dist = point_distance(mouse_x, mouse_y, mouseStartX, mouseStartY);
	dragPower = clamp((_dist - minDrag) / (maxDrag - minDrag), 0, 1);

	//al bijdraaien terwijl je richt
	if (_dist > minDrag){
		dir = point_direction(mouse_x, mouse_y, mouseStartX, mouseStartY);
	}

	//inkrimpen hoe verder je trekt
	var _yscaleTo = 1 - (dragPower * 0.35);
	image_yscale += ((_yscaleTo - image_yscale) * 0.2);
}else{
	image_yscale += ((1 - image_yscale) * 0.15);
}

if (mouse_check_button_released(mb_left)){
	if (mouseStartX != -1) && (point_distance(mouse_x, mouse_y, mouseStartX, mouseStartY) > minDrag){

		var _power = clamp((point_distance(mouse_x, mouse_y, mouseStartX, mouseStartY) - minDrag) / (maxDrag - minDrag), 0, 1);
		dir = point_direction(mouse_x, mouse_y, mouseStartX, mouseStartY);
		slowTime = 10;
		cSpd += lerp(minSpd, maxSpd, _power);

		//uitrekken bij de lancering
		image_yscale = 1.2 + (_power * 0.2);

		//huisje blijft even achter, hoofd schiet naar voren
		shellVX -= lengthdir_x(3 + (_power * 5), dir);
		shellVY -= lengthdir_y(3 + (_power * 5), dir);
		headStretchV += 0.15 + (_power * 0.2);

	}
	mouseStartX = -1;
	mouseStartY = -1;
}
#endregion

#region MOVEMENT
//smooth bijdraaien naar de nieuwe richting
moveDir += angle_difference(dir, moveDir) * turnSpd;

image_angle = moveDir-90;

x += lengthdir_x(cSpd, moveDir);
y += lengthdir_y(cSpd, moveDir);
#endregion

#region LAYERS
if (keyboard_check_pressed(ord("T"))){ showLayers = !showLayers; }

//hoofd draait sneller dan het lijf: eerst kijken, dan volgen
headDir += angle_difference(dir, headDir) * headTurnSpd;
var _headDiff = angle_difference(headDir, moveDir);
if (abs(_headDiff) > headMaxTurn){ headDir = moveDir + (sign(_headDiff) * headMaxTurn); }

//hoofd trekt in tijdens het richten, en wiebelt na bij lanceren (veer)
var _headTo = -dragPower * 0.35;
headStretchV += ((_headTo - headStretch) * 0.25);
headStretchV *= 0.75;
headStretch += headStretchV;

//huisje leunt naar achteren tijdens het richten, en veert na (veer)
var _shellToX = -lengthdir_x(dragPower * 5, dir);
var _shellToY = -lengthdir_y(dragPower * 5, dir);
shellVX += ((_shellToX - shellOffX) * 0.15);
shellVY += ((_shellToY - shellOffY) * 0.15);
shellVX *= 0.8;
shellVY *= 0.8;
shellOffX += shellVX;
shellOffY += shellVY;

//ademhalen
breath = sin(current_time / 400) * 0.03;
#endregion

if (keyboard_check_pressed(ord("1"))){ room = Room1; }
