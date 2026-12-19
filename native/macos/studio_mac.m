/* Cocoa window, software framebuffer, and dialogs for Arctyx Studio.
   Integer C ABI so the Arctyx side never has to pass NSRect by value. */
#import <Cocoa/Cocoa.h>
#include <dirent.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

uint64_t arctx_posix_open(const char *path, uint64_t flags, uint64_t mode)
{
	return (uint64_t)(int64_t)open(path, (int)flags, (mode_t)mode);
}

uint64_t arctx_posix_clock(uint64_t clk, uint64_t tp)
{
	return (uint64_t)(int64_t)clock_gettime((clockid_t)clk, (struct timespec *)(uintptr_t)tp);
}

uint64_t arctx_posix_readdir(uint64_t dir, uint64_t linuxEnt)
{
	struct dirent *ent = readdir((DIR *)(uintptr_t)dir);
	if (!ent || !linuxEnt)
		return 0;
	unsigned char *dst = (unsigned char *)(uintptr_t)linuxEnt;
	memset(dst, 0, 280);
	dst[18] = ent->d_type;
	strncpy((char *)dst + 19, ent->d_name, 255);
	dst[19 + 255] = 0;
	return 1;
}

static NSWindow *g_window = nil;
static NSView *g_view = nil;
static uint32_t *g_pixels = NULL;
static uint64_t g_width = 960;
static uint64_t g_height = 600;
static int g_running = 0;
static uint64_t g_mx = 0, g_my = 0;
static int g_inside = 0;
static uint64_t g_buttons = 0;
static int g_click = 0, g_dbl = 0;
static int g_wd = 0, g_wu = 0, g_wr = 0, g_wl = 0;
static uint64_t g_key_sym[32];
static uint64_t g_key_utf[32];
static int g_key_n = 0;
static uint64_t g_last_utf = 0;
static int g_shift = 0, g_ctrl = 0;
static int g_maximized = 0;

@interface StudioView : NSView
@end

@implementation StudioView
- (BOOL)isFlipped { return YES; }
- (BOOL)acceptsFirstResponder { return YES; }
- (void)drawRect:(NSRect)dirty
{
	(void)dirty;
	if (!g_pixels || g_width == 0 || g_height == 0)
		return;
	CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
	CGContextRef ctx = CGBitmapContextCreate(g_pixels, (size_t)g_width, (size_t)g_height, 8,
		(size_t)g_width * 4, cs, kCGImageAlphaNoneSkipFirst | kCGBitmapByteOrder32Little);
	CGColorSpaceRelease(cs);
	if (!ctx)
		return;
	CGImageRef img = CGBitmapContextCreateImage(ctx);
	CGContextRelease(ctx);
	if (!img)
		return;
	NSGraphicsContext *gc = [NSGraphicsContext currentContext];
	CGContextRef dst = [gc CGContext];
	CGContextSaveGState(dst);
	CGContextTranslateCTM(dst, 0, (CGFloat)g_height);
	CGContextScaleCTM(dst, 1, -1);
	CGContextDrawImage(dst, CGRectMake(0, 0, (CGFloat)g_width, (CGFloat)g_height), img);
	CGContextRestoreGState(dst);
	CGImageRelease(img);
}
- (void)resizePixels
{
	NSRect b = [self bounds];
	uint64_t w = (uint64_t)b.size.width;
	uint64_t h = (uint64_t)b.size.height;
	if (w < 1) w = 1;
	if (h < 1) h = 1;
	if (g_pixels && w == g_width && h == g_height)
		return;
	uint32_t *npx = (uint32_t *)calloc((size_t)(w * h), 4);
	if (!npx)
		return;
	free(g_pixels);
	g_pixels = npx;
	g_width = w;
	g_height = h;
}
- (void)setFrameSize:(NSSize)newSize
{
	[super setFrameSize:newSize];
	[self resizePixels];
}
- (void)noteMouse:(NSEvent *)ev
{
	NSPoint p = [self convertPoint:[ev locationInWindow] fromView:nil];
	g_mx = (uint64_t)p.x;
	g_my = (uint64_t)p.y;
	g_inside = 1;
}
- (void)mouseMoved:(NSEvent *)ev { [self noteMouse:ev]; }
- (void)mouseDragged:(NSEvent *)ev { [self noteMouse:ev]; }
- (void)mouseDown:(NSEvent *)ev
{
	[self noteMouse:ev];
	g_buttons |= 1;
	if ([ev clickCount] >= 2)
		g_dbl = 1;
	else
		g_click = 1;
}
- (void)mouseUp:(NSEvent *)ev { [self noteMouse:ev]; g_buttons &= ~1ull; }
- (void)rightMouseDown:(NSEvent *)ev { [self noteMouse:ev]; g_buttons |= 2; g_click = 1; }
- (void)rightMouseUp:(NSEvent *)ev { [self noteMouse:ev]; g_buttons &= ~2ull; }
- (void)mouseEntered:(NSEvent *)ev { (void)ev; g_inside = 1; }
- (void)mouseExited:(NSEvent *)ev { (void)ev; g_inside = 0; }
- (void)scrollWheel:(NSEvent *)ev
{
	CGFloat dy = [ev scrollingDeltaY];
	CGFloat dx = [ev scrollingDeltaX];
	if (dy > 0.1) g_wu++;
	else if (dy < -0.1) g_wd++;
	if (dx > 0.1) g_wr++;
	else if (dx < -0.1) g_wl++;
}
- (uint64_t)mapKey:(unsigned short)code
{
	switch (code) {
	case 51: return 65288; /* backspace */
	case 48: return 65289; /* tab */
	case 36: return 65293; /* return */
	case 53: return 65307; /* escape */
	case 123: return 65361;
	case 126: return 65362;
	case 124: return 65363;
	case 125: return 65364;
	case 116: return 65365;
	case 121: return 65366;
	case 115: return 65360;
	case 119: return 65367;
	case 117: return 65535;
	case 99: return 65472; /* F3 */
	default: return 0;
	}
}
- (void)keyDown:(NSEvent *)ev
{
	NSEventModifierFlags m = [ev modifierFlags];
	g_shift = (m & NSEventModifierFlagShift) ? 1 : 0;
	g_ctrl = (m & NSEventModifierFlagControl) || (m & NSEventModifierFlagCommand) ? 1 : 0;
	uint64_t sym = [self mapKey:[ev keyCode]];
	NSString *chars = [ev charactersIgnoringModifiers];
	uint64_t utf = 0;
	if ([chars length] > 0)
		utf = (uint64_t)[chars characterAtIndex:0];
	if (sym == 0)
		sym = utf;
	if (sym >= 'A' && sym <= 'Z')
		sym = sym + 32;
	if (g_key_n < 32) {
		g_key_sym[g_key_n] = sym;
		g_key_utf[g_key_n] = (utf >= 32 && utf < 127) ? utf : 0;
		g_key_n++;
	}
}
- (void)flagsChanged:(NSEvent *)ev
{
	NSEventModifierFlags m = [ev modifierFlags];
	g_shift = (m & NSEventModifierFlagShift) ? 1 : 0;
	g_ctrl = (m & NSEventModifierFlagControl) || (m & NSEventModifierFlagCommand) ? 1 : 0;
}
@end

@interface StudioWinDelegate : NSObject <NSWindowDelegate>
@end
@implementation StudioWinDelegate
- (BOOL)windowShouldClose:(NSWindow *)sender { (void)sender; g_running = 0; return YES; }
- (void)windowDidResize:(NSNotification *)n { (void)n; if (g_view) [(StudioView *)g_view resizePixels]; }
@end

static StudioWinDelegate *g_delegate = nil;

uint64_t arctx_mac_open(const char *title, uint64_t w, uint64_t h)
{
	@autoreleasepool {
		[NSApplication sharedApplication];
		[NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
		if (w) g_width = w;
		if (h) g_height = h;
		g_pixels = (uint32_t *)calloc((size_t)(g_width * g_height), 4);
		if (!g_pixels)
			return 1;
		NSRect rect = NSMakeRect(80, 80, (CGFloat)g_width, (CGFloat)g_height);
		g_window = [[NSWindow alloc] initWithContentRect:rect
			styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable)
			backing:NSBackingStoreBuffered defer:NO];
		NSString *t = title ? [NSString stringWithUTF8String:title] : @"Arctyx Studio";
		[g_window setTitle:t];
		g_view = [[StudioView alloc] initWithFrame:rect];
		[g_window setContentView:g_view];
		g_delegate = [[StudioWinDelegate alloc] init];
		[g_window setDelegate:g_delegate];
		[g_window setAcceptsMouseMovedEvents:YES];
		[g_window makeKeyAndOrderFront:nil];
		[g_window makeFirstResponder:g_view];
		[NSApp activateIgnoringOtherApps:YES];
		[NSApp finishLaunching];
		g_running = 1;
		g_maximized = 0;
	}
	return 0;
}

void arctx_mac_close(void)
{
	g_running = 0;
	if (g_window) {
		[g_window close];
		g_window = nil;
	}
	free(g_pixels);
	g_pixels = NULL;
}

uint64_t arctx_mac_pump(uint64_t timeout_ms)
{
	if (!g_running)
		return 0;
	@autoreleasepool {
		NSDate *until = [NSDate dateWithTimeIntervalSinceNow:(timeout_ms ? (timeout_ms / 1000.0) : 0.0)];
		for (;;) {
			NSEvent *ev = [NSApp nextEventMatchingMask:NSEventMaskAny
				untilDate:until inMode:NSDefaultRunLoopMode dequeue:YES];
			if (!ev)
				break;
			[NSApp sendEvent:ev];
			until = [NSDate date];
		}
		[NSApp updateWindows];
	}
	return g_running ? 1 : 0;
}

uint64_t arctx_mac_pixels(void) { return (uint64_t)(uintptr_t)g_pixels; }
uint64_t arctx_mac_width(void) { return g_width; }
uint64_t arctx_mac_height(void) { return g_height; }
uint64_t arctx_mac_mouse_x(void) { return g_mx; }
uint64_t arctx_mac_mouse_y(void) { return g_my; }
uint64_t arctx_mac_mouse_inside(void) { return (uint64_t)g_inside; }
uint64_t arctx_mac_mouse_buttons(void) { return g_buttons; }
uint64_t arctx_mac_take_click(void) { int v = g_click; g_click = 0; return (uint64_t)v; }
uint64_t arctx_mac_take_dbl(void) { int v = g_dbl; g_dbl = 0; return (uint64_t)v; }
uint64_t arctx_mac_take_wd(void) { int v = g_wd; g_wd = 0; return (uint64_t)v; }
uint64_t arctx_mac_take_wu(void) { int v = g_wu; g_wu = 0; return (uint64_t)v; }
uint64_t arctx_mac_take_wr(void) { int v = g_wr; g_wr = 0; return (uint64_t)v; }
uint64_t arctx_mac_take_wl(void) { int v = g_wl; g_wl = 0; return (uint64_t)v; }
uint64_t arctx_mac_take_key(void)
{
	if (g_key_n <= 0)
		return 0;
	uint64_t sym = g_key_sym[0];
	g_last_utf = g_key_utf[0];
	for (int i = 1; i < g_key_n; ++i) {
		g_key_sym[i - 1] = g_key_sym[i];
		g_key_utf[i - 1] = g_key_utf[i];
	}
	g_key_n--;
	return sym;
}
uint64_t arctx_mac_key_utf(void) { return g_last_utf; }
uint64_t arctx_mac_shift(void) { return (uint64_t)g_shift; }
uint64_t arctx_mac_ctrl(void) { return (uint64_t)g_ctrl; }
void arctx_mac_present(void) { if (g_view) [g_view setNeedsDisplay:YES]; }
void arctx_mac_minimize(void) { if (g_window) [g_window miniaturize:nil]; }
void arctx_mac_toggle_max(void)
{
	if (!g_window)
		return;
	[g_window zoom:nil];
	g_maximized = [g_window isZoomed] ? 1 : 0;
}
uint64_t arctx_mac_maximized(void) { return (uint64_t)g_maximized; }
void arctx_mac_set_cursor(uint64_t kind)
{
	if (kind == 2)
		[[NSCursor IBeamCursor] set];
	else
		[[NSCursor arrowCursor] set];
}

static uint64_t copy_path(NSString *path, char *dst, uint64_t cap)
{
	if (!path || !dst || cap == 0)
		return 1;
	const char *u = [path UTF8String];
	if (!u)
		return 1;
	strncpy(dst, u, (size_t)cap - 1);
	dst[cap - 1] = 0;
	return 0;
}

uint64_t arctx_mac_pick(const char *title, char *dst, uint64_t cap, uint64_t folders)
{
	@autoreleasepool {
		NSOpenPanel *panel = [NSOpenPanel openPanel];
		[panel setCanChooseFiles:folders ? NO : YES];
		[panel setCanChooseDirectories:folders ? YES : NO];
		[panel setAllowsMultipleSelection:NO];
		if (title)
			[panel setTitle:[NSString stringWithUTF8String:title]];
		if ([panel runModal] != NSModalResponseOK)
			return 1;
		NSURL *url = [[panel URLs] firstObject];
		return copy_path([url path], dst, cap);
	}
}

uint64_t arctx_mac_note(const char *title, const char *text)
{
	@autoreleasepool {
		NSAlert *alert = [[NSAlert alloc] init];
		[alert setMessageText:title ? [NSString stringWithUTF8String:title] : @"Arctyx Studio"];
		if (text)
			[alert setInformativeText:[NSString stringWithUTF8String:text]];
		[alert addButtonWithTitle:@"OK"];
		[alert runModal];
		return 0;
	}
}

uint64_t arctx_mac_ask(const char *title, const char *initial, char *dst, uint64_t cap)
{
	@autoreleasepool {
		NSAlert *alert = [[NSAlert alloc] init];
		[alert setMessageText:title ? [NSString stringWithUTF8String:title] : @"Name"];
		[alert addButtonWithTitle:@"OK"];
		[alert addButtonWithTitle:@"Cancel"];
		NSTextField *field = [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 420, 24)];
		if (initial)
			[field setStringValue:[NSString stringWithUTF8String:initial]];
		[alert setAccessoryView:field];
		if ([alert runModal] != NSAlertFirstButtonReturn)
			return 1;
		return copy_path([field stringValue], dst, cap);
	}
}
