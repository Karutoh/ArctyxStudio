/* Cocoa open panels and name prompts. */
#include "Libc.arc"
#include "Cocoa.arc"

Namespace ehs
{
	Namespace Dialog
	{
		UInt_64 PickProjectFile(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Open Project"
			Return ehs::Cocoa::Pick(t, dst, cap, 0)
		}

		UInt_64 PickSourceFile(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Open File"
			Return ehs::Cocoa::Pick(t, dst, cap, 0)
		}

		UInt_64 PickLibraryFile(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Add Library"
			Return ehs::Cocoa::Pick(t, dst, cap, 0)
		}

		UInt_64 PickFolder(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Project Folder"
			Return ehs::Cocoa::Pick(t, dst, cap, 1)
		}

		UInt_64 AskName(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Project Name"
			Char_8 i[] = "MyProject"
			Return ehs::Cocoa::Ask(t, i, dst, cap)
		}

		UInt_64 AskFileName(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "New File"
			Char_8 i[] = "New.arc"
			Return ehs::Cocoa::Ask(t, i, dst, cap)
		}

		UInt_64 AskRename(Char_8 *initial, Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Rename"
			Return ehs::Cocoa::Ask(t, initial, dst, cap)
		}

		UInt_64 Confirm(Char_8 *text)
		{
			Return ehs::Cocoa::Confirm(text)
		}

		UInt_64 AskFolderName(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "New Folder"
			Char_8 i[] = "NewFolder"
			Return ehs::Cocoa::Ask(t, i, dst, cap)
		}

		UInt_64 AskArctyxPath(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Arctyx Path — type a folder or ArctyxTools path; OK with empty to browse"
			Char_8 i[] = ""
			Return ehs::Cocoa::Ask(t, i, dst, cap)
		}

		UInt_64 PickArctyxTools(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Select ArctyxTools"
			Return ehs::Cocoa::Pick(t, dst, cap, 0)
		}

		Void TellBadArctyxPath()
		{
			Char_8 t[] = "Arctyx Path"
			Char_8 m[] = "Could not find ArctyxTools and Heap at that path."
			ehs::Cocoa::Note(t, m)
			Return
		}
	}
}
