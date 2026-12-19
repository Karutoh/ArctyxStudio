/* Modifier state filled by the Cocoa window helper. */
#include "Libc.arc"

Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_shift()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_ctrl()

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
			Return arctx_mac_ctrl()
		}

		UInt_64 ShiftDown()
		{
			Return arctx_mac_shift()
		}

		UInt_64 Ready()
		{
			Return 1
		}
	}
}
