cSpd = 0;
dir = 0;		//richting waar we heen willen
moveDir = 0;	//richting waar we echt heen gaan (draait smooth naar dir)

mouseStartX = -1;
mouseStartY = -1;

slowTime = 0;

#region drag / launch
	minDrag = 40;		//minimale afstand voordat een drag telt
	maxDrag = 250;		//vanaf deze afstand is het volle kracht
	minSpd = 2;			//snelheid bij een korte drag
	maxSpd = 7;			//snelheid bij een volle drag
	dragPower = 0;		//0 tot 1, hoe ver je trekt
	turnSpd = 0.05;		//hoe snel de slak bijdraait (0-1)
#endregion

#region layers (fake 3d)
	showLayers = true;	//druk op T om te wisselen tussen lagen en de oude sprite

	//losse sprites: bestaan ze nog niet, dan tekenen we tijdelijke vormen
	sprBody =	asset_get_index("sSnailBody");
	sprShell =	asset_get_index("sSnailShell2");
	sprHead =	asset_get_index("sSnailHead");

	//hoogtes: hogere lagen worden iets omhoog getekend
	shellZ = 8;
	headZ = 3;
	shadowX = 5;		//schaduw valt altijd dezelfde kant op (licht van linksboven)
	shadowY = 8;

	neckDist = 30;		//afstand van het midden naar de nek (waar het hoofd vastzit)

	//hoofd: draait sneller dan het lijf
	headDir = 0;
	headTurnSpd = 0.2;
	headMaxTurn = 45;	//hoe ver het hoofd mag draaien t.o.v. het lijf
	headStretch = 0;
	headStretchV = 0;

	//huisje: veert na bij lanceren
	shellOffX = 0;
	shellOffY = 0;
	shellVX = 0;
	shellVY = 0;

	breath = 0;

	//tijdelijke kleuren
	colBody =	make_color_rgb(176, 196, 150);
	colHead =	make_color_rgb(196, 214, 170);
	colShell =	make_color_rgb(205, 130, 70);
	colShellDark = make_color_rgb(150, 85, 45);

	//tekent een gedraaid ovaal (w = breedte-straal, l = lengte-straal in de looprichting)
	drawOval = function(_x, _y, _w, _l, _dir, _col, _alpha){
		draw_primitive_begin(pr_trianglefan);
		draw_vertex_color(_x, _y, _col, _alpha);
		for (var i = 0; i <= 24; i++){
			var _t = (i / 24) * 360;
			var _f = lengthdir_x(_l, _t);
			var _s = lengthdir_y(_w, _t);
			draw_vertex_color(_x + lengthdir_x(_f, _dir) + lengthdir_x(_s, _dir-90), _y + lengthdir_y(_f, _dir) + lengthdir_y(_s, _dir-90), _col, _alpha);
		}
		draw_primitive_end();
	}
#endregion
