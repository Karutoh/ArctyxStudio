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
Extern "/usr/lib/libSystem.B.dylib" UInt_64 getcwd(Char_8 *buf, UInt_64 size)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 chdir(Char_8 *path)
Extern "libarctyx_mac.dylib" UInt_64 arctx_posix_open(Char_8 *path, UInt_64 flags, UInt_64 mode)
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
Extern "/usr/lib/libSystem.B.dylib" UInt_64 opendir(Char_8 *path)
Extern "libarctyx_mac.dylib" UInt_64 arctx_posix_readdir(UInt_64 dir, UInt_64 linuxEnt)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 closedir(UInt_64 dir)
Extern "libarctyx_mac.dylib" UInt_64 arctx_posix_clock(UInt_64 clk, UInt_64 tp)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 readlink(Char_8 *path, Char_8 *buf, UInt_64 size)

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
	}
}

UInt_64 g_dirent_linux = 0

UInt_64 open(Char_8 *path, UInt_64 flags, UInt_64 mode)
{
	/* Studio uses Linux open(2) bits; Darwin uses different CREAT/TRUNC/NONBLOCK values. */
	UInt_64 df = flags & 3
	if ((flags & 64) != 0)
		df = df | 512
	if ((flags & 512) != 0)
		df = df | 1024
	if ((flags & 2048) != 0)
		df = df | 4
	if ((flags & 524288) != 0)
		df = df | 16777216
	Return arctx_posix_open(path, df, mode)
}

UInt_64 pipe2(UInt_64 fds, UInt_64 flags)
{
	UInt_64 pr = pipe(fds)
	if (pr != 0)
		Return pr
	UInt_32 *p = (UInt_32 *)fds
	UInt_64 rfd = p[0]
	UInt_64 wfd = p[1]
	if ((flags & 2048) != 0)
	{
		UInt_64 cur = fcntl(rfd, 3, 0)
		fcntl(rfd, 4, cur | 4)
		cur = fcntl(wfd, 3, 0)
		fcntl(wfd, 4, cur | 4)
	}
	Return 0
}

UInt_64 clock_gettime(UInt_64 clk, UInt_64 tp)
{
	/* Linux CLOCK_MONOTONIC is 1; Darwin CLOCK_MONOTONIC is 6. */
	if (clk == 1)
		clk = 6
	Return arctx_posix_clock(clk, tp)
}

UInt_64 readdir(UInt_64 dir)
{
	if (g_dirent_linux == 0)
		g_dirent_linux = malloc(280)
	if (g_dirent_linux == 0)
		Return 0
	UInt_64 ok = arctx_posix_readdir(dir, g_dirent_linux)
	if (ok == 0)
		Return 0
	Return g_dirent_linux
}
