// Kleine helpers voor de browser-versie van Pop (alleen gebruikt in HTML5).

var __popMouseX = 0, __popMouseY = 0, __popListening = false;
var __popDown = false, __popPressCount = 0, __popReleaseCount = 0;

function __popCanvas() {
	return document.getElementById("canvas") || document.querySelector("canvas");
}

// Luistert naar de muis (en touch) op de hele pagina, niet alleen op het canvas.
// Met pointer capture komt het loslaten ook binnen als de muis buiten het canvas,
// buiten de browser of op de taakbalk is.
function __popInit() {
	if (__popListening) return;
	__popListening = true;
	var pos = function (e) { __popMouseX = e.clientX; __popMouseY = e.clientY; };
	var release = function (e) {
		pos(e);
		if (__popDown) { __popDown = false; __popReleaseCount++; }
	};
	window.addEventListener("pointermove", pos, true);
	window.addEventListener("pointerdown", function (e) {
		pos(e);
		if (e.button !== 0 && e.pointerType === "mouse") return;
		try { if (e.target && e.target.setPointerCapture) e.target.setPointerCapture(e.pointerId); } catch (err) {}
		if (!__popDown) { __popDown = true; __popPressCount++; }
	}, true);
	window.addEventListener("pointerup", release, true);
	window.addEventListener("pointercancel", release, true);
	// laatste vangnet: venster kwijt terwijl je ingedrukt houdt = loslaten
	window.addEventListener("blur", function () { if (__popDown) { __popDown = false; __popReleaseCount++; } });
	document.body.style.touchAction = "none";
}

// Hoeveel echte schermpixels er in één CSS-pixel zitten (1.5 bij 150% schaal).
function pop_get_dpr() {
	return window.devicePixelRatio || 1;
}

// Zet het canvas op een vaste CSS-grootte en positie, zodat het extra grote
// tekenvlak (CSS-grootte x devicePixelRatio) scherp op het scherm komt.
function pop_set_canvas_css(w, h, x, y) {
	__popInit();
	var c = __popCanvas();
	if (!c) return 0;
	c.style.width = w + "px";
	c.style.height = h + "px";
	c.style.position = "absolute";
	c.style.left = x + "px";
	c.style.top = y + "px";
	document.body.style.margin = "0";
	document.body.style.overflow = "hidden";
	document.body.style.background = "#160f1f";
	document.documentElement.style.background = "#160f1f";
	return 1;
}

// Muispositie als fractie van het canvas (0 = links/boven, 1 = rechts/onder).
// Mag ook buiten 0..1 liggen als de muis naast het canvas is.
function pop_mouse_u() {
	__popInit();
	var c = __popCanvas();
	if (!c) return 0;
	var r = c.getBoundingClientRect();
	return r.width > 0 ? (__popMouseX - r.left) / r.width : 0;
}
function pop_mouse_v() {
	__popInit();
	var c = __popCanvas();
	if (!c) return 0;
	var r = c.getBoundingClientRect();
	return r.height > 0 ? (__popMouseY - r.top) / r.height : 0;
}

// Knop-status: tellers, zodat GameMaker geen indruk of loslaat mist tussen twee frames.
function pop_mouse_down() { __popInit(); return __popDown ? 1 : 0; }
function pop_press_count() { __popInit(); return __popPressCount; }
function pop_release_count() { __popInit(); return __popReleaseCount; }
