/* Darwin libSystem with Linux-shaped open flags, dirent layout, and clocks. */
Extern "/usr/lib/libSystem.B.dylib" UInt_64 malloc(UInt_64 size)
Extern "/usr/lib/libSystem.B.dylib" Void free(UInt_64 ptr)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 calloc(UInt_64 n, UInt_64 size)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 realloc(UInt_64 ptr, UInt_64 size)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 memcpy(UInt_64 dst, UInt_64 src, UInt_64 n)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 memmove(UInt_64 dst, UInt_64 src, UInt_64 n)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 memset(UInt_64 dst, UInt_64 c, UInt_64 n)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 strlen(UInt_64 s)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 strcmp(UInt_64 a, UInt_64 b)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 strncmp(UInt_64 a, UInt_64 b, UInt_64 n)
Extern "/usr/lib/libSystem.B.dylib" Char_8 *strcpy(Char_8 *dst, Char_8 *src)
Extern "/usr/lib/libSystem.B.dylib" Char_8 *strncpy(Char_8 *dst, Char_8 *src, UInt_64 n)
Extern "/usr/lib/libSystem.B.dylib" Char_8 *getenv(Char_8 *name)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 fopen(Char_8 *path, Char_8 *mode)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 fclose(UInt_64 fp)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 fread(UInt_64 ptr, UInt_64 size, UInt_64 nmemb, UInt_64 fp)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 fwrite(UInt_64 ptr, UInt_64 size, UInt_64 nmemb, UInt_64 fp)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 fgets(Char_8 *buf, UInt_64 size, UInt_64 fp)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 mkdir(Char_8 *path, UInt_64 mode)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 access(Char_8 *path, UInt_64 mode)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 unlink(Char_8 *path)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 rmdir(Char_8 *path)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 rename(Char_8 *src, Char_8 *dst)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 getcwd(Char_8 *buf, UInt_64 size)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 chdir(Char_8 *path)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 open(Char_8 *path, UInt_64 flags, UInt_64 mode)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 close(UInt_64 fd)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 read(UInt_64 fd, UInt_64 buf, UInt_64 n)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 write(UInt_64 fd, UInt_64 buf, UInt_64 n)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 lseek(UInt_64 fd, UInt_64 off, UInt_64 whence)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 fork()
Extern "/usr/lib/libSystem.B.dylib" UInt_64 execv(Char_8 *path, UInt_64 argv)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 waitpid(UInt_64 pid, UInt_64 status, UInt_64 options)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 kill(UInt_64 pid, UInt_64 sig)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 pipe(UInt_64 fds)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 dup2(UInt_64 oldfd, UInt_64 newfd)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 poll(UInt_64 fds, UInt_64 nfds, UInt_64 timeout)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 fcntl(UInt_64 fd, UInt_64 cmd, UInt_64 arg)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 dlopen(Char_8 *filename, UInt_64 flags)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 dlsym(UInt_64 handle, Char_8 *symbol)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 dlclose(UInt_64 handle)
Extern "/usr/lib/libSystem.B.dylib" Char_8 *dlerror()
Extern "/usr/lib/libSystem.B.dylib" Void exit(UInt_64 code)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 system(Char_8 *cmd)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 chmod(Char_8 *path, UInt_64 mode)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 clock_gettime(UInt_64 clk, UInt_64 tp)
Extern "/usr/lib/libobjc.A.dylib" UInt_64 objc_getClass(Char_8 *name)
Extern "/usr/lib/libobjc.A.dylib" UInt_64 sel_registerName(Char_8 *name)
Extern "/usr/lib/libobjc.A.dylib" UInt_64 objc_msgSend(UInt_64 a0, UInt_64 a1, UInt_64 a2, UInt_64 a3, UInt_64 a4, UInt_64 a5, UInt_64 a6, UInt_64 a7)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 readlink(Char_8 *path, Char_8 *buf, UInt_64 size)
Extern "/usr/lib/libSystem.B.dylib" UInt_32 _NSGetExecutablePath(Char_8 *buf, UInt_32 *bufsize)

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
			Return dlopen(path, flags)
		}

		UInt_64 DlSym(UInt_64 handle, Char_8 *name)
		{
			Return dlsym(handle, name)
		}

		UInt_64 OpenFile(Char_8 *path, UInt_64 flags, UInt_64 mode)
		{
			/* Studio uses Linux open(2) bits; Darwin uses different CREAT/TRUNC/NONBLOCK values. */
			UInt_64 df = flags & 3
			If ((flags & 64) != 0)
				df = df | 512
			If ((flags & 512) != 0)
				df = df | 1024
			If ((flags & 2048) != 0)
				df = df | 4
			If ((flags & 524288) != 0)
				df = df | 16777216
			Return open(path, df, mode)
		}

		UInt_64 ClockGettime(UInt_64 clk, UInt_64 tp)
		{
			/* Linux CLOCK_MONOTONIC is 1; Darwin CLOCK_MONOTONIC is 6. */
			If (clk == 1)
				clk = 6
			Return clock_gettime(clk, tp)
		}

		UInt_64 g_dirent_linux = 0
		UInt_64 g_dir_ready = 0

		UInt_64 ObjSel(Char_8 *name)
		{
			Return sel_registerName(name)
		}

		UInt_64 ObjCls(Char_8 *name)
		{
			Return objc_getClass(name)
		}

		UInt_64 Obj0(UInt_64 obj, Char_8 *sel)
		{
			If (obj == 0)
				Return 0
			Return objc_msgSend(obj, ObjSel(sel), 0, 0, 0, 0, 0, 0)
		}

		UInt_64 Obj1(UInt_64 obj, Char_8 *sel, UInt_64 a)
		{
			If (obj == 0)
				Return 0
			Return objc_msgSend(obj, ObjSel(sel), a, 0, 0, 0, 0, 0)
		}

		UInt_64 Obj2(UInt_64 obj, Char_8 *sel, UInt_64 a, UInt_64 b)
		{
			If (obj == 0)
				Return 0
			Return objc_msgSend(obj, ObjSel(sel), a, b, 0, 0, 0, 0)
		}

		UInt_64 DirEnsure()
		{
			If (g_dir_ready != 0)
				Return 1
			Char_8 found[] = "/System/Library/Frameworks/Foundation.framework/Foundation"
			If (dlopen(found, 2) == 0)
				Return 0
			g_dir_ready = 1
			Return 1
		}

		UInt_64 NSStr(Char_8 *s)
		{
			If (s == 0)
				Return 0
			Char_8 cls[] = "NSString"
			Char_8 sel[] = "stringWithUTF8String:"
			Return Obj1(ObjCls(cls), sel, s)
		}

		UInt_64 OpenDir(Char_8 *path)
		{
			If (path == 0)
				Return 0
			If (DirEnsure() == 0)
				Return 0
			Char_8 pcls[] = "NSAutoreleasePool"
			UInt_64 pool = Obj0(Obj0(ObjCls(pcls), "alloc"), "init")
			Char_8 fcls[] = "NSFileManager"
			UInt_64 fm = Obj0(ObjCls(fcls), "defaultManager")
			UInt_64 names = Obj2(fm, "contentsOfDirectoryAtPath:error:", NSStr(path), 0)
			If (names != 0)
				Obj0(names, "retain")
			If (pool != 0)
				Obj0(pool, "drain")
			If (names == 0)
				Return 0
			UInt_64 h = malloc(528)
			If (h == 0)
			{
				Obj0(names, "release")
				Return 0
			}
			memset(h, 0, 528)
			UInt_64 *hp = (UInt_64 *)h
			hp[0] = names
			hp[1] = 0
			Char_8 *dst = (Char_8 *)(h + 16)
			UInt_64 i = 0
			While (i + 1 < 512)
			{
				UInt_64 ch = path[i]
				ch = ch & 255
				dst[i] = ch
				If (ch == 0)
					Return h
				++i
			}
			dst[511] = 0
			Return h
		}

		Void CloseDir(UInt_64 dir)
		{
			If (dir == 0)
				Return
			UInt_64 *hp = (UInt_64 *)dir
			If (hp[0] != 0)
				Obj0(hp[0], "release")
			free(dir)
			Return
		}

		UInt_64 ReadDir(UInt_64 dir)
		{
			If (dir == 0)
				Return 0
			If (g_dirent_linux == 0)
				g_dirent_linux = malloc(280)
			If (g_dirent_linux == 0)
				Return 0
			UInt_64 *hp = (UInt_64 *)dir
			UInt_64 names = hp[0]
			UInt_64 idx = hp[1]
			If (idx >= Obj0(names, "count"))
				Return 0
			UInt_64 item = Obj1(names, "objectAtIndex:", idx)
			hp[1] = idx + 1
			UInt_64 utf = Obj0(item, "UTF8String")
			If (utf == 0)
				Return 0
			memset(g_dirent_linux, 0, 280)
			Char_8 *src = (Char_8 *)utf
			Char_8 *dst = (Char_8 *)g_dirent_linux
			UInt_64 i = 0
			While (i < 255)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				dst[19 + i] = ch
				If (ch == 0)
					Break
				++i
			}
			dst[19 + 255] = 0
			Char_8 full[1024]
			Char_8 *base = (Char_8 *)(dir + 16)
			UInt_64 n = 0
			While (n + 1 < 1024)
			{
				UInt_64 ch = base[n]
				ch = ch & 255
				full[n] = ch
				If (ch == 0)
					Break
				++n
			}
			If (n > 0)
			{
				UInt_64 last = full[n - 1]
				last = last & 255
				If (last != 47)
				{
					If (n + 1 < 1024)
					{
						full[n] = 47
						++n
					}
				}
			}
			i = 0
			While (n + 1 < 1024)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				full[n] = ch
				If (ch == 0)
					Break
				++n
				++i
			}
			full[n] = 0
			Char_8 fcls[] = "NSFileManager"
			UInt_64 fm = Obj0(ObjCls(fcls), "defaultManager")
			UInt_64 flag = malloc(8)
			UInt_64 isDir = 0
			If (flag != 0)
			{
				UInt_64 *fp = (UInt_64 *)flag
				fp[0] = 0
				Obj2(fm, "fileExistsAtPath:isDirectory:", NSStr(full), flag)
				Char_8 *bp = (Char_8 *)flag
				isDir = bp[0]
				isDir = isDir & 255
				free(flag)
			}
			If (isDir != 0)
				dst[18] = 4
			Else
				dst[18] = 8
			Return g_dirent_linux
		}

		UInt_64 HostLinux()
		{
			Return 0
		}

		UInt_64 HostMac()
		{
			Return 1
		}
	}
}

UInt_64 pipe2(UInt_64 fds, UInt_64 flags)
{
	UInt_64 pr = pipe(fds)
	If (pr != 0)
		Return pr
	UInt_32 *p = (UInt_32 *)fds
	UInt_64 rfd = p[0]
	UInt_64 wfd = p[1]
	If ((flags & 2048) != 0)
	{
		UInt_64 cur = fcntl(rfd, 3, 0)
		fcntl(rfd, 4, cur | 4)
		cur = fcntl(wfd, 3, 0)
		fcntl(wfd, 4, cur | 4)
	}
	Return 0
}

UInt_64 GetEnv(Char_8 *name, Char_8 *buf, UInt_64 cap)
{
	If (buf == 0)
		Return 0
	If (cap == 0)
		Return 0
	buf[0] = 0
	Char_8 *v = getenv(name)
	If (v == 0)
		Return 0
	UInt_64 i = 0
	While (i + 1 < cap)
	{
		UInt_64 ch = v[i]
		ch = ch & 255
		buf[i] = ch
		If (ch == 0)
			Return 1
		++i
	}
	buf[cap - 1] = 0
	Return 1
}

UInt_64 ExePath(Char_8 *buf, UInt_64 cap)
{
	If (buf == 0)
		Return 0
	If (cap < 2)
		Return 0
	buf[0] = 0
	UInt_64 raw = malloc(4)
	If (raw == 0)
		Return 0
	UInt_32 *sz = (UInt_32 *)raw
	sz[0] = cap
	UInt_32 rc = _NSGetExecutablePath(buf, sz)
	free(raw)
	If (rc != 0)
	{
		buf[0] = 0
		Return 0
	}
	Return 1
}
