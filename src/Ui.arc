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
#include "Dialog.arc"
#include "Setup.arc"
#include "Project.arc"
#include "Debugger.arc"
#include "Git.arc"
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
		/* Context menu: 0 closed, 1 editor, 2 file, 3 folder, 4 root, 5 library. */
		UInt_64 g_ctx = 0
		UInt_64 g_ctx_x = 0
		UInt_64 g_ctx_y = 0
		UInt_64 g_ctx_w = 0
		UInt_64 g_ctx_h = 0
		UInt_64 g_ctx_hot = 18446744073709551615
		UInt_64 g_ctx_row = 18446744073709551615
		Char_8 g_ctx_abs[512]
		Char_8 g_ctx_rel[256]
		Char_8 g_cx_cut[] = "Cut"
		Char_8 g_cx_copy[] = "Copy"
		Char_8 g_cx_paste[] = "Paste"
		Char_8 g_cx_selall[] = "Select All"
		Char_8 g_cx_find[] = "Find"
		Char_8 g_cx_open[] = "Open"
		Char_8 g_cx_newf[] = "New File"
		Char_8 g_cx_newd[] = "New Folder"
		Char_8 g_cx_ren[] = "Rename"
		Char_8 g_cx_del[] = "Delete"
		Char_8 g_cx_path[] = "Copy Path"
		Char_8 g_cx_reveal[] = "Reveal in Explorer"
		Char_8 g_cx_reveal_linux[] = "Reveal in File Manager"
		Char_8 g_cx_delmsg[] = "Delete this item?"
		/* Swallow the double-click that follows a menu/dropdown press. */
		UInt_64 g_eat_ov_dbl = 0
		Const UInt_64 MENU_COUNT = 4
		/* 0 closed; 1 arch; 2 target; 3 Run/Debug launch; 4 build mode; 5 output kind; 6 Console/GUI */
		UInt_64 g_tb_dd = 0
		UInt_64 g_disk_poll_ms = 0
		/* Watch type dropdown: 0 closed; view-row index when open. */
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
		UInt_64 g_ex_list_r = 0
		UInt_64 g_ex_row_h = 32
		UInt_64 g_ex_x1 = 0
		UInt_64 g_ex_scroll = 0
		UInt_64 g_ex_hscroll = 0
		UInt_64 g_ex_view = 1
		UInt_64 g_ex_view_w = 1
		UInt_64 g_ex_rows = 0
		UInt_64 g_ex_max_w = 0
		UInt_64 g_ex_sb_v = 0
		UInt_64 g_ex_sb_h = 0
		UInt_64 g_ex_sb_drag = 0
		UInt_64 g_ex_sb_grab = 0
		UInt_64 g_ex_root_y = 0
		/* Left edge of the add strip (folder button); file "+" is to the right. */
		UInt_64 g_ex_add_x = 0
		UInt_64 g_ex_file_x = 0
		/* Filesystem tree cache (project root scan). */
		UInt_64 g_ex_n = 0
		UInt_64 g_ex_dirty = 1
		UInt_64 g_ex_kind[96]
		UInt_64 g_ex_depth[96]
		Vector<Str_8> g_ex_paths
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
		/* Editor tab drag: press, then reorder once the pointer moves. */
		UInt_64 g_tab_drag = 0
		UInt_64 g_tab_drag_i = 0
		UInt_64 g_tab_drag_mx = 0
		UInt_64 g_tab_drag_grab = 0
		UInt_64 g_tab_drag_on = 0
		UInt_64 g_tab_drag_moved = 0
		UInt_64 g_tab_drop_i = 0
		UInt_64 g_tab_settle = 0
		UInt_64 g_tab_settle_x = 0
		UInt_64 g_tab_vis_x[8]
		/* Dropdown row height — must exceed FONT_H with visible pad. */
		UInt_64 MENU_ITEM_H = 34
		Char_8 g_linebuf[256]
		Vector<Str_8> g_tab_paths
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
		Char_8 g_mi_addlib[] = "Add Library..."
		Char_8 g_mi_rmlib[] = "Remove Library"
		Char_8 g_mi_arctyx[] = "Set Arctyx Path..."
		Char_8 g_msg_need_lib[] = "Select a linked library in the explorer, then Remove Library.\n"
		Char_8 g_mi_exit[] = "Exit"
		Char_8 g_mi_closeproj[] = "Close Project"
		Char_8 g_mi_find[] = "Find"
		Char_8 g_mi_copy[] = "Copy"
		Char_8 g_mi_selall[] = "Select All"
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
		Char_8 g_mi_git[] = "Git"
		Char_8 g_mi_deps[] = "Dependencies"
		Char_8 g_mi_arctyx_gh[] = "Arctyx Github"
		Char_8 g_mi_github[] = "ArctyxStudio Github"
		Char_8 g_mi_wiki[] = "Arctyx Wiki"
		Char_8 g_cmd_arctyx_gh[] = "start \"\" \"https://github.com/Karutoh/Arctyx\""
		Char_8 g_cmd_github[] = "start \"\" \"https://github.com/Karutoh/ArctyxStudio\""
		Char_8 g_cmd_wiki[] = "start \"\" \"https://github.com/Karutoh/Arctyx/wiki\""
		Char_8 g_cmd_arctyx_gh_linux[] = "xdg-open 'https://github.com/Karutoh/Arctyx' >/dev/null 2>&1 &"
		Char_8 g_cmd_github_linux[] = "xdg-open 'https://github.com/Karutoh/ArctyxStudio' >/dev/null 2>&1 &"
		Char_8 g_cmd_wiki_linux[] = "xdg-open 'https://github.com/Karutoh/Arctyx/wiki' >/dev/null 2>&1 &"
		Char_8 g_pt_console[] = "Console"
		Char_8 g_pt_build[] = "Build"
		Char_8 g_pt_debugger[] = "Debugger"
		Char_8 g_pt_git[] = "Git"
		Char_8 g_pt_deps[] = "Dependencies"
		Char_8 g_dep_add[] = "Add..."
		Char_8 g_dep_name[] = "Name"
		Char_8 g_dep_kind[] = "Kind"
		Char_8 g_dep_path[] = "Path"
		Char_8 g_dep_status[] = "Status"
		Char_8 g_dep_static[] = "Static Library"
		Char_8 g_dep_shared[] = "Shared Library"
		Char_8 g_dep_found[] = "Found"
		Char_8 g_dep_missing[] = "Missing"
		Char_8 g_dep_empty[] = "No libraries linked. Click Add... to choose a file."
		Char_8 g_dep_noproj[] = "Open a project to manage dependencies."
		Char_8 g_git_refresh[] = "Refresh"
		Char_8 g_git_stage[] = "Stage"
		Char_8 g_git_unstage[] = "Unstage"
		Char_8 g_git_stageall[] = "Stage All"
		Char_8 g_git_unstageall[] = "Unstage All"
		Char_8 g_git_commit[] = "Commit"
		Char_8 g_git_pull[] = "Pull"
		Char_8 g_git_push[] = "Push"
		Char_8 g_git_init[] = "Initialize"
		Char_8 g_git_branchlab[] = "branch"
		Char_8 g_git_fileslab[] = "CHANGES"
		Char_8 g_git_difflab[] = "DIFF"
		Char_8 g_git_msgph[] = "Commit message"
		Char_8 g_ex_title[] = "EXPLORER"
		Char_8 g_ex_noproj[] = "(no project)"
		Char_8 g_path_buf[512]
		Char_8 g_dlg_name[128]
		Char_8 g_tb_build[] = "Build"
		Char_8 g_tb_run[] = "Run"
		Char_8 g_tb_debug[] = "Debug"
		Char_8 g_tb_stop[] = "Stop"
		Char_8 g_tb_chev[] = "v"
		Char_8 g_msg_lib_launch[] = "Library outputs are built with the Build button.\n"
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
		/* Console / Build text selection. Offsets are bytes in the active log. */
		UInt_64 g_con_focus = 0
		UInt_64 g_con_sel_drag = 0
		UInt_64 g_con_sel_on = 0
		UInt_64 g_con_sel_tab = 0
		UInt_64 g_con_anc = 0
		UInt_64 g_con_car = 0
		UInt_64 g_con_sel_snap = 0
		UInt_64 g_con_seen0 = 0
		UInt_64 g_con_seen1 = 0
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
		/* Bottom panel: Console / Build / Debugger / Git / Dependencies tabs. */
		UInt_64 g_bot_console = 1
		UInt_64 g_bot_build = 1
		UInt_64 g_git_vis = 1
		UInt_64 g_deps_vis = 1
		UInt_64 g_git_need = 1
		/* 0 = Console, 1 = Build, 2 = Debugger, 3 = Git, 4 = Dependencies */
		UInt_64 g_bot_tab = 0
		UInt_64 g_bot_order[5]
		UInt_64 g_bot_drag = 0
		UInt_64 g_bot_drag_id = 0
		UInt_64 g_bot_drag_mx = 0
		UInt_64 g_bot_drag_grab = 0
		UInt_64 g_bot_drag_on = 0
		UInt_64 g_bot_drag_moved = 0
		UInt_64 g_bot_drop_vis = 0
		UInt_64 g_bot_from_vis = 0
		UInt_64 g_bot_settle = 0
		UInt_64 g_bot_settle_x = 0
		UInt_64 g_bot_vis_x[5]
		UInt_64 g_dep_add_x0 = 0
		UInt_64 g_dep_add_y0 = 0
		UInt_64 g_dep_add_w = 0
		UInt_64 g_dep_add_h = 0
		UInt_64 g_dep_add_hot = 0
		UInt_64 g_dep_list_x0 = 0
		UInt_64 g_dep_list_y0 = 0
		UInt_64 g_dep_list_r = 0
		UInt_64 g_dep_list_b = 0
		UInt_64 g_dep_close_x = 0
		UInt_64 g_dep_scroll = 0
		UInt_64 g_dep_hscroll = 0
		UInt_64 g_dep_view = 1
		UInt_64 g_dep_view_w = 1
		UInt_64 g_dep_rows = 0
		UInt_64 g_dep_max_w = 0
		UInt_64 g_dep_sb_v = 0
		UInt_64 g_dep_sb_h = 0
		UInt_64 g_dep_sb_drag = 0
		UInt_64 g_dep_sb_grab = 0
		UInt_64 g_dep_x_hot = 18446744073709551615
		UInt_64 g_git_btn_n = 9
		UInt_64 g_git_btn_x[9]
		UInt_64 g_git_btn_y[9]
		UInt_64 g_git_btn_w[9]
		UInt_64 g_git_btn_h = 0
		UInt_64 g_git_btn_hot = 0
		UInt_64 g_git_msg_x0 = 0
		UInt_64 g_git_msg_y0 = 0
		UInt_64 g_git_msg_w = 0
		UInt_64 g_git_msg_h = 0
		UInt_64 g_git_files_x0 = 0
		UInt_64 g_git_files_y0 = 0
		UInt_64 g_git_files_r = 0
		UInt_64 g_git_files_b = 0
		UInt_64 g_git_diff_x0 = 0
		UInt_64 g_git_diff_y0 = 0
		UInt_64 g_git_diff_r = 0
		UInt_64 g_git_diff_b = 0
		UInt_64 g_git_fscroll = 0
		UInt_64 g_git_dscroll = 0
		UInt_64 g_git_frows = 1
		UInt_64 g_git_drows = 1
		UInt_64 g_git_fview = 1
		UInt_64 g_git_dview = 1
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
			If (s == 0)
				Return 0
			UInt_64 n = 0
			While (n < 256)
			{
				UInt_64 ch = s[n]
				ch = ch & 255
				If (ch == 0)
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
			If (ch >= 65)
			{
				If (ch <= 90)
					Return 1
			}
			If (ch >= 97)
			{
				If (ch <= 122)
					Return 1
			}
			If (ch == 95)
				Return 1
			Return 0
		}

		UInt_64 IsIdentChar(UInt_64 ch)
		{
			If (IsIdentStart(ch) != 0)
				Return 1
			If (ch >= 48)
			{
				If (ch <= 57)
					Return 1
			}
			Return 0
		}

		UInt_64 IsDigitChar(UInt_64 ch)
		{
			If (ch >= 48)
			{
				If (ch <= 57)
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
			Char_8 k15[] = "New"
			Char_8 k16[] = "Del"
			Char_8 k17[] = "DelArr"
			Char_8 k18[] = "Syscall"
			Char_8 k19[] = "FnAddr"
			Char_8 k20[] = "DataAddr"
			Char_8 k21[] = "TypeOf"
			Char_8 k22[] = "IsA"
			Char_8 k23[] = "Alias"
			Char_8 k24[] = "Priv"
			Char_8 k25[] = "Prot"
			Char_8 k26[] = "Mv"
			Char_8 k27[] = "this"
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
			Char_8 b0[] = "True"
			Char_8 b1[] = "False"
			Char_8 b2[] = "Null"
			If (ehs::Libc::StrCmp(w, k0) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k1) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k2) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k3) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k4) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k5) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k6) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k7) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k8) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k9) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k10) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k11) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k12) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k13) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k14) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k15) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k16) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k17) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k18) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k19) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k20) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k21) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k22) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k23) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k24) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k25) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k26) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, k27) == 0)
				Return 1
			If (ehs::Libc::StrCmp(w, t0) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t1) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t2) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t3) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t4) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t5) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t6) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t7) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t8) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t9) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t10) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t11) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t12) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t13) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t14) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, t15) == 0)
				Return 2
			If (ehs::Libc::StrCmp(w, b0) == 0)
				Return 3
			If (ehs::Libc::StrCmp(w, b1) == 0)
				Return 3
			If (ehs::Libc::StrCmp(w, b2) == 0)
				Return 3
			Return 0
		}

		Void DrawHlSpan(UInt_64 x, UInt_64 y, Char_8 *line, UInt_64 start, UInt_64 len, UInt_64 color)
		{
			If (len == 0)
				Return
			UInt_64 end = start + len
			UInt_64 saved = line[end]
			saved = saved & 255
			line[end] = 0
			ehs::Draw::SetBrush(color)
			ehs::Draw::DrawText(x, y, line + start)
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
				If (ch == 0)
					Return
				If (g_hl_block != 0)
				{
					If (ch == 42)
					{
						UInt_64 n = line[i + 1]
						n = n & 255
						If (n == 47)
						{
							g_hl_block = 0
							i = i + 2
							Continue
						}
					}
					++i
					Continue
				}
				If (ch == 47)
				{
					UInt_64 n = line[i + 1]
					n = n & 255
					If (n == 47)
						Return
					If (n == 42)
					{
						g_hl_block = 1
						i = i + 2
						Continue
					}
				}
				If (ch == 34)
				{
					++i
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						If (c2 == 0)
							Return
						If (c2 == 92)
						{
							i = i + 2
							Continue
						}
						++i
						If (c2 == 34)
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
			/* Display column — must match ehs::Buffer::ColAt / caret / click. */
			UInt_64 dispCol = 0
			While (1)
			{
				UInt_64 ch = line[i]
				ch = ch & 255
				If (ch == 0)
					Return

				/* Tab → next TAB_STOP boundary (same as ehs::Buffer::TabAdvance). */
				If (ch == 9)
				{
					UInt_64 adv = ehs::Buffer::TabAdvance(dispCol)
					cx = cx + adv * CHAR_W
					dispCol = dispCol + adv
					++i
					Continue
				}

				/* Continue multi-line block comment. */
				If (g_hl_block != 0)
				{
					UInt_64 start = i
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						If (c2 == 0)
						{
							DrawHlSpan(cx, y, line, start, i - start, COL_CMT)
							Return
						}
						If (c2 == 42)
						{
							UInt_64 n = line[i + 1]
							n = n & 255
							If (n == 47)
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
				If (ch == 35)
				{
					UInt_64 start = i
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						If (c2 == 0)
							Break
						++i
					}
					DrawHlSpan(cx, y, line, start, i - start, COL_PRE)
					Return
				}

				/* // line comment */
				If (ch == 47)
				{
					UInt_64 n = line[i + 1]
					n = n & 255
					If (n == 47)
					{
						UInt_64 start = i
						While (1)
						{
							UInt_64 c2 = line[i]
							c2 = c2 & 255
							If (c2 == 0)
								Break
							++i
						}
						DrawHlSpan(cx, y, line, start, i - start, COL_CMT)
						Return
					}
					If (n == 42)
					{
						UInt_64 start = i
						i = i + 2
						g_hl_block = 1
						While (1)
						{
							UInt_64 c2 = line[i]
							c2 = c2 & 255
							If (c2 == 0)
								Break
							If (c2 == 42)
							{
								UInt_64 n2 = line[i + 1]
								n2 = n2 & 255
								If (n2 == 47)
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
				If (ch == 34)
				{
					UInt_64 start = i
					++i
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						If (c2 == 0)
							Break
						If (c2 == 92)
						{
							i = i + 2
							Continue
						}
						++i
						If (c2 == 34)
							Break
					}
					DrawHlSpan(cx, y, line, start, i - start, COL_STR)
					cx = cx + (i - start) * CHAR_W
					dispCol = dispCol + (i - start)
					Continue
				}

				/* Character literal */
				If (ch == 39)
				{
					UInt_64 start = i
					++i
					UInt_64 c2 = line[i]
					c2 = c2 & 255
					If (c2 == 92)
						i = i + 2
					Elif (c2 != 0)
						++i
					c2 = line[i]
					c2 = c2 & 255
					If (c2 == 39)
						++i
					DrawHlSpan(cx, y, line, start, i - start, COL_STR)
					cx = cx + (i - start) * CHAR_W
					dispCol = dispCol + (i - start)
					Continue
				}

				/* Number (decimal / float / 0x hex) */
				If (IsDigitChar(ch) != 0)
				{
					UInt_64 start = i
					++i
					UInt_64 hex = 0
					UInt_64 sawDot = 0
					If (ch == 48)
					{
						UInt_64 n = line[i]
						n = n & 255
						If (n == 120)
						{
							hex = 1
							++i
						}
						Elif (n == 88)
						{
							hex = 1
							++i
						}
					}
					While (1)
					{
						UInt_64 c2 = line[i]
						c2 = c2 & 255
						If (c2 == 0)
							Break
						If (IsDigitChar(c2) != 0)
						{
							++i
							Continue
						}
						If (hex == 0)
						{
							If (c2 == 46)
							{
								If (sawDot == 0)
								{
									sawDot = 1
									++i
									Continue
								}
							}
						}
						If (c2 == 95)
						{
							++i
							Continue
						}
						If (hex != 0)
						{
							If (c2 >= 97)
							{
								If (c2 <= 102)
								{
									++i
									Continue
								}
							}
							If (c2 >= 65)
							{
								If (c2 <= 70)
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
				If (IsIdentStart(ch) != 0)
				{
					UInt_64 start = i
					Char_8 word[64]
					UInt_64 w = 0
					While (IsIdentChar(line[i] & 255) != 0)
					{
						If (w + 1 < 64)
						{
							word[w] = line[i]
							++w
						}
						++i
					}
					word[w] = 0
					UInt_64 kind = WordKind(word)
					If (kind == 1)
					{
						Char_8 aliasKw[] = "Alias"
						If (ehs::Libc::StrCmp(word, aliasKw) == 0)
						{
							UInt_64 aliasFirst = 1
							UInt_64 p = 0
							While (p < start)
							{
								UInt_64 pc = line[p]
								pc = pc & 255
								If (pc != 32)
								{
									If (pc != 9)
										aliasFirst = 0
								}
								++p
							}
							If (aliasFirst == 0)
								kind = 0
						}
					}
					UInt_64 color = COL_TEXT
					If (kind == 1)
						color = COL_KW
					Elif (kind == 2)
						color = COL_TYPE
					Elif (kind == 3)
						color = COL_KW
					Else
					{
						UInt_64 j = i
						While (1)
						{
							UInt_64 c2 = line[j]
							c2 = c2 & 255
							If (c2 == 32)
							{
								++j
								Continue
							}
							If (c2 == 9)
							{
								++j
								Continue
							}
							If (c2 == 40)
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
				If (ch == 0)
					Return
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		Char_8 *TabPath(UInt_64 i)
		{
			If (i >= g_tab_paths.Size())
			{
				g_path_buf[0] = 0
				Return g_path_buf
			}
			Str_8 *slots = g_tab_paths
			Char_8 *p = slots[i]
			Return p
		}

		Void SetTabPath(UInt_64 i, Char_8 *path)
		{
			Str_8 item
			If (path == 0)
				item = ""
			Else
				item = path
			While (g_tab_paths.Size() <= i)
			{
				Str_8 empty
				empty = ""
				g_tab_paths.Push(empty)
			}
			Str_8 *slots = g_tab_paths
			slots[i] = item
			Return
		}

		Char_8 *TabTitle(UInt_64 i)
		{
			Char_8 *p = TabPath(i)
			UInt_64 n = ehs::Libc::StrLen(p)
			UInt_64 cut = 0
			UInt_64 j = 0
			While (j < n)
			{
				UInt_64 ch = p[j]
				ch = ch & 255
				If (ch == 47)
					cut = j + 1
				++j
			}
			Return p + cut
		}

		UInt_64 PathEndsWith(Char_8 *path, Char_8 *suf)
		{
			If (path == 0)
				Return 0
			If (suf == 0)
				Return 0
			UInt_64 plen = ehs::Libc::StrLen(path)
			UInt_64 slen = ehs::Libc::StrLen(suf)
			/* Empty suffix must not match every path (broke empty-tab persist). */
			If (slen == 0)
				Return 0
			If (slen > plen)
				Return 0
			UInt_64 i = 0
			While (i < slen)
			{
				UInt_64 a = path[plen - slen + i]
				a = a & 255
				UInt_64 b = suf[i]
				b = b & 255
				If (a != b)
					Return 0
				++i
			}
			Return 1
		}

		UInt_64 PathsEqual(Char_8 *a, Char_8 *b)
		{
			If (a == 0)
				Return 0
			If (b == 0)
				Return 0
			UInt_64 cmp = ehs::Libc::StrCmp(a, b)
			If (cmp == 0)
				Return 1
			If (PathEndsWith(a, b) != 0)
				Return 1
			If (PathEndsWith(b, a) != 0)
				Return 1
			Return 0
		}

		UInt_64 FindTabByPath(Char_8 *path)
		{
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				If (PathsEqual(TabPath(i), path) != 0)
					Return i
				++i
			}
			Return DD_NONE
		}

		/* Switch editor tab and load its buffer. */
		Void ActivateTab(UInt_64 id)
		{
			If (id >= g_tab_count)
				Return
			/* Same tab + matching path — skip reload (keeps unsaved edits).
			   Same tab after ApplyProject still needs Load: g_active_tab is
			   already 0 when the first project tab is created. */
			If (id == g_active_tab)
			{
				If (PathsEqual(ehs::Buffer::Path(), TabPath(id)) != 0)
					Return
			}
			If (ehs::Buffer::Modified() != 0)
				ehs::Buffer::Save()
			g_active_tab = id
			ehs::Buffer::Load(TabPath(id))
			SyncExplorerSel()
			g_status_kind = 0
			ehs::FindBar::Blur()
			ehs::Window::MarkDirty()
			PersistProjectSession()
			Return
		}

		/* Close tab idx. Closing the last tab leaves an empty editor (no tab). */
		Void CloseTab(UInt_64 idx)
		{
			If (idx >= g_tab_count)
				Return
			g_tab_drag = 0
			g_tab_drag_on = 0
			g_tab_drag_moved = 0
			g_tab_settle = 0
			ehs::FindBar::Blur()
			If (g_tab_count <= 1)
			{
				g_tab_paths.Clear()
				g_tab_count = 0
				g_active_tab = 0
				If (ehs::Buffer::Modified() != 0)
					ehs::Buffer::Save()
				ehs::Buffer::Clear()
				ehs::Buffer::SetPath(0)
				g_status_kind = 0
				ehs::Window::MarkDirty()
				PersistProjectSession()
				Return
			}
			g_tab_paths.Erase(idx)
			g_tab_count = g_tab_count - 1
			If (g_active_tab == idx)
			{
				If (g_active_tab >= g_tab_count)
					g_active_tab = g_tab_count - 1
				ActivateTab(g_active_tab)
				Return
			}
			If (g_active_tab > idx)
				g_active_tab = g_active_tab - 1
			ehs::Window::MarkDirty()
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
			If (i >= g_tab_count)
				Return 0
			UInt_64 tabTop = MENU_H
			UInt_64 tabBot = MENU_H + TAB_H
			If (my < tabTop)
				Return 0
			If (my >= tabBot)
				Return 0
			UInt_64 cx = TabCloseX(i)
			UInt_64 x1 = TabXAt(i) + TabWAt(i)
			If (mx < cx)
				Return 0
			If (mx >= x1)
				Return 0
			Return 1
		}

		UInt_64 HitTabCloseAt(UInt_64 mx, UInt_64 my)
		{
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				If (HitTabClose(mx, my, i) != 0)
					Return i
				++i
			}
			Return DD_NONE
		}

		/* Focus existing tab or append a new one. */
		Void OpenOrFocusPath(Char_8 *path)
		{
			If (path == 0)
				Return
			UInt_64 found = FindTabByPath(path)
			If (found != DD_NONE)
			{
				ActivateTab(found)
				Return
			}
			If (g_tab_count >= TAB_MAX)
			{
				SetTabPath(g_active_tab, path)
				ActivateTab(g_active_tab)
				Return
			}
			SetTabPath(g_tab_count, path)
			g_tab_count = g_tab_count + 1
			ActivateTab(g_tab_count - 1)
			Return
		}

		/* After OpenOrFocusPath: Arctyx resolves same-file calls only once the callee exists. */
		UInt_64 Load()
		{
			UInt_64 rc = ehs::Draw::Load()
			If (rc != 0)
				Return rc
			ehs::OutLog::Init()
			ehs::BuildLog::Init()
			ehs::Build::Ensure()
			rc = ehs::Editor::Startup()
			If (rc != 0)
				Return rc
			ehs::FindBar::Clear()
			ehs::FindBar::Close()
			g_ui_ready = 1
			g_tab_paths.Clear()
			g_tab_count = 0
			g_active_tab = 0
			g_tab_drag = 0
			g_tab_drag_on = 0
			g_tab_drag_moved = 0
			g_tab_settle = 0
			g_bot_order[0] = 0
			g_bot_order[1] = 1
			g_bot_order[2] = 2
			g_bot_order[3] = 3
			g_bot_order[4] = 4
			g_bot_drag = 0
			g_bot_drag_on = 0
			g_bot_drag_moved = 0
			g_bot_settle = 0
			g_console_h = CONSOLE_H_DEFAULT
			g_con_drag = 0
			g_ex_w = EX_DEFAULT_W
			g_ex_drag = 0
			If (ehs::Project::LoadLast() == 0)
			{
				ApplyProject()
			}
			Else
			{
				Char_8 defProj[] = "ArctyxStudio.arctyx"
				If (ehs::Project::Load(defProj) == 0)
				{
					ApplyProject()
				}
				Else
				{
					ehs::Buffer::Clear()
					ehs::Buffer::SetPath(g_untitled)
					SetConsoleH(ehs::Setup::ConsoleH())
					SetExplorerW(ehs::Setup::ExplorerW())
				}
			}
			Char_8 ready[] = "ArctyxStudio ready - edit, Build, Run\n"
			ehs::OutLog::AppendZ(ready)
			Return 0
		}

		Char_8 *ExPathSlot(UInt_64 i)
		{
			If (i >= g_ex_paths.Size())
			{
				g_path_buf[0] = 0
				Return g_path_buf
			}
			Str_8 *slots = g_ex_paths
			Char_8 *p = slots[i]
			Return p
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
			If (ent == 0)
				Return
			UInt_64 i = 0
			While (i + 1 < 256)
			{
				Char_8 *p = (Char_8 *)(ent + 19 + i)
				UInt_64 ch = p[0]
				ch = ch & 255
				g_ex_name_buf[i] = ch
				If (ch == 0)
					Return
				++i
			}
			g_ex_name_buf[255] = 0
			Return
		}

		UInt_64 ExDirentType(UInt_64 ent)
		{
			If (ent == 0)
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
				If (ch == 0)
					Break
				++n
			}
			UInt_64 i = 0
			While (n + 1 < cap)
			{
				UInt_64 ch = suf[i]
				ch = ch & 255
				dst[n] = ch
				If (ch == 0)
					Return
				++n
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		Void ExJoinRel(Char_8 *out, UInt_64 cap, Char_8 *parent, Char_8 *name)
		{
			If (parent == 0)
			{
				CopyZ(out, name, cap)
				Return
			}
			If (parent[0] == 0)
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
				If (ch == 0)
					Break
				If (ch == 47)
					cut = n + 1
				If (ch == 92)
					cut = n + 1
				++n
			}
			Return rel + cut
		}

		UInt_64 ExNameOk(Char_8 *name)
		{
			If (name == 0)
				Return 0
			If (name[0] == 0)
				Return 0
			UInt_64 i = 0
			While (i < 128)
			{
				UInt_64 ch = name[i]
				ch = ch & 255
				If (ch == 0)
					Break
				If (ch == 47)
					Return 0
				If (ch == 92)
					Return 0
				++i
			}
			If (i == 0)
				Return 0
			Char_8 dot[] = "."
			Char_8 dot2[] = ".."
			If (ehs::Libc::StrCmp(name, dot) == 0)
				Return 0
			If (ehs::Libc::StrCmp(name, dot2) == 0)
				Return 0
			Return 1
		}

		UInt_64 ExIsDirAbs(Char_8 *abs)
		{
			UInt_64 d = ehs::Libc::OpenDir(abs)
			If (d == 0)
				Return 0
			ehs::Libc::CloseDir(d)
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
				If (ca < cb)
					Return 1
				If (ca > cb)
					Return 0
				If (ca == 0)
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
					If (ka < kb)
						swap = 1
					Elif (ka == kb)
					{
						If (ExNameLess(ExTmpName(b), ExTmpName(a)) != 0)
							swap = 1
					}
					If (swap != 0)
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
			If (g_ex_n >= EX_MAX)
				Return
			Str_8 item
			item = rel
			g_ex_paths.Push(item)
			g_ex_kind[g_ex_n] = kind
			g_ex_depth[g_ex_n] = depth
			g_ex_n = g_ex_n + 1
			Return
		}

		Void ExScanDir(Char_8 *rel, UInt_64 depth)
		{
			If (g_ex_n >= EX_MAX)
				Return
			If (depth >= EX_DEPTH_MAX)
				Return
			If (rel[0] == 0)
				CopyZ(g_ex_scan_abs, ehs::Project::Root(), 512)
			Else
				ehs::Project::Join(g_ex_scan_abs, 512, ehs::Project::Root(), rel)
			UInt_64 dir = ehs::Libc::OpenDir(g_ex_scan_abs)
			If (dir == 0)
				Return
			Char_8 parentAbs[512]
			CopyZ(parentAbs, g_ex_scan_abs, 512)
			Char_8 parentRel[256]
			CopyZ(parentRel, rel, 256)
			g_ex_tmp_n = 0
			While (1)
			{
				UInt_64 ent = ehs::Libc::ReadDir(dir)
				If (ent == 0)
					Break
				ExCopyDirentName(ent)
				UInt_64 c0 = g_ex_name_buf[0]
				c0 = c0 & 255
				If (c0 == 0)
					Continue
				If (c0 == 46)
					Continue
				If (g_ex_tmp_n >= EX_DIR_MAX)
					Continue
				ehs::Project::Join(g_ex_scan_child, 512, parentAbs, g_ex_name_buf)
				UInt_64 dt = ExDirentType(ent)
				UInt_64 kind = 0
				If (dt == 4)
					kind = 1
				Elif (dt == 0)
				{
					If (ExIsDirAbs(g_ex_scan_child) != 0)
						kind = 1
				}
				Elif (dt == 10)
				{
					If (ExIsDirAbs(g_ex_scan_child) != 0)
						kind = 1
				}
				CopyZ(ExTmpName(g_ex_tmp_n), g_ex_name_buf, 64)
				g_ex_tmp_kind[g_ex_tmp_n] = kind
				g_ex_tmp_n = g_ex_tmp_n + 1
			}
			ehs::Libc::CloseDir(dir)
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
				If (g_ex_n >= EX_MAX)
					Break
				UInt_64 base = (UInt_64)snap
				Char_8 *nm = (Char_8 *)(base + si * 64)
				ExJoinRel(g_ex_scan_rel, 256, parentRel, nm)
				Char_8 nodeRel[256]
				CopyZ(nodeRel, g_ex_scan_rel, 256)
				UInt_64 kind = snapKind[si]
				ExAddNode(nodeRel, kind, depth)
				If (kind != 0)
					ExScanDir(nodeRel, depth + 1)
				++si
			}
			Return
		}

		Void RebuildExplorer()
		{
			g_ex_paths.Clear()
			g_ex_n = 0
			g_ex_dirty = 0
			If (ehs::Project::Loaded() == 0)
				Return
			Char_8 empty[] = ""
			ExScanDir(empty, 0)
			ExAddLinkedLibraries()
			Return
		}

		Void ExAddLinkedLibraries()
		{
			UInt_64 n = ehs::Project::LibraryCount()
			UInt_64 i = 0
			While (i < n)
			{
				If (g_ex_n >= EX_MAX)
					Return
				Char_8 abs[512]
				CopyZ(abs, ehs::Project::LibraryAbs(i), 512)
				UInt_64 already = 0
				UInt_64 j = 0
				While (j < g_ex_n)
				{
					Char_8 have[512]
					ehs::Project::Join(have, 512, ehs::Project::Root(), ExPathSlot(j))
					If (ehs::Project::PathEqI(have, abs) != 0)
						already = 1
					++j
				}
				If (already == 0)
					ExAddNode(ehs::Project::LibraryRel(i), 0, 0)
				++i
			}
			Return
		}

		Void EnsureExplorer()
		{
			/* Avoid scanning mid-ApplyProject while tabs are still opening. */
			If (g_session_lock != 0)
				Return
			If (g_ex_dirty != 0)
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
			If (idx >= g_ex_n)
			{
				g_path_buf[0] = 0
				Return g_path_buf
			}
			Return ExBaseName(ExPathSlot(idx))
		}

		Char_8 *ExplorerPath(UInt_64 idx)
		{
			EnsureExplorer()
			If (idx >= g_ex_n)
			{
				g_path_buf[0] = 0
				Return g_path_buf
			}
			ehs::Project::Join(g_path_buf, 512, ehs::Project::Root(), ExPathSlot(idx))
			Return g_path_buf
		}

		UInt_64 ExplorerIsDir(UInt_64 idx)
		{
			EnsureExplorer()
			If (idx >= g_ex_n)
				Return 0
			Return g_ex_kind[idx]
		}

		UInt_64 ExplorerDepth(UInt_64 idx)
		{
			EnsureExplorer()
			If (idx >= g_ex_n)
				Return 0
			Return g_ex_depth[idx]
		}

		Char_8 *ExplorerRootLabel()
		{
			If (ehs::Project::Loaded() == 0)
				Return g_ex_noproj
			Return ehs::Project::Name()
		}

		UInt_64 ExplorerSelected(UInt_64 idx)
		{
			Char_8 *cur = ehs::Buffer::Path()
			If (cur == 0)
				Return 0
			If (cur[0] == 0)
				Return 0
			If (ExplorerIsDir(idx) != 0)
				Return 0
			Char_8 want[512]
			CopyZ(want, ExplorerPath(idx), 512)
			If (PathsEqual(cur, want) != 0)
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
				If (ExplorerSelected(i) != 0)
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
			UInt_64 w = ehs::Window::Width()
			UInt_64 dbgW = DebugPanelW()
			UInt_64 reserve = EDITOR_MIN_W + dbgW + SB_EDGE
			If (w <= reserve + EX_MIN_W)
				Return EX_MIN_W
			Return w - reserve
		}

		Void SetExplorerW(UInt_64 ew)
		{
			If (ew < EX_MIN_W)
				ew = EX_MIN_W
			UInt_64 maxW = ExplorerMaxW()
			If (ew > maxW)
				ew = maxW
			g_ex_w = ew
			Return
		}

		UInt_64 ExplorerWidth()
		{
			UInt_64 w = g_ex_w
			If (w < EX_MIN_W)
				w = EX_MIN_W
			UInt_64 maxW = ExplorerMaxW()
			If (w > maxW)
				w = maxW
			Return w
		}

		/* Hit the painted grip strip only (inside the explorer edge). */
		UInt_64 HitExplorerSplit(UInt_64 mx, UInt_64 my)
		{
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 bot = ConsoleTopY()
			If (my < contentTop)
				Return 0
			If (my >= bot)
				Return 0
			UInt_64 ew = ExplorerWidth()
			UInt_64 grip = EX_SPLIT_W
			If (grip > ew)
				grip = ew
			UInt_64 x0 = ew - grip
			If (mx < x0)
				Return 0
			If (mx >= ew)
				Return 0
			Return 1
		}

		/* Open/focus a tab for an explorer file row (double-click only). */
		Void OpenExplorerEntry(UInt_64 idx)
		{
			If (ExplorerIsDir(idx) != 0)
				Return
			Char_8 *path = ExplorerPath(idx)
			g_ex_sel = idx
			If (ehs::Project::IsLibraryPath(path) != 0)
				Return
			OpenOrFocusPath(path)
			Return
		}

		Void SetProjectLinks()
		{
			ehs::Build::ClearLinks()
			UInt_64 n = ehs::Project::LibraryCount()
			UInt_64 i = 0
			While (i < n)
			{
				Char_8 abs[512]
				CopyZ(abs, ehs::Project::LibraryAbs(i), 512)
				ehs::Build::AddLink(abs)
				++i
			}
			Return
		}

		Void AddProjectLibrary()
		{
			If (ehs::Project::Loaded() == 0)
				Return
			If (ehs::Dialog::PickLibraryFile(g_path_buf, 512) != 0)
				Return
			If (ehs::Project::AddLibrary(g_path_buf) != 0)
				Return
			PersistProjectSession()
			MarkExplorerDirty()
			RebuildExplorer()
			ehs::Window::MarkDirty()
			Return
		}

		Void RemoveDepAt(UInt_64 i)
		{
			If (ehs::Project::Loaded() == 0)
				Return
			If (i >= ehs::Project::LibraryCount())
				Return
			Char_8 abs[512]
			CopyZ(abs, ehs::Project::LibraryAbs(i), 512)
			If (ehs::Project::RemoveLibraryAbs(abs) != 0)
				Return
			g_ex_sel = DD_NONE
			If (g_dep_scroll != 0)
			{
				If (g_dep_scroll >= ehs::Project::LibraryCount())
					g_dep_scroll = ehs::Project::LibraryCount()
			}
			PersistProjectSession()
			MarkExplorerDirty()
			RebuildExplorer()
			ehs::Window::MarkDirty()
			Return
		}

		/* Jump editor to a breakpoints-list entry (double-click). */
		Void GotoBreakpointAt(UInt_64 bpi)
		{
			Char_8 *bp = ehs::Breakpoints::PathAt(bpi)
			UInt_64 bln = ehs::Breakpoints::LineAt(bpi)
			If (bp == 0)
				Return
			If (bp[0] == 0)
				Return
			OpenOrFocusPath(bp)
			If (bln == 0)
				bln = 1
			ehs::Buffer::SetCursor(ehs::Buffer::OffsetOfLine(bln))
			ehs::Window::MarkDirty()
			Return
		}

		/* Resolve parent dir for an explorer add control (root or folder row). */
		UInt_64 ExplorerAddDirRel(UInt_64 addId, Char_8 *dirRel, UInt_64 cap)
		{
			dirRel[0] = 0
			If (addId == EX_ADD_ROOT)
				Return 1
			If (addId >= g_ex_n)
				Return 0
			If (ExplorerIsDir(addId) == 0)
				Return 0
			CopyZ(dirRel, ExPathSlot(addId), cap)
			Return 1
		}

		/* "+" next to root or a folder — create a new file in that directory. */
		Void ExplorerAddFile(UInt_64 addId)
		{
			If (ehs::Project::Loaded() == 0)
				Return
			Char_8 dirRel[256]
			If (ExplorerAddDirRel(addId, dirRel, 256) == 0)
				Return
			If (ehs::Dialog::AskFileName(g_dlg_name, 128) != 0)
				Return
			If (ExNameOk(g_dlg_name) == 0)
				Return
			Char_8 rel[256]
			ExJoinRel(rel, 256, dirRel, g_dlg_name)
			Char_8 abs[512]
			ehs::Project::Join(abs, 512, ehs::Project::Root(), rel)
			If (ehs::Project::Exists(abs) != 0)
			{
				OpenOrFocusPath(abs)
				Return
			}
			If (ehs::Project::CreateEmptyFile(abs) != 0)
				Return
			ehs::Project::AddFile(rel)
			PersistProjectSession()
			MarkExplorerDirty()
			RebuildExplorer()
			OpenOrFocusPath(abs)
			SyncExplorerSel()
			ehs::Window::MarkDirty()
			Return
		}

		/* Folder+ button — create a new directory under root or a folder. */
		Void ExplorerAddFolder(UInt_64 addId)
		{
			If (ehs::Project::Loaded() == 0)
				Return
			Char_8 dirRel[256]
			If (ExplorerAddDirRel(addId, dirRel, 256) == 0)
				Return
			If (ehs::Dialog::AskFolderName(g_dlg_name, 128) != 0)
				Return
			If (ExNameOk(g_dlg_name) == 0)
				Return
			Char_8 rel[256]
			ExJoinRel(rel, 256, dirRel, g_dlg_name)
			Char_8 abs[512]
			ehs::Project::Join(abs, 512, ehs::Project::Root(), rel)
			If (ehs::Project::Exists(abs) != 0)
			{
				MarkExplorerDirty()
				RebuildExplorer()
				SyncExplorerSel()
				ehs::Window::MarkDirty()
				Return
			}
			If (ehs::Project::CreateDir(abs) != 0)
				Return
			MarkExplorerDirty()
			RebuildExplorer()
			SyncExplorerSel()
			ehs::Window::MarkDirty()
			Return
		}

		/* Push editor/debugger session into the in-memory project before Save. */
		Void SyncProjectSession()
		{
			If (ehs::Project::Loaded() == 0)
				Return
			ehs::Project::ClearSession()
			ehs::Project::SetBotGit(g_git_vis)
			ehs::Project::SetBotDeps(g_deps_vis)
			ehs::Project::SetBotPanel(g_bot_console, g_bot_build, g_dbg_vis, g_bot_tab)
			ehs::Project::SetBotOrder(g_bot_order[0], g_bot_order[1], g_bot_order[2], g_bot_order[3], g_bot_order[4])
			ehs::Project::SetRunMode(g_run_mode)
			Char_8 rel[256]
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				Char_8 *path = TabPath(i)
				If (PathsEqual(path, g_untitled) == 0)
				{
					If (path[0] != 0)
					{
						ehs::Project::RelFromAbs(path, rel, 256)
						If (rel[0] != 0)
							ehs::Project::AddOpen(rel)
					}
				}
				++i
			}
			If (g_tab_count == 0)
				ehs::Project::SetActiveRel(0)
			Elif (g_active_tab < g_tab_count)
			{
				Char_8 *ap = TabPath(g_active_tab)
				If (PathsEqual(ap, g_untitled) == 0)
				{
					If (ap[0] != 0)
					{
						ehs::Project::RelFromAbs(ap, rel, 256)
						ehs::Project::SetActiveRel(rel)
					}
				}
			}
			UInt_64 bn = ehs::Breakpoints::Count()
			i = 0
			While (i < bn)
			{
				Char_8 *bp = ehs::Breakpoints::PathAt(i)
				UInt_64 ln = ehs::Breakpoints::LineAt(i)
				If (bp != 0)
				{
					If (bp[0] != 0)
					{
						If (ln != 0)
						{
							ehs::Project::RelFromAbs(bp, rel, 256)
							If (rel[0] != 0)
								ehs::Project::AddBreakpoint(rel, ln)
						}
					}
				}
				++i
			}
			Return
		}

		Void PersistProjectSession()
		{
			If (g_session_lock != 0)
				Return
			ehs::Setup::SetPanelSizes(g_console_h, g_ex_w)
			If (ehs::Project::Loaded() == 0)
				Return
			SyncProjectSession()
			ehs::Project::Save(0)
			/* Reload .arctyx into the editor only when that file is the active tab. */
			If (g_tab_count != 0)
			{
				Char_8 *bp = ehs::Buffer::Path()
				If (bp[0] != 0)
				{
					Char_8 *pp = ehs::Project::Path()
					If (PathsEqual(bp, pp) != 0)
						ehs::Buffer::Load(pp)
				}
			}
			Return
		}

		/* After load/create: restore tabs, breakpoints, and console height. */
		Void ApplyProject()
		{
			g_session_lock = 1
			g_tab_paths.Clear()
			g_tab_count = 0
			/* Force ActivateTab to Load even when the new tab index is 0. */
			g_active_tab = DD_NONE
			g_ex_sel = DD_NONE
			g_ex_hot = DD_NONE
			ehs::Breakpoints::ClearAll()
			SetConsoleH(ehs::Setup::ConsoleH())
			SetExplorerW(ehs::Setup::ExplorerW())
			g_bot_console = ehs::Project::BotConsole()
			g_bot_build = ehs::Project::BotBuild()
			g_dbg_vis = ehs::Project::BotDebug()
			g_git_vis = ehs::Project::BotGit()
			g_deps_vis = ehs::Project::BotDeps()
			g_bot_tab = ehs::Project::BotTab()
			g_bot_order[0] = ehs::Project::BotOrderAt(0)
			g_bot_order[1] = ehs::Project::BotOrderAt(1)
			g_bot_order[2] = ehs::Project::BotOrderAt(2)
			g_bot_order[3] = ehs::Project::BotOrderAt(3)
			g_bot_order[4] = ehs::Project::BotOrderAt(4)
			g_run_mode = ehs::Project::RunMode()
			g_git_need = 1
			g_git_fscroll = 0
			g_git_dscroll = 0
			g_dep_scroll = 0
			g_dep_hscroll = 0
			g_ex_scroll = 0
			g_ex_hscroll = 0
			EnsureBotTab()

			UInt_64 n = ehs::Project::OpenCount()
			If (n == 0)
			{
				/* Saved empty tab strip — keep the editor blank. */
				ehs::Buffer::Clear()
				ehs::Buffer::SetPath(0)
				g_active_tab = 0
			}
			Else
			{
				UInt_64 i = 0
				While (i < n)
				{
					CopyZ(g_path_buf, ehs::Project::OpenAbs(i), 512)
					If (g_path_buf[0] != 0)
						OpenOrFocusPath(g_path_buf)
					++i
				}
				CopyZ(g_path_buf, ehs::Project::ActiveAbs(), 512)
				If (g_path_buf[0] != 0)
					OpenOrFocusPath(g_path_buf)
			}

			UInt_64 bn = ehs::Project::BpCount()
			UInt_64 bi = 0
			While (bi < bn)
			{
				CopyZ(g_path_buf, ehs::Project::BpAbs(bi), 512)
				UInt_64 ln = ehs::Project::BpLine(bi)
				If (g_path_buf[0] != 0)
				{
					If (ln != 0)
						ehs::Breakpoints::Add(g_path_buf, ln)
				}
				++bi
			}

			g_session_lock = 0
			MarkExplorerDirty()
			RebuildExplorer()
			SyncExplorerSel()
			ehs::Window::MarkDirty()
			Return
		}

		Void DoCompile()
		{
			ShowBuildPanel()
			If (ehs::Project::Loaded() != 0)
			{
				PersistProjectSession()
				SetProjectLinks()
				ehs::Build::PreferOut(ehs::Project::OutputAbs())
				ehs::Build::CompileProject(ehs::Project::Path())
			}
			Else
			{
				ehs::Build::ClearLinks()
				ehs::Build::CompileBuffer()
			}
			Return
		}

		Void DoRun()
		{
			If (ehs::Build::KindIndex() != 0)
			{
				ShowBuildPanel()
				ehs::BuildLog::AppendZ(g_msg_lib_launch)
				Return
			}
			If (ehs::Project::Loaded() != 0)
				ehs::Build::PreferOut(ehs::Project::OutputAbs())
			ehs::Build::RunOut()
			Return
		}

		UInt_64 BottomOpen()
		{
			If (g_bot_console != 0)
				Return 1
			If (g_bot_build != 0)
				Return 1
			If (g_dbg_vis != 0)
				Return 1
			If (g_git_vis != 0)
				Return 1
			If (g_deps_vis != 0)
				Return 1
			Return 0
		}

		Void EnsureBotTab()
		{
			If (g_bot_tab == 0)
			{
				If (g_bot_console == 0)
				{
					If (g_bot_build != 0)
						g_bot_tab = 1
					Elif (g_dbg_vis != 0)
						g_bot_tab = 2
					Elif (g_git_vis != 0)
						g_bot_tab = 3
					Elif (g_deps_vis != 0)
						g_bot_tab = 4
				}
			}
			Elif (g_bot_tab == 1)
			{
				If (g_bot_build == 0)
				{
					If (g_bot_console != 0)
						g_bot_tab = 0
					Elif (g_dbg_vis != 0)
						g_bot_tab = 2
					Elif (g_git_vis != 0)
						g_bot_tab = 3
					Elif (g_deps_vis != 0)
						g_bot_tab = 4
				}
			}
			Elif (g_bot_tab == 2)
			{
				If (g_dbg_vis == 0)
				{
					If (g_bot_console != 0)
						g_bot_tab = 0
					Elif (g_bot_build != 0)
						g_bot_tab = 1
					Elif (g_git_vis != 0)
						g_bot_tab = 3
					Elif (g_deps_vis != 0)
						g_bot_tab = 4
				}
			}
			Elif (g_bot_tab == 3)
			{
				If (g_git_vis == 0)
				{
					If (g_bot_console != 0)
						g_bot_tab = 0
					Elif (g_bot_build != 0)
						g_bot_tab = 1
					Elif (g_dbg_vis != 0)
						g_bot_tab = 2
					Elif (g_deps_vis != 0)
						g_bot_tab = 4
				}
			}
			Elif (g_deps_vis == 0)
			{
				If (g_bot_console != 0)
					g_bot_tab = 0
				Elif (g_bot_build != 0)
					g_bot_tab = 1
				Elif (g_dbg_vis != 0)
					g_bot_tab = 2
				Elif (g_git_vis != 0)
					g_bot_tab = 3
			}
			Return
		}

		Void ShowConsolePanel()
		{
			g_bot_console = 1
			g_bot_tab = 0
			If (g_console_h < CONSOLE_H_DEFAULT)
				SetConsoleH(CONSOLE_H_DEFAULT)
			PersistProjectSession()
			Return
		}

		Void ShowBuildPanel()
		{
			g_bot_build = 1
			g_bot_tab = 1
			If (g_console_h < CONSOLE_H_DEFAULT)
				SetConsoleH(CONSOLE_H_DEFAULT)
			PersistProjectSession()
			Return
		}

		Void ShowDebugPanel()
		{
			g_dbg_vis = 1
			g_bot_tab = 2
			If (g_console_h < 240)
				SetConsoleH(240)
			PersistProjectSession()
			Return
		}

		Void EnsureGitReady()
		{
			If (g_git_need == 0)
			{
				If (ehs::Git::Ready() != 0)
					Return
			}
			ehs::Git::Refresh()
			g_git_need = 0
			Return
		}

		Void ShowGitPanel()
		{
			g_git_vis = 1
			g_bot_tab = 3
			If (g_console_h < 280)
				SetConsoleH(280)
			EnsureGitReady()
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

		Void CloseGitPanel()
		{
			g_git_vis = 0
			ehs::Git::BlurMsg()
			EnsureBotTab()
			PersistProjectSession()
			Return
		}

		Void ShowDepsPanel()
		{
			g_deps_vis = 1
			g_bot_tab = 4
			If (g_console_h < CONSOLE_H_DEFAULT)
				SetConsoleH(CONSOLE_H_DEFAULT)
			PersistProjectSession()
			Return
		}

		Void CloseDepsPanel()
		{
			g_deps_vis = 0
			EnsureBotTab()
			PersistProjectSession()
			Return
		}

		Void ToggleDebugPanel()
		{
			If (g_dbg_vis != 0)
				CloseDebugPanel()
			Else
				ShowDebugPanel()
			Return
		}

		/* Paint one frame if dirty — used while waiting so Cont doesn't freeze. */
		Void PumpPaint()
		{
			UInt_64 dirty = ehs::Window::TakeDirty()
			If (dirty == 2)
			{
				ehs::Window::BeginFrame()
				Render()
				ehs::Window::Present()
			}
			Elif (dirty == 1)
			{
				RenderChrome()
				DrawDropdowns()
				ehs::Window::PresentRegion(0, 0, ehs::Window::Width(), 420)
			}
			Return
		}

		/* Wait for debuggee stop without starving Wayland (blocking waitpid
		   was killing the Studio window mid-debug). */
		Void WaitDebuggerStop()
		{
			UInt_64 guard = 0
			While (ehs::Debugger::IsRunning() != 0)
			{
				If (ehs::Debugger::Poll() != 0)
					Break
				UInt_64 alive = ehs::Window::PumpWait(16)
				If (alive == 0)
					Break
				/* Clicks (Stop, etc.) must work while Cont/RunTo waits. */
				HandleInput()
				Tick()
				/* Keep Stop/Debug chip in sync while Cont is in flight. */
				ehs::Window::MarkDirty()
				PumpPaint()
				++guard
				If (guard > 6250)
					Break
			}
			If (ehs::Debugger::Pid() == 0)
				ClearDebugView()
			ehs::Window::MarkDirty()
			PumpPaint()
			Return
		}

		Void DoDebugStart()
		{
			If (ehs::Build::KindIndex() != 0)
			{
				ShowBuildPanel()
				ehs::BuildLog::AppendZ(g_msg_lib_launch)
				Return
			}
			/* Compile output → Build; debuggee I/O → Console. */
			ShowBuildPanel()
			g_run_mode = 1
			If (ehs::Project::Loaded() != 0)
			{
				PersistProjectSession()
				SetProjectLinks()
				ehs::Build::PreferOut(ehs::Project::OutputAbs())
				ehs::Build::CompileProject(ehs::Project::Path())
			}
			Else
			{
				ehs::Build::ClearLinks()
				ehs::Build::CompileBuffer()
			}
			Char_8 *exe = ehs::Build::LastExe()
			If (ehs::Debugger::Start(exe) != 0)
			{
				ehs::Window::MarkDirty()
				Return
			}
			ShowConsolePanel()
			ShowDebugPanel()
			/* Auto-run to first gutter BP (attach stop has no editor highlight).
			   Use ehs::Breakpoints::Count — ArmedCount was 0 when plant failed silently. */
			If (ehs::Breakpoints::Count() != 0)
			{
				If (ehs::Debugger::Cont() == 0)
					WaitDebuggerStop()
			}
			SyncDebugLocation()
			ehs::Window::MarkDirty()
			Return
		}

		/* Stop while a debug/run session exists (incl. paused at a BP).
		   Clears back to Run/Debug when the session ends (pid gone). */
		UInt_64 LaunchActive()
		{
			If (ehs::Debugger::Pid() != 0)
				Return 1
			If (ehs::Build::IsRunning() != 0)
				Return 1
			Return 0
		}

		Void DoTerminate()
		{
			If (ehs::Debugger::Pid() != 0)
				ehs::Debugger::Stop()
			If (ehs::Build::IsRunning() != 0)
				ehs::Build::KillRun()
			ClearDebugView()
			SyncDebugLocation()
			ehs::Window::MarkDirty()
			Return
		}

		/* Split-button primary: Stop while a session is active, else launch. */
		Void DoLaunch()
		{
			If (LaunchActive() != 0)
			{
				DoTerminate()
				Return
			}
			If (g_run_mode == 0)
			{
				g_status_kind = 2
				ShowConsolePanel()
				DoRun()
			}
			Else
			{
				g_status_kind = 2
				DoDebugStart()
			}
			Return
		}

		Char_8 *LaunchLabel()
		{
			If (LaunchActive() != 0)
				Return g_tb_stop
			If (g_run_mode == 0)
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
				If (nibble < 10)
					dst[2 + i] = 48 + nibble
				Else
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
				If (nibble < 10)
					dst[i] = 48 + nibble
				Else
					dst[i] = 87 + nibble
				++i
			}
			dst[16] = 0
			Return
		}

		/* Decimal into dst[off..]; no pointer arithmetic (Arctyx stack+offset SEGV). */
		Void FmtU64At(Char_8 *dst, UInt_64 off, UInt_64 v, UInt_64 cap)
		{
			If (cap < 2)
				Return
			If (off >= cap)
				Return
			If (v == 0)
			{
				dst[off] = 48
				If (off + 1 < cap)
					dst[off + 1] = 0
				Return
			}
			Char_8 tmp[24]
			UInt_64 n = 0
			UInt_64 x = v
			While (x != 0)
			{
				If (n >= 20)
					Break
				tmp[n] = 48 + (x % 10)
				++n
				x = x / 10
			}
			UInt_64 i = 0
			While (i < n)
			{
				If (off + i + 1 >= cap)
					Break
				dst[off + i] = tmp[n - 1 - i]
				++i
			}
			If (off + i < cap)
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
			If (path == 0)
				Return g_path_base
			UInt_64 base = 0
			UInt_64 i = 0
			While (i < 512)
			{
				UInt_64 ch = path[i]
				ch = ch & 255
				If (ch == 0)
					Break
				If (ch == 47)
					base = i + 1
				++i
			}
			UInt_64 j = 0
			While (j + 1 < 256)
			{
				UInt_64 ch2 = path[base + j]
				ch2 = ch2 & 255
				g_path_base[j] = ch2
				If (ch2 == 0)
					Break
				++j
			}
			g_path_base[255] = 0
			Return g_path_base
		}

		UInt_64 HitDebugBtn(UInt_64 mx, UInt_64 my)
		{
			If (g_dbg_vis == 0)
				Return 0
			If (g_bot_tab != 2)
				Return 0
			UInt_64 x0 = g_dbg_panel_x0
			UInt_64 pw = g_dbg_panel_w
			If (pw == 0)
				Return 0
			If (mx < x0)
				Return 0
			If (mx >= x0 + pw)
				Return 0
			If (my < g_dbg_content_y0)
				Return 0
			If (my >= g_dbg_content_y1)
				Return 0

			/* Regs checkbox → 502 (before other hits so the small target wins). */
			If (g_dbg_regs_ck_w != 0)
			{
				If (mx >= g_dbg_regs_ck_x0)
				{
					If (mx < g_dbg_regs_ck_x0 + g_dbg_regs_ck_w)
					{
						If (my >= g_dbg_regs_ck_y0)
						{
							If (my < g_dbg_regs_ck_y0 + g_dbg_regs_ck_h)
								Return 502
						}
					}
				}
			}

			/* Action buttons — Cont / Into / Over / Pause icon squares. */
			If (g_dbg_btn_n != 0)
			{
				UInt_64 gap = g_dbg_btn_gap
				UInt_64 bh = g_dbg_btn_h
				UInt_64 bw = g_dbg_btn_w
				UInt_64 i = 0
				While (i < g_dbg_btn_n)
				{
					UInt_64 bx = g_dbg_btn_x0 + i * (bw + gap)
					UInt_64 by = g_dbg_btn_y0
					If (mx >= bx)
					{
						If (mx < bx + bw)
						{
							If (my >= by)
							{
								If (my < by + bh)
									Return i + 1
							}
						}
					}
					++i
				}
			}

			/* ClrBP in BREAKPOINTS header → 6. */
			If (g_dbg_clr_w != 0)
			{
				If (mx >= g_dbg_clr_x0)
				{
					If (mx < g_dbg_clr_x0 + g_dbg_clr_w)
					{
						If (my >= g_dbg_clr_y0)
						{
							If (my < g_dbg_clr_y0 + g_dbg_clr_h)
								Return 6
						}
					}
				}
			}

			/* Stack frames → 200 + index (accounts for vertical scroll). */
			If (HitStackList(mx, my) != 0)
			{
				UInt_64 fn = ehs::Debugger::FrameCount()
				If (fn != 0)
				{
					If (g_dbg_fr_h != 0)
					{
						UInt_64 rel = my - g_stack_list_y0
						UInt_64 fi = g_stack_vscroll + rel / g_dbg_fr_h
						If (fi < fn)
							Return 200 + fi
					}
				}
			}

			/* Watch Add button → 500; identifier field → 501. */
			If (g_dbg_watch_in_h != 0)
			{
				If (my >= g_dbg_watch_in_y0)
				{
					If (my < g_dbg_watch_in_y0 + g_dbg_watch_in_h)
					{
						If (mx >= g_dbg_watch_add_x0)
						{
							If (mx < g_dbg_watch_add_x0 + g_dbg_watch_add_w)
								Return 500
						}
						If (mx >= g_dbg_watch_in_x0)
						{
							If (mx < g_dbg_watch_in_x0 + g_dbg_watch_in_w)
								Return 501
						}
					}
				}
			}

			/* Watch rows → 300 + local index (accounts for vertical scroll).
			   Type dropdown owns the pointer — do not hover-highlight rows. */
			If (g_watch_ty_dd == 0)
			{
				If (HitWatchList(mx, my) != 0)
				{
					UInt_64 ln = ehs::Debugger::WatchViewCount()
					If (ln != 0)
					{
						If (g_dbg_watch_h != 0)
						{
							UInt_64 rel = my - g_watch_list_y0
							UInt_64 wi = g_watch_vscroll + rel / g_dbg_watch_h
							If (wi < ln)
								Return 300 + wi
						}
					}
				}
			}

			/* Breakpoint rows → 100 + index (accounts for vertical scroll). */
			If (HitBpList(mx, my) != 0)
			{
				UInt_64 bpn = ehs::Breakpoints::Count()
				If (bpn != 0)
				{
					If (g_dbg_bp_h != 0)
					{
						UInt_64 rel = my - g_bp_list_y0
						UInt_64 bi = g_bp_vscroll + rel / g_dbg_bp_h
						If (bi < bpn)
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
			ehs::Draw::SetBrush(COL_MUTED)
			ehs::Draw::DrawTextHScroll(x, y, name, g_watch_hscroll)
			ehs::Draw::SetBrush(COL_TEXT)
			ehs::Draw::DrawTextHScroll(x + 5 * CHAR_W, y, hex, g_watch_hscroll)
			Return
		}

		UInt_64 WatchContentRows()
		{
			UInt_64 n = ehs::Debugger::WatchViewCount()
			If (g_watch_regs == 1)
			{
				If (ehs::Debugger::HaveRegs() != 0)
					n = n + 18
				Else
					n = n + 1
			}
			Elif (n == 0)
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

		/* FillRect ignores SetClip, so scrolled size boxes must be clipped here. */
		Void DrawWatchHScrollRect(UInt_64 originX, UInt_64 y, UInt_64 rw, UInt_64 rh, UInt_64 color, UInt_64 clipL, UInt_64 clipR)
		{
			If (rw == 0)
				Return
			If (rh == 0)
				Return
			UInt_64 originR = originX + rw
			If (originR <= g_watch_hscroll)
				Return
			UInt_64 drawL = clipL
			If (originX >= g_watch_hscroll)
				drawL = originX - g_watch_hscroll
			UInt_64 drawR = originR - g_watch_hscroll
			If (drawL < clipL)
				drawL = clipL
			If (drawR > clipR)
				drawR = clipR
			If (drawR <= drawL)
				Return
			ehs::Draw::FillRect(drawL, y, drawR - drawL, rh, color)
			Return
		}

		UInt_64 WatchContentMaxW()
		{
			UInt_64 cw = CHAR_W
			UInt_64 maxw = 40 * cw
			UInt_64 ln = ehs::Debugger::WatchViewCount()
			UInt_64 i = 0
			While (i < ln)
			{
				UInt_64 li = ehs::Debugger::WatchViewLocal(i)
				UInt_64 nw = 2 + TextW(ehs::Debugger::WatchViewName(i))
				nw = nw + ehs::Debugger::WatchViewDepth(i) * 2 * cw
				If (ehs::Debugger::WatchViewCanHeapSize(i) != 0)
					nw = WatchSizeColX() + WatchSizeColW() + 2
				If (nw > maxw)
					maxw = nw
				UInt_64 tw = WatchTypeColX() + TextW(ehs::Debugger::WatchViewType(i)) + cw
				If (tw > maxw)
					maxw = tw
				UInt_64 vw = WatchValColX() + TextW(ehs::Debugger::WatchViewValue(i)) + 4 * cw
				If (vw > maxw)
					maxw = vw
				++i
			}
			If (g_watch_regs == 1)
			{
				UInt_64 rw = 22 * cw
				If (rw > maxw)
					maxw = rw
			}
			Return maxw
		}

		UInt_64 WatchMaxVScroll()
		{
			If (g_watch_rows > g_watch_view_rows)
				Return g_watch_rows - g_watch_view_rows
			Return 0
		}

		UInt_64 WatchMaxHScroll()
		{
			If (g_watch_max_w > g_watch_view_w)
				Return g_watch_max_w - g_watch_view_w
			Return 0
		}

		Void ClampWatchScroll()
		{
			UInt_64 maxv = WatchMaxVScroll()
			If (g_watch_vscroll > maxv)
				g_watch_vscroll = maxv
			UInt_64 mh = WatchMaxHScroll()
			If (g_watch_hscroll > mh)
				g_watch_hscroll = mh
			Return
		}

		UInt_64, UInt_64 WatchSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_watch_rows
			UInt_64 view = g_watch_view_rows
			UInt_64 maxSy = WatchMaxVScroll()
			UInt_64 th = trackH
			If (rows != 0)
				th = (trackH * view) / rows
			If (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			If (th > trackH)
				th = trackH
			If (maxSy != 0)
			{
				If (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			If (maxSy != 0)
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
			If (cols != 0)
				tw = (trackW * view) / cols
			If (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			If (tw > trackW)
				tw = trackW
			If (maxSx != 0)
			{
				If (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			If (maxSx != 0)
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
			If (g_watch_list_b > g_watch_list_y0)
				trackH = g_watch_list_b - g_watch_list_y0
			UInt_64 thy, thh = WatchSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = WatchMaxVScroll()
			UInt_64 range = 0
			If (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			If (my > g_watch_sb_grab + trackY0)
				rel = my - g_watch_sb_grab - trackY0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSy != 0)
					next = (rel * maxSy) / range
			}
			If (next > maxSy)
				next = maxSy
			If (next == g_watch_vscroll)
				Return
			g_watch_vscroll = next
			ehs::Window::MarkDirty()
			Return
		}

		Void ScrollWatchFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_watch_list_x0
			UInt_64 trackW = 1
			If (g_watch_list_r > g_watch_list_x0)
				trackW = g_watch_list_r - g_watch_list_x0
			UInt_64 thx, thw = WatchSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = WatchMaxHScroll()
			UInt_64 range = 0
			If (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			If (mx > g_watch_sb_grab + trackX0)
				rel = mx - g_watch_sb_grab - trackX0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSx != 0)
					next = (rel * maxSx) / range
			}
			If (next > maxSx)
				next = maxSx
			If (next == g_watch_hscroll)
				Return
			g_watch_hscroll = next
			ehs::Window::MarkDirty()
			Return
		}

		/* 0=none, 1=vertical, 2=horizontal */
		UInt_64 HitWatchScrollbar(UInt_64 mx, UInt_64 my)
		{
			If (g_watch_sb_v == 0)
			{
				If (g_watch_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_watch_list_r
			UInt_64 lb = g_watch_list_b
			UInt_64 sbR = lr
			If (g_watch_sb_v != 0)
				sbR = lr + SB_THICK
			If (g_watch_sb_v != 0)
			{
				If (mx >= lr)
				{
					If (mx < sbR)
					{
						If (my >= g_watch_list_y0)
						{
							If (my < lb)
								Return 1
						}
					}
				}
			}
			If (g_watch_sb_h != 0)
			{
				If (my >= lb)
				{
					If (my < lb + SB_THICK)
					{
						If (mx >= g_watch_list_x0)
						{
							If (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		UInt_64 HitWatchList(UInt_64 mx, UInt_64 my)
		{
			If (g_watch_list_r <= g_watch_list_x0)
				Return 0
			If (mx < g_watch_list_x0)
				Return 0
			If (mx >= g_watch_list_r)
				Return 0
			If (my < g_watch_list_y0)
				Return 0
			If (my >= g_watch_list_b)
				Return 0
			Return 1
		}

		/* Stack / BP / console scroll — keep helpers ≤6 args (Arctyx ABI). */
		UInt_64 StackMaxVScroll()
		{
			If (g_stack_rows > g_stack_view_rows)
				Return g_stack_rows - g_stack_view_rows
			Return 0
		}

		UInt_64 StackMaxHScroll()
		{
			If (g_stack_max_w > g_stack_view_w)
				Return g_stack_max_w - g_stack_view_w
			Return 0
		}

		Void ClampStackScroll()
		{
			UInt_64 maxv = StackMaxVScroll()
			If (g_stack_vscroll > maxv)
				g_stack_vscroll = maxv
			UInt_64 mh = StackMaxHScroll()
			If (g_stack_hscroll > mh)
				g_stack_hscroll = mh
			Return
		}

		UInt_64, UInt_64 StackSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_stack_rows
			UInt_64 view = g_stack_view_rows
			UInt_64 maxSy = StackMaxVScroll()
			UInt_64 th = trackH
			If (rows != 0)
				th = (trackH * view) / rows
			If (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			If (th > trackH)
				th = trackH
			If (maxSy != 0)
			{
				If (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			If (maxSy != 0)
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
			If (cols != 0)
				tw = (trackW * view) / cols
			If (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			If (tw > trackW)
				tw = trackW
			If (maxSx != 0)
			{
				If (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			If (maxSx != 0)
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
			If (g_stack_list_b > g_stack_list_y0)
				trackH = g_stack_list_b - g_stack_list_y0
			UInt_64 thy, thh = StackSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = StackMaxVScroll()
			UInt_64 range = 0
			If (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			If (my > g_stack_sb_grab + trackY0)
				rel = my - g_stack_sb_grab - trackY0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSy != 0)
					next = (rel * maxSy) / range
			}
			If (next > maxSy)
				next = maxSy
			If (next == g_stack_vscroll)
				Return
			g_stack_vscroll = next
			ehs::Window::MarkDirty()
			Return
		}

		Void ScrollStackFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_stack_list_x0
			UInt_64 trackW = 1
			If (g_stack_list_r > g_stack_list_x0)
				trackW = g_stack_list_r - g_stack_list_x0
			UInt_64 thx, thw = StackSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = StackMaxHScroll()
			UInt_64 range = 0
			If (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			If (mx > g_stack_sb_grab + trackX0)
				rel = mx - g_stack_sb_grab - trackX0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSx != 0)
					next = (rel * maxSx) / range
			}
			If (next > maxSx)
				next = maxSx
			If (next == g_stack_hscroll)
				Return
			g_stack_hscroll = next
			ehs::Window::MarkDirty()
			Return
		}

		UInt_64 HitStackScrollbar(UInt_64 mx, UInt_64 my)
		{
			If (g_stack_sb_v == 0)
			{
				If (g_stack_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_stack_list_r
			UInt_64 lb = g_stack_list_b
			UInt_64 sbR = lr
			If (g_stack_sb_v != 0)
				sbR = lr + SB_THICK
			If (g_stack_sb_v != 0)
			{
				If (mx >= lr)
				{
					If (mx < sbR)
					{
						If (my >= g_stack_list_y0)
						{
							If (my < lb)
								Return 1
						}
					}
				}
			}
			If (g_stack_sb_h != 0)
			{
				If (my >= lb)
				{
					If (my < lb + SB_THICK)
					{
						If (mx >= g_stack_list_x0)
						{
							If (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		UInt_64 HitStackList(UInt_64 mx, UInt_64 my)
		{
			If (g_stack_list_r <= g_stack_list_x0)
				Return 0
			If (mx < g_stack_list_x0)
				Return 0
			If (mx >= g_stack_list_r)
				Return 0
			If (my < g_stack_list_y0)
				Return 0
			If (my >= g_stack_list_b)
				Return 0
			Return 1
		}

		UInt_64 StackContentRows()
		{
			UInt_64 n = ehs::Debugger::FrameCount()
			If (n == 0)
				n = 1
			Return n
		}

		UInt_64 StackContentMaxW()
		{
			UInt_64 cw = CHAR_W
			UInt_64 maxw = 18 * cw
			UInt_64 fn = ehs::Debugger::FrameCount()
			If (fn == 0)
			{
				Char_8 ns[] = "(stop to unwind)"
				UInt_64 ew = TextW(ns)
				If (ew > maxw)
					maxw = ew
				Return maxw
			}
			UInt_64 i = 0
			While (i < fn)
			{
				UInt_64 tw = 2 + TextW(ehs::Debugger::FrameLabel(i))
				If (tw > maxw)
					maxw = tw
				++i
			}
			Return maxw
		}

		UInt_64 BpMaxVScroll()
		{
			If (g_bp_rows > g_bp_view_rows)
				Return g_bp_rows - g_bp_view_rows
			Return 0
		}

		UInt_64 BpMaxHScroll()
		{
			If (g_bp_max_w > g_bp_view_w)
				Return g_bp_max_w - g_bp_view_w
			Return 0
		}

		Void ClampBpScroll()
		{
			UInt_64 maxv = BpMaxVScroll()
			If (g_bp_vscroll > maxv)
				g_bp_vscroll = maxv
			UInt_64 mh = BpMaxHScroll()
			If (g_bp_hscroll > mh)
				g_bp_hscroll = mh
			Return
		}

		UInt_64, UInt_64 BpSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_bp_rows
			UInt_64 view = g_bp_view_rows
			UInt_64 maxSy = BpMaxVScroll()
			UInt_64 th = trackH
			If (rows != 0)
				th = (trackH * view) / rows
			If (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			If (th > trackH)
				th = trackH
			If (maxSy != 0)
			{
				If (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			If (maxSy != 0)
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
			If (cols != 0)
				tw = (trackW * view) / cols
			If (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			If (tw > trackW)
				tw = trackW
			If (maxSx != 0)
			{
				If (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			If (maxSx != 0)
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
			If (g_bp_list_b > g_bp_list_y0)
				trackH = g_bp_list_b - g_bp_list_y0
			UInt_64 thy, thh = BpSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = BpMaxVScroll()
			UInt_64 range = 0
			If (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			If (my > g_bp_sb_grab + trackY0)
				rel = my - g_bp_sb_grab - trackY0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSy != 0)
					next = (rel * maxSy) / range
			}
			If (next > maxSy)
				next = maxSy
			If (next == g_bp_vscroll)
				Return
			g_bp_vscroll = next
			ehs::Window::MarkDirty()
			Return
		}

		Void ScrollBpFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_bp_list_x0
			UInt_64 trackW = 1
			If (g_bp_list_r > g_bp_list_x0)
				trackW = g_bp_list_r - g_bp_list_x0
			UInt_64 thx, thw = BpSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = BpMaxHScroll()
			UInt_64 range = 0
			If (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			If (mx > g_bp_sb_grab + trackX0)
				rel = mx - g_bp_sb_grab - trackX0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSx != 0)
					next = (rel * maxSx) / range
			}
			If (next > maxSx)
				next = maxSx
			If (next == g_bp_hscroll)
				Return
			g_bp_hscroll = next
			ehs::Window::MarkDirty()
			Return
		}

		UInt_64 HitBpScrollbar(UInt_64 mx, UInt_64 my)
		{
			If (g_bp_sb_v == 0)
			{
				If (g_bp_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_bp_list_r
			UInt_64 lb = g_bp_list_b
			UInt_64 sbR = lr
			If (g_bp_sb_v != 0)
				sbR = lr + SB_THICK
			If (g_bp_sb_v != 0)
			{
				If (mx >= lr)
				{
					If (mx < sbR)
					{
						If (my >= g_bp_list_y0)
						{
							If (my < lb)
								Return 1
						}
					}
				}
			}
			If (g_bp_sb_h != 0)
			{
				If (my >= lb)
				{
					If (my < lb + SB_THICK)
					{
						If (mx >= g_bp_list_x0)
						{
							If (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		UInt_64 HitBpList(UInt_64 mx, UInt_64 my)
		{
			If (g_bp_list_r <= g_bp_list_x0)
				Return 0
			If (mx < g_bp_list_x0)
				Return 0
			If (mx >= g_bp_list_r)
				Return 0
			If (my < g_bp_list_y0)
				Return 0
			If (my >= g_bp_list_b)
				Return 0
			Return 1
		}

		UInt_64 BpContentRows()
		{
			UInt_64 n = ehs::Breakpoints::Count()
			If (n == 0)
				n = 1
			Return n
		}

		UInt_64 BpContentMaxW()
		{
			UInt_64 cw = CHAR_W
			UInt_64 maxw = 16 * cw
			UInt_64 bpn = ehs::Breakpoints::Count()
			If (bpn == 0)
			{
				Char_8 none[] = "click gutter to set"
				UInt_64 ew = TextW(none)
				If (ew > maxw)
					maxw = ew
				Return maxw
			}
			UInt_64 i = 0
			While (i < bpn)
			{
				Char_8 *bp = ehs::Breakpoints::PathAt(i)
				Char_8 *bn = PathBase(bp)
				UInt_64 tw = cw + TextW(bn) + 8 * cw
				If (tw > maxw)
					maxw = tw
				++i
			}
			Return maxw
		}

		UInt_64 ConMaxVScroll()
		{
			If (g_con_rows > g_con_view_rows)
				Return g_con_rows - g_con_view_rows
			Return 0
		}

		UInt_64 ConMaxHScroll()
		{
			If (g_con_max_w > g_con_view_w)
				Return g_con_max_w - g_con_view_w
			Return 0
		}

		Void ClampConScroll()
		{
			UInt_64 maxv = ConMaxVScroll()
			If (g_con_vscroll > maxv)
				g_con_vscroll = maxv
			UInt_64 mh = ConMaxHScroll()
			If (g_con_hscroll > mh)
				g_con_hscroll = mh
			Return
		}

		Void ConUpdateFollow()
		{
			UInt_64 maxv = ConMaxVScroll()
			If (g_con_vscroll >= maxv)
				g_con_follow = 1
			Else
				g_con_follow = 0
			Return
		}

		Void ConApplyFollow()
		{
			If (g_con_follow != 0)
				g_con_vscroll = ConMaxVScroll()
			Return
		}

		UInt_64, UInt_64 ConSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_con_rows
			UInt_64 view = g_con_view_rows
			UInt_64 maxSy = ConMaxVScroll()
			UInt_64 th = trackH
			If (rows != 0)
				th = (trackH * view) / rows
			If (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			If (th > trackH)
				th = trackH
			If (maxSy != 0)
			{
				If (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			If (maxSy != 0)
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
			If (cols != 0)
				tw = (trackW * view) / cols
			If (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			If (tw > trackW)
				tw = trackW
			If (maxSx != 0)
			{
				If (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			If (maxSx != 0)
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
			If (g_con_list_b > g_con_list_y0)
				trackH = g_con_list_b - g_con_list_y0
			UInt_64 thy, thh = ConSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = ConMaxVScroll()
			UInt_64 range = 0
			If (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			If (my > g_con_sb_grab + trackY0)
				rel = my - g_con_sb_grab - trackY0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSy != 0)
					next = (rel * maxSy) / range
			}
			If (next > maxSy)
				next = maxSy
			If (next == g_con_vscroll)
				Return
			g_con_vscroll = next
			ConUpdateFollow()
			ehs::Window::MarkDirty()
			Return
		}

		Void ScrollConFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_con_list_x0
			UInt_64 trackW = 1
			If (g_con_list_r > g_con_list_x0)
				trackW = g_con_list_r - g_con_list_x0
			UInt_64 thx, thw = ConSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = ConMaxHScroll()
			UInt_64 range = 0
			If (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			If (mx > g_con_sb_grab + trackX0)
				rel = mx - g_con_sb_grab - trackX0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSx != 0)
					next = (rel * maxSx) / range
			}
			If (next > maxSx)
				next = maxSx
			If (next == g_con_hscroll)
				Return
			g_con_hscroll = next
			ehs::Window::MarkDirty()
			Return
		}

		UInt_64 HitConScrollbar(UInt_64 mx, UInt_64 my)
		{
			If (g_con_sb_v == 0)
			{
				If (g_con_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_con_list_r
			UInt_64 lb = g_con_list_b
			UInt_64 sbR = lr
			If (g_con_sb_v != 0)
				sbR = lr + SB_THICK
			If (g_con_sb_v != 0)
			{
				If (mx >= lr)
				{
					If (mx < sbR)
					{
						If (my >= g_con_list_y0)
						{
							If (my < lb)
								Return 1
						}
					}
				}
			}
			If (g_con_sb_h != 0)
			{
				If (my >= lb)
				{
					If (my < lb + SB_THICK)
					{
						If (mx >= g_con_list_x0)
						{
							If (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		UInt_64 HitConList(UInt_64 mx, UInt_64 my)
		{
			If (g_con_list_r <= g_con_list_x0)
				Return 0
			If (mx < g_con_list_x0)
				Return 0
			If (mx >= g_con_list_r)
				Return 0
			If (my < g_con_list_y0)
				Return 0
			If (my >= g_con_list_b)
				Return 0
			Return 1
		}

		UInt_64 ConContentRows()
		{
			UInt_64 n = 0
			If (g_bot_tab == 1)
				n = ehs::BuildLog::LineCount()
			Else
				n = ehs::OutLog::LineCount()
			If (n == 0)
				n = 1
			Return n
		}

		UInt_64 ConContentMaxW()
		{
			UInt_64 cw = CHAR_W
			UInt_64 cols = 0
			UInt_64 len = 0
			If (g_bot_tab == 1)
			{
				cols = ehs::BuildLog::MaxCols()
				len = ehs::BuildLog::Len()
			}
			Else
			{
				cols = ehs::OutLog::MaxCols()
				len = ehs::OutLog::Len()
			}
			If (cols == 0)
				cols = 1
			UInt_64 maxw = PAD + cols * cw
			Char_8 empty[] = "(no output yet)"
			UInt_64 ew = PAD + TextW(empty)
			If (len == 0)
			{
				If (ew > maxw)
					maxw = ew
			}
			Return maxw
		}

		UInt_64 ConLogLen(UInt_64 tab)
		{
			If (tab == 1)
				Return ehs::BuildLog::Len()
			Return ehs::OutLog::Len()
		}

		UInt_64 ConLogData(UInt_64 tab)
		{
			If (tab == 1)
				Return ehs::BuildLog::Data()
			Return ehs::OutLog::Data()
		}

		UInt_64 ConLogLines(UInt_64 tab)
		{
			If (tab == 1)
				Return ehs::BuildLog::LineCount()
			Return ehs::OutLog::LineCount()
		}

		Void ConClearSel()
		{
			g_con_sel_on = 0
			g_con_sel_drag = 0
			g_con_anc = 0
			g_con_car = 0
			g_con_sel_snap = 0
			Return
		}

		Void ConBlur()
		{
			g_con_focus = 0
			ConClearSel()
			Return
		}

		UInt_64 ConSelLo()
		{
			If (g_con_anc < g_con_car)
				Return g_con_anc
			Return g_con_car
		}

		UInt_64 ConSelHi()
		{
			If (g_con_anc > g_con_car)
				Return g_con_anc
			Return g_con_car
		}

		UInt_64 ConHasSel()
		{
			If (g_con_sel_on == 0)
				Return 0
			If (g_bot_tab > 1)
				Return 0
			If (g_con_sel_tab != g_bot_tab)
				Return 0
			If (g_con_anc == g_con_car)
				Return 0
			Return 1
		}

		UInt_64 ConFocused()
		{
			If (g_con_focus == 0)
				Return 0
			If (g_bot_tab > 1)
				Return 0
			Return 1
		}

		Void ConSyncSel()
		{
			UInt_64 live0 = ConLogLen(0)
			UInt_64 live1 = ConLogLen(1)
			If (live0 < g_con_seen0)
			{
				If (g_con_sel_tab == 0)
					ConClearSel()
			}
			If (live1 < g_con_seen1)
			{
				If (g_con_sel_tab == 1)
					ConClearSel()
			}
			g_con_seen0 = live0
			g_con_seen1 = live1
			If (g_con_sel_on != 0)
			{
				UInt_64 live = ConLogLen(g_con_sel_tab)
				If (g_con_anc > live)
					g_con_anc = live
				If (g_con_car > live)
					g_con_car = live
				If (g_con_anc == g_con_car)
					g_con_sel_on = 0
			}
			Return
		}

		UInt_64 ConLineStart(UInt_64 tab, UInt_64 idx)
		{
			UInt_64 data = ConLogData(tab)
			UInt_64 len = ConLogLen(tab)
			If (data == 0)
				Return 0
			Char_8 *p = (Char_8 *)data
			UInt_64 line = 0
			UInt_64 i = 0
			While (i < len)
			{
				If (line == idx)
					Return i
				UInt_64 ch = p[i]
				ch = ch & 255
				++i
				If (ch == 10)
					line = line + 1
			}
			Return len
		}

		UInt_64 ConLineEnd(UInt_64 tab, UInt_64 idx)
		{
			UInt_64 data = ConLogData(tab)
			UInt_64 len = ConLogLen(tab)
			UInt_64 i = ConLineStart(tab, idx)
			If (data == 0)
				Return 0
			Char_8 *p = (Char_8 *)data
			While (i < len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				If (ch == 10)
					Return i
				++i
			}
			Return len
		}

		UInt_64 ConOffsetAt(UInt_64 mx, UInt_64 my)
		{
			UInt_64 tab = g_bot_tab
			UInt_64 len = ConLogLen(tab)
			If (len == 0)
				Return 0
			UInt_64 nlines = ConLogLines(tab)
			If (nlines == 0)
				Return 0
			UInt_64 line = g_con_vscroll
			If (my > g_con_list_y0)
			{
				UInt_64 relY = my - g_con_list_y0
				line = g_con_vscroll + relY / LINE_H
			}
			If (line >= nlines)
				line = nlines - 1
			UInt_64 origin = g_con_list_x0 + PAD
			UInt_64 col = 0
			UInt_64 px = mx + g_con_hscroll
			If (px > origin)
				col = (px - origin + CHAR_W / 2) / CHAR_W
			UInt_64 ls = ConLineStart(tab, line)
			UInt_64 le = ConLineEnd(tab, line)
			UInt_64 cols = 0
			If (le > ls)
				cols = le - ls
			If (col > cols)
				col = cols
			Return ls + col
		}

		UInt_64 ConIsWord(UInt_64 ch)
		{
			ch = ch & 255
			If (ch >= 48)
			{
				If (ch <= 57)
					Return 1
			}
			If (ch >= 65)
			{
				If (ch <= 90)
					Return 1
			}
			If (ch >= 97)
			{
				If (ch <= 122)
					Return 1
			}
			If (ch == 95)
				Return 1
			Return 0
		}

		Void ConSelectWord(UInt_64 off)
		{
			UInt_64 tab = g_bot_tab
			UInt_64 data = ConLogData(tab)
			UInt_64 len = ConLogLen(tab)
			If (data == 0)
				Return
			If (len == 0)
				Return
			If (off > len)
				off = len
			Char_8 *p = (Char_8 *)data
			UInt_64 a = off
			UInt_64 b = off
			If (a > 0)
			{
				UInt_64 prev = p[a - 1]
				If (ConIsWord(prev) != 0)
				{
					While (a > 0)
					{
						UInt_64 ch = p[a - 1]
						If (ConIsWord(ch) == 0)
							Break
						a = a - 1
					}
				}
			}
			While (b < len)
			{
				UInt_64 ch2 = p[b]
				If (ConIsWord(ch2) == 0)
					Break
				b = b + 1
			}
			g_con_sel_tab = tab
			g_con_anc = a
			g_con_car = b
			g_con_sel_on = 1
			g_con_sel_snap = len
			If (a == b)
				g_con_sel_on = 0
			Return
		}

		Void ConSelectAll()
		{
			If (g_bot_tab > 1)
				Return
			UInt_64 len = ConLogLen(g_bot_tab)
			g_con_focus = 1
			g_con_sel_tab = g_bot_tab
			g_con_anc = 0
			g_con_car = len
			g_con_sel_snap = len
			g_con_sel_on = 0
			If (len != 0)
				g_con_sel_on = 1
			ehs::Window::MarkDirty()
			Return
		}

		Void ConCopy()
		{
			ConSyncSel()
			If (ConHasSel() == 0)
				Return
			UInt_64 lo = ConSelLo()
			UInt_64 hi = ConSelHi()
			UInt_64 data = ConLogData(g_con_sel_tab)
			UInt_64 len = ConLogLen(g_con_sel_tab)
			If (data == 0)
				Return
			If (hi > len)
				hi = len
			If (lo >= hi)
				Return
			Char_8 *p = (Char_8 *)data
			ehs::Clipboard::Set(p + lo, hi - lo)
			Return
		}

		Void ConBeginSel(UInt_64 mx, UInt_64 my, UInt_64 word)
		{
			ehs::FindBar::Blur()
			ehs::WatchBar::Blur()
			ehs::WatchSizeBar::Blur()
			ehs::Git::BlurMsg()
			g_con_focus = 1
			g_ed_sel_drag = 0
			g_field_drag = 0
			UInt_64 off = ConOffsetAt(mx, my)
			If (word != 0)
			{
				ConSelectWord(off)
				g_con_sel_drag = 1
				ehs::Window::MarkDirty()
				Return
			}
			If (ehs::Xkb::ShiftDown() != 0)
			{
				If (g_con_sel_tab == g_bot_tab)
				{
					If (g_con_sel_on != 0)
					{
						g_con_car = off
						g_con_sel_drag = 1
						ehs::Window::MarkDirty()
						Return
					}
				}
			}
			g_con_sel_tab = g_bot_tab
			g_con_anc = off
			g_con_car = off
			g_con_sel_on = 1
			g_con_sel_snap = ConLogLen(g_bot_tab)
			g_con_sel_drag = 1
			ehs::Window::MarkDirty()
			Return
		}

		Void ConDragSel(UInt_64 mx, UInt_64 my)
		{
			UInt_64 hy = my
			If (g_con_list_b > g_con_list_y0)
			{
				If (hy < g_con_list_y0)
				{
					hy = g_con_list_y0
					If (g_con_vscroll > 0)
						g_con_vscroll = g_con_vscroll - 1
					g_con_follow = 0
				}
				Elif (hy >= g_con_list_b)
				{
					hy = g_con_list_b - 1
					g_con_vscroll = g_con_vscroll + 1
					ClampConScroll()
					ConUpdateFollow()
				}
			}
			UInt_64 hx = mx
			If (hx < g_con_list_x0)
				hx = g_con_list_x0
			If (g_con_list_r > 0)
			{
				If (hx >= g_con_list_r)
					hx = g_con_list_r - 1
			}
			UInt_64 off = ConOffsetAt(hx, hy)
			If (off != g_con_car)
			{
				g_con_car = off
				g_con_sel_on = 1
				ehs::Window::MarkDirty()
			}
			Return
		}

		Void DrawConSel(UInt_64 line, UInt_64 cry, UInt_64 listX0, UInt_64 listY0, UInt_64 listR, UInt_64 listB)
		{
			If (ConHasSel() == 0)
				Return
			UInt_64 tab = g_bot_tab
			UInt_64 ls = ConLineStart(tab, line)
			UInt_64 le = ConLineEnd(tab, line)
			UInt_64 lo = ConSelLo()
			UInt_64 hi = ConSelHi()
			If (hi <= ls)
				Return
			If (lo >= le)
			{
				If (lo > le)
					Return
				If (hi <= le)
					Return
			}
			UInt_64 c0 = 0
			UInt_64 c1 = 0
			If (le > ls)
				c1 = le - ls
			If (lo > ls)
				c0 = lo - ls
			If (hi < le)
			{
				If (hi > ls)
					c1 = hi - ls
				Else
					c1 = 0
			}
			UInt_64 toEdge = 0
			If (hi > le)
			{
				If (lo <= le)
					toEdge = 1
			}
			If (c1 < c0)
				c1 = c0
			If (c1 == c0)
			{
				If (toEdge == 0)
					Return
				c1 = c0 + 1
			}
			UInt_64 origin = listX0 + PAD
			UInt_64 raw0 = origin + c0 * CHAR_W
			UInt_64 raw1 = origin + c1 * CHAR_W
			If (toEdge != 0)
				raw1 = listR + g_con_hscroll
			UInt_64 x0 = listX0
			UInt_64 x1 = listX0
			If (raw0 > g_con_hscroll)
				x0 = raw0 - g_con_hscroll
			If (raw1 > g_con_hscroll)
				x1 = raw1 - g_con_hscroll
			If (x0 < listX0)
				x0 = listX0
			If (x1 > listR)
				x1 = listR
			UInt_64 y0 = cry
			UInt_64 y1 = cry + LINE_H
			If (y0 < listY0)
				y0 = listY0
			If (y1 > listB)
				y1 = listB
			If (x1 <= x0)
				Return
			If (y1 <= y0)
				Return
			ehs::Draw::FillRect(x0, y0, x1 - x0, y1 - y0, COL_SEL)
			Return
		}

		/* Fill nm[5] and return register index for display row ri (0..17). */
		UInt_64 DbgRegAt(UInt_64 ri, Char_8 *nm)
		{
			UInt_64 idx = 16
			nm[0] = 114
			nm[3] = 32
			nm[4] = 0
			If (ri == 0)
			{
				nm[1] = 105
				nm[2] = 112
				idx = 16
			}
			Elif (ri == 1)
			{
				nm[1] = 115
				nm[2] = 112
				idx = 19
			}
			Elif (ri == 2)
			{
				nm[1] = 98
				nm[2] = 112
				idx = 4
			}
			Elif (ri == 3)
			{
				nm[1] = 97
				nm[2] = 120
				idx = 10
			}
			Elif (ri == 4)
			{
				nm[1] = 98
				nm[2] = 120
				idx = 5
			}
			Elif (ri == 5)
			{
				nm[1] = 99
				nm[2] = 120
				idx = 11
			}
			Elif (ri == 6)
			{
				nm[1] = 100
				nm[2] = 120
				idx = 12
			}
			Elif (ri == 7)
			{
				nm[1] = 115
				nm[2] = 105
				idx = 13
			}
			Elif (ri == 8)
			{
				nm[1] = 100
				nm[2] = 105
				idx = 14
			}
			Elif (ri == 9)
			{
				nm[1] = 56
				nm[2] = 32
				nm[3] = 32
				idx = 9
			}
			Elif (ri == 10)
			{
				nm[1] = 57
				nm[2] = 32
				nm[3] = 32
				idx = 8
			}
			Elif (ri == 11)
			{
				nm[1] = 49
				nm[2] = 48
				idx = 7
			}
			Elif (ri == 12)
			{
				nm[1] = 49
				nm[2] = 49
				idx = 6
			}
			Elif (ri == 13)
			{
				nm[1] = 49
				nm[2] = 50
				idx = 3
			}
			Elif (ri == 14)
			{
				nm[1] = 49
				nm[2] = 51
				idx = 2
			}
			Elif (ri == 15)
			{
				nm[1] = 49
				nm[2] = 52
				idx = 1
			}
			Elif (ri == 16)
			{
				nm[1] = 49
				nm[2] = 53
				idx = 0
			}
			Else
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
			If (g_dbg_vis == 0)
				Return
			If (g_bot_tab != 2)
				Return
			If (y1 <= y0)
				Return
			UInt_64 w = ehs::Window::Width()
			UInt_64 x0 = 0
			g_dbg_panel_x0 = x0
			g_dbg_panel_w = w
			UInt_64 h = y1 - y0
			ehs::Draw::FillRect(x0, y0, w, h, COL_CONSOLE)

			UInt_64 pad = PAD
			UInt_64 gap = 8
			UInt_64 tx = x0 + pad
			UInt_64 ly = y0 + 4
			UInt_64 bot = y1 - 4
			UInt_64 cw = CHAR_W

			/* —— Status strip (one row) —— */
			ehs::Draw::SetBrush(COL_MUTED)
			Char_8 stlab[] = "state"
			ehs::Draw::DrawText(tx, ly, stlab)
			/* Paused = gold; running = accent; idle = muted. */
			If (ehs::Debugger::IsStopped() != 0)
				ehs::Draw::SetBrush(COL_DBG_MARK)
			Elif (ehs::Debugger::IsRunning() != 0)
				ehs::Draw::SetBrush(COL_ACCENT)
			Else
				ehs::Draw::SetBrush(COL_MUTED)
			ehs::Draw::DrawText(tx + 6 * cw, ly, ehs::Debugger::Label())
			UInt_64 sx = tx + 18 * cw

			Char_8 pidlab[28]
			pidlab[0] = 112
			pidlab[1] = 105
			pidlab[2] = 100
			pidlab[3] = 32
			UInt_64 pid = ehs::Debugger::Pid()
			If (pid == 0)
			{
				pidlab[4] = 45
				pidlab[5] = 0
			}
			Else
				FmtU64At(pidlab, 4, pid, 28)
			ehs::Draw::SetBrush(COL_TEXT)
			ehs::Draw::DrawText(sx, ly, pidlab)
			sx = sx + 12 * cw

			Char_8 *exe = ehs::Debugger::Exe()
			If (exe[0] != 0)
			{
				ehs::Draw::SetBrush(COL_MUTED)
				Char_8 exelab[] = "exe"
				ehs::Draw::DrawText(sx, ly, exelab)
				ehs::Draw::SetBrush(COL_TEXT)
				ehs::Draw::DrawText(sx + 4 * cw, ly, PathBase(exe))
				sx = sx + 4 * cw + TextW(PathBase(exe)) + 2 * cw
			}

			If (ehs::Debugger::DwarfOk() != 0)
			{
				Char_8 ok[] = "dwarf"
				ehs::Draw::SetBrush(COL_EXIT_OK)
				ehs::Draw::DrawText(sx, ly, ok)
				sx = sx + 6 * cw
			}
			Else
			{
				Char_8 no[] = "no dwarf"
				ehs::Draw::SetBrush(COL_MUTED)
				ehs::Draw::DrawText(sx, ly, no)
				sx = sx + 9 * cw
			}
			If (ehs::Debugger::Bias() != 0)
			{
				Char_8 blab[] = "pie"
				Char_8 bhex[20]
				FmtHex16(bhex, ehs::Debugger::Bias())
				ehs::Draw::SetBrush(COL_MUTED)
				ehs::Draw::DrawText(sx, ly, blab)
				ehs::Draw::DrawText(sx + 4 * cw, ly, bhex)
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
				ehs::Draw::FillRect(bx, by, ibw, bh, face)
				/* Dark glyphs on saturated faces (white was invisible on green/gold). */
				DrawDbgBtnIcon(id, bx, by, ibw, bh, COL_BG)
				++i
			}
			ly = ly + bh + 6

			/* —— Stack | Watch | Breakpoints —— */
			UInt_64 avail = w - pad * 2
			UInt_64 stackW = avail / 4
			UInt_64 bpW = avail / 5
			If (stackW < 22 * cw)
				stackW = 22 * cw
			If (bpW < 20 * cw)
				bpW = 20 * cw
			UInt_64 locW = avail - stackW - bpW - gap * 2
			If (locW < 28 * cw)
				locW = 28 * cw
			UInt_64 stackX = x0 + pad
			UInt_64 locX = stackX + stackW + gap
			UInt_64 rightX = locX + locW + gap

			ehs::Draw::VLine(locX - gap / 2, ly, bot - ly, COL_BORDER)
			ehs::Draw::VLine(rightX - gap / 2, ly, bot - ly, COL_BORDER)

			/* Stack frames */
			UInt_64 lyS = ly
			ehs::Draw::SetBrush(COL_MUTED)
			Char_8 secs[] = "STACK"
			ehs::Draw::DrawText(stackX, lyS, secs)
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
				If (stackListR > stackListX0)
					viewW = stackListR - stackListX0
				UInt_64 viewH = 1
				If (stackListB > stackListY0)
					viewH = stackListB - stackListY0
				UInt_64 nv = 0
				UInt_64 nh = 0
				If (g_stack_rows * LINE_H > viewH)
					nv = 1
				If (g_stack_max_w > viewW)
					nh = 1
				UInt_64 nextR = stackFullR
				UInt_64 nextB = stackFullB
				If (nv != 0)
				{
					If (nextR > stackListX0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				If (nh != 0)
				{
					If (nextB > stackListY0 + SB_THICK)
						nextB = nextB - SB_THICK
				}
				If (nv == g_stack_sb_v)
				{
					If (nh == g_stack_sb_h)
					{
						If (nextR == stackListR)
						{
							If (nextB == stackListB)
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
			If (stackListR > stackListX0)
				g_stack_view_w = stackListR - stackListX0
			g_stack_view_rows = 1
			If (stackListB > stackListY0)
				g_stack_view_rows = (stackListB - stackListY0) / LINE_H
			If (g_stack_view_rows == 0)
				g_stack_view_rows = 1
			ClampStackScroll()
			g_dbg_fr_x0 = stackListX0
			g_dbg_fr_w = g_stack_view_w
			g_dbg_fr_y0 = stackListY0
			g_dbg_fr_h = LINE_H
			g_dbg_fr_vis = 0
			UInt_64 fn = ehs::Debugger::FrameCount()
			ehs::Draw::SetClip(stackListX0, stackListY0, stackListR, stackListB)
			UInt_64 srow = g_stack_vscroll
			UInt_64 sdrawn = 0
			While (sdrawn < g_stack_view_rows)
			{
				If (srow >= g_stack_rows)
					Break
				UInt_64 sry = stackListY0 + sdrawn * LINE_H
				UInt_64 sOrigin = stackListX0 + 2
				If (fn == 0)
				{
					If (srow == 0)
					{
						Char_8 ns[] = "(stop to unwind)"
						ehs::Draw::SetBrush(COL_MUTED)
						ehs::Draw::DrawTextHScroll(sOrigin, sry, ns, g_stack_hscroll)
					}
				}
				Else
				{
					UInt_64 fi = srow
					UInt_64 face = COL_CONSOLE
					If (ehs::Debugger::FrameSel() == fi)
						face = COL_BTN
					Elif (g_dbg_hit == 200 + fi)
						face = COL_DD_HOVER
					ehs::Draw::FillRect(stackListX0, sry, g_stack_view_w, LINE_H, face)
					ehs::Draw::SetBrush(COL_TEXT)
					ehs::Draw::DrawTextHScroll(sOrigin, sry, ehs::Debugger::FrameLabel(fi), g_stack_hscroll)
					g_dbg_fr_vis = g_dbg_fr_vis + 1
				}
				++sdrawn
				++srow
			}
			ehs::Draw::ClearClip()
			UInt_64 sinset = 2
			If (g_stack_sb_v != 0)
			{
				UInt_64 trackH = 1
				If (stackListB > stackListY0)
					trackH = stackListB - stackListY0
				ehs::Draw::FillRect(stackListR, stackListY0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = StackSbVertThumb(stackListY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				If (g_stack_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				ehs::Draw::FillRect(stackListR + sinset, thy, SB_THICK - sinset * 2, thh, thumb)
			}
			If (g_stack_sb_h != 0)
			{
				UInt_64 trackW = 1
				If (stackListR > stackListX0)
					trackW = stackListR - stackListX0
				If (g_stack_sb_v != 0)
					trackW = trackW + SB_THICK
				ehs::Draw::FillRect(stackListX0, stackListB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = StackSbHorizThumb(stackListX0, stackListR - stackListX0)
				UInt_64 thumbH = COL_SB_THUMB
				If (g_stack_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				ehs::Draw::FillRect(thx, stackListB + sinset, thw, SB_THICK - sinset * 2, thumbH)
			}
			If (g_stack_sb_v != 0)
			{
				If (g_stack_sb_h != 0)
					ehs::Draw::FillRect(stackListR, stackListB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}

			/* Watchlist: identifier + optional registers (Regs checkbox). */
			UInt_64 lyL = ly
			ehs::Draw::SetBrush(COL_MUTED)
			Char_8 secl[] = "WATCH"
			ehs::Draw::DrawText(locX, lyL, secl)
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
			If (g_watch_regs == 1)
				ckFace = COL_DBG_MARK
			Elif (g_dbg_hit == 502)
				ckFace = COL_DD_HOVER
			ehs::Draw::FillRect(ckX, ckY, ckSz, ckSz, ckFace)
			ehs::Draw::HLine(ckX, ckY, ckSz, COL_MUTED)
			ehs::Draw::HLine(ckX, ckY + ckSz - 1, ckSz, COL_MUTED)
			ehs::Draw::VLine(ckX, ckY, ckSz, COL_MUTED)
			ehs::Draw::VLine(ckX + ckSz - 1, ckY, ckSz, COL_MUTED)
			If (g_watch_regs == 1)
			{
				/* Centered hi-res X on yellow — solid fill already signals on. */
				DrawCheckIcon(ckX, ckY, ckSz, ckSz, COL_BG)
			}
			ehs::Draw::SetBrush(COL_MUTED)
			If (g_watch_regs == 1)
				ehs::Draw::SetBrush(COL_DBG_MARK)
			ehs::Draw::DrawText(ckX + ckSz + 4, lyL, g_dbg_regs_lab)
			lyL = lyL + LINE_H
			/* Identifier field + Add */
			UInt_64 inH = LINE_H + 2
			UInt_64 addW = 5 * cw
			UInt_64 inW = locW - addW - 4
			If (inW < 8 * cw)
				inW = 8 * cw
			g_dbg_watch_in_x0 = locX
			g_dbg_watch_in_y0 = lyL
			g_dbg_watch_in_w = inW
			g_dbg_watch_in_h = inH
			g_dbg_watch_add_x0 = locX + inW + 4
			g_dbg_watch_add_w = addW
			UInt_64 inFace = COL_INPUT
			If (ehs::WatchBar::Focused() != 0)
				inFace = COL_BTN
			Elif (g_dbg_hit == 501)
				inFace = COL_DD_HOVER
			ehs::Draw::FillRect(locX, lyL, inW, inH, inFace)
			ehs::Draw::SetBrush(COL_MUTED)
			UInt_64 watchHintX = locX + 2
			UInt_64 watchHintY = TextY(lyL, inH)
			If (ehs::WatchBar::Focused() != 0)
			{
				If (ehs::WatchBar::HasSel() != 0)
					DrawFieldSel(watchHintX, watchHintY, ehs::WatchBar::SelStart(), ehs::WatchBar::SelEnd())
			}
			If (ehs::WatchBar::Len() == 0)
			{
				If (ehs::WatchBar::Focused() == 0)
				{
					Char_8 ph[] = "identifier..."
					ehs::Draw::DrawText(watchHintX, watchHintY, ph)
				}
			}
			Else
			{
				ehs::Draw::SetBrush(COL_TEXT)
				ehs::Draw::DrawText(watchHintX, watchHintY, ehs::WatchBar::Text())
			}
			If (ehs::WatchBar::Focused() != 0)
			{
				If (g_caret_visible != 0)
				{
					UInt_64 wcx = watchHintX + ehs::WatchBar::Cursor() * CHAR_W
					ehs::Draw::FillRect(wcx, watchHintY, 2, FONT_H, COL_WHITE)
				}
			}
			UInt_64 addFace = COL_BTN
			If (g_dbg_hit == 500)
				addFace = COL_ACCENT
			ehs::Draw::FillRect(g_dbg_watch_add_x0, lyL, addW, inH, addFace)
			ehs::Draw::SetBrush(COL_WHITE)
			Char_8 addlab[] = "Add"
			ehs::Draw::DrawText(g_dbg_watch_add_x0 + 2, TextY(lyL, inH), addlab)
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
				If (listR > listX0)
					viewW = listR - listX0
				UInt_64 viewH = 1
				If (listB > listY0)
					viewH = listB - listY0
				UInt_64 nv = 0
				UInt_64 nh = 0
				If (g_watch_rows * LINE_H > viewH)
					nv = 1
				If (g_watch_max_w > viewW)
					nh = 1
				UInt_64 nextR = locX + locW
				UInt_64 nextB = bot
				If (nv != 0)
				{
					If (nextR > listX0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				If (nh != 0)
				{
					If (nextB > listY0 + SB_THICK)
						nextB = nextB - SB_THICK
				}
				If (nv == g_watch_sb_v)
				{
					If (nh == g_watch_sb_h)
					{
						If (nextR == listR)
						{
							If (nextB == listB)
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
			If (listR > listX0)
				g_watch_view_w = listR - listX0
			g_watch_view_rows = 1
			If (listB > listY0)
				g_watch_view_rows = (listB - listY0) / LINE_H
			If (g_watch_view_rows == 0)
				g_watch_view_rows = 1
			ClampWatchScroll()
			g_dbg_watch_x0 = listX0
			g_dbg_watch_w = g_watch_view_w
			g_dbg_watch_y0 = listY0
			g_dbg_watch_h = LINE_H
			g_dbg_watch_vis = 0
			UInt_64 ln = ehs::Debugger::WatchViewCount()
			ehs::Draw::SetClip(listX0, listY0, listR, listB)
			UInt_64 row = g_watch_vscroll
			UInt_64 drawn = 0
			While (drawn < g_watch_view_rows)
			{
				If (row >= g_watch_rows)
					Break
				UInt_64 ry = listY0 + drawn * LINE_H
				UInt_64 textOrigin = listX0 + 2
				UInt_64 typeOrigin = listX0 + WatchTypeColX()
				UInt_64 valOrigin = listX0 + WatchValColX()
				If (row < ln)
				{
					UInt_64 li = ehs::Debugger::WatchViewLocal(row)
					UInt_64 depth = ehs::Debugger::WatchViewDepth(row)
					UInt_64 nameX = textOrigin + depth * 2 * CHAR_W
					UInt_64 face = COL_CONSOLE
					If (g_watch_ty_dd == 0)
					{
						If (g_dbg_hit == 300 + row)
							face = COL_DD_HOVER
					}
					ehs::Draw::FillRect(listX0, ry, g_watch_view_w, LINE_H, face)
					ehs::Draw::SetBrush(COL_MUTED)
					If (depth == 0)
					{
						If (ehs::Debugger::LocalIsParam(li) != 0)
							ehs::Draw::SetBrush(COL_ACCENT)
						If (ehs::Debugger::LocalIsManual(li) != 0)
							ehs::Draw::SetBrush(COL_DBG_MARK)
					}
					If (ehs::Debugger::WatchViewCanExpand(row) != 0)
					{
						Char_8 closed[] = ">"
						Char_8 opened[] = "v"
						If (ehs::Debugger::WatchViewExpanded(row) != 0)
							ehs::Draw::DrawTextHScroll(nameX, ry, opened, g_watch_hscroll)
						Else
							ehs::Draw::DrawTextHScroll(nameX, ry, closed, g_watch_hscroll)
						nameX = nameX + 2 * CHAR_W
					}
					Elif (depth != 0)
						nameX = nameX + 2 * CHAR_W
					ehs::Draw::DrawTextHScroll(nameX, ry, ehs::Debugger::WatchViewName(row), g_watch_hscroll)
					If (ehs::Debugger::WatchViewCanHeapSize(row) != 0)
					{
						UInt_64 sizeOrigin = listX0 + WatchSizeColX()
						UInt_64 sw = WatchSizeColW()
						UInt_64 sface = COL_INPUT
						If (ehs::WatchSizeBar::Focused() != 0)
						{
							If (ehs::WatchSizeBar::Index() == row)
								sface = COL_BTN
						}
						UInt_64 boxW = sw - 2
						DrawWatchHScrollRect(sizeOrigin, ry + 2, boxW, LINE_H - 4, sface, listX0, listR)
						ehs::Draw::SetBrush(COL_MUTED)
						Char_8 obr[] = "["
						Char_8 cbr[] = "]"
						ehs::Draw::DrawTextHScroll(sizeOrigin + 2, ry, obr, g_watch_hscroll)
						Char_8 *szTxt = ehs::Debugger::WatchViewSizeText(row)
						If (ehs::WatchSizeBar::Focused() != 0)
						{
							If (ehs::WatchSizeBar::Index() == row)
								szTxt = ehs::WatchSizeBar::Text()
						}
						ehs::Draw::SetBrush(COL_TEXT)
						ehs::Draw::DrawTextHScroll(sizeOrigin + 2 + CHAR_W, ry, szTxt, g_watch_hscroll)
						ehs::Draw::SetBrush(COL_MUTED)
						ehs::Draw::DrawTextHScroll(sizeOrigin + sw - 2 - CHAR_W, ry, cbr, g_watch_hscroll)
						If (ehs::WatchSizeBar::Focused() != 0)
						{
							If (ehs::WatchSizeBar::Index() == row)
							{
								If (g_caret_visible != 0)
								{
									UInt_64 caretOrigin = sizeOrigin + 2 + CHAR_W + ehs::WatchSizeBar::Cursor() * CHAR_W
									DrawWatchHScrollRect(caretOrigin, ry + 4, 2, FONT_H - 4, COL_WHITE, listX0, listR)
								}
							}
						}
					}
					ehs::Draw::SetBrush(COL_ACCENT)
					ehs::Draw::DrawTextHScroll(typeOrigin, ry, ehs::Debugger::WatchViewType(row), g_watch_hscroll)
					ehs::Draw::SetBrush(COL_TEXT)
					ehs::Draw::DrawTextHScroll(valOrigin, ry, ehs::Debugger::WatchViewValue(row), g_watch_hscroll)
					If (depth == 0)
					{
						If (ehs::Debugger::LocalIsManual(li) != 0)
						{
							ehs::Draw::SetBrush(COL_CLOSE)
							Char_8 xx[] = "x"
							ehs::Draw::DrawText(listX0 + g_watch_view_w - 2 * cw, ry, xx)
						}
					}
					g_dbg_watch_vis = g_dbg_watch_vis + 1
				}
				Elif (g_watch_regs == 1)
				{
					UInt_64 after = row - ln
					If (ehs::Debugger::HaveRegs() != 0)
					{
						If (after < 18)
						{
							Char_8 nm[5]
							UInt_64 idx = DbgRegAt(after, nm)
							DrawDbgReg(textOrigin, ry, nm, ehs::Debugger::Reg(idx))
						}
					}
					Elif (after == 0)
					{
						Char_8 nr[] = "(paused target only)"
						ehs::Draw::SetBrush(COL_MUTED)
						ehs::Draw::DrawTextHScroll(textOrigin, ry, nr, g_watch_hscroll)
					}
				}
				Elif (ln == 0)
				{
					If (row == 0)
					{
						Char_8 nl[] = "(no watches)"
						ehs::Draw::SetBrush(COL_MUTED)
						ehs::Draw::DrawTextHScroll(textOrigin, ry, nl, g_watch_hscroll)
					}
				}
				++drawn
				++row
			}
			ehs::Draw::ClearClip()
			/* Scrollbars — only when needed. */
			UInt_64 inset = 2
			If (g_watch_sb_v != 0)
			{
				UInt_64 trackY0 = listY0
				UInt_64 trackH = 1
				If (listB > listY0)
					trackH = listB - listY0
				ehs::Draw::FillRect(listR, listY0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = WatchSbVertThumb(trackY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				If (g_watch_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				ehs::Draw::FillRect(listR + inset, thy, SB_THICK - inset * 2, thh, thumb)
			}
			If (g_watch_sb_h != 0)
			{
				UInt_64 trackX0 = listX0
				UInt_64 trackW = 1
				If (listR > listX0)
					trackW = listR - listX0
				If (g_watch_sb_v != 0)
					trackW = trackW + SB_THICK
				ehs::Draw::FillRect(listX0, listB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = WatchSbHorizThumb(listX0, listR - listX0)
				UInt_64 thumbH = COL_SB_THUMB
				If (g_watch_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				ehs::Draw::FillRect(thx, listB + inset, thw, SB_THICK - inset * 2, thumbH)
			}
			If (g_watch_sb_v != 0)
			{
				If (g_watch_sb_h != 0)
					ehs::Draw::FillRect(listR, listB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}

			/* Breakpoints */
			UInt_64 lyR = ly
			ehs::Draw::SetBrush(COL_MUTED)
			Char_8 secb[] = "BREAKPOINTS"
			ehs::Draw::DrawText(rightX, lyR, secb)
			UInt_64 bpn = ehs::Breakpoints::Count()
			UInt_64 armed = ehs::Debugger::ArmedCount()
			Char_8 bpc[24]
			FmtU64(bpc, bpn, 8)
			UInt_64 bl = 0
			While (bl < 8)
			{
				UInt_64 ch = bpc[bl]
				ch = ch & 255
				If (ch == 0)
					Break
				++bl
			}
			bpc[bl] = 47
			++bl
			FmtU64At(bpc, bl, armed, 24)
			ehs::Draw::DrawText(rightX + 13 * cw, lyR, bpc)
			lyR = lyR + LINE_H
			/* ClrBP under the section title. */
			UInt_64 clrW = 6 * cw
			UInt_64 clrH = LINE_H
			If (clrW > bpW)
				clrW = bpW
			g_dbg_clr_x0 = rightX
			g_dbg_clr_y0 = lyR
			g_dbg_clr_w = clrW
			g_dbg_clr_h = clrH
			UInt_64 clrFace = COL_BTN
			If (g_dbg_hit == 6)
			{
				If (ehs::Window::MouseButtons() != 0)
					clrFace = COL_ACCENT
				Else
					clrFace = COL_DD_HOVER
			}
			ehs::Draw::FillRect(g_dbg_clr_x0, g_dbg_clr_y0, clrW, clrH, clrFace)
			ehs::Draw::SetBrush(COL_WHITE)
			ehs::Draw::DrawText(g_dbg_clr_x0 + 2, TextY(g_dbg_clr_y0, clrH), g_dbg_clr)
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
				If (bpListR > bpListX0)
					viewW = bpListR - bpListX0
				UInt_64 viewH = 1
				If (bpListB > bpListY0)
					viewH = bpListB - bpListY0
				UInt_64 nv = 0
				UInt_64 nh = 0
				If (g_bp_rows * LINE_H > viewH)
					nv = 1
				If (g_bp_max_w > viewW)
					nh = 1
				UInt_64 nextR = bpFullR
				UInt_64 nextB = bpFullB
				If (nv != 0)
				{
					If (nextR > bpListX0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				If (nh != 0)
				{
					If (nextB > bpListY0 + SB_THICK)
						nextB = nextB - SB_THICK
				}
				If (nv == g_bp_sb_v)
				{
					If (nh == g_bp_sb_h)
					{
						If (nextR == bpListR)
						{
							If (nextB == bpListB)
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
			If (bpListR > bpListX0)
				g_bp_view_w = bpListR - bpListX0
			g_bp_view_rows = 1
			If (bpListB > bpListY0)
				g_bp_view_rows = (bpListB - bpListY0) / LINE_H
			If (g_bp_view_rows == 0)
				g_bp_view_rows = 1
			ClampBpScroll()
			g_dbg_bp_x0 = bpListX0
			g_dbg_bp_w = g_bp_view_w
			g_dbg_bp_y0 = bpListY0
			g_dbg_bp_h = LINE_H
			g_dbg_bp_vis = 0
			ehs::Draw::SetClip(bpListX0, bpListY0, bpListR, bpListB)
			UInt_64 brow = g_bp_vscroll
			UInt_64 bdrawn = 0
			While (bdrawn < g_bp_view_rows)
			{
				If (brow >= g_bp_rows)
					Break
				UInt_64 bry = bpListY0 + bdrawn * LINE_H
				UInt_64 bOrigin = bpListX0 + cw
				UInt_64 markOrigin = bpListX0
				If (bpn == 0)
				{
					If (brow == 0)
					{
						Char_8 none[] = "click gutter to set"
						ehs::Draw::SetBrush(COL_MUTED)
						ehs::Draw::DrawTextHScroll(bOrigin, bry, none, g_bp_hscroll)
					}
				}
				Else
				{
					UInt_64 bi = brow
					Char_8 *bp = ehs::Breakpoints::PathAt(bi)
					UInt_64 bln = ehs::Breakpoints::LineAt(bi)
					UInt_64 face = COL_CONSOLE
					UInt_64 hitBp = ehs::Debugger::HitBp()
					If (hitBp == bi)
						face = COL_BTN
					Elif (g_dbg_hit == 100 + bi)
						face = COL_DD_HOVER
					ehs::Draw::FillRect(bpListX0, bry, g_bp_view_w, LINE_H, face)
					UInt_64 mark = COL_BP
					If (hitBp == bi)
						mark = COL_ACCENT
					If (markOrigin >= g_bp_hscroll)
						ehs::Draw::FillRect(markOrigin - g_bp_hscroll, bry + 4, 4, LINE_H - 8, mark)
					Elif (markOrigin + 4 > g_bp_hscroll)
					{
						UInt_64 mcut = g_bp_hscroll - markOrigin
						If (mcut < 4)
							ehs::Draw::FillRect(bpListX0, bry + 4, 4 - mcut, LINE_H - 8, mark)
					}
					Char_8 rowbuf[48]
					Char_8 *bn = PathBase(bp)
					UInt_64 rj = 0
					While (rj + 1 < 40)
					{
						UInt_64 ch = bn[rj]
						ch = ch & 255
						If (ch == 0)
							Break
						rowbuf[rj] = ch
						++rj
					}
					rowbuf[rj] = 58
					++rj
					If (rj < 48)
						rowbuf[rj] = 0
					FmtU64At(rowbuf, rj, bln, 48)
					ehs::Draw::SetBrush(COL_TEXT)
					ehs::Draw::DrawTextHScroll(bOrigin, bry, rowbuf, g_bp_hscroll)
					g_dbg_bp_vis = g_dbg_bp_vis + 1
				}
				++bdrawn
				++brow
			}
			ehs::Draw::ClearClip()
			UInt_64 binset = 2
			If (g_bp_sb_v != 0)
			{
				UInt_64 trackH = 1
				If (bpListB > bpListY0)
					trackH = bpListB - bpListY0
				ehs::Draw::FillRect(bpListR, bpListY0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = BpSbVertThumb(bpListY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				If (g_bp_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				ehs::Draw::FillRect(bpListR + binset, thy, SB_THICK - binset * 2, thh, thumb)
			}
			If (g_bp_sb_h != 0)
			{
				UInt_64 trackW = 1
				If (bpListR > bpListX0)
					trackW = bpListR - bpListX0
				If (g_bp_sb_v != 0)
					trackW = trackW + SB_THICK
				ehs::Draw::FillRect(bpListX0, bpListB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = BpSbHorizThumb(bpListX0, bpListR - bpListX0)
				UInt_64 thumbH = COL_SB_THUMB
				If (g_bp_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				ehs::Draw::FillRect(thx, bpListB + binset, thw, SB_THICK - binset * 2, thumbH)
			}
			If (g_bp_sb_v != 0)
			{
				If (g_bp_sb_h != 0)
					ehs::Draw::FillRect(bpListR, bpListB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}
			Return
		}

		/* Clamped console height for the current window size. */
		UInt_64 ConsoleH()
		{
			If (BottomOpen() == 0)
				Return 0
			UInt_64 h = ehs::Window::Height()
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 bottom = STATUS_H
			UInt_64 avail = 0
			If (h > contentTop + bottom)
				avail = h - contentTop - bottom
			UInt_64 maxH = CONSOLE_MIN_H
			If (avail > EDITOR_MIN_H + CONSOLE_MIN_H)
				maxH = avail - EDITOR_MIN_H
			Elif (avail > CONSOLE_MIN_H)
				maxH = avail
			UInt_64 ch = g_console_h
			If (ch < CONSOLE_MIN_H)
				ch = CONSOLE_MIN_H
			If (ch > maxH)
				ch = maxH
			Return ch
		}

		UInt_64 ConsoleTopY()
		{
			UInt_64 h = ehs::Window::Height()
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 top = h - STATUS_H - ConsoleH()
			If (top < contentTop)
				top = contentTop
			Return top
		}

		/* Height reserved above the editor when Find is open. */
		UInt_64 FindBarH()
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return 0
			If (ehs::FindBar::IsExpanded() != 0)
				Return BAR_H + BAR_H
			Return BAR_H
		}

		UInt_64 FindBarY()
		{
			Return MENU_H + TAB_H
		}

		Void DoReplaceNext()
		{
			ehs::Buffer::ReplaceNext(ehs::FindBar::Text(), ehs::FindBar::ReplaceText(), ehs::FindBar::CaseSensitive())
			ehs::Window::MarkDirty()
			Return
		}

		Void DoReplaceAll()
		{
			ehs::Buffer::ReplaceAll(ehs::FindBar::Text(), ehs::FindBar::ReplaceText(), ehs::FindBar::CaseSensitive())
			ehs::Window::MarkDirty()
			Return
		}

		Void SetConsoleH(UInt_64 ch)
		{
			UInt_64 h = ehs::Window::Height()
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 bottom = STATUS_H
			UInt_64 avail = 0
			If (h > contentTop + bottom)
				avail = h - contentTop - bottom
			UInt_64 maxH = CONSOLE_MIN_H
			If (avail > EDITOR_MIN_H + CONSOLE_MIN_H)
				maxH = avail - EDITOR_MIN_H
			Elif (avail > CONSOLE_MIN_H)
				maxH = avail
			If (ch < CONSOLE_MIN_H)
				ch = CONSOLE_MIN_H
			If (ch > maxH)
				ch = maxH
			g_console_h = ch
			Return
		}

		/* 1 if (mx,my) is on the find-bar close control. */
		UInt_64 HitFindClose(UInt_64 mx, UInt_64 my)
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return 0
			If (g_find_close_w == 0)
				Return 0
			If (mx < g_find_close_x0)
				Return 0
			If (mx >= g_find_close_x0 + g_find_close_w)
				Return 0
			If (my < g_find_close_y0)
				Return 0
			If (my >= g_find_close_y0 + g_find_close_h)
				Return 0
			Return 1
		}

		/* 1 if (mx,my) is on the find-bar case-sensitive checkbox. */
		UInt_64 HitFindCase(UInt_64 mx, UInt_64 my)
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return 0
			If (g_find_case_w == 0)
				Return 0
			If (mx < g_find_case_x0)
				Return 0
			If (mx >= g_find_case_x0 + g_find_case_w)
				Return 0
			If (my < g_find_case_y0)
				Return 0
			If (my >= g_find_case_y0 + g_find_case_h)
				Return 0
			Return 1
		}

		UInt_64 HitFindExpand(UInt_64 mx, UInt_64 my)
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return 0
			If (g_find_exp_w == 0)
				Return 0
			If (mx < g_find_exp_x0)
				Return 0
			If (mx >= g_find_exp_x0 + g_find_exp_w)
				Return 0
			If (my < g_find_exp_y0)
				Return 0
			If (my >= g_find_exp_y0 + g_find_exp_h)
				Return 0
			Return 1
		}

		UInt_64 HitFindInput(UInt_64 mx, UInt_64 my)
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return 0
			If (g_find_in_w == 0)
				Return 0
			If (mx < g_find_in_x0)
				Return 0
			If (mx >= g_find_in_x0 + g_find_in_w)
				Return 0
			If (my < g_find_in_y0)
				Return 0
			If (my >= g_find_in_y0 + g_find_in_h)
				Return 0
			Return 1
		}

		UInt_64 HitReplaceInput(UInt_64 mx, UInt_64 my)
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return 0
			If (ehs::FindBar::IsExpanded() == 0)
				Return 0
			If (g_repl_in_w == 0)
				Return 0
			If (mx < g_repl_in_x0)
				Return 0
			If (mx >= g_repl_in_x0 + g_repl_in_w)
				Return 0
			If (my < g_repl_in_y0)
				Return 0
			If (my >= g_repl_in_y0 + g_repl_in_h)
				Return 0
			Return 1
		}

		UInt_64 HitReplaceNext(UInt_64 mx, UInt_64 my)
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return 0
			If (ehs::FindBar::IsExpanded() == 0)
				Return 0
			If (g_repl_next_w == 0)
				Return 0
			If (mx < g_repl_next_x0)
				Return 0
			If (mx >= g_repl_next_x0 + g_repl_next_w)
				Return 0
			If (my < g_repl_next_y0)
				Return 0
			If (my >= g_repl_next_y0 + g_repl_next_h)
				Return 0
			Return 1
		}

		UInt_64 HitReplaceAll(UInt_64 mx, UInt_64 my)
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return 0
			If (ehs::FindBar::IsExpanded() == 0)
				Return 0
			If (g_repl_all_w == 0)
				Return 0
			If (mx < g_repl_all_x0)
				Return 0
			If (mx >= g_repl_all_x0 + g_repl_all_w)
				Return 0
			If (my < g_repl_all_y0)
				Return 0
			If (my >= g_repl_all_y0 + g_repl_all_h)
				Return 0
			Return 1
		}

		/* 1 if (mx,my) is inside the open find bar (editor strip). */
		UInt_64 HitFindBar(UInt_64 mx, UInt_64 my)
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return 0
			If (g_find_w == 0)
				Return 0
			If (mx < g_find_x0)
				Return 0
			If (mx >= g_find_x0 + g_find_w)
				Return 0
			If (my < g_find_y0)
				Return 0
			UInt_64 h = g_find_h
			If (h == 0)
				h = BAR_H
			If (my >= g_find_y0 + h)
				Return 0
			Return 1
		}

		/* Hit the painted grip strip at the top of the bottom panel. */
		UInt_64 HitConsoleSplit(UInt_64 mx, UInt_64 my)
		{
			If (BottomOpen() == 0)
				Return 0
			UInt_64 w = ehs::Window::Width()
			If (mx >= w)
				Return 0
			UInt_64 top = ConsoleTopY()
			UInt_64 grip = CONSOLE_SPLIT_H
			If (my < top)
				Return 0
			If (my >= top + grip)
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
			If (ew <= need)
				Return 0
			Return ew - strip - 4 - EX_SPLIT_W
		}

		UInt_64 ExplorerFileAddX(UInt_64 ew)
		{
			UInt_64 x = ExplorerAddX(ew)
			If (x == 0)
				Return 0
			Return x + EX_ADD_W + EX_ADD_GAP
		}

		/* Shared Y hit for root/folder add buttons; returns EX_ADD_ROOT, row, or DD_NONE. */
		UInt_64 HitExplorerAddRow(UInt_64 my)
		{
			UInt_64 rowH = g_ex_row_h
			If (rowH == 0)
				rowH = ROW_H
			UInt_64 rootY = g_ex_root_y
			If (rootY != 0)
			{
				If (my >= rootY)
				{
					If (my < rootY + rowH)
						Return EX_ADD_ROOT
				}
			}
			UInt_64 listY = g_ex_list_y
			UInt_64 listBot = g_ex_list_bot
			If (listY == 0)
				Return DD_NONE
			If (my < listY)
				Return DD_NONE
			If (my >= listBot)
				Return DD_NONE
			UInt_64 row = my - listY
			row = row / rowH
			UInt_64 iy = listY + row * rowH
			If (iy + rowH > listBot)
				Return DD_NONE
			row = row + g_ex_scroll
			If (row >= ExplorerCount())
				Return DD_NONE
			If (ExplorerIsDir(row) == 0)
				Return DD_NONE
			Return row
		}

		/* New-file "+" — EX_ADD_ROOT, row index, or DD_NONE. */
		UInt_64 HitExplorerAdd(UInt_64 mx, UInt_64 my)
		{
			If (ehs::Project::Loaded() == 0)
				Return DD_NONE
			If (HitExplorerSplit(mx, my) != 0)
				Return DD_NONE
			UInt_64 x1 = g_ex_x1
			If (x1 == 0)
				x1 = ExplorerWidth()
			UInt_64 fileX = g_ex_file_x
			If (fileX == 0)
				fileX = ExplorerFileAddX(x1)
			If (fileX == 0)
				Return DD_NONE
			If (mx < fileX)
				Return DD_NONE
			If (mx >= fileX + EX_ADD_W)
				Return DD_NONE
			Return HitExplorerAddRow(my)
		}

		/* New-folder button — EX_ADD_ROOT, row index, or DD_NONE. */
		UInt_64 HitExplorerAddFolder(UInt_64 mx, UInt_64 my)
		{
			If (ehs::Project::Loaded() == 0)
				Return DD_NONE
			If (HitExplorerSplit(mx, my) != 0)
				Return DD_NONE
			UInt_64 x1 = g_ex_x1
			If (x1 == 0)
				x1 = ExplorerWidth()
			UInt_64 folderX = g_ex_add_x
			If (folderX == 0)
				folderX = ExplorerAddX(x1)
			If (folderX == 0)
				Return DD_NONE
			If (mx < folderX)
				Return DD_NONE
			If (mx >= folderX + EX_ADD_W)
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
			If (x1 == 0)
				x1 = ExplorerWidth()
			If (mx >= x1)
				Return DD_NONE
			If (my < contentTop)
				Return DD_NONE
			If (my >= consoleTop)
				Return DD_NONE
			UInt_64 listY = g_ex_list_y
			UInt_64 listBot = g_ex_list_bot
			UInt_64 rowH = g_ex_row_h
			If (listY == 0)
				listY = ExplorerListTop(contentTop)
			If (listBot == 0)
				listBot = consoleTop
			If (rowH == 0)
				rowH = ROW_H
			If (my < listY)
				Return DD_NONE
			If (my >= listBot)
				Return DD_NONE
			If (g_ex_list_r != 0)
			{
				If (mx >= g_ex_list_r)
					Return DD_NONE
			}
			UInt_64 row = my - listY
			row = row / rowH
			/* Same visibility rule as DrawExplorer: only full rows. */
			UInt_64 iy = listY + row * rowH
			If (iy + rowH > listBot)
				Return DD_NONE
			row = row + g_ex_scroll
			If (row >= ExplorerCount())
				Return DD_NONE
			/* Folder add buttons own the right strip on directory rows only. */
			If (ExplorerIsDir(row) != 0)
			{
				UInt_64 addX = g_ex_add_x
				If (addX == 0)
					addX = ExplorerAddX(x1)
				If (mx >= addX)
					Return DD_NONE
			}
			Return row
		}

		UInt_64 ToolArchW()
		{
			/* Current arch label + chevron; floor for "aarch64". */
			UInt_64 n = 3
			Char_8 *a = ehs::Build::Arch()
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 ch = a[i]
				ch = ch & 255
				If (ch == 0)
					Break
				++i
			}
			If (i > n)
				n = i
			UInt_64 w = ACTION_PAD_X + n * CHAR_W + 6 + CHAR_W + ACTION_PAD_X
			Return w
		}

		UInt_64 ToolTgtW()
		{
			/* Floor for "windows" (7). */
			UInt_64 n = 5
			Char_8 *t = ehs::Build::Target()
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 ch = t[i]
				ch = ch & 255
				If (ch == 0)
					Break
				++i
			}
			If (i > n)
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
			Char_8 *m = ehs::Build::Mode()
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 ch = m[i]
				ch = ch & 255
				If (ch == 0)
					Break
				++i
			}
			If (i > n)
				n = i
			UInt_64 w = ACTION_PAD_X + n * CHAR_W + 6 + CHAR_W + ACTION_PAD_X
			Return w
		}

		UInt_64 ToolKindW()
		{
			/* Floor for "Executable" (10); "Static Library" is 14. */
			UInt_64 n = 10
			Char_8 *k = ehs::Build::Kind()
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 ch = k[i]
				ch = ch & 255
				If (ch == 0)
					Break
				++i
			}
			If (i > n)
				n = i
			UInt_64 w = ACTION_PAD_X + n * CHAR_W + 6 + CHAR_W + ACTION_PAD_X
			Return w
		}

		UInt_64 ToolGuiW()
		{
			/* Floor for "Console" (7). */
			UInt_64 n = 7
			Char_8 *g = ehs::Build::GuiLabel()
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 ch = g[i]
				ch = ch & 255
				If (ch == 0)
					Break
				++i
			}
			If (i > n)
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
			If (LaunchActive() != 0)
			{
				w = w + CHAR_W
				w = w + ACTION_PAD_X
				w = w + 4
			}
			Return w
		}

		UInt_64 ToolLaunchDropW()
		{
			If (LaunchActive() != 0)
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

		UInt_64 ToolGuiX()
		{
			UInt_64 x = ToolBuildX()
			x = x - CHIP_GAP
			x = x - ToolGuiW()
			Return x
		}

		UInt_64 ToolKindX()
		{
			UInt_64 x = ToolBuildX()
			If (ehs::Build::GuiChoiceVisible() != 0)
				x = ToolGuiX()
			x = x - CHIP_GAP
			x = x - ToolKindW()
			Return x
		}

		UInt_64 ToolModeX()
		{
			UInt_64 x = ToolKindX()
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
			UInt_64 w = ehs::Window::Width()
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
			If (lx >= DBG_ICON_RES)
				Return 0
			If (ly >= DBG_ICON_RES)
				Return 0
			If (id == 1)
			{
				/* Minimize — centered horizontal bar (~WIN_STROKE/WIN_ICON). */
				If (ly < 40)
					Return 0
				If (ly > 55)
					Return 0
				If (lx < 12)
					Return 0
				If (lx > 83)
					Return 0
				Return 1
			}
			If (id == 2)
			{
				/* Maximize — hollow square frame. */
				UInt_64 o0 = 12
				UInt_64 o1 = 83
				UInt_64 t = 14
				If (lx < o0)
					Return 0
				If (lx > o1)
					Return 0
				If (ly < o0)
					Return 0
				If (ly > o1)
					Return 0
				If (lx < o0 + t)
					Return 1
				If (lx > o1 - t)
					Return 1
				If (ly < o0 + t)
					Return 1
				If (ly > o1 - t)
					Return 1
				Return 0
			}
			If (id == 3)
			{
				/* Close — thick X. */
				UInt_64 pad = 14
				If (lx < pad)
					Return 0
				If (lx > 95 - pad)
					Return 0
				If (ly < pad)
					Return 0
				If (ly > 95 - pad)
					Return 0
				UInt_64 thick = 10
				UInt_64 d1 = lx - ly
				If (lx < ly)
					d1 = ly - lx
				UInt_64 d2 = lx + ly
				If (d2 < 95)
					d2 = 95 - d2
				Else
					d2 = d2 - 95
				If (d1 <= thick)
					Return 1
				If (d2 <= thick)
					Return 1
				Return 0
			}
			Return 0
		}

		/* Draw 96² mask `id` into an s×s box at (ix,iy). */
		Void DrawWinIconAt(UInt_64 id, UInt_64 ix, UInt_64 iy, UInt_64 s, UInt_64 col)
		{
			If (s == 0)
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
							If (WinIconHit(id, lx, ly) != 0)
								cov = cov + 1
							++sx
						}
						++sy
					}
					If (cov != 0)
					{
						UInt_64 a = cov * 4
						If (a > 255)
							a = 255
						ehs::Draw::PutCover(ix + x, iy + y, col, a)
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
			If (bh < s)
				s = bh
			If (s > 4)
				s = s - 4
			If (s < 6)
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
			If (bh < s)
				s = bh
			If (s > 6)
				s = s - 6
			If (s < 10)
				s = 10
			Return s
		}

		/* 1 if logical (lx,ly) in 0..95 is inside icon shape `id`. */
		UInt_64 DbgIconHit(UInt_64 id, UInt_64 lx, UInt_64 ly)
		{
			If (lx >= DBG_ICON_RES)
				Return 0
			If (ly >= DBG_ICON_RES)
				Return 0
			If (id == 1)
			{
				/* Play ▶ — base on the left, tip at right mid. */
				UInt_64 d = ly
				If (ly >= 48)
					d = 95 - ly
				/* d=0 at top/bottom → span 0; d=48 at mid → full span. */
				UInt_64 span = d * 80
				span = span / 48
				If (span == 0)
					Return 0
				If (lx < 12)
					Return 0
				If (lx < 12 + span)
					Return 1
				Return 0
			}
			If (id == 2)
			{
				/* Step into — stem, arrowhead, baseline. */
				If (ly >= 84)
				{
					If (ly <= 91)
					{
						If (lx >= 8)
						{
							If (lx <= 87)
								Return 1
						}
					}
					Return 0
				}
				/* Stem */
				If (lx >= 42)
				{
					If (lx <= 53)
					{
						If (ly >= 8)
						{
							If (ly <= 60)
								Return 1
						}
					}
				}
				/* Arrowhead */
				If (ly >= 56)
				{
					If (ly <= 83)
					{
						UInt_64 depth = ly - 56
						UInt_64 half = 28 - depth
						If (half > 28)
							half = 0
						UInt_64 cx = 48
						If (lx + half >= cx)
						{
							If (lx <= cx + half)
								Return 1
						}
					}
				}
				Return 0
			}
			If (id == 3)
			{
				/* Step over — baseline + upside-down U with tip. */
				If (ly >= 84)
				{
					If (ly <= 91)
					{
						If (lx >= 8)
						{
							If (lx <= 87)
								Return 1
						}
					}
					Return 0
				}
				/* Left post */
				If (lx >= 12)
				{
					If (lx <= 23)
					{
						If (ly >= 20)
						{
							If (ly <= 76)
								Return 1
						}
					}
				}
				/* Top bar */
				If (ly >= 16)
				{
					If (ly <= 27)
					{
						If (lx >= 12)
						{
							If (lx <= 76)
								Return 1
						}
					}
				}
				/* Right post + tip */
				If (lx >= 66)
				{
					If (lx <= 77)
					{
						If (ly >= 20)
						{
							If (ly <= 44)
								Return 1
						}
					}
				}
				If (ly >= 40)
				{
					If (ly <= 56)
					{
						UInt_64 depth = ly - 40
						UInt_64 half = 16 - depth / 2
						If (lx + half >= 72)
						{
							If (lx <= 72 + half)
								Return 1
						}
					}
				}
				Return 0
			}
			If (id == 4)
			{
				/* Pause bars */
				If (ly < 12)
					Return 0
				If (ly > 83)
					Return 0
				If (lx >= 20)
				{
					If (lx <= 36)
						Return 1
				}
				If (lx >= 59)
				{
					If (lx <= 75)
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
			If (id == 1)
			{
				ow = s / 2 + 3
				If (ow < 8)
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
							If (DbgIconHit(id, lx, ly) != 0)
								cov = cov + 1
							++sx
						}
						++sy
					}
					If (cov != 0)
					{
						/* Solid glyphs — soft edges were washing out on bright chips. */
						UInt_64 a = 255
						If (cov < 24)
							a = cov * 10
						If (a > 255)
							a = 255
						ehs::Draw::PutCover(ix + x, iy + y, col, a)
					}
					++x
				}
				++y
			}
			Return
		}

		Void DrawDbgBtnIcon(UInt_64 id, UInt_64 bx, UInt_64 by, UInt_64 bw, UInt_64 bh, UInt_64 col)
		{
			If (id >= 1)
			{
				If (id <= 4)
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
			If (id == 1)
			{
				idle = COL_DBG_CONT
				hover = COL_DBG_CONT_H
				press = COL_DBG_CONT_P
			}
			Elif (id == 2)
			{
				idle = COL_DBG_INTO
				hover = COL_DBG_INTO_H
				press = COL_DBG_INTO_P
			}
			Elif (id == 3)
			{
				idle = COL_DBG_OVER
				hover = COL_DBG_OVER_H
				press = COL_DBG_OVER_P
			}
			Elif (id == 4)
			{
				idle = COL_DBG_PAUSE
				hover = COL_DBG_PAUSE_H
				press = COL_DBG_PAUSE_P
			}
			If (g_dbg_hit == id)
			{
				If (ehs::Window::MouseButtons() != 0)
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

		UInt_64 StepToward(UInt_64 cur, UInt_64 tgt)
		{
			If (cur == tgt)
				Return cur
			If (cur < tgt)
			{
				UInt_64 d = tgt - cur
				UInt_64 step = d / 2
				If (step < 2)
					step = d
				Return cur + step
			}
			UInt_64 d = cur - tgt
			UInt_64 step = d / 2
			If (step < 2)
				step = d
			Return cur - step
		}

		Void SnapTabVis()
		{
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				g_tab_vis_x[i] = TabXAt(i)
				++i
			}
			Return
		}

		/* Drop index from the floating tab center against packed neighbors. */
		UInt_64 TabDropAt(UInt_64 cx)
		{
			If (g_tab_count == 0)
				Return 0
			UInt_64 x = PAD
			UInt_64 slot = 0
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				If (i != g_tab_drag_i)
				{
					UInt_64 tw = TabWAt(i)
					UInt_64 mid = x + tw / 2
					If (cx < mid)
						Return slot
					x = x + tw
					x = x + TAB_GAP
					++slot
				}
				++i
			}
			Return slot
		}

		UInt_64 TabPreviewX(UInt_64 i)
		{
			If (g_tab_drag_on == 0)
				Return TabXAt(i)
			UInt_64 x = PAD
			UInt_64 slot = 0
			UInt_64 placed = 0
			UInt_64 j = 0
			While (j < g_tab_count)
			{
				If (j != g_tab_drag_i)
				{
					If (placed == 0)
					{
						If (slot == g_tab_drop_i)
						{
							x = x + TabWAt(g_tab_drag_i)
							x = x + TAB_GAP
							placed = 1
						}
					}
					If (j == i)
						Return x
					x = x + TabWAt(j)
					x = x + TAB_GAP
					++slot
				}
				++j
			}
			Return x
		}

		UInt_64 TabGapX()
		{
			UInt_64 x = PAD
			UInt_64 slot = 0
			UInt_64 j = 0
			While (j < g_tab_count)
			{
				If (j != g_tab_drag_i)
				{
					If (slot == g_tab_drop_i)
						Return x
					x = x + TabWAt(j)
					x = x + TAB_GAP
					++slot
				}
				++j
			}
			Return x
		}

		UInt_64 TabDrawX(UInt_64 i)
		{
			If (g_tab_drag_on != 0)
				Return g_tab_vis_x[i]
			If (g_tab_settle != 0)
				Return g_tab_vis_x[i]
			Return TabXAt(i)
		}

		Void MoveTab(UInt_64 from, UInt_64 to)
		{
			If (from == to)
				Return
			If (from >= g_tab_count)
				Return
			If (to >= g_tab_count)
				Return
			Char_8 hold[512]
			CopyZ(hold, TabPath(from), TAB_PATH_CAP)
			UInt_64 holdX = g_tab_vis_x[from]
			If (from < to)
			{
				UInt_64 i = from
				While (i < to)
				{
					SetTabPath(i, TabPath(i + 1))
					g_tab_vis_x[i] = g_tab_vis_x[i + 1]
					++i
				}
			}
			Else
			{
				UInt_64 i = from
				While (i > to)
				{
					SetTabPath(i, TabPath(i - 1))
					g_tab_vis_x[i] = g_tab_vis_x[i - 1]
					--i
				}
			}
			SetTabPath(to, hold)
			g_tab_vis_x[to] = holdX
			If (g_active_tab == from)
				g_active_tab = to
			Elif (from < to)
			{
				If (g_active_tab > from)
				{
					If (g_active_tab <= to)
						g_active_tab = g_active_tab - 1
				}
			}
			Else
			{
				If (g_active_tab < from)
				{
					If (g_active_tab >= to)
						g_active_tab = g_active_tab + 1
				}
			}
			Return
		}

		Void BeginTabDrag(UInt_64 i, UInt_64 mx)
		{
			g_tab_settle = 0
			g_tab_drag = 1
			g_tab_drag_i = i
			g_tab_drop_i = i
			g_tab_drag_mx = mx
			g_tab_drag_grab = 0
			UInt_64 x0 = TabXAt(i)
			If (mx >= x0)
				g_tab_drag_grab = mx - x0
			g_tab_drag_on = 0
			g_tab_drag_moved = 0
			SnapTabVis()
			Return
		}

		UInt_64 TabDragX()
		{
			UInt_64 mx = ehs::Window::MouseX()
			UInt_64 x0 = PAD
			If (mx > g_tab_drag_grab)
				x0 = mx - g_tab_drag_grab
			If (x0 < PAD)
				x0 = PAD
			UInt_64 tabW = TabWAt(g_tab_drag_i)
			UInt_64 w = ehs::Window::Width()
			If (w > tabW)
			{
				UInt_64 maxX = w - tabW
				If (x0 > maxX)
					x0 = maxX
			}
			Return x0
		}

		Void EndTabDrag()
		{
			If (g_tab_drag == 0)
				Return
			UInt_64 moved = g_tab_drag_moved
			UInt_64 wasOn = g_tab_drag_on
			UInt_64 from = g_tab_drag_i
			UInt_64 dest = g_tab_drop_i
			UInt_64 dropX = TabDragX()
			g_tab_drag = 0
			g_tab_drag_on = 0
			g_tab_drag_moved = 0
			If (wasOn != 0)
			{
				If (dest != from)
					MoveTab(from, dest)
				g_tab_drag_i = dest
				g_tab_settle = 1
				g_tab_settle_x = dropX
			}
			If (moved != 0)
				PersistProjectSession()
			ehs::Window::MarkDirty()
			Return
		}

		Void DragTabs(UInt_64 mx)
		{
			If (g_tab_drag == 0)
				Return
			UInt_64 d = 0
			If (mx > g_tab_drag_mx)
				d = mx - g_tab_drag_mx
			Else
				d = g_tab_drag_mx - mx
			If (g_tab_drag_on == 0)
			{
				If (d < 8)
					Return
				g_tab_drag_on = 1
				g_tab_drop_i = g_tab_drag_i
				SnapTabVis()
			}
			ehs::Window::MarkDirty()
			UInt_64 dragX = TabDragX()
			UInt_64 cx = dragX + TabWAt(g_tab_drag_i) / 2
			UInt_64 dest = TabDropAt(cx)
			/* Flush against the left edge takes the first slot. */
			If (dragX <= PAD)
				dest = 0
			If (dest == g_tab_drop_i)
				Return
			g_tab_drop_i = dest
			g_tab_drag_moved = 1
			Return
		}

		UInt_64 HitButtonAt(UInt_64 mx, UInt_64 my)
		{
			UInt_64 menuH = MENU_H
			UInt_64 tabBot = menuH + TAB_H
			If (my >= menuH)
			{
				If (my < tabBot)
				{
					UInt_64 i = 0
					While (i < g_tab_count)
					{
						UInt_64 x0 = TabXAt(i)
						UInt_64 tw = TabWAt(i)
						If (mx >= x0)
						{
							If (mx < x0 + tw)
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
			If (my < menuH)
			{
				If (mx >= xMin)
				{
					If (mx < xMin + bw)
						Return 1
				}
				If (mx >= xMax)
				{
					If (mx < xMax + bw)
						Return 2
				}
				If (mx >= xClose)
				{
					If (mx < xClose + bw)
						Return 3
				}
				UInt_64 ax = ToolArchX()
				UInt_64 aw = ToolArchW()
				If (mx >= ax)
				{
					If (mx < ax + aw)
						Return 4
				}
				UInt_64 tx = ToolTgtX()
				UInt_64 tw = ToolTgtW()
				If (mx >= tx)
				{
					If (mx < tx + tw)
						Return 5
				}
				UInt_64 mxChip = ToolModeX()
				UInt_64 mw = ToolModeW()
				If (mx >= mxChip)
				{
					If (mx < mxChip + mw)
						Return 9
				}
				UInt_64 kx = ToolKindX()
				UInt_64 kw = ToolKindW()
				If (mx >= kx)
				{
					If (mx < kx + kw)
						Return 18
				}
				If (ehs::Build::GuiChoiceVisible() != 0)
				{
					UInt_64 gx = ToolGuiX()
					UInt_64 gw = ToolGuiW()
					If (mx >= gx)
					{
						If (mx < gx + gw)
							Return 19
					}
				}
				UInt_64 bx = ToolBuildX()
				UInt_64 bw2 = ToolBuildW()
				If (mx >= bx)
				{
					If (mx < bx + bw2)
						Return 6
				}
				UInt_64 lx = ToolLaunchX()
				UInt_64 lmw = ToolLaunchMainW()
				UInt_64 ldw = ToolLaunchDropW()
				If (mx >= lx)
				{
					If (mx < lx + lmw)
						Return 7
				}
				UInt_64 dx = ToolLaunchDropX()
				If (mx >= dx)
				{
					If (mx < dx + ldw)
						Return 8
				}
			}
			Return 0
		}

		UInt_64 BtnFace(UInt_64 id, UInt_64 idle, UInt_64 hover, UInt_64 press)
		{
			If (g_ui_hot == id)
			{
				If (ehs::Window::MouseButtons() != 0)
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
			ehs::Draw::FillRect(xMin - WIN_PAD, 0, stripW, MENU_H, COL_MENU)
			ehs::Draw::FillRect(xMin, y, bw, bh, cMin)
			ehs::Draw::FillRect(xMax, y, bw, bh, cMax)
			ehs::Draw::FillRect(xClose, y, bw, bh, cClose)
			DrawWinIconMin(xMin, y, bw, bh, icon)
			DrawWinIconMax(xMax, y, bw, bh, icon)
			DrawWinIconClose(xClose, y, bw, bh, icon)
			Return
		}

		Char_8 *MenuLabelText(UInt_64 id)
		{
			If (id == 1)
				Return g_ml_file
			Elif (id == 2)
				Return g_ml_edit
			Elif (id == 3)
				Return g_ml_view
			Elif (id == 4)
				Return g_ml_help
			Return g_ml_file
		}

		/* Glyph counts for File/Edit/View/Help — avoid pointer TextW. */
		UInt_64 MenuLabelChars(UInt_64 id)
		{
			If (id == 1)
				Return 4
			Elif (id == 2)
				Return 4
			Elif (id == 3)
				Return 4
			Elif (id == 4)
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
			If (id == 1)
				Return 8
			If (id == 2)
				Return 3
			If (id == 3)
				Return 5
			If (id == 4)
				Return 3
			Return 0
		}

		UInt_64 OverlayOpen()
		{
			If (g_menu != 0)
				Return 1
			If (g_tb_dd != 0)
				Return 1
			If (g_watch_ty_dd != 0)
				Return 1
			If (g_ctx != 0)
				Return 1
			Return 0
		}

		Void CloseTbDd()
		{
			If (g_tb_dd != 0)
			{
				g_tb_dd = 0
				ehs::Window::MarkDirty()
			}
			Return
		}

		Void CloseMenu()
		{
			UInt_64 changed = 0
			If (g_menu != 0)
			{
				g_menu = 0
				changed = 1
			}
			If (g_tb_dd != 0)
			{
				g_tb_dd = 0
				changed = 1
			}
			If (g_watch_ty_dd != 0)
			{
				g_watch_ty_dd = 0
				changed = 1
			}
			If (g_ctx != 0)
			{
				g_ctx = 0
				changed = 1
			}
			g_ctx_hot = DD_NONE
			g_dd_hot = DD_NONE
			If (changed != 0)
				ehs::Window::MarkDirty()
			Return
		}

		Void ToggleMenu(UInt_64 id)
		{
			g_tb_dd = 0
			g_watch_ty_dd = 0
			g_dd_hot = DD_NONE
			If (g_menu == id)
				g_menu = 0
			Else
				g_menu = id
			ehs::Window::MarkDirty()
			Return
		}

		Void ToggleTbDd(UInt_64 id)
		{
			g_menu = 0
			g_watch_ty_dd = 0
			g_dd_hot = DD_NONE
			If (g_tb_dd == id)
				g_tb_dd = 0
			Else
				g_tb_dd = id
			ehs::Window::MarkDirty()
			Return
		}

		UInt_64 DdRowFace(UInt_64 row)
		{
			If (g_dd_hot != row)
				Return 0
			If (ehs::Window::MouseButtons() != 0)
				Return COL_DD_PRESS
			Return COL_DD_HOVER
		}

		Char_8 *MenuItemLabel(UInt_64 menu, UInt_64 row)
		{
			If (menu == 1)
			{
				If (row == 0)
					Return g_mi_new
				If (row == 1)
					Return g_mi_newproj
				If (row == 2)
					Return g_mi_openproj
				If (row == 3)
					Return g_mi_open
				If (row == 4)
					Return g_mi_save
				If (row == 5)
					Return g_mi_saveproj
				If (row == 6)
					Return g_mi_arctyx
				Return g_mi_exit
			}
			If (menu == 2)
			{
				If (row == 0)
					Return g_mi_find
				If (row == 1)
					Return g_mi_copy
				Return g_mi_selall
			}
			If (menu == 3)
			{
				If (row == 0)
					Return g_mi_console
				If (row == 1)
					Return g_mi_build
				If (row == 2)
					Return g_mi_debugger
				If (row == 3)
					Return g_mi_git
				Return g_mi_deps
			}
			If (row == 0)
				Return g_mi_arctyx_gh
			If (row == 1)
				Return g_mi_wiki
			Return g_mi_github
		}

		/* Longest known item per menu (glyph counts). */
		UInt_64 MenuItemChars(UInt_64 menu, UInt_64 row)
		{
			If (menu == 1)
			{
				If (row == 0)
					Return 8
				If (row == 1)
					Return 15
				If (row == 2)
					Return 16
				If (row == 3)
					Return 12
				If (row == 4)
					Return 4
				If (row == 5)
					Return 12
				If (row == 6)
					Return 18
				Return 4
			}
			If (menu == 2)
			{
				If (row == 0)
					Return 4
				If (row == 1)
					Return 4
				Return 10
			}
			If (menu == 3)
			{
				If (row == 0)
					Return 7
				If (row == 1)
					Return 5
				If (row == 2)
					Return 8
				If (row == 3)
					Return 3
				Return 12
			}
			If (row == 0)
				Return 13
			If (row == 1)
				Return 11
			Return 19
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
				If (lw > w)
					w = lw
				++row
			}
			Return w
		}

		UInt_64 TbDdCount()
		{
			If (g_tb_dd == 1)
				Return ehs::Build::ArchCount()
			If (g_tb_dd == 2)
				Return ehs::Build::TargetCount()
			If (g_tb_dd == 3)
				Return 2
			If (g_tb_dd == 4)
				Return ehs::Build::ModeCount()
			If (g_tb_dd == 5)
				Return ehs::Build::KindCount()
			If (g_tb_dd == 6)
				Return ehs::Build::GuiCount()
			Return 0
		}

		Char_8 *LaunchModeLabel(UInt_64 row)
		{
			If (row == 0)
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
				If (g_tb_dd == 1)
					lw = TextW(ehs::Build::ArchAt(row))
				Elif (g_tb_dd == 2)
					lw = TextW(ehs::Build::TargetAt(row))
				Elif (g_tb_dd == 3)
					lw = TextW(LaunchModeLabel(row))
				Elif (g_tb_dd == 4)
					lw = TextW(ehs::Build::ModeAt(row))
				Elif (g_tb_dd == 5)
					lw = TextW(ehs::Build::KindAt(row))
				Elif (g_tb_dd == 6)
					lw = TextW(ehs::Build::GuiAt(row))
				lw = lw + ACTION_PAD_X + ACTION_PAD_X
				If (lw > w)
					w = lw
				++row
			}
			If (g_tb_dd == 1)
			{
				UInt_64 bw = ToolArchW()
				If (bw > w)
					w = bw
			}
			Elif (g_tb_dd == 2)
			{
				UInt_64 bw = ToolTgtW()
				If (bw > w)
					w = bw
			}
			Elif (g_tb_dd == 3)
			{
				UInt_64 bw = ToolLaunchW()
				If (bw > w)
					w = bw
			}
			Elif (g_tb_dd == 4)
			{
				UInt_64 bw = ToolModeW()
				If (bw > w)
					w = bw
			}
			Elif (g_tb_dd == 5)
			{
				UInt_64 bw = ToolKindW()
				If (bw > w)
					w = bw
			}
			Elif (g_tb_dd == 6)
			{
				UInt_64 bw = ToolGuiW()
				If (bw > w)
					w = bw
			}
			Return w
		}

		UInt_64 TbDdX()
		{
			If (g_tb_dd == 2)
				Return ToolTgtX()
			If (g_tb_dd == 3)
				Return ToolLaunchX()
			If (g_tb_dd == 4)
				Return ToolModeX()
			If (g_tb_dd == 5)
				Return ToolKindX()
			If (g_tb_dd == 6)
				Return ToolGuiX()
			Return ToolArchX()
		}

		Void DrawTbDropdown()
		{
			If (g_tb_dd == 0)
				Return
			UInt_64 x = TbDdX()
			UInt_64 y = MENU_H
			UInt_64 n = TbDdCount()
			UInt_64 h = n * MENU_ITEM_H
			UInt_64 w = TbDdW()
			ehs::Draw::FillRect(x, y, w, h, COL_MENU)
			ehs::Draw::HLine(x, y, w, COL_BORDER)
			ehs::Draw::HLine(x, y + h - 1, w, COL_BORDER)
			ehs::Draw::VLine(x, y, h, COL_BORDER)
			ehs::Draw::VLine(x + w - 1, y, h, COL_BORDER)
			For (UInt_64 row = 0; row < n; ++row)
			{
				UInt_64 iy = y + row * MENU_ITEM_H
				UInt_64 face = DdRowFace(row)
				If (face != 0)
					ehs::Draw::FillRect(x + 1, iy, w - 2, MENU_ITEM_H, face)
				UInt_64 ty = TextY(iy, MENU_ITEM_H)
				If (face != 0)
					ehs::Draw::SetBrush(COL_WHITE)
				Else
					ehs::Draw::SetBrush(COL_TEXT)
				If (g_tb_dd == 1)
					ehs::Draw::DrawText(x + ACTION_PAD_X, ty, ehs::Build::ArchAt(row))
				Elif (g_tb_dd == 2)
					ehs::Draw::DrawText(x + ACTION_PAD_X, ty, ehs::Build::TargetAt(row))
				Elif (g_tb_dd == 3)
					ehs::Draw::DrawText(x + ACTION_PAD_X, ty, LaunchModeLabel(row))
				Elif (g_tb_dd == 4)
					ehs::Draw::DrawText(x + ACTION_PAD_X, ty, ehs::Build::ModeAt(row))
				Elif (g_tb_dd == 5)
					ehs::Draw::DrawText(x + ACTION_PAD_X, ty, ehs::Build::KindAt(row))
				Elif (g_tb_dd == 6)
					ehs::Draw::DrawText(x + ACTION_PAD_X, ty, ehs::Build::GuiAt(row))
			}
			Return
		}

		UInt_64 WatchTyDdCount()
		{
			Return ehs::Debugger::WatchViewDdCount(g_watch_ty_wi)
		}

		UInt_64 WatchTyDdW()
		{
			UInt_64 w = 12 * CHAR_W
			UInt_64 n = WatchTyDdCount()
			UInt_64 row = 0
			While (row < n)
			{
				UInt_64 tyId = ehs::Debugger::WatchViewDdTyAt(g_watch_ty_wi, row)
				UInt_64 lw = TextW(ehs::Debugger::WatchViewDdLabel(tyId, g_watch_ty_wi))
				lw = lw + ACTION_PAD_X + ACTION_PAD_X
				If (lw > w)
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
			If (g_watch_ty_dd == 0)
				Return
			UInt_64 x = g_watch_ty_x
			UInt_64 y = g_watch_ty_y
			UInt_64 n = WatchTyDdCount()
			UInt_64 ih = WatchTyItemH()
			UInt_64 h = n * ih
			UInt_64 w = WatchTyDdW()
			UInt_64 winH = ehs::Window::Height()
			If (y + h > winH)
			{
				If (h < winH)
					y = winH - h
			}
			ehs::Draw::FillRect(x, y, w, h, COL_MENU)
			ehs::Draw::HLine(x, y, w, COL_BORDER)
			ehs::Draw::HLine(x, y + h - 1, w, COL_BORDER)
			ehs::Draw::VLine(x, y, h, COL_BORDER)
			ehs::Draw::VLine(x + w - 1, y, h, COL_BORDER)
			For (UInt_64 row = 0; row < n; ++row)
			{
				UInt_64 iy = y + row * ih
				UInt_64 face = DdRowFace(row)
				If (face != 0)
					ehs::Draw::FillRect(x + 1, iy, w - 2, ih, face)
				UInt_64 ty = TextY(iy, ih)
				If (face != 0)
					ehs::Draw::SetBrush(COL_WHITE)
				Else
					ehs::Draw::SetBrush(COL_TEXT)
				UInt_64 tyId = ehs::Debugger::WatchViewDdTyAt(g_watch_ty_wi, row)
				ehs::Draw::DrawText(x + ACTION_PAD_X, ty, ehs::Debugger::WatchViewDdLabel(tyId, g_watch_ty_wi))
			}
			Return
		}

		UInt_64 HitWatchTypeDdItem(UInt_64 mx, UInt_64 my)
		{
			If (g_watch_ty_dd == 0)
				Return DD_NONE
			UInt_64 x = g_watch_ty_x
			UInt_64 y = g_watch_ty_y
			UInt_64 n = WatchTyDdCount()
			UInt_64 ih = WatchTyItemH()
			UInt_64 h = n * ih
			UInt_64 w = WatchTyDdW()
			UInt_64 winH = ehs::Window::Height()
			If (y + h > winH)
			{
				If (h < winH)
					y = winH - h
			}
			If (mx < x)
				Return DD_NONE
			If (mx >= x + w)
				Return DD_NONE
			If (my < y)
				Return DD_NONE
			If (my >= y + h)
				Return DD_NONE
			UInt_64 row = my - y
			row = row / ih
			If (row >= n)
				Return DD_NONE
			Return row
		}

		UInt_64 HitWatchSizeCol(UInt_64 mx, UInt_64 my)
		{
			If (HitWatchList(mx, my) == 0)
				Return DD_NONE
			UInt_64 ln = ehs::Debugger::WatchViewCount()
			If (ln == 0)
				Return DD_NONE
			If (g_dbg_watch_h == 0)
				Return DD_NONE
			UInt_64 rel = my - g_watch_list_y0
			UInt_64 row = g_watch_vscroll + rel / g_dbg_watch_h
			If (row >= ln)
				Return DD_NONE
			If (ehs::Debugger::WatchViewCanHeapSize(row) == 0)
				Return DD_NONE
			UInt_64 origin = g_watch_list_x0 + WatchSizeColX()
			UInt_64 contentX = mx + g_watch_hscroll
			If (contentX < origin)
				Return DD_NONE
			If (contentX >= origin + WatchSizeColW())
				Return DD_NONE
			Return row
		}

		UInt_64 HitWatchNameCol(UInt_64 mx, UInt_64 my)
		{
			If (HitWatchList(mx, my) == 0)
				Return DD_NONE
			UInt_64 ln = ehs::Debugger::WatchViewCount()
			If (ln == 0)
				Return DD_NONE
			If (g_dbg_watch_h == 0)
				Return DD_NONE
			UInt_64 rel = my - g_watch_list_y0
			UInt_64 wi = g_watch_vscroll + rel / g_dbg_watch_h
			If (wi >= ln)
				Return DD_NONE
			UInt_64 typeOrigin = g_watch_list_x0 + WatchTypeColX()
			UInt_64 contentX = mx + g_watch_hscroll
			If (contentX >= typeOrigin)
				Return DD_NONE
			Return wi
		}

		UInt_64 HitWatchTypeCol(UInt_64 mx, UInt_64 my)
		{
			If (HitWatchList(mx, my) == 0)
				Return DD_NONE
			UInt_64 ln = ehs::Debugger::WatchViewCount()
			If (ln == 0)
				Return DD_NONE
			If (g_dbg_watch_h == 0)
				Return DD_NONE
			UInt_64 rel = my - g_watch_list_y0
			UInt_64 row = g_watch_vscroll + rel / g_dbg_watch_h
			If (row >= ln)
				Return DD_NONE
			UInt_64 typeOrigin = g_watch_list_x0 + WatchTypeColX()
			UInt_64 valOrigin = g_watch_list_x0 + WatchValColX()
			UInt_64 contentX = mx + g_watch_hscroll
			If (contentX < typeOrigin)
				Return DD_NONE
			If (contentX >= valOrigin)
				Return DD_NONE
			Return row
		}

		UInt_64 HitTbDdItem(UInt_64 mx, UInt_64 my)
		{
			If (g_tb_dd == 0)
				Return DD_NONE
			UInt_64 x = TbDdX()
			UInt_64 y = MENU_H
			UInt_64 n = TbDdCount()
			UInt_64 h = n * MENU_ITEM_H
			UInt_64 w = TbDdW()
			If (mx < x)
				Return DD_NONE
			If (mx >= x + w)
				Return DD_NONE
			If (my < y)
				Return DD_NONE
			If (my >= y + h)
				Return DD_NONE
			UInt_64 item = my - y
			item = item / MENU_ITEM_H
			If (item >= n)
				Return DD_NONE
			Return item
		}

		Void RunMenuItem(UInt_64 menu, UInt_64 item)
		{
			If (menu == 1)
			{
				If (item == 0)
				{
					/* New File always has a tab — open untitled if none left. */
					If (g_tab_count == 0)
					{
						SetTabPath(0, g_untitled)
						g_tab_count = 1
						g_active_tab = 0
					}
					ehs::Buffer::Clear()
					ehs::Buffer::SetPath(g_untitled)
					SetTabPath(g_active_tab, g_untitled)
					g_status_kind = 0
					ehs::Window::MarkDirty()
					PersistProjectSession()
				}
				Elif (item == 1)
				{
					If (ehs::Dialog::AskName(g_dlg_name, 128) == 0)
					{
						If (ehs::Dialog::PickFolder(g_path_buf, 512) == 0)
						{
							If (ehs::Project::Create(g_path_buf, g_dlg_name) == 0)
								ApplyProject()
						}
					}
				}
				Elif (item == 2)
				{
					If (ehs::Dialog::PickProjectFile(g_path_buf, 512) == 0)
					{
						If (ehs::Project::Load(g_path_buf) == 0)
							ApplyProject()
					}
				}
				Elif (item == 3)
				{
					/* Open any file in the editor — including .arctyx manifests.
					   Use Open Project… to load a project instead. */
					If (ehs::Dialog::PickSourceFile(g_path_buf, 512) == 0)
						OpenOrFocusPath(g_path_buf)
				}
				Elif (item == 4)
					ehs::Buffer::Save()
				Elif (item == 5)
					PersistProjectSession()
				Elif (item == 6)
					ehs::Setup::Change()
				Elif (item == 7)
					ehs::Window::RequestClose()
			}
			Elif (menu == 2)
			{
				If (item == 0)
				{
					ehs::WatchBar::Blur()
					ehs::FindBar::Focus()
				}
				Elif (item == 1)
				{
					If (ehs::FindBar::Focused() != 0)
						ehs::FindBar::Copy()
					Elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::Copy()
					Elif (ConHasSel() != 0)
						ConCopy()
					Else
						ehs::Buffer::Copy()
				}
				Elif (item == 2)
				{
					If (ehs::FindBar::Focused() != 0)
						ehs::FindBar::SelectAll()
					Elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::SelectAll()
					Elif (ConFocused() != 0)
						ConSelectAll()
					Else
					{
						Char_8 *p = ehs::Buffer::Path()
						If (p[0] != 0)
							ehs::Buffer::SelectAll()
					}
				}
			}
			Elif (menu == 3)
			{
				If (item == 0)
					ShowConsolePanel()
				Elif (item == 1)
					ShowBuildPanel()
				Elif (item == 2)
					ShowDebugPanel()
				Elif (item == 3)
					ShowGitPanel()
				Elif (item == 4)
					ShowDepsPanel()
			}
			Elif (menu == 4)
			{
				If (ehs::Libc::HostLinux() != 0)
				{
					If (item == 0)
						system(g_cmd_arctyx_gh_linux)
					Elif (item == 1)
						system(g_cmd_wiki_linux)
					Elif (item == 2)
						system(g_cmd_github_linux)
				}
				Else
				{
					If (item == 0)
						system(g_cmd_arctyx_gh)
					Elif (item == 1)
						system(g_cmd_wiki)
					Elif (item == 2)
						system(g_cmd_github)
				}
			}
			g_menu = 0
			ehs::Window::MarkDirty()
			Return
		}

		UInt_64 CtxItemCount()
		{
			If (g_ctx == 1)
				Return 5
			If (g_ctx == 2)
				Return 5
			If (g_ctx == 3)
				Return 6
			If (g_ctx == 4)
				Return 4
			If (g_ctx == 5)
				Return 2
			Return 0
		}

		Char_8 *CtxItemLabel(UInt_64 row)
		{
			If (g_ctx == 1)
			{
				If (row == 0)
					Return g_cx_cut
				If (row == 1)
					Return g_cx_copy
				If (row == 2)
					Return g_cx_paste
				If (row == 3)
					Return g_cx_selall
				Return g_cx_find
			}
			If (g_ctx == 2)
			{
				If (row == 0)
					Return g_cx_open
				If (row == 1)
					Return g_cx_ren
				If (row == 2)
					Return g_cx_del
				If (row == 3)
					Return g_cx_path
				Return CtxRevealLabel()
			}
			If (g_ctx == 3)
			{
				If (row == 0)
					Return g_cx_newf
				If (row == 1)
					Return g_cx_newd
				If (row == 2)
					Return g_cx_ren
				If (row == 3)
					Return g_cx_del
				If (row == 4)
					Return g_cx_path
				Return CtxRevealLabel()
			}
			If (g_ctx == 4)
			{
				If (row == 0)
					Return g_cx_newf
				If (row == 1)
					Return g_cx_newd
				If (row == 2)
					Return g_cx_path
				Return CtxRevealLabel()
			}
			If (row == 0)
				Return g_cx_path
			Return CtxRevealLabel()
		}

		UInt_64 CtxItemChars(UInt_64 row)
		{
			Char_8 *s = CtxItemLabel(row)
			UInt_64 n = 0
			While (n < 64)
			{
				UInt_64 ch = s[n]
				ch = ch & 255
				If (ch == 0)
					Return n
				++n
			}
			Return n
		}

		UInt_64 CtxDropW()
		{
			UInt_64 n = CtxItemCount()
			UInt_64 w = 96
			UInt_64 row = 0
			While (row < n)
			{
				UInt_64 lw = CtxItemChars(row) * CHAR_W
				lw = lw + ACTION_PAD_X + ACTION_PAD_X
				If (lw > w)
					w = lw
				++row
			}
			Return w
		}

		Void PlaceCtx(UInt_64 mx, UInt_64 my)
		{
			UInt_64 n = CtxItemCount()
			g_ctx_w = CtxDropW()
			g_ctx_h = n * MENU_ITEM_H
			g_ctx_x = mx
			g_ctx_y = my
			UInt_64 winW = ehs::Window::Width()
			UInt_64 winH = ehs::Window::Height()
			If (g_ctx_x + g_ctx_w > winW)
			{
				If (winW > g_ctx_w)
					g_ctx_x = winW - g_ctx_w
				Else
					g_ctx_x = 0
			}
			If (g_ctx_y + g_ctx_h > winH)
			{
				If (winH > g_ctx_h)
					g_ctx_y = winH - g_ctx_h
				Else
					g_ctx_y = 0
			}
			Return
		}

		UInt_64 HitCtxItem(UInt_64 mx, UInt_64 my)
		{
			If (g_ctx == 0)
				Return DD_NONE
			If (mx < g_ctx_x)
				Return DD_NONE
			If (mx >= g_ctx_x + g_ctx_w)
				Return DD_NONE
			If (my < g_ctx_y)
				Return DD_NONE
			If (my >= g_ctx_y + g_ctx_h)
				Return DD_NONE
			UInt_64 item = my - g_ctx_y
			item = item / MENU_ITEM_H
			If (item >= CtxItemCount())
				Return DD_NONE
			Return item
		}

		UInt_64 HitEditorPane(UInt_64 mx, UInt_64 my)
		{
			If (g_tab_count == 0)
				Return 0
			If (mx < g_ed_x0)
				Return 0
			If (my < g_ed_y0)
				Return 0
			If (my >= g_ed_y1)
				Return 0
			Return 1
		}

		UInt_64 HitExplorerRowAny(UInt_64 mx, UInt_64 my)
		{
			UInt_64 listY = g_ex_list_y
			UInt_64 listBot = g_ex_list_bot
			UInt_64 rowH = g_ex_row_h
			If (listY == 0)
				Return DD_NONE
			If (my < listY)
				Return DD_NONE
			If (my >= listBot)
				Return DD_NONE
			If (g_ex_list_r != 0)
			{
				If (mx >= g_ex_list_r)
					Return DD_NONE
			}
			If (rowH == 0)
				rowH = ROW_H
			UInt_64 row = my - listY
			row = row / rowH
			UInt_64 iy = listY + row * rowH
			If (iy + rowH > listBot)
				Return DD_NONE
			row = row + g_ex_scroll
			If (row >= ExplorerCount())
				Return DD_NONE
			Return row
		}

		Void OpenCtx(UInt_64 kind, UInt_64 mx, UInt_64 my)
		{
			g_menu = 0
			g_tb_dd = 0
			g_watch_ty_dd = 0
			g_dd_hot = DD_NONE
			g_ctx = kind
			g_ctx_hot = DD_NONE
			PlaceCtx(mx, my)
			ehs::Window::MarkDirty()
			Return
		}

		UInt_64 CtxPathUnder(Char_8 *path, Char_8 *prefix)
		{
			If (path == 0)
				Return 0
			If (prefix == 0)
				Return 0
			UInt_64 i = 0
			While (i < 512)
			{
				UInt_64 a = path[i]
				UInt_64 b = prefix[i]
				a = a & 255
				b = b & 255
				If (b == 0)
				{
					If (a == 0)
						Return 1
					If (a == 47)
						Return 1
					If (a == 92)
						Return 1
					Return 0
				}
				If (a != b)
					Return 0
				++i
			}
			Return 0
		}

		Void CtxCloseTabsUnder(Char_8 *abs)
		{
			UInt_64 i = g_tab_count
			While (i != 0)
			{
				--i
				If (CtxPathUnder(TabPath(i), abs) != 0)
					CloseTab(i)
			}
			Return
		}

		Void CtxRetargetTabs(Char_8 *oldAbs, Char_8 *newAbs)
		{
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				If (CtxPathUnder(TabPath(i), oldAbs) != 0)
				{
					Char_8 next[512]
					UInt_64 n = 0
					While (n + 1 < 512)
					{
						UInt_64 ch = newAbs[n]
						ch = ch & 255
						next[n] = ch
						If (ch == 0)
							Break
						++n
					}
					UInt_64 oldN = 0
					While (oldAbs[oldN] != 0)
						++oldN
					Char_8 *rest = TabPath(i) + oldN
					UInt_64 r = 0
					While (n + 1 < 512)
					{
						UInt_64 ch = rest[r]
						ch = ch & 255
						next[n] = ch
						If (ch == 0)
							Break
						++n
						++r
					}
					next[511] = 0
					SetTabPath(i, next)
					If (i == g_active_tab)
						ehs::Buffer::SetPath(TabPath(i))
				}
				++i
			}
			Return
		}

		Void CtxDeleteTree(Char_8 *abs)
		{
			If (abs == 0)
				Return
			If (abs[0] == 0)
				Return
			If (ExIsDirAbs(abs) != 0)
			{
				UInt_64 dir = ehs::Libc::OpenDir(abs)
				If (dir != 0)
				{
					While (1)
					{
						UInt_64 ent = ehs::Libc::ReadDir(dir)
						If (ent == 0)
							Break
						ExCopyDirentName(ent)
						UInt_64 c0 = g_ex_name_buf[0]
						c0 = c0 & 255
						If (c0 == 0)
							Continue
						If (c0 == 46)
						{
							UInt_64 c1 = g_ex_name_buf[1]
							c1 = c1 & 255
							If (c1 == 0)
								Continue
							If (c1 == 46)
							{
								UInt_64 c2 = g_ex_name_buf[2]
								c2 = c2 & 255
								If (c2 == 0)
									Continue
							}
						}
						Char_8 child[512]
						ehs::Project::Join(child, 512, abs, g_ex_name_buf)
						CtxDeleteTree(child)
					}
					ehs::Libc::CloseDir(dir)
				}
				rmdir(abs)
				Return
			}
			unlink(abs)
			Return
		}

		Void CtxCopyPath()
		{
			UInt_64 n = 0
			While (g_ctx_abs[n] != 0)
				++n
			ehs::Clipboard::Set(g_ctx_abs, n)
			Return
		}

		Char_8 *CtxRevealLabel()
		{
			If (ehs::Libc::HostLinux() != 0)
				Return g_cx_reveal_linux
			Return g_cx_reveal
		}

		Void CtxReveal()
		{
			If (ehs::Libc::HostLinux() != 0)
			{
				CtxRevealLinux()
				Return
			}
			Char_8 cmd[640]
			Char_8 pre[] = "explorer /select,\""
			UInt_64 n = 0
			While (pre[n] != 0)
			{
				cmd[n] = pre[n]
				++n
			}
			UInt_64 i = 0
			While (g_ctx_abs[i] != 0)
			{
				If (n + 3 >= 640)
					Break
				cmd[n] = g_ctx_abs[i]
				++n
				++i
			}
			cmd[n] = 34
			++n
			cmd[n] = 0
			system(cmd)
			Return
		}

		Void CtxRevealLinux()
		{
			Char_8 cmd[640]
			Char_8 pre[] = "xdg-open \""
			UInt_64 n = 0
			While (pre[n] != 0)
			{
				cmd[n] = pre[n]
				++n
			}
			Char_8 parent[512]
			CopyZ(parent, g_ctx_abs, 512)
			UInt_64 last = 0
			UInt_64 i = 0
			While (parent[i] != 0)
			{
				UInt_64 ch = parent[i]
				ch = ch & 255
				If (ch == 47)
					last = i
				++i
			}
			If (last != 0)
				parent[last] = 0
			i = 0
			While (parent[i] != 0)
			{
				If (n + 3 >= 640)
					Break
				cmd[n] = parent[i]
				++n
				++i
			}
			cmd[n] = 34
			++n
			cmd[n] = 0
			system(cmd)
			Return
		}

		Void CtxRename()
		{
			If (g_ctx_row == DD_NONE)
				Return
			Char_8 *label = ExplorerLabel(g_ctx_row)
			If (ehs::Dialog::AskRename(label, g_dlg_name, 128) != 0)
				Return
			If (ExNameOk(g_dlg_name) == 0)
				Return
			Char_8 parent[256]
			parent[0] = 0
			Char_8 *rel = g_ctx_rel
			UInt_64 last = 0
			UInt_64 i = 0
			While (rel[i] != 0)
			{
				UInt_64 ch = rel[i]
				ch = ch & 255
				If (ch == 47)
					last = i + 1
				If (ch == 92)
					last = i + 1
				++i
			}
			If (last != 0)
			{
				UInt_64 p = 0
				While (p + 1 < last)
				{
					parent[p] = rel[p]
					++p
				}
				parent[p] = 0
			}
			Char_8 newRel[256]
			ExJoinRel(newRel, 256, parent, g_dlg_name)
			Char_8 newAbs[512]
			ehs::Project::Join(newAbs, 512, ehs::Project::Root(), newRel)
			If (ehs::Project::Exists(newAbs) != 0)
				Return
			If (rename(g_ctx_abs, newAbs) != 0)
				Return
			ehs::Project::RenameFile(g_ctx_rel, newRel)
			CtxRetargetTabs(g_ctx_abs, newAbs)
			PersistProjectSession()
			MarkExplorerDirty()
			RebuildExplorer()
			SyncExplorerSel()
			ehs::Window::MarkDirty()
			Return
		}

		Void CtxDelete()
		{
			If (ehs::Dialog::Confirm(g_cx_delmsg) == 0)
				Return
			CtxCloseTabsUnder(g_ctx_abs)
			CtxDeleteTree(g_ctx_abs)
			ehs::Project::RemoveFile(g_ctx_rel)
			PersistProjectSession()
			MarkExplorerDirty()
			RebuildExplorer()
			SyncExplorerSel()
			ehs::Window::MarkDirty()
			Return
		}

		Void RunCtxItem(UInt_64 item)
		{
			UInt_64 kind = g_ctx
			g_ctx = 0
			g_dd_hot = DD_NONE
			If (kind == 1)
			{
				If (item == 0)
					ehs::Buffer::Cut()
				Elif (item == 1)
					ehs::Buffer::Copy()
				Elif (item == 2)
					ehs::Buffer::Paste()
				Elif (item == 3)
					ehs::Buffer::SelectAll()
				Elif (item == 4)
				{
					ehs::WatchBar::Blur()
					ehs::FindBar::Focus()
				}
			}
			Elif (kind == 2)
			{
				If (item == 0)
					OpenOrFocusPath(g_ctx_abs)
				Elif (item == 1)
					CtxRename()
				Elif (item == 2)
					CtxDelete()
				Elif (item == 3)
					CtxCopyPath()
				Elif (item == 4)
					CtxReveal()
			}
			Elif (kind == 3)
			{
				If (item == 0)
					ExplorerAddFile(g_ctx_row)
				Elif (item == 1)
					ExplorerAddFolder(g_ctx_row)
				Elif (item == 2)
					CtxRename()
				Elif (item == 3)
					CtxDelete()
				Elif (item == 4)
					CtxCopyPath()
				Elif (item == 5)
					CtxReveal()
			}
			Elif (kind == 4)
			{
				If (item == 0)
					ExplorerAddFile(EX_ADD_ROOT)
				Elif (item == 1)
					ExplorerAddFolder(EX_ADD_ROOT)
				Elif (item == 2)
					CtxCopyPath()
				Elif (item == 3)
					CtxReveal()
			}
			Elif (kind == 5)
			{
				If (item == 0)
					CtxCopyPath()
				Elif (item == 1)
					CtxReveal()
			}
			ehs::Window::MarkDirty()
			Return
		}

		Void HandleRightClick(UInt_64 mx, UInt_64 my)
		{
			If (HitEditorPane(mx, my) != 0)
			{
				OpenCtx(1, mx, my)
				Return
			}
			If (HitExplorerPane(mx, my) != 0)
			{
				UInt_64 row = HitExplorerRowAny(mx, my)
				If (row != DD_NONE)
				{
					g_ctx_row = row
					CopyZ(g_ctx_abs, ExplorerPath(row), 512)
					CopyZ(g_ctx_rel, ExPathSlot(row), 256)
					g_ex_sel = row
					If (ehs::Project::IsLibraryPath(g_ctx_abs) != 0)
						OpenCtx(5, mx, my)
					Elif (ExplorerIsDir(row) != 0)
						OpenCtx(3, mx, my)
					Else
						OpenCtx(2, mx, my)
					Return
				}
				If (ehs::Project::Loaded() != 0)
				{
					g_ctx_row = DD_NONE
					CopyZ(g_ctx_abs, ehs::Project::Root(), 512)
					g_ctx_rel[0] = 0
					OpenCtx(4, mx, my)
					Return
				}
			}
			CloseMenu()
			Return
		}

		Void DrawCtxMenu()
		{
			If (g_ctx == 0)
				Return
			UInt_64 n = CtxItemCount()
			ehs::Draw::FillRect(g_ctx_x, g_ctx_y, g_ctx_w, g_ctx_h, COL_MENU)
			ehs::Draw::HLine(g_ctx_x, g_ctx_y, g_ctx_w, COL_BORDER)
			ehs::Draw::HLine(g_ctx_x, g_ctx_y + g_ctx_h - 1, g_ctx_w, COL_BORDER)
			ehs::Draw::VLine(g_ctx_x, g_ctx_y, g_ctx_h, COL_BORDER)
			ehs::Draw::VLine(g_ctx_x + g_ctx_w - 1, g_ctx_y, g_ctx_h, COL_BORDER)
			For (UInt_64 row = 0; row < n; ++row)
			{
				UInt_64 iy = g_ctx_y + row * MENU_ITEM_H
				UInt_64 face = DdRowFace(row)
				If (face != 0)
					ehs::Draw::FillRect(g_ctx_x + 1, iy, g_ctx_w - 2, MENU_ITEM_H, face)
				UInt_64 ty = TextY(iy, MENU_ITEM_H)
				If (face != 0)
					ehs::Draw::SetBrush(COL_WHITE)
				Else
					ehs::Draw::SetBrush(COL_TEXT)
				ehs::Draw::DrawText(g_ctx_x + ACTION_PAD_X, ty, CtxItemLabel(row))
			}
			Return
		}

		Void DrawMenuDropdown()
		{
			If (g_menu == 0)
				Return
			UInt_64 x = MenuLabelX(g_menu)
			UInt_64 y = MENU_H
			UInt_64 n = MenuItemCount(g_menu)
			UInt_64 h = n * MENU_ITEM_H
			UInt_64 w = MenuDropW(g_menu)
			ehs::Draw::FillRect(x, y, w, h, COL_MENU)
			ehs::Draw::HLine(x, y, w, COL_BORDER)
			ehs::Draw::HLine(x, y + h - 1, w, COL_BORDER)
			ehs::Draw::VLine(x, y, h, COL_BORDER)
			ehs::Draw::VLine(x + w - 1, y, h, COL_BORDER)
			For (UInt_64 row = 0; row < n; ++row)
			{
				UInt_64 iy = y + row * MENU_ITEM_H
				UInt_64 face = DdRowFace(row)
				If (face != 0)
					ehs::Draw::FillRect(x + 1, iy, w - 2, MENU_ITEM_H, face)
				UInt_64 ty = TextY(iy, MENU_ITEM_H)
				If (face != 0)
					ehs::Draw::SetBrush(COL_WHITE)
				Else
					ehs::Draw::SetBrush(COL_TEXT)
				ehs::Draw::DrawText(x + ACTION_PAD_X, ty, MenuItemLabel(g_menu, row))
			}
			Return
		}

		UInt_64 HitMenuLabel(UInt_64 mx, UInt_64 my)
		{
			If (my >= MENU_H)
				Return 0
			UInt_64 id = 1
			While (id <= MENU_COUNT)
			{
				UInt_64 x0 = MenuLabelX(id)
				UInt_64 x1 = x0 + MenuLabelW(id)
				If (mx >= x0)
				{
					If (mx < x1)
						Return id
				}
				++id
			}
			Return 0
		}

		UInt_64 HitMenuItem(UInt_64 mx, UInt_64 my)
		{
			If (g_menu == 0)
				Return DD_NONE
			UInt_64 x = MenuLabelX(g_menu)
			UInt_64 y = MENU_H
			UInt_64 n = MenuItemCount(g_menu)
			UInt_64 h = n * MENU_ITEM_H
			UInt_64 w = MenuDropW(g_menu)
			If (mx < x)
				Return DD_NONE
			If (mx >= x + w)
				Return DD_NONE
			If (my < y)
				Return DD_NONE
			If (my >= y + h)
				Return DD_NONE
			UInt_64 item = my - y
			item = item / MENU_ITEM_H
			If (item >= n)
				Return DD_NONE
			Return item
		}

		/* 0=none, 1=vertical bar, 2=horizontal bar */
		UInt_64 HitScrollbar(UInt_64 mx, UInt_64 my)
		{
			If (g_sb_vert == 0)
			{
				If (g_sb_horiz == 0)
					Return 0
			}
			UInt_64 tr = g_ed_text_r
			UInt_64 tb = g_ed_text_b
			UInt_64 sbR = tr
			If (g_sb_vert != 0)
				sbR = tr + SB_THICK
			If (g_sb_vert != 0)
			{
				If (mx >= tr)
				{
					If (mx < sbR)
					{
						If (my >= g_ed_y0)
						{
							If (my < tb)
								Return 1
						}
					}
				}
			}
			If (g_sb_horiz != 0)
			{
				If (my >= tb)
				{
					If (my < tb + SB_THICK)
					{
						If (mx >= g_ed_x0)
						{
							If (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		Void UpdatePointerCursor()
		{
			If (ehs::Window::MouseInside() == 0)
				Return
			UInt_64 mx = ehs::Window::MouseX()
			UInt_64 my = ehs::Window::MouseY()
			If (g_tab_drag_on != 0 || g_tab_settle != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (g_bot_drag_on != 0 || g_bot_settle != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			/* Overlay menus cover the editor, explorer, and splitters.
			   Keep the arrow so those components do not change the pointer. */
			If (g_ctx != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (g_menu != 0)
			{
				If (HitMenuItem(mx, my) != DD_NONE)
				{
					ehs::Window::SetCursorKind(1)
					Return
				}
			}
			If (g_tb_dd != 0)
			{
				If (HitTbDdItem(mx, my) != DD_NONE)
				{
					ehs::Window::SetCursorKind(1)
					Return
				}
			}
			If (g_watch_ty_dd != 0)
			{
				If (HitWatchTypeDdItem(mx, my) != DD_NONE)
				{
					ehs::Window::SetCursorKind(1)
					Return
				}
			}
			If (g_con_drag != 0)
			{
				ehs::Window::SetCursorKind(11)
				Return
			}
			If (g_ex_drag != 0)
			{
				ehs::Window::SetCursorKind(18)
				Return
			}
			If (HitConsoleSplit(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(11)
				Return
			}
			If (HitExplorerSplit(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(18)
				Return
			}
			If (HitExplorerScrollbar(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (HitScrollbar(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (HitWatchScrollbar(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (HitStackScrollbar(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (HitBpScrollbar(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (HitConScrollbar(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (HitDepScrollbar(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			/* Find-bar chrome (close / case / expand) — arrow, not I-beam. */
			If (HitFindClose(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (HitFindCase(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (HitFindExpand(mx, my) != 0)
			{
				ehs::Window::SetCursorKind(1)
				Return
			}
			If (HitFindBar(mx, my) != 0)
			{
				/* Text fields use I-beam; rest of strip stays arrow. */
				If (HitFindInput(mx, my) != 0)
				{
					ehs::Window::SetCursorKind(2)
					Return
				}
				If (HitReplaceInput(mx, my) != 0)
				{
					ehs::Window::SetCursorKind(2)
					Return
				}
				ehs::Window::SetCursorKind(1)
				Return
			}
			/* Resize edges win over editor I-beam (unless maximized). */
			If (ehs::Window::Maximized() == 0)
			{
				UInt_64 edge = HitResizeEdge(mx, my)
				If (edge != 0)
				{
					ehs::Window::SetCursorKind(10 + edge)
					Return
				}
			}
			/* I-beam over source text and Console / Build log text. */
			UInt_64 kind = 1
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 bot = ConsoleTopY()
			If (my >= contentTop)
			{
				If (my < bot)
				{
					If (mx >= g_ed_text_x)
					{
						If (mx < g_ed_text_r)
						{
							If (my >= g_ed_text_y)
							{
								If (my < g_ed_text_b)
									kind = 2
							}
						}
					}
				}
			}
			If (g_bot_tab <= 1)
			{
				If (HitConList(mx, my) != 0)
					kind = 2
			}
			ehs::Window::SetCursorKind(kind)
			Return
		}

		Void UpdateHover()
		{
			UInt_64 mx = ehs::Window::MouseX()
			UInt_64 my = ehs::Window::MouseY()
			If (ehs::Window::MouseButtons() == 0)
			{
				/* Release ends thumb highlight — one full redraw, not chrome-only. */
				If (g_sb_drag != 0)
				{
					g_sb_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_watch_sb_drag != 0)
				{
					g_watch_sb_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_stack_sb_drag != 0)
				{
					g_stack_sb_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_bp_sb_drag != 0)
				{
					g_bp_sb_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_con_sb_drag != 0)
				{
					g_con_sb_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_dep_sb_drag != 0)
				{
					g_dep_sb_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_ex_sb_drag != 0)
				{
					g_ex_sb_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_ed_sel_drag != 0)
				{
					g_ed_sel_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_con_sel_drag != 0)
				{
					g_con_sel_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_field_drag != 0)
				{
					g_field_drag = 0
					ehs::Window::MarkDirty()
				}
				If (g_con_drag != 0)
				{
					g_con_drag = 0
					PersistProjectSession()
					ehs::Window::MarkDirty()
				}
				If (g_ex_drag != 0)
				{
					g_ex_drag = 0
					PersistProjectSession()
					ehs::Window::MarkDirty()
				}
				If (g_tab_drag != 0)
					EndTabDrag()
				If (g_bot_drag != 0)
					EndBotDrag()
			}
			Elif (g_tab_drag != 0)
			{
				DragTabs(mx)
			}
			Elif (g_bot_drag != 0)
			{
				DragBotTabs(mx)
			}
			Elif (g_ed_sel_drag != 0)
			{
				UInt_64 pos = EditorPosAt(mx, my)
				If (pos != ehs::Buffer::Cursor())
				{
					ehs::Buffer::ExtendTo(pos)
					ehs::Window::MarkDirty()
				}
			}
			Elif (g_con_sel_drag != 0)
			{
				ConDragSel(mx, my)
			}
			Elif (g_field_drag != 0)
			{
				UInt_64 fpos = FieldPosAt(g_field_drag, mx)
				If (g_field_drag == 1)
				{
					If (fpos != ehs::FindBar::Cursor())
					{
						ehs::FindBar::ExtendTo(fpos)
						ehs::Window::MarkDirty()
					}
				}
				Elif (g_field_drag == 2)
				{
					If (fpos != ehs::FindBar::Cursor())
					{
						ehs::FindBar::ExtendTo(fpos)
						ehs::Window::MarkDirty()
					}
				}
				Elif (g_field_drag == 3)
				{
					If (fpos != ehs::WatchBar::Cursor())
					{
						ehs::WatchBar::ExtendTo(fpos)
						ehs::Window::MarkDirty()
					}
				}
			}
			Elif (g_con_drag != 0)
			{
				If (my != g_con_drag_my)
				{
					/* Dragging the top edge up grows the console. */
					UInt_64 nh = g_con_drag_h
					If (my < g_con_drag_my)
						nh = g_con_drag_h + (g_con_drag_my - my)
					Elif (my > g_con_drag_my)
					{
						UInt_64 d = my - g_con_drag_my
						If (d < g_con_drag_h)
							nh = g_con_drag_h - d
						Else
							nh = CONSOLE_MIN_H
					}
					UInt_64 prev = g_console_h
					SetConsoleH(nh)
					If (g_console_h != prev)
						ehs::Window::MarkDirty()
				}
			}
			Elif (g_ex_drag != 0)
			{
				If (mx != g_ex_drag_mx)
				{
					UInt_64 nw = g_ex_drag_w
					If (mx > g_ex_drag_mx)
						nw = g_ex_drag_w + (mx - g_ex_drag_mx)
					Elif (mx < g_ex_drag_mx)
					{
						UInt_64 d = g_ex_drag_mx - mx
						If (d < g_ex_drag_w)
							nw = g_ex_drag_w - d
						Else
							nw = EX_MIN_W
					}
					UInt_64 prev = g_ex_w
					SetExplorerW(nw)
					If (g_ex_w != prev)
						ehs::Window::MarkDirty()
				}
			}
			Elif (g_sb_drag == 1)
			{
				/* Poll loop runs without motion — only scrub when the pointer moved. */
				If (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollFromVertThumb(my)
				}
			}
			Elif (g_sb_drag == 2)
			{
				If (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollFromHorizThumb(mx)
				}
			}
			Elif (g_watch_sb_drag == 1)
			{
				If (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollWatchFromVertThumb(my)
				}
			}
			Elif (g_watch_sb_drag == 2)
			{
				If (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollWatchFromHorizThumb(mx)
				}
			}
			Elif (g_stack_sb_drag == 1)
			{
				If (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollStackFromVertThumb(my)
				}
			}
			Elif (g_stack_sb_drag == 2)
			{
				If (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollStackFromHorizThumb(mx)
				}
			}
			Elif (g_bp_sb_drag == 1)
			{
				If (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollBpFromVertThumb(my)
				}
			}
			Elif (g_bp_sb_drag == 2)
			{
				If (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollBpFromHorizThumb(mx)
				}
			}
			Elif (g_con_sb_drag == 1)
			{
				If (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollConFromVertThumb(my)
				}
			}
			Elif (g_con_sb_drag == 2)
			{
				If (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollConFromHorizThumb(mx)
				}
			}
			Elif (g_dep_sb_drag == 1)
			{
				If (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollDepFromVertThumb(my)
				}
			}
			Elif (g_dep_sb_drag == 2)
			{
				If (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollDepFromHorizThumb(mx)
				}
			}
			Elif (g_ex_sb_drag == 1)
			{
				If (my != g_sb_drag_my || mx != g_sb_drag_mx)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollExFromVertThumb(my)
				}
			}
			Elif (g_ex_sb_drag == 2)
			{
				If (mx != g_sb_drag_mx || my != g_sb_drag_my)
				{
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ScrollExFromHorizThumb(mx)
				}
			}
			UpdatePointerCursor()

			UInt_64 conSplitHot = HitConsoleSplit(mx, my)
			If (conSplitHot != g_con_split_hot)
			{
				g_con_split_hot = conSplitHot
				ehs::Window::MarkDirty()
			}

			UInt_64 splitHot = HitExplorerSplit(mx, my)
			If (splitHot != g_ex_split_hot)
			{
				g_ex_split_hot = splitHot
				ehs::Window::MarkDirty()
			}

			/* Sticky menu bar: once a menu is open, moving onto another
			   title switches the dropdown (standard desktop menubar). */
			If (g_menu != 0)
			{
				UInt_64 label = HitMenuLabel(mx, my)
				If (label != 0)
				{
					If (label != g_menu)
					{
						g_menu = label
						g_dd_hot = DD_NONE
						ehs::Window::MarkDirty()
					}
				}
			}
			/* Same sticky switch between arch/target/mode/kind/launch toolbar dropdowns. */
			Elif (g_tb_dd != 0)
			{
				UInt_64 btnY = 4
				UInt_64 btnH = MENU_H - 8
				UInt_64 btnBot = btnY + btnH
				If (my >= btnY)
				{
					If (my < btnBot)
					{
						UInt_64 ax = ToolArchX()
						UInt_64 aw = ToolArchW()
						UInt_64 tx = ToolTgtX()
						UInt_64 tw = ToolTgtW()
						UInt_64 mox = ToolModeX()
						UInt_64 mow = ToolModeW()
						UInt_64 kx = ToolKindX()
						UInt_64 kw = ToolKindW()
						UInt_64 gx = ToolGuiX()
						UInt_64 gw = ToolGuiW()
						UInt_64 lx = ToolLaunchX()
						UInt_64 lw = ToolLaunchW()
						If (mx >= ax)
						{
							If (mx < ax + aw)
							{
								If (g_tb_dd != 1)
								{
									g_tb_dd = 1
									g_dd_hot = DD_NONE
									ehs::Window::MarkDirty()
								}
							}
						}
						If (mx >= tx)
						{
							If (mx < tx + tw)
							{
								If (g_tb_dd != 2)
								{
									g_tb_dd = 2
									g_dd_hot = DD_NONE
									ehs::Window::MarkDirty()
								}
							}
						}
						If (mx >= mox)
						{
							If (mx < mox + mow)
							{
								If (g_tb_dd != 4)
								{
									g_tb_dd = 4
									g_dd_hot = DD_NONE
									ehs::Window::MarkDirty()
								}
							}
						}
						If (mx >= kx)
						{
							If (mx < kx + kw)
							{
								If (g_tb_dd != 5)
								{
									g_tb_dd = 5
									g_dd_hot = DD_NONE
									ehs::Window::MarkDirty()
								}
							}
						}
						If (ehs::Build::GuiChoiceVisible() != 0)
						{
							If (mx >= gx)
							{
								If (mx < gx + gw)
								{
									If (g_tb_dd != 6)
									{
										g_tb_dd = 6
										g_dd_hot = DD_NONE
										ehs::Window::MarkDirty()
									}
								}
							}
						}
						If (mx >= lx)
						{
							If (mx < lx + lw)
							{
								If (g_tb_dd != 3)
								{
									g_tb_dd = 3
									g_dd_hot = DD_NONE
									ehs::Window::MarkDirty()
								}
							}
						}
					}
				}
			}

			UInt_64 overlay = OverlayOpen()
			UInt_64 hot = 0
			UInt_64 dbgHit = 0
			If (overlay == 0)
			{
				hot = HitButtonAt(mx, my)
				dbgHit = HitDebugBtn(mx, my)
			}
			If (dbgHit != g_dbg_hit)
			{
				g_dbg_hit = dbgHit
				ehs::Window::MarkDirty()
			}
			UInt_64 ddHot = DD_NONE
			If (g_ctx != 0)
				ddHot = HitCtxItem(mx, my)
			Elif (g_menu != 0)
				ddHot = HitMenuItem(mx, my)
			Elif (g_tb_dd != 0)
				ddHot = HitTbDdItem(mx, my)
			Elif (g_watch_ty_dd != 0)
				ddHot = HitWatchTypeDdItem(mx, my)
			UInt_64 exHot = DD_NONE
			UInt_64 exAdd = DD_NONE
			UInt_64 exFolder = DD_NONE
			If (g_menu == 0)
			{
				If (g_tb_dd == 0)
				{
					If (g_watch_ty_dd == 0)
					{
						If (HitExplorerSplit(mx, my) == 0)
						{
							exFolder = HitExplorerAddFolder(mx, my)
							exAdd = HitExplorerAdd(mx, my)
							If (exFolder == DD_NONE)
							{
								If (exAdd == DD_NONE)
									exHot = HitExplorerRow(mx, my)
							}
						}
					}
				}
			}
			UInt_64 closeHot = 18446744073709551615
			UInt_64 botClose = 18446744073709551615
			UInt_64 conClr = 0
			UInt_64 findClose = 0
			UInt_64 findCase = 0
			UInt_64 findExp = 0
			UInt_64 replNext = 0
			UInt_64 replAll = 0
			If (overlay == 0)
			{
				If (g_tab_drag_on == 0)
				{
					If (g_tab_settle == 0)
						closeHot = HitTabCloseAt(mx, my)
				}
				If (g_bot_drag_on == 0)
				{
					If (g_bot_settle == 0)
						botClose = HitBotTabClose(mx, my)
				}
				conClr = HitConClear(mx, my)
				findClose = HitFindClose(mx, my)
				findCase = HitFindCase(mx, my)
				findExp = HitFindExpand(mx, my)
				replNext = HitReplaceNext(mx, my)
				replAll = HitReplaceAll(mx, my)
			}
			If (hot != g_ui_hot || ddHot != g_dd_hot || exHot != g_ex_hot || exAdd != g_ex_add_hot || exFolder != g_ex_folder_hot || closeHot != g_tab_close_hot || botClose != g_bot_close_hot || conClr != g_con_clr_hot || findClose != g_find_close_hot || findCase != g_find_case_hot || findExp != g_find_exp_hot || replNext != g_repl_next_hot || replAll != g_repl_all_hot)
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
				If (g_ctx != 0 || g_menu != 0 || g_tb_dd != 0 || g_watch_ty_dd != 0 || exHot != DD_NONE || prevEx != DD_NONE || exAdd != DD_NONE || prevAdd != DD_NONE || exFolder != DD_NONE || prevFolder != DD_NONE || botClose != DD_NONE || prevBotClose != DD_NONE || conClr != 0 || prevConClr != 0 || findClose != 0 || prevFindClose != 0 || findCase != 0 || prevFindCase != 0 || findExp != 0 || prevFindExp != 0 || replNext != 0 || prevReplNext != 0 || replAll != 0 || prevReplAll != 0)
					ehs::Window::MarkDirty()
				Else
					ehs::Window::MarkDirtyChrome()
			}
			UInt_64 depAddHot = HitDepAdd(mx, my)
			UInt_64 depXHot = HitDepRowX(mx, my)
			If (depAddHot != g_dep_add_hot || depXHot != g_dep_x_hot)
			{
				g_dep_add_hot = depAddHot
				g_dep_x_hot = depXHot
				ehs::Window::MarkDirty()
			}
			Return
		}

		UInt_64 MonoMs()
		{
			ehs::Libc::ClockGettime(1, g_timespec)
			UInt_64 *t = (UInt_64 *)g_timespec
			UInt_64 ms = t[0] * 1000
			ms = ms + t[1] / 1000000
			Return ms
		}

		/* 1 if buffer/tab path refers to the same source as LocFile. */
		UInt_64 PathMatchesLoc(Char_8 *path)
		{
			If (path == 0)
				Return 0
			Char_8 *file = ehs::Debugger::LocFile()
			If (file == 0)
				Return 0
			If (file[0] == 0)
				Return 0
			If (PathsEqual(path, file) != 0)
				Return 1
			/* Basename-only fallback (DWARF sometimes omits directories). */
			Char_8 *a = PathBase(path)
			Char_8 ba[256]
			CopyZ(ba, a, 256)
			Char_8 *b = PathBase(file)
			If (ehs::Libc::StrCmp(ba, b) == 0)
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
			If (ehs::Debugger::IsStopped() == 0)
			{
				ClearDebugView()
				Return
			}
			UInt_64 line = 0
			If (ehs::Debugger::LocOk() != 0)
				line = ehs::Debugger::LocLine()
			If (line == 0)
			{
				If (ehs::Debugger::StopOn() != 0)
					line = ehs::Debugger::StopLine()
			}
			If (line == 0)
			{
				UInt_64 bi = ehs::Debugger::HitBp()
				If (bi < 64)
					line = ehs::Breakpoints::LineAt(bi)
			}
			If (line == 0)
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
			If (ehs::Debugger::TakeLocDirty() == 0)
				Return
			If (ehs::Debugger::LocOk() == 0)
				Return
			/* Don't rewrite .arctyx while jumping the editor to a stop. */
			UInt_64 prevLock = g_session_lock
			g_session_lock = 1
			Char_8 *file = ehs::Debugger::LocFile()
			UInt_64 line = g_dbg_view_line
			If (line == 0)
				line = 1
			If (file != 0)
			{
				If (file[0] != 0)
				{
					UInt_64 tab = FindTabByPath(file)
					If (tab == DD_NONE)
					{
						UInt_64 ti = 0
						While (ti < g_tab_count)
						{
							If (PathMatchesLoc(TabPath(ti)) != 0)
							{
								tab = ti
								Break
							}
							++ti
						}
					}
					If (tab != DD_NONE)
						ActivateTab(tab)
					Else
					{
						UInt_64 n = ExplorerCount()
						UInt_64 i = 0
						UInt_64 hit = DD_NONE
						While (i < n)
						{
							Char_8 abs[512]
							CopyZ(abs, ExplorerPath(i), 512)
							If (PathMatchesLoc(abs) != 0)
							{
								hit = i
								Break
							}
							++i
						}
						If (hit != DD_NONE)
						{
							If (ehs::Project::IsLibraryPath(ExplorerPath(hit)) == 0)
								OpenOrFocusPath(ExplorerPath(hit))
						}
						Else
							OpenOrFocusPath(file)
					}
				}
			}
			ehs::Buffer::SetCursor(ehs::Buffer::OffsetOfLine(line))
			g_session_lock = prevLock
			ehs::Window::MarkDirty()
			Return
		}

		/* Automation hook: write "over"/"into"/"cont" to /tmp/arctyx_studio_cmd */
		Void PollStudioCmd()
		{
			Char_8 path[] = "/tmp/arctyx_studio_cmd"
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(path, modeR)
			If (fp == 0)
				Return
			Char_8 buf[32]
			buf[0] = 0
			fgets(buf, 32, fp)
			fclose(fp)
			unlink(path)
			UInt_64 c0 = buf[0]
			c0 = c0 & 255
			/* d=debug-start, o=over, i=into, c=cont, s=stop, r=toggle regs */
			If (c0 == 100)
			{
				g_run_mode = 1
				DoDebugStart()
			}
			Elif (c0 == 111)
				ehs::Debugger::StepOver()
			Elif (c0 == 105)
				ehs::Debugger::StepInto()
			Elif (c0 == 99)
			{
				If (ehs::Debugger::Cont() == 0)
					WaitDebuggerStop()
			}
			Elif (c0 == 115)
				DoTerminate()
			Elif (c0 == 114)
			{
				If (g_watch_regs == 1)
					g_watch_regs = 0
				Else
					g_watch_regs = 1
			}
			Else
				Return
			SyncDebugLocation()
			ehs::Window::MarkDirty()
			Return
		}

		Void CommitWatchInput()
		{
			If (ehs::WatchBar::Len() == 0)
				Return
			If (ehs::Debugger::WatchAddByName(ehs::WatchBar::Text()) == 0)
				ehs::WatchBar::Clear()
			ehs::WatchBar::Focus()
			ehs::Window::MarkDirty()
			Return
		}

		Void CommitWatchSize()
		{
			If (ehs::WatchSizeBar::Focused() == 0)
				Return
			ehs::Debugger::WatchViewApplySize(ehs::WatchSizeBar::Index(), ehs::WatchSizeBar::Text())
			ehs::WatchSizeBar::Blur()
			ehs::Window::MarkDirty()
			Return
		}

		/* Each loop iteration — may run faster than 16ms when events arrive. */
		Void Tick()
		{
			If (ehs::WatchBar::TakeCommit() != 0)
				CommitWatchInput()
			If (ehs::WatchSizeBar::TakeCommit() != 0)
				CommitWatchSize()
			If (ehs::Git::TakeCommit() != 0)
			{
				ehs::Git::Commit()
				g_git_need = 0
				ehs::Window::MarkDirty()
			}
			PollStudioCmd()
			UInt_64 hadPid = 0
			If (ehs::Debugger::Pid() != 0)
				hadPid = 1
			If (ehs::Debugger::Poll() != 0)
			{
				/* Process exited / session ended — drop Stop back to Debug/Run. */
				If (hadPid != 0)
				{
					If (ehs::Debugger::Pid() == 0)
						ClearDebugView()
				}
				ehs::Window::MarkDirty()
			}
			/* Async source-step: several insn slices per tick; RunTo waits via Poll. */
			If (ehs::Debugger::StepPending() != 0)
			{
				UInt_64 sn = 0
				While (ehs::Debugger::StepPending() != 0)
				{
					If (ehs::Debugger::IsRunning() != 0)
						Break
					ehs::Debugger::StepTick()
					++sn
					If (sn >= 64)
						Break
				}
				ehs::Window::MarkDirty()
			}
			If (ehs::Build::PollRun() != 0)
				ehs::Window::MarkDirty()
			/* Cont wait can clear pid on exit — refresh Stop→Debug without a click. */
			If (hadPid != 0)
			{
				If (ehs::Debugger::Pid() == 0)
				{
					ClearDebugView()
					ehs::Window::MarkDirty()
				}
			}
			SyncDebugLocation()

			UInt_64 diskNow = MonoMs()
			UInt_64 diskWait = 250
			If (diskNow >= g_disk_poll_ms)
			{
				UInt_64 diskDt = diskNow - g_disk_poll_ms
				If (diskDt >= diskWait)
				{
					g_disk_poll_ms = diskNow
					If (ehs::Buffer::ReloadFromDisk() != 0)
						ehs::Window::MarkDirty()
				}
			}
			Else
				g_disk_poll_ms = diskNow

			UpdatePointerCursor()
			UInt_64 now = MonoMs()
			UInt_64 cur = ehs::Buffer::Cursor()
			UInt_64 findLen = ehs::FindBar::Cursor()
			UInt_64 findFocus = ehs::FindBar::FindFocused()
			UInt_64 replLen = ehs::FindBar::Cursor()
			UInt_64 replFocus = ehs::FindBar::ReplaceFocused()
			UInt_64 watchLen = ehs::WatchBar::Cursor()
			UInt_64 watchFocus = ehs::WatchBar::Focused()
			If (cur != g_blink_cursor)
			{
				g_blink_cursor = cur
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			If (findFocus != 0)
			{
				If (findLen != g_blink_find_len)
				{
					g_blink_find_len = findLen
					g_caret_visible = 1
					g_blink_last_ms = now
				}
			}
			If (findFocus != g_blink_find_focus)
			{
				g_blink_find_focus = findFocus
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			If (replFocus != 0)
			{
				If (replLen != g_blink_repl_len)
				{
					g_blink_repl_len = replLen
					g_caret_visible = 1
					g_blink_last_ms = now
				}
			}
			If (replFocus != g_blink_repl_focus)
			{
				g_blink_repl_focus = replFocus
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			If (watchLen != g_blink_watch_len)
			{
				g_blink_watch_len = watchLen
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			If (watchFocus != g_blink_watch_focus)
			{
				g_blink_watch_focus = watchFocus
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			UInt_64 szLen = ehs::WatchSizeBar::Cursor()
			UInt_64 szFocus = ehs::WatchSizeBar::Focused()
			If (szFocus != 0)
			{
				If (szLen != g_blink_sz_len)
				{
					g_blink_sz_len = szLen
					g_caret_visible = 1
					g_blink_last_ms = now
				}
			}
			If (szFocus != g_blink_sz_focus)
			{
				g_blink_sz_focus = szFocus
				g_caret_visible = 1
				g_blink_last_ms = now
			}
			If (g_blink_last_ms == 0)
				g_blink_last_ms = now
			UInt_64 elapsed = now - g_blink_last_ms
			If (elapsed >= CARET_BLINK_MS)
			{
				g_blink_last_ms = now
				If (g_caret_visible != 0)
					g_caret_visible = 0
				Else
					g_caret_visible = 1
				ehs::Window::MarkDirty()
			}
			TickTabAnim()
			Return
		}

		Void DrawMenuBar()
		{
			UInt_64 w = ehs::Window::Width()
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

			ehs::Draw::FillRect(0, 0, w, mh, COL_MENU)
			ehs::Draw::HLine(0, mh - 1, w, COL_BORDER)

			/* Highlight open menu title. */
			If (g_menu != 0)
			{
				UInt_64 hx = MenuLabelX(g_menu)
				UInt_64 hw = MenuLabelW(g_menu)
				ehs::Draw::FillRect(hx, 2, hw, mh - 4, COL_BTN)
			}

			ehs::Draw::SetBrush(COL_TEXT)
			UInt_64 id = 1
			While (id <= MENU_COUNT)
			{
				UInt_64 lx = MenuLabelX(id)
				ehs::Draw::DrawText(lx + ACTION_PAD_X, ty, MenuLabelText(id))
				++id
			}

			UInt_64 faceArch = BtnFace(4, idleBtn, hoverBtn, pressBtn)
			UInt_64 faceTgt = BtnFace(5, idleBtn, hoverBtn, pressBtn)
			UInt_64 faceMode = BtnFace(9, idleBtn, hoverBtn, pressBtn)
			UInt_64 faceKind = BtnFace(18, idleBtn, hoverBtn, pressBtn)
			UInt_64 faceGui = BtnFace(19, idleBtn, hoverBtn, pressBtn)
			If (g_tb_dd == 1)
				faceArch = COL_BTN
			If (g_tb_dd == 2)
				faceTgt = COL_BTN
			If (g_tb_dd == 4)
				faceMode = COL_BTN
			If (g_tb_dd == 5)
				faceKind = COL_BTN
			If (g_tb_dd == 6)
				faceGui = COL_BTN
			UInt_64 ax = ToolArchX()
			UInt_64 aw = ToolArchW()
			UInt_64 tx = ToolTgtX()
			UInt_64 tw = ToolTgtW()
			UInt_64 mox = ToolModeX()
			UInt_64 mow = ToolModeW()
			UInt_64 kx = ToolKindX()
			UInt_64 kw = ToolKindW()
			UInt_64 gx = ToolGuiX()
			UInt_64 gw = ToolGuiW()
			UInt_64 bx = ToolBuildX()
			UInt_64 bw = ToolBuildW()
			UInt_64 lx = ToolLaunchX()
			UInt_64 lmw = ToolLaunchMainW()
			UInt_64 ldx = ToolLaunchDropX()
			UInt_64 ldw = ToolLaunchDropW()
			UInt_64 idleLaunch = idleRun
			UInt_64 hoverLaunch = hoverRun
			UInt_64 pressLaunch = pressRun
			If (LaunchActive() != 0)
			{
				idleLaunch = COL_EXIT_BAD
				hoverLaunch = 4294901760
				pressLaunch = 4289339904
			}
			Elif (g_run_mode != 0)
			{
				idleLaunch = COL_DEBUG
				hoverLaunch = 4281558332
				pressLaunch = 4278199612
			}
			UInt_64 faceMain = BtnFace(7, idleLaunch, hoverLaunch, pressLaunch)
			UInt_64 faceDrop = BtnFace(8, idleLaunch, hoverLaunch, pressLaunch)
			If (g_tb_dd == 3)
				faceDrop = pressLaunch
			ehs::Draw::FillRect(ax, btnY, aw, btnH, faceArch)
			ehs::Draw::FillRect(tx, btnY, tw, btnH, faceTgt)
			ehs::Draw::FillRect(mox, btnY, mow, btnH, faceMode)
			ehs::Draw::FillRect(kx, btnY, kw, btnH, faceKind)
			If (ehs::Build::GuiChoiceVisible() != 0)
				ehs::Draw::FillRect(gx, btnY, gw, btnH, faceGui)
			ehs::Draw::FillRect(bx, btnY, bw, btnH, BtnFace(6, idleBuild, hoverBuild, pressBuild))
			ehs::Draw::FillRect(lx, btnY, lmw, btnH, faceMain)
			/* Hide launch chevron while a session is active (button is Stop). */
			If (LaunchActive() == 0)
			{
				ehs::Draw::FillRect(ldx, btnY, ldw, btnH, faceDrop)
				ehs::Draw::VLine(ldx, btnY + 3, btnH - 6, COL_BORDER)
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
			ehs::Draw::SetBrush(white)
			UInt_64 ax = ToolArchX()
			UInt_64 aw = ToolArchW()
			ehs::Draw::DrawText(ax + ap, y, ehs::Build::Arch())
			ehs::Draw::DrawText(ax + aw - ap - CHAR_W, y, g_tb_chev)
			UInt_64 tx = ToolTgtX()
			UInt_64 tw = ToolTgtW()
			ehs::Draw::DrawText(tx + ap, y, ehs::Build::Target())
			ehs::Draw::DrawText(tx + tw - ap - CHAR_W, y, g_tb_chev)
			UInt_64 mox = ToolModeX()
			UInt_64 mow = ToolModeW()
			ehs::Draw::DrawText(mox + ap, y, ehs::Build::Mode())
			ehs::Draw::DrawText(mox + mow - ap - CHAR_W, y, g_tb_chev)
			UInt_64 kx = ToolKindX()
			UInt_64 kw = ToolKindW()
			ehs::Draw::DrawText(kx + ap, y, ehs::Build::Kind())
			ehs::Draw::DrawText(kx + kw - ap - CHAR_W, y, g_tb_chev)
			If (ehs::Build::GuiChoiceVisible() != 0)
			{
				UInt_64 gx = ToolGuiX()
				UInt_64 gw = ToolGuiW()
				ehs::Draw::DrawText(gx + ap, y, ehs::Build::GuiLabel())
				ehs::Draw::DrawText(gx + gw - ap - CHAR_W, y, g_tb_chev)
			}
			UInt_64 bx = ToolBuildX()
			UInt_64 lx = ToolLaunchX()
			UInt_64 ldx = ToolLaunchDropX()
			UInt_64 ldw = ToolLaunchDropW()
			ehs::Draw::DrawText(bx + ap, y, g_tb_build)
			ehs::Draw::DrawText(lx + ap, y, LaunchLabel())
			If (LaunchActive() == 0)
				ehs::Draw::DrawText(ldx + (ldw - CHAR_W) / 2, y, g_tb_chev)
			Return
		}

		UInt_64 HitResizeEdge(UInt_64 mx, UInt_64 my)
		{
			UInt_64 w = ehs::Window::Width()
			UInt_64 h = ehs::Window::Height()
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
			/* Caption buttons start at y=4; keep the top resize band above them. */
			UInt_64 topBand = 4
			If (my < topBand)
			{
				If (mx < e)
					Return topLeft
				If (mx + e >= w)
					Return topRight
				Return topE
			}
			/* Menu / tool strip: left and right edges still resize, including
			   the padded caption corner. */
			If (my < MENU_H)
			{
				If (mx < e)
					Return leftE
				If (mx + e >= w)
					Return rightE
				Return none
			}
			If (mx < e)
				left = 1
			If (mx + e >= w)
				right = 1
			If (my < e)
				top = 1
			If (my + e >= h)
				bottom = 1
			If (top != 0)
			{
				If (left != 0)
					Return topLeft
				If (right != 0)
					Return topRight
				Return topE
			}
			If (bottom != 0)
			{
				If (left != 0)
					Return bottomLeft
				If (right != 0)
					Return bottomRight
				Return bottomE
			}
			If (left != 0)
				Return leftE
			If (right != 0)
				Return rightE
			Return none
		}

		Void DrawTabs()
		{
			UInt_64 w = ehs::Window::Width()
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
			UInt_64 mx = ehs::Window::MouseX()
			UInt_64 my = ehs::Window::MouseY()

			ehs::Draw::FillRect(0, ty, w, th, COL_TABBAR)
			UInt_64 borderY = ty + th - 1
			ehs::Draw::HLine(0, borderY, w, COL_BORDER)

			UInt_64 accentY = ty + th - 2
			UInt_64 i = 0
			While (i < g_tab_count)
			{
				UInt_64 floating = 0
				If (g_tab_drag_on != 0)
				{
					If (g_tab_drag_i == i)
						floating = 1
				}
				If (g_tab_settle != 0)
				{
					If (g_tab_drag_i == i)
						floating = 1
				}
				If (floating != 0)
				{
					++i
					Continue
				}
				UInt_64 x0 = TabDrawX(i)
				UInt_64 tabW = TabWAt(i)
				If (x0 >= w)
					Break
				UInt_64 face = colIdle
				If (active == i)
					face = colActive
				Else
				{
					If (OverlayOpen() != 0)
						face = colIdle
					Else
						face = BtnFace(10 + i, colIdle, colHover, colPress)
				}
				ehs::Draw::FillRect(x0, ty, tabW, th - 1, face)
				If (active == i)
					ehs::Draw::FillRect(x0, accentY, tabW, 2, colAccent)
				If (active == i)
					ehs::Draw::SetBrush(colWhite)
				Else
					ehs::Draw::SetBrush(colMuted)
				ehs::Draw::DrawText(x0 + TAB_PAD_X, textY, TabTitle(i))

				/* Close affordance on the right. */
				UInt_64 cx = x0 + tabW - TAB_PAD_X - TAB_CLOSE_W
				UInt_64 closeHot = 0
				If (g_tab_drag_on == 0)
				{
					If (g_tab_settle == 0)
					{
						If (OverlayOpen() == 0)
							closeHot = HitTabClose(mx, my, i)
					}
				}
				If (closeHot != 0)
				{
					UInt_64 inset = 4
					UInt_64 ch = th - inset * 2
					If (ehs::Window::MouseButtons() != 0)
						ehs::Draw::FillRect(cx, ty + inset, TAB_CLOSE_W, ch, colClose)
					Else
						ehs::Draw::FillRect(cx, ty + inset, TAB_CLOSE_W, ch, colHover)
					ehs::Draw::SetBrush(colWhite)
				}
				Else
					ehs::Draw::SetBrush(colMuted)
				UInt_64 xx = cx + (TAB_CLOSE_W - CHAR_W) / 2
				ehs::Draw::DrawText(xx, textY, g_tab_x)
				++i
			}
			If (g_tab_drag_on != 0)
			{
				UInt_64 gx = TabGapX()
				UInt_64 gw = TabWAt(g_tab_drag_i)
				ehs::Draw::HLine(gx, ty, gw, COL_BORDER)
				ehs::Draw::HLine(gx, accentY, gw, COL_ACCENT)
				ehs::Draw::VLine(gx, ty, th - 1, COL_BORDER)
				If (gw > 0)
					ehs::Draw::VLine(gx + gw - 1, ty, th - 1, COL_BORDER)
			}
			If (g_tab_drag_on != 0 || g_tab_settle != 0)
			{
				If (g_tab_drag_i < g_tab_count)
				{
					UInt_64 di = g_tab_drag_i
					UInt_64 dx = g_tab_settle_x
					If (g_tab_drag_on != 0)
						dx = TabDragX()
					UInt_64 dw = TabWAt(di)
					UInt_64 dface = colPress
					If (active == di)
						dface = colActive
					ehs::Draw::SetClip(0, ty, w, ty + th)
					ehs::Draw::FillRect(dx, ty, dw, th - 1, dface)
					ehs::Draw::HLine(dx, ty, dw, colAccent)
					ehs::Draw::VLine(dx, ty, th - 1, colAccent)
					If (dw > 0)
						ehs::Draw::VLine(dx + dw - 1, ty, th - 1, colAccent)
					If (active == di)
						ehs::Draw::FillRect(dx, accentY, dw, 2, colAccent)
					If (active == di)
						ehs::Draw::SetBrush(colWhite)
					Else
						ehs::Draw::SetBrush(colMuted)
					ehs::Draw::DrawText(dx + TAB_PAD_X, textY, TabTitle(di))
					UInt_64 dcx = dx + dw - TAB_PAD_X - TAB_CLOSE_W
					ehs::Draw::SetBrush(colMuted)
					ehs::Draw::DrawText(dcx + (TAB_CLOSE_W - CHAR_W) / 2, textY, g_tab_x)
					ehs::Draw::ClearClip()
				}
			}
			Return
		}

		Void DrawExplorerAddFace(UInt_64 x0, UInt_64 iy, UInt_64 rowH, UInt_64 btnX, UInt_64 hotId, UInt_64 addId)
		{
			UInt_64 face = COL_BTN
			If (hotId == addId)
			{
				If (ehs::Window::MouseButtons() != 0)
					face = COL_DD_PRESS
				Else
					face = COL_EX_HOVER
			}
			UInt_64 inset = 4
			UInt_64 bh = rowH - inset * 2
			If (bh < 12)
				bh = 12
			ehs::Draw::FillRect(x0 + btnX, iy + inset, EX_ADD_W, bh, face)
			Return
		}

		/* New-file chip — document with a plus. */
		Void DrawExplorerAdd(UInt_64 x0, UInt_64 iy, UInt_64 rowH, UInt_64 fileX, UInt_64 addId)
		{
			DrawExplorerAddFace(x0, iy, rowH, fileX, g_ex_add_hot, addId)
			UInt_64 inset = 4
			UInt_64 bh = rowH - inset * 2
			If (bh < 12)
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
			ehs::Draw::FillRect(px, py, pageW, pageH, icon)
			/* Folded top-right corner (cut with button face). */
			UInt_64 face = COL_BTN
			If (g_ex_add_hot == addId)
			{
				If (ehs::Window::MouseButtons() != 0)
					face = COL_DD_PRESS
				Else
					face = COL_EX_HOVER
			}
			ehs::Draw::FillRect(px + pageW - fold, py, fold, fold, face)
			ehs::Draw::FillRect(px + pageW - fold, py + fold - 1, fold, 1, icon)
			ehs::Draw::FillRect(px + pageW - fold, py, 1, fold, icon)
			/* Plus cut from the page. */
			UInt_64 plus = face
			UInt_64 cx = bx + EX_ADD_W / 2
			UInt_64 cy = by + bh / 2 + 1
			ehs::Draw::FillRect(cx - 3, cy - 1, 7, 2, plus)
			ehs::Draw::FillRect(cx - 1, cy - 3, 2, 7, plus)
			Return
		}

		/* Folder body with a plus — sits left of the file "+" chip. */
		Void DrawExplorerAddFolder(UInt_64 x0, UInt_64 iy, UInt_64 rowH, UInt_64 folderX, UInt_64 addId)
		{
			DrawExplorerAddFace(x0, iy, rowH, folderX, g_ex_folder_hot, addId)
			UInt_64 inset = 4
			UInt_64 bh = rowH - inset * 2
			If (bh < 12)
				bh = 12
			UInt_64 bx = x0 + folderX
			UInt_64 by = iy + inset
			UInt_64 icon = COL_WHITE
			/* Tab */
			ehs::Draw::FillRect(bx + 3, by + 4, 7, 2, icon)
			/* Body */
			ehs::Draw::FillRect(bx + 3, by + 6, EX_ADD_W - 6, bh - 10, icon)
			/* Plus cut from the folder face. */
			UInt_64 plus = COL_BTN
			If (g_ex_folder_hot == addId)
			{
				If (ehs::Window::MouseButtons() != 0)
					plus = COL_DD_PRESS
				Else
					plus = COL_EX_HOVER
			}
			UInt_64 cx = bx + EX_ADD_W / 2
			UInt_64 cy = by + bh / 2 + 1
			ehs::Draw::FillRect(cx - 3, cy - 1, 7, 2, plus)
			ehs::Draw::FillRect(cx - 1, cy - 3, 2, 7, plus)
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
			If (y1 <= y0)
				Return
			UInt_64 h = y1 - y0

			UInt_64 gripW = EX_SPLIT_W
			If (gripW > ew)
				gripW = ew
			UInt_64 contentW = ew - gripW
			ehs::Draw::FillRect(x0, y0, contentW, h, colGutter)

			UInt_64 headerH = FONT_H + 8
			ehs::Draw::FillRect(x0, y0, contentW, headerH, colMenu)
			ehs::Draw::SetBrush(colMuted)
			UInt_64 titleY = TextY(y0, headerH)
			UInt_64 titleX = x0 + pad
			ehs::Draw::DrawText(titleX, titleY, g_ex_title)

			/* Root label sits in one ROW_H band (TextY-centered like file rows). */
			UInt_64 rootY = y0 + headerH + 6
			UInt_64 listY = rootY + rowH
			UInt_64 paneR = x0 + contentW
			UInt_64 listR = paneR
			UInt_64 listB = y1
			g_ex_rows = ExplorerCount()
			g_ex_sb_v = 0
			g_ex_sb_h = 0
			UInt_64 pass = 0
			While (pass < 3)
			{
				UInt_64 strip = EX_ADD_W + EX_ADD_GAP + EX_ADD_W
				UInt_64 fileView = 1
				If (listR > x0)
					fileView = listR - x0
				UInt_64 dirView = fileView
				If (ehs::Project::Loaded() != 0)
				{
					If (listR > x0 + strip + 4)
						dirView = listR - x0 - strip - 4
				}
				UInt_64 viewH = 1
				If (listB > listY)
					viewH = listB - listY
				UInt_64 nv = 0
				UInt_64 nh = 0
				If (g_ex_rows * rowH > viewH)
					nv = 1
				If (ExNeededHScroll(fileView, dirView) != 0)
					nh = 1
				UInt_64 nextR = paneR
				UInt_64 nextB = y1
				If (nv != 0)
				{
					If (nextR > x0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				If (nh != 0)
				{
					If (nextB > listY + SB_THICK)
						nextB = nextB - SB_THICK
				}
				If (nv == g_ex_sb_v)
				{
					If (nh == g_ex_sb_h)
					{
						If (nextR == listR)
						{
							If (nextB == listB)
								Break
						}
					}
				}
				g_ex_sb_v = nv
				g_ex_sb_h = nh
				listR = nextR
				listB = nextB
				++pass
			}

			UInt_64 folderX = 0
			UInt_64 fileX = 0
			UInt_64 stripW = EX_ADD_W + EX_ADD_GAP + EX_ADD_W
			If (listR > x0 + stripW + 4)
			{
				folderX = listR - x0 - stripW - 4
				fileX = folderX + EX_ADD_W + EX_ADD_GAP
			}
			g_ex_root_y = rootY
			g_ex_add_x = folderX
			g_ex_file_x = fileX
			UInt_64 textR = listR
			If (folderX != 0)
				textR = x0 + folderX
			ehs::Draw::SetClip(x0, rootY, textR, rootY + rowH)
			ehs::Draw::SetBrush(colAccent)
			ehs::Draw::DrawTextHScroll(titleX, TextY(rootY, rowH), ExplorerRootLabel(), g_ex_hscroll)
			ehs::Draw::ClearClip()
			If (ehs::Project::Loaded() != 0)
			{
				If (folderX != 0)
					DrawExplorerAddPair(x0, rootY, rowH, folderX, fileX, EX_ADD_ROOT)
			}

			g_ex_list_y = listY
			g_ex_list_bot = listB
			g_ex_list_r = listR
			g_ex_row_h = rowH
			g_ex_x1 = x0 + ew
			g_ex_view_w = 1
			If (listR > x0)
				g_ex_view_w = listR - x0
			UInt_64 dirViewW = g_ex_view_w
			If (folderX != 0)
				dirViewW = folderX
			g_ex_max_w = g_ex_view_w + ExNeededHScroll(g_ex_view_w, dirViewW)
			g_ex_view = 1
			If (listB > listY)
				g_ex_view = (listB - listY) / rowH
			If (g_ex_view == 0)
				g_ex_view = 1
			ClampExScroll()

			ehs::Draw::SetClip(x0, listY, listR, listB)
			UInt_64 row = g_ex_scroll
			UInt_64 drawn = 0
			UInt_64 exN = g_ex_rows
			While (row < exN)
			{
				If (drawn >= g_ex_view)
					Break
				UInt_64 iy = listY + drawn * rowH
				UInt_64 face = 0
				If (g_ex_hot == row)
				{
					If (ehs::Window::MouseButtons() != 0)
						face = COL_DD_PRESS
					Else
						face = COL_EX_HOVER
				}
				Elif (g_ex_sel == row)
					face = COL_DD_HOVER
				/* Keep row chrome out of the resize grip. */
				If (face != 0)
					ehs::Draw::FillRect(x0, iy, listR - x0, rowH, face)
				UInt_64 ty = TextY(iy, rowH)
				UInt_64 depth = ExplorerDepth(row)
				UInt_64 textX = titleX + (depth + 1) * CHAR_W * 2
				UInt_64 rowClip = listR
				If (ExplorerIsDir(row) != 0)
				{
					If (folderX != 0)
						rowClip = textR
				}
				ehs::Draw::SetClip(x0, listY, rowClip, listB)
				If (ExplorerIsDir(row) != 0)
					ehs::Draw::SetBrush(colAccent)
				Elif (face != 0)
					ehs::Draw::SetBrush(COL_WHITE)
				Else
					ehs::Draw::SetBrush(colText)
				ehs::Draw::DrawTextHScroll(textX, ty, ExplorerLabel(row), g_ex_hscroll)
				ehs::Draw::SetClip(x0, listY, listR, listB)
				If (ExplorerIsDir(row) != 0)
				{
					If (folderX != 0)
						DrawExplorerAddPair(x0, iy, rowH, folderX, fileX, row)
				}
				++drawn
				++row
			}
			ehs::Draw::ClearClip()

			UInt_64 inset = 2
			If (g_ex_sb_v != 0)
			{
				UInt_64 trackH = 1
				If (listB > listY)
					trackH = listB - listY
				ehs::Draw::FillRect(listR, listY, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = ExSbVertThumb(listY, trackH)
				UInt_64 thumb = COL_SB_THUMB
				If (g_ex_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				ehs::Draw::FillRect(listR + inset, thy, SB_THICK - inset * 2, thh, thumb)
			}
			If (g_ex_sb_h != 0)
			{
				UInt_64 trackW = 1
				If (listR > x0)
					trackW = listR - x0
				If (g_ex_sb_v != 0)
					trackW = trackW + SB_THICK
				ehs::Draw::FillRect(x0, listB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = ExSbHorizThumb(x0, listR - x0)
				UInt_64 thumbH = COL_SB_THUMB
				If (g_ex_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				ehs::Draw::FillRect(thx, listB + inset, thw, SB_THICK - inset * 2, thumbH)
			}
			If (g_ex_sb_v != 0)
			{
				If (g_ex_sb_h != 0)
					ehs::Draw::FillRect(listR, listB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}

			/* Grip last so row hover/selection never covers it. */
			UInt_64 gripX = x0 + contentW
			UInt_64 gripCol = colBorder
			If (g_ex_drag != 0)
				gripCol = colAccent
			Elif (g_ex_split_hot != 0)
				gripCol = COL_SB_THUMB_HI
			ehs::Draw::FillRect(gripX, y0, gripW, h, gripCol)
			If (gripW >= 3)
			{
				UInt_64 nubW = 2
				UInt_64 nubH = 18
				If (nubH > h)
					nubH = h
				UInt_64 nubX = gripX + (gripW - nubW) / 2
				UInt_64 nubY = y0 + (h - nubH) / 2
				ehs::Draw::FillRect(nubX, nubY, nubW, nubH, COL_WHITE)
			}
			Return
		}

		/* Track = editor text box; leave ≥1px travel whenever content can scroll. */
		UInt_64, UInt_64 SbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 lines = ehs::Buffer::LineCount()
			UInt_64 view = ehs::Buffer::ViewLines()
			UInt_64 maxSy = ehs::Buffer::MaxVScroll()
			UInt_64 th = trackH
			If (lines != 0)
				th = (trackH * view) / lines
			If (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			If (th > trackH)
				th = trackH
			If (maxSy != 0)
			{
				If (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			If (maxSy != 0)
			{
				UInt_64 range = trackH - th
				ty = trackY0 + (range * ehs::Buffer::Scroll()) / maxSy
			}
			Return ty, th
		}

		UInt_64, UInt_64 SbHorizThumb(UInt_64 trackX0, UInt_64 trackW)
		{
			UInt_64 cols = ehs::Buffer::MaxCols()
			UInt_64 view = ehs::Buffer::ViewCols()
			UInt_64 maxSx = ehs::Buffer::MaxHScroll()
			UInt_64 tw = trackW
			If (cols != 0)
				tw = (trackW * view) / cols
			If (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			If (tw > trackW)
				tw = trackW
			If (maxSx != 0)
			{
				If (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			If (maxSx != 0)
			{
				UInt_64 range = trackW - tw
				tx = trackX0 + (range * ehs::Buffer::HScroll()) / maxSx
			}
			Return tx, tw
		}

		Void ScrollFromVertThumb(UInt_64 my)
		{
			UInt_64 trackY0 = g_ed_y0
			UInt_64 trackH = 1
			If (g_ed_text_b > g_ed_y0)
				trackH = g_ed_text_b - g_ed_y0
			UInt_64 thy, thh = SbVertThumb(trackY0, trackH)
			UInt_64 maxSy = ehs::Buffer::MaxVScroll()
			UInt_64 range = 0
			If (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			If (my > g_sb_grab + trackY0)
				rel = my - g_sb_grab - trackY0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSy != 0)
					next = (rel * maxSy) / range
			}
			If (next > maxSy)
				next = maxSy
			UInt_64 prev = ehs::Buffer::Scroll()
			If (next == prev)
				Return
			ehs::Buffer::SetScroll(next)
			ehs::Window::MarkDirty()
			Return
		}

		Void ScrollFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_ed_x0
			UInt_64 trackW = 1
			If (g_ed_text_r > g_ed_x0)
				trackW = g_ed_text_r - g_ed_x0
			UInt_64 thx, thw = SbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = ehs::Buffer::MaxHScroll()
			UInt_64 range = 0
			If (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			If (mx > g_sb_grab + trackX0)
				rel = mx - g_sb_grab - trackX0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSx != 0)
					next = (rel * maxSx) / range
			}
			If (next > maxSx)
				next = maxSx
			UInt_64 prev = ehs::Buffer::HScroll()
			If (next == prev)
				Return
			ehs::Buffer::SetHScroll(next)
			ehs::Window::MarkDirty()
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
							If (fx * fx + fy * fy <= lim2)
								hits = hits + 1
							++sx
						}
						++sy
					}
					If (hits >= 2)
					{
						ehs::Draw::FillRect(cx + dx, cy + dy, 1, 1, color)
						If (dx != 0)
							ehs::Draw::FillRect(cx - dx, cy + dy, 1, 1, color)
						If (dy != 0)
						{
							ehs::Draw::FillRect(cx + dx, cy - dy, 1, 1, color)
							If (dx != 0)
								ehs::Draw::FillRect(cx - dx, cy - dy, 1, 1, color)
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
			If (mx < g_ed_x0)
				Return 0
			/* Whole gutter toggles — easier than a thin BP-only strip. */
			If (mx >= g_ed_x0 + GUTTER_W)
				Return 0
			If (my < g_ed_text_y)
				Return 0
			If (my >= g_ed_text_b)
				Return 0
			UInt_64 rel = my - g_ed_text_y
			UInt_64 row = rel / g_ed_line_h
			If (row >= g_ed_max_lines)
				Return 0
			UInt_64 line = ehs::Buffer::Scroll() + row + 1
			UInt_64 docs = ehs::Buffer::LineCount()
			If (line > docs)
				Return 0
			Return line
		}

		/* Column index in a find/replace/watch field from pointer x. */
		UInt_64 FieldPosAt(UInt_64 which, UInt_64 mx)
		{
			UInt_64 x0 = 0
			UInt_64 len = 0
			If (which == 1)
			{
				x0 = g_find_in_x0 + 8
				len = ehs::FindBar::Len()
			}
			Elif (which == 2)
			{
				x0 = g_repl_in_x0 + 8
				len = ehs::FindBar::ReplaceLen()
			}
			Elif (which == 3)
			{
				x0 = g_dbg_watch_in_x0 + 2
				len = ehs::WatchBar::Len()
			}
			UInt_64 col = 0
			If (mx > x0)
			{
				UInt_64 rel = mx - x0
				col = (rel + CHAR_W / 2) / CHAR_W
			}
			If (col > len)
				col = len
			Return col
		}

		/* Selection wash inside a single-line text field. */
		Void DrawFieldSel(UInt_64 hintX, UInt_64 hintY, UInt_64 a, UInt_64 b)
		{
			If (a == b)
				Return
			UInt_64 lo = a
			UInt_64 hi = b
			If (a > b)
			{
				lo = b
				hi = a
			}
			UInt_64 x0 = hintX + lo * CHAR_W
			UInt_64 w = (hi - lo) * CHAR_W
			If (w == 0)
				Return
			ehs::Draw::FillRect(x0, hintY, w, FONT_H, COL_SEL)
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
			If (maxLines == 0)
				maxLines = 1
			If (lineH == 0)
				lineH = LINE_H
			If (charW == 0)
				charW = CHAR_W
			UInt_64 relY = 0
			If (my > textY0)
				relY = my - textY0
			UInt_64 lineInView = relY / lineH
			If (lineInView >= maxLines)
				lineInView = maxLines - 1
			UInt_64 lineNo = ehs::Buffer::Scroll() + lineInView + 1
			UInt_64 docs = ehs::Buffer::LineCount()
			If (lineNo > docs)
				lineNo = docs
			If (lineNo == 0)
				lineNo = 1
			UInt_64 col = ehs::Buffer::HScroll()
			If (mx >= textX)
			{
				UInt_64 relX = mx - textX
				col = col + (relX + charW / 2) / charW
			}
			UInt_64 off = ehs::Buffer::OffsetOfLine(lineNo)
			Return ehs::Buffer::PosAtCol(off, col)
		}

		/* Byte offset of the character under the pointer, for blob double-click. */
		UInt_64 EditorCharAt(UInt_64 mx, UInt_64 my)
		{
			UInt_64 textX = g_ed_text_x
			UInt_64 textY0 = g_ed_text_y
			UInt_64 lineH = g_ed_line_h
			UInt_64 charW = g_ed_char_w
			UInt_64 maxLines = g_ed_max_lines
			If (maxLines == 0)
				maxLines = 1
			If (lineH == 0)
				lineH = LINE_H
			If (charW == 0)
				charW = CHAR_W
			UInt_64 relY = 0
			If (my > textY0)
				relY = my - textY0
			UInt_64 lineInView = relY / lineH
			If (lineInView >= maxLines)
				lineInView = maxLines - 1
			UInt_64 lineNo = ehs::Buffer::Scroll() + lineInView + 1
			UInt_64 docs = ehs::Buffer::LineCount()
			If (lineNo > docs)
				lineNo = docs
			If (lineNo == 0)
				lineNo = 1
			UInt_64 col = ehs::Buffer::HScroll()
			If (mx >= textX)
			{
				UInt_64 relX = mx - textX
				col = col + relX / charW
			}
			UInt_64 off = ehs::Buffer::OffsetOfLine(lineNo)
			UInt_64 pos = ehs::Buffer::PosAtCol(off, col)
			UInt_64 end = ehs::Buffer::LineEnd(off)
			If (pos >= end)
			{
				If (end > off)
					pos = end - 1
				Else
					pos = off
			}
			Return pos
		}

		/* Paint one [from, to) byte span on a visible line (clipped). */
		Void DrawSpanOnLine(UInt_64 ly, UInt_64 lineStart, UInt_64 lineEnd, UInt_64 from, UInt_64 to, UInt_64 col)
		{
			If (to <= lineStart)
				Return
			If (from >= lineEnd)
				Return
			If (from < lineStart)
				from = lineStart
			If (to > lineEnd)
				to = lineEnd
			If (to <= from)
				Return
			UInt_64 hscroll = ehs::Buffer::HScroll()
			UInt_64 tx = g_ed_text_x
			UInt_64 textR = g_ed_text_r
			UInt_64 lineH = g_ed_line_h
			UInt_64 charW = g_ed_char_w
			UInt_64 c0 = ehs::Buffer::ColAt(from)
			UInt_64 c1 = ehs::Buffer::ColAt(to)
			If (c1 <= c0)
				c1 = c0 + 1
			If (c1 <= hscroll)
				Return
			UInt_64 x0 = tx
			If (c0 >= hscroll)
				x0 = tx + (c0 - hscroll) * charW
			UInt_64 x1 = tx + (c1 - hscroll) * charW
			If (x0 < tx)
				x0 = tx
			If (x1 > textR)
				x1 = textR
			If (x1 <= x0)
				Return
			ehs::Draw::FillRect(x0, ly, x1 - x0, lineH, col)
			Return
		}

		/* All Find matches on one visible line (while Find bar is open). */
		Void DrawFindOnLine(UInt_64 ly, UInt_64 lineStart, UInt_64 lineEnd)
		{
			If (ehs::FindBar::IsOpen() == 0)
				Return
			Char_8 *needle = ehs::FindBar::Text()
			If (needle == 0)
				Return
			UInt_64 nlen = ehs::FindBar::Len()
			If (nlen == 0)
				Return
			UInt_64 caseSens = ehs::FindBar::CaseSensitive()
			UInt_64 bufLen = ehs::Buffer::Len()
			If (nlen > bufLen)
				Return
			UInt_64 i = lineStart
			While (i < lineEnd)
			{
				If (i + nlen > bufLen)
					Break
				If (ehs::Buffer::MatchAt(i, needle, nlen, caseSens) != 0)
				{
					DrawSpanOnLine(ly, lineStart, lineEnd, i, i + nlen, COL_FIND)
					i = i + nlen
					If (nlen == 0)
						Break
				}
				Else
					++i
			}
			Return
		}

		/* Selection wash for one visible line [lineStart, lineEnd).
		   Uses g_ed_text_* / g_ed_line_h / g_ed_char_w from DrawEditor. */
		Void DrawSelOnLine(UInt_64 ly, UInt_64 lineStart, UInt_64 lineEnd)
		{
			If (ehs::Buffer::HasSel() == 0)
				Return
			UInt_64 ss = ehs::Buffer::SelStart()
			UInt_64 se = ehs::Buffer::SelEnd()
			If (se <= lineStart)
				Return
			If (ss >= lineEnd)
				Return
			UInt_64 from = lineStart
			UInt_64 to = lineEnd
			If (from < ss)
				from = ss
			If (to > se)
				to = se
			UInt_64 hscroll = ehs::Buffer::HScroll()
			UInt_64 tx = g_ed_text_x
			UInt_64 textR = g_ed_text_r
			UInt_64 lineH = g_ed_line_h
			UInt_64 charW = g_ed_char_w
			UInt_64 c0 = ehs::Buffer::ColAt(from)
			UInt_64 c1 = ehs::Buffer::ColAt(to)
			/* Multi-line: paint through the end of the view on lines that continue. */
			If (se > lineEnd)
			{
				UInt_64 span = hscroll + g_ed_view_cols + 2
				If (c1 < span)
					c1 = span
			}
			If (c1 <= c0)
				c1 = c0 + 1
			If (c1 <= hscroll)
				Return
			UInt_64 x0 = tx
			If (c0 >= hscroll)
				x0 = tx + (c0 - hscroll) * charW
			UInt_64 x1 = tx + (c1 - hscroll) * charW
			If (x0 < tx)
				x0 = tx
			If (x1 > textR)
				x1 = textR
			If (x1 <= x0)
				Return
			ehs::Draw::FillRect(x0, ly, x1 - x0, lineH, COL_SEL)
			Return
		}

		Void DrawEditor(UInt_64 x0, UInt_64 y0, UInt_64 y1)
		{
			UInt_64 w = ehs::Window::Width()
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

			If (y1 <= y0)
				Return
			UInt_64 rh = y1 - y0
			UInt_64 rw = w - x0
			If (rw == 0)
				Return

			/* Frame right leaves grip + optional debug panel. */
			UInt_64 dbgW = DebugPanelW()
			UInt_64 frameR = w - dbgW
			If (frameR > SB_EDGE)
				frameR = frameR - SB_EDGE
			If (frameR <= x0)
				Return
			rw = frameR - x0
			rh = y1 - y0

			/* No open tabs — blank pane (no gutter numbers, caret, or phantom line). */
			If (g_tab_count == 0)
			{
				g_sb_vert = 0
				g_sb_horiz = 0
				ehs::Draw::FillRect(x0, y0, rw, rh, colBg)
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

			UInt_64 docLines = ehs::Buffer::LineCount()
			UInt_64 docCols = ehs::Buffer::MaxCols()
			g_sb_vert = 0
			g_sb_horiz = 0
			UInt_64 maxLines = 1
			UInt_64 viewCols = 1
			UInt_64 pass = 0
			While (pass < 3)
			{
				UInt_64 sbV = 0
				UInt_64 sbH = 0
				If (g_sb_vert != 0)
					sbV = SB_THICK
				If (g_sb_horiz != 0)
					sbH = SB_THICK
				UInt_64 textR = frameR - sbV
				UInt_64 textB = y1 - sbH
				UInt_64 tx = x0 + gw + pad
				UInt_64 viewH = 0
				If (textB > y0 + pad)
					viewH = textB - y0 - pad
				maxLines = 1
				If (viewH >= lineH)
					maxLines = viewH / lineH
				viewCols = 1
				If (textR > tx)
					viewCols = (textR - tx) / charW
				If (viewCols == 0)
					viewCols = 1
				UInt_64 nv = 0
				UInt_64 nh = 0
				If (docLines > maxLines)
					nv = 1
				If (docCols > viewCols)
					nh = 1
				If (nv == g_sb_vert)
				{
					If (nh == g_sb_horiz)
						Break
				}
				g_sb_vert = nv
				g_sb_horiz = nh
				++pass
			}

			UInt_64 sbV = 0
			UInt_64 sbH = 0
			If (g_sb_vert != 0)
				sbV = SB_THICK
			If (g_sb_horiz != 0)
				sbH = SB_THICK
			UInt_64 textR = frameR - sbV
			UInt_64 textB = y1 - sbH
			UInt_64 tx = x0 + gw + pad
			UInt_64 ly0 = y0 + pad
			/* Line numbers sit after the breakpoint column. */
			UInt_64 nx = x0 + BP_COL_W + 2
			UInt_64 bpCx = x0 + BP_COL_W / 2
			UInt_64 viewH = 0
			If (textB > y0 + pad)
				viewH = textB - y0 - pad
			maxLines = 1
			If (viewH >= lineH)
				maxLines = viewH / lineH
			viewCols = 1
			If (textR > tx)
				viewCols = (textR - tx) / charW
			If (viewCols == 0)
				viewCols = 1

			ehs::Draw::FillRect(x0, y0, rw, rh, colBg)
			ehs::Draw::FillRect(x0, y0, gw, rh, colGutter)
			UInt_64 gutterEdge = x0 + gw - 1
			ehs::Draw::VLine(gutterEdge, y0, rh, colBorder)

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
			ehs::Buffer::SetViewLines(maxLines)
			ehs::Buffer::SetViewCols(viewCols)
			ehs::Buffer::ClampScroll()

			UInt_64 hscroll = ehs::Buffer::HScroll()
			UInt_64 curLine = ehs::Buffer::CursorLine()
			UInt_64 scroll = ehs::Buffer::Scroll()
			UInt_64 off = 0
			UInt_64 lineNo = 1
			g_hl_block = 0
			While (lineNo <= scroll)
			{
				off = ehs::Buffer::CopyLine(off, g_linebuf, 256)
				If (off == 18446744073709551615)
					Break
				HlFeedBlock(g_linebuf)
				++lineNo
			}

			UInt_64 drawOrigin = tx
			If (hscroll != 0)
				drawOrigin = tx - hscroll * charW
			ehs::Draw::SetClip(tx, y0, textR, textB)

			UInt_64 drawn = 0
			UInt_64 ly = ly0
			UInt_64 caretX = tx
			UInt_64 caretY = ly0
			UInt_64 caretOn = 0
			UInt_64 caretCol = ehs::Buffer::ColAt(ehs::Buffer::Cursor())
			Char_8 *path = ehs::Buffer::Path()
			UInt_64 bufLen = ehs::Buffer::Len()
			/* Stop line tracks PC: Loc/Stop first, BP hit only as fallback. */
			UInt_64 dbgLine = 0
			UInt_64 dbgOn = 0
			If (ehs::Debugger::IsStopped() != 0)
			{
				If (ehs::Debugger::LocOk() != 0)
					dbgLine = ehs::Debugger::LocLine()
				If (dbgLine == 0)
				{
					If (ehs::Debugger::StopOn() != 0)
						dbgLine = ehs::Debugger::StopLine()
				}
				If (dbgLine == 0)
				{
					If (g_dbg_view_on != 0)
						dbgLine = g_dbg_view_line
				}
				If (dbgLine == 0)
				{
					UInt_64 bi = ehs::Debugger::HitBp()
					If (bi < 64)
						dbgLine = ehs::Breakpoints::LineAt(bi)
				}
				If (dbgLine != 0)
					dbgOn = 1
			}
			While (drawn < maxLines)
			{
				UInt_64 blankTrail = 0
				If (off >= bufLen)
				{
					/* Empty document → one blank row. Trailing \n → one real empty line.
					   Otherwise stop (no phantom row after a non-newline EOF). */
					If (bufLen == 0)
					{
						If (drawn != 0)
							Break
						blankTrail = 1
					}
					Elif (ehs::Buffer::EndsWithNewline() != 0)
					{
						If (drawn == 0)
							Break
						blankTrail = 1
					}
					Else
						Break
				}
				UInt_64 next = 18446744073709551615
				If (blankTrail == 0)
				{
					next = ehs::Buffer::CopyLine(off, g_linebuf, 256)
					If (next == 18446744073709551615)
					{
						If (drawn != 0)
							Break
						g_linebuf[0] = 0
					}
				}
				Else
					g_linebuf[0] = 0
				ehs::Draw::ClearClip()
				UInt_64 isDbg = 0
				If (dbgOn != 0)
				{
					If (lineNo == dbgLine)
						isDbg = 1
				}
				If (isDbg != 0)
				{
					UInt_64 rowW = textR - x0
					If (rowW == 0)
						rowW = 1
					ehs::Draw::FillRect(x0, ly, rowW, lineH, COL_DBG_LINE)
				}
				If (ehs::Breakpoints::Has(path, lineNo) != 0)
				{
					UInt_64 cy = ly + fontH / 2
					DrawBpMarker(bpCx, cy, COL_BP)
				}
				If (isDbg != 0)
					ehs::Draw::SetBrush(COL_DBG_MARK)
				Else
					ehs::Draw::SetBrush(colLine)
				Char_8 num[4]
				UInt_64 n = lineNo
				num[0] = 48 + ((n / 100) % 10)
				num[1] = 48 + ((n / 10) % 10)
				num[2] = 48 + (n % 10)
				num[3] = 0
				ehs::Draw::DrawText(nx, ly, num)
				ehs::Draw::SetClip(tx, y0, textR, textB)

				UInt_64 lineEnd = bufLen
				If (blankTrail == 0)
				{
					If (next != 18446744073709551615)
					{
						lineEnd = next
						If (lineEnd > off)
						{
							/* Exclude the trailing newline from selection paint. */
							Char_8 *bp = (Char_8 *)ehs::Buffer::Data()
							UInt_64 prev = bp[lineEnd - 1]
							prev = prev & 255
							If (prev == 10)
								lineEnd = lineEnd - 1
						}
					}
					Else
						lineEnd = bufLen
				}
				Else
					lineEnd = off
				DrawFindOnLine(ly, off, lineEnd)
				DrawSelOnLine(ly, off, lineEnd)
				DrawHlLine(drawOrigin, ly, g_linebuf)
				/* Gutter-only mark — never paint over glyphs (that hid the code). */
				If (isDbg != 0)
				{
					ehs::Draw::ClearClip()
					ehs::Draw::FillRect(x0, ly, 4, lineH, COL_DBG_MARK)
					/* Smaller disc centered on the breakpoint. */
					UInt_64 markCy = ly + fontH / 2
					DrawBpDisc(bpCx, markCy, BP_DBG_R, COL_DBG_MARK)
					ehs::Draw::SetClip(tx, y0, textR, textB)
				}
				If (lineNo == curLine)
				{
					caretY = ly
					If (caretCol >= hscroll)
					{
						caretX = tx + (caretCol - hscroll) * charW
						caretOn = 1
					}
					Elif (caretCol == 0)
					{
						/* Empty line / col 0 — still show caret at text origin. */
						caretX = tx
						caretOn = 1
					}
				}
				ly = ly + lineH
				++drawn
				++lineNo
				If (blankTrail != 0)
					Break
				If (next == 18446744073709551615)
					Break
				off = next
			}
			ehs::Draw::ClearClip()
			/* Only one caret: hide editor caret while Find / Watch owns focus. */
			If (caretOn != 0)
			{
				If (ehs::FindBar::Focused() == 0)
				{
					If (ehs::WatchBar::Focused() == 0)
					{
						If (ehs::WatchSizeBar::Focused() == 0)
						{
							If (g_caret_visible != 0)
							{
								/* Allow caret at column 0 (empty lines); only skip if fully left of text. */
								If (caretX + 2 > tx || caretX == tx)
								{
									If (caretX < textR)
										ehs::Draw::FillRect(caretX, caretY, 2, fontH, colWhite)
								}
							}
						}
					}
				}
			}

			/* Scrollbars — only the bars that are needed. */
			UInt_64 inset = 2
			If (g_sb_vert != 0)
			{
				UInt_64 trackY0 = y0
				UInt_64 trackH = textB - y0
				If (trackH == 0)
					trackH = 1
				ehs::Draw::FillRect(textR, y0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = SbVertThumb(trackY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				If (g_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				ehs::Draw::FillRect(textR + inset, thy, SB_THICK - inset * 2, thh, thumb)
			}
			If (g_sb_horiz != 0)
			{
				UInt_64 trackX0 = x0
				UInt_64 trackW = textR - x0
				If (g_sb_vert != 0)
					trackW = trackW + SB_THICK
				If (trackW == 0)
					trackW = 1
				ehs::Draw::FillRect(x0, textB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = SbHorizThumb(x0, textR - x0)
				UInt_64 thumb = COL_SB_THUMB
				If (g_sb_drag == 2)
					thumb = COL_SB_THUMB_HI
				ehs::Draw::FillRect(thx, textB + inset, thw, SB_THICK - inset * 2, thumb)
			}
			If (g_sb_vert != 0)
			{
				If (g_sb_horiz != 0)
					ehs::Draw::FillRect(textR, textB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}
			Return
		}

		Char_8 *ExeBaseName(Char_8 *path)
		{
			If (path == 0)
				Return path
			UInt_64 n = ehs::Libc::StrLen(path)
			UInt_64 i = 0
			UInt_64 cut = 0
			While (i < n)
			{
				UInt_64 ch = path[i]
				ch = ch & 255
				If (ch == 47)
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
			If (id == 0)
				Return g_pt_console
			If (id == 1)
				Return g_pt_build
			If (id == 2)
				Return g_pt_debugger
			If (id == 3)
				Return g_pt_git
			Return g_pt_deps
		}

		UInt_64 BotTabOpen(UInt_64 id)
		{
			If (id == 0)
				Return g_bot_console
			If (id == 1)
				Return g_bot_build
			If (id == 2)
				Return g_dbg_vis
			If (id == 3)
				Return g_git_vis
			Return g_deps_vis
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

		UInt_64 BotOrderAt(UInt_64 i)
		{
			If (i >= 5)
				Return 0
			Return g_bot_order[i]
		}

		UInt_64 BotSlotOf(UInt_64 id)
		{
			UInt_64 i = 0
			While (i < 5)
			{
				If (g_bot_order[i] == id)
					Return i
				++i
			}
			Return 0
		}

		UInt_64 BotTabX(UInt_64 id)
		{
			UInt_64 x = PAD + 4
			UInt_64 i = 0
			While (i < 5)
			{
				UInt_64 oid = BotOrderAt(i)
				If (oid == id)
					Return x
				If (BotTabOpen(oid) != 0)
				{
					x = x + BotTabW(oid)
					x = x + TAB_GAP
				}
				++i
			}
			Return x
		}

		UInt_64 HitBotTab(UInt_64 mx, UInt_64 my)
		{
			If (BottomOpen() == 0)
				Return DD_NONE
			UInt_64 y0 = ConsoleTopY() + CONSOLE_SPLIT_H
			UInt_64 y1 = y0 + BotTabBarH()
			If (my < y0)
				Return DD_NONE
			If (my >= y1)
				Return DD_NONE
			UInt_64 id = 0
			While (id < 5)
			{
				If (BotTabOpen(id) != 0)
				{
					UInt_64 x0 = BotTabX(id)
					UInt_64 tw = BotTabW(id)
					If (mx >= x0)
					{
						If (mx < x0 + tw)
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
			If (id == DD_NONE)
				Return DD_NONE
			UInt_64 x0 = BotTabX(id)
			UInt_64 tw = BotTabW(id)
			UInt_64 cx0 = x0 + tw - TAB_PAD_X - TAB_CLOSE_W
			UInt_64 cx1 = x0 + tw - 4
			If (mx < cx0)
				Return DD_NONE
			If (mx >= cx1)
				Return DD_NONE
			Return id
		}

		Void SnapBotVis()
		{
			UInt_64 i = 0
			While (i < 5)
			{
				If (BotTabOpen(i) != 0)
					g_bot_vis_x[i] = BotTabX(i)
				++i
			}
			Return
		}

		UInt_64 BotVisOf(UInt_64 id)
		{
			UInt_64 vis = 0
			UInt_64 i = 0
			While (i < 5)
			{
				UInt_64 oid = BotOrderAt(i)
				If (oid == id)
					Return vis
				If (BotTabOpen(oid) != 0)
					++vis
				++i
			}
			Return vis
		}

		/* Visible insertion index against packed open tabs, skipping the drag. */
		UInt_64 BotDropVis(UInt_64 cx)
		{
			UInt_64 x = PAD + 4
			UInt_64 vis = 0
			UInt_64 i = 0
			While (i < 5)
			{
				UInt_64 oid = BotOrderAt(i)
				If (BotTabOpen(oid) != 0)
				{
					If (oid != g_bot_drag_id)
					{
						UInt_64 tw = BotTabW(oid)
						UInt_64 mid = x + tw / 2
						If (cx < mid)
							Return vis
						x = x + tw
						x = x + TAB_GAP
						++vis
					}
				}
				++i
			}
			Return vis
		}

		UInt_64 BotPreviewX(UInt_64 id)
		{
			If (g_bot_drag_on == 0)
				Return BotTabX(id)
			UInt_64 x = PAD + 4
			UInt_64 vis = 0
			UInt_64 placed = 0
			UInt_64 i = 0
			While (i < 5)
			{
				UInt_64 oid = BotOrderAt(i)
				If (BotTabOpen(oid) != 0)
				{
					If (oid != g_bot_drag_id)
					{
						If (placed == 0)
						{
							If (vis == g_bot_drop_vis)
							{
								x = x + BotTabW(g_bot_drag_id)
								x = x + TAB_GAP
								placed = 1
							}
						}
						If (oid == id)
							Return x
						x = x + BotTabW(oid)
						x = x + TAB_GAP
						++vis
					}
				}
				++i
			}
			Return x
		}

		UInt_64 BotGapX()
		{
			UInt_64 x = PAD + 4
			UInt_64 vis = 0
			UInt_64 i = 0
			While (i < 5)
			{
				UInt_64 oid = BotOrderAt(i)
				If (BotTabOpen(oid) != 0)
				{
					If (oid != g_bot_drag_id)
					{
						If (vis == g_bot_drop_vis)
							Return x
						x = x + BotTabW(oid)
						x = x + TAB_GAP
						++vis
					}
				}
				++i
			}
			Return x
		}

		UInt_64 BotDrawX(UInt_64 id)
		{
			If (g_bot_drag_on != 0)
				Return g_bot_vis_x[id]
			If (g_bot_settle != 0)
				Return g_bot_vis_x[id]
			Return BotTabX(id)
		}

		Void ApplyBotDrop()
		{
			UInt_64 tmp[5]
			UInt_64 n = 0
			UInt_64 vis = 0
			UInt_64 placed = 0
			UInt_64 i = 0
			While (i < 5)
			{
				UInt_64 oid = BotOrderAt(i)
				If (oid != g_bot_drag_id)
				{
					If (BotTabOpen(oid) != 0)
					{
						If (placed == 0)
						{
							If (vis == g_bot_drop_vis)
							{
								tmp[n] = g_bot_drag_id
								++n
								placed = 1
							}
						}
						++vis
					}
					tmp[n] = oid
					++n
				}
				++i
			}
			If (placed == 0)
			{
				If (n < 5)
				{
					tmp[n] = g_bot_drag_id
					++n
				}
			}
			i = 0
			While (i < 5)
			{
				If (i < n)
					g_bot_order[i] = tmp[i]
				++i
			}
			Return
		}

		Void MoveBotSlot(UInt_64 from, UInt_64 to)
		{
			If (from == to)
				Return
			If (from >= 5)
				Return
			If (to >= 5)
				Return
			UInt_64 hold = g_bot_order[from]
			If (from < to)
			{
				UInt_64 i = from
				While (i < to)
				{
					g_bot_order[i] = g_bot_order[i + 1]
					++i
				}
			}
			Else
			{
				UInt_64 i = from
				While (i > to)
				{
					g_bot_order[i] = g_bot_order[i - 1]
					--i
				}
			}
			g_bot_order[to] = hold
			Return
		}

		Void BeginBotDrag(UInt_64 id, UInt_64 mx)
		{
			g_bot_settle = 0
			g_bot_drag = 1
			g_bot_drag_id = id
			g_bot_from_vis = BotVisOf(id)
			g_bot_drop_vis = g_bot_from_vis
			g_bot_drag_mx = mx
			g_bot_drag_grab = 0
			UInt_64 x0 = BotTabX(id)
			If (mx >= x0)
				g_bot_drag_grab = mx - x0
			g_bot_drag_on = 0
			g_bot_drag_moved = 0
			SnapBotVis()
			Return
		}

		Void EndBotDrag()
		{
			If (g_bot_drag == 0)
				Return
			UInt_64 moved = g_bot_drag_moved
			UInt_64 wasOn = g_bot_drag_on
			UInt_64 dropX = BotDragX()
			g_bot_drag = 0
			g_bot_drag_on = 0
			g_bot_drag_moved = 0
			If (wasOn != 0)
			{
				If (g_bot_drop_vis != g_bot_from_vis)
					ApplyBotDrop()
				g_bot_settle = 1
				g_bot_settle_x = dropX
			}
			If (moved != 0)
				PersistProjectSession()
			ehs::Window::MarkDirty()
			Return
		}

		UInt_64 BotDragX()
		{
			UInt_64 mx = ehs::Window::MouseX()
			UInt_64 x0 = PAD + 4
			If (mx > g_bot_drag_grab)
				x0 = mx - g_bot_drag_grab
			If (x0 < PAD + 4)
				x0 = PAD + 4
			UInt_64 tabW = BotTabW(g_bot_drag_id)
			UInt_64 w = ehs::Window::Width()
			If (w > tabW)
			{
				UInt_64 maxX = w - tabW
				If (x0 > maxX)
					x0 = maxX
			}
			Return x0
		}

		Void DragBotTabs(UInt_64 mx)
		{
			If (g_bot_drag == 0)
				Return
			UInt_64 d = 0
			If (mx > g_bot_drag_mx)
				d = mx - g_bot_drag_mx
			Else
				d = g_bot_drag_mx - mx
			If (g_bot_drag_on == 0)
			{
				If (d < 8)
					Return
				g_bot_drag_on = 1
				g_bot_drop_vis = g_bot_from_vis
				SnapBotVis()
			}
			ehs::Window::MarkDirty()
			UInt_64 dragX = BotDragX()
			UInt_64 cx = dragX + BotTabW(g_bot_drag_id) / 2
			UInt_64 dest = BotDropVis(cx)
			/* Flush against the left edge takes the first slot. */
			If (dragX <= PAD + 4)
				dest = 0
			If (dest == g_bot_drop_vis)
				Return
			g_bot_drop_vis = dest
			g_bot_drag_moved = 1
			Return
		}

		Void TickTabAnim()
		{
			UInt_64 dirty = 0
			If (g_tab_drag_on != 0)
			{
				UInt_64 i = 0
				While (i < g_tab_count)
				{
					If (i != g_tab_drag_i)
					{
						UInt_64 nxt = StepToward(g_tab_vis_x[i], TabPreviewX(i))
						If (nxt != g_tab_vis_x[i])
						{
							g_tab_vis_x[i] = nxt
							dirty = 1
						}
					}
					++i
				}
				dirty = 1
			}
			Elif (g_tab_settle != 0)
			{
				UInt_64 done = 1
				UInt_64 i = 0
				While (i < g_tab_count)
				{
					UInt_64 tgt = TabXAt(i)
					UInt_64 nxt = StepToward(g_tab_vis_x[i], tgt)
					If (nxt != tgt)
						done = 0
					If (nxt != g_tab_vis_x[i])
					{
						g_tab_vis_x[i] = nxt
						dirty = 1
					}
					++i
				}
				UInt_64 land = TabXAt(g_tab_drag_i)
				UInt_64 ns = StepToward(g_tab_settle_x, land)
				If (ns != land)
					done = 0
				If (ns != g_tab_settle_x)
				{
					g_tab_settle_x = ns
					dirty = 1
				}
				If (done != 0)
				{
					g_tab_settle = 0
					dirty = 1
				}
			}
			If (g_bot_drag_on != 0)
			{
				UInt_64 i = 0
				While (i < 5)
				{
					If (BotTabOpen(i) != 0)
					{
						If (i != g_bot_drag_id)
						{
							UInt_64 nxt = StepToward(g_bot_vis_x[i], BotPreviewX(i))
							If (nxt != g_bot_vis_x[i])
							{
								g_bot_vis_x[i] = nxt
								dirty = 1
							}
						}
					}
					++i
				}
				dirty = 1
			}
			Elif (g_bot_settle != 0)
			{
				UInt_64 done = 1
				UInt_64 i = 0
				While (i < 5)
				{
					If (BotTabOpen(i) != 0)
					{
						UInt_64 tgt = BotTabX(i)
						UInt_64 nxt = StepToward(g_bot_vis_x[i], tgt)
						If (nxt != tgt)
							done = 0
						If (nxt != g_bot_vis_x[i])
						{
							g_bot_vis_x[i] = nxt
							dirty = 1
						}
					}
					++i
				}
				UInt_64 land = BotTabX(g_bot_drag_id)
				UInt_64 ns = StepToward(g_bot_settle_x, land)
				If (ns != land)
					done = 0
				If (ns != g_bot_settle_x)
				{
					g_bot_settle_x = ns
					dirty = 1
				}
				If (done != 0)
				{
					g_bot_settle = 0
					dirty = 1
				}
			}
			If (dirty != 0)
				ehs::Window::MarkDirty()
			Return
		}

		UInt_64 HitConClear(UInt_64 mx, UInt_64 my)
		{
			If (g_bot_tab > 1)
				Return 0
			If (g_bot_tab == 0)
			{
				If (g_bot_console == 0)
					Return 0
			}
			Elif (g_bot_build == 0)
				Return 0
			If (g_con_clr_w == 0)
				Return 0
			If (mx < g_con_clr_x0)
				Return 0
			If (mx >= g_con_clr_x0 + g_con_clr_w)
				Return 0
			If (my < g_con_clr_y0)
				Return 0
			If (my >= g_con_clr_y0 + g_con_clr_h)
				Return 0
			Return 1
		}

		UInt_64 HitGitBtn(UInt_64 mx, UInt_64 my)
		{
			If (g_bot_tab != 3)
				Return 0
			If (g_git_vis == 0)
				Return 0
			If (g_git_btn_h == 0)
				Return 0
			UInt_64 i = 0
			While (i < g_git_btn_n)
			{
				UInt_64 x0 = g_git_btn_x[i]
				UInt_64 y0 = g_git_btn_y[i]
				UInt_64 bw = g_git_btn_w[i]
				If (mx >= x0)
				{
					If (mx < x0 + bw)
					{
						If (my >= y0)
						{
							If (my < y0 + g_git_btn_h)
								Return i + 1
						}
					}
				}
				++i
			}
			Return 0
		}

		UInt_64 HitGitMsg(UInt_64 mx, UInt_64 my)
		{
			If (g_bot_tab != 3)
				Return 0
			If (g_git_msg_w == 0)
				Return 0
			If (mx < g_git_msg_x0)
				Return 0
			If (mx >= g_git_msg_x0 + g_git_msg_w)
				Return 0
			If (my < g_git_msg_y0)
				Return 0
			If (my >= g_git_msg_y0 + g_git_msg_h)
				Return 0
			Return 1
		}

		UInt_64 HitGitFiles(UInt_64 mx, UInt_64 my)
		{
			If (g_bot_tab != 3)
				Return DD_NONE
			If (mx < g_git_files_x0)
				Return DD_NONE
			If (mx >= g_git_files_r)
				Return DD_NONE
			If (my < g_git_files_y0)
				Return DD_NONE
			If (my >= g_git_files_b)
				Return DD_NONE
			UInt_64 row = my - g_git_files_y0
			row = row / LINE_H
			row = row + g_git_fscroll
			If (row >= ehs::Git::FileCount())
				Return DD_NONE
			Return row
		}

		UInt_64 HitGitDiff(UInt_64 mx, UInt_64 my)
		{
			If (g_bot_tab != 3)
				Return 0
			If (mx < g_git_diff_x0)
				Return 0
			If (mx >= g_git_diff_r)
				Return 0
			If (my < g_git_diff_y0)
				Return 0
			If (my >= g_git_diff_b)
				Return 0
			Return 1
		}

		UInt_64 HitGitFilesPane(UInt_64 mx, UInt_64 my)
		{
			If (g_bot_tab != 3)
				Return 0
			If (mx < g_git_files_x0)
				Return 0
			If (mx >= g_git_files_r)
				Return 0
			If (my < g_git_files_y0)
				Return 0
			If (my >= g_git_files_b)
				Return 0
			Return 1
		}

		UInt_64 DepContentMaxW()
		{
			UInt_64 pathMax = TextW(g_dep_path)
			UInt_64 n = ehs::Project::LibraryCount()
			UInt_64 i = 0
			While (i < n)
			{
				UInt_64 pw = TextW(ehs::Project::LibraryRel(i))
				If (pw > pathMax)
					pathMax = pw
				++i
			}
			UInt_64 pathX = PAD + 48 * CHAR_W
			Return pathX + pathMax + PAD
		}

		UInt_64 DepMaxVScroll()
		{
			If (g_dep_rows > g_dep_view)
				Return g_dep_rows - g_dep_view
			Return 0
		}

		UInt_64 DepMaxHScroll()
		{
			If (g_dep_max_w > g_dep_view_w)
				Return g_dep_max_w - g_dep_view_w
			Return 0
		}

		Void ClampDepScroll()
		{
			UInt_64 maxv = DepMaxVScroll()
			If (g_dep_scroll > maxv)
				g_dep_scroll = maxv
			UInt_64 mh = DepMaxHScroll()
			If (g_dep_hscroll > mh)
				g_dep_hscroll = mh
			Return
		}

		UInt_64, UInt_64 DepSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_dep_rows
			UInt_64 view = g_dep_view
			UInt_64 maxSy = DepMaxVScroll()
			UInt_64 th = trackH
			If (rows != 0)
				th = (trackH * view) / rows
			If (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			If (th > trackH)
				th = trackH
			If (maxSy != 0)
			{
				If (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			If (maxSy != 0)
			{
				UInt_64 range = trackH - th
				ty = trackY0 + (range * g_dep_scroll) / maxSy
			}
			Return ty, th
		}

		UInt_64, UInt_64 DepSbHorizThumb(UInt_64 trackX0, UInt_64 trackW)
		{
			UInt_64 cols = g_dep_max_w
			UInt_64 view = g_dep_view_w
			UInt_64 maxSx = DepMaxHScroll()
			UInt_64 tw = trackW
			If (cols != 0)
				tw = (trackW * view) / cols
			If (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			If (tw > trackW)
				tw = trackW
			If (maxSx != 0)
			{
				If (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			If (maxSx != 0)
			{
				UInt_64 range = trackW - tw
				tx = trackX0 + (range * g_dep_hscroll) / maxSx
			}
			Return tx, tw
		}

		Void ScrollDepFromVertThumb(UInt_64 my)
		{
			UInt_64 trackY0 = g_dep_list_y0
			UInt_64 trackH = 1
			If (g_dep_list_b > g_dep_list_y0)
				trackH = g_dep_list_b - g_dep_list_y0
			UInt_64 thy, thh = DepSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = DepMaxVScroll()
			UInt_64 range = 0
			If (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			If (my > g_dep_sb_grab + trackY0)
				rel = my - g_dep_sb_grab - trackY0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSy != 0)
					next = (rel * maxSy) / range
			}
			If (next > maxSy)
				next = maxSy
			If (next == g_dep_scroll)
				Return
			g_dep_scroll = next
			ehs::Window::MarkDirty()
			Return
		}

		Void ScrollDepFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = g_dep_list_x0
			UInt_64 trackW = 1
			If (g_dep_list_r > g_dep_list_x0)
				trackW = g_dep_list_r - g_dep_list_x0
			UInt_64 thx, thw = DepSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = DepMaxHScroll()
			UInt_64 range = 0
			If (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			If (mx > g_dep_sb_grab + trackX0)
				rel = mx - g_dep_sb_grab - trackX0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSx != 0)
					next = (rel * maxSx) / range
			}
			If (next > maxSx)
				next = maxSx
			If (next == g_dep_hscroll)
				Return
			g_dep_hscroll = next
			ehs::Window::MarkDirty()
			Return
		}

		UInt_64 HitDepScrollbar(UInt_64 mx, UInt_64 my)
		{
			If (g_bot_tab != 4)
				Return 0
			If (g_dep_sb_v == 0)
			{
				If (g_dep_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_dep_list_r
			UInt_64 lb = g_dep_list_b
			UInt_64 sbR = lr
			If (g_dep_sb_v != 0)
				sbR = lr + SB_THICK
			If (g_dep_sb_v != 0)
			{
				If (mx >= lr)
				{
					If (mx < sbR)
					{
						If (my >= g_dep_list_y0)
						{
							If (my < lb)
								Return 1
						}
					}
				}
			}
			If (g_dep_sb_h != 0)
			{
				If (my >= lb)
				{
					If (my < lb + SB_THICK)
					{
						If (mx >= g_dep_list_x0)
						{
							If (mx < sbR)
								Return 2
						}
					}
				}
			}
			Return 0
		}

		UInt_64 ExContentMaxW()
		{
			UInt_64 maxW = PAD + TextW(ExplorerRootLabel()) + PAD
			UInt_64 n = ExplorerCount()
			UInt_64 i = 0
			While (i < n)
			{
				UInt_64 textX = PAD + (ExplorerDepth(i) + 1) * CHAR_W * 2
				UInt_64 w = textX + TextW(ExplorerLabel(i)) + PAD
				If (w > maxW)
					maxW = w
				++i
			}
			Return maxW
		}

		UInt_64 ExNeededHScroll(UInt_64 fileView, UInt_64 dirView)
		{
			UInt_64 need = 0
			UInt_64 rootView = fileView
			If (ehs::Project::Loaded() != 0)
				rootView = dirView
			UInt_64 rootW = PAD + TextW(ExplorerRootLabel()) + PAD
			If (rootW > rootView)
				need = rootW - rootView
			UInt_64 n = ExplorerCount()
			UInt_64 i = 0
			While (i < n)
			{
				UInt_64 textX = PAD + (ExplorerDepth(i) + 1) * CHAR_W * 2
				UInt_64 w = textX + TextW(ExplorerLabel(i)) + PAD
				UInt_64 view = fileView
				If (ExplorerIsDir(i) != 0)
					view = dirView
				If (w > view)
				{
					UInt_64 ov = w - view
					If (ov > need)
						need = ov
				}
				++i
			}
			Return need
		}

		UInt_64 ExMaxVScroll()
		{
			If (g_ex_rows > g_ex_view)
				Return g_ex_rows - g_ex_view
			Return 0
		}

		UInt_64 ExMaxHScroll()
		{
			UInt_64 dirView = g_ex_view_w
			If (g_ex_add_x != 0)
				dirView = g_ex_add_x
			Return ExNeededHScroll(g_ex_view_w, dirView)
		}

		Void ClampExScroll()
		{
			UInt_64 maxv = ExMaxVScroll()
			If (g_ex_scroll > maxv)
				g_ex_scroll = maxv
			UInt_64 mh = ExMaxHScroll()
			If (g_ex_hscroll > mh)
				g_ex_hscroll = mh
			Return
		}

		UInt_64, UInt_64 ExSbVertThumb(UInt_64 trackY0, UInt_64 trackH)
		{
			UInt_64 rows = g_ex_rows
			UInt_64 view = g_ex_view
			UInt_64 maxSy = ExMaxVScroll()
			UInt_64 th = trackH
			If (rows != 0)
				th = (trackH * view) / rows
			If (th < SB_MIN_THUMB)
				th = SB_MIN_THUMB
			If (th > trackH)
				th = trackH
			If (maxSy != 0)
			{
				If (th >= trackH)
					th = trackH - 1
			}
			UInt_64 ty = trackY0
			If (maxSy != 0)
			{
				UInt_64 range = trackH - th
				ty = trackY0 + (range * g_ex_scroll) / maxSy
			}
			Return ty, th
		}

		UInt_64, UInt_64 ExSbHorizThumb(UInt_64 trackX0, UInt_64 trackW)
		{
			UInt_64 cols = g_ex_max_w
			UInt_64 view = g_ex_view_w
			UInt_64 maxSx = ExMaxHScroll()
			UInt_64 tw = trackW
			If (cols != 0)
				tw = (trackW * view) / cols
			If (tw < SB_MIN_THUMB)
				tw = SB_MIN_THUMB
			If (tw > trackW)
				tw = trackW
			If (maxSx != 0)
			{
				If (tw >= trackW)
					tw = trackW - 1
			}
			UInt_64 tx = trackX0
			If (maxSx != 0)
			{
				UInt_64 range = trackW - tw
				tx = trackX0 + (range * g_ex_hscroll) / maxSx
			}
			Return tx, tw
		}

		Void ScrollExFromVertThumb(UInt_64 my)
		{
			UInt_64 trackY0 = g_ex_list_y
			UInt_64 trackH = 1
			If (g_ex_list_bot > g_ex_list_y)
				trackH = g_ex_list_bot - g_ex_list_y
			UInt_64 thy, thh = ExSbVertThumb(trackY0, trackH)
			UInt_64 maxSy = ExMaxVScroll()
			UInt_64 range = 0
			If (trackH > thh)
				range = trackH - thh
			UInt_64 rel = 0
			If (my > g_ex_sb_grab + trackY0)
				rel = my - g_ex_sb_grab - trackY0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSy != 0)
					next = (rel * maxSy) / range
			}
			If (next > maxSy)
				next = maxSy
			If (next == g_ex_scroll)
				Return
			g_ex_scroll = next
			ehs::Window::MarkDirty()
			Return
		}

		Void ScrollExFromHorizThumb(UInt_64 mx)
		{
			UInt_64 trackX0 = 0
			UInt_64 trackW = 1
			If (g_ex_list_r > 0)
				trackW = g_ex_list_r
			UInt_64 thx, thw = ExSbHorizThumb(trackX0, trackW)
			UInt_64 maxSx = ExMaxHScroll()
			UInt_64 range = 0
			If (trackW > thw)
				range = trackW - thw
			UInt_64 rel = 0
			If (mx > g_ex_sb_grab + trackX0)
				rel = mx - g_ex_sb_grab - trackX0
			If (rel > range)
				rel = range
			UInt_64 next = 0
			If (range != 0)
			{
				If (maxSx != 0)
					next = (rel * maxSx) / range
			}
			If (next > maxSx)
				next = maxSx
			If (next == g_ex_hscroll)
				Return
			g_ex_hscroll = next
			ehs::Window::MarkDirty()
			Return
		}

		UInt_64 HitExplorerScrollbar(UInt_64 mx, UInt_64 my)
		{
			If (g_ex_sb_v == 0)
			{
				If (g_ex_sb_h == 0)
					Return 0
			}
			UInt_64 lr = g_ex_list_r
			UInt_64 lb = g_ex_list_bot
			UInt_64 sbR = lr
			If (g_ex_sb_v != 0)
				sbR = lr + SB_THICK
			If (g_ex_sb_v != 0)
			{
				If (mx >= lr)
				{
					If (mx < sbR)
					{
						If (my >= g_ex_list_y)
						{
							If (my < lb)
								Return 1
						}
					}
				}
			}
			If (g_ex_sb_h != 0)
			{
				If (my >= lb)
				{
					If (my < lb + SB_THICK)
					{
						If (mx < sbR)
							Return 2
					}
				}
			}
			Return 0
		}

		UInt_64 HitExplorerPane(UInt_64 mx, UInt_64 my)
		{
			UInt_64 contentTop = MENU_H + TAB_H
			UInt_64 bot = ConsoleTopY()
			If (my < contentTop)
				Return 0
			If (my >= bot)
				Return 0
			UInt_64 ew = ExplorerWidth()
			UInt_64 grip = EX_SPLIT_W
			If (grip > ew)
				grip = ew
			If (mx >= ew - grip)
				Return 0
			Return 1
		}

		UInt_64 HitDepAdd(UInt_64 mx, UInt_64 my)
		{
			If (g_bot_tab != 4)
				Return 0
			If (g_deps_vis == 0)
				Return 0
			If (g_dep_add_w == 0)
				Return 0
			If (mx < g_dep_add_x0)
				Return 0
			If (mx >= g_dep_add_x0 + g_dep_add_w)
				Return 0
			If (my < g_dep_add_y0)
				Return 0
			If (my >= g_dep_add_y0 + g_dep_add_h)
				Return 0
			Return 1
		}

		UInt_64 HitDepList(UInt_64 mx, UInt_64 my)
		{
			If (g_bot_tab != 4)
				Return 0
			If (mx < g_dep_list_x0)
				Return 0
			If (mx >= g_dep_list_r)
				Return 0
			If (my < g_dep_list_y0)
				Return 0
			If (my >= g_dep_list_b)
				Return 0
			Return 1
		}

		UInt_64 HitDepRowX(UInt_64 mx, UInt_64 my)
		{
			If (HitDepList(mx, my) == 0)
				Return DD_NONE
			If (g_dep_close_x == 0)
				Return DD_NONE
			If (mx < g_dep_close_x)
				Return DD_NONE
			UInt_64 row = my - g_dep_list_y0
			row = row / LINE_H
			row = row + g_dep_scroll
			If (row >= ehs::Project::LibraryCount())
				Return DD_NONE
			Return row
		}

		Char_8 *DepBaseName(Char_8 *path)
		{
			If (path == 0)
				Return path
			UInt_64 n = ehs::Libc::StrLen(path)
			UInt_64 i = 0
			UInt_64 cut = 0
			While (i < n)
			{
				UInt_64 ch = path[i]
				ch = ch & 255
				If (ch == 47)
					cut = i + 1
				If (ch == 92)
					cut = i + 1
				++i
			}
			Return path + cut
		}

		Void RunGitBtn(UInt_64 id)
		{
			If (id == 1)
				ehs::Git::Refresh()
			Elif (id == 2)
				ehs::Git::StageSelected()
			Elif (id == 3)
				ehs::Git::UnstageSelected()
			Elif (id == 4)
				ehs::Git::StageAll()
			Elif (id == 5)
				ehs::Git::UnstageAll()
			Elif (id == 6)
				ehs::Git::Commit()
			Elif (id == 7)
				ehs::Git::Pull()
			Elif (id == 8)
				ehs::Git::Push()
			Elif (id == 9)
				ehs::Git::Init()
			g_git_need = 0
			Return
		}

		Void DrawBotTabs(UInt_64 headerY, UInt_64 headerH)
		{
			UInt_64 w = ehs::Window::Width()
			ehs::Draw::FillRect(0, headerY, w, headerH, COL_MENU)
			ehs::Draw::FillRect(0, headerY, 3, headerH, COL_ACCENT)
			g_con_clr_x0 = 0
			g_con_clr_y0 = 0
			g_con_clr_w = 0
			g_con_clr_h = 0
			UInt_64 slot = 0
			While (slot < 5)
			{
				UInt_64 id = BotOrderAt(slot)
				If (BotTabOpen(id) != 0)
				{
					UInt_64 floating = 0
					If (g_bot_drag_on != 0)
					{
						If (g_bot_drag_id == id)
							floating = 1
					}
					If (g_bot_settle != 0)
					{
						If (g_bot_drag_id == id)
							floating = 1
					}
					If (floating == 0)
					{
						UInt_64 x0 = BotDrawX(id)
						UInt_64 tw = BotTabW(id)
						UInt_64 face = COL_TAB_IDLE
						If (g_bot_tab == id)
							face = COL_TAB_ACTIVE
						ehs::Draw::FillRect(x0, headerY + 2, tw, headerH - 2, face)
						UInt_64 ty = TextY(headerY, headerH)
						If (g_bot_tab == id)
							ehs::Draw::SetBrush(COL_WHITE)
						Else
							ehs::Draw::SetBrush(COL_TEXT)
						ehs::Draw::DrawText(x0 + TAB_PAD_X, ty, BotTabLabel(id))
						UInt_64 cx = x0 + tw - TAB_PAD_X - TAB_CLOSE_W
						UInt_64 closeCol = COL_MUTED
						If (g_bot_drag_on == 0)
						{
							If (g_bot_settle == 0)
							{
								If (g_bot_close_hot == id)
									closeCol = COL_CLOSE
							}
						}
						ehs::Draw::SetBrush(closeCol)
						ehs::Draw::DrawText(cx + (TAB_CLOSE_W - CHAR_W) / 2, ty, g_tab_x)
					}
				}
				++slot
			}
			If (g_bot_drag_on != 0)
			{
				UInt_64 gx = BotGapX()
				UInt_64 gw = BotTabW(g_bot_drag_id)
				ehs::Draw::HLine(gx, headerY + 2, gw, COL_BORDER)
				ehs::Draw::VLine(gx, headerY + 2, headerH - 2, COL_BORDER)
				If (gw > 0)
					ehs::Draw::VLine(gx + gw - 1, headerY + 2, headerH - 2, COL_BORDER)
			}
			If (g_bot_drag_on != 0 || g_bot_settle != 0)
			{
				UInt_64 did = g_bot_drag_id
				If (BotTabOpen(did) != 0)
				{
					UInt_64 dx = g_bot_settle_x
					If (g_bot_drag_on != 0)
						dx = BotDragX()
					UInt_64 dw = BotTabW(did)
					UInt_64 dface = COL_MENU
					If (g_bot_tab == did)
						dface = COL_TAB_ACTIVE
					UInt_64 dty = TextY(headerY, headerH)
					ehs::Draw::SetClip(0, headerY, w, headerY + headerH)
					ehs::Draw::FillRect(dx, headerY + 2, dw, headerH - 2, dface)
					ehs::Draw::HLine(dx, headerY + 2, dw, COL_ACCENT)
					ehs::Draw::VLine(dx, headerY + 2, headerH - 2, COL_ACCENT)
					If (dw > 0)
						ehs::Draw::VLine(dx + dw - 1, headerY + 2, headerH - 2, COL_ACCENT)
					If (g_bot_tab == did)
						ehs::Draw::SetBrush(COL_WHITE)
					Else
						ehs::Draw::SetBrush(COL_TEXT)
					ehs::Draw::DrawText(dx + TAB_PAD_X, dty, BotTabLabel(did))
					UInt_64 dcx = dx + dw - TAB_PAD_X - TAB_CLOSE_W
					ehs::Draw::SetBrush(COL_MUTED)
					ehs::Draw::DrawText(dcx + (TAB_CLOSE_W - CHAR_W) / 2, dty, g_tab_x)
					ehs::Draw::ClearClip()
				}
			}
			/* Clear + exit code when Console or Build is active. */
			If (g_bot_tab < 2)
			{
				UInt_64 panelOn = g_bot_console
				If (g_bot_tab == 1)
					panelOn = g_bot_build
				If (panelOn != 0)
				{
					UInt_64 clrW = 5 * CHAR_W + 8
					UInt_64 clrH = headerH - 6
					If (clrH < 16)
						clrH = headerH
					UInt_64 clrX = w - PAD - clrW
					UInt_64 clrY = headerY + (headerH - clrH) / 2
					g_con_clr_x0 = clrX
					g_con_clr_y0 = clrY
					g_con_clr_w = clrW
					g_con_clr_h = clrH
					UInt_64 clrFace = COL_BTN
					If (g_con_clr_hot != 0)
					{
						If (ehs::Window::MouseButtons() != 0)
							clrFace = COL_ACCENT
						Else
							clrFace = COL_DD_HOVER
					}
					ehs::Draw::FillRect(clrX, clrY, clrW, clrH, clrFace)
					ehs::Draw::SetBrush(COL_WHITE)
					ehs::Draw::DrawText(clrX + 4, TextY(clrY, clrH), g_con_clr)
					If (ehs::Build::HasExit() != 0)
					{
						UInt_64 rc2 = ehs::Build::LastRc()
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
						If (rc2 >= 100)
						{
							retlab[rp] = 48 + (rc2 / 100)
							++rp
						}
						If (rc2 >= 10)
						{
							retlab[rp] = 48 + ((rc2 / 10) % 10)
							++rp
						}
						retlab[rp] = 48 + (rc2 % 10)
						++rp
						retlab[rp] = 0
						UInt_64 tw = rp * CHAR_W
						UInt_64 rx = clrX - PAD - tw
						If (rc2 == 0)
							ehs::Draw::SetBrush(COL_EXIT_OK)
						Else
							ehs::Draw::SetBrush(COL_EXIT_BAD)
						ehs::Draw::DrawText(rx, TextY(headerY, headerH), retlab)
					}
				}
			}
			Return
		}

		Void DrawConsoleBody(UInt_64 bodyTop, UInt_64 bodyBot, UInt_64 y1)
		{
			UInt_64 w = ehs::Window::Width()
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
				If (listR > listX0)
					viewW = listR - listX0
				UInt_64 viewH = 1
				If (listB > listY0)
					viewH = listB - listY0
				UInt_64 nv = 0
				UInt_64 nh = 0
				If (g_con_rows * LINE_H > viewH)
					nv = 1
				If (g_con_max_w > viewW)
					nh = 1
				UInt_64 nextR = fullR
				UInt_64 nextB = fullB
				If (nv != 0)
				{
					If (nextR > listX0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				If (nh != 0)
				{
					If (nextB > listY0 + SB_THICK)
						nextB = nextB - SB_THICK
				}
				If (nv == g_con_sb_v)
				{
					If (nh == g_con_sb_h)
					{
						If (nextR == listR)
						{
							If (nextB == listB)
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
			If (listR > listX0)
				g_con_view_w = listR - listX0
			g_con_view_rows = 1
			If (listB > listY0)
				g_con_view_rows = (listB - listY0) / LINE_H
			If (g_con_view_rows == 0)
				g_con_view_rows = 1
			ConApplyFollow()
			ClampConScroll()
			ConSyncSel()
			ehs::Draw::SetBrush(colText)
			ehs::Draw::SetClip(listX0, listY0, listR, listB)
			UInt_64 crow = g_con_vscroll
			UInt_64 cdrawn = 0
			While (cdrawn < g_con_view_rows)
			{
				If (crow >= g_con_rows)
					Break
				UInt_64 cry = listY0 + cdrawn * LINE_H
				UInt_64 cOrigin = listX0 + pad
				UInt_64 logLen = ehs::OutLog::Len()
				If (g_bot_tab == 1)
					logLen = ehs::BuildLog::Len()
				If (logLen == 0)
				{
					If (crow == 0)
					{
						Char_8 empty[] = "(no output yet)"
						ehs::Draw::SetBrush(colMuted)
						ehs::Draw::DrawTextHScroll(cOrigin, cry, empty, g_con_hscroll)
					}
				}
				Else
				{
					Char_8 rowbuf[256]
					If (g_bot_tab == 1)
						ehs::BuildLog::CopyLine(crow, rowbuf, 256)
					Else
						ehs::OutLog::CopyLine(crow, rowbuf, 256)
					DrawConSel(crow, cry, listX0, listY0, listR, listB)
					ehs::Draw::SetBrush(colText)
					ehs::Draw::DrawTextHScroll(cOrigin, cry, rowbuf, g_con_hscroll)
				}
				++cdrawn
				++crow
			}
			ehs::Draw::ClearClip()
			UInt_64 cinset = 2
			If (g_con_sb_v != 0)
			{
				UInt_64 trackH = 1
				If (listB > listY0)
					trackH = listB - listY0
				ehs::Draw::FillRect(listR, listY0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = ConSbVertThumb(listY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				If (g_con_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				ehs::Draw::FillRect(listR + cinset, thy, SB_THICK - cinset * 2, thh, thumb)
			}
			If (g_con_sb_h != 0)
			{
				UInt_64 trackW = 1
				If (listR > listX0)
					trackW = listR - listX0
				If (g_con_sb_v != 0)
					trackW = trackW + SB_THICK
				ehs::Draw::FillRect(listX0, listB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = ConSbHorizThumb(listX0, listR - listX0)
				UInt_64 thumbH = COL_SB_THUMB
				If (g_con_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				ehs::Draw::FillRect(thx, listB + cinset, thw, SB_THICK - cinset * 2, thumbH)
			}
			If (g_con_sb_v != 0)
			{
				If (g_con_sb_h != 0)
					ehs::Draw::FillRect(listR, listB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}
			/* Build tab is log-only; Console keeps the run-status strip. */
			If (g_bot_tab == 0)
			{
				UInt_64 iy = y1 - inputH
				ehs::Draw::HLine(0, iy, w, colBorder)
				ehs::Draw::FillRect(0, iy + 1, w, inputH - 1, colMenu)
				UInt_64 promptY = TextY(iy, inputH)
				ehs::Draw::SetBrush(colMuted)
				If (ehs::Build::IsRunning() != 0)
				{
					Char_8 run[] = "  (capturing output)"
					ehs::Draw::DrawText(pad, promptY, run)
				}
				Elif (ehs::Debugger::Pid() != 0)
				{
					Char_8 dbg[] = "  (debugging — see output above)"
					ehs::Draw::DrawText(pad, promptY, dbg)
				}
				Else
				{
					Char_8 idle[] = "  (not running)"
					ehs::Draw::DrawText(pad, promptY, idle)
				}
			}
			Return
		}

		Char_8 *GitBtnLabel(UInt_64 id)
		{
			If (id == 1)
				Return g_git_refresh
			If (id == 2)
				Return g_git_stage
			If (id == 3)
				Return g_git_unstage
			If (id == 4)
				Return g_git_stageall
			If (id == 5)
				Return g_git_unstageall
			If (id == 6)
				Return g_git_commit
			If (id == 7)
				Return g_git_pull
			If (id == 8)
				Return g_git_push
			Return g_git_init
		}

		Void ClearGitBtnHits()
		{
			UInt_64 i = 0
			While (i < g_git_btn_n)
			{
				g_git_btn_x[i] = 0
				g_git_btn_y[i] = 0
				g_git_btn_w[i] = 0
				++i
			}
			g_git_btn_h = 0
			g_git_msg_w = 0
			Return
		}

		UInt_64 GitBtnW(UInt_64 id)
		{
			UInt_64 w = TextW(GitBtnLabel(id))
			w = w + 12
			Return w
		}

		Void DrawGitBtn(UInt_64 id, UInt_64 x, UInt_64 y, UInt_64 h)
		{
			UInt_64 slot = id - 1
			UInt_64 w = GitBtnW(id)
			g_git_btn_x[slot] = x
			g_git_btn_y[slot] = y
			g_git_btn_w[slot] = w
			g_git_btn_h = h
			UInt_64 face = COL_BTN
			If (g_git_btn_hot == id)
			{
				If (ehs::Window::MouseButtons() != 0)
					face = COL_ACCENT
				Else
					face = COL_DD_HOVER
			}
			ehs::Draw::FillRect(x, y, w, h, face)
			ehs::Draw::SetBrush(COL_WHITE)
			ehs::Draw::DrawText(x + 6, TextY(y, h), GitBtnLabel(id))
			Return
		}

		UInt_64 GitDiffRows()
		{
			Char_8 *s = ehs::Git::Diff()
			UInt_64 n = 1
			If (s == 0)
				Return n
			UInt_64 i = 0
			While (s[i] != 0)
			{
				UInt_64 ch = s[i]
				ch = ch & 255
				If (ch == 10)
					n = n + 1
				++i
			}
			Return n
		}

		Void GitDiffLine(UInt_64 row, Char_8 *dst, UInt_64 cap)
		{
			dst[0] = 0
			Char_8 *s = ehs::Git::Diff()
			If (s == 0)
				Return
			UInt_64 i = 0
			UInt_64 r = 0
			While (r < row)
			{
				If (s[i] == 0)
					Return
				UInt_64 ch = s[i]
				ch = ch & 255
				If (ch == 10)
					r = r + 1
				++i
			}
			UInt_64 n = 0
			While (s[i] != 0)
			{
				UInt_64 ch = s[i]
				ch = ch & 255
				If (ch == 10)
					Break
				If (n + 1 < cap)
				{
					dst[n] = ch
					n = n + 1
				}
				++i
			}
			dst[n] = 0
			Return
		}

		Void ClampGitScroll()
		{
			UInt_64 fmax = 0
			If (g_git_frows > g_git_fview)
				fmax = g_git_frows - g_git_fview
			If (g_git_fscroll > fmax)
				g_git_fscroll = fmax
			UInt_64 dmax = 0
			If (g_git_drows > g_git_dview)
				dmax = g_git_drows - g_git_dview
			If (g_git_dscroll > dmax)
				g_git_dscroll = dmax
			Return
		}

		Void DrawGitContent(UInt_64 y0, UInt_64 y1)
		{
			If (g_git_vis == 0)
				Return
			If (g_bot_tab != 3)
				Return
			If (y1 <= y0)
				Return
			EnsureGitReady()
			ClearGitBtnHits()
			UInt_64 w = ehs::Window::Width()
			UInt_64 pad = PAD
			UInt_64 cw = CHAR_W
			ehs::Draw::FillRect(0, y0, w, y1 - y0, COL_CONSOLE)

			UInt_64 ly = y0 + 4
			UInt_64 bh = LINE_H + 4
			ehs::Draw::SetBrush(COL_MUTED)
			ehs::Draw::DrawText(pad, TextY(ly, bh), g_git_branchlab)
			ehs::Draw::SetBrush(COL_TEXT)
			Char_8 *br = ehs::Git::Branch()
			If (br[0] == 0)
			{
				Char_8 none[] = "-"
				ehs::Draw::DrawText(pad + 7 * cw, TextY(ly, bh), none)
			}
			Else
				ehs::Draw::DrawText(pad + 7 * cw, TextY(ly, bh), br)
			ehs::Draw::SetBrush(COL_MUTED)
			Char_8 *note = ehs::Git::Note()
			UInt_64 noteX = pad + 7 * cw
			If (br[0] != 0)
				noteX = noteX + TextW(br) + 2 * cw
			Else
				noteX = noteX + 2 * cw
			ehs::Draw::DrawText(noteX, TextY(ly, bh), note)
			ly = ly + bh + 6

			UInt_64 bx = pad
			If (ehs::Git::IsRepo() == 0)
			{
				DrawGitBtn(9, bx, ly, bh)
				bx = bx + GitBtnW(9) + 6
				DrawGitBtn(1, bx, ly, bh)
				ly = ly + bh + 6
			}
			Else
			{
				bx = w - pad
				UInt_64 id = 8
				While (id >= 7)
				{
					UInt_64 bw = GitBtnW(id)
					If (bx > bw)
						bx = bx - bw
					DrawGitBtn(id, bx, ly - bh - 6, bh)
					bx = bx - 6
					If (id == 7)
						Break
					id = id - 1
				}

				bx = pad
				id = 2
				While (id <= 6)
				{
					DrawGitBtn(id, bx, ly, bh)
					bx = bx + GitBtnW(id) + 6
					++id
				}
				DrawGitBtn(1, bx, ly, bh)
				bx = bx + GitBtnW(1) + 8
			}
			If (ehs::Git::IsRepo() != 0)
			{
				UInt_64 msgX = bx
				UInt_64 msgW = 8 * cw
				If (w > msgX + pad + msgW)
					msgW = w - pad - msgX
				g_git_msg_x0 = msgX
				g_git_msg_y0 = ly
				g_git_msg_w = msgW
				g_git_msg_h = bh
				UInt_64 msgFace = COL_TAB_IDLE
				If (ehs::Git::MsgFocused() != 0)
					msgFace = COL_TAB_ACTIVE
				ehs::Draw::FillRect(msgX, ly, msgW, bh, msgFace)
				ehs::Draw::SetBrush(COL_TEXT)
				Char_8 *msg = ehs::Git::MsgText()
				If (msg[0] == 0)
				{
					If (ehs::Git::MsgFocused() == 0)
					{
						ehs::Draw::SetBrush(COL_MUTED)
						ehs::Draw::DrawText(msgX + 6, TextY(ly, bh), g_git_msgph)
					}
				}
				Else
					ehs::Draw::DrawText(msgX + 6, TextY(ly, bh), msg)
				If (ehs::Git::MsgFocused() != 0)
				{
					UInt_64 caretX = msgX + 6 + ehs::Git::MsgCur() * cw
					If (caretX < msgX + msgW - 2)
						ehs::Draw::FillRect(caretX, ly + 4, 2, bh - 8, COL_WHITE)
				}
				ly = ly + bh + 6
			}

			UInt_64 split = w / 3
			If (split < 28 * cw)
				split = 28 * cw
			If (split + 20 * cw > w)
				split = w / 2
			ehs::Draw::SetBrush(COL_MUTED)
			ehs::Draw::DrawText(pad, ly, g_git_fileslab)
			ehs::Draw::DrawText(split + 8, ly, g_git_difflab)
			ly = ly + LINE_H
			UInt_64 bot = y1 - 4
			If (bot < ly)
				bot = ly
			g_git_files_x0 = pad
			g_git_files_y0 = ly
			g_git_files_r = split
			g_git_files_b = bot
			g_git_diff_x0 = split + 8
			g_git_diff_y0 = ly
			g_git_diff_r = w - pad
			g_git_diff_b = bot
			g_git_frows = ehs::Git::FileCount()
			If (g_git_frows == 0)
				g_git_frows = 1
			g_git_drows = GitDiffRows()
			g_git_fview = 1
			If (g_git_files_b > g_git_files_y0)
				g_git_fview = (g_git_files_b - g_git_files_y0) / LINE_H
			If (g_git_fview == 0)
				g_git_fview = 1
			g_git_dview = 1
			If (g_git_diff_b > g_git_diff_y0)
				g_git_dview = (g_git_diff_b - g_git_diff_y0) / LINE_H
			If (g_git_dview == 0)
				g_git_dview = 1
			ClampGitScroll()

			ehs::Draw::VLine(split + 3, ly, bot - ly, COL_BORDER)
			ehs::Draw::SetClip(g_git_files_x0, g_git_files_y0, g_git_files_r, g_git_files_b)
			UInt_64 fi = g_git_fscroll
			UInt_64 drawn = 0
			UInt_64 fc = ehs::Git::FileCount()
			If (fc == 0)
			{
				ehs::Draw::SetBrush(COL_MUTED)
				Char_8 emptyf[] = "(no changes)"
				ehs::Draw::DrawText(g_git_files_x0, g_git_files_y0, emptyf)
			}
			While (fi < fc)
			{
				If (drawn >= g_git_fview)
					Break
				UInt_64 ry = g_git_files_y0 + drawn * LINE_H
				UInt_64 face = COL_CONSOLE
				If (ehs::Git::Selected() == fi)
					face = COL_TAB_ACTIVE
				ehs::Draw::FillRect(g_git_files_x0, ry, g_git_files_r - g_git_files_x0, LINE_H, face)
				Char_8 *xy = ehs::Git::FileXy(fi)
				ehs::Draw::SetBrush(COL_ACCENT)
				ehs::Draw::DrawText(g_git_files_x0, ry, xy)
				ehs::Draw::SetBrush(COL_TEXT)
				ehs::Draw::SetClip(g_git_files_x0 + 3 * cw, ry, g_git_files_r, ry + LINE_H)
				ehs::Draw::DrawTextHScroll(g_git_files_x0 + 3 * cw, ry, ehs::Git::FilePath(fi), 0)
				ehs::Draw::SetClip(g_git_files_x0, g_git_files_y0, g_git_files_r, g_git_files_b)
				++drawn
				++fi
			}
			ehs::Draw::ClearClip()

			ehs::Draw::SetClip(g_git_diff_x0, g_git_diff_y0, g_git_diff_r, g_git_diff_b)
			UInt_64 di = g_git_dscroll
			drawn = 0
			Char_8 line[256]
			While (di < g_git_drows)
			{
				If (drawn >= g_git_dview)
					Break
				GitDiffLine(di, line, 256)
				UInt_64 ry = g_git_diff_y0 + drawn * LINE_H
				UInt_64 ch0 = line[0]
				ch0 = ch0 & 255
				If (ch0 == 43)
					ehs::Draw::SetBrush(COL_EXIT_OK)
				Elif (ch0 == 45)
					ehs::Draw::SetBrush(COL_EXIT_BAD)
				Elif (ch0 == 64)
					ehs::Draw::SetBrush(COL_ACCENT)
				Else
					ehs::Draw::SetBrush(COL_TEXT)
				ehs::Draw::DrawTextHScroll(g_git_diff_x0, ry, line, 0)
				++drawn
				++di
			}
			ehs::Draw::ClearClip()
			Return
		}

		Void DrawDepContent(UInt_64 y0, UInt_64 y1)
		{
			UInt_64 w = ehs::Window::Width()
			UInt_64 pad = PAD
			ehs::Draw::FillRect(0, y0, w, y1 - y0, COL_CONSOLE)
			g_dep_add_x0 = 0
			g_dep_add_y0 = 0
			g_dep_add_w = 0
			g_dep_add_h = 0
			g_dep_list_x0 = 0
			g_dep_list_y0 = 0
			g_dep_list_r = 0
			g_dep_list_b = 0
			g_dep_close_x = 0
			g_dep_sb_v = 0
			g_dep_sb_h = 0
			If (ehs::Project::Loaded() == 0)
			{
				ehs::Draw::SetBrush(COL_MUTED)
				ehs::Draw::DrawText(pad, y0 + 6, g_dep_noproj)
				Return
			}

			UInt_64 ly = y0 + 4
			UInt_64 bh = LINE_H + 4
			UInt_64 addW = TextW(g_dep_add) + 16
			g_dep_add_x0 = pad
			g_dep_add_y0 = ly
			g_dep_add_w = addW
			g_dep_add_h = bh
			UInt_64 addFace = COL_BTN
			If (g_dep_add_hot != 0)
			{
				If (ehs::Window::MouseButtons() != 0)
					addFace = COL_ACCENT
				Else
					addFace = COL_DD_HOVER
			}
			ehs::Draw::FillRect(pad, ly, addW, bh, addFace)
			ehs::Draw::SetBrush(COL_WHITE)
			ehs::Draw::DrawText(pad + 8, TextY(ly, bh), g_dep_add)
			ly = ly + bh + 6

			UInt_64 nameX = pad
			UInt_64 kindX = pad + 22 * CHAR_W
			UInt_64 statusX = kindX + 16 * CHAR_W
			UInt_64 pathX = statusX + 10 * CHAR_W
			UInt_64 headerY = ly
			ly = ly + LINE_H

			UInt_64 n = ehs::Project::LibraryCount()
			g_dep_rows = n
			g_dep_max_w = DepContentMaxW()
			UInt_64 listX0 = 0
			UInt_64 listY0 = ly
			UInt_64 listR = w
			UInt_64 listB = y1
			g_dep_sb_v = 0
			g_dep_sb_h = 0
			UInt_64 pass = 0
			While (pass < 3)
			{
				UInt_64 viewW = 1
				If (listR > pad + TAB_CLOSE_W + 4)
					viewW = listR - pad - TAB_CLOSE_W - 4
				UInt_64 viewH = 1
				If (listB > listY0)
					viewH = listB - listY0
				UInt_64 nv = 0
				UInt_64 nh = 0
				If (g_dep_rows * LINE_H > viewH)
					nv = 1
				If (g_dep_max_w > viewW)
					nh = 1
				UInt_64 nextR = w
				UInt_64 nextB = y1
				If (nv != 0)
				{
					If (nextR > listX0 + SB_THICK)
						nextR = nextR - SB_THICK
				}
				If (nh != 0)
				{
					If (nextB > listY0 + SB_THICK)
						nextB = nextB - SB_THICK
				}
				If (nv == g_dep_sb_v)
				{
					If (nh == g_dep_sb_h)
					{
						If (nextR == listR)
						{
							If (nextB == listB)
								Break
						}
					}
				}
				g_dep_sb_v = nv
				g_dep_sb_h = nh
				listR = nextR
				listB = nextB
				++pass
			}
			g_dep_list_x0 = listX0
			g_dep_list_y0 = listY0
			g_dep_list_r = listR
			g_dep_list_b = listB
			UInt_64 closeX = listR - pad - TAB_CLOSE_W
			g_dep_close_x = closeX
			g_dep_view_w = 1
			If (closeX > 4)
				g_dep_view_w = closeX - 4
			g_dep_view = 1
			If (listB > listY0)
				g_dep_view = (listB - listY0) / LINE_H
			If (g_dep_view == 0)
				g_dep_view = 1
			ClampDepScroll()

			UInt_64 textR = closeX - 4
			ehs::Draw::SetBrush(COL_MUTED)
			ehs::Draw::SetClip(0, headerY, textR, headerY + LINE_H)
			ehs::Draw::DrawTextHScroll(nameX, headerY, g_dep_name, g_dep_hscroll)
			ehs::Draw::DrawTextHScroll(kindX, headerY, g_dep_kind, g_dep_hscroll)
			ehs::Draw::DrawTextHScroll(statusX, headerY, g_dep_status, g_dep_hscroll)
			ehs::Draw::DrawTextHScroll(pathX, headerY, g_dep_path, g_dep_hscroll)
			ehs::Draw::ClearClip()

			If (n == 0)
			{
				ehs::Draw::SetBrush(COL_MUTED)
				ehs::Draw::DrawText(pad, ly + 4, g_dep_empty)
			}

			ehs::Draw::SetClip(0, listY0, textR, listB)
			UInt_64 i = g_dep_scroll
			UInt_64 drawn = 0
			While (i < n)
			{
				If (drawn >= g_dep_view)
					Break
				UInt_64 ry = listY0 + drawn * LINE_H
				If (g_dep_x_hot == i)
					ehs::Draw::FillRect(0, ry, listR, LINE_H, COL_TAB_IDLE)
				Char_8 *rel = ehs::Project::LibraryRel(i)
				ehs::Draw::SetBrush(COL_TEXT)
				ehs::Draw::DrawTextHScroll(nameX, ry, DepBaseName(rel), g_dep_hscroll)
				ehs::Draw::SetBrush(COL_MUTED)
				If (ehs::Project::IsSharedLibPath(rel) != 0)
					ehs::Draw::DrawTextHScroll(kindX, ry, g_dep_shared, g_dep_hscroll)
				Else
					ehs::Draw::DrawTextHScroll(kindX, ry, g_dep_static, g_dep_hscroll)
				If (ehs::Project::Exists(ehs::Project::LibraryAbs(i)) != 0)
				{
					ehs::Draw::SetBrush(COL_EXIT_OK)
					ehs::Draw::DrawTextHScroll(statusX, ry, g_dep_found, g_dep_hscroll)
				}
				Else
				{
					ehs::Draw::SetBrush(COL_EXIT_BAD)
					ehs::Draw::DrawTextHScroll(statusX, ry, g_dep_missing, g_dep_hscroll)
				}
				ehs::Draw::SetBrush(COL_MUTED)
				ehs::Draw::DrawTextHScroll(pathX, ry, rel, g_dep_hscroll)
				ehs::Draw::ClearClip()
				UInt_64 closeCol = COL_MUTED
				If (g_dep_x_hot == i)
					closeCol = COL_CLOSE
				ehs::Draw::SetBrush(closeCol)
				ehs::Draw::DrawText(closeX + (TAB_CLOSE_W - CHAR_W) / 2, ry, g_tab_x)
				ehs::Draw::SetClip(0, listY0, textR, listB)
				++drawn
				++i
			}
			ehs::Draw::ClearClip()

			UInt_64 inset = 2
			If (g_dep_sb_v != 0)
			{
				UInt_64 trackH = 1
				If (listB > listY0)
					trackH = listB - listY0
				ehs::Draw::FillRect(listR, listY0, SB_THICK, trackH, COL_SB_TRACK)
				UInt_64 thy, thh = DepSbVertThumb(listY0, trackH)
				UInt_64 thumb = COL_SB_THUMB
				If (g_dep_sb_drag == 1)
					thumb = COL_SB_THUMB_HI
				ehs::Draw::FillRect(listR + inset, thy, SB_THICK - inset * 2, thh, thumb)
			}
			If (g_dep_sb_h != 0)
			{
				UInt_64 trackW = 1
				If (listR > listX0)
					trackW = listR - listX0
				If (g_dep_sb_v != 0)
					trackW = trackW + SB_THICK
				ehs::Draw::FillRect(listX0, listB, trackW, SB_THICK, COL_SB_TRACK)
				UInt_64 thx, thw = DepSbHorizThumb(listX0, listR - listX0)
				UInt_64 thumbH = COL_SB_THUMB
				If (g_dep_sb_drag == 2)
					thumbH = COL_SB_THUMB_HI
				ehs::Draw::FillRect(thx, listB + inset, thw, SB_THICK - inset * 2, thumbH)
			}
			If (g_dep_sb_v != 0)
			{
				If (g_dep_sb_h != 0)
					ehs::Draw::FillRect(listR, listB, SB_THICK, SB_THICK, COL_SB_CORNER)
			}
			Return
		}

		Void DrawConsole(UInt_64 y0, UInt_64 y1)
		{
			If (BottomOpen() == 0)
				Return
			UInt_64 w = ehs::Window::Width()
			UInt_64 colConsole = COL_CONSOLE
			UInt_64 colAccent = COL_ACCENT
			UInt_64 colBorder = COL_BORDER
			If (y1 <= y0)
				Return
			UInt_64 h = y1 - y0
			ehs::Draw::FillRect(0, y0, w, h, colConsole)

			/* Resize grip strip along the top edge. */
			UInt_64 gripH = CONSOLE_SPLIT_H
			If (gripH > h)
				gripH = h
			UInt_64 gripCol = colBorder
			If (g_con_drag != 0)
				gripCol = colAccent
			Elif (g_con_split_hot != 0)
				gripCol = COL_SB_THUMB_HI
			ehs::Draw::FillRect(0, y0, w, gripH, gripCol)
			UInt_64 nubW = 36
			UInt_64 nubH = 2
			If (w > nubW + 8)
			{
				UInt_64 nubX = w - nubW
				nubX = nubX / 2
				UInt_64 nubY = y0 + (gripH - nubH) / 2
				ehs::Draw::FillRect(nubX, nubY, nubW, nubH, COL_MUTED)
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
			If (g_bot_tab == 4)
			{
				If (g_deps_vis != 0)
					DrawDepContent(bodyTop, y1)
			}
			Elif (g_bot_tab == 3)
			{
				If (g_git_vis != 0)
					DrawGitContent(bodyTop, y1)
			}
			Elif (g_bot_tab == 2)
			{
				If (g_dbg_vis != 0)
					DrawDebugContent(bodyTop, y1)
			}
			Elif (g_bot_tab == 1)
			{
				If (g_bot_build != 0)
					DrawConsoleBody(bodyTop, y1, y1)
			}
			Else
			{
				If (g_bot_console != 0)
				{
					UInt_64 inputH = CONSOLE_INPUT_H
					UInt_64 bodyBot = y1 - inputH
					If (bodyBot < bodyTop)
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
			If (ehs::FindBar::IsOpen() == 0)
				Return
			UInt_64 winW = ehs::Window::Width()
			UInt_64 dbgW = DebugPanelW()
			UInt_64 x1 = winW
			If (x1 > dbgW)
				x1 = x1 - dbgW
			If (x1 <= x0)
				Return
			UInt_64 bw = x1 - x0
			UInt_64 bh = BAR_H
			UInt_64 totalH = bh
			If (ehs::FindBar::IsExpanded() != 0)
				totalH = bh + bh
			UInt_64 pad = PAD
			g_find_x0 = x0
			g_find_y0 = y
			g_find_w = bw
			g_find_h = totalH
			ehs::Draw::FillRect(x0, y, bw, totalH, COL_MENU)
			ehs::Draw::HLine(x0, y + totalH - 1, bw, COL_BORDER)
			UInt_64 labelY = TextY(y, bh)
			/* Expand / collapse arrow. */
			UInt_64 expW = bh - 4
			g_find_exp_w = expW
			g_find_exp_h = bh
			g_find_exp_x0 = x0 + 2
			g_find_exp_y0 = y
			UInt_64 expFace = COL_BTN
			If (g_find_exp_hot != 0)
			{
				If (ehs::Window::MouseButtons() != 0)
					expFace = COL_ACCENT
				Else
					expFace = COL_DD_HOVER
			}
			ehs::Draw::FillRect(g_find_exp_x0, y + 2, expW, bh - 4, expFace)
			ehs::Draw::SetBrush(COL_WHITE)
			If (ehs::FindBar::IsExpanded() != 0)
				ehs::Draw::DrawText(g_find_exp_x0 + (expW - CHAR_W) / 2, labelY, g_find_exp_open)
			Else
				ehs::Draw::DrawText(g_find_exp_x0 + (expW - CHAR_W) / 2, labelY, g_find_exp_shut)
			ehs::Draw::SetBrush(COL_MUTED)
			UInt_64 findLabX = g_find_exp_x0 + expW + pad
			ehs::Draw::DrawText(findLabX, labelY, g_find_lab)
			/* Close control on the right — hit box matches full bar cell. */
			UInt_64 closeW = TAB_CLOSE_W
			g_find_close_w = closeW
			g_find_close_h = bh
			g_find_close_x0 = x0 + bw - pad - closeW
			g_find_close_y0 = y
			UInt_64 closeFace = COL_MENU
			If (g_find_close_hot != 0)
				closeFace = COL_DD_HOVER
			ehs::Draw::FillRect(g_find_close_x0, y + 2, closeW, bh - 4, closeFace)
			UInt_64 closeCol = COL_MUTED
			If (g_find_close_hot != 0)
				closeCol = COL_CLOSE
			ehs::Draw::SetBrush(closeCol)
			ehs::Draw::DrawText(g_find_close_x0 + (closeW - CHAR_W) / 2, labelY, g_tab_x)
			/* Case-sensitive checkbox + "Aa" before close. */
			UInt_64 ckSz = bh - 10
			If (ckSz < 14)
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
			If (ehs::FindBar::CaseSensitive() == 1)
				ckFace = COL_DBG_MARK
			Elif (g_find_case_hot != 0)
				ckFace = COL_DD_HOVER
			ehs::Draw::FillRect(ckX, ckY, ckSz, ckSz, ckFace)
			ehs::Draw::HLine(ckX, ckY, ckSz, COL_MUTED)
			ehs::Draw::HLine(ckX, ckY + ckSz - 1, ckSz, COL_MUTED)
			ehs::Draw::VLine(ckX, ckY, ckSz, COL_MUTED)
			ehs::Draw::VLine(ckX + ckSz - 1, ckY, ckSz, COL_MUTED)
			If (ehs::FindBar::CaseSensitive() == 1)
				DrawCheckIcon(ckX, ckY, ckSz, ckSz, COL_BG)
			ehs::Draw::SetBrush(COL_MUTED)
			If (ehs::FindBar::CaseSensitive() == 1)
				ehs::Draw::SetBrush(COL_DBG_MARK)
			Elif (g_find_case_hot != 0)
				ehs::Draw::SetBrush(COL_TEXT)
			ehs::Draw::DrawText(ckX + ckSz + 4, labelY, g_find_case_lab)
			UInt_64 boxX = findLabX + TextW(g_find_lab) + PAD
			UInt_64 boxRight = g_find_case_x0 - PAD
			UInt_64 boxW = 0
			If (boxRight > boxX)
				boxW = boxRight - boxX
			If (boxW < 80)
				boxW = 80
			UInt_64 boxH = FONT_H + 4
			UInt_64 boxPad = bh - boxH
			boxPad = boxPad / 2
			UInt_64 boxY = y + boxPad
			g_find_in_x0 = boxX
			g_find_in_y0 = boxY
			g_find_in_w = boxW
			g_find_in_h = boxH
			ehs::Draw::FillRect(boxX, boxY, boxW, boxH, COL_INPUT)
			ehs::Draw::HLine(boxX, boxY, boxW, COL_BORDER)
			ehs::Draw::HLine(boxX, boxY + boxH - 1, boxW, COL_BORDER)
			ehs::Draw::VLine(boxX, boxY, boxH, COL_BORDER)
			ehs::Draw::VLine(boxX + boxW - 1, boxY, boxH, COL_BORDER)
			UInt_64 hintX = boxX + 8
			UInt_64 hintY = TextY(boxY, boxH)
			If (ehs::FindBar::FindFocused() != 0)
			{
				If (ehs::FindBar::HasSel() != 0)
					DrawFieldSel(hintX, hintY, ehs::FindBar::SelStart(), ehs::FindBar::SelEnd())
			}
			Char_8 *ft = ehs::FindBar::Text()
			If (ft[0] == 0)
			{
				ehs::Draw::SetBrush(COL_MUTED)
				Char_8 hint[] = "Search in file..."
				ehs::Draw::DrawText(hintX, hintY, hint)
			}
			Else
			{
				If (ehs::FindBar::FindFocused() != 0)
					ehs::Draw::SetBrush(COL_WHITE)
				Else
					ehs::Draw::SetBrush(COL_TEXT)
				ehs::Draw::DrawText(hintX, hintY, ft)
			}
			If (ehs::FindBar::FindFocused() != 0)
			{
				If (g_caret_visible != 0)
				{
					UInt_64 cx = hintX + ehs::FindBar::Cursor() * CHAR_W
					ehs::Draw::FillRect(cx, hintY, 2, FONT_H, COL_WHITE)
				}
			}
			If (ehs::FindBar::IsExpanded() == 0)
				Return
			/* —— Replace row —— */
			UInt_64 ry = y + bh
			UInt_64 rLabelY = TextY(ry, bh)
			ehs::Draw::SetBrush(COL_MUTED)
			UInt_64 replLabX = findLabX
			ehs::Draw::DrawText(replLabX, rLabelY, g_find_repl_lab)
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
			If (g_repl_next_hot != 0)
			{
				If (ehs::Window::MouseButtons() != 0)
					nextFace = COL_ACCENT
				Else
					nextFace = COL_DD_HOVER
			}
			ehs::Draw::FillRect(g_repl_next_x0, g_repl_next_y0, nextW, btnH, nextFace)
			ehs::Draw::SetBrush(COL_WHITE)
			ehs::Draw::DrawText(g_repl_next_x0 + 6, TextY(g_repl_next_y0, btnH), g_find_next_lab)
			UInt_64 allFace = COL_BTN
			If (g_repl_all_hot != 0)
			{
				If (ehs::Window::MouseButtons() != 0)
					allFace = COL_ACCENT
				Else
					allFace = COL_DD_HOVER
			}
			ehs::Draw::FillRect(g_repl_all_x0, g_repl_all_y0, allW, btnH, allFace)
			ehs::Draw::SetBrush(COL_WHITE)
			ehs::Draw::DrawText(g_repl_all_x0 + 6, TextY(g_repl_all_y0, btnH), g_find_all_lab)
			UInt_64 rBoxX = replLabX + TextW(g_find_repl_lab) + PAD
			UInt_64 rBoxRight = g_repl_next_x0 - PAD
			UInt_64 rBoxW = 0
			If (rBoxRight > rBoxX)
				rBoxW = rBoxRight - rBoxX
			If (rBoxW < 80)
				rBoxW = 80
			UInt_64 rBoxY = ry + boxPad
			g_repl_in_x0 = rBoxX
			g_repl_in_y0 = rBoxY
			g_repl_in_w = rBoxW
			g_repl_in_h = boxH
			ehs::Draw::FillRect(rBoxX, rBoxY, rBoxW, boxH, COL_INPUT)
			ehs::Draw::HLine(rBoxX, rBoxY, rBoxW, COL_BORDER)
			ehs::Draw::HLine(rBoxX, rBoxY + boxH - 1, rBoxW, COL_BORDER)
			ehs::Draw::VLine(rBoxX, rBoxY, boxH, COL_BORDER)
			ehs::Draw::VLine(rBoxX + rBoxW - 1, rBoxY, boxH, COL_BORDER)
			UInt_64 rHintX = rBoxX + 8
			UInt_64 rHintY = TextY(rBoxY, boxH)
			If (ehs::FindBar::ReplaceFocused() != 0)
			{
				If (ehs::FindBar::HasSel() != 0)
					DrawFieldSel(rHintX, rHintY, ehs::FindBar::SelStart(), ehs::FindBar::SelEnd())
			}
			Char_8 *rt = ehs::FindBar::ReplaceText()
			If (rt[0] == 0)
			{
				ehs::Draw::SetBrush(COL_MUTED)
				Char_8 rhint[] = "Replace with..."
				ehs::Draw::DrawText(rHintX, rHintY, rhint)
			}
			Else
			{
				If (ehs::FindBar::ReplaceFocused() != 0)
					ehs::Draw::SetBrush(COL_WHITE)
				Else
					ehs::Draw::SetBrush(COL_TEXT)
				ehs::Draw::DrawText(rHintX, rHintY, rt)
			}
			If (ehs::FindBar::ReplaceFocused() != 0)
			{
				If (g_caret_visible != 0)
				{
					UInt_64 rcx = rHintX + ehs::FindBar::Cursor() * CHAR_W
					ehs::Draw::FillRect(rcx, rHintY, 2, FONT_H, COL_WHITE)
				}
			}
			Return
		}

		Void DrawStatus()
		{
			UInt_64 w = ehs::Window::Width()
			UInt_64 h = ehs::Window::Height()
			UInt_64 sh = STATUS_H
			UInt_64 y = h - sh
			UInt_64 colStatus = COL_STATUS
			UInt_64 colAccent = COL_ACCENT
			UInt_64 colText = COL_TEXT
			UInt_64 pad = PAD
			UInt_64 paused = 0
			If (ehs::Debugger::IsStopped() != 0)
				paused = 1
			ehs::Draw::FillRect(0, y, w, sh, colStatus)
			If (paused != 0)
			{
				/* Gold edge + tint so a stop is obvious at a glance. */
				ehs::Draw::FillRect(0, y, w, sh, COL_DBG_LINE)
				ehs::Draw::FillRect(0, y, 4, sh, COL_DBG_MARK)
			}
			Else
				ehs::Draw::FillRect(0, y, 3, sh, colAccent)
			ehs::Draw::SetBrush(colText)
			UInt_64 msgX = pad + 4
			UInt_64 msgY = TextY(y, sh)
			UInt_64 px = msgX
			If (paused != 0)
			{
				ehs::Draw::SetBrush(COL_DBG_MARK)
				Char_8 plab[] = "Paused"
				ehs::Draw::DrawText(px, msgY, plab)
				px = px + 8 * CHAR_W
				UInt_64 sl = 0
				If (ehs::Debugger::LocOk() != 0)
					sl = ehs::Debugger::LocLine()
				If (sl == 0)
				{
					If (ehs::Debugger::StopOn() != 0)
						sl = ehs::Debugger::StopLine()
				}
				If (sl != 0)
				{
					Char_8 at[] = "at line "
					ehs::Draw::SetBrush(COL_TEXT)
					ehs::Draw::DrawText(px, msgY, at)
					px = px + 9 * CHAR_W
					Char_8 sn[4]
					sn[0] = 48 + ((sl / 100) % 10)
					sn[1] = 48 + ((sl / 10) % 10)
					sn[2] = 48 + (sl % 10)
					sn[3] = 0
					ehs::Draw::SetBrush(COL_DBG_MARK)
					ehs::Draw::DrawText(px, msgY, sn)
					px = px + 5 * CHAR_W
				}
				ehs::Draw::SetBrush(COL_ACCENT)
				ehs::Draw::DrawText(px, msgY, ehs::Debugger::Msg())
				px = px + 22 * CHAR_W
				ehs::Draw::SetBrush(colText)
			}
			Elif (g_tab_count != 0)
			{
				UInt_64 ln = ehs::Buffer::CursorLine()
				UInt_64 col = ehs::Buffer::ColAt(ehs::Buffer::Cursor())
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
				ehs::Draw::DrawText(msgX, msgY, msg)
				px = msgX + 18 * CHAR_W
				If (ehs::Debugger::Pid() != 0)
				{
					ehs::Draw::SetBrush(COL_ACCENT)
					ehs::Draw::DrawText(px, msgY, ehs::Debugger::Msg())
					px = px + 28 * CHAR_W
					ehs::Draw::SetBrush(colText)
				}
			}
			Char_8 *path = ehs::Buffer::Path()
			If (path[0] != 0)
				ehs::Draw::DrawText(px, msgY, path)
			Return
		}

		Void HandleInput()
		{
			UpdateHover()

			/* Mouse wheel — console / watch / stack / breakpoints, else editor. */
			UInt_64 wDown = ehs::Window::TakeWheelDown()
			UInt_64 wUp = ehs::Window::TakeWheelUp()
			If (wDown != 0 || wUp != 0)
			{
				UInt_64 wheelX = ehs::Window::MouseX()
				UInt_64 wheelY = ehs::Window::MouseY()
				If (HitExplorerPane(wheelX, wheelY) != 0 || HitExplorerScrollbar(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_ex_scroll
					If (wDown != 0)
						g_ex_scroll = g_ex_scroll + wDown
					If (wUp != 0)
					{
						If (g_ex_scroll > wUp)
							g_ex_scroll = g_ex_scroll - wUp
						Else
							g_ex_scroll = 0
					}
					ClampExScroll()
					If (g_ex_scroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (HitDepList(wheelX, wheelY) != 0 || HitDepScrollbar(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_dep_scroll
					If (wDown != 0)
						g_dep_scroll = g_dep_scroll + wDown
					If (wUp != 0)
					{
						If (g_dep_scroll > wUp)
							g_dep_scroll = g_dep_scroll - wUp
						Else
							g_dep_scroll = 0
					}
					ClampDepScroll()
					If (g_dep_scroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (HitGitFilesPane(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_git_fscroll
					If (wDown != 0)
						g_git_fscroll = g_git_fscroll + wDown
					If (wUp != 0)
					{
						If (g_git_fscroll > wUp)
							g_git_fscroll = g_git_fscroll - wUp
						Else
							g_git_fscroll = 0
					}
					ClampGitScroll()
					If (g_git_fscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (HitGitDiff(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_git_dscroll
					If (wDown != 0)
						g_git_dscroll = g_git_dscroll + wDown
					If (wUp != 0)
					{
						If (g_git_dscroll > wUp)
							g_git_dscroll = g_git_dscroll - wUp
						Else
							g_git_dscroll = 0
					}
					ClampGitScroll()
					If (g_git_dscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (HitConList(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_con_vscroll
					If (wDown != 0)
						g_con_vscroll = g_con_vscroll + wDown
					If (wUp != 0)
					{
						If (g_con_vscroll > wUp)
							g_con_vscroll = g_con_vscroll - wUp
						Else
							g_con_vscroll = 0
					}
					ClampConScroll()
					ConUpdateFollow()
					If (g_con_vscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (HitWatchList(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_watch_vscroll
					If (wDown != 0)
						g_watch_vscroll = g_watch_vscroll + wDown
					If (wUp != 0)
					{
						If (g_watch_vscroll > wUp)
							g_watch_vscroll = g_watch_vscroll - wUp
						Else
							g_watch_vscroll = 0
					}
					ClampWatchScroll()
					If (g_watch_vscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (HitStackList(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_stack_vscroll
					If (wDown != 0)
						g_stack_vscroll = g_stack_vscroll + wDown
					If (wUp != 0)
					{
						If (g_stack_vscroll > wUp)
							g_stack_vscroll = g_stack_vscroll - wUp
						Else
							g_stack_vscroll = 0
					}
					ClampStackScroll()
					If (g_stack_vscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (HitBpList(wheelX, wheelY) != 0)
				{
					UInt_64 prev = g_bp_vscroll
					If (wDown != 0)
						g_bp_vscroll = g_bp_vscroll + wDown
					If (wUp != 0)
					{
						If (g_bp_vscroll > wUp)
							g_bp_vscroll = g_bp_vscroll - wUp
						Else
							g_bp_vscroll = 0
					}
					ClampBpScroll()
					If (g_bp_vscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (g_tab_count != 0)
				{
					If (wheelY >= g_ed_y0)
					{
						If (wheelY < g_ed_y1)
						{
							If (wheelX >= g_ed_x0)
							{
								ehs::Buffer::ScrollBy(wDown, wUp)
								ehs::Window::MarkDirty()
							}
						}
					}
				}
			}

			/* Left / right wheel tilt — scroll the horizontal bar under the pointer. */
			UInt_64 wRight = ehs::Window::TakeWheelRight()
			UInt_64 wLeft = ehs::Window::TakeWheelLeft()
			If (wRight != 0 || wLeft != 0)
			{
				UInt_64 wheelX = ehs::Window::MouseX()
				UInt_64 wheelY = ehs::Window::MouseY()
				UInt_64 hPix = 0
				If (wRight != 0)
					hPix = wRight * CHAR_W
				UInt_64 hPixL = 0
				If (wLeft != 0)
					hPixL = wLeft * CHAR_W
				UInt_64 onEx = 0
				If (HitExplorerPane(wheelX, wheelY) != 0)
					onEx = 1
				Elif (HitExplorerScrollbar(wheelX, wheelY) == 2)
					onEx = 1
				UInt_64 onDep = 0
				If (HitDepList(wheelX, wheelY) != 0)
					onDep = 1
				Elif (HitDepScrollbar(wheelX, wheelY) == 2)
					onDep = 1
				UInt_64 onCon = 0
				If (HitConList(wheelX, wheelY) != 0)
					onCon = 1
				Elif (HitConScrollbar(wheelX, wheelY) == 2)
					onCon = 1
				UInt_64 onWatch = 0
				If (HitWatchList(wheelX, wheelY) != 0)
					onWatch = 1
				Elif (HitWatchScrollbar(wheelX, wheelY) == 2)
					onWatch = 1
				UInt_64 onStack = 0
				If (HitStackList(wheelX, wheelY) != 0)
					onStack = 1
				Elif (HitStackScrollbar(wheelX, wheelY) == 2)
					onStack = 1
				UInt_64 onBp = 0
				If (HitBpList(wheelX, wheelY) != 0)
					onBp = 1
				Elif (HitBpScrollbar(wheelX, wheelY) == 2)
					onBp = 1
				If (onEx != 0)
				{
					UInt_64 prev = g_ex_hscroll
					If (hPix != 0)
						g_ex_hscroll = g_ex_hscroll + hPix
					If (hPixL != 0)
					{
						If (g_ex_hscroll > hPixL)
							g_ex_hscroll = g_ex_hscroll - hPixL
						Else
							g_ex_hscroll = 0
					}
					ClampExScroll()
					If (g_ex_hscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (onDep != 0)
				{
					UInt_64 prev = g_dep_hscroll
					If (hPix != 0)
						g_dep_hscroll = g_dep_hscroll + hPix
					If (hPixL != 0)
					{
						If (g_dep_hscroll > hPixL)
							g_dep_hscroll = g_dep_hscroll - hPixL
						Else
							g_dep_hscroll = 0
					}
					ClampDepScroll()
					If (g_dep_hscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (onCon != 0)
				{
					UInt_64 prev = g_con_hscroll
					If (hPix != 0)
						g_con_hscroll = g_con_hscroll + hPix
					If (hPixL != 0)
					{
						If (g_con_hscroll > hPixL)
							g_con_hscroll = g_con_hscroll - hPixL
						Else
							g_con_hscroll = 0
					}
					ClampConScroll()
					If (g_con_hscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (onWatch != 0)
				{
					UInt_64 prev = g_watch_hscroll
					If (hPix != 0)
						g_watch_hscroll = g_watch_hscroll + hPix
					If (hPixL != 0)
					{
						If (g_watch_hscroll > hPixL)
							g_watch_hscroll = g_watch_hscroll - hPixL
						Else
							g_watch_hscroll = 0
					}
					ClampWatchScroll()
					If (g_watch_hscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (onStack != 0)
				{
					UInt_64 prev = g_stack_hscroll
					If (hPix != 0)
						g_stack_hscroll = g_stack_hscroll + hPix
					If (hPixL != 0)
					{
						If (g_stack_hscroll > hPixL)
							g_stack_hscroll = g_stack_hscroll - hPixL
						Else
							g_stack_hscroll = 0
					}
					ClampStackScroll()
					If (g_stack_hscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (onBp != 0)
				{
					UInt_64 prev = g_bp_hscroll
					If (hPix != 0)
						g_bp_hscroll = g_bp_hscroll + hPix
					If (hPixL != 0)
					{
						If (g_bp_hscroll > hPixL)
							g_bp_hscroll = g_bp_hscroll - hPixL
						Else
							g_bp_hscroll = 0
					}
					ClampBpScroll()
					If (g_bp_hscroll != prev)
						ehs::Window::MarkDirty()
				}
				Elif (g_tab_count != 0)
				{
					If (wheelY >= g_ed_y0)
					{
						If (wheelY < g_ed_y1)
						{
							If (wheelX >= g_ed_x0)
							{
								ehs::Buffer::ScrollHBy(wRight, wLeft)
								ehs::Window::MarkDirty()
							}
						}
					}
				}
			}

			/* Consume pending key — do not map 1..8 to tabs while typing in the editor
			   (that reloaded from disk and erased unsaved buffer contents). */
			ehs::Window::TakeKey()

			UInt_64 dbl = ehs::Window::TakeDoubleClick()
			UInt_64 click = ehs::Window::TakeClick()
			UInt_64 rclick = ehs::Window::TakeRightClick()
			If (click == 0)
			{
				If (dbl == 0)
				{
					If (rclick == 0)
						Return
				}
			}
			If (g_eat_ov_dbl != 0)
			{
				g_eat_ov_dbl = 0
				If (dbl != 0)
					Return
			}
			If (click != 0)
			{
				If (OverlayOpen() != 0)
					g_eat_ov_dbl = 1
			}
			UInt_64 mx = ehs::Window::MouseX()
			UInt_64 my = ehs::Window::MouseY()
			UInt_64 menuH = MENU_H
			UInt_64 tabH = TAB_H
			UInt_64 hit = HitButtonAt(mx, my)

			If (rclick != 0)
			{
				HandleRightClick(mx, my)
				Return
			}

			/* File / toolbar overlays sit above the explorer. Consume those
			   clicks later so a menu item over a file row can run. */
			If (OverlayOpen() == 0)
			{
			/* Explorer splitter wins over row / "+" hits. */
			If (HitExplorerSplit(mx, my) != 0)
			{
				If (click != 0)
				{
					g_ex_drag = 1
					g_ex_drag_mx = mx
					g_ex_drag_w = ExplorerWidth()
					g_sb_drag = 0
					g_con_drag = 0
					ehs::Window::SetCursorKind(18)
					ehs::Window::MarkDirty()
				}
				Return
			}
			/* Explorer scrollbars — thumb drag and track page. */
			UInt_64 exSb = HitExplorerScrollbar(mx, my)
			If (exSb == 1)
			{
				If (click != 0)
				{
					UInt_64 trackY0 = g_ex_list_y
					UInt_64 trackH = 1
					If (g_ex_list_bot > g_ex_list_y)
						trackH = g_ex_list_bot - g_ex_list_y
					UInt_64 thy, thh = ExSbVertThumb(trackY0, trackH)
					If (my < thy)
					{
						If (g_ex_scroll > g_ex_view)
							g_ex_scroll = g_ex_scroll - g_ex_view
						Else
							g_ex_scroll = 0
						ClampExScroll()
						ehs::Window::MarkDirty()
						Return
					}
					If (my >= thy + thh)
					{
						g_ex_scroll = g_ex_scroll + g_ex_view
						ClampExScroll()
						ehs::Window::MarkDirty()
						Return
					}
					g_ex_sb_grab = my - thy
					g_ex_sb_drag = 1
					g_dep_sb_drag = 0
					g_watch_sb_drag = 0
					g_stack_sb_drag = 0
					g_bp_sb_drag = 0
					g_con_sb_drag = 0
					g_sb_drag = 0
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ehs::Window::MarkDirty()
					Return
				}
				Return
			}
			If (exSb == 2)
			{
				If (click != 0)
				{
					UInt_64 trackX0 = 0
					UInt_64 trackW = 1
					If (g_ex_list_r > 0)
						trackW = g_ex_list_r
					UInt_64 thx, thw = ExSbHorizThumb(trackX0, trackW)
					If (mx < thx)
					{
						If (g_ex_hscroll > g_ex_view_w)
							g_ex_hscroll = g_ex_hscroll - g_ex_view_w
						Else
							g_ex_hscroll = 0
						ClampExScroll()
						ehs::Window::MarkDirty()
						Return
					}
					If (mx >= thx + thw)
					{
						g_ex_hscroll = g_ex_hscroll + g_ex_view_w
						ClampExScroll()
						ehs::Window::MarkDirty()
						Return
					}
					g_ex_sb_grab = mx - thx
					g_ex_sb_drag = 2
					g_dep_sb_drag = 0
					g_watch_sb_drag = 0
					g_stack_sb_drag = 0
					g_bp_sb_drag = 0
					g_con_sb_drag = 0
					g_sb_drag = 0
					g_sb_drag_mx = mx
					g_sb_drag_my = my
					ehs::Window::MarkDirty()
					Return
				}
				Return
			}
			/* Explorer folder+ — new directory in root or folder. */
			UInt_64 exFolder = HitExplorerAddFolder(mx, my)
			If (exFolder != DD_NONE)
			{
				If (click != 0)
				{
					ExplorerAddFolder(exFolder)
					Return
				}
				Return
			}
			/* Explorer "+" — new file in root or folder. */
			UInt_64 exAdd = HitExplorerAdd(mx, my)
			If (exAdd != DD_NONE)
			{
				If (click != 0)
				{
					ExplorerAddFile(exAdd)
					Return
				}
				Return
			}
			/* Explorer: single-click selects; double-click opens a file tab. */
			UInt_64 exRow = HitExplorerRow(mx, my)
			If (exRow != DD_NONE)
			{
				If (dbl != 0)
				{
					OpenExplorerEntry(exRow)
					Return
				}
				If (click != 0)
				{
					g_ex_sel = exRow
					ehs::Window::MarkDirty()
					Return
				}
			}
			Elif (click != 0)
			{
				/* Click outside explorer — drop sticky select; follow active tab. */
				If (my >= MENU_H)
				{
					If (g_ex_sel != DD_NONE)
					{
						SyncExplorerSel()
						ehs::Window::MarkDirty()
					}
				}
			}
			}
			/* Breakpoints list: double-click opens file at the BP line. */
			If (dbl != 0)
			{
				UInt_64 bpHit = HitDebugBtn(mx, my)
				If (bpHit >= 100)
				{
					If (bpHit < 200)
					{
						GotoBreakpointAt(bpHit - 100)
						Return
					}
				}
			}
			/* Remaining UI uses click; dbl alone is done after explorer/BP. */
			If (click == 0)
				Return

			/* Find bar — expand, close, case, replace actions, or focus fields. */
			If (click != 0)
			{
				If (HitFindClose(mx, my) != 0)
				{
					ehs::FindBar::Close()
					ehs::Window::MarkDirty()
					Return
				}
				If (HitFindExpand(mx, my) != 0)
				{
					ehs::FindBar::ToggleExpand()
					ehs::Window::MarkDirty()
					Return
				}
				If (HitFindCase(mx, my) != 0)
				{
					ehs::FindBar::ToggleCase()
					ehs::Window::MarkDirty()
					Return
				}
				If (HitReplaceNext(mx, my) != 0)
				{
					DoReplaceNext()
					Return
				}
				If (HitReplaceAll(mx, my) != 0)
				{
					DoReplaceAll()
					Return
				}
				If (HitReplaceInput(mx, my) != 0)
				{
					ehs::WatchBar::Blur()
					ehs::WatchSizeBar::Blur()
					ehs::FindBar::FocusReplace()
					UInt_64 rpos = FieldPosAt(2, mx)
					If (ehs::Xkb::ShiftDown() != 0)
						ehs::FindBar::ExtendTo(rpos)
					Else
						ehs::FindBar::SetCursor(rpos)
					g_field_drag = 2
					g_ed_sel_drag = 0
					ehs::Window::MarkDirty()
					Return
				}
				If (HitFindInput(mx, my) != 0)
				{
					ehs::WatchBar::Blur()
					ehs::WatchSizeBar::Blur()
					ehs::FindBar::Focus()
					UInt_64 fpos = FieldPosAt(1, mx)
					If (ehs::Xkb::ShiftDown() != 0)
						ehs::FindBar::ExtendTo(fpos)
					Else
						ehs::FindBar::SetCursor(fpos)
					g_field_drag = 1
					g_ed_sel_drag = 0
					ehs::Window::MarkDirty()
					Return
				}
				If (HitFindBar(mx, my) != 0)
				{
					ehs::WatchBar::Blur()
					ehs::WatchSizeBar::Blur()
					ehs::FindBar::Focus()
					ehs::Window::MarkDirty()
					Return
				}
			}

			/* Bottom panel Console / Build / Debugger / Git / Dependencies tabs. */
			If (click != 0)
			{
				If (HitDepAdd(mx, my) != 0)
				{
					AddProjectLibrary()
					ehs::Window::MarkDirty()
					Return
				}
				UInt_64 depRm = HitDepRowX(mx, my)
				If (depRm != DD_NONE)
				{
					RemoveDepAt(depRm)
					Return
				}
				If (HitGitBtn(mx, my) != 0)
				{
					ehs::FindBar::Blur()
					ehs::WatchBar::Blur()
					ehs::WatchSizeBar::Blur()
					ehs::Git::BlurMsg()
					RunGitBtn(HitGitBtn(mx, my))
					ehs::Window::MarkDirty()
					Return
				}
				If (HitGitMsg(mx, my) != 0)
				{
					ehs::FindBar::Blur()
					ehs::WatchBar::Blur()
					ehs::WatchSizeBar::Blur()
					ehs::Git::FocusMsg()
					ehs::Window::MarkDirty()
					Return
				}
				UInt_64 gitFile = HitGitFiles(mx, my)
				If (gitFile != DD_NONE)
				{
					ehs::Git::BlurMsg()
					ehs::Git::Select(gitFile)
					g_git_dscroll = 0
					ehs::Window::MarkDirty()
					Return
				}
				If (HitConClear(mx, my) != 0)
				{
					If (g_bot_tab == 1)
						ehs::Build::ClearBuild()
					Else
						ehs::Build::ClearConsole()
					ConClearSel()
					ehs::Window::MarkDirty()
					Return
				}
				UInt_64 botClose = HitBotTabClose(mx, my)
				If (botClose != DD_NONE)
				{
					If (botClose == 0)
						CloseConsolePanel()
					Elif (botClose == 1)
						CloseBuildPanel()
					Elif (botClose == 2)
						CloseDebugPanel()
					Elif (botClose == 3)
						CloseGitPanel()
					Else
						CloseDepsPanel()
					ehs::Window::MarkDirty()
					Return
				}
				UInt_64 botTab = HitBotTab(mx, my)
				If (botTab != DD_NONE)
				{
					If (g_bot_tab != botTab)
					{
						g_bot_tab = botTab
						If (botTab == 3)
						{
							If (g_console_h < 280)
								SetConsoleH(280)
							EnsureGitReady()
						}
						Else
							ehs::Git::BlurMsg()
						PersistProjectSession()
					}
					Elif (botTab == 3)
						EnsureGitReady()
					BeginBotDrag(botTab, mx)
					ehs::Window::MarkDirty()
					Return
				}
			}

			/* Dependencies scrollbars. */
			UInt_64 dSb = HitDepScrollbar(mx, my)
			If (dSb == 1)
			{
				UInt_64 trackY0 = g_dep_list_y0
				UInt_64 trackH = 1
				If (g_dep_list_b > g_dep_list_y0)
					trackH = g_dep_list_b - g_dep_list_y0
				UInt_64 thy, thh = DepSbVertThumb(trackY0, trackH)
				If (my < thy)
				{
					If (g_dep_scroll > g_dep_view)
						g_dep_scroll = g_dep_scroll - g_dep_view
					Else
						g_dep_scroll = 0
					ClampDepScroll()
					ehs::Window::MarkDirty()
					Return
				}
				If (my >= thy + thh)
				{
					g_dep_scroll = g_dep_scroll + g_dep_view
					ClampDepScroll()
					ehs::Window::MarkDirty()
					Return
				}
				g_dep_sb_grab = my - thy
				g_dep_sb_drag = 1
				g_ex_sb_drag = 0
				g_watch_sb_drag = 0
				g_stack_sb_drag = 0
				g_bp_sb_drag = 0
				g_con_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				ehs::Window::MarkDirty()
				Return
			}
			If (dSb == 2)
			{
				UInt_64 trackX0 = g_dep_list_x0
				UInt_64 trackW = 1
				If (g_dep_list_r > g_dep_list_x0)
					trackW = g_dep_list_r - g_dep_list_x0
				UInt_64 thx, thw = DepSbHorizThumb(trackX0, trackW)
				If (mx < thx)
				{
					If (g_dep_hscroll > g_dep_view_w)
						g_dep_hscroll = g_dep_hscroll - g_dep_view_w
					Else
						g_dep_hscroll = 0
					ClampDepScroll()
					ehs::Window::MarkDirty()
					Return
				}
				If (mx >= thx + thw)
				{
					g_dep_hscroll = g_dep_hscroll + g_dep_view_w
					ClampDepScroll()
					ehs::Window::MarkDirty()
					Return
				}
				g_dep_sb_grab = mx - thx
				g_dep_sb_drag = 2
				g_ex_sb_drag = 0
				g_watch_sb_drag = 0
				g_stack_sb_drag = 0
				g_bp_sb_drag = 0
				g_con_sb_drag = 0
				g_sb_drag = 0
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				ehs::Window::MarkDirty()
				Return
			}

			/* Watch / stack / breakpoints / console scrollbars. */
			UInt_64 wSb = HitWatchScrollbar(mx, my)
			If (wSb == 1)
			{
				UInt_64 trackY0 = g_watch_list_y0
				UInt_64 trackH = 1
				If (g_watch_list_b > g_watch_list_y0)
					trackH = g_watch_list_b - g_watch_list_y0
				UInt_64 thy, thh = WatchSbVertThumb(trackY0, trackH)
				If (my < thy)
				{
					If (g_watch_vscroll > g_watch_view_rows)
						g_watch_vscroll = g_watch_vscroll - g_watch_view_rows
					Else
						g_watch_vscroll = 0
					ClampWatchScroll()
					ehs::Window::MarkDirty()
					Return
				}
				If (my >= thy + thh)
				{
					g_watch_vscroll = g_watch_vscroll + g_watch_view_rows
					ClampWatchScroll()
					ehs::Window::MarkDirty()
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
				ehs::Window::MarkDirty()
				Return
			}
			If (wSb == 2)
			{
				UInt_64 trackX0 = g_watch_list_x0
				UInt_64 trackW = 1
				If (g_watch_list_r > g_watch_list_x0)
					trackW = g_watch_list_r - g_watch_list_x0
				UInt_64 thx, thw = WatchSbHorizThumb(trackX0, trackW)
				If (mx < thx)
				{
					If (g_watch_hscroll > g_watch_view_w)
						g_watch_hscroll = g_watch_hscroll - g_watch_view_w
					Else
						g_watch_hscroll = 0
					ClampWatchScroll()
					ehs::Window::MarkDirty()
					Return
				}
				If (mx >= thx + thw)
				{
					g_watch_hscroll = g_watch_hscroll + g_watch_view_w
					ClampWatchScroll()
					ehs::Window::MarkDirty()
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
				ehs::Window::MarkDirty()
				Return
			}
			UInt_64 sSb = HitStackScrollbar(mx, my)
			If (sSb == 1)
			{
				UInt_64 trackY0 = g_stack_list_y0
				UInt_64 trackH = 1
				If (g_stack_list_b > g_stack_list_y0)
					trackH = g_stack_list_b - g_stack_list_y0
				UInt_64 thy, thh = StackSbVertThumb(trackY0, trackH)
				If (my < thy)
				{
					If (g_stack_vscroll > g_stack_view_rows)
						g_stack_vscroll = g_stack_vscroll - g_stack_view_rows
					Else
						g_stack_vscroll = 0
					ClampStackScroll()
					ehs::Window::MarkDirty()
					Return
				}
				If (my >= thy + thh)
				{
					g_stack_vscroll = g_stack_vscroll + g_stack_view_rows
					ClampStackScroll()
					ehs::Window::MarkDirty()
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
				ehs::Window::MarkDirty()
				Return
			}
			If (sSb == 2)
			{
				UInt_64 trackX0 = g_stack_list_x0
				UInt_64 trackW = 1
				If (g_stack_list_r > g_stack_list_x0)
					trackW = g_stack_list_r - g_stack_list_x0
				UInt_64 thx, thw = StackSbHorizThumb(trackX0, trackW)
				If (mx < thx)
				{
					If (g_stack_hscroll > g_stack_view_w)
						g_stack_hscroll = g_stack_hscroll - g_stack_view_w
					Else
						g_stack_hscroll = 0
					ClampStackScroll()
					ehs::Window::MarkDirty()
					Return
				}
				If (mx >= thx + thw)
				{
					g_stack_hscroll = g_stack_hscroll + g_stack_view_w
					ClampStackScroll()
					ehs::Window::MarkDirty()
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
				ehs::Window::MarkDirty()
				Return
			}
			UInt_64 bSb = HitBpScrollbar(mx, my)
			If (bSb == 1)
			{
				UInt_64 trackY0 = g_bp_list_y0
				UInt_64 trackH = 1
				If (g_bp_list_b > g_bp_list_y0)
					trackH = g_bp_list_b - g_bp_list_y0
				UInt_64 thy, thh = BpSbVertThumb(trackY0, trackH)
				If (my < thy)
				{
					If (g_bp_vscroll > g_bp_view_rows)
						g_bp_vscroll = g_bp_vscroll - g_bp_view_rows
					Else
						g_bp_vscroll = 0
					ClampBpScroll()
					ehs::Window::MarkDirty()
					Return
				}
				If (my >= thy + thh)
				{
					g_bp_vscroll = g_bp_vscroll + g_bp_view_rows
					ClampBpScroll()
					ehs::Window::MarkDirty()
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
				ehs::Window::MarkDirty()
				Return
			}
			If (bSb == 2)
			{
				UInt_64 trackX0 = g_bp_list_x0
				UInt_64 trackW = 1
				If (g_bp_list_r > g_bp_list_x0)
					trackW = g_bp_list_r - g_bp_list_x0
				UInt_64 thx, thw = BpSbHorizThumb(trackX0, trackW)
				If (mx < thx)
				{
					If (g_bp_hscroll > g_bp_view_w)
						g_bp_hscroll = g_bp_hscroll - g_bp_view_w
					Else
						g_bp_hscroll = 0
					ClampBpScroll()
					ehs::Window::MarkDirty()
					Return
				}
				If (mx >= thx + thw)
				{
					g_bp_hscroll = g_bp_hscroll + g_bp_view_w
					ClampBpScroll()
					ehs::Window::MarkDirty()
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
				ehs::Window::MarkDirty()
				Return
			}
			UInt_64 cSb = HitConScrollbar(mx, my)
			If (cSb == 1)
			{
				UInt_64 trackY0 = g_con_list_y0
				UInt_64 trackH = 1
				If (g_con_list_b > g_con_list_y0)
					trackH = g_con_list_b - g_con_list_y0
				UInt_64 thy, thh = ConSbVertThumb(trackY0, trackH)
				If (my < thy)
				{
					If (g_con_vscroll > g_con_view_rows)
						g_con_vscroll = g_con_vscroll - g_con_view_rows
					Else
						g_con_vscroll = 0
					ClampConScroll()
					ConUpdateFollow()
					ehs::Window::MarkDirty()
					Return
				}
				If (my >= thy + thh)
				{
					g_con_vscroll = g_con_vscroll + g_con_view_rows
					ClampConScroll()
					ConUpdateFollow()
					ehs::Window::MarkDirty()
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
				ehs::Window::MarkDirty()
				Return
			}
			If (cSb == 2)
			{
				UInt_64 trackX0 = g_con_list_x0
				UInt_64 trackW = 1
				If (g_con_list_r > g_con_list_x0)
					trackW = g_con_list_r - g_con_list_x0
				UInt_64 thx, thw = ConSbHorizThumb(trackX0, trackW)
				If (mx < thx)
				{
					If (g_con_hscroll > g_con_view_w)
						g_con_hscroll = g_con_hscroll - g_con_view_w
					Else
						g_con_hscroll = 0
					ClampConScroll()
					ehs::Window::MarkDirty()
					Return
				}
				If (mx >= thx + thw)
				{
					g_con_hscroll = g_con_hscroll + g_con_view_w
					ClampConScroll()
					ehs::Window::MarkDirty()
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
				ehs::Window::MarkDirty()
				Return
			}

			If (g_bot_tab <= 1)
			{
				If (HitConList(mx, my) != 0)
				{
					ConBeginSel(mx, my, dbl)
					Return
				}
			}

			/* Watch type picker before debug-row hits (dropdown may overlap the list). */
			UInt_64 wtyItem = HitWatchTypeDdItem(mx, my)
			If (wtyItem != DD_NONE)
			{
				UInt_64 tyId = ehs::Debugger::WatchViewDdTyAt(g_watch_ty_wi, wtyItem)
				ehs::Debugger::WatchViewSetType(g_watch_ty_wi, tyId)
				g_watch_ty_dd = 0
				g_dd_hot = DD_NONE
				ehs::Window::MarkDirty()
				Return
			}
			If (g_watch_ty_dd != 0)
			{
				g_watch_ty_dd = 0
				g_dd_hot = DD_NONE
				ehs::Window::MarkDirty()
				Return
			}

			/* Debug panel action buttons / breakpoint rows. */
			UInt_64 dbgBtn = HitDebugBtn(mx, my)
			If (dbgBtn != 0)
			{
				If (dbgBtn == 502)
				{
					If (g_watch_regs == 1)
						g_watch_regs = 0
					Else
						g_watch_regs = 1
					ehs::Window::MarkDirty()
					Return
				}
				If (dbgBtn == 500)
				{
					ehs::FindBar::Blur()
					ehs::WatchSizeBar::Blur()
					If (ehs::WatchBar::Len() != 0)
					{
						If (ehs::Debugger::WatchAddByName(ehs::WatchBar::Text()) == 0)
							ehs::WatchBar::Clear()
					}
					ehs::WatchBar::Focus()
					ehs::Window::MarkDirty()
					Return
				}
				If (dbgBtn == 501)
				{
					ehs::FindBar::Blur()
					ehs::WatchSizeBar::Blur()
					ehs::WatchBar::Focus()
					UInt_64 wpos = FieldPosAt(3, mx)
					If (ehs::Xkb::ShiftDown() != 0)
						ehs::WatchBar::ExtendTo(wpos)
					Else
						ehs::WatchBar::SetCursor(wpos)
					g_field_drag = 3
					g_ed_sel_drag = 0
					ehs::Window::MarkDirty()
					Return
				}
				If (dbgBtn >= 300)
				{
					UInt_64 row = dbgBtn - 300
					UInt_64 wi = ehs::Debugger::WatchViewLocal(row)
					If (ehs::Debugger::WatchViewCanExpand(row) != 0)
					{
						If (HitWatchNameCol(mx, my) != DD_NONE)
						{
							ehs::Debugger::WatchViewToggle(row)
							ehs::Window::MarkDirty()
							Return
						}
					}
					/* Type column opens the display-type picker, including members. */
					UInt_64 tyHit = HitWatchTypeCol(mx, my)
					If (tyHit != DD_NONE)
					{
						g_watch_ty_wi = tyHit
						g_watch_ty_dd = 1
						g_watch_ty_x = mx
						g_watch_ty_y = my
						g_menu = 0
						g_tb_dd = 0
						g_dd_hot = DD_NONE
						If (g_dbg_hit >= 300)
						{
							If (g_dbg_hit < 500)
								g_dbg_hit = 0
						}
						ehs::Window::MarkDirty()
						Return
					}
					UInt_64 szHit = HitWatchSizeCol(mx, my)
					If (szHit != DD_NONE)
					{
						ehs::FindBar::Blur()
						ehs::WatchBar::Blur()
						ehs::WatchSizeBar::SetText(ehs::Debugger::WatchViewSizeText(szHit))
						ehs::WatchSizeBar::Focus(szHit)
						UInt_64 spos = 0
						UInt_64 sizeOrigin = g_watch_list_x0 + WatchSizeColX()
						UInt_64 contentX = mx + g_watch_hscroll
						If (contentX > sizeOrigin + 2 + CHAR_W)
							spos = (contentX - (sizeOrigin + 2 + CHAR_W)) / CHAR_W
						ehs::WatchSizeBar::SetCursor(spos)
						ehs::Window::MarkDirty()
						Return
					}
					If (ehs::Debugger::WatchViewDepth(row) != 0)
					{
						ehs::Window::MarkDirty()
						Return
					}
					/* Click near trailing x removes a manually added watch. */
					UInt_64 nearX = 0
					If (mx + 3 * CHAR_W >= g_dbg_watch_x0 + g_dbg_watch_w)
						nearX = 1
					If (ehs::Debugger::LocalIsManual(wi) != 0)
					{
						If (nearX != 0)
						{
							ehs::Debugger::WatchRemove(wi)
							ehs::Window::MarkDirty()
							Return
						}
					}
					ehs::Window::MarkDirty()
					Return
				}
				If (dbgBtn >= 200)
				{
					ehs::Debugger::SelectFrame(dbgBtn - 200)
					ehs::Window::MarkDirty()
					Return
				}
				If (dbgBtn >= 100)
				{
					/* Single-click: hover only; navigation is double-click. */
					ehs::Window::MarkDirty()
					Return
				}
				Elif (dbgBtn == 1)
				{
					If (ehs::Debugger::Cont() == 0)
						WaitDebuggerStop()
				}
				Elif (dbgBtn == 2)
					ehs::Debugger::StepInto()
				Elif (dbgBtn == 3)
					ehs::Debugger::StepOver()
				Elif (dbgBtn == 4)
					ehs::Debugger::Pause()
				Elif (dbgBtn == 6)
				{
					ehs::Debugger::ClearAllBreakpoints()
					PersistProjectSession()
				}
				SyncDebugLocation()
				ehs::Window::MarkDirty()
				Return
			}

			/* Menu / toolbar dropdowns before resize or window-move. */
			UInt_64 tbItem = HitTbDdItem(mx, my)
			If (tbItem != DD_NONE)
			{
				If (g_tb_dd == 1)
				{
					ehs::Build::SetArchAt(tbItem)
					PersistProjectSession()
				}
				Elif (g_tb_dd == 2)
				{
					ehs::Build::SetTargetAt(tbItem)
					PersistProjectSession()
				}
				Elif (g_tb_dd == 3)
				{
					/* Launch mode only — primary button launches. */
					g_run_mode = tbItem
					PersistProjectSession()
					g_tb_dd = 0
					g_dd_hot = DD_NONE
					g_status_kind = 0
					ehs::Window::MarkDirty()
					Return
				}
				Elif (g_tb_dd == 4)
				{
					ehs::Build::SetModeAt(tbItem)
					PersistProjectSession()
				}
				Elif (g_tb_dd == 5)
				{
					ehs::Build::SetKindAt(tbItem)
					PersistProjectSession()
				}
				Elif (g_tb_dd == 6)
				{
					ehs::Build::SetGuiAt(tbItem)
					PersistProjectSession()
				}
				g_tb_dd = 0
				g_dd_hot = DD_NONE
				g_status_kind = 0
				ehs::Window::MarkDirty()
				Return
			}
			UInt_64 menuItem = HitMenuItem(mx, my)
			If (menuItem != DD_NONE)
			{
				RunMenuItem(g_menu, menuItem)
				Return
			}
			UInt_64 menuHit = HitMenuLabel(mx, my)
			If (menuHit != 0)
			{
				ToggleMenu(menuHit)
				Return
			}
			If (hit == 4)
			{
				ToggleTbDd(1)
				Return
			}
			If (hit == 5)
			{
				ToggleTbDd(2)
				Return
			}
			If (hit == 9)
			{
				ToggleTbDd(4)
				Return
			}
			If (hit == 18)
			{
				ToggleTbDd(5)
				Return
			}
			If (hit == 19)
			{
				ToggleTbDd(6)
				Return
			}
			If (hit == 6)
			{
				g_tb_dd = 0
				g_menu = 0
				g_status_kind = 1
				DoCompile()
				ehs::Window::MarkDirty()
				Return
			}
			If (hit == 7)
			{
				g_tb_dd = 0
				g_menu = 0
				DoLaunch()
				ehs::Window::MarkDirty()
				Return
			}
			If (hit == 8)
			{
				If (LaunchActive() == 0)
					ToggleTbDd(3)
				Return
			}
			If (hit >= 10)
			{
				UInt_64 tabHit = hit - 10
				If (tabHit < g_tab_count)
				{
					CloseMenu()
					If (HitTabClose(mx, my, tabHit) != 0)
						CloseTab(tabHit)
					Else
					{
						ActivateTab(tabHit)
						BeginTabDrag(tabHit, mx)
					}
					Return
				}
			}
			If (g_ctx != 0)
			{
				UInt_64 ctxItem = HitCtxItem(mx, my)
				If (ctxItem != DD_NONE)
					RunCtxItem(ctxItem)
				Else
					CloseMenu()
				Return
			}
			If (g_menu != 0 || g_tb_dd != 0 || g_watch_ty_dd != 0)
			{
				CloseMenu()
				Return
			}

			If (hit == 1)
			{
				ehs::Window::Minimize()
				Return
			}
			If (hit == 2)
			{
				ehs::Window::ToggleMaximize()
				Return
			}
			If (hit == 3)
			{
				ehs::Window::RequestClose()
				Return
			}

			/* Console vertical splitter — drag to resize the panel. */
			If (HitConsoleSplit(mx, my) != 0)
			{
				g_con_drag = 1
				g_con_drag_my = my
				g_con_drag_h = ConsoleH()
				g_sb_drag = 0
				g_ex_drag = 0
				ehs::Window::SetCursorKind(11)
				ehs::Window::MarkDirty()
				Return
			}

			/* Editor scrollbars — match native: page on track, drag only on thumb. */
			UInt_64 sbHit = HitScrollbar(mx, my)
			If (sbHit == 1)
			{
				UInt_64 trackY0 = g_ed_y0
				UInt_64 trackH = 1
				If (g_ed_text_b > g_ed_y0)
					trackH = g_ed_text_b - g_ed_y0
				UInt_64 thy, thh = SbVertThumb(trackY0, trackH)
				If (my < thy)
				{
					ehs::Buffer::ScrollBy(0, ehs::Buffer::ViewLines())
					ehs::Window::MarkDirty()
					Return
				}
				If (my >= thy + thh)
				{
					ehs::Buffer::ScrollBy(ehs::Buffer::ViewLines(), 0)
					ehs::Window::MarkDirty()
					Return
				}
				g_sb_grab = my - thy
				g_ed_sel_drag = 0
				g_sb_drag = 1
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				ehs::Window::MarkDirty()
				Return
			}
			If (sbHit == 2)
			{
				UInt_64 trackX0 = g_ed_x0
				UInt_64 trackW = 1
				If (g_ed_text_r > g_ed_x0)
					trackW = g_ed_text_r - g_ed_x0
				UInt_64 thx, thw = SbHorizThumb(trackX0, trackW)
				If (mx < thx)
				{
					ehs::Buffer::ScrollHBy(0, ehs::Buffer::ViewCols())
					ehs::Window::MarkDirty()
					Return
				}
				If (mx >= thx + thw)
				{
					ehs::Buffer::ScrollHBy(ehs::Buffer::ViewCols(), 0)
					ehs::Window::MarkDirty()
					Return
				}
				g_sb_grab = mx - thx
				g_ed_sel_drag = 0
				g_sb_drag = 2
				g_sb_drag_mx = mx
				g_sb_drag_my = my
				ehs::Window::MarkDirty()
				Return
			}

			/* Interactive edge resize (xdg_toplevel.resize). */
			UInt_64 edge = HitResizeEdge(mx, my)
			If (edge != 0)
			{
				ehs::Window::RequestResize(edge)
				Return
			}

			/* Drag empty menu bar (left of caption buttons) to move the window. */
			UInt_64 chromeX = WinBtnMinX()
			If (my < menuH)
			{
				If (mx < chromeX)
				{
					ehs::Window::RequestMove()
					Return
				}
			}

			UInt_64 tabTop = menuH
			UInt_64 tabBot = menuH + tabH
			If (my >= tabTop && my < tabBot)
			{
				UInt_64 closeAt = HitTabCloseAt(mx, my)
				If (closeAt != DD_NONE)
				{
					CloseTab(closeAt)
					Return
				}
				UInt_64 i = 0
				While (i < g_tab_count)
				{
					UInt_64 x0 = TabXAt(i)
					UInt_64 tw = TabWAt(i)
					If (mx >= x0)
					{
						If (mx < x0 + tw)
						{
							ActivateTab(i)
							BeginTabDrag(i, mx)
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
			If (bpLine != 0)
			{
				Char_8 *bpPath = ehs::Buffer::Path()
				If (bpPath[0] != 0)
				{
					ehs::Breakpoints::Toggle(bpPath, bpLine)
					ehs::Debugger::SyncBreakpoints()
					PersistProjectSession()
					ehs::Window::MarkDirty()
					Return
				}
			}

			/* Click in editor text (not gutter scrollbars). */
			If (g_tab_count != 0)
			{
				If (mx >= g_ed_text_x)
				{
					If (mx < g_ed_text_r)
					{
						If (my >= g_ed_text_y)
						{
							If (my < g_ed_text_b)
							{
								ehs::FindBar::Blur()
								ehs::WatchBar::Blur()
								ehs::WatchSizeBar::Blur()
								ehs::Git::BlurMsg()
								ConBlur()
								UInt_64 pos = EditorPosAt(mx, my)
								If (dbl != 0)
								{
									pos = EditorCharAt(mx, my)
									ehs::Buffer::SelectBlob(pos)
									g_ed_sel_drag = 0
								}
								Else
								{
									If (ehs::Xkb::ShiftDown() != 0)
										ehs::Buffer::ExtendTo(pos)
									Else
										ehs::Buffer::SetCursor(pos)
									g_ed_sel_drag = 1
								}
								ehs::Window::MarkDirty()
								Return
							}
						}
					}
				}
			}

			ehs::FindBar::Blur()
			ehs::WatchBar::Blur()
			ehs::WatchSizeBar::Blur()
			ehs::Git::BlurMsg()
			ConBlur()
			Return
		}

		Void RenderChrome()
		{
			UInt_64 ready = g_ui_ready
			If (ready == 0)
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
			DrawCtxMenu()
			Return
		}

		Void Render()
		{
			UInt_64 ready = g_ui_ready
			If (ready == 0)
				Return
			UInt_64 h = ehs::Window::Height()
			UInt_64 colBg = COL_BG
			ehs::Draw::Clear(colBg)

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
