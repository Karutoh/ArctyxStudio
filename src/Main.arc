#include "../../Arctyx/std/Console.arc"
#include "Window.arc"
#include "Ui.arc"
#include "Setup.arc"

UInt_8 Main(const Char_8 *args)
{
	Char_8 hello[] = "Arctyx Studio"
	Console.WriteLn(hello, 13)

	Char_8 title[] = "Arctyx Studio"
	UInt_64 rc = Window.Open(title, 960, 600)
	if (rc != 0)
	{
		Char_8 fail[] = "Window.Open failed"
		Console.WriteLn(fail, 18)
		Return 1
	}

	UInt_64 setupRc = Setup.Ensure()
	if (setupRc != 0)
	{
		Char_8 failSetup[] = "Arctyx path is required"
		Console.WriteLn(failSetup, 23)
		Window.Close()
		Return 1
	}

	UInt_64 uiRc = Ui.Load()
	if (uiRc != 0)
	{
		Char_8 fail2[] = "Ui.Load failed"
		Console.WriteLn(fail2, 14)
		Window.Close()
		Return 1
	}

	Char_8 tip[] = "Edit, Build, Run - close window to exit"
	Console.WriteLn(tip, 39)

	Ui.Render()
	Window.Present()

	UInt_64 alive = 1
	While (alive != 0)
	{
		alive = Window.PumpWait(16)
		Ui.HandleInput()
		Ui.Tick()
		/* 1 = chrome strip only, 2 = full frame. Motion alone does not dirty. */
		UInt_64 dirty = Window.TakeDirty()
		if (dirty == 2)
		{
			/* Paint into a new shm buffer; old frame stays attached until Present. */
			Window.BeginFrame()
			Ui.Render()
			Window.Present()
		}
		elif (dirty == 1)
		{
			/* Chrome-only still mutates in place — small region, rare vs scroll. */
			Ui.RenderChrome()
			Ui.DrawDropdowns()
			/* MENU_H + tallest dropdown (File items / arch-target list). */
			Window.PresentRegion(0, 0, Window.Width(), 340)
		}
	}

	Window.Close()
	Return 0
}
