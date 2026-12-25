// iOS touch controls: a virtual game controller drawn over the game's window
#import <UIKit/UIKit.h>
#include <SDL.h>
#include <SDL_syswm.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#import <CoreText/CoreText.h>
#import <GameController/GameController.h>

namespace {

extern "C" void samp_ios_weapon_cycle(int dir);
extern "C" int samp_ios_td_select(void);
extern "C" void samp_ios_td_tap(float x, float y, float w, float h);
extern "C" volatile unsigned char g_padbindReplace[17]; // PORT-ONLY PADBIND_V2 ENGINE:port/linux/platform/window_sdl2.cpp:389
extern "C" int samp_ios_pad_count(); // PORT-ONLY PADBIND_V2 ENGINE:port/linux/platform/window_sdl2.cpp:389
extern "C" const char *samp_ios_pad_name(int i, int *incar); // PORT-ONLY PADBIND_V2 ENGINE:port/linux/platform/window_sdl2.cpp:389
extern "C" int samp_ios_pad_get(int i); // PORT-ONLY PADBIND_V2 ENGINE:port/linux/platform/window_sdl2.cpp:389
extern "C" void samp_ios_pad_set(int i, int btn); // PORT-ONLY PADBIND_V2 ENGINE:port/linux/platform/window_sdl2.cpp:389
SDL_Joystick *vpad;
enum { KIND_STICK, KIND_BUTTON, KIND_TRIGGER, KIND_KEY };
struct Ctl
{
    int kind, id;
    float x, y, r;
    char label[16];
    int hidden, sdlKey, ck; // LAYOUT: hidden by the layout editor; SDL keycode of a spawned key; index into gCK (-1 = built-in control)
};
const int MAX_CTL = 64;
int gEmptyLook = 0, gWeaponButtons = 1;
// Documents/samp.ini: reads touch_empty and weapon_buttons, and adds whichever of them (or the whole file) is missing, at every launch.
// touch_empty = mouse (empty screen passes the touch to the game as a mouse: cursor, left click = punch/fire)
// touch_empty = look  (dragging empty screen turns the camera)
void IOSTouchCfg()
{
    const char *home = getenv("HOME");
    char path[512];
    snprintf(path, sizeof(path), "%s/Documents/samp.ini", home ? home : ".");
    bool hasEmpty = false, hasWeap = false, hasFile = false;
    FILE *f = fopen(path, "r");
    if (f)
    {
        hasFile = true;
        char line[256];
        while (fgets(line, sizeof(line), f))
        {
            char *e = strchr(line, '=');
            if (!e || line[0] == ';') continue;
            *e++ = 0;
            char *k = line;
            while (*k == ' ') k++;
            char *v = e;
            while (*v == ' ') v++;
            v[strcspn(v, "\r\n")] = 0;
            if (!strncmp(k, "touch_empty", 11)) { hasEmpty = true; gEmptyLook = !strncmp(v, "look", 4); }
            else if (!strncmp(k, "weapon_buttons", 14)) { hasWeap = true; gWeaponButtons = atoi(v) != 0; }
        }
        fclose(f);
    }
    if (hasEmpty && hasWeap) return;
    f = fopen(path, hasFile ? "a" : "w");
    if (!f) return;
    if (hasFile) fputs("\n", f);
    else fputs("host=94.23.145.137\nport=7776\nnick=IosPlayer\n", f);
    if (!hasEmpty) fputs("; touch_empty: mouse = empty screen is a mouse (cursor, tap punches/fires), look = drag empty screen to turn the camera\ntouch_empty=mouse\n", f);
    if (!hasWeap) fputs("; weapon_buttons: 1 = show the W- and W+ weapon switch buttons, 0 = hide them\nweapon_buttons=1\n", f);
    fclose(f);
}

void Add(Ctl *c, int &n, int kind, int id, float x, float y, float r, const char *label)
{
    Ctl &t = c[n++];
    t.kind = kind; t.id = id; t.x = x; t.y = y; t.r = r;
    snprintf(t.label, sizeof(t.label), "%s", label);
    t.hidden = 0; t.sdlKey = 0; t.ck = -1;
}

// ---- LAYOUT (mobile layout editor): Documents/samp_layout.ini ----
// ov <kind> <id> <x/w> <y/h> <r/h> <hidden>   position, size and visibility of a built-in control
// key <SDL keycode> <x/w> <y/h> <r/h> <label>   a spawned keyboard key
struct Ov { int kind, id, hidden; float fx, fy, fr; };
struct CK { int sdlKey; char name[16]; float fx, fy, fr; };
const int MAX_OV = 64, MAX_CK = 24;
Ov gOv[MAX_OV];
CK gCK[MAX_CK];
int gNOv = 0, gNCK = 0;
bool gEdit = false, gLayLoaded = false;
static bool gPadMode = false; // PADHIDE: real controller in use -> touch controls not drawn

const char *LayPath()
{
    static char p[512];
    const char *home = getenv("HOME");
    snprintf(p, sizeof(p), "%s/Documents/samp_layout.ini", home ? home : ".");
    return p;
}

void LayoutLoad()
{
    gLayLoaded = true;
    FILE *f = fopen(LayPath(), "r");
    if (!f) return;
    char line[256];
    while (fgets(line, sizeof(line), f))
    {
        Ov o;
        if (sscanf(line, "ov %d %d %f %f %f %d", &o.kind, &o.id, &o.fx, &o.fy, &o.fr, &o.hidden) == 6)
        {
            if (gNOv < MAX_OV) gOv[gNOv++] = o;
        }
        else if (!strncmp(line, "key ", 4) && gNCK < MAX_CK)
        {
            CK k;
            int pos = 0;
            if (sscanf(line, "key %d %f %f %f %n", &k.sdlKey, &k.fx, &k.fy, &k.fr, &pos) >= 4 && pos > 0)
            {
                snprintf(k.name, sizeof(k.name), "%s", line + pos);
                k.name[strcspn(k.name, "\r\n")] = 0;
                if (k.sdlKey != 0 && k.name[0]) gCK[gNCK++] = k;
            }
        }
    }
    fclose(f);
    fprintf(stderr, "layout: loaded %d control overrides and %d keys from %s\n", gNOv, gNCK, LayPath());
}

void LayoutSave()
{
    FILE *f = fopen(LayPath(), "w");
    if (!f) { fprintf(stderr, "layout: cannot write %s\n", LayPath()); return; }
    fputs("; mobile layout, written by the layout editor (top-left UI button)\n", f);
    for (int i = 0; i < gNOv; i++)
        fprintf(f, "ov %d %d %.5f %.5f %.5f %d\n", gOv[i].kind, gOv[i].id, gOv[i].fx, gOv[i].fy, gOv[i].fr, gOv[i].hidden);
    for (int i = 0; i < gNCK; i++)
        fprintf(f, "key %d %.5f %.5f %.5f %s\n", gCK[i].sdlKey, gCK[i].fx, gCK[i].fy, gCK[i].fr, gCK[i].name);
    fclose(f);
}

Ov *OvFind(int kind, int id)
{
    for (int i = 0; i < gNOv; i++)
        if (gOv[i].kind == kind && gOv[i].id == id) return &gOv[i];
    if (gNOv >= MAX_OV) return NULL;
    Ov &o = gOv[gNOv++];
    o.kind = kind; o.id = id; o.hidden = 0; o.fx = o.fy = o.fr = 0;
    return &o;
}

// a spawned key: the same SDL key event a keyboard sends (as window_sdl2.cpp's PushTestKey builds it)
void IOSPushKey(int sym, int down)
{
    SDL_Event e;
    memset(&e, 0, sizeof(e));
    e.type = down ? SDL_KEYDOWN : SDL_KEYUP;
    e.key.state = down ? SDL_PRESSED : SDL_RELEASED;
    e.key.keysym.sym = (SDL_Keycode)sym;
    e.key.keysym.scancode = SDL_GetScancodeFromKey((SDL_Keycode)sym);
    SDL_PushEvent(&e);
    fprintf(stderr, "layout: key sym=%d down=%d\n", sym, down);
}

float LabelFont(const Ctl &c)
{
    size_t n = strlen(c.label);
    if (c.kind != KIND_KEY || n <= 1) return c.r * 0.8f;
    float f = c.r * 1.5f / (float)n;
    return f < c.r * 0.3f ? c.r * 0.3f : (f > c.r * 0.8f ? c.r * 0.8f : f);
}

int Layout(CGSize s, Ctl *c)
{
    if (!gLayLoaded) LayoutLoad();
    float w = s.width, h = s.height, r = h * 0.095f, d = h * 0.17f;
    int n = 0;
    Add(c, n, KIND_STICK, 0, w * 0.14f, h * 0.70f, h * 0.20f, "");
    float fx = w * 0.86f, fy = h * 0.68f;
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_Y, fx, fy - d, r, "\xE2\x96\xB3");
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_A, fx, fy + d, r, "\xE2\x9C\x95");
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_X, fx - d, fy, r, "\xE2\x96\xA1");
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_B, fx + d, fy, r, "\xE2\x97\x8B");
    Add(c, n, KIND_TRIGGER, SDL_CONTROLLER_AXIS_TRIGGERLEFT, w * 0.07f, h * 0.20f, h * 0.07f, "L2");
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_LEFTSHOULDER, w * 0.07f, h * 0.38f, h * 0.07f, "L1");
    Add(c, n, KIND_TRIGGER, SDL_CONTROLLER_AXIS_TRIGGERRIGHT, w * 0.93f, h * 0.28f, h * 0.07f, "R2");
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_RIGHTSHOULDER, w * 0.93f, h * 0.44f, h * 0.07f, "R1");
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_LEFTSTICK, w * 0.31f, h * 0.84f, h * 0.055f, "L3");
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_RIGHTSTICK, w * 0.69f, h * 0.88f, h * 0.055f, "R3");
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_START, w * 0.50f, h * 0.07f, h * 0.05f, "II");
    Add(c, n, KIND_BUTTON, SDL_CONTROLLER_BUTTON_BACK, w * 0.58f, h * 0.07f, h * 0.05f, "SEL");
    if (gWeaponButtons)
    {
        Add(c, n, KIND_BUTTON, 1000, w * 0.74f, h * 0.07f, h * 0.05f, "W-");
        Add(c, n, KIND_BUTTON, 1001, w * 0.84f, h * 0.07f, h * 0.05f, "W+");
    }
    // LAYOUT: saved position, size and visibility of the built-in controls, then the spawned keys
    for (int i = 0; i < n; i++)
        for (int j = 0; j < gNOv; j++)
            if (gOv[j].kind == c[i].kind && gOv[j].id == c[i].id)
            {
                c[i].x = gOv[j].fx * w; c[i].y = gOv[j].fy * h; c[i].r = gOv[j].fr * h; c[i].hidden = gOv[j].hidden;
            }
    for (int k = 0; k < gNCK && n < MAX_CTL; k++)
    {
        Add(c, n, KIND_KEY, k, gCK[k].fx * w, gCK[k].fy * h, gCK[k].fr * h, gCK[k].name);
        c[n - 1].sdlKey = gCK[k].sdlKey;
        c[n - 1].ck = k;
    }
    if (!gEdit) // outside edit mode a hidden control is not there at all
    {
        int m = 0;
        for (int i = 0; i < n; i++)
            if (!c[i].hidden) c[m++] = c[i];
        n = m;
    }
    return n;
}

__attribute__((constructor)) void TouchHints()
{
    setenv("SDL_ACCELEROMETER_AS_JOYSTICK", "0", 1);
    setenv("GTASA_PORT_PLAY", "1", 1); // STEP1BOOT
    setenv("SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS", "1", 1);
}

}  // namespace

extern "C" void IOSLayoutSelChanged(float rfrac, int has, int custom, int hidden);

@interface TouchView : UIView
- (void)editBegin;
- (void)editEnd;
- (void)editSetSize:(float)rf;
- (void)editToggleHide;
- (void)editDelete;
- (BOOL)editAddKey:(NSString *)name;
- (void)editReset;
@end

@implementation TouchView {
    NSMutableDictionary *assigned;
    NSMutableDictionary *where;
    Ctl ctl[MAX_CTL];
    int nctl;
    float stickX, stickY;
    bool down[MAX_CTL];
    id lookKey; // TOUCHLOOK: the finger that is turning the camera
    CGPoint lookStart;
    int sel;          // LAYOUT: the selected control in edit mode (-1 = none)
    id dragKey;       // LAYOUT: the finger dragging it
    CGPoint dragOff;
    int keyHeld[MAX_CTL]; // LAYOUT: SDL keycode held down by the control at this index (0 = none)
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.multipleTouchEnabled = YES;
        self.opaque = NO;
        self.backgroundColor = [UIColor clearColor];
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        assigned = [NSMutableDictionary dictionary];
        where = [NSMutableDictionary dictionary];
        nctl = Layout(frame.size, ctl);
        sel = -1;
        [NSTimer scheduledTimerWithTimeInterval:0.1 target:self selector:@selector(padPoll) userInfo:nil repeats:YES];
    }
    return self;
}

// PADHIDE: polls GCController state only (no handlers, so SDL's own input is untouched)
- (void)padPoll
{
    BOOL any = NO, active = NO;
    for (GCController *g in [GCController controllers])
    {
        any = YES;
        GCExtendedGamepad *p = g.extendedGamepad;
        if (!p)
            continue;
        if (p.buttonA.pressed || p.buttonB.pressed || p.buttonX.pressed || p.buttonY.pressed || p.leftShoulder.pressed ||
            p.rightShoulder.pressed || p.leftTrigger.pressed || p.rightTrigger.pressed || p.dpad.up.pressed ||
            p.dpad.down.pressed || p.dpad.left.pressed || p.dpad.right.pressed ||
            fabsf(p.leftThumbstick.xAxis.value) > 0.4f || fabsf(p.leftThumbstick.yAxis.value) > 0.4f ||
            fabsf(p.rightThumbstick.xAxis.value) > 0.4f || fabsf(p.rightThumbstick.yAxis.value) > 0.4f)
            active = YES;
    }
    bool want = gPadMode;
    if (!any)
        want = false;                                   // controller disconnected -> touch controls back
    else if (active && !gEdit && assigned.count == 0)
        want = true;                                    // playing on controller -> clear screen
    if (want != gPadMode)
    {
        gPadMode = want;
        [self setNeedsDisplay];
    }
}

- (int)controlAt:(CGPoint)p
{
    nctl = Layout(self.bounds.size, ctl);
    for (int i = 0; i < nctl; i++)
    {
        float rad = ctl[i].kind == KIND_STICK ? ctl[i].r * 1.4f : ctl[i].r * 1.25f;
        if (hypotf(p.x - ctl[i].x, p.y - ctl[i].y) <= rad)
            return i;
    }
    return -1;
}

- (BOOL)hasDialog:(UIView *)v
{
    if ([v isKindOfClass:NSClassFromString(@"DlgCard")])
        return YES;
    for (UIView *s in v.subviews)
        if ([self hasDialog:s])
            return YES;
    return NO;
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event
{
    if (gEdit)
        return self; // LAYOUT: edit mode takes every touch
    if ([self controlAt:point] >= 0)
        return self;
    // leave every touch alone while a server dialog is on screen
    if ([self hasDialog:self.window]) return nil;
    // touch_empty=mouse: empty screen is not ours, so SDL turns the touch into the mouse; touch_empty=look: we turn the camera
    // while the server's SelectTextDraw is on, a tap on empty screen is ours: it is the click on a textdraw
    if (samp_ios_td_select()) return self;
    return gEmptyLook ? self : nil;
}

// ---- LAYOUT: edit mode ----
- (void)notifySel
{
    if (sel >= 0 && sel < nctl)
        IOSLayoutSelChanged(ctl[sel].r / self.bounds.size.height, 1, ctl[sel].kind == KIND_KEY, ctl[sel].hidden);
    else
        IOSLayoutSelChanged(0, 0, 0, 0);
}

- (void)commit:(int)i
{
    if (i < 0 || i >= nctl)
        return;
    CGSize s = self.bounds.size;
    const Ctl &c = ctl[i];
    float fx = c.x / s.width, fy = c.y / s.height, fr = c.r / s.height;
    if (c.kind == KIND_KEY)
    {
        if (c.ck >= 0 && c.ck < gNCK) { gCK[c.ck].fx = fx; gCK[c.ck].fy = fy; gCK[c.ck].fr = fr; }
    }
    else if (Ov *o = OvFind(c.kind, c.id))
    {
        o->fx = fx; o->fy = fy; o->fr = fr; o->hidden = c.hidden;
    }
}

- (void)editBegin
{
    [assigned removeAllObjects];
    [where removeAllObjects];
    lookKey = nil;
    dragKey = nil;
    sel = -1;
    [self update]; // releases every held control and key
    [self notifySel];
}

- (void)editEnd
{
    dragKey = nil;
    sel = -1;
    nctl = Layout(self.bounds.size, ctl);
    [self setNeedsDisplay];
}

- (void)editSetSize:(float)rf
{
    nctl = Layout(self.bounds.size, ctl);
    if (sel < 0 || sel >= nctl)
        return;
    ctl[sel].r = rf * self.bounds.size.height;
    [self commit:sel];
    LayoutSave();
    [self setNeedsDisplay];
}

- (void)editToggleHide
{
    nctl = Layout(self.bounds.size, ctl);
    if (sel < 0 || sel >= nctl || ctl[sel].kind == KIND_KEY)
        return;
    ctl[sel].hidden = !ctl[sel].hidden;
    [self commit:sel];
    LayoutSave();
    [self notifySel];
    [self setNeedsDisplay];
}

- (void)editDelete
{
    nctl = Layout(self.bounds.size, ctl);
    if (sel < 0 || sel >= nctl || ctl[sel].kind != KIND_KEY || ctl[sel].ck < 0 || ctl[sel].ck >= gNCK)
        return;
    for (int k = ctl[sel].ck; k + 1 < gNCK; k++)
        gCK[k] = gCK[k + 1];
    gNCK--;
    sel = -1;
    LayoutSave();
    nctl = Layout(self.bounds.size, ctl);
    [self notifySel];
    [self setNeedsDisplay];
}

- (BOOL)editAddKey:(NSString *)name
{
    name = [name stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    SDL_Keycode k = name.length ? SDL_GetKeyFromName([name UTF8String]) : SDLK_UNKNOWN;
    if (k == SDLK_UNKNOWN || gNCK >= MAX_CK)
        return NO;
    CK &c = gCK[gNCK++];
    c.sdlKey = (int)k;
    snprintf(c.name, sizeof(c.name), "%.15s", [[name uppercaseString] UTF8String]);
    c.fx = 0.5f; c.fy = 0.4f; c.fr = 0.06f;
    LayoutSave();
    nctl = Layout(self.bounds.size, ctl);
    sel = -1;
    for (int i = 0; i < nctl; i++)
        if (ctl[i].kind == KIND_KEY && ctl[i].ck == gNCK - 1)
            sel = i;
    fprintf(stderr, "layout: spawned key %s sym=%d\n", c.name, c.sdlKey);
    [self notifySel];
    [self setNeedsDisplay];
    return YES;
}

- (void)editReset
{
    gNOv = 0;
    gNCK = 0;
    remove(LayPath());
    sel = -1;
    nctl = Layout(self.bounds.size, ctl);
    [self notifySel];
    [self setNeedsDisplay];
}

- (void)update
{
    nctl = Layout(self.bounds.size, ctl);
    memset(down, 0, sizeof(down));
    stickX = stickY = 0;
    for (id key in assigned)
    {
        int i = [assigned[key] intValue];
        CGPoint p = [where[key] CGPointValue];
        if (i >= nctl)
            continue;
        if (ctl[i].kind == KIND_STICK)
        {
            float vx = (p.x - ctl[i].x) / ctl[i].r, vy = (p.y - ctl[i].y) / ctl[i].r;
            float len = hypotf(vx, vy);
            if (len > 1.0f) { vx /= len; vy /= len; }
            stickX = vx; stickY = vy;
        }
        else
            down[i] = true;
    }
    if (vpad)
    {
        SDL_JoystickSetVirtualAxis(vpad, SDL_CONTROLLER_AXIS_LEFTX, (Sint16)(stickX * 32767));
        SDL_JoystickSetVirtualAxis(vpad, SDL_CONTROLLER_AXIS_LEFTY, (Sint16)(stickY * 32767));
        float lookX = 0, lookY = 0;
        if (lookKey && where[lookKey])
        {
            CGPoint lp = [where[lookKey] CGPointValue];
            float reach = self.bounds.size.height * 0.15f;
            lookX = fmaxf(-1.0f, fminf(1.0f, (lp.x - lookStart.x) / reach));
            lookY = fmaxf(-1.0f, fminf(1.0f, (lp.y - lookStart.y) / reach));
        }
        SDL_JoystickSetVirtualAxis(vpad, SDL_CONTROLLER_AXIS_RIGHTX, (Sint16)(lookX * 32767));
        SDL_JoystickSetVirtualAxis(vpad, SDL_CONTROLLER_AXIS_RIGHTY, (Sint16)(lookY * 32767));
        for (int i = 0; i < nctl; i++)
        {
            if (ctl[i].kind == KIND_BUTTON && ctl[i].id >= 1000)
            {
                static bool prevW[MAX_CTL];
                if (down[i] && !prevW[i]) samp_ios_weapon_cycle(ctl[i].id == 1000 ? -1 : 1);
                prevW[i] = down[i];
            }
            else if (ctl[i].kind == KIND_BUTTON)
                SDL_JoystickSetVirtualButton(vpad, ctl[i].id, down[i] ? 1 : 0);
            else if (ctl[i].kind == KIND_TRIGGER)
                SDL_JoystickSetVirtualAxis(vpad, ctl[i].id, down[i] ? 32767 : -32768);
        }
    }
    // LAYOUT: a spawned key sends the SDL key down while it is held and the key up when it is let go
    for (int i = 0; i < MAX_CTL; i++)
    {
        int want = (!gEdit && i < nctl && ctl[i].kind == KIND_KEY && down[i]) ? ctl[i].sdlKey : 0;
        if (want == keyHeld[i])
            continue;
        if (keyHeld[i])
            IOSPushKey(keyHeld[i], 0);
        if (want)
            IOSPushKey(want, 1);
        keyHeld[i] = want;
    }
    [self setNeedsDisplay];
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event
{
    if (gPadMode) // PADHIDE: a touch brings the touch controls back
    {
        gPadMode = false;
        [self setNeedsDisplay];
    }
    if (gEdit)
    {
        for (UITouch *t in touches)
        {
            if (dragKey)
                break;
            CGPoint p = [t locationInView:self];
            int i = [self controlAt:p];
            sel = i;
            if (i >= 0)
            {
                dragKey = [NSValue valueWithNonretainedObject:t];
                dragOff = CGPointMake(ctl[i].x - p.x, ctl[i].y - p.y);
            }
        }
        [self notifySel];
        [self setNeedsDisplay];
        return;
    }
    for (UITouch *t in touches)
    {
        CGPoint p = [t locationInView:self];
        id key = [NSValue valueWithNonretainedObject:t];
        int i = [self controlAt:p];
        if (i >= 0)
            assigned[key] = [NSNumber numberWithInt:i];
            else if (!lookKey && gEmptyLook)
            {
                lookKey = key;
                lookStart = p;
            }
        where[key] = [NSValue valueWithCGPoint:p];
    }
    [self update];
}

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event
{
    if (gEdit)
    {
        nctl = Layout(self.bounds.size, ctl);
        for (UITouch *t in touches)
            if (dragKey && sel >= 0 && sel < nctl && [[NSValue valueWithNonretainedObject:t] isEqual:dragKey])
            {
                CGPoint p = [t locationInView:self];
                CGSize s = self.bounds.size;
                ctl[sel].x = fmaxf(0, fminf(s.width, p.x + dragOff.x));
                ctl[sel].y = fmaxf(0, fminf(s.height, p.y + dragOff.y));
                [self commit:sel];
            }
        [self setNeedsDisplay];
        return;
    }
    for (UITouch *t in touches)
        where[[NSValue valueWithNonretainedObject:t]] = [NSValue valueWithCGPoint:[t locationInView:self]];
    [self update];
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event
{
    if (gEdit)
    {
        for (UITouch *t in touches)
            if (dragKey && [[NSValue valueWithNonretainedObject:t] isEqual:dragKey])
            {
                dragKey = nil;
                LayoutSave();
            }
        [self setNeedsDisplay];
        return;
    }
    for (UITouch *t in touches)
    {
        id key = [NSValue valueWithNonretainedObject:t];
        if (!assigned[key] && samp_ios_td_select())
        {
            CGPoint tp = [t locationInView:self];
            samp_ios_td_tap(tp.x, tp.y, self.bounds.size.width, self.bounds.size.height);
        }
        [assigned removeObjectForKey:key];
        if ([key isEqual:lookKey])
            lookKey = nil;
        [where removeObjectForKey:key];
    }
    [self update];
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event
{
    [self touchesEnded:touches withEvent:event];
}

- (void)drawRect:(CGRect)rect
{
    nctl = Layout(self.bounds.size, ctl);
    if (gPadMode && !gEdit)
        return;
    for (int i = 0; i < nctl; i++)
    {
        const Ctl &c = ctl[i];
        if (gEdit && (i == sel || c.hidden)) // LAYOUT: yellow ring = selected, faint ring = hidden
        {
            [[UIColor colorWithRed:1 green:0.85 blue:0.2 alpha:i == sel ? 1.0 : 0.3] setStroke];
            UIBezierPath *ring = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(c.x - c.r * 1.15f, c.y - c.r * 1.15f, c.r * 2.3f, c.r * 2.3f)];
            ring.lineWidth = 3;
            [ring stroke];
        }
        if (c.kind == KIND_STICK)
        {
            [[UIColor colorWithWhite:1 alpha:0.5] setStroke];
            UIBezierPath *base = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(c.x - c.r, c.y - c.r, c.r * 2, c.r * 2)];
            base.lineWidth = 2;
            [base stroke];
            float tr = c.r * 0.45f, tx = c.x + stickX * c.r, ty = c.y + stickY * c.r;
            [[UIColor colorWithWhite:1 alpha:0.35] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(tx - tr, ty - tr, tr * 2, tr * 2)] fill];
            continue;
        }
        [[UIColor colorWithWhite:1 alpha:down[i] ? 0.5 : 0.18] setFill];
        [[UIColor colorWithWhite:1 alpha:0.5] setStroke];
        UIBezierPath *circle = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(c.x - c.r, c.y - c.r, c.r * 2, c.r * 2)];
        circle.lineWidth = 2;
        [circle fill];
        [circle stroke];
        NSString *text = [NSString stringWithUTF8String:c.label];
        NSDictionary *attrs = @{NSFontAttributeName : [UIFont boldSystemFontOfSize:LabelFont(c)],
                                NSForegroundColorAttributeName : [UIColor colorWithWhite:1 alpha:0.85]};
        CGSize size = [text sizeWithAttributes:attrs];
        [text drawAtPoint:CGPointMake(c.x - size.width / 2, c.y - size.height / 2) withAttributes:attrs];
    }
}

@end

// the virtual game controller the game's pad code finds like a real one (before the pads are listed)
void IOSTouchAttach()
{
    if (vpad)
        return;
    SDL_VirtualJoystickDesc desc;
    memset(&desc, 0, sizeof(desc));
    desc.version = SDL_VIRTUAL_JOYSTICK_DESC_VERSION;
    desc.type = SDL_JOYSTICK_TYPE_GAMECONTROLLER;
    desc.naxes = SDL_CONTROLLER_AXIS_MAX;
    desc.nbuttons = SDL_CONTROLLER_BUTTON_DPAD_RIGHT + 1;
    desc.name = "Touch controls";
    int device = SDL_JoystickAttachVirtualEx(&desc);
    if (device < 0 || !(vpad = SDL_JoystickOpen(device)))
    {
        fprintf(stderr, "touch controls: %s\n", SDL_GetError());
        return;
    }
    SDL_JoystickSetVirtualAxis(vpad, SDL_CONTROLLER_AXIS_TRIGGERLEFT, -32768);
    SDL_JoystickSetVirtualAxis(vpad, SDL_CONTROLLER_AXIS_TRIGGERRIGHT, -32768);
    fprintf(stderr, "touch controls: virtual pad attached\n");
}

// STEP1LOAD: SA-MP loading screen (libsamp: loadingscreen.jpg, fullscreen, until the class camera is set)
extern "C" void IOSLoadingHide();
static UIView *loadingView;
static int loadingDone = 0;

static void LoadingShow(UIWindow *win)
{
    if (loadingView || loadingDone)
        return;
    UIView *v = [[UIView alloc] initWithFrame:win.bounds];
    v.backgroundColor = [UIColor blackColor];
    v.userInteractionEnabled = NO;
    v.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    NSString *file = [[NSBundle mainBundle] pathForResource:@"loadingscreen" ofType:@"jpg"];
    UIImage *img = file ? [UIImage imageWithContentsOfFile:file] : nil;
    if (img)
    {
        UIImageView *iv = [[UIImageView alloc] initWithFrame:v.bounds];
        iv.image = img;
        iv.contentMode = UIViewContentModeScaleToFill;
        iv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [v addSubview:iv];
    }
    fprintf(stderr, "loading screen: %s\n", img ? "image shown" : "loadingscreen.jpg is not in the app: black shown");
    loadingView = v;
    [win addSubview:v];
    // a connect that never finishes must not hide the game for ever
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(180 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ IOSLoadingHide(); });
}

extern "C" void IOSLoadingHide()
{
    dispatch_async(dispatch_get_main_queue(), ^{
        if (loadingDone)
            return;
        loadingDone = 1;
        UIView *v = loadingView;
        loadingView = nil;
        if (!v)
            return;
        [UIView animateWithDuration:0.35 animations:^{ v.alpha = 0; } completion:^(BOOL finished) { [v removeFromSuperview]; }];
        fprintf(stderr, "loading screen: hidden\n");
    });
}
static TouchView *touchView;

// ---- LAYOUT: the top-left "UI" button and the edit bar ----
static UIButton *LayBtn(NSString *title, id target, SEL action, CGRect r)
{
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = r;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [b setTitleColor:[UIColor colorWithWhite:1 alpha:0.3] forState:UIControlStateDisabled];
    b.backgroundColor = [UIColor colorWithWhite:0.1 alpha:0.75];
    b.layer.cornerRadius = 8;
    [b addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return b;
}

@interface LayoutPanel : NSObject
- (void)attach:(UIWindow *)w;
- (void)toggle;
- (void)selChanged:(float)rf has:(int)has custom:(int)custom hidden:(int)hidden;
@end

static LayoutPanel *gPanel;

extern "C" void IOSLayoutSelChanged(float rfrac, int has, int custom, int hidden)
{
    [gPanel selChanged:rfrac has:has custom:custom hidden:hidden];
}

@implementation LayoutPanel {
    __weak UIWindow *win;
    UIButton *openBtn, *hideBtn, *delBtn;
    UIView *bar;
    UISlider *slider;
    UILabel *info;
}

- (void)attach:(UIWindow *)w
{
    win = w;
    UIEdgeInsets sa = w.safeAreaInsets;
    openBtn = LayBtn(@"UI", self, @selector(toggle), CGRectMake(sa.left + 8, sa.top + 8, 44, 32));
    CGFloat W = fmin(w.bounds.size.width * 0.8, 620), H = 100;
    bar = [[UIView alloc] initWithFrame:CGRectMake((w.bounds.size.width - W) / 2, w.bounds.size.height * 0.5 - H / 2, W, H)];
    bar.backgroundColor = [UIColor colorWithWhite:0 alpha:0.65];
    bar.layer.cornerRadius = 12;
    bar.hidden = YES;
    info = [[UILabel alloc] initWithFrame:CGRectMake(10, 6, W - 20, 18)];
    info.font = [UIFont systemFontOfSize:12];
    info.textColor = [UIColor whiteColor];
    info.text = @"Tap a control to select it, drag to move it";
    slider = [[UISlider alloc] initWithFrame:CGRectMake(10, 28, W - 20, 28)];
    slider.minimumValue = 0.03f;
    slider.maximumValue = 0.30f;
    slider.enabled = NO;
    [slider addTarget:self action:@selector(sized:) forControlEvents:UIControlEventValueChanged];
    CGFloat bw = (W - 20 - 4 * 6) / 5, by = 62, bh = 32;
    hideBtn = LayBtn(@"Hide", self, @selector(hide), CGRectMake(10, by, bw, bh));
    delBtn = LayBtn(@"Delete", self, @selector(del), CGRectMake(10 + (bw + 6), by, bw, bh));
    UIButton *addBtn = LayBtn(@"Add key", self, @selector(add), CGRectMake(10 + 2 * (bw + 6), by, bw, bh));
    UIButton *resetBtn = LayBtn(@"Reset", self, @selector(reset), CGRectMake(10 + 3 * (bw + 6), by, bw, bh));
    UIButton *doneBtn = LayBtn(@"Done", self, @selector(toggle), CGRectMake(10 + 4 * (bw + 6), by, bw, bh));
    hideBtn.enabled = NO;
    delBtn.enabled = NO;
    for (UIView *v in @[ info, slider, hideBtn, delBtn, addBtn, resetBtn, doneBtn ])
        [bar addSubview:v];
    [w insertSubview:openBtn aboveSubview:touchView];
    [w insertSubview:bar aboveSubview:touchView];
}

- (void)toggle
{
    gEdit = !gEdit;
    bar.hidden = !gEdit;
    [openBtn setTitle:gEdit ? @"OK" : @"UI" forState:UIControlStateNormal];
    fprintf(stderr, "layout: edit mode %s\n", gEdit ? "on" : "off");
    if (gEdit)
        [touchView editBegin];
    else
    {
        LayoutSave();
        [touchView editEnd];
    }
}

- (void)sized:(UISlider *)s { [touchView editSetSize:s.value]; }
- (void)hide { [touchView editToggleHide]; }
- (void)del { [touchView editDelete]; }
- (void)reset { [touchView editReset]; }

- (void)add
{
    UIViewController *vc = win.rootViewController;
    while (vc.presentedViewController)
        vc = vc.presentedViewController;
    if (!vc)
        return;
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Add key"
                                                               message:@"Type any key name: TAB, F, 5, Space, Return, F1, Left Ctrl ..."
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [a addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.autocapitalizationType = UITextAutocapitalizationTypeNone;
        tf.autocorrectionType = UITextAutocorrectionTypeNo;
        tf.placeholder = @"TAB";
    }];
    __weak UIAlertController *wa = a;
    [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Add" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) {
        NSString *n = wa.textFields.firstObject.text;
        if (![touchView editAddKey:n])
            info.text = [NSString stringWithFormat:@"No key named \"%@\"", n ? n : @""];
    }]];
    [vc presentViewController:a animated:YES completion:nil];
}

- (void)selChanged:(float)rf has:(int)has custom:(int)custom hidden:(int)hidden
{
    slider.enabled = has != 0;
    if (has)
        slider.value = rf;
    hideBtn.enabled = has && !custom;
    delBtn.enabled = has && custom;
    [hideBtn setTitle:hidden ? @"Show" : @"Hide" forState:UIControlStateNormal];
    info.text = has ? @"Drag to move it, slider to resize it" : @"Tap a control to select it, drag to move it";
}

@end

static NSString *kPadBtn[17] = { @"", @"Circle", @"Cross", @"Square", @"Triangle", @"L2", @"R2", @"L1", @"R1", @"Share", @"L3", @"R3", @"Options", @"D-pad Up", @"D-pad Right", @"D-pad Down", @"D-pad Left" }; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
static int gPcMode[17], gPcKey[17], gActBtn[40]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
static char gPcName[17][16]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

static const char *PadPath() // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    static char p[512]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    const char *home = getenv("HOME"); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    snprintf(p, sizeof(p), "%s/Documents/samp_pad.ini", home ? home : "."); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    return p; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

static void PadSave() // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    FILE *f = fopen(PadPath(), "w"); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (!f) return; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    fputs("; PS5 button bindings, written by the C and A screens\n", f); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (int b = 1; b <= 16; b++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (gPcKey[b]) fprintf(f, "pc %d %d %d %s\n", b, gPcMode[b], gPcKey[b], gPcName[b]); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (int i = 0; i < 40; i++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (gActBtn[i]) fprintf(f, "act %d %d\n", i, gActBtn[i]); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    fclose(f); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

static void PadLoad() // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    FILE *f = fopen(PadPath(), "r"); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (!f) return; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    char line[128]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    while (fgets(line, sizeof(line), f)) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        int b, m, k, i, pos = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (sscanf(line, "pc %d %d %d %n", &b, &m, &k, &pos) >= 3 && pos > 0 && b >= 1 && b <= 16) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            gPcMode[b] = m; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            gPcKey[b] = k; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            snprintf(gPcName[b], sizeof(gPcName[b]), "%s", line + pos); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            gPcName[b][strcspn(gPcName[b], "\r\n")] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        else if (sscanf(line, "act %d %d", &i, &b) == 2 && i >= 0 && i < 40 && b >= 1 && b <= 16) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            gActBtn[i] = b; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    fclose(f); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

// bit n = button n of window_sdl2.cpp's controllerButtons table (1 circle, 2 cross, 3 square, 4 triangle, 5 L2, 6 R2, 7 L1, 8 R1, 9 select, 10 L3, 11 R3, 12 start, 13-16 d-pad up, right, down, left) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
static unsigned PadMask() // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    unsigned m = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (GCController *g in [GCController controllers]) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        GCExtendedGamepad *p = g.extendedGamepad; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (!p) continue; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.buttonB.pressed) m |= 1u << 1; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.buttonA.pressed) m |= 1u << 2; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.buttonX.pressed) m |= 1u << 3; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.buttonY.pressed) m |= 1u << 4; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.leftTrigger.pressed) m |= 1u << 5; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.rightTrigger.pressed) m |= 1u << 6; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.leftShoulder.pressed) m |= 1u << 7; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.rightShoulder.pressed) m |= 1u << 8; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.buttonOptions.pressed) m |= 1u << 9; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.leftThumbstickButton.pressed) m |= 1u << 10; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.rightThumbstickButton.pressed) m |= 1u << 11; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.buttonMenu.pressed) m |= 1u << 12; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.dpad.up.pressed) m |= 1u << 13; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.dpad.right.pressed) m |= 1u << 14; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.dpad.down.pressed) m |= 1u << 15; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (p.dpad.left.pressed) m |= 1u << 16; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    return m; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

static int gGyroOn; // PORT-ONLY GYRO_V1
static double gGyroLast; // PORT-ONLY GYRO_V1
static GCMotion *GyroPad(GCExtendedGamepad **pad) // PORT-ONLY GYRO_V1
{ // PORT-ONLY GYRO_V1
    for (GCController *g in [GCController controllers]) // PORT-ONLY GYRO_V1
        if (g.extendedGamepad && g.motion && g.motion.hasRotationRate) // PORT-ONLY GYRO_V1
        { // PORT-ONLY GYRO_V1
            if (pad) *pad = g.extendedGamepad; // PORT-ONLY GYRO_V1
            return g.motion; // PORT-ONLY GYRO_V1
        } // PORT-ONLY GYRO_V1
    return nil; // PORT-ONLY GYRO_V1
} // PORT-ONLY GYRO_V1
static void GyroToast(UIWindow *w, NSString *text) // PORT-ONLY GYRO_V1
{ // PORT-ONLY GYRO_V1
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake((w.bounds.size.width - 120) / 2, w.safeAreaInsets.top + 48, 120, 28)]; // PORT-ONLY GYRO_V1
    l.text = text; // PORT-ONLY GYRO_V1
    l.textAlignment = NSTextAlignmentCenter; // PORT-ONLY GYRO_V1
    l.textColor = [UIColor whiteColor]; // PORT-ONLY GYRO_V1
    l.backgroundColor = [UIColor colorWithWhite:0 alpha:0.7]; // PORT-ONLY GYRO_V1
    [w addSubview:l]; // PORT-ONLY GYRO_V1
    [UIView animateWithDuration:0.3 delay:1.0 options:0 animations:^{ l.alpha = 0; } completion:^(BOOL f) { [l removeFromSuperview]; }]; // PORT-ONLY GYRO_V1
} // PORT-ONLY GYRO_V1
// 60 Hz from PadPanel tick: PS5 / PS4 touchpad click switches gyro aim on and off (off at launch) // PORT-ONLY GYRO_V1
static void GyroPoll(UIWindow *w) // PORT-ONLY GYRO_V1
{ // PORT-ONLY GYRO_V1
    static BOOL held; // PORT-ONLY GYRO_V1
    BOOL down = NO; // PORT-ONLY GYRO_V1
    for (GCController *g in [GCController controllers]) // PORT-ONLY GYRO_V1
    { // PORT-ONLY GYRO_V1
        GCExtendedGamepad *p = g.extendedGamepad; // PORT-ONLY GYRO_V1
        if ([p isKindOfClass:[GCDualSenseGamepad class]]) down |= ((GCDualSenseGamepad *)p).touchpadButton.pressed; // PORT-ONLY GYRO_V1
        if ([p isKindOfClass:[GCDualShockGamepad class]]) down |= ((GCDualShockGamepad *)p).touchpadButton.pressed; // PORT-ONLY GYRO_V1
    } // PORT-ONLY GYRO_V1
    if (down && !held) // PORT-ONLY GYRO_V1
    { // PORT-ONLY GYRO_V1
        gGyroOn = !gGyroOn; // PORT-ONLY GYRO_V1
        GCMotion *m = GyroPad(NULL); // PORT-ONLY GYRO_V1
        if (m && m.sensorsRequireManualActivation) m.sensorsActive = gGyroOn ? YES : NO; // PORT-ONLY GYRO_V1
        GyroToast(w, !m ? @"No gyro" : gGyroOn ? @"Gyro ON" : @"Gyro OFF"); // PORT-ONLY GYRO_V1
        fprintf(stderr, "gyro: %s, sensor %s\n", gGyroOn ? "on" : "off", m ? "found" : "missing"); // PORT-ONLY GYRO_V1
    } // PORT-ONLY GYRO_V1
    held = down; // PORT-ONLY GYRO_V1
} // PORT-ONLY GYRO_V1
// called by the aim cameras (tools/ios/samp_main_hooks.py): radians turned since the last call, left and up positive // PORT-ONLY GYRO_V1
extern "C" int samp_ios_gyro_take(float *yaw, float *pitch) // PORT-ONLY GYRO_V1
{ // PORT-ONLY GYRO_V1
    double now = CACurrentMediaTime(), dt = now - gGyroLast; // PORT-ONLY GYRO_V1
    gGyroLast = now; // PORT-ONLY GYRO_V1
    if (!gGyroOn || dt > 0.1) return 0; // first aiming frame or after a pause: no jump // PORT-ONLY GYRO_V1
    GCMotion *m = GyroPad(NULL); // PORT-ONLY GYRO_V1
    if (!m) return 0; // PORT-ONLY GYRO_V1
    if (m.sensorsRequireManualActivation && !m.sensorsActive) m.sensorsActive = YES; // PORT-ONLY GYRO_V1
    GCRotationRate r = m.rotationRate; // PORT-ONLY GYRO_V1
    // axes as SDL 2.32.10 SDL_mfijoystick.m:1351-1353 reads them: x = pitch, z = yaw // PORT-ONLY GYRO_V1
    float y = fabs(r.z) > 0.02 ? (float)r.z : 0.0f, x = fabs(r.x) > 0.02 ? (float)r.x : 0.0f; // PORT-ONLY GYRO_V1
    *yaw = y * (float)dt; // PORT-ONLY GYRO_V1
    *pitch = x * (float)dt; // PORT-ONLY GYRO_V1
    return y != 0.0f || x != 0.0f; // PORT-ONLY GYRO_V1
} // PORT-ONLY GYRO_V1

@interface PadPanel : NSObject <UITableViewDataSource, UITableViewDelegate> // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
- (void)attach:(UIWindow *)w; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
@end // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

static PadPanel *gPadPanel; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

@implementation PadPanel { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    __weak UIWindow *win; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIView *panel; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UILabel *title; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UITableView *tv; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    int mode; // 0 closed, 1 C screen, 2 A screen // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    int capAct; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    unsigned prev; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    int heldKey[17]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    __weak UIAlertController *capAlert; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)attach:(UIWindow *)w // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    win = w; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    capAct = -1; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIEdgeInsets sa = w.safeAreaInsets; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIButton *cBtn = LayBtn(@"C", self, @selector(openC), CGRectMake(sa.left + 60, sa.top + 8, 44, 32)); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIButton *aBtn = LayBtn(@"A", self, @selector(openA), CGRectMake(sa.left + 112, sa.top + 8, 44, 32)); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    CGFloat W = fmin(w.bounds.size.width * 0.9, 520), H = w.bounds.size.height * 0.8; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    panel = [[UIView alloc] initWithFrame:CGRectMake((w.bounds.size.width - W) / 2, w.bounds.size.height * 0.1, W, H)]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    panel.backgroundColor = [UIColor colorWithWhite:0 alpha:0.85]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    panel.layer.cornerRadius = 12; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    panel.hidden = YES; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    title = [[UILabel alloc] initWithFrame:CGRectMake(10, 8, W - 190, 28)]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    title.textColor = [UIColor whiteColor]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    title.font = [UIFont boldSystemFontOfSize:13]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIButton *resetBtn = LayBtn(@"Reset", self, @selector(resetTab), CGRectMake(W - 170, 6, 76, 32)); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIButton *closeBtn = LayBtn(@"Close", self, @selector(closeTab), CGRectMake(W - 88, 6, 76, 32)); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    tv = [[UITableView alloc] initWithFrame:CGRectMake(0, 44, W, H - 44) style:UITableViewStylePlain]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    tv.backgroundColor = [UIColor clearColor]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    tv.dataSource = self; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    tv.delegate = self; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (UIView *v in @[ title, resetBtn, closeBtn, tv ]) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        [panel addSubview:v]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [w insertSubview:cBtn aboveSubview:touchView]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [w insertSubview:aBtn aboveSubview:touchView]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [w addSubview:panel]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    PadLoad(); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (int b = 1; b <= 16; b++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        g_padbindReplace[b] = gPcKey[b] && gPcMode[b] == 1; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (int i = 0; i < 40; i++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (gActBtn[i]) samp_ios_pad_set(i, gActBtn[i]); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [NSTimer scheduledTimerWithTimeInterval:1.0 / 60 target:self selector:@selector(tick) userInfo:nil repeats:YES]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

// PC keys on pad buttons: the same SDL key down and up a keyboard sends (IOSPushKey), as the spawned keys do // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
- (void)tick // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    GyroPoll(win); // PORT-ONLY GYRO_V1
    unsigned m = PadMask(), edge = m & ~prev; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    prev = m; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (mode) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (!edge) return; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        int b = 1; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        while (b <= 16 && !((edge >> b) & 1)) b++; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (b > 16) return; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (mode == 1 && !capAlert) [self editBtn:b]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        else if (mode == 2 && capAct >= 0) [self mapAct:b]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        return; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (int b = 1; b <= 16; b++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        int want = ((m >> b) & 1) && gPcKey[b] ? gPcKey[b] : 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (want == heldKey[b]) continue; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (heldKey[b]) IOSPushKey(heldKey[b], 0); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (want) IOSPushKey(want, 1); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        heldKey[b] = want; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)releaseAll // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (int b = 1; b <= 16; b++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (heldKey[b]) IOSPushKey(heldKey[b], 0); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        heldKey[b] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)openC // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [self releaseAll]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    mode = 1; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    title.text = @"C  PC keys on buttons"; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    panel.hidden = NO; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [win bringSubviewToFront:panel]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [tv reloadData]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)openA // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [self releaseAll]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    mode = 2; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    title.text = @"A  Game actions"; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    panel.hidden = NO; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [win bringSubviewToFront:panel]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [tv reloadData]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)closeTab // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    mode = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    capAct = -1; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    panel.hidden = YES; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)reloadLater // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self->tv reloadData]; }); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)resetTab // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (mode == 1) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        for (int b = 1; b <= 16; b++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            gPcKey[b] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            gPcMode[b] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            gPcName[b][0] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            g_padbindReplace[b] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    else if (mode == 2) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        samp_ios_pad_set(-1, 0); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        for (int i = 0; i < 40; i++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            gActBtn[i] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    PadSave(); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [tv reloadData]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [self reloadLater]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (UIViewController *)topVC // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIViewController *vc = win.rootViewController; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    while (vc.presentedViewController) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        vc = vc.presentedViewController; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    return vc; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)setKey:(NSString *)name btn:(int)b mode:(int)m // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    name = [name stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    SDL_Keycode k = name.length ? SDL_GetKeyFromName([name UTF8String]) : SDLK_UNKNOWN; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (k == SDLK_UNKNOWN) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        title.text = [NSString stringWithFormat:@"No key named \"%@\"", name]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        return; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    gPcKey[b] = (int)k; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    gPcMode[b] = m; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    snprintf(gPcName[b], sizeof(gPcName[b]), "%.15s", [[name uppercaseString] UTF8String]); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    g_padbindReplace[b] = m == 1; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    PadSave(); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [tv reloadData]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)clearKey:(int)b // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    gPcKey[b] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    gPcMode[b] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    gPcName[b][0] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    g_padbindReplace[b] = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    PadSave(); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [tv reloadData]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)editBtn:(int)b // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIViewController *vc = [self topVC]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (!vc) return; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIAlertController *a = [UIAlertController alertControllerWithTitle:kPadBtn[b] // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
                                                               message:@"Type the PC key name (E, Space, Left Ctrl, F5 ...). Add keeps the button's normal action, Replace turns it off." // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
                                                        preferredStyle:UIAlertControllerStyleAlert]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [a addTextFieldWithConfigurationHandler:^(UITextField *tf) { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        tf.autocapitalizationType = UITextAutocapitalizationTypeNone; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        tf.autocorrectionType = UITextAutocorrectionTypeNo; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        tf.text = gPcKey[b] ? [NSString stringWithUTF8String:gPcName[b]] : @""; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    }]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    __weak UIAlertController *wa = a; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (gPcKey[b]) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        [a addAction:[UIAlertAction actionWithTitle:@"Remove key" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *act) { [self clearKey:b]; }]]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [a addAction:[UIAlertAction actionWithTitle:@"Add" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) { [self setKey:wa.textFields.firstObject.text btn:b mode:0]; }]]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [a addAction:[UIAlertAction actionWithTitle:@"Replace" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) { [self setKey:wa.textFields.firstObject.text btn:b mode:1]; }]]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    capAlert = a; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [vc presentViewController:a animated:YES completion:nil]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)mapAct:(int)b // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    samp_ios_pad_set(capAct, b); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    gActBtn[capAct] = b; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    PadSave(); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    capAct = -1; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [capAlert dismissViewControllerAnimated:YES completion:nil]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [self reloadLater]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (int)actIndex:(NSIndexPath *)ip // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    int n = samp_ios_pad_count(), r = (int)ip.row; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (int i = 0; i < n; i++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        int inc; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        samp_ios_pad_name(i, &inc); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (inc == (int)ip.section && r-- == 0) return i; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    return 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (NSInteger)numberOfSectionsInTableView:(UITableView *)t { return mode == 2 ? 2 : 1; } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (mode != 2) return 16; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    int n = samp_ios_pad_count(), c = 0; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (int i = 0; i < n; i++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        int inc; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        samp_ios_pad_name(i, &inc); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (inc == (int)s) c++; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    return c; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (NSString *)tableView:(UITableView *)t titleForHeaderInSection:(NSInteger)s // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    return mode == 2 ? (s == 0 ? @"On foot" : @"In a car") : nil; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)tableView:(UITableView *)t willDisplayHeaderView:(UIView *)v forSection:(NSInteger)s // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if ([v isKindOfClass:[UITableViewHeaderFooterView class]]) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        ((UITableViewHeaderFooterView *)v).textLabel.textColor = [UIColor whiteColor]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (NSString *)actsOn:(int)b // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    NSMutableArray *names = [NSMutableArray array]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    int n = samp_ios_pad_count(); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    for (int i = 0; i < n; i++) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        int inc; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        const char *nm = samp_ios_pad_name(i, &inc); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        if (samp_ios_pad_get(i) == b) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
            [names addObject:[NSString stringWithFormat:@"%s%@", nm, inc ? @" (car)" : @""]]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    return names.count ? [names componentsJoinedByString:@", "] : @"-"; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

static NSString *kBuiltIn[17] = { @"-", @"-", @"Space (foot, built in)", @"Shift (foot, built in)", @"F (built in)", @"-", @"-", @"-", @"-", @"-", @"-", @"2 (car, built in)", @"-", @"-", @"Y (built in)", @"H (built in)", @"N (built in)" }; // PORT-ONLY KEY2 ENGINE:src/Game/Core/Pad.cpp:1653-1683

- (NSString *)keyOn:(int)b // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    return gPcKey[b] ? [NSString stringWithFormat:@"%s (%@)", gPcName[b], gPcMode[b] == 1 ? @"Replace" : @"Add"] : kBuiltIn[b]; // PORT-ONLY KEY2 ENGINE:src/Game/Core/Pad.cpp:1653-1683
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UITableViewCell *c = [t dequeueReusableCellWithIdentifier:@"pb2"]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (!c) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"pb2"]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        c.backgroundColor = [UIColor clearColor]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        c.textLabel.textColor = [UIColor whiteColor]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        c.detailTextLabel.textColor = [UIColor colorWithWhite:0.75 alpha:1]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (mode == 1) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        int b = (int)ip.row + 1; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        c.textLabel.text = [NSString stringWithFormat:@"%@: PC key %@", kPadBtn[b], [self keyOn:b]]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        c.detailTextLabel.text = [NSString stringWithFormat:@"%@: %@", g_padbindReplace[b] ? @"Game actions (off by Replace)" : @"Game actions", [self actsOn:b]]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    else // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        int i = [self actIndex:ip], inc, b = samp_ios_pad_get(i); // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        c.textLabel.text = [NSString stringWithUTF8String:samp_ios_pad_name(i, &inc)]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        c.detailTextLabel.text = (b >= 1 && b <= 16) ? [NSString stringWithFormat:@"%@: PC key %@", kPadBtn[b], [self keyOn:b]] : @"no button"; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    return c; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
{ // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [t deselectRowAtIndexPath:ip animated:NO]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (mode == 1) // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    { // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        [self editBtn:(int)ip.row + 1]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
        return; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    } // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIViewController *vc = [self topVC]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    if (!vc) return; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    int i = [self actIndex:ip], inc; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    capAct = i; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    UIAlertController *a = [UIAlertController alertControllerWithTitle:[NSString stringWithUTF8String:samp_ios_pad_name(i, &inc)] // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
                                                               message:@"Press the PS5 button for this action" // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
                                                        preferredStyle:UIAlertControllerStyleAlert]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *act) { self->capAct = -1; }]]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    capAlert = a; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
    [vc presentViewController:a animated:YES completion:nil]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
} // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737

@end // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:737
static void IOSLayoutAttach(UIWindow *w)
{
    if (gPanel)
        return;
    gPanel = [[LayoutPanel alloc] init];
    [gPanel attach:w];
    gPadPanel = [[PadPanel alloc] init]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:849
    [gPadPanel attach:w]; // PORT-ONLY PADBIND_V2 ENGINE:port/ios/samp/touch_ios.mm:849
}

void IOSTouchShow(SDL_Window *sdlWindow)
{
    if (touchView || !sdlWindow)
        return;
    SDL_SysWMinfo info;
    SDL_VERSION(&info.version);
    if (!SDL_GetWindowWMInfo(sdlWindow, &info) || info.subsystem != SDL_SYSWM_UIKIT)
    {
        fprintf(stderr, "touch controls: no UIKit window: %s\n", SDL_GetError());
        return;
    }
    UIWindow *uiWindow = info.info.uikit.window;
    IOSTouchCfg();
    touchView = [[TouchView alloc] initWithFrame:uiWindow.bounds];
    [uiWindow addSubview:touchView];
    IOSLayoutAttach(uiWindow);
    LoadingShow(uiWindow);
    fprintf(stderr, "touch controls: shown\n");
}
// ---- server dialogs (ShowPlayerDialog): a native card; the game thread polls the answer ----
static volatile int dlgDone = 0;
static int dlgOutId = 0, dlgOutButton = 0, dlgOutItem = -1;
static char dlgOutInput[256];
static UIView *dlgCard;

static NSString *DlgText(const char *c)
{
    if (!c)
        return @"";
    NSString *s = [NSString stringWithUTF8String:c];
    if (!s)
        s = [[NSString alloc] initWithBytes:c length:strlen(c) encoding:NSISOLatin1StringEncoding];
    if (!s)
        return @"";
    NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:@"\\{[0-9A-Fa-f]{6}\\}" options:0 error:nil];
    return [re stringByReplacingMatchesInString:s options:0 range:NSMakeRange(0, s.length) withTemplate:@""];
}

@interface DlgCard : UIView <UITableViewDataSource, UITableViewDelegate>
- (instancetype)initWithId:(int)did style:(int)style title:(NSString *)title info:(NSString *)info b1:(NSString *)b1 b2:(NSString *)b2 frame:(CGRect)frame;
@end

@implementation DlgCard {
    int dialogId;
    int dialogStyle;
    NSMutableArray *rows;
    NSMutableArray *rawRows;
    UITextField *field;
    NSInteger sel;
}

- (instancetype)initWithId:(int)did style:(int)style title:(NSString *)title info:(NSString *)info b1:(NSString *)b1 b2:(NSString *)b2 frame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (!self)
        return nil;
    dialogId = did;
    dialogStyle = style;
    sel = 0;
    BOOL isList = (style == 2 || style == 4 || style == 5);
    BOOL isInput = (style == 1 || style == 3);
    self.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.55];
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    CGFloat w = MIN(560.0, frame.size.width - 40.0);
    CGFloat h = isInput ? MIN(200.0, frame.size.height - 16.0) : MIN(420.0, frame.size.height - 30.0);
    CGFloat y = isInput ? 8.0 : (frame.size.height - h) / 2.0;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake((frame.size.width - w) / 2.0, y, w, h)];
    card.backgroundColor = [UIColor colorWithRed:0.10 green:0.13 blue:0.20 alpha:0.97];
    card.layer.cornerRadius = 14.0;
    card.clipsToBounds = YES;
    [self addSubview:card];

    UILabel *tl = [[UILabel alloc] initWithFrame:CGRectMake(14, 8, w - 28, 28)];
    tl.text = title;
    tl.textColor = [UIColor colorWithRed:0.55 green:1.0 blue:0.35 alpha:1.0];
    tl.font = [UIFont boldSystemFontOfSize:18];
    [card addSubview:tl];

    CGFloat top = 42.0;
    CGFloat bottom = h - 56.0;
    if (isInput)
    {
        field = [[UITextField alloc] initWithFrame:CGRectMake(14, bottom - 36, w - 28, 34)];
        field.borderStyle = UITextBorderStyleRoundedRect;
        field.secureTextEntry = (style == 3);
        field.autocorrectionType = UITextAutocorrectionTypeNo;
        field.autocapitalizationType = UITextAutocapitalizationTypeNone;
        [card addSubview:field];
        bottom -= 42.0;
    }
    if (isList)
    {
        NSMutableArray *lines = [[info componentsSeparatedByString:@"\n"] mutableCopy];
        while (lines.count && [[lines lastObject] length] == 0)
            [lines removeLastObject];
        if (style == 5 && lines.count)
        {
            UILabel *hl = [[UILabel alloc] initWithFrame:CGRectMake(14, top, w - 28, 22)];
            hl.text = [lines[0] stringByReplacingOccurrencesOfString:@"\t" withString:@"    "];
            hl.textColor = [UIColor colorWithRed:1.0 green:0.9 blue:0.3 alpha:1.0];
            hl.font = [UIFont boldSystemFontOfSize:15];
            [card addSubview:hl];
            [lines removeObjectAtIndex:0];
            top += 24.0;
        }
        rows = [NSMutableArray array];
        rawRows = [lines mutableCopy];
        for (NSString *l in lines)
            [rows addObject:[l stringByReplacingOccurrencesOfString:@"\t" withString:@"    "]];
        UITableView *table = [[UITableView alloc] initWithFrame:CGRectMake(10, top, w - 20, bottom - top) style:UITableViewStylePlain];
        table.backgroundColor = [UIColor clearColor];
        table.dataSource = self;
        table.delegate = self;
        [card addSubview:table];
        if (rows.count)
            [table selectRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] animated:NO scrollPosition:UITableViewScrollPositionNone];
    }
    else
    {
        UITextView *tv = [[UITextView alloc] initWithFrame:CGRectMake(10, top, w - 20, bottom - top)];
        tv.text = info;
        tv.editable = NO;
        tv.backgroundColor = [UIColor clearColor];
        tv.textColor = [UIColor whiteColor];
        tv.font = [UIFont systemFontOfSize:16];
        [card addSubview:tv];
    }

    BOOL two = (b2.length > 0);
    CGFloat bw = two ? (w - 42.0) / 2.0 : w - 28.0;
    UIButton *a = [UIButton buttonWithType:UIButtonTypeSystem];
    a.frame = CGRectMake(14, h - 46, bw, 38);
    [a setTitle:(b1.length ? b1 : @"OK") forState:UIControlStateNormal];
    a.tag = 1;
    a.backgroundColor = [UIColor colorWithRed:0.2 green:0.4 blue:0.9 alpha:1.0];
    [a setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    a.layer.cornerRadius = 10.0;
    [a addTarget:self action:@selector(tap:) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:a];
    if (two)
    {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
        b.frame = CGRectMake(28 + bw, h - 46, bw, 38);
        [b setTitle:b2 forState:UIControlStateNormal];
        b.tag = 0;
        b.backgroundColor = [UIColor colorWithWhite:0.3 alpha:1.0];
        [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        b.layer.cornerRadius = 10.0;
        [b addTarget:self action:@selector(tap:) forControlEvents:UIControlEventTouchUpInside];
        [card addSubview:b];
    }
    return self;
}

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)section
{
    return rows.count;
}

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip
{
    UITableViewCell *c = [t dequeueReusableCellWithIdentifier:@"d"];
    if (!c)
    {
        c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"d"];
        c.backgroundColor = [UIColor clearColor];
        c.textLabel.textColor = [UIColor colorWithRed:0.55 green:1.0 blue:0.35 alpha:1.0];
        c.textLabel.font = [UIFont systemFontOfSize:16];
        UIView *bg = [[UIView alloc] init];
        bg.backgroundColor = [UIColor colorWithRed:0.2 green:0.35 blue:0.8 alpha:0.6];
        c.selectedBackgroundView = bg;
    }
    c.textLabel.text = rows[ip.row];
    return c;
}

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip
{
    sel = ip.row;
}

- (void)tap:(UIButton *)b
{
    BOOL isList = (dialogStyle == 2 || dialogStyle == 4 || dialogStyle == 5);
    int item = -1;
    NSString *in = @"";
    if (b.tag && isList)
    {
        if (sel < 0 || sel >= (NSInteger)rawRows.count)
            return;
        item = (int)sel;
        in = [[rawRows[sel] stringByReplacingOccurrencesOfString:@"\t" withString:@" "] stringByReplacingOccurrencesOfString:@"\r" withString:@""];
    }
    else if (b.tag && field)
        in = field.text;
    NSData *d = [(in ? in : @"") dataUsingEncoding:NSWindowsCP1252StringEncoding allowLossyConversion:YES];
    size_t n = MIN((size_t)d.length, sizeof(dlgOutInput) - 1);
    if (n)
        memcpy(dlgOutInput, d.bytes, n);
    dlgOutInput[n] = 0;
    dlgOutId = dialogId;
    dlgOutButton = (int)b.tag;
    dlgOutItem = item;
    __sync_synchronize();
    dlgDone = 1;
    if (dlgCard == self)
        dlgCard = nil;
    [self removeFromSuperview];
}
@end

extern "C" void IOSDialogShow(int did, int style, const char *title, const char *info, const char *b1, const char *b2)
{
    NSString *t = DlgText(title), *i = DlgText(info), *x = DlgText(b1), *y = DlgText(b2);
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = touchView.window;
        if (!win)
            return;
        if (dlgCard)
            [dlgCard removeFromSuperview];
        dlgDone = 0;
        dlgCard = [[DlgCard alloc] initWithId:did style:style title:t info:i b1:x b2:y frame:win.bounds];
        [win addSubview:dlgCard];
    });
}

extern "C" int IOSDialogTake(int *did, int *button, int *item, char *input, int cap)
{
    if (!dlgDone)
        return 0;
    __sync_synchronize();
    *did = dlgOutId;
    *button = dlgOutButton;
    *item = dlgOutItem;
    strlcpy(input, dlgOutInput, (size_t)cap);
    dlgDone = 0;
    return 1;
}
// chat input and the T button (UIKit, main thread only)
static UIButton *hudBtn;
static UITextField *hudField;
static volatile int hudSendReady = 0;
static char hudSend[129];

static void HudBytes(NSString *s, char *out, size_t cap)
{
    NSData *d = [(s ? s : @"") dataUsingEncoding:NSWindowsCP1252StringEncoding allowLossyConversion:YES];
    size_t n = MIN((size_t)d.length, cap - 1);
    if (n)
        memcpy(out, d.bytes, n);
    out[n] = 0;
}

// STEP_NATIVE_CHAT: CoreText only rasterises the glyphs; the game draws them (SampGame.inc). CP1252 characters 32..255,
// 16 per row, 14 rows; with outline > 0 the same 14 rows follow again as the black-outline shape.
extern "C" int IOSFontAtlas(int symbol, int px, int outline, unsigned char **rgba, int *aw, int *ah, int *cw, int *ch, int *pad, float *adv)
{
    CTFontRef base = NULL;
    if (symbol)
    {
        const char *paths[] = { "gtaweap3.ttf", "GTAWEAP3.TTF", "fonts/gtaweap3.ttf" };
        for (int i = 0; i < 3 && !base; i++)
        {
            CFURLRef url = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *)paths[i], (CFIndex)strlen(paths[i]), false);
            CGDataProviderRef dp = url ? CGDataProviderCreateWithURL(url) : NULL;
            CGFontRef cg = dp ? CGFontCreateWithDataProvider(dp) : NULL;
            if (cg)
            {
                base = CTFontCreateWithGraphicsFont(cg, px, NULL, NULL);
                CGFontRelease(cg);
            }
            if (dp) CGDataProviderRelease(dp);
            if (url) CFRelease(url);
        }
    }
    else
        base = CTFontCreateWithName(CFSTR("Arial-BoldMT"), px, NULL);
    if (!base) return 0;
    // a D3DX font height is the cell height (ascent + descent), not the point size
    CGFloat cell = CTFontGetAscent(base) + CTFontGetDescent(base);
    CTFontRef font = CTFontCreateCopyWithAttributes(base, cell > 0 ? px * (CGFloat)px / cell : px, NULL, NULL);
    CFRelease(base);
    CGFloat ascent = CTFontGetAscent(font);

    CGGlyph glyphs[256] = { 0 };
    float widest = (float)px;
    for (int c = 0; c < 256; c++)
    {
        adv[c] = 0.0f;
        if (c < 32) continue;
        unsigned char byte = (unsigned char)c;
        UniChar u = 0;
        CFStringRef s = CFStringCreateWithBytes(NULL, &byte, 1, kCFStringEncodingWindowsLatin1, false);
        if (s)
        {
            if (CFStringGetLength(s) == 1) u = CFStringGetCharacterAtIndex(s, 0);
            CFRelease(s);
        }
        UniChar sym = (UniChar)(0xF000 + c);  // symbol fonts map their characters here
        bool found = symbol && CTFontGetGlyphsForCharacters(font, &sym, &glyphs[c], 1);
        if (!found && u) found = CTFontGetGlyphsForCharacters(font, &u, &glyphs[c], 1);
        if (!found) { glyphs[c] = 0; continue; }
        CGSize size;
        CTFontGetAdvancesForGlyphs(font, kCTFontOrientationHorizontal, &glyphs[c], &size, 1);
        adv[c] = (float)size.width;
        if (adv[c] > widest) widest = adv[c];
    }
    *pad = outline + 2;
    *cw = (int)ceilf(widest) + *pad * 2;
    *ch = px + *pad * 2;
    int blocks = outline > 0 ? 2 : 1, W = 64, H = 64;
    while (W < *cw * 16) W *= 2;
    while (H < *ch * 14 * blocks) H *= 2;
    unsigned char *mask = (unsigned char *)calloc((size_t)W * H, 1);
    unsigned char *out = (unsigned char *)malloc((size_t)W * H * 4);
    CGContextRef ctx = mask ? CGBitmapContextCreate(mask, W, H, 8, W, NULL, (CGBitmapInfo)kCGImageAlphaOnly) : NULL;
    if (!ctx || !out)
    {
        if (ctx) CGContextRelease(ctx);
        free(mask);
        free(out);
        CFRelease(font);
        return 0;
    }
    CGContextSetGrayFillColor(ctx, 1.0, 1.0);
    const int off[4][2] = { { 0, outline }, { 0, -outline }, { outline, 0 }, { -outline, 0 } };
    for (int block = 0; block < blocks; block++)
        for (int c = 32; c < 256; c++)
        {
            if (!glyphs[c]) continue;
            int cx = ((c - 32) % 16) * *cw + *pad, cy = ((c - 32) / 16 + block * 14) * *ch + *pad;
            for (int i = 0; i < (block ? 4 : 1); i++)
            {
                CGPoint at = CGPointMake(cx + (block ? off[i][0] : 0), H - (cy + ascent) + (block ? off[i][1] : 0));
                CTFontDrawGlyphs(font, &glyphs[c], &at, 1, ctx);
            }
        }
    CGContextRelease(ctx);
    CFRelease(font);
    for (size_t i = 0; i < (size_t)W * H; i++)
    {
        out[i * 4] = out[i * 4 + 1] = out[i * 4 + 2] = 255;
        out[i * 4 + 3] = mask[i];
    }
    free(mask);
    *rgba = out;
    *aw = W;
    *ah = H;
    return 1;
}

// the iOS keyboard needs a text field; it stays off screen and the game draws the input line (main thread writes, game reads)
static char hudTyped[129];
static volatile int hudTyping = 0;
extern "C" int IOSChatInput(char *out, int cap)
{
    strlcpy(out, hudTyped, (size_t)cap);
    return hudTyping;
}

@interface SampHudInput : NSObject <UITextFieldDelegate>
@end
@implementation SampHudInput
- (void)toggle
{
    if (hudField.isFirstResponder)
        [hudField resignFirstResponder];
    else
        [hudField becomeFirstResponder];
}
- (void)changed:(UITextField *)f
{
    HudBytes(f.text, hudTyped, sizeof(hudTyped));
    if (f.text.length > 128)
        f.text = [f.text substringToIndex:128];
}
- (void)textFieldDidBeginEditing:(UITextField *)f
{
    hudTyping = 1;
}
- (void)textFieldDidEndEditing:(UITextField *)f
{
    hudTyping = 0;
}
- (BOOL)textFieldShouldReturn:(UITextField *)f
{
    if (f.text.length)
    {
        if (hudSendReady)
            return NO;
        HudBytes(f.text, hudSend, sizeof(hudSend));
        __sync_synchronize();
        hudSendReady = 1;
        f.text = @"";
        hudTyped[0] = 0;
    }
    [f resignFirstResponder];
    return NO;
}
@end
static SampHudInput *hudInput;

static BOOL HudBuild()
{
    if (hudField)
        return YES;
    UIWindow *win = touchView.window;
    if (!win)
        return NO;
    CGFloat w = win.bounds.size.width, h = win.bounds.size.height;
    hudInput = [[SampHudInput alloc] init];
    hudBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    hudBtn.frame = CGRectMake(w * 0.38 - 20, h * 0.89 - 20, 40, 40);
    [hudBtn setTitle:@"T" forState:UIControlStateNormal];
    [hudBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    hudBtn.backgroundColor = [UIColor colorWithWhite:1 alpha:0.22];
    hudBtn.layer.cornerRadius = 20;
    [hudBtn addTarget:hudInput action:@selector(toggle) forControlEvents:UIControlEventTouchUpInside];
    hudField = [[UITextField alloc] initWithFrame:CGRectMake(-2000, 0, 200, 36)];
    hudField.autocorrectionType = UITextAutocorrectionTypeNo;
    hudField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    hudField.returnKeyType = UIReturnKeySend;
    hudField.delegate = hudInput;
    [hudField addTarget:hudInput action:@selector(changed:) forControlEvents:UIControlEventEditingChanged];
    for (UIView *v in @[ hudBtn, hudField ])
        [win insertSubview:v aboveSubview:touchView];
    return YES;
}

extern "C" void IOSHudEnsure()
{
    dispatch_async(dispatch_get_main_queue(), ^{ HudBuild(); });
}

extern "C" int IOSHudTakeInput(char *out, int cap)
{
    if (!hudSendReady)
        return 0;
    __sync_synchronize();
    strlcpy(out, hudSend, (size_t)cap);
    __sync_synchronize();
    hudSendReady = 0;
    return 1;
}

extern "C" void IOSDialogHide()
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [dlgCard removeFromSuperview];
        dlgCard = nil;
        dlgDone = 0;
    });
}

// STEP_MENU_V1 SA-MP menu panel (UIKit, main thread only). Model: libsamp runtime_bridge.c menu_compat_* (6786-7100): up to 12 rows and 2 columns, a row is
// selectable only when the menu's interaction is on and that row is enabled, the first selectable row starts selected, Select sends the row, Cancel quits.
// libsamp's GTA panel gives the second column the first column's width, so both columns are the same width here.
static volatile int menuDone = 0, menuOutAction = 0, menuOutRow = -1;
static UIView *menuCard;

@interface MenuCard : UIView <UITableViewDataSource, UITableViewDelegate>
- (instancetype)initWithTitle:(NSString *)title columns:(int)cols interaction:(int)inter hdr0:(NSString *)h0 hdr1:(NSString *)h1 rows:(NSArray *)cells enabled:(NSArray *)en frame:(CGRect)frame;
@end

@implementation MenuCard {
    int ncols;
    int interactive;
    NSArray *data;
    NSArray *enabledRows;
    NSInteger sel;
}

- (instancetype)initWithTitle:(NSString *)title columns:(int)cols interaction:(int)inter hdr0:(NSString *)h0 hdr1:(NSString *)h1 rows:(NSArray *)cells enabled:(NSArray *)en frame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (!self)
        return nil;
    ncols = cols == 2 ? 2 : 1;
    interactive = inter;
    data = cells;
    enabledRows = en;
    sel = -1;
    for (NSInteger i = 0; i < (NSInteger)cells.count; i++)
        if (inter && [en[i] boolValue])
        {
            sel = i;
            break;
        }
    self.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.35];
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    BOOL hdr = (h0.length || h1.length);
    CGFloat w = MIN(520.0, frame.size.width - 40.0);
    CGFloat rowsH = 40.0 * MAX((NSInteger)cells.count, (NSInteger)1);
    CGFloat h = MIN(frame.size.height - 30.0, 42.0 + (hdr ? 26.0 : 0.0) + rowsH + 56.0);
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake((frame.size.width - w) / 2.0, (frame.size.height - h) / 2.0, w, h)];
    card.backgroundColor = [UIColor colorWithRed:0.10 green:0.13 blue:0.20 alpha:0.97];
    card.layer.cornerRadius = 14.0;
    card.clipsToBounds = YES;
    [self addSubview:card];

    UILabel *tl = [[UILabel alloc] initWithFrame:CGRectMake(14, 8, w - 28, 28)];
    tl.text = title;
    tl.textColor = [UIColor colorWithRed:0.55 green:1.0 blue:0.35 alpha:1.0];
    tl.font = [UIFont boldSystemFontOfSize:18];
    [card addSubview:tl];

    CGFloat top = 42.0;
    CGFloat cw = (w - 40.0) / ncols;
    if (hdr)
    {
        for (int c = 0; c < ncols; c++)
        {
            UILabel *hl = [[UILabel alloc] initWithFrame:CGRectMake(20 + c * cw, top, cw, 22)];
            hl.text = c == 0 ? h0 : h1;
            hl.textColor = [UIColor colorWithRed:1.0 green:0.9 blue:0.3 alpha:1.0];
            hl.font = [UIFont boldSystemFontOfSize:15];
            [card addSubview:hl];
        }
        top += 26.0;
    }
    UITableView *table = [[UITableView alloc] initWithFrame:CGRectMake(10, top, w - 20, h - 56.0 - top) style:UITableViewStylePlain];
    table.backgroundColor = [UIColor clearColor];
    table.rowHeight = 40.0;
    table.dataSource = self;
    table.delegate = self;
    [card addSubview:table];
    if (sel >= 0)
        [table selectRowAtIndexPath:[NSIndexPath indexPathForRow:sel inSection:0] animated:NO scrollPosition:UITableViewScrollPositionNone];

    CGFloat bw = inter ? (w - 42.0) / 2.0 : w - 28.0;
    if (inter)
    {
        UIButton *a = [UIButton buttonWithType:UIButtonTypeSystem];
        a.frame = CGRectMake(14, h - 46, bw, 38);
        [a setTitle:@"Select" forState:UIControlStateNormal];
        a.tag = 1;
        a.backgroundColor = [UIColor colorWithRed:0.2 green:0.4 blue:0.9 alpha:1.0];
        [a setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        a.layer.cornerRadius = 10.0;
        [a addTarget:self action:@selector(tap:) forControlEvents:UIControlEventTouchUpInside];
        [card addSubview:a];
    }
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = CGRectMake(inter ? 28 + bw : 14, h - 46, bw, 38);
    [b setTitle:inter ? @"Cancel" : @"Close" forState:UIControlStateNormal];
    b.tag = 2;
    b.backgroundColor = [UIColor colorWithWhite:0.3 alpha:1.0];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.layer.cornerRadius = 10.0;
    [b addTarget:self action:@selector(tap:) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:b];
    return self;
}

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)section
{
    return data.count;
}

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip
{
    UITableViewCell *c = [t dequeueReusableCellWithIdentifier:@"m"];
    CGFloat cw = (t.bounds.size.width - 20.0) / ncols;
    if (!c)
    {
        c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"m"];
        c.backgroundColor = [UIColor clearColor];
        UIView *bg = [[UIView alloc] init];
        bg.backgroundColor = [UIColor colorWithRed:0.2 green:0.35 blue:0.8 alpha:0.6];
        c.selectedBackgroundView = bg;
        for (int k = 0; k < 2; k++)
        {
            UILabel *l = [[UILabel alloc] init];
            l.tag = 10 + k;
            l.font = [UIFont systemFontOfSize:16];
            [c.contentView addSubview:l];
        }
    }
    BOOL ok = interactive && [enabledRows[ip.row] boolValue];
    for (int k = 0; k < 2; k++)
    {
        UILabel *l = (UILabel *)[c.contentView viewWithTag:10 + k];
        l.frame = CGRectMake(10 + k * cw, 0, cw - 6, 40);
        l.hidden = k >= ncols;
        l.text = data[ip.row][k];
        l.textColor = ok ? [UIColor colorWithRed:0.55 green:1.0 blue:0.35 alpha:1.0] : [UIColor colorWithWhite:0.5 alpha:1.0];
    }
    return c;
}

- (NSIndexPath *)tableView:(UITableView *)t willSelectRowAtIndexPath:(NSIndexPath *)ip
{
    return (interactive && [enabledRows[ip.row] boolValue]) ? ip : nil;
}

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip
{
    sel = ip.row;
}

- (void)tap:(UIButton *)b
{
    if (b.tag == 1 && sel < 0)
        return;
    menuOutAction = (int)b.tag;
    menuOutRow = b.tag == 1 ? (int)sel : -1;
    __sync_synchronize();
    menuDone = 1;
    if (menuCard == self)
        menuCard = nil;
    [self removeFromSuperview];
}
@end

// cells holds rows * 2 * 32 bytes ([row][column][32]); enabled holds one byte per row
extern "C" void IOSMenuShow(int menuId, const char *title, int columns, int interaction, const char *hdr0, const char *hdr1, int rows, const char *cells, const unsigned char *enabled)
{
    NSString *t = DlgText(title), *h0 = DlgText(hdr0), *h1 = DlgText(hdr1);
    NSMutableArray *cs = [NSMutableArray array], *en = [NSMutableArray array];
    for (int r = 0; r < rows && r < 12; r++)
    {
        char a[33], b[33];
        memcpy(a, cells + (r * 2) * 32, 32);
        memcpy(b, cells + (r * 2 + 1) * 32, 32);
        a[32] = b[32] = 0;
        [cs addObject:@[ DlgText(a), DlgText(b) ]];
        [en addObject:@(enabled[r] ? 1 : 0)];
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = touchView.window;
        if (!win)
            return;
        if (menuCard)
            [menuCard removeFromSuperview];
        menuDone = 0;
        menuCard = [[MenuCard alloc] initWithTitle:t columns:columns interaction:interaction hdr0:h0 hdr1:h1 rows:cs enabled:en frame:win.bounds];
        [win addSubview:menuCard];
    });
}

extern "C" void IOSMenuHide()
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [menuCard removeFromSuperview];
        menuCard = nil;
        menuDone = 0;
    });
}

extern "C" int IOSMenuTake(int *action, int *row)
{
    if (!menuDone)
        return 0;
    __sync_synchronize();
    *action = menuOutAction;
    *row = menuOutRow;
    menuDone = 0;
    return 1;
}
