/* Minimal DWARF 4 .debug_line + .debug_info reader for Arctyx-emitted ELF. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum {
	DW_MAX_FILES = 64,
	DW_MAX_DIRS = 32,
	DW_MAX_ROWS = 8192,
	DW_PATH = 512,
	DW_MAX_FUNCS = 256,
	DW_MAX_LOCALS = 2048,
	DW_MAX_ABBREV = 64,
	DW_MAX_ATTR = 16,
	DW_MAX_TYPES = 128,
	DW_NAME = 128
};

struct DwarfFile
{
	char name[DW_PATH];
};

struct DwarfRow
{
	uint64_t addr;
	uint32_t file;
	uint32_t line;
};

struct DwarfLocal
{
	char name[DW_NAME];
	char type_name[DW_NAME];
	int32_t rbp_off;
	uint32_t size;
	uint8_t is_param;
	uint32_t func;
};

struct DwarfFunc
{
	char name[DW_NAME];
	uint64_t low;
	uint64_t high; /* exclusive end VA */
	uint32_t local0;
	uint32_t local_n;
};

struct DwarfAbbrev
{
	uint32_t code;
	uint16_t tag;
	uint8_t children;
	uint16_t at[DW_MAX_ATTR];
	uint16_t form[DW_MAX_ATTR];
	uint8_t nat;
};

struct DwarfType
{
	uint32_t die_off;
	uint32_t size;
	uint8_t encoding;
	char name[DW_NAME];
};

static struct DwarfFile g_files[DW_MAX_FILES];
static char g_dirs[DW_MAX_DIRS][DW_PATH];
static uint32_t g_nfiles;
static uint32_t g_ndirs;
static struct DwarfRow g_rows[DW_MAX_ROWS];
static uint32_t g_nrows;
static struct DwarfFunc g_funcs[DW_MAX_FUNCS];
static uint32_t g_nfuncs;
static struct DwarfLocal g_locals[DW_MAX_LOCALS];
static uint32_t g_nlocals;
static int g_loaded;

static void CopyPath(char *dst, size_t cap, const char *src)
{
	if (!dst || cap == 0)
		return;
	if (!src)
	{
		dst[0] = 0;
		return;
	}
	snprintf(dst, cap, "%s", src);
}

static void JoinPath(char *dst, size_t cap, const char *dir, const char *file)
{
	if (!dst || cap == 0)
		return;
	if (!file || !file[0])
	{
		dst[0] = 0;
		return;
	}
	if (!dir || !dir[0] || file[0] == '/')
	{
		CopyPath(dst, cap, file);
		return;
	}
	size_t dl = strlen(dir);
	if (dl > 0 && dir[dl - 1] == '/')
		snprintf(dst, cap, "%s%s", dir, file);
	else
		snprintf(dst, cap, "%s/%s", dir, file);
}

static uint64_t ReadUleb(const uint8_t **p, const uint8_t *end)
{
	uint64_t r = 0;
	unsigned s = 0;
	while (*p < end)
	{
		uint8_t b = *(*p)++;
		r |= (uint64_t)(b & 0x7f) << s;
		if (!(b & 0x80))
			break;
		s += 7;
	}
	return r;
}

static int64_t ReadSleb(const uint8_t **p, const uint8_t *end)
{
	uint64_t r = 0;
	unsigned s = 0;
	uint8_t b = 0;
	while (*p < end)
	{
		b = *(*p)++;
		r |= (uint64_t)(b & 0x7f) << s;
		s += 7;
		if (!(b & 0x80))
			break;
	}
	if (s < 64 && (b & 0x40))
		r |= (~0ull) << s;
	return (int64_t)r;
}

static uint16_t Ru16(const uint8_t **p)
{
	uint16_t v = (uint16_t)(*p)[0] | ((uint16_t)(*p)[1] << 8);
	*p += 2;
	return v;
}

static uint32_t Ru32(const uint8_t **p)
{
	uint32_t v = (uint32_t)(*p)[0] | ((uint32_t)(*p)[1] << 8) |
		((uint32_t)(*p)[2] << 16) | ((uint32_t)(*p)[3] << 24);
	*p += 4;
	return v;
}

static uint64_t Ru64(const uint8_t **p)
{
	uint64_t v = 0;
	for (int i = 0; i < 8; ++i)
		v |= (uint64_t)(*p)[i] << (8 * i);
	*p += 8;
	return v;
}

static uint16_t Rd16(const uint8_t *p)
{
	return (uint16_t)p[0] | ((uint16_t)p[1] << 8);
}

static uint32_t Rd32(const uint8_t *p)
{
	return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static uint64_t Rd64(const uint8_t *p)
{
	uint64_t v = 0;
	for (int i = 0; i < 8; ++i)
		v |= (uint64_t)p[i] << (8 * i);
	return v;
}

static int NameEq(const char *got, const char *want)
{
	return got && want && strcmp(got, want) == 0;
}

/* PE long names are "/offset" into the COFF string table. */
static void PeSectionName(const uint8_t *file, size_t sz, uint32_t strtab, uint32_t strsz,
	const uint8_t *raw, char *out, size_t cap)
{
	out[0] = 0;
	if (raw[0] == '/')
	{
		uint32_t off = 0;
		for (int i = 1; i < 8 && raw[i] >= '0' && raw[i] <= '9'; ++i)
			off = off * 10 + (uint32_t)(raw[i] - '0');
		if (strtab && off < strsz && (size_t)strtab + off < sz)
		{
			const char *s = (const char *)(file + strtab + off);
			size_t n = 0;
			while (n + 1 < cap && (size_t)strtab + off + n < sz && s[n])
			{
				out[n] = s[n];
				++n;
			}
			out[n] = 0;
		}
		return;
	}
	size_t n = 0;
	while (n < 8 && n + 1 < cap && raw[n])
	{
		out[n] = (char)raw[n];
		++n;
	}
	out[n] = 0;
}

static int FindSectionPe(const uint8_t *file, size_t sz, const char *want,
	const uint8_t **out, size_t *out_sz)
{
	if (sz < 0x40 || file[0] != 'M' || file[1] != 'Z')
		return -1;
	uint32_t lfanew = Rd32(file + 0x3c);
	if ((size_t)lfanew + 24 > sz)
		return -1;
	if (file[lfanew] != 'P' || file[lfanew + 1] != 'E')
		return -1;
	uint32_t coff = lfanew + 4;
	uint16_t nsec = Rd16(file + coff + 2);
	uint32_t symptr = Rd32(file + coff + 8);
	uint32_t nsyms = Rd32(file + coff + 12);
	uint16_t optsz = Rd16(file + coff + 16);
	uint32_t sect = coff + 20 + optsz;
	uint32_t strtab = 0;
	uint32_t strsz = 0;
	if (symptr && (size_t)symptr + (size_t)nsyms * 18 + 4 <= sz)
	{
		strtab = symptr + nsyms * 18;
		strsz = Rd32(file + strtab);
		if (strsz < 4 || (size_t)strtab + strsz > sz)
		{
			strtab = 0;
			strsz = 0;
		}
	}
	if ((size_t)sect + (size_t)nsec * 40 > sz)
		return -1;
	for (uint16_t i = 0; i < nsec; ++i)
	{
		const uint8_t *sh = file + sect + (uint32_t)i * 40;
		char name[32];
		PeSectionName(file, sz, strtab, strsz, sh, name, sizeof(name));
		if (!NameEq(name, want))
			continue;
		uint32_t rawsz = Rd32(sh + 16);
		uint32_t rawptr = Rd32(sh + 20);
		uint32_t vsz = Rd32(sh + 8);
		uint32_t use = rawsz;
		if (vsz && vsz < use)
			use = vsz;
		if ((size_t)rawptr + use > sz)
			return -1;
		*out = file + rawptr;
		*out_sz = use;
		return 0;
	}
	return -1;
}

static int FindSectionMachO(const uint8_t *file, size_t sz, const char *want,
	const uint8_t **out, size_t *out_sz)
{
	if (sz < 32 || Rd32(file) != 0xfeedfacfu)
		return -1;
	uint32_t ncmds = Rd32(file + 16);
	uint32_t off = 32;
	char machoWant[32];
	machoWant[0] = 0;
	if (want && want[0] == '.')
	{
		/* ".debug_line" is stored as "__debug_line". */
		machoWant[0] = '_';
		machoWant[1] = '_';
		size_t n = 1;
		while (want[n] && n + 1 < sizeof(machoWant))
		{
			machoWant[n + 1] = want[n];
			++n;
		}
		machoWant[n + 1] = 0;
	}
	for (uint32_t c = 0; c < ncmds; ++c)
	{
		if ((size_t)off + 8 > sz)
			return -1;
		uint32_t cmd = Rd32(file + off);
		uint32_t cmdsize = Rd32(file + off + 4);
		if (cmdsize < 8 || (size_t)off + cmdsize > sz)
			return -1;
		if (cmd == 0x19 && cmdsize >= 72)
		{
			uint32_t nsects = Rd32(file + off + 64);
			if (72 + nsects * 80 > cmdsize)
				return -1;
			for (uint32_t s = 0; s < nsects; ++s)
			{
				const uint8_t *sh = file + off + 72 + s * 80;
				char name[17];
				memcpy(name, sh, 16);
				name[16] = 0;
				if (!NameEq(name, want) && !NameEq(name, machoWant))
					continue;
				uint64_t size = Rd64(sh + 40);
				uint32_t foff = Rd32(sh + 48);
				if ((size_t)foff + (size_t)size > sz)
					return -1;
				*out = file + foff;
				*out_sz = (size_t)size;
				return 0;
			}
		}
		off += cmdsize;
	}
	return -1;
}

static int FindSection(const uint8_t *elf, size_t sz, const char *want,
	const uint8_t **out, size_t *out_sz)
{
	if (sz >= 2 && elf[0] == 'M' && elf[1] == 'Z')
		return FindSectionPe(elf, sz, want, out, out_sz);
	if (sz >= 4 && Rd32(elf) == 0xfeedfacfu)
		return FindSectionMachO(elf, sz, want, out, out_sz);
	if (sz < 64 || elf[0] != 0x7f)
		return -1;
	uint64_t shoff = 0;
	memcpy(&shoff, elf + 40, 8);
	uint16_t shentsize = 0, shnum = 0, shstrndx = 0;
	memcpy(&shentsize, elf + 58, 2);
	memcpy(&shnum, elf + 60, 2);
	memcpy(&shstrndx, elf + 62, 2);
	if (!shoff || !shnum || shentsize < 64 || shstrndx >= shnum)
		return -1;
	if (shoff + (uint64_t)shnum * shentsize > sz)
		return -1;

	const uint8_t *shstr = elf + shoff + (uint64_t)shstrndx * shentsize;
	uint64_t str_off = 0, str_size = 0;
	memcpy(&str_off, shstr + 24, 8);
	memcpy(&str_size, shstr + 32, 8);
	if (str_off + str_size > sz)
		return -1;
	const char *strtab = (const char *)(elf + str_off);

	for (uint16_t i = 0; i < shnum; ++i)
	{
		const uint8_t *sh = elf + shoff + (uint64_t)i * shentsize;
		uint32_t name_off = 0;
		memcpy(&name_off, sh, 4);
		if (name_off >= str_size)
			continue;
		if (strcmp(strtab + name_off, want) != 0)
			continue;
		uint64_t off = 0, size = 0;
		memcpy(&off, sh + 24, 8);
		memcpy(&size, sh + 32, 8);
		if (off + size > sz)
			return -1;
		*out = elf + off;
		*out_sz = (size_t)size;
		return 0;
	}
	return -1;
}

static void PushRow(uint64_t addr, uint32_t file, uint32_t line)
{
	if (g_nrows >= DW_MAX_ROWS)
		return;
	g_rows[g_nrows].addr = addr;
	g_rows[g_nrows].file = file;
	g_rows[g_nrows].line = line;
	++g_nrows;
}

static int ParseLineProgram(const uint8_t *sec, size_t sec_sz)
{
	g_nfiles = 0;
	g_ndirs = 0;
	g_nrows = 0;
	const uint8_t *p = sec;
	const uint8_t *end = sec + sec_sz;
	while (p + 12 <= end)
	{
		uint32_t unit_len = Ru32(&p);
		if (unit_len < 6 || p + unit_len > end)
			break;
		const uint8_t *unit_end = p + unit_len;
		uint16_t ver = Ru16(&p);
		if (ver != 4)
			return -1;
		uint32_t header_len = Ru32(&p);
		const uint8_t *header = p;
		const uint8_t *header_end = p + header_len;
		if (header_end > unit_end)
			return -1;

		uint8_t min_inst = *p++;
		uint8_t max_ops = *p++;
		uint8_t default_stmt = *p++;
		int8_t line_base = (int8_t)*p++;
		uint8_t line_range = *p++;
		uint8_t opcode_base = *p++;
		(void)min_inst;
		(void)max_ops;
		(void)default_stmt;
		if (opcode_base == 0)
			return -1;
		p += (opcode_base - 1); /* standard opcode lengths */
		if (p >= header_end)
			return -1;

		/* include_directories (1-based in file entries; index 0 is comp_dir unused here) */
		uint32_t unit_dirs = 0;
		uint32_t dir_base = g_ndirs;
		while (p < header_end && *p)
		{
			if (g_ndirs < DW_MAX_DIRS)
			{
				size_t n = 0;
				while (p < header_end && *p && n + 1 < DW_PATH)
					g_dirs[g_ndirs][n++] = (char)*p++;
				g_dirs[g_ndirs][n] = 0;
				while (p < header_end && *p)
					++p;
				if (p < header_end)
					++p;
				++g_ndirs;
				++unit_dirs;
			}
			else
			{
				while (p < header_end && *p)
					++p;
				if (p < header_end)
					++p;
				++unit_dirs;
			}
		}
		if (p < header_end)
			++p;

		/* file_names — store dir/name when dir_index is set */
		while (p < header_end && *p)
		{
			char fname[DW_PATH];
			size_t n = 0;
			while (p < header_end && *p && n + 1 < DW_PATH)
				fname[n++] = (char)*p++;
			fname[n] = 0;
			while (p < header_end && *p)
				++p;
			if (p < header_end)
				++p;
			uint64_t dir_index = ReadUleb(&p, header_end);
			ReadUleb(&p, header_end);
			ReadUleb(&p, header_end);
			if (g_nfiles < DW_MAX_FILES)
			{
				if (dir_index >= 1 && dir_index <= unit_dirs)
				{
					uint32_t di = dir_base + (uint32_t)dir_index - 1;
					if (di < g_ndirs)
						JoinPath(g_files[g_nfiles].name, DW_PATH, g_dirs[di], fname);
					else
						CopyPath(g_files[g_nfiles].name, DW_PATH, fname);
				}
				else
					CopyPath(g_files[g_nfiles].name, DW_PATH, fname);
				++g_nfiles;
			}
		}
		if (p < header_end)
			++p;

		p = header_end;
		uint64_t addr = 0;
		uint32_t file = 1;
		uint32_t line = 1;
		int is_stmt = default_stmt;
		(void)is_stmt;

		while (p < unit_end)
		{
			uint8_t op = *p++;
			if (op >= opcode_base)
			{
				uint8_t adj = (uint8_t)(op - opcode_base);
				int line_inc = line_base + (int)(adj % line_range);
				uint8_t addr_inc = (uint8_t)(adj / line_range);
				addr += (uint64_t)addr_inc * min_inst;
				line = (uint32_t)((int)line + line_inc);
				PushRow(addr, file, line);
				continue;
			}
			if (op == 0)
			{
				uint64_t len = ReadUleb(&p, unit_end);
				const uint8_t *ext_end = p + len;
				if (ext_end > unit_end || len == 0)
					break;
				uint8_t ext = *p++;
				if (ext == 1) /* end sequence */
				{
					PushRow(addr, file, line);
					addr = 0;
					file = 1;
					line = 1;
				}
				else if (ext == 2 && len >= 9) /* set address */
					addr = Ru64(&p);
				p = ext_end;
				continue;
			}
			switch (op)
			{
			case 1: /* copy */
				PushRow(addr, file, line);
				break;
			case 2: /* advance_pc */
				addr += ReadUleb(&p, unit_end) * min_inst;
				break;
			case 3: /* advance_line */
				line = (uint32_t)((int64_t)line + ReadSleb(&p, unit_end));
				break;
			case 4: /* set_file */
				file = (uint32_t)ReadUleb(&p, unit_end);
				break;
			case 5: /* set_column */
				ReadUleb(&p, unit_end);
				break;
			case 6: /* negate_stmt */
				is_stmt = !is_stmt;
				break;
			case 7: /* set_basic_block */
				break;
			case 8: /* const_add_pc */
				addr += (uint64_t)((255 - opcode_base) / line_range) * min_inst;
				break;
			case 9: /* fixed_advance_pc */
				addr += Ru16(&p);
				break;
			case 10: /* set_prologue_end */
			case 11: /* set_epilogue_begin */
				break;
			case 12: /* set_isa */
				ReadUleb(&p, unit_end);
				break;
			default:
				break;
			}
		}
		p = unit_end;
	}
	return g_nrows ? 0 : -1;
}

static int ParseAbbrevs(const uint8_t *sec, size_t sz, struct DwarfAbbrev *out, uint32_t *nout)
{
	const uint8_t *p = sec;
	const uint8_t *end = sec + sz;
	*nout = 0;
	while (p < end)
	{
		uint64_t code = ReadUleb(&p, end);
		if (code == 0)
			break;
		if (*nout >= DW_MAX_ABBREV)
			return -1;
		struct DwarfAbbrev *a = &out[*nout];
		a->code = (uint32_t)code;
		a->tag = (uint16_t)ReadUleb(&p, end);
		a->children = p < end ? *p++ : 0;
		a->nat = 0;
		while (p < end)
		{
			uint64_t at = ReadUleb(&p, end);
			uint64_t form = ReadUleb(&p, end);
			if (at == 0 && form == 0)
				break;
			if (a->nat < DW_MAX_ATTR)
			{
				a->at[a->nat] = (uint16_t)at;
				a->form[a->nat] = (uint16_t)form;
				++a->nat;
			}
		}
		++(*nout);
	}
	return 0;
}

static struct DwarfAbbrev *FindAbbrev(struct DwarfAbbrev *tab, uint32_t n, uint32_t code)
{
	for (uint32_t i = 0; i < n; ++i)
		if (tab[i].code == code)
			return &tab[i];
	return NULL;
}

static void SkipForm(const uint8_t **p, const uint8_t *end, uint16_t form, uint8_t addr_size)
{
	switch (form)
	{
	case 0x01: /* addr */
		*p += addr_size;
		break;
	case 0x0b: /* data1 */
	case 0x0c: /* flag */
		*p += 1;
		break;
	case 0x0a: /* block1 */
		if (*p < end)
		{
			uint8_t n = *(*p)++;
			*p += n;
		}
		break;
	case 0x05: /* data2 */
		*p += 2;
		break;
	case 0x06: /* data4 */
	case 0x13: /* ref4 */
	case 0x0e: /* strp */
	case 0x17: /* sec_offset */
		*p += 4;
		break;
	case 0x07: /* data8 */
	case 0x14: /* ref8 */
		*p += 8;
		break;
	case 0x08: /* string */
		while (*p < end && **p)
			++(*p);
		if (*p < end)
			++(*p);
		break;
	case 0x09: /* block */
	case 0x18: /* exprloc */
	{
		uint64_t n = ReadUleb(p, end);
		*p += (size_t)n;
		break;
	}
	case 0x0f: /* udata */
		ReadUleb(p, end);
		break;
	case 0x0d: /* sdata */
		ReadSleb(p, end);
		break;
	case 0x19: /* flag_present */
		break;
	default:
		break;
	}
	if (*p > end)
		*p = end;
}

static int ReadExprFbreg(const uint8_t *expr, size_t n, int32_t *out_off)
{
	if (!expr || n < 2 || expr[0] != 0x91)
		return -1;
	const uint8_t *p = expr + 1;
	const uint8_t *end = expr + n;
	*out_off = (int32_t)ReadSleb(&p, end);
	return 0;
}

static uint32_t TypeSizeAt(struct DwarfType *types, uint32_t ntypes, uint32_t die_off)
{
	for (uint32_t i = 0; i < ntypes; ++i)
		if (types[i].die_off == die_off)
			return types[i].size ? types[i].size : 8;
	return 8;
}

static const char *TypeNameAt(struct DwarfType *types, uint32_t ntypes, uint32_t die_off)
{
	for (uint32_t i = 0; i < ntypes; ++i)
		if (types[i].die_off == die_off)
			return types[i].name[0] ? types[i].name : "UInt_64";
	return "UInt_64";
}

static int ParseDebugInfo(const uint8_t *info, size_t info_sz,
	const uint8_t *abbrev, size_t abbrev_sz,
	const char *strtab, size_t str_sz)
{
	g_nfuncs = 0;
	g_nlocals = 0;
	if (!info || !info_sz || !abbrev || !abbrev_sz)
		return 0;

	struct DwarfAbbrev tab[DW_MAX_ABBREV];
	uint32_t ntab = 0;
	if (ParseAbbrevs(abbrev, abbrev_sz, tab, &ntab) != 0)
		return -1;

	struct DwarfType types[DW_MAX_TYPES];
	uint32_t ntypes = 0;

	const uint8_t *p = info;
	const uint8_t *end = info + info_sz;
	if (p + 11 > end)
		return -1;
	uint32_t unit_len = Ru32(&p);
	if (unit_len < 7 || p + unit_len > end)
		return -1;
	const uint8_t *unit_end = p + unit_len;
	uint16_t ver = Ru16(&p);
	if (ver != 4)
		return -1;
	Ru32(&p); /* abbrev_offset */
	uint8_t addr_size = *p++;
	if (addr_size != 8)
		return -1;

	uint32_t cur_func = 0xffffffffu;
	uint32_t depth = 0;

	while (p < unit_end)
	{
		uint32_t die_off = (uint32_t)(p - info);
		uint64_t code = ReadUleb(&p, unit_end);
		if (code == 0)
		{
			if (depth)
			{
				--depth;
				if (depth == 1)
					cur_func = 0xffffffffu;
			}
			continue;
		}
		struct DwarfAbbrev *ab = FindAbbrev(tab, ntab, (uint32_t)code);
		if (!ab)
			break;

		char name[DW_NAME];
		name[0] = 0;
		uint64_t low_pc = 0;
		uint64_t high_raw = 0;
		int have_low = 0, have_high = 0;
		uint32_t type_ref = 0;
		int32_t rbp_off = 0;
		int have_fbreg = 0;
		uint32_t byte_size = 0;
		uint8_t encoding = 0;
		uint16_t tag = ab->tag;

		for (uint8_t ai = 0; ai < ab->nat; ++ai)
		{
			uint16_t at = ab->at[ai];
			uint16_t form = ab->form[ai];
			if (at == 0x03 && form == 0x0e) /* name strp */
			{
				uint32_t off = Ru32(&p);
				if (off < str_sz)
					snprintf(name, sizeof(name), "%s", strtab + off);
			}
			else if (at == 0x11 && form == 0x01) /* low_pc addr */
			{
				low_pc = Ru64(&p);
				have_low = 1;
			}
			else if (at == 0x12 && form == 0x07) /* high_pc data8 length */
			{
				high_raw = Ru64(&p);
				have_high = 1;
			}
			else if (at == 0x49 && form == 0x13) /* type ref4 */
				type_ref = Ru32(&p);
			else if (at == 0x0b && form == 0x0b) /* byte_size data1 */
				byte_size = *p++;
			else if (at == 0x0b && form == 0x05) /* byte_size data2 */
				byte_size = Ru16(&p);
			else if (at == 0x3e && form == 0x0b) /* encoding data1 */
				encoding = *p++;
			else if (at == 0x02 && form == 0x18) /* location exprloc */
			{
				uint64_t n = ReadUleb(&p, unit_end);
				const uint8_t *expr = p;
				if (p + n <= unit_end && ReadExprFbreg(expr, (size_t)n, &rbp_off) == 0)
					have_fbreg = 1;
				p += (size_t)n;
			}
			else if (at == 0x40 && form == 0x18) /* frame_base exprloc */
			{
				uint64_t n = ReadUleb(&p, unit_end);
				p += (size_t)n;
			}
			else
				SkipForm(&p, unit_end, form, addr_size);
		}

		if (tag == 0x24) /* base_type */
		{
			if (ntypes < DW_MAX_TYPES)
			{
				types[ntypes].die_off = die_off;
				types[ntypes].size = byte_size ? byte_size : 8;
				types[ntypes].encoding = encoding;
				CopyPath(types[ntypes].name, DW_NAME, name[0] ? name : "UInt_64");
				++ntypes;
			}
		}
		else if (tag == 0x2e) /* subprogram */
		{
			if (have_low && g_nfuncs < DW_MAX_FUNCS)
			{
				struct DwarfFunc *fn = &g_funcs[g_nfuncs];
				CopyPath(fn->name, DW_NAME, name[0] ? name : "?");
				fn->low = low_pc;
				fn->high = have_high ? low_pc + high_raw : low_pc;
				fn->local0 = g_nlocals;
				fn->local_n = 0;
				cur_func = g_nfuncs;
				++g_nfuncs;
			}
		}
		else if ((tag == 0x34 || tag == 0x05) && have_fbreg && cur_func < g_nfuncs)
		{
			if (g_nlocals < DW_MAX_LOCALS)
			{
				struct DwarfLocal *loc = &g_locals[g_nlocals];
				CopyPath(loc->name, DW_NAME, name[0] ? name : "?");
				CopyPath(loc->type_name, DW_NAME, TypeNameAt(types, ntypes, type_ref));
				loc->rbp_off = rbp_off;
				loc->size = TypeSizeAt(types, ntypes, type_ref);
				loc->is_param = (tag == 0x05) ? 1 : 0;
				loc->func = cur_func;
				++g_funcs[cur_func].local_n;
				++g_nlocals;
			}
		}

		if (ab->children)
			++depth;
	}
	return 0;
}

static int FuncAtIp(uint64_t ip)
{
	for (uint32_t i = 0; i < g_nfuncs; ++i)
		if (ip >= g_funcs[i].low && ip < g_funcs[i].high)
			return (int)i;
	return -1;
}

uint64_t arctx_dwarf_load(char *path)
{
	g_loaded = 0;
	g_nfiles = 0;
	g_nrows = 0;
	g_nfuncs = 0;
	g_nlocals = 0;
	if (!path || !path[0])
		return 1;
	FILE *f = fopen(path, "rb");
	if (!f)
		return 1;
	if (fseek(f, 0, SEEK_END) != 0)
	{
		fclose(f);
		return 1;
	}
	long sz = ftell(f);
	fseek(f, 0, SEEK_SET);
	if (sz <= 0 || sz > 64 * 1024 * 1024)
	{
		fclose(f);
		return 1;
	}
	uint8_t *buf = (uint8_t *)malloc((size_t)sz);
	if (!buf)
	{
		fclose(f);
		return 1;
	}
	if (fread(buf, 1, (size_t)sz, f) != (size_t)sz)
	{
		free(buf);
		fclose(f);
		return 1;
	}
	fclose(f);

	const uint8_t *line = NULL;
	size_t line_sz = 0;
	int rc = FindSection(buf, (size_t)sz, ".debug_line", &line, &line_sz);
	if (rc != 0 || !line || !line_sz)
	{
		free(buf);
		return 2;
	}
	rc = ParseLineProgram(line, line_sz);
	if (rc != 0)
	{
		free(buf);
		return 3;
	}

	const uint8_t *info = NULL, *abb = NULL, *dstr = NULL;
	size_t info_sz = 0, abb_sz = 0, dstr_sz = 0;
	FindSection(buf, (size_t)sz, ".debug_info", &info, &info_sz);
	FindSection(buf, (size_t)sz, ".debug_abbrev", &abb, &abb_sz);
	FindSection(buf, (size_t)sz, ".debug_str", &dstr, &dstr_sz);
	if (info && abb && dstr)
		ParseDebugInfo(info, info_sz, abb, abb_sz, (const char *)dstr, dstr_sz);

	free(buf);
	g_loaded = 1;
	return 0;
}

uint64_t arctx_dwarf_loaded(void)
{
	return g_loaded ? 1 : 0;
}

uint64_t arctx_dwarf_row_count(void)
{
	return g_nrows;
}

static const char *BaseName(const char *p)
{
	const char *s = strrchr(p, '/');
	return s ? s + 1 : p;
}

static int FileNameMatch(const char *a, const char *b)
{
	if (!a || !b || !a[0] || !b[0])
		return 0;
	if (strcmp(a, b) == 0)
		return 1;
	return strcmp(BaseName(a), BaseName(b)) == 0;
}

/* Lookup IP → file/line. Returns 0 on hit; writes NUL-terminated file name.
   If IP is before the first mapped instruction (common at process entry),
   snap forward to the first row when it is within 64KiB. */
uint64_t arctx_dwarf_lookup(uint64_t ip, char *file_buf, uint64_t file_cap, uint64_t *out_line)
{
	if (!g_loaded || !g_nrows)
		return 1;
	int best = -1;
	for (uint32_t i = 0; i < g_nrows; ++i)
	{
		if (g_rows[i].addr > ip)
			break;
		best = (int)i;
	}
	if (best < 0)
	{
		uint64_t first = g_rows[0].addr;
		if (ip < first && (first - ip) <= 0x10000ull)
			best = 0;
		else
			return 1;
	}
	uint32_t fi = g_rows[best].file;
	if (fi == 0 || fi > g_nfiles)
		return 1;
	const char *name = g_files[fi - 1].name;
	if (file_buf && file_cap)
		snprintf(file_buf, (size_t)file_cap, "%s", name);
	if (out_line)
		*out_line = g_rows[best].line;
	return 0;
}

/* Next source line after IP: first row with addr > ip and a different line
   (preferably same file). Returns 0 on hit; out_addr is file VA. */
uint64_t arctx_dwarf_next_line_addr(uint64_t ip, uint64_t *out_addr)
{
	if (!g_loaded || !g_nrows || !out_addr)
		return 1;
	int cur = -1;
	for (uint32_t i = 0; i < g_nrows; ++i)
	{
		if (g_rows[i].addr <= ip)
		{
			if (cur < 0 || g_rows[i].addr >= g_rows[cur].addr)
				cur = (int)i;
		}
	}
	if (cur < 0)
		return 1;
	uint32_t cur_line = g_rows[cur].line;
	uint32_t cur_file = g_rows[cur].file;
	int best = -1;
	for (uint32_t i = 0; i < g_nrows; ++i)
	{
		if (g_rows[i].addr <= ip)
			continue;
		if (g_rows[i].line == cur_line && g_rows[i].file == cur_file)
			continue;
		if (best < 0 || g_rows[i].addr < g_rows[best].addr)
			best = (int)i;
		/* Prefer same file when addresses tie-range. */
		if (g_rows[i].file == cur_file && g_rows[i].line != cur_line)
		{
			if (best < 0 || g_rows[i].addr <= g_rows[best].addr)
				best = (int)i;
		}
	}
	if (best < 0)
		return 1;
	*out_addr = g_rows[best].addr;
	return 0;
}

/* Resolve source file:line → first instruction address in the line program. Returns 0 on hit. */
uint64_t arctx_dwarf_addr_for_line(char *file, uint64_t line, uint64_t *out_addr)
{
	if (!g_loaded || !g_nrows || !file || !file[0] || line < 1 || !out_addr)
		return 1;
	int file_idx = -1;
	for (uint32_t i = 0; i < g_nfiles; ++i)
	{
		if (FileNameMatch(g_files[i].name, file))
		{
			file_idx = (int)(i + 1); /* DWARF file indices are 1-based */
			break;
		}
	}
	if (file_idx < 0)
		return 1;
	for (uint32_t i = 0; i < g_nrows; ++i)
	{
		if ((int)g_rows[i].file == file_idx && g_rows[i].line == line)
		{
			*out_addr = g_rows[i].addr;
			return 0;
		}
	}
	/* Closest mapped line in that file (DWARF lines can be slightly off vs editor). */
	int best = -1;
	uint32_t bestDist = 0xffffffffu;
	for (uint32_t i = 0; i < g_nrows; ++i)
	{
		if ((int)g_rows[i].file != file_idx)
			continue;
		uint32_t dist = g_rows[i].line >= line ? g_rows[i].line - line : line - g_rows[i].line;
		if (best < 0 || dist < bestDist ||
			(dist == bestDist && g_rows[i].addr < g_rows[best].addr))
		{
			best = (int)i;
			bestDist = dist;
		}
	}
	if (best < 0)
		return 1;
	*out_addr = g_rows[best].addr;
	return 0;
}

/* Resolve profiler hotspot text: "hits  file:line (0xip)" into buf; returns bytes. */
uint64_t arctx_dwarf_format_ip(uint64_t ip, uint64_t hits, char *buf, uint64_t cap)
{
	if (!buf || cap < 8)
		return 0;
	char file[DW_PATH];
	uint64_t line = 0;
	if (arctx_dwarf_lookup(ip, file, sizeof(file), &line) == 0)
		return (uint64_t)snprintf(buf, (size_t)cap, "%llu  %s:%llu",
			(unsigned long long)hits, file, (unsigned long long)line);
	return (uint64_t)snprintf(buf, (size_t)cap, "%llu  0x%llx",
		(unsigned long long)hits, (unsigned long long)ip);
}

/* Function name covering IP (file VA). Returns 0 on hit. */
uint64_t arctx_dwarf_func_at(uint64_t ip, char *name_buf, uint64_t name_cap)
{
	int fi = FuncAtIp(ip);
	if (fi < 0)
		return 1;
	if (name_buf && name_cap)
		snprintf(name_buf, (size_t)name_cap, "%s", g_funcs[fi].name);
	return 0;
}

uint64_t arctx_dwarf_local_count(uint64_t ip)
{
	int fi = FuncAtIp(ip);
	if (fi < 0)
		return 0;
	return g_funcs[fi].local_n;
}

/* Local i of function covering IP.
   out_meta: heap pointer to 3×u64 = {signed rbp off bits, size, is_param}.
   Returns 0 on hit. */
uint64_t arctx_dwarf_local_at(uint64_t ip, uint64_t index,
	char *name_buf, uint64_t name_cap, uint64_t out_meta)
{
	int fi = FuncAtIp(ip);
	if (fi < 0)
		return 1;
	if (index >= g_funcs[fi].local_n)
		return 1;
	struct DwarfLocal *loc = &g_locals[g_funcs[fi].local0 + index];
	if (name_buf && name_cap)
		snprintf(name_buf, (size_t)name_cap, "%s", loc->name);
	if (out_meta)
	{
		uint64_t *m = (uint64_t *)out_meta;
		m[0] = (uint64_t)(int64_t)loc->rbp_off;
		m[1] = loc->size ? loc->size : 8;
		m[2] = loc->is_param ? 1 : 0;
	}
	return 0;
}

/* Type name for local i of the function covering IP. Returns 0 on hit. */
uint64_t arctx_dwarf_local_type(uint64_t ip, uint64_t index,
	char *type_buf, uint64_t type_cap)
{
	int fi = FuncAtIp(ip);
	if (fi < 0)
		return 1;
	if (index >= g_funcs[fi].local_n)
		return 1;
	struct DwarfLocal *loc = &g_locals[g_funcs[fi].local0 + index];
	if (type_buf && type_cap)
		snprintf(type_buf, (size_t)type_cap, "%s",
			loc->type_name[0] ? loc->type_name : "UInt_64");
	return 0;
}

/* IEEE-754 bit patterns → decimal text for the watch list. */
uint64_t arctx_fmt_f32(uint64_t bits, char *buf, uint64_t cap)
{
	union { uint32_t u; float f; } x;
	int n;
	if (!buf || cap < 2)
		return 0;
	x.u = (uint32_t)bits;
	n = snprintf(buf, (size_t)cap, "%.9g", (double)x.f);
	if (n < 0)
	{
		buf[0] = 0;
		return 0;
	}
	return (uint64_t)n;
}

uint64_t arctx_fmt_f64(uint64_t bits, char *buf, uint64_t cap)
{
	union { uint64_t u; double d; } x;
	int n;
	if (!buf || cap < 2)
		return 0;
	x.u = bits;
	n = snprintf(buf, (size_t)cap, "%.17g", x.d);
	if (n < 0)
	{
		buf[0] = 0;
		return 0;
	}
	return (uint64_t)n;
}

/* Watch type ids — keep in sync with Debugger.arc WATCH_TY_*. */
enum {
	CW_DEFAULT = 0,
	CW_BOOL = 1,
	CW_CHAR = 2,
	CW_U8 = 3,
	CW_U16 = 4,
	CW_U32 = 5,
	CW_U64 = 6,
	CW_S8 = 7,
	CW_S16 = 8,
	CW_S32 = 9,
	CW_S64 = 10,
	CW_F32 = 11,
	CW_F64 = 12,
	CW_PTR = 13,
	CW_HEX = 14
};

static int cw_signed(uint64_t ty)
{
	return ty == CW_S8 || ty == CW_S16 || ty == CW_S32 || ty == CW_S64;
}

static int cw_bytes(uint64_t ty, uint64_t nativeSz)
{
	if (ty == CW_BOOL || ty == CW_CHAR || ty == CW_U8 || ty == CW_S8)
		return 1;
	if (ty == CW_U16 || ty == CW_S16)
		return 2;
	if (ty == CW_U32 || ty == CW_S32 || ty == CW_F32)
		return 4;
	if (ty == CW_U64 || ty == CW_S64 || ty == CW_PTR || ty == CW_F64)
		return 8;
	if (nativeSz == 0 || nativeSz > 8)
		return 8;
	return (int)nativeSz;
}

static uint64_t cw_mask(int bytes)
{
	if (bytes >= 8)
		return ~0ULL;
	if (bytes <= 0)
		return 0xFFULL;
	return (1ULL << (bytes * 8)) - 1ULL;
}

static int64_t cw_sext(uint64_t v, int bytes)
{
	uint64_t mask = cw_mask(bytes);
	uint64_t sign;
	v &= mask;
	if (bytes >= 8)
		return (int64_t)v;
	sign = 1ULL << (bytes * 8 - 1);
	if (v & sign)
		v |= ~mask;
	return (int64_t)v;
}

/* Cast a scalar watch value from srcTy to dstTy. Returns bits for the dest format. */
uint64_t arctx_cast_watch(uint64_t bits, uint64_t srcTy, uint64_t dstTy, uint64_t nativeSz)
{
	int srcBytes = cw_bytes(srcTy, nativeSz);
	int dstBytes;
	double d = 0.0;
	int64_t si = 0;
	uint64_t ui = 0;
	int srcFloat = 0;

	if (srcTy == CW_DEFAULT)
		srcTy = CW_U64;
	if (dstTy == CW_DEFAULT)
		return bits & cw_mask(srcBytes);
	if (dstTy == CW_HEX)
		return bits & cw_mask((int)((nativeSz == 0 || nativeSz > 8) ? 8 : nativeSz));

	if (srcTy == CW_F32)
	{
		union { uint32_t u; float f; } x;
		x.u = (uint32_t)bits;
		d = (double)x.f;
		srcFloat = 1;
	}
	else if (srcTy == CW_F64)
	{
		union { uint64_t u; double f; } x;
		x.u = bits;
		d = x.f;
		srcFloat = 1;
	}
	else
	{
		ui = bits & cw_mask(srcBytes);
		if (cw_signed(srcTy))
		{
			si = cw_sext(ui, srcBytes);
			ui = (uint64_t)si;
			d = (double)si;
		}
		else
		{
			si = (int64_t)ui;
			d = (double)ui;
		}
	}

	if (dstTy == CW_BOOL)
	{
		if (srcFloat)
			return d != 0.0 ? 1 : 0;
		if (cw_signed(srcTy))
			return si != 0 ? 1 : 0;
		return ui != 0 ? 1 : 0;
	}
	if (dstTy == CW_F32)
	{
		union { uint32_t u; float f; } x;
		x.f = (float)d;
		return (uint64_t)x.u;
	}
	if (dstTy == CW_F64)
	{
		union { uint64_t u; double f; } x;
		x.f = d;
		return x.u;
	}

	dstBytes = cw_bytes(dstTy, nativeSz);
	if (srcFloat)
	{
		if (cw_signed(dstTy))
			si = (int64_t)d;
		else if (d < 0.0)
			si = 0;
		else
			si = (int64_t)(uint64_t)d;
		ui = (uint64_t)si;
	}
	else if (cw_signed(srcTy))
		ui = (uint64_t)si;
	return ui & cw_mask(dstBytes);
}

uint64_t arctx_dwarf_func_count(void)
{
	return g_nfuncs;
}

uint64_t arctx_dwarf_total_locals(void)
{
	return g_nlocals;
}
