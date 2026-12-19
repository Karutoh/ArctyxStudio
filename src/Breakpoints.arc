/* Gutter line breakpoints (UI markers; path + line). */
#include "Libc.arc"

Namespace ehs
{
	Namespace Breakpoints
	{
		Const UInt_64 MAX = 64
		Const UInt_64 PATH_CAP = 256

		Char_8 g_paths[16384]
		UInt_64 g_lines[64]
		UInt_64 g_n = 0

		Char_8 *PathSlot(UInt_64 i)
		{
			UInt_64 off = i * PATH_CAP
			Char_8 *base = g_paths
			Return base + off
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
				if (ca != cb)
					Return 0
				if (ca == 0)
					Return 1
				++i
			}
			Return 1
		}

		Void CopyPath(Char_8 *dst, Char_8 *src)
		{
			UInt_64 i = 0
			While (i + 1 < PATH_CAP)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				dst[i] = ch
				if (ch == 0)
					Return
				++i
			}
			dst[PATH_CAP - 1] = 0
			Return
		}

		UInt_64 Find(Char_8 *path, UInt_64 line)
		{
			if (path == 0)
				Return MAX
			if (path[0] == 0)
				Return MAX
			if (line == 0)
				Return MAX
			UInt_64 i = 0
			While (i < g_n)
			{
				if (g_lines[i] == line)
				{
					if (PathEq(PathSlot(i), path) != 0)
						Return i
				}
				++i
			}
			Return MAX
		}

		UInt_64 Has(Char_8 *path, UInt_64 line)
		{
			if (Find(path, line) < MAX)
				Return 1
			Return 0
		}

		/* Add without toggle. Returns 1 if added, 0 if already present, MAX on failure. */
		UInt_64 Add(Char_8 *path, UInt_64 line)
		{
			if (path == 0)
				Return MAX
			if (path[0] == 0)
				Return MAX
			if (line == 0)
				Return MAX
			if (Find(path, line) < MAX)
				Return 0
			if (g_n >= MAX)
				Return MAX
			UInt_64 i = g_n
			g_lines[i] = line
			CopyPath(PathSlot(i), path)
			g_n = g_n + 1
			Return 1
		}

		/* Returns 1 if set, 0 if cleared, MAX on failure. */
		UInt_64 Toggle(Char_8 *path, UInt_64 line)
		{
			if (path == 0)
				Return MAX
			if (path[0] == 0)
				Return MAX
			if (line == 0)
				Return MAX
			UInt_64 i = Find(path, line)
			if (i < MAX)
			{
				/* Remove by swapping with last. */
				UInt_64 last = g_n - 1
				if (i != last)
				{
					g_lines[i] = g_lines[last]
					CopyPath(PathSlot(i), PathSlot(last))
				}
				g_lines[last] = 0
				PathSlot(last)[0] = 0
				g_n = last
				Return 0
			}
			Return Add(path, line)
		}

		Void ClearAll()
		{
			g_n = 0
			Return
		}

		UInt_64 Count()
		{
			Return g_n
		}

		Char_8 *PathAt(UInt_64 i)
		{
			if (i >= g_n)
				Return 0
			Return PathSlot(i)
		}

		UInt_64 LineAt(UInt_64 i)
		{
			if (i >= g_n)
				Return 0
			Return g_lines[i]
		}
	}
}
