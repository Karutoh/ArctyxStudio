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
			UInt_64 nameBuf = Libc.Malloc(32)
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
					Libc.Free(nameBuf)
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
			Libc.Free(nameBuf)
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
			UInt_64 alt = Libc.Malloc(32)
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
			UInt_64 nameBuf = Libc.Malloc(20)
			if (nameBuf == 0)
			{
				Libc.Free(alt)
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
								Libc.Free(nameBuf)
								Libc.Free(alt)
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
			Libc.Free(nameBuf)
			Libc.Free(alt)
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
				UInt_64 fname = Libc.Malloc(PATH_CAP)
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
				Libc.Free(fname)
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
			UInt_64 buf = Libc.Malloc(cap)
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
						Libc.Free(buf)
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
				Libc.Free(buf)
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
			if (g_buf != 0)
			{
				Libc.Free(g_buf)
				g_buf = 0
			}
			g_sz = 0
			Return
		}

		UInt_64 EnsureTables()
		{
			if (g_rows == 0)
				g_rows = Libc.Malloc(MAX_ROWS * 16)
			if (g_files == 0)
				g_files = Libc.Malloc(MAX_FILES * PATH_CAP)
			if (g_dirs == 0)
				g_dirs = Libc.Malloc(MAX_DIRS * PATH_CAP)
			if (g_rows == 0)
				Return 0
			if (g_files == 0)
				Return 0
			if (g_dirs == 0)
				Return 0
			Return 1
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
			UInt_64 offBuf = Libc.Malloc(8)
			UInt_64 szBuf = Libc.Malloc(8)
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
			Libc.Free(offBuf)
			Libc.Free(szBuf)
			if (rc != 0)
				Return 2
			if (g_line_sz == 0)
				Return 2
			if (ParseLines() != 0)
				Return 3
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
			Return 1
		}

		UInt_64 LocalCount(UInt_64 ip)
		{
			Return 0
		}

		UInt_64, UInt_64, UInt_64, UInt_64 LocalAt(UInt_64 ip, UInt_64 index, Char_8 *nameBuf, UInt_64 nameCap)
		{
			Return 1, 0, 8, 0
		}

		UInt_64 LocalType(UInt_64 ip, UInt_64 index, Char_8 *typeBuf, UInt_64 typeCap)
		{
			Return 1
		}

		UInt_64 FmtF32(UInt_64 bits, Char_8 *buf, UInt_64 cap)
		{
			if (buf != 0)
			{
				if (cap != 0)
					buf[0] = 0
			}
			Return 0
		}

		UInt_64 FmtF64(UInt_64 bits, Char_8 *buf, UInt_64 cap)
		{
			if (buf != 0)
			{
				if (cap != 0)
					buf[0] = 0
			}
			Return 0
		}

		UInt_64 CastWatch(UInt_64 bits, UInt_64 srcTy, UInt_64 dstTy, UInt_64 nativeSz)
		{
			Return bits
		}
	}
}
