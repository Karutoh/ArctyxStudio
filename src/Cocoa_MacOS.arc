/* Cocoa window, software framebuffer, and dialogs through the Objective-C runtime. */
#include "Libc.arc"

Extern "/usr/lib/libobjc.A.dylib" UInt_64 objc_getClass(Char_8 *name)
Extern "/usr/lib/libobjc.A.dylib" UInt_64 sel_registerName(Char_8 *name)
Extern "/usr/lib/libobjc.A.dylib" UInt_64 objc_msgSend(UInt_64 a0, UInt_64 a1, UInt_64 a2, UInt_64 a3, UInt_64 a4, UInt_64 a5, UInt_64 a6, UInt_64 a7)
Extern "/usr/lib/libobjc.A.dylib" UInt_64 objc_allocateClassPair(UInt_64 superCls, Char_8 *name, UInt_64 extra)
Extern "/usr/lib/libobjc.A.dylib" Void objc_registerClassPair(UInt_64 cls)
Extern "/usr/lib/libobjc.A.dylib" UInt_64 class_addMethod(UInt_64 cls, UInt_64 sel, UInt_64 imp, Char_8 *types)
Extern "/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics" UInt_64 CGColorSpaceCreateDeviceRGB()
Extern "/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics" Void CGColorSpaceRelease(UInt_64 cs)
Extern "/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics" UInt_64 CGDataProviderCreateWithData(UInt_64 info, UInt_64 data, UInt_64 size, UInt_64 releaseCb)
Extern "/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics" Void CGDataProviderRelease(UInt_64 provider)
Extern "/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics" UInt_64 CGImageCreate(UInt_64 w, UInt_64 h, UInt_64 bpc, UInt_64 bpp, UInt_64 bpr, UInt_64 cs, UInt_64 info, UInt_64 provider, UInt_64 decode, UInt_64 interp, UInt_64 intent)
Extern "/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics" Void CGImageRelease(UInt_64 img)

Namespace ehs
{
	Namespace Cocoa
	{
		UInt_64 g_ready = 0
		UInt_64 g_app = 0
		UInt_64 g_window = 0
		UInt_64 g_view = 0
		UInt_64 g_delegate = 0
		UInt_64 g_classed = 0
		UInt_64 g_pixels = 0
		UInt_64 g_width = 960
		UInt_64 g_height = 600
		UInt_64 g_running = 0
		UInt_64 g_mx = 0
		UInt_64 g_my = 0
		UInt_64 g_inside = 0
		UInt_64 g_buttons = 0
		UInt_64 g_click = 0
		UInt_64 g_dbl = 0
		UInt_64 g_wd = 0
		UInt_64 g_wu = 0
		UInt_64 g_wr = 0
		UInt_64 g_wl = 0
		UInt_64 g_key_sym[32]
		UInt_64 g_key_utf[32]
		UInt_64 g_key_n = 0
		UInt_64 g_last_utf = 0
		UInt_64 g_shift = 0
		UInt_64 g_ctrl = 0
		UInt_64 g_maximized = 0
		UInt_64 g_pool = 0

		UInt_64 Sel(Char_8 *name)
		{
			Return sel_registerName(name)
		}

		UInt_64 Cls(Char_8 *name)
		{
			Return objc_getClass(name)
		}

		UInt_64 Msg0(UInt_64 obj, Char_8 *sel)
		{
			if (obj == 0)
				Return 0
			Return objc_msgSend(obj, Sel(sel), 0, 0, 0, 0, 0, 0)
		}

		UInt_64 Msg1(UInt_64 obj, Char_8 *sel, UInt_64 a)
		{
			if (obj == 0)
				Return 0
			Return objc_msgSend(obj, Sel(sel), a, 0, 0, 0, 0, 0)
		}

		UInt_64 Msg2(UInt_64 obj, Char_8 *sel, UInt_64 a, UInt_64 b)
		{
			if (obj == 0)
				Return 0
			Return objc_msgSend(obj, Sel(sel), a, b, 0, 0, 0, 0)
		}

		UInt_64 Msg3(UInt_64 obj, Char_8 *sel, UInt_64 a, UInt_64 b, UInt_64 c)
		{
			if (obj == 0)
				Return 0
			Return objc_msgSend(obj, Sel(sel), a, b, c, 0, 0, 0)
		}

		UInt_64 Msg4(UInt_64 obj, Char_8 *sel, UInt_64 a, UInt_64 b, UInt_64 c, UInt_64 d)
		{
			if (obj == 0)
				Return 0
			Return objc_msgSend(obj, Sel(sel), a, b, c, d, 0, 0)
		}

		UInt_64 Cls0(Char_8 *cls, Char_8 *sel)
		{
			Return Msg0(Cls(cls), sel)
		}

		UInt_64 Cls1(Char_8 *cls, Char_8 *sel, UInt_64 a)
		{
			Return Msg1(Cls(cls), sel, a)
		}

		UInt_64 NSStr(Char_8 *s)
		{
			if (s == 0)
				Return 0
			Char_8 cls[] = "NSString"
			Char_8 sel[] = "stringWithUTF8String:"
			Return Cls1(cls, sel, s)
		}

		UInt_64 Utf8(UInt_64 ns)
		{
			Char_8 sel[] = "UTF8String"
			Return Msg0(ns, sel)
		}

		UInt_64 BoolByte(UInt_64 v)
		{
			if (v != 0)
				Return 1
			Return 0
		}

		UInt_64 PrepInv(UInt_64 target, Char_8 *selName)
		{
			if (target == 0)
				Return 0
			Char_8 ms[] = "methodSignatureForSelector:"
			UInt_64 sel = Sel(selName)
			UInt_64 sig = Msg1(target, ms, sel)
			if (sig == 0)
				Return 0
			Char_8 icls[] = "NSInvocation"
			Char_8 isel[] = "invocationWithMethodSignature:"
			UInt_64 inv = Cls1(icls, isel, sig)
			if (inv == 0)
				Return 0
			Char_8 st[] = "setTarget:"
			Msg1(inv, st, target)
			Char_8 ss[] = "setSelector:"
			Msg1(inv, ss, sel)
			Return inv
		}

		Void InvSet(UInt_64 inv, UInt_64 idx, UInt_64 ptr)
		{
			Char_8 sel[] = "setArgument:atIndex:"
			Msg2(inv, sel, ptr, idx)
			Return
		}

		Void InvGo(UInt_64 inv)
		{
			Char_8 sel[] = "invoke"
			Msg0(inv, sel)
			Return
		}

		UInt_64 InvRet(UInt_64 inv)
		{
			UInt_64 buf = ehs::Libc::Malloc(8)
			if (buf == 0)
				Return 0
			UInt_64 *p = (UInt_64 *)buf
			p[0] = 0
			Char_8 sel[] = "getReturnValue:"
			Msg1(inv, sel, buf)
			UInt_64 v = p[0]
			ehs::Libc::Free(buf)
			Return v
		}

		Void InvRetBuf(UInt_64 inv, UInt_64 buf)
		{
			Char_8 sel[] = "getReturnValue:"
			Msg1(inv, sel, buf)
			Return
		}

		UInt_64 F64ToU(UInt_64 bits)
		{
			if ((bits >> 63) != 0)
				Return 0
			UInt_64 exp = (bits >> 52) & 2047
			if (exp < 1023)
				Return 0
			if (exp >= 2047)
				Return 0
			UInt_64 mant = bits & 4503599627370495
			mant = mant | 4503599627370496
			UInt_64 shift = exp - 1023
			if (shift >= 52)
				Return mant << (shift - 52)
			Return mant >> (52 - shift)
		}

		UInt_64 UToF64(UInt_64 v)
		{
			if (v == 0)
				Return 0
			UInt_64 hi = 0
			UInt_64 t = v
			While (t > 1)
			{
				t = t >> 1
				++hi
			}
			UInt_64 exp = 1023 + hi
			UInt_64 mant = 0
			if (hi <= 52)
			{
				mant = v << (52 - hi)
				mant = mant & 4503599627370495
			}
			else
			{
				mant = v >> (hi - 52)
				mant = mant & 4503599627370495
			}
			Return (exp << 52) | mant
		}

		Void StoreF64(UInt_64 dst, UInt_64 bits)
		{
			UInt_64 *p = (UInt_64 *)dst
			p[0] = bits
			Return
		}

		UInt_64 LoadU64(UInt_64 src)
		{
			UInt_64 *p = (UInt_64 *)src
			Return p[0]
		}

		UInt_64 LoadF64U(UInt_64 src)
		{
			Return F64ToU(LoadU64(src))
		}

		UInt_64 Ensure()
		{
			if (g_ready != 0)
				Return 1
			Char_8 appkit[] = "/System/Library/Frameworks/AppKit.framework/AppKit"
			Char_8 found[] = "/System/Library/Frameworks/Foundation.framework/Foundation"
			if (ehs::Libc::DlOpen(found, ehs::Libc::RTLD_NOW) == 0)
				Return 0
			if (ehs::Libc::DlOpen(appkit, ehs::Libc::RTLD_NOW) == 0)
				Return 0
			g_ready = 1
			Return 1
		}

		Void PushPool()
		{
			Char_8 cls[] = "NSAutoreleasePool"
			UInt_64 pool = Msg0(Cls0(cls, "alloc"), "init")
			g_pool = pool
			Return
		}

		Void PopPool()
		{
			if (g_pool != 0)
				Msg0(g_pool, "drain")
			g_pool = 0
			Return
		}

		UInt_64 ScreenVisible(UInt_64 outRect)
		{
			Char_8 scls[] = "NSScreen"
			UInt_64 screen = Cls0(scls, "mainScreen")
			if (screen == 0)
				Return 0
			Char_8 sel[] = "visibleFrame"
			UInt_64 inv = PrepInv(screen, sel)
			if (inv == 0)
				Return 0
			InvGo(inv)
			InvRetBuf(inv, outRect)
			Return 1
		}

		UInt_64 ViewBounds(UInt_64 outRect)
		{
			if (g_view == 0)
				Return 0
			Char_8 sel[] = "bounds"
			UInt_64 inv = PrepInv(g_view, sel)
			if (inv == 0)
				Return 0
			InvGo(inv)
			InvRetBuf(inv, outRect)
			Return 1
		}

		Void ResizePixels()
		{
			UInt_64 rect = ehs::Libc::Malloc(32)
			if (rect == 0)
				Return
			if (ViewBounds(rect) == 0)
			{
				ehs::Libc::Free(rect)
				Return
			}
			UInt_64 w = LoadF64U(rect + 16)
			UInt_64 h = LoadF64U(rect + 24)
			ehs::Libc::Free(rect)
			if (w < 1)
				w = 1
			if (h < 1)
				h = 1
			if (g_pixels != 0)
			{
				if (w == g_width)
				{
					if (h == g_height)
						Return
				}
			}
			UInt_64 npx = calloc(w * h, 4)
			if (npx == 0)
				Return
			if (g_pixels != 0)
				free(g_pixels)
			g_pixels = npx
			g_width = w
			g_height = h
			Return
		}

		UInt_64 MapKey(UInt_64 code)
		{
			if (code == 51)
				Return 65288
			if (code == 48)
				Return 65289
			if (code == 36)
				Return 65293
			if (code == 53)
				Return 65307
			if (code == 123)
				Return 65361
			if (code == 126)
				Return 65362
			if (code == 124)
				Return 65363
			if (code == 125)
				Return 65364
			if (code == 116)
				Return 65365
			if (code == 121)
				Return 65366
			if (code == 115)
				Return 65360
			if (code == 119)
				Return 65367
			if (code == 117)
				Return 65535
			if (code == 99)
				Return 65472
			Return 0
		}

		Void NoteMods(UInt_64 ev)
		{
			UInt_64 m = Msg0(ev, "modifierFlags")
			g_shift = 0
			if ((m & 131072) != 0)
				g_shift = 1
			g_ctrl = 0
			if ((m & 262144) != 0)
				g_ctrl = 1
			if ((m & 1048576) != 0)
				g_ctrl = 1
			Return
		}

		UInt_64 ImpYes(UInt_64 self, UInt_64 cmd)
		{
			Return 1
		}

		UInt_64 ImpClose(UInt_64 self, UInt_64 cmd, UInt_64 win)
		{
			g_running = 0
			Return 1
		}

		Void ImpResize(UInt_64 self, UInt_64 cmd, UInt_64 note)
		{
			ResizePixels()
			Return
		}

		UInt_64 AddImp(UInt_64 cls, Char_8 *selName, UInt_64 imp, Char_8 *types)
		{
			if (cls == 0)
				Return 0
			Return class_addMethod(cls, Sel(selName), imp, types)
		}

		UInt_64 RegisterClasses()
		{
			if (g_classed != 0)
				Return 1
			Char_8 vname[] = "ArctyxStudioView"
			Char_8 dname[] = "ArctyxStudioDelegate"
			if (Cls(vname) == 0)
			{
				Char_8 vbase[] = "NSView"
				UInt_64 vc = objc_allocateClassPair(Cls(vbase), vname, 0)
				if (vc == 0)
					Return 0
				Char_8 yesTy[] = "c@:"
				Char_8 flipSel[] = "isFlipped"
				Char_8 firstSel[] = "acceptsFirstResponder"
				UInt_64 yesImp = FnAddr(ImpYes)
				AddImp(vc, flipSel, yesImp, yesTy)
				AddImp(vc, firstSel, yesImp, yesTy)
				objc_registerClassPair(vc)
			}
			if (Cls(dname) == 0)
			{
				Char_8 dbase[] = "NSObject"
				UInt_64 dc = objc_allocateClassPair(Cls(dbase), dname, 0)
				if (dc == 0)
					Return 0
				Char_8 closeTy[] = "c@:@"
				Char_8 resizeTy[] = "v@:@"
				Char_8 closeSel[] = "windowShouldClose:"
				Char_8 resizeSel[] = "windowDidResize:"
				UInt_64 closeImp = FnAddr(ImpClose)
				UInt_64 resizeImp = FnAddr(ImpResize)
				AddImp(dc, closeSel, closeImp, closeTy)
				AddImp(dc, resizeSel, resizeImp, resizeTy)
				objc_registerClassPair(dc)
			}
			g_classed = 1
			Return 1
		}

		Void NoteMouse(UInt_64 ev)
		{
			UInt_64 pt = ehs::Libc::Malloc(16)
			UInt_64 nilv = ehs::Libc::Malloc(8)
			if (pt == 0)
			{
				if (nilv != 0)
					ehs::Libc::Free(nilv)
				Return
			}
			if (nilv != 0)
			{
				UInt_64 *np = (UInt_64 *)nilv
				np[0] = 0
			}
			Char_8 sel[] = "locationInWindow"
			UInt_64 inv = PrepInv(ev, sel)
			if (inv != 0)
			{
				InvGo(inv)
				InvRetBuf(inv, pt)
				if (g_view != 0)
				{
					if (nilv != 0)
					{
						Char_8 csel[] = "convertPoint:fromView:"
						UInt_64 cinv = PrepInv(g_view, csel)
						if (cinv != 0)
						{
							InvSet(cinv, 2, pt)
							InvSet(cinv, 3, nilv)
							InvGo(cinv)
							InvRetBuf(cinv, pt)
						}
					}
				}
				g_mx = LoadF64U(pt)
				g_my = LoadF64U(pt + 8)
				g_inside = 1
			}
			ehs::Libc::Free(pt)
			if (nilv != 0)
				ehs::Libc::Free(nilv)
			Return
		}

		Void PushKey(UInt_64 ev)
		{
			NoteMods(ev)
			UInt_64 code = Msg0(ev, "keyCode")
			UInt_64 chars = Msg0(ev, "charactersIgnoringModifiers")
			UInt_64 utf = 0
			if (chars != 0)
			{
				if (Msg0(chars, "length") > 0)
					utf = Msg1(chars, "characterAtIndex:", 0)
			}
			UInt_64 sym = MapKey(code)
			if (sym == 0)
				sym = utf
			if (sym >= 65)
			{
				if (sym <= 90)
					sym = sym + 32
			}
			if (g_key_n < 32)
			{
				g_key_sym[g_key_n] = sym
				if (utf >= 32)
				{
					if (utf < 127)
						g_key_utf[g_key_n] = utf
					else
						g_key_utf[g_key_n] = 0
				}
				else
					g_key_utf[g_key_n] = 0
				++g_key_n
			}
			Return
		}

		Void HandleEvent(UInt_64 ev)
		{
			if (ev == 0)
				Return
			UInt_64 ty = Msg0(ev, "type")
			if (ty == 1)
			{
				NoteMouse(ev)
				g_buttons = g_buttons | 1
				if (Msg0(ev, "clickCount") >= 2)
					g_dbl = 1
				else
					g_click = 1
			}
			elif (ty == 2)
			{
				NoteMouse(ev)
				g_buttons = g_buttons & 18446744073709551614
			}
			elif (ty == 3)
			{
				NoteMouse(ev)
				g_buttons = g_buttons | 2
				g_click = 1
			}
			elif (ty == 4)
			{
				NoteMouse(ev)
				g_buttons = g_buttons & 18446744073709551613
			}
			elif (ty == 5)
				NoteMouse(ev)
			elif (ty == 6)
				NoteMouse(ev)
			elif (ty == 7)
				NoteMouse(ev)
			elif (ty == 8)
				g_inside = 1
			elif (ty == 9)
				g_inside = 0
			elif (ty == 10)
				PushKey(ev)
			elif (ty == 12)
				NoteMods(ev)
			elif (ty == 22)
			{
				UInt_64 dyb = ehs::Libc::Malloc(8)
				UInt_64 dxb = ehs::Libc::Malloc(8)
				if (dyb != 0)
				{
					if (dxb != 0)
					{
						UInt_64 invy = PrepInv(ev, "scrollingDeltaY")
						UInt_64 invx = PrepInv(ev, "scrollingDeltaX")
						if (invy != 0)
						{
							InvGo(invy)
							InvRetBuf(invy, dyb)
						}
						if (invx != 0)
						{
							InvGo(invx)
							InvRetBuf(invx, dxb)
						}
						UInt_64 dy = LoadU64(dyb)
						UInt_64 dx = LoadU64(dxb)
						/* Compare IEEE doubles by sign and a small magnitude. */
						if ((dy >> 63) == 0)
						{
							if (F64ToU(dy) == 0)
							{
								if (dy > 4591870180066957722)
									++g_wu
							}
							else
								++g_wu
						}
						else
						{
							UInt_64 mag = dy & 9223372036854775807
							if (F64ToU(mag) == 0)
							{
								if (mag > 4591870180066957722)
									++g_wd
							}
							else
								++g_wd
						}
						if ((dx >> 63) == 0)
						{
							if (F64ToU(dx) == 0)
							{
								if (dx > 4591870180066957722)
									++g_wr
							}
							else
								++g_wr
						}
						else
						{
							UInt_64 magx = dx & 9223372036854775807
							if (F64ToU(magx) == 0)
							{
								if (magx > 4591870180066957722)
									++g_wl
							}
							else
								++g_wl
						}
					}
					ehs::Libc::Free(dxb)
				}
				if (dyb != 0)
					ehs::Libc::Free(dyb)
			}
			Return
		}

		UInt_64 CopyPath(UInt_64 ns, Char_8 *dst, UInt_64 cap)
		{
			if (ns == 0)
				Return 1
			if (dst == 0)
				Return 1
			if (cap == 0)
				Return 1
			UInt_64 u = Utf8(ns)
			if (u == 0)
				Return 1
			Char_8 *src = (Char_8 *)u
			UInt_64 i = 0
			While (i + 1 < cap)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				dst[i] = ch
				if (ch == 0)
					Return 0
				++i
			}
			dst[cap - 1] = 0
			Return 0
		}

		UInt_64 Open(Char_8 *title, UInt_64 w, UInt_64 h)
		{
			if (Ensure() == 0)
				Return 1
			if (RegisterClasses() == 0)
				Return 1
			PushPool()
			Char_8 acls[] = "NSApplication"
			g_app = Cls0(acls, "sharedApplication")
			Msg1(g_app, "setActivationPolicy:", 0)
			if (w != 0)
				g_width = w
			if (h != 0)
				g_height = h
			g_pixels = calloc(g_width * g_height, 4)
			if (g_pixels == 0)
			{
				PopPool()
				Return 1
			}
			UInt_64 vis = ehs::Libc::Malloc(32)
			UInt_64 rect = ehs::Libc::Malloc(32)
			if (vis == 0)
			{
				PopPool()
				Return 1
			}
			if (rect == 0)
			{
				ehs::Libc::Free(vis)
				PopPool()
				Return 1
			}
			UInt_64 vx = 0
			UInt_64 vy = 0
			UInt_64 vw = 1440
			UInt_64 vh = 900
			if (ScreenVisible(vis) != 0)
			{
				vx = LoadF64U(vis)
				vy = LoadF64U(vis + 8)
				vw = LoadF64U(vis + 16)
				vh = LoadF64U(vis + 24)
			}
			UInt_64 x = vx
			UInt_64 y = vy
			if (vw > g_width)
				x = vx + (vw - g_width) / 2
			if (vh > g_height)
				y = vy + (vh - g_height) / 2
			StoreF64(rect, UToF64(x))
			StoreF64(rect + 8, UToF64(y))
			StoreF64(rect + 16, UToF64(g_width))
			StoreF64(rect + 24, UToF64(g_height))
			Char_8 wcls[] = "NSWindow"
			UInt_64 win = Cls0(wcls, "alloc")
			UInt_64 style = ehs::Libc::Malloc(8)
			UInt_64 backing = ehs::Libc::Malloc(8)
			UInt_64 defer = ehs::Libc::Malloc(8)
			if (style != 0)
			{
				UInt_64 *sp = (UInt_64 *)style
				sp[0] = 15
			}
			if (backing != 0)
			{
				UInt_64 *bp = (UInt_64 *)backing
				bp[0] = 2
			}
			if (defer != 0)
			{
				Char_8 *dp = (Char_8 *)defer
				dp[0] = 0
			}
			Char_8 isel[] = "initWithContentRect:styleMask:backing:defer:"
			UInt_64 inv = PrepInv(win, isel)
			if (inv != 0)
			{
				InvSet(inv, 2, rect)
				InvSet(inv, 3, style)
				InvSet(inv, 4, backing)
				InvSet(inv, 5, defer)
				InvGo(inv)
				g_window = InvRet(inv)
			}
			if (style != 0)
				ehs::Libc::Free(style)
			if (backing != 0)
				ehs::Libc::Free(backing)
			if (defer != 0)
				ehs::Libc::Free(defer)
			ehs::Libc::Free(vis)
			ehs::Libc::Free(rect)
			if (g_window == 0)
			{
				PopPool()
				Return 1
			}
			UInt_64 t = NSStr(title)
			if (t == 0)
			{
				Char_8 def[] = "Arctyx Studio"
				t = NSStr(def)
			}
			Msg1(g_window, "setTitle:", t)
			UInt_64 frame = ehs::Libc::Malloc(32)
			if (frame != 0)
			{
				StoreF64(frame, 0)
				StoreF64(frame + 8, 0)
				StoreF64(frame + 16, UToF64(g_width))
				StoreF64(frame + 24, UToF64(g_height))
				Char_8 vcls[] = "ArctyxStudioView"
				UInt_64 view = Cls0(vcls, "alloc")
				Char_8 fsel[] = "initWithFrame:"
				UInt_64 vinv = PrepInv(view, fsel)
				if (vinv != 0)
				{
					InvSet(vinv, 2, frame)
					InvGo(vinv)
					g_view = InvRet(vinv)
				}
				ehs::Libc::Free(frame)
			}
			if (g_view == 0)
				g_view = Msg0(g_window, "contentView")
			else
			{
				Msg1(g_window, "setContentView:", g_view)
				Msg1(g_view, "setAutoresizingMask:", 18)
			}
			Char_8 dcls[] = "ArctyxStudioDelegate"
			g_delegate = Msg0(Cls0(dcls, "alloc"), "init")
			if (g_delegate != 0)
				Msg1(g_window, "setDelegate:", g_delegate)
			Msg1(g_window, "setAcceptsMouseMovedEvents:", 1)
			Msg1(g_window, "makeKeyAndOrderFront:", 0)
			Msg1(g_window, "makeFirstResponder:", g_view)
			Msg1(g_app, "activateIgnoringOtherApps:", 1)
			Msg0(g_app, "finishLaunching")
			g_running = 1
			g_maximized = 0
			PopPool()
			Return 0
		}

		Void Close()
		{
			g_running = 0
			if (g_window != 0)
				Msg0(g_window, "close")
			g_window = 0
			g_view = 0
			if (g_pixels != 0)
				free(g_pixels)
			g_pixels = 0
			Return
		}

		UInt_64 Pump(UInt_64 timeoutMs)
		{
			if (g_running == 0)
				Return 0
			if (Ensure() == 0)
				Return 0
			PushPool()
			Char_8 dcls[] = "NSDate"
			UInt_64 until = Cls0(dcls, "distantPast")
			if (timeoutMs != 0)
			{
				UInt_64 secBuf = ehs::Libc::Malloc(8)
				if (secBuf != 0)
				{
					Float_64 sec = timeoutMs
					sec = sec / 1000.0
					Float_64 *fp = (Float_64 *)secBuf
					fp[0] = sec
					Char_8 nsel[] = "dateWithTimeIntervalSinceNow:"
					UInt_64 inv = PrepInv(Cls(dcls), nsel)
					if (inv != 0)
					{
						InvSet(inv, 2, secBuf)
						InvGo(inv)
						until = InvRet(inv)
					}
					ehs::Libc::Free(secBuf)
				}
			}
			Char_8 mode[] = "kCFRunLoopDefaultMode"
			UInt_64 modeStr = NSStr(mode)
			UInt_64 first = 1
			While (1)
			{
				UInt_64 mask = 18446744073709551615
				UInt_64 deq = 1
				Char_8 nsel[] = "nextEventMatchingMask:untilDate:inMode:dequeue:"
				UInt_64 ev = Msg4(g_app, nsel, mask, until, modeStr, deq)
				if (ev == 0)
					Break
				HandleEvent(ev)
				UInt_64 ty = Msg0(ev, "type")
				if (ty != 10)
				{
					if (ty != 11)
					{
						if (ty != 12)
							Msg1(g_app, "sendEvent:", ev)
					}
				}
				until = Cls0(dcls, "date")
				first = 0
			}
			Msg0(g_app, "updateWindows")
			if (g_window != 0)
			{
				if (BoolByte(Msg0(g_window, "isVisible")) == 0)
					g_running = 0
			}
			ResizePixels()
			if (Msg0(g_window, "isZoomed") != 0)
				g_maximized = 1
			else
				g_maximized = 0
			PopPool()
			if (g_running == 0)
				Return 0
			Return 1
		}

		UInt_64 Pixels()
		{
			Return g_pixels
		}

		UInt_64 Width()
		{
			Return g_width
		}

		UInt_64 Height()
		{
			Return g_height
		}

		UInt_64 ScreenW()
		{
			if (Ensure() == 0)
				Return 1440
			UInt_64 vis = ehs::Libc::Malloc(32)
			if (vis == 0)
				Return 1440
			UInt_64 w = 1440
			if (ScreenVisible(vis) != 0)
				w = LoadF64U(vis + 16)
			ehs::Libc::Free(vis)
			if (w == 0)
				Return 1440
			Return w
		}

		UInt_64 ScreenH()
		{
			if (Ensure() == 0)
				Return 900
			UInt_64 vis = ehs::Libc::Malloc(32)
			if (vis == 0)
				Return 900
			UInt_64 h = 900
			if (ScreenVisible(vis) != 0)
				h = LoadF64U(vis + 24)
			ehs::Libc::Free(vis)
			if (h == 0)
				Return 900
			Return h
		}

		UInt_64 MouseX()
		{
			Return g_mx
		}

		UInt_64 MouseY()
		{
			Return g_my
		}

		UInt_64 MouseInside()
		{
			Return g_inside
		}

		UInt_64 MouseButtons()
		{
			Return g_buttons
		}

		UInt_64 TakeClick()
		{
			UInt_64 v = g_click
			g_click = 0
			Return v
		}

		UInt_64 TakeDbl()
		{
			UInt_64 v = g_dbl
			g_dbl = 0
			Return v
		}

		UInt_64 TakeWd()
		{
			UInt_64 v = g_wd
			g_wd = 0
			Return v
		}

		UInt_64 TakeWu()
		{
			UInt_64 v = g_wu
			g_wu = 0
			Return v
		}

		UInt_64 TakeWr()
		{
			UInt_64 v = g_wr
			g_wr = 0
			Return v
		}

		UInt_64 TakeWl()
		{
			UInt_64 v = g_wl
			g_wl = 0
			Return v
		}

		UInt_64 TakeKey()
		{
			if (g_key_n == 0)
				Return 0
			UInt_64 sym = g_key_sym[0]
			g_last_utf = g_key_utf[0]
			UInt_64 i = 1
			While (i < g_key_n)
			{
				g_key_sym[i - 1] = g_key_sym[i]
				g_key_utf[i - 1] = g_key_utf[i]
				++i
			}
			--g_key_n
			Return sym
		}

		UInt_64 KeyUtf()
		{
			Return g_last_utf
		}

		UInt_64 Shift()
		{
			Return g_shift
		}

		UInt_64 Ctrl()
		{
			Return g_ctrl
		}

		Void Present()
		{
			if (g_view == 0)
				Return
			if (g_pixels == 0)
				Return
			if (g_width == 0)
				Return
			if (g_height == 0)
				Return
			PushPool()
			UInt_64 cs = CGColorSpaceCreateDeviceRGB()
			UInt_64 stride = g_width * 4
			UInt_64 bytes = stride * g_height
			UInt_64 prov = CGDataProviderCreateWithData(0, g_pixels, bytes, 0)
			/* kCGImageAlphaNoneSkipFirst | kCGBitmapByteOrder32Little */
			UInt_64 info = 6 | 8192
			UInt_64 img = 0
			if (prov != 0)
			{
				if (cs != 0)
					img = CGImageCreate(g_width, g_height, 8, 32, stride, cs, info, prov, 0, 0, 0)
			}
			Char_8 icls[] = "NSImage"
			UInt_64 nsimg = Cls0(icls, "alloc")
			if (nsimg != 0)
			{
				if (img != 0)
				{
					UInt_64 size = ehs::Libc::Malloc(16)
					if (size != 0)
					{
						StoreF64(size, 0)
						StoreF64(size + 8, 0)
						UInt_64 imgSlot = ehs::Libc::Malloc(8)
						if (imgSlot != 0)
						{
							UInt_64 *ip = (UInt_64 *)imgSlot
							ip[0] = img
							Char_8 isel[] = "initWithCGImage:size:"
							UInt_64 inv = PrepInv(nsimg, isel)
							if (inv != 0)
							{
								InvSet(inv, 2, imgSlot)
								InvSet(inv, 3, size)
								InvGo(inv)
								nsimg = InvRet(inv)
							}
							ehs::Libc::Free(imgSlot)
						}
						ehs::Libc::Free(size)
					}
				}
				Msg0(g_view, "lockFocus")
				UInt_64 bounds = ehs::Libc::Malloc(32)
				UInt_64 zero = ehs::Libc::Malloc(32)
				UInt_64 frac = ehs::Libc::Malloc(8)
				UInt_64 op = ehs::Libc::Malloc(8)
				if (bounds != 0)
				{
					if (zero != 0)
					{
						ViewBounds(bounds)
						StoreF64(zero, 0)
						StoreF64(zero + 8, 0)
						StoreF64(zero + 16, 0)
						StoreF64(zero + 24, 0)
						if (op != 0)
						{
							UInt_64 *opp = (UInt_64 *)op
							opp[0] = 2
						}
						if (frac != 0)
						{
							Float_64 *ff = (Float_64 *)frac
							ff[0] = 1.0
						}
						UInt_64 respect = ehs::Libc::Malloc(8)
						UInt_64 hints = ehs::Libc::Malloc(8)
						if (respect != 0)
						{
							UInt_64 *rp = (UInt_64 *)respect
							rp[0] = 1
						}
						if (hints != 0)
						{
							UInt_64 *hp = (UInt_64 *)hints
							hp[0] = 0
						}
						Char_8 dsel[] = "drawInRect:fromRect:operation:fraction:respectFlipped:hints:"
						UInt_64 dinv = PrepInv(nsimg, dsel)
						if (dinv != 0)
						{
							InvSet(dinv, 2, bounds)
							InvSet(dinv, 3, zero)
							InvSet(dinv, 4, op)
							InvSet(dinv, 5, frac)
							if (respect != 0)
								InvSet(dinv, 6, respect)
							if (hints != 0)
								InvSet(dinv, 7, hints)
							InvGo(dinv)
						}
						if (respect != 0)
							ehs::Libc::Free(respect)
						if (hints != 0)
							ehs::Libc::Free(hints)
					}
				}
				if (bounds != 0)
					ehs::Libc::Free(bounds)
				if (zero != 0)
					ehs::Libc::Free(zero)
				if (frac != 0)
					ehs::Libc::Free(frac)
				if (op != 0)
					ehs::Libc::Free(op)
				Msg0(g_view, "unlockFocus")
			}
			if (img != 0)
				CGImageRelease(img)
			if (prov != 0)
				CGDataProviderRelease(prov)
			if (cs != 0)
				CGColorSpaceRelease(cs)
			PopPool()
			Return
		}

		Void Minimize()
		{
			Msg1(g_window, "miniaturize:", 0)
			Return
		}

		Void ToggleMax()
		{
			if (g_window == 0)
				Return
			Msg1(g_window, "zoom:", 0)
			if (Msg0(g_window, "isZoomed") != 0)
				g_maximized = 1
			else
				g_maximized = 0
			ResizePixels()
			Return
		}

		UInt_64 Maximized()
		{
			Return g_maximized
		}

		Void SetCursor(UInt_64 kind)
		{
			Char_8 ccls[] = "NSCursor"
			UInt_64 cur = 0
			if (kind == 2)
				cur = Cls0(ccls, "IBeamCursor")
			elif (kind == 11)
				cur = Cls0(ccls, "resizeUpDownCursor")
			elif (kind == 12)
				cur = Cls0(ccls, "resizeUpDownCursor")
			elif (kind == 14)
				cur = Cls0(ccls, "resizeLeftRightCursor")
			elif (kind == 18)
				cur = Cls0(ccls, "resizeLeftRightCursor")
			elif (kind == 15)
				cur = Cls0(ccls, "resizeLeftRightCursor")
			elif (kind == 20)
				cur = Cls0(ccls, "resizeLeftRightCursor")
			elif (kind == 16)
				cur = Cls0(ccls, "resizeUpDownCursor")
			elif (kind == 19)
				cur = Cls0(ccls, "resizeUpDownCursor")
			else
				cur = Cls0(ccls, "arrowCursor")
			Msg0(cur, "set")
			Return
		}

		UInt_64 Pick(Char_8 *title, Char_8 *dst, UInt_64 cap, UInt_64 folders)
		{
			if (Ensure() == 0)
				Return 1
			PushPool()
			Char_8 pcls[] = "NSOpenPanel"
			UInt_64 panel = Cls0(pcls, "openPanel")
			if (folders != 0)
			{
				Msg1(panel, "setCanChooseFiles:", 0)
				Msg1(panel, "setCanChooseDirectories:", 1)
			}
			else
			{
				Msg1(panel, "setCanChooseFiles:", 1)
				Msg1(panel, "setCanChooseDirectories:", 0)
			}
			Msg1(panel, "setAllowsMultipleSelection:", 0)
			if (title != 0)
				Msg1(panel, "setTitle:", NSStr(title))
			UInt_64 rc = Msg0(panel, "runModal")
			if (rc != 1)
			{
				PopPool()
				Return 1
			}
			UInt_64 urls = Msg0(panel, "URLs")
			UInt_64 url = Msg0(urls, "firstObject")
			UInt_64 path = Msg0(url, "path")
			UInt_64 out = CopyPath(path, dst, cap)
			PopPool()
			Return out
		}

		UInt_64 Note(Char_8 *title, Char_8 *text)
		{
			if (Ensure() == 0)
				Return 1
			PushPool()
			Char_8 acls[] = "NSAlert"
			UInt_64 alert = Msg0(Cls0(acls, "alloc"), "init")
			if (title != 0)
				Msg1(alert, "setMessageText:", NSStr(title))
			else
			{
				Char_8 def[] = "Arctyx Studio"
				Msg1(alert, "setMessageText:", NSStr(def))
			}
			if (text != 0)
				Msg1(alert, "setInformativeText:", NSStr(text))
			Char_8 ok[] = "OK"
			Msg1(alert, "addButtonWithTitle:", NSStr(ok))
			Msg0(alert, "runModal")
			PopPool()
			Return 0
		}

		UInt_64 Ask(Char_8 *title, Char_8 *initial, Char_8 *dst, UInt_64 cap)
		{
			if (Ensure() == 0)
				Return 1
			PushPool()
			Char_8 acls[] = "NSAlert"
			UInt_64 alert = Msg0(Cls0(acls, "alloc"), "init")
			if (title != 0)
				Msg1(alert, "setMessageText:", NSStr(title))
			else
			{
				Char_8 def[] = "Name"
				Msg1(alert, "setMessageText:", NSStr(def))
			}
			Char_8 ok[] = "OK"
			Char_8 cancel[] = "Cancel"
			Msg1(alert, "addButtonWithTitle:", NSStr(ok))
			Msg1(alert, "addButtonWithTitle:", NSStr(cancel))
			UInt_64 rect = ehs::Libc::Malloc(32)
			UInt_64 field = 0
			if (rect != 0)
			{
				StoreF64(rect, 0)
				StoreF64(rect + 8, 0)
				StoreF64(rect + 16, UToF64(420))
				StoreF64(rect + 24, UToF64(24))
				Char_8 fcls[] = "NSTextField"
				field = Cls0(fcls, "alloc")
				Char_8 fsel[] = "initWithFrame:"
				UInt_64 inv = PrepInv(field, fsel)
				if (inv != 0)
				{
					InvSet(inv, 2, rect)
					InvGo(inv)
					field = InvRet(inv)
				}
				ehs::Libc::Free(rect)
			}
			if (field != 0)
			{
				if (initial != 0)
					Msg1(field, "setStringValue:", NSStr(initial))
				Msg1(alert, "setAccessoryView:", field)
			}
			UInt_64 rc = Msg0(alert, "runModal")
			UInt_64 out = 1
			if (rc == 1000)
			{
				if (field != 0)
					out = CopyPath(Msg0(field, "stringValue"), dst, cap)
			}
			PopPool()
			Return out
		}
	}
}
