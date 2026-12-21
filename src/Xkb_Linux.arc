/* libxkbcommon — keymap + UTF-32 from wl_keyboard keycodes. */
#include "Libc.arc"

Extern "libxkbcommon.so.0" UInt_64 xkb_context_new(UInt_64 flags)
Extern "libxkbcommon.so.0" Void xkb_context_unref(UInt_64 ctx)
Extern "libxkbcommon.so.0" UInt_64 xkb_keymap_new_from_string(UInt_64 ctx, Char_8 *str, UInt_64 format, UInt_64 flags)
Extern "libxkbcommon.so.0" Void xkb_keymap_unref(UInt_64 keymap)
Extern "libxkbcommon.so.0" UInt_64 xkb_state_new(UInt_64 keymap)
Extern "libxkbcommon.so.0" Void xkb_state_unref(UInt_64 state)
Extern "libxkbcommon.so.0" UInt_64 xkb_state_update_key(UInt_64 state, UInt_64 key, UInt_64 direction)
Extern "libxkbcommon.so.0" UInt_64 xkb_state_key_get_one_sym(UInt_64 state, UInt_64 key)
Extern "libxkbcommon.so.0" UInt_64 xkb_state_key_get_utf32(UInt_64 state, UInt_64 key)
Extern "libxkbcommon.so.0" UInt_64 xkb_state_mod_name_is_active(UInt_64 state, Char_8 *name, UInt_64 type)

Namespace ehs
{
	Namespace Xkb
	{
		UInt_64 XKB_KEYMAP_FORMAT_TEXT_V1 = 1
		UInt_64 XKB_KEY_UP = 0
		UInt_64 XKB_KEY_DOWN = 1
		UInt_64 XKB_STATE_MODS_EFFECTIVE = 8

		UInt_64 g_ctx = 0
		UInt_64 g_keymap = 0
		UInt_64 g_state = 0
		UInt_64 g_last_sym = 0
		UInt_64 g_last_utf = 0

		UInt_64 EnsureCtx()
		{
			If (g_ctx != 0)
				Return 0
			g_ctx = xkb_context_new(0)
			If (g_ctx == 0)
				Return 1
			Return 0
		}

		Void LoadKeymapFd(UInt_64 format, UInt_64 fd, UInt_64 size)
		{
			If (format != XKB_KEYMAP_FORMAT_TEXT_V1)
			{
				close(fd)
				Return
			}
			If (EnsureCtx() != 0)
			{
				close(fd)
				Return
			}
			/* MAP_PRIVATE = 2 */
			UInt_64 map = mmap(0, size, ehs::Libc::PROT_READ, 2, fd, 0)
			close(fd)
			UInt_64 fail = ehs::Libc::MAP_FAILED
			If (map == fail)
				Return
			If (g_state != 0)
			{
				xkb_state_unref(g_state)
				g_state = 0
			}
			If (g_keymap != 0)
			{
				xkb_keymap_unref(g_keymap)
				g_keymap = 0
			}
			g_keymap = xkb_keymap_new_from_string(g_ctx, map, XKB_KEYMAP_FORMAT_TEXT_V1, 0)
			munmap(map, size)
			If (g_keymap == 0)
				Return
			g_state = xkb_state_new(g_keymap)
			Return
		}

		/* Evdev keycode from Wayland + pressed(1)/released(0). Returns utf32 (0 if none). */
		UInt_64 FeedKey(UInt_64 evdevKey, UInt_64 pressed)
		{
			g_last_sym = 0
			g_last_utf = 0
			If (g_state == 0)
				Return 0
			UInt_64 code = evdevKey + 8
			If (pressed != 0)
			{
				xkb_state_update_key(g_state, code, XKB_KEY_DOWN)
				g_last_sym = xkb_state_key_get_one_sym(g_state, code)
				g_last_utf = xkb_state_key_get_utf32(g_state, code)
				Return g_last_utf
			}
			xkb_state_update_key(g_state, code, XKB_KEY_UP)
			Return 0
		}

		UInt_64 LastSym()
		{
			Return g_last_sym
		}

		UInt_64 LastUtf()
		{
			Return g_last_utf
		}

		UInt_64 CtrlDown()
		{
			If (g_state == 0)
				Return 0
			Char_8 n[] = "Control"
			Return xkb_state_mod_name_is_active(g_state, n, XKB_STATE_MODS_EFFECTIVE)
		}

		UInt_64 ShiftDown()
		{
			If (g_state == 0)
				Return 0
			Char_8 n[] = "Shift"
			Return xkb_state_mod_name_is_active(g_state, n, XKB_STATE_MODS_EFFECTIVE)
		}

		UInt_64 Ready()
		{
			If (g_state == 0)
				Return 0
			Return 1
		}
	}
}
