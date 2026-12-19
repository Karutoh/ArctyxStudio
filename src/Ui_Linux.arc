/* Studio IDE chrome: menu, tabs, explorer, editor, console, status. */
#include "Draw.arc"
#include "Window.arc"
#include "Buffer.arc"
#include "Editor.arc"
#include "Build.arc"
#include "OutLog.arc"
#include "FindBar.arc"
#include "WatchBar.arc"
#include "WatchSizeBar.arc"
#include "Decoration.arc"
#include "Project.arc"
#include "Dialog.arc"
#include "Setup.arc"
#include "Debugger.arc"
/* Breakpoints.arc is pulled in via Debugger.arc */

Namespace ehs
{
	Namespace Ui
	{
		/* Metrics for Hack Regular 12×26 grayscale cells. */
		Const UInt_64 PAD = 8
		Const UInt_64 FONT_H = 26
		Const UInt_64 CHAR_W = 12
		/* Tall enough that 26px glyphs are not edge-to-edge in the strip. */
		Const UInt_64 MENU_H = 44
		Const UInt_64 TAB_H = 40
		Const UInt_64 STATUS_H = 32
		Const UInt_64 BAR_H = 32
		Const UInt_64 CONSOLE_H_DEFAULT = 140
		Const UInt_64 CONSOLE_MIN_H = 72
		Const UInt_64 EDITOR_MIN_H = 80
		Const UInt_64 CONSOLE_SPLIT_H = 6
		/* Breakpoint column + 3-digit line numbers (wide hit target). */
		Const UInt_64 BP_COL_W = 26
		Const UInt_64 GUTTER_W = 68
		/* Match glyph cell height so click rows align 1:1 with paint. */
		Const UInt_64 LINE_H = 26
		Const UInt_64 COL_BP = 4293137408
		/* Current debug line — warm amber wash (keeps light text + blue
		   keywords readable) + yellow gutter/caret mark only (XRGB). */
		Const UInt_64 COL_DBG_LINE = 4282925084
		Const UInt_64 COL_DBG_MARK = 4294960640
		/* Disc radius in CSS px; drawn with 2×2 coverage for a smoother edge. */
		Const UInt_64 BP_R = 8
		/* Current-line mark — smaller than the breakpoint disc. */
		Const UInt_64 BP_DBG_R = 5
		Const UInt_64 ROW_H = 32
		Const UInt_64 TAB_MAX = 8
		Const UInt_64 TAB_PATH_CAP = 512
		/* Editor debug-line highlight (set by SyncDebugLocation). */
		UInt_64 g_dbg_view_on = 0
		UInt_64 g_dbg_view_line = 0
		Const UInt_64 TAB_PAD_X = 14
		Const UInt_64 TAB_GAP = 4
		/* Close “x” hit target inside each tab. */
		Const UInt_64 TAB_CLOSE_W = 18
		Const UInt_64 CHIP_GAP = 8
		/* Horizontal inset inside chips/menus (both sides). */
		Const UInt_64 CHIP_PAD_X = 12
		/* Menu / toolbar chip inset (both sides). Keep modest — wide pads
		   collide with the right-hand toolbar at 960px window width. */
		Const UInt_64 ACTION_PAD_X = 12
		Const UInt_64 EX_MAX = 96
		Const UInt_64 EX_MIN_W = 140
		Const UInt_64 EX_DEFAULT_W = 220
		Const UInt_64 EX_SPLIT_W = 6
		Const UInt_64 EDITOR_MIN_W = 200
		Const UInt_64 EX_PATH_CAP = 256
		Const UInt_64 EX_DEPTH_MAX = 5
		Const UInt_64 EX_DIR_MAX = 48
		Const UInt_64 EX_ADD_W = 20
		Const UInt_64 EX_ADD_GAP = 2
		/* HitExplorerAdd / HitExplorerAddFolder: root control (not a list row). */
		Const UInt_64 EX_ADD_ROOT = 18446744073709551614
		Const UInt_64 COL_EX_HOVER = 4280954158
		/* Editor scrollbars — hidden when content fits. */
		Const UInt_64 SB_THICK = 12
		Const UInt_64 SB_MIN_THUMB = 20
		Const UInt_64 SB_EDGE = 6
		Const UInt_64 COL_SB_TRACK = 4281545523
		Const UInt_64 COL_SB_THUMB = 4286545791
		Const UInt_64 COL_SB_THUMB_HI = 4290032820
		Const UInt_64 COL_SB_CORNER = 4280427042

		/* Dark theme with readable contrast (XRGB). */
		Const UInt_64 COL_BG = 4279834905
		Const UInt_64 COL_MENU = 4280427042
		Const UInt_64 COL_TABBAR = 4279900698
		Const UInt_64 COL_TAB_IDLE = 4280624422
		Const UInt_64 COL_TAB_ACTIVE = 4279834905
		Const UInt_64 COL_STATUS = 4279374354
		Const UInt_64 COL_TEXT = 4293190884
		Const UInt_64 COL_WHITE = 4294967295
		Const UInt_64 COL_ACCENT = 4280391419
		Const UInt_64 COL_GUTTER = 4280295456
		Const UInt_64 COL_BORDER = 4282137660
		Const UInt_64 COL_MUTED = 4288256409
		Const UInt_64 COL_CONSOLE = 4279374354
		Const UInt_64 COL_BTN = 4282269250
		Const UInt_64 COL_LINE = 4289309099
		Const UInt_64 COL_RUN = 4281236786
		Const UInt_64 COL_DEBUG = 4280391419
		/* Debug tool chips: Cont / Into / Over / Pause (idle + hover + press). */
		Const UInt_64 COL_DBG_CONT = 4281236786
		Const UInt_64 COL_DBG_CONT_H = 4283088962
		Const UInt_64 COL_DBG_CONT_P = 4279776020
		Const UInt_64 COL_DBG_INTO = 4280391419
		Const UInt_64 COL_DBG_INTO_H = 4281558332
		Const UInt_64 COL_DBG_INTO_P = 4278199612
		Const UInt_64 COL_DBG_OVER = 4283312560
		Const UInt_64 COL_DBG_OVER_H = 4284509200
		Const UInt_64 COL_DBG_OVER_P = 4281544752
		Const UInt_64 COL_DBG_PAUSE = 4294960640
		Const UInt_64 COL_DBG_PAUSE_H = 4294963200
		Const UInt_64 COL_DBG_PAUSE_P = 4291624960
		Const UInt_64 COL_INPUT = 4279572370
		/* Editor text selection wash (XRGB ~#264F78). */
		Const UInt_64 COL_SEL = 4280702792
		/* Find-all match wash (XRGB #515C26). */
		Const UInt_64 COL_FIND = 4283522086
		Const UInt_64 COL_EXIT_OK = 4285192533
		Const UInt_64 COL_EXIT_BAD = 4294207303
		Const UInt_64 CONSOLE_INPUT_H = 30
		Const UInt_64 DEBUG_PANEL_W = 300
		/* VS Code Dark+–style token colors (XRGB). */
		Const UInt_64 COL_KW = 4283849942
		Const UInt_64 COL_TYPE = 4283312560
		Const UInt_64 COL_STR = 4291613048
		Const UInt_64 COL_NUM = 4290039464
		Const UInt_64 COL_CMT = 4285225301
		Const UInt_64 COL_PRE = 4291012288
		Const UInt_64 COL_FN = 4292664490
		Const UInt_64 COL_CLOSE = 4293226787
		Const UInt_64 COL_CHROME = 4284900966
		Const UInt_64 COL_CHROME_ICON = 4294967295
		/* Dropdown row hover / press (XRGB). */
		Const UInt_64 COL_DD_HOVER = 4278798193
		Const UInt_64 COL_DD_PRESS = 4278221516
		Const UInt_64 EDGE = 6
		Const UInt_64 WIN_BTN_W = 32
		Const UInt_64 WIN_BTN = 28
		Const UInt_64 WIN_GAP = 4
		Const UInt_64 WIN_PAD = 8
		Const UInt_64 WIN_ICON = 10
		Const UInt_64 WIN_STROKE = 2
		Const UInt_64 DD_NONE = 18446744073709551615

		UInt_64 g_ui_ready = 0
		UInt_64 g_active_tab = 0
		UInt_64 g_tab_count = 0
		UInt_64 g_status_kind = 0
		UInt_64 g_ui_hot = 0
		/* 0 closed; 1 File, 2 Edit, 3 View, 4 Help */
		UInt_64 g_menu = 0
		Const UInt_64 MENU_COUNT = 4
		/* 0 closed; 1 arch; 2 target; 3 Run/Debug launch; 4 build mode */
		UInt_64 g_tb_dd = 0
		/* Watch type dropdown: 0 closed; watch index+1 when open. */
		UInt_64 g_watch_ty_dd = 0
		UInt_64 g_watch_ty_wi = 0
		UInt_64 g_watch_ty_x = 0
		UInt_64 g_watch_ty_y = 0
		/* 0 Run, 1 Debug — split-button mode. */
		UInt_64 g_run_mode = 0
		/* Hovered dropdown row, or DD_NONE. */
		UInt_64 g_dd_hot = 18446744073709551615
		/* Hovered explorer file row, or DD_NONE. */
		UInt_64 g_ex_hot = 18446744073709551615
		/* Hovered explorer new-file "+" (EX_ADD_ROOT or row index), or DD_NONE. */
		UInt_64 g_ex_add_hot = 18446744073709551615
		/* Hovered explorer new-folder button (EX_ADD_ROOT or row index), or DD_NONE. */
		UInt_64 g_ex_folder_hot = 18446744073709551615
		/* Single-click selection (open/tab only on double-click). */
		UInt_64 g_ex_sel = 18446744073709551615
		/* Published by DrawExplorer — hit-test must match paint. */
		UInt_64 g_ex_list_y = 0
		UInt_64 g_ex_list_bot = 0
		UInt_64 g_ex_row_h = 32
		UInt_64 g_ex_x1 = 0
		UInt_64 g_ex_root_y = 0
		/* Left edge of the add strip (folder button); file "+" is to the right. */
		UInt_64 g_ex_add_x = 0
		UInt_64 g_ex_file_x = 0
		/* Filesystem tree cache (project root scan). */
		UInt_64 g_ex_n = 0
		UInt_64 g_ex_dirty = 1
		UInt_64 g_ex_kind[96]
		UInt_64 g_ex_depth[96]
		Char_8 g_ex_paths[24576]
		Char_8 g_ex_tmp_names[3072]
		UInt_64 g_ex_tmp_kind[48]
		UInt_64 g_ex_tmp_n = 0
		Char_8 g_ex_scan_abs[512]
		Char_8 g_ex_scan_child[512]
		Char_8 g_ex_scan_rel[256]
		Char_8 g_ex_name_buf[256]
		Char_8 g_ex_slash[] = "/"
		/* Hovered tab close button index, or DD_NONE. */
		UInt_64 g_tab_close_hot = 18446744073709551615
		/* Dropdown row height — must exceed FONT_H with visible pad. */
		UInt_64 MENU_ITEM_H = 34
		Char_8 g_linebuf[256]
		Char_8 g_tab_paths[4096]
		/* Stable label storage — locals expire; TextW/StrLen need live pointers. */
		Char_8 g_ml_file[] = "File"
		Char_8 g_ml_edit[] = "Edit"
		Char_8 g_ml_view[] = "View"
		Char_8 g_ml_help[] = "Help"
		Char_8 g_mi_new[] = "New File"
		Char_8 g_mi_newproj[] = "New Project..."
		Char_8 g_mi_openproj[] = "Open Project..."
		Char_8 g_mi_open[] = "Open File..."
		Char_8 g_mi_save[] = "Save"
		Char_8 g_mi_saveproj[] = "Save Project"
		Char_8 g_mi_arctyx[] = "Set Arctyx Path..."
		Char_8 g_mi_exit[] = "Exit"
		Char_8 g_mi_closeproj[] = "Close Project"
		Char_8 g_mi_find[] = "Find"
		Char_8 g_find_lab[] = "Find"
		Char_8 g_find_case_lab[] = "Aa"
		Char_8 g_find_repl_lab[] = "Replace"
		Char_8 g_find_next_lab[] = "Next"
		Char_8 g_find_all_lab[] = "All"
		Char_8 g_find_exp_open[] = "v"
		Char_8 g_find_exp_shut[] = ">"
		/* Find bar close / case / expand / replace hits (published by DrawFindBar). */
		UInt_64 g_find_x0 = 0
		UInt_64 g_find_y0 = 0
		UInt_64 g_find_w = 0
		UInt_64 g_find_h = 0
		UInt_64 g_find_close_x0 = 0
		UInt_64 g_find_close_y0 = 0
		UInt_64 g_find_close_w = 0
		UInt_64 g_find_close_h = 0
		UInt_64 g_find_close_hot = 0
		UInt_64 g_find_case_x0 = 0
		UInt_64 g_find_case_y0 = 0
		UInt_64 g_find_case_w = 0
		UInt_64 g_find_case_h = 0
		UInt_64 g_find_case_hot = 0
		UInt_64 g_find_exp_x0 = 0
		UInt_64 g_find_exp_y0 = 0
		UInt_64 g_find_exp_w = 0
		UInt_64 g_find_exp_h = 0
		UInt_64 g_find_exp_hot = 0
		UInt_64 g_find_in_x0 = 0
		UInt_64 g_find_in_y0 = 0
		UInt_64 g_find_in_w = 0
		UInt_64 g_find_in_h = 0
		UInt_64 g_repl_in_x0 = 0
		UInt_64 g_repl_in_y0 = 0
		UInt_64 g_repl_in_w = 0
		UInt_64 g_repl_in_h = 0
		UInt_64 g_repl_next_x0 = 0
		UInt_64 g_repl_next_y0 = 0
		UInt_64 g_repl_next_w = 0
		UInt_64 g_repl_next_h = 0
		UInt_64 g_repl_next_hot = 0
		UInt_64 g_repl_all_x0 = 0
		UInt_64 g_repl_all_y0 = 0
		UInt_64 g_repl_all_w = 0
		UInt_64 g_repl_all_h = 0
		UInt_64 g_repl_all_hot = 0
		Char_8 g_mi_console[] = "Console"
		Char_8 g_mi_debugger[] = "Debugger"
		Char_8 g_mi_build[] = "Build"
		Char_8 g_mi_github[] = "Github"
		Char_8 g_cmd_github[] = "xdg-open 'https://github.com/Karutoh/ArctyxStudio' >/dev/null 2>&1 &"
		Char_8 g_pt_console[] = "Console"
		Char_8 g_pt_build[] = "Build"
		Char_8 g_pt_debugger[] = "Debugger"
		Char_8 g_ex_title[] = "EXPLORER"
		Char_8 g_ex_noproj[] = "(no project)"
		Char_8 g_path_buf[512]
		Char_8 g_dlg_name[128]
		Char_8 g_tb_build[] = "Build"
		Char_8 g_tb_run[] = "Run"
		Char_8 g_tb_debug[] = "Debug"
		Char_8 g_tb_stop[] = "Stop"
		Char_8 g_tb_chev[] = "v"
		Char_8 g_dbg_clr[] = "Clear"
		Char_8 g_con_clr[] = "Clear"
		/* Console tab-bar Clear button. */
		UInt_64 g_con_clr_x0 = 0
		UInt_64 g_con_clr_y0 = 0
		UInt_64 g_con_clr_w = 0
		UInt_64 g_con_clr_h = 0
		UInt_64 g_con_clr_hot = 0
		/* Debug panel hit layout published by DrawDebugPanel. */
		UInt_64 g_dbg_btn_x0 = 0
		UInt_64 g_dbg_btn_y0 = 0
		UInt_64 g_dbg_btn_h = 0
		UInt_64 g_dbg_btn_w = 0
		UInt_64 g_dbg_btn_gap = 0
		UInt_64 g_dbg_btn_cols = 4
		UInt_64 g_dbg_btn_n = 0
		UInt_64 g_dbg_bp_y0 = 0
		UInt_64 g_dbg_bp_h = 0
		UInt_64 g_dbg_bp_vis = 0
		UInt_64 g_dbg_bp_x0 = 0
		UInt_64 g_dbg_bp_w = 0
		/* ClrBP lives in the BREAKPOINTS header (hit id 6). */
		UInt_64 g_dbg_clr_x0 = 0
		UInt_64 g_dbg_clr_y0 = 0
		UInt_64 g_dbg_clr_w = 0
		UInt_64 g_dbg_clr_h = 0
		/* Stack frames in debug tab — hit ids 200+i. */
		UInt_64 g_dbg_fr_x0 = 0
		UInt_64 g_dbg_fr_w = 0
		UInt_64 g_dbg_fr_y0 = 0
		UInt_64 g_dbg_fr_h = 0
		UInt_64 g_dbg_fr_vis = 0
		UInt_64 g_dbg_watch_x0 = 0
		UInt_64 g_dbg_watch_w = 0
		UInt_64 g_dbg_watch_y0 = 0
		UInt_64 g_dbg_watch_h = 0
		UInt_64 g_dbg_watch_vis = 0
		UInt_64 g_dbg_watch_in_x0 = 0
		UInt_64 g_dbg_watch_in_y0 = 0
		UInt_64 g_dbg_watch_in_w = 0
		UInt_64 g_dbg_watch_in_h = 0
		UInt_64 g_dbg_watch_add_x0 = 0
		UInt_64 g_dbg_watch_add_w = 0
		/* Watch list scroll — bars hide when content fits the viewport. */
		UInt_64 g_watch_vscroll = 0
		UInt_64 g_watch_hscroll = 0
		UInt_64 g_watch_sb_v = 0
		UInt_64 g_watch_sb_h = 0
		UInt_64 g_watch_rows = 0
		UInt_64 g_watch_max_w = 0
		UInt_64 g_watch_view_rows = 1
		UInt_64 g_watch_view_w = 1
		UInt_64 g_watch_list_x0 = 0
		UInt_64 g_watch_list_y0 = 0
		UInt_64 g_watch_list_r = 0
		UInt_64 g_watch_list_b = 0
		/* 0 none, 1 vertical thumb, 2 horizontal thumb */
		UInt_64 g_watch_sb_drag = 0
		UInt_64 g_watch_sb_grab = 0
		/* Optional registers rows inside WATCH (checkbox hit id 502). */
		UInt_64 g_watch_regs = 0
		UInt_64 g_dbg_regs_ck_x0 = 0
		UInt_64 g_dbg_regs_ck_y0 = 0
		UInt_64 g_dbg_regs_ck_w = 0
		UInt_64 g_dbg_regs_ck_h = 0
		Char_8 g_dbg_regs_lab[] = "Regs"
		Char_8 g_dbg_tick[] = "x"
		Char_8 g_tab_x[] = "x"
		Char_8 g_untitled[] = "untitled.arc"
		/* STACK list scroll — bars hide when content fits. */
		UInt_64 g_stack_vscroll = 0
		UInt_64 g_stack_hscroll = 0
		UInt_64 g_stack_sb_v = 0
		UInt_64 g_stack_sb_h = 0
		UInt_64 g_stack_rows = 0
		UInt_64 g_stack_max_w = 0
		UInt_64 g_stack_view_rows = 1
		UInt_64 g_stack_view_w = 1
		UInt_64 g_stack_list_x0 = 0
		UInt_64 g_stack_list_y0 = 0
		UInt_64 g_stack_list_r = 0
		UInt_64 g_stack_list_b = 0
		UInt_64 g_stack_sb_drag = 0
		UInt_64 g_stack_sb_grab = 0
		/* BREAKPOINTS list scroll. */
		UInt_64 g_bp_vscroll = 0
		UInt_64 g_bp_hscroll = 0
		UInt_64 g_bp_sb_v = 0
		UInt_64 g_bp_sb_h = 0
		UInt_64 g_bp_rows = 0
		UInt_64 g_bp_max_w = 0
		UInt_64 g_bp_view_rows = 1
		UInt_64 g_bp_view_w = 1
		UInt_64 g_bp_list_x0 = 0
		UInt_64 g_bp_list_y0 = 0
		UInt_64 g_bp_list_r = 0
		UInt_64 g_bp_list_b = 0
		UInt_64 g_bp_sb_drag = 0
		UInt_64 g_bp_sb_grab = 0
		/* Console output scroll. */
		UInt_64 g_con_vscroll = 0
		UInt_64 g_con_hscroll = 0
		UInt_64 g_con_sb_v = 0
		UInt_64 g_con_sb_h = 0
		UInt_64 g_con_rows = 0
		UInt_64 g_con_max_w = 0
		UInt_64 g_con_view_rows = 1
		UInt_64 g_con_view_w = 1
		UInt_64 g_con_list_x0 = 0
		UInt_64 g_con_list_y0 = 0
		UInt_64 g_con_list_r = 0
		UInt_64 g_con_list_b = 0
		UInt_64 g_con_sb_drag = 0
		UInt_64 g_con_sb_grab = 0
		/* 1 = keep console pinned to newest output. */
		UInt_64 g_con_follow = 1
		/* 1 while inside an unclosed block comment across editor lines. */
		UInt_64 g_hl_block = 0
		/* Last editor layout — click/wheel use the same numbers as paint. */
		UInt_64 g_ed_text_x = 0
		UInt_64 g_ed_text_y = 0
		UInt_64 g_ed_line_h = 26
		UInt_64 g_ed_char_w = 12
		UInt_64 g_ed_max_lines = 1
		UInt_64 g_ed_y0 = 0
		UInt_64 g_ed_y1 = 0
		UInt_64 g_ed_x0 = 0
		UInt_64 g_ed_text_r = 0
		UInt_64 g_ed_text_b = 0
		UInt_64 g_ed_view_cols = 1
		UInt_64 g_sb_vert = 0
		UInt_64 g_sb_horiz = 0
		/* 0 none, 1 vertical thumb drag, 2 horizontal thumb drag */
		UInt_64 g_sb_drag = 0
		UInt_64 g_sb_grab = 0
		UInt_64 g_sb_drag_mx = 0
		UInt_64 g_sb_drag_my = 0
		/* 1 while dragging to extend a text selection in the editor. */
		UInt_64 g_ed_sel_drag = 0
		/* 1 find, 2 replace, 3 watch — drag-select in a single-line field. */
		UInt_64 g_field_drag = 0
		/* Console panel height (px) and vertical splitter drag. */
		UInt_64 g_console_h = 140
		/* Bottom panel: Console / Build / Debugger tabs (closable; View restores). */
		UInt_64 g_bot_console = 1
		UInt_64 g_bot_build = 1
		/* 0 = Console, 1 = Build, 2 = Debugger */
		UInt_64 g_bot_tab = 0
		UInt_64 g_bot_close_hot = 18446744073709551615
		/* Debug content rect published by DrawDebugContent. */
		UInt_64 g_dbg_content_y0 = 0
		UInt_64 g_dbg_content_y1 = 0
		UInt_64 g_dbg_panel_x0 = 0
		UInt_64 g_dbg_panel_w = 0
		UInt_64 g_con_drag = 0
		UInt_64 g_con_drag_my = 0
		UInt_64 g_con_drag_h = 0
		/* Bottom-panel resize grip hover (must MarkDirty — motion alone does not). */
		UInt_64 g_con_split_hot = 0
		/* Explorer panel width (px) and horizontal splitter drag. */
		UInt_64 g_ex_w = 220
		UInt_64 g_ex_drag = 0
		UInt_64 g_ex_drag_mx = 0
		UInt_64 g_ex_drag_w = 0
		UInt_64 g_ex_split_hot = 0
		/* Suppress project auto-save while restoring a loaded session. */
		UInt_64 g_session_lock = 0
		/* Caret blink — wall-clock based (PumpWait returns early on motion). */
		Const UInt_64 CARET_BLINK_MS = 530
		UInt_64 g_caret_visible = 1
		UInt_64 g_blink_last_ms = 0
		UInt_64 g_blink_cursor = 18446744073709551615
		UInt_64 g_blink_find_len = 18446744073709551615
		UInt_64 g_blink_find_focus = 0
		UInt_64 g_blink_repl_len = 18446744073709551615
		UInt_64 g_blink_repl_focus = 0
		UInt_64 g_blink_watch_len = 18446744073709551615
		UInt_64 g_blink_watch_focus = 0
		UInt_64 g_blink_sz_len = 18446744073709551615
		UInt_64 g_blink_sz_focus = 0
		Char_8 g_timespec[16]

		/* Hot ids: 0 none, 1 min, 2 max, 3 close, 4 arch, 5 tgt, 6 build, 7 run,
		   8 launch-drop, 9 build-mode, 10+ editor tabs. */
		UInt_64 g_dbg_vis = 0
		UInt_64 g_dbg_hit = 0

		UInt_64 TextY(UInt_64 barY, UInt_64 barH)
		{
			UInt_64 fh = FONT_H
			UInt_64 off = barH - fh
			off = off / 2
			Return barY + off
		}

		/* Monospace advance — walk bytes locally (no dangling StrLen). */
		UInt_64 TextW(Char_8 *s)
		{
			if (s == 0)
				Return 0
			UInt_64 n = 0
			While (n < 256)
			{
				UInt_64 ch = s[n]
				ch = ch & 255
				if (ch == 0)
					Break
				++n
			}
			Return n * CHAR_W
		}

		UInt_64 ChipW(Char_8 *s)
		{
			UInt_64 w = TextW(s)
			w = w + ACTION_PAD_X
			w = w + ACTION_PAD_X
			Return w
		}

		/* Dropdown button: label + gap + chevron + pads. */
		UInt_64 DdChipW(Char_8 *s)
		{
			UInt_64 w = ACTION_PAD_X + TextW(s)
			w = w + 6
			w = w + CHAR_W
			w = w + ACTION_PAD_X
			Return w
		}

		UInt_64 IsIdentStart(UInt_64 ch)
		{
			if (ch >= 65)
			{
				if (ch <= 90)
					Return 1
			}
			if (ch >= 97)
			{
				if (ch <= 122)
					Return 1
			}
			if (ch == 95)
				Return 1
			Return 0
		}

		UInt_64 IsIdentChar(UInt_64 ch)
		{
			if (IsIdentStart(ch) != 0)
				Return 1
			if (ch >= 48)
			{
				if (ch <= 57)
					Return 1
			}
			Return 0
		}

		UInt_64 IsDigitChar(UInt_64 ch)
		{
			if (ch >= 48)
			{
				if (ch <= 57)
					Return 1
			}
			Return 0
		}

		/* 0 ident, 1 keyword, 2 type, 3 boolean */
		UInt_64 WordKind(Char_8 *w)
		{
			Char_8 k0[] = "If"
			Char_8 k1[] = "Else"
			Char_8 k2[] = "Elif"
			Char_8 k3[] = "While"
			Char_8 k4[] = "For"
			Char_8 k5[] = "Return"
			Char_8 k6[] = "Break"
			Char_8 k7[] = "Continue"
			Char_8 k8[] = "Namespace"
			Char_8 k9[] = "Const"
			Char_8 k10[] = "Class"
			Char_8 k11[] = "Struct"
			Char_8 k12[] = "Enum"
			Char_8 k13[] = "Static"
			Char_8 k14[] = "Extern"
			Char_8 k15[] = "Include"
			Char_8 k16[] = "New"
			Char_8 k17[] = "Del"
			Char_8 k18[] = "Syscall"
			Char_8 k19[] = "FnAddr"
			Char_8 k20[] = "DataAddr"
			Char_8 k21[] = "TypeOf"
			Char_8 k22[] = "IsA"
			Char_8 k23[] = "Alias"
			Char_8 k24[] = "Priv"
			Char_8 k25[] = "Prot"
			Char_8 t0[] = "Void"
			Char_8 t1[] = "Bool"
			Char_8 t2[] = "Byte"
			Char_8 t3[] = "UInt_8"
			Char_8 t4[] = "UInt_16"
			Char_8 t5[] = "UInt_32"
			Char_8 t6[] = "UInt_64"
			Char_8 t7[] = "SInt_8"
			Char_8 t8[] = "SInt_16"
			Char_8 t9[] = "SInt_32"
			Char_8 t10[] = "SInt_64"
			Char_8 t11[] = "Char_8"
			Char_8 t12[] = "Char_16"
			Char_8 t13[] = "Char_32"
			Char_8 t14[] = "Float_32"
			Char_8 t15[] = "Float_64"
			Char_8 b0[] = "true"
			Char_8 b1[] = "false"
			Char_8 b2[] = "True"
			Char_8 b3[] = "False"
			if (Libc.StrCmp(w, k0) == 0)
				Return 1
			if (Libc.StrCmp(w, k1) == 0)
				Return 1
			if (Libc.StrCmp(w, k2) == 0)
				Return 1
			if (Libc.StrCmp(w, k3) == 0)
				Return 1
			if (Libc.StrCmp(w, k4) == 0)
				Return 1
			if (Libc.StrCmp(w, k5) == 0)
				Return 1
			if (Libc.StrCmp(w, k6) == 0)
				Return 1
			if (Libc.StrCmp(w, k7) == 0)
				Return 1
			if (Libc.StrCmp(w, k8) == 0)
				Return 1
			if (Libc.StrCmp(w, k9) == 0)
				Return 1
			if (Libc.StrCmp(w, k10) == 0)
				Return 1
			if (Libc.StrCmp(w, k11) == 0)
				Return 1
			if (Libc.StrCmp(w, k12) == 0)
				Return 1
			if (Libc.StrCmp(w, k13) == 0)
				Return 1
			if (Libc.StrCmp(w, k14) == 0)
				Return 1
			if (Libc.StrCmp(w, k15) == 0)
				Return 1
			if (Libc.StrCmp(w, k16) == 0)
				Return 1
			if (Libc.StrCmp(w, k17) == 0)
				Return 1
			if (Libc.StrCmp(w, k18) == 0)
				Return 1
			if (Libc.StrCmp(w, k19) == 0)
				Return 1
			if (Libc.StrCmp(w, k20) == 0)
				Return 1
			if (Libc.StrCmp(w, k21) == 0)
				Return 1
			if (Libc.StrCmp(w, k22) == 0)
				Return 1
			if (Libc.StrCmp(w, k23) == 0)
				Return 1
			if (Libc.StrCmp(w, k24) == 0)
				Return 1
			if (Libc.StrCmp(w, k25) == 0)
				Return 1
			if (Libc.StrCmp(w, t0) == 0)
				Return 2
			if (Libc.StrCmp(w, t1) == 0)
				Return 2
			if (Libc.StrCmp(w, t2) == 0)
				Return 2
			if (Libc.StrCmp(w, t3) == 0)
				Return 2
			if (Libc.StrCmp(w, t4) == 0)
				Return 2
			if (Libc.StrCmp(w, t5) == 0)
				Return 2
			if (Libc.StrCmp(w, t6) == 0)
				Return 2
			if (Libc.StrCmp(w, t7) == 0)
				Return 2
			if (Libc.StrCmp(w, t8) == 0)
				Return 2
			if (Libc.StrCmp(w, t9) == 0)
				Return 2
			if (Libc.StrCmp(w, t10) == 0)
				Return 2
			if (Libc.StrCmp(w, t11) == 0)
				Return 2
			if (Libc.StrCmp(w, t12) == 0)
				Return 2
			if (Libc.StrCmp(w, t13) == 0)
				Return 2
			if (Libc.StrCmp(w, t14) == 0)
				Return 2
			if (Libc.StrCmp(w, t15) == 0)
				Return 2
			if (Libc.StrCmp(w, b0) == 0)
				Return 3
			if (Libc.StrCmp(w, b1) == 0)
				Return 3
			if (Libc.StrCmp(w, b2) == 0)
				Return 3
			if (Libc.StrCmp(w, b3) == 0)
				Return 3
			Return 0
		}

		Void DrawHlSpan(UInt_64 x, UInt_64 y, Char_8 *line, UInt_64 start, UInt_64 len, UInt_64 color)
		{
			if (len == 0)
				Return
			UInt_64 end = start + len
			UInt_64 saved = line[end]
			saved = saved & 255
			line[end] = 0
			Draw.SetBrush(color)
			Draw.DrawText(x, y, line + start)
			line[end] = saved
			Return
		}

		/* Update g_hl_block from a line without drawing (for scroll-off lines). */
		Void HlFeedBlock(Char_8 *line)
		{
			UInt_64 i = 0
			While (1)
			{
				UInt_64 ch = line[i]
				ch = ch & 255
				if (ch == 0)
					Return
				if (g_hl_block != 0)
				{
					if (ch == 42)
					{
						UInt_64 n = line[i + 1]
						n = n & 255
						if (n == 47)
						{
							g_hl_block = 0
							i = i + 2
							Continue
						}
					}
					++i
					Continue
				}
				if (ch == 47)
				{
					UInt_64 n = line[i + 1]
					n = n & 255
					if (n == 47)
						Return
					if (n == 42)
					{
						g_hl_block = 1
						i = i + 2
						Continue
					}
				}
				if (ch == 34)
				{
					++i
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						if (c2 == 0)
							Return
						if (c2 == 92)
						{
							i = i + 2
							Continue
						}
						++i
						if (c2 == 34)
							Break
					}
					Continue
				}
				++i
			}
			Return
		}

		Void DrawHlLine(UInt_64 x, UInt_64 y, Char_8 *line)
		{
			UInt_64 i = 0
			UInt_64 cx = x
			/* Display column — must match Buffer.ColAt / caret / click. */
			UInt_64 dispCol = 0
			While (1)
			{
				UInt_64 ch = line[i]
				ch = ch & 255
				if (ch == 0)
					Return

				/* Tab → next TAB_STOP boundary (same as Buffer.TabAdvance). */
				if (ch == 9)
				{
					UInt_64 adv = Buffer.TabAdvance(dispCol)
					cx = cx + adv * CHAR_W
					dispCol = dispCol + adv
					++i
					Continue
				}

				/* Continue multi-line block comment. */
				if (g_hl_block != 0)
				{
					UInt_64 start = i
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						if (c2 == 0)
						{
							DrawHlSpan(cx, y, line, start, i - start, COL_CMT)
							Return
						}
						if (c2 == 42)
						{
							UInt_64 n = line[i + 1]
							n = n & 255
							if (n == 47)
							{
								i = i + 2
								g_hl_block = 0
								Break
							}
						}
						++i
					}
					DrawHlSpan(cx, y, line, start, i - start, COL_CMT)
					cx = cx + (i - start) * CHAR_W
					dispCol = dispCol + (i - start)
					Continue
				}

				/* Preprocessor / #include line. */
				if (ch == 35)
				{
					UInt_64 start = i
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						if (c2 == 0)
							Break
						++i
					}
					DrawHlSpan(cx, y, line, start, i - start, COL_PRE)
					Return
				}

				/* // line comment */
				if (ch == 47)
				{
					UInt_64 n = line[i + 1]
					n = n & 255
					if (n == 47)
					{
						UInt_64 start = i
						While (1)
						{
							UInt_64 c2 = line[i]
							c2 = c2 & 255
							if (c2 == 0)
								Break
							++i
						}
						DrawHlSpan(cx, y, line, start, i - start, COL_CMT)
						Return
					}
					if (n == 42)
					{
						UInt_64 start = i
						i = i + 2
						g_hl_block = 1
						While (1)
						{
							UInt_64 c2 = line[i]
							c2 = c2 & 255
							if (c2 == 0)
								Break
							if (c2 == 42)
							{
								UInt_64 n2 = line[i + 1]
								n2 = n2 & 255
								if (n2 == 47)
								{
									i = i + 2
									g_hl_block = 0
									Break
								}
							}
							++i
						}
						DrawHlSpan(cx, y, line, start, i - start, COL_CMT)
						cx = cx + (i - start) * CHAR_W
						dispCol = dispCol + (i - start)
						Continue
					}
				}

				/* String literal */
				if (ch == 34)
				{
					UInt_64 start = i
					++i
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						if (c2 == 0)
							Break
						if (c2 == 92)
						{
							i = i + 2
							Continue
						}
						++i
						if (c2 == 34)
							Break
					}
					DrawHlSpan(cx, y, line, start, i - start, COL_STR)
					cx = cx + (i - start) * CHAR_W
					dispCol = dispCol + (i - start)
					Continue
				}

				/* Character literal */
				if (ch == 39)
				{
					UInt_64 start = i
					++i
					UInt_64 c2 = line[i]
					c2 = c2 & 255
					if (c2 == 92)
						i = i + 2
					elif (c2 != 0)
						++i
					c2 = line[i]
					c2 = c2 & 255
					if (c2 == 39)
						++i
					DrawHlSpan(cx, y, line, start, i - start, COL_STR)
					cx = cx + (i - start) * CHAR_W
					dispCol = dispCol + (i - start)
					Continue
				}

				/* Number (decimal / 0x hex) */
				if (IsDigitChar(ch) != 0)
				{
					UInt_64 start = i
					++i
					UInt_64 hex = 0
					if (ch == 48)
					{
						UInt_64 n = line[i]
						n = n & 255
						if (n == 120)
						{
							hex = 1
							++i
						}
						elif (n == 88)
						{
							hex = 1
							++i
						}
					}
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						if (c2 == 0)
							Break
						if (IsDigitChar(c2) != 0)
						{
							++i
							Continue
						}
						if (c2 == 95)
						{
							++i
							Continue
						}
						if (hex != 0)
						{
							if (c2 >= 97)
							{
								if (c2 <= 102)
								{
									++i
									Continue
								}
							}
							if (c2 >= 65)
							{
								if (c2 <= 70)
								{
									++i
									Continue
								}
							}
						}
						Break
					}
					DrawHlSpan(cx, y, line, start, i - start, COL_NUM)
					cx = cx + (i - start) * CHAR_W
					dispCol = dispCol + (i - start)
					Continue
				}

				/* Identifier / keyword / type / call */
				if (IsIdentStart(ch) != 0)
				{
					UInt_64 start = i
					Char_8 word[64]
					UInt_64 w = 0
					While (IsIdentChar(line[i] & 255) != 0)
					{
						if (w + 1 < 64)
						{
							word[w] = line[i]
							++w
						}
						++i
					}
					word[w] = 0
					UInt_64 kind = WordKind(word)
					UInt_64 color = COL_TEXT
					if (kind == 1)
						color = COL_KW
					elif (kind == 2)
						color = COL_TYPE
					elif (kind == 3)
						color = COL_KW
					else
					{
						UInt_64 j = i
						While (1)
						{
							UInt_64 c2 = line[j]
							c2 = c2 & 255
							if (c2 == 32)
							{
								++j
								Continue
							}
							if (c2 == 9)
							{
								++j
								Continue
							}
							if (c2 == 40)
								color = COL_FN
							Break
						}
					}
					DrawHlSpan(cx, y, line, start, i - start, color)
					cx = cx + (i - start) * CHAR_W
					dispCol = dispCol + (i - start)
					Continue
				}

				/* Whitespace / punctuation */
				DrawHlSpan(cx, y, line, i, 1, COL_MUTED)
				cx = cx + CHAR_W
				dispCol = dispCol + 1
				++i
			}
			Return
		}

		Void CopyZ(Char_8 *dst, Char_8 *src, UInt_64 cap)
		{
			UInt_64 i = 0
			While (i + 1 < cap)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				dst[i] = ch
				if (ch == 0)
					Return
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		Char_8 *TabPath(UInt_64 i)
		{
			Char_8 *base = g_tab_paths
			UInt_64 off = i * TAB_PATH_CAP
			Return base + off
		}

		Char_8 *TabTitle(UInt_64 i)
		{
			Char_8 *p = TabPath(i)
			UInt_64 n = Libc.StrLen(p)
			UInt_64 cut = 0
			UInt_64 j = 0
			While (j < n)
			{
				UInt_64 ch = p[j]
				ch = ch & 255
				if (ch == 47)
					cut = j + 1
				++j
			}
			Return p + cut
		}

		UInt_64 PathEndsWith(Char_8 *path, Char_8 *suf)
		{
			if (path == 0)
				Return 0
			if (suf == 0)
				Return 0
			UInt_64 plen = Libc.StrLen(path)
			UInt_64 slen = Libc.StrLen(suf)
			/* Empty suffix must not match every path (broke empty-tab persist). */
			if (slen == 0)
				Return 0
			if (slen > plen)
				Return 0
			UInt_64 i = 0
			While (i < slen)
			{
				UInt_64 a = path[plen - slen + i]
				a = a & 255
				UInt_64 b = suf[i]
				b = b & 255
				if (a != b)
					Return 0
				++i
			}
			Return 1
		}

		UInt_64 PathsEqual(Char_8 *a, Char_8 *b)
		{
			if (a == 0)
				Return 0
			if (b == 0)
				Return 0
			UInt_64 cmp = Libc.StrCmp(a, b)
			if (cmp == 0)
				Return 1
			if (PathEndsWith(a, b) != 0)
				Return 1
			if (PathEndsWith(b, a) != 0)
				Return 1
			Return 0
		}

		UInt_64 FindTabByPath(Char_8 *path)
		{
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				if (PathsEqual(TabPath(i), path) != 0)
					Return i
				++i
			}
			Return DD_NONE
		}

		/* Switch editor tab and load its buffer. */
		Void ActivateTab(UInt_64 id)
		{
			if (id >= g_tab_count)
				Return
			/* Same tab + matching path — skip reload (keeps unsaved edits).
			   Same tab after ApplyProject still needs Load: g_active_tab is
			   already 0 when the first project tab is created. */
			if (id == g_active_tab)
			{
				if (PathsEqual(Buffer.Path(), TabPath(id)) != 0)
					Return
			}
			elif (Buffer.Modified() != 0)
				Buffer.Save()
			g_active_tab = id
			Buffer.Load(TabPath(id))
			SyncExplorerSel()
			g_status_kind = 0
			FindBar.Blur()
			Window.MarkDirty()
			PersistProjectSession()
			Return
		}

		/* Close tab idx. Closing the last tab leaves an empty editor (no tab). */
		Void CloseTab(UInt_64 idx)
		{
			if (idx >= g_tab_count)
				Return
			FindBar.Blur()
			if (g_tab_count <= 1)
			{
				g_tab_count = 0
				g_active_tab = 0
				Buffer.Clear()
				Buffer.SetPath(0)
				g_status_kind = 0
				Window.MarkDirty()
				PersistProjectSession()
				Return
			}
			UInt_64 i = idx
			While (i + 1 < g_tab_count)
			{
				CopyZ(TabPath(i), TabPath(i + 1), TAB_PATH_CAP)
				++i
			}
			g_tab_count = g_tab_count - 1
			if (g_active_tab == idx)
			{
				if (g_active_tab >= g_tab_count)
					g_active_tab = g_tab_count - 1
				ActivateTab(g_active_tab)
				Return
			}
			if (g_active_tab > idx)
				g_active_tab = g_active_tab - 1
			Window.MarkDirty()
			PersistProjectSession()
			Return
		}

		UInt_64 TabCloseX(UInt_64 i)
		{
			UInt_64 x0 = TabXAt(i)
			UInt_64 tw = TabWAt(i)
			Return x0 + tw - TAB_PAD_X - TAB_CLOSE_W
		}

		/* 1 if (mx,my) is on tab i’s close control. */
		UInt_64 HitTabClose(UInt_64 mx, UInt_64 my, UInt_64 i)
		{
			if (i >= g_tab_count)
				Return 0
			UInt_64 tabTop = MENU_H
			UInt_64 tabBot = MENU_H + TAB_H
			if (my < tabTop)
				Return 0
			if (my >= tabBot)
				Return 0
			UInt_64 cx = TabCloseX(i)
			UInt_64 x1 = TabXAt(i) + TabWAt(i)
			if (mx < cx)
				Return 0
			if (mx >= x1)
				Return 0
			Return 1
		}

		UInt_64 HitTabCloseAt(UInt_64 mx, UInt_64 my)
		{
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				if (HitTabClose(mx, my, i) != 0)
					Return i
				++i
			}
			Return DD_NONE
		}

		/* Focus existing tab or append a new one. */
		Void OpenOrFocusPath(Char_8 *path)
		{
			if (path == 0)
				Return
			UInt_64 found = FindTabByPath(path)
			if (found != DD_NONE)
			{
				ActivateTab(found)
				Return
			}
			if (g_tab_count >= TAB_MAX)
			{
				CopyZ(TabPath(g_active_tab), path, TAB_PATH_CAP)
				ActivateTab(g_active_tab)
				Return
			}
			CopyZ(TabPath(g_tab_count), path, TAB_PATH_CAP)
			g_tab_count = g_tab_count + 1
			ActivateTab(g_tab_count - 1)
			Return
		}

		/* After OpenOrFocusPath: Arctyx resolves same-file calls only once the callee exists. */
		UInt_64 Load()
		{
			UInt_64 rc = Draw.Load()
			if (rc != 0)
				Return rc
			OutLog.Init()
			BuildLog.Init()
			Build.Ensure()
			rc = Editor.Startup()
			if (rc != 0)
				Return rc
			FindBar.Clear()
			FindBar.Close()
			g_ui_ready = 1
			g_tab_count = 0
			g_active_tab = 0
			g_console_h = CONSOLE_H_DEFAULT
			g_con_drag = 0
			g_ex_w = EX_DEFAULT_W
			g_ex_drag = 0
			if (Project.LoadLast() == 0)
				ApplyProject()
			else
			{
				Char_8 defProj[] = "ArctyxStudio.arctyx"
				if (Project.Load(defProj) == 0)
					ApplyProject()
				else
				{
					Buffer.Clear()
					Buffer.SetPath(g_untitled)
				}
			}
			Char_8 ready[] = "ArctyxStudio ready - edit, Build, Run\n"
			OutLog.AppendZ(ready)
			Return 0
		}

		Char_8 *ExPathSlot(UInt_64 i)
		{
			UInt_64 base = (UInt_64)g_ex_paths
			Return (Char_8 *)(base + i * EX_PATH_CAP)
		}

		Char_8 *ExTmpName(UInt_64 i)
		{
			UInt_64 base = (UInt_64)g_ex_tmp_names
			Return (Char_8 *)(base + i * 64)
		}

		/* Copy dirent d_name (offset 19) into g_ex_name_buf. */
		Void ExCopyDirentName(UInt_64 ent)
		{
			g_ex_name_buf[0] = 0
			if (ent == 0)
				Return
			UInt_64 i = 0
			While (i + 1 < 256)
			{
				Char_8 *p = (Char_8 *)(ent + 19 + i)
				UInt_64 ch = p[0]
				ch = ch & 255
				g_ex_name_buf[i] = ch
				if (ch == 0)
					Return
				++i
			}
			g_ex_name_buf[255] = 0
			Return
		}

		UInt_64 ExDirentType(UInt_64 ent)
		{
			if (ent == 0)
				Return 0
			Char_8 *p = (Char_8 *)(ent + 18)
			UInt_64 dt = p[0]
			Return dt & 255
		}

		Void ExAppendZ(Char_8 *dst, UInt_64 cap, Char_8 *suf)
		{
			UInt_64 n = 0
			While (n + 1 < cap)
			{
				UInt_64 ch = dst[n]
				ch = ch & 255
				if (ch == 0)
					Break
				++n
			}
			UInt_64 i = 0
			While (n + 1 < cap)
			{
				UInt_64 ch = suf[i]
				ch = ch & 255
				dst[n] = ch
				if (ch == 0)
					Return
				++n
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		Void ExJoinRel(Char_8 *out, UInt_64 cap, Char_8 *parent, Char_8 *name)
		{
			if (parent == 0)
			{
				CopyZ(out, name, cap)
				Return
			}
			if (parent[0] == 0)
			{
				CopyZ(out, name, cap)
				Return
			}
			CopyZ(out, parent, cap)
			ExAppendZ(out, cap, g_ex_slash)
			ExAppendZ(out, cap, name)
			Return
		}

		Char_8 *ExBaseName(Char_8 *rel)
		{
			UInt_64 n = 0
			UInt_64 cut = 0
			While (n < EX_PATH_CAP)
			{
				UInt_64 ch = rel[n]
				ch = ch & 255
				if (ch == 0)
					Break
				if (ch == 47)
					cut = n + 1
				++n
			}
			Return rel + cut
		}

		UInt_64 ExNameOk(Char_8 *name)
		{
			if (name == 0)
				Return 0
			if (name[0] == 0)
				Return 0
			UInt_64 i = 0
			While (i < 128)
			{
				UInt_64 ch = name[i]
				ch = ch & 255
				if (ch == 0)
					Break
				if (ch == 47)
					Return 0
				if (ch == 92)
					Return 0
				++i
			}
			if (i == 0)
				Return 0
			Char_8 dot[] = "."
			Char_8 dot2[] = ".."
			if (Libc.StrCmp(name, dot) == 0)
				Return 0
			if (Libc.StrCmp(name, dot2) == 0)
				Return 0
			Return 1
		}

		UInt_64 ExIsDirAbs(Char_8 *abs)
		{
			UInt_64 d = opendir(abs)
			if (d == 0)
				Return 0
			closedir(d)
			Return 1
		}

		UInt_64 ExNameLess(Char_8 *a, Char_8 *b)
		{
			UInt_64 i = 0
			While (1)
			{
				UInt_64 ca = a[i]
				ca = ca & 255
				UInt_64 cb = b[i]
				cb = cb & 255
				if (ca < cb)
					Return 1
				if (ca > cb)
					Return 0
				if (ca == 0)
					Return 0
				++i
			}
			Return 0
		}

		Void ExSortTmp()
		{
			UInt_64 n = g_ex_tmp_n
			UInt_64 a = 0
			While (a + 1 < n)
			{
				UInt_64 b = a + 1
				While (b < n)
				{
					UInt_64 ka = g_ex_tmp_kind[a]
					UInt_64 kb = g_ex_tmp_kind[b]
					UInt_64 swap = 0
					/* Directories (1) before files (0). */
					if (ka < kb)
						swap = 1
					elif (ka == kb)
					{
						if (ExNameLess(ExTmpName(b), ExTmpName(a)) != 0)
							swap = 1
					}
					if (swap != 0)
					{
						UInt_64 tk = g_ex_tmp_kind[a]
						g_ex_tmp_kind[a] = g_ex_tmp_kind[b]
						g_ex_tmp_kind[b] = tk
						Char_8 tmp[64]
						CopyZ(tmp, ExTmpName(a), 64)
						CopyZ(ExTmpName(a), ExTmpName(b), 64)
						CopyZ(ExTmpName(b), tmp, 64)
					}
					++b
				}
				++a
			}
			Return
		}

		Void ExAddNode(Char_8 *rel, UInt_64 kind, UInt_64 depth)
		{
			if (g_ex_n >= EX_MAX)
				Return
			CopyZ(ExPathSlot(g_ex_n), rel, EX_PATH_CAP)
			g_ex_kind[g_ex_n] = kind
			g_ex_depth[g_ex_n] = depth
			g_ex_n = g_ex_n + 1
			Return
		}

		Void ExScanDir(Char_8 *rel, UInt_64 depth)
		{
			if (g_ex_n >= EX_MAX)
				Return
			if (depth >= EX_DEPTH_MAX)
				Return
			if (rel[0] == 0)
				CopyZ(g_ex_scan_abs, Project.Root(), 512)
			else
				Project.Join(g_ex_scan_abs, 512, Project.Root(), rel)
			UInt_64 dir = opendir(g_ex_scan_abs)
			if (dir == 0)
				Return
			Char_8 parentAbs[512]
			CopyZ(parentAbs, g_ex_scan_abs, 512)
			Char_8 parentRel[256]
			CopyZ(parentRel, rel, 256)
			g_ex_tmp_n = 0
			While (1)
			{
				UInt_64 ent = readdir(dir)
				if (ent == 0)
					Break
				ExCopyDirentName(ent)
				UInt_64 c0 = g_ex_name_buf[0]
				c0 = c0 & 255
				if (c0 == 0)
					Continue
				if (c0 == 46)
					Continue
				if (g_ex_tmp_n >= EX_DIR_MAX)
					Continue
				Project.Join(g_ex_scan_child, 512, parentAbs, g_ex_name_buf)
				UInt_64 dt = ExDirentType(ent)
				UInt_64 kind = 0
				if (dt == 4)
					kind = 1
				elif (dt == 0)
				{
					if (ExIsDirAbs(g_ex_scan_child) != 0)
						kind = 1
				}
				elif (dt == 10)
				{
					if (ExIsDirAbs(g_ex_scan_child) != 0)
						kind = 1
				}
				CopyZ(ExTmpName(g_ex_tmp_n), g_ex_name_buf, 64)
				g_ex_tmp_kind[g_ex_tmp_n] = kind
				g_ex_tmp_n = g_ex_tmp_n + 1
			}
			closedir(dir)
			ExSortTmp()
			/* Local snapshot so recursive scans can reuse g_ex_tmp_*. */
			Char_8 snap[3072]
			UInt_64 snapKind[48]
			UInt_64 snapN = g_ex_tmp_n
			UInt_64 si = 0
			While (si < snapN)
			{
				UInt_64 base = (UInt_64)snap
				Char_8 *slot = (Char_8 *)(base + si * 64)
				CopyZ(slot, ExTmpName(si), 64)
				snapKind[si] = g_ex_tmp_kind[si]
				++si
			}
			si = 0
			While (si < snapN)
			{
				if (g_ex_n >= EX_MAX)
					Break
				UInt_64 base = (UInt_64)snap
				Char_8 *nm = (Char_8 *)(base + si * 64)
				ExJoinRel(g_ex_scan_rel, 256, parentRel, nm)
				Char_8 nodeRel[256]
				CopyZ(nodeRel, g_ex_scan_rel, 256)
				UInt_64 kind = snapKind[si]
				ExAddNode(nodeRel, kind, depth)
				if (kind != 0)
					ExScanDir(nodeRel, depth + 1)
				++si
			}
			Return
		}

		Void RebuildExplorer()
		{
			g_ex_n = 0
			g_ex_dirty = 0
			if (Project.Loaded() == 0)
				Return
			Char_8 empty[] = ""
			ExScanDir(empty, 0)
			Return
		}

		Void EnsureExplorer()
		{
			/* Avoid scanning mid-ApplyProject while tabs are still opening. */
			if (g_session_lock != 0)
				Return
			if (g_ex_dirty != 0)
				RebuildExplorer()
			Return
		}

		Void MarkExplorerDirty()
		{
			g_ex_dirty = 1
			Return
		}

		UInt_64 ExplorerCount()
		{
			EnsureExplorer()
			Return g_ex_n
		}

		Char_8 *ExplorerLabel(UInt_64 idx)
		{
			EnsureExplorer()
			if (idx >= g_ex_n)
			{
				g_path_buf[0] = 0
				Return g_path_buf
			}
			Return ExBaseName(ExPathSlot(idx))
		}

		Char_8 *ExplorerPath(UInt_64 idx)
		{
			EnsureExplorer()
			if (idx >= g_ex_n)
			{
				g_path_buf[0] = 0
				Return g_path_buf
			}
			Project.Join(g_path_buf, 512, Project.Root(), ExPathSlot(idx))
			Return g_path_buf
		}

		UInt_64 ExplorerIsDir(UInt_64 idx)
		{
			EnsureExplorer()
			if (idx >= g_ex_n)
				Return 0
			Return g_ex_kind[idx]
		}

		UInt_64 ExplorerDepth(UInt_64 idx)
		{
			EnsureExplorer()
			if (idx >= g_ex_n)
				Return 0
			Return g_ex_depth[idx]
		}

		Char_8 *ExplorerRootLabel()
		{
			if (Project.Loaded() == 0)
				Return g_ex_noproj
			Return Project.Name()
		}

		UInt_64 ExplorerSelected(UInt_64 idx)
		{
			Char_8 *cur = Buffer.Path()
			if (cur == 0)
				Return 0
			if (cur[0] == 0)
				Return 0
			if (ExplorerIsDir(idx) != 0)
				Return 0
			Char_8 want[512]
			CopyZ(want, ExplorerPath(idx), 512)
			if (PathsEqual(cur, want) != 0)
				Return 1
			Return 0
		}

		/* Keep at most one explorer selection lit (active tab wins). */
		Void SyncExplorerSel()
		{
			g_ex_sel = DD_NONE
			UInt_64 n = ExplorerCount()
			UInt_64 i = 0
			While (i < n)
			{
				if (ExplorerSelected(i) != 0)
				{
					g_ex_sel = i
					Return
				}
				++i
			}
			Return
		}

		UInt_64 ExplorerMaxW()
		{
			UInt_64 w = Window.Width()
			UInt_64 dbgW = DebugPanelW()
			UInt_64 reserve = EDITOR_MIN_W + dbgW + SB_EDGE
			if (w <= reserve + EX_MIN_W)
				Return EX_MIN_W
			Return w - reserve
		}

		Void SetExplorerW(UInt_64 ew)
		{
			if (ew < EX_MIN_W)
				ew = EX_MIN_W
			UInt_64 maxW = ExplorerMaxW()
			if (ew > maxW)
				ew = maxW
			g_ex_w = ew
			Return
		}

		UInt_64 ExplorerWidth()
		{
			UInt_64 w = g_ex_w
			if (w < EX_MIN_W)
				w = EX_MIN_W
			UInt_64 maxW = ExplorerMaxW()
			if (w > maxW)
				w = maxW
			Return w
		}

		/* Hit the painted grip strip only (inside the explorer edge). */
		UInt_64 HitExplorerSplit(UInt_64 mx, UInt_64 my)
		{
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 bot = ConsoleTopY()
			if (my < contentTop)
				Return 0
			if (my >= bot)
				Return 0
			UInt_64 ew = ExplorerWidth()
			UInt_64 grip = EX_SPLIT_W
			if (grip > ew)
				grip = ew
			UInt_64 x0 = ew - grip
			if (mx < x0)
				Return 0
			if (mx >= ew)
				Return 0
			Return 1
		}

		/* Open/focus a tab for an explorer file row (double-click only). */
		Void OpenExplorerEntry(UInt_64 idx)
		{
			if (ExplorerIsDir(idx) != 0)
				Return
			Char_8 *path = ExplorerPath(idx)
			g_ex_sel = idx
			OpenOrFocusPath(path)
			Return
		}

		/* Jump editor to a breakpoints-list entry (double-click). */
		Void GotoBreakpointAt(UInt_64 bpi)
		{
			Char_8 *bp = Breakpoints.PathAt(bpi)
			UInt_64 bln = Breakpoints.LineAt(bpi)
			if (bp == 0)
				Return
			if (bp[0] == 0)
				Return
			OpenOrFocusPath(bp)
			if (bln == 0)
				bln = 1
			Buffer.SetCursor(Buffer.OffsetOfLine(bln))
			Window.MarkDirty()
			Return
		}

		/* Resolve parent dir for an explorer add control (root or folder row). */
		UInt_64 ExplorerAddDirRel(UInt_64 addId, Char_8 *dirRel, UInt_64 cap)
		{
			dirRel[0] = 0
			if (addId == EX_ADD_ROOT)
				Return 1
			if (addId >= g_ex_n)
				Return 0
			if (ExplorerIsDir(addId) == 0)
				Return 0
			CopyZ(dirRel, ExPathSlot(addId), cap)
			Return 1
		}

		/* "+" next to root or a folder — create a new file in that directory. */
		Void ExplorerAddFile(UInt_64 addId)
		{
			if (Project.Loaded() == 0)
				Return
			Char_8 dirRel[256]
			if (ExplorerAddDirRel(addId, dirRel, 256) == 0)
				Return
			if (Dialog.AskFileName(g_dlg_name, 128) != 0)
				Return
			if (ExNameOk(g_dlg_name) == 0)
				Return
			Char_8 rel[256]
			ExJoinRel(rel, 256, dirRel, g_dlg_name)
			Char_8 abs[512]
			Project.Join(abs, 512, Project.Root(), rel)
			if (Project.Exists(abs) != 0)
			{
				OpenOrFocusPath(abs)
				Return
			}
			if (Project.CreateEmptyFile(abs) != 0)
				Return
			Project.AddFile(rel)
			PersistProjectSession()
			MarkExplorerDirty()
			RebuildExplorer()
			OpenOrFocusPath(abs)
			SyncExplorerSel()
			Window.MarkDirty()
			Return
		}

		/* Folder+ button — create a new directory under root or a folder. */
		Void ExplorerAddFolder(UInt_64 addId)
		{
			if (Project.Loaded() == 0)
				Return
			Char_8 dirRel[256]
			if (ExplorerAddDirRel(addId, dirRel, 256) == 0)
				Return
			if (Dialog.AskFolderName(g_dlg_name, 128) != 0)
				Return
			if (ExNameOk(g_dlg_name) == 0)
				Return
			Char_8 rel[256]
			ExJoinRel(rel, 256, dirRel, g_dlg_name)
			Char_8 abs[512]
			Project.Join(abs, 512, Project.Root(), rel)
			if (Project.Exists(abs) != 0)
			{
				MarkExplorerDirty()
				RebuildExplorer()
				SyncExplorerSel()
				Window.MarkDirty()
				Return
			}
			if (Project.CreateDir(abs) != 0)
				Return
			MarkExplorerDirty()
			RebuildExplorer()
			SyncExplorerSel()
			Window.MarkDirty()
			Return
		}

		/* Push editor/debugger session into the in-memory project before Save. */
		Void SyncProjectSession()
		{
			if (Project.Loaded() == 0)
				Return
			Project.ClearSession()
			Project.SetConsoleH(g_console_h)
			Project.SetExplorerW(g_ex_w)
			Project.SetBotPanel(g_bot_console, g_bot_build, g_dbg_vis, g_bot_tab)
			Project.SetRunMode(g_run_mode)
			Char_8 rel[256]
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				Char_8 *path = TabPath(i)
				if (PathsEqual(path, g_untitled) == 0)
				{
					if (path[0] != 0)
					{
						Project.RelFromAbs(path, rel, 256)
						if (rel[0] != 0)
							Project.AddOpen(rel)
					}
				}
				++i
			}
			if (g_tab_count == 0)
				Project.SetActiveRel(0)
			elif (g_active_tab < g_tab_count)
			{
				Char_8 *ap = TabPath(g_active_tab)
				if (PathsEqual(ap, g_untitled) == 0)
				{
					if (ap[0] != 0)
					{
						Project.RelFromAbs(ap, rel, 256)
						Project.SetActiveRel(rel)
					}
				}
			}
			UInt_64 bn = Breakpoints.Count()
			i = 0
			While (i < bn)
			{
				Char_8 *bp = Breakpoints.PathAt(i)
				UInt_64 ln = Breakpoints.LineAt(i)
				if (bp != 0)
				{
					if (bp[0] != 0)
					{
						if (ln != 0)
						{
							Project.RelFromAbs(bp, rel, 256)
							if (rel[0] != 0)
								Project.AddBreakpoint(rel, ln)
						}
					}
				}
				++i
			}
			Return
		}

		Void PersistProjectSession()
		{
			if (g_session_lock != 0)
				Return
			if (Project.Loaded() == 0)
				Return
			SyncProjectSession()
			Project.Save(0)
			/* Reload .arctyx into the editor only when that file is the active tab. */
			if (g_tab_count != 0)
			{
				Char_8 *bp = Buffer.Path()
				if (bp[0] != 0)
				{
					Char_8 *pp = Project.Path()
					if (PathsEqual(bp, pp) != 0)
						Buffer.Load(pp)
				}
			}
			Return
		}

		/* After load/create: restore tabs, breakpoints, and console height. */
		Void ApplyProject()
		{
			g_session_lock = 1
			g_tab_count = 0
			/* Force ActivateTab to Load even when the new tab index is 0. */
			g_active_tab = DD_NONE
			g_ex_sel = DD_NONE
			g_ex_hot = DD_NONE
			Breakpoints.ClearAll()
			SetConsoleH(Project.ConsoleH())
			SetExplorerW(Project.ExplorerW())
			g_bot_console = Project.BotConsole()
			g_bot_build = Project.BotBuild()
			g_dbg_vis = Project.BotDebug()
			g_bot_tab = Project.BotTab()
			g_run_mode = Project.RunMode()
			EnsureBotTab()

			UInt_64 n = Project.OpenCount()
			if (n == 0)
			{
				/* Saved empty tab strip — keep the editor blank. */
				Buffer.Clear()
				Buffer.SetPath(0)
				g_active_tab = 0
			}
			else
			{
				UInt_64 i = 0
				While (i < n)
				{
					CopyZ(g_path_buf, Project.OpenAbs(i), 512)
					if (g_path_buf[0] != 0)
						OpenOrFocusPath(g_path_buf)
					++i
				}
				CopyZ(g_path_buf, Project.ActiveAbs(), 512)
				if (g_path_buf[0] != 0)
					OpenOrFocusPath(g_path_buf)
			}

			UInt_64 bn = Project.BpCount()
			UInt_64 bi = 0
			While (bi < bn)
			{
				CopyZ(g_path_buf, Project.BpAbs(bi), 512)
				UInt_64 ln = Project.BpLine(bi)
				if (g_path_buf[0] != 0)
				{
					if (ln != 0)
						Breakpoints.Add(g_path_buf, ln)
				}
				++bi
			}

			g_session_lock = 0
			MarkExplorerDirty()
			RebuildExplorer()
			SyncExplorerSel()
			Window.MarkDirty()
			Return
		}

		Void DoCompile()
		{
			ShowBuildPanel()
			if (Project.Loaded() != 0)
			{
				Build.PreferOut(Project.OutputAbs())
				Build.CompileEntry(Project.EntryAbs())
			}
			else
				Build.CompileBuffer()
			Return
		}

		Void DoRun()
		{
			if (Project.Loaded() != 0)
				Build.PreferOut(Project.OutputAbs())
			Build.RunOut()
			Return
		}

		UInt_64 BottomOpen()
		{
			if (g_bot_console != 0)
				Return 1
			if (g_bot_build != 0)
				Return 1
			if (g_dbg_vis != 0)
				Return 1
			Return 0
		}

		Void EnsureBotTab()
		{
			if (g_bot_tab == 0)
			{
				if (g_bot_console == 0)
				{
					if (g_bot_build != 0)
						g_bot_tab = 1
					elif (g_dbg_vis != 0)
						g_bot_tab = 2
				}
			}
			elif (g_bot_tab == 1)
			{
				if (g_bot_build == 0)
				{
					if (g_bot_console != 0)
						g_bot_tab = 0
					elif (g_dbg_vis != 0)
						g_bot_tab = 2
				}
			}
			elif (g_dbg_vis == 0)
			{
				if (g_bot_console != 0)
					g_bot_tab = 0
				elif (g_bot_build != 0)
					g_bot_tab = 1
			}
			Return
		}

		Void ShowConsolePanel()
		{
			g_bot_console = 1
			g_bot_tab = 0
			if (g_console_h < CONSOLE_H_DEFAULT)
				SetConsoleH(CONSOLE_H_DEFAULT)
			PersistProjectSession()
			Return
		}

		Void ShowBuildPanel()
		{
			g_bot_build = 1
			g_bot_tab = 1
			if (g_console_h < CONSOLE_H_DEFAULT)
				SetConsoleH(CONSOLE_H_DEFAULT)
			PersistProjectSession()
			Return
		}

		Void ShowDebugPanel()
		{
			g_dbg_vis = 1
			g_bot_tab = 2
			if (g_console_h < 240)
				SetConsoleH(240)
			PersistProjectSession()
			Return
		}

		Void CloseConsolePanel()
		{
			g_bot_console = 0
			EnsureBotTab()
			PersistProjectSession()
			Return
		}

		Void CloseBuildPanel()
		{
			g_bot_build = 0
			EnsureBotTab()
			PersistProjectSession()
			Return
		}

		Void CloseDebugPanel()
		{
			g_dbg_vis = 0
			EnsureBotTab()
			PersistProjectSession()
			Return
		}

		Void ToggleDebugPanel()
		{
			if (g_dbg_vis != 0)
				CloseDebugPanel()
			else
				ShowDebugPanel()
			Return
		}

		/* Paint one frame if dirty — used while waiting so Cont doesn't freeze. */
		Void PumpPaint()
		{
			UInt_64 dirty = Window.TakeDirty()
			if (dirty == 2)
			{
				Window.BeginFrame()
				Render()
				Window.Present()
			}
			elif (dirty == 1)
			{
				RenderChrome()
				DrawDropdowns()
				Window.PresentRegion(0, 0, Window.Width(), 340)
			}
			Return
		}

		/* Wait for debuggee stop without starving Wayland (blocking waitpid
		   was killing the Studio window mid-debug). */
		Void WaitDebuggerStop()
		{
			UInt_64 guard = 0
			While (Debugger.IsRunning() != 0)
			{
				if (Debugger.Poll() != 0)
					Break
				UInt_64 alive = Window.PumpWait(16)
				if (alive == 0)
					Break
				/* Clicks (Stop, etc.) must work while Cont/RunTo waits. */
				HandleInput()
				Tick()
				/* Keep Stop/Debug chip in sync while Cont is in flight. */
				Window.MarkDirty()
				PumpPaint()
				++guard
				if (guard > 6250)
					Break
			}
			if (Debugger.Pid() == 0)
				ClearDebugView()
			Window.MarkDirty()
			PumpPaint()
			Return
		}

		Void DoDebugStart()
		{
			/* Compile output → Build; debuggee I/O → Console. */
			ShowBuildPanel()
			g_run_mode = 1
			if (Project.Loaded() != 0)
			{
				Build.PreferOut(Project.OutputAbs())
				Build.CompileEntry(Project.EntryAbs())
			}
			else
				Build.CompileBuffer()
			Char_8 *exe = Build.LastExe()
			if (Debugger.Start(exe) != 0)
			{
				Window.MarkDirty()
				Return
			}
			ShowConsolePanel()
			ShowDebugPanel()
			/* Auto-run to first gutter BP (attach stop has no editor highlight).
			   Use Breakpoints.Count — ArmedCount was 0 when plant failed silently. */
			if (Breakpoints.Count() != 0)
			{
				if (Debugger.Cont() == 0)
					WaitDebuggerStop()
			}
			SyncDebugLocation()
			Window.MarkDirty()
			Return
		}

		/* Stop while a debug/run session exists (incl. paused at a BP).
		   Clears back to Run/Debug when the session ends (pid gone). */
		UInt_64 LaunchActive()
		{
			if (Debugger.Pid() != 0)
				Return 1
			if (Build.IsRunning() != 0)
				Return 1
			Return 0
		}

		Void DoTerminate()
		{
			if (Debugger.Pid() != 0)
				Debugger.Stop()
			if (Build.IsRunning() != 0)
				Build.KillRun()
			ClearDebugView()
			SyncDebugLocation()
			Window.MarkDirty()
			Return
		}

		/* Split-button primary: Stop while a session is active, else launch. */
		Void DoLaunch()
		{
			if (LaunchActive() != 0)
			{
				DoTerminate()
				Return
			}
			if (g_run_mode == 0)
			{
				g_status_kind = 2
				ShowConsolePanel()
				DoRun()
			}
			else
			{
				g_status_kind = 2
				DoDebugStart()
			}
			Return
		}

		Char_8 *LaunchLabel()
		{
			if (LaunchActive() != 0)
				Return g_tb_stop
			if (g_run_mode == 0)
				Return g_tb_run
			Return g_tb_debug
		}

		Void FmtHex16(Char_8 *dst, UInt_64 v)
		{
			dst[0] = 48
			dst[1] = 120
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 nibble = v >> ((15 - i) * 4)
				nibble = nibble & 15
				if (nibble < 10)
					dst[2 + i] = 48 + nibble
				else
					dst[2 + i] = 87 + nibble
				++i
			}
			dst[18] = 0
			Return
		}

		/* Bare 16-digit hex (no 0x) for dense register rows. */
		Void FmtHexRaw16(Char_8 *dst, UInt_64 v)
		{
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 nibble = v >> ((15 - i) * 4)
				nibble = nibble & 15
				if (nibble < 10)
					dst[i] = 48 + nibble
				else
					dst[i] = 87 + nibble
				++i
			}
			dst[16] = 0
			Return
		}

		/* Decimal into dst[off..]; no pointer arithmetic (Arctyx stack+offset SEGV). */
		Void FmtU64At(Char_8 *dst, UInt_64 off, UInt_64 v, UInt_64 cap)
		{
			if (cap < 2)
				Return
			if (off >= cap)
				Return
			if (v == 0)
			{
				dst[off] = 48
				if (off + 1 < cap)
					dst[off + 1] = 0
				Return
			}
			Char_8 tmp[24]
			UInt_64 n = 0
			UInt_64 x = v
			While (x != 0)
			{
				if (n >= 20)
					Break
				tmp[n] = 48 + (x % 10)
				++n
				x = x / 10
			}
			UInt_64 i = 0
			While (i < n)
			{
				if (off + i + 1 >= cap)
					Break
				dst[off + i] = tmp[n - 1 - i]
				++i
			}
			if (off + i < cap)
				dst[off + i] = 0
			Return
		}

		Void FmtU64(Char_8 *dst, UInt_64 v, UInt_64 cap)
		{
			FmtU64At(dst, 0, v, cap)
			Return
		}

		Char_8 g_path_base[256]

		/* Basename into stable scratch — avoid `path + offset` pointer math. */
		Char_8 *PathBase(Char_8 *path)
		{
			g_path_base[0] = 0
			if (path == 0)
				Return g_path_base
			UInt_64 base = 0
			UInt_64 i = 0
			While (i < 512)
			{
				UInt_64 ch = path[i]
				ch = ch & 255
				if (ch == 0)
					Break
				if (ch == 47)
					base = i + 1
				++i
			}
			UInt_64 j = 0
			While (j + 1 < 256)
			{
				UInt_64 ch2 = path[base + j]
				ch2 = ch2 & 255
				g_path_base[j] = ch2
				if (ch2 == 0)
					Break
				++j
			}
			g_path_base[255] = 0
			Return g_path_base
		}

		UInt_64 HitDebugBtn(UInt_64 mx, UInt_64 my)
		{
			if (g_dbg_vis == 0)
				Return 0
			if (g_bot_tab != 2)
				Return 0
			UInt_64 x0 = g_dbg_panel_x0
			UInt_64 pw = g_dbg_panel_w
			if (pw == 0)
				Return 0
			if (mx < x0)
				Return 0
			if (mx >= x0 + pw)
				Return 0
			if (my < g_dbg_content_y0)
				Return 0
			if (my >= g_dbg_content_y1)
				Return 0

			/* Regs checkbox → 502 (before other hits so the small target wins). */
			if (g_dbg_regs_ck_w != 0)
			{
				if (mx >= g_dbg_regs_ck_x0)
				{
					if (mx < g_dbg_regs_ck_x0 + g_dbg_regs_ck_w)
					{
						if (my >= g_dbg_regs_ck_y0)
						{
							if (my < g_dbg_regs_ck_y0 + g_dbg_regs_ck_h)
								Return 502
						}
					}
				}
			}

			/* Action buttons — Cont / Into / Over / Pause icon squares. */
			if (g_dbg_btn_n != 0)
			{
				UInt_64 gap = g_dbg_btn_gap
				UInt_64 bh = g_dbg_btn_h
				UInt_64 bw = g_dbg_btn_w
				UInt_64 i = 0
				While (i < g_dbg_btn_n)
				{
					UInt_64 bx = g_dbg_btn_x0 + i * (bw + gap)
					UInt_64 by = g_dbg_btn_y0
					if (mx >= bx)
					{
						if (mx < bx + bw)
						{
							if (my >= by)
							{
								if (my < by + bh)
									Return i + 1
							}
						}
					}
					++i
				}
			}

			/* ClrBP in BREAKPOINTS header → 6. */
			if (g_dbg_clr_w != 0)
			{
				if (mx >= g_dbg_clr_x0)
				{
					if (mx < g_dbg_clr_x0 + g_dbg_clr_w)
					{
						if (my >= g_dbg_clr_y0)
						{
							if (my < g_dbg_clr_y0 + g_dbg_clr_h)
								Return 6
						}
					}
				}
			}

			/* Stack frames → 200 + index (accounts for vertical scroll). */
			if (HitStackList(mx, my) != 0)
			{
				UInt_64 fn = Debugger.FrameCount()
				if (fn != 0)
				{
					if (g_dbg_fr_h != 0)
					{
						UInt_64 rel = my - g_stack_list_y0
						UInt_64 fi = g_stack_vscroll + rel / g_dbg_fr_h
						if (fi < fn)
							Return 200 + fi
					}
				}
			}

			/* Watch Add button → 500; identifier field → 501. */
			if (g_dbg_watch_in_h != 0)
			{
				if (my >= g_dbg_watch_in_y0)
				{
					if (my < g_dbg_watch_in_y0 + g_dbg_watch_in_h)
					{
						if (mx >= g_dbg_watch_add_x0)
						{
							if (mx < g_dbg_watch_add_x0 + g_dbg_watch_add_w)
								Return 500
						}
						if (mx >= g_dbg_watch_in_x0)
						{
							if (mx < g_dbg_watch_in_x0 + g_dbg_watch_in_w)
								Return 501
						}
					}
				}
			}

			/* Watch rows → 300 + local index (accounts for vertical scroll).
			   Type dropdown owns the pointer — do not hover-highlight rows. */
			if (g_watch_ty_dd == 0)
			{
				if (HitWatchList(mx, my) != 0)
				{
					UInt_64 ln = Debugger.LocalCount()
					if (ln != 0)
					{
						if (g_dbg_watch_h != 0)
						{
							UInt_64 rel = my - g_watch_list_y0
							UInt_64 wi = g_watch_vscroll + rel / g_dbg_watch_h
							if (wi < ln)
								Return 300 + wi
						}
					}
				}
			}

			/* Breakpoint rows → 100 + index (accounts for vertical scroll). */
			if (HitBpList(mx, my) != 0)
			{
				UInt_64 bpn = Breakpoints.Count()
				if (bpn != 0)
				{
					if (g_dbg_bp_h != 0)
					{
						UInt_64 rel = my - g_bp_list_y0
						UInt_64 bi = g_bp_vscroll + rel / g_dbg_bp_h
						if (bi < bpn)
							Return 100 + bi
					}
				}
			}
			Return 0
		}

		Void DrawDbgReg(UInt_64 x, UInt_64 y, Char_8 *name, UInt_64 val)
		{
			Char_8 hex[20]
			FmtHexRaw16(hex, val)
			Draw.SetBrush(COL_MUTED)
			Draw.DrawTextHScroll(x, y, name, g_watch_hscroll)
			Draw.SetBrush(COL_TEXT)
			Draw.DrawTextHScroll(x + 5 * CHAR_W, y, hex, g_watch_hscroll)
			Return
		}

		UInt_64 WatchContentRows()
		{
			UInt_64 n = Debugger.LocalCount()
			if (g_watch_regs == 1)
			{
				if (Debugger.HaveRegs() != 0)
					n = n + 18
				else
					n = n + 1
			}
			elif (n == 0)
				n = 1
			Return n
		}

		UInt_64 WatchTypeColX()
		{
			Return 23 * CHAR_W
		}

		UInt_64 WatchValColX()
		{
			Return 34 * CHAR_W
		}

		UInt_64 WatchSizeColX()
		{
			Return 12 * CHAR_W
		}

		UInt_64 WatchSizeColW()
		{
			Return 10 * CHAR_W
		}

		UInt_64 WatchContentMaxW()
		{
			UInt_64 cw = CHAR_W
			UInt_64 maxw = 40 * cw
			UInt_64 ln = Debugger.LocalCount()
			UInt_64 i = 0
			While (i < ln)
			{
				UInt_64 nw = 2 + TextW(Debugger.WatchDisplayName(i))
				if (Debugger.LocalCanHeapSize(i) != 0)
					nw = WatchSizeColX() + WatchSizeColW() + 2
				if (nw > maxw)
					maxw = nw
				UInt_64 tw = WatchTypeColX() + TextW(Debugger.LocalType(i)) + cw
				if (tw > maxw)
					maxw = tw
				UInt_64 vw = WatchValColX() + TextW(Debugger.LocalValue(i)) + 4 * cw
				if (vw > maxw)
					maxw = vw
				++i
			}
			if (g_watch_regs == 1)
			{
				UInt_64 rw = 22 * cw
				if (rw > maxw)
					maxw = rw
			}
			Return maxw
		}

		UInt_64 WatchMaxVScroll()
		{
			if (g_watch_rows > g_watch_view_rows)
				Return g_watch_rows - g_watch_view_rows
			Return 0
		}

		UInt_64 WatchMaxHScroll()
		{
			if (g_watch_max_w > g_watch_view_w)
				Return g_watch_max_w - g_watch_view_w
			Return 0
		}

		Void ClampWatchScroll()
		{
			UInt_64 mv = WatchMaxVScroll()
			if (g_watch_vscroll > mv)
				g_watch_vscroll = mv
			UInt_64 mh = WatchMaxHScroll()
			if (g_watch_hscroll > mh)
				g_watch_hscroll = mh
			Return
		}

		UInt_64, UInt_64 WatchSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_watch_rows
			UInt_64 view = g_watch_view_rows
			UInt_64 maxSy = WatchMaxVScroll()
			UInt_64 th = trackH
			if (rows != 0)
				th = (trackH * view) / rows
			if (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			if (th > trackH)
				th = trackH
			if (maxSy != 0)
			{
				if (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			if (maxSy != 0)
			{
				UInt_64 range = trackH - th
				ty = trackY0 + (range * g_watch_vscroll) / maxSy
			}
			Return ty, th
		}

		UInt_64, UInt_64 WatchSbHorizThumb(UInt_64 trackX0, UInt_64 trackW)
		{
			UInt_64 cols = g_watch_max_w
			UInt_64 view = g_watch_view_w
			UInt_64 maxSx = WatchMaxHScroll()
			UInt_64 tw = trackW
			if (cols != 0)
				tw = (trackW * view) / cols
			if (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			if (tw > trackW)
				tw = trackW
			if (maxSx != 0)
			{
				if (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			if (maxSx != 0)
			{
				UInt_64 range = trackW - tw
				tx = trackX0 + (range * g_watch_hscroll) / maxSx
			}
			Return tx, tw
		}

		Void ScrollWatchFromVertThumb(UInt_64 my)
		{
			UInt_64 trackY0 = g_watch_list_y0
			UInt_64 trackH = 1
			if (g_watch_list_b > g_watch_list_y0)
				trackH = g_watch_list_b - g_watch_list_y0
			UInt_64 thy, thh = WatchSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = WatchMaxVScroll()
			UInt_64 range = 0
			if (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			if (my > g_watch_sb_grab + trackY0)
				rel = my - g_watch_sb_grab - trackY0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSy != 0)
					next = (rel * maxSy) / range
			}
			if (next > maxSy)
				next = maxSy
			if (next == g_watch_vscroll)
				Return
			g_watch_vscroll = next
			Window.MarkDirty()
			Return
		}

		Void ScrollWatchFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_watch_list_x0
			UInt_64 trackW = 1
			if (g_watch_list_r > g_watch_list_x0)
				trackW = g_watch_list_r - g_watch_list_x0
			UInt_64 thx, thw = WatchSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = WatchMaxHScroll()
			UInt_64 range = 0
			if (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			if (mx > g_watch_sb_grab + trackX0)
				rel = mx - g_watch_sb_grab - trackX0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSx != 0)
					next = (rel * maxSx) / range
			}
			if (next > maxSx)
				next = maxSx
			if (next == g_watch_hscroll)
				Return
			g_watch_hscroll = next
			Window.MarkDirty()
			Return
		}

		/* 0=none, 1=vertical, 2=horizontal */
		UInt_64 HitWatchScrollbar(UInt_64 mx, UInt_64 my)
		{
			if (g_watch_sb_v == 0)
			{
				if (g_watch_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_watch_list_r
			UInt_64 lb = g_watch_list_b
			UInt_64 sbR = lr
			if (g_watch_sb_v != 0)
				sbR = lr + SB_THICK
			if (g_watch_sb_v != 0)
			{
				if (mx >= lr)
				{
					if (mx < sbR)
					{
						if (my >= g_watch_list_y0)
						{
							if (my < lb)
								Return 1
						}
					}
				}
			}
			if (g_watch_sb_h != 0)
			{
				if (my >= lb)
				{
					if (my < lb + SB_THICK)
					{
						if (mx >= g_watch_list_x0)
						{
							if (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		UInt_64 HitWatchList(UInt_64 mx, UInt_64 my)
		{
			if (g_watch_list_r <= g_watch_list_x0)
				Return 0
			if (mx < g_watch_list_x0)
				Return 0
			if (mx >= g_watch_list_r)
				Return 0
			if (my < g_watch_list_y0)
				Return 0
			if (my >= g_watch_list_b)
				Return 0
			Return 1
		}

		/* Stack / BP / console scroll — keep helpers ≤6 args (Arctyx ABI). */
		UInt_64 StackMaxVScroll()
		{
			if (g_stack_rows > g_stack_view_rows)
				Return g_stack_rows - g_stack_view_rows
			Return 0
		}

		UInt_64 StackMaxHScroll()
		{
			if (g_stack_max_w > g_stack_view_w)
				Return g_stack_max_w - g_stack_view_w
			Return 0
		}

		Void ClampStackScroll()
		{
			UInt_64 mv = StackMaxVScroll()
			if (g_stack_vscroll > mv)
				g_stack_vscroll = mv
			UInt_64 mh = StackMaxHScroll()
			if (g_stack_hscroll > mh)
				g_stack_hscroll = mh
			Return
		}

		UInt_64, UInt_64 StackSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_stack_rows
			UInt_64 view = g_stack_view_rows
			UInt_64 maxSy = StackMaxVScroll()
			UInt_64 th = trackH
			if (rows != 0)
				th = (trackH * view) / rows
			if (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			if (th > trackH)
				th = trackH
			if (maxSy != 0)
			{
				if (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			if (maxSy != 0)
			{
				UInt_64 range = trackH - th
				ty = trackY0 + (range * g_stack_vscroll) / maxSy
			}
			Return ty, th
		}

		UInt_64, UInt_64 StackSbHorizThumb(UInt_64 trackX0, UInt_64 trackW)
		{
			UInt_64 cols = g_stack_max_w
			UInt_64 view = g_stack_view_w
			UInt_64 maxSx = StackMaxHScroll()
			UInt_64 tw = trackW
			if (cols != 0)
				tw = (trackW * view) / cols
			if (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			if (tw > trackW)
				tw = trackW
			if (maxSx != 0)
			{
				if (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			if (maxSx != 0)
			{
				UInt_64 range = trackW - tw
				tx = trackX0 + (range * g_stack_hscroll) / maxSx
			}
			Return tx, tw
		}

		Void ScrollStackFromVertThumb(UInt_64 my)
		{
			UInt_64 trackY0 = g_stack_list_y0
			UInt_64 trackH = 1
			if (g_stack_list_b > g_stack_list_y0)
				trackH = g_stack_list_b - g_stack_list_y0
			UInt_64 thy, thh = StackSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = StackMaxVScroll()
			UInt_64 range = 0
			if (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			if (my > g_stack_sb_grab + trackY0)
				rel = my - g_stack_sb_grab - trackY0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSy != 0)
					next = (rel * maxSy) / range
			}
			if (next > maxSy)
				next = maxSy
			if (next == g_stack_vscroll)
				Return
			g_stack_vscroll = next
			Window.MarkDirty()
			Return
		}

		Void ScrollStackFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_stack_list_x0
			UInt_64 trackW = 1
			if (g_stack_list_r > g_stack_list_x0)
				trackW = g_stack_list_r - g_stack_list_x0
			UInt_64 thx, thw = StackSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = StackMaxHScroll()
			UInt_64 range = 0
			if (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			if (mx > g_stack_sb_grab + trackX0)
				rel = mx - g_stack_sb_grab - trackX0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSx != 0)
					next = (rel * maxSx) / range
			}
			if (next > maxSx)
				next = maxSx
			if (next == g_stack_hscroll)
				Return
			g_stack_hscroll = next
			Window.MarkDirty()
			Return
		}

		UInt_64 HitStackScrollbar(UInt_64 mx, UInt_64 my)
		{
			if (g_stack_sb_v == 0)
			{
				if (g_stack_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_stack_list_r
			UInt_64 lb = g_stack_list_b
			UInt_64 sbR = lr
			if (g_stack_sb_v != 0)
				sbR = lr + SB_THICK
			if (g_stack_sb_v != 0)
			{
				if (mx >= lr)
				{
					if (mx < sbR)
					{
						if (my >= g_stack_list_y0)
						{
							if (my < lb)
								Return 1
						}
					}
				}
			}
			if (g_stack_sb_h != 0)
			{
				if (my >= lb)
				{
					if (my < lb + SB_THICK)
					{
						if (mx >= g_stack_list_x0)
						{
							if (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		UInt_64 HitStackList(UInt_64 mx, UInt_64 my)
		{
			if (g_stack_list_r <= g_stack_list_x0)
				Return 0
			if (mx < g_stack_list_x0)
				Return 0
			if (mx >= g_stack_list_r)
				Return 0
			if (my < g_stack_list_y0)
				Return 0
			if (my >= g_stack_list_b)
				Return 0
			Return 1
		}

		UInt_64 StackContentRows()
		{
			UInt_64 n = Debugger.FrameCount()
			if (n == 0)
				n = 1
			Return n
		}

		UInt_64 StackContentMaxW()
		{
			UInt_64 cw = CHAR_W
			UInt_64 maxw = 18 * cw
			UInt_64 fn = Debugger.FrameCount()
			if (fn == 0)
			{
				Char_8 ns[] = "(stop to unwind)"
				UInt_64 ew = TextW(ns)
				if (ew > maxw)
					maxw = ew
				Return maxw
			}
			UInt_64 i = 0
			While (i < fn)
			{
				UInt_64 tw = 2 + TextW(Debugger.FrameLabel(i))
				if (tw > maxw)
					maxw = tw
				++i
			}
			Return maxw
		}

		UInt_64 BpMaxVScroll()
		{
			if (g_bp_rows > g_bp_view_rows)
				Return g_bp_rows - g_bp_view_rows
			Return 0
		}

		UInt_64 BpMaxHScroll()
		{
			if (g_bp_max_w > g_bp_view_w)
				Return g_bp_max_w - g_bp_view_w
			Return 0
		}

		Void ClampBpScroll()
		{
			UInt_64 mv = BpMaxVScroll()
			if (g_bp_vscroll > mv)
				g_bp_vscroll = mv
			UInt_64 mh = BpMaxHScroll()
			if (g_bp_hscroll > mh)
				g_bp_hscroll = mh
			Return
		}

		UInt_64, UInt_64 BpSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_bp_rows
			UInt_64 view = g_bp_view_rows
			UInt_64 maxSy = BpMaxVScroll()
			UInt_64 th = trackH
			if (rows != 0)
				th = (trackH * view) / rows
			if (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			if (th > trackH)
				th = trackH
			if (maxSy != 0)
			{
				if (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			if (maxSy != 0)
			{
				UInt_64 range = trackH - th
				ty = trackY0 + (range * g_bp_vscroll) / maxSy
			}
			Return ty, th
		}

		UInt_64, UInt_64 BpSbHorizThumb(UInt_64 trackX0, UInt_64 trackW)
		{
			UInt_64 cols = g_bp_max_w
			UInt_64 view = g_bp_view_w
			UInt_64 maxSx = BpMaxHScroll()
			UInt_64 tw = trackW
			if (cols != 0)
				tw = (trackW * view) / cols
			if (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			if (tw > trackW)
				tw = trackW
			if (maxSx != 0)
			{
				if (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			if (maxSx != 0)
			{
				UInt_64 range = trackW - tw
				tx = trackX0 + (range * g_bp_hscroll) / maxSx
			}
			Return tx, tw
		}

		Void ScrollBpFromVertThumb(UInt_64 my)
		{
			UInt_64 trackY0 = g_bp_list_y0
			UInt_64 trackH = 1
			if (g_bp_list_b > g_bp_list_y0)
				trackH = g_bp_list_b - g_bp_list_y0
			UInt_64 thy, thh = BpSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = BpMaxVScroll()
			UInt_64 range = 0
			if (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			if (my > g_bp_sb_grab + trackY0)
				rel = my - g_bp_sb_grab - trackY0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSy != 0)
					next = (rel * maxSy) / range
			}
			if (next > maxSy)
				next = maxSy
			if (next == g_bp_vscroll)
				Return
			g_bp_vscroll = next
			Window.MarkDirty()
			Return
		}

		Void ScrollBpFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_bp_list_x0
			UInt_64 trackW = 1
			if (g_bp_list_r > g_bp_list_x0)
				trackW = g_bp_list_r - g_bp_list_x0
			UInt_64 thx, thw = BpSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = BpMaxHScroll()
			UInt_64 range = 0
			if (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			if (mx > g_bp_sb_grab + trackX0)
				rel = mx - g_bp_sb_grab - trackX0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSx != 0)
					next = (rel * maxSx) / range
			}
			if (next > maxSx)
				next = maxSx
			if (next == g_bp_hscroll)
				Return
			g_bp_hscroll = next
			Window.MarkDirty()
			Return
		}

		UInt_64 HitBpScrollbar(UInt_64 mx, UInt_64 my)
		{
			if (g_bp_sb_v == 0)
			{
				if (g_bp_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_bp_list_r
			UInt_64 lb = g_bp_list_b
			UInt_64 sbR = lr
			if (g_bp_sb_v != 0)
				sbR = lr + SB_THICK
			if (g_bp_sb_v != 0)
			{
				if (mx >= lr)
				{
					if (mx < sbR)
					{
						if (my >= g_bp_list_y0)
						{
							if (my < lb)
								Return 1
						}
					}
				}
			}
			if (g_bp_sb_h != 0)
			{
				if (my >= lb)
				{
					if (my < lb + SB_THICK)
					{
						if (mx >= g_bp_list_x0)
						{
							if (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		UInt_64 HitBpList(UInt_64 mx, UInt_64 my)
		{
			if (g_bp_list_r <= g_bp_list_x0)
				Return 0
			if (mx < g_bp_list_x0)
				Return 0
			if (mx >= g_bp_list_r)
				Return 0
			if (my < g_bp_list_y0)
				Return 0
			if (my >= g_bp_list_b)
				Return 0
			Return 1
		}

		UInt_64 BpContentRows()
		{
			UInt_64 n = Breakpoints.Count()
			if (n == 0)
				n = 1
			Return n
		}

		UInt_64 BpContentMaxW()
		{
			UInt_64 cw = CHAR_W
			UInt_64 maxw = 16 * cw
			UInt_64 bpn = Breakpoints.Count()
			if (bpn == 0)
			{
				Char_8 none[] = "click gutter to set"
				UInt_64 ew = TextW(none)
				if (ew > maxw)
					maxw = ew
				Return maxw
			}
			UInt_64 i = 0
			While (i < bpn)
			{
				Char_8 *bp = Breakpoints.PathAt(i)
				Char_8 *bn = PathBase(bp)
				UInt_64 tw = cw + TextW(bn) + 8 * cw
				if (tw > maxw)
					maxw = tw
				++i
			}
			Return maxw
		}

		UInt_64 ConMaxVScroll()
		{
			if (g_con_rows > g_con_view_rows)
				Return g_con_rows - g_con_view_rows
			Return 0
		}

		UInt_64 ConMaxHScroll()
		{
			if (g_con_max_w > g_con_view_w)
				Return g_con_max_w - g_con_view_w
			Return 0
		}

		Void ClampConScroll()
		{
			UInt_64 mv = ConMaxVScroll()
			if (g_con_vscroll > mv)
				g_con_vscroll = mv
			UInt_64 mh = ConMaxHScroll()
			if (g_con_hscroll > mh)
				g_con_hscroll = mh
			Return
		}

		Void ConUpdateFollow()
		{
			UInt_64 mv = ConMaxVScroll()
			if (g_con_vscroll >= mv)
				g_con_follow = 1
			else
				g_con_follow = 0
			Return
		}

		Void ConApplyFollow()
		{
			if (g_con_follow != 0)
				g_con_vscroll = ConMaxVScroll()
			Return
		}

		UInt_64, UInt_64 ConSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_con_rows
			UInt_64 view = g_con_view_rows
			UInt_64 maxSy = ConMaxVScroll()
			UInt_64 th = trackH
			if (rows != 0)
				th = (trackH * view) / rows
			if (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			if (th > trackH)
				th = trackH
			if (maxSy != 0)
			{
				if (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			if (maxSy != 0)
			{
				UInt_64 range = trackH - th
				ty = trackY0 + (range * g_con_vscroll) / maxSy
			}
			Return ty, th
		}

		UInt_64, UInt_64 ConSbHorizThumb(UInt_64 trackX0, UInt_64 trackW)
		{
			UInt_64 cols = g_con_max_w
			UInt_64 view = g_con_view_w
			UInt_64 maxSx = ConMaxHScroll()
			UInt_64 tw = trackW
			if (cols != 0)
				tw = (trackW * view) / cols
			if (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			if (tw > trackW)
				tw = trackW
			if (maxSx != 0)
			{
				if (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			if (maxSx != 0)
			{
				UInt_64 range = trackW - tw
				tx = trackX0 + (range * g_con_hscroll) / maxSx
			}
			Return tx, tw
		}

		Void ScrollConFromVertThumb(UInt_64 my)
		{
			UInt_64 trackY0 = g_con_list_y0
			UInt_64 trackH = 1
			if (g_con_list_b > g_con_list_y0)
				trackH = g_con_list_b - g_con_list_y0
			UInt_64 thy, thh = ConSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = ConMaxVScroll()
			UInt_64 range = 0
			if (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			if (my > g_con_sb_grab + trackY0)
				rel = my - g_con_sb_grab - trackY0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSy != 0)
					next = (rel * maxSy) / range
			}
			if (next > maxSy)
				next = maxSy
			if (next == g_con_vscroll)
				Return
			g_con_vscroll = next
			ConUpdateFollow()
			Window.MarkDirty()
			Return
		}

		Void ScrollConFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_con_list_x0
			UInt_64 trackW = 1
			if (g_con_list_r > g_con_list_x0)
				trackW = g_con_list_r - g_con_list_x0
			UInt_64 thx, thw = ConSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = ConMaxHScroll()
			UInt_64 range = 0
			if (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			if (mx > g_con_sb_grab + trackX0)
				rel = mx - g_con_sb_grab - trackX0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSx != 0)
					next = (rel * maxSx) / range
			}
			if (next > maxSx)
				next = maxSx
			if (next == g_con_hscroll)
				Return
			g_con_hscroll = next
			Window.MarkDirty()
			Return
		}

		UInt_64 HitConScrollbar(UInt_64 mx, UInt_64 my)
		{
			if (g_con_sb_v == 0)
			{
				if (g_con_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_con_list_r
			UInt_64 lb = g_con_list_b
			UInt_64 sbR = lr
			if (g_con_sb_v != 0)
				sbR = lr + SB_THICK
			if (g_con_sb_v != 0)
			{
				if (mx >= lr)
				{
					if (mx < sbR)
					{
						if (my >= g_con_list_y0)
						{
							if (my < lb)
								Return 1
						}
					}
				}
			}
			if (g_con_sb_h != 0)
			{
				if (my >= lb)
				{
					if (my < lb + SB_THICK)
					{
						if (mx >= g_con_list_x0)
						{
							if (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		UInt_64 HitConList(UInt_64 mx, UInt_64 my)
		{
			if (g_con_list_r <= g_con_list_x0)
				Return 0
			if (mx < g_con_list_x0)
				Return 0
			if (mx >= g_con_list_r)
				Return 0
			if (my < g_con_list_y0)
				Return 0
			if (my >= g_con_list_b)
				Return 0
			Return 1
		}

		UInt_64 ConContentRows()
		{
			UInt_64 n = 0
			if (g_bot_tab == 1)
				n = BuildLog.LineCount()
			else
				n = OutLog.LineCount()
			if (n == 0)
				n = 1
			Return n
		}

		UInt_64 ConContentMaxW()
		{
			UInt_64 cw = CHAR_W
			UInt_64 cols = 0
			UInt_64 len = 0
			if (g_bot_tab == 1)
			{
				cols = BuildLog.MaxCols()
				len = BuildLog.Len()
			}
			else
			{
				cols = OutLog.MaxCols()
				len = OutLog.Len()
			}
			if (cols == 0)
				cols = 1
			UInt_64 maxw = PAD + cols * cw
			Char_8 empty[] = "(no output yet)"
			UInt_64 ew = PAD + TextW(empty)
			if (len == 0)
			{
				if (ew > maxw)
					maxw = ew
			}
			Return maxw
		}

		/* Fill nm[5] and return register index for display row ri (0..17). */
		UInt_64 DbgRegAt(UInt_64 ri, Char_8 *nm)
		{
			UInt_64 idx = 16
			nm[0] = 114
			nm[3] = 32
			nm[4] = 0
			if (ri == 0)
			{
				nm[1] = 105
				nm[2] = 112
				idx = 16
			}
			elif (ri == 1)
			{
				nm[1] = 115
				nm[2] = 112
				idx = 19
			}
			elif (ri == 2)
			{
				nm[1] = 98
				nm[2] = 112
				idx = 4
			}
			elif (ri == 3)
			{
				nm[1] = 97
				nm[2] = 120
				idx = 10
			}
			elif (ri == 4)
			{
				nm[1] = 98
				nm[2] = 120
				idx = 5
			}
			elif (ri == 5)
			{
				nm[1] = 99
				nm[2] = 120
				idx = 11
			}
			elif (ri == 6)
			{
				nm[1] = 100
				nm[2] = 120
				idx = 12
			}
			elif (ri == 7)
			{
				nm[1] = 115
				nm[2] = 105
				idx = 13
			}
			elif (ri == 8)
			{
				nm[1] = 100
				nm[2] = 105
				idx = 14
			}
			elif (ri == 9)
			{
				nm[1] = 56
				nm[2] = 32
				nm[3] = 32
				idx = 9
			}
			elif (ri == 10)
			{
				nm[1] = 57
				nm[2] = 32
				nm[3] = 32
				idx = 8
			}
			elif (ri == 11)
			{
				nm[1] = 49
				nm[2] = 48
				idx = 7
			}
			elif (ri == 12)
			{
				nm[1] = 49
				nm[2] = 49
				idx = 6
			}
			elif (ri == 13)
			{
				nm[1] = 49
				nm[2] = 50
				idx = 3
			}
			elif (ri == 14)
			{
				nm[1] = 49
				nm[2] = 51
				idx = 2
			}
			elif (ri == 15)
			{
				nm[1] = 49
				nm[2] = 52
				idx = 1
			}
			elif (ri == 16)
			{
				nm[1] = 49
				nm[2] = 53
				idx = 0
			}
			else
			{
				nm[0] = 102
				nm[1] = 108
				nm[2] = 103
				nm[3] = 32
				idx = 18
			}
			Return idx
		}

		/* Debugger body — status + buttons, then Stack | Watch | Breakpoints. */
		Void DrawDebugContent(UInt_64 y0, UInt_64 y1)
		{
			g_dbg_btn_x0 = 0
			g_dbg_btn_y0 = 0
			g_dbg_btn_w = 0
			g_dbg_btn_n = 0
			g_dbg_bp_y0 = 0
			g_dbg_bp_vis = 0
			g_dbg_bp_x0 = 0
			g_dbg_bp_w = 0
			g_dbg_clr_x0 = 0
			g_dbg_clr_y0 = 0
			g_dbg_clr_w = 0
			g_dbg_clr_h = 0
			g_dbg_fr_x0 = 0
			g_dbg_fr_w = 0
			g_dbg_fr_y0 = 0
			g_dbg_fr_h = 0
			g_dbg_fr_vis = 0
			g_dbg_watch_x0 = 0
			g_dbg_watch_w = 0
			g_dbg_watch_y0 = 0
			g_dbg_watch_h = 0
			g_dbg_watch_vis = 0
			g_dbg_watch_in_x0 = 0
			g_dbg_watch_in_y0 = 0
			g_dbg_watch_in_w = 0
			g_dbg_watch_in_h = 0
			g_dbg_watch_add_x0 = 0
			g_dbg_watch_add_w = 0
			g_dbg_regs_ck_x0 = 0
			g_dbg_regs_ck_y0 = 0
			g_dbg_regs_ck_w = 0
			g_dbg_regs_ck_h = 0
			g_watch_sb_v = 0
			g_watch_sb_h = 0
			g_watch_list_x0 = 0
			g_watch_list_y0 = 0
			g_watch_list_r = 0
			g_watch_list_b = 0
			g_stack_sb_v = 0
			g_stack_sb_h = 0
			g_stack_list_x0 = 0
			g_stack_list_y0 = 0
			g_stack_list_r = 0
			g_stack_list_b = 0
			g_bp_sb_v = 0
			g_bp_sb_h = 0
			g_bp_list_x0 = 0
			g_bp_list_y0 = 0
			g_bp_list_r = 0
			g_bp_list_b = 0
			g_dbg_content_y0 = y0
			g_dbg_content_y1 = y1
			if (g_dbg_vis == 0)
				Return
			if (g_bot_tab != 2)
				Return
			if (y1 <= y0)
				Return
			UInt_64 w = Window.Width()
			UInt_64 x0 = 0
			g_dbg_panel_x0 = x0
			g_dbg_panel_w = w
			UInt_64 h = y1 - y0
			Draw.FillRect(x0, y0, w, h, COL_CONSOLE)

			UInt_64 pad = PAD
			UInt_64 gap = 8
			UInt_64 tx = x0 + pad
			UInt_64 ly = y0 + 4
			UInt_64 bot = y1 - 4
			UInt_64 cw = CHAR_W

			/* —— Status strip (one row) —— */
			Draw.SetBrush(COL_MUTED)
			Char_8 stlab[] = "state"
			Draw.DrawText(tx, ly, stlab)
			/* Paused = gold; running = accent; idle = muted. */
			if (Debugger.IsStopped() != 0)
				Draw.SetBrush(COL_DBG_MARK)
			elif (Debugger.IsRunning() != 0)
				Draw.SetBrush(COL_ACCENT)
			else
				Draw.SetBrush(COL_MUTED)
			Draw.DrawText(tx + 6 * cw, ly, Debugger.Label())
			UInt_64 sx = tx + 18 * cw

			Char_8 pidlab[28]
			pidlab[0] = 112
			pidlab[1] = 105
			pidlab[2] = 100
			pidlab[3] = 32
			UInt_64 pid = Debugger.Pid()
			if (pid == 0)
			{
				pidlab[4] = 45
				pidlab[5] = 0
			}
			else
				FmtU64At(pidlab, 4, pid, 28)
			Draw.SetBrush(COL_TEXT)
			Draw.DrawText(sx, ly, pidlab)
			sx = sx + 12 * cw

			Char_8 *exe = Debugger.Exe()
			if (exe[0] != 0)
			{
				Draw.SetBrush(COL_MUTED)
				Char_8 exelab[] = "exe"
				Draw.DrawText(sx, ly, exelab)
				Draw.SetBrush(COL_TEXT)
				Draw.DrawText(sx + 4 * cw, ly, PathBase(exe))
				sx = sx + 4 * cw + TextW(PathBase(exe)) + 2 * cw
			}

			if (Debugger.DwarfOk() != 0)
			{
				Char_8 ok[] = "dwarf"
				Draw.SetBrush(COL_EXIT_OK)
				Draw.DrawText(sx, ly, ok)
				sx = sx + 6 * cw
			}
			else
			{
				Char_8 no[] = "no dwarf"
				Draw.SetBrush(COL_MUTED)
				Draw.DrawText(sx, ly, no)
				sx = sx + 9 * cw
			}
			if (Debugger.Bias() != 0)
			{
				Char_8 blab[] = "pie"
				Char_8 bhex[20]
				FmtHex16(bhex, Debugger.Bias())
				Draw.SetBrush(COL_MUTED)
				Draw.DrawText(sx, ly, blab)
				Draw.DrawText(sx + 4 * cw, ly, bhex)
			}
			ly = ly + LINE_H + 2

			/* —— Cont / Into / Over / Pause (icons) —— */
			UInt_64 bgap = 4
			UInt_64 iconN = 4
			UInt_64 bh = LINE_H + 6
			UInt_64 ibw = bh
			g_dbg_btn_x0 = x0 + pad
			g_dbg_btn_y0 = ly
			g_dbg_btn_h = bh
			g_dbg_btn_w = ibw
			g_dbg_btn_gap = bgap
			g_dbg_btn_cols = 4
			g_dbg_btn_n = 4
			UInt_64 i = 0
			While (i < iconN)
			{
				UInt_64 bx = g_dbg_btn_x0 + i * (ibw + bgap)
				UInt_64 by = g_dbg_btn_y0
				UInt_64 id = i + 1
				UInt_64 face = DbgToolFace(id)
				Draw.FillRect(bx, by, ibw, bh, face)
				/* Dark glyphs on saturated faces (white was invisible on green/gold). */
				DrawDbgBtnIcon(id, bx, by, ibw, bh, COL_BG)
				++i
			}
			ly = ly + bh + 6

			/* —— Stack | Watch | Breakpoints —— */
			UInt_64 avail = w - pad * 2
			UInt_64 stackW = avail / 4
			UInt_64 bpW = avail / 5
			if (stackW < 22 * cw)
				stackW = 22 * cw
			if (bpW < 20 * cw)
				bpW = 20 * cw
			UInt_64 locW = avail - stackW - bpW - gap * 2
			if (locW < 28 * cw)
				locW = 28 * cw
			UInt_64 stackX = x0 + pad
			UInt_64 locX = stackX + stackW + gap
			UInt_64 rightX = locX + locW + gap

			Draw.VLine(locX - gap / 2, ly, bot - ly, COL_BORDER)
			Draw.VLine(rightX - gap / 2, ly, bot - ly, COL_BORDER)

			/* Stack frames */
			UInt_64 lyS = ly
			Draw.SetBrush(COL_MUTED)
			Char_8 secs[] = "STACK"
			Draw.DrawText(stackX, lyS, secs)
			lyS = lyS + LINE_H
			UInt_64 stackListX0 = stackX
			UInt_64 stackListY0 = lyS
			UInt_64 stackFullR = stackX + stackW
			UInt_64 stackFullB = bot
			g_stack_rows = StackContentRows()
			g_stack_max_w = StackContentMaxW()
			UInt_64 stackListR = stackFullR
			UInt_64 stackListB = stackFullB
			g_stack_sb_v = 0
			g_stack_sb_h = 0
			UInt_64 spass = 0
			While (spass < 3)
			{
				UInt_64 viewW = 1
				if (stackListR > stackListX0)
					viewW = stackListR - stackListX0
				UInt_64 viewH = 1
				if (stackListB > stackListY0)
					viewH = stackListB - stackListY0
				UInt_64 nv = 0
				UInt_64 nh = 0
				if (g_stack_rows * LINE_H > viewH)
					nv = 1
				if (g_stack_max_w > viewW)
					nh = 1
				UInt_64 nextR = stackFullR
				UInt_64 nextB = stackFullB
				if (nv != 0)
				{
					if (nextR > stackListX0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				if (nh != 0)
				{
					if (nextB > stackListY0 + SB_THICK)
						nextB = nextB - SB_THICK
				}
				if (nv == g_stack_sb_v)
				{
					if (nh == g_stack_sb_h)
					{
						if (nextR == stackListR)
						{
							if (nextB == stackListB)
								Break
						}
					}
				}
				g_stack_sb_v = nv
				g_stack_sb_h = nh
				stackListR = nextR
				stackListB = nextB
				++spass
			}
			g_stack_list_x0 = stackListX0
			g_stack_list_y0 = stackListY0
			g_stack_list_r = stackListR
			g_stack_list_b = stackListB
			g_stack_view_w = 1
			if (stackListR > stackListX0)
				g_stack_view_w = stackListR - stackListX0
			g_stack_view_rows = 1
			if (stackListB > stackListY0)
				g_stack_view_rows = (stackListB - stackListY0) / LINE_H
			if (g_stack_view_rows == 0)
				g_stack_view_rows = 1
			ClampStackScroll()
			g_dbg_fr_x0 = stackListX0
			g_dbg_fr_w = g_stack_view_w
			g_dbg_fr_y0 = stackListY0
			g_dbg_fr_h = LINE_H
			g_dbg_fr_vis = 0
			UInt_64 fn = Debugger.FrameCount()
			Draw.SetClip(stackListX0, stackListY0, stackListR, stackListB)
			UInt_64 srow = g_stack_vscroll
			UInt_64 sdrawn = 0
			While (sdrawn < g_stack_view_rows)
			{
				if (srow >= g_stack_rows)
					Break
				UInt_64 sry = stackListY0 + sdrawn * LINE_H
				UInt_64 sOrigin = stackListX0 + 2
				if (fn == 0)
				{
					if (srow == 0)
					{
						Char_8 ns[] = "(stop to unwind)"
						Draw.SetBrush(COL_MUTED)
						Draw.DrawTextHScroll(sOrigin, sry, ns, g_stack_hscroll)
					}
				}
				else
				{
					UInt_64 fi = srow
					UInt_64 face = COL_CONSOLE
					if (Debugger.FrameSel() == fi)
						face = COL_BTN
					elif (g_dbg_hit == 200 + fi)
						face = COL_DD_HOVER
					Draw.FillRect(stackListX0, sry, g_stack_view_w, LINE_H, face)
					Draw.SetBrush(COL_TEXT)
					Draw.DrawTextHScroll(sOrigin, sry, Debugger.FrameLabel(fi), g_stack_hscroll)
					g_dbg_fr_vis = g_dbg_fr_vis + 1
				}
				++sdrawn
				++srow
			}
			Draw.ClearClip()
			UInt_64 sinset = 2
			if (g_stack_sb_v != 0)
			{
				UInt_64 trackH = 1
				if (stackListB > stackListY0)
					trackH = stackListB - stackListY0
				Draw.FillRect(stackListR, stackListY0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = StackSbVertThumb(stackListY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				if (g_stack_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				Draw.FillRect(stackListR + sinset, thy, SB_THICK - sinset * 2, thh, thumb)
			}
			if (g_stack_sb_h != 0)
			{
				UInt_64 trackW = 1
				if (stackListR > stackListX0)
					trackW = stackListR - stackListX0
				if (g_stack_sb_v != 0)
					trackW = trackW + SB_THICK
				Draw.FillRect(stackListX0, stackListB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = StackSbHorizThumb(stackListX0, stackListR - stackListX0)
				UInt_64 thumbH = COL_SB_THUMB
				if (g_stack_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				Draw.FillRect(thx, stackListB + sinset, thw, SB_THICK - sinset * 2, thumbH)
			}
			if (g_stack_sb_v != 0)
			{
				if (g_stack_sb_h != 0)
					Draw.FillRect(stackListR, stackListB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}

			/* Watchlist: identifier + optional registers (Regs checkbox). */
			UInt_64 lyL = ly
			Draw.SetBrush(COL_MUTED)
			Char_8 secl[] = "WATCH"
			Draw.DrawText(locX, lyL, secl)
			/* [ ] Regs — hollow dark box when off; yellow + ✓ when on.
			   COL_INPUT is blue and looked "already checked" empty. */
			UInt_64 ckSz = LINE_H - 6
			UInt_64 ckX = locX + 7 * cw
			UInt_64 ckY = lyL + 3
			g_dbg_regs_ck_x0 = ckX
			g_dbg_regs_ck_y0 = lyL
			g_dbg_regs_ck_w = ckSz + 4 + 5 * cw
			g_dbg_regs_ck_h = LINE_H
			UInt_64 ckFace = COL_CONSOLE
			if (g_watch_regs == 1)
				ckFace = COL_DBG_MARK
			elif (g_dbg_hit == 502)
				ckFace = COL_DD_HOVER
			Draw.FillRect(ckX, ckY, ckSz, ckSz, ckFace)
			Draw.HLine(ckX, ckY, ckSz, COL_MUTED)
			Draw.HLine(ckX, ckY + ckSz - 1, ckSz, COL_MUTED)
			Draw.VLine(ckX, ckY, ckSz, COL_MUTED)
			Draw.VLine(ckX + ckSz - 1, ckY, ckSz, COL_MUTED)
			if (g_watch_regs == 1)
			{
				/* Centered hi-res X on yellow — solid fill already signals on. */
				DrawCheckIcon(ckX, ckY, ckSz, ckSz, COL_BG)
			}
			Draw.SetBrush(COL_MUTED)
			if (g_watch_regs == 1)
				Draw.SetBrush(COL_DBG_MARK)
			Draw.DrawText(ckX + ckSz + 4, lyL, g_dbg_regs_lab)
			lyL = lyL + LINE_H
			/* Identifier field + Add */
			UInt_64 inH = LINE_H + 2
			UInt_64 addW = 5 * cw
			UInt_64 inW = locW - addW - 4
			if (inW < 8 * cw)
				inW = 8 * cw
			g_dbg_watch_in_x0 = locX
			g_dbg_watch_in_y0 = lyL
			g_dbg_watch_in_w = inW
			g_dbg_watch_in_h = inH
			g_dbg_watch_add_x0 = locX + inW + 4
			g_dbg_watch_add_w = addW
			UInt_64 inFace = COL_INPUT
			if (WatchBar.Focused() != 0)
				inFace = COL_BTN
			elif (g_dbg_hit == 501)
				inFace = COL_DD_HOVER
			Draw.FillRect(locX, lyL, inW, inH, inFace)
			Draw.SetBrush(COL_MUTED)
			UInt_64 watchHintX = locX + 2
			UInt_64 watchHintY = TextY(lyL, inH)
			if (WatchBar.Focused() != 0)
			{
				if (WatchBar.HasSel() != 0)
					DrawFieldSel(watchHintX, watchHintY, WatchBar.SelStart(), WatchBar.SelEnd())
			}
			if (WatchBar.Len() == 0)
			{
				if (WatchBar.Focused() == 0)
				{
					Char_8 ph[] = "identifier..."
					Draw.DrawText(watchHintX, watchHintY, ph)
				}
			}
			else
			{
				Draw.SetBrush(COL_TEXT)
				Draw.DrawText(watchHintX, watchHintY, WatchBar.Text())
			}
			if (WatchBar.Focused() != 0)
			{
				if (g_caret_visible != 0)
				{
					UInt_64 wcx = watchHintX + WatchBar.Cursor() * CHAR_W
					Draw.FillRect(wcx, watchHintY, 2, FONT_H, COL_WHITE)
				}
			}
			UInt_64 addFace = COL_BTN
			if (g_dbg_hit == 500)
				addFace = COL_ACCENT
			Draw.FillRect(g_dbg_watch_add_x0, lyL, addW, inH, addFace)
			Draw.SetBrush(COL_WHITE)
			Char_8 addlab[] = "Add"
			Draw.DrawText(g_dbg_watch_add_x0 + 2, TextY(lyL, inH), addlab)
			lyL = lyL + inH + 2
			/* Watch list viewport + optional scrollbars (hidden when unused). */
			UInt_64 listX0 = locX
			UInt_64 listY0 = lyL
			UInt_64 listR = locX + locW
			UInt_64 listB = bot
			g_watch_rows = WatchContentRows()
			g_watch_max_w = WatchContentMaxW()
			g_watch_sb_v = 0
			g_watch_sb_h = 0
			UInt_64 pass = 0
			While (pass < 3)
			{
				UInt_64 viewW = 1
				if (listR > listX0)
					viewW = listR - listX0
				UInt_64 viewH = 1
				if (listB > listY0)
					viewH = listB - listY0
				UInt_64 nv = 0
				UInt_64 nh = 0
				if (g_watch_rows * LINE_H > viewH)
					nv = 1
				if (g_watch_max_w > viewW)
					nh = 1
				UInt_64 nextR = locX + locW
				UInt_64 nextB = bot
				if (nv != 0)
				{
					if (nextR > listX0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				if (nh != 0)
				{
					if (nextB > listY0 + SB_THICK)
						nextB = nextB - SB_THICK
				}
				if (nv == g_watch_sb_v)
				{
					if (nh == g_watch_sb_h)
					{
						if (nextR == listR)
						{
							if (nextB == listB)
								Break
						}
					}
				}
				g_watch_sb_v = nv
				g_watch_sb_h = nh
				listR = nextR
				listB = nextB
				++pass
			}
			g_watch_list_x0 = listX0
			g_watch_list_y0 = listY0
			g_watch_list_r = listR
			g_watch_list_b = listB
			g_watch_view_w = 1
			if (listR > listX0)
				g_watch_view_w = listR - listX0
			g_watch_view_rows = 1
			if (listB > listY0)
				g_watch_view_rows = (listB - listY0) / LINE_H
			if (g_watch_view_rows == 0)
				g_watch_view_rows = 1
			ClampWatchScroll()
			g_dbg_watch_x0 = listX0
			g_dbg_watch_w = g_watch_view_w
			g_dbg_watch_y0 = listY0
			g_dbg_watch_h = LINE_H
			g_dbg_watch_vis = 0
			UInt_64 ln = Debugger.LocalCount()
			Draw.SetClip(listX0, listY0, listR, listB)
			UInt_64 row = g_watch_vscroll
			UInt_64 drawn = 0
			While (drawn < g_watch_view_rows)
			{
				if (row >= g_watch_rows)
					Break
				UInt_64 ry = listY0 + drawn * LINE_H
				UInt_64 textOrigin = listX0 + 2
				UInt_64 typeOrigin = listX0 + WatchTypeColX()
				UInt_64 valOrigin = listX0 + WatchValColX()
				if (row < ln)
				{
					UInt_64 li = row
					UInt_64 face = COL_CONSOLE
					if (g_watch_ty_dd == 0)
					{
						if (g_dbg_hit == 300 + li)
							face = COL_DD_HOVER
					}
					Draw.FillRect(listX0, ry, g_watch_view_w, LINE_H, face)
					Draw.SetBrush(COL_MUTED)
					if (Debugger.LocalIsParam(li) != 0)
						Draw.SetBrush(COL_ACCENT)
					if (Debugger.LocalIsManual(li) != 0)
						Draw.SetBrush(COL_DBG_MARK)
					Draw.DrawTextHScroll(textOrigin, ry, Debugger.WatchDisplayName(li), g_watch_hscroll)
					if (Debugger.LocalCanHeapSize(li) != 0)
					{
						UInt_64 sizeOrigin = listX0 + WatchSizeColX()
						UInt_64 sw = WatchSizeColW()
						UInt_64 sface = COL_INPUT
						if (WatchSizeBar.Focused() != 0)
						{
							if (WatchSizeBar.Index() == li)
								sface = COL_BTN
						}
						UInt_64 boxL = sizeOrigin
						UInt_64 boxW = sw - 2
						if (boxL >= g_watch_hscroll)
						{
							Draw.FillRect(boxL - g_watch_hscroll, ry + 2, boxW, LINE_H - 4, sface)
						}
						elif (boxL + boxW > g_watch_hscroll)
						{
							UInt_64 cut = g_watch_hscroll - boxL
							if (cut < boxW)
								Draw.FillRect(listX0, ry + 2, boxW - cut, LINE_H - 4, sface)
						}
						Draw.SetBrush(COL_MUTED)
						Char_8 obr[] = "["
						Char_8 cbr[] = "]"
						Draw.DrawTextHScroll(sizeOrigin + 2, ry, obr, g_watch_hscroll)
						Char_8 *szTxt = Debugger.WatchSizeText(li)
						if (WatchSizeBar.Focused() != 0)
						{
							if (WatchSizeBar.Index() == li)
								szTxt = WatchSizeBar.Text()
						}
						Draw.SetBrush(COL_TEXT)
						Draw.DrawTextHScroll(sizeOrigin + 2 + CHAR_W, ry, szTxt, g_watch_hscroll)
						Draw.SetBrush(COL_MUTED)
						Draw.DrawTextHScroll(sizeOrigin + sw - 2 - CHAR_W, ry, cbr, g_watch_hscroll)
						if (WatchSizeBar.Focused() != 0)
						{
							if (WatchSizeBar.Index() == li)
							{
								if (g_caret_visible != 0)
								{
									UInt_64 caretOrigin = sizeOrigin + 2 + CHAR_W + WatchSizeBar.Cursor() * CHAR_W
									if (caretOrigin >= g_watch_hscroll)
										Draw.FillRect(caretOrigin - g_watch_hscroll, ry + 4, 2, FONT_H - 4, COL_WHITE)
								}
							}
						}
					}
					Draw.SetBrush(COL_ACCENT)
					Draw.DrawTextHScroll(typeOrigin, ry, Debugger.LocalType(li), g_watch_hscroll)
					Draw.SetBrush(COL_TEXT)
					Draw.DrawTextHScroll(valOrigin, ry, Debugger.LocalValue(li), g_watch_hscroll)
					if (Debugger.LocalIsManual(li) != 0)
					{
						Draw.SetBrush(COL_CLOSE)
						Char_8 xx[] = "x"
						Draw.DrawText(listX0 + g_watch_view_w - 2 * cw, ry, xx)
					}
					g_dbg_watch_vis = g_dbg_watch_vis + 1
				}
				elif (g_watch_regs == 1)
				{
					UInt_64 after = row - ln
					if (Debugger.HaveRegs() != 0)
					{
						if (after < 18)
						{
							Char_8 nm[5]
							UInt_64 idx = DbgRegAt(after, nm)
							DrawDbgReg(textOrigin, ry, nm, Debugger.Reg(idx))
						}
					}
					elif (after == 0)
					{
						Char_8 nr[] = "(paused target only)"
						Draw.SetBrush(COL_MUTED)
						Draw.DrawTextHScroll(textOrigin, ry, nr, g_watch_hscroll)
					}
				}
				elif (ln == 0)
				{
					if (row == 0)
					{
						Char_8 nl[] = "(no watches)"
						Draw.SetBrush(COL_MUTED)
						Draw.DrawTextHScroll(textOrigin, ry, nl, g_watch_hscroll)
					}
				}
				++drawn
				++row
			}
			Draw.ClearClip()
			/* Scrollbars — only when needed. */
			UInt_64 inset = 2
			if (g_watch_sb_v != 0)
			{
				UInt_64 trackY0 = listY0
				UInt_64 trackH = 1
				if (listB > listY0)
					trackH = listB - listY0
				Draw.FillRect(listR, listY0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = WatchSbVertThumb(trackY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				if (g_watch_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				Draw.FillRect(listR + inset, thy, SB_THICK - inset * 2, thh, thumb)
			}
			if (g_watch_sb_h != 0)
			{
				UInt_64 trackX0 = listX0
				UInt_64 trackW = 1
				if (listR > listX0)
					trackW = listR - listX0
				if (g_watch_sb_v != 0)
					trackW = trackW + SB_THICK
				Draw.FillRect(listX0, listB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = WatchSbHorizThumb(listX0, listR - listX0)
				UInt_64 thumbH = COL_SB_THUMB
				if (g_watch_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				Draw.FillRect(thx, listB + inset, thw, SB_THICK - inset * 2, thumbH)
			}
			if (g_watch_sb_v != 0)
			{
				if (g_watch_sb_h != 0)
					Draw.FillRect(listR, listB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}

			/* Breakpoints */
			UInt_64 lyR = ly
			Draw.SetBrush(COL_MUTED)
			Char_8 secb[] = "BREAKPOINTS"
			Draw.DrawText(rightX, lyR, secb)
			UInt_64 bpn = Breakpoints.Count()
			UInt_64 armed = Debugger.ArmedCount()
			Char_8 bpc[24]
			FmtU64(bpc, bpn, 8)
			UInt_64 bl = 0
			While (bl < 8)
			{
				UInt_64 ch = bpc[bl]
				ch = ch & 255
				if (ch == 0)
					Break
				++bl
			}
			bpc[bl] = 47
			++bl
			FmtU64At(bpc, bl, armed, 24)
			Draw.DrawText(rightX + 13 * cw, lyR, bpc)
			lyR = lyR + LINE_H
			/* ClrBP under the section title. */
			UInt_64 clrW = 6 * cw
			UInt_64 clrH = LINE_H
			if (clrW > bpW)
				clrW = bpW
			g_dbg_clr_x0 = rightX
			g_dbg_clr_y0 = lyR
			g_dbg_clr_w = clrW
			g_dbg_clr_h = clrH
			UInt_64 clrFace = COL_BTN
			if (g_dbg_hit == 6)
			{
				if (Window.MouseButtons() != 0)
					clrFace = COL_ACCENT
				else
					clrFace = COL_DD_HOVER
			}
			Draw.FillRect(g_dbg_clr_x0, g_dbg_clr_y0, clrW, clrH, clrFace)
			Draw.SetBrush(COL_WHITE)
			Draw.DrawText(g_dbg_clr_x0 + 2, TextY(g_dbg_clr_y0, clrH), g_dbg_clr)
			lyR = lyR + clrH + 2
			UInt_64 bpListX0 = rightX
			UInt_64 bpListY0 = lyR
			UInt_64 bpFullR = rightX + bpW
			UInt_64 bpFullB = bot
			g_bp_rows = BpContentRows()
			g_bp_max_w = BpContentMaxW()
			UInt_64 bpListR = bpFullR
			UInt_64 bpListB = bpFullB
			g_bp_sb_v = 0
			g_bp_sb_h = 0
			UInt_64 bpass = 0
			While (bpass < 3)
			{
				UInt_64 viewW = 1
				if (bpListR > bpListX0)
					viewW = bpListR - bpListX0
				UInt_64 viewH = 1
				if (bpListB > bpListY0)
					viewH = bpListB - bpListY0
				UInt_64 nv = 0
				UInt_64 nh = 0
				if (g_bp_rows * LINE_H > viewH)
					nv = 1
				if (g_bp_max_w > viewW)
					nh = 1
				UInt_64 nextR = bpFullR
				UInt_64 nextB = bpFullB
				if (nv != 0)
				{
					if (nextR > bpListX0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				if (nh != 0)
				{
					if (nextB > bpListY0 + SB_THICK)
						nextB = nextB - SB_THICK
				}
				if (nv == g_bp_sb_v)
				{
					if (nh == g_bp_sb_h)
					{
						if (nextR == bpListR)
						{
							if (nextB == bpListB)
								Break
						}
					}
				}
				g_bp_sb_v = nv
				g_bp_sb_h = nh
				bpListR = nextR
				bpListB = nextB
				++bpass
			}
			g_bp_list_x0 = bpListX0
			g_bp_list_y0 = bpListY0
			g_bp_list_r = bpListR
			g_bp_list_b = bpListB
			g_bp_view_w = 1
			if (bpListR > bpListX0)
				g_bp_view_w = bpListR - bpListX0
			g_bp_view_rows = 1
			if (bpListB > bpListY0)
				g_bp_view_rows = (bpListB - bpListY0) / LINE_H
			if (g_bp_view_rows == 0)
				g_bp_view_rows = 1
			ClampBpScroll()
			g_dbg_bp_x0 = bpListX0
			g_dbg_bp_w = g_bp_view_w
			g_dbg_bp_y0 = bpListY0
			g_dbg_bp_h = LINE_H
			g_dbg_bp_vis = 0
			Draw.SetClip(bpListX0, bpListY0, bpListR, bpListB)
			UInt_64 brow = g_bp_vscroll
			UInt_64 bdrawn = 0
			While (bdrawn < g_bp_view_rows)
			{
				if (brow >= g_bp_rows)
					Break
				UInt_64 bry = bpListY0 + bdrawn * LINE_H
				UInt_64 bOrigin = bpListX0 + cw
				UInt_64 markOrigin = bpListX0
				if (bpn == 0)
				{
					if (brow == 0)
					{
						Char_8 none[] = "click gutter to set"
						Draw.SetBrush(COL_MUTED)
						Draw.DrawTextHScroll(bOrigin, bry, none, g_bp_hscroll)
					}
				}
				else
				{
					UInt_64 bi = brow
					Char_8 *bp = Breakpoints.PathAt(bi)
					UInt_64 bln = Breakpoints.LineAt(bi)
					UInt_64 face = COL_CONSOLE
					UInt_64 hitBp = Debugger.HitBp()
					if (hitBp == bi)
						face = COL_BTN
					elif (g_dbg_hit == 100 + bi)
						face = COL_DD_HOVER
					Draw.FillRect(bpListX0, bry, g_bp_view_w, LINE_H, face)
					UInt_64 mark = COL_BP
					if (hitBp == bi)
						mark = COL_ACCENT
					if (markOrigin >= g_bp_hscroll)
						Draw.FillRect(markOrigin - g_bp_hscroll, bry + 4, 4, LINE_H - 8, mark)
					elif (markOrigin + 4 > g_bp_hscroll)
					{
						UInt_64 mcut = g_bp_hscroll - markOrigin
						if (mcut < 4)
							Draw.FillRect(bpListX0, bry + 4, 4 - mcut, LINE_H - 8, mark)
					}
					Char_8 rowbuf[48]
					Char_8 *bn = PathBase(bp)
					UInt_64 rj = 0
					While (rj + 1 < 40)
					{
						UInt_64 ch = bn[rj]
						ch = ch & 255
						if (ch == 0)
							Break
						rowbuf[rj] = ch
						++rj
					}
					rowbuf[rj] = 58
					++rj
					if (rj < 48)
						rowbuf[rj] = 0
					FmtU64At(rowbuf, rj, bln, 48)
					Draw.SetBrush(COL_TEXT)
					Draw.DrawTextHScroll(bOrigin, bry, rowbuf, g_bp_hscroll)
					g_dbg_bp_vis = g_dbg_bp_vis + 1
				}
				++bdrawn
				++brow
			}
			Draw.ClearClip()
			UInt_64 binset = 2
			if (g_bp_sb_v != 0)
			{
				UInt_64 trackH = 1
				if (bpListB > bpListY0)
					trackH = bpListB - bpListY0
				Draw.FillRect(bpListR, bpListY0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = BpSbVertThumb(bpListY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				if (g_bp_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				Draw.FillRect(bpListR + binset, thy, SB_THICK - binset * 2, thh, thumb)
			}
			if (g_bp_sb_h != 0)
			{
				UInt_64 trackW = 1
				if (bpListR > bpListX0)
					trackW = bpListR - bpListX0
				if (g_bp_sb_v != 0)
					trackW = trackW + SB_THICK
				Draw.FillRect(bpListX0, bpListB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = BpSbHorizThumb(bpListX0, bpListR - bpListX0)
				UInt_64 thumbH = COL_SB_THUMB
				if (g_bp_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				Draw.FillRect(thx, bpListB + binset, thw, SB_THICK - binset * 2, thumbH)
			}
			if (g_bp_sb_v != 0)
			{
				if (g_bp_sb_h != 0)
					Draw.FillRect(bpListR, bpListB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}
			Return
		}

		/* Clamped console height for the current window size. */
		UInt_64 ConsoleH()
		{
			if (BottomOpen() == 0)
				Return 0
			UInt_64 h = Window.Height()
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 bottom = STATUS_H
			UInt_64 avail = 0
			if (h > contentTop + bottom)
				avail = h - contentTop - bottom
			UInt_64 maxH = CONSOLE_MIN_H
			if (avail > EDITOR_MIN_H + CONSOLE_MIN_H)
				maxH = avail - EDITOR_MIN_H
			elif (avail > CONSOLE_MIN_H)
				maxH = avail
			UInt_64 ch = g_console_h
			if (ch < CONSOLE_MIN_H)
				ch = CONSOLE_MIN_H
			if (ch > maxH)
				ch = maxH
			Return ch
		}

		UInt_64 ConsoleTopY()
		{
			UInt_64 h = Window.Height()
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 top = h - STATUS_H - ConsoleH()
			if (top < contentTop)
				top = contentTop
			Return top
		}

		/* Height reserved above the editor when Find is open. */
		UInt_64 FindBarH()
		{
			if (FindBar.IsOpen() == 0)
				Return 0
			if (FindBar.IsExpanded() != 0)
				Return BAR_H + BAR_H
			Return BAR_H
		}

		UInt_64 FindBarY()
		{
			Return MENU_H + TAB_H
		}

		Void DoReplaceNext()
		{
			Buffer.ReplaceNext(FindBar.Text(), FindBar.ReplaceText(), FindBar.CaseSensitive())
			Window.MarkDirty()
			Return
		}

		Void DoReplaceAll()
		{
			Buffer.ReplaceAll(FindBar.Text(), FindBar.ReplaceText(), FindBar.CaseSensitive())
			Window.MarkDirty()
			Return
		}

		Void SetConsoleH(UInt_64 ch)
		{
			UInt_64 h = Window.Height()
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 bottom = STATUS_H
			UInt_64 avail = 0
			if (h > contentTop + bottom)
				avail = h - contentTop - bottom
			UInt_64 maxH = CONSOLE_MIN_H
			if (avail > EDITOR_MIN_H + CONSOLE_MIN_H)
				maxH = avail - EDITOR_MIN_H
			elif (avail > CONSOLE_MIN_H)
				maxH = avail
			if (ch < CONSOLE_MIN_H)
				ch = CONSOLE_MIN_H
			if (ch > maxH)
				ch = maxH
			g_console_h = ch
			Return
		}

		/* 1 if (mx,my) is on the find-bar close control. */
		UInt_64 HitFindClose(UInt_64 mx, UInt_64 my)
		{
			if (FindBar.IsOpen() == 0)
				Return 0
			if (g_find_close_w == 0)
				Return 0
			if (mx < g_find_close_x0)
				Return 0
			if (mx >= g_find_close_x0 + g_find_close_w)
				Return 0
			if (my < g_find_close_y0)
				Return 0
			if (my >= g_find_close_y0 + g_find_close_h)
				Return 0
			Return 1
		}

		/* 1 if (mx,my) is on the find-bar case-sensitive checkbox. */
		UInt_64 HitFindCase(UInt_64 mx, UInt_64 my)
		{
			if (FindBar.IsOpen() == 0)
				Return 0
			if (g_find_case_w == 0)
				Return 0
			if (mx < g_find_case_x0)
				Return 0
			if (mx >= g_find_case_x0 + g_find_case_w)
				Return 0
			if (my < g_find_case_y0)
				Return 0
			if (my >= g_find_case_y0 + g_find_case_h)
				Return 0
			Return 1
		}

		UInt_64 HitFindExpand(UInt_64 mx, UInt_64 my)
		{
			if (FindBar.IsOpen() == 0)
				Return 0
			if (g_find_exp_w == 0)
				Return 0
			if (mx < g_find_exp_x0)
				Return 0
			if (mx >= g_find_exp_x0 + g_find_exp_w)
				Return 0
			if (my < g_find_exp_y0)
				Return 0
			if (my >= g_find_exp_y0 + g_find_exp_h)
				Return 0
			Return 1
		}

		UInt_64 HitFindInput(UInt_64 mx, UInt_64 my)
		{
			if (FindBar.IsOpen() == 0)
				Return 0
			if (g_find_in_w == 0)
				Return 0
			if (mx < g_find_in_x0)
				Return 0
			if (mx >= g_find_in_x0 + g_find_in_w)
				Return 0
			if (my < g_find_in_y0)
				Return 0
			if (my >= g_find_in_y0 + g_find_in_h)
				Return 0
			Return 1
		}

		UInt_64 HitReplaceInput(UInt_64 mx, UInt_64 my)
		{
			if (FindBar.IsOpen() == 0)
				Return 0
			if (FindBar.IsExpanded() == 0)
				Return 0
			if (g_repl_in_w == 0)
				Return 0
			if (mx < g_repl_in_x0)
				Return 0
			if (mx >= g_repl_in_x0 + g_repl_in_w)
				Return 0
			if (my < g_repl_in_y0)
				Return 0
			if (my >= g_repl_in_y0 + g_repl_in_h)
				Return 0
			Return 1
		}

		UInt_64 HitReplaceNext(UInt_64 mx, UInt_64 my)
		{
			if (FindBar.IsOpen() == 0)
				Return 0
			if (FindBar.IsExpanded() == 0)
				Return 0
			if (g_repl_next_w == 0)
				Return 0
			if (mx < g_repl_next_x0)
				Return 0
			if (mx >= g_repl_next_x0 + g_repl_next_w)
				Return 0
			if (my < g_repl_next_y0)
				Return 0
			if (my >= g_repl_next_y0 + g_repl_next_h)
				Return 0
			Return 1
		}

		UInt_64 HitReplaceAll(UInt_64 mx, UInt_64 my)
		{
			if (FindBar.IsOpen() == 0)
				Return 0
			if (FindBar.IsExpanded() == 0)
				Return 0
			if (g_repl_all_w == 0)
				Return 0
			if (mx < g_repl_all_x0)
				Return 0
			if (mx >= g_repl_all_x0 + g_repl_all_w)
				Return 0
			if (my < g_repl_all_y0)
				Return 0
			if (my >= g_repl_all_y0 + g_repl_all_h)
				Return 0
			Return 1
		}

		/* 1 if (mx,my) is inside the open find bar (editor strip). */
		UInt_64 HitFindBar(UInt_64 mx, UInt_64 my)
		{
			if (FindBar.IsOpen() == 0)
				Return 0
			if (g_find_w == 0)
				Return 0
			if (mx < g_find_x0)
				Return 0
			if (mx >= g_find_x0 + g_find_w)
				Return 0
			if (my < g_find_y0)
				Return 0
			UInt_64 h = g_find_h
			if (h == 0)
				h = BAR_H
			if (my >= g_find_y0 + h)
				Return 0
			Return 1
		}

		/* Hit the painted grip strip at the top of the bottom panel. */
		UInt_64 HitConsoleSplit(UInt_64 mx, UInt_64 my)
		{
			if (BottomOpen() == 0)
				Return 0
			UInt_64 w = Window.Width()
			if (mx >= w)
				Return 0
			UInt_64 top = ConsoleTopY()
			UInt_64 grip = CONSOLE_SPLIT_H
			if (my < top)
				Return 0
			if (my >= top + grip)
				Return 0
			Return 1
		}

		UInt_64 ExplorerListTop(UInt_64 contentTop)
		{
			UInt_64 headerH = FONT_H + 8
			UInt_64 y = contentTop + headerH + 6
			y = y + ROW_H
			Return y
		}

		/* Left edge of folder+file add buttons (before splitter). */
		UInt_64 ExplorerAddX(UInt_64 ew)
		{
			UInt_64 strip = EX_ADD_W + EX_ADD_GAP + EX_ADD_W
			UInt_64 need = strip + PAD + EX_SPLIT_W
			if (ew <= need)
				Return 0
			Return ew - strip - 4 - EX_SPLIT_W
		}

		UInt_64 ExplorerFileAddX(UInt_64 ew)
		{
			UInt_64 x = ExplorerAddX(ew)
			if (x == 0)
				Return 0
			Return x + EX_ADD_W + EX_ADD_GAP
		}

		/* Shared Y hit for root/folder add buttons; returns EX_ADD_ROOT, row, or DD_NONE. */
		UInt_64 HitExplorerAddRow(UInt_64 my)
		{
			UInt_64 rowH = g_ex_row_h
			if (rowH == 0)
				rowH = ROW_H
			UInt_64 rootY = g_ex_root_y
			if (rootY != 0)
			{
				if (my >= rootY)
				{
					if (my < rootY + rowH)
						Return EX_ADD_ROOT
				}
			}
			UInt_64 listY = g_ex_list_y
			UInt_64 listBot = g_ex_list_bot
			if (listY == 0)
				Return DD_NONE
			if (my < listY)
				Return DD_NONE
			if (my >= listBot)
				Return DD_NONE
			UInt_64 row = my - listY
			row = row / rowH
			UInt_64 iy = listY + row * rowH
			if (iy + rowH > listBot)
				Return DD_NONE
			if (row >= ExplorerCount())
				Return DD_NONE
			if (ExplorerIsDir(row) == 0)
				Return DD_NONE
			Return row
		}

		/* New-file "+" — EX_ADD_ROOT, row index, or DD_NONE. */
		UInt_64 HitExplorerAdd(UInt_64 mx, UInt_64 my)
		{
			if (Project.Loaded() == 0)
				Return DD_NONE
			if (HitExplorerSplit(mx, my) != 0)
				Return DD_NONE
			UInt_64 x1 = g_ex_x1
			if (x1 == 0)
				x1 = ExplorerWidth()
			UInt_64 fileX = g_ex_file_x
			if (fileX == 0)
				fileX = ExplorerFileAddX(x1)
			if (fileX == 0)
				Return DD_NONE
			if (mx < fileX)
				Return DD_NONE
			if (mx >= fileX + EX_ADD_W)
				Return DD_NONE
			Return HitExplorerAddRow(my)
		}

		/* New-folder button — EX_ADD_ROOT, row index, or DD_NONE. */
		UInt_64 HitExplorerAddFolder(UInt_64 mx, UInt_64 my)
		{
			if (Project.Loaded() == 0)
				Return DD_NONE
			if (HitExplorerSplit(mx, my) != 0)
				Return DD_NONE
			UInt_64 x1 = g_ex_x1
			if (x1 == 0)
				x1 = ExplorerWidth()
			UInt_64 folderX = g_ex_add_x
			if (folderX == 0)
				folderX = ExplorerAddX(x1)
			if (folderX == 0)
				Return DD_NONE
			if (mx < folderX)
				Return DD_NONE
			if (mx >= folderX + EX_ADD_W)
				Return DD_NONE
			Return HitExplorerAddRow(my)
		}

		UInt_64 HitExplorerRow(UInt_64 mx, UInt_64 my)
		{
			UInt_64 menuH = MENU_H
			UInt_64 tabH = TAB_H
			UInt_64 contentTop = menuH + tabH
			UInt_64 consoleTop = ConsoleTopY()
			/* Prefer last-paint bounds so hit boxes match hover fills. */
			UInt_64 x1 = g_ex_x1
			if (x1 == 0)
				x1 = ExplorerWidth()
			if (mx >= x1)
				Return DD_NONE
			if (my < contentTop)
				Return DD_NONE
			if (my >= consoleTop)
				Return DD_NONE
			/* Folder/file add buttons own the right strip — not a row select/open. */
			UInt_64 addX = g_ex_add_x
			if (addX == 0)
				addX = ExplorerAddX(x1)
			if (mx >= addX)
				Return DD_NONE
			UInt_64 listY = g_ex_list_y
			UInt_64 listBot = g_ex_list_bot
			UInt_64 rowH = g_ex_row_h
			if (listY == 0)
				listY = ExplorerListTop(contentTop)
			if (listBot == 0)
				listBot = consoleTop
			if (rowH == 0)
				rowH = ROW_H
			if (my < listY)
				Return DD_NONE
			if (my >= listBot)
				Return DD_NONE
			UInt_64 row = my - listY
			row = row / rowH
			/* Same visibility rule as DrawExplorer: only full rows. */
			UInt_64 iy = listY + row * rowH
			if (iy + rowH > listBot)
				Return DD_NONE
			if (row >= ExplorerCount())
				Return DD_NONE
			Return row
		}

		UInt_64 ToolArchW()
		{
			/* Current arch label + chevron; floor for "aarch64". */
			UInt_64 n = 3
			Char_8 *a = Build.Arch()
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 ch = a[i]
				ch = ch & 255
				if (ch == 0)
					Break
				++i
			}
			if (i > n)
				n = i
			UInt_64 w = ACTION_PAD_X + n * CHAR_W + 6 + CHAR_W + ACTION_PAD_X
			Return w
		}

		UInt_64 ToolTgtW()
		{
			/* Floor for "windows" (7). */
			UInt_64 n = 5
			Char_8 *t = Build.Target()
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 ch = t[i]
				ch = ch & 255
				if (ch == 0)
					Break
				++i
			}
			if (i > n)
				n = i
			UInt_64 w = ACTION_PAD_X + n * CHAR_W + 6 + CHAR_W + ACTION_PAD_X
			Return w
		}

		UInt_64 ToolBuildW()
		{
			/* "Build" is 5 cells — size from glyph count, not a measured pointer. */
			UInt_64 w = 5 * CHAR_W
			w = w + ACTION_PAD_X
			w = w + ACTION_PAD_X
			Return w
		}

		UInt_64 ToolModeW()
		{
			/* Floor for "release" (7). */
			UInt_64 n = 5
			Char_8 *m = Build.Mode()
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 ch = m[i]
				ch = ch & 255
				if (ch == 0)
					Break
				++i
			}
			if (i > n)
				n = i
			UInt_64 w = ACTION_PAD_X + n * CHAR_W + 6 + CHAR_W + ACTION_PAD_X
			Return w
		}

		/* Main face of the Run/Debug split — sized for "Debug" so it does not jump. */
		UInt_64 ToolLaunchMainW()
		{
			UInt_64 w = 5 * CHAR_W
			w = w + ACTION_PAD_X
			w = w + ACTION_PAD_X
			/* While Stop is showing, use the full chip width (no chevron). */
			if (LaunchActive() != 0)
			{
				w = w + CHAR_W
				w = w + ACTION_PAD_X
				w = w + 4
			}
			Return w
		}

		UInt_64 ToolLaunchDropW()
		{
			if (LaunchActive() != 0)
				Return 0
			UInt_64 w = CHAR_W
			w = w + ACTION_PAD_X
			w = w + 4
			Return w
		}

		UInt_64 ToolLaunchW()
		{
			Return ToolLaunchMainW() + ToolLaunchDropW()
		}

		/* Side debug rail removed — debugger lives in the bottom panel tabs. */
		UInt_64 DebugPanelW()
		{
			Return 0
		}

		/* Pack toolbar chips left of window chrome, sized to labels. */
		UInt_64 MenuBarRight()
		{
			UInt_64 x = MenuLabelX(4)
			x = x + MenuLabelW(4)
			x = x + CHIP_GAP
			Return x
		}

		/* Combined Run/Debug control (main + chevron), rightmost tool chip. */
		UInt_64 ToolLaunchX()
		{
			UInt_64 x = WinBtnMinX()
			/* Keep clear of caption wipe (xMin - WIN_PAD, width 104). */
			x = x - WIN_PAD
			x = x - CHIP_GAP
			x = x - ToolLaunchW()
			Return x
		}

		UInt_64 ToolLaunchDropX()
		{
			Return ToolLaunchX() + ToolLaunchMainW()
		}

		UInt_64 ToolBuildX()
		{
			UInt_64 x = ToolLaunchX()
			x = x - CHIP_GAP
			x = x - ToolBuildW()
			Return x
		}

		UInt_64 ToolModeX()
		{
			UInt_64 x = ToolBuildX()
			x = x - CHIP_GAP
			x = x - ToolModeW()
			Return x
		}

		UInt_64 ToolTgtX()
		{
			UInt_64 x = ToolModeX()
			x = x - CHIP_GAP
			x = x - ToolTgtW()
			Return x
		}

		UInt_64 ToolArchX()
		{
			UInt_64 x = ToolTgtX()
			x = x - CHIP_GAP
			x = x - ToolArchW()
			Return x
		}

		UInt_64 ToolBtnX()
		{
			Return ToolArchX()
		}

		UInt_64 WinBtnCloseX()
		{
			UInt_64 w = Window.Width()
			Return w - WIN_PAD - WIN_BTN_W
		}

		UInt_64 WinBtnMaxX()
		{
			Return WinBtnCloseX() - WIN_GAP - WIN_BTN_W
		}

		UInt_64 WinBtnMinX()
		{
			Return WinBtnMaxX() - WIN_GAP - WIN_BTN_W
		}

		/* Chrome + debugger icons authored on a 96×96 grid, same on-screen size. */
		Const UInt_64 DBG_ICON_RES = 96

		/* 1=min bar, 2=max frame, 3=close X — logical coords 0..95. */
		UInt_64 WinIconHit(UInt_64 id, UInt_64 lx, UInt_64 ly)
		{
			if (lx >= DBG_ICON_RES)
				Return 0
			if (ly >= DBG_ICON_RES)
				Return 0
			if (id == 1)
			{
				/* Minimize — centered horizontal bar (~WIN_STROKE/WIN_ICON). */
				if (ly < 40)
					Return 0
				if (ly > 55)
					Return 0
				if (lx < 12)
					Return 0
				if (lx > 83)
					Return 0
				Return 1
			}
			if (id == 2)
			{
				/* Maximize — hollow square frame. */
				UInt_64 o0 = 12
				UInt_64 o1 = 83
				UInt_64 t = 14
				if (lx < o0)
					Return 0
				if (lx > o1)
					Return 0
				if (ly < o0)
					Return 0
				if (ly > o1)
					Return 0
				if (lx < o0 + t)
					Return 1
				if (lx > o1 - t)
					Return 1
				if (ly < o0 + t)
					Return 1
				if (ly > o1 - t)
					Return 1
				Return 0
			}
			if (id == 3)
			{
				/* Close — thick X. */
				UInt_64 pad = 14
				if (lx < pad)
					Return 0
				if (lx > 95 - pad)
					Return 0
				if (ly < pad)
					Return 0
				if (ly > 95 - pad)
					Return 0
				UInt_64 thick = 10
				UInt_64 d1 = lx - ly
				if (lx < ly)
					d1 = ly - lx
				UInt_64 d2 = lx + ly
				if (d2 < 95)
					d2 = 95 - d2
				else
					d2 = d2 - 95
				if (d1 <= thick)
					Return 1
				if (d2 <= thick)
					Return 1
				Return 0
			}
			Return 0
		}

		/* Draw 96² mask `id` into an s×s box at (ix,iy). */
		Void DrawWinIconAt(UInt_64 id, UInt_64 ix, UInt_64 iy, UInt_64 s, UInt_64 col)
		{
			if (s == 0)
				Return
			UInt_64 y = 0
			While (y < s)
			{
				UInt_64 x = 0
				While (x < s)
				{
					UInt_64 cov = 0
					UInt_64 sy = 0
					While (sy < 8)
					{
						UInt_64 sx = 0
						While (sx < 8)
						{
							UInt_64 lx = (x * 8 + sx) * DBG_ICON_RES
							lx = lx / (s * 8)
							UInt_64 ly = (y * 8 + sy) * DBG_ICON_RES
							ly = ly / (s * 8)
							if (WinIconHit(id, lx, ly) != 0)
								cov = cov + 1
							++sx
						}
						++sy
					}
					if (cov != 0)
					{
						UInt_64 a = cov * 4
						if (a > 255)
							a = 255
						Draw.PutCover(ix + x, iy + y, col, a)
					}
					++x
				}
				++y
			}
			Return
		}

		/* Center a 96² chrome icon in a button rect (fixed WIN_ICON footprint). */
		Void DrawWinIconScaled(UInt_64 id, UInt_64 bx, UInt_64 by, UInt_64 bw, UInt_64 bh, UInt_64 col)
		{
			UInt_64 s = WIN_ICON
			UInt_64 ix = bx + (bw - s) / 2
			UInt_64 iy = by + (bh - s) / 2
			DrawWinIconAt(id, ix, iy, s, col)
			Return
		}

		/* Center a 96² mark inside a checkbox square. */
		Void DrawCheckIcon(UInt_64 bx, UInt_64 by, UInt_64 bw, UInt_64 bh, UInt_64 col)
		{
			UInt_64 s = bw
			if (bh < s)
				s = bh
			if (s > 4)
				s = s - 4
			if (s < 6)
				s = 6
			UInt_64 ix = bx + (bw - s) / 2
			UInt_64 iy = by + (bh - s) / 2
			/* Same X glyph as window close. */
			DrawWinIconAt(3, ix, iy, s, col)
			Return
		}

		Void DrawWinIconMin(UInt_64 bx, UInt_64 by, UInt_64 bw, UInt_64 bh, UInt_64 col)
		{
			DrawWinIconScaled(1, bx, by, bw, bh, col)
			Return
		}

		Void DrawWinIconMax(UInt_64 bx, UInt_64 by, UInt_64 bw, UInt_64 bh, UInt_64 col)
		{
			DrawWinIconScaled(2, bx, by, bw, bh, col)
			Return
		}

		Void DrawWinIconClose(UInt_64 bx, UInt_64 by, UInt_64 bw, UInt_64 bh, UInt_64 col)
		{
			DrawWinIconScaled(3, bx, by, bw, bh, col)
			Return
		}

		UInt_64 DbgIconSize(UInt_64 bw, UInt_64 bh)
		{
			/* Fill most of the chip so glyphs read clearly on colored faces. */
			UInt_64 s = bw
			if (bh < s)
				s = bh
			if (s > 6)
				s = s - 6
			if (s < 10)
				s = 10
			Return s
		}

		/* 1 if logical (lx,ly) in 0..95 is inside icon shape `id`. */
		UInt_64 DbgIconHit(UInt_64 id, UInt_64 lx, UInt_64 ly)
		{
			if (lx >= DBG_ICON_RES)
				Return 0
			if (ly >= DBG_ICON_RES)
				Return 0
			if (id == 1)
			{
				/* Play ▶ — base on the left, tip at right mid. */
				UInt_64 d = ly
				if (ly >= 48)
					d = 95 - ly
				/* d=0 at top/bottom → span 0; d=48 at mid → full span. */
				UInt_64 span = d * 80
				span = span / 48
				if (span == 0)
					Return 0
				if (lx < 12)
					Return 0
				if (lx < 12 + span)
					Return 1
				Return 0
			}
			if (id == 2)
			{
				/* Step into — stem, arrowhead, baseline. */
				if (ly >= 84)
				{
					if (ly <= 91)
					{
						if (lx >= 8)
						{
							if (lx <= 87)
								Return 1
						}
					}
					Return 0
				}
				/* Stem */
				if (lx >= 42)
				{
					if (lx <= 53)
					{
						if (ly >= 8)
						{
							if (ly <= 60)
								Return 1
						}
					}
				}
				/* Arrowhead */
				if (ly >= 56)
				{
					if (ly <= 83)
					{
						UInt_64 depth = ly - 56
						UInt_64 half = 28 - depth
						if (half > 28)
							half = 0
						UInt_64 cx = 48
						if (lx + half >= cx)
						{
							if (lx <= cx + half)
								Return 1
						}
					}
				}
				Return 0
			}
			if (id == 3)
			{
				/* Step over — baseline + upside-down U with tip. */
				if (ly >= 84)
				{
					if (ly <= 91)
					{
						if (lx >= 8)
						{
							if (lx <= 87)
								Return 1
						}
					}
					Return 0
				}
				/* Left post */
				if (lx >= 12)
				{
					if (lx <= 23)
					{
						if (ly >= 20)
						{
							if (ly <= 76)
								Return 1
						}
					}
				}
				/* Top bar */
				if (ly >= 16)
				{
					if (ly <= 27)
					{
						if (lx >= 12)
						{
							if (lx <= 76)
								Return 1
						}
					}
				}
				/* Right post + tip */
				if (lx >= 66)
				{
					if (lx <= 77)
					{
						if (ly >= 20)
						{
							if (ly <= 44)
								Return 1
						}
					}
				}
				if (ly >= 40)
				{
					if (ly <= 56)
					{
						UInt_64 depth = ly - 40
						UInt_64 half = 16 - depth / 2
						if (lx + half >= 72)
						{
							if (lx <= 72 + half)
								Return 1
						}
					}
				}
				Return 0
			}
			if (id == 4)
			{
				/* Pause bars */
				if (ly < 12)
					Return 0
				if (ly > 83)
					Return 0
				if (lx >= 20)
				{
					if (lx <= 36)
						Return 1
				}
				if (lx >= 59)
				{
					if (lx <= 75)
						Return 1
				}
				Return 0
			}
			Return 0
		}

		/* Scale 48² mask into the same on-screen footprint (coverage per dst pixel). */
		Void DrawDbgIconScaled(UInt_64 id, UInt_64 bx, UInt_64 by, UInt_64 bw, UInt_64 bh, UInt_64 col)
		{
			UInt_64 s = DbgIconSize(bw, bh)
			UInt_64 ow = s
			if (id == 1)
			{
				ow = s / 2 + 3
				if (ow < 8)
					ow = 8
			}
			UInt_64 ix = bx + (bw - ow) / 2
			UInt_64 iy = by + (bh - s) / 2
			UInt_64 y = 0
			While (y < s)
			{
				UInt_64 x = 0
				While (x < ow)
				{
					UInt_64 cov = 0
					UInt_64 sy = 0
					While (sy < 8)
					{
						UInt_64 sx = 0
						While (sx < 8)
						{
							UInt_64 lx = (x * 8 + sx) * DBG_ICON_RES
							lx = lx / (ow * 8)
							UInt_64 ly = (y * 8 + sy) * DBG_ICON_RES
							ly = ly / (s * 8)
							if (DbgIconHit(id, lx, ly) != 0)
								cov = cov + 1
							++sx
						}
						++sy
					}
					if (cov != 0)
					{
						/* Solid glyphs — soft edges were washing out on bright chips. */
						UInt_64 a = 255
						if (cov < 24)
							a = cov * 10
						if (a > 255)
							a = 255
						Draw.PutCover(ix + x, iy + y, col, a)
					}
					++x
				}
				++y
			}
			Return
		}

		Void DrawDbgBtnIcon(UInt_64 id, UInt_64 bx, UInt_64 by, UInt_64 bw, UInt_64 bh, UInt_64 col)
		{
			if (id >= 1)
			{
				if (id <= 4)
					DrawDbgIconScaled(id, bx, by, bw, bh, col)
			}
			Return
		}

		/* Cont=1 Into=2 Over=3 Pause=4 — colored faces like Run/Build chips. */
		UInt_64 DbgToolFace(UInt_64 id)
		{
			UInt_64 idle = COL_BTN
			UInt_64 hover = COL_DD_HOVER
			UInt_64 press = COL_ACCENT
			if (id == 1)
			{
				idle = COL_DBG_CONT
				hover = COL_DBG_CONT_H
				press = COL_DBG_CONT_P
			}
			elif (id == 2)
			{
				idle = COL_DBG_INTO
				hover = COL_DBG_INTO_H
				press = COL_DBG_INTO_P
			}
			elif (id == 3)
			{
				idle = COL_DBG_OVER
				hover = COL_DBG_OVER_H
				press = COL_DBG_OVER_P
			}
			elif (id == 4)
			{
				idle = COL_DBG_PAUSE
				hover = COL_DBG_PAUSE_H
				press = COL_DBG_PAUSE_P
			}
			if (g_dbg_hit == id)
			{
				if (Window.MouseButtons() != 0)
					Return press
				Return hover
			}
			Return idle
		}

		UInt_64 TabWAt(UInt_64 i)
		{
			/* pad + title + pad + close + pad */
			UInt_64 w = TextW(TabTitle(i))
			w = w + TAB_PAD_X
			w = w + TAB_PAD_X
			w = w + TAB_CLOSE_W
			w = w + TAB_PAD_X
			Return w
		}

		UInt_64 TabXAt(UInt_64 i)
		{
			UInt_64 x = PAD
			UInt_64 j = 0
			While (j < i)
			{
				x = x + TabWAt(j)
				x = x + TAB_GAP
				++j
			}
			Return x
		}

		UInt_64 HitButtonAt(UInt_64 mx, UInt_64 my)
		{
			UInt_64 menuH = MENU_H
			UInt_64 tabBot = menuH + TAB_H
			if (my >= menuH)
			{
				if (my < tabBot)
				{
					UInt_64 i = 0
					While (i < g_tab_count)
					{
						UInt_64 x0 = TabXAt(i)
						UInt_64 tw = TabWAt(i)
						if (mx >= x0)
						{
							if (mx < x0 + tw)
								Return 10 + i
						}
						++i
					}
				}
				Return 0
			}
			UInt_64 xMin = WinBtnMinX()
			UInt_64 xMax = WinBtnMaxX()
			UInt_64 xClose = WinBtnCloseX()
			UInt_64 bw = WIN_BTN_W
			/* Full menu-band hit targets — painted chips are inset, but clicks
			   on the 4px pad above/below must still count. */
			if (my < menuH)
			{
				if (mx >= xMin)
				{
					if (mx < xMin + bw)
						Return 1
				}
				if (mx >= xMax)
				{
					if (mx < xMax + bw)
						Return 2
				}
				if (mx >= xClose)
				{
					if (mx < xClose + bw)
						Return 3
				}
				UInt_64 ax = ToolArchX()
				UInt_64 aw = ToolArchW()
				if (mx >= ax)
				{
					if (mx < ax + aw)
						Return 4
				}
				UInt_64 tx = ToolTgtX()
				UInt_64 tw = ToolTgtW()
				if (mx >= tx)
				{
					if (mx < tx + tw)
						Return 5
				}
				UInt_64 mxChip = ToolModeX()
				UInt_64 mw = ToolModeW()
				if (mx >= mxChip)
				{
					if (mx < mxChip + mw)
						Return 9
				}
				UInt_64 bx = ToolBuildX()
				UInt_64 bw2 = ToolBuildW()
				if (mx >= bx)
				{
					if (mx < bx + bw2)
						Return 6
				}
				UInt_64 lx = ToolLaunchX()
				UInt_64 lmw = ToolLaunchMainW()
				UInt_64 ldw = ToolLaunchDropW()
				if (mx >= lx)
				{
					if (mx < lx + lmw)
						Return 7
				}
				UInt_64 dx = ToolLaunchDropX()
				if (mx >= dx)
				{
					if (mx < dx + ldw)
						Return 8
				}
			}
			Return 0
		}

		UInt_64 BtnFace(UInt_64 id, UInt_64 idle, UInt_64 hover, UInt_64 press)
		{
			if (g_ui_hot == id)
			{
				if (Window.MouseButtons() != 0)
					Return press
				Return hover
			}
			Return idle
		}

		Void DrawWindowChrome()
		{
			UInt_64 xMin = WinBtnMinX()
			UInt_64 xMax = WinBtnMaxX()
			UInt_64 xClose = WinBtnCloseX()
			UInt_64 bw = WIN_BTN_W
			/* Match toolbar chip height so the caption strip looks even. */
			UInt_64 bh = MENU_H - 8
			UInt_64 y = 4
			UInt_64 icon = COL_CHROME_ICON
			UInt_64 gray = COL_CHROME
			UInt_64 grayH = COL_BTN
			UInt_64 grayP = COL_DD_PRESS
			UInt_64 red = COL_CLOSE
			UInt_64 redH = 4294901760
			UInt_64 redP = 4289339904
			UInt_64 cMin = BtnFace(1, gray, grayH, grayP)
			UInt_64 cMax = BtnFace(2, gray, grayH, grayP)
			UInt_64 cClose = BtnFace(3, red, redH, redP)
			UInt_64 stripW = WIN_PAD + WIN_BTN_W * 3 + WIN_GAP * 2 + WIN_PAD
			Draw.FillRect(xMin - WIN_PAD, 0, stripW, MENU_H, COL_MENU)
			Draw.FillRect(xMin, y, bw, bh, cMin)
			Draw.FillRect(xMax, y, bw, bh, cMax)
			Draw.FillRect(xClose, y, bw, bh, cClose)
			DrawWinIconMin(xMin, y, bw, bh, icon)
			DrawWinIconMax(xMax, y, bw, bh, icon)
			DrawWinIconClose(xClose, y, bw, bh, icon)
			Return
		}

		Char_8 *MenuLabelText(UInt_64 id)
		{
			if (id == 1)
				Return g_ml_file
			elif (id == 2)
				Return g_ml_edit
			elif (id == 3)
				Return g_ml_view
			elif (id == 4)
				Return g_ml_help
			Return g_ml_file
		}

		/* Glyph counts for File/Edit/View/Help — avoid pointer TextW. */
		UInt_64 MenuLabelChars(UInt_64 id)
		{
			if (id == 1)
				Return 4
			elif (id == 2)
				Return 4
			elif (id == 3)
				Return 4
			elif (id == 4)
				Return 4
			Return 0
		}

		UInt_64 MenuLabelW(UInt_64 id)
		{
			UInt_64 n = MenuLabelChars(id)
			UInt_64 w = n * CHAR_W
			w = w + ACTION_PAD_X
			w = w + ACTION_PAD_X
			Return w
		}

		UInt_64 MenuLabelX(UInt_64 id)
		{
			UInt_64 x = PAD
			UInt_64 i = 1
			While (i < id)
			{
				x = x + MenuLabelW(i)
				x = x + CHIP_GAP
				++i
			}
			Return x
		}

		UInt_64 MenuItemCount(UInt_64 id)
		{
			if (id == 1)
				Return 8
			if (id == 2)
				Return 1
			if (id == 3)
				Return 3
			if (id == 4)
				Return 1
			Return 0
		}

		Void CloseTbDd()
		{
			if (g_tb_dd != 0)
			{
				g_tb_dd = 0
				Window.MarkDirty()
			}
			Return
		}

		Void CloseMenu()
		{
			UInt_64 changed = 0
			if (g_menu != 0)
			{
				g_menu = 0
				changed = 1
			}
			if (g_tb_dd != 0)
			{
				g_tb_dd = 0
				changed = 1
			}
			if (g_watch_ty_dd != 0)
			{
				g_watch_ty_dd = 0
				changed = 1
			}
			g_dd_hot = DD_NONE
			if (changed != 0)
				Window.MarkDirty()
			Return
		}

		Void ToggleMenu(UInt_64 id)
		{
			g_tb_dd = 0
			g_watch_ty_dd = 0
			g_dd_hot = DD_NONE
			if (g_menu == id)
				g_menu = 0
			else
				g_menu = id
			Window.MarkDirty()
			Return
		}

		Void ToggleTbDd(UInt_64 id)
		{
			g_menu = 0
			g_watch_ty_dd = 0
			g_dd_hot = DD_NONE
			if (g_tb_dd == id)
				g_tb_dd = 0
			else
				g_tb_dd = id
			Window.MarkDirty()
			Return
		}

		UInt_64 DdRowFace(UInt_64 row)
		{
			if (g_dd_hot != row)
				Return 0
			if (Window.MouseButtons() != 0)
				Return COL_DD_PRESS
			Return COL_DD_HOVER
		}

		Char_8 *MenuItemLabel(UInt_64 menu, UInt_64 row)
		{
			if (menu == 1)
			{
				if (row == 0)
					Return g_mi_new
				if (row == 1)
					Return g_mi_newproj
				if (row == 2)
					Return g_mi_openproj
				if (row == 3)
					Return g_mi_open
				if (row == 4)
					Return g_mi_save
				if (row == 5)
					Return g_mi_saveproj
				if (row == 6)
					Return g_mi_arctyx
				Return g_mi_exit
			}
			if (menu == 2)
				Return g_mi_find
			if (menu == 3)
			{
				if (row == 0)
					Return g_mi_console
				if (row == 1)
					Return g_mi_build
				Return g_mi_debugger
			}
			Return g_mi_github
		}

		/* Longest known item per menu (glyph counts). */
		UInt_64 MenuItemChars(UInt_64 menu, UInt_64 row)
		{
			if (menu == 1)
			{
				if (row == 0)
					Return 8
				if (row == 1)
					Return 15
				if (row == 2)
					Return 16
				if (row == 3)
					Return 12
				if (row == 4)
					Return 4
				if (row == 5)
					Return 12
				if (row == 6)
					Return 18
				Return 4
			}
			if (menu == 2)
				Return 4
			if (menu == 3)
			{
				if (row == 0)
					Return 7
				if (row == 1)
					Return 5
				Return 8
			}
			Return 6
		}

		UInt_64 MenuDropW(UInt_64 menu)
		{
			UInt_64 n = MenuItemCount(menu)
			UInt_64 w = MenuLabelW(menu)
			UInt_64 row = 0
			While (row < n)
			{
				UInt_64 lw = MenuItemChars(menu, row) * CHAR_W
				lw = lw + ACTION_PAD_X + ACTION_PAD_X
				if (lw > w)
					w = lw
				++row
			}
			Return w
		}

		UInt_64 TbDdCount()
		{
			if (g_tb_dd == 1)
				Return Build.ArchCount()
			if (g_tb_dd == 2)
				Return Build.TargetCount()
			if (g_tb_dd == 3)
				Return 2
			if (g_tb_dd == 4)
				Return Build.ModeCount()
			Return 0
		}

		Char_8 *LaunchModeLabel(UInt_64 row)
		{
			if (row == 0)
				Return g_tb_run
			Return g_tb_debug
		}

		UInt_64 TbDdW()
		{
			UInt_64 w = 40
			UInt_64 n = TbDdCount()
			UInt_64 row = 0
			While (row < n)
			{
				UInt_64 lw = 0
				if (g_tb_dd == 1)
					lw = TextW(Build.ArchAt(row))
				elif (g_tb_dd == 2)
					lw = TextW(Build.TargetAt(row))
				elif (g_tb_dd == 3)
					lw = TextW(LaunchModeLabel(row))
				elif (g_tb_dd == 4)
					lw = TextW(Build.ModeAt(row))
				lw = lw + ACTION_PAD_X + ACTION_PAD_X
				if (lw > w)
					w = lw
				++row
			}
			if (g_tb_dd == 1)
			{
				UInt_64 bw = ToolArchW()
				if (bw > w)
					w = bw
			}
			elif (g_tb_dd == 2)
			{
				UInt_64 bw = ToolTgtW()
				if (bw > w)
					w = bw
			}
			elif (g_tb_dd == 3)
			{
				UInt_64 bw = ToolLaunchW()
				if (bw > w)
					w = bw
			}
			elif (g_tb_dd == 4)
			{
				UInt_64 bw = ToolModeW()
				if (bw > w)
					w = bw
			}
			Return w
		}

		UInt_64 TbDdX()
		{
			if (g_tb_dd == 2)
				Return ToolTgtX()
			if (g_tb_dd == 3)
				Return ToolLaunchX()
			if (g_tb_dd == 4)
				Return ToolModeX()
			Return ToolArchX()
		}

		Void DrawTbDropdown()
		{
			if (g_tb_dd == 0)
				Return
			UInt_64 x = TbDdX()
			UInt_64 y = MENU_H
			UInt_64 n = TbDdCount()
			UInt_64 h = n * MENU_ITEM_H
			UInt_64 w = TbDdW()
			Draw.FillRect(x, y, w, h, COL_MENU)
			Draw.HLine(x, y, w, COL_BORDER)
			Draw.HLine(x, y + h - 1, w, COL_BORDER)
			Draw.VLine(x, y, h, COL_BORDER)
			Draw.VLine(x + w - 1, y, h, COL_BORDER)
			For (UInt_64 row = 0; row < n; ++row)
			{
				UInt_64 iy = y + row * MENU_ITEM_H
				UInt_64 face = DdRowFace(row)
				if (face != 0)
					Draw.FillRect(x + 1, iy, w - 2, MENU_ITEM_H, face)
				UInt_64 ty = TextY(iy, MENU_ITEM_H)
				if (face != 0)
					Draw.SetBrush(COL_WHITE)
				else
					Draw.SetBrush(COL_TEXT)
				if (g_tb_dd == 1)
					Draw.DrawText(x + ACTION_PAD_X, ty, Build.ArchAt(row))
				elif (g_tb_dd == 2)
					Draw.DrawText(x + ACTION_PAD_X, ty, Build.TargetAt(row))
				elif (g_tb_dd == 3)
					Draw.DrawText(x + ACTION_PAD_X, ty, LaunchModeLabel(row))
				elif (g_tb_dd == 4)
					Draw.DrawText(x + ACTION_PAD_X, ty, Build.ModeAt(row))
			}
			Return
		}

		UInt_64 WatchTyDdCount()
		{
			Return Debugger.WatchDdCount(g_watch_ty_wi)
		}

		UInt_64 WatchTyDdW()
		{
			UInt_64 w = 12 * CHAR_W
			UInt_64 n = WatchTyDdCount()
			UInt_64 row = 0
			While (row < n)
			{
				UInt_64 tyId = Debugger.WatchDdTyAt(g_watch_ty_wi, row)
				UInt_64 lw = TextW(Debugger.WatchDdLabel(tyId, g_watch_ty_wi))
				lw = lw + ACTION_PAD_X + ACTION_PAD_X
				if (lw > w)
					w = lw
				++row
			}
			Return w
		}

		UInt_64 WatchTyItemH()
		{
			Return LINE_H + 4
		}

		Void DrawWatchTypeDropdown()
		{
			if (g_watch_ty_dd == 0)
				Return
			UInt_64 x = g_watch_ty_x
			UInt_64 y = g_watch_ty_y
			UInt_64 n = WatchTyDdCount()
			UInt_64 ih = WatchTyItemH()
			UInt_64 h = n * ih
			UInt_64 w = WatchTyDdW()
			UInt_64 winH = Window.Height()
			if (y + h > winH)
			{
				if (h < winH)
					y = winH - h
			}
			Draw.FillRect(x, y, w, h, COL_MENU)
			Draw.HLine(x, y, w, COL_BORDER)
			Draw.HLine(x, y + h - 1, w, COL_BORDER)
			Draw.VLine(x, y, h, COL_BORDER)
			Draw.VLine(x + w - 1, y, h, COL_BORDER)
			For (UInt_64 row = 0; row < n; ++row)
			{
				UInt_64 iy = y + row * ih
				UInt_64 face = DdRowFace(row)
				if (face != 0)
					Draw.FillRect(x + 1, iy, w - 2, ih, face)
				UInt_64 ty = TextY(iy, ih)
				if (face != 0)
					Draw.SetBrush(COL_WHITE)
				else
					Draw.SetBrush(COL_TEXT)
				UInt_64 tyId = Debugger.WatchDdTyAt(g_watch_ty_wi, row)
				Draw.DrawText(x + ACTION_PAD_X, ty, Debugger.WatchDdLabel(tyId, g_watch_ty_wi))
			}
			Return
		}

		UInt_64 HitWatchTypeDdItem(UInt_64 mx, UInt_64 my)
		{
			if (g_watch_ty_dd == 0)
				Return DD_NONE
			UInt_64 x = g_watch_ty_x
			UInt_64 y = g_watch_ty_y
			UInt_64 n = WatchTyDdCount()
			UInt_64 ih = WatchTyItemH()
			UInt_64 h = n * ih
			UInt_64 w = WatchTyDdW()
			UInt_64 winH = Window.Height()
			if (y + h > winH)
			{
				if (h < winH)
					y = winH - h
			}
			if (mx < x)
				Return DD_NONE
			if (mx >= x + w)
				Return DD_NONE
			if (my < y)
				Return DD_NONE
			if (my >= y + h)
				Return DD_NONE
			UInt_64 row = my - y
			row = row / ih
			if (row >= n)
				Return DD_NONE
			Return row
		}

		UInt_64 HitWatchSizeCol(UInt_64 mx, UInt_64 my)
		{
			if (HitWatchList(mx, my) == 0)
				Return DD_NONE
			UInt_64 ln = Debugger.LocalCount()
			if (ln == 0)
				Return DD_NONE
			if (g_dbg_watch_h == 0)
				Return DD_NONE
			UInt_64 rel = my - g_watch_list_y0
			UInt_64 wi = g_watch_vscroll + rel / g_dbg_watch_h
			if (wi >= ln)
				Return DD_NONE
			if (Debugger.LocalCanHeapSize(wi) == 0)
				Return DD_NONE
			UInt_64 origin = g_watch_list_x0 + WatchSizeColX()
			UInt_64 contentX = mx + g_watch_hscroll
			if (contentX < origin)
				Return DD_NONE
			if (contentX >= origin + WatchSizeColW())
				Return DD_NONE
			Return wi
		}

		UInt_64 HitWatchNameCol(UInt_64 mx, UInt_64 my)
		{
			if (HitWatchList(mx, my) == 0)
				Return DD_NONE
			UInt_64 ln = Debugger.LocalCount()
			if (ln == 0)
				Return DD_NONE
			if (g_dbg_watch_h == 0)
				Return DD_NONE
			UInt_64 rel = my - g_watch_list_y0
			UInt_64 wi = g_watch_vscroll + rel / g_dbg_watch_h
			if (wi >= ln)
				Return DD_NONE
			UInt_64 typeOrigin = g_watch_list_x0 + WatchTypeColX()
			UInt_64 contentX = mx + g_watch_hscroll
			if (contentX >= typeOrigin)
				Return DD_NONE
			Return wi
		}

		UInt_64 HitWatchTypeCol(UInt_64 mx, UInt_64 my)
		{
			if (HitWatchList(mx, my) == 0)
				Return DD_NONE
			UInt_64 ln = Debugger.LocalCount()
			if (ln == 0)
				Return DD_NONE
			if (g_dbg_watch_h == 0)
				Return DD_NONE
			UInt_64 rel = my - g_watch_list_y0
			UInt_64 wi = g_watch_vscroll + rel / g_dbg_watch_h
			if (wi >= ln)
				Return DD_NONE
			UInt_64 typeOrigin = g_watch_list_x0 + WatchTypeColX()
			UInt_64 valOrigin = g_watch_list_x0 + WatchValColX()
			UInt_64 contentX = mx + g_watch_hscroll
			if (contentX < typeOrigin)
				Return DD_NONE
			if (contentX >= valOrigin)
				Return DD_NONE
			Return wi
		}

		UInt_64 HitTbDdItem(UInt_64 mx, UInt_64 my)
		{
			if (g_tb_dd == 0)
				Return DD_NONE
			UInt_64 x = TbDdX()
			UInt_64 y = MENU_H
			UInt_64 n = TbDdCount()
			UInt_64 h = n * MENU_ITEM_H
			UInt_64 w = TbDdW()
			if (mx < x)
				Return DD_NONE
			if (mx >= x + w)
				Return DD_NONE
			if (my < y)
				Return DD_NONE
			if (my >= y + h)
				Return DD_NONE
			UInt_64 item = my - y
			item = item / MENU_ITEM_H
			if (item >= n)
				Return DD_NONE
			Return item
		}

		Void RunMenuItem(UInt_64 menu, UInt_64 item)
		{
			if (menu == 1)
			{
				if (item == 0)
				{
					/* New File always has a tab — open untitled if none left. */
					if (g_tab_count == 0)
					{
						CopyZ(TabPath(0), g_untitled, TAB_PATH_CAP)
						g_tab_count = 1
						g_active_tab = 0
					}
					Buffer.Clear()
					Buffer.SetPath(g_untitled)
					CopyZ(TabPath(g_active_tab), g_untitled, TAB_PATH_CAP)
					g_status_kind = 0
					Window.MarkDirty()
					PersistProjectSession()
				}
				elif (item == 1)
				{
					if (Dialog.AskName(g_dlg_name, 128) == 0)
					{
						if (Dialog.PickFolder(g_path_buf, 512) == 0)
						{
							if (Project.Create(g_path_buf, g_dlg_name) == 0)
								ApplyProject()
						}
					}
				}
				elif (item == 2)
				{
					if (Dialog.PickProjectFile(g_path_buf, 512) == 0)
					{
						if (Project.Load(g_path_buf) == 0)
							ApplyProject()
					}
				}
				elif (item == 3)
				{
					/* Open any file in the editor — including .arctyx manifests.
					   Use Open Project… to load a project instead. */
					if (Dialog.PickSourceFile(g_path_buf, 512) == 0)
						OpenOrFocusPath(g_path_buf)
				}
				elif (item == 4)
					Buffer.Save()
				elif (item == 5)
					PersistProjectSession()
				elif (item == 6)
					Setup.Change()
				elif (item == 7)
					Window.RequestClose()
			}
			elif (menu == 2)
			{
				if (item == 0)
				{
					WatchBar.Blur()
					FindBar.Focus()
				}
			}
			elif (menu == 3)
			{
				if (item == 0)
					ShowConsolePanel()
				elif (item == 1)
					ShowBuildPanel()
				elif (item == 2)
					ShowDebugPanel()
			}
			elif (menu == 4)
			{
				system(g_cmd_github)
			}
			g_menu = 0
			Window.MarkDirty()
			Return
		}

		Void DrawMenuDropdown()
		{
			if (g_menu == 0)
				Return
			UInt_64 x = MenuLabelX(g_menu)
			UInt_64 y = MENU_H
			UInt_64 n = MenuItemCount(g_menu)
			UInt_64 h = n * MENU_ITEM_H
			UInt_64 w = MenuDropW(g_menu)
			Draw.FillRect(x, y, w, h, COL_MENU)
			Draw.HLine(x, y, w, COL_BORDER)
			Draw.HLine(x, y + h - 1, w, COL_BORDER)
			Draw.VLine(x, y, h, COL_BORDER)
			Draw.VLine(x + w - 1, y, h, COL_BORDER)
			For (UInt_64 row = 0; row < n; ++row)
			{
				UInt_64 iy = y + row * MENU_ITEM_H
				UInt_64 face = DdRowFace(row)
				if (face != 0)
					Draw.FillRect(x + 1, iy, w - 2, MENU_ITEM_H, face)
				UInt_64 ty = TextY(iy, MENU_ITEM_H)
				if (face != 0)
					Draw.SetBrush(COL_WHITE)
				else
					Draw.SetBrush(COL_TEXT)
				Draw.DrawText(x + ACTION_PAD_X, ty, MenuItemLabel(g_menu, row))
			}
			Return
		}

		UInt_64 HitMenuLabel(UInt_64 mx, UInt_64 my)
		{
			if (my >= MENU_H)
				Return 0
			UInt_64 id = 1
			While (id <= MENU_COUNT)
			{
				UInt_64 x0 = MenuLabelX(id)
				UInt_64 x1 = x0 + MenuLabelW(id)
				if (mx >= x0)
				{
					if (mx < x1)
						Return id
				}
				++id
			}
			Return 0
		}

		UInt_64 HitMenuItem(UInt_64 mx, UInt_64 my)
		{
			if (g_menu == 0)
				Return DD_NONE
			UInt_64 x = MenuLabelX(g_menu)
			UInt_64 y = MENU_H
			UInt_64 n = MenuItemCount(g_menu)
			UInt_64 h = n * MENU_ITEM_H
			UInt_64 w = MenuDropW(g_menu)
			if (mx < x)
				Return DD_NONE
			if (mx >= x + w)
				Return DD_NONE
			if (my < y)
				Return DD_NONE
			if (my >= y + h)
				Return DD_NONE
			UInt_64 item = my - y
			item = item / MENU_ITEM_H
			if (item >= n)
				Return DD_NONE
			Return item
		}

		/* 0=none, 1=vertical bar, 2=horizontal bar */
		UInt_64 HitScrollbar(UInt_64 mx, UInt_64 my)
		{
			if (g_sb_vert == 0)
			{
				if (g_sb_horiz == 0)
					Return 0
			}
			UInt_64 tr = g_ed_text_r
			UInt_64 tb = g_ed_text_b
			UInt_64 sbR = tr
			if (g_sb_vert != 0)
				sbR = tr + SB_THICK
			if (g_sb_vert != 0)
			{
				if (mx >= tr)
				{
					if (mx < sbR)
					{
						if (my >= g_ed_y0)
						{
							if (my < tb)
								Return 1
						}
					}
				}
			}
			if (g_sb_horiz != 0)
			{
				if (my >= tb)
				{
					if (my < tb + SB_THICK)
					{
						if (mx >= g_ed_x0)
						{
							if (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		Void UpdatePointerCursor()
		{
			if (Window.MouseInside() == 0)
				Return
			UInt_64 mx = Window.MouseX()
			UInt_64 my = Window.MouseY()
			if (g_con_drag != 0)
			{
				Window.SetCursorKind(11)
				Return
			}
			if (g_ex_drag != 0)
			{
				Window.SetCursorKind(18)
				Return
			}
			if (HitConsoleSplit(mx, my) != 0)
			{
				Window.SetCursorKind(11)
				Return
			}
			if (HitExplorerSplit(mx, my) != 0)
			{
				Window.SetCursorKind(18)
				Return
			}
			if (HitScrollbar(mx, my) != 0)
			{
				Window.SetCursorKind(1)
				Return
			}
			if (HitWatchScrollbar(mx, my) != 0)
			{
				Window.SetCursorKind(1)
				Return
			}
			if (HitStackScrollbar(mx, my) != 0)
			{
				Window.SetCursorKind(1)
				Return
			}
			if (HitBpScrollbar(mx, my) != 0)
			{
				Window.SetCursorKind(1)
				Return
			}
			if (HitConScrollbar(mx, my) != 0)
			{
				Window.SetCursorKind(1)
				Return
			}
			/* Find-bar chrome (close / case / expand) — arrow, not I-beam. */
			if (HitFindClose(mx, my) != 0)
			{
				Window.SetCursorKind(1)
				Return
			}
			if (HitFindCase(mx, my) != 0)
			{
				Window.SetCursorKind(1)
				Return
			}
			if (HitFindExpand(mx, my) != 0)
			{
				Window.SetCursorKind(1)
				Return
			}
			if (HitFindBar(mx, my) != 0)
			{
				/* Text fields use I-beam; rest of strip stays arrow. */
				if (HitFindInput(mx, my) != 0)
				{
					Window.SetCursorKind(2)
					Return
				}
				if (HitReplaceInput(mx, my) != 0)
				{
					Window.SetCursorKind(2)
					Return
				}
				Window.SetCursorKind(1)
				Return
			}
			/* Resize edges win over editor I-beam (unless maximized). */
			if (Window.Maximized() == 0)
			{
				UInt_64 edge = HitResizeEdge(mx, my)
				if (edge != 0)
				{
					Window.SetCursorKind(10 + edge)
					Return
				}
			}
			/* I-beam only over source text — never over chrome, explorer,
			   gutter, or the bottom panel (even if editor metrics are stale). */
			UInt_64 kind = 1
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 bot = ConsoleTopY()
			if (my >= contentTop)
			{
				if (my < bot)
				{
					if (mx >= g_ed_text_x)
					{
						if (mx < g_ed_text_r)
						{
							if (my >= g_ed_text_y)
							{
								if (my < g_ed_text_b)
									kind = 2
							}
						}
					}
				}
			}
			Window.SetCursorKind(kind)
			Return
		}

		Void UpdateHover()
		{
			UInt_64 mx = Window.MouseX()
			UInt_64 my = Window.MouseY()
			if (Window.MouseButtons() == 0)
			{
				/* Release ends thumb highlight — one full redraw, not chrome-only. */
				if (g_sb_drag != 0)
				{
					g_sb_drag = 0
					Window.MarkDirty()
				}
				if (g_watch_sb_drag != 0)
				{
					g_watch_sb_drag = 0
					Window.MarkDirty()
				}
				if (g_stack_sb_drag != 0)
				{
					g_stack_sb_drag = 0
					Window.MarkDirty()
				}
				if (g_bp_sb_drag != 0)
				{
					g_bp_sb_drag = 0
					Window.MarkDirty()
				}
				if (g_con_sb_drag != 0)
				{
					g_con_sb_drag = 0
					Window.MarkDirty()
				}
				if (g_ed_sel_drag != 0)
				{
					g_ed_sel_drag = 0
					Window.MarkDirty()
				}
				if (g_field_drag != 0)
				{
					g_field_drag = 0
					Window.MarkDirty()
				}
				if (g_con_drag != 0)
				{
					g_con_drag = 0
					PersistProjectSession()
					Window.MarkDirty()
				}
				if (g_ex_drag != 0)
				{
					g_ex_drag = 0
					PersistProjectSession()
					Window.MarkDirty()
				}
			}
			elif (g_ed_sel_drag != 0)
			{
				UInt_64 pos = EditorPosAt(mx, my)
				if (pos != Buffer.Cursor())
				{
					Buffer.ExtendTo(pos)
					Window.MarkDirty()
				}
			}
			elif (g_field_drag != 0)
			{
				UInt_64 fpos = FieldPosAt(g_field_drag, mx)
				if (g_field_drag == 1)
				{
					if (fpos != FindBar.Cursor())
					{
						FindBar.ExtendTo(fpos)
						Window.MarkDirty()
					}
				}
				elif (g_field_drag == 2)
				{
					if (fpos != FindBar.Cursor())
					{
						FindBar.ExtendTo(fpos)
						Window.MarkDirty()
					}
				}
				elif (g_field_drag == 3)
				{
					if (fpos != WatchBar.Cursor())
					{
						WatchBar.ExtendTo(fpos)
						Window.MarkDirty()
					}
				}
			}
			elif (g_con_drag != 0)
			{
				if (my != g_con_drag_my)
				{
					/* Dragging the top edge up grows the console. */
					UInt_64 nh = g_con_drag_h
					if (my < g_con_drag_my)
						nh = g_con_drag_h + (g_con_drag_my - my)
					elif (my > g_con_drag_my)
					{
						UInt_64 d = my - g_con_drag_my
						if (d < g_con_drag_h)
							nh = g_con_drag_h - d
						else
							nh = CONSOLE_MIN_H
					}
					UInt_64 prev = g_console_h
					SetConsoleH(nh)
					if (g_console_h != prev)
						Window.MarkDirty()
				}
			}
			elif (g_ex_drag != 0)
			{
				if (mx != g_ex_drag_mx)
				{
					UInt_64 nw = g_ex_drag_w
					if (mx > g_ex_drag_mx)
						nw = g_ex_drag_w + (mx - g_ex_drag_mx)
					elif (mx < g_ex_drag_mx)
					{
						UInt_64 d = g_ex_drag_mx - mx
						if (d < g_ex_drag_w)
							nw = g_ex_drag_w - d
						else
							nw = EX_MIN_W
					}
					UInt_64 prev = g_ex_w
					SetExplorerW(nw)
					if (g_ex_w != prev)
						Window.MarkDirty()
				}
			}
			elif (g_sb_drag == 1)
			{
				/* Poll loop runs without motion — only scrub when the pointer moved. */
				if (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollFromVertThumb(my)
				}
			}
			elif (g_sb_drag == 2)
			{
				if (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollFromHorizThumb(mx)
				}
			}
			elif (g_watch_sb_drag == 1)
			{
				if (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollWatchFromVertThumb(my)
				}
			}
			elif (g_watch_sb_drag == 2)
			{
				if (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollWatchFromHorizThumb(mx)
				}
			}
			elif (g_stack_sb_drag == 1)
			{
				if (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollStackFromVertThumb(my)
				}
			}
			elif (g_stack_sb_drag == 2)
			{
				if (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollStackFromHorizThumb(mx)
				}
			}
			elif (g_bp_sb_drag == 1)
			{
				if (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollBpFromVertThumb(my)
				}
			}
			elif (g_bp_sb_drag == 2)
			{
				if (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollBpFromHorizThumb(mx)
				}
			}
			elif (g_con_sb_drag == 1)
			{
				if (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollConFromVertThumb(my)
				}
			}
			elif (g_con_sb_drag == 2)
			{
				if (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollConFromHorizThumb(mx)
				}
			}
			UpdatePointerCursor()

			UInt_64 conSplitHot = HitConsoleSplit(mx, my)
			if (conSplitHot != g_con_split_hot)
			{
				g_con_split_hot = conSplitHot
				Window.MarkDirty()
			}

			UInt_64 splitHot = HitExplorerSplit(mx, my)
			if (splitHot != g_ex_split_hot)
			{
				g_ex_split_hot = splitHot
				Window.MarkDirty()
			}

			/* Sticky menu bar: once a menu is open, moving onto another
			   title switches the dropdown (standard desktop menubar). */
			if (g_menu != 0)
			{
				UInt_64 label = HitMenuLabel(mx, my)
				if (label != 0)
				{
					if (label != g_menu)
					{
						g_menu = label
						g_dd_hot = DD_NONE
						Window.MarkDirty()
					}
				}
			}
			/* Same sticky switch between arch/target/mode/launch toolbar dropdowns. */
			elif (g_tb_dd != 0)
			{
				UInt_64 btnY = 4
				UInt_64 btnH = MENU_H - 8
				UInt_64 btnBot = btnY + btnH
				if (my >= btnY)
				{
					if (my < btnBot)
					{
						UInt_64 ax = ToolArchX()
						UInt_64 aw = ToolArchW()
						UInt_64 tx = ToolTgtX()
						UInt_64 tw = ToolTgtW()
						UInt_64 mox = ToolModeX()
						UInt_64 mow = ToolModeW()
						UInt_64 lx = ToolLaunchX()
						UInt_64 lw = ToolLaunchW()
						if (mx >= ax)
						{
							if (mx < ax + aw)
							{
								if (g_tb_dd != 1)
								{
									g_tb_dd = 1
									g_dd_hot = DD_NONE
									Window.MarkDirty()
								}
							}
						}
						if (mx >= tx)
						{
							if (mx < tx + tw)
							{
								if (g_tb_dd != 2)
								{
									g_tb_dd = 2
									g_dd_hot = DD_NONE
									Window.MarkDirty()
								}
							}
						}
						if (mx >= mox)
						{
							if (mx < mox + mow)
							{
								if (g_tb_dd != 4)
								{
									g_tb_dd = 4
									g_dd_hot = DD_NONE
									Window.MarkDirty()
								}
							}
						}
						if (mx >= lx)
						{
							if (mx < lx + lw)
							{
								if (g_tb_dd != 3)
								{
									g_tb_dd = 3
									g_dd_hot = DD_NONE
									Window.MarkDirty()
								}
							}
						}
					}
				}
			}

			UInt_64 hot = HitButtonAt(mx, my)
			UInt_64 dbgHit = HitDebugBtn(mx, my)
			if (dbgHit != g_dbg_hit)
			{
				g_dbg_hit = dbgHit
				Window.MarkDirty()
			}
			UInt_64 ddHot = DD_NONE
			if (g_menu != 0)
				ddHot = HitMenuItem(mx, my)
			elif (g_tb_dd != 0)
				ddHot = HitTbDdItem(mx, my)
			elif (g_watch_ty_dd != 0)
				ddHot = HitWatchTypeDdItem(mx, my)
			UInt_64 exHot = DD_NONE
			UInt_64 exAdd = DD_NONE
			UInt_64 exFolder = DD_NONE
			if (g_menu == 0)
			{
				if (g_tb_dd == 0)
				{
					if (g_watch_ty_dd == 0)
					{
						if (HitExplorerSplit(mx, my) == 0)
						{
							exFolder = HitExplorerAddFolder(mx, my)
							exAdd = HitExplorerAdd(mx, my)
							if (exFolder == DD_NONE)
							{
								if (exAdd == DD_NONE)
									exHot = HitExplorerRow(mx, my)
							}
						}
					}
				}
			}
			UInt_64 closeHot = HitTabCloseAt(mx, my)
			UInt_64 botClose = HitBotTabClose(mx, my)
			UInt_64 conClr = HitConClear(mx, my)
			UInt_64 findClose = HitFindClose(mx, my)
			UInt_64 findCase = HitFindCase(mx, my)
			UInt_64 findExp = HitFindExpand(mx, my)
			UInt_64 replNext = HitReplaceNext(mx, my)
			UInt_64 replAll = HitReplaceAll(mx, my)
			if (hot != g_ui_hot || ddHot != g_dd_hot || exHot != g_ex_hot || exAdd != g_ex_add_hot || exFolder != g_ex_folder_hot || closeHot != g_tab_close_hot || botClose != g_bot_close_hot || conClr != g_con_clr_hot || findClose != g_find_close_hot || findCase != g_find_case_hot || findExp != g_find_exp_hot || replNext != g_repl_next_hot || replAll != g_repl_all_hot)
			{
				UInt_64 prevEx = g_ex_hot
				UInt_64 prevAdd = g_ex_add_hot
				UInt_64 prevFolder = g_ex_folder_hot
				UInt_64 prevBotClose = g_bot_close_hot
				UInt_64 prevConClr = g_con_clr_hot
				UInt_64 prevFindClose = g_find_close_hot
				UInt_64 prevFindCase = g_find_case_hot
				UInt_64 prevFindExp = g_find_exp_hot
				UInt_64 prevReplNext = g_repl_next_hot
				UInt_64 prevReplAll = g_repl_all_hot
				g_ui_hot = hot
				g_dd_hot = ddHot
				g_ex_hot = exHot
				g_ex_add_hot = exAdd
				g_ex_folder_hot = exFolder
				g_tab_close_hot = closeHot
				g_bot_close_hot = botClose
				g_con_clr_hot = conClr
				g_find_close_hot = findClose
				g_find_case_hot = findCase
				g_find_exp_hot = findExp
				g_repl_next_hot = replNext
				g_repl_all_hot = replAll
				/* Bottom-panel tab close lives outside chrome — full redraw
				   both when hover starts and when it clears. */
				if (g_menu != 0 || g_tb_dd != 0 || g_watch_ty_dd != 0 || exHot != DD_NONE || prevEx != DD_NONE || exAdd != DD_NONE || prevAdd != DD_NONE || exFolder != DD_NONE || prevFolder != DD_NONE || botClose != DD_NONE || prevBotClose != DD_NONE || conClr != 0 || prevConClr != 0 || findClose != 0 || prevFindClose != 0 || findCase != 0 || prevFindCase != 0 || findExp != 0 || prevFindExp != 0 || replNext != 0 || prevReplNext != 0 || replAll != 0 || prevReplAll != 0)
					Window.MarkDirty()
				else
					Window.MarkDirtyChrome()
			}
			Return
		}

		UInt_64 MonoMs()
		{
			clock_gettime(1, g_timespec)
			UInt_64 *t = (UInt_64 *)g_timespec
			UInt_64 ms = t[0] * 1000
			ms = ms + t[1] / 1000000
			Return ms
		}

		/* 1 if buffer/tab path refers to the same source as LocFile. */
		UInt_64 PathMatchesLoc(Char_8 *path)
		{
			if (path == 0)
				Return 0
			Char_8 *file = Debugger.LocFile()
			if (file == 0)
				Return 0
			if (file[0] == 0)
				Return 0
			if (PathsEqual(path, file) != 0)
				Return 1
			/* Basename-only fallback (DWARF sometimes omits directories). */
			Char_8 *a = PathBase(path)
			Char_8 ba[256]
			CopyZ(ba, a, 256)
			Char_8 *b = PathBase(file)
			if (Libc.StrCmp(ba, b) == 0)
				Return 1
			Return 0
		}

		Void ClearDebugView()
		{
			g_dbg_view_on = 0
			g_dbg_view_line = 0
			Return
		}

		/* Keep highlight armed for PC stop / Loc* (BP hit is fallback only). */
		Void ArmDebugViewFromLoc()
		{
			if (Debugger.IsStopped() == 0)
			{
				ClearDebugView()
				Return
			}
			UInt_64 line = 0
			if (Debugger.LocOk() != 0)
				line = Debugger.LocLine()
			if (line == 0)
			{
				if (Debugger.StopOn() != 0)
					line = Debugger.StopLine()
			}
			if (line == 0)
			{
				UInt_64 bi = Debugger.HitBp()
				if (bi < 64)
					line = Breakpoints.LineAt(bi)
			}
			if (line == 0)
			{
				ClearDebugView()
				Return
			}
			g_dbg_view_line = line
			g_dbg_view_on = 1
			Return
		}

		/* Open/focus LocFile and place caret on LocLine after a stop. */
		Void SyncDebugLocation()
		{
			ArmDebugViewFromLoc()
			if (Debugger.TakeLocDirty() == 0)
				Return
			if (Debugger.LocOk() == 0)
				Return
			/* Don't rewrite .arctyx while jumping the editor to a stop. */
			UInt_64 prevLock = g_session_lock
			g_session_lock = 1
			Char_8 *file = Debugger.LocFile()
			UInt_64 line = g_dbg_view_line
			if (line == 0)
				line = 1
			if (file != 0)
			{
				if (file[0] != 0)
				{
					UInt_64 tab = FindTabByPath(file)
					if (tab == DD_NONE)
					{
						UInt_64 ti = 0
						While (ti < g_tab_count)
						{
							if (PathMatchesLoc(TabPath(ti)) != 0)
							{
								tab = ti
								Break
							}
							++ti
						}
					}
					if (tab != DD_NONE)
						ActivateTab(tab)
					else
					{
						UInt_64 n = ExplorerCount()
						UInt_64 i = 0
						UInt_64 hit = DD_NONE
						While (i < n)
						{
							Char_8 abs[512]
							CopyZ(abs, ExplorerPath(i), 512)
							if (PathMatchesLoc(abs) != 0)
							{
								hit = i
								Break
							}
							++i
						}
						if (hit != DD_NONE)
							OpenOrFocusPath(ExplorerPath(hit))
						else
							OpenOrFocusPath(file)
					}
				}
			}
			Buffer.SetCursor(Buffer.OffsetOfLine(line))
			g_session_lock = prevLock
			Window.MarkDirty()
			Return
		}

		/* Automation hook: write "over"/"into"/"cont" to /tmp/arctyx_studio_cmd */
		Void PollStudioCmd()
		{
			Char_8 path[] = "/tmp/arctyx_studio_cmd"
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(path, modeR)
			if (fp == 0)
				Return
			Char_8 buf[32]
			buf[0] = 0
			fgets(buf, 32, fp)
			fclose(fp)
			unlink(path)
			UInt_64 c0 = buf[0]
			c0 = c0 & 255
			/* d=debug-start, o=over, i=into, c=cont, s=stop, r=toggle regs */
			if (c0 == 100)
			{
				g_run_mode = 1
				DoDebugStart()
			}
			elif (c0 == 111)
				Debugger.StepOver()
			elif (c0 == 105)
				Debugger.StepInto()
			elif (c0 == 99)
			{
				if (Debugger.Cont() == 0)
					WaitDebuggerStop()
			}
			elif (c0 == 115)
				DoTerminate()
			elif (c0 == 114)
			{
				if (g_watch_regs == 1)
					g_watch_regs = 0
				else
					g_watch_regs = 1
			}
			else
				Return
			SyncDebugLocation()
			Window.MarkDirty()
			Return
		}

		Void CommitWatchInput()
		{
			if (WatchBar.Len() == 0)
				Return
			if (Debugger.WatchAddByName(WatchBar.Text()) == 0)
				WatchBar.Clear()
			WatchBar.Focus()
			Window.MarkDirty()
			Return
		}

		Void CommitWatchSize()
		{
			if (WatchSizeBar.Focused() == 0)
				Return
			Debugger.WatchApplySize(WatchSizeBar.Index(), WatchSizeBar.Text())
			WatchSizeBar.Blur()
			Window.MarkDirty()
			Return
		}

		/* Each loop iteration — may run faster than 16ms when events arrive. */
		Void Tick()
		{
			if (WatchBar.TakeCommit() != 0)
				CommitWatchInput()
			if (WatchSizeBar.TakeCommit() != 0)
				CommitWatchSize()
			PollStudioCmd()
			UInt_64 hadPid = 0
			if (Debugger.Pid() != 0)
				hadPid = 1
			if (Debugger.Poll() != 0)
			{
				/* Process exited / session ended — drop Stop back to Debug/Run. */
				if (hadPid != 0)
				{
					if (Debugger.Pid() == 0)
						ClearDebugView()
				}
				Window.MarkDirty()
			}
			/* Async source-step: several insn slices per tick; RunTo waits via Poll. */
			if (Debugger.StepPending() != 0)
			{
				UInt_64 sn = 0
				While (Debugger.StepPending() != 0)
				{
					if (Debugger.IsRunning() != 0)
						Break
					Debugger.StepTick()
					++sn
					if (sn >= 64)
						Break
				}
				Window.MarkDirty()
			}
			if (Build.PollRun() != 0)
				Window.MarkDirty()
			/* Cont wait can clear pid on exit — refresh Stop→Debug without a click. */
			if (hadPid != 0)
			{
				if (Debugger.Pid() == 0)
				{
					ClearDebugView()
					Window.MarkDirty()
				}
			}
			SyncDebugLocation()

			UpdatePointerCursor()
			UInt_64 now = MonoMs()
			UInt_64 cur = Buffer.Cursor()
			UInt_64 findLen = FindBar.Cursor()
			UInt_64 findFocus = FindBar.FindFocused()
			UInt_64 replLen = FindBar.Cursor()
			UInt_64 replFocus = FindBar.ReplaceFocused()
			UInt_64 watchLen = WatchBar.Cursor()
			UInt_64 watchFocus = WatchBar.Focused()
			if (cur != g_blink_cursor)
			{
				g_blink_cursor = cur
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			if (findFocus != 0)
			{
				if (findLen != g_blink_find_len)
				{
					g_blink_find_len = findLen
					g_caret_visible = 1
					g_blink_last_ms = now
				}
			}
			if (findFocus != g_blink_find_focus)
			{
				g_blink_find_focus = findFocus
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			if (replFocus != 0)
			{
				if (replLen != g_blink_repl_len)
				{
					g_blink_repl_len = replLen
					g_caret_visible = 1
					g_blink_last_ms = now
				}
			}
			if (replFocus != g_blink_repl_focus)
			{
				g_blink_repl_focus = replFocus
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			if (watchLen != g_blink_watch_len)
			{
				g_blink_watch_len = watchLen
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			if (watchFocus != g_blink_watch_focus)
			{
				g_blink_watch_focus = watchFocus
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			UInt_64 szLen = WatchSizeBar.Cursor()
			UInt_64 szFocus = WatchSizeBar.Focused()
			if (szFocus != 0)
			{
				if (szLen != g_blink_sz_len)
				{
					g_blink_sz_len = szLen
					g_caret_visible = 1
					g_blink_last_ms = now
				}
			}
			if (szFocus != g_blink_sz_focus)
			{
				g_blink_sz_focus = szFocus
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			if (g_blink_last_ms == 0)
				g_blink_last_ms = now
			UInt_64 elapsed = now - g_blink_last_ms
			if (elapsed >= CARET_BLINK_MS)
			{
				g_blink_last_ms = now
				if (g_caret_visible != 0)
					g_caret_visible = 0
				else
					g_caret_visible = 1
				Window.MarkDirty()
			}
			Return
		}

		Void DrawMenuBar()
		{
			UInt_64 w = Window.Width()
			UInt_64 mh = MENU_H
			UInt_64 idleBtn = COL_BTN
			UInt_64 hoverBtn = COL_CHROME
			UInt_64 pressBtn = COL_TAB_IDLE
			UInt_64 idleBuild = COL_ACCENT
			UInt_64 hoverBuild = 4281558332
			UInt_64 pressBuild = 4278199612
			UInt_64 idleRun = COL_RUN
			UInt_64 hoverRun = 4283088962
			UInt_64 pressRun = 4279776020
			UInt_64 ty = TextY(0, mh)
			/* Chips fill most of the menu strip (leave 4px top/bottom). */
			UInt_64 btnH = mh - 8
			UInt_64 btnY = 4

			Draw.FillRect(0, 0, w, mh, COL_MENU)
			Draw.HLine(0, mh - 1, w, COL_BORDER)

			/* Highlight open menu title. */
			if (g_menu != 0)
			{
				UInt_64 hx = MenuLabelX(g_menu)
				UInt_64 hw = MenuLabelW(g_menu)
				Draw.FillRect(hx, 2, hw, mh - 4, COL_BTN)
			}

			Draw.SetBrush(COL_TEXT)
			UInt_64 id = 1
			While (id <= MENU_COUNT)
			{
				UInt_64 lx = MenuLabelX(id)
				Draw.DrawText(lx + ACTION_PAD_X, ty, MenuLabelText(id))
				++id
			}

			UInt_64 faceArch = BtnFace(4, idleBtn, hoverBtn, pressBtn)
			UInt_64 faceTgt = BtnFace(5, idleBtn, hoverBtn, pressBtn)
			UInt_64 faceMode = BtnFace(9, idleBtn, hoverBtn, pressBtn)
			if (g_tb_dd == 1)
				faceArch = COL_BTN
			if (g_tb_dd == 2)
				faceTgt = COL_BTN
			if (g_tb_dd == 4)
				faceMode = COL_BTN
			UInt_64 ax = ToolArchX()
			UInt_64 aw = ToolArchW()
			UInt_64 tx = ToolTgtX()
			UInt_64 tw = ToolTgtW()
			UInt_64 mox = ToolModeX()
			UInt_64 mow = ToolModeW()
			UInt_64 bx = ToolBuildX()
			UInt_64 bw = ToolBuildW()
			UInt_64 lx = ToolLaunchX()
			UInt_64 lmw = ToolLaunchMainW()
			UInt_64 ldx = ToolLaunchDropX()
			UInt_64 ldw = ToolLaunchDropW()
			UInt_64 idleLaunch = idleRun
			UInt_64 hoverLaunch = hoverRun
			UInt_64 pressLaunch = pressRun
			if (LaunchActive() != 0)
			{
				idleLaunch = COL_EXIT_BAD
				hoverLaunch = 4294901760
				pressLaunch = 4289339904
			}
			elif (g_run_mode != 0)
			{
				idleLaunch = COL_DEBUG
				hoverLaunch = 4281558332
				pressLaunch = 4278199612
			}
			UInt_64 faceMain = BtnFace(7, idleLaunch, hoverLaunch, pressLaunch)
			UInt_64 faceDrop = BtnFace(8, idleLaunch, hoverLaunch, pressLaunch)
			if (g_tb_dd == 3)
				faceDrop = pressLaunch
			Draw.FillRect(ax, btnY, aw, btnH, faceArch)
			Draw.FillRect(tx, btnY, tw, btnH, faceTgt)
			Draw.FillRect(mox, btnY, mow, btnH, faceMode)
			Draw.FillRect(bx, btnY, bw, btnH, BtnFace(6, idleBuild, hoverBuild, pressBuild))
			Draw.FillRect(lx, btnY, lmw, btnH, faceMain)
			/* Hide launch chevron while a session is active (button is Stop). */
			if (LaunchActive() == 0)
			{
				Draw.FillRect(ldx, btnY, ldw, btnH, faceDrop)
				Draw.VLine(ldx, btnY + 3, btnH - 6, COL_BORDER)
			}
			Return
		}

		Void DrawMenuButtons()
		{
			UInt_64 white = 4294967295
			UInt_64 mh = MENU_H
			UInt_64 btnH = mh - 8
			UInt_64 btnY = 4
			UInt_64 y = TextY(btnY, btnH)
			UInt_64 ap = ACTION_PAD_X
			Draw.SetBrush(white)
			UInt_64 ax = ToolArchX()
			UInt_64 aw = ToolArchW()
			Draw.DrawText(ax + ap, y, Build.Arch())
			Draw.DrawText(ax + aw - ap - CHAR_W, y, g_tb_chev)
			UInt_64 tx = ToolTgtX()
			UInt_64 tw = ToolTgtW()
			Draw.DrawText(tx + ap, y, Build.Target())
			Draw.DrawText(tx + tw - ap - CHAR_W, y, g_tb_chev)
			UInt_64 mox = ToolModeX()
			UInt_64 mow = ToolModeW()
			Draw.DrawText(mox + ap, y, Build.Mode())
			Draw.DrawText(mox + mow - ap - CHAR_W, y, g_tb_chev)
			UInt_64 bx = ToolBuildX()
			UInt_64 lx = ToolLaunchX()
			UInt_64 ldx = ToolLaunchDropX()
			UInt_64 ldw = ToolLaunchDropW()
			Draw.DrawText(bx + ap, y, g_tb_build)
			Draw.DrawText(lx + ap, y, LaunchLabel())
			if (LaunchActive() == 0)
				Draw.DrawText(ldx + (ldw - CHAR_W) / 2, y, g_tb_chev)
			Return
		}

		UInt_64 HitResizeEdge(UInt_64 mx, UInt_64 my)
		{
			UInt_64 w = Window.Width()
			UInt_64 h = Window.Height()
			UInt_64 e = 6
			UInt_64 none = 0
			UInt_64 topE = 1
			UInt_64 bottomE = 2
			UInt_64 leftE = 4
			UInt_64 topLeft = 5
			UInt_64 bottomLeft = 6
			UInt_64 rightE = 8
			UInt_64 topRight = 9
			UInt_64 bottomRight = 10
			UInt_64 left = 0
			UInt_64 right = 0
			UInt_64 top = 0
			UInt_64 bottom = 0
			/* Menu / tool strip owns the titlebar; only true edges resize. */
			UInt_64 chromeX = WinBtnMinX() - WIN_PAD
			if (my < MENU_H)
			{
				if (mx >= chromeX)
					Return none
				/* Left/right edge only — never treat titlebar content as top-resize. */
				if (mx < e)
					Return leftE
				if (mx + e >= w)
					Return rightE
				Return none
			}
			if (mx < e)
				left = 1
			if (mx + e >= w)
				right = 1
			if (my < e)
				top = 1
			if (my + e >= h)
				bottom = 1
			if (top != 0)
			{
				if (left != 0)
					Return topLeft
				if (right != 0)
					Return topRight
				Return topE
			}
			if (bottom != 0)
			{
				if (left != 0)
					Return bottomLeft
				if (right != 0)
					Return bottomRight
				Return bottomE
			}
			if (left != 0)
				Return leftE
			if (right != 0)
				Return rightE
			Return none
		}

		Void DrawTabs()
		{
			UInt_64 w = Window.Width()
			UInt_64 ty = MENU_H
			UInt_64 th = TAB_H
			UInt_64 colIdle = COL_TAB_IDLE
			UInt_64 colHover = COL_BTN
			UInt_64 colPress = COL_MENU
			UInt_64 colActive = COL_TAB_ACTIVE
			UInt_64 colAccent = COL_ACCENT
			UInt_64 colWhite = COL_WHITE
			UInt_64 colMuted = COL_MUTED
			UInt_64 colClose = COL_CLOSE
			UInt_64 textY = TextY(ty, th)
			UInt_64 active = g_active_tab
			UInt_64 mx = Window.MouseX()
			UInt_64 my = Window.MouseY()

			Draw.FillRect(0, ty, w, th, COL_TABBAR)
			UInt_64 borderY = ty + th - 1
			Draw.HLine(0, borderY, w, COL_BORDER)

			UInt_64 accentY = ty + th - 2
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				UInt_64 x0 = TabXAt(i)
				UInt_64 tabW = TabWAt(i)
				if (x0 >= w)
					Break
				UInt_64 face = colIdle
				if (active == i)
					face = colActive
				else
					face = BtnFace(10 + i, colIdle, colHover, colPress)
				Draw.FillRect(x0, ty, tabW, th - 1, face)
				if (active == i)
					Draw.FillRect(x0, accentY, tabW, 2, colAccent)
				if (active == i)
					Draw.SetBrush(colWhite)
				else
					Draw.SetBrush(colMuted)
				Draw.DrawText(x0 + TAB_PAD_X, textY, TabTitle(i))

				/* Close affordance on the right. */
				UInt_64 cx = TabCloseX(i)
				UInt_64 closeHot = HitTabClose(mx, my, i)
				if (closeHot != 0)
				{
					UInt_64 inset = 4
					UInt_64 ch = th - inset * 2
					if (Window.MouseButtons() != 0)
						Draw.FillRect(cx, ty + inset, TAB_CLOSE_W, ch, colClose)
					else
						Draw.FillRect(cx, ty + inset, TAB_CLOSE_W, ch, colHover)
					Draw.SetBrush(colWhite)
				}
				else
					Draw.SetBrush(colMuted)
				UInt_64 xx = cx + (TAB_CLOSE_W - CHAR_W) / 2
				Draw.DrawText(xx, textY, g_tab_x)
				++i
			}
			Return
		}

		Void DrawExplorerAddFace(UInt_64 x0, UInt_64 iy, UInt_64 rowH, UInt_64 btnX, UInt_64 hotId, UInt_64 addId)
		{
			UInt_64 face = COL_BTN
			if (hotId == addId)
			{
				if (Window.MouseButtons() != 0)
					face = COL_DD_PRESS
				else
					face = COL_EX_HOVER
			}
			UInt_64 inset = 4
			UInt_64 bh = rowH - inset * 2
			if (bh < 12)
				bh = 12
			Draw.FillRect(x0 + btnX, iy + inset, EX_ADD_W, bh, face)
			Return
		}

		/* New-file chip — document with a plus. */
		Void DrawExplorerAdd(UInt_64 x0, UInt_64 iy, UInt_64 rowH, UInt_64 fileX, UInt_64 addId)
		{
			DrawExplorerAddFace(x0, iy, rowH, fileX, g_ex_add_hot, addId)
			UInt_64 inset = 4
			UInt_64 bh = rowH - inset * 2
			if (bh < 12)
				bh = 12
			UInt_64 bx = x0 + fileX
			UInt_64 by = iy + inset
			UInt_64 icon = COL_WHITE
			UInt_64 pageW = EX_ADD_W - 6
			UInt_64 pageH = bh - 8
			UInt_64 px = bx + 3
			UInt_64 py = by + 4
			UInt_64 fold = 4
			/* Page body */
			Draw.FillRect(px, py, pageW, pageH, icon)
			/* Folded top-right corner (cut with button face). */
			UInt_64 face = COL_BTN
			if (g_ex_add_hot == addId)
			{
				if (Window.MouseButtons() != 0)
					face = COL_DD_PRESS
				else
					face = COL_EX_HOVER
			}
			Draw.FillRect(px + pageW - fold, py, fold, fold, face)
			Draw.FillRect(px + pageW - fold, py + fold - 1, fold, 1, icon)
			Draw.FillRect(px + pageW - fold, py, 1, fold, icon)
			/* Plus cut from the page. */
			UInt_64 plus = face
			UInt_64 cx = bx + EX_ADD_W / 2
			UInt_64 cy = by + bh / 2 + 1
			Draw.FillRect(cx - 3, cy - 1, 7, 2, plus)
			Draw.FillRect(cx - 1, cy - 3, 2, 7, plus)
			Return
		}

		/* Folder body with a plus — sits left of the file "+" chip. */
		Void DrawExplorerAddFolder(UInt_64 x0, UInt_64 iy, UInt_64 rowH, UInt_64 folderX, UInt_64 addId)
		{
			DrawExplorerAddFace(x0, iy, rowH, folderX, g_ex_folder_hot, addId)
			UInt_64 inset = 4
			UInt_64 bh = rowH - inset * 2
			if (bh < 12)
				bh = 12
			UInt_64 bx = x0 + folderX
			UInt_64 by = iy + inset
			UInt_64 icon = COL_WHITE
			/* Tab */
			Draw.FillRect(bx + 3, by + 4, 7, 2, icon)
			/* Body */
			Draw.FillRect(bx + 3, by + 6, EX_ADD_W - 6, bh - 10, icon)
			/* Plus cut from the folder face. */
			UInt_64 plus = COL_BTN
			if (g_ex_folder_hot == addId)
			{
				if (Window.MouseButtons() != 0)
					plus = COL_DD_PRESS
				else
					plus = COL_EX_HOVER
			}
			UInt_64 cx = bx + EX_ADD_W / 2
			UInt_64 cy = by + bh / 2 + 1
			Draw.FillRect(cx - 3, cy - 1, 7, 2, plus)
			Draw.FillRect(cx - 1, cy - 3, 2, 7, plus)
			Return
		}

		Void DrawExplorerAddPair(UInt_64 x0, UInt_64 iy, UInt_64 rowH, UInt_64 folderX, UInt_64 fileX, UInt_64 addId)
		{
			DrawExplorerAddFolder(x0, iy, rowH, folderX, addId)
			DrawExplorerAdd(x0, iy, rowH, fileX, addId)
			Return
		}

		Void DrawExplorer(UInt_64 x0, UInt_64 y0, UInt_64 y1)
		{
			EnsureExplorer()
			UInt_64 ew = ExplorerWidth()
			UInt_64 colGutter = COL_GUTTER
			UInt_64 colBorder = COL_BORDER
			UInt_64 colText = COL_TEXT
			UInt_64 colMuted = COL_MUTED
			UInt_64 colAccent = COL_ACCENT
			UInt_64 colMenu = COL_MENU
			UInt_64 pad = PAD
			UInt_64 rowH = ROW_H
			if (y1 <= y0)
				Return
			UInt_64 h = y1 - y0

			UInt_64 gripW = EX_SPLIT_W
			if (gripW > ew)
				gripW = ew
			UInt_64 contentW = ew - gripW
			Draw.FillRect(x0, y0, contentW, h, colGutter)

			UInt_64 headerH = FONT_H + 8
			Draw.FillRect(x0, y0, contentW, headerH, colMenu)
			Draw.SetBrush(colMuted)
			UInt_64 titleY = TextY(y0, headerH)
			UInt_64 titleX = x0 + pad
			Draw.DrawText(titleX, titleY, g_ex_title)

			/* Root label sits in one ROW_H band (TextY-centered like file rows). */
			UInt_64 rootY = y0 + headerH + 6
			UInt_64 folderX = ExplorerAddX(ew)
			UInt_64 fileX = ExplorerFileAddX(ew)
			g_ex_root_y = rootY
			g_ex_add_x = folderX
			g_ex_file_x = fileX
			Draw.SetBrush(colAccent)
			Draw.DrawText(titleX, TextY(rootY, rowH), ExplorerRootLabel())
			if (Project.Loaded() != 0)
				DrawExplorerAddPair(x0, rootY, rowH, folderX, fileX, EX_ADD_ROOT)

			UInt_64 listY = rootY + rowH
			g_ex_list_y = listY
			g_ex_list_bot = y1
			g_ex_row_h = rowH
			g_ex_x1 = x0 + ew
			UInt_64 exN = ExplorerCount()
			For (UInt_64 row = 0; row < exN; ++row)
			{
				UInt_64 iy = listY + row * rowH
				if (iy + rowH > y1)
					Break
				UInt_64 face = 0
				if (g_ex_hot == row)
				{
					if (Window.MouseButtons() != 0)
						face = COL_DD_PRESS
					else
						face = COL_EX_HOVER
				}
				elif (g_ex_sel == row)
					face = COL_DD_HOVER
				/* Keep row chrome out of the resize grip. */
				if (face != 0)
					Draw.FillRect(x0, iy, contentW, rowH, face)
				UInt_64 ty = TextY(iy, rowH)
				UInt_64 depth = ExplorerDepth(row)
				UInt_64 textX = titleX + (depth + 1) * CHAR_W * 2
				if (ExplorerIsDir(row) != 0)
					Draw.SetBrush(colAccent)
				elif (face != 0)
					Draw.SetBrush(COL_WHITE)
				else
					Draw.SetBrush(colText)
				Draw.DrawText(textX, ty, ExplorerLabel(row))
				if (ExplorerIsDir(row) != 0)
					DrawExplorerAddPair(x0, iy, rowH, folderX, fileX, row)
			}

			/* Grip last so row hover/selection never covers it. */
			UInt_64 gripX = x0 + contentW
			UInt_64 gripCol = colBorder
			if (g_ex_drag != 0)
				gripCol = colAccent
			elif (g_ex_split_hot != 0)
				gripCol = COL_SB_THUMB_HI
			Draw.FillRect(gripX, y0, gripW, h, gripCol)
			if (gripW >= 3)
			{
				UInt_64 nubW = 2
				UInt_64 nubH = 18
				if (nubH > h)
					nubH = h
				UInt_64 nubX = gripX + (gripW - nubW) / 2
				UInt_64 nubY = y0 + (h - nubH) / 2
				Draw.FillRect(nubX, nubY, nubW, nubH, COL_WHITE)
			}
			Return
		}

		/* Track = editor text box; leave ≥1px travel whenever content can scroll. */
		UInt_64, UInt_64 SbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 lines = Buffer.LineCount()
			UInt_64 view = Buffer.ViewLines()
			UInt_64 maxSy = Buffer.MaxVScroll()
			UInt_64 th = trackH
			if (lines != 0)
				th = (trackH * view) / lines
			if (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			if (th > trackH)
				th = trackH
			if (maxSy != 0)
			{
				if (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			if (maxSy != 0)
			{
				UInt_64 range = trackH - th
				ty = trackY0 + (range * Buffer.Scroll()) / maxSy
			}
			Return ty, th
		}

		UInt_64, UInt_64 SbHorizThumb(UInt_64 trackX0, UInt_64 trackW)
		{
			UInt_64 cols = Buffer.MaxCols()
			UInt_64 view = Buffer.ViewCols()
			UInt_64 maxSx = Buffer.MaxHScroll()
			UInt_64 tw = trackW
			if (cols != 0)
				tw = (trackW * view) / cols
			if (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			if (tw > trackW)
				tw = trackW
			if (maxSx != 0)
			{
				if (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			if (maxSx != 0)
			{
				UInt_64 range = trackW - tw
				tx = trackX0 + (range * Buffer.HScroll()) / maxSx
			}
			Return tx, tw
		}

		Void ScrollFromVertThumb(UInt_64 my)
		{
			UInt_64 trackY0 = g_ed_y0
			UInt_64 trackH = 1
			if (g_ed_text_b > g_ed_y0)
				trackH = g_ed_text_b - g_ed_y0
			UInt_64 thy, thh = SbVertThumb(trackY0, trackH)
			UInt_64 maxSy = Buffer.MaxVScroll()
			UInt_64 range = 0
			if (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			if (my > g_sb_grab + trackY0)
				rel = my - g_sb_grab - trackY0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSy != 0)
					next = (rel * maxSy) / range
			}
			if (next > maxSy)
				next = maxSy
			UInt_64 prev = Buffer.Scroll()
			if (next == prev)
				Return
			Buffer.SetScroll(next)
			Window.MarkDirty()
			Return
		}

		Void ScrollFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_ed_x0
			UInt_64 trackW = 1
			if (g_ed_text_r > g_ed_x0)
				trackW = g_ed_text_r - g_ed_x0
			UInt_64 thx, thw = SbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = Buffer.MaxHScroll()
			UInt_64 range = 0
			if (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			if (mx > g_sb_grab + trackX0)
				rel = mx - g_sb_grab - trackX0
			if (rel > range)
				rel = range
			UInt_64 next = 0
			if (range != 0)
			{
				if (maxSx != 0)
					next = (rel * maxSx) / range
			}
			if (next > maxSx)
				next = maxSx
			UInt_64 prev = Buffer.HScroll()
			if (next == prev)
				Return
			Buffer.SetHScroll(next)
			Window.MarkDirty()
			Return
		}

		/* Filled disc — 2×2 subpixel coverage. */
		Void DrawBpDisc(UInt_64 cx, UInt_64 cy, UInt_64 r, UInt_64 color)
		{
			UInt_64 lim2 = r * 2
			lim2 = lim2 * lim2
			UInt_64 dy = 0
			While (dy <= r)
			{
				UInt_64 dx = 0
				While (dx <= r)
				{
					UInt_64 hits = 0
					UInt_64 sy = 0
					While (sy < 2)
					{
						UInt_64 sx = 0
						While (sx < 2)
						{
							UInt_64 fx = dx * 2 + sx
							UInt_64 fy = dy * 2 + sy
							if (fx * fx + fy * fy <= lim2)
								hits = hits + 1
							++sx
						}
						++sy
					}
					if (hits >= 2)
					{
						Draw.FillRect(cx + dx, cy + dy, 1, 1, color)
						if (dx != 0)
							Draw.FillRect(cx - dx, cy + dy, 1, 1, color)
						if (dy != 0)
						{
							Draw.FillRect(cx + dx, cy - dy, 1, 1, color)
							if (dx != 0)
								Draw.FillRect(cx - dx, cy - dy, 1, 1, color)
						}
					}
					++dx
				}
				++dy
			}
			Return
		}

		Void DrawBpMarker(UInt_64 cx, UInt_64 cy, UInt_64 color)
		{
			DrawBpDisc(cx, cy, BP_R, color)
			Return
		}

		/* Line under pointer in the gutter (BP + line nums), or 0. */
		UInt_64 HitBpLine(UInt_64 mx, UInt_64 my)
		{
			if (mx < g_ed_x0)
				Return 0
			/* Whole gutter toggles — easier than a thin BP-only strip. */
			if (mx >= g_ed_x0 + GUTTER_W)
				Return 0
			if (my < g_ed_text_y)
				Return 0
			if (my >= g_ed_text_b)
				Return 0
			UInt_64 rel = my - g_ed_text_y
			UInt_64 row = rel / g_ed_line_h
			if (row >= g_ed_max_lines)
				Return 0
			UInt_64 line = Buffer.Scroll() + row + 1
			UInt_64 docs = Buffer.LineCount()
			if (line > docs)
				Return 0
			Return line
		}

		/* Column index in a find/replace/watch field from pointer x. */
		UInt_64 FieldPosAt(UInt_64 which, UInt_64 mx)
		{
			UInt_64 x0 = 0
			UInt_64 len = 0
			if (which == 1)
			{
				x0 = g_find_in_x0 + 8
				len = FindBar.Len()
			}
			elif (which == 2)
			{
				x0 = g_repl_in_x0 + 8
				len = FindBar.ReplaceLen()
			}
			elif (which == 3)
			{
				x0 = g_dbg_watch_in_x0 + 2
				len = WatchBar.Len()
			}
			UInt_64 col = 0
			if (mx > x0)
			{
				UInt_64 rel = mx - x0
				col = (rel + CHAR_W / 2) / CHAR_W
			}
			if (col > len)
				col = len
			Return col
		}

		/* Selection wash inside a single-line text field. */
		Void DrawFieldSel(UInt_64 hintX, UInt_64 hintY, UInt_64 a, UInt_64 b)
		{
			if (a == b)
				Return
			UInt_64 lo = a
			UInt_64 hi = b
			if (a > b)
			{
				lo = b
				hi = a
			}
			UInt_64 x0 = hintX + lo * CHAR_W
			UInt_64 w = (hi - lo) * CHAR_W
			if (w == 0)
				Return
			Draw.FillRect(x0, hintY, w, FONT_H, COL_SEL)
			Return
		}

		/* Byte offset in the buffer for an editor pointer position. */
		UInt_64 EditorPosAt(UInt_64 mx, UInt_64 my)
		{
			UInt_64 textX = g_ed_text_x
			UInt_64 textY0 = g_ed_text_y
			UInt_64 lineH = g_ed_line_h
			UInt_64 charW = g_ed_char_w
			UInt_64 maxLines = g_ed_max_lines
			if (maxLines == 0)
				maxLines = 1
			if (lineH == 0)
				lineH = LINE_H
			if (charW == 0)
				charW = CHAR_W
			UInt_64 relY = 0
			if (my > textY0)
				relY = my - textY0
			UInt_64 lineInView = relY / lineH
			if (lineInView >= maxLines)
				lineInView = maxLines - 1
			UInt_64 lineNo = Buffer.Scroll() + lineInView + 1
			UInt_64 docs = Buffer.LineCount()
			if (lineNo > docs)
				lineNo = docs
			if (lineNo == 0)
				lineNo = 1
			UInt_64 col = Buffer.HScroll()
			if (mx >= textX)
			{
				UInt_64 relX = mx - textX
				col = col + (relX + charW / 2) / charW
			}
			UInt_64 off = Buffer.OffsetOfLine(lineNo)
			Return Buffer.PosAtCol(off, col)
		}

		/* Paint one [from, to) byte span on a visible line (clipped). */
		Void DrawSpanOnLine(UInt_64 ly, UInt_64 lineStart, UInt_64 lineEnd, UInt_64 from, UInt_64 to, UInt_64 col)
		{
			if (to <= lineStart)
				Return
			if (from >= lineEnd)
				Return
			if (from < lineStart)
				from = lineStart
			if (to > lineEnd)
				to = lineEnd
			if (to <= from)
				Return
			UInt_64 hscroll = Buffer.HScroll()
			UInt_64 tx = g_ed_text_x
			UInt_64 textR = g_ed_text_r
			UInt_64 lineH = g_ed_line_h
			UInt_64 charW = g_ed_char_w
			UInt_64 c0 = Buffer.ColAt(from)
			UInt_64 c1 = Buffer.ColAt(to)
			if (c1 <= c0)
				c1 = c0 + 1
			if (c1 <= hscroll)
				Return
			UInt_64 x0 = tx
			if (c0 >= hscroll)
				x0 = tx + (c0 - hscroll) * charW
			UInt_64 x1 = tx + (c1 - hscroll) * charW
			if (x0 < tx)
				x0 = tx
			if (x1 > textR)
				x1 = textR
			if (x1 <= x0)
				Return
			Draw.FillRect(x0, ly, x1 - x0, lineH, col)
			Return
		}

		/* All Find matches on one visible line (while Find bar is open). */
		Void DrawFindOnLine(UInt_64 ly, UInt_64 lineStart, UInt_64 lineEnd)
		{
			if (FindBar.IsOpen() == 0)
				Return
			Char_8 *needle = FindBar.Text()
			if (needle == 0)
				Return
			UInt_64 nlen = FindBar.Len()
			if (nlen == 0)
				Return
			UInt_64 caseSens = FindBar.CaseSensitive()
			UInt_64 bufLen = Buffer.Len()
			if (nlen > bufLen)
				Return
			UInt_64 i = lineStart
			While (i < lineEnd)
			{
				if (i + nlen > bufLen)
					Break
				if (Buffer.MatchAt(i, needle, nlen, caseSens) != 0)
				{
					DrawSpanOnLine(ly, lineStart, lineEnd, i, i + nlen, COL_FIND)
					i = i + nlen
					if (nlen == 0)
						Break
				}
				else
					++i
			}
			Return
		}

		/* Selection wash for one visible line [lineStart, lineEnd).
		   Uses g_ed_text_* / g_ed_line_h / g_ed_char_w from DrawEditor. */
		Void DrawSelOnLine(UInt_64 ly, UInt_64 lineStart, UInt_64 lineEnd)
		{
			if (Buffer.HasSel() == 0)
				Return
			UInt_64 ss = Buffer.SelStart()
			UInt_64 se = Buffer.SelEnd()
			if (se <= lineStart)
				Return
			if (ss >= lineEnd)
				Return
			UInt_64 from = lineStart
			UInt_64 to = lineEnd
			if (from < ss)
				from = ss
			if (to > se)
				to = se
			UInt_64 hscroll = Buffer.HScroll()
			UInt_64 tx = g_ed_text_x
			UInt_64 textR = g_ed_text_r
			UInt_64 lineH = g_ed_line_h
			UInt_64 charW = g_ed_char_w
			UInt_64 c0 = Buffer.ColAt(from)
			UInt_64 c1 = Buffer.ColAt(to)
			/* Multi-line: paint through the end of the view on lines that continue. */
			if (se > lineEnd)
			{
				UInt_64 span = hscroll + g_ed_view_cols + 2
				if (c1 < span)
					c1 = span
			}
			if (c1 <= c0)
				c1 = c0 + 1
			if (c1 <= hscroll)
				Return
			UInt_64 x0 = tx
			if (c0 >= hscroll)
				x0 = tx + (c0 - hscroll) * charW
			UInt_64 x1 = tx + (c1 - hscroll) * charW
			if (x0 < tx)
				x0 = tx
			if (x1 > textR)
				x1 = textR
			if (x1 <= x0)
				Return
			Draw.FillRect(x0, ly, x1 - x0, lineH, COL_SEL)
			Return
		}

		Void DrawEditor(UInt_64 x0, UInt_64 y0, UInt_64 y1)
		{
			UInt_64 w = Window.Width()
			UInt_64 colBg = COL_BG
			UInt_64 colGutter = COL_GUTTER
			UInt_64 colBorder = COL_BORDER
			UInt_64 colLine = COL_LINE
			UInt_64 colWhite = COL_WHITE
			UInt_64 gw = GUTTER_W
			UInt_64 pad = PAD
			UInt_64 lineH = LINE_H
			UInt_64 fontH = FONT_H
			UInt_64 charW = CHAR_W

			if (y1 <= y0)
				Return
			UInt_64 rh = y1 - y0
			UInt_64 rw = w - x0
			if (rw == 0)
				Return

			/* Frame right leaves grip + optional debug panel. */
			UInt_64 dbgW = DebugPanelW()
			UInt_64 frameR = w - dbgW
			if (frameR > SB_EDGE)
				frameR = frameR - SB_EDGE
			if (frameR <= x0)
				Return
			rw = frameR - x0
			rh = y1 - y0

			/* No open tabs — blank pane (no gutter numbers, caret, or phantom line). */
			if (g_tab_count == 0)
			{
				g_sb_vert = 0
				g_sb_horiz = 0
				Draw.FillRect(x0, y0, rw, rh, colBg)
				g_ed_x0 = x0
				g_ed_y0 = y0
				g_ed_y1 = y1
				g_ed_text_x = x0 + pad
				g_ed_text_y = y0 + pad
				g_ed_text_r = frameR
				g_ed_text_b = y1
				g_ed_line_h = lineH
				g_ed_char_w = charW
				g_ed_max_lines = 0
				g_ed_view_cols = 0
				Return
			}

			UInt_64 docLines = Buffer.LineCount()
			UInt_64 docCols = Buffer.MaxCols()
			g_sb_vert = 0
			g_sb_horiz = 0
			UInt_64 maxLines = 1
			UInt_64 viewCols = 1
			UInt_64 pass = 0
			While (pass < 3)
			{
				UInt_64 sbV = 0
				UInt_64 sbH = 0
				if (g_sb_vert != 0)
					sbV = SB_THICK
				if (g_sb_horiz != 0)
					sbH = SB_THICK
				UInt_64 textR = frameR - sbV
				UInt_64 textB = y1 - sbH
				UInt_64 tx = x0 + gw + pad
				UInt_64 viewH = 0
				if (textB > y0 + pad)
					viewH = textB - y0 - pad
				maxLines = 1
				if (viewH >= lineH)
					maxLines = viewH / lineH
				viewCols = 1
				if (textR > tx)
					viewCols = (textR - tx) / charW
				if (viewCols == 0)
					viewCols = 1
				UInt_64 nv = 0
				UInt_64 nh = 0
				if (docLines > maxLines)
					nv = 1
				if (docCols > viewCols)
					nh = 1
				if (nv == g_sb_vert)
				{
					if (nh == g_sb_horiz)
						Break
				}
				g_sb_vert = nv
				g_sb_horiz = nh
				++pass
			}

			UInt_64 sbV = 0
			UInt_64 sbH = 0
			if (g_sb_vert != 0)
				sbV = SB_THICK
			if (g_sb_horiz != 0)
				sbH = SB_THICK
			UInt_64 textR = frameR - sbV
			UInt_64 textB = y1 - sbH
			UInt_64 tx = x0 + gw + pad
			UInt_64 ly0 = y0 + pad
			/* Line numbers sit after the breakpoint column. */
			UInt_64 nx = x0 + BP_COL_W + 2
			UInt_64 bpCx = x0 + BP_COL_W / 2
			UInt_64 viewH = 0
			if (textB > y0 + pad)
				viewH = textB - y0 - pad
			maxLines = 1
			if (viewH >= lineH)
				maxLines = viewH / lineH
			viewCols = 1
			if (textR > tx)
				viewCols = (textR - tx) / charW
			if (viewCols == 0)
				viewCols = 1

			Draw.FillRect(x0, y0, rw, rh, colBg)
			Draw.FillRect(x0, y0, gw, rh, colGutter)
			UInt_64 gutterEdge = x0 + gw - 1
			Draw.VLine(gutterEdge, y0, rh, colBorder)

			/* Publish layout for click/wheel; do not chase caret here. */
			g_ed_x0 = x0
			g_ed_y0 = y0
			g_ed_y1 = y1
			g_ed_text_x = tx
			g_ed_text_y = ly0
			g_ed_text_r = textR
			g_ed_text_b = textB
			g_ed_line_h = lineH
			g_ed_char_w = charW
			g_ed_max_lines = maxLines
			g_ed_view_cols = viewCols
			Buffer.SetViewLines(maxLines)
			Buffer.SetViewCols(viewCols)
			Buffer.ClampScroll()

			UInt_64 hscroll = Buffer.HScroll()
			UInt_64 curLine = Buffer.CursorLine()
			UInt_64 scroll = Buffer.Scroll()
			UInt_64 off = 0
			UInt_64 lineNo = 1
			g_hl_block = 0
			While (lineNo <= scroll)
			{
				off = Buffer.CopyLine(off, g_linebuf, 256)
				if (off == 18446744073709551615)
					Break
				HlFeedBlock(g_linebuf)
				++lineNo
			}

			UInt_64 drawOrigin = tx
			if (hscroll != 0)
				drawOrigin = tx - hscroll * charW
			Draw.SetClip(tx, y0, textR, textB)

			UInt_64 drawn = 0
			UInt_64 ly = ly0
			UInt_64 caretX = tx
			UInt_64 caretY = ly0
			UInt_64 caretOn = 0
			UInt_64 caretCol = Buffer.ColAt(Buffer.Cursor())
			Char_8 *path = Buffer.Path()
			UInt_64 bufLen = Buffer.Len()
			/* Stop line tracks PC: Loc/Stop first, BP hit only as fallback. */
			UInt_64 dbgLine = 0
			UInt_64 dbgOn = 0
			if (Debugger.IsStopped() != 0)
			{
				if (Debugger.LocOk() != 0)
					dbgLine = Debugger.LocLine()
				if (dbgLine == 0)
				{
					if (Debugger.StopOn() != 0)
						dbgLine = Debugger.StopLine()
				}
				if (dbgLine == 0)
				{
					if (g_dbg_view_on != 0)
						dbgLine = g_dbg_view_line
				}
				if (dbgLine == 0)
				{
					UInt_64 bi = Debugger.HitBp()
					if (bi < 64)
						dbgLine = Breakpoints.LineAt(bi)
				}
				if (dbgLine != 0)
					dbgOn = 1
			}
			While (drawn < maxLines)
			{
				UInt_64 blankTrail = 0
				if (off >= bufLen)
				{
					/* Empty document → one blank row. Trailing \n → one real empty line.
					   Otherwise stop (no phantom row after a non-newline EOF). */
					if (bufLen == 0)
					{
						if (drawn != 0)
							Break
						blankTrail = 1
					}
					elif (Buffer.EndsWithNewline() != 0)
					{
						if (drawn == 0)
							Break
						blankTrail = 1
					}
					else
						Break
				}
				UInt_64 next = 18446744073709551615
				if (blankTrail == 0)
				{
					next = Buffer.CopyLine(off, g_linebuf, 256)
					if (next == 18446744073709551615)
					{
						if (drawn != 0)
							Break
						g_linebuf[0] = 0
					}
				}
				else
					g_linebuf[0] = 0
				Draw.ClearClip()
				UInt_64 isDbg = 0
				if (dbgOn != 0)
				{
					if (lineNo == dbgLine)
						isDbg = 1
				}
				if (isDbg != 0)
				{
					UInt_64 rowW = textR - x0
					if (rowW == 0)
						rowW = 1
					Draw.FillRect(x0, ly, rowW, lineH, COL_DBG_LINE)
				}
				if (Breakpoints.Has(path, lineNo) != 0)
				{
					UInt_64 cy = ly + fontH / 2
					DrawBpMarker(bpCx, cy, COL_BP)
				}
				if (isDbg != 0)
					Draw.SetBrush(COL_DBG_MARK)
				else
					Draw.SetBrush(colLine)
				Char_8 num[4]
				UInt_64 n = lineNo
				num[0] = 48 + ((n / 100) % 10)
				num[1] = 48 + ((n / 10) % 10)
				num[2] = 48 + (n % 10)
				num[3] = 0
				Draw.DrawText(nx, ly, num)
				Draw.SetClip(tx, y0, textR, textB)

				UInt_64 lineEnd = bufLen
				if (blankTrail == 0)
				{
					if (next != 18446744073709551615)
					{
						lineEnd = next
						if (lineEnd > off)
						{
							/* Exclude the trailing newline from selection paint. */
							Char_8 *bp = (Char_8 *)Buffer.Data()
							UInt_64 prev = bp[lineEnd - 1]
							prev = prev & 255
							if (prev == 10)
								lineEnd = lineEnd - 1
						}
					}
					else
						lineEnd = bufLen
				}
				else
					lineEnd = off
				DrawFindOnLine(ly, off, lineEnd)
				DrawSelOnLine(ly, off, lineEnd)
				DrawHlLine(drawOrigin, ly, g_linebuf)
				/* Gutter-only mark — never paint over glyphs (that hid the code). */
				if (isDbg != 0)
				{
					Draw.ClearClip()
					Draw.FillRect(x0, ly, 4, lineH, COL_DBG_MARK)
					/* Smaller disc centered on the breakpoint. */
					UInt_64 markCy = ly + fontH / 2
					DrawBpDisc(bpCx, markCy, BP_DBG_R, COL_DBG_MARK)
					Draw.SetClip(tx, y0, textR, textB)
				}
				if (lineNo == curLine)
				{
					caretY = ly
					if (caretCol >= hscroll)
					{
						caretX = tx + (caretCol - hscroll) * charW
						caretOn = 1
					}
					elif (caretCol == 0)
					{
						/* Empty line / col 0 — still show caret at text origin. */
						caretX = tx
						caretOn = 1
					}
				}
				ly = ly + lineH
				++drawn
				++lineNo
				if (blankTrail != 0)
					Break
				if (next == 18446744073709551615)
					Break
				off = next
			}
			Draw.ClearClip()
			/* Only one caret: hide editor caret while Find / Watch owns focus. */
			if (caretOn != 0)
			{
				if (FindBar.Focused() == 0)
				{
					if (WatchBar.Focused() == 0)
					{
						if (WatchSizeBar.Focused() == 0)
						{
							if (g_caret_visible != 0)
							{
								/* Allow caret at column 0 (empty lines); only skip if fully left of text. */
								if (caretX + 2 > tx || caretX == tx)
								{
									if (caretX < textR)
										Draw.FillRect(caretX, caretY, 2, fontH, colWhite)
								}
							}
						}
					}
				}
			}

			/* Scrollbars — only the bars that are needed. */
			UInt_64 inset = 2
			if (g_sb_vert != 0)
			{
				UInt_64 trackY0 = y0
				UInt_64 trackH = textB - y0
				if (trackH == 0)
					trackH = 1
				Draw.FillRect(textR, y0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = SbVertThumb(trackY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				if (g_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				Draw.FillRect(textR + inset, thy, SB_THICK - inset * 2, thh, thumb)
			}
			if (g_sb_horiz != 0)
			{
				UInt_64 trackX0 = x0
				UInt_64 trackW = textR - x0
				if (g_sb_vert != 0)
					trackW = trackW + SB_THICK
				if (trackW == 0)
					trackW = 1
				Draw.FillRect(x0, textB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = SbHorizThumb(x0, textR - x0)
				UInt_64 thumb = COL_SB_THUMB
				if (g_sb_drag == 2)
					thumb = COL_SB_THUMB_HI
				Draw.FillRect(thx, textB + inset, thw, SB_THICK - inset * 2, thumb)
			}
			if (g_sb_vert != 0)
			{
				if (g_sb_horiz != 0)
					Draw.FillRect(textR, textB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}
			Return
		}

		Char_8 *ExeBaseName(Char_8 *path)
		{
			if (path == 0)
				Return path
			UInt_64 n = Libc.StrLen(path)
			UInt_64 i = 0
			UInt_64 cut = 0
			While (i < n)
			{
				UInt_64 ch = path[i]
				ch = ch & 255
				if (ch == 47)
					cut = i + 1
				++i
			}
			Return path + cut
		}

		UInt_64 BotTabBarH()
		{
			Return FONT_H + 6
		}

		Char_8 *BotTabLabel(UInt_64 id)
		{
			if (id == 0)
				Return g_pt_console
			if (id == 1)
				Return g_pt_build
			Return g_pt_debugger
		}

		UInt_64 BotTabOpen(UInt_64 id)
		{
			if (id == 0)
				Return g_bot_console
			if (id == 1)
				Return g_bot_build
			Return g_dbg_vis
		}

		UInt_64 BotTabW(UInt_64 id)
		{
			UInt_64 w = TextW(BotTabLabel(id))
			w = w + TAB_PAD_X
			w = w + TAB_PAD_X
			w = w + TAB_CLOSE_W
			w = w + 4
			Return w
		}

		UInt_64 BotTabX(UInt_64 id)
		{
			UInt_64 x = PAD + 4
			if (id == 0)
				Return x
			if (g_bot_console != 0)
			{
				x = x + BotTabW(0)
				x = x + TAB_GAP
			}
			if (id == 1)
				Return x
			if (g_bot_build != 0)
			{
				x = x + BotTabW(1)
				x = x + TAB_GAP
			}
			Return x
		}

		UInt_64 HitBotTab(UInt_64 mx, UInt_64 my)
		{
			if (BottomOpen() == 0)
				Return DD_NONE
			UInt_64 y0 = ConsoleTopY() + CONSOLE_SPLIT_H
			UInt_64 y1 = y0 + BotTabBarH()
			if (my < y0)
				Return DD_NONE
			if (my >= y1)
				Return DD_NONE
			UInt_64 id = 0
			While (id < 3)
			{
				if (BotTabOpen(id) != 0)
				{
					UInt_64 x0 = BotTabX(id)
					UInt_64 tw = BotTabW(id)
					if (mx >= x0)
					{
						if (mx < x0 + tw)
							Return id
					}
				}
				++id
			}
			Return DD_NONE
		}

		UInt_64 HitBotTabClose(UInt_64 mx, UInt_64 my)
		{
			UInt_64 id = HitBotTab(mx, my)
			if (id == DD_NONE)
				Return DD_NONE
			UInt_64 x0 = BotTabX(id)
			UInt_64 tw = BotTabW(id)
			UInt_64 cx0 = x0 + tw - TAB_PAD_X - TAB_CLOSE_W
			UInt_64 cx1 = x0 + tw - 4
			if (mx < cx0)
				Return DD_NONE
			if (mx >= cx1)
				Return DD_NONE
			Return id
		}

		UInt_64 HitConClear(UInt_64 mx, UInt_64 my)
		{
			if (g_bot_tab > 1)
				Return 0
			if (g_bot_tab == 0)
			{
				if (g_bot_console == 0)
					Return 0
			}
			elif (g_bot_build == 0)
				Return 0
			if (g_con_clr_w == 0)
				Return 0
			if (mx < g_con_clr_x0)
				Return 0
			if (mx >= g_con_clr_x0 + g_con_clr_w)
				Return 0
			if (my < g_con_clr_y0)
				Return 0
			if (my >= g_con_clr_y0 + g_con_clr_h)
				Return 0
			Return 1
		}

		Void DrawBotTabs(UInt_64 headerY, UInt_64 headerH)
		{
			UInt_64 w = Window.Width()
			Draw.FillRect(0, headerY, w, headerH, COL_MENU)
			Draw.FillRect(0, headerY, 3, headerH, COL_ACCENT)
			g_con_clr_x0 = 0
			g_con_clr_y0 = 0
			g_con_clr_w = 0
			g_con_clr_h = 0
			UInt_64 id = 0
			While (id < 3)
			{
				if (BotTabOpen(id) != 0)
				{
					UInt_64 x0 = BotTabX(id)
					UInt_64 tw = BotTabW(id)
					UInt_64 face = COL_TAB_IDLE
					if (g_bot_tab == id)
						face = COL_TAB_ACTIVE
					Draw.FillRect(x0, headerY + 2, tw, headerH - 2, face)
					UInt_64 ty = TextY(headerY, headerH)
					if (g_bot_tab == id)
						Draw.SetBrush(COL_WHITE)
					else
						Draw.SetBrush(COL_TEXT)
					Draw.DrawText(x0 + TAB_PAD_X, ty, BotTabLabel(id))
					UInt_64 cx = x0 + tw - TAB_PAD_X - TAB_CLOSE_W
					UInt_64 closeCol = COL_MUTED
					if (g_bot_close_hot == id)
						closeCol = COL_CLOSE
					Draw.SetBrush(closeCol)
					Draw.DrawText(cx + (TAB_CLOSE_W - CHAR_W) / 2, ty, g_tab_x)
				}
				++id
			}
			/* Clear + exit code when Console or Build is active. */
			if (g_bot_tab < 2)
			{
				UInt_64 panelOn = g_bot_console
				if (g_bot_tab == 1)
					panelOn = g_bot_build
				if (panelOn != 0)
				{
					UInt_64 clrW = 5 * CHAR_W + 8
					UInt_64 clrH = headerH - 6
					if (clrH < 16)
						clrH = headerH
					UInt_64 clrX = w - PAD - clrW
					UInt_64 clrY = headerY + (headerH - clrH) / 2
					g_con_clr_x0 = clrX
					g_con_clr_y0 = clrY
					g_con_clr_w = clrW
					g_con_clr_h = clrH
					UInt_64 clrFace = COL_BTN
					if (g_con_clr_hot != 0)
					{
						if (Window.MouseButtons() != 0)
							clrFace = COL_ACCENT
						else
							clrFace = COL_DD_HOVER
					}
					Draw.FillRect(clrX, clrY, clrW, clrH, clrFace)
					Draw.SetBrush(COL_WHITE)
					Draw.DrawText(clrX + 4, TextY(clrY, clrH), g_con_clr)
					if (Build.HasExit() != 0)
					{
						UInt_64 rc2 = Build.LastRc()
						rc2 = rc2 & 255
						Char_8 retlab[16]
						retlab[0] = 114
						retlab[1] = 101
						retlab[2] = 116
						retlab[3] = 117
						retlab[4] = 114
						retlab[5] = 110
						retlab[6] = 32
						UInt_64 rp = 7
						if (rc2 >= 100)
						{
							retlab[rp] = 48 + (rc2 / 100)
							++rp
						}
						if (rc2 >= 10)
						{
							retlab[rp] = 48 + ((rc2 / 10) % 10)
							++rp
						}
						retlab[rp] = 48 + (rc2 % 10)
						++rp
						retlab[rp] = 0
						UInt_64 tw = rp * CHAR_W
						UInt_64 rx = clrX - PAD - tw
						if (rc2 == 0)
							Draw.SetBrush(COL_EXIT_OK)
						else
							Draw.SetBrush(COL_EXIT_BAD)
						Draw.DrawText(rx, TextY(headerY, headerH), retlab)
					}
				}
			}
			Return
		}

		Void DrawConsoleBody(UInt_64 bodyTop, UInt_64 bodyBot, UInt_64 y1)
		{
			UInt_64 w = Window.Width()
			UInt_64 pad = PAD
			UInt_64 inputH = CONSOLE_INPUT_H
			UInt_64 colMuted = COL_MUTED
			UInt_64 colText = COL_TEXT
			UInt_64 colBorder = COL_BORDER
			UInt_64 colMenu = COL_MENU
			UInt_64 listX0 = 0
			UInt_64 listY0 = bodyTop
			UInt_64 fullR = w
			UInt_64 fullB = bodyBot
			g_con_rows = ConContentRows()
			g_con_max_w = ConContentMaxW()
			UInt_64 listR = fullR
			UInt_64 listB = fullB
			g_con_sb_v = 0
			g_con_sb_h = 0
			UInt_64 cpass = 0
			While (cpass < 3)
			{
				UInt_64 viewW = 1
				if (listR > listX0)
					viewW = listR - listX0
				UInt_64 viewH = 1
				if (listB > listY0)
					viewH = listB - listY0
				UInt_64 nv = 0
				UInt_64 nh = 0
				if (g_con_rows * LINE_H > viewH)
					nv = 1
				if (g_con_max_w > viewW)
					nh = 1
				UInt_64 nextR = fullR
				UInt_64 nextB = fullB
				if (nv != 0)
				{
					if (nextR > listX0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				if (nh != 0)
				{
					if (nextB > listY0 + SB_THICK)
						nextB = nextB - SB_THICK
				}
				if (nv == g_con_sb_v)
				{
					if (nh == g_con_sb_h)
					{
						if (nextR == listR)
						{
							if (nextB == listB)
								Break
						}
					}
				}
				g_con_sb_v = nv
				g_con_sb_h = nh
				listR = nextR
				listB = nextB
				++cpass
			}
			g_con_list_x0 = listX0
			g_con_list_y0 = listY0
			g_con_list_r = listR
			g_con_list_b = listB
			g_con_view_w = 1
			if (listR > listX0)
				g_con_view_w = listR - listX0
			g_con_view_rows = 1
			if (listB > listY0)
				g_con_view_rows = (listB - listY0) / LINE_H
			if (g_con_view_rows == 0)
				g_con_view_rows = 1
			ConApplyFollow()
			ClampConScroll()
			Draw.SetBrush(colText)
			Draw.SetClip(listX0, listY0, listR, listB)
			UInt_64 crow = g_con_vscroll
			UInt_64 cdrawn = 0
			While (cdrawn < g_con_view_rows)
			{
				if (crow >= g_con_rows)
					Break
				UInt_64 cry = listY0 + cdrawn * LINE_H
				UInt_64 cOrigin = listX0 + pad
				UInt_64 logLen = OutLog.Len()
				if (g_bot_tab == 1)
					logLen = BuildLog.Len()
				if (logLen == 0)
				{
					if (crow == 0)
					{
						Char_8 empty[] = "(no output yet)"
						Draw.SetBrush(colMuted)
						Draw.DrawTextHScroll(cOrigin, cry, empty, g_con_hscroll)
					}
				}
				else
				{
					Char_8 rowbuf[256]
					if (g_bot_tab == 1)
						BuildLog.CopyLine(crow, rowbuf, 256)
					else
						OutLog.CopyLine(crow, rowbuf, 256)
					Draw.SetBrush(colText)
					Draw.DrawTextHScroll(cOrigin, cry, rowbuf, g_con_hscroll)
				}
				++cdrawn
				++crow
			}
			Draw.ClearClip()
			UInt_64 cinset = 2
			if (g_con_sb_v != 0)
			{
				UInt_64 trackH = 1
				if (listB > listY0)
					trackH = listB - listY0
				Draw.FillRect(listR, listY0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = ConSbVertThumb(listY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				if (g_con_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				Draw.FillRect(listR + cinset, thy, SB_THICK - cinset * 2, thh, thumb)
			}
			if (g_con_sb_h != 0)
			{
				UInt_64 trackW = 1
				if (listR > listX0)
					trackW = listR - listX0
				if (g_con_sb_v != 0)
					trackW = trackW + SB_THICK
				Draw.FillRect(listX0, listB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = ConSbHorizThumb(listX0, listR - listX0)
				UInt_64 thumbH = COL_SB_THUMB
				if (g_con_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				Draw.FillRect(thx, listB + cinset, thw, SB_THICK - cinset * 2, thumbH)
			}
			if (g_con_sb_v != 0)
			{
				if (g_con_sb_h != 0)
					Draw.FillRect(listR, listB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}
			/* Build tab is log-only; Console keeps the run-status strip. */
			if (g_bot_tab == 0)
			{
				UInt_64 iy = y1 - inputH
				Draw.HLine(0, iy, w, colBorder)
				Draw.FillRect(0, iy + 1, w, inputH - 1, colMenu)
				UInt_64 promptY = TextY(iy, inputH)
				Draw.SetBrush(colMuted)
				if (Build.IsRunning() != 0)
				{
					Char_8 run[] = "  (capturing output)"
					Draw.DrawText(pad, promptY, run)
				}
				elif (Debugger.Pid() != 0)
				{
					Char_8 dbg[] = "  (debugging — see output above)"
					Draw.DrawText(pad, promptY, dbg)
				}
				else
				{
					Char_8 idle[] = "  (not running)"
					Draw.DrawText(pad, promptY, idle)
				}
			}
			Return
		}

		Void DrawConsole(UInt_64 y0, UInt_64 y1)
		{
			if (BottomOpen() == 0)
				Return
			UInt_64 w = Window.Width()
			UInt_64 colConsole = COL_CONSOLE
			UInt_64 colAccent = COL_ACCENT
			UInt_64 colBorder = COL_BORDER
			if (y1 <= y0)
				Return
			UInt_64 h = y1 - y0
			Draw.FillRect(0, y0, w, h, colConsole)

			/* Resize grip strip along the top edge. */
			UInt_64 gripH = CONSOLE_SPLIT_H
			if (gripH > h)
				gripH = h
			UInt_64 gripCol = colBorder
			if (g_con_drag != 0)
				gripCol = colAccent
			elif (g_con_split_hot != 0)
				gripCol = COL_SB_THUMB_HI
			Draw.FillRect(0, y0, w, gripH, gripCol)
			UInt_64 nubW = 36
			UInt_64 nubH = 2
			if (w > nubW + 8)
			{
				UInt_64 nubX = w - nubW
				nubX = nubX / 2
				UInt_64 nubY = y0 + (gripH - nubH) / 2
				Draw.FillRect(nubX, nubY, nubW, nubH, COL_MUTED)
			}

			UInt_64 headerH = BotTabBarH()
			UInt_64 headerY = y0 + gripH
			DrawBotTabs(headerY, headerH)

			UInt_64 bodyTop = headerY + headerH + 2
			g_con_sb_v = 0
			g_con_sb_h = 0
			g_con_list_x0 = 0
			g_con_list_y0 = 0
			g_con_list_r = 0
			g_con_list_b = 0
			if (g_bot_tab == 2)
			{
				if (g_dbg_vis != 0)
					DrawDebugContent(bodyTop, y1)
			}
			elif (g_bot_tab == 1)
			{
				if (g_bot_build != 0)
					DrawConsoleBody(bodyTop, y1, y1)
			}
			else
			{
				if (g_bot_console != 0)
				{
					UInt_64 inputH = CONSOLE_INPUT_H
					UInt_64 bodyBot = y1 - inputH
					if (bodyBot < bodyTop)
						bodyBot = bodyTop
					DrawConsoleBody(bodyTop, bodyBot, y1)
				}
			}
			Return
		}

		/* Find strip across the editor (below tabs); hidden when closed. */
		Void DrawFindBar(UInt_64 x0, UInt_64 y)
		{
			g_find_x0 = 0
			g_find_y0 = 0
			g_find_w = 0
			g_find_h = 0
			g_find_close_x0 = 0
			g_find_close_y0 = 0
			g_find_close_w = 0
			g_find_close_h = 0
			g_find_case_x0 = 0
			g_find_case_y0 = 0
			g_find_case_w = 0
			g_find_case_h = 0
			g_find_exp_x0 = 0
			g_find_exp_y0 = 0
			g_find_exp_w = 0
			g_find_exp_h = 0
			g_find_in_x0 = 0
			g_find_in_y0 = 0
			g_find_in_w = 0
			g_find_in_h = 0
			g_repl_in_x0 = 0
			g_repl_in_y0 = 0
			g_repl_in_w = 0
			g_repl_in_h = 0
			g_repl_next_x0 = 0
			g_repl_next_y0 = 0
			g_repl_next_w = 0
			g_repl_next_h = 0
			g_repl_all_x0 = 0
			g_repl_all_y0 = 0
			g_repl_all_w = 0
			g_repl_all_h = 0
			if (FindBar.IsOpen() == 0)
				Return
			UInt_64 winW = Window.Width()
			UInt_64 dbgW = DebugPanelW()
			UInt_64 x1 = winW
			if (x1 > dbgW)
				x1 = x1 - dbgW
			if (x1 <= x0)
				Return
			UInt_64 bw = x1 - x0
			UInt_64 bh = BAR_H
			UInt_64 totalH = bh
			if (FindBar.IsExpanded() != 0)
				totalH = bh + bh
			UInt_64 pad = PAD
			g_find_x0 = x0
			g_find_y0 = y
			g_find_w = bw
			g_find_h = totalH
			Draw.FillRect(x0, y, bw, totalH, COL_MENU)
			Draw.HLine(x0, y + totalH - 1, bw, COL_BORDER)
			UInt_64 labelY = TextY(y, bh)
			/* Expand / collapse arrow. */
			UInt_64 expW = bh - 4
			g_find_exp_w = expW
			g_find_exp_h = bh
			g_find_exp_x0 = x0 + 2
			g_find_exp_y0 = y
			UInt_64 expFace = COL_BTN
			if (g_find_exp_hot != 0)
			{
				if (Window.MouseButtons() != 0)
					expFace = COL_ACCENT
				else
					expFace = COL_DD_HOVER
			}
			Draw.FillRect(g_find_exp_x0, y + 2, expW, bh - 4, expFace)
			Draw.SetBrush(COL_WHITE)
			if (FindBar.IsExpanded() != 0)
				Draw.DrawText(g_find_exp_x0 + (expW - CHAR_W) / 2, labelY, g_find_exp_open)
			else
				Draw.DrawText(g_find_exp_x0 + (expW - CHAR_W) / 2, labelY, g_find_exp_shut)
			Draw.SetBrush(COL_MUTED)
			UInt_64 findLabX = g_find_exp_x0 + expW + pad
			Draw.DrawText(findLabX, labelY, g_find_lab)
			/* Close control on the right — hit box matches full bar cell. */
			UInt_64 closeW = TAB_CLOSE_W
			g_find_close_w = closeW
			g_find_close_h = bh
			g_find_close_x0 = x0 + bw - pad - closeW
			g_find_close_y0 = y
			UInt_64 closeFace = COL_MENU
			if (g_find_close_hot != 0)
				closeFace = COL_DD_HOVER
			Draw.FillRect(g_find_close_x0, y + 2, closeW, bh - 4, closeFace)
			UInt_64 closeCol = COL_MUTED
			if (g_find_close_hot != 0)
				closeCol = COL_CLOSE
			Draw.SetBrush(closeCol)
			Draw.DrawText(g_find_close_x0 + (closeW - CHAR_W) / 2, labelY, g_tab_x)
			/* Case-sensitive checkbox + "Aa" before close. */
			UInt_64 ckSz = bh - 10
			if (ckSz < 14)
				ckSz = 14
			UInt_64 caseLabW = 2 * CHAR_W
			UInt_64 caseW = ckSz + 4 + caseLabW
			g_find_case_w = caseW
			g_find_case_h = bh
			g_find_case_x0 = g_find_close_x0 - PAD - caseW
			g_find_case_y0 = y
			UInt_64 ckX = g_find_case_x0
			UInt_64 ckY = y + (bh - ckSz) / 2
			UInt_64 ckFace = COL_CONSOLE
			if (FindBar.CaseSensitive() == 1)
				ckFace = COL_DBG_MARK
			elif (g_find_case_hot != 0)
				ckFace = COL_DD_HOVER
			Draw.FillRect(ckX, ckY, ckSz, ckSz, ckFace)
			Draw.HLine(ckX, ckY, ckSz, COL_MUTED)
			Draw.HLine(ckX, ckY + ckSz - 1, ckSz, COL_MUTED)
			Draw.VLine(ckX, ckY, ckSz, COL_MUTED)
			Draw.VLine(ckX + ckSz - 1, ckY, ckSz, COL_MUTED)
			if (FindBar.CaseSensitive() == 1)
				DrawCheckIcon(ckX, ckY, ckSz, ckSz, COL_BG)
			Draw.SetBrush(COL_MUTED)
			if (FindBar.CaseSensitive() == 1)
				Draw.SetBrush(COL_DBG_MARK)
			elif (g_find_case_hot != 0)
				Draw.SetBrush(COL_TEXT)
			Draw.DrawText(ckX + ckSz + 4, labelY, g_find_case_lab)
			UInt_64 boxX = findLabX + TextW(g_find_lab) + PAD
			UInt_64 boxRight = g_find_case_x0 - PAD
			UInt_64 boxW = 0
			if (boxRight > boxX)
				boxW = boxRight - boxX
			if (boxW < 80)
				boxW = 80
			UInt_64 boxH = FONT_H + 4
			UInt_64 boxPad = bh - boxH
			boxPad = boxPad / 2
			UInt_64 boxY = y + boxPad
			g_find_in_x0 = boxX
			g_find_in_y0 = boxY
			g_find_in_w = boxW
			g_find_in_h = boxH
			Draw.FillRect(boxX, boxY, boxW, boxH, COL_INPUT)
			Draw.HLine(boxX, boxY, boxW, COL_BORDER)
			Draw.HLine(boxX, boxY + boxH - 1, boxW, COL_BORDER)
			Draw.VLine(boxX, boxY, boxH, COL_BORDER)
			Draw.VLine(boxX + boxW - 1, boxY, boxH, COL_BORDER)
			UInt_64 hintX = boxX + 8
			UInt_64 hintY = TextY(boxY, boxH)
			if (FindBar.FindFocused() != 0)
			{
				if (FindBar.HasSel() != 0)
					DrawFieldSel(hintX, hintY, FindBar.SelStart(), FindBar.SelEnd())
			}
			Char_8 *ft = FindBar.Text()
			if (ft[0] == 0)
			{
				Draw.SetBrush(COL_MUTED)
				Char_8 hint[] = "Search in file..."
				Draw.DrawText(hintX, hintY, hint)
			}
			else
			{
				if (FindBar.FindFocused() != 0)
					Draw.SetBrush(COL_WHITE)
				else
					Draw.SetBrush(COL_TEXT)
				Draw.DrawText(hintX, hintY, ft)
			}
			if (FindBar.FindFocused() != 0)
			{
				if (g_caret_visible != 0)
				{
					UInt_64 cx = hintX + FindBar.Cursor() * CHAR_W
					Draw.FillRect(cx, hintY, 2, FONT_H, COL_WHITE)
				}
			}
			if (FindBar.IsExpanded() == 0)
				Return
			/* —— Replace row —— */
			UInt_64 ry = y + bh
			UInt_64 rLabelY = TextY(ry, bh)
			Draw.SetBrush(COL_MUTED)
			UInt_64 replLabX = findLabX
			Draw.DrawText(replLabX, rLabelY, g_find_repl_lab)
			UInt_64 allW = 3 * CHAR_W + 12
			UInt_64 nextW = 4 * CHAR_W + 12
			UInt_64 btnH = bh - 6
			g_repl_all_w = allW
			g_repl_all_h = btnH
			g_repl_all_x0 = x0 + bw - pad - allW
			g_repl_all_y0 = ry + (bh - btnH) / 2
			g_repl_next_w = nextW
			g_repl_next_h = btnH
			g_repl_next_x0 = g_repl_all_x0 - 4 - nextW
			g_repl_next_y0 = g_repl_all_y0
			UInt_64 nextFace = COL_BTN
			if (g_repl_next_hot != 0)
			{
				if (Window.MouseButtons() != 0)
					nextFace = COL_ACCENT
				else
					nextFace = COL_DD_HOVER
			}
			Draw.FillRect(g_repl_next_x0, g_repl_next_y0, nextW, btnH, nextFace)
			Draw.SetBrush(COL_WHITE)
			Draw.DrawText(g_repl_next_x0 + 6, TextY(g_repl_next_y0, btnH), g_find_next_lab)
			UInt_64 allFace = COL_BTN
			if (g_repl_all_hot != 0)
			{
				if (Window.MouseButtons() != 0)
					allFace = COL_ACCENT
				else
					allFace = COL_DD_HOVER
			}
			Draw.FillRect(g_repl_all_x0, g_repl_all_y0, allW, btnH, allFace)
			Draw.SetBrush(COL_WHITE)
			Draw.DrawText(g_repl_all_x0 + 6, TextY(g_repl_all_y0, btnH), g_find_all_lab)
			UInt_64 rBoxX = replLabX + TextW(g_find_repl_lab) + PAD
			UInt_64 rBoxRight = g_repl_next_x0 - PAD
			UInt_64 rBoxW = 0
			if (rBoxRight > rBoxX)
				rBoxW = rBoxRight - rBoxX
			if (rBoxW < 80)
				rBoxW = 80
			UInt_64 rBoxY = ry + boxPad
			g_repl_in_x0 = rBoxX
			g_repl_in_y0 = rBoxY
			g_repl_in_w = rBoxW
			g_repl_in_h = boxH
			Draw.FillRect(rBoxX, rBoxY, rBoxW, boxH, COL_INPUT)
			Draw.HLine(rBoxX, rBoxY, rBoxW, COL_BORDER)
			Draw.HLine(rBoxX, rBoxY + boxH - 1, rBoxW, COL_BORDER)
			Draw.VLine(rBoxX, rBoxY, boxH, COL_BORDER)
			Draw.VLine(rBoxX + rBoxW - 1, rBoxY, boxH, COL_BORDER)
			UInt_64 rHintX = rBoxX + 8
			UInt_64 rHintY = TextY(rBoxY, boxH)
			if (FindBar.ReplaceFocused() != 0)
			{
				if (FindBar.HasSel() != 0)
					DrawFieldSel(rHintX, rHintY, FindBar.SelStart(), FindBar.SelEnd())
			}
			Char_8 *rt = FindBar.ReplaceText()
			if (rt[0] == 0)
			{
				Draw.SetBrush(COL_MUTED)
				Char_8 rhint[] = "Replace with..."
				Draw.DrawText(rHintX, rHintY, rhint)
			}
			else
			{
				if (FindBar.ReplaceFocused() != 0)
					Draw.SetBrush(COL_WHITE)
				else
					Draw.SetBrush(COL_TEXT)
				Draw.DrawText(rHintX, rHintY, rt)
			}
			if (FindBar.ReplaceFocused() != 0)
			{
				if (g_caret_visible != 0)
				{
					UInt_64 rcx = rHintX + FindBar.Cursor() * CHAR_W
					Draw.FillRect(rcx, rHintY, 2, FONT_H, COL_WHITE)
				}
			}
			Return
		}

		Void DrawStatus()
		{
			UInt_64 w = Window.Width()
			UInt_64 h = Window.Height()
			UInt_64 sh = STATUS_H
			UInt_64 y = h - sh
			UInt_64 colStatus = COL_STATUS
			UInt_64 colAccent = COL_ACCENT
			UInt_64 colText = COL_TEXT
			UInt_64 pad = PAD
			UInt_64 paused = 0
			if (Debugger.IsStopped() != 0)
				paused = 1
			Draw.FillRect(0, y, w, sh, colStatus)
			if (paused != 0)
			{
				/* Gold edge + tint so a stop is obvious at a glance. */
				Draw.FillRect(0, y, w, sh, COL_DBG_LINE)
				Draw.FillRect(0, y, 4, sh, COL_DBG_MARK)
			}
			else
				Draw.FillRect(0, y, 3, sh, colAccent)
			Draw.SetBrush(colText)
			UInt_64 msgX = pad + 4
			UInt_64 msgY = TextY(y, sh)
			UInt_64 px = msgX
			if (paused != 0)
			{
				Draw.SetBrush(COL_DBG_MARK)
				Char_8 plab[] = "Paused"
				Draw.DrawText(px, msgY, plab)
				px = px + 8 * CHAR_W
				UInt_64 sl = 0
				if (Debugger.LocOk() != 0)
					sl = Debugger.LocLine()
				if (sl == 0)
				{
					if (Debugger.StopOn() != 0)
						sl = Debugger.StopLine()
				}
				if (sl != 0)
				{
					Char_8 at[] = "at line "
					Draw.SetBrush(COL_TEXT)
					Draw.DrawText(px, msgY, at)
					px = px + 9 * CHAR_W
					Char_8 sn[4]
					sn[0] = 48 + ((sl / 100) % 10)
					sn[1] = 48 + ((sl / 10) % 10)
					sn[2] = 48 + (sl % 10)
					sn[3] = 0
					Draw.SetBrush(COL_DBG_MARK)
					Draw.DrawText(px, msgY, sn)
					px = px + 5 * CHAR_W
				}
				Draw.SetBrush(COL_ACCENT)
				Draw.DrawText(px, msgY, Debugger.Msg())
				px = px + 22 * CHAR_W
				Draw.SetBrush(colText)
			}
			elif (g_tab_count != 0)
			{
				UInt_64 ln = Buffer.CursorLine()
				UInt_64 col = Buffer.ColAt(Buffer.Cursor())
				col = col + 1
				Char_8 msg[80]
				/* "Ln N, Col N  path  Arctyx" compact */
				msg[0] = 76
				msg[1] = 110
				msg[2] = 32
				msg[3] = 48 + ((ln / 100) % 10)
				msg[4] = 48 + ((ln / 10) % 10)
				msg[5] = 48 + (ln % 10)
				msg[6] = 44
				msg[7] = 32
				msg[8] = 67
				msg[9] = 111
				msg[10] = 108
				msg[11] = 32
				msg[12] = 48 + ((col / 100) % 10)
				msg[13] = 48 + ((col / 10) % 10)
				msg[14] = 48 + (col % 10)
				msg[15] = 32
				msg[16] = 32
				msg[17] = 0
				Draw.DrawText(msgX, msgY, msg)
				px = msgX + 18 * CHAR_W
				if (Debugger.Pid() != 0)
				{
					Draw.SetBrush(COL_ACCENT)
					Draw.DrawText(px, msgY, Debugger.Msg())
					px = px + 28 * CHAR_W
					Draw.SetBrush(colText)
				}
			}
			Char_8 *path = Buffer.Path()
			if (path[0] != 0)
				Draw.DrawText(px, msgY, path)
			Return
		}

		Void HandleInput()
		{
			UpdateHover()

			/* Mouse wheel — console / watch / stack / breakpoints, else editor. */
			UInt_64 wDown = Window.TakeWheelDown()
			UInt_64 wUp = Window.TakeWheelUp()
			if (wDown != 0 || wUp != 0)
			{
				UInt_64 wheelX = Window.MouseX()
				UInt_64 wheelY = Window.MouseY()
				if (HitConList(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_con_vscroll
					if (wDown != 0)
						g_con_vscroll = g_con_vscroll + wDown
					if (wUp != 0)
					{
						if (g_con_vscroll > wUp)
							g_con_vscroll = g_con_vscroll - wUp
						else
							g_con_vscroll = 0
					}
					ClampConScroll()
					ConUpdateFollow()
					if (g_con_vscroll != prev)
						Window.MarkDirty()
				}
				elif (HitWatchList(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_watch_vscroll
					if (wDown != 0)
						g_watch_vscroll = g_watch_vscroll + wDown
					if (wUp != 0)
					{
						if (g_watch_vscroll > wUp)
							g_watch_vscroll = g_watch_vscroll - wUp
						else
							g_watch_vscroll = 0
					}
					ClampWatchScroll()
					if (g_watch_vscroll != prev)
						Window.MarkDirty()
				}
				elif (HitStackList(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_stack_vscroll
					if (wDown != 0)
						g_stack_vscroll = g_stack_vscroll + wDown
					if (wUp != 0)
					{
						if (g_stack_vscroll > wUp)
							g_stack_vscroll = g_stack_vscroll - wUp
						else
							g_stack_vscroll = 0
					}
					ClampStackScroll()
					if (g_stack_vscroll != prev)
						Window.MarkDirty()
				}
				elif (HitBpList(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_bp_vscroll
					if (wDown != 0)
						g_bp_vscroll = g_bp_vscroll + wDown
					if (wUp != 0)
					{
						if (g_bp_vscroll > wUp)
							g_bp_vscroll = g_bp_vscroll - wUp
						else
							g_bp_vscroll = 0
					}
					ClampBpScroll()
					if (g_bp_vscroll != prev)
						Window.MarkDirty()
				}
				elif (g_tab_count != 0)
				{
					if (wheelY >= g_ed_y0)
					{
						if (wheelY < g_ed_y1)
						{
							if (wheelX >= g_ed_x0)
							{
								Buffer.ScrollBy(wDown, wUp)
								Window.MarkDirty()
							}
						}
					}
				}
			}

			/* Left / right wheel tilt — scroll the horizontal bar under the pointer. */
			UInt_64 wRight = Window.TakeWheelRight()
			UInt_64 wLeft = Window.TakeWheelLeft()
			if (wRight != 0 || wLeft != 0)
			{
				UInt_64 wheelX = Window.MouseX()
				UInt_64 wheelY = Window.MouseY()
				UInt_64 hPix = 0
				if (wRight != 0)
					hPix = wRight * CHAR_W
				UInt_64 hPixL = 0
				if (wLeft != 0)
					hPixL = wLeft * CHAR_W
				UInt_64 onCon = 0
				if (HitConList(wheelX, wheelY) != 0)
					onCon = 1
				elif (HitConScrollbar(wheelX, wheelY) == 2)
					onCon = 1
				UInt_64 onWatch = 0
				if (HitWatchList(wheelX, wheelY) != 0)
					onWatch = 1
				elif (HitWatchScrollbar(wheelX, wheelY) == 2)
					onWatch = 1
				UInt_64 onStack = 0
				if (HitStackList(wheelX, wheelY) != 0)
					onStack = 1
				elif (HitStackScrollbar(wheelX, wheelY) == 2)
					onStack = 1
				UInt_64 onBp = 0
				if (HitBpList(wheelX, wheelY) != 0)
					onBp = 1
				elif (HitBpScrollbar(wheelX, wheelY) == 2)
					onBp = 1
				if (onCon != 0)
				{
					UInt_64 prev = g_con_hscroll
					if (hPix != 0)
						g_con_hscroll = g_con_hscroll + hPix
					if (hPixL != 0)
					{
						if (g_con_hscroll > hPixL)
							g_con_hscroll = g_con_hscroll - hPixL
						else
							g_con_hscroll = 0
					}
					ClampConScroll()
					if (g_con_hscroll != prev)
						Window.MarkDirty()
				}
				elif (onWatch != 0)
				{
					UInt_64 prev = g_watch_hscroll
					if (hPix != 0)
						g_watch_hscroll = g_watch_hscroll + hPix
					if (hPixL != 0)
					{
						if (g_watch_hscroll > hPixL)
							g_watch_hscroll = g_watch_hscroll - hPixL
						else
							g_watch_hscroll = 0
					}
					ClampWatchScroll()
					if (g_watch_hscroll != prev)
						Window.MarkDirty()
				}
				elif (onStack != 0)
				{
					UInt_64 prev = g_stack_hscroll
					if (hPix != 0)
						g_stack_hscroll = g_stack_hscroll + hPix
					if (hPixL != 0)
					{
						if (g_stack_hscroll > hPixL)
							g_stack_hscroll = g_stack_hscroll - hPixL
						else
							g_stack_hscroll = 0
					}
					ClampStackScroll()
					if (g_stack_hscroll != prev)
						Window.MarkDirty()
				}
				elif (onBp != 0)
				{
					UInt_64 prev = g_bp_hscroll
					if (hPix != 0)
						g_bp_hscroll = g_bp_hscroll + hPix
					if (hPixL != 0)
					{
						if (g_bp_hscroll > hPixL)
							g_bp_hscroll = g_bp_hscroll - hPixL
						else
							g_bp_hscroll = 0
					}
					ClampBpScroll()
					if (g_bp_hscroll != prev)
						Window.MarkDirty()
				}
				elif (g_tab_count != 0)
				{
					if (wheelY >= g_ed_y0)
					{
						if (wheelY < g_ed_y1)
						{
							if (wheelX >= g_ed_x0)
							{
								Buffer.ScrollHBy(wRight, wLeft)
								Window.MarkDirty()
							}
						}
					}
				}
			}

			/* Consume pending key — do not map 1..8 to tabs while typing in the editor
			   (that reloaded from disk and erased unsaved buffer contents). */
			Window.TakeKey()

			UInt_64 dbl = Window.TakeDoubleClick()
			UInt_64 click = Window.TakeClick()
			if (click == 0)
			{
				if (dbl == 0)
					Return
			}
			UInt_64 mx = Window.MouseX()
			UInt_64 my = Window.MouseY()
			UInt_64 menuH = MENU_H
			UInt_64 tabH = TAB_H
			UInt_64 hit = HitButtonAt(mx, my)

			/* Explorer splitter wins over row / "+" hits. */
			if (HitExplorerSplit(mx, my) != 0)
			{
				if (click != 0)
				{
					g_ex_drag = 1
					g_ex_drag_mx = mx
					g_ex_drag_w = ExplorerWidth()
					g_sb_drag = 0
					g_con_drag = 0
					Window.SetCursorKind(18)
					Window.MarkDirty()
				}
				Return
			}
			/* Explorer folder+ — new directory in root or folder. */
			UInt_64 exFolder = HitExplorerAddFolder(mx, my)
			if (exFolder != DD_NONE)
			{
				if (click != 0)
				{
					ExplorerAddFolder(exFolder)
					Return
				}
				Return
			}
			/* Explorer "+" — new file in root or folder. */
			UInt_64 exAdd = HitExplorerAdd(mx, my)
			if (exAdd != DD_NONE)
			{
				if (click != 0)
				{
					ExplorerAddFile(exAdd)
					Return
				}
				Return
			}
			/* Explorer: single-click selects; double-click opens a file tab. */
			UInt_64 exRow = HitExplorerRow(mx, my)
			if (exRow != DD_NONE)
			{
				if (dbl != 0)
				{
					OpenExplorerEntry(exRow)
					Return
				}
				if (click != 0)
				{
					g_ex_sel = exRow
					Window.MarkDirty()
					Return
				}
			}
			elif (click != 0)
			{
				/* Click outside explorer — drop sticky select; follow active tab. */
				if (g_ex_sel != DD_NONE)
				{
					SyncExplorerSel()
					Window.MarkDirty()
				}
			}
			/* Breakpoints list: double-click opens file at the BP line. */
			if (dbl != 0)
			{
				UInt_64 bpHit = HitDebugBtn(mx, my)
				if (bpHit >= 100)
				{
					if (bpHit < 200)
					{
						GotoBreakpointAt(bpHit - 100)
						Return
					}
				}
			}
			/* Remaining UI uses click; dbl alone is done after explorer/BP. */
			if (click == 0)
				Return

			/* Find bar — expand, close, case, replace actions, or focus fields. */
			if (click != 0)
			{
				if (HitFindClose(mx, my) != 0)
				{
					FindBar.Close()
					Window.MarkDirty()
					Return
				}
				if (HitFindExpand(mx, my) != 0)
				{
					FindBar.ToggleExpand()
					Window.MarkDirty()
					Return
				}
				if (HitFindCase(mx, my) != 0)
				{
					FindBar.ToggleCase()
					Window.MarkDirty()
					Return
				}
				if (HitReplaceNext(mx, my) != 0)
				{
					DoReplaceNext()
					Return
				}
				if (HitReplaceAll(mx, my) != 0)
				{
					DoReplaceAll()
					Return
				}
				if (HitReplaceInput(mx, my) != 0)
				{
					WatchBar.Blur()
					WatchSizeBar.Blur()
					FindBar.FocusReplace()
					UInt_64 rpos = FieldPosAt(2, mx)
					if (Xkb.ShiftDown() != 0)
						FindBar.ExtendTo(rpos)
					else
						FindBar.SetCursor(rpos)
					g_field_drag = 2
					g_ed_sel_drag = 0
					Window.MarkDirty()
					Return
				}
				if (HitFindInput(mx, my) != 0)
				{
					WatchBar.Blur()
					WatchSizeBar.Blur()
					FindBar.Focus()
					UInt_64 fpos = FieldPosAt(1, mx)
					if (Xkb.ShiftDown() != 0)
						FindBar.ExtendTo(fpos)
					else
						FindBar.SetCursor(fpos)
					g_field_drag = 1
					g_ed_sel_drag = 0
					Window.MarkDirty()
					Return
				}
				if (HitFindBar(mx, my) != 0)
				{
					WatchBar.Blur()
					WatchSizeBar.Blur()
					FindBar.Focus()
					Window.MarkDirty()
					Return
				}
			}

			/* Bottom panel Console / Build / Debugger tabs. */
			if (click != 0)
			{
				if (HitConClear(mx, my) != 0)
				{
					if (g_bot_tab == 1)
						Build.ClearBuild()
					else
						Build.ClearConsole()
					Window.MarkDirty()
					Return
				}
				UInt_64 botClose = HitBotTabClose(mx, my)
				if (botClose != DD_NONE)
				{
					if (botClose == 0)
						CloseConsolePanel()
					elif (botClose == 1)
						CloseBuildPanel()
					else
						CloseDebugPanel()
					Window.MarkDirty()
					Return
				}
				UInt_64 botTab = HitBotTab(mx, my)
				if (botTab != DD_NONE)
				{
					if (g_bot_tab != botTab)
					{
						g_bot_tab = botTab
						PersistProjectSession()
					}
					Window.MarkDirty()
					Return
				}
			}

			/* Watch / stack / breakpoints / console scrollbars. */
			UInt_64 wSb = HitWatchScrollbar(mx, my)
			if (wSb == 1)
			{
				UInt_64 trackY0 = g_watch_list_y0
				UInt_64 trackH = 1
				if (g_watch_list_b > g_watch_list_y0)
					trackH = g_watch_list_b - g_watch_list_y0
				UInt_64 thy, thh = WatchSbVertThumb(trackY0, trackH)
				if (my < thy)
				{
					if (g_watch_vscroll > g_watch_view_rows)
						g_watch_vscroll = g_watch_vscroll - g_watch_view_rows
					else
						g_watch_vscroll = 0
					ClampWatchScroll()
					Window.MarkDirty()
					Return
				}
				if (my >= thy + thh)
				{
					g_watch_vscroll = g_watch_vscroll + g_watch_view_rows
					ClampWatchScroll()
					Window.MarkDirty()
					Return
				}
				g_watch_sb_grab = my - thy
				g_watch_sb_drag = 1
				g_stack_sb_drag = 0
				g_bp_sb_drag = 0
				g_con_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}
			if (wSb == 2)
			{
				UInt_64 trackX0 = g_watch_list_x0
				UInt_64 trackW = 1
				if (g_watch_list_r > g_watch_list_x0)
					trackW = g_watch_list_r - g_watch_list_x0
				UInt_64 thx, thw = WatchSbHorizThumb(trackX0, trackW)
				if (mx < thx)
				{
					if (g_watch_hscroll > g_watch_view_w)
						g_watch_hscroll = g_watch_hscroll - g_watch_view_w
					else
						g_watch_hscroll = 0
					ClampWatchScroll()
					Window.MarkDirty()
					Return
				}
				if (mx >= thx + thw)
				{
					g_watch_hscroll = g_watch_hscroll + g_watch_view_w
					ClampWatchScroll()
					Window.MarkDirty()
					Return
				}
				g_watch_sb_grab = mx - thx
				g_watch_sb_drag = 2
				g_stack_sb_drag = 0
				g_bp_sb_drag = 0
				g_con_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}
			UInt_64 sSb = HitStackScrollbar(mx, my)
			if (sSb == 1)
			{
				UInt_64 trackY0 = g_stack_list_y0
				UInt_64 trackH = 1
				if (g_stack_list_b > g_stack_list_y0)
					trackH = g_stack_list_b - g_stack_list_y0
				UInt_64 thy, thh = StackSbVertThumb(trackY0, trackH)
				if (my < thy)
				{
					if (g_stack_vscroll > g_stack_view_rows)
						g_stack_vscroll = g_stack_vscroll - g_stack_view_rows
					else
						g_stack_vscroll = 0
					ClampStackScroll()
					Window.MarkDirty()
					Return
				}
				if (my >= thy + thh)
				{
					g_stack_vscroll = g_stack_vscroll + g_stack_view_rows
					ClampStackScroll()
					Window.MarkDirty()
					Return
				}
				g_stack_sb_grab = my - thy
				g_stack_sb_drag = 1
				g_watch_sb_drag = 0
				g_bp_sb_drag = 0
				g_con_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}
			if (sSb == 2)
			{
				UInt_64 trackX0 = g_stack_list_x0
				UInt_64 trackW = 1
				if (g_stack_list_r > g_stack_list_x0)
					trackW = g_stack_list_r - g_stack_list_x0
				UInt_64 thx, thw = StackSbHorizThumb(trackX0, trackW)
				if (mx < thx)
				{
					if (g_stack_hscroll > g_stack_view_w)
						g_stack_hscroll = g_stack_hscroll - g_stack_view_w
					else
						g_stack_hscroll = 0
					ClampStackScroll()
					Window.MarkDirty()
					Return
				}
				if (mx >= thx + thw)
				{
					g_stack_hscroll = g_stack_hscroll + g_stack_view_w
					ClampStackScroll()
					Window.MarkDirty()
					Return
				}
				g_stack_sb_grab = mx - thx
				g_stack_sb_drag = 2
				g_watch_sb_drag = 0
				g_bp_sb_drag = 0
				g_con_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}
			UInt_64 bSb = HitBpScrollbar(mx, my)
			if (bSb == 1)
			{
				UInt_64 trackY0 = g_bp_list_y0
				UInt_64 trackH = 1
				if (g_bp_list_b > g_bp_list_y0)
					trackH = g_bp_list_b - g_bp_list_y0
				UInt_64 thy, thh = BpSbVertThumb(trackY0, trackH)
				if (my < thy)
				{
					if (g_bp_vscroll > g_bp_view_rows)
						g_bp_vscroll = g_bp_vscroll - g_bp_view_rows
					else
						g_bp_vscroll = 0
					ClampBpScroll()
					Window.MarkDirty()
					Return
				}
				if (my >= thy + thh)
				{
					g_bp_vscroll = g_bp_vscroll + g_bp_view_rows
					ClampBpScroll()
					Window.MarkDirty()
					Return
				}
				g_bp_sb_grab = my - thy
				g_bp_sb_drag = 1
				g_watch_sb_drag = 0
				g_stack_sb_drag = 0
				g_con_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}
			if (bSb == 2)
			{
				UInt_64 trackX0 = g_bp_list_x0
				UInt_64 trackW = 1
				if (g_bp_list_r > g_bp_list_x0)
					trackW = g_bp_list_r - g_bp_list_x0
				UInt_64 thx, thw = BpSbHorizThumb(trackX0, trackW)
				if (mx < thx)
				{
					if (g_bp_hscroll > g_bp_view_w)
						g_bp_hscroll = g_bp_hscroll - g_bp_view_w
					else
						g_bp_hscroll = 0
					ClampBpScroll()
					Window.MarkDirty()
					Return
				}
				if (mx >= thx + thw)
				{
					g_bp_hscroll = g_bp_hscroll + g_bp_view_w
					ClampBpScroll()
					Window.MarkDirty()
					Return
				}
				g_bp_sb_grab = mx - thx
				g_bp_sb_drag = 2
				g_watch_sb_drag = 0
				g_stack_sb_drag = 0
				g_con_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}
			UInt_64 cSb = HitConScrollbar(mx, my)
			if (cSb == 1)
			{
				UInt_64 trackY0 = g_con_list_y0
				UInt_64 trackH = 1
				if (g_con_list_b > g_con_list_y0)
					trackH = g_con_list_b - g_con_list_y0
				UInt_64 thy, thh = ConSbVertThumb(trackY0, trackH)
				if (my < thy)
				{
					if (g_con_vscroll > g_con_view_rows)
						g_con_vscroll = g_con_vscroll - g_con_view_rows
					else
						g_con_vscroll = 0
					ClampConScroll()
					ConUpdateFollow()
					Window.MarkDirty()
					Return
				}
				if (my >= thy + thh)
				{
					g_con_vscroll = g_con_vscroll + g_con_view_rows
					ClampConScroll()
					ConUpdateFollow()
					Window.MarkDirty()
					Return
				}
				g_con_sb_grab = my - thy
				g_con_sb_drag = 1
				g_watch_sb_drag = 0
				g_stack_sb_drag = 0
				g_bp_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}
			if (cSb == 2)
			{
				UInt_64 trackX0 = g_con_list_x0
				UInt_64 trackW = 1
				if (g_con_list_r > g_con_list_x0)
					trackW = g_con_list_r - g_con_list_x0
				UInt_64 thx, thw = ConSbHorizThumb(trackX0, trackW)
				if (mx < thx)
				{
					if (g_con_hscroll > g_con_view_w)
						g_con_hscroll = g_con_hscroll - g_con_view_w
					else
						g_con_hscroll = 0
					ClampConScroll()
					Window.MarkDirty()
					Return
				}
				if (mx >= thx + thw)
				{
					g_con_hscroll = g_con_hscroll + g_con_view_w
					ClampConScroll()
					Window.MarkDirty()
					Return
				}
				g_con_sb_grab = mx - thx
				g_con_sb_drag = 2
				g_watch_sb_drag = 0
				g_stack_sb_drag = 0
				g_bp_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}

			/* Watch type picker before debug-row hits (dropdown may overlap the list). */
			UInt_64 wtyItem = HitWatchTypeDdItem(mx, my)
			if (wtyItem != DD_NONE)
			{
				UInt_64 tyId = Debugger.WatchDdTyAt(g_watch_ty_wi, wtyItem)
				Debugger.WatchSetType(g_watch_ty_wi, tyId)
				g_watch_ty_dd = 0
				g_dd_hot = DD_NONE
				Window.MarkDirty()
				Return
			}
			if (g_watch_ty_dd != 0)
			{
				g_watch_ty_dd = 0
				g_dd_hot = DD_NONE
				Window.MarkDirty()
				Return
			}

			/* Debug panel action buttons / breakpoint rows. */
			UInt_64 dbgBtn = HitDebugBtn(mx, my)
			if (dbgBtn != 0)
			{
				if (dbgBtn == 502)
				{
					if (g_watch_regs == 1)
						g_watch_regs = 0
					else
						g_watch_regs = 1
					Window.MarkDirty()
					Return
				}
				if (dbgBtn == 500)
				{
					FindBar.Blur()
					WatchSizeBar.Blur()
					if (WatchBar.Len() != 0)
					{
						if (Debugger.WatchAddByName(WatchBar.Text()) == 0)
							WatchBar.Clear()
					}
					WatchBar.Focus()
					Window.MarkDirty()
					Return
				}
				if (dbgBtn == 501)
				{
					FindBar.Blur()
					WatchSizeBar.Blur()
					WatchBar.Focus()
					UInt_64 wpos = FieldPosAt(3, mx)
					if (Xkb.ShiftDown() != 0)
						WatchBar.ExtendTo(wpos)
					else
						WatchBar.SetCursor(wpos)
					g_field_drag = 3
					g_ed_sel_drag = 0
					Window.MarkDirty()
					Return
				}
				if (dbgBtn >= 300)
				{
					UInt_64 wi = dbgBtn - 300
					/* Type column opens the display-type picker. */
					UInt_64 tyHit = HitWatchTypeCol(mx, my)
					if (tyHit != DD_NONE)
					{
						g_watch_ty_wi = tyHit
						g_watch_ty_dd = 1
						g_watch_ty_x = mx
						g_watch_ty_y = my
						g_menu = 0
						g_tb_dd = 0
						g_dd_hot = DD_NONE
						if (g_dbg_hit >= 300)
						{
							if (g_dbg_hit < 500)
								g_dbg_hit = 0
						}
						Window.MarkDirty()
						Return
					}
					UInt_64 szHit = HitWatchSizeCol(mx, my)
					if (szHit != DD_NONE)
					{
						FindBar.Blur()
						WatchBar.Blur()
						WatchSizeBar.SetText(Debugger.WatchSizeText(wi))
						WatchSizeBar.Focus(wi)
						UInt_64 spos = 0
						UInt_64 sizeOrigin = g_watch_list_x0 + WatchSizeColX()
						UInt_64 contentX = mx + g_watch_hscroll
						if (contentX > sizeOrigin + 2 + CHAR_W)
							spos = (contentX - (sizeOrigin + 2 + CHAR_W)) / CHAR_W
						WatchSizeBar.SetCursor(spos)
						Window.MarkDirty()
						Return
					}
					/* Click near trailing x removes a manually added watch. */
					UInt_64 nearX = 0
					if (mx + 3 * CHAR_W >= g_dbg_watch_x0 + g_dbg_watch_w)
						nearX = 1
					if (Debugger.LocalIsManual(wi) != 0)
					{
						if (nearX != 0)
						{
							Debugger.WatchRemove(wi)
							Window.MarkDirty()
							Return
						}
					}
					Window.MarkDirty()
					Return
				}
				if (dbgBtn >= 200)
				{
					Debugger.SelectFrame(dbgBtn - 200)
					Window.MarkDirty()
					Return
				}
				if (dbgBtn >= 100)
				{
					/* Single-click: hover only; navigation is double-click. */
					Window.MarkDirty()
					Return
				}
				elif (dbgBtn == 1)
				{
					if (Debugger.Cont() == 0)
						WaitDebuggerStop()
				}
				elif (dbgBtn == 2)
					Debugger.StepInto()
				elif (dbgBtn == 3)
					Debugger.StepOver()
				elif (dbgBtn == 4)
					Debugger.Pause()
				elif (dbgBtn == 6)
				{
					Debugger.ClearAllBreakpoints()
					PersistProjectSession()
				}
				SyncDebugLocation()
				Window.MarkDirty()
				Return
			}

			/* Menu / toolbar dropdowns before resize or window-move. */
			UInt_64 tbItem = HitTbDdItem(mx, my)
			if (tbItem != DD_NONE)
			{
				if (g_tb_dd == 1)
					Build.SetArchAt(tbItem)
				elif (g_tb_dd == 2)
					Build.SetTargetAt(tbItem)
				elif (g_tb_dd == 3)
				{
					/* Launch mode only — primary button launches. */
					g_run_mode = tbItem
					PersistProjectSession()
					g_tb_dd = 0
					g_dd_hot = DD_NONE
					g_status_kind = 0
					Window.MarkDirty()
					Return
				}
				elif (g_tb_dd == 4)
				{
					Build.SetModeAt(tbItem)
					PersistProjectSession()
				}
				g_tb_dd = 0
				g_dd_hot = DD_NONE
				g_status_kind = 0
				Window.MarkDirty()
				Return
			}
			UInt_64 menuItem = HitMenuItem(mx, my)
			if (menuItem != DD_NONE)
			{
				RunMenuItem(g_menu, menuItem)
				Return
			}
			UInt_64 menuHit = HitMenuLabel(mx, my)
			if (menuHit != 0)
			{
				ToggleMenu(menuHit)
				Return
			}
			if (hit == 4)
			{
				ToggleTbDd(1)
				Return
			}
			if (hit == 5)
			{
				ToggleTbDd(2)
				Return
			}
			if (hit == 9)
			{
				ToggleTbDd(4)
				Return
			}
			if (hit == 6)
			{
				g_tb_dd = 0
				g_menu = 0
				g_status_kind = 1
				DoCompile()
				Window.MarkDirty()
				Return
			}
			if (hit == 7)
			{
				g_tb_dd = 0
				g_menu = 0
				DoLaunch()
				Window.MarkDirty()
				Return
			}
			if (hit == 8)
			{
				if (LaunchActive() == 0)
					ToggleTbDd(3)
				Return
			}
			if (hit >= 10)
			{
				UInt_64 tabHit = hit - 10
				if (tabHit < g_tab_count)
				{
					CloseMenu()
					if (HitTabClose(mx, my, tabHit) != 0)
						CloseTab(tabHit)
					else
						ActivateTab(tabHit)
					Return
				}
			}
			if (g_menu != 0 || g_tb_dd != 0 || g_watch_ty_dd != 0)
			{
				CloseMenu()
				Return
			}

			if (hit == 1)
			{
				Window.Minimize()
				Return
			}
			if (hit == 2)
			{
				Window.ToggleMaximize()
				Return
			}
			if (hit == 3)
			{
				Window.RequestClose()
				Return
			}

			/* Console vertical splitter — drag to resize the panel. */
			if (HitConsoleSplit(mx, my) != 0)
			{
				g_con_drag = 1
				g_con_drag_my = my
				g_con_drag_h = ConsoleH()
				g_sb_drag = 0
				g_ex_drag = 0
				Window.SetCursorKind(11)
				Window.MarkDirty()
				Return
			}

			/* Editor scrollbars — match native: page on track, drag only on thumb. */
			UInt_64 sbHit = HitScrollbar(mx, my)
			if (sbHit == 1)
			{
				UInt_64 trackY0 = g_ed_y0
				UInt_64 trackH = 1
				if (g_ed_text_b > g_ed_y0)
					trackH = g_ed_text_b - g_ed_y0
				UInt_64 thy, thh = SbVertThumb(trackY0, trackH)
				if (my < thy)
				{
					Buffer.ScrollBy(0, Buffer.ViewLines())
					Window.MarkDirty()
					Return
				}
				if (my >= thy + thh)
				{
					Buffer.ScrollBy(Buffer.ViewLines(), 0)
					Window.MarkDirty()
					Return
				}
				g_sb_grab = my - thy
				g_ed_sel_drag = 0
				g_sb_drag = 1
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}
			if (sbHit == 2)
			{
				UInt_64 trackX0 = g_ed_x0
				UInt_64 trackW = 1
				if (g_ed_text_r > g_ed_x0)
					trackW = g_ed_text_r - g_ed_x0
				UInt_64 thx, thw = SbHorizThumb(trackX0, trackW)
				if (mx < thx)
				{
					Buffer.ScrollHBy(0, Buffer.ViewCols())
					Window.MarkDirty()
					Return
				}
				if (mx >= thx + thw)
				{
					Buffer.ScrollHBy(Buffer.ViewCols(), 0)
					Window.MarkDirty()
					Return
				}
				g_sb_grab = mx - thx
				g_ed_sel_drag = 0
				g_sb_drag = 2
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				Window.MarkDirty()
				Return
			}

			/* Interactive edge resize (xdg_toplevel.resize). */
			UInt_64 edge = HitResizeEdge(mx, my)
			if (edge != 0)
			{
				Window.RequestResize(edge)
				Return
			}

			/* Drag empty menu bar (left of caption buttons) to move the window. */
			UInt_64 chromeX = WinBtnMinX()
			if (my < menuH)
			{
				if (mx < chromeX)
				{
					Window.RequestMove()
					Return
				}
			}

			UInt_64 tabTop = menuH
			UInt_64 tabBot = menuH + tabH
			if (my >= tabTop && my < tabBot)
			{
				UInt_64 closeAt = HitTabCloseAt(mx, my)
				if (closeAt != DD_NONE)
				{
					CloseTab(closeAt)
					Return
				}
				UInt_64 i = 0
				While (i < g_tab_count)
				{
					UInt_64 x0 = TabXAt(i)
					UInt_64 tw = TabWAt(i)
					if (mx >= x0)
					{
						if (mx < x0 + tw)
						{
							ActivateTab(i)
							Return
						}
					}
					++i
				}
				Return
			}

			UInt_64 contentTop = menuH + tabH
			UInt_64 consoleTop = ConsoleTopY()

			/* Breakpoint column — toggle marker for the clicked line. */
			UInt_64 bpLine = HitBpLine(mx, my)
			if (bpLine != 0)
			{
				Char_8 *bpPath = Buffer.Path()
				if (bpPath[0] != 0)
				{
					Breakpoints.Toggle(bpPath, bpLine)
					Debugger.SyncBreakpoints()
					PersistProjectSession()
					Window.MarkDirty()
					Return
				}
			}

			/* Click in editor text (not gutter scrollbars). */
			if (g_tab_count != 0)
			{
				if (mx >= g_ed_text_x)
				{
					if (mx < g_ed_text_r)
					{
						if (my >= g_ed_text_y)
						{
							if (my < g_ed_text_b)
							{
								FindBar.Blur()
								WatchBar.Blur()
								WatchSizeBar.Blur()
								UInt_64 pos = EditorPosAt(mx, my)
								if (Xkb.ShiftDown() != 0)
									Buffer.ExtendTo(pos)
								else
									Buffer.SetCursor(pos)
								g_ed_sel_drag = 1
								Window.MarkDirty()
								Return
							}
						}
					}
				}
			}

			FindBar.Blur()
			WatchBar.Blur()
			WatchSizeBar.Blur()
			Return
		}

		Void RenderChrome()
		{
			UInt_64 ready = g_ui_ready
			if (ready == 0)
				Return
			DrawMenuBar()
			DrawMenuButtons()
			/* Caption buttons last so nothing in the menu strip covers them. */
			DrawWindowChrome()
			DrawTabs()
			Return
		}

		/* Must run after explorer/editor/tabs so the panel is not painted over. */
		Void DrawDropdowns()
		{
			DrawMenuDropdown()
			DrawTbDropdown()
			DrawWatchTypeDropdown()
			Return
		}

		Void Render()
		{
			UInt_64 ready = g_ui_ready
			if (ready == 0)
				Return
			UInt_64 h = Window.Height()
			UInt_64 colBg = COL_BG
			Draw.Clear(colBg)

			UInt_64 menuH = MENU_H
			UInt_64 tabH = TAB_H
			UInt_64 statusH = STATUS_H
			UInt_64 explorerW = ExplorerWidth()

			RenderChrome()

			UInt_64 contentTop = menuH + tabH
			UInt_64 consoleTop = ConsoleTopY()
			UInt_64 editorBottom = consoleTop
			UInt_64 statusY = h - statusH
			UInt_64 editorTop = contentTop + FindBarH()

			DrawExplorer(0, contentTop, editorBottom)
			DrawFindBar(explorerW, contentTop)
			DrawEditor(explorerW, editorTop, editorBottom)
			DrawConsole(consoleTop, statusY)
			DrawStatus()
			DrawDropdowns()
			Return
		}
	}
}
