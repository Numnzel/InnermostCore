class CeremonyShotgun : UpgradeableWeapon {

	const MAIN_AMMO = "Shell";
	const MAIN_AMMO_USE = 2;
	const MAIN_AMMO_USE2 = 1;
	const MAIN_AMMO_GIVE = 10;
	const ALT_AMMO = "CSHeat";
	const ALT_AMMO_CONTROLLER = "WRCCSHeat";
	const ALT_AMMO_USE = 250;
	const ALT_AMMO_GAIN = 100;
	const ALT_PROJECTILE = "FireMeteor";
	const ALT_GFX = "MeteorSmoke";
	const ALT_DIST = 32; // Distance to the end of the weapon cannons
	const ALT_XOFFS = 10; // Weapon cannons offset from the center
	const ALT2_AMMO = "CSEnergy";
	const ALT2_AMMO_CONTROLLER = "WRCCSEnergy";
	const ALT2_AMMO_USE = 400;
	const ALT2_AMMO_GAIN = 100;
	const ALT2_RANGE = 256; // Electrical discharge range
	const ALT2_PROJECTILE = "EnergyDischargeSpawner";
	const ALT3_CD = 3; // Alternative fire (Crossbow) cooldown in seconds
	const ALT3_PROJECTILE = "Harpoon";
	const OL_CB_ANIMF_S = 2; // Overlay Crossbow shot (opening) animation frames
	const OL_CB_ANIMF_R = 25; // Overlay Crossbow reload (close) animation frames
	const SFX_FIRE = "weapons/sshotf";
	const SFX_OPEN = "weapons/sshoto";
	const SFX_LOAD = "weapons/sshotl";
	const SFX_CLOSE = "weapons/sshotc";
	const SFX_CB_FIRE = "weapons/sshotf";
	const SFX_CB_READY = "weapons/sshotc";
	const SFX_CB_CHAIN = "weapons/sawidle";
	const SFX_CHAIN_TIME = 4;
	const GFX_ELEC_TIME = 2;
	const GFX_ELEC_CHANCE = 250;

	int sfxChainTimer;
	int altFireTimer;
	int elecSpriteFrameTimer;
	int elecFrame;
	Harpoon harpoon;
	WeaponResourceController WRCH;
	WeaponResourceController WRCE;

	static const name weaponSprites[] = {

		'CSHT',
		'CSH2',
		'CSH3',
		'CSH4',
		'CSH5',
		'CSH6',
		'CSH7',
		'CSH8'
	};

	override void BeginPlay() {

		upgrades[0] = "CSUpgradeA1";
		upgrades[1] = "CSUpgradeA2";
		upgrades[2] = "CSUpgradeB1";
		upgrades[3] = "CSUpgradeB2";
		upgrades[4] = "CSUpgradeDuo";
		spriteRLoffs = 16;
	}

	override void AttachToOwner(Actor other) {

		WRCH = WeaponResourceController(other.FindInventory(ALT_AMMO_CONTROLLER));
		WRCE = WeaponResourceController(other.FindInventory(ALT2_AMMO_CONTROLLER));

		if (!WRCH)
			WRCH = WeaponResourceController(other.GiveInventoryType(ALT_AMMO_CONTROLLER));

		if (!WRCE)
			WRCE = WeaponResourceController(other.GiveInventoryType(ALT2_AMMO_CONTROLLER));

		Super.AttachToOwner(other);
	}

	override void Tick() {

		Super.Tick();

		if (!owner) return;

		// Alt fire cooldown
		if (altFireTimer > 0) // if we're in cooldown..
			if (!harpoon || altFireTimer > (ALT3_CD * TICRATE) - OL_CB_ANIMF_S)
				if (--altFireTimer == 0) // only count down if the cooldown is inside the animation frames
					owner.A_StartSound(SFX_CB_READY, CHAN_AUTO);

		// Chain returning sound
		if (harpoon && harpoon.returning && ++sfxChainTimer == SFX_CHAIN_TIME) {

			owner.A_StartSound(SFX_CB_CHAIN, CHAN_AUTO);
			sfxChainTimer = 0;
		}

		// Energy discharge
		if (upgradeB2 && getAge() % 7 == 0 && owner.player.ReadyWeapon == self && WRCE.CheckAmount(ALT2_AMMO_USE))
			TryEnergyDischarge();
	}

	// Logic by which update the weapon sprites
	override name GetWeaponSprite(int overlay) {

		name spr = "TNT1";

		if (overlay == OL_WA_ID) {

			spr = weaponSprites[4]; // Wooden support (no crossbow)

			if (upgradeA1) {

				int timer = altFireTimer;

				if (timer == 0)
					spr = weaponSprites[5]; // Crossbow closed (ready)
				else if (timer < OL_CB_ANIMF_R || timer > (ALT3_CD * TICRATE) - OL_CB_ANIMF_S)
					spr = weaponSprites[6]; // Crossbow animation
				else
					spr = weaponSprites[7]; // Crossbow opened (empty)
			}
		}

		if (overlay == OL_WP_ID) {

			if (upgradeB2)
				if (WRCE.CheckAmount(ALT2_AMMO_USE))
					spr = weaponSprites[3];
				else
					spr = weaponSprites[2];
			else if (upgradeB1)
				spr = weaponSprites[1];
			else
				spr = weaponSprites[0];
		}

		return spr;
	}

	action void A_FireCeremonyShotgun() {

		A_FireBullets(11.2, 7.1, 20, 5, "BulletPuff2");
		A_StartSound(SFX_FIRE, CHAN_WEAPON);
		A_AlertMonsters();
		A_GunFlash();

		if (invoker.upgradeB2)
			invoker.WRCE.AddAmount(ALT2_AMMO_GAIN);

		if (invoker.upgradeB1) {

			invoker.WRCH.AddAmount(ALT_AMMO_GAIN, false);

			if (invoker.WRCH.CheckAmount(ALT_AMMO_USE)) {

				invoker.WRCH.RemoveAmount(ALT_AMMO_USE, false);
				invoker.TwinFire(ALT_PROJECTILE, ALT_DIST, ALT_XOFFS, true);
			}
		}
	}

	action void A_FireHarpoon() {

		if (!invoker.upgradeA1 || invoker.altFireTimer > 0 || invoker.CountInv(MAIN_AMMO) < MAIN_AMMO_USE2) return;

		invoker.altFireTimer = ALT3_CD * TICRATE;
		invoker.harpoon = Harpoon(A_FireProjectile(ALT3_PROJECTILE));
		TakeInventory(MAIN_AMMO, MAIN_AMMO_USE2);
		A_StartSound(SFX_CB_FIRE, CHAN_AUTO);
		A_AlertMonsters();
	}

	action void A_SpawnMeteorSmoke() {

		// Spawn smoke when enough heat to use twin meteors
		if (invoker.upgradeB1 && invoker.getAge() % 7 == 0 && invoker.WRCH.GetAmount() + ALT_AMMO_GAIN >= ALT_AMMO_USE)
			invoker.TwinFire(ALT_GFX, ALT_DIST, ALT_XOFFS/2, false);
	}

	void TwinFire(name projectile, int dist, double xoffs, bool autoaim = false) {

		if (!owner) return;

		FTranslatedLineTarget aim;
		double aimPitch = owner.pitch;
		double aimAngle = owner.angle;

		// Calculate autoaim if enabled
		if (autoaim)
			aimPitch = owner.BulletSlope(aim, ALF_CHECK3D|ALF_NOFRIENDS);

		for (int i = -1; i <= 1; i += 2) {

			Vector2 forward = owner.RotateVector((dist * cos(aimPitch), xoffs * i), aimAngle); // Front distance is adjusted with pitch
			double z = -dist * sin(aimPitch); // Height is like front distance, it also adjusts with pitch

			// TODO: Check if it spawns below ground, if so destroy it
			actor proj = owner.SpawnPlayerMissile(projectile, aimAngle, forward.x, forward.y, z, aim, false, true);

			if (proj && proj.speed > 0)
				proj.Vel3DFromAngle(proj.speed, aimAngle, aimPitch); // Set speed with angle and calculated pitch
		}
	}

	void TryEnergyDischarge() {

		Array<actor> targets;
		int targetsAmount = owner.LookForEnemiesEx(targets, ALT2_RANGE, true, true); // LookForEnemiesEx takes sight into consideration
		double closestDist = ALT2_RANGE;
		actor closest;

		if (targetsAmount == 0)
			return;

		// Get closest target
		for (int i = 0; i < targets.Size(); i++) {

			actor chosen = targets[i];
			double dist = owner.Distance2D(chosen);

			if (chosen.bFRIENDLY || dist >= closestDist)
				continue;

			closest = chosen;
			closestDist = dist;
		}

		if (!closest)
			return;

		actor discharge = Spawn(ALT2_PROJECTILE, closest.pos);

		if (discharge)
			WRCE.RemoveAmount(ALT2_AMMO_USE);
	}

	// Function to update weapon sprite frame
	action void A_SetSpriteFrameCoreGFX() {

		if (!invoker.upgradeB2) return;

		let psp = player.FindPSprite(PSP_WEAPON);

		if (!psp) return;

		// Show electricity frames if we have enough energy
		if (invoker.WRCE.GetAmount() >= ALT2_AMMO_USE) {

			if (invoker.elecSpriteFrameTimer == 0) {

				if (random(0, 255) > GFX_ELEC_CHANCE) {

					invoker.elecFrame = random(15, 25);
					invoker.elecSpriteFrameTimer = GFX_ELEC_TIME;
				}
				else invoker.elecFrame = 0;
			}
			else invoker.elecSpriteFrameTimer--;
		}
		else {

			invoker.elecFrame = 0;
			invoker.elecSpriteFrameTimer = 0;
		}

		psp.frame = invoker.elecFrame;
	}

	default {

		weapon.selectionOrder 100;
		weapon.ammoUse MAIN_AMMO_USE;
		weapon.ammoGive MAIN_AMMO_GIVE;
		weapon.ammoType MAIN_AMMO;
		weapon.ammoUse2 0;
		weapon.ammoType2 ALT_AMMO;
		weapon.kickback 200;
		weapon.slotNumber 3;
		inventory.pickupmessage "You got the Ceremony Shotgun";
		obituary "%o got killed by %k's Ceremony Shotgun";

		+WEAPON.NOALERT;
		+WEAPON.NOAUTOFIRE;
	}

	states {
		cache:
			CSHT A 0; // Sprite caching
			CSH2 A 0;
			CSH3 A 0;
			CSH4 A 0;
			CSH5 A 0;
			CSH6 A 0;
			CSH7 A 0;
			CSH8 A 0;
		ready:
			TNT1 A 0 A_DrawWeaponSprite(OL_WP_ID);
			#### A 0 A_Overlay(OL_WA_ID, "readyOverlay");
			#### A 1 {
				A_SetSpriteFrameCoreGFX();
				A_DrawWeaponSprite(OL_WP_ID);
				A_SpawnMeteorSmoke();
				A_WeaponReady();
			}
			wait;
		deselect:
			#### A 0 {
				if (invoker.harpoon)
					invoker.harpoon.Unlodge();
			}
			goto Super::deselect;
		fireOverlay:
			TNT1 A 0 A_DrawWeaponSprite(OL_WA_ID);
			goto fire+1;
		fire:
			#### A 0 A_Overlay(OL_WA_ID, "fireOverlay");
			#### A 3;
			#### B 0 {
				if (OverlayID() == OL_WP_ID)
					A_FireCeremonyShotgun();
			}
			#### B 2 A_DrawWeaponSprite(OL_WP_ID); // ???
			#### C 4;
			#### D 8 A_CheckReload;
			#### E 3;
			#### F 6 {
				if (OverlayID() == OL_WP_ID)
					A_StartSound(SFX_OPEN, CHAN_WEAPON);
			}
			#### GI 3;
			#### J 8 {
				if (OverlayID() == OL_WP_ID)
					A_StartSound(SFX_LOAD, CHAN_WEAPON);
			}
			#### K 3;
			#### L 3 {
				if (OverlayID() == OL_WA_ID)
					A_DrawWeaponSprite(OL_WA);
			}
			#### M 6 {
				if (OverlayID() == OL_WP_ID)
					A_StartSound(SFX_CLOSE, CHAN_WEAPON);
			}
			#### NO 4;
			#### A 3 {
				if (OverlayID() == OL_WA_ID)
					A_DrawWeaponSprite(OL_WA_ID);
			}
			#### A 0 A_ClearOverlays(OL_WA_ID, OL_WA_ID);
			#### A 0 A_ReFire();
			goto ready;
		altfireOverlay:
			TNT1 A 0 A_DrawWeaponSprite(OL_WA_ID);
			goto altfire+1;
		altfire:
			#### A 0 {
				if (invoker.harpoon)
					invoker.harpoon.Unlodge();
				else
					A_FireHarpoon();
			}
			goto ready;
		flash:
			TNT1 A 4 bright A_Light1;
			TNT1 A 3 bright A_Light2;
			goto lightDone;
		spawn:
			SGN2 A -1;
			stop;
	}
}
