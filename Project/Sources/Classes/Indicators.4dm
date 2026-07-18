/*
Indicators — activity indicators for 4D forms, spun by cs.hero.

Ported from IBAnimatable (github.com/IBAnimatable/IBAnimatable), whose indicators
come from NVActivityIndicatorView. The timings here are theirs; the mechanism is
not, because Core Animation and a 4D form do not offer the same box of parts.

THE MECHANISM. An indicator is a loop, and the engine only does one-shot tweens —
so the loop is the tween chain itself. Every element owns a list of keyframes and
a cursor; _step() plays the current frame and hands itself to .then(), which plays
the next. That is the entire runtime. The eight styles below are therefore not
code but DATA: a list of frames each.

WHAT 4D TAKES AWAY. Two of IBAnimatable's tools do not exist here:

  - no rotation. A 4D form object cannot be turned, which rules out a whole
    family outright — SquareSpin, TriangleSkewSpin, BallClipRotate, PacMan,
    SemiCircleSpin. Not ported, and not portable.
  - no opacity. There is no alpha on a form object, so a fade is interpolated
    towards the panel colour instead. It reads as a fade because the panel is a
    flat fill; on a picture or a gradient it would not.

BallSpinFadeLoader is the interesting one: the original spins by fading eight
balls in turn, not by rotating anything. Take the rotation away and it survives
intact — which is why the classic spinner is here at all.

Store the instance in Form.gallery. See Forms/Gallery/method.4dm.
*/

property transition : cs.hero.ElementTransition
property elements : Object  // name -> {frames; index; delay; home}
property running : Boolean

// The "fade" target: no alpha in 4D, so faded means "the colour of the panel behind"
property fadeColor : Integer:=0x00F7F8FA

Class constructor($transition : cs.hero.ElementTransition)

	This.transition:=$transition
	This.elements:={}
	This.running:=False

	This._buildBallPulse()
	This._buildBallPulseSync()
	This._buildBallBeat()
	This._buildBallScaleMultiple()
	This._buildLineScale()
	This._buildLineScaleParty()
	This._buildAudioEqualizer()
	This._buildBallSpinFade()

	// MARK:- [Runtime — the whole of it]
	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function start()

	If (This.running)

		return

	End if

	This.running:=True

	var $name : Text

	For each ($name; This.elements)

		This._step($name; This.elements[$name].delay)

	End for each

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function stop()

	This.running:=False
	This.transition.stop()
	This._reset()

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// Play the current frame, then let .then() play the next one. That is the loop.
Function _step($name : Text; $delay : Real)

	If (Not(This.running))

		return

	End if

	var $element : Object:=This.elements[$name]
	var $frame : Object:=$element.frames[$element.index]

	$element.index:=($element.index+1)%$element.frames.length

	var $animation : cs.hero.ElementAnimation:=This.transition.animate($name)\
		.to($frame.to)\
		.duration($frame.duration)\
		.delay($delay)\
		.easing($frame.easing)\
		.then(Formula(Form.gallery._step($1.target; 0)))

	$animation.colorMode:="hsv"
	$animation.start()

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function _reset()

	var $name : Text

	For each ($name; This.elements)

		This.elements[$name].home.apply($name)
		This.elements[$name].index:=0

	End for each

	// MARK:- [Building blocks]
	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function _add($name : Text; $frames : Collection; $delay : Real)

	This.elements[$name]:={\
		frames: $frames; \
		index: 0; \
		delay: $delay; \
		home: cs.hero.ElementState.new($name)\
		}

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
/*
Scale about the centre, the way a CALayer transform does.

$colors is {fg; bg}, or Null to leave the colour alone. Null is a trap on a frame
that CLOSES a fade: leaving the colour alone means the keyframe inherits whatever
the object shows right now — the faded colour — so it would fade once and stay
faded forever. A frame that undoes a fade must say so: pass _inkOf($name).
*/
Function _scaled($name : Text; $fx : Real; $fy : Real; $colors : Object; $duration : Real; $easing : Text) : Object

	var $home : cs.hero.ElementState:=cs.hero.ElementState.new($name)
	var $cx : Real:=($home.left+$home.right)/2
	var $cy : Real:=($home.top+$home.bottom)/2
	var $w : Real:=$home.width*$fx
	var $h : Real:=$home.height*$fy

	var $to : Object:={left: $cx-($w/2); top: $cy-($h/2); width: $w; height: $h}

	If ($colors#Null)

		$to.foregroundColor:=$colors.fg
		$to.backgroundColor:=$colors.bg

	End if

	return {to: $to; duration: $duration; easing: $easing}

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// The object's own colours, as designed in the form: what a fade has to come back to
Function _inkOf($name : Text) : Object

	var $home : cs.hero.ElementState:=cs.hero.ElementState.new($name)

	return {fg: $home.foregroundColor; bg: $home.backgroundColor}

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// Faded: outline and fill both become the panel behind
Function _faded() : Object

	return {fg: This.fadeColor; bg: This.fadeColor}

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// Scale vertically but keep the bottom edge nailed down — an equaliser bar grows
	// from its base, it does not float
Function _scaledFromBottom($name : Text; $fy : Real; $duration : Real; $easing : Text) : Object

	var $home : cs.hero.ElementState:=cs.hero.ElementState.new($name)
	var $h : Real:=$home.height*$fy

	return {to: {left: $home.left; top: $home.bottom-$h; width: $home.width; height: $h}; \
		duration: $duration; easing: $easing}

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
Function _movedBy($name : Text; $dy : Real; $duration : Real; $easing : Text) : Object

	var $home : cs.hero.ElementState:=cs.hero.ElementState.new($name)

	return {to: {left: $home.left; top: $home.top+$dy; width: $home.width; height: $home.height}; \
		duration: $duration; easing: $easing}

	// MARK:- [The eight styles — data, not code]
	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// scale 1 -> 0.3 -> 1 over 750 ms, keyTimes [0, .3, 1], starts 120 ms apart
Function _buildBallPulse()

	var $i : Integer

	For ($i; 1; 3)

		var $n : Text:="ballPulse_"+String($i)

		This._add($n; [\
			This._scaled($n; 0.3; 0.3; Null; 225; "easeInOutCubic"); \
			This._scaled($n; 1; 1; Null; 525; "easeInOutCubic")\
			]; $i*120)

	End for

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// translationY 0 -> +d -> -d -> 0 over 600 ms, starts 70 ms apart
Function _buildBallPulseSync()

	var $i : Integer

	For ($i; 1; 3)

		var $n : Text:="ballPulseSync_"+String($i)

		This._add($n; [\
			This._movedBy($n; 11; 200; "easeInOutCubic"); \
			This._movedBy($n; -11; 200; "easeInOutCubic"); \
			This._movedBy($n; 0; 200; "easeInOutCubic")\
			]; $i*70)

	End for

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// scale 1 -> 0.75 -> 1 with a fade, 700 ms; the outer two beat against the middle
Function _buildBallBeat()

	var $delays : Collection:=[350; 0; 350]
	var $i : Integer

	For ($i; 1; 3)

		var $n : Text:="ballBeat_"+String($i)

		This._add($n; [\
			This._scaled($n; 0.75; 0.75; This._faded(); 350; "easeInOutCubic"); \
			This._scaled($n; 1; 1; This._inkOf($n); 350; "easeInOutCubic")\
			]; $delays[$i-1])

	End for

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// Three rings growing out of one point and fading, 1 s apart by a third
Function _buildBallScaleMultiple()

	var $i : Integer

	For ($i; 1; 3)

		var $n : Text:="ballScaleMultiple_"+String($i)

		This._add($n; [\
			This._scaled($n; 0.05; 0.05; This._inkOf($n); 1; "linear"); \
			This._scaled($n; 3.2; 3.2; This._faded(); 1000; "easeOutQuad")\
			]; ($i-1)*330)

	End for

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// scaleY 1 -> 0.4 -> 1 over 1 s, starts 100 ms apart
Function _buildLineScale()

	var $i : Integer

	For ($i; 1; 5)

		var $n : Text:="lineScale_"+String($i)

		This._add($n; [\
			This._scaled($n; 1; 0.4; Null; 500; "easeInOutCubic"); \
			This._scaled($n; 1; 1; Null; 500; "easeInOutCubic")\
			]; $i*100)

	End for

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// The party: same move, but every bar keeps its own tempo. The engine times each
	// tween on its own clock, so they drift apart and never resynchronise.
Function _buildLineScaleParty()

	var $durations : Collection:=[1260; 430; 1010; 730]
	var $delays : Collection:=[770; 290; 280; 740]
	var $i : Integer

	For ($i; 1; 4)

		var $n : Text:="lineScaleParty_"+String($i)
		var $half : Real:=$durations[$i-1]/2

		This._add($n; [\
			This._scaled($n; 1; 0.5; Null; $half; "easeInOutCubic"); \
			This._scaled($n; 1; 1; Null; $half; "easeInOutCubic")\
			]; $delays[$i-1])

	End for

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// Bars rooted at the bottom, each on its own tempo and height
Function _buildAudioEqualizer()

	var $lows : Collection:=[0.2; 0.5; 0.3; 0.6; 0.25]
	var $durations : Collection:=[420; 300; 500; 360; 460]
	var $i : Integer

	For ($i; 1; 5)

		var $n : Text:="audioEqualizer_"+String($i)

		This._add($n; [\
			This._scaledFromBottom($n; $lows[$i-1]; $durations[$i-1]; "easeInOutQuad"); \
			This._scaledFromBottom($n; 1; $durations[$i-1]; "easeInOutQuad")\
			]; $i*60)

	End for

	// === === === === === === === === === === === === === === === === === === === === === === === === === ===
	// The classic spinner — and the one that survives 4D intact, because the original
	// never rotated anything: it fades eight balls in turn around a circle. Take the
	// rotation away and there is nothing to take.
Function _buildBallSpinFade()

	var $i : Integer

	For ($i; 1; 8)

		var $n : Text:="ballSpinFade_"+String($i)

		This._add($n; [\
			This._scaled($n; 0.4; 0.4; This._faded(); 500; "easeInOutCubic"); \
			This._scaled($n; 1; 1; This._inkOf($n); 500; "easeInOutCubic")\
			]; ($i-1)*120)

	End for
