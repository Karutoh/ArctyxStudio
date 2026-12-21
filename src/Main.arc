#include "../../../CLionProjects/Arctyx/std/Console.arc"
#include "Window.arc"
#include "Ui.arc"
#include "Setup.arc"

UInt_8 Main(const Char_8 *args)
{
	Char_8 hello[] = "Arctyx Studio"
	ehs::Console::WriteLn(hello, 13)

	UInt_64 setupRc = ehs::Setup::Ensure()
	if (setupRc != 0)
	{
		Char_8 failSetup[] = "Arctyx path is required"
		ehs::Console::WriteLn(failSetup, 23)
		Return 1
	}

	Char_8 title[] = "Arctyx Studio"
	UInt_64 rc = ehs::Window::Open(title, 960, 600)
	if (rc != 0)
	{
		Char_8 fail[] = "ehs::Window::Open failed"
		ehs::Console::WriteLn(fail, 24)
		Return 1
	}

	UInt_64 uiRc = ehs::Ui::Load()
	if (uiRc != 0)
	{
		Char_8 fail2[] = "ehs::Ui::Load failed"
		ehs::Console::WriteLn(fail2, 20)
		ehs::Window::Close()
		Return 1
	}

	Char_8 tip[] = "Edit, Build, Run - close window to exit"
	ehs::Console::WriteLn(tip, 39)

	ehs::Ui::Render()
	ehs::Window::Present()

	UInt_64 alive = 1
	While (alive != 0)
	{
		alive = ehs::Window::PumpWait(16)
		ehs::Ui::HandleInput()
		ehs::Ui::Tick()
		/* 1 = chrome strip only, 2 = full frame. Motion alone does not dirty. */
		UInt_64 dirty = ehs::Window::TakeDirty()
		if (dirty == 2)
		{
			/* Paint into a new shm buffer; old frame stays attached until Present. */
			ehs::Window::BeginFrame()
			ehs::Ui::Render()
			ehs::Window::Present()
		}
		elif (dirty == 1)
		{
			/* Chrome-only still mutates in place — small region, rare vs scroll. */
			ehs::Ui::RenderChrome()
			ehs::Ui::DrawDropdowns()
			/* MENU_H + tallest dropdown (File items / arch-target list). */
			ehs::Window::PresentRegion(0, 0, ehs::Window::Width(), 340)
		}
	}

	ehs::Window::Close()
	Return 0
}
