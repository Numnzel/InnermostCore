class UpgradeableWeapon : weapon abstract {

	const OL_WP = 0;
	const OL_WA = 1;
	const OL_WA2 = 2;
	const OL_WA3 = 3;
	const OL_WA4 = 4;
	const OL_WP_ID = 1; // Overlay ID Weapon Primary
	const OL_WA_ID = -10; // Overlay ID Weapon Alt
	const OL_WA2_ID = -20; // Overlay ID Weapon Alt (2)
	const OL_WA3_ID = -30; // Overlay ID Weapon Alt (3)
	const OL_WA4_ID = -40; // Overlay ID Weapon Alt (4)

	bool upgradeA1;
	bool upgradeA2;
	bool upgradeB1;
	bool upgradeB2;
	bool upgradeDuo;
	name upgrades[5];
	bool discovered;
	int spriteRLoffs;
	Array<WeaponResourceController> wrcontrollers;

	override void AttachToOwner(Actor other) {

		Super.AttachToOwner(other);

		upgradeA1 = other.CountInv(upgrades[0]);
		upgradeA2 = other.CountInv(upgrades[1]);
		upgradeB1 = other.CountInv(upgrades[2]);
		upgradeB2 = other.CountInv(upgrades[3]);
		upgradeDuo = other.CountInv(upgrades[4]);
	}

	virtual void AddWeaponResourceController(name className) {

		WeaponResourceController wrc = WeaponResourceController(owner.FindInventory(className));

		if (!wrc)
			wrc = WeaponResourceController(owner.GiveInventoryType(className));

		wrc.linkedWeapon = self;
		wrc.DoOnStart();

		wrcontrollers.Push(wrc);
	}

	// Function to draw alternative overlay. Typically called from weapon states.
	action void A_DrawWeaponSprite(int overlay) {

		if (!player) return;

		PSprite psp = player.FindPSprite(overlay);

		if (psp)
			psp.Sprite = GetSpriteIndex(invoker.GetWeaponSprite(overlay));
	}

	// Defines the logic by which weapon sprites are chosen. This function has to be overriden.
	virtual name GetWeaponSprite(int overlay) {

		name spr = 'TNT1';

		return spr;
	}

	action state A_Discovery() {

		if (!invoker.discovered) {

			invoker.discovered = true;

			return ResolveState('discovery');
		}

		return null;
	}

	action void A_LowerExt(int lowerspeed = 10) {

		let player = player;

		if (!player) return;

		if (!player.ReadyWeapon) {

			player.mo.BringUpWeapon();
			return;
		}

		let psp = player.GetPSprite(PSP_WEAPON);
		if (!psp) return;

		if (Alternative || player.cheats & CF_INSTANTWEAPSWITCH)
			psp.y = WEAPONBOTTOM + invoker.spriteRLoffs;
		else
			psp.y += lowerspeed;

		if (psp.y < WEAPONBOTTOM + invoker.spriteRLoffs) return; // Not lowered all the way yet

		A_ClearOverlays();
		ResetPSprite(psp);

		if (player.playerstate == PST_DEAD) {
		// Player is dead, so don't bring up a pending weapon / keep the weapon off screen
			player.SetPsprite(PSP_FLASH, null);
			psp.SetState(player.ReadyWeapon.FindState('DeadLowered'));
			return;
		}

		// [RH] Clear the flash state. Only needed for Strife.
		player.SetPsprite(PSP_FLASH, null);
		player.mo.BringUpWeapon();
	}

	action void A_RaiseExt(int raisespeed = 10) {

		let player = player;

		if (!player) return;

		if (player.PendingWeapon != WP_NOCHANGE) {

			player.mo.DropWeapon();
			return;
		}

		if (!player.ReadyWeapon) return;

		let psp = player.GetPSprite(PSP_WEAPON);
		if (!psp) return;

		if (psp.y <= WEAPONBOTTOM + invoker.spriteRLoffs) // If we overshoot, set final value
			ResetPSprite(psp);

		psp.y -= raisespeed;
		if (psp.y > WEAPONTOP) return; // Not raised all the way yet

		psp.y = WEAPONTOP;

		psp.SetState(player.ReadyWeapon.GetReadyState());
	}

	action void A_RaiseZeroPos() {

		let player = player;

		if (!player) return;

		if (player.PendingWeapon != WP_NOCHANGE) {

			player.mo.DropWeapon();
			return;
		}

		if (!player.ReadyWeapon) return;

		let psp = player.GetPSprite(PSP_WEAPON);
		if (!psp) return;

		psp.y += invoker.spriteRLoffs; // Set initial value offset
	}

	default {

		weapon.weaponscalex 0.8;
		weapon.weaponscaley 0.8;
	}

	states {

		discovery: // Use this state to put a first time animation
			#### A 0;
			goto select+1;
		selectOverlay:
			TNT1 A 1 A_DrawWeaponSprite(OL_WA_ID);
			wait;
		select:
			TNT1 A 0 A_Discovery();
			TNT1 A 0 A_DrawWeaponSprite(OL_WP_ID);
			#### A 0 A_Overlay(OL_WA_ID, "selectOverlay");
			#### A 0 A_RaiseZeroPos();
			#### A 1 A_RaiseExt();
			wait;
		deselectOverlay:
			TNT1 A 1 A_DrawWeaponSprite(OL_WA_ID);
			wait;
		deselect:
			#### A 0 A_Overlay(OL_WA_ID, "deselectOverlay");
			#### A 1 A_LowerExt();
			wait;
		readyOverlay:
			TNT1 A 1 A_DrawWeaponSprite(OL_WA_ID);
			wait;
		ready:
			TNT1 A 0 A_DrawWeaponSprite(OL_WP_ID);
			#### A 0 A_Overlay(OL_WA_ID, "readyOverlay");
			#### A 1 A_WeaponReady();
			wait;
	}
}
