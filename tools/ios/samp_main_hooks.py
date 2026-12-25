def _hook(path, head, decl, call):
    s = open(path).read()
    assert s.count(head) == 1, "hook anchor missing: " + head
    i = s.index("{", s.index(head)) + 1
    s = s[:i] + chr(10) + "    " + call + s[i:]
    s = s.replace(head, decl + chr(10) + head)
    open(path, "w").write(s)
    print("hooked", path)
_hook("src/Game/Weapons/Weapon.cpp", "void CWeapon::DoBulletImpact(",
      'extern "C" void SampBulletImpactHook(int, void *, void *, const float *, const float *, const float *);',
      "SampBulletImpactHook((int)m_eWeaponType, (void *)pEntity, (void *)pHitEntity, (const float *)pShotOrigin, (const float *)pShotTarget, pHitEntity ? (const float *)&pColPoint->GetPosition() : 0);")
_hook("src/Game/Event/Events.cpp", "void CPedDamageResponseCalculator::ComputeDamageResponse(",
      'extern "C" bool SampDamageResponseHook(const void *, float, int, int, void *);',
      "if (SampDamageResponseHook((const void *)m_pInflictor, m_fRawDamage, (int)m_eHitZone, (int)m_eWeaponUsed, (void *)pVictim)) return;")
_tp = "src/Game/Task/TaskAttack.h"
_ts = open(_tp).read()
_ta = "void SetBurstLength(int16 nBurstLength) { m_nBurstLength = nBurstLength; }"
assert _ts.count(_ta) == 1, "aim target anchor missing"
open(_tp, "w").write(_ts.replace(_ta, _ta + chr(10) + "    void SampSetTarget(const CVector &v) { m_vecCoords = v; }"))
print("aim target setter added")
_hook("src/Game/Vehicles/Vehicle.cpp", "CEntity *CVehicle::GetPlaneWeaponFiringStatus(",  # PORT-ONLY VEHGUN_V1
      'extern "C" int SampVehicleFireHook(const void *);',  # PORT-ONLY VEHGUN_V1
      "int sf = SampVehicleFireHook((const void *)this); if (sf >= 0) { bFireGun = sf == 1; iFireOrdnance = sf == 2 ? ORDNANCE_TYPE_PRIMARY : ORDNANCE_TYPE_NONE; return NULL; }")  # PORT-ONLY VEHGUN_V1 PORT-ONLY VEHROCKET_V1
_ga = "void SetFromScriptCommand(const bool b) { m_bFromScriptCommand = b; }"  # PORT-ONLY DRIVEBY_V2
_ts = open(_tp).read()  # PORT-ONLY DRIVEBY_V2
assert _ts.count(_ga) == 1, "driveby target anchor missing"  # PORT-ONLY DRIVEBY_V2
open(_tp, "w").write(_ts.replace(_ga, _ga + chr(10) + "    void SampSetTarget(const CVector &v) { m_vecCoords = v; } // PORT-ONLY DRIVEBY_V2"))  # PORT-ONLY DRIVEBY_V2
print("driveby target setter added")  # PORT-ONLY DRIVEBY_V2
_wp = "src/Game/Task/TaskPlayer.cpp"  # PORT-ONLY WALK_V1
_ws = open(_wp).read()  # PORT-ONLY WALK_V1
_wa = "    if (pPad->GetPedWalk() && moveBlendRatio > 1.0f)\n        moveBlendRatio = 1.0f;\n"  # PORT-ONLY WALK_V1
assert _ws.count(_wa) == 1, "walk clamp anchor missing"  # PORT-ONLY WALK_V1
open(_wp, "w").write(_ws.replace(_wa, ""))  # PORT-ONLY WALK_V1
print("walk clamp removed")  # PORT-ONLY WALK_V1
for _bp, _ba, _bx in (("src/Game/Vehicles/Bike.cpp", "    case STATUS_PHYSICS:\n    case STATUS_GHOST:\n        CCarAI::UpdateCarAI(this);\n", ""), # PORT-ONLY VEHSTATUS_V2
                     ("src/Game/Vehicles/Bmx.cpp", "    case STATUS_PHYSICS:\n        CCarAI::UpdateCarAI(this);\n", "        m_fControlPedaling = 0.0f; // PORT-ONLY VEHSTATUS_V2\n")): # PORT-ONLY VEHSTATUS_V2
    _bs = open(_bp).read() # PORT-ONLY VEHSTATUS_V2
    assert _bs.count(_ba) == 1, "remote bike anchor missing: " + _bp # PORT-ONLY VEHSTATUS_V2
    _bn = ("    case STATUS_PLAYER_REMOTE: // PORT-ONLY VEHSTATUS_V2\n" # PORT-ONLY VEHSTATUS_V2
           "        nProcContFlags += BIKE_PROCCONT_HELD_UPRIGHT; // PORT-ONLY VEHSTATUS_V2\n" # PORT-ONLY VEHSTATUS_V2
           "        m_nBikeFlags.bWheelieForCamera = false; // PORT-ONLY VEHSTATUS_V2\n" # PORT-ONLY VEHSTATUS_V2
           "        m_nBikeFlags.bGettingPickedUp = false; // PORT-ONLY VEHSTATUS_V2\n" # PORT-ONLY VEHSTATUS_V2
           + _bx + # PORT-ONLY VEHSTATUS_V2
           "        break; // PORT-ONLY VEHSTATUS_V2\n") # PORT-ONLY VEHSTATUS_V2
    open(_bp, "w").write(_bs.replace(_ba, _bn + _ba)) # PORT-ONLY VEHSTATUS_V2
    print("remote bike case added", _bp) # PORT-ONLY VEHSTATUS_V2
# PORT-ONLY TPAD_V1: controller touchpad aim in the aim cameras (on foot, sniper, rocket, car drive-by)
_cp = "src/Game/Core/Camera.cpp"
_cs = open(_cp).read()
_gc = """{ // PORT-ONLY TPAD_V1
        CPed *gp = CamTargetEntity && CamTargetEntity->GetIsTypePed() ? (CPed *)CamTargetEntity : NULL;
        CVehicle *gv = gp && gp->m_nPedFlags.bInVehicle ? gp->m_pMyVehicle : NULL;
        bool car = !gv || (gv->GetBaseVehicleType() == VEHICLE_TYPE_CAR && gv->GetVehicleType() != VEHICLE_TYPE_HELI && gv->GetVehicleType() != VEHICLE_TYPE_PLANE);
        float tyaw, tpitch;
        if (gp && gp->IsPlayer() && car && !CPad::GetPad(0)->DisablePlayerControls && samp_ios_tpad_take(&tyaw, &tpitch))
        {
            Beta += tyaw * (FOV / 70.0f);
            Alpha += tpitch * (FOV / 70.0f);
            ACQUIRED_FREEAIM_INCAR_IDLE_COUNTER = 0; // the driver's recentre must not fight the touchpad
        }
    }
    """
for _fn in ("void CCam::Process_AimWeapon(", "void CCam::Process_M16_1stPerson(", "void CCam::Process_Rocket("):
    assert _cs.count(_fn) == 1, "touchpad camera anchor missing: " + _fn
    _i = _cs.index("ClipBeta();", _cs.index(_fn))
    _cs = _cs[:_i] + _gc + _cs[_i:]
_ga1 = "static int32 ACQUIRED_FREEAIM_INCAR_IDLE_COUNTER = 0;"
assert _cs.count(_ga1) == 1, "touchpad declaration anchor missing"
_cs = _cs.replace(_ga1, _ga1 + chr(10) + 'extern "C" int samp_ios_tpad_take(float *, float *); // PORT-ONLY TPAD_V1')
open(_cp, "w").write(_cs)
print("touchpad aim added")
p = "src/Game/Core/Main.cpp"
t = open(p).read()
a = "    CGame::Process();\n"
b = "    CHud::Draw();\n"
assert t.count(a) == 1 and t.count(b) == 1, "hook lines not unique"
t = t.replace(a, "    SampNetTick();\n" + a).replace(b, "    SampNetDraw();\n" + b)
t = "void SampNetTick();\nvoid SampNetDraw();\n" + t
t += '\n#include "../Peds/population.h"\n'
t += '#include "../Peds/copped.h"\n'
t += '#include "Pools.h"\n'
import os as _os
t += '#define SAMP_RUN ' + chr(34) + _os.environ.get('GITHUB_RUN_NUMBER', '0') + '-' + _os.environ.get('GITHUB_SHA', 'local')[:9] + chr(34) + chr(10)
t += '#include "../Control/carctrl.h"\n'
t += '#include "../Vehicles/Vehicle.h"\n'
t += '#include "../Task/TaskCar.h"\n'
t += '#include "../Task/TaskCarAccessories.h"\n'
t += '#include "../Task/TaskCarUtils.h"\n'
t += '#include "../Objects/Object.h"\n'
t += '#include "../Objects/CutsceneObject.h"\n'
t += '#include "../Control/pickups.h"\n'
t += '#include "../Renderer/Sprite.h"\n'
t += '#include "../Renderer/sprite2d.h"\n'
t += '#include "../RwStuff/TxdStore.h"\n'
t += '#include "../Peds/PedIntelligence.h"\n'
t += '#include "../Weapons/WeaponInfo.h"\n'
t += '#include "../Core/player.h"\n'
t += '#include "../Animation/AnimManager.h"\n'
t += '#include "../FrontEnd/Radar.h"\n'
t += '#include "../Renderer/weather.h"\n'
t += '#include "Clock.h"\n'
t += '#include "../Task/TaskAnims.h"\n'
t += '#include "../Event/Events.h"\n'
t += '#include "../Task/TaskJumpFall.h"\n'
t += '#include "../Task/TaskBasic.h"\n'
t += '#include "../Control/cheat.h"\n'
t += '#include "../FrontEnd/hud.h"\n'
t += '#include "SampGame.inc"\n'
open(p, "w").write(t)
h = "src/Game/Renderer/Streaming.h"
s = open(h).read()
k = "static void RequestSpecialModel(int32 index, const char *pName, int32 flags);"
assert s.count(k) == 1, "RequestSpecialModel declaration not found"
s = s.replace(k, k + " static bool SampHasExtraObject(const char *pName);")
open(h, "w").write(s)
print("Main.cpp hooked")
# PORT-ONLY DRVAIM_V1: a remote driver's drive-by auto-aim runs as that driver (libsamp runtime_bridge.c:16911)
_dp = "src/Game/Weapons/Weapon.cpp" # PORT-ONLY DRVAIM_V1
_ds = open(_dp).read() # PORT-ONLY DRVAIM_V1
_dh = "bool CWeapon::FireInstantHitFromCar(CVehicle *pVehicle," # PORT-ONLY DRVAIM_V1
_da = "DoDriveByAutoAiming(FindPlayerPed(), pVehicle, &vecShotOrigin, &vecShotVector, false);" # PORT-ONLY DRVAIM_V1
assert _ds.count(_dh) == 1 and _ds.count(_da) == 1, "drive-by aim anchor missing" # PORT-ONLY DRVAIM_V1
_ds = _ds.replace(_da, "DoDriveByAutoAiming((CEntity *)SampDriveByAimer(pVehicle->pDriver, FindPlayerPed()), pVehicle, &vecShotOrigin, &vecShotVector, false);") # PORT-ONLY DRVAIM_V1
_ds = _ds.replace(_dh, 'extern "C" void *SampDriveByAimer(void *, void *);' + chr(10) + _dh) # PORT-ONLY DRVAIM_V1
open(_dp, "w").write(_ds) # PORT-ONLY DRVAIM_V1
print("drive-by aim hooked") # PORT-ONLY DRVAIM_V1
