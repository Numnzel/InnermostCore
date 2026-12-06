class Harpoon : Actor {

	const TTL = 1;
	const RETURN_RADIUS = 24.0;
	const REACH = 512.0;
	const REACH_HY_MULT = 1.5; // reach hysteresis (multiplier)
	const OBJ_ZOFFS = 4; // typically 8 (player AttackZOffset)
	const LAUNCH_ZOFFS = 0; // typically 8 (player AttackZOffset)
	const DECCEL_MIN = 0.4; // min speed multiplier
	const LODGED_TIME = 4; // seconds
	const RIP_TICS = 5;
	const PUSH_FORCE = 10;
	const PUSH_VFORCE = 6;
	const HARPOON_DMG = 8;
	const DMG1_MAX_MULT = 4;
	const DMG1_MULT = 2;
	const SLAB2_PITCH = 80;
	const SFX_CATCH = "weapons/sshotl";

	vector3 objectivePos;
	vector3 posToObjOffs;
	int deathTimer; // this timer ensures it doesn't dissapear in the view
	int lodgedTimer;
	int ripTimer;
	bool returning;
	bool lodged;
	vector2 lodgedPosOffs;
	double lodgedZOffs;
	double lodgedAngleOffs;
	Actor victim;
	Vector3 playerPos;

	override void BeginPlay() {

		deathTimer = TTL;
		lodgedTimer = LODGED_TIME * TICRATE;
		ripTimer = RIP_TICS;
	}

	override void PostBeginPlay() {

		objectivePos = pos + (vel.unit() * REACH);
	}

	override void Tick() {

		super.Tick();

		if (!target || target.health <= 0) return;

		UpdatePlayerPos();
		vector3 posToPlayerOffs = playerPos - pos;

		// check if we reach max distance
		if (!returning) {

			posToObjOffs = (objectivePos.x - pos.x, objectivePos.y - pos.y, (objectivePos.z - pos.z) + OBJ_ZOFFS);

			if ((REACH - posToObjOffs.length()) / REACH >= 0.9)
				StartReturn();
		}

		if (returning) {

			// update movement objective if returning
			posToObjOffs = posToPlayerOffs;

			// turn to target backwards
			double desired = (AngleTo(target) + 180) % 360;
			double current = ((angle % 360) + 360) % 360;
			double delta = ((desired - current + 540) % 360) - 180;

			angle += max(-10, min(10, delta));

			// destroy once returned
			if (posToPlayerOffs.length() < RETURN_RADIUS && deathTimer-- <= 0) {

				//target.A_StartSound(SFX_CATCH, CHAN_WEAPON);
				Destroy();
			}
		}

		// movement logic depending if lodged
		double deccelMult = returning ? -(min(1.0, posToObjOffs.length() / REACH)) + 1.0 : (posToObjOffs.length() / REACH);

		if (lodged) {

			// return if time ends, no victim or it died, or out of sight, FOV or reach // TODO: Maybe CheckIfInTargetLOS is not the right function, consider LineTrace.
			if (--lodgedTimer == 0 || !victim || victim && victim.health <= 0 || !CheckIfInTargetLOS(180, CLOFF_JUMPOBJECT|JLOSF_TARGETLOS, REACH * REACH_HY_MULT))
				Unlodge();

			A_Stop;

			// rotate position in relation to victim angle
			vector2 offset = victim.RotateVector(lodgedPosOffs, victim.Angle);

			// update position and angle while lodged
			SetOrigin((victim.pos.X + offset.X, victim.pos.Y + offset.Y, victim.pos.Z + lodgedZOffs), true);
			angle = victim.angle + lodgedAngleOffs;
		}
		else {

			// adjust speed
			// normalized direction times maximum speed (launch speed) times decceleration multiplier based on traveled distance (slower when far)
			vel = posToObjOffs.Unit() * speed * (max(DECCEL_MIN, deccelMult));
		}
	}

	// detect collisions with actors
	override int SpecialMissileHit(Actor victim) {

		// conditions by which ignore the victim and keep our course
		if (returning || lodged || lodgedTimer < LODGED_TIME * TICRATE || target && victim == target || !victim.bSOLID)
			return MHIT_PASS;

		// conditions by which stop and return
		if (victim.bSHOOTABLE && !victim.bFRIENDLY) {

			if (!TryLodge(victim)) // if killed continue, if not keep penetrating
				return MHIT_PASS;

			Lodge(victim);
		}
		else StartReturn(); // return if incompatible

		return MHIT_PASS;
	}

	// detect collisions with map geometry
	override int SpecialBounceHit(Actor bounceMobj, Line bounceLine, readonly<SecPlane> bouncePlane, bool is3DFloor) {

		StartReturn(); // return if hit geometry

		return MHIT_PASS;
	}

	void StartReturn() {

		returning = true;
		bNOCLIP = true;
	}

	void UnlodgePush(int force, int vforce, bool towards = false) {

		if (victim && target) {

			if (victim.bBOSS || victim.bDONTTHRUST)
				return;

			Vector3 direction = target.Vec3To(victim).Unit();
			int dirforce = towards ? -force : force;
			dirforce *= 400.0 / max(200, victim.mass);

			// Push horizontally:
			victim.vel.xy += direction.xy * dirforce;

			// Push vertically:
			if (!victim.bFLOAT)
				victim.vel.z += vforce;
			else
				victim.vel.z += direction.z * dirforce;
		}
	}

	// returns true if victim is alive after recieving damage and the rip timer has ended, else false
	bool TryLodge(Actor victim) {

		if (victim.health <= 0) // if victim is already dead, stop trying to lodge
			return false;

		if (ripTimer == RIP_TICS) // deal damage only one time, at the first instance of trying to lodge
			HarpoonDamage(victim, 2.0);

		if (victim.health <= 0 || --ripTimer > 0) // if victim died, stop trying to lodge and continue
			return false;

		return true;
	}

	void Lodge(Actor victim) {

		lodged = true;

		// store victim and first lodged position data, needed to do transformations relative to the victim
		self.victim = victim;
		lodgedPosOffs = target.RotateVector((pos.xy - victim.pos.xy), -victim.angle);
		lodgedZOffs = pos.z - victim.pos.z;
		lodgedAngleOffs = angle - victim.angle;
	}

	void Unlodge() {

		if (!lodged) return;

		lodged = false;

		StartReturn();

		if (victim && victim.health > 0) {

			HarpoonDamage(victim);
			UnlodgePush(PUSH_FORCE, PUSH_VFORCE, true);
		}
	}

	void A_SpawnChain() {

		if (!target) return;

		int slabLength = 5;

		UpdatePlayerPos();
		Vector3 dist = playerPos - pos;
		Vector3 chainDir = dist.Unit();
		double chainLength = dist.Length();
		Vector3 slabOffset = chainDir * slabLength;
		int slabsRequired = chainLength / slabOffset.Length();

		for (int i = 1; i < slabsRequired; i++) {

			Vector3 slabPos = pos + (slabOffset * i);
			Actor slab = Spawn("Chain", slabPos);
			slab.angle = AngleTo(target) - 90;

			if (i % 2 == 0)
				slab.A_SetPitch(SLAB2_PITCH);
		}
	}

	void UpdatePlayerPos() {

		playerPos = (target.pos.x, target.pos.y, target.pos.z + (target.height / 2.0) + LAUNCH_ZOFFS);
	}

	void HarpoonDamage(actor victim, double mult = 1.0) {

		if (!victim || !target) return;

		victim.DamageMobj(self, target, mult * DMG1_MULT * random(HARPOON_DMG, HARPOON_DMG * DMG1_MAX_MULT), 'Normal', DMG_THRUSTLESS);
		AlertVictim(victim);
	}

	void AlertVictim(Actor victim) {

		if (!victim || !target) return;

		if (!victim.target && victim.CurState == victim.SpawnState) {

			victim.target = target;
			victim.SetStateLabel('See');
		}
	}

	default {

		speed 55;
		radius 6;
		height 8;
		scale 0.25;

		PROJECTILE;
		+BOUNCEONWALLS;
		+BOUNCEONFLOORS;
		+BOUNCEONCEILINGS;
	}

	states {

		spawn:
			CSHP B 1 A_SpawnChain();
			loop;
		death:
			TNT1 A 0;
			stop;
	}
}

class Chain : Actor {

	default {

		xscale 0.35;
		yscale 0.15;

		+NOGRAVITY;
		+NOBLOCKMAP;
		+FLATSPRITE;
	}

	states {

		spawn:
			CSCH C 2;
			stop;
	}
}