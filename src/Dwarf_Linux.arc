/* DWARF line + locals — small native helper under $ORIGIN/lib. */
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_load(Char_8 *path)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_loaded()
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_row_count()
/* C ABI still writes scalars through heap pointers. The wrappers return them. */
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_lookup(UInt_64 ip, Char_8 *fileBuf, UInt_64 fileCap, UInt_64 outLine)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_addr_for_line(Char_8 *file, UInt_64 line, UInt_64 outAddr)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_next_line_addr(UInt_64 ip, UInt_64 outAddr)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_func_at(UInt_64 ip, Char_8 *nameBuf, UInt_64 nameCap)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_local_count(UInt_64 ip)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_local_at(UInt_64 ip, UInt_64 index, Char_8 *nameBuf, UInt_64 nameCap, UInt_64 outMeta)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_local_type(UInt_64 ip, UInt_64 index, Char_8 *typeBuf, UInt_64 typeCap)
Extern "libarctyx_dwarf.so" UInt_64 arctx_fmt_f32(UInt_64 bits, Char_8 *buf, UInt_64 cap)
Extern "libarctyx_dwarf.so" UInt_64 arctx_fmt_f64(UInt_64 bits, Char_8 *buf, UInt_64 cap)
Extern "libarctyx_dwarf.so" UInt_64 arctx_cast_watch(UInt_64 bits, UInt_64 srcTy, UInt_64 dstTy, UInt_64 nativeSz)

Namespace ehs
{
	Namespace Dwarf
	{
		UInt_64 Load(Char_8 *path)
		{
			Return arctx_dwarf_load(path)
		}

		UInt_64 Loaded()
		{
			Return arctx_dwarf_loaded()
		}

		UInt_64 RowCount()
		{
			Return arctx_dwarf_row_count()
		}

		UInt_64, UInt_64 Lookup(UInt_64 ip, Char_8 *fileBuf, UInt_64 fileCap)
		{
			UInt_64 lineBuf = Libc.Malloc(8)
			if (lineBuf == 0)
				Return 1, 0
			UInt_64 *lp = (UInt_64 *)lineBuf
			lp[0] = 0
			UInt_64 rc = arctx_dwarf_lookup(ip, fileBuf, fileCap, lineBuf)
			UInt_64 line = lp[0]
			Libc.Free(lineBuf)
			Return rc, line
		}

		UInt_64, UInt_64 AddrForLine(Char_8 *file, UInt_64 line)
		{
			UInt_64 addrBuf = Libc.Malloc(8)
			if (addrBuf == 0)
				Return 1, 0
			UInt_64 *ap = (UInt_64 *)addrBuf
			ap[0] = 0
			UInt_64 rc = arctx_dwarf_addr_for_line(file, line, addrBuf)
			UInt_64 addr = ap[0]
			Libc.Free(addrBuf)
			Return rc, addr
		}

		UInt_64, UInt_64 NextLineAddr(UInt_64 ip)
		{
			UInt_64 addrBuf = Libc.Malloc(8)
			if (addrBuf == 0)
				Return 1, 0
			UInt_64 *ap = (UInt_64 *)addrBuf
			ap[0] = 0
			UInt_64 rc = arctx_dwarf_next_line_addr(ip, addrBuf)
			UInt_64 addr = ap[0]
			Libc.Free(addrBuf)
			Return rc, addr
		}

		UInt_64 FuncAt(UInt_64 ip, Char_8 *nameBuf, UInt_64 nameCap)
		{
			Return arctx_dwarf_func_at(ip, nameBuf, nameCap)
		}

		UInt_64 LocalCount(UInt_64 ip)
		{
			Return arctx_dwarf_local_count(ip)
		}

		/* Returns status, rbp_off_bits, size, is_param. */
		UInt_64, UInt_64, UInt_64, UInt_64 LocalAt(UInt_64 ip, UInt_64 index, Char_8 *nameBuf, UInt_64 nameCap)
		{
			UInt_64 metaBuf = Libc.Malloc(24)
			if (metaBuf == 0)
				Return 1, 0, 8, 0
			UInt_64 *meta = (UInt_64 *)metaBuf
			meta[0] = 0
			meta[1] = 8
			meta[2] = 0
			UInt_64 rc = arctx_dwarf_local_at(ip, index, nameBuf, nameCap, metaBuf)
			UInt_64 offBits = meta[0]
			UInt_64 sz = meta[1]
			UInt_64 param = meta[2]
			Libc.Free(metaBuf)
			Return rc, offBits, sz, param
		}

		UInt_64 LocalType(UInt_64 ip, UInt_64 index, Char_8 *typeBuf, UInt_64 typeCap)
		{
			Return arctx_dwarf_local_type(ip, index, typeBuf, typeCap)
		}

		UInt_64 FmtF32(UInt_64 bits, Char_8 *buf, UInt_64 cap)
		{
			Return arctx_fmt_f32(bits, buf, cap)
		}

		UInt_64 FmtF64(UInt_64 bits, Char_8 *buf, UInt_64 cap)
		{
			Return arctx_fmt_f64(bits, buf, cap)
		}

		UInt_64 CastWatch(UInt_64 bits, UInt_64 srcTy, UInt_64 dstTy, UInt_64 nativeSz)
		{
			Return arctx_cast_watch(bits, srcTy, dstTy, nativeSz)
		}
	}
}
