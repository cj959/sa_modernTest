// Host test for samp_veh_playback.h: c++ -std=c++17 -O2 veh_playback_test.cpp -o t && ./t
// Kinematic model only (position += move speed). It has no tyres, suspension or collision.
// "old" restates VEHLEAD_V2 + VEHSMOOTH_V1 (SampRemoteVehiclePositionR5) as of 396bec20.
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <deque>
#include <algorithm>
#include "../samp_veh_playback.h"

static unsigned rng = 1;
static float rnd() { rng = rng * 1664525u + 1013904223u; return (rng >> 8) / 16777216.0f; }

enum Path { STRAIGHT, TURNS, ACCEL, HILLS, AIR, BOAT };
struct State { float p[3], v[3], h; }; // v in m/s

static std::vector<State> truth(Path path, double secs)
{
    std::vector<State> out;
    State s = { { 0, 0, 0 }, { 0, 0, 0 }, 0 };
    float speed = path == AIR ? 60.0f : 30.0f, head = 0;
    for (int i = 0; i <= (int)(secs * 1000); i++)
    {
        const double t = i * 0.001;
        float w = 0;
        if (path == TURNS) w = fmod(t, 6.0) < 3.0 ? 0.6f : -0.6f;
        if (path == AIR || path == BOAT) w = 0.3f;
        if (path == ACCEL) speed = fmod(t, 8.0) < 4.0 ? 10.0f + 6.0f * (float)fmod(t, 4.0) : 34.0f - 6.0f * (float)fmod(t, 4.0);
        head += w * 0.001f;
        s.h = head;
        s.v[0] = speed * cosf(head);
        s.v[1] = speed * sinf(head);
        s.v[2] = path == HILLS ? 3.0f * sinf((float)t * 1.5f) : (path == AIR ? 8.0f * sinf((float)t * 0.5f) : 0.0f);
        for (int k = 0; k < 3; k++) s.p[k] += s.v[k] * 0.001f;
        out.push_back(s);
    }
    return out;
}

struct Net { const char *name; float delay, jitter, loss; };
struct Pkt { double send, arrive; State s; float noise; };
struct Result { double err, vnoise, jump; int snaps; };

static Result run(bool old_, Path path, Net net, int fps)
{
    rng = 12345;
    const double secs = 30.0;
    std::vector<State> tr = truth(path, secs + 1);
    std::deque<Pkt> air;
    double nextSend = 0, lastArr = 0, nextPing = 0;
    float ping = net.delay + net.jitter * 0.5f;
    State latest = tr[0];
    float latestNoise = 0;
    bool fresh = false, have = false;
    float pos[3] = { 0, 0, 0 }, vel[3] = { 0, 0, 0 }, prevErr[3] = { 0, 0, 0 };
    SampVehPlay play = {};
    Result r = { 0, 0, 0, 0 };
    int n = 0;
    const double frame = 1.0 / fps;
    const float ticks = (float)(frame * 50.0);
    for (double now = 0; now < secs; now += frame)
    {
        while (nextSend <= now)
        {
            if (rnd() >= net.loss)
            {
                Pkt p = { nextSend, nextSend + net.delay + rnd() * net.jitter, tr[(int)(nextSend * 1000)], (rnd() - 0.5f) * 1.6f };
                p.arrive = std::max(p.arrive, lastArr); // sequenced delivery
                lastArr = p.arrive;
                air.push_back(p);
            }
            nextSend += 0.030;
        }
        while (!air.empty() && air.front().arrive <= now)
        {
            latest = air.front().s;
            latestNoise = air.front().noise; // suspension bounce in vertical speed, m/s
            air.pop_front();
            fresh = have = true;
        }
        if (!have) continue;
        if (now >= nextPing) { nextPing = now + 2.0; ping = net.delay + net.jitter * rnd(); }
        float wire[3] = { latest.v[0] / 50, latest.v[1] / 50, (latest.v[2] + latestNoise) / 50 };
        const float yaw = 3.14159265f * 0.5f - latest.h; // wire heading: 0 faces +y, positive turns toward +x
        const float q[4] = { cosf(yaw * 0.5f), 0, 0, sinf(yaw * 0.5f) };
        bool snapped = false;
        if (old_)
        {
            if (fresh)
            {
                const float lead = std::min(ping, 0.5f) * 50.0f;
                float tgt[3], d[3];
                for (int k = 0; k < 3; k++) { tgt[k] = latest.p[k] + wire[k] * lead; vel[k] = wire[k]; d[k] = tgt[k] - pos[k]; }
                const float snapZ = (path == AIR || path == BOAT) ? 2.0f : 0.5f;
                const bool over = fabsf(d[0]) > 8 || fabsf(d[1]) > 8 || fabsf(d[2]) > snapZ;
                const float wide = 8 + 10 * sqrtf(wire[0] * wire[0] + wire[1] * wire[1]);
                if (over && fabsf(d[0]) <= wide && fabsf(d[1]) <= wide && fabsf(d[2]) <= 3) { for (int k = 0; k < 3; k++) pos[k] += d[k] * 0.25f; }
                else if (over) { for (int k = 0; k < 3; k++) pos[k] = tgt[k]; snapped = true; }
                else for (int k = 0; k < 3; k++) if (fabsf(d[k]) > 0.05f) vel[k] += d[k] * 0.06f;
            }
        }
        else
        {
            if (fresh) samp_vp_packet(&play, latest.p, wire, q, now, ping);
            float tgt[3], tv[3], tq[4], op[3], ov[3];
            samp_vp_target(&play, now, tgt, tv, tq);
            snapped = samp_vp_reconcile(pos, tgt, tv, ticks, op, ov) != 0;
            memcpy(pos, op, sizeof(pos));
            memcpy(vel, ov, sizeof(vel));
        }
        fresh = false;
        for (int k = 0; k < 3; k++) pos[k] += vel[k] * ticks;
        // ideal: the sender's position at this instant (lead equals one-way delay)
        const State &ideal = tr[(int)((now + frame) * 1000)];
        float e[3], e2 = 0, de2 = 0;
        for (int k = 0; k < 3; k++) { e[k] = pos[k] - ideal.p[k]; e2 += e[k] * e[k]; de2 += (e[k] - prevErr[k]) * (e[k] - prevErr[k]); prevErr[k] = e[k]; }
        if (now > 5.0)
        {
            r.err += e2;
            r.vnoise += de2 / (frame * frame);
            r.jump = std::max(r.jump, (double)sqrtf(de2));
            r.snaps += snapped;
            n++;
        }
    }
    r.err = sqrt(r.err / n);
    r.vnoise = sqrt(r.vnoise / n);
    return r;
}

int main()
{
    const Net nets[] = { { "low/stable", .030f, .005f, 0 }, { "high/stable", .250f, .005f, 0 }, { "low/jitter", .030f, .080f, 0 },
                         { "high/jitter", .250f, .120f, 0 }, { "high/jit/loss", .250f, .120f, .10f }, { "very high/jit", .400f, .150f, .05f } };
    const char *names[] = { "straight", "turns", "accel/brake", "hills", "aircraft", "boat" };
    int fail = 0;
    printf("%-12s %-14s %3s | %-28s | %-28s\n", "path", "network", "fps", "old err m / vnoise / jump", "new err m / vnoise / jump");
    for (int fps : { 30, 60 })
        for (int p = 0; p <= BOAT; p++)
            for (const Net &net : nets)
            {
                Result a = run(true, (Path)p, net, fps), b = run(false, (Path)p, net, fps);
                printf("%-12s %-14s %3d | %6.2f %7.2f %5.2f s%-4d | %6.2f %7.2f %5.2f s%-4d\n", names[p], net.name, fps, a.err, a.vnoise, a.jump, a.snaps, b.err, b.vnoise, b.jump, b.snaps);
                if (b.vnoise > a.vnoise * 1.05 + 0.2 || b.snaps > 0 || b.jump > 1.0) { printf("  FAIL\n"); fail++; }
            }
    // heading: the basis built as SampVehWriteQuaternion does must turn with the velocity, also on a tilted car
    {
        SampVehPlay s = {};
        const float q[4] = { 0.9238795f * 0.9961947f, 0.0871557f * 0.9238795f, -0.0871557f * 0.3826834f, 0.3826834f * 0.9961947f };
        const float p[3] = { 0, 0, 0 }, v[3] = { 0.6f, 0, 0 };
        samp_vp_packet(&s, p, v, q, 0.0, 0.4f);
        s.turn = 1.0f;
        float tp[3], tv[3], tq[4];
        samp_vp_target(&s, 0.0, tp, tv, tq);
        auto fwd = [](const float *c, float *f) { float w = c[0], x = c[1], y = c[2], z = c[3]; f[0] = 2 * (x * y + z * w); f[1] = 1 - 2 * (z * z + x * x); f[2] = 2 * (y * z - x * w); };
        float f0[3], f1[3];
        fwd(q, f0);
        fwd(tq, f1);
        const float turned = atan2f(f0[0] * f1[1] - f0[1] * f1[0], f0[0] * f1[0] + f0[1] * f1[1]);
        const bool ok = fabsf(turned - 0.4f) < 0.001f && fabsf(f0[2] - f1[2]) < 0.001f && atan2f(tv[1], tv[0]) > 0.39f;
        printf("heading follows turn: %s (%.3f rad)\n", ok ? "ok" : "FAIL", turned);
        fail += !ok;
        samp_vp_target(&s, 2.0, tp, tv, tq);
        const bool hold = tv[0] == 0 && tv[1] == 0;
        printf("holds after packets stop: %s\n", hold ? "ok" : "FAIL");
        fail += !hold;
    }
    printf("%d failures\n", fail);
    return fail != 0;
}
