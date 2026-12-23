#include "Window.arc"
#include "Ui.arc"
#include "Setup.arc"

UInt_8 Main(Const Char_8 *args)
{
	Console::WriteLn("Arctyx Studio")

	UInt_64 setupRc = ehs::Setup::Ensure()
	If (setupRc != 0)
	{
		Console::WriteLn("Arctyx path is required")
		Return 1
	}

	Char_8 title[] = "Arctyx Studio"
	UInt_64 rc = ehs::Window::Open(title, 960, 600)
	If (rc != 0)
	{
		Console::WriteLn("ehs::Window::Open failed")
		Return 1
	}

	UInt_64 uiRc = ehs::Ui::Load()
	If (uiRc != 0)
	{
		Console::WriteLn("ehs::Ui::Load failed")
		ehs::Window::Close()
		Return 1
	}

	Console::WriteLn("Edit, Build, Run - close window to exit")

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
		If (dirty == 2)
		{
			/* Paint into a new shm buffer; old frame stays attached until Present. */
			ehs::Window::BeginFrame()
			ehs::Ui::Render()
			ehs::Window::Present()
		}
		Elif (dirty == 1)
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
