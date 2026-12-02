/*
 * sakura-petals.c — Per-monitor click-through falling cherry blossoms & sparkles.
 * Features subtle petal shading, independent multi-monitor windows,
 * and automatic pause when a fullscreen window is active.
 */
#include <gtk/gtk.h>
#include <gdk/gdkx.h>
#include <cairo.h>
#include <X11/Xlib.h>
#include <X11/Xatom.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define PETALS_PER_MON 24
#define SPARKLES_PER_MON 12
#define TARGET_FPS 24
#define MAX_MONITORS 6

typedef struct {
    double x, y, prev_x, prev_y;
    double vx, vy;
    double size;
    double angle, spin;
    double flutter_phase, flutter_speed;
    double alpha;
    int color_idx;
} Petal;

typedef struct {
    double x, y, prev_x, prev_y;
    double vx, vy;
    double radius;
    double phase, speed;
    double base_alpha;
} Sparkle;

typedef struct {
    GtkWidget *win;
    int w, h;
    Petal petals[PETALS_PER_MON];
    Sparkle sparkles[SPARKLES_PER_MON];
} MonOverlay;

static MonOverlay mons[MAX_MONITORS];
static int n_mons = 0;
static double global_t = 0.0;
static gboolean paused_fullscreen = FALSE;
static Atom atom_active_win = None;
static Atom atom_wm_state = None;
static Atom atom_fullscreen = None;

static const double PALETTE[4][6] = {
    /* tip rgb, base rgb */
    {1.00, 0.78, 0.89,  0.96, 0.36, 0.63}, /* vivid sakura */
    {1.00, 0.86, 0.94,  0.98, 0.56, 0.78}, /* soft blossom */
    {0.99, 0.84, 0.96,  0.88, 0.54, 0.82}, /* rose orchid */
    {0.91, 0.82, 1.00,  0.68, 0.48, 0.94}  /* twilight lavender */
};

static double randf(double lo, double hi) {
    return lo + ((double)rand() / (double)RAND_MAX) * (hi - lo);
}

static gboolean check_active_fullscreen(void) {
    GdkDisplay *gdisp = gdk_display_get_default();
    Display *dpy = GDK_DISPLAY_XDISPLAY(gdisp);
    if (!dpy) return FALSE;
    if (atom_active_win == None) {
        atom_active_win = XInternAtom(dpy, "_NET_ACTIVE_WINDOW", True);
        atom_wm_state = XInternAtom(dpy, "_NET_WM_STATE", True);
        atom_fullscreen = XInternAtom(dpy, "_NET_WM_STATE_FULLSCREEN", True);
    }
    if (!atom_active_win || !atom_wm_state || !atom_fullscreen) return FALSE;

    Window root = DefaultRootWindow(dpy);
    Atom type;
    int fmt;
    unsigned long nitems, bytes;
    unsigned char *data = NULL;
    if (XGetWindowProperty(dpy, root, atom_active_win, 0, 1, False, XA_WINDOW,
                           &type, &fmt, &nitems, &bytes, &data) != Success || !data) {
        return FALSE;
    }
    Window active = *(Window *)data;
    XFree(data);
    if (!active) return FALSE;

    data = NULL;
    gboolean is_fs = FALSE;
    if (XGetWindowProperty(dpy, active, atom_wm_state, 0, 16, False, XA_ATOM,
                           &type, &fmt, &nitems, &bytes, &data) == Success && data) {
        Atom *states = (Atom *)data;
        for (unsigned long i = 0; i < nitems; i++) {
            if (states[i] == atom_fullscreen) {
                is_fs = TRUE;
                break;
            }
        }
        XFree(data);
    }
    return is_fs;
}

static gboolean on_fs_poll(gpointer user_data) {
    (void)user_data;
    gboolean fs = check_active_fullscreen();
    if (fs != paused_fullscreen) {
        paused_fullscreen = fs;
        for (int mi = 0; mi < n_mons; mi++) {
            if (paused_fullscreen) gtk_widget_hide(mons[mi].win);
            else gtk_widget_show(mons[mi].win);
        }
    }
    return G_SOURCE_CONTINUE;
}

static void reset_petal(MonOverlay *m, Petal *p, gboolean random_y) {
    p->x = randf(-30.0, m->w + 30.0);
    p->y = random_y ? randf(0.0, m->h) : randf(-50.0, -10.0);
    p->prev_x = p->x;
    p->prev_y = p->y;
    p->vx = randf(-14.0, 22.0);
    p->vy = randf(26.0, 56.0);
    p->size = randf(6.5, 13.0);
    p->angle = randf(0.0, M_PI * 2.0);
    p->spin = randf(-1.5, 1.5);
    p->flutter_phase = randf(0.0, M_PI * 2.0);
    p->flutter_speed = randf(1.1, 2.3);
    p->alpha = randf(0.50, 0.88);
    p->color_idx = rand() % 4;
}

static void reset_sparkle(MonOverlay *m, Sparkle *s, gboolean random_y) {
    s->x = randf(0.0, m->w);
    s->y = random_y ? randf(0.0, m->h) : randf(m->h - 30.0, m->h + 15.0);
    s->prev_x = s->x;
    s->prev_y = s->y;
    s->vx = randf(-6.0, 6.0);
    s->vy = randf(-15.0, -5.0);
    s->radius = randf(2.0, 4.0);
    s->phase = randf(0.0, M_PI * 2.0);
    s->speed = randf(1.3, 2.8);
    s->base_alpha = randf(0.24, 0.56);
}

static gboolean on_draw(GtkWidget *widget, cairo_t *cr, gpointer user_data) {
    (void)widget;
    MonOverlay *m = (MonOverlay *)user_data;

    double clip_x1, clip_y1, clip_x2, clip_y2;
    cairo_clip_extents(cr, &clip_x1, &clip_y1, &clip_x2, &clip_y2);

    cairo_set_operator(cr, CAIRO_OPERATOR_CLEAR);
    cairo_paint(cr);
    cairo_set_operator(cr, CAIRO_OPERATOR_OVER);

    for (int i = 0; i < SPARKLES_PER_MON; i++) {
        Sparkle *s = &m->sparkles[i];
        double r = s->radius * 3.0;
        if (s->x + r < clip_x1 || s->x - r > clip_x2 || s->y + r < clip_y1 || s->y - r > clip_y2)
            continue;
        double pulse = 0.5 + 0.5 * sin(global_t * s->speed + s->phase);
        double a = s->base_alpha * (0.35 + 0.65 * pulse);

        cairo_pattern_t *pat = cairo_pattern_create_radial(s->x, s->y, 0.0, s->x, s->y, r);
        cairo_pattern_add_color_stop_rgba(pat, 0.0, 1.0, 0.88, 0.95, a);
        cairo_pattern_add_color_stop_rgba(pat, 0.45, 1.0, 0.55, 0.78, a * 0.45);
        cairo_pattern_add_color_stop_rgba(pat, 1.0, 1.0, 0.55, 0.78, 0.0);
        cairo_set_source(cr, pat);
        cairo_arc(cr, s->x, s->y, r, 0.0, M_PI * 2.0);
        cairo_fill(cr);
        cairo_pattern_destroy(pat);
    }

    for (int i = 0; i < PETALS_PER_MON; i++) {
        Petal *p = &m->petals[i];
        double sz = p->size;
        double pad = sz * 1.45;
        if (p->x + pad < clip_x1 || p->x - pad > clip_x2 || p->y + pad < clip_y1 || p->y - pad > clip_y2)
            continue;
        double tilt = 0.45 + 0.55 * fabs(cos(global_t * p->flutter_speed + p->flutter_phase));
        const double *c = PALETTE[p->color_idx];

        cairo_save(cr);
        cairo_translate(cr, p->x, p->y);
        cairo_rotate(cr, p->angle);
        cairo_scale(cr, 1.0, tilt);

        cairo_move_to(cr, 0.0, sz * 0.88);
        cairo_curve_to(cr, -sz * 0.96, sz * 0.25, -sz * 0.75, -sz * 0.85, -sz * 0.18, -sz * 0.95);
        cairo_line_to(cr, 0.0, -sz * 0.62);
        cairo_line_to(cr, sz * 0.18, -sz * 0.95);
        cairo_curve_to(cr, sz * 0.75, -sz * 0.85, sz * 0.96, sz * 0.25, 0.0, sz * 0.88);
        cairo_close_path(cr);

        cairo_pattern_t *pg = cairo_pattern_create_linear(0.0, -sz, 0.0, sz);
        cairo_pattern_add_color_stop_rgba(pg, 0.0, c[0], c[1], c[2], p->alpha);
        cairo_pattern_add_color_stop_rgba(pg, 1.0, c[3], c[4], c[5], p->alpha * 0.95);
        cairo_set_source(cr, pg);
        cairo_fill_preserve(cr);
        cairo_pattern_destroy(pg);

        cairo_set_source_rgba(cr, 1.0, 0.92, 0.96, p->alpha * 0.35);
        cairo_set_line_width(cr, 0.75);
        cairo_stroke(cr);

        cairo_restore(cr);
    }

    return FALSE;
}

static void queue_box(MonOverlay *m, double x, double y, double pad) {
    int ix = (int)floor(x - pad);
    int iy = (int)floor(y - pad);
    int iw = (int)ceil(pad * 2.0) + 2;
    int ih = iw;
    if (ix < 0) { iw += ix; ix = 0; }
    if (iy < 0) { ih += iy; iy = 0; }
    if (ix + iw > m->w) iw = m->w - ix;
    if (iy + ih > m->h) ih = m->h - iy;
    if (iw > 0 && ih > 0) gtk_widget_queue_draw_area(m->win, ix, iy, iw, ih);
}

static gboolean on_tick(gpointer data) {
    (void)data;
    if (paused_fullscreen) return G_SOURCE_CONTINUE;

    double dt = 1.0 / (double)TARGET_FPS;
    global_t += dt;
    double wind = 13.0 * sin(global_t * 0.35) + 5.0 * cos(global_t * 0.7);

    for (int mi = 0; mi < n_mons; mi++) {
        MonOverlay *m = &mons[mi];
        for (int i = 0; i < PETALS_PER_MON; i++) {
            Petal *p = &m->petals[i];
            double pad = p->size * 1.5;
            queue_box(m, p->prev_x, p->prev_y, pad);
            p->prev_x = p->x;
            p->prev_y = p->y;

            double sway = 14.0 * sin(global_t * p->flutter_speed + p->flutter_phase);
            p->x += (p->vx + wind + sway) * dt;
            p->y += p->vy * dt;
            p->angle += p->spin * dt;
            if (p->y > m->h + 40.0 || p->x < -60.0 || p->x > m->w + 60.0) {
                reset_petal(m, p, FALSE);
            }
            queue_box(m, p->x, p->y, pad);
        }

        for (int i = 0; i < SPARKLES_PER_MON; i++) {
            Sparkle *s = &m->sparkles[i];
            double pad = s->radius * 3.2;
            queue_box(m, s->prev_x, s->prev_y, pad);
            s->prev_x = s->x;
            s->prev_y = s->y;

            s->x += (s->vx + wind * 0.25) * dt;
            s->y += s->vy * dt;
            if (s->y < -30.0) reset_sparkle(m, s, FALSE);
            if (s->x < -30.0) s->x = m->w + 20.0;
            if (s->x > m->w + 30.0) s->x = -20.0;
            queue_box(m, s->x, s->y, pad);
        }
    }

    return G_SOURCE_CONTINUE;
}

static void set_click_through(GtkWidget *win) {
    GdkWindow *gdk_win = gtk_widget_get_window(win);
    if (!gdk_win) return;
    cairo_region_t *empty = cairo_region_create();
    gdk_window_input_shape_combine_region(gdk_win, empty, 0, 0);
    cairo_region_destroy(empty);
}

int main(int argc, char **argv) {
    gboolean above_mode = FALSE;
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--above") == 0) above_mode = TRUE;
    }

    srand((unsigned int)time(NULL));
    gtk_init(&argc, &argv);

    GdkDisplay *disp = gdk_display_get_default();
    GdkScreen *scr = gdk_display_get_default_screen(disp);
    GdkVisual *vis = gdk_screen_get_rgba_visual(scr);
    int total_mons = gdk_display_get_n_monitors(disp);
    if (total_mons > MAX_MONITORS) total_mons = MAX_MONITORS;

    for (int mi = 0; mi < total_mons; mi++) {
        GdkMonitor *mon = gdk_display_get_monitor(disp, mi);
        GdkRectangle geom;
        gdk_monitor_get_geometry(mon, &geom);

        MonOverlay *m = &mons[n_mons++];
        m->w = geom.width;
        m->h = geom.height;
        for (int i = 0; i < PETALS_PER_MON; i++) reset_petal(m, &m->petals[i], TRUE);
        for (int i = 0; i < SPARKLES_PER_MON; i++) reset_sparkle(m, &m->sparkles[i], TRUE);

        GtkWidget *win = gtk_window_new(GTK_WINDOW_TOPLEVEL);
        m->win = win;
        gtk_window_set_title(GTK_WINDOW(win), "Sakura Petals");
        gtk_window_set_wmclass(GTK_WINDOW(win), "sakura-petals", "Sakura-petals");
        gtk_window_set_decorated(GTK_WINDOW(win), FALSE);
        gtk_window_set_accept_focus(GTK_WINDOW(win), FALSE);
        gtk_window_set_focus_on_map(GTK_WINDOW(win), FALSE);
        gtk_window_set_skip_taskbar_hint(GTK_WINDOW(win), TRUE);
        gtk_window_set_skip_pager_hint(GTK_WINDOW(win), TRUE);
        if (above_mode) {
            gtk_window_set_keep_above(GTK_WINDOW(win), TRUE);
        } else {
            gtk_window_set_keep_below(GTK_WINDOW(win), TRUE);
        }
        gtk_window_set_type_hint(GTK_WINDOW(win), GDK_WINDOW_TYPE_HINT_UTILITY);
        gtk_window_stick(GTK_WINDOW(win));
        gtk_widget_set_app_paintable(win, TRUE);
        if (vis) gtk_widget_set_visual(win, vis);

        gtk_window_move(GTK_WINDOW(win), geom.x, geom.y);
        gtk_window_set_default_size(GTK_WINDOW(win), m->w, m->h);
        gtk_widget_set_size_request(win, m->w, m->h);

        g_signal_connect(win, "draw", G_CALLBACK(on_draw), m);
        g_signal_connect(win, "realize", G_CALLBACK(set_click_through), NULL);
        g_signal_connect(win, "destroy", G_CALLBACK(gtk_main_quit), NULL);

        gtk_widget_show_all(win);
        set_click_through(win);
        if (!above_mode && gtk_widget_get_window(win)) {
            gdk_window_lower(gtk_widget_get_window(win));
        }
    }

    g_timeout_add(1000 / TARGET_FPS, on_tick, NULL);
    g_timeout_add(1200, on_fs_poll, NULL);
    gtk_main();
    return 0;
}
