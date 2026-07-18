// Eight indicators, all looping at once. Each loop is a tween chain — see cs.Indicators.

Case of

		//______________________________________________________
	: (Form event code=On Load)

		Form.transition:=cs.hero.ElementTransition.new()
		Form.gallery:=cs.Indicators.new(Form.transition)

		Form.gallery.start()

		//______________________________________________________
	: (Form event code=On Timer)

		// No SET TIMER(1) to re-arm here, unlike the games: something is always
		// animating, so the engine keeps its own timer alive. When Stop empties the
		// queue it releases the timer, which is exactly right — an idle gallery
		// should not tick.
		Form.transition.onTimer()

		//______________________________________________________
	: (Form event code=On Clicked)

		If (FORM Event.objectName="buttonToggle")

			If (Form.gallery.running)

				Form.gallery.stop()
				OBJECT SET TITLE(*; "buttonToggle"; "Start")

			Else

				Form.gallery.start()
				OBJECT SET TITLE(*; "buttonToggle"; "Stop")

			End if

		End if

		//______________________________________________________
	: (Form event code=On Unload)

		Form.gallery.stop()
		SET TIMER(0)

		//______________________________________________________
End case
