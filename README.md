# ActivityIndicator

**Activity indicators for 4D forms.** Eight of them, ported from [IBAnimatable](https://github.com/IBAnimatable/IBAnimatable) (whose indicators come from [NVActivityIndicatorView](https://github.com/ninjaprox/NVActivityIndicatorView)).

Built on [Hero](https://github.com/mesopelagique/Hero) (`cs.hero`).

https://github.com/user-attachments/assets/1e597932-884d-47e0-83c0-81aa2d4df51a

## Run it

Open the project — `On Startup` opens the gallery, and all eight loop at once. **Stop** parks them back at rest.

## An indicator is a loop; the engine only does one-shot tweens

So the loop *is* the tween chain. Every element owns a list of keyframes and a cursor; `_step()` plays the current frame and hands itself to `.then()`, which plays the next one:

```4d
Function _step($name : Text; $delay : Real)
	var $element:=This.elements[$name]
	var $frame:=$element.frames[$element.index]
	$element.index:=($element.index+1)%$element.frames.length

	This.transition.animate($name)\
		.to($frame.to)\
		.duration($frame.duration)\
		.delay($delay)\
		.easing($frame.easing)\
		.then(Formula(Form.gallery._step($1.target; 0)))\
		.start()
```

That is the entire runtime — eleven lines. The eight styles are therefore not code but **data**: a list of frames each. Adding a ninth means writing a list, not a function.

The initial stagger is just `.delay()` on the first frame; because the loop never restarts from scratch, the offset survives forever.

## What 4D takes away

Two of IBAnimatable's tools do not exist here, and they cost real styles:

- **No rotation.** A 4D form object cannot be turned. That rules out a whole family outright — `SquareSpin`, `TriangleSkewSpin`, `BallClipRotate`, `PacMan`, `SemiCircleSpin`. Not ported, and not portable.
- **No opacity.** There is no alpha on a form object, so a fade is interpolated **towards the panel colour** instead. It reads as a fade because the panel is a flat fill; over a picture or a gradient it would not.

`BallSpinFadeLoader` is the happy accident. The classic spinner looks like it rotates, but the original never rotates anything — it fades eight balls in turn around a circle. Take rotation away and there is nothing to take: it survives intact.

## The styles

| Style | What moves | Notes |
|---|---|---|
| `BallPulse` | scale, staggered 120 ms | 1 → 0.3 → 1 over 750 ms |
| `BallPulseSync` | vertical position | 0 → +δ → −δ → 0 over 600 ms |
| `BallBeat` | scale + fade | the outer two beat against the middle |
| `BallScaleMultiple` | scale + fade | three rings out of one point |
| `LineScale` | height, staggered 100 ms | 1 → 0.4 → 1 over 1 s |
| `LineScaleParty` | height | each bar keeps its own tempo, so they drift and never resynchronise |
| `AudioEqualizer` | height, rooted at the bottom | bars grow from their base, they do not float |
| `BallSpinFadeLoader` | scale + fade around a circle | the classic spinner |

Timings are IBAnimatable's. The mechanism is not — Core Animation and a 4D form do not offer the same box of parts.

## The trap worth knowing

A keyframe that says nothing about colour inherits **whatever the object shows right now**. On a frame that *closes* a fade that is a bug, not a shortcut: the ball fades once and stays faded forever, because its "back to normal" keyframe faithfully targets the faded colour it currently has. A frame that undoes a fade has to say so:

```4d
This._scaled($n; 0.4; 0.4; This._faded();     500; "easeInOutCubic")   // out
This._scaled($n; 1;   1;   This._inkOf($n);   500; "easeInOutCubic")   // and back — explicitly
```

`_inkOf()` reads the object's colours as designed in the form, so the loop always returns to the form, not to itself.

## Performance

The gallery runs **34 elements looping at once**, which is heavier than any real use — an indicator on a real form is 3 to 8 objects. It is a showcase, not a benchmark. The timer is the engine's own: nothing here re-arms it, so when **Stop** empties the queue the engine releases it, and an idle gallery does not tick.
