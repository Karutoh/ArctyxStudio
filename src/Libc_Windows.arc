/* Windows CRT + Win32 shims that keep the Linux libc call shape Studio uses. */
Extern "msvcrt.dll" UInt_64 malloc(UInt_64 size)
Extern "msvcrt.dll" Void free(UInt_64 ptr)
Extern "msvcrt.dll" UInt_64 calloc(UInt_64 n, UInt_64 size)
Extern "msvcrt.dll" UInt_64 realloc(UInt_64 ptr, UInt_64 size)
Extern "msvcrt.dll" UInt_64 memcpy(UInt_64 dst, UInt_64 src, UInt_64 n)
Extern "msvcrt.dll" UInt_64 memmove(UInt_64 dst, UInt_64 src, UInt_64 n)
Extern "msvcrt.dll" UInt_64 memset(UInt_64 dst, UInt_64 c, UInt_64 n)
Extern "msvcrt.dll" UInt_64 strlen(UInt_64 s)
Extern "msvcrt.dll" UInt_64 strcmp(UInt_64 a, UInt_64 b)
Extern "msvcrt.dll" UInt_64 strncmp(UInt_64 a, UInt_64 b, UInt_64 n)
Extern "msvcrt.dll" Char_8 *strcpy(Char_8 *dst, Char_8 *src)
Extern "msvcrt.dll" Char_8 *strncpy(Char_8 *dst, Char_8 *src, UInt_64 n)
Extern "msvcrt.dll" UInt_64 fopen(Char_8 *path, Char_8 *mode)
Extern "msvcrt.dll" UInt_64 fclose(UInt_64 fp)
Extern "msvcrt.dll" UInt_64 fread(UInt_64 ptr, UInt_64 size, UInt_64 nmemb, UInt_64 fp)
Extern "msvcrt.dll" UInt_64 fwrite(UInt_64 ptr, UInt_64 size, UInt_64 nmemb, UInt_64 fp)
Extern "msvcrt.dll" UInt_64 fgets(Char_8 *buf, UInt_64 size, UInt_64 fp)
Extern "msvcrt.dll" UInt_64 system(Char_8 *cmd)
Extern "msvcrt.dll" Void exit(UInt_64 code)

Extern "kernel32.dll" UInt_64 CreateFileA(Char_8 *path, UInt_32 access, UInt_32 share, UInt_64 sec, UInt_32 disp, UInt_32 flags, UInt_64 templateFile)
Extern "kernel32.dll" UInt_32 ReadFile(UInt_64 handle, UInt_64 buf, UInt_32 n, UInt_64 *read, UInt_64 overlapped)
Extern "kernel32.dll" UInt_32 WriteFile(UInt_64 handle, UInt_64 buf, UInt_32 n, UInt_64 *written, UInt_64 overlapped)
Extern "kernel32.dll" UInt_32 CloseHandle(UInt_64 handle)
Extern "kernel32.dll" UInt_32 SetFilePointer(UInt_64 handle, UInt_32 low, UInt_64 high, UInt_32 method)
Extern "kernel32.dll" UInt_32 GetFileAttributesA(Char_8 *path)
Extern "kernel32.dll" UInt_32 CreateDirectoryA(Char_8 *path, UInt_64 sec)
Extern "kernel32.dll" UInt_32 DeleteFileA(Char_8 *path)
Extern "kernel32.dll" UInt_32 GetCurrentDirectoryA(UInt_32 cap, Char_8 *buf)
Extern "kernel32.dll" UInt_32 SetCurrentDirectoryA(Char_8 *path)
Extern "kernel32.dll" UInt_64 GetTickCount64()
Extern "kernel32.dll" UInt_32 CreatePipe(UInt_64 *readPipe, UInt_64 *writePipe, UInt_64 sec, UInt_32 size)
Extern "kernel32.dll" UInt_32 PeekNamedPipe(UInt_64 pipe, UInt_64 buf, UInt_32 size, UInt_64 read, UInt_64 avail, UInt_64 left)
Extern "kernel32.dll" UInt_64 FindFirstFileA(Char_8 *path, UInt_64 data)
Extern "kernel32.dll" UInt_32 FindNextFileA(UInt_64 find, UInt_64 data)
Extern "kernel32.dll" UInt_32 FindClose(UInt_64 find)
Extern "kernel32.dll" UInt_32 SetHandleInformation(UInt_64 handle, UInt_32 mask, UInt_32 flags)
Extern "kernel32.dll" UInt_32 GetEnvironmentVariableA(Char_8 *name, Char_8 *buf, UInt_32 cap)
Extern "kernel32.dll" UInt_32 GetModuleFileNameA(UInt_64 module, Char_8 *buf, UInt_32 cap)

Namespace ehs
{
	Namespace Libc
	{
		UInt_64 O_RDONLY = 0
		UInt_64 O_WRONLY = 1
		UInt_64 O_RDWR = 2
		UInt_64 O_CREAT = 64
		UInt_64 O_TRUNC = 512
		UInt_64 O_CLOEXEC = 524288
		UInt_64 O_NONBLOCK = 2048

		UInt_64 PROT_READ = 1
		UInt_64 PROT_WRITE = 2
		UInt_64 MAP_SHARED = 1
		UInt_64 MAP_FAILED = 18446744073709551615

		UInt_64 RTLD_NOW = 2
		UInt_64 RTLD_LAZY = 1
		UInt_64 F_OK = 0
		UInt_64 POLLIN = 1

		UInt_64 Malloc(UInt_64 size)
		{
			Return malloc(size)
		}

		Void Free(UInt_64 ptr)
		{
			free(ptr)
			Return
		}

		UInt_64 Memset(UInt_64 dst, UInt_64 c, UInt_64 n)
		{
			Return memset(dst, c, n)
		}

		UInt_64 Memcpy(UInt_64 dst, UInt_64 src, UInt_64 n)
		{
			Return memcpy(dst, src, n)
		}

		UInt_64 StrLen(UInt_64 s)
		{
			Return strlen(s)
		}

		UInt_64 StrCmp(UInt_64 a, UInt_64 b)
		{
			Return strcmp(a, b)
		}

		UInt_64 DlOpen(Char_8 *path, UInt_64 flags)
		{
			Return 0
		}

		UInt_64 DlSym(UInt_64 handle, Char_8 *name)
		{
			Return 0
		}

		UInt_64 HandleOf(UInt_64 fd)
		{
			Return FdHandle(fd)
		}

		UInt_64 OpenFile(Char_8 *path, UInt_64 flags, UInt_64 mode)
		{
			Return open(path, flags, mode)
		}

		UInt_64 ClockGettime(UInt_64 clk, UInt_64 tp)
		{
			Return clock_gettime(clk, tp)
		}

		UInt_64 ReadDir(UInt_64 dir)
		{
			Return readdir(dir)
		}

		UInt_64 OpenDir(Char_8 *path)
		{
			Return opendir(path)
		}

		Void CloseDir(UInt_64 dir)
		{
			closedir(dir)
			Return
		}
	}
}

UInt_64 g_fd_ready = 0
UInt_64 g_fd_h = 0
UInt_64 g_fd_kind = 0
UInt_64 g_dir_find = 0
UInt_64 g_dir_data = 0
UInt_64 g_dir_ent = 0
Char_8 g_home_buf[512]
UInt_64 g_io_words = 0

Void FdInit()
{
	if (g_fd_ready != 0)
		Return
	g_fd_h = malloc(512)
	g_fd_kind = malloc(512)
	g_dir_find = malloc(128)
	g_dir_data = malloc(128)
	g_dir_ent = malloc(128)
	g_io_words = malloc(16)
	if (g_fd_h == 0)
		Return
	memset(g_fd_h, 0, 512)
	memset(g_fd_kind, 0, 512)
	memset(g_dir_find, 0, 128)
	memset(g_dir_data, 0, 128)
	memset(g_dir_ent, 0, 128)
	memset(g_io_words, 0, 16)
	g_fd_ready = 1
	Return
}

UInt_64 FdAlloc(UInt_64 handle, UInt_64 kind)
{
	FdInit()
	UInt_64 *hs = (UInt_64 *)g_fd_h
	UInt_64 *ks = (UInt_64 *)g_fd_kind
	UInt_64 i = 3
	While (i < 64)
	{
		if (ks[i] == 0)
		{
			hs[i] = handle
			ks[i] = kind
			Return i
		}
		++i
	}
	Return 18446744073709551615
}

UInt_64 FdHandle(UInt_64 fd)
{
	FdInit()
	if (fd >= 64)
		Return 0
	UInt_64 *ks = (UInt_64 *)g_fd_kind
	UInt_64 *hs = (UInt_64 *)g_fd_h
	if (ks[fd] == 0)
		Return 0
	Return hs[fd]
}

Char_8 *getenv(Char_8 *name)
{
	Char_8 *buf = g_home_buf
	UInt_32 n = GetEnvironmentVariableA(name, buf, 512)
	if (n != 0)
	{
		if (n < 512)
			Return buf
	}
	Char_8 home[] = "HOME"
	if (strcmp(name, home) != 0)
		Return 0
	Char_8 up[] = "USERPROFILE"
	n = GetEnvironmentVariableA(up, buf, 512)
	if (n == 0)
		Return 0
	if (n >= 512)
		Return 0
	Return buf
}

UInt_64 GetEnv(Char_8 *name, Char_8 *buf, UInt_64 cap)
{
	if (buf == 0)
		Return 0
	if (cap == 0)
		Return 0
	buf[0] = 0
	UInt_32 ncap = cap
	UInt_32 n = GetEnvironmentVariableA(name, buf, ncap)
	if (n != 0)
	{
		if (n < ncap)
			Return 1
		buf[0] = 0
		Return 0
	}
	Char_8 home[] = "HOME"
	if (strcmp(name, home) != 0)
		Return 0
	Char_8 up[] = "USERPROFILE"
	n = GetEnvironmentVariableA(up, buf, ncap)
	if (n == 0)
		Return 0
	if (n >= ncap)
	{
		buf[0] = 0
		Return 0
	}
	Return 1
}

UInt_64 ExePath(Char_8 *buf, UInt_64 cap)
{
	if (buf == 0)
		Return 0
	if (cap < 2)
		Return 0
	buf[0] = 0
	UInt_32 ncap = cap
	UInt_32 n = GetModuleFileNameA(0, buf, ncap)
	if (n == 0)
		Return 0
	if (n >= ncap)
	{
		buf[ncap - 1] = 0
		Return 0
	}
	buf[n] = 0
	Return 1
}

UInt_64 open(Char_8 *path, UInt_64 flags, UInt_64 mode)
{
	UInt_64 access = 2147483648
	UInt_64 wr = flags & 3
	if (wr == 1)
		access = 1073741824
	elif (wr == 2)
		access = 3221225472
	UInt_64 disp = 3
	UInt_64 creat = flags & 64
	UInt_64 trunc = flags & 512
	if (creat != 0)
	{
		if (trunc != 0)
			disp = 2
		else
			disp = 4
	}
	elif (trunc != 0)
		disp = 5
	UInt_64 h = CreateFileA(path, access, 3, 0, disp, 128, 0)
	if (h == 18446744073709551615)
		Return 18446744073709551615
	if (h == 0)
		Return 18446744073709551615
	Return FdAlloc(h, 1)
}

UInt_64 close(UInt_64 fd)
{
	UInt_64 h = FdHandle(fd)
	if (h == 0)
		Return 18446744073709551615
	CloseHandle(h)
	UInt_64 *ks = (UInt_64 *)g_fd_kind
	UInt_64 *hs = (UInt_64 *)g_fd_h
	ks[fd] = 0
	hs[fd] = 0
	Return 0
}

UInt_64 read(UInt_64 fd, UInt_64 buf, UInt_64 n)
{
	UInt_64 h = FdHandle(fd)
	if (h == 0)
		Return 18446744073709551615
	UInt_64 *got = (UInt_64 *)g_io_words
	got[0] = 0
	UInt_32 ok = ReadFile(h, buf, n, got, 0)
	if (ok == 0)
		Return 0
	Return got[0]
}

UInt_64 write(UInt_64 fd, UInt_64 buf, UInt_64 n)
{
	UInt_64 h = FdHandle(fd)
	if (h == 0)
		Return 18446744073709551615
	UInt_64 *got = (UInt_64 *)g_io_words
	got[0] = 0
	UInt_32 ok = WriteFile(h, buf, n, got, 0)
	if (ok == 0)
		Return 18446744073709551615
	Return got[0]
}

UInt_64 lseek(UInt_64 fd, UInt_64 off, UInt_64 whence)
{
	UInt_64 h = FdHandle(fd)
	if (h == 0)
		Return 18446744073709551615
	UInt_32 low = off
	Return SetFilePointer(h, low, 0, whence)
}

UInt_64 access(Char_8 *path, UInt_64 mode)
{
	UInt_32 a = GetFileAttributesA(path)
	if (a == 4294967295)
		Return 18446744073709551615
	Return 0
}

UInt_64 mkdir(Char_8 *path, UInt_64 mode)
{
	UInt_32 ok = CreateDirectoryA(path, 0)
	if (ok == 0)
	{
		if (access(path, 0) == 0)
			Return 0
		Return 18446744073709551615
	}
	Return 0
}

UInt_64 unlink(Char_8 *path)
{
	UInt_32 ok = DeleteFileA(path)
	if (ok == 0)
		Return 18446744073709551615
	Return 0
}

UInt_64 getcwd(Char_8 *buf, UInt_64 size)
{
	UInt_32 n = GetCurrentDirectoryA(size, buf)
	if (n == 0)
		Return 0
	Return buf
}

UInt_64 chdir(Char_8 *path)
{
	UInt_32 ok = SetCurrentDirectoryA(path)
	if (ok == 0)
		Return 18446744073709551615
	Return 0
}

UInt_64 chmod(Char_8 *path, UInt_64 mode)
{
	Return 0
}

UInt_64 clock_gettime(UInt_64 clk, UInt_64 tp)
{
	UInt_64 ms = GetTickCount64()
	UInt_64 *t = (UInt_64 *)tp
	t[0] = ms / 1000
	t[1] = (ms - t[0] * 1000) * 1000000
	Return 0
}

UInt_64 pipe(UInt_64 fds)
{
	UInt_64 pair = malloc(16)
	if (pair == 0)
		Return 18446744073709551615
	UInt_64 *p = (UInt_64 *)pair
	p[0] = 0
	p[1] = 0
	/* Arctyx pointer + N is a byte offset, so the write handle sits 8 bytes in. */
	UInt_64 wr = pair + 8
	UInt_32 ok = CreatePipe(pair, wr, 0, 0)
	if (ok == 0)
	{
		free(pair)
		Return 18446744073709551615
	}
	if (p[0] == 0)
	{
		free(pair)
		Return 18446744073709551615
	}
	if (p[1] == 0)
	{
		CloseHandle(p[0])
		free(pair)
		Return 18446744073709551615
	}
	UInt_64 rh = p[0]
	UInt_64 wh = p[1]
	free(pair)
	UInt_64 rfd = FdAlloc(rh, 2)
	UInt_64 wfd = FdAlloc(wh, 2)
	if (rfd >= 64)
	{
		CloseHandle(rh)
		CloseHandle(wh)
		Return 18446744073709551615
	}
	if (wfd >= 64)
	{
		close(rfd)
		CloseHandle(wh)
		Return 18446744073709551615
	}
	UInt_32 *out = (UInt_32 *)fds
	out[0] = rfd
	out[1] = wfd
	Return 0
}

UInt_64 pipe2(UInt_64 fds, UInt_64 flags)
{
	Return pipe(fds)
}

UInt_64 PipeAvail(UInt_64 fd)
{
	UInt_64 h = FdHandle(fd)
	if (h == 0)
		Return 0
	UInt_64 availBuf = malloc(8)
	if (availBuf == 0)
		Return 0
	UInt_64 *av = (UInt_64 *)availBuf
	av[0] = 0
	UInt_32 ok = PeekNamedPipe(h, 0, 0, 0, availBuf, 0)
	UInt_64 n = av[0]
	n = n & 4294967295
	free(availBuf)
	if (ok == 0)
		Return 0
	Return n
}

UInt_64 opendir(Char_8 *path)
{
	FdInit()
	UInt_64 slot = 0
	UInt_64 found = 0
	While (slot < 16)
	{
		UInt_64 *dfind = (UInt_64 *)g_dir_find
		if (dfind[slot] == 0)
		{
			found = 1
			Break
		}
		++slot
	}
	if (found == 0)
		Return 0
	UInt_64 pat = malloc(560)
	if (pat == 0)
		Return 0
	Char_8 *dst = (Char_8 *)pat
	UInt_64 i = 0
	While (i + 3 < 560)
	{
		UInt_64 ch = path[i]
		ch = ch & 255
		dst[i] = ch
		if (ch == 0)
			Break
		++i
	}
	if (i != 0)
	{
		UInt_64 last = dst[i - 1]
		last = last & 255
		if (last != 47)
		{
			if (last != 92)
			{
				dst[i] = 92
				++i
			}
		}
	}
	dst[i] = 42
	dst[i + 1] = 0
	UInt_64 data = malloc(592)
	UInt_64 ent = malloc(280)
	if (data == 0)
	{
		free(pat)
		Return 0
	}
	if (ent == 0)
	{
		free(pat)
		free(data)
		Return 0
	}
	UInt_64 find = FindFirstFileA(dst, data)
	free(pat)
	if (find == 18446744073709551615)
	{
		free(data)
		free(ent)
		Return 0
	}
	UInt_64 *slotFind = (UInt_64 *)g_dir_find
	UInt_64 *slotData = (UInt_64 *)g_dir_data
	UInt_64 *slotEnt = (UInt_64 *)g_dir_ent
	slotFind[slot] = find
	slotData[slot] = data
	slotEnt[slot] = ent
	/* Mark that the first entry is already sitting in data. */
	UInt_64 *meta = (UInt_64 *)ent
	meta[0] = 1
	Return slot + 1
}

UInt_64 readdir(UInt_64 dir)
{
	if (dir == 0)
		Return 0
	UInt_64 slot = dir - 1
	if (slot >= 16)
		Return 0
	UInt_64 *slotFind = (UInt_64 *)g_dir_find
	UInt_64 *slotData = (UInt_64 *)g_dir_data
	UInt_64 *slotEnt = (UInt_64 *)g_dir_ent
	UInt_64 find = slotFind[slot]
	if (find == 0)
		Return 0
	UInt_64 data = slotData[slot]
	UInt_64 ent = slotEnt[slot]
	UInt_64 *meta = (UInt_64 *)ent
	if (meta[0] == 0)
	{
		UInt_32 more = FindNextFileA(find, data)
		if (more == 0)
			Return 0
	}
	meta[0] = 0
	/* WIN32_FIND_DATAA: attributes at 0, cFileName at 44. Linux dirent: type at 18, name at 19. */
	UInt_32 *attr = (UInt_32 *)data
	UInt_64 a = attr[0]
	UInt_64 dtype = 8
	if ((a & 16) != 0)
		dtype = 4
	Char_8 *out = (Char_8 *)ent
	Char_8 *typ = out + 18
	UInt_64 dtb = dtype & 255
	typ[0] = dtb
	Char_8 *name = (Char_8 *)(data + 44)
	Char_8 *dstn = out + 19
	UInt_64 i = 0
	While (i + 1 < 256)
	{
		UInt_64 ch = name[i]
		ch = ch & 255
		dstn[i] = ch
		if (ch == 0)
			Break
		++i
	}
	dstn[i] = 0
	Return ent
}

UInt_64 closedir(UInt_64 dir)
{
	if (dir == 0)
		Return 18446744073709551615
	UInt_64 slot = dir - 1
	if (slot >= 16)
		Return 18446744073709551615
	UInt_64 *slotFind = (UInt_64 *)g_dir_find
	UInt_64 *slotData = (UInt_64 *)g_dir_data
	UInt_64 *slotEnt = (UInt_64 *)g_dir_ent
	UInt_64 find = slotFind[slot]
	if (find != 0)
		FindClose(find)
	if (slotData[slot] != 0)
		free(slotData[slot])
	if (slotEnt[slot] != 0)
		free(slotEnt[slot])
	slotFind[slot] = 0
	slotData[slot] = 0
	slotEnt[slot] = 0
	Return 0
}
