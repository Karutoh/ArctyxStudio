/* Portable DWARF 4 line reader for PE, Mach-O, and ELF. */
#include "Libc.arc"

Namespace ehs
{
	Namespace Dwarf
	{
		UInt_64 MAX_FILES = 64
		UInt_64 MAX_DIRS = 32
		UInt_64 MAX_ROWS = 8192
		UInt_64 PATH_CAP = 512
		UInt_64 MAX_FUNCS = 256
		UInt_64 MAX_LOCALS = 2048
		UInt_64 MAX_ABBREV = 64
		UInt_64 MAX_ATTR = 16
		UInt_64 MAX_TYPES = 128
		UInt_64 MAX_STRUCTS = 64
		UInt_64 MAX_MEMBERS = 512
		UInt_64 STRUCT_SLOT = 160
		UInt_64 MEMBER_SLOT = 288
		UInt_64 NAME_CAP = 128

		UInt_64 g_loaded = 0
		UInt_64 g_buf = 0
		UInt_64 g_sz = 0
		UInt_64 g_cur = 0
		UInt_64 g_lim = 0
		UInt_64 g_nrows = 0
		UInt_64 g_nfiles = 0
		UInt_64 g_ndirs = 0
		UInt_64 g_rows = 0
		UInt_64 g_files = 0
		UInt_64 g_dirs = 0
		UInt_64 g_line_off = 0
		UInt_64 g_line_sz = 0
		UInt_64 g_nfuncs = 0
		UInt_64 g_nlocals = 0
		UInt_64 g_funcs = 0
		UInt_64 g_locals = 0
		UInt_64 g_nstructs = 0
		UInt_64 g_nmembers = 0
		UInt_64 g_structs = 0
		UInt_64 g_members = 0

		UInt_64 ByteAt(UInt_64 off)
		{
			if (g_buf == 0)
				Return 0
			if (off >= g_sz)
				Return 0
			UInt_8 *b = (UInt_8 *)g_buf
			UInt_64 v = b[off]
			v = v & 255
			Return v
		}

		UInt_64 Rd16(UInt_64 off)
		{
			UInt_64 v = ByteAt(off)
			v = v | (ByteAt(off + 1) * 256)
			Return v
		}

		UInt_64 Rd32(UInt_64 off)
		{
			UInt_64 v = Rd16(off)
			v = v | (Rd16(off + 2) * 65536)
			Return v
		}

		UInt_64 Rd64(UInt_64 off)
		{
			UInt_64 v = Rd32(off)
			UInt_64 hi = Rd32(off + 4)
			v = v | (hi * 4294967296)
			Return v
		}

		UInt_64 CurOk(UInt_64 n)
		{
			if (g_cur + n > g_lim)
				Return 0
			Return 1
		}

		UInt_64 Take8()
		{
			if (CurOk(1) == 0)
				Return 0
			UInt_64 v = ByteAt(g_cur)
			g_cur = g_cur + 1
			Return v
		}

		UInt_64 Take16()
		{
			if (CurOk(2) == 0)
				Return 0
			UInt_64 v = Rd16(g_cur)
			g_cur = g_cur + 2
			Return v
		}

		UInt_64 Take32()
		{
			if (CurOk(4) == 0)
				Return 0
			UInt_64 v = Rd32(g_cur)
			g_cur = g_cur + 4
			Return v
		}

		UInt_64 Take64()
		{
			if (CurOk(8) == 0)
				Return 0
			UInt_64 v = Rd64(g_cur)
			g_cur = g_cur + 8
			Return v
		}

		UInt_64 ReadUleb()
		{
			UInt_64 r = 0
			UInt_64 s = 0
			While (g_cur < g_lim)
			{
				UInt_64 b = Take8()
				UInt_64 piece = b & 127
				UInt_64 sh = piece
				UInt_64 k = 0
				While (k < s)
				{
					sh = sh * 2
					++k
				}
				r = r | sh
				if ((b & 128) == 0)
					Return r
				s = s + 7
				if (s >= 64)
					Return r
			}
			Return r
		}

		UInt_64 ReadSleb()
		{
			UInt_64 r = 0
			UInt_64 s = 0
			UInt_64 b = 0
			While (g_cur < g_lim)
			{
				b = Take8()
				UInt_64 piece = b & 127
				UInt_64 sh = piece
				UInt_64 k = 0
				While (k < s)
				{
					sh = sh * 2
					++k
				}
				r = r | sh
				s = s + 7
				if ((b & 128) == 0)
					Break
			}
			if (s < 64)
			{
				if ((b & 64) != 0)
				{
					UInt_64 mask = 1
					UInt_64 k = 0
					While (k < s)
					{
						mask = mask * 2
						++k
					}
					mask = mask - 1
					UInt_64 inv = 0
					inv = inv - 1
					inv = inv - mask
					r = r | inv
				}
			}
			Return r
		}

		UInt_64 AddSigned(UInt_64 a, UInt_64 delta)
		{
			Return a + delta
		}

		UInt_64 Sign8(UInt_64 b)
		{
			b = b & 255
			if (b < 128)
				Return b
			UInt_64 v = b
			UInt_64 inv = 0
			inv = inv - 256
			v = v + inv
			Return v
		}

		Void CopyZ(UInt_64 dst, UInt_64 src, UInt_64 cap)
		{
			if (dst == 0)
				Return
			Char_8 *d = (Char_8 *)dst
			if (src == 0)
			{
				d[0] = 0
				Return
			}
			Char_8 *s = (Char_8 *)src
			UInt_64 i = 0
			While (i + 1 < cap)
			{
				UInt_64 ch = s[i]
				ch = ch & 255
				d[i] = ch
				if (ch == 0)
					Return
				++i
			}
			d[cap - 1] = 0
			Return
		}

		UInt_64 NameEq(UInt_64 a, UInt_64 b)
		{
			if (a == 0)
				Return 0
			if (b == 0)
				Return 0
			Char_8 *x = (Char_8 *)a
			Char_8 *y = (Char_8 *)b
			UInt_64 i = 0
			While (i < 64)
			{
				UInt_64 ca = x[i]
				ca = ca & 255
				UInt_64 cb = y[i]
				cb = cb & 255
				if (ca != cb)
					Return 0
				if (ca == 0)
					Return 1
				++i
			}
			Return 0
		}

		UInt_64 FileSlot(UInt_64 i)
		{
			Return g_files + i * PATH_CAP
		}

		UInt_64 DirSlot(UInt_64 i)
		{
			Return g_dirs + i * PATH_CAP
		}

		Void JoinPath(UInt_64 dst, UInt_64 dir, UInt_64 file)
		{
			Char_8 *d = (Char_8 *)dst
			Char_8 *f = (Char_8 *)file
			if (f[0] == 0)
			{
				d[0] = 0
				Return
			}
			UInt_64 abs = 0
			if (f[0] == 47)
				abs = 1
			if (f[0] == 92)
				abs = 1
			if (dir == 0)
				abs = 1
			else
			{
				Char_8 *dr = (Char_8 *)dir
				if (dr[0] == 0)
					abs = 1
			}
			if (abs != 0)
			{
				CopyZ(dst, file, PATH_CAP)
				Return
			}
			CopyZ(dst, dir, PATH_CAP)
			UInt_64 n = 0
			While (n + 1 < PATH_CAP)
			{
				if (d[n] == 0)
					Break
				++n
			}
			if (n != 0)
			{
				UInt_64 last = d[n - 1]
				last = last & 255
				if (last != 47)
				{
					if (last != 92)
					{
						if (n + 1 < PATH_CAP)
						{
							d[n] = 47
							++n
						}
					}
				}
			}
			UInt_64 i = 0
			While (n + 1 < PATH_CAP)
			{
				UInt_64 ch = f[i]
				ch = ch & 255
				d[n] = ch
				if (ch == 0)
					Return
				++n
				++i
			}
			d[PATH_CAP - 1] = 0
			Return
		}

		Void PushRow(UInt_64 addr, UInt_64 file, UInt_64 line)
		{
			if (g_rows == 0)
				Return
			if (g_nrows >= MAX_ROWS)
				Return
			UInt_64 *r = (UInt_64 *)g_rows
			UInt_64 base = g_nrows * 2
			r[base] = addr
			r[base + 1] = file | (line * 4294967296)
			g_nrows = g_nrows + 1
			Return
		}

		UInt_64 RowAddr(UInt_64 i)
		{
			UInt_64 *r = (UInt_64 *)g_rows
			Return r[i * 2]
		}

		UInt_64 RowFile(UInt_64 i)
		{
			UInt_64 *r = (UInt_64 *)g_rows
			UInt_64 v = r[i * 2 + 1]
			Return v & 4294967295
		}

		UInt_64 RowLine(UInt_64 i)
		{
			UInt_64 *r = (UInt_64 *)g_rows
			UInt_64 v = r[i * 2 + 1]
			Return v / 4294967296
		}

		UInt_64 PeName(UInt_64 sh, UInt_64 strtab, UInt_64 strsz, UInt_64 out, UInt_64 cap)
		{
			Char_8 *dst = (Char_8 *)out
			dst[0] = 0
			UInt_64 c0 = ByteAt(sh)
			if (c0 == 47)
			{
				UInt_64 off = 0
				UInt_64 i = 1
				While (i < 8)
				{
					UInt_64 ch = ByteAt(sh + i)
					if (ch < 48)
						Break
					if (ch > 57)
						Break
					off = off * 10 + (ch - 48)
					++i
				}
				if (strtab != 0)
				{
					if (off < strsz)
						CopyZ(out, g_buf + strtab + off, cap)
				}
				Return 0
			}
			UInt_64 n = 0
			While (n < 8)
			{
				if (n + 1 >= cap)
					Break
				UInt_64 ch = ByteAt(sh + n)
				dst[n] = ch
				if (ch == 0)
					Return 0
				++n
			}
			dst[n] = 0
			Return 0
		}

		UInt_64 FindPe(Char_8 *want, UInt_64 outOff, UInt_64 outSz)
		{
			if (g_sz < 64)
				Return 1
			if (ByteAt(0) != 77)
				Return 1
			if (ByteAt(1) != 90)
				Return 1
			UInt_64 lfanew = Rd32(60)
			if (lfanew + 24 > g_sz)
				Return 1
			if (ByteAt(lfanew) != 80)
				Return 1
			if (ByteAt(lfanew + 1) != 69)
				Return 1
			UInt_64 coff = lfanew + 4
			UInt_64 nsec = Rd16(coff + 2)
			UInt_64 symptr = Rd32(coff + 8)
			UInt_64 nsyms = Rd32(coff + 12)
			UInt_64 optsz = Rd16(coff + 16)
			UInt_64 sect = coff + 20 + optsz
			UInt_64 strtab = 0
			UInt_64 strsz = 0
			if (symptr != 0)
			{
				UInt_64 st = symptr + nsyms * 18
				if (st + 4 <= g_sz)
				{
					strtab = st
					strsz = Rd32(st)
					if (strsz < 4)
						strtab = 0
					elif (strtab + strsz > g_sz)
						strtab = 0
				}
			}
			if (sect + nsec * 40 > g_sz)
				Return 1
			UInt_64 nameBuf = ehs::Libc::Malloc(32)
			if (nameBuf == 0)
				Return 1
			UInt_64 i = 0
			While (i < nsec)
			{
				UInt_64 sh = sect + i * 40
				PeName(sh, strtab, strsz, nameBuf, 32)
				if (NameEq(nameBuf, want) != 0)
				{
					UInt_64 vsz = Rd32(sh + 8)
					UInt_64 rawsz = Rd32(sh + 16)
					UInt_64 rawptr = Rd32(sh + 20)
					UInt_64 use = rawsz
					if (vsz != 0)
					{
						if (vsz < use)
							use = vsz
					}
					ehs::Libc::Free(nameBuf)
					if (rawptr + use > g_sz)
						Return 1
					UInt_64 *oo = (UInt_64 *)outOff
					UInt_64 *os = (UInt_64 *)outSz
					oo[0] = rawptr
					os[0] = use
					Return 0
				}
				++i
			}
			ehs::Libc::Free(nameBuf)
			Return 1
		}

		UInt_64 FindMach(Char_8 *want, UInt_64 outOff, UInt_64 outSz)
		{
			if (g_sz < 32)
				Return 1
			if (Rd32(0) != 4277009103)
				Return 1
			UInt_64 ncmds = Rd32(16)
			UInt_64 off = 32
			UInt_64 alt = ehs::Libc::Malloc(32)
			if (alt == 0)
				Return 1
			Char_8 *aw = (Char_8 *)alt
			aw[0] = 0
			if (want[0] == 46)
			{
				aw[0] = 95
				aw[1] = 95
				UInt_64 n = 1
				While (n + 1 < 32)
				{
					UInt_64 ch = want[n]
					ch = ch & 255
					aw[n + 1] = ch
					if (ch == 0)
						Break
					++n
				}
				aw[31] = 0
			}
			UInt_64 nameBuf = ehs::Libc::Malloc(20)
			if (nameBuf == 0)
			{
				ehs::Libc::Free(alt)
				Return 1
			}
			UInt_64 c = 0
			While (c < ncmds)
			{
				if (off + 8 > g_sz)
					Break
				UInt_64 cmd = Rd32(off)
				UInt_64 cmdsize = Rd32(off + 4)
				if (cmdsize < 8)
					Break
				if (off + cmdsize > g_sz)
					Break
				if (cmd == 25)
				{
					if (cmdsize >= 72)
					{
						UInt_64 nsects = Rd32(off + 64)
						UInt_64 s = 0
						While (s < nsects)
						{
							UInt_64 sh = off + 72 + s * 80
							if (sh + 80 > g_sz)
								Break
							Char_8 *nm = (Char_8 *)nameBuf
							UInt_64 k = 0
							While (k < 16)
							{
								UInt_64 ch = ByteAt(sh + k)
								nm[k] = ch
								++k
							}
							nm[16] = 0
							UInt_64 hit = NameEq(nameBuf, want)
							if (hit == 0)
								hit = NameEq(nameBuf, alt)
							if (hit != 0)
							{
								UInt_64 size = Rd64(sh + 40)
								UInt_64 foff = Rd32(sh + 48)
								ehs::Libc::Free(nameBuf)
								ehs::Libc::Free(alt)
								if (foff + size > g_sz)
									Return 1
								UInt_64 *oo = (UInt_64 *)outOff
								UInt_64 *os = (UInt_64 *)outSz
								oo[0] = foff
								os[0] = size
								Return 0
							}
							++s
						}
					}
				}
				off = off + cmdsize
				++c
			}
			ehs::Libc::Free(nameBuf)
			ehs::Libc::Free(alt)
			Return 1
		}

		UInt_64 FindElf(Char_8 *want, UInt_64 outOff, UInt_64 outSz)
		{
			if (g_sz < 64)
				Return 1
			if (ByteAt(0) != 127)
				Return 1
			UInt_64 shoff = Rd64(40)
			UInt_64 shentsize = Rd16(58)
			UInt_64 shnum = Rd16(60)
			UInt_64 shstrndx = Rd16(62)
			if (shoff == 0)
				Return 1
			if (shnum == 0)
				Return 1
			if (shentsize < 64)
				Return 1
			if (shstrndx >= shnum)
				Return 1
			if (shoff + shnum * shentsize > g_sz)
				Return 1
			UInt_64 shstr = shoff + shstrndx * shentsize
			UInt_64 strOff = Rd64(shstr + 24)
			UInt_64 strSize = Rd64(shstr + 32)
			if (strOff + strSize > g_sz)
				Return 1
			UInt_64 i = 0
			While (i < shnum)
			{
				UInt_64 sh = shoff + i * shentsize
				UInt_64 nameOff = Rd32(sh)
				if (nameOff < strSize)
				{
					if (NameEq(g_buf + strOff + nameOff, want) != 0)
					{
						UInt_64 off = Rd64(sh + 24)
						UInt_64 size = Rd64(sh + 32)
						if (off + size > g_sz)
							Return 1
						UInt_64 *oo = (UInt_64 *)outOff
						UInt_64 *os = (UInt_64 *)outSz
						oo[0] = off
						os[0] = size
						Return 0
					}
				}
				++i
			}
			Return 1
		}

		UInt_64 FindSection(Char_8 *want, UInt_64 outOff, UInt_64 outSz)
		{
			if (ByteAt(0) == 77)
			{
				if (ByteAt(1) == 90)
					Return FindPe(want, outOff, outSz)
			}
			if (Rd32(0) == 4277009103)
				Return FindMach(want, outOff, outSz)
			Return FindElf(want, outOff, outSz)
		}

		UInt_64 ParseLines()
		{
			g_nfiles = 0
			g_ndirs = 0
			g_nrows = 0
			g_cur = g_line_off
			g_lim = g_line_off + g_line_sz
			While (g_cur + 12 <= g_lim)
			{
				UInt_64 unitLen = Take32()
				if (unitLen < 6)
					Break
				if (g_cur + unitLen > g_lim)
					Break
				UInt_64 unitEnd = g_cur + unitLen
				UInt_64 ver = Take16()
				if (ver != 4)
					Return 1
				UInt_64 headerLen = Take32()
				UInt_64 headerEnd = g_cur + headerLen
				if (headerEnd > unitEnd)
					Return 1
				UInt_64 minInst = Take8()
				Take8()
				UInt_64 defaultStmt = Take8()
				UInt_64 lineBase = Sign8(Take8())
				UInt_64 lineRange = Take8()
				UInt_64 opcodeBase = Take8()
				if (opcodeBase == 0)
					Return 1
				if (lineRange == 0)
					Return 1
				UInt_64 oi = 1
				While (oi < opcodeBase)
				{
					Take8()
					++oi
				}
				UInt_64 unitDirs = 0
				UInt_64 dirBase = g_ndirs
				While (g_cur < headerEnd)
				{
					if (ByteAt(g_cur) == 0)
						Break
					if (g_ndirs < MAX_DIRS)
					{
						Char_8 *dst = (Char_8 *)DirSlot(g_ndirs)
						UInt_64 n = 0
						While (g_cur < headerEnd)
						{
							UInt_64 ch = ByteAt(g_cur)
							if (ch == 0)
								Break
							if (n + 1 < PATH_CAP)
							{
								dst[n] = ch
								++n
							}
							g_cur = g_cur + 1
						}
						dst[n] = 0
						if (g_cur < headerEnd)
							g_cur = g_cur + 1
						g_ndirs = g_ndirs + 1
						unitDirs = unitDirs + 1
					}
					else
					{
						While (g_cur < headerEnd)
						{
							if (ByteAt(g_cur) == 0)
								Break
							g_cur = g_cur + 1
						}
						if (g_cur < headerEnd)
							g_cur = g_cur + 1
						unitDirs = unitDirs + 1
					}
				}
				if (g_cur < headerEnd)
					g_cur = g_cur + 1
				UInt_64 fname = ehs::Libc::Malloc(PATH_CAP)
				if (fname == 0)
					Return 1
				While (g_cur < headerEnd)
				{
					if (ByteAt(g_cur) == 0)
						Break
					Char_8 *fn = (Char_8 *)fname
					UInt_64 n = 0
					While (g_cur < headerEnd)
					{
						UInt_64 ch = ByteAt(g_cur)
						if (ch == 0)
							Break
						if (n + 1 < PATH_CAP)
						{
							fn[n] = ch
							++n
						}
						g_cur = g_cur + 1
					}
					fn[n] = 0
					if (g_cur < headerEnd)
						g_cur = g_cur + 1
					UInt_64 dirIndex = ReadUleb()
					ReadUleb()
					ReadUleb()
					if (g_nfiles < MAX_FILES)
					{
						UInt_64 slot = FileSlot(g_nfiles)
						if (dirIndex >= 1)
						{
							if (dirIndex <= unitDirs)
							{
								UInt_64 di = dirBase + dirIndex - 1
								if (di < g_ndirs)
									JoinPath(slot, DirSlot(di), fname)
								else
									CopyZ(slot, fname, PATH_CAP)
							}
							else
								CopyZ(slot, fname, PATH_CAP)
						}
						else
							CopyZ(slot, fname, PATH_CAP)
						g_nfiles = g_nfiles + 1
					}
				}
				ehs::Libc::Free(fname)
				if (g_cur < headerEnd)
					g_cur = g_cur + 1
				g_cur = headerEnd
				UInt_64 addr = 0
				UInt_64 file = 1
				UInt_64 line = 1
				UInt_64 savedLim = g_lim
				g_lim = unitEnd
				While (g_cur < unitEnd)
				{
					UInt_64 op = Take8()
					if (op >= opcodeBase)
					{
						UInt_64 adj = op - opcodeBase
						UInt_64 lineInc = AddSigned(lineBase, adj - (adj / lineRange) * lineRange)
						UInt_64 addrInc = adj / lineRange
						addr = addr + addrInc * minInst
						line = AddSigned(line, lineInc)
						PushRow(addr, file, line)
					}
					elif (op == 0)
					{
						UInt_64 len = ReadUleb()
						UInt_64 extEnd = g_cur + len
						if (len == 0)
							Break
						if (extEnd > unitEnd)
							Break
						UInt_64 ext = Take8()
						if (ext == 1)
						{
							PushRow(addr, file, line)
							addr = 0
							file = 1
							line = 1
						}
						elif (ext == 2)
						{
							if (len >= 9)
								addr = Take64()
						}
						g_cur = extEnd
					}
					elif (op == 1)
						PushRow(addr, file, line)
					elif (op == 2)
						addr = addr + ReadUleb() * minInst
					elif (op == 3)
						line = AddSigned(line, ReadSleb())
					elif (op == 4)
						file = ReadUleb()
					elif (op == 5)
						ReadUleb()
					elif (op == 6)
						defaultStmt = defaultStmt
					elif (op == 8)
					{
						UInt_64 adj2 = 255 - opcodeBase
						addr = addr + (adj2 / lineRange) * minInst
					}
					elif (op == 9)
						addr = addr + Take16()
					elif (op == 12)
						ReadUleb()
				}
				g_lim = savedLim
				g_cur = unitEnd
			}
			if (g_nrows == 0)
				Return 1
			Return 0
		}

		UInt_64 ReadAll(Char_8 *path)
		{
			Char_8 mode[] = "rb"
			UInt_64 fp = fopen(path, mode)
			if (fp == 0)
				Return 0
			UInt_64 cap = 65536
			UInt_64 buf = ehs::Libc::Malloc(cap)
			if (buf == 0)
			{
				fclose(fp)
				Return 0
			}
			UInt_64 n = 0
			While (n < 67108864)
			{
				if (n + 4096 > cap)
				{
					UInt_64 ncap = cap * 2
					UInt_64 nb = realloc(buf, ncap)
					if (nb == 0)
					{
						ehs::Libc::Free(buf)
						fclose(fp)
						Return 0
					}
					buf = nb
					cap = ncap
				}
				UInt_64 got = fread(buf + n, 1, 4096, fp)
				if (got == 0)
					Break
				n = n + got
				if (got < 4096)
					Break
			}
			fclose(fp)
			if (n == 0)
			{
				ehs::Libc::Free(buf)
				Return 0
			}
			g_buf = buf
			g_sz = n
			Return 1
		}

		Void Reset()
		{
			g_loaded = 0
			g_nrows = 0
			g_nfiles = 0
			g_ndirs = 0
			g_nfuncs = 0
			g_nlocals = 0
			g_nstructs = 0
			g_nmembers = 0
			if (g_buf != 0)
			{
				ehs::Libc::Free(g_buf)
				g_buf = 0
			}
			g_sz = 0
			Return
		}

		UInt_64 EnsureTables()
		{
			if (g_rows == 0)
				g_rows = ehs::Libc::Malloc(MAX_ROWS * 16)
			if (g_files == 0)
				g_files = ehs::Libc::Malloc(MAX_FILES * PATH_CAP)
			if (g_dirs == 0)
				g_dirs = ehs::Libc::Malloc(MAX_DIRS * PATH_CAP)
			if (g_funcs == 0)
				g_funcs = ehs::Libc::Malloc(MAX_FUNCS * 160)
			if (g_locals == 0)
				g_locals = ehs::Libc::Malloc(MAX_LOCALS * 280)
			if (g_structs == 0)
				g_structs = ehs::Libc::Malloc(MAX_STRUCTS * STRUCT_SLOT)
			if (g_members == 0)
				g_members = ehs::Libc::Malloc(MAX_MEMBERS * MEMBER_SLOT)
			if (g_rows == 0)
				Return 0
			if (g_files == 0)
				Return 0
			if (g_dirs == 0)
				Return 0
			if (g_funcs == 0)
				Return 0
			if (g_locals == 0)
				Return 0
			if (g_structs == 0)
				Return 0
			if (g_members == 0)
				Return 0
			Return 1
		}

		UInt_64 StructSlot(UInt_64 i)
		{
			Return g_structs + i * STRUCT_SLOT
		}

		UInt_64 MemberSlot(UInt_64 i)
		{
			Return g_members + i * MEMBER_SLOT
		}

		UInt_64 FuncSlot(UInt_64 i)
		{
			Return g_funcs + i * 160
		}

		UInt_64 LocalSlot(UInt_64 i)
		{
			Return g_locals + i * 280
		}

		Void CopyName(UInt_64 dst, Char_8 *src)
		{
			CopyZ(dst, src, NAME_CAP)
			Return
		}

		UInt_64 StrAt(UInt_64 strOff, UInt_64 strSz, UInt_64 nameOff, UInt_64 dst)
		{
			Char_8 *out = (Char_8 *)dst
			out[0] = 0
			if (nameOff >= strSz)
				Return 0
			CopyZ(dst, g_buf + strOff + nameOff, NAME_CAP)
			Return 1
		}

		Void SkipForm(UInt_64 form, UInt_64 addrSize)
		{
			if (form == 1)
				g_cur = g_cur + addrSize
			elif (form == 11)
				g_cur = g_cur + 1
			elif (form == 12)
				g_cur = g_cur + 1
			elif (form == 10)
			{
				UInt_64 n = Take8()
				g_cur = g_cur + n
			}
			elif (form == 5)
				g_cur = g_cur + 2
			elif (form == 6)
				g_cur = g_cur + 4
			elif (form == 19)
				g_cur = g_cur + 4
			elif (form == 14)
				g_cur = g_cur + 4
			elif (form == 23)
				g_cur = g_cur + 4
			elif (form == 7)
				g_cur = g_cur + 8
			elif (form == 20)
				g_cur = g_cur + 8
			elif (form == 8)
			{
				While (g_cur < g_lim)
				{
					UInt_64 ch = Take8()
					if (ch == 0)
						Break
				}
			}
			elif (form == 9)
			{
				UInt_64 n = ReadUleb()
				g_cur = g_cur + n
			}
			elif (form == 24)
			{
				UInt_64 n2 = ReadUleb()
				g_cur = g_cur + n2
			}
			elif (form == 15)
				ReadUleb()
			elif (form == 13)
				ReadSleb()
			elif (form == 25)
				g_cur = g_cur
			if (g_cur > g_lim)
				g_cur = g_lim
			Return
		}

		UInt_64 ParseDebugInfo(UInt_64 infoOff, UInt_64 infoSz, UInt_64 abbOff, UInt_64 abbSz, UInt_64 strOff, UInt_64 strSz)
		{
			g_nfuncs = 0
			g_nlocals = 0
			g_nstructs = 0
			g_nmembers = 0
			if (infoSz == 0)
				Return 1
			if (abbSz == 0)
				Return 1
			UInt_64 tab = ehs::Libc::Malloc(MAX_ABBREV * 80)
			UInt_64 types = ehs::Libc::Malloc(MAX_TYPES * 144)
			if (tab == 0)
				Return 1
			if (types == 0)
			{
				ehs::Libc::Free(tab)
				Return 1
			}
			ehs::Libc::Memset(tab, 0, MAX_ABBREV * 80)
			ehs::Libc::Memset(types, 0, MAX_TYPES * 144)
			g_cur = abbOff
			g_lim = abbOff + abbSz
			UInt_64 ntab = 0
			While (g_cur < g_lim)
			{
				UInt_64 code = ReadUleb()
				if (code == 0)
					Break
				if (ntab >= MAX_ABBREV)
					Break
				UInt_64 slot = tab + ntab * 80
				UInt_32 *cw = (UInt_32 *)slot
				cw[0] = code
				UInt_16 *tw = (UInt_16 *)(slot + 4)
				tw[0] = ReadUleb()
				UInt_8 *chd = (UInt_8 *)(slot + 6)
				chd[0] = Take8()
				UInt_8 *nat = (UInt_8 *)(slot + 7)
				nat[0] = 0
				While (g_cur < g_lim)
				{
					UInt_64 at = ReadUleb()
					UInt_64 form = ReadUleb()
					if (at == 0)
					{
						if (form == 0)
							Break
					}
					if (nat[0] < MAX_ATTR)
					{
						UInt_16 *atp = (UInt_16 *)(slot + 8 + nat[0] * 4)
						UInt_16 *fp = (UInt_16 *)(slot + 10 + nat[0] * 4)
						atp[0] = at
						fp[0] = form
						nat[0] = nat[0] + 1
					}
				}
				ntab = ntab + 1
			}
			g_cur = infoOff
			g_lim = infoOff + infoSz
			if (g_cur + 11 > g_lim)
			{
				ehs::Libc::Free(tab)
				ehs::Libc::Free(types)
				Return 1
			}
			UInt_64 unitLen = Take32()
			if (unitLen < 7)
			{
				ehs::Libc::Free(tab)
				ehs::Libc::Free(types)
				Return 1
			}
			UInt_64 unitEnd = g_cur + unitLen
			if (unitEnd > g_lim)
				unitEnd = g_lim
			g_lim = unitEnd
			UInt_64 ver = Take16()
			Take32()
			UInt_64 addrSize = Take8()
			if (ver != 4)
			{
				ehs::Libc::Free(tab)
				ehs::Libc::Free(types)
				Return 1
			}
			if (addrSize != 8)
			{
				ehs::Libc::Free(tab)
				ehs::Libc::Free(types)
				Return 1
			}
			UInt_64 ntypes = 0
			UInt_64 curFunc = 4294967295
			UInt_64 curStruct = 4294967295
			UInt_64 depth = 0
			While (g_cur < g_lim)
			{
				UInt_64 dieOff = g_cur - infoOff
				UInt_64 code = ReadUleb()
				if (code == 0)
				{
					if (depth != 0)
					{
						depth = depth - 1
						if (depth == 1)
						{
							curFunc = 4294967295
							curStruct = 4294967295
						}
					}
					Continue
				}
				UInt_64 abi = 0
				UInt_64 foundAb = 0
				UInt_64 abSlot = 0
				While (abi < ntab)
				{
					UInt_32 *cw = (UInt_32 *)(tab + abi * 80)
					if (cw[0] == code)
					{
						foundAb = 1
						abSlot = tab + abi * 80
						Break
					}
					++abi
				}
				if (foundAb == 0)
					Break
				UInt_16 *tagp = (UInt_16 *)(abSlot + 4)
				UInt_8 *chd = (UInt_8 *)(abSlot + 6)
				UInt_8 *nat = (UInt_8 *)(abSlot + 7)
				UInt_64 tag = tagp[0]
				Char_8 name[128]
				name[0] = 0
				UInt_64 lowPc = 0
				UInt_64 highRaw = 0
				UInt_64 haveLow = 0
				UInt_64 haveHigh = 0
				UInt_64 typeRef = 0
				UInt_64 rbpOff = 0
				UInt_64 haveFb = 0
				UInt_64 byteSize = 0
				UInt_64 memOff = 0
				UInt_64 haveMemOff = 0
				UInt_64 ai = 0
				While (ai < nat[0])
				{
					UInt_16 *atp = (UInt_16 *)(abSlot + 8 + ai * 4)
					UInt_16 *fp = (UInt_16 *)(abSlot + 10 + ai * 4)
					UInt_64 at = atp[0]
					UInt_64 form = fp[0]
					if (at == 3)
					{
						if (form == 14)
						{
							UInt_64 noff = Take32()
							StrAt(strOff, strSz, noff, name)
						}
						else
							SkipForm(form, addrSize)
					}
					elif (at == 17)
					{
						if (form == 1)
						{
							lowPc = Take64()
							haveLow = 1
						}
						else
							SkipForm(form, addrSize)
					}
					elif (at == 18)
					{
						if (form == 7)
						{
							highRaw = Take64()
							haveHigh = 1
						}
						else
							SkipForm(form, addrSize)
					}
					elif (at == 73)
					{
						if (form == 19)
							typeRef = Take32()
						else
							SkipForm(form, addrSize)
					}
					elif (at == 11)
					{
						if (form == 11)
							byteSize = Take8()
						elif (form == 5)
							byteSize = Take16()
						elif (form == 15)
							byteSize = ReadUleb()
						else
							SkipForm(form, addrSize)
					}
					elif (at == 56)
					{
						if (form == 15)
						{
							memOff = ReadUleb()
							haveMemOff = 1
						}
						elif (form == 11)
						{
							memOff = Take8()
							haveMemOff = 1
						}
						elif (form == 5)
						{
							memOff = Take16()
							haveMemOff = 1
						}
						elif (form == 6)
						{
							memOff = Take32()
							haveMemOff = 1
						}
						else
							SkipForm(form, addrSize)
					}
					elif (at == 2)
					{
						if (form == 24)
						{
							UInt_64 n = ReadUleb()
							UInt_64 exprEnd = g_cur + n
							if (n >= 2)
							{
								UInt_64 op = Take8()
								if (op == 145)
								{
									rbpOff = ReadSleb()
									haveFb = 1
								}
							}
							g_cur = exprEnd
							if (g_cur > g_lim)
								g_cur = g_lim
						}
						else
							SkipForm(form, addrSize)
					}
					else
						SkipForm(form, addrSize)
					++ai
				}
				if (tag == 36)
				{
					if (ntypes < MAX_TYPES)
					{
						UInt_64 ts = types + ntypes * 144
						UInt_32 *die = (UInt_32 *)ts
						die[0] = dieOff
						UInt_32 *sz = (UInt_32 *)(ts + 4)
						if (byteSize == 0)
							sz[0] = 8
						else
							sz[0] = byteSize
						if (name[0] == 0)
						{
							Char_8 defTy[] = "UInt_64"
							CopyZ(ts + 16, defTy, NAME_CAP)
						}
						else
							CopyZ(ts + 16, name, NAME_CAP)
						ntypes = ntypes + 1
					}
				}
				elif (tag == 19)
				{
					if (ntypes < MAX_TYPES)
					{
						UInt_64 ts = types + ntypes * 144
						UInt_32 *die = (UInt_32 *)ts
						die[0] = dieOff
						UInt_32 *sz = (UInt_32 *)(ts + 4)
						if (byteSize == 0)
							sz[0] = 8
						else
							sz[0] = byteSize
						if (name[0] == 0)
						{
							Char_8 defTyS[] = "UInt_64"
							CopyZ(ts + 16, defTyS, NAME_CAP)
						}
						else
							CopyZ(ts + 16, name, NAME_CAP)
						ntypes = ntypes + 1
					}
					if (g_nstructs < MAX_STRUCTS)
					{
						UInt_64 ss = StructSlot(g_nstructs)
						if (name[0] == 0)
						{
							Char_8 qS[] = "?"
							CopyZ(ss, qS, NAME_CAP)
						}
						else
							CopyZ(ss, name, NAME_CAP)
						UInt_64 *sw = (UInt_64 *)(ss + 128)
						if (byteSize == 0)
							sw[0] = 8
						else
							sw[0] = byteSize
						sw[1] = g_nmembers
						sw[2] = 0
						curStruct = g_nstructs
						g_nstructs = g_nstructs + 1
					}
				}
				elif (tag == 13)
				{
					if (curStruct < g_nstructs)
					{
						if (g_nmembers < MAX_MEMBERS)
						{
							UInt_64 ms = MemberSlot(g_nmembers)
							if (name[0] == 0)
							{
								Char_8 qM[] = "?"
								CopyZ(ms, qM, NAME_CAP)
							}
							else
								CopyZ(ms, name, NAME_CAP)
							UInt_64 tszM = 8
							Char_8 tnameM[128]
							Char_8 defTyM[] = "UInt_64"
							CopyZ(tnameM, defTyM, NAME_CAP)
							UInt_64 tiM = 0
							While (tiM < ntypes)
							{
								UInt_32 *dieM = (UInt_32 *)(types + tiM * 144)
								UInt_64 dieOffM = dieM[0]
								if (dieOffM == typeRef)
								{
									UInt_32 *szM = (UInt_32 *)(types + tiM * 144 + 4)
									tszM = szM[0]
									CopyZ(tnameM, types + tiM * 144 + 16, NAME_CAP)
									Break
								}
								++tiM
							}
							CopyZ(ms + 128, tnameM, NAME_CAP)
							UInt_64 *mw = (UInt_64 *)(ms + 256)
							if (haveMemOff != 0)
								mw[0] = memOff
							else
								mw[0] = 0
							mw[1] = tszM
							mw[2] = curStruct
							UInt_32 *trM = (UInt_32 *)(ms + 280)
							trM[0] = typeRef
							UInt_64 *swc = (UInt_64 *)(StructSlot(curStruct) + 128)
							swc[2] = swc[2] + 1
							g_nmembers = g_nmembers + 1
						}
					}
				}
				elif (tag == 46)
				{
					if (haveLow != 0)
					{
						if (g_nfuncs < MAX_FUNCS)
						{
							UInt_64 fs = FuncSlot(g_nfuncs)
							if (name[0] == 0)
							{
								Char_8 q[] = "?"
								CopyZ(fs, q, NAME_CAP)
							}
							else
								CopyZ(fs, name, NAME_CAP)
							UInt_64 *pw = (UInt_64 *)(fs + 128)
							pw[0] = lowPc
							if (haveHigh != 0)
								pw[1] = lowPc + highRaw
							else
								pw[1] = lowPc
							UInt_32 *lw = (UInt_32 *)(fs + 144)
							lw[0] = g_nlocals
							lw[1] = 0
							curFunc = g_nfuncs
							g_nfuncs = g_nfuncs + 1
						}
					}
				}
				elif (tag == 52)
				{
					if (haveFb != 0)
					{
						if (curFunc < g_nfuncs)
						{
							if (g_nlocals < MAX_LOCALS)
							{
								UInt_64 ls = LocalSlot(g_nlocals)
								if (name[0] == 0)
								{
									Char_8 q2[] = "?"
									CopyZ(ls, q2, NAME_CAP)
								}
								else
									CopyZ(ls, name, NAME_CAP)
								UInt_64 tsz = 8
								Char_8 tname[128]
								Char_8 defTy2[] = "UInt_64"
								CopyZ(tname, defTy2, NAME_CAP)
								UInt_64 ti = 0
								While (ti < ntypes)
								{
									UInt_32 *die = (UInt_32 *)(types + ti * 144)
									if (die[0] == typeRef)
									{
										UInt_32 *sz = (UInt_32 *)(types + ti * 144 + 4)
										tsz = sz[0]
										CopyZ(tname, types + ti * 144 + 16, NAME_CAP)
										Break
									}
									++ti
								}
								CopyZ(ls + 128, tname, NAME_CAP)
								UInt_64 *ow = (UInt_64 *)(ls + 256)
								ow[0] = rbpOff
								ow[1] = tsz
								ow[2] = 0
								UInt_32 *lc = (UInt_32 *)(FuncSlot(curFunc) + 148)
								lc[0] = lc[0] + 1
								g_nlocals = g_nlocals + 1
							}
						}
					}
				}
				elif (tag == 5)
				{
					if (haveFb != 0)
					{
						if (curFunc < g_nfuncs)
						{
							if (g_nlocals < MAX_LOCALS)
							{
								UInt_64 ls = LocalSlot(g_nlocals)
								if (name[0] == 0)
								{
									Char_8 q3[] = "?"
									CopyZ(ls, q3, NAME_CAP)
								}
								else
									CopyZ(ls, name, NAME_CAP)
								UInt_64 tsz = 8
								Char_8 tname[128]
								Char_8 defTy3[] = "UInt_64"
								CopyZ(tname, defTy3, NAME_CAP)
								UInt_64 ti = 0
								While (ti < ntypes)
								{
									UInt_32 *die = (UInt_32 *)(types + ti * 144)
									if (die[0] == typeRef)
									{
										UInt_32 *sz = (UInt_32 *)(types + ti * 144 + 4)
										tsz = sz[0]
										CopyZ(tname, types + ti * 144 + 16, NAME_CAP)
										Break
									}
									++ti
								}
								CopyZ(ls + 128, tname, NAME_CAP)
								UInt_64 *ow = (UInt_64 *)(ls + 256)
								ow[0] = rbpOff
								ow[1] = tsz
								ow[2] = 1
								UInt_32 *lc = (UInt_32 *)(FuncSlot(curFunc) + 148)
								lc[0] = lc[0] + 1
								g_nlocals = g_nlocals + 1
							}
						}
					}
				}
				if (chd[0] != 0)
					depth = depth + 1
			}
			UInt_64 miR = 0
			While (miR < g_nmembers)
			{
				UInt_64 msR = MemberSlot(miR)
				UInt_32 *trR = (UInt_32 *)(msR + 280)
				UInt_64 tiR = 0
				While (tiR < ntypes)
				{
					UInt_32 *dieR = (UInt_32 *)(types + tiR * 144)
					UInt_64 dieOffR = dieR[0]
					UInt_64 typeRefR = trR[0]
					if (dieOffR == typeRefR)
					{
						UInt_32 *szR = (UInt_32 *)(types + tiR * 144 + 4)
						UInt_64 *mwR = (UInt_64 *)(msR + 256)
						UInt_64 szMem = szR[0]
						mwR[1] = szMem
						CopyZ(msR + 128, types + tiR * 144 + 16, NAME_CAP)
						Break
					}
					++tiR
				}
				++miR
			}
			ehs::Libc::Free(tab)
			ehs::Libc::Free(types)
			Return 0
		}

		UInt_64 FuncIndexAt(UInt_64 ip)
		{
			UInt_64 i = 0
			While (i < g_nfuncs)
			{
				UInt_64 *pw = (UInt_64 *)(FuncSlot(i) + 128)
				if (ip >= pw[0])
				{
					if (ip < pw[1])
						Return i
				}
				++i
			}
			Return MAX_FUNCS
		}

		UInt_64 Load(Char_8 *path)
		{
			Reset()
			if (path == 0)
				Return 1
			if (path[0] == 0)
				Return 1
			if (EnsureTables() == 0)
				Return 1
			if (ReadAll(path) == 0)
				Return 1
			UInt_64 offBuf = ehs::Libc::Malloc(8)
			UInt_64 szBuf = ehs::Libc::Malloc(8)
			if (offBuf == 0)
				Return 2
			if (szBuf == 0)
				Return 2
			Char_8 want[] = ".debug_line"
			UInt_64 rc = FindSection(want, offBuf, szBuf)
			UInt_64 *op = (UInt_64 *)offBuf
			UInt_64 *sp = (UInt_64 *)szBuf
			g_line_off = op[0]
			g_line_sz = sp[0]
			ehs::Libc::Free(offBuf)
			ehs::Libc::Free(szBuf)
			if (rc != 0)
				Return 2
			if (g_line_sz == 0)
				Return 2
			if (ParseLines() != 0)
				Return 3
			UInt_64 infoOff = 0
			UInt_64 infoSz = 0
			UInt_64 abbOff = 0
			UInt_64 abbSz = 0
			UInt_64 strOff = 0
			UInt_64 strSz = 0
			UInt_64 io = ehs::Libc::Malloc(8)
			UInt_64 isz = ehs::Libc::Malloc(8)
			if (io != 0)
			{
				if (isz != 0)
				{
					Char_8 infoN[] = ".debug_info"
					Char_8 abbN[] = ".debug_abbrev"
					Char_8 strN[] = ".debug_str"
					if (FindSection(infoN, io, isz) == 0)
					{
						UInt_64 *ip = (UInt_64 *)io
						UInt_64 *isp = (UInt_64 *)isz
						infoOff = ip[0]
						infoSz = isp[0]
					}
					if (FindSection(abbN, io, isz) == 0)
					{
						UInt_64 *ap = (UInt_64 *)io
						UInt_64 *asp = (UInt_64 *)isz
						abbOff = ap[0]
						abbSz = asp[0]
					}
					if (FindSection(strN, io, isz) == 0)
					{
						UInt_64 *sp2 = (UInt_64 *)io
						UInt_64 *ssp = (UInt_64 *)isz
						strOff = sp2[0]
						strSz = ssp[0]
					}
					ehs::Libc::Free(isz)
				}
				ehs::Libc::Free(io)
			}
			if (infoSz != 0)
			{
				if (abbSz != 0)
					ParseDebugInfo(infoOff, infoSz, abbOff, abbSz, strOff, strSz)
			}
			g_loaded = 1
			Return 0
		}

		UInt_64 Loaded()
		{
			Return g_loaded
		}

		UInt_64 RowCount()
		{
			Return g_nrows
		}

		UInt_64 BaseEq(Char_8 *a, Char_8 *b)
		{
			if (a == 0)
				Return 0
			if (b == 0)
				Return 0
			UInt_64 ia = 0
			UInt_64 ib = 0
			UInt_64 i = 0
			While (a[i] != 0)
			{
				UInt_64 ch = a[i]
				ch = ch & 255
				if (ch == 47)
					ia = i + 1
				if (ch == 92)
					ia = i + 1
				++i
			}
			i = 0
			While (b[i] != 0)
			{
				UInt_64 ch = b[i]
				ch = ch & 255
				if (ch == 47)
					ib = i + 1
				if (ch == 92)
					ib = i + 1
				++i
			}
			Char_8 *aa = a + ia
			Char_8 *bb = b + ib
			Return NameEq(aa, bb)
		}

		UInt_64, UInt_64 Lookup(UInt_64 ip, Char_8 *fileBuf, UInt_64 fileCap)
		{
			if (g_loaded == 0)
				Return 1, 0
			if (g_nrows == 0)
				Return 1, 0
			UInt_64 best = 0
			UInt_64 found = 0
			UInt_64 i = 0
			While (i < g_nrows)
			{
				if (RowAddr(i) > ip)
					Break
				best = i
				found = 1
				++i
			}
			if (found == 0)
			{
				UInt_64 first = RowAddr(0)
				if (ip < first)
				{
					if (first - ip <= 65536)
					{
						best = 0
						found = 1
					}
				}
			}
			if (found == 0)
				Return 1, 0
			if (ip > RowAddr(g_nrows - 1))
				Return 1, 0
			UInt_64 fi = RowFile(best)
			if (fi == 0)
				Return 1, 0
			if (fi > g_nfiles)
				Return 1, 0
			if (fileBuf != 0)
			{
				if (fileCap != 0)
					CopyZ(fileBuf, FileSlot(fi - 1), fileCap)
			}
			Return 0, RowLine(best)
		}

		UInt_64, UInt_64 AddrForLine(Char_8 *file, UInt_64 line)
		{
			if (g_loaded == 0)
				Return 1, 0
			if (file == 0)
				Return 1, 0
			if (line < 1)
				Return 1, 0
			UInt_64 fileIdx = 0
			UInt_64 i = 0
			While (i < g_nfiles)
			{
				Char_8 *nm = (Char_8 *)FileSlot(i)
				if (NameEq(nm, file) != 0)
				{
					fileIdx = i + 1
					Break
				}
				if (BaseEq(nm, file) != 0)
				{
					fileIdx = i + 1
					Break
				}
				++i
			}
			if (fileIdx == 0)
				Return 1, 0
			i = 0
			While (i < g_nrows)
			{
				if (RowFile(i) == fileIdx)
				{
					if (RowLine(i) == line)
						Return 0, RowAddr(i)
				}
				++i
			}
			UInt_64 best = 0
			UInt_64 bestDist = 4294967295
			UInt_64 have = 0
			i = 0
			While (i < g_nrows)
			{
				if (RowFile(i) == fileIdx)
				{
					UInt_64 rl = RowLine(i)
					UInt_64 dist = 0
					if (rl >= line)
						dist = rl - line
					else
						dist = line - rl
					if (have == 0)
					{
						best = i
						bestDist = dist
						have = 1
					}
					elif (dist < bestDist)
					{
						best = i
						bestDist = dist
					}
				}
				++i
			}
			if (have == 0)
				Return 1, 0
			Return 0, RowAddr(best)
		}

		UInt_64, UInt_64 NextLineAddr(UInt_64 ip)
		{
			if (g_loaded == 0)
				Return 1, 0
			UInt_64 cur = 0
			UInt_64 have = 0
			UInt_64 i = 0
			While (i < g_nrows)
			{
				if (RowAddr(i) <= ip)
				{
					if (have == 0)
					{
						cur = i
						have = 1
					}
					elif (RowAddr(i) >= RowAddr(cur))
						cur = i
				}
				++i
			}
			if (have == 0)
				Return 1, 0
			UInt_64 curLine = RowLine(cur)
			UInt_64 curFile = RowFile(cur)
			UInt_64 best = 0
			UInt_64 got = 0
			i = 0
			While (i < g_nrows)
			{
				if (RowAddr(i) > ip)
				{
					UInt_64 same = 0
					if (RowLine(i) == curLine)
					{
						if (RowFile(i) == curFile)
							same = 1
					}
					if (same == 0)
					{
						if (got == 0)
						{
							best = i
							got = 1
						}
						elif (RowAddr(i) < RowAddr(best))
							best = i
					}
				}
				++i
			}
			if (got == 0)
				Return 1, 0
			Return 0, RowAddr(best)
		}

		UInt_64 FuncAt(UInt_64 ip, Char_8 *nameBuf, UInt_64 nameCap)
		{
			if (g_loaded == 0)
				Return 1
			UInt_64 fi = FuncIndexAt(ip)
			if (fi >= g_nfuncs)
				Return 1
			if (nameBuf != 0)
			{
				if (nameCap != 0)
					CopyZ(nameBuf, FuncSlot(fi), nameCap)
			}
			Return 0
		}

		UInt_64 LocalCount(UInt_64 ip)
		{
			if (g_loaded == 0)
				Return 0
			UInt_64 fi = FuncIndexAt(ip)
			if (fi >= g_nfuncs)
				Return 0
			UInt_32 *lw = (UInt_32 *)(FuncSlot(fi) + 148)
			Return lw[0]
		}

		UInt_64, UInt_64, UInt_64, UInt_64 LocalAt(UInt_64 ip, UInt_64 index, Char_8 *nameBuf, UInt_64 nameCap)
		{
			if (g_loaded == 0)
				Return 1, 0, 8, 0
			UInt_64 fi = FuncIndexAt(ip)
			if (fi >= g_nfuncs)
				Return 1, 0, 8, 0
			UInt_32 *l0 = (UInt_32 *)(FuncSlot(fi) + 144)
			UInt_32 *ln = (UInt_32 *)(FuncSlot(fi) + 148)
			if (index >= ln[0])
				Return 1, 0, 8, 0
			UInt_64 ls = LocalSlot(l0[0] + index)
			if (nameBuf != 0)
			{
				if (nameCap != 0)
					CopyZ(nameBuf, ls, nameCap)
			}
			UInt_64 *ow = (UInt_64 *)(ls + 256)
			UInt_64 sz = ow[1]
			if (sz == 0)
				sz = 8
			Return 0, ow[0], sz, ow[2]
		}

		UInt_64 LocalType(UInt_64 ip, UInt_64 index, Char_8 *typeBuf, UInt_64 typeCap)
		{
			if (g_loaded == 0)
				Return 1
			UInt_64 fi = FuncIndexAt(ip)
			if (fi >= g_nfuncs)
				Return 1
			UInt_32 *l0 = (UInt_32 *)(FuncSlot(fi) + 144)
			UInt_32 *ln = (UInt_32 *)(FuncSlot(fi) + 148)
			if (index >= ln[0])
				Return 1
			UInt_64 ls = LocalSlot(l0[0] + index)
			if (typeBuf != 0)
			{
				if (typeCap != 0)
					CopyZ(typeBuf, ls + 128, typeCap)
			}
			Return 0
		}

		UInt_64 TypeBareName(Char_8 *dst, Char_8 *src, UInt_64 cap)
		{
			if (dst == 0)
				Return 0
			dst[0] = 0
			if (src == 0)
				Return 0
			UInt_64 i = 0
			UInt_64 n = 0
			While (i + 1 < cap)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				if (ch == 0)
					Break
				if (ch != 42)
				{
					dst[n] = ch
					n = n + 1
				}
				++i
			}
			dst[n] = 0
			Return n
		}

		UInt_64 StructIndexByName(Char_8 *name)
		{
			if (name == 0)
				Return MAX_STRUCTS
			Char_8 bare[128]
			TypeBareName(bare, name, 128)
			if (bare[0] == 0)
				Return MAX_STRUCTS
			UInt_64 i = 0
			While (i < g_nstructs)
			{
				if (NameEq(StructSlot(i), bare) != 0)
					Return i
				++i
			}
			Return MAX_STRUCTS
		}

		UInt_64 TypeIsStruct(Char_8 *name)
		{
			if (StructIndexByName(name) < g_nstructs)
				Return 1
			Return 0
		}

		UInt_64 TypeMemberCount(Char_8 *name)
		{
			UInt_64 si = StructIndexByName(name)
			if (si >= g_nstructs)
				Return 0
			UInt_64 *sw = (UInt_64 *)(StructSlot(si) + 128)
			Return sw[2]
		}

		UInt_64 TypeMemberAt(Char_8 *typeName, UInt_64 index, Char_8 *nameBuf, UInt_64 nameCap, Char_8 *typeBuf, UInt_64 typeCap)
		{
			UInt_64 si = StructIndexByName(typeName)
			if (si >= g_nstructs)
				Return 1
			UInt_64 *sw = (UInt_64 *)(StructSlot(si) + 128)
			if (index >= sw[2])
				Return 1
			UInt_64 ms = MemberSlot(sw[1] + index)
			if (nameBuf != 0)
			{
				if (nameCap != 0)
					CopyZ(nameBuf, ms, nameCap)
			}
			if (typeBuf != 0)
			{
				if (typeCap != 0)
					CopyZ(typeBuf, ms + 128, typeCap)
			}
			Return 0
		}

		UInt_64 TypeMemberOff(Char_8 *name, UInt_64 index)
		{
			UInt_64 si = StructIndexByName(name)
			if (si >= g_nstructs)
				Return 0
			UInt_64 *sw = (UInt_64 *)(StructSlot(si) + 128)
			if (index >= sw[2])
				Return 0
			UInt_64 ms = MemberSlot(sw[1] + index)
			UInt_64 *mw = (UInt_64 *)(ms + 256)
			Return mw[0]
		}

		UInt_64 TypeMemberSize(Char_8 *name, UInt_64 index)
		{
			UInt_64 si = StructIndexByName(name)
			if (si >= g_nstructs)
				Return 8
			UInt_64 *sw = (UInt_64 *)(StructSlot(si) + 128)
			if (index >= sw[2])
				Return 8
			UInt_64 ms = MemberSlot(sw[1] + index)
			UInt_64 *mw = (UInt_64 *)(ms + 256)
			if (mw[1] == 0)
				Return 8
			Return mw[1]
		}

		UInt_64 Pow2(UInt_64 n)
		{
			UInt_64 v = 1
			UInt_64 i = 0
			While (i < n)
			{
				v = v * 2
				++i
			}
			Return v
		}

		UInt_64 F32ToF64Bits(UInt_64 bits)
		{
			UInt_64 sign = (bits >> 31) & 1
			UInt_64 exp = (bits >> 23) & 255
			UInt_64 frac = bits & 8388607
			UInt_64 out = sign * 9223372036854775808
			if (exp == 255)
			{
				out = out | 9218868437227405312
				if (frac != 0)
					out = out | 2251799813685248
				Return out
			}
			if (exp == 0)
			{
				if (frac == 0)
					Return out
				UInt_64 e = 127
				While (frac < 8388608)
				{
					frac = frac * 2
					if (e == 0)
						Break
					e = e - 1
				}
				frac = frac & 8388607
				exp = e
			}
			UInt_64 exp64 = exp + 896
			out = out | (exp64 * 4503599627370496)
			out = out | (frac * 536870912)
			Return out
		}

		UInt_64 F64ToI64(UInt_64 bits)
		{
			UInt_64 sign = (bits >> 63) & 1
			UInt_64 exp = (bits >> 52) & 2047
			UInt_64 frac = bits & 4503599627370495
			if (exp == 0)
				Return 0
			if (exp == 2047)
				Return 0
			UInt_64 mant = frac | 4503599627370496
			UInt_64 e = exp - 1023
			UInt_64 mag = 0
			if (e >= 52)
			{
				UInt_64 sh = e - 52
				if (sh >= 64)
					mag = 9223372036854775807
				else
					mag = mant * Pow2(sh)
			}
			else
			{
				UInt_64 sh = 52 - e
				mag = mant / Pow2(sh)
			}
			if (sign != 0)
			{
				UInt_64 z = 0
				Return z - mag
			}
			Return mag
		}

		UInt_64 I64ToF64Bits(UInt_64 v)
		{
			if (v == 0)
				Return 0
			UInt_64 sign = 0
			UInt_64 mag = v
			if (v >= 9223372036854775808)
			{
				sign = 1
				mag = 0 - v
			}
			UInt_64 e = 0
			UInt_64 t = mag
			While (t > 1)
			{
				t = t / 2
				e = e + 1
			}
			UInt_64 mant = mag
			if (e >= 52)
			{
				UInt_64 sh = e - 52
				mant = mag / Pow2(sh)
			}
			else
			{
				UInt_64 sh = 52 - e
				mant = mag * Pow2(sh)
			}
			mant = mant & 4503599627370495
			UInt_64 exp = e + 1023
			UInt_64 out = sign * 9223372036854775808
			out = out | (exp * 4503599627370496)
			out = out | mant
			Return out
		}

		UInt_64 AppendCh(Char_8 *buf, UInt_64 cap, UInt_64 p, UInt_64 ch)
		{
			if (buf == 0)
				Return p
			if (p + 1 >= cap)
				Return p
			buf[p] = ch
			Return p + 1
		}

		UInt_64 AppendUDec(Char_8 *buf, UInt_64 cap, UInt_64 p, UInt_64 v)
		{
			if (v == 0)
				Return AppendCh(buf, cap, p, 48)
			Char_8 rev[24]
			UInt_64 r = 0
			While (v != 0)
			{
				rev[r] = 48 + (v % 10)
				++r
				v = v / 10
			}
			While (r != 0)
			{
				--r
				p = AppendCh(buf, cap, p, rev[r])
			}
			Return p
		}

		UInt_64 FmtF64(UInt_64 bits, Char_8 *buf, UInt_64 cap)
		{
			if (buf == 0)
				Return 0
			if (cap < 2)
				Return 0
			buf[0] = 0
			UInt_64 sign = (bits >> 63) & 1
			UInt_64 exp = (bits >> 52) & 2047
			UInt_64 frac = bits & 4503599627370495
			UInt_64 p = 0
			if (exp == 2047)
			{
				if (frac != 0)
				{
					p = AppendCh(buf, cap, p, 110)
					p = AppendCh(buf, cap, p, 97)
					p = AppendCh(buf, cap, p, 110)
				}
				else
				{
					if (sign != 0)
						p = AppendCh(buf, cap, p, 45)
					p = AppendCh(buf, cap, p, 105)
					p = AppendCh(buf, cap, p, 110)
					p = AppendCh(buf, cap, p, 102)
				}
				buf[p] = 0
				Return p
			}
			if (sign != 0)
				p = AppendCh(buf, cap, p, 45)
			if (exp == 0)
			{
				if (frac == 0)
				{
					p = AppendCh(buf, cap, p, 48)
					buf[p] = 0
					Return p
				}
			}
			UInt_64 magBits = bits & 9223372036854775807
			UInt_64 ip = F64ToI64(magBits)
			p = AppendUDec(buf, cap, p, ip)
			UInt_64 ipBits = I64ToF64Bits(ip)
			UInt_64 remain = magBits
			/* fractional part via repeated *10 using integer decode */
			UInt_64 e = 0
			if (exp != 0)
				e = exp
			UInt_64 d = 0
			UInt_64 any = 0
			UInt_64 started = 0
			UInt_64 fracStart = p
			While (d < 8)
			{
				/* remain = mag - ip, scale by 10 using bit math on reconstructed ints */
				UInt_64 scaled = 0
				UInt_64 k = 0
				UInt_64 tmp = magBits
				/* mag * 10 = mag*8 + mag*2 via integer reconstruction is lossy; use
				   successive remainders from the decoded integer of mag*10^n. */
				UInt_64 pow10 = 1
				While (k <= d)
				{
					pow10 = pow10 * 10
					++k
				}
				UInt_64 whole = F64ToI64(magBits)
				/* mag ~= whole.fraction; next digit from (mag * 10^(d+1)) % 10, with mag
				   reconstructed as whole + frac/2^n. Fall back to digit 0 when |mag|<1. */
				if (exp != 0)
				{
					if (exp >= 1023)
					{
						UInt_64 sh = exp - 1023
						if (sh < 52)
						{
							UInt_64 mant = frac | 4503599627370496
							UInt_64 scale = Pow2(52 - sh)
							UInt_64 num = mant
							UInt_64 di = 0
							While (di <= d)
							{
								num = num * 10
								++di
							}
							UInt_64 scaledWhole = num / scale
							scaled = scaledWhole % 10
						}
					}
					elif (exp < 1023)
					{
						UInt_64 mant2 = frac | 4503599627370496
						UInt_64 rsh = 1023 - exp
						UInt_64 den = Pow2(52 + rsh)
						UInt_64 num2 = mant2
						UInt_64 dj = 0
						While (dj <= d)
						{
							num2 = num2 * 10
							if (num2 / den > 9)
								Break
							++dj
						}
						scaled = (num2 / den) % 10
					}
				}
				if (d == 0)
				{
					p = AppendCh(buf, cap, p, 46)
					started = 1
				}
				p = AppendCh(buf, cap, p, 48 + scaled)
				if (scaled != 0)
					any = 1
				++d
				if (tmp == ipBits)
				{
					if (remain == 0)
						Break
				}
			}
			if (started != 0)
			{
				if (any == 0)
					p = fracStart
			}
			buf[p] = 0
			if (e != 0)
				e = e
			Return p
		}

		UInt_64 FmtF32(UInt_64 bits, Char_8 *buf, UInt_64 cap)
		{
			Return FmtF64(F32ToF64Bits(bits), buf, cap)
		}

		UInt_64 CwSigned(UInt_64 ty)
		{
			if (ty == 7)
				Return 1
			if (ty == 8)
				Return 1
			if (ty == 9)
				Return 1
			if (ty == 10)
				Return 1
			Return 0
		}

		UInt_64 CwBytes(UInt_64 ty, UInt_64 nativeSz)
		{
			if (ty == 1)
				Return 1
			if (ty == 2)
				Return 1
			if (ty == 3)
				Return 1
			if (ty == 7)
				Return 1
			if (ty == 4)
				Return 2
			if (ty == 8)
				Return 2
			if (ty == 5)
				Return 4
			if (ty == 9)
				Return 4
			if (ty == 11)
				Return 4
			if (ty == 6)
				Return 8
			if (ty == 10)
				Return 8
			if (ty == 12)
				Return 8
			if (ty == 13)
				Return 8
			if (nativeSz == 0)
				Return 8
			if (nativeSz > 8)
				Return 8
			Return nativeSz
		}

		UInt_64 CwMask(UInt_64 bytes)
		{
			if (bytes >= 8)
				Return 18446744073709551615
			if (bytes == 0)
				Return 255
			Return Pow2(bytes * 8) - 1
		}

		UInt_64 CwSext(UInt_64 v, UInt_64 bytes)
		{
			UInt_64 mask = CwMask(bytes)
			v = v & mask
			if (bytes >= 8)
				Return v
			UInt_64 sign = Pow2(bytes * 8 - 1)
			if ((v & sign) != 0)
				v = v | (18446744073709551615 - mask)
			Return v
		}

		UInt_64 CastWatch(UInt_64 bits, UInt_64 srcTy, UInt_64 dstTy, UInt_64 nativeSz)
		{
			UInt_64 srcBytes = CwBytes(srcTy, nativeSz)
			if (srcTy == 0)
				srcTy = 6
			if (dstTy == 0)
				Return bits & CwMask(srcBytes)
			if (dstTy == 14)
			{
				UInt_64 nb = nativeSz
				if (nb == 0)
					nb = 8
				if (nb > 8)
					nb = 8
				Return bits & CwMask(nb)
			}
			UInt_64 srcFloat = 0
			UInt_64 fbits = 0
			UInt_64 ui = 0
			UInt_64 si = 0
			if (srcTy == 11)
			{
				fbits = F32ToF64Bits(bits)
				srcFloat = 1
			}
			elif (srcTy == 12)
			{
				fbits = bits
				srcFloat = 1
			}
			else
			{
				ui = bits & CwMask(srcBytes)
				if (CwSigned(srcTy) != 0)
				{
					si = CwSext(ui, srcBytes)
					ui = si
				}
				else
					si = ui
			}
			if (dstTy == 1)
			{
				if (srcFloat != 0)
				{
					if ((fbits & 9223372036854775807) != 0)
						Return 1
					Return 0
				}
				if (CwSigned(srcTy) != 0)
				{
					if (si != 0)
						Return 1
					Return 0
				}
				if (ui != 0)
					Return 1
				Return 0
			}
			if (dstTy == 11)
			{
				UInt_64 db = fbits
				if (srcFloat == 0)
					db = I64ToF64Bits(si)
				/* truncate f64 to f32 bits */
				UInt_64 sign = (db >> 63) & 1
				UInt_64 exp = (db >> 52) & 2047
				UInt_64 frac = (db >> 29) & 8388607
				UInt_64 e32 = 0
				if (exp == 2047)
					e32 = 255
				elif (exp <= 896)
					e32 = 0
				elif (exp >= 1151)
					e32 = 255
				else
					e32 = exp - 896
				UInt_64 out = sign * 2147483648
				out = out | (e32 * 8388608)
				out = out | frac
				Return out
			}
			if (dstTy == 12)
			{
				if (srcFloat != 0)
					Return fbits
				Return I64ToF64Bits(si)
			}
			UInt_64 dstBytes = CwBytes(dstTy, nativeSz)
			if (srcFloat != 0)
			{
				si = F64ToI64(fbits)
				if (CwSigned(dstTy) == 0)
				{
					if (si >= 9223372036854775808)
						si = 0
				}
				ui = si
			}
			elif (CwSigned(srcTy) != 0)
				ui = si
			Return ui & CwMask(dstBytes)
		}
	}
}
