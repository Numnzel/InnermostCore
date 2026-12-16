class LeverShotgun : UpgradeableWeapon {

	const MAIN_AMMO = "Shell";
	const MAIN_AMMO_USE = 1;
	const MAIN_AMMO_GIVE = 10;
	const ALT_AMMO_CONTROLLER = "WRCLSInternalShell";
	const ALT_AMMO = "InternalShell";
	const SFX_FIRE = "InnermostC/Weapon/LSShot";
	const SFX_LOAD = "InnermostC/Weapon/LSLoad";
	const UPG_B1_VAL = 3; // Loader capacity upgrade

	int chokeTimer;

	static const name weaponSprites[] = {

		'LSHO',
		'LSH2',
		'LSH7',
		'LSH8',
		'LSH9'
	};

	override void BeginPlay() {

		upgrades[0] = "LSUpgradeA1";
		upgrades[1] = "LSUpgradeA2";
		upgrades[2] = "LSUpgradeB1";
		upgrades[3] = "LSUpgradeB2";
		upgrades[4] = "LSUpgradeDuo";
		spriteRLoffs = 16;
	}

	override void AttachToOwner(Actor other) {

		Super.AttachToOwner(other);

		AddWeaponResourceController(ALT_AMMO_CONTROLLER);

		wrcontrollers[0].AddAmount(MAIN_AMMO_USE);

		if (Ammo1)
			Ammo1.MaxAmount = upgradeB1 ? 1 + UPG_B1_VAL : 1;
	}

	override void Tick() {

		Super.Tick();

		chokeTimer++;
	}

	// Logic by which update the weapon sprites
	override name GetWeaponSprite(int overlay) {

		name spr = "TNT1";

		if (overlay == OL_WP_ID)
			if (upgradeB1)
				spr = weaponSprites[1]; // Autoloader frame
			else
				spr = weaponSprites[0]; // Standard frame

		if (overlay == OL_WA_ID)
			if (upgradeA2)
				spr = weaponSprites[4]; // Cannon with muzzle and choke
			else if (upgradeA1)
				spr = weaponSprites[3]; // Cannon with muzzle
			else
				spr = weaponSprites[2]; // Standard cannon

		return spr;
	}

	action void A_FireLeverShotgun() {

		double spreadMult = 1.0;
		int numBullets = 7;

		if (invoker.upgradeA1) {
			numBullets += 3;
			spreadMult *= 1.4;
		}

		if (invoker.upgradeA2) {
			if (invoker.chokeTimer >= TICRATE * 2)
				spreadMult *= 0.5;
			if (invoker.chokeTimer >= TICRATE * 4)
				spreadMult *= 0.5;
		}

		A_FireBullets(5.6 * spreadMult, 0, numBullets, 5, "BulletPuff2");
		A_StartSound(SFX_FIRE, CHAN_WEAPON);
		A_AlertMonsters();
		A_GunFlash();
		invoker.wrcontrollers[0].RestartTimer();
		invoker.chokeTimer = 0;
	}

	action void A_AddShell(int amount) {

		int i = 0;

		// If I have space and ammo and I haven't finished the amount, keep loading
		while (invoker.Ammo1 && CountInv(ALT_AMMO) < invoker.Ammo1.MaxAmount && CountInv(MAIN_AMMO) >= 1 && i++ < amount)
			invoker.wrcontrollers[0].AddAmount(1, false); // The AddAmount function makes the exchange
	}

	default {

		weapon.selectionOrder 200;
		weapon.ammoType ALT_AMMO;
		weapon.ammoUse MAIN_AMMO_USE;
		weapon.ammoGive 0;
		weapon.ammoType2 MAIN_AMMO;
		weapon.ammoUse2 MAIN_AMMO_USE; // This ensures the weapon checks both so the weapon is selected if one ammo type is empty
		weapon.ammoGive2 MAIN_AMMO_GIVE;
		weapon.kickback 100;
		weapon.slotNumber 3;
		inventory.pickupmessage "You got the Lever Shotgun";
		obituary "%o got killed by %k's Lever Shotgun";

		+WEAPON.NOALERT;
		+WEAPON.AMMO_CHECKBOTH;
	}

	states {
		cache:
			LSHO A 0; // Sprite caching
			LSH2 A 0;
			LSH7 A 0;
			LSH8 A 0;
			LSH9 A 0;
		select:
			TNT1 A 0 { invoker.chokeTimer = 0; }
			goto Super::select;
		fireOverlay:
			TNT1 A 0 A_DrawWeaponSprite(OL_WA_ID);
			goto fire+1;
		fire:
			#### A 0 A_Overlay(OL_WA_ID, "fireOverlay");
			#### A 0 A_JumpIf(CountInv(ALT_AMMO) == 0 && CountInv(MAIN_AMMO) >= MAIN_AMMO_USE, "reload");
			#### A 4 {
				if (OverlayID() == OL_WP_ID)
					A_FireLeverShotgun();
			}
			#### B 3;
			#### C 2;
			#### D 7;
			#### D 0 A_JumpIf(CountInv(MAIN_AMMO) == 0 || CountInv(ALT_AMMO) > 0, "noreload");
			goto reload;
		noreload:
			#### D 3;
			#### C 4;
			#### B 2;
			#### A 1;
			goto ready;
		reload:
			#### E 0 A_JumpIf(invoker.upgradeB2, "reloadfour");
			#### E 3;
			#### F 3 {
				if (OverlayID() == OL_WP_ID)
					A_StartSound(SFX_LOAD, CHAN_WEAPON);
			}
			#### G 3 {
				if (OverlayID() == OL_WP_ID)
					A_AddShell(1);
			}
			#### FEHA 3;
			goto ready;
		reloadfour:
			#### I 3;
			#### J 3 {
				if (OverlayID() == OL_WP_ID)
					A_StartSound(SFX_LOAD, CHAN_WEAPON);
			}
			#### K 3;
			LSHO L 3 {
				if (OverlayID() == OL_WP_ID)
					A_AddShell(4);
			}
			LSHO M 3;
			#### NOP 3;
			goto ready;
	}
}
