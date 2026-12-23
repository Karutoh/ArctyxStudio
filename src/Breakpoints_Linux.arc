/* Gutter line breakpoints (UI markers; path + line). */
#include "Libc.arc"

Namespace ehs
{
	Namespace Breakpoints
	{
		Const UInt_64 MAX = 64
		Const UInt_64 PATH_CAP = 256

		Vector<Str_8> g_paths
		Vector<UInt_64> g_lines
		UInt_64 g_n = 0
		Char_8 g_empty[1]

		Char_8 *PathSlot(UInt_64 i)
		{
			If (i >= g_paths.Size())
			{
				g_empty[0] = 0
				Return g_empty
			}
			Str_8 *slots = g_paths
			Char_8 *p = slots[i]
			Return p
		}

		UInt_64 PathEq(Char_8 *a, Char_8 *b)
		{
			UInt_64 i = 0
			While (i < PATH_CAP)
			{
				UInt_64 ca = a[i]
				ca = ca & 255
				UInt_64 cb = b[i]
				cb = cb & 255
				If (ca != cb)
					Return 0
				If (ca == 0)
					Return 1
				++i
			}
			Return 1
		}

		UInt_64 Find(Char_8 *path, UInt_64 line)
		{
			If (path == 0)
				Return MAX
			If (path[0] == 0)
				Return MAX
			If (line == 0)
				Return MAX
			UInt_64 i = 0
			While (i < g_n)
			{
				UInt_64 *lines = g_lines
				If (lines[i] == line)
				{
					If (PathEq(PathSlot(i), path) != 0)
						Return i
				}
				++i
			}
			Return MAX
		}

		UInt_64 Has(Char_8 *path, UInt_64 line)
		{
			If (Find(path, line) < MAX)
				Return 1
			Return 0
		}

		/* Add without toggle. Returns 1 if added, 0 if already present, MAX on failure. */
		UInt_64 Add(Char_8 *path, UInt_64 line)
		{
			If (path == 0)
				Return MAX
			If (path[0] == 0)
				Return MAX
			If (line == 0)
				Return MAX
			If (Find(path, line) < MAX)
				Return 0
			If (g_n >= MAX)
				Return MAX
			Str_8 item
			item = path
			g_paths.Push(item)
			g_lines.Push(line)
			g_n = g_paths.Size()
			Return 1
		}

		/* Returns 1 if set, 0 if cleared, MAX on failure. */
		UInt_64 Toggle(Char_8 *path, UInt_64 line)
		{
			If (path == 0)
				Return MAX
			If (path[0] == 0)
				Return MAX
			If (line == 0)
				Return MAX
			UInt_64 i = Find(path, line)
			If (i < MAX)
			{
				g_paths.Erase(i)
				g_lines.Erase(i)
				g_n = g_paths.Size()
				Return 0
			}
			Return Add(path, line)
		}

		Void ClearAll()
		{
			g_paths.Clear()
			g_lines.Clear()
			g_n = 0
			Return
		}

		UInt_64 Count()
		{
			Return g_n
		}

		Char_8 *PathAt(UInt_64 i)
		{
			If (i >= g_n)
				Return 0
			Return PathSlot(i)
		}

		UInt_64 LineAt(UInt_64 i)
		{
			If (i >= g_n)
				Return 0
			UInt_64 *lines = g_lines
			Return lines[i]
		}
	}
}
