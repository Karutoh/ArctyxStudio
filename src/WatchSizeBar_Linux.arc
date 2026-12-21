/* Inline size field on a pointer watch row — count, size variable, or *pointer. */
Namespace ehs
{
	Namespace WatchSizeBar
	{
		UInt_64 CAP = 32
		UInt_64 g_focus = 0
		UInt_64 g_len = 0
		UInt_64 g_cur = 0
		UInt_64 g_commit = 0
		UInt_64 g_wi = 0
		Char_8 g_text[32]

		Void Clear()
		{
			g_text[0] = 0
			g_len = 0
			g_cur = 0
			Return
		}

		Void SetText(Char_8 *s)
		{
			Clear()
			If (s == 0)
				Return
			UInt_64 i = 0
			While (i + 1 < CAP)
			{
				UInt_64 ch = s[i] & 255
				If (ch == 0)
					Break
				g_text[i] = ch
				++i
			}
			g_text[i] = 0
			g_len = i
			g_cur = i
			Return
		}

		Void Focus(UInt_64 wi)
		{
			g_focus = 1
			g_wi = wi
			g_cur = g_len
			Return
		}

		Void Blur()
		{
			g_focus = 0
			Return
		}

		UInt_64 Focused()
		{
			Return g_focus
		}

		UInt_64 Index()
		{
			Return g_wi
		}

		Void RequestCommit()
		{
			g_commit = 1
			Return
		}

		UInt_64 TakeCommit()
		{
			UInt_64 c = g_commit
			g_commit = 0
			Return c
		}

		Char_8 *Text()
		{
			Return g_text
		}

		UInt_64 Len()
		{
			Return g_len
		}

		UInt_64 Cursor()
		{
			Return g_cur
		}

		Void SetCursor(UInt_64 pos)
		{
			If (pos > g_len)
				pos = g_len
			g_cur = pos
			Return
		}

		Void InsertChar(UInt_64 ch)
		{
			ch = ch & 255
			If (ch < 32)
				Return
			If (ch >= 127)
				Return
			If (g_len + 1 >= CAP)
				Return
			UInt_64 i = g_len
			While (i > g_cur)
			{
				g_text[i] = g_text[i - 1]
				i = i - 1
			}
			g_text[g_cur] = ch
			g_len = g_len + 1
			g_cur = g_cur + 1
			g_text[g_len] = 0
			Return
		}

		Void Backspace()
		{
			If (g_cur == 0)
				Return
			UInt_64 i = g_cur - 1
			While (i + 1 < g_len)
			{
				g_text[i] = g_text[i + 1]
				++i
			}
			g_len = g_len - 1
			g_cur = g_cur - 1
			g_text[g_len] = 0
			Return
		}

		Void MoveLeft(UInt_64 extend)
		{
			If (g_cur > 0)
				g_cur = g_cur - 1
			Return
		}

		Void MoveRight(UInt_64 extend)
		{
			If (g_cur < g_len)
				g_cur = g_cur + 1
			Return
		}
	}
}
