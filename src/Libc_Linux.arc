/* libc.so.6 — flat C ABI imports for Studio (no Studio-owned C). */
Extern "libc.so.6" UInt_64 malloc(UInt_64 size)
Extern "libc.so.6" Void free(UInt_64 ptr)
Extern "libc.so.6" UInt_64 calloc(UInt_64 n, UInt_64 size)
Extern "libc.so.6" UInt_64 realloc(UInt_64 ptr, UInt_64 size)
Extern "libc.so.6" UInt_64 memcpy(UInt_64 dst, UInt_64 src, UInt_64 n)
Extern "libc.so.6" UInt_64 memmove(UInt_64 dst, UInt_64 src, UInt_64 n)
Extern "libc.so.6" UInt_64 memset(UInt_64 dst, UInt_64 c, UInt_64 n)
Extern "libc.so.6" UInt_64 strlen(UInt_64 s)
Extern "libc.so.6" UInt_64 strcmp(UInt_64 a, UInt_64 b)
Extern "libc.so.6" UInt_64 strncmp(UInt_64 a, UInt_64 b, UInt_64 n)
Extern "libc.so.6" Char_8 *strcpy(Char_8 *dst, Char_8 *src)
Extern "libc.so.6" Char_8 *strncpy(Char_8 *dst, Char_8 *src, UInt_64 n)
Extern "libc.so.6" Char_8 *getenv(Char_8 *name)
Extern "libc.so.6" UInt_64 fopen(Char_8 *path, Char_8 *mode)
Extern "libc.so.6" UInt_64 fclose(UInt_64 fp)
Extern "libc.so.6" UInt_64 fread(UInt_64 ptr, UInt_64 size, UInt_64 nmemb, UInt_64 fp)
Extern "libc.so.6" UInt_64 fwrite(UInt_64 ptr, UInt_64 size, UInt_64 nmemb, UInt_64 fp)
Extern "libc.so.6" UInt_64 fgets(Char_8 *buf, UInt_64 size, UInt_64 fp)
Extern "libc.so.6" UInt_64 fprintf(UInt_64 fp, Char_8 *fmt)
Extern "libc.so.6" UInt_64 mkdir(Char_8 *path, UInt_64 mode)
Extern "libc.so.6" UInt_64 access(Char_8 *path, UInt_64 mode)
Extern "libc.so.6" UInt_64 unlink(Char_8 *path)
Extern "libc.so.6" UInt_64 rmdir(Char_8 *path)
Extern "libc.so.6" UInt_64 rename(Char_8 *src, Char_8 *dst)
Extern "libc.so.6" UInt_64 getcwd(Char_8 *buf, UInt_64 size)
Extern "libc.so.6" UInt_64 chdir(Char_8 *path)
Extern "libc.so.6" UInt_64 open(Char_8 *path, UInt_64 flags, UInt_64 mode)
Extern "libc.so.6" UInt_64 close(UInt_64 fd)
Extern "libc.so.6" UInt_64 read(UInt_64 fd, UInt_64 buf, UInt_64 n)
Extern "libc.so.6" UInt_64 write(UInt_64 fd, UInt_64 buf, UInt_64 n)
Extern "libc.so.6" UInt_64 lseek(UInt_64 fd, UInt_64 off, UInt_64 whence)
Extern "libc.so.6" UInt_64 mmap(UInt_64 addr, UInt_64 len, UInt_64 Prot, UInt_64 flags, UInt_64 fd, UInt_64 off)
Extern "libc.so.6" UInt_64 munmap(UInt_64 addr, UInt_64 len)
Extern "libc.so.6" UInt_64 ftruncate(UInt_64 fd, UInt_64 len)
Extern "libc.so.6" UInt_64 fork()
Extern "libc.so.6" UInt_64 execv(Char_8 *path, UInt_64 argv)
Extern "libc.so.6" UInt_64 waitpid(UInt_64 pid, UInt_64 status, UInt_64 options)
Extern "libc.so.6" UInt_64 kill(UInt_64 pid, UInt_64 sig)
Extern "libc.so.6" UInt_64 pipe(UInt_64 fds)
Extern "libc.so.6" UInt_64 dup2(UInt_64 oldfd, UInt_64 newfd)
Extern "libc.so.6" UInt_64 poll(UInt_64 fds, UInt_64 nfds, UInt_64 timeout)
Extern "libc.so.6" UInt_64 dlopen(Char_8 *filename, UInt_64 flags)
Extern "libc.so.6" UInt_64 dlsym(UInt_64 handle, Char_8 *symbol)
Extern "libc.so.6" UInt_64 dlclose(UInt_64 handle)
Extern "libc.so.6" Char_8 *dlerror()
Extern "libc.so.6" Void exit(UInt_64 code)
Extern "libc.so.6" UInt_64 system(Char_8 *cmd)
Extern "libc.so.6" UInt_64 chmod(Char_8 *path, UInt_64 mode)
Extern "libc.so.6" UInt_64 opendir(Char_8 *path)
Extern "libc.so.6" UInt_64 readdir(UInt_64 dir)
Extern "libc.so.6" UInt_64 closedir(UInt_64 dir)
Extern "libc.so.6" UInt_64 pipe2(UInt_64 fds, UInt_64 flags)
/* CLOCK_MONOTONIC = 1; tp → struct timespec { time_t sec; long nsec; } */
Extern "libc.so.6" UInt_64 clock_gettime(UInt_64 clk, UInt_64 tp)
/* Anonymous shm for wl_shm pools (MFD_CLOEXEC = 1). */
Extern "libc.so.6" UInt_64 memfd_create(Char_8 *name, UInt_64 flags)
Extern "libc.so.6" UInt_64 readlink(Char_8 *path, Char_8 *buf, UInt_64 size)

/* libwayland-cursor — theme images for wl_pointer.set_cursor. */
Extern "libwayland-cursor.so.0" UInt_64 wl_cursor_theme_load(UInt_64 name, UInt_64 size, UInt_64 shm)
Extern "libwayland-cursor.so.0" Void wl_cursor_theme_destroy(UInt_64 theme)
Extern "libwayland-cursor.so.0" UInt_64 wl_cursor_theme_get_cursor(UInt_64 theme, Char_8 *name)
Extern "libwayland-cursor.so.0" UInt_64 wl_cursor_image_get_buffer(UInt_64 image)

Namespace ehs
{
	Namespace Libc
	{
		/* open(2) flags */
		UInt_64 O_RDONLY = 0
		UInt_64 O_WRONLY = 1
		UInt_64 O_RDWR = 2
		UInt_64 O_CREAT = 64
		UInt_64 O_TRUNC = 512
		UInt_64 O_CLOEXEC = 524288
		UInt_64 O_NONBLOCK = 2048

		/* mmap */
		UInt_64 PROT_READ = 1
		UInt_64 PROT_WRITE = 2
		UInt_64 MAP_SHARED = 1
		UInt_64 MAP_FAILED = 18446744073709551615

		/* dlopen */
		UInt_64 RTLD_NOW = 2
		UInt_64 RTLD_LAZY = 1

		/* access */
		UInt_64 F_OK = 0

		/* poll */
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

		UInt_64 HostLinux()
		{
			Return 1
		}

		UInt_64 HostMac()
		{
			Return 0
		}
	}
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
	Char_8 proc[] = "/proc/self/exe"
	UInt_64 n = readlink(proc, buf, cap - 1)
	If (n == 0)
		Return 0
	If (n >= cap)
		Return 0
	buf[n] = 0
	Return 1
}
