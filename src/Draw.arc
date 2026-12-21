/* Framebuffer primitives (XRGB8888). */
#include "Libc.arc"
#include "Window.arc"
#include "FontData.arc"

Namespace ehs
{
	Namespace Draw
	{
		UInt_64 g_draw_color = 4280163870
		/* Optional pixel clip — used for horizontally scrolled editor text. */
		UInt_64 g_clip_on = 0
		UInt_64 g_clip_x0 = 0
		UInt_64 g_clip_y0 = 0
		UInt_64 g_clip_x1 = 0
		UInt_64 g_clip_y1 = 0

		UInt_64 Load()
		{
			Return ehs::FontData::Load()
		}

		Void SetClip(UInt_64 x0, UInt_64 y0, UInt_64 x1, UInt_64 y1)
		{
			g_clip_on = 1
			g_clip_x0 = x0
			g_clip_y0 = y0
			g_clip_x1 = x1
			g_clip_y1 = y1
			Return
		}

		Void ClearClip()
		{
			g_clip_on = 0
			Return
		}

		Void SetBrush(UInt_64 c)
		{
			g_draw_color = c
			Return
		}

		UInt_64 GetBrush()
		{
			Return g_draw_color
		}

		UInt_64 GetPixel(UInt_64 x, UInt_64 y)
		{
			UInt_64 w = ehs::Window::Width()
			UInt_64 h = ehs::Window::Height()
			If (x >= w)
				Return 0
			If (y >= h)
				Return 0
			UInt_64 px = ehs::Window::Pixels()
			If (px == 0)
				Return 0
			UInt_64 pix = y * w
			pix = pix + x
			UInt_64 word = pix / 2
			UInt_64 *p = (UInt_64 *)px
			UInt_64 cur = p[word]
			UInt_64 odd = pix & 1
			If (odd == 0)
			{
				UInt_64 lo = cur & 4294967295
				Return lo
			}
			UInt_64 hi = cur >> 32
			Return hi
		}

		Void PutPixel(UInt_64 x, UInt_64 y, UInt_64 color)
		{
			UInt_64 w = ehs::Window::Width()
			UInt_64 h = ehs::Window::Height()
			If (x >= w)
				Return
			If (y >= h)
				Return
			If (g_clip_on != 0)
			{
				If (x < g_clip_x0)
					Return
				If (y < g_clip_y0)
					Return
				If (x >= g_clip_x1)
					Return
				If (y >= g_clip_y1)
					Return
			}
			UInt_64 px = ehs::Window::Pixels()
			If (px == 0)
				Return
			UInt_64 pix = y * w
			pix = pix + x
			UInt_64 word = pix / 2
			UInt_64 *p = (UInt_64 *)px
			UInt_64 cur = p[word]
			UInt_64 c = color & 4294967295
			UInt_64 odd = pix & 1
			If (odd == 0)
			{
				UInt_64 hi = cur >> 32
				hi = hi << 32
				p[word] = hi | c
			}
			Else
			{
				UInt_64 lo = cur & 4294967295
				UInt_64 hi2 = c << 32
				p[word] = lo | hi2
			}
			Return
		}

		/* Blend XRGB `color` over dst with coverage 0..255. */
		UInt_64 Blend(UInt_64 dst, UInt_64 color, UInt_64 a)
		{
			a = a & 255
			If (a >= 255)
				Return color
			If (a == 0)
				Return dst
			UInt_64 dr = dst >> 16
			dr = dr & 255
			UInt_64 dg = dst >> 8
			dg = dg & 255
			UInt_64 db = dst & 255
			UInt_64 sr = color >> 16
			sr = sr & 255
			UInt_64 sg = color >> 8
			sg = sg & 255
			UInt_64 sb = color & 255
			UInt_64 ia = 255 - a
			UInt_64 r = sr * a
			r = r + dr * ia
			r = r / 255
			UInt_64 g = sg * a
			g = g + dg * ia
			g = g / 255
			UInt_64 b = sb * a
			b = b + db * ia
			b = b / 255
			UInt_64 out = 4278190080
			out = out | (r << 16)
			out = out | (g << 8)
			out = out | b
			Return out
		}

		Void PutCover(UInt_64 x, UInt_64 y, UInt_64 color, UInt_64 a)
		{
			a = a & 255
			If (a == 0)
				Return
			If (a >= 255)
			{
				PutPixel(x, y, color)
				Return
			}
			UInt_64 dst = GetPixel(x, y)
			PutPixel(x, y, Blend(dst, color, a))
			Return
		}

		Void Clear(UInt_64 color)
		{
			UInt_64 w = ehs::Window::Width()
			UInt_64 h = ehs::Window::Height()
			UInt_64 px = ehs::Window::Pixels()
			If (px == 0)
				Return
			UInt_64 c = color & 4294967295
			UInt_64 hi = c << 32
			UInt_64 packed = c | hi
			UInt_64 words = w * h
			words = words / 2
			UInt_64 *p64 = (UInt_64 *)px
			For (UInt_64 i = 0; i < words; ++i)
			{
				p64[i] = packed
			}
			Return
		}

		Void FillRect(UInt_64 x, UInt_64 y, UInt_64 rw, UInt_64 rh, UInt_64 color)
		{
			UInt_64 winW = ehs::Window::Width()
			UInt_64 winH = ehs::Window::Height()
			If (rw == 0 || rh == 0)
				Return
			If (x >= winW)
				Return
			If (y >= winH)
				Return
			UInt_64 x1 = x + rw
			UInt_64 y1 = y + rh
			If (x1 > winW)
				x1 = winW
			If (y1 > winH)
				y1 = winH
			UInt_64 px = ehs::Window::Pixels()
			If (px == 0)
				Return
			UInt_64 c = color & 4294967295
			UInt_64 packed = c | (c << 32)
			UInt_64 *p64 = (UInt_64 *)px
			For (UInt_64 yy = y; yy < y1; ++yy)
			{
				UInt_64 row = yy * winW
				UInt_64 xx = x
				If ((xx & 1) != 0)
				{
					If (xx < x1)
					{
						PutPixel(xx, yy, c)
						++xx
					}
				}
				While (xx + 1 < x1)
				{
					UInt_64 word = (row + xx) / 2
					p64[word] = packed
					xx = xx + 2
				}
				If (xx < x1)
					PutPixel(xx, yy, c)
			}
			Return
		}

		Void HLine(UInt_64 x, UInt_64 y, UInt_64 len, UInt_64 color)
		{
			FillRect(x, y, len, 1, color)
			Return
		}

		Void VLine(UInt_64 x, UInt_64 y, UInt_64 len, UInt_64 color)
		{
			FillRect(x, y, 1, len, color)
			Return
		}

		Void PlotHit(UInt_64 x, UInt_64 y, UInt_64 color, UInt_64 hit)
		{
			If (hit == 0)
				Return
			PutPixel(x, y, color)
			Return
		}

		/* Hack Regular baked grayscale (12×26 cells, alpha coverage). */
		Const UInt_64 GLYPH_ADVANCE = 12
		Const UInt_64 GLYPH_H = 26

		Void DrawGlyph(UInt_64 x, UInt_64 y, UInt_64 ch)
		{
			UInt_64 color = GetBrush()
			UInt_64 ready = ehs::FontData::IsReady()
			If (ready == 0)
				Return
			UInt_64 gp = ehs::FontData::GlyphPtr(ch)
			If (gp == 0)
				Return
			Char_8 *glyph = (Char_8 *)gp
			UInt_64 cw = ehs::FontData::CELL_W
			UInt_64 chh = ehs::FontData::CELL_H
			For (UInt_64 row = 0; row < chh; ++row)
			{
				UInt_64 rowOff = row * cw
				For (UInt_64 col = 0; col < cw; ++col)
				{
					UInt_64 a = glyph[rowOff + col]
					a = a & 255
					If (a != 0)
						PutCover(x + col, y + row, color, a)
				}
			}
			Return
		}

		Void DrawText(UInt_64 x, UInt_64 y, Char_8 *s)
		{
			If (s == 0)
				Return
			UInt_64 cx = x
			UInt_64 adv = GLYPH_ADVANCE
			For (UInt_64 i = 0; 1; ++i)
			{
				UInt_64 ch = s[i]
				ch = ch & 255
				If (ch == 0)
					Break
				DrawGlyph(cx, y, ch)
				cx = cx + adv
			}
			Return
		}

		/* Draw glyph columns col0..CELL_W-1 starting at x. */
		Void DrawGlyphCols(UInt_64 x, UInt_64 y, UInt_64 ch, UInt_64 col0)
		{
			UInt_64 color = GetBrush()
			UInt_64 ready = ehs::FontData::IsReady()
			If (ready == 0)
				Return
			UInt_64 gp = ehs::FontData::GlyphPtr(ch)
			If (gp == 0)
				Return
			Char_8 *glyph = (Char_8 *)gp
			UInt_64 cw = ehs::FontData::CELL_W
			UInt_64 chh = ehs::FontData::CELL_H
			If (col0 >= cw)
				Return
			For (UInt_64 row = 0; row < chh; ++row)
			{
				UInt_64 rowOff = row * cw
				UInt_64 col = col0
				While (col < cw)
				{
					UInt_64 a = glyph[rowOff + col]
					a = a & 255
					If (a != 0)
						PutCover(x + (col - col0), y + row, color, a)
					++col
				}
			}
			Return
		}

		/* Draw `s` at unscrolled originX, shifted left by hscroll pixels.
		   Clip must already cover the viewport so a partial leading glyph
		   can sit on the left edge. */
		Void DrawTextHScroll(UInt_64 originX, UInt_64 y, Char_8 *s, UInt_64 hscroll)
		{
			If (s == 0)
				Return
			UInt_64 adv = GLYPH_ADVANCE
			UInt_64 clipL = 0
			If (g_clip_on != 0)
				clipL = g_clip_x0
			For (UInt_64 i = 0; 1; ++i)
			{
				UInt_64 ch = s[i]
				ch = ch & 255
				If (ch == 0)
					Break
				UInt_64 base = originX + i * adv
				If (base >= hscroll)
				{
					DrawGlyph(base - hscroll, y, ch)
				}
				Else
				{
					UInt_64 missing = hscroll - base
					UInt_64 need = clipL + missing
					If (need < adv)
						DrawGlyphCols(clipL, y, ch, need)
				}
			}
			Return
		}
	}
}
