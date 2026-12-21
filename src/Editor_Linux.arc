/* Editor facade — pure Arctyx buffer (no libarctyx_studio.so). */
#include "Buffer.arc"

Namespace ehs
{
	Namespace Editor
	{
		UInt_64 Startup()
		{
			/* Only init the empty buffer — ehs::Ui::Load / ApplyProject opens the
			   project entry. Loading src/Main.arc here stole the editor from
			   the restored project (relative path from Studio's cwd). */
			if (ehs::Buffer::Init() != 0)
				Return 1
			ehs::Buffer::Clear()
			Char_8 empty[] = ""
			ehs::Buffer::SetPath(empty)
			Return 0
		}

		UInt_64 Load(Char_8 *path)
		{
			Return ehs::Buffer::Load(path)
		}

		UInt_64 Save()
		{
			Return ehs::Buffer::Save()
		}

		UInt_64 Len()
		{
			Return ehs::Buffer::Len()
		}

		UInt_64 Cursor()
		{
			Return ehs::Buffer::Cursor()
		}
	}
}
