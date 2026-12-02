/*
 * sakura-alttab.c — Native C Alt+Tab Live Window Thumbnail Switcher
 * Captures live XComposite window images, renders frosted Midnight Sakura cards,
 * and integrates seamlessly with both keyboard Alt+Tab and winpad-gestures.
 */
#define WNCK_I_KNOW_THIS_IS_UNSTABLE
#include <gtk/gtk.h>
#include <gdk/gdkx.h>
#include <libwnck/libwnck.h>
#include <X11/Xlib.h>
#include <X11/keysym.h>
#include <X11/extensions/Xcomposite.h>
#include <cairo.h>
#include <cairo-xlib.h>
#include <signal.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>

#define MAX_ITEMS 24
#define CARD_W 232
#define CARD_H 178
#define THUMB_W 212
#define THUMB_H 122
#define PAD_X 18
#define PAD_Y 16
#define GAP 12
#define MAX_COLS 5

typedef struct {
    WnckWindow *win;
    cairo_surface_t *thumb;
    GdkPixbuf *icon;
    char title[128];
    int ws_num;
    gboolean minimized;
} AltItem;

static AltItem items[MAX_ITEMS];
static int item_count = 0;
static int sel_idx = 0;
static gboolean is_shown = FALSE;
static GtkWidget *g_win = NULL;
static guint g_poll_id = 0;

static Display *g_dpy = NULL;
static Window g_root = None;
static KeyCode kc_tab = 0, kc_ltab = 0, kc_alt_l = 0, kc_alt_r = 0;
static KeyCode kc_esc = 0, kc_left = 0, kc_right = 0, kc_enter = 0;
static gboolean xcomp_ok = FALSE;
static gboolean grab_failed = FALSE;

static int grab_err_handler(Display *d, XErrorEvent *e) {
    (void)d;
    if (e->error_code == BadAccess) grab_failed = TRUE;
    return 0;
}

static Window find_toplevel_xid(Display *dpy, Window w) {
    Window root = DefaultRootWindow(dpy), parent = None, *children = NULL;
    unsigned int n = 0;
    Window cur = w;
    while (cur != None && cur != root) {
        if (!XQueryTree(dpy, cur, &root, &parent, &children, &n))
            break;
        if (children) XFree(children);
        if (parent == root) return cur;
        cur = parent;
    }
    return w;
}

static cairo_surface_t *capture_thumb(WnckWindow *win) {
    if (!xcomp_ok || wnck_window_is_minimized(win)) return NULL;
    GdkDisplay *gd = gdk_display_get_default();
    Window top = find_toplevel_xid(g_dpy, (Window)wnck_window_get_xid(win));
    if (top == None) return NULL;

    gdk_x11_display_error_trap_push(gd);
    XWindowAttributes attr;
    memset(&attr, 0, sizeof(attr));
    if (!XGetWindowAttributes(g_dpy, top, &attr) || attr.map_state != IsViewable || attr.width < 16 || attr.height < 16) {
        gdk_x11_display_error_trap_pop_ignored(gd);
        return NULL;
    }

    Pixmap pm = XCompositeNameWindowPixmap(g_dpy, top);
    if (pm == None) {
        gdk_x11_display_error_trap_pop_ignored(gd);
        return NULL;
    }

    cairo_surface_t *src = cairo_xlib_surface_create(g_dpy, pm, attr.visual, attr.width, attr.height);
    if (cairo_surface_status(src) != CAIRO_STATUS_SUCCESS) {
        cairo_surface_destroy(src);
        XFreePixmap(g_dpy, pm);
        gdk_x11_display_error_trap_pop_ignored(gd);
        return NULL;
    }

    cairo_surface_t *dst = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, THUMB_W, THUMB_H);
    cairo_t *cr = cairo_create(dst);
    cairo_set_source_rgb(cr, 0.08, 0.045, 0.11);
    cairo_paint(cr);

    double sx = (double)THUMB_W / (double)attr.width;
    double sy = (double)THUMB_H / (double)attr.height;
    double sc = sx < sy ? sx : sy;
    double dw = attr.width * sc;
    double dh = attr.height * sc;
    cairo_translate(cr, (THUMB_W - dw) * 0.5, (THUMB_H - dh) * 0.5);
    cairo_scale(cr, sc, sc);
    cairo_set_source_surface(cr, src, 0.0, 0.0);
    cairo_pattern_set_filter(cairo_get_source(cr), CAIRO_FILTER_FAST);
    cairo_paint(cr);

    cairo_destroy(cr);
    cairo_surface_destroy(src);
    XFreePixmap(g_dpy, pm);
    if (gdk_x11_display_error_trap_pop(gd) != 0) {
        cairo_surface_destroy(dst);
        return NULL;
    }
    return dst;
}

static void free_items(void) {
    for (int i = 0; i < item_count; i++) {
        if (items[i].thumb) cairo_surface_destroy(items[i].thumb);
        if (items[i].icon) g_object_unref(items[i].icon);
    }
    item_count = 0;
}

static gboolean is_cyclable_window(WnckWindow *w, WnckWorkspace *active_ws) {
    if (!w || wnck_window_is_skip_tasklist(w)) return FALSE;
    WnckWindowType wt = wnck_window_get_window_type(w);
    if (wt == WNCK_WINDOW_DESKTOP || wt == WNCK_WINDOW_DOCK || wt == WNCK_WINDOW_SPLASHSCREEN) return FALSE;
    const char *cls = wnck_window_get_class_group_name(w);
    if (cls && (strcmp(cls, "Sakura-alttab") == 0 || strcmp(cls, "Sakura-petals") == 0 ||
                strcmp(cls, "Sakura-hud") == 0 || strcmp(cls, "Sakura-hub") == 0 ||
                strcmp(cls, "Winpad-taskview") == 0))
        return FALSE;
    if (active_ws && !wnck_window_is_pinned(w)) {
        WnckWorkspace *ws = wnck_window_get_workspace(w);
        if (ws && ws != active_ws) return FALSE;
    }
    return TRUE;
}

static void add_alt_item(WnckWindow *w) {
    if (item_count >= MAX_ITEMS) return;
    AltItem *it = &items[item_count++];
    memset(it, 0, sizeof(*it));
    it->win = w;
    it->minimized = wnck_window_is_minimized(w);
    const char *nm = wnck_window_get_name(w);
    snprintf(it->title, sizeof(it->title), "%s", nm ? nm : "Window");
    WnckWorkspace *ws = wnck_window_get_workspace(w);
    it->ws_num = ws ? wnck_workspace_get_number(ws) + 1 : 0;

    GdkPixbuf *ic = wnck_window_get_icon(w);
    if (ic) {
        g_object_ref(ic);
        it->icon = ic;
    }
    it->thumb = capture_thumb(w);
}

static void collect_windows(void) {
    free_items();
    WnckScreen *scr = wnck_screen_get_default();
    wnck_screen_force_update(scr);
    GList *stacked = wnck_screen_get_windows_stacked(scr);
    if (!stacked) return;
    WnckWorkspace *active_ws = wnck_screen_get_active_workspace(scr);

    /* Put currently active window at leftmost index 0, then remaining MRU left-to-right */
    WnckWindow *act = wnck_screen_get_active_window(scr);
    if (act && is_cyclable_window(act, active_ws)) {
        add_alt_item(act);
    }

    for (GList *l = g_list_last(stacked); l && item_count < MAX_ITEMS; l = l->prev) {
        WnckWindow *w = WNCK_WINDOW(l->data);
        if (w == act || !is_cyclable_window(w, active_ws)) continue;
        add_alt_item(w);
    }
}

static gboolean is_key_down(KeyCode kc) {
    if (!kc || !g_dpy) return FALSE;
    char keys[32];
    XQueryKeymap(g_dpy, keys);
    return (keys[kc >> 3] & (1 << (kc & 7))) != 0;
}

static void close_switcher(gboolean activate) {
    if (!is_shown) return;
    is_shown = FALSE;
    if (g_poll_id) {
        g_source_remove(g_poll_id);
        g_poll_id = 0;
    }
    XUngrabKeyboard(g_dpy, CurrentTime);
    XFlush(g_dpy);
    gtk_widget_hide(g_win);

    if (activate && sel_idx >= 0 && sel_idx < item_count && items[sel_idx].win) {
        WnckWindow *w = items[sel_idx].win;
        WnckWorkspace *ws = wnck_window_get_workspace(w);
        guint32 ts = (guint32)gdk_x11_get_server_time(gtk_widget_get_window(g_win));
        if (ws) wnck_workspace_activate(ws, ts);
        if (wnck_window_is_minimized(w)) wnck_window_unminimize(w, ts);
        wnck_window_activate(w, ts);
    }
    free_items();
}

static volatile sig_atomic_t g_demo_req = 0;
static void on_sigusr1(int sig) { (void)sig; g_demo_req = 1; }
static gboolean on_demo_check(gpointer data) {
    (void)data;
    if (g_demo_req) {
        g_demo_req = 0;
        if (!is_shown) {
            collect_windows();
            if (item_count > 0) {
                sel_idx = item_count > 1 ? 1 : 0;
                int cols = item_count < MAX_COLS ? item_count : MAX_COLS;
                int rows = (item_count + MAX_COLS - 1) / MAX_COLS;
                int win_w = PAD_X * 2 + cols * CARD_W + (cols - 1) * GAP;
                int win_h = PAD_Y * 2 + rows * CARD_H + (rows - 1) * GAP + 26;
                gtk_widget_set_size_request(g_win, win_w, win_h);
                gtk_window_resize(GTK_WINDOW(g_win), win_w, win_h);
                GdkDisplay *disp = gdk_display_get_default();
                GdkMonitor *mon = gdk_display_get_monitor(disp, 0);
                GdkRectangle g;
                gdk_monitor_get_geometry(mon, &g);
                gtk_window_move(GTK_WINDOW(g_win), g.x + (g.width - win_w) / 2, g.y + (g.height - win_h) / 2);
                is_shown = TRUE;
                gtk_widget_show_all(g_win);
                gtk_widget_queue_draw(g_win);
            }
        } else {
            is_shown = FALSE;
            gtk_widget_hide(g_win);
            free_items();
        }
    }
    return G_SOURCE_CONTINUE;
}
static gboolean on_alt_poll(gpointer data) {
    (void)data;
    if (!is_shown) return G_SOURCE_REMOVE;
    if (!is_key_down(kc_alt_l) && !is_key_down(kc_alt_r)) {
        close_switcher(TRUE);
        return G_SOURCE_REMOVE;
    }
    return G_SOURCE_CONTINUE;
}

static void show_switcher(gboolean reverse) {
    /* Grab keyboard BEFORE thumbnail capture so rapid 3-finger Shift+Tab / Alt release is never lost */
    XGrabKeyboard(g_dpy, g_root, True, GrabModeAsync, GrabModeAsync, CurrentTime);
    XFlush(g_dpy);

    collect_windows();
    if (item_count == 0) {
        XUngrabKeyboard(g_dpy, CurrentTime);
        XFlush(g_dpy);
        return;
    }

    if (item_count == 1) sel_idx = 0;
    else sel_idx = reverse ? (item_count - 1) : 1;

    int cols = item_count < MAX_COLS ? item_count : MAX_COLS;
    int rows = (item_count + MAX_COLS - 1) / MAX_COLS;
    int win_w = PAD_X * 2 + cols * CARD_W + (cols - 1) * GAP;
    int win_h = PAD_Y * 2 + rows * CARD_H + (rows - 1) * GAP + 26;

    gtk_widget_set_size_request(g_win, win_w, win_h);
    gtk_window_resize(GTK_WINDOW(g_win), win_w, win_h);

    /* Center on active pointer monitor */
    GdkDisplay *disp = gdk_display_get_default();
    GdkSeat *seat = gdk_display_get_default_seat(disp);
    GdkDevice *ptr = gdk_seat_get_pointer(seat);
    int px = 0, py = 0;
    gdk_device_get_position(ptr, NULL, &px, &py);
    GdkMonitor *mon = gdk_display_get_monitor_at_point(disp, px, py);
    GdkRectangle g;
    gdk_monitor_get_geometry(mon, &g);
    gtk_window_move(GTK_WINDOW(g_win), g.x + (g.width - win_w) / 2, g.y + (g.height - win_h) / 2);

    is_shown = TRUE;
    gtk_widget_show_all(g_win);
    gtk_window_present(GTK_WINDOW(g_win));
    gtk_widget_queue_draw(g_win);

    if (g_poll_id) g_source_remove(g_poll_id);
    g_poll_id = g_timeout_add(20, on_alt_poll, NULL);
}

static void rounded_rect(cairo_t *cr, double x, double y, double w, double h, double r) {
    cairo_new_sub_path(cr);
    cairo_arc(cr, x + w - r, y + r, r, -M_PI / 2.0, 0.0);
    cairo_arc(cr, x + w - r, y + h - r, r, 0.0, M_PI / 2.0);
    cairo_arc(cr, x + r, y + h - r, r, M_PI / 2.0, M_PI);
    cairo_arc(cr, x + r, y + r, r, M_PI, 3.0 * M_PI / 2.0);
    cairo_close_path(cr);
}

static gboolean on_draw(GtkWidget *w, cairo_t *cr, gpointer data) {
    (void)data;
    GtkAllocation alloc;
    gtk_widget_get_allocation(w, &alloc);

    cairo_set_operator(cr, CAIRO_OPERATOR_CLEAR);
    cairo_paint(cr);
    cairo_set_operator(cr, CAIRO_OPERATOR_OVER);

    /* Frosted midnight plum background */
    rounded_rect(cr, 1, 1, alloc.width - 2, alloc.height - 2, 16.0);
    cairo_set_source_rgba(cr, 0.051, 0.035, 0.067, 0.94);
    cairo_fill_preserve(cr);
    cairo_set_source_rgba(cr, 1.0, 1.0, 1.0, 0.085);
    cairo_set_line_width(cr, 1.0);
    cairo_stroke(cr);

    /* Header text */
    PangoLayout *hdr = pango_cairo_create_layout(cr);
    PangoFontDescription *hfd = pango_font_description_from_string("Poppins SemiBold 9");
    pango_layout_set_font_description(hdr, hfd);
    pango_layout_set_text(hdr, "Switch Window  ·  Tab / Shift+Tab / Click", -1);
    cairo_set_source_rgba(cr, 0.72, 0.66, 0.76, 0.90);
    cairo_move_to(cr, PAD_X + 2, 10);
    pango_cairo_show_layout(cr, hdr);
    pango_font_description_free(hfd);
    g_object_unref(hdr);

    int cols = item_count < MAX_COLS ? item_count : MAX_COLS;
    for (int i = 0; i < item_count; i++) {
        int r = i / cols;
        int c = i % cols;
        double cx = PAD_X + c * (CARD_W + GAP);
        double cy = PAD_Y + 24 + r * (CARD_H + GAP);
        gboolean active = (i == sel_idx);

        /* Card frame */
        rounded_rect(cr, cx, cy, CARD_W, CARD_H, 12.0);
        if (active) {
            cairo_set_source_rgba(cr, 0.135, 0.082, 0.165, 0.96);
            cairo_fill_preserve(cr);
            cairo_set_source_rgba(cr, 1.0, 0.52, 0.72, 0.92);
            cairo_set_line_width(cr, 1.8);
            cairo_stroke(cr);

            /* Top active indicator bar */
            rounded_rect(cr, cx + (CARD_W - 44.0) * 0.5, cy - 0.5, 44.0, 2.8, 1.4);
            cairo_set_source_rgba(cr, 1.0, 0.52, 0.72, 0.98);
            cairo_fill(cr);
        } else {
            cairo_set_source_rgba(cr, 0.082, 0.059, 0.110, 0.92);
            cairo_fill_preserve(cr);
            cairo_set_source_rgba(cr, 1.0, 1.0, 1.0, 0.08);
            cairo_set_line_width(cr, 1.0);
            cairo_stroke(cr);
        }

        /* Live Thumbnail Preview */
        double tx = cx + 10.0;
        double ty = cy + 10.0;
        cairo_save(cr);
        rounded_rect(cr, tx, ty, THUMB_W, THUMB_H, 9.0);
        cairo_clip(cr);
        if (items[i].thumb) {
            cairo_set_source_surface(cr, items[i].thumb, tx, ty);
            cairo_paint(cr);
        } else {
            cairo_set_source_rgba(cr, 0.09, 0.05, 0.12, 0.95);
            cairo_paint(cr);
            if (items[i].icon) {
                GdkPixbuf *big = gdk_pixbuf_scale_simple(items[i].icon, 48, 48, GDK_INTERP_BILINEAR);
                GdkPixbuf *use = big ? big : items[i].icon;
                gdk_cairo_set_source_pixbuf(cr, use, tx + (THUMB_W - gdk_pixbuf_get_width(use)) * 0.5,
                                            ty + (THUMB_H - gdk_pixbuf_get_height(use)) * 0.5);
                cairo_paint(cr);
                if (big) g_object_unref(big);
            }
        }
        cairo_restore(cr);

        /* Small App Icon + Title */
        double iy = cy + THUMB_H + 20.0;
        if (items[i].icon) {
            GdkPixbuf *sm = gdk_pixbuf_scale_simple(items[i].icon, 20, 20, GDK_INTERP_BILINEAR);
            GdkPixbuf *use = sm ? sm : items[i].icon;
            gdk_cairo_set_source_pixbuf(cr, use, cx + 12, iy);
            cairo_paint(cr);
            if (sm) g_object_unref(sm);
        }

        PangoLayout *tl = pango_cairo_create_layout(cr);
        PangoFontDescription *tfd = pango_font_description_from_string("Poppins SemiBold 9.5");
        pango_layout_set_font_description(tl, tfd);
        pango_layout_set_text(tl, items[i].title, -1);
        pango_layout_set_width(tl, (CARD_W - 48) * PANGO_SCALE);
        pango_layout_set_ellipsize(tl, PANGO_ELLIPSIZE_END);
        cairo_set_source_rgba(cr, 1.0, active ? 0.96 : 0.85, active ? 0.98 : 0.92, active ? 0.98 : 0.85);
        cairo_move_to(cr, cx + 38, iy + 2);
        pango_cairo_show_layout(cr, tl);
        pango_font_description_free(tfd);
        g_object_unref(tl);
    }

    return FALSE;
}

static gboolean on_button_press(GtkWidget *w, GdkEventButton *ev, gpointer data) {
    (void)w; (void)data;
    if (!is_shown) return FALSE;
    int cols = item_count < MAX_COLS ? item_count : MAX_COLS;
    for (int i = 0; i < item_count; i++) {
        int r = i / cols;
        int c = i % cols;
        double cx = PAD_X + c * (CARD_W + GAP);
        double cy = PAD_Y + 24 + r * (CARD_H + GAP);
        if (ev->x >= cx && ev->x <= cx + CARD_W && ev->y >= cy && ev->y <= cy + CARD_H) {
            sel_idx = i;
            close_switcher(TRUE);
            return TRUE;
        }
    }
    close_switcher(FALSE);
    return TRUE;
}

static GdkFilterReturn on_x11_event(GdkXEvent *gxev, GdkEvent *gev, gpointer data) {
    (void)gev; (void)data;
    XEvent *ev = (XEvent *)gxev;
    if (ev->type == KeyPress) {
        KeyCode kc = ev->xkey.keycode;
        gboolean alt = (ev->xkey.state & Mod1Mask) != 0;
        gboolean shift = (ev->xkey.state & ShiftMask) != 0;
        /* In multi-layout keymaps (e.g. us,th), XK_ISO_Left_Tab shares kc_tab's keycode! */
        gboolean is_ltab = (kc_ltab != 0 && kc_ltab != kc_tab && kc == kc_ltab);

        if (!is_shown) {
            if (alt && (kc == kc_tab || is_ltab)) {
                show_switcher(shift || is_ltab);
                return GDK_FILTER_REMOVE;
            }
        } else {
            if (kc == kc_esc) {
                close_switcher(FALSE);
                return GDK_FILTER_REMOVE;
            }
            if (kc == kc_enter) {
                close_switcher(TRUE);
                return GDK_FILTER_REMOVE;
            }
            if (kc == kc_left) {
                if (sel_idx > 0) sel_idx--;
                gtk_widget_queue_draw(g_win);
                return GDK_FILTER_REMOVE;
            }
            if (kc == kc_right) {
                if (sel_idx + 1 < item_count) sel_idx++;
                gtk_widget_queue_draw(g_win);
                return GDK_FILTER_REMOVE;
            }
            if (kc == kc_tab || is_ltab) {
                gboolean rev = shift || is_ltab;
                sel_idx = (sel_idx + (rev ? -1 : 1) + item_count) % item_count;
                gtk_widget_queue_draw(g_win);
                return GDK_FILTER_REMOVE;
            }
        }
    } else if (ev->type == KeyRelease && is_shown) {
        KeyCode kc = ev->xkey.keycode;
        if (kc == kc_alt_l || kc == kc_alt_r) {
            if (!is_key_down(kc_alt_l) && !is_key_down(kc_alt_r)) {
                close_switcher(TRUE);
            }
            return GDK_FILTER_REMOVE;
        }
    }
    return GDK_FILTER_CONTINUE;
}

int main(int argc, char **argv) {
    gtk_init(&argc, &argv);

    GdkDisplay *gd = gdk_display_get_default();
    g_dpy = GDK_DISPLAY_XDISPLAY(gd);
    g_root = DefaultRootWindow(g_dpy);

    int cev = 0, cerr = 0;
    xcomp_ok = XCompositeQueryExtension(g_dpy, &cev, &cerr);

    kc_tab = XKeysymToKeycode(g_dpy, XK_Tab);
    kc_ltab = XKeysymToKeycode(g_dpy, XK_ISO_Left_Tab);
    kc_alt_l = XKeysymToKeycode(g_dpy, XK_Alt_L);
    kc_alt_r = XKeysymToKeycode(g_dpy, XK_Alt_R);
    kc_esc = XKeysymToKeycode(g_dpy, XK_Escape);
    kc_left = XKeysymToKeycode(g_dpy, XK_Left);
    kc_right = XKeysymToKeycode(g_dpy, XK_Right);
    kc_enter = XKeysymToKeycode(g_dpy, XK_Return);

    XErrorHandler prev = XSetErrorHandler(grab_err_handler);
    unsigned int masks[4] = {0, LockMask, Mod2Mask, LockMask | Mod2Mask};
    for (int i = 0; i < 4; i++) {
        if (kc_tab) {
            XGrabKey(g_dpy, kc_tab, Mod1Mask | masks[i], g_root, True, GrabModeAsync, GrabModeAsync);
            XGrabKey(g_dpy, kc_tab, Mod1Mask | ShiftMask | masks[i], g_root, True, GrabModeAsync, GrabModeAsync);
        }
        if (kc_ltab && kc_ltab != kc_tab) {
            XGrabKey(g_dpy, kc_ltab, Mod1Mask | ShiftMask | masks[i], g_root, True, GrabModeAsync, GrabModeAsync);
        }
    }
    XSync(g_dpy, False);
    XSetErrorHandler(prev);
    if (grab_failed) {
        g_warning("sakura-alttab: could not grab Alt+Tab (check xfwm4 shortcuts)");
    }

    g_win = gtk_window_new(GTK_WINDOW_POPUP);
    gtk_window_set_title(GTK_WINDOW(g_win), "Sakura AltTab");
    gtk_window_set_wmclass(GTK_WINDOW(g_win), "sakura-alttab", "Sakura-alttab");
    gtk_window_set_decorated(GTK_WINDOW(g_win), FALSE);
    gtk_window_set_skip_taskbar_hint(GTK_WINDOW(g_win), TRUE);
    gtk_window_set_keep_above(GTK_WINDOW(g_win), TRUE);
    gtk_widget_set_app_paintable(g_win, TRUE);

    GdkVisual *vis = gdk_screen_get_rgba_visual(gdk_display_get_default_screen(gd));
    if (vis) gtk_widget_set_visual(g_win, vis);

    gtk_widget_add_events(g_win, GDK_BUTTON_PRESS_MASK);
    g_signal_connect(g_win, "draw", G_CALLBACK(on_draw), NULL);
    g_signal_connect(g_win, "button-press-event", G_CALLBACK(on_button_press), NULL);

    signal(SIGUSR1, on_sigusr1);
    g_timeout_add(60, on_demo_check, NULL);
    gdk_window_add_filter(NULL, on_x11_event, NULL);
    gtk_main();
    return 0;
}
