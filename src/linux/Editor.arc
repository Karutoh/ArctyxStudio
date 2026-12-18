/* Editor facade — pure Arctyx buffer (no libarctyx_studio.so). */
#include "Buffer.arc"

Namespace ehs
{
	Namespace Editor
	{
		UInt_64 Startup()
		{
			/* Only init the empty buffer — Ui.Load / ApplyProject opens the
			   project entry. Loading src/Main.arc here stole the editor from
			   the restored project (relative path from Studio's cwd). */
			if (Buffer.Init() != 0)
				Return 1
			Buffer.Clear()
			Char_8 empty[] = ""
			Buffer.SetPath(empty)
			Return 0
		}

		UInt_64 Load(Char_8 *path)
		{
			Return Buffer.Load(path)
		}

		UInt_64 Save()
		{
			Return Buffer.Save()
		}

		UInt_64 Len()
		{
			Return Buffer.Len()
		}

		UInt_64 Cursor()
		{
			Return Buffer.Cursor()
		}
	}
}
