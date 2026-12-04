
var _t = current_time / 1000;

cReset();
if (shake > 0.3){ cTranslate(random_range(-shake, shake), random_range(-shake, shake)); }

#region BACKGROUND
draw_set_alpha(1);
draw_rectangle_color(-30, -30, W + 30, H + 30, cBgTop, cBgTop, cBgBot, cBgBot, false);
for (var _x = 0; _x < W; _x += 36){ fillRect(_x, 0, 14, H, make_color_rgb(255, 220, 190), 0.035); }
var _dotCol = make_color_rgb(255, 210, 170);
for (var _y = 40; _y < 760; _y += 72){
	for (var _x = ((_y / 72) mod 2) * 18; _x < W; _x += 36){ fillCircle(_x + 7, _y, 2.2, _dotCol, 0.05); }
}
#endregion

#region WINDOWS
for (var i = 0; i < array_length(lv.beams); i++){
	var _bm = lv.beams[i];
	var _l = beamLeft(_bm, _bm.t), _w = _bm.w + 24, _wx = clamp(_l - 12, 8, W - 8 - _w), _wy = _bm.t - 78, _wh = 78;
	var _one = hasDir(_bm);

	fillRR(_wx - 4, _wy - 4, _w + 8, _wh + 12, 8, make_color_rgb(33, 22, 43), 1);
	fillRR(_wx - 2.5, _wy - 2.5, _w + 5, _wh + 5, 7, cWood, 1);
	var _gT = _one ? make_color_rgb(255, 154, 122) : make_color_rgb(143, 210, 255);
	var _gB = _one ? make_color_rgb(255, 211, 138) : make_color_rgb(255, 240, 176);
	draw_set_alpha(1);
	draw_rectangle_color(_wx + 2.5, _wy + 2.5, _wx + _w - 2.5, _wy + _wh - 2.5, _gT, _gT, _gB, _gB, false);

	if (_one){
		//pijl
		cSave(); cTranslate(_wx + _w / 2, _wy + _wh / 2);
		if (_bm.dir == 0){ cRotate(-pi / 2); }else if (_bm.dir < 0){ cScale(-1, 1); }
		setCol(make_color_rgb(255, 246, 224), 1);
		draw_triangle(22, 0, 2, -20, 2, 20, false);
		draw_rectangle(-22, -9, 2, 9, false);
		var _pts = [[22, 0], [2, -20], [2, -9], [-22, -9], [-22, 9], [2, 9], [2, 20]];
		setCol(cWood, 1);
		for (var j = 0; j < 7; j++){
			var _a = _pts[j], _b = _pts[(j + 1) mod 7];
			lineRound(_a[0], _a[1], _b[0], _b[1], 3);
		}
		cRestore();
	}else{
		//zonnetje en raamkozijn
		fillCircle(_wx + ((_bm.a >= 0) ? 16 : _w - 16), _wy + 18, 10, make_color_rgb(255, 255, 230), 0.9);
		fillRect(_wx + _w / 2 - 2.5, _wy, 5, _wh, cWood, 1);
		fillRect(_wx, _wy + _wh / 2 - 2.5, _w, 5, cWood, 1);
	}
	fillRR(_wx - 8, _wy + _wh - 1, _w + 16, 9, 3, make_color_rgb(168, 110, 78), 1);
}
#endregion

//schaduw bij de vloer
fillRect(0, FLOOR - 14, W, 14, c_black, 0.25);

#region BEAMS
gpu_set_blendmode(bm_add);
for (var i = 0; i < array_length(lv.beams); i++){
	var _bm = lv.beams[i];
	var _y0 = _bm.t, _y1 = min(_bm.b, H + 40), _l0 = beamLeft(_bm, _y0), _l1 = beamLeft(_bm, _y1);
	var _pulse = 0.9 + 0.1 * sin(_t * 2 + i);
	var _one = hasDir(_bm);

	var _cT = _one ? make_color_rgb(255, 150, 100) : make_color_rgb(255, 214, 120);
	var _cB = _one ? make_color_rgb(255, 140, 90) : make_color_rgb(255, 190, 90);
	quad(_l0, _y0, _l0 + _bm.w, _y0, _l1 + _bm.w, _y1, _l1, _y1, _cT, (_one ? 0.45 : 0.42) * _pulse, _cB, (_one ? 0.17 : 0.16) * _pulse);
	var _cS = make_color_rgb(255, 240, 190);
	quad(_l0 + _bm.w * 0.15, _y0, _l0 + _bm.w * 0.45, _y0, _l1 + _bm.w * 0.45, _y1, _l1 + _bm.w * 0.15, _y1, _cS, 0.2 * _pulse, _cS, 0.2 * _pulse);

	//lichtplas op de grond
	if (_bm.b < H){ glow(_l1 + _bm.w / 2, _y1, _bm.w, 16, make_color_rgb(255, 220, 140), 0.45); }

	//bewegende pijltjes in eenrichtings-licht
	if (_one){
		var _n = max(2, floor((_y1 - _y0) / 90));
		for (var j = 0; j < _n; j++){
			var _u = (j + frac(_t * 0.25)) / _n;
			var _yy = _y0 + (_y1 - _y0) * _u;
			var _xc = beamLeft(_bm, _yy) + _bm.w / 2;
			var _off = ((_t * 40) mod 24) - 12;
			cSave();
			cTranslate(_xc + ((_bm.dir != 0) ? _off * _bm.dir : 0), _yy + ((_bm.dir == 0) ? -_off : 0));
			if (_bm.dir == 0){ cRotate(-pi / 2); }else if (_bm.dir < 0){ cScale(-1, 1); }
			setCol(make_color_rgb(255, 235, 210), 0.35 * sin(_u * pi));
			draw_line_width(-6, -10, 4, 0, 4);
			draw_line_width(4, 0, -6, 10, 4);
			cRestore();
		}
	}

	//stofjes
	var _mc = make_color_rgb(255, 250, 220);
	var _arr = motes[i];
	for (var j = 0; j < array_length(_arr); j++){
		var _m = _arr[j];
		_m.u = frac(_m.u + _m.s / 60);
		var _my = _y0 + (_y1 - _y0) * _m.u;
		var _mx = beamLeft(_bm, _my) + _bm.w * (0.1 + 0.8 * _m.v) + sin(_t + _m.p) * 3;
		fillCircle(_mx, _my, 1.6, _mc, 0.5 * sin(_m.u * pi) * (0.6 + 0.4 * sin(_t * 3 + _m.p)));
	}
}
gpu_set_blendmode(bm_normal);
#endregion

#region SOLIDS
for (var i = 0; i < array_length(lv.solids); i++){
	var _s = lv.solids[i];
	var _x = _s[0], _y = _s[1], _w = _s[2], _h = _s[3];
	if (_x < -10) || (_x >= W){ continue; }
	if (_x <= 0){ _w += _x + 24; _x = -24; }
	if (_x + _w >= W){ _w = W + 24 - _x; }
	var _hh = min(_h, H - _y + 10);
	fillRR(_x, _y, _w, _hh, 6, cSolid, 1);
	for (var _yy = _y + 26; _yy < _y + _hh - 6; _yy += 22){ fillRect(_x + 6, _yy, _w - 12, 2, c_black, 0.18); }
	fillRR(_x - 2, _y, _w + 4, 9, 4, cSolidTop, 1);
	fillRect(_x + 4, _y + 1.5, _w - 8, 2, c_white, 0.35);
}
#endregion

#region BUCKET
var _b = lv.bucket;
var _sq = won ? 1 + sin(min(winT * 14, pi)) * 0.12 * max(0, 1 - winT) : 1;
cSave();
cTranslate(_b.x + _b.w / 2, _b.y + _b.h); cScale(_sq, 2 - _sq); cTranslate(-(_b.x + _b.w / 2), -(_b.y + _b.h));

if (won){
	for (var i = 0; i < 7; i++){ if (i != 3){ drawPuff(_b.x + 18 + i * (_b.w - 36) / 6, _b.y + 4 - (i mod 2) * 8, 9, 0); } }
	var _hx = _b.x + _b.w / 2, _hy = _b.y - 10 - abs(sin(winT * 6)) * 6 * max(0, 1.5 - winT);
	drawPuff(_hx, _hy, 15, 0);
	eyes(_hx + 2, _hy - 3, 10, 2.6, (gt mod 3) < 0.12);
}

var _cream = make_color_rgb(255, 246, 234);
quad(_b.x, _b.y, _b.x + _b.w, _b.y, _b.x + _b.w - 8, _b.y + _b.h, _b.x + 8, _b.y + _b.h, _cream, 1, _cream, 1);
//rode strepen (binnen de emmervorm)
for (var _sx = _b.x + 6; _sx < _b.x + _b.w; _sx += 26){
	var _tl = max(_sx, _b.x), _tr = min(_sx + 13, _b.x + _b.w);
	var _bl = max(_sx, _b.x + 8), _br = min(_sx + 13, _b.x + _b.w - 8);
	if (_tr > _tl){
		if (_br < _bl){ _br = _bl; }
		quad(_tl, _b.y, _tr, _b.y, _br, _b.y + _b.h, _bl, _b.y + _b.h, cRed, 1, cRed, 1);
	}
}
var _by0 = _b.y + _b.h - 10, _e0 = 8 * (_b.h - 10) / _b.h;
quad(_b.x + _e0, _by0, _b.x + _b.w - _e0, _by0, _b.x + _b.w - 8, _b.y + _b.h, _b.x + 8, _b.y + _b.h, c_black, 0.12, c_black, 0.12);
fillRR(_b.x - 4, _b.y - 4, _b.w + 8, 10, 5, cYellow, 1);
fillRR(_b.x + _b.w / 2 - 30, _b.y + _b.h / 2 - 9, 60, 20, 10, _cream, 1);
drawTxt(_b.x + _b.w / 2, _b.y + _b.h / 2 + 1, "POP", 15, make_color_rgb(198, 47, 43), 1, fa_center);
cRestore();
#endregion

#region AIM (voorspelde baan)
if (handState == "aim") && (aiming){
	var _v = flickVel();
	var _col = merge_color(cCream, make_color_rgb(255, 120, 60), aimPower);
	for (var i = 1; i <= 14; i++){
		var _tt = i * 0.045;
		var _dx = p.x + _v[0] * _tt, _dy = p.y + _v[1] * _tt + 0.5 * T.grav * _tt * _tt;
		fillCircle(_dx, _dy, 4.5 - i * 0.2, _col, (1 - i / 15) * 0.9);
	}
	//touwtje van waar je klikte naar de muis
	setCol(cCream, 0.25);
	draw_line_width(aimSX, aimSY, roomMouseX(), roomMouseY(), 2);
	fillCircle(aimSX, aimSY, 6, cCream, 0.3);
}
#endregion

#region PLAYER
if !(won){
	if (p.lit) || (p.hit > 0){
		gpu_set_blendmode(bm_add);
		glow(p.x, p.y, 46, 46, make_color_rgb(255, 220, 130), 0.45);
		gpu_set_blendmode(bm_normal);
	}

	if (p.popped){
		//popcorn
		var _age = p.popT;
		var _base = 17 * (1 + p.lvl * 0.12) * ((p.hit > 0) ? 1 + (1 - p.hit / p.hitMax) * 0.35 : 1);
		var _s = _base * (1 + max(0, 0.6 - _age * 4) * sin(_age * 40) * 0.5 + max(0, 0.35 - _age * 2));
		if (p.lvl > 0){
			gpu_set_blendmode(bm_add);
			glow(p.x, p.y, 30 + p.lvl * 14, 30 + p.lvl * 14, make_color_rgb(255, 190, 70), 0.18 * p.lvl);
			gpu_set_blendmode(bm_normal);
		}
		if (p.hit > 0){ cSave(); cTranslate(random_range(-2, 2), random_range(-2, 2)); }
		drawPuff(p.x, p.y, _s, p.rot);
		cSave(); cTranslate(p.x, p.y); cRotate(p.rot);
		fillEllipse(0, 0.95 * _s, 6, 3.5, make_color_rgb(240, 164, 42), 1);
		cRestore();
		var _dizzy = (abs(p.vx) > 200) && (!p.ground);
		eyes(p.x + cos(p.rot) * 2, p.y - 3, 10, 2.6, _dizzy && (sin(_t * 30) > 0.3));
		if (p.hit > 0){ cRestore(); }
	}else{
		//maïskorrel
		var _feet = p.y + T.kH / 2;
		var _sx = 1, _sy = 1;
		if (p.hit > 0){ var _k = 1 - p.hit / p.hitMax; _sx = 1 + _k * 0.4; _sy = _sx; }
		else if (!p.ground){ _sy = clamp(1 - p.vy / 4000, 0.85, 1.18); _sx = 2 - _sy; }
		else if (handState == "aim"){ _sy = 1 - aimPower * 0.2; _sx = 1 + aimPower * 0.15; }	//inkrimpen tijdens het richten
		var _walking = (p.ground) && (abs(p.vx) > 20), _ph = _t * 18;
		var _bob = _walking ? abs(sin(_ph)) * 2.5 : 0;
		var _jx = (p.hit > 0) ? random_range(-2, 2) : 0;

		cSave(); cTranslate(p.x + _jx, _feet); cScale(_sx, _sy);
		//beentjes
		var _lA = _walking ? sin(_ph) * 4 : 0;
		setCol(make_color_rgb(168, 85, 29), 1);
		lineRound(-5, -6, -5 + _lA, 0, 3);
		lineRound(5, -6, 5 - _lA, 0, 3);

		cTranslate(0, -4 - _bob); cRotate(p.vx / 2200);
		drawKernel(true, c_white, 1);
		drawKernelLine(make_color_rgb(200, 111, 23));
		cSave(); cTranslate(0, -3); cScale(0.42, 0.42); drawKernel(false, make_color_rgb(255, 242, 194), 1); cRestore();
		cSave(); cTranslate(-6, -25); cRotate(-0.5); fillEllipse(0, 0, 3, 5, c_white, 0.55); cRestore();
		if (p.hit > 0){ drawKernel(false, c_white, (1 - p.hit / p.hitMax) * 0.7); }
		eyes(p.face * 3, -21, 9, 2.3, (_t mod 3.3) < 0.12);
		cRestore();
	}
}
#endregion

//de grote hand
drawHand();

#region FX
for (var i = 0; i < array_length(fx); i++){
	var _f = fx[i];
	var _k = _f.life / _f.max, _a = 1 - _k;
	switch(_f.k){
		case "puff":
			if (_f.trail){
				gpu_set_blendmode(bm_add);
				fillCircle(_f.x, _f.y, _f.size * (0.6 + _k), make_color_rgb(255, 200, 110), _a * 0.7);
				gpu_set_blendmode(bm_normal);
			}else{
				fillCircle(_f.x, _f.y, _f.size * (0.6 + _k), make_color_rgb(255, 250, 235), _a * 0.9);
			}
		break;
		case "ring":
			ring(_f.x, _f.y, _f.size * sqrt(_k), 6 * _a + 1, _f.gold ? make_color_rgb(255, 200, 80) : make_color_rgb(255, 245, 210), _a);
		break;
		case "spark":
			setCol(make_color_rgb(255, 230, 150), _a);
			draw_line_width(_f.x, _f.y, _f.x - _f.vx * 0.03, _f.y - _f.vy * 0.03, 3);
		break;
		case "hull":
			cSave(); cTranslate(_f.x, _f.y); cRotate(_f.rot);
			fillEllipse(0, 0, _f.size, _f.size * 0.55, make_color_rgb(240, 150, 40), min(1, _a * 2));
			cRestore();
		break;
		case "corn":
			drawPuff(_f.x, _f.y, _f.size, _f.rot, min(1, _a * 3));
		break;
		case "text":
			var _s = (_k < 0.15) ? 0.3 + (_k / 0.15) : 1.3 - min(0.3, (_k - 0.15) * 2);
			var _px = _f.big ? 44 : 38;
			cSave(); cTranslate(_f.x, _f.y - _k * 30); cRotate(_f.rot); cScale(_s * _f.sc, _s * _f.sc);
			drawTxt(0, -_px * 0.35, _f.txt, _px, _f.big ? cYellow : cPuff, min(1, _a * 3), fa_center, 4.5, cTextLine);
			cRestore();
		break;
	}
}
#endregion

cReset();

//flits bij een pop
if (flash > 0){ fillRect(0, 0, W, H, make_color_rgb(255, 248, 225), min(0.5, flash * 0.35)); }

#region HUD
//level-kaartje, gecentreerd bovenin (breder als de naam lang is)
var _bw = max(200, textW(lv.name, 20) + 44, levelRowW() + 44);
fillRR(W / 2 - _bw / 2, 24, _bw, 72, 22, cDark, 0.55);
drawTxt(W / 2, 50, lv.name, 20, cCream, 1, fa_center);
drawTxt(W / 2 - levelRowW() / 2, 81, "Level", 14, cCream, 0.7, fa_left);
for (var i = 0; i < array_length(LEVELS); i++){
	if (i == li){ fillCircle(levelDotX(i), 82, 5, cYellow, 1); }
	else{ fillCircle(levelDotX(i), 82, 3.8, cCream, 0.35); }
}

//herstart-knop
fillCircle(500, 46, 22, cDark, 0.55);
ring(500, 46, 9, 3, cCream, 1, -0.3, 4.6);
setCol(cCream, 1);
draw_triangle(509, 37, 510, 46, 501, 42, false);

//hint / toast
var _msg = "";
if (!is_undefined(toast)){ _msg = toast.txt; }
else if (!won){
	if (gt < 6){ _msg = lv.hint; }
	else if (gt > 20){ _msg = "Stuck? Press R to restart"; }
}
if (_msg != ""){
	var _mw = textW(_msg, 18) + 36;
	fillRR(W / 2 - _mw / 2, 120, _mw, 38, 19, cDark, 0.6);
	drawTxt(W / 2, 139, _msg, 18, cCream, 1, fa_center);
}

//besturing
drawTxt(W / 2, 900, "Drag and release to flick  -  R restart", 15, cCream, 0.55, fa_center);

//winst-kaart
if (won) && (winT > 0.8){
	var _k = min(1, (winT - 0.8) * 4), _cy = 430 + (1 - _k) * 40;
	var _last = (li == array_length(LEVELS) - 1);
	fillRR(110, _cy, 320, 130, 26, cDark, 0.78 * _k);
	drawTxt(W / 2, _cy + 40, _last ? "All popped!" : "Level popped!", 30, cYellow, _k, fa_center);
	drawTxt(W / 2, _cy + 86, _last ? "Click to play again" : "Click for the next level", 18, cCream, _k, fa_center);
}
#endregion

draw_set_alpha(1);
draw_set_color(c_white);
