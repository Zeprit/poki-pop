
var _dt = min(0.05, delta_time / 1000000);
frameDt = _dt;

//venster van grootte veranderd? teken op de nieuwe resolutie
if (inBrowser) && ((browser_width != lastBW) || (browser_height != lastBH) || (pop_get_dpr() != lastDpr)){ fitBrowser(); }
if (window_get_width() != winW) || (window_get_height() != winH){
	fitView(window_get_width(), window_get_height());
}

//muisknop: in de browser via JS (werkt ook buiten het canvas, de browser of op de taakbalk)
if (inBrowser){
	var _pc = pop_press_count(), _rc = pop_release_count();
	mPressed = (_pc != lastPressCount);
	mReleased = (_rc != lastReleaseCount) || ((aiming) && !pop_mouse_down());
	lastPressCount = _pc;
	lastReleaseCount = _rc;
}else{
	mPressed = mouse_check_button_pressed(mb_left);
	//knop niet meer ingedrukt terwijl je richt? dan telt dat ook als loslaten
	mReleased = mouse_check_button_released(mb_left) || ((aiming) && !mouse_check_button(mb_left));
}

#region FLICK (richten met de muis, de hand schiet de korrel weg)
if (aiming){
	if !(canFlick()){
		aiming = false;
	}else{
		var _dist = point_distance(roomMouseX(), roomMouseY(), aimSX, aimSY);
		aimPower = clamp((_dist - T.dragMin) / (T.dragMax - T.dragMin), 0, 1);
		if (_dist > T.dragMin){
			//trek naar achteren, schiet de andere kant op (zoals de slak)
			aimDir = point_direction(roomMouseX(), roomMouseY(), aimSX, aimSY);
			handState = "aim";
		}
		if (mReleased){
			aiming = false;
			if (_dist > T.dragMin){
				var _v = flickVel();
				flickVX = _v[0];
				flickVY = _v[1];
				flickDone = false;
				handT = 0;
				handPullStart = handPull;
				handState = "flick";
			}
		}
	}
}
if (!aiming) && (handState == "aim"){ handState = "leave"; }

switch(handState){
	case "aim":
		handX = p.x;
		handY = p.y;
		handDir = aimDir;
		handIn = min(1, handIn + _dt / 0.15);
		handCurl = 1;
		handPull = lerp(handPull, aimPower * 30, 0.3);
		if (abs(lengthdir_x(1, aimDir)) > 0.1){ p.face = sign(lengthdir_x(1, aimDir)); }
	break;
	case "flick":
		handT += _dt;
		var _k = min(1, handT / 0.05);
		handIn = 1;
		handCurl = 1 - _k;		//wijsvinger schiet uit
		handPull = lerp(handPullStart, -8, _k);
		if (handT >= 0.05) && (!flickDone){
			//raak!
			flickDone = true;
			p.vx = flickVX;
			p.vy = flickVY;
			p.ground = false;
			p.cut = true;
			if (abs(flickVX) > 1){ p.face = sign(flickVX); }
			ev("flick");
		}
		if (handT > 0.25){ handState = "leave"; }
	break;
	case "leave":
		handIn = max(0, handIn - _dt / 0.3);
		if (handIn <= 0){ handState = "hidden"; }
	break;
}
#endregion

#region GAME (vaste stappen van 1/120 seconde, net als het origineel)
acc += _dt;
var _inp = readInput();
var _first = true;
while (acc >= 1/120){
	var _i = _first ? _inp : { left: _inp.left, right: _inp.right, jumpHeld: _inp.jumpHeld, jumpPressed: false };
	stepGame(_i, 1/120);
	_first = false;
	acc -= 1/120;
}
if (_first) && (_inp.jumpPressed){ jumpPrev = false; }	//bewaar de druk voor de volgende frame
#endregion

#region EVENTS
for (var i = 0; i < array_length(events); i++){
	var _e = events[i];
	var _lvl = is_undefined(_e[$ "lvl"]) ? 0 : _e.lvl;
	switch(_e.type){
		case "prepop":
			sfx(sndPrepop[min(_lvl, array_length(sndPrepop) - 1)]);
		break;
		case "pop":
			sfx(sndPop[_lvl], 1, rv());
			popFx(_e.x, _e.y, _e.dir, _lvl);
			shake = 14 + _lvl * 8;
			flash = 1 + _lvl * 0.5;
			if (_lvl > 0) && (firstChain){ firstChain = false; toast = { txt: "Chain pop! Each one pops harder", t: 2.4 }; }
			if (firstPop){ firstPop = false; toast = { txt: "Popped! Popcorn rolls and bounces", t: 2.4 }; }
		break;
		case "unpop":
			sfx(sndUnpop);
			puffFx(_e.x, _e.y + 10);
			shake = 3;
		break;
		case "jump": sfx(sndJump); break;
		case "flick":
			sfx(sndFlick, 1, rv());
			puffFx(_e.x, _e.y + 14, 5);
			shake = 4;
		break;
		case "land":
			sfx(sndLand);
			puffFx(_e.x, _e.y + 18, 4);
		break;
		case "bounce":
			sfx(sndBounceTone, min(0.3, _e.v / 3000) / 0.3, rv());
			sfx(sndBounceNoise);
			if (_e.v > 500){ puffFx(_e.x, _e.y + 16, 3); }
		break;
		case "bump": sfx(sndBump); break;
		case "nope":
			sfx(sndNope);
			toast = { txt: "Only popcorn goes in the bucket!", t: 1.8 };
			shake = 5;
		break;
		case "fall": sfx(sndFall); break;
		case "win":
			sfx(sndWin);
			winFx(lv.bucket);
			shake = 10;
			ini_open("pop.ini");
			ini_write_real("pop", "level", min(li + 1, array_length(LEVELS) - 1));
			ini_close();
		break;
	}
}
events = [];
#endregion

#region FX
//spoor achter een kettingpop
if (p.popped) && (p.lvl > 0) && (!p.ground) && (!won) && (random(1) < 0.6){
	addFx({ k: "puff", x: p.x + random_range(-6, 6), y: p.y + random_range(-6, 6), max: 0.35, size: 3 + p.lvl * 2, trail: true });
}

for (var i = array_length(fx) - 1; i >= 0; i--){
	var _f = fx[i];
	_f.life += _dt;
	_f.vy += _f.grav * _dt;
	_f.x += _f.vx * _dt;
	_f.y += _f.vy * _dt;
	_f.rot += _f.vr * _dt;
	if (_f.k == "puff"){ _f.vx *= 0.9; _f.vy *= 0.9; }
	if (_f.life >= _f.max){ array_delete(fx, i, 1); }
}

shake *= power(0.0015, _dt);
flash = max(0, flash - _dt * 7);

if (!is_undefined(toast)){
	toast.t -= _dt;
	if (toast.t <= 0){ toast = undefined; }
}
#endregion

#region INPUT (menu)
if (keyboard_check_pressed(ord("R"))){ restart(); }
if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)) && (won) && (winT > 0.8){ nextLevel(); }

if (mPressed){
	var _mx = roomMouseX(), _my = roomMouseY();
	if (point_distance(_mx, _my, 500, 46) < 34){
		restart();
	}else{
		var _clicked = false;
		for (var i = 0; i < array_length(LEVELS); i++){
			if (abs(_mx - levelDotX(i)) < 6) && (abs(_my - 82) < 16){ li = i; restart(); _clicked = true; break; }
		}
		if (!_clicked){
			if (won){
				if (winT > 0.8){ nextLevel(); }
			}else if (canFlick()) && (handState != "flick"){
				//begin met richten
				aiming = true;
				aimSX = _mx;
				aimSY = _my;
				aimPower = 0;
			}
		}
	}
}
#endregion
