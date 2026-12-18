/* DWARF line + locals — small native helper under $ORIGIN/lib. */
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_load(Char_8 *path)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_loaded()
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_row_count()
/* outLine/outAddr/outMeta are raw pointers (heap). UInt_64* stack slots are unreliable. */
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_lookup(UInt_64 ip, Char_8 *fileBuf, UInt_64 fileCap, UInt_64 outLine)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_addr_for_line(Char_8 *file, UInt_64 line, UInt_64 outAddr)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_next_line_addr(UInt_64 ip, UInt_64 outAddr)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_func_at(UInt_64 ip, Char_8 *nameBuf, UInt_64 nameCap)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_local_count(UInt_64 ip)
Extern "libarctyx_dwarf.so" UInt_64 arctx_dwarf_local_at(UInt_64 ip, UInt_64 index, Char_8 *nameBuf, UInt_64 nameCap, UInt_64 outMeta)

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

		UInt_64 Lookup(UInt_64 ip, Char_8 *fileBuf, UInt_64 fileCap, UInt_64 outLine)
		{
			Return arctx_dwarf_lookup(ip, fileBuf, fileCap, outLine)
		}

		UInt_64 AddrForLine(Char_8 *file, UInt_64 line, UInt_64 outAddr)
		{
			Return arctx_dwarf_addr_for_line(file, line, outAddr)
		}

		UInt_64 NextLineAddr(UInt_64 ip, UInt_64 outAddr)
		{
			Return arctx_dwarf_next_line_addr(ip, outAddr)
		}

		UInt_64 FuncAt(UInt_64 ip, Char_8 *nameBuf, UInt_64 nameCap)
		{
			Return arctx_dwarf_func_at(ip, nameBuf, nameCap)
		}

		UInt_64 LocalCount(UInt_64 ip)
		{
			Return arctx_dwarf_local_count(ip)
		}

		/* outMeta: heap address of 3×UInt_64 {rbp_off_bits, size, is_param}. */
		UInt_64 LocalAt(UInt_64 ip, UInt_64 index, Char_8 *nameBuf, UInt_64 nameCap, UInt_64 outMeta)
		{
			Return arctx_dwarf_local_at(ip, index, nameBuf, nameCap, outMeta)
		}
	}
}
