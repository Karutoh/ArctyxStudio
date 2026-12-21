/* Modifier state filled by the Cocoa window. */
#include "Libc.arc"
#include "Cocoa.arc"

Namespace ehs
{
	Namespace Xkb
	{
		UInt_64 g_sym = 0
		UInt_64 g_utf = 0

		Void Note(UInt_64 sym, UInt_64 utf)
		{
			g_sym = sym
			g_utf = utf
			Return
		}

		UInt_64 LastSym()
		{
			Return g_sym
		}

		UInt_64 LastUtf()
		{
			Return g_utf
		}

		UInt_64 CtrlDown()
		{
			Return ehs::Cocoa::Ctrl()
		}

		UInt_64 ShiftDown()
		{
			Return ehs::Cocoa::Shift()
		}

		UInt_64 Ready()
		{
			Return 1
		}
	}
}
