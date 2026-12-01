
randomize();

#region settings (tuning)
	W = 540;
	H = 960;
	FLOOR = 820;

	T = {
		grav: 2200, walk: 230, accG: 2600, accA: 1500, jump: 780, coyote: 0.09, jumpBuf: 0.12,
		popVX: 300, popVY: 1100, hitstop: 0.07,
		roll: 1000, rollMax: 320, rollFric: 500, bounce: 0.35, wallBounce: 0.75, chain: 0.25, maxChain: 3,
		unpopDelay: 0.12, airUnpop: false,
		kW: 26, kH: 36, r: 17,

		//flick
		airDrag: 60,		//hoeveel de korrel in de lucht afremt (horizontaal)
		flickMin: 300,		//snelheid bij een korte trek
		flickMax: 1150,		//snelheid bij een volle trek
		dragMin: 30,		//minimale trek-afstand met de muis
		dragMax: 220		//vanaf deze afstand is het volle kracht
	};
#endregion

#region levels
	//solids: [x, y, w, h]
	//beams: onderkant links x op hoogte b, breedte w, schuinte a (graden, + = licht gaat naar rechts), raam/bovenkant op hoogte t
	//dir: alleen bij eenrichtings-ramen (-1 links, 1 rechts)
	LEVELS = [
		{ name: "Pop!", hint: "Drag back and let go to flick",
			spawn: [70, FLOOR], solids: [[0, FLOOR, 540, 200], [270, 650, 40, 170]],
			beams: [{ x: 150, w: 70, a: 12, b: FLOOR, t: 330 }],
			bucket: { x: 390, y: FLOOR - 80, w: 110, h: 80 } },
		{ name: "Jump into the light", hint: "Pop mid-air to fly higher",
			spawn: [60, FLOOR], solids: [[0, FLOOR, 180, 200], [300, 600, 72, 420], [488, 600, 52, 420], [372, 660, 116, 360]],
			beams: [{ x: 232, w: 60, a: 10, b: 1000, t: 330 }],
			bucket: { x: 372, y: 585, w: 116, h: 75 } },
		{ name: "Turn back", hint: "You pop the way you're moving",
			spawn: [60, FLOOR], solids: [[0, FLOOR, 540, 200], [40, 640, 140, 24]],
			beams: [{ x: 240, w: 60, a: 0, b: FLOOR, t: 330 }],
			bucket: { x: 50, y: 580, w: 120, h: 60 } },
		{ name: "Bounce back", hint: "Popcorn bounces off walls",
			spawn: [50, FLOOR], solids: [[0, FLOOR, 540, 200], [140, 700, 140, 24], [380, 300, 160, 520]],
			beams: [{ x: 280, w: 100, a: 0, b: FLOOR, t: 330 }],
			bucket: { x: 150, y: 640, w: 120, h: 60 } },
		{ name: "One-way window", hint: "Arrow windows only pop one way",
			spawn: [50, FLOOR], solids: [[0, FLOOR, 540, 200], [320, 600, 220, 24], [0, 440, 300, 24]],
			beams: [{ x: 110, w: 60, a: 18, b: FLOOR, t: 530 }, { x: 430, w: 60, a: -6, b: 600, t: 360, dir: -1 }],
			bucket: { x: 170, y: 380, w: 120, h: 60 } },
		{ name: "Pop pop!", hint: "Fly into another sunbeam to pop again",
			spawn: [50, FLOOR], solids: [[0, FLOOR, 540, 200], [350, 420, 190, 24]],
			beams: [{ x: 110, w: 60, a: 10, b: FLOOR, t: 420 }, { x: 250, w: 60, a: 0, b: FLOOR, t: 300 }],
			bucket: { x: 360, y: 360, w: 120, h: 60 } },
		{ name: "Shady shelves", hint: "The shade under a shelf is safe",
			spawn: [50, FLOOR], solids: [[0, FLOOR, 540, 200], [200, 730, 110, 20], [360, 730, 120, 20], [0, 300, 165, 24]],
			beams: [{ x: 220, w: 70, a: 0, b: 730, t: 410, dir: -1 }, { x: 380, w: 70, a: 0, b: 730, t: 330 }],
			bucket: { x: 35, y: 240, w: 120, h: 60 } },
		{ name: "Zig zag", hint: "Change back, walk on, pop again",
			spawn: [50, FLOOR], solids: [[0, FLOOR, 540, 200], [300, 600, 240, 24], [0, 420, 260, 24], [340, 260, 200, 24]],
			beams: [{ x: 120, w: 60, a: 0, b: FLOOR, t: 540 }, { x: 470, w: 60, a: 0, b: 600, t: 380, dir: -1 }, { x: 120, w: 60, a: 0, b: 420, t: 120 }],
			bucket: { x: 390, y: 200, w: 120, h: 60 } },
		{ name: "MEGA POP", hint: "Sit back and enjoy the ride",
			spawn: [50, FLOOR], solids: [[0, FLOOR, 540, 200], [250, 640, 290, 24], [0, 330, 150, 24], [310, 430, 230, 24]],
			beams: [{ x: 110, w: 60, a: 6, b: FLOOR, t: 450 }, { x: 270, w: 60, a: 6, b: 640, t: 360, dir: -1 }, { x: 20, w: 70, a: 4, b: 330, t: 110, dir: 1 }],
			bucket: { x: 315, y: 370, w: 120, h: 60 } }
	];
	BORDER = [[-60, -600, 60, 2000], [540, -600, 60, 2000], [-60, -100, 660, 100]];
#endregion

#region colours
	cBgTop =		make_color_rgb(44, 33, 64);
	cBgBot =		make_color_rgb(61, 42, 71);
	cDark =			make_color_rgb(20, 12, 28);
	cCream =		make_color_rgb(255, 242, 214);
	cYellow =		make_color_rgb(255, 211, 77);
	cWood =			make_color_rgb(123, 77, 57);
	cSolid =		make_color_rgb(122, 76, 59);
	cSolidTop =		make_color_rgb(242, 223, 196);
	cRed =			make_color_rgb(232, 65, 60);
	cPuff =			make_color_rgb(255, 250, 240);
	cPuffShade =	make_color_rgb(236, 210, 154);
	cEye =			make_color_rgb(42, 23, 18);
	cTextLine =		make_color_rgb(91, 42, 28);
#endregion

#region game state
	li = 0;
	ini_open("pop.ini");
	li = clamp(ini_read_real("pop", "level", 0), 0, array_length(LEVELS) - 1);
	ini_close();

	acc = 0;
	jumpPrev = false;
	fx = [];
	shake = 0;
	flash = 0;
	firstPop = true;
	firstChain = true;
	toast = undefined;
	frameDt = 1/60;
#endregion

#region window
	//past het scherm in, ook als dit niet de eerste room is
	var _s = min(1, (display_get_height() - 140) / H);
	window_set_size(W * _s, H * _s);
	surface_resize(application_surface, W, H);
	call_later(2, time_source_units_frames, function(){ window_center(); });
	draw_set_circle_precision(32);
#endregion

#region font
	//maak een font-asset "fntPop" aan (bv. Fredoka of Trebuchet MS, bold, ~40) voor mooiere tekst
	popFont = asset_get_index("fntPop");
	if (popFont != -1){ draw_set_font(popFont); }
	fontPx = string_height("M") / 1.2;
#endregion

#region matrix helpers (werken zoals canvas translate/rotate/scale)
	//controleer eenmalig welke kant GameMaker op vermenigvuldigt en draait
	var _v = matrix_transform_vertex(matrix_multiply(matrix_build(10, 0, 0, 0, 0, 0, 1, 1, 1), matrix_build(0, 0, 0, 0, 0, 0, 2, 2, 1)), 0, 0, 0);
	matFirst = (_v[0] > 15);
	var _r = matrix_transform_vertex(matrix_build(0, 0, 0, 0, 0, 90, 1, 1, 1), 1, 0, 0);
	rotSign = (_r[1] > 0) ? 1 : -1;

	curM = matrix_build_identity();
	mStack = [];

	mm = function(_first, _second){ return matFirst ? matrix_multiply(_first, _second) : matrix_multiply(_second, _first); };
	cSave = function(){ array_push(mStack, curM); };
	cRestore = function(){ curM = array_pop(mStack); matrix_set(matrix_world, curM); };
	cTranslate = function(_x, _y){ curM = mm(matrix_build(_x, _y, 0, 0, 0, 0, 1, 1, 1), curM); matrix_set(matrix_world, curM); };
	cRotate = function(_rad){ curM = mm(matrix_build(0, 0, 0, 0, 0, radtodeg(_rad) * rotSign, 1, 1, 1), curM); matrix_set(matrix_world, curM); };
	cScale = function(_sx, _sy){ curM = mm(matrix_build(0, 0, 0, 0, 0, 0, _sx, _sy, 1), curM); matrix_set(matrix_world, curM); };
	cReset = function(){ curM = matrix_build_identity(); mStack = []; matrix_set(matrix_world, curM); };
#endregion

#region draw helpers
	setCol = function(_c, _a){ draw_set_color(_c); draw_set_alpha(_a); };
	fillRect = function(_x, _y, _w, _h, _c, _a){ setCol(_c, _a); draw_rectangle(_x, _y, _x + _w, _y + _h, false); };
	fillRR = function(_x, _y, _w, _h, _r, _c, _a){ setCol(_c, _a); draw_roundrect_ext(_x, _y, _x + _w, _y + _h, _r, _r, false); };
	fillCircle = function(_x, _y, _r, _c, _a){ setCol(_c, _a); draw_circle(_x, _y, _r, false); };
	fillEllipse = function(_x, _y, _rx, _ry, _c, _a){ setCol(_c, _a); draw_ellipse(_x - _rx, _y - _ry, _x + _rx, _y + _ry, false); };

	//zachte gloed: midden alpha _a, rand alpha 0
	glow = function(_x, _y, _rx, _ry, _c, _a){
		draw_primitive_begin(pr_trianglefan);
		draw_vertex_color(_x, _y, _c, _a);
		for (var i = 0; i <= 32; i++){
			var _t = (i / 32) * 2 * pi;
			draw_vertex_color(_x + cos(_t) * _rx, _y + sin(_t) * _ry, _c, 0);
		}
		draw_primitive_end();
	};

	//ring of boog met dikte
	ring = function(_x, _y, _r, _lw, _c, _a, _a0 = 0, _a1 = 2 * pi){
		var _ri = max(0, _r - _lw / 2), _ro = _r + _lw / 2;
		draw_primitive_begin(pr_trianglestrip);
		for (var i = 0; i <= 40; i++){
			var _t = _a0 + (_a1 - _a0) * (i / 40);
			draw_vertex_color(_x + cos(_t) * _ri, _y + sin(_t) * _ri, _c, _a);
			draw_vertex_color(_x + cos(_t) * _ro, _y + sin(_t) * _ro, _c, _a);
		}
		draw_primitive_end();
	};

	//vierhoek: linksboven, rechtsboven, rechtsonder, linksonder (verloop van boven naar onder)
	quad = function(_x1, _y1, _x2, _y2, _x3, _y3, _x4, _y4, _cT, _aT, _cB, _aB){
		draw_primitive_begin(pr_trianglestrip);
		draw_vertex_color(_x1, _y1, _cT, _aT);
		draw_vertex_color(_x2, _y2, _cT, _aT);
		draw_vertex_color(_x4, _y4, _cB, _aB);
		draw_vertex_color(_x3, _y3, _cB, _aB);
		draw_primitive_end();
	};

	textW = function(_s, _px){
		if (popFont != -1){ draw_set_font(popFont); }
		return string_width(_s) * (_px / fontPx);
	};

	drawTxt = function(_x, _y, _s, _px, _col, _alpha, _ha, _ow = 0, _ocol = c_black, _rot = 0){
		if (popFont != -1){ draw_set_font(popFont); }
		draw_set_halign(_ha);
		draw_set_valign(fa_middle);
		var _sc = _px / fontPx;
		var _ang = -radtodeg(_rot);
		if (_ow > 0){
			for (var i = 0; i < 12; i++){
				var _t = (i / 12) * 2 * pi;
				draw_text_transformed_color(_x + cos(_t) * _ow, _y + sin(_t) * _ow, _s, _sc, _sc, _ang, _ocol, _ocol, _ocol, _ocol, _alpha);
			}
		}
		draw_text_transformed_color(_x, _y, _s, _sc, _sc, _ang, _col, _col, _col, _col, _alpha);
		draw_set_halign(fa_left);
		draw_set_valign(fa_top);
	};

	eyes = function(_x, _y, _gap, _r, _blink){
		if (_blink){
			fillRect(_x - _gap / 2 - _r, _y - 0.8, _r * 2, 1.8, cEye, 1);
			fillRect(_x + _gap / 2 - _r, _y - 0.8, _r * 2, 1.8, cEye, 1);
			return;
		}
		fillCircle(_x - _gap / 2, _y, _r, cEye, 1);
		fillCircle(_x + _gap / 2, _y, _r, cEye, 1);
	};

	puffC = [[0, -0.55, 0.62], [-0.55, -0.1, 0.52], [0.55, -0.15, 0.56], [-0.32, 0.45, 0.5], [0.38, 0.45, 0.52], [0, 0.1, 0.6]];
	drawPuff = function(_x, _y, _s, _rot, _alpha = 1){
		cSave(); cTranslate(_x, _y); cRotate(_rot);
		for (var i = 0; i < 6; i++){ var _c = puffC[i]; fillCircle(_c[0] * _s + 1.5, _c[1] * _s + 2, _c[2] * _s, cPuffShade, _alpha); }
		for (var i = 0; i < 6; i++){ var _c = puffC[i]; fillCircle(_c[0] * _s, _c[1] * _s, _c[2] * _s, cPuff, _alpha); }
		fillCircle(-0.2 * _s, -0.7 * _s, 0.22 * _s, c_white, _alpha);
		cRestore();
	};

	//maïskorrel-vorm (punt onderaan op 0,0)
	kernelPts = [];
	var _kw = 28, _kh = 32;
	var _curves = [
		[0, 0, _kw * 0.62, -_kh * 0.22, _kw * 0.6, -_kh, 0, -_kh],
		[0, -_kh, -_kw * 0.6, -_kh, -_kw * 0.62, -_kh * 0.22, 0, 0]
	];
	for (var c = 0; c < 2; c++){
		var _p = _curves[c];
		for (var i = 0; i < 14; i++){
			var _u = i / 14, _iu = 1 - _u;
			var _bx = _iu*_iu*_iu*_p[0] + 3*_iu*_iu*_u*_p[2] + 3*_iu*_u*_u*_p[4] + _u*_u*_u*_p[6];
			var _by = _iu*_iu*_iu*_p[1] + 3*_iu*_iu*_u*_p[3] + 3*_iu*_u*_u*_p[5] + _u*_u*_u*_p[7];
			array_push(kernelPts, [_bx, _by]);
		}
	}
	cKernelA = make_color_rgb(255, 215, 90);
	cKernelB = make_color_rgb(243, 154, 30);
	kernelGrad = function(_x, _y){
		var _t = clamp(((_x + 14) * 28 + (_y + 32) * 32) / (28*28 + 32*32), 0, 1);
		return merge_color(cKernelA, cKernelB, _t);
	};
	drawKernel = function(_grad, _col, _alpha){
		var _n = array_length(kernelPts);
		draw_primitive_begin(pr_trianglefan);
		draw_vertex_color(0, -16, _grad ? kernelGrad(0, -16) : _col, _alpha);
		for (var i = 0; i <= _n; i++){
			var _pt = kernelPts[i mod _n];
			draw_vertex_color(_pt[0], _pt[1], _grad ? kernelGrad(_pt[0], _pt[1]) : _col, _alpha);
		}
		draw_primitive_end();
	};
	drawKernelLine = function(_col){
		var _n = array_length(kernelPts);
		draw_primitive_begin(pr_linestrip);
		for (var i = 0; i <= _n; i++){ var _pt = kernelPts[i mod _n]; draw_vertex_color(_pt[0], _pt[1], _col, 1); }
		draw_primitive_end();
	};
#endregion

#region game logic
	approach = function(_v, _t, _d){ return (_v < _t) ? min(_v + _d, _t) : max(_v - _d, _t); };
	beamLeft = function(_bm, _y){ return _bm.x - (_bm.b - _y) * dtan(_bm.a); };
	inBeam = function(_bm, _x, _y){
		if (_y < _bm.t) || (_y > _bm.b){ return false; }
		var _l = beamLeft(_bm, _y);
		return (_x >= _l) && (_x <= _l + _bm.w);
	};
	hasDir = function(_bm){ return !is_undefined(_bm[$ "dir"]); };
	rectHit = function(_x, _y, _w, _h, _s){ return (_x < _s[0] + _s[2]) && (_x + _w > _s[0]) && (_y < _s[1] + _s[3]) && (_y + _h > _s[1]); };

	ev = function(_type, _extra = undefined){
		var _e = { type: _type, x: p.x, y: p.y };
		if (is_struct(_extra)){
			var _names = struct_get_names(_extra);
			for (var i = 0; i < array_length(_names); i++){ _e[$ _names[i]] = _extra[$ _names[i]]; }
		}
		array_push(events, _e);
	};

	newGame = function(_li){
		li = _li;
		lv = LEVELS[_li];
		solids = [];
		for (var i = 0; i < array_length(lv.solids); i++){ array_push(solids, lv.solids[i]); }
		for (var i = 0; i < array_length(BORDER); i++){ array_push(solids, BORDER[i]); }
		var _b = lv.bucket;
		array_push(solids, [_b.x, _b.y, 8, _b.h], [_b.x + _b.w - 8, _b.y, 8, _b.h], [_b.x, _b.y + _b.h - 8, _b.w, 8]);
		gt = 0;
		won = false;
		winT = 0;
		events = [];
		spawnPlayer();

		//stofjes in de lichtstralen
		motes = [];
		for (var i = 0; i < array_length(lv.beams); i++){
			var _arr = [];
			for (var j = 0; j < 16; j++){ array_push(_arr, { u: random(1), v: random(1), s: random_range(0.05, 0.14), p: random_range(0, 6) }); }
			array_push(motes, _arr);
		}
	};

	spawnPlayer = function(){
		p = { x: lv.spawn[0], y: lv.spawn[1] - T.kH / 2, vx: 0, vy: 0, popped: false, ground: false, face: 1, rot: 0,
			popT: 0, unpopT: 0.3, coyote: 0, jbuf: 0, hit: 0, hitMax: T.hitstop, lit: false, lvl: 0, cut: false, beam: undefined, nope: 0 };
	};

	restart = function(){ newGame(li); fx = []; toast = undefined; aiming = false; handState = "hidden"; handIn = 0; };
	nextLevel = function(){ li = (li + 1) mod array_length(LEVELS); restart(); };

	overlapsAny = function(_x, _y, _hw, _hh){
		for (var i = 0; i < array_length(solids); i++){ if (rectHit(_x - _hw, _y - _hh, _hw * 2, _hh * 2, solids[i])){ return true; } }
		return false;
	};

	depenetrate = function(){
		var _hw = p.popped ? T.r : T.kW / 2, _hh = p.popped ? T.r : T.kH / 2;
		for (var i = 0; i < array_length(solids); i++){
			var _s = solids[i];
			if !(rectHit(p.x - _hw, p.y - _hh, _hw * 2, _hh * 2, _s)){ continue; }
			var _dl = (p.x + _hw) - _s[0], _dr = _s[0] + _s[2] - (p.x - _hw), _du = (p.y + _hh) - _s[1], _dd = _s[1] + _s[3] - (p.y - _hh);
			var _m = min(_dl, _dr, _du, _dd);
			if (_m == _dl){ p.x -= _dl; }
			else if (_m == _dr){ p.x += _dr; }
			else if (_m == _du){ p.y -= _du; }
			else{ p.y += _dd; }
		}
	};

	movePlayer = function(_dt){
		var _hw = p.popped ? T.r : T.kW / 2, _hh = p.popped ? T.r : T.kH / 2;
		var _wasGround = p.ground;
		p.ground = false;

		p.x += p.vx * _dt;
		for (var i = 0; i < array_length(solids); i++){
			var _s = solids[i];
			if (rectHit(p.x - _hw, p.y - _hh, _hw * 2, _hh * 2, _s)){
				if (p.vx > 0){ p.x = _s[0] - _hw; }else{ p.x = _s[0] + _s[2] + _hw; }
				if (p.popped) && (abs(p.vx) > 80){ ev("bump", { v: abs(p.vx) }); p.vx = -p.vx * T.wallBounce; }
				else{ p.vx = 0; }
			}
		}

		p.y += p.vy * _dt;
		for (var i = 0; i < array_length(solids); i++){
			var _s = solids[i];
			if (rectHit(p.x - _hw, p.y - _hh, _hw * 2, _hh * 2, _s)){
				if (p.vy > 0){
					p.y = _s[1] - _hh;
					if (p.popped) && (p.vy > 260){ ev("bounce", { v: p.vy }); p.vy = -p.vy * T.bounce; }
					else{
						if (!_wasGround) && (p.vy > 250){ ev("land", { v: p.vy }); }
						p.vy = 0;
						p.ground = true;
					}
				}else if (p.vy < 0){
					p.y = _s[1] + _s[3] + _hh;
					p.vy = 0;
				}
			}
		}
	};

	doPop = function(){
		var _bm = p.beam;
		if !(p.popped){ p.y += T.kH / 2 - T.r; p.lvl = 0; p.rot = 0; }
		else{ p.lvl = min(p.lvl + 1, T.maxChain); }
		p.popped = true;
		p.popT = 0;
		var _dir = hasDir(_bm) ? _bm.dir : ((abs(p.vx) > 30) ? sign(p.vx) : p.face);
		var _m = 1 + T.chain * p.lvl;
		p.vx = _dir * T.popVX * _m;
		p.vy = -T.popVY * _m;
		p.ground = false;
		depenetrate();
		ev("pop", { dir: _dir, lvl: p.lvl });
	};

	tryUnpop = function(){
		var _ny = p.y + T.r - T.kH / 2;
		if (overlapsAny(p.x, _ny, T.kW / 2, T.kH / 2)){ return; }
		p.popped = false;
		p.y = _ny;
		p.vy = -260;
		p.ground = false;
		p.unpopT = 0.25;
		p.vx *= 0.3;
		ev("unpop");
	};

	stepGame = function(_inp, _dt){
		gt += _dt;
		if (p.nope > 0){ p.nope -= _dt; }
		if (won){ winT += _dt; return; }
		if (p.hit > 0){ p.hit -= _dt; if (p.hit <= 0){ doPop(); } return; }

		var _dir = 0;	//geen lopen meer: bewegen gaat met de vinger-flick

		if !(p.popped){
			//op de grond remt de korrel af, in de lucht vliegt hij door
			p.vx = approach(p.vx, 0, (p.ground ? T.accG : T.airDrag) * _dt);
			if (abs(p.vx) > 20){ p.face = sign(p.vx); }
		}else{
			if (p.ground){
				if (_dir != 0){ p.vx = clamp(p.vx + _dir * T.roll * _dt, -T.rollMax, T.rollMax); }
				else{ p.vx = approach(p.vx, 0, T.rollFric * _dt); }
				p.rot += p.vx * _dt / T.r;
			}else{
				p.rot += p.vx * _dt / T.r * 0.6;
			}
		}
		p.vy = min(p.vy + T.grav * _dt, 1500);
		movePlayer(_dt);
		if (won){ return; }

		//licht
		var _bm = undefined;
		for (var i = 0; i < array_length(lv.beams); i++){
			if (inBeam(lv.beams[i], p.x, p.y)){ _bm = lv.beams[i]; break; }
		}
		var _wasLit = p.lit;
		p.lit = !is_undefined(_bm);
		if !(p.popped){
			p.unpopT -= _dt;
			if (p.lit) && (p.unpopT <= 0){ p.beam = _bm; p.hit = T.hitstop; p.hitMax = p.hit; ev("prepop"); return; }
		}else{
			p.popT += _dt;
			if (p.lit) && (!_wasLit) && (!p.ground) && (p.popT > 0.06){
				p.beam = _bm;
				p.hit = T.hitstop * (1 + 0.4 * min(p.lvl + 1, T.maxChain));
				p.hitMax = p.hit;
				ev("prepop", { lvl: p.lvl + 1 });
				return;
			}
			if (!p.lit) && (p.ground || T.airUnpop) && (p.popT > T.unpopDelay){ tryUnpop(); }
		}

		//emmer
		var _b = lv.bucket;
		if (p.x > _b.x + 8) && (p.x < _b.x + _b.w - 8) && (p.y > _b.y + 10) && (p.y < _b.y + _b.h){
			if (p.popped){ won = true; winT = 0; ev("win"); }
			else if (p.nope <= 0){
				p.nope = 0.6; p.vy = -720; p.vx = ((p.x < _b.x + _b.w / 2) ? -1 : 1) * 280; p.ground = false; p.cut = true;
				ev("nope");
			}
		}
		if (p.y > H + 120){ ev("fall"); spawnPlayer(); }
	};

	readInput = function(){
		var _left = keyboard_check(vk_left) || keyboard_check(ord("A"));
		var _right = keyboard_check(vk_right) || keyboard_check(ord("D"));
		var _jump = keyboard_check(vk_space) || keyboard_check(vk_up) || keyboard_check(ord("W"));
		var _inp = { left: _left, right: _right, jumpHeld: _jump, jumpPressed: _jump && !jumpPrev };
		jumpPrev = _jump;
		return _inp;
	};
#endregion

#region fx
	addFx = function(_o){
		var _f = { life: 0, rot: 0, vr: 0, vx: 0, vy: 0, grav: 0, size: 0, gold: false, trail: false, big: false, sc: 1, txt: "" };
		var _names = struct_get_names(_o);
		for (var i = 0; i < array_length(_names); i++){ _f[$ _names[i]] = _o[$ _names[i]]; }
		array_push(fx, _f);
	};

	POPTXT = ["POP!", "POP POP!", "MEGA POP!", "ULTRA POP!"];
	popFx = function(_x, _y, _dir, _lvl){
		var _L = 1 + _lvl * 0.45;
		addFx({ k: "ring", x: _x, y: _y, max: 0.35 + _lvl * 0.08, size: 70 * _L });
		if (_lvl > 0){ addFx({ k: "ring", x: _x, y: _y, max: 0.5, size: 120 * _L, gold: true }); }
		addFx({ k: "text", x: clamp(_x - _dir * 10, 110 + _lvl * 40, W - 110 - _lvl * 40), y: max(_y - 40, 190), max: 0.75 + _lvl * 0.15,
			txt: POPTXT[_lvl], rot: random_range(-0.25, 0.25), big: (_lvl > 0), sc: 1 + _lvl * 0.15 });
		for (var i = 0; i < 14 + _lvl * 8; i++){
			var _a = random(2 * pi), _s = random_range(120, 420) * _L;
			addFx({ k: "puff", x: _x, y: _y, vx: cos(_a) * _s, vy: sin(_a) * _s, max: random_range(0.3, 0.55), size: random_range(8, 16) });
		}
		for (var i = 0; i < 9; i++){
			var _a = random_range(-pi, 0), _s = random_range(200, 520);
			addFx({ k: "hull", x: _x, y: _y, vx: cos(_a) * _s - _dir * 80, vy: sin(_a) * _s, grav: 1600, max: random_range(0.6, 1), size: random_range(4, 7), vr: random_range(-14, 14) });
		}
		for (var i = 0; i < 8; i++){
			var _a = random(2 * pi);
			addFx({ k: "spark", x: _x, y: _y, vx: cos(_a) * 600, vy: sin(_a) * 600, max: 0.18 });
		}
	};
	puffFx = function(_x, _y, _n = 8){
		for (var i = 0; i < _n; i++){
			var _a = random(2 * pi), _s = random_range(40, 160);
			addFx({ k: "puff", x: _x, y: _y, vx: cos(_a) * _s, vy: sin(_a) * _s - 40, max: random_range(0.3, 0.5), size: random_range(6, 11) });
		}
	};
	winFx = function(_b){
		var _x = _b.x + _b.w / 2, _y = _b.y;
		for (var i = 0; i < 22; i++){
			addFx({ k: "corn", x: _x + random_range(-30, 30), y: _y, vx: random_range(-260, 260), vy: random_range(-900, -450), grav: 1700, max: random_range(1, 1.6), size: random_range(7, 11), vr: random_range(-8, 8) });
		}
		addFx({ k: "text", x: clamp(_x, 160, W - 160), y: _y - 70, max: 1.4, txt: "PERFECT POP!", rot: -0.06, big: true });
	};
#endregion

#region audio (geluiden worden hier zelf gemaakt, net als in het origineel)
	sfxBuffers = [];
	sfxSounds = [];
	SR = 44100;

	//layers: ["t", f0, f1, duur, golf, volume, delay] of ["n", duur, volume, freq, q, delay]
	makeSound = function(_layers){
		var _len = 0;
		for (var i = 0; i < array_length(_layers); i++){
			var _l = _layers[i];
			_len = max(_len, (_l[0] == "t") ? _l[6] + _l[3] + 0.02 : _l[5] + _l[1]);
		}
		var _n = ceil(_len * SR) + 1;
		var _mix = array_create(_n, 0);

		for (var i = 0; i < array_length(_layers); i++){
			var _l = _layers[i];
			if (_l[0] == "t"){
				var _f0 = _l[1], _f1 = max(30, _l[2]), _dur = _l[3], _type = _l[4], _vol = _l[5];
				var _start = floor(_l[6] * SR), _cnt = floor((_dur + 0.02) * SR), _ph = 0;
				for (var j = 0; j < _cnt && _start + j < _n; j++){
					var _tt = j / SR, _k = min(_tt / _dur, 1);
					_ph += (_f0 * power(_f1 / _f0, _k)) / SR;
					_ph -= floor(_ph);
					var _w;
					if (_type == "sine"){ _w = sin(_ph * 2 * pi); }
					else if (_type == "triangle"){ _w = 4 * abs(_ph - 0.5) - 1; }
					else{ _w = (_ph < 0.5) ? 1 : -1; }
					_mix[_start + j] += _w * _vol * power(0.001 / _vol, _k);
				}
			}else{
				var _dur = _l[1], _vol = _l[2], _freq = _l[3], _q = _l[4];
				var _start = floor(_l[5] * SR), _cnt = floor(_dur * SR);
				//bandpass filter
				var _w0 = 2 * pi * _freq / SR, _al = sin(_w0) / (2 * _q), _a0 = 1 + _al;
				var _b0 = _al / _a0, _b2 = -_al / _a0, _a1 = (-2 * cos(_w0)) / _a0, _a2 = (1 - _al) / _a0;
				var _x1 = 0, _x2 = 0, _y1 = 0, _y2 = 0;
				for (var j = 0; j < _cnt && _start + j < _n; j++){
					var _in = random_range(-1, 1) * power(1 - j / _cnt, 2);
					var _out = _b0 * _in + _b2 * _x2 - _a1 * _y1 - _a2 * _y2;
					_x2 = _x1; _x1 = _in; _y2 = _y1; _y1 = _out;
					_mix[_start + j] += _out * _vol;
				}
			}
		}

		var _buf = buffer_create(_n * 2, buffer_fixed, 2);
		for (var i = 0; i < _n; i++){ buffer_write(_buf, buffer_s16, clamp(round(_mix[i] * 0.8 * 32767), -32768, 32767)); }
		var _snd = audio_create_buffer_sound(_buf, buffer_s16, SR, 0, _n * 2, audio_mono);
		array_push(sfxBuffers, _buf);
		array_push(sfxSounds, _snd);
		return _snd;
	};

	sndPrepop = [];
	sndPop = [];
	//prepop kan één niveau hoger zijn dan de pop zelf (aanloop naar de volgende kettingpop)
	for (var l = 0; l <= T.maxChain + 1; l++){
		array_push(sndPrepop, makeSound([["t", 260 * (1 + l * 0.3), 520 * (1 + l * 0.4), 0.07 + l * 0.03, "sine", 0.18, 0]]));
	}
	for (var l = 0; l <= T.maxChain; l++){
		var _layers = [
			["n", 0.09, 1.1, 2200, 0.7, 0], ["t", 900, 140, 0.14, "sine", 0.55, 0],
			["t", 1800, 500, 0.05, "triangle", 0.25, 0], ["n", 0.04, 0.5, 5000, 1.5, 0.03]
		];
		if (l > 0){
			var _rs = [1, 1.25, 1.5];
			for (var i = 0; i < 3; i++){
				var _f = 520 * (1 + l * 0.25) * _rs[i];
				array_push(_layers, ["t", _f, _f * 1.02, 0.25, "triangle", 0.1, 0.04 + i * 0.03]);
			}
			array_push(_layers, ["n", 0.2, 0.5 + l * 0.2, 600, 0.6, 0]);
		}
		array_push(sndPop, makeSound(_layers));
	}
	sndUnpop =		makeSound([["t", 620, 260, 0.12, "sine", 0.25, 0], ["n", 0.06, 0.25, 900, 1, 0]]);
	sndJump =		makeSound([["t", 330, 640, 0.09, "square", 0.05, 0]]);
	sndLand =		makeSound([["n", 0.05, 0.25, 500, 1, 0]]);
	sndBounceTone =	makeSound([["t", 380, 220, 0.07, "sine", 0.3, 0]]);
	sndBounceNoise = makeSound([["n", 0.03, 0.2, 2500, 2, 0]]);
	sndBump =		makeSound([["t", 250, 160, 0.06, "sine", 0.15, 0]]);
	sndNope =		makeSound([["t", 220, 180, 0.1, "square", 0.06, 0], ["t", 200, 150, 0.12, "square", 0.06, 0.12]]);
	sndFall =		makeSound([["t", 500, 120, 0.4, "triangle", 0.15, 0]]);
	var _win = [["n", 0.1, 0.6, 1500, 0.8, 0]];
	var _notes = [523, 659, 784, 1047, 1319];
	for (var i = 0; i < 5; i++){ array_push(_win, ["t", _notes[i], _notes[i] * 1.01, 0.18, "triangle", 0.18, 0.08 + i * 0.08]); }
	sndWin = makeSound(_win);
	sndFlick = makeSound([["n", 0.035, 0.9, 3200, 1.2, 0], ["t", 1400, 350, 0.05, "triangle", 0.3, 0]]);

	sfx = function(_snd, _gain = 1, _pitch = 1){ audio_play_sound(_snd, 1, false, _gain, 0, _pitch); };
	rv = function(){ return random_range(0.9, 1.1); };
#endregion

#region flick & hand
	aiming = false;
	aimSX = 0;
	aimSY = 0;
	aimDir = 0;			//richting in graden (zoals point_direction)
	aimPower = 0;		//0 tot 1

	handState = "hidden";	//hidden, aim, flick, leave
	handT = 0;
	handIn = 0;			//0 = buiten beeld, 1 = bij de korrel
	handX = 0;
	handY = 0;
	handDir = 0;
	handPull = 0;		//hoe ver de hand naar achteren trekt
	handPullStart = 0;
	handCurl = 1;		//1 = wijsvinger gekruld achter de duim, 0 = uitgestrekt
	handScale = 1.5;
	flickVX = 0;
	flickVY = 0;
	flickDone = false;

	cSkin =		make_color_rgb(255, 214, 170);
	cSkinLine =	make_color_rgb(120, 70, 50);
	cSleeve =	make_color_rgb(70, 110, 200);
	cCuff =		make_color_rgb(240, 240, 250);

	canFlick = function(){ return (!won) && (!p.popped) && (p.ground) && (p.hit <= 0); };

	flickVel = function(){
		var _spd = lerp(T.flickMin, T.flickMax, aimPower);
		return [lengthdir_x(_spd, aimDir), lengthdir_y(_spd, aimDir)];
	};

	//worstje: lijn met ronde uiteinden
	capsule = function(_x1, _y1, _x2, _y2, _r, _c){
		setCol(_c, 1);
		draw_line_width(_x1, _y1, _x2, _y2, _r * 2);
		draw_circle(_x1, _y1, _r, false);
		draw_circle(_x2, _y2, _r, false);
	};
	capsuleO = function(_x1, _y1, _x2, _y2, _r, _c){
		capsule(_x1, _y1, _x2, _y2, _r + 3, cSkinLine);
		capsule(_x1, _y1, _x2, _y2, _r, _c);
	};

	//de hand kijkt naar +x, de korrel zit op (0, 0)
	drawHand = function(){
		if (handIn <= 0.001){ return; }
		var _e = 1 - power(1 - handIn, 3);
		var _off = (1 - _e) * 520 + handPull;

		cSave();
		cTranslate(handX, handY);
		cRotate(-degtorad(handDir));
		if (lengthdir_x(1, handDir) < 0){ cScale(1, -1); }	//niet ondersteboven als je naar links schiet
		cTranslate(-_off, 0);
		cScale(handScale, handScale);

		//arm en handpalm: eerst één omlijning, dan vullen
		for (var _pass = 0; _pass < 2; _pass++){
			var _o = (_pass == 0) ? 3 : 0;
			capsule(-175, 20, -560, 44, 38 + _o, (_pass == 0) ? cSkinLine : cSleeve);
			capsule(-158, 18, -178, 20, 41 + _o, (_pass == 0) ? cSkinLine : cCuff);
			capsule(-150, 16, -110, 12, 30 + _o, (_pass == 0) ? cSkinLine : cSkin);
			capsule(-118, 8, -86, 6, 34 + _o, (_pass == 0) ? cSkinLine : cSkin);
		}

		//dichtgevouwen vingers
		capsuleO(-76, 29, -69, 33, 10, cSkin);
		capsuleO(-72, 14, -63, 21, 11, cSkin);
		capsuleO(-70, -2, -60, 6, 11, cSkin);

		//wijsvinger (twee kootjes)
		var _a1 = degtorad(lerp(10, -30, handCurl)), _a2 = degtorad(lerp(15, 120, handCurl));
		var _jx = -68 + cos(_a1) * 30, _jy = -26 + sin(_a1) * 30;
		var _tx = _jx + cos(_a2) * 28, _ty = _jy + sin(_a2) * 28;
		capsuleO(-68, -26, _jx, _jy, 9, cSkin);
		capsuleO(_jx, _jy, _tx, _ty, 8, cSkin);
		fillCircle(_tx + cos(_a2) * 2, _ty + sin(_a2) * 2, 4, make_color_rgb(255, 235, 220), 1);	//nageltje

		//duim
		capsuleO(-92, -4, -52, -14, 10, cSkin);

		cRestore();
	};
#endregion

newGame(li);
