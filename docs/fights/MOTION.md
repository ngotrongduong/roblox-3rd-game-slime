# Fight motion (the owner, 2026-11-25: lively fights, not slimes standing and trading blows)

Client drawing only: the server (`shared/Combat.luau`) still decides every blow, dodge, skill and death and when it lands.
The moves are data in `src/shared/ConfigMoves.luau` (`Config.Moves`), sampled by `src/shared/FightMoves.luau` (tested
in `tests/spec/fight_moves.luau`) and played by `src/client/ZombieFight.luau` in its one motion loop. A move is a layer
(`SlimeActor.layer`) drawn over the body's root: the root stays where the fight logic reads it, so lunges, knock-backs,
side-steps and walks keep working under the move. Offsets are in body heights, turns in turns, about the body's middle.

## How a move is chosen

- By the moment (attack, charge, ultimate, cast, dodge, hit, knock, move, wait, cheer) and the fighter: attacks by the
  weapon family it holds (`SlimeWeapon.familyOf`: sword, shield, bow, focus, staff, kit), else melee or shot by its way.
- A monster of look size `HeavySize` (1.8) or more is heavy: its own lists (no flips), arcs `HeavyUp` as high, timed
  moves `HeavySlow` as long. Smaller monsters use the light lists, flips and all.
- Out of its list a fighter picks by its id's hash plus its move count, never the same move twice running.
- An attack starts at its "aim" and reaches its `hit` key exactly as the blow lands (wind-up + contact). A move cut
  short fades into the next over `BlendSeconds`. At its end the body faces its foe again.
- Only a body on screen within `Config.Zombies.DrawDistance` starts a move. No new particle systems: a landing's dust
  is the existing `burst.cghow_dust_shockwave`.

## The moves

| Move | Looks like | When | Who |
| --- | --- | --- | --- |
| lungeCut | crouch, lunge with a lean | attack | sword, shield, melee slimes and monsters, heavy |
| leapSlam | jump arc onto the foe, squash and dust | attack | sword, shield, melee |
| spinCut | a full turn while lunging | attack | sword, melee |
| dashThrough | slides past the foe, turns back | attack | sword, melee |
| risingCut | hops up after the blow | attack | sword, melee |
| doubleHop | two hops in, the second lands the blow | attack | sword, shield, melee |
| shieldBash | leans back, rams forward | attack | shield |
| backStepShot | hops back, fires with recoil | attack | bow, staff, kit, shot |
| strafeShot | hops to the side, fires | attack | bow, focus, kit, shot |
| jumpShot | fires at the top of a jump | attack | bow, focus, kit, shot |
| kneelShot | crouched, fires with recoil | attack | every ranged, heavy shot |
| spinCast | rises turning, casts | attack | focus, staff |
| heavySlam | rears up, slams down with dust | attack | heavy melee |
| heavyCharge | pulls back, charges with dust | attack | heavy melee |
| heavyShot | rears, spits | attack | heavy shot |
| crouchTremble | squats and trembles | skill charge | everyone |
| floatTurn | floats up slowly turning | skill charge | light |
| gather | sinks, then swells | skill charge | everyone |
| leapHang | leaps high, hangs, slams with dust | ultimate charge (wind-up 0.9 s+ or a boss burst) | everyone (heavy: low) |
| thrust | thrusts forward | cast, single | everyone |
| slamCast | hops and slams, dust | cast, area | everyone |
| raise | rises leaning back | cast, team / guard / taunt | everyone |
| healBloom | rises turning once | heal | healers |
| sideRoll | a full roll to the side it steps | dodge | light |
| backFlip | back-flip | dodge | light |
| duck | flat squash | dodge | everyone |
| hopOver | forward flip over the blow | dodge | light |
| shuffle | small lean aside | dodge | heavy |
| flinch | small lean back | hit | light |
| leanSlide | slides back leaning | hit | light |
| stagger | rocks | hit, crit | heavy |
| tumble | thrown back, one backward tumble, bounce, on its back, gets up | crit or strong skill | light |
| tumbleTwice | the same with two turns | crit or strong skill | light |
| dashIn | leans into a dash | moving | fighters the client moves |
| flankHop | two hops round to the flank, leaning | moving | fighters the client moves |
| retreatHop | hops back facing the foe | moving | fighters the client moves |
| readyHop | a hop to the side and back | after its blow, waiting | light fighters the server walks |
| cheerFlip / cheerSpin / cheerTwirl | front flip, spin, side twirl | victory | the winning squad |

## Monster clips still to make in Blender

Rigged monsters (`ClipRig`) have only Attack, Hit and Die; the moves above move their root, the bones keep these.
Clips that would make them much better, not made yet:

- **Cast**: arms or head up, a push forward (skills, heals).
- **Charge**: a long loop of gathering, trembling (skill wind-ups, ultimates).
- **Leap / Land**: take-off crouch, airborne tuck, a heavy landing (leapSlam, leapHang, heavySlam).
- **Dodge**: a sidestep or duck with the body (dodges).
- **Knockdown / GetUp**: thrown on the back, lying, getting up (tumble; today the root turns the whole rig).
- **Stagger**: a heavy body rocking (big monsters' hit).
- **Roar / Victory**: a boss's taunt and a win.
