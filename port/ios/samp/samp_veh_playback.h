// PORT-ONLY VEHPLAY_V1: remote driven vehicle playback. No engine types, so tests/veh_playback_test.cpp runs it on a host.
// Units: seconds for times, metres for positions, metres per tick (1/50 s, GTA move speed) for velocities.
// No libsamp source: libsamp ba17472 applies the raw packet position with no prediction (runtime_bridge.c apply_position_r5).
#pragma once
#include <math.h>

struct SampVehPlay
{
    int valid;
    float pos[3], vel[3], q[4]; // latest packet, q is wire wxyz
    float vz;                   // filtered vertical velocity
    float turn;                 // yaw rate, rad/s, counter-clockwise seen from above
    float lead;                 // slew-limited ping lead, s
    double arrival;             // local arrival time of the latest packet
    double sent;                // its time on the sender's timeline (arbitrary origin)
    double offset;              // smoothed arrival - sent
};

static const float SAMP_VP_LEAD_MAX = 0.5f;     // VEHLEAD_V2 cap, 25 ticks
static const float SAMP_VP_HORIZON_MAX = 0.75f; // lead cap + 0.25 s of missing packets
static const float SAMP_VP_LEAD_SLEW = 0.1f;    // s of lead per s: a ping step is spread out
static const float SAMP_VP_OFFSET_GAIN = 0.05f; // arrival jitter filter
static const float SAMP_VP_TURN_MAX = 2.0f;     // rad/s
static const float SAMP_VP_GAIN = 0.05f;        // per tick, applied to velocity and again to x/y position

static inline float samp_vp_clamp(float v, float lo, float hi) { return v < lo ? lo : (v > hi ? hi : v); }

// lead_s: the ping lead wanted now
static inline void samp_vp_packet(SampVehPlay *s, const float pos[3], const float vel[3], const float q[4], double arrival, float lead_s)
{
    lead_s = samp_vp_clamp(lead_s, 0.0f, SAMP_VP_LEAD_MAX);
    bool reset = !s->valid;
    double dt = 0.0, gap = 0.0;
    float speed = 0.0f, prevSpeed = 0.0f;
    if (!reset)
    {
        gap = arrival - s->arrival;
        const float dx = pos[0] - s->pos[0], dy = pos[1] - s->pos[1], dz = pos[2] - s->pos[2];
        const float dist = sqrtf(dx * dx + dy * dy + dz * dz);
        speed = sqrtf(vel[0] * vel[0] + vel[1] * vel[1] + vel[2] * vel[2]) * 50.0f;
        prevSpeed = sqrtf(s->vel[0] * s->vel[0] + s->vel[1] * s->vel[1] + s->vel[2] * s->vel[2]) * 50.0f;
        const float mean = 0.5f * (speed + prevSpeed);
        // the sender's interval from how far it moved; a slow car gives no usable estimate
        dt = mean > 2.0f ? dist / mean : gap;
        if (gap > 0.5 || dt > gap + 0.5 || (dist > 8.0f && dist > 3.0f * mean * (float)(gap + 0.1))) reset = true;
    }
    if (!reset)
    {
        s->sent += dt;
        const double raw = arrival - s->sent;
        if (fabs(raw - s->offset) > 0.5) reset = true;
        else s->offset += SAMP_VP_OFFSET_GAIN * (raw - s->offset);
    }
    if (reset)
    {
        s->sent = 0.0;
        s->offset = arrival;
        s->turn = 0.0f;
        s->vz = vel[2];
        s->lead = lead_s;
    }
    else
    {
        const float step = SAMP_VP_LEAD_SLEW * (float)gap;
        s->lead += samp_vp_clamp(lead_s - s->lead, -step, step);
        s->vz += 0.2f * (vel[2] - s->vz);
        const float cross = s->vel[0] * vel[1] - s->vel[1] * vel[0];
        const float dot = s->vel[0] * vel[0] + s->vel[1] * vel[1];
        // a reversal (dot <= 0) is not a turn
        if (speed > 2.0f && prevSpeed > 2.0f && dot > 0.0f && dt > 0.01)
            s->turn += 0.3f * (samp_vp_clamp(atan2f(cross, dot) / (float)dt, -SAMP_VP_TURN_MAX, SAMP_VP_TURN_MAX) - s->turn);
        else if (speed <= 2.0f || dot <= 0.0f)
            s->turn = 0.0f;
    }
    for (int i = 0; i < 3; i++) { s->pos[i] = pos[i]; s->vel[i] = vel[i]; }
    for (int i = 0; i < 4; i++) s->q[i] = q[i];
    s->arrival = arrival;
    s->valid = 1;
}

// where the vehicle should be at `now`; returns the extrapolation horizon in seconds
static inline float samp_vp_target(const SampVehPlay *s, double now, float pos[3], float vel[3], float q[4])
{
    const float raw = s->lead + (float)(now - (s->sent + s->offset));
    const float h = samp_vp_clamp(raw, 0.0f, SAMP_VP_HORIZON_MAX);
    const float angle = s->turn * h;
    const float c = cosf(angle), sn = sinf(angle);
    float a = h, b = 0.0f; // integral of the rotating velocity over the horizon
    if (fabsf(s->turn) > 0.001f) { a = sn / s->turn; b = (1.0f - c) / s->turn; }
    pos[0] = s->pos[0] + 50.0f * (a * s->vel[0] - b * s->vel[1]);
    pos[1] = s->pos[1] + 50.0f * (a * s->vel[1] + b * s->vel[0]);
    pos[2] = s->pos[2] + 50.0f * h * s->vz;
    const float live = raw < SAMP_VP_HORIZON_MAX ? 1.0f : 0.0f; // packets stopped: hold
    vel[0] = live * (c * s->vel[0] - sn * s->vel[1]);
    vel[1] = live * (sn * s->vel[0] + c * s->vel[1]);
    vel[2] = live * s->vz;
    // heading turns with the velocity. SampVehWriteQuaternion builds the basis from the conjugate, hence the order and sign
    const float hw = cosf(angle * 0.5f), hz = -sinf(angle * 0.5f);
    const float w = s->q[0], x = s->q[1], y = s->q[2], z = s->q[3];
    q[0] = w * hw - z * hz;
    q[1] = x * hw + y * hz;
    q[2] = y * hw - x * hz;
    q[3] = z * hw + w * hz;
    return h;
}

// Gradual reconciliation for one frame of `ticks`. Returns 1 for a snap (caller writes target and vel), else 0:
// caller writes outPos (x/y nudged) and outVel.
static inline int samp_vp_reconcile(const float cur[3], const float target[3], const float vel[3], float ticks, float outPos[3], float outVel[3])
{
    const float speed = sqrtf(vel[0] * vel[0] + vel[1] * vel[1] + vel[2] * vel[2]);
    const float wide = 8.0f + 10.0f * sqrtf(vel[0] * vel[0] + vel[1] * vel[1]); // VEHSMOOTH_V1 bound
    float e[3];
    for (int i = 0; i < 3; i++) e[i] = target[i] - cur[i];
    if (fabsf(e[0]) > wide || fabsf(e[1]) > wide || fabsf(e[2]) > 3.0f)
    {
        for (int i = 0; i < 3; i++) { outPos[i] = target[i]; outVel[i] = vel[i]; }
        return 1;
    }
    const bool rest = speed < 0.01f && fabsf(e[0]) < 0.05f && fabsf(e[1]) < 0.05f && fabsf(e[2]) < 0.05f;
    float corr[3] = { 0.0f, 0.0f, 0.0f };
    if (!rest)
        for (int i = 0; i < 3; i++) corr[i] = e[i] * SAMP_VP_GAIN;
    const float len = sqrtf(corr[0] * corr[0] + corr[1] * corr[1] + corr[2] * corr[2]);
    const float cap = 0.5f * speed > 0.1f ? 0.5f * speed : 0.1f;
    const float k = len > cap ? cap / len : 1.0f;
    const float t = samp_vp_clamp(ticks, 0.0f, 3.0f);
    for (int i = 0; i < 3; i++)
    {
        outVel[i] = vel[i] + corr[i] * k;
        outPos[i] = cur[i] + (i < 2 ? corr[i] * k * t : 0.0f); // z is left to suspension and collision
    }
    return 0;
}
