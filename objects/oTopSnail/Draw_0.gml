
#region AIM
if (mouse_check_button(mb_left)) && (mouseStartX != -1){
	var _dist = point_distance(mouse_x, mouse_y, mouseStartX, mouseStartY);

	//touwtje van waar je klikte naar de muis
	draw_set_alpha(0.3);
	draw_line_width(mouseStartX, mouseStartY, mouse_x, mouse_y, 2);
	draw_circle(mouseStartX, mouseStartY, 6, false);
	draw_set_alpha(1);

	if (_dist > minDrag){
		//puntjes in de lanceerrichting, meer en roder bij meer kracht
		var _col = merge_color(c_white, c_red, dragPower);
		var _dots = 3 + round(dragPower * 7);
		for (var i = 1; i <= _dots; i++){
			var _len = 30 + (i * 18);
			var _size = 5 - (i / _dots) * 3;
			draw_set_alpha(1 - (i / (_dots + 1)));
			//draw_circle_color(x + lengthdir_x(_len, dir), y + lengthdir_y(_len, dir), _size, _col, _col, false);
		}
		draw_set_alpha(1);
	}else{
		//nog niet ver genoeg getrokken
		draw_set_alpha(0.4);
		draw_circle(mouseStartX, mouseStartY, minDrag, true);
		draw_set_alpha(1);
	}
}
#endregion

#region SNAIL
if !(showLayers){
	draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha);
}else{

	var _ys = image_yscale;
	var _xs = 1 + ((1 - image_yscale) * 0.5);	//breder als hij inkrimpt, smaller als hij uitrekt
	var _breath = 1 + breath;
	var _headYs = (1 + headStretch) * _breath;

	//posities
	var _shellF = (sprShell == -1) ? -10 : 0;	//tijdelijk huisje iets naar achteren, eigen sprite op het midden
	var _shellX = x + lengthdir_x(_shellF * _ys, moveDir) + shellOffX;
	var _shellY = y + lengthdir_y(_shellF * _ys, moveDir) + shellOffY - shellZ;
	var _neckX = x + lengthdir_x(neckDist * _ys, moveDir);
	var _neckY = y + lengthdir_y(neckDist * _ys, moveDir) - headZ;

	#region shadow
	if (sprBody != -1){ draw_sprite_ext(sprBody, 0, x + shadowX, y + shadowY, _xs, _ys, moveDir-90, c_black, 0.2); }
	else{ drawOval(x + shadowX, y + shadowY, 18 * _xs, 46 * _ys, moveDir, c_black, 0.05); }

	if (sprShell != -1){ draw_sprite_ext(sprShell, 0, _shellX + shadowX, _shellY + shellZ + shadowY, _breath, _breath, moveDir-90, c_black, 0.2); }
	//else{ drawOval(_shellX + shadowX, _shellY + shellZ + shadowY, 30 * _breath, 30 * _breath, moveDir, c_black, 0.05); }
	#endregion

	#region body
	if (sprBody != -1){ draw_sprite_ext(sprBody, 0, x, y, _xs, _ys, moveDir-90, c_white, 1); }
	else{ drawOval(x, y, 18 * _xs, 46 * _ys, moveDir, colBody, 1); }
	#endregion

	#region head
	if (sprHead != -1){
		draw_sprite_ext(sprHead, 0, _neckX, _neckY, _breath, _headYs, headDir-90, c_white, 1);
	}else{
		var _headX = _neckX + lengthdir_x(12 * _headYs, headDir);
		var _headY = _neckY + lengthdir_y(12 * _headYs, headDir);

		//voelsprieten: hangen iets achter bij het draaien
		var _lag = angle_difference(dir, headDir) * -0.6;
		draw_set_color(colHead);
		for (var i = -1; i <= 1; i += 2){
			var _aDir = headDir + (i * 22) + _lag;
			var _tipX = _headX + lengthdir_x(26 * _headYs, _aDir);
			var _tipY = _headY + lengthdir_y(26 * _headYs, _aDir) - 3;
			draw_line_width(_headX, _headY, _tipX, _tipY, 4);
			draw_circle_color(_tipX, _tipY, 4, c_black, c_black, false);
		}
		draw_set_color(c_white);

		drawOval(_headX, _headY, 13, 14 * _headYs, headDir, colHead, 1);
	}
	#endregion

	#region shell
	if (sprShell != -1){
		draw_sprite_ext(sprShell, 0, _shellX, _shellY, _breath, _breath, moveDir-90, c_white, 1);
	}else{
		drawOval(_shellX, _shellY, 30, 30, moveDir, colShell, 1);
		//spiraal-achtige ringen
		//drawOval(_shellX + lengthdir_x(4, moveDir+90), _shellY + lengthdir_y(4, moveDir+90), 20, 20, moveDir, colShellDark, 1);
		//drawOval(_shellX + lengthdir_x(7, moveDir+90), _shellY + lengthdir_y(7, moveDir+90), 13, 13, moveDir, colShell, 1);
		//drawOval(_shellX + lengthdir_x(9, moveDir+90), _shellY + lengthdir_y(9, moveDir+90), 6, 6, moveDir, colShellDark, 1);
		//glans: draait niet mee, licht komt altijd van linksboven
		//drawOval(_shellX - 12, _shellY - 12, 6, 6, 0, c_white, 0.35);
	}
	#endregion
}
#endregion
