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
			If (g_buf == 0)
				Return 0
			If (off >= g_sz)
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
			If (g_cur + n > g_lim)
				Return 0
			Return 1
		}

		UInt_64 Take8()
		{
			If (CurOk(1) == 0)
				Return 0
			UInt_64 v = ByteAt(g_cur)
			g_cur = g_cur + 1
			Return v
		}

		UInt_64 Take16()
		{
			If (CurOk(2) == 0)
				Return 0
			UInt_64 v = Rd16(g_cur)
			g_cur = g_cur + 2
			Return v
		}

		UInt_64 Take32()
		{
			If (CurOk(4) == 0)
				Return 0
			UInt_64 v = Rd32(g_cur)
			g_cur = g_cur + 4
			Return v
		}

		UInt_64 Take64()
		{
			If (CurOk(8) == 0)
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
				If ((b & 128) == 0)
					Return r
				s = s + 7
				If (s >= 64)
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
				If ((b & 128) == 0)
					Break
			}
			If (s < 64)
			{
				If ((b & 64) != 0)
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
			If (b < 128)
				Return b
			UInt_64 v = b
			UInt_64 inv = 0
			inv = inv - 256
			v = v + inv
			Return v
		}

		Void CopyZ(UInt_64 dst, UInt_64 src, UInt_64 cap)
		{
			If (dst == 0)
				Return
			Char_8 *d = (Char_8 *)dst
			If (src == 0)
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
				If (ch == 0)
					Return
				++i
			}
			d[cap - 1] = 0
			Return
		}

		UInt_64 NameEq(UInt_64 a, UInt_64 b)
		{
			If (a == 0)
				Return 0
			If (b == 0)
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
				If (ca != cb)
					Return 0
				If (ca == 0)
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
			If (f[0] == 0)
			{
				d[0] = 0
				Return
			}
			UInt_64 abs = 0
			If (f[0] == 47)
				abs = 1
			If (f[0] == 92)
				abs = 1
			If (dir == 0)
				abs = 1
			Else
			{
				Char_8 *dr = (Char_8 *)dir
				If (dr[0] == 0)
					abs = 1
			}
			If (abs != 0)
			{
				CopyZ(dst, file, PATH_CAP)
				Return
			}
			CopyZ(dst, dir, PATH_CAP)
			UInt_64 n = 0
			While (n + 1 < PATH_CAP)
			{
				If (d[n] == 0)
					Break
				++n
			}
			If (n != 0)
			{
				UInt_64 last = d[n - 1]
				last = last & 255
				If (last != 47)
				{
					If (last != 92)
					{
						If (n + 1 < PATH_CAP)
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
				If (ch == 0)
					Return
				++n
				++i
			}
			d[PATH_CAP - 1] = 0
			Return
		}

		Void PushRow(UInt_64 addr, UInt_64 file, UInt_64 line)
		{
			If (g_rows == 0)
				Return
			If (g_nrows >= MAX_ROWS)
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
			If (c0 == 47)
			{
				UInt_64 off = 0
				UInt_64 i = 1
				While (i < 8)
				{
					UInt_64 ch = ByteAt(sh + i)
					If (ch < 48)
						Break
					If (ch > 57)
						Break
					off = off * 10 + (ch - 48)
					++i
				}
				If (strtab != 0)
				{
					If (off < strsz)
						CopyZ(out, g_buf + strtab + off, cap)
				}
				Return 0
			}
			UInt_64 n = 0
			While (n < 8)
			{
				If (n + 1 >= cap)
					Break
				UInt_64 ch = ByteAt(sh + n)
				dst[n] = ch
				If (ch == 0)
					Return 0
				++n
			}
			dst[n] = 0
			Return 0
		}

		UInt_64 FindPe(Char_8 *want, UInt_64 outOff, UInt_64 outSz)
		{
			If (g_sz < 64)
				Return 1
			If (ByteAt(0) != 77)
				Return 1
			If (ByteAt(1) != 90)
				Return 1
			UInt_64 lfanew = Rd32(60)
			If (lfanew + 24 > g_sz)
				Return 1
			If (ByteAt(lfanew) != 80)
				Return 1
			If (ByteAt(lfanew + 1) != 69)
				Return 1
			UInt_64 coff = lfanew + 4
			UInt_64 nsec = Rd16(coff + 2)
			UInt_64 symptr = Rd32(coff + 8)
			UInt_64 nsyms = Rd32(coff + 12)
			UInt_64 optsz = Rd16(coff + 16)
			UInt_64 sect = coff + 20 + optsz
			UInt_64 strtab = 0
			UInt_64 strsz = 0
			If (symptr != 0)
			{
				UInt_64 st = symptr + nsyms * 18
				If (st + 4 <= g_sz)
				{
					strtab = st
					strsz = Rd32(st)
					If (strsz < 4)
						strtab = 0
					Elif (strtab + strsz > g_sz)
						strtab = 0
				}
			}
			If (sect + nsec * 40 > g_sz)
				Return 1
			UInt_64 nameBuf = ehs::Libc::Malloc(32)
			If (nameBuf == 0)
				Return 1
			UInt_64 i = 0
			While (i < nsec)
			{
				UInt_64 sh = sect + i * 40
				PeName(sh, strtab, strsz, nameBuf, 32)
				If (NameEq(nameBuf, want) != 0)
				{
					UInt_64 vsz = Rd32(sh + 8)
					UInt_64 rawsz = Rd32(sh + 16)
					UInt_64 rawptr = Rd32(sh + 20)
					UInt_64 use = rawsz
					If (vsz != 0)
					{
						If (vsz < use)
							use = vsz
					}
					ehs::Libc::Free(nameBuf)
					If (rawptr + use > g_sz)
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
			If (g_sz < 32)
				Return 1
			If (Rd32(0) != 4277009103)
				Return 1
			UInt_64 ncmds = Rd32(16)
			UInt_64 off = 32
			UInt_64 alt = ehs::Libc::Malloc(32)
			If (alt == 0)
				Return 1
			Char_8 *aw = (Char_8 *)alt
			aw[0] = 0
			If (want[0] == 46)
			{
				aw[0] = 95
				aw[1] = 95
				UInt_64 n = 1
				While (n + 1 < 32)
				{
					UInt_64 ch = want[n]
					ch = ch & 255
					aw[n + 1] = ch
					If (ch == 0)
						Break
					++n
				}
				aw[31] = 0
			}
			UInt_64 nameBuf = ehs::Libc::Malloc(20)
			If (nameBuf == 0)
			{
				ehs::Libc::Free(alt)
				Return 1
			}
			UInt_64 c = 0
			While (c < ncmds)
			{
				If (off + 8 > g_sz)
					Break
				UInt_64 cmd = Rd32(off)
				UInt_64 cmdsize = Rd32(off + 4)
				If (cmdsize < 8)
					Break
				If (off + cmdsize > g_sz)
					Break
				If (cmd == 25)
				{
					If (cmdsize >= 72)
					{
						UInt_64 nsects = Rd32(off + 64)
						UInt_64 s = 0
						While (s < nsects)
						{
							UInt_64 sh = off + 72 + s * 80
							If (sh + 80 > g_sz)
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
							If (hit == 0)
								hit = NameEq(nameBuf, alt)
							If (hit != 0)
							{
								UInt_64 size = Rd64(sh + 40)
								UInt_64 foff = Rd32(sh + 48)
								ehs::Libc::Free(nameBuf)
								ehs::Libc::Free(alt)
								If (foff + size > g_sz)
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
			If (g_sz < 64)
				Return 1
			If (ByteAt(0) != 127)
				Return 1
			UInt_64 shoff = Rd64(40)
			UInt_64 shentsize = Rd16(58)
			UInt_64 shnum = Rd16(60)
			UInt_64 shstrndx = Rd16(62)
			If (shoff == 0)
				Return 1
			If (shnum == 0)
				Return 1
			If (shentsize < 64)
				Return 1
			If (shstrndx >= shnum)
				Return 1
			If (shoff + shnum * shentsize > g_sz)
				Return 1
			UInt_64 shstr = shoff + shstrndx * shentsize
			UInt_64 strOff = Rd64(shstr + 24)
			UInt_64 strSize = Rd64(shstr + 32)
			If (strOff + strSize > g_sz)
				Return 1
			UInt_64 i = 0
			While (i < shnum)
			{
				UInt_64 sh = shoff + i * shentsize
				UInt_64 nameOff = Rd32(sh)
				If (nameOff < strSize)
				{
					If (NameEq(g_buf + strOff + nameOff, want) != 0)
					{
						UInt_64 off = Rd64(sh + 24)
						UInt_64 size = Rd64(sh + 32)
						If (off + size > g_sz)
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
			If (ByteAt(0) == 77)
			{
				If (ByteAt(1) == 90)
					Return FindPe(want, outOff, outSz)
			}
			If (Rd32(0) == 4277009103)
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
				If (unitLen < 6)
					Break
				If (g_cur + unitLen > g_lim)
					Break
				UInt_64 unitEnd = g_cur + unitLen
				UInt_64 ver = Take16()
				If (ver != 4)
					Return 1
				UInt_64 headerLen = Take32()
				UInt_64 headerEnd = g_cur + headerLen
				If (headerEnd > unitEnd)
					Return 1
				UInt_64 minInst = Take8()
				Take8()
				UInt_64 defaultStmt = Take8()
				UInt_64 lineBase = Sign8(Take8())
				UInt_64 lineRange = Take8()
				UInt_64 opcodeBase = Take8()
				If (opcodeBase == 0)
					Return 1
				If (lineRange == 0)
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
					If (ByteAt(g_cur) == 0)
						Break
					If (g_ndirs < MAX_DIRS)
					{
						Char_8 *dst = (Char_8 *)DirSlot(g_ndirs)
						UInt_64 n = 0
						While (g_cur < headerEnd)
						{
							UInt_64 ch = ByteAt(g_cur)
							If (ch == 0)
								Break
							If (n + 1 < PATH_CAP)
							{
								dst[n] = ch
								++n
							}
							g_cur = g_cur + 1
						}
						dst[n] = 0
						If (g_cur < headerEnd)
							g_cur = g_cur + 1
						g_ndirs = g_ndirs + 1
						unitDirs = unitDirs + 1
					}
					Else
					{
						While (g_cur < headerEnd)
						{
							If (ByteAt(g_cur) == 0)
								Break
							g_cur = g_cur + 1
						}
						If (g_cur < headerEnd)
							g_cur = g_cur + 1
						unitDirs = unitDirs + 1
					}
				}
				If (g_cur < headerEnd)
					g_cur = g_cur + 1
				UInt_64 fname = ehs::Libc::Malloc(PATH_CAP)
				If (fname == 0)
					Return 1
				While (g_cur < headerEnd)
				{
					If (ByteAt(g_cur) == 0)
						Break
					Char_8 *fn = (Char_8 *)fname
					UInt_64 n = 0
					While (g_cur < headerEnd)
					{
						UInt_64 ch = ByteAt(g_cur)
						If (ch == 0)
							Break
						If (n + 1 < PATH_CAP)
						{
							fn[n] = ch
							++n
						}
						g_cur = g_cur + 1
					}
					fn[n] = 0
					If (g_cur < headerEnd)
						g_cur = g_cur + 1
					UInt_64 dirIndex = ReadUleb()
					ReadUleb()
					ReadUleb()
					If (g_nfiles < MAX_FILES)
					{
						UInt_64 slot = FileSlot(g_nfiles)
						If (dirIndex >= 1)
						{
							If (dirIndex <= unitDirs)
							{
								UInt_64 di = dirBase + dirIndex - 1
								If (di < g_ndirs)
									JoinPath(slot, DirSlot(di), fname)
								Else
									CopyZ(slot, fname, PATH_CAP)
							}
							Else
								CopyZ(slot, fname, PATH_CAP)
						}
						Else
							CopyZ(slot, fname, PATH_CAP)
						g_nfiles = g_nfiles + 1
					}
				}
				ehs::Libc::Free(fname)
				If (g_cur < headerEnd)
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
					If (op >= opcodeBase)
					{
						UInt_64 adj = op - opcodeBase
						UInt_64 lineInc = AddSigned(lineBase, adj - (adj / lineRange) * lineRange)
						UInt_64 addrInc = adj / lineRange
						addr = addr + addrInc * minInst
						line = AddSigned(line, lineInc)
						PushRow(addr, file, line)
					}
					Elif (op == 0)
					{
						UInt_64 len = ReadUleb()
						UInt_64 extEnd = g_cur + len
						If (len == 0)
							Break
						If (extEnd > unitEnd)
							Break
						UInt_64 ext = Take8()
						If (ext == 1)
						{
							PushRow(addr, file, line)
							addr = 0
							file = 1
							line = 1
						}
						Elif (ext == 2)
						{
							If (len >= 9)
								addr = Take64()
						}
						g_cur = extEnd
					}
					Elif (op == 1)
						PushRow(addr, file, line)
					Elif (op == 2)
						addr = addr + ReadUleb() * minInst
					Elif (op == 3)
						line = AddSigned(line, ReadSleb())
					Elif (op == 4)
						file = ReadUleb()
					Elif (op == 5)
						ReadUleb()
					Elif (op == 6)
						defaultStmt = defaultStmt
					Elif (op == 8)
					{
						UInt_64 adj2 = 255 - opcodeBase
						addr = addr + (adj2 / lineRange) * minInst
					}
					Elif (op == 9)
						addr = addr + Take16()
					Elif (op == 12)
						ReadUleb()
				}
				g_lim = savedLim
				g_cur = unitEnd
			}
			If (g_nrows == 0)
				Return 1
			Return 0
		}

		UInt_64 ReadAll(Char_8 *path)
		{
			Char_8 mode[] = "rb"
			UInt_64 fp = fopen(path, mode)
			If (fp == 0)
				Return 0
			UInt_64 cap = 65536
			UInt_64 buf = ehs::Libc::Malloc(cap)
			If (buf == 0)
			{
				fclose(fp)
				Return 0
			}
			UInt_64 n = 0
			While (n < 67108864)
			{
				If (n + 4096 > cap)
				{
					UInt_64 ncap = cap * 2
					UInt_64 nb = realloc(buf, ncap)
					If (nb == 0)
					{
						ehs::Libc::Free(buf)
						fclose(fp)
						Return 0
					}
					buf = nb
					cap = ncap
				}
				UInt_64 got = fread(buf + n, 1, 4096, fp)
				If (got == 0)
					Break
				n = n + got
				If (got < 4096)
					Break
			}
			fclose(fp)
			If (n == 0)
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
			If (g_buf != 0)
			{
				ehs::Libc::Free(g_buf)
				g_buf = 0
			}
			g_sz = 0
			Return
		}

		UInt_64 EnsureTables()
		{
			If (g_rows == 0)
				g_rows = ehs::Libc::Malloc(MAX_ROWS * 16)
			If (g_files == 0)
				g_files = ehs::Libc::Malloc(MAX_FILES * PATH_CAP)
			If (g_dirs == 0)
				g_dirs = ehs::Libc::Malloc(MAX_DIRS * PATH_CAP)
			If (g_funcs == 0)
				g_funcs = ehs::Libc::Malloc(MAX_FUNCS * 160)
			If (g_locals == 0)
				g_locals = ehs::Libc::Malloc(MAX_LOCALS * 280)
			If (g_structs == 0)
				g_structs = ehs::Libc::Malloc(MAX_STRUCTS * STRUCT_SLOT)
			If (g_members == 0)
				g_members = ehs::Libc::Malloc(MAX_MEMBERS * MEMBER_SLOT)
			If (g_rows == 0)
				Return 0
			If (g_files == 0)
				Return 0
			If (g_dirs == 0)
				Return 0
			If (g_funcs == 0)
				Return 0
			If (g_locals == 0)
				Return 0
			If (g_structs == 0)
				Return 0
			If (g_members == 0)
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
			If (nameOff >= strSz)
				Return 0
			CopyZ(dst, g_buf + strOff + nameOff, NAME_CAP)
			Return 1
		}

		Void SkipForm(UInt_64 form, UInt_64 addrSize)
		{
			If (form == 1)
				g_cur = g_cur + addrSize
			Elif (form == 11)
				g_cur = g_cur + 1
			Elif (form == 12)
				g_cur = g_cur + 1
			Elif (form == 10)
			{
				UInt_64 n = Take8()
				g_cur = g_cur + n
			}
			Elif (form == 5)
				g_cur = g_cur + 2
			Elif (form == 6)
				g_cur = g_cur + 4
			Elif (form == 19)
				g_cur = g_cur + 4
			Elif (form == 14)
				g_cur = g_cur + 4
			Elif (form == 23)
				g_cur = g_cur + 4
			Elif (form == 7)
				g_cur = g_cur + 8
			Elif (form == 20)
				g_cur = g_cur + 8
			Elif (form == 8)
			{
				While (g_cur < g_lim)
				{
					UInt_64 ch = Take8()
					If (ch == 0)
						Break
				}
			}
			Elif (form == 9)
			{
				UInt_64 n = ReadUleb()
				g_cur = g_cur + n
			}
			Elif (form == 24)
			{
				UInt_64 n2 = ReadUleb()
				g_cur = g_cur + n2
			}
			Elif (form == 15)
				ReadUleb()
			Elif (form == 13)
				ReadSleb()
			Elif (form == 25)
				g_cur = g_cur
			If (g_cur > g_lim)
				g_cur = g_lim
			Return
		}

		UInt_64 ParseDebugInfo(UInt_64 infoOff, UInt_64 infoSz, UInt_64 abbOff, UInt_64 abbSz, UInt_64 strOff, UInt_64 strSz)
		{
			g_nfuncs = 0
			g_nlocals = 0
			g_nstructs = 0
			g_nmembers = 0
			If (infoSz == 0)
				Return 1
			If (abbSz == 0)
				Return 1
			UInt_64 tab = ehs::Libc::Malloc(MAX_ABBREV * 80)
			UInt_64 types = ehs::Libc::Malloc(MAX_TYPES * 144)
			If (tab == 0)
				Return 1
			If (types == 0)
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
				If (code == 0)
					Break
				If (ntab >= MAX_ABBREV)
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
					If (at == 0)
					{
						If (form == 0)
							Break
					}
					If (nat[0] < MAX_ATTR)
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
			If (g_cur + 11 > g_lim)
			{
				ehs::Libc::Free(tab)
				ehs::Libc::Free(types)
				Return 1
			}
			UInt_64 unitLen = Take32()
			If (unitLen < 7)
			{
				ehs::Libc::Free(tab)
				ehs::Libc::Free(types)
				Return 1
			}
			UInt_64 unitEnd = g_cur + unitLen
			If (unitEnd > g_lim)
				unitEnd = g_lim
			g_lim = unitEnd
			UInt_64 ver = Take16()
			Take32()
			UInt_64 addrSize = Take8()
			If (ver != 4)
			{
				ehs::Libc::Free(tab)
				ehs::Libc::Free(types)
				Return 1
			}
			If (addrSize != 8)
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
				If (code == 0)
				{
					If (depth != 0)
					{
						depth = depth - 1
						If (depth == 1)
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
					If (cw[0] == code)
					{
						foundAb = 1
						abSlot = tab + abi * 80
						Break
					}
					++abi
				}
				If (foundAb == 0)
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
					If (at == 3)
					{
						If (form == 14)
						{
							UInt_64 noff = Take32()
							StrAt(strOff, strSz, noff, name)
						}
						Else
							SkipForm(form, addrSize)
					}
					Elif (at == 17)
					{
						If (form == 1)
						{
							lowPc = Take64()
							haveLow = 1
						}
						Else
							SkipForm(form, addrSize)
					}
					Elif (at == 18)
					{
						If (form == 7)
						{
							highRaw = Take64()
							haveHigh = 1
						}
						Else
							SkipForm(form, addrSize)
					}
					Elif (at == 73)
					{
						If (form == 19)
							typeRef = Take32()
						Else
							SkipForm(form, addrSize)
					}
					Elif (at == 11)
					{
						If (form == 11)
							byteSize = Take8()
						Elif (form == 5)
							byteSize = Take16()
						Elif (form == 15)
							byteSize = ReadUleb()
						Else
							SkipForm(form, addrSize)
					}
					Elif (at == 56)
					{
						If (form == 15)
						{
							memOff = ReadUleb()
							haveMemOff = 1
						}
						Elif (form == 11)
						{
							memOff = Take8()
							haveMemOff = 1
						}
						Elif (form == 5)
						{
							memOff = Take16()
							haveMemOff = 1
						}
						Elif (form == 6)
						{
							memOff = Take32()
							haveMemOff = 1
						}
						Else
							SkipForm(form, addrSize)
					}
					Elif (at == 2)
					{
						If (form == 24)
						{
							UInt_64 n = ReadUleb()
							UInt_64 exprEnd = g_cur + n
							If (n >= 2)
							{
								UInt_64 op = Take8()
								If (op == 145)
								{
									rbpOff = ReadSleb()
									haveFb = 1
								}
							}
							g_cur = exprEnd
							If (g_cur > g_lim)
								g_cur = g_lim
						}
						Else
							SkipForm(form, addrSize)
					}
					Else
						SkipForm(form, addrSize)
					++ai
				}
				If (tag == 36)
				{
					If (ntypes < MAX_TYPES)
					{
						UInt_64 ts = types + ntypes * 144
						UInt_32 *die = (UInt_32 *)ts
						die[0] = dieOff
						UInt_32 *sz = (UInt_32 *)(ts + 4)
						If (byteSize == 0)
							sz[0] = 8
						Else
							sz[0] = byteSize
						If (name[0] == 0)
						{
							Char_8 defTy[] = "UInt_64"
							CopyZ(ts + 16, defTy, NAME_CAP)
						}
						Else
							CopyZ(ts + 16, name, NAME_CAP)
						ntypes = ntypes + 1
					}
				}
				Elif (tag == 19)
				{
					If (ntypes < MAX_TYPES)
					{
						UInt_64 ts = types + ntypes * 144
						UInt_32 *die = (UInt_32 *)ts
						die[0] = dieOff
						UInt_32 *sz = (UInt_32 *)(ts + 4)
						If (byteSize == 0)
							sz[0] = 8
						Else
							sz[0] = byteSize
						If (name[0] == 0)
						{
							Char_8 defTyS[] = "UInt_64"
							CopyZ(ts + 16, defTyS, NAME_CAP)
						}
						Else
							CopyZ(ts + 16, name, NAME_CAP)
						ntypes = ntypes + 1
					}
					If (g_nstructs < MAX_STRUCTS)
					{
						UInt_64 ss = StructSlot(g_nstructs)
						If (name[0] == 0)
						{
							Char_8 qS[] = "?"
							CopyZ(ss, qS, NAME_CAP)
						}
						Else
							CopyZ(ss, name, NAME_CAP)
						UInt_64 *sw = (UInt_64 *)(ss + 128)
						If (byteSize == 0)
							sw[0] = 8
						Else
							sw[0] = byteSize
						sw[1] = g_nmembers
						sw[2] = 0
						curStruct = g_nstructs
						g_nstructs = g_nstructs + 1
					}
				}
				Elif (tag == 13)
				{
					If (curStruct < g_nstructs)
					{
						If (g_nmembers < MAX_MEMBERS)
						{
							UInt_64 ms = MemberSlot(g_nmembers)
							If (name[0] == 0)
							{
								Char_8 qM[] = "?"
								CopyZ(ms, qM, NAME_CAP)
							}
							Else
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
								If (dieOffM == typeRef)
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
							If (haveMemOff != 0)
								mw[0] = memOff
							Else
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
				Elif (tag == 46)
				{
					If (haveLow != 0)
					{
						If (g_nfuncs < MAX_FUNCS)
						{
							UInt_64 fs = FuncSlot(g_nfuncs)
							If (name[0] == 0)
							{
								Char_8 q[] = "?"
								CopyZ(fs, q, NAME_CAP)
							}
							Else
								CopyZ(fs, name, NAME_CAP)
							UInt_64 *pw = (UInt_64 *)(fs + 128)
							pw[0] = lowPc
							If (haveHigh != 0)
								pw[1] = lowPc + highRaw
							Else
								pw[1] = lowPc
							UInt_32 *lw = (UInt_32 *)(fs + 144)
							lw[0] = g_nlocals
							lw[1] = 0
							curFunc = g_nfuncs
							g_nfuncs = g_nfuncs + 1
						}
					}
				}
				Elif (tag == 52)
				{
					If (haveFb != 0)
					{
						If (curFunc < g_nfuncs)
						{
							If (g_nlocals < MAX_LOCALS)
							{
								UInt_64 ls = LocalSlot(g_nlocals)
								If (name[0] == 0)
								{
									Char_8 q2[] = "?"
									CopyZ(ls, q2, NAME_CAP)
								}
								Else
									CopyZ(ls, name, NAME_CAP)
								UInt_64 tsz = 8
								Char_8 tname[128]
								Char_8 defTy2[] = "UInt_64"
								CopyZ(tname, defTy2, NAME_CAP)
								UInt_64 ti = 0
								While (ti < ntypes)
								{
									UInt_32 *die = (UInt_32 *)(types + ti * 144)
									If (die[0] == typeRef)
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
				Elif (tag == 5)
				{
					If (haveFb != 0)
					{
						If (curFunc < g_nfuncs)
						{
							If (g_nlocals < MAX_LOCALS)
							{
								UInt_64 ls = LocalSlot(g_nlocals)
								If (name[0] == 0)
								{
									Char_8 q3[] = "?"
									CopyZ(ls, q3, NAME_CAP)
								}
								Else
									CopyZ(ls, name, NAME_CAP)
								UInt_64 tsz = 8
								Char_8 tname[128]
								Char_8 defTy3[] = "UInt_64"
								CopyZ(tname, defTy3, NAME_CAP)
								UInt_64 ti = 0
								While (ti < ntypes)
								{
									UInt_32 *die = (UInt_32 *)(types + ti * 144)
									If (die[0] == typeRef)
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
				If (chd[0] != 0)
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
					If (dieOffR == typeRefR)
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
				If (ip >= pw[0])
				{
					If (ip < pw[1])
						Return i
				}
				++i
			}
			Return MAX_FUNCS
		}

		UInt_64 Load(Char_8 *path)
		{
			Reset()
			If (path == 0)
				Return 1
			If (path[0] == 0)
				Return 1
			If (EnsureTables() == 0)
				Return 1
			If (ReadAll(path) == 0)
				Return 1
			UInt_64 offBuf = ehs::Libc::Malloc(8)
			UInt_64 szBuf = ehs::Libc::Malloc(8)
			If (offBuf == 0)
				Return 2
			If (szBuf == 0)
				Return 2
			Char_8 want[] = ".debug_line"
			UInt_64 rc = FindSection(want, offBuf, szBuf)
			UInt_64 *op = (UInt_64 *)offBuf
			UInt_64 *sp = (UInt_64 *)szBuf
			g_line_off = op[0]
			g_line_sz = sp[0]
			ehs::Libc::Free(offBuf)
			ehs::Libc::Free(szBuf)
			If (rc != 0)
				Return 2
			If (g_line_sz == 0)
				Return 2
			If (ParseLines() != 0)
				Return 3
			UInt_64 infoOff = 0
			UInt_64 infoSz = 0
			UInt_64 abbOff = 0
			UInt_64 abbSz = 0
			UInt_64 strOff = 0
			UInt_64 strSz = 0
			UInt_64 io = ehs::Libc::Malloc(8)
			UInt_64 isz = ehs::Libc::Malloc(8)
			If (io != 0)
			{
				If (isz != 0)
				{
					Char_8 infoN[] = ".debug_info"
					Char_8 abbN[] = ".debug_abbrev"
					Char_8 strN[] = ".debug_str"
					If (FindSection(infoN, io, isz) == 0)
					{
						UInt_64 *ip = (UInt_64 *)io
						UInt_64 *isp = (UInt_64 *)isz
						infoOff = ip[0]
						infoSz = isp[0]
					}
					If (FindSection(abbN, io, isz) == 0)
					{
						UInt_64 *ap = (UInt_64 *)io
						UInt_64 *asp = (UInt_64 *)isz
						abbOff = ap[0]
						abbSz = asp[0]
					}
					If (FindSection(strN, io, isz) == 0)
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
			If (infoSz != 0)
			{
				If (abbSz != 0)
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
			If (a == 0)
				Return 0
			If (b == 0)
				Return 0
			UInt_64 ia = 0
			UInt_64 ib = 0
			UInt_64 i = 0
			While (a[i] != 0)
			{
				UInt_64 ch = a[i]
				ch = ch & 255
				If (ch == 47)
					ia = i + 1
				If (ch == 92)
					ia = i + 1
				++i
			}
			i = 0
			While (b[i] != 0)
			{
				UInt_64 ch = b[i]
				ch = ch & 255
				If (ch == 47)
					ib = i + 1
				If (ch == 92)
					ib = i + 1
				++i
			}
			Char_8 *aa = a + ia
			Char_8 *bb = b + ib
			Return NameEq(aa, bb)
		}

		UInt_64, UInt_64 Lookup(UInt_64 ip, Char_8 *fileBuf, UInt_64 fileCap)
		{
			If (g_loaded == 0)
				Return 1, 0
			If (g_nrows == 0)
				Return 1, 0
			UInt_64 best = 0
			UInt_64 found = 0
			UInt_64 i = 0
			While (i < g_nrows)
			{
				If (RowAddr(i) > ip)
					Break
				best = i
				found = 1
				++i
			}
			If (found == 0)
			{
				UInt_64 first = RowAddr(0)
				If (ip < first)
				{
					If (first - ip <= 65536)
					{
						best = 0
						found = 1
					}
				}
			}
			If (found == 0)
				Return 1, 0
			If (ip > RowAddr(g_nrows - 1))
				Return 1, 0
			UInt_64 fi = RowFile(best)
			If (fi == 0)
				Return 1, 0
			If (fi > g_nfiles)
				Return 1, 0
			If (fileBuf != 0)
			{
				If (fileCap != 0)
					CopyZ(fileBuf, FileSlot(fi - 1), fileCap)
			}
			Return 0, RowLine(best)
		}

		UInt_64, UInt_64 AddrForLine(Char_8 *file, UInt_64 line)
		{
			If (g_loaded == 0)
				Return 1, 0
			If (file == 0)
				Return 1, 0
			If (line < 1)
				Return 1, 0
			UInt_64 fileIdx = 0
			UInt_64 i = 0
			While (i < g_nfiles)
			{
				Char_8 *nm = (Char_8 *)FileSlot(i)
				If (NameEq(nm, file) != 0)
				{
					fileIdx = i + 1
					Break
				}
				If (BaseEq(nm, file) != 0)
				{
					fileIdx = i + 1
					Break
				}
				++i
			}
			If (fileIdx == 0)
				Return 1, 0
			i = 0
			While (i < g_nrows)
			{
				If (RowFile(i) == fileIdx)
				{
					If (RowLine(i) == line)
						Return 0, RowAddr(i)
				}
				++i
			}
			UInt_64 best = 0
			UInt_64 bestDist = 4294967295
			UInt_64 have = 0
			UInt_64 next = 0
			UInt_64 nextDist = 4294967295
			UInt_64 haveNext = 0
			i = 0
			While (i < g_nrows)
			{
				If (RowFile(i) == fileIdx)
				{
					UInt_64 rl = RowLine(i)
					UInt_64 dist = 0
					If (rl >= line)
					{
						dist = rl - line
						If (haveNext == 0)
						{
							next = i
							nextDist = dist
							haveNext = 1
						}
						Elif (dist < nextDist)
						{
							next = i
							nextDist = dist
						}
					}
					Else
						dist = line - rl
					If (have == 0)
					{
						best = i
						bestDist = dist
						have = 1
					}
					Elif (dist < bestDist)
					{
						best = i
						bestDist = dist
					}
				}
				++i
			}
			If (haveNext != 0)
				Return 0, RowAddr(next)
			If (have == 0)
				Return 1, 0
			Return 0, RowAddr(best)
		}

		UInt_64, UInt_64 NextLineAddr(UInt_64 ip)
		{
			If (g_loaded == 0)
				Return 1, 0
			UInt_64 cur = 0
			UInt_64 have = 0
			UInt_64 i = 0
			While (i < g_nrows)
			{
				If (RowAddr(i) <= ip)
				{
					If (have == 0)
					{
						cur = i
						have = 1
					}
					Elif (RowAddr(i) >= RowAddr(cur))
						cur = i
				}
				++i
			}
			If (have == 0)
				Return 1, 0
			UInt_64 curLine = RowLine(cur)
			UInt_64 curFile = RowFile(cur)
			UInt_64 best = 0
			UInt_64 got = 0
			i = 0
			While (i < g_nrows)
			{
				If (RowAddr(i) > ip)
				{
					UInt_64 same = 0
					If (RowLine(i) == curLine)
					{
						If (RowFile(i) == curFile)
							same = 1
					}
					If (same == 0)
					{
						If (got == 0)
						{
							best = i
							got = 1
						}
						Elif (RowAddr(i) < RowAddr(best))
							best = i
					}
				}
				++i
			}
			If (got == 0)
				Return 1, 0
			Return 0, RowAddr(best)
		}

		UInt_64 FuncAt(UInt_64 ip, Char_8 *nameBuf, UInt_64 nameCap)
		{
			If (g_loaded == 0)
				Return 1
			UInt_64 fi = FuncIndexAt(ip)
			If (fi >= g_nfuncs)
				Return 1
			If (nameBuf != 0)
			{
				If (nameCap != 0)
					CopyZ(nameBuf, FuncSlot(fi), nameCap)
			}
			Return 0
		}

		UInt_64 LocalCount(UInt_64 ip)
		{
			If (g_loaded == 0)
				Return 0
			UInt_64 fi = FuncIndexAt(ip)
			If (fi >= g_nfuncs)
				Return 0
			UInt_32 *lw = (UInt_32 *)(FuncSlot(fi) + 148)
			Return lw[0]
		}

		UInt_64, UInt_64, UInt_64, UInt_64 LocalAt(UInt_64 ip, UInt_64 index, Char_8 *nameBuf, UInt_64 nameCap)
		{
			If (g_loaded == 0)
				Return 1, 0, 8, 0
			UInt_64 fi = FuncIndexAt(ip)
			If (fi >= g_nfuncs)
				Return 1, 0, 8, 0
			UInt_32 *l0 = (UInt_32 *)(FuncSlot(fi) + 144)
			UInt_32 *ln = (UInt_32 *)(FuncSlot(fi) + 148)
			If (index >= ln[0])
				Return 1, 0, 8, 0
			UInt_64 ls = LocalSlot(l0[0] + index)
			If (nameBuf != 0)
			{
				If (nameCap != 0)
					CopyZ(nameBuf, ls, nameCap)
			}
			UInt_64 *ow = (UInt_64 *)(ls + 256)
			UInt_64 sz = ow[1]
			If (sz == 0)
				sz = 8
			Return 0, ow[0], sz, ow[2]
		}

		UInt_64 LocalType(UInt_64 ip, UInt_64 index, Char_8 *typeBuf, UInt_64 typeCap)
		{
			If (g_loaded == 0)
				Return 1
			UInt_64 fi = FuncIndexAt(ip)
			If (fi >= g_nfuncs)
				Return 1
			UInt_32 *l0 = (UInt_32 *)(FuncSlot(fi) + 144)
			UInt_32 *ln = (UInt_32 *)(FuncSlot(fi) + 148)
			If (index >= ln[0])
				Return 1
			UInt_64 ls = LocalSlot(l0[0] + index)
			If (typeBuf != 0)
			{
				If (typeCap != 0)
					CopyZ(typeBuf, ls + 128, typeCap)
			}
			Return 0
		}

		UInt_64 TypeBareName(Char_8 *dst, Char_8 *src, UInt_64 cap)
		{
			If (dst == 0)
				Return 0
			dst[0] = 0
			If (src == 0)
				Return 0
			UInt_64 i = 0
			UInt_64 n = 0
			While (i + 1 < cap)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				If (ch == 0)
					Break
				If (ch != 42)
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
			If (name == 0)
				Return MAX_STRUCTS
			Char_8 bare[128]
			TypeBareName(bare, name, 128)
			If (bare[0] == 0)
				Return MAX_STRUCTS
			UInt_64 i = 0
			While (i < g_nstructs)
			{
				If (NameEq(StructSlot(i), bare) != 0)
					Return i
				++i
			}
			Return MAX_STRUCTS
		}

		UInt_64 TypeIsStruct(Char_8 *name)
		{
			If (StructIndexByName(name) < g_nstructs)
				Return 1
			Return 0
		}

		UInt_64 TypeMemberCount(Char_8 *name)
		{
			UInt_64 si = StructIndexByName(name)
			If (si >= g_nstructs)
				Return 0
			UInt_64 *sw = (UInt_64 *)(StructSlot(si) + 128)
			Return sw[2]
		}

		UInt_64 TypeMemberAt(Char_8 *typeName, UInt_64 index, Char_8 *nameBuf, UInt_64 nameCap, Char_8 *typeBuf, UInt_64 typeCap)
		{
			UInt_64 si = StructIndexByName(typeName)
			If (si >= g_nstructs)
				Return 1
			UInt_64 *sw = (UInt_64 *)(StructSlot(si) + 128)
			If (index >= sw[2])
				Return 1
			UInt_64 ms = MemberSlot(sw[1] + index)
			If (nameBuf != 0)
			{
				If (nameCap != 0)
					CopyZ(nameBuf, ms, nameCap)
			}
			If (typeBuf != 0)
			{
				If (typeCap != 0)
					CopyZ(typeBuf, ms + 128, typeCap)
			}
			Return 0
		}

		UInt_64 TypeMemberOff(Char_8 *name, UInt_64 index)
		{
			UInt_64 si = StructIndexByName(name)
			If (si >= g_nstructs)
				Return 0
			UInt_64 *sw = (UInt_64 *)(StructSlot(si) + 128)
			If (index >= sw[2])
				Return 0
			UInt_64 ms = MemberSlot(sw[1] + index)
			UInt_64 *mw = (UInt_64 *)(ms + 256)
			Return mw[0]
		}

		UInt_64 TypeMemberSize(Char_8 *name, UInt_64 index)
		{
			UInt_64 si = StructIndexByName(name)
			If (si >= g_nstructs)
				Return 8
			UInt_64 *sw = (UInt_64 *)(StructSlot(si) + 128)
			If (index >= sw[2])
				Return 8
			UInt_64 ms = MemberSlot(sw[1] + index)
			UInt_64 *mw = (UInt_64 *)(ms + 256)
			If (mw[1] == 0)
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
			If (exp == 255)
			{
				out = out | 9218868437227405312
				If (frac != 0)
					out = out | 2251799813685248
				Return out
			}
			If (exp == 0)
			{
				If (frac == 0)
					Return out
				UInt_64 e = 127
				While (frac < 8388608)
				{
					frac = frac * 2
					If (e == 0)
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
			If (exp == 0)
				Return 0
			If (exp == 2047)
				Return 0
			UInt_64 mant = frac | 4503599627370496
			UInt_64 e = exp - 1023
			UInt_64 mag = 0
			If (e >= 52)
			{
				UInt_64 sh = e - 52
				If (sh >= 64)
					mag = 9223372036854775807
				Else
					mag = mant * Pow2(sh)
			}
			Else
			{
				UInt_64 sh = 52 - e
				mag = mant / Pow2(sh)
			}
			If (sign != 0)
			{
				UInt_64 z = 0
				Return z - mag
			}
			Return mag
		}

		UInt_64 I64ToF64Bits(UInt_64 v)
		{
			If (v == 0)
				Return 0
			UInt_64 sign = 0
			UInt_64 mag = v
			If (v >= 9223372036854775808)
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
			If (e >= 52)
			{
				UInt_64 sh = e - 52
				mant = mag / Pow2(sh)
			}
			Else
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
			If (buf == 0)
				Return p
			If (p + 1 >= cap)
				Return p
			buf[p] = ch
			Return p + 1
		}

		UInt_64 AppendUDec(Char_8 *buf, UInt_64 cap, UInt_64 p, UInt_64 v)
		{
			If (v == 0)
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
			If (buf == 0)
				Return 0
			If (cap < 2)
				Return 0
			buf[0] = 0
			UInt_64 sign = (bits >> 63) & 1
			UInt_64 exp = (bits >> 52) & 2047
			UInt_64 frac = bits & 4503599627370495
			UInt_64 p = 0
			If (exp == 2047)
			{
				If (frac != 0)
				{
					p = AppendCh(buf, cap, p, 110)
					p = AppendCh(buf, cap, p, 97)
					p = AppendCh(buf, cap, p, 110)
				}
				Else
				{
					If (sign != 0)
						p = AppendCh(buf, cap, p, 45)
					p = AppendCh(buf, cap, p, 105)
					p = AppendCh(buf, cap, p, 110)
					p = AppendCh(buf, cap, p, 102)
				}
				buf[p] = 0
				Return p
			}
			If (sign != 0)
				p = AppendCh(buf, cap, p, 45)
			If (exp == 0)
			{
				If (frac == 0)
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
			If (exp != 0)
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
				If (exp != 0)
				{
					If (exp >= 1023)
					{
						UInt_64 sh = exp - 1023
						If (sh < 52)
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
					Elif (exp < 1023)
					{
						UInt_64 mant2 = frac | 4503599627370496
						UInt_64 rsh = 1023 - exp
						UInt_64 den = Pow2(52 + rsh)
						UInt_64 num2 = mant2
						UInt_64 dj = 0
						While (dj <= d)
						{
							num2 = num2 * 10
							If (num2 / den > 9)
								Break
							++dj
						}
						scaled = (num2 / den) % 10
					}
				}
				If (d == 0)
				{
					p = AppendCh(buf, cap, p, 46)
					started = 1
				}
				p = AppendCh(buf, cap, p, 48 + scaled)
				If (scaled != 0)
					any = 1
				++d
				If (tmp == ipBits)
				{
					If (remain == 0)
						Break
				}
			}
			If (started != 0)
			{
				If (any == 0)
					p = fracStart
			}
			buf[p] = 0
			If (e != 0)
				e = e
			Return p
		}

		UInt_64 FmtF32(UInt_64 bits, Char_8 *buf, UInt_64 cap)
		{
			Return FmtF64(F32ToF64Bits(bits), buf, cap)
		}

		UInt_64 CwSigned(UInt_64 ty)
		{
			If (ty == 7)
				Return 1
			If (ty == 8)
				Return 1
			If (ty == 9)
				Return 1
			If (ty == 10)
				Return 1
			Return 0
		}

		UInt_64 CwBytes(UInt_64 ty, UInt_64 nativeSz)
		{
			If (ty == 1)
				Return 1
			If (ty == 2)
				Return 1
			If (ty == 3)
				Return 1
			If (ty == 7)
				Return 1
			If (ty == 4)
				Return 2
			If (ty == 8)
				Return 2
			If (ty == 5)
				Return 4
			If (ty == 9)
				Return 4
			If (ty == 11)
				Return 4
			If (ty == 6)
				Return 8
			If (ty == 10)
				Return 8
			If (ty == 12)
				Return 8
			If (ty == 13)
				Return 8
			If (nativeSz == 0)
				Return 8
			If (nativeSz > 8)
				Return 8
			Return nativeSz
		}

		UInt_64 CwMask(UInt_64 bytes)
		{
			If (bytes >= 8)
				Return 18446744073709551615
			If (bytes == 0)
				Return 255
			Return Pow2(bytes * 8) - 1
		}

		UInt_64 CwSext(UInt_64 v, UInt_64 bytes)
		{
			UInt_64 mask = CwMask(bytes)
			v = v & mask
			If (bytes >= 8)
				Return v
			UInt_64 sign = Pow2(bytes * 8 - 1)
			If ((v & sign) != 0)
				v = v | (18446744073709551615 - mask)
			Return v
		}

		UInt_64 CastWatch(UInt_64 bits, UInt_64 srcTy, UInt_64 dstTy, UInt_64 nativeSz)
		{
			UInt_64 srcBytes = CwBytes(srcTy, nativeSz)
			If (srcTy == 0)
				srcTy = 6
			If (dstTy == 0)
				Return bits & CwMask(srcBytes)
			If (dstTy == 14)
			{
				UInt_64 nb = nativeSz
				If (nb == 0)
					nb = 8
				If (nb > 8)
					nb = 8
				Return bits & CwMask(nb)
			}
			UInt_64 srcFloat = 0
			UInt_64 fbits = 0
			UInt_64 ui = 0
			UInt_64 si = 0
			If (srcTy == 11)
			{
				fbits = F32ToF64Bits(bits)
				srcFloat = 1
			}
			Elif (srcTy == 12)
			{
				fbits = bits
				srcFloat = 1
			}
			Else
			{
				ui = bits & CwMask(srcBytes)
				If (CwSigned(srcTy) != 0)
				{
					si = CwSext(ui, srcBytes)
					ui = si
				}
				Else
					si = ui
			}
			If (dstTy == 1)
			{
				If (srcFloat != 0)
				{
					If ((fbits & 9223372036854775807) != 0)
						Return 1
					Return 0
				}
				If (CwSigned(srcTy) != 0)
				{
					If (si != 0)
						Return 1
					Return 0
				}
				If (ui != 0)
					Return 1
				Return 0
			}
			If (dstTy == 11)
			{
				UInt_64 db = fbits
				If (srcFloat == 0)
					db = I64ToF64Bits(si)
				/* truncate f64 to f32 bits */
				UInt_64 sign = (db >> 63) & 1
				UInt_64 exp = (db >> 52) & 2047
				UInt_64 frac = (db >> 29) & 8388607
				UInt_64 e32 = 0
				If (exp == 2047)
					e32 = 255
				Elif (exp <= 896)
					e32 = 0
				Elif (exp >= 1151)
					e32 = 255
				Else
					e32 = exp - 896
				UInt_64 out = sign * 2147483648
				out = out | (e32 * 8388608)
				out = out | frac
				Return out
			}
			If (dstTy == 12)
			{
				If (srcFloat != 0)
					Return fbits
				Return I64ToF64Bits(si)
			}
			UInt_64 dstBytes = CwBytes(dstTy, nativeSz)
			If (srcFloat != 0)
			{
				si = F64ToI64(fbits)
				If (CwSigned(dstTy) == 0)
				{
					If (si >= 9223372036854775808)
						si = 0
				}
				ui = si
			}
			Elif (CwSigned(srcTy) != 0)
				ui = si
			Return ui & CwMask(dstBytes)
		}
	}
}
