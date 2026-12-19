/* Cocoa open panels and name prompts via libarctyx_mac.dylib. */
#include "Libc.arc"

Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_pick(Char_8 *title, Char_8 *dst, UInt_64 cap, UInt_64 folders)
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_ask(Char_8 *title, Char_8 *initial, Char_8 *dst, UInt_64 cap)
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_note(Char_8 *title, Char_8 *text)

Namespace ehs
{
	Namespace Dialog
	{
		UInt_64 PickProjectFile(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Open Project"
			Return arctx_mac_pick(t, dst, cap, 0)
		}

		UInt_64 PickSourceFile(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Open File"
			Return arctx_mac_pick(t, dst, cap, 0)
		}

		UInt_64 PickFolder(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Project Folder"
			Return arctx_mac_pick(t, dst, cap, 1)
		}

		UInt_64 AskName(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Project Name"
			Char_8 i[] = "MyProject"
			Return arctx_mac_ask(t, i, dst, cap)
		}

		UInt_64 AskFileName(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "New File"
			Char_8 i[] = "New.arc"
			Return arctx_mac_ask(t, i, dst, cap)
		}

		UInt_64 AskFolderName(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "New Folder"
			Char_8 i[] = "NewFolder"
			Return arctx_mac_ask(t, i, dst, cap)
		}

		UInt_64 AskArctyxPath(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Arctyx Path — type a folder or ArctyxTools path; OK with empty to browse"
			Char_8 i[] = ""
			Return arctx_mac_ask(t, i, dst, cap)
		}

		UInt_64 PickArctyxTools(Char_8 *dst, UInt_64 cap)
		{
			Char_8 t[] = "Select ArctyxTools"
			Return arctx_mac_pick(t, dst, cap, 0)
		}

		Void TellBadArctyxPath()
		{
			Char_8 t[] = "Arctyx Path"
			Char_8 m[] = "Could not find ArctyxTools and std/Heap at that path."
			arctx_mac_note(t, m)
			Return
		}
	}
}
