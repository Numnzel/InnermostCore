class UpgradeableWeapon : weapon abstract {

	bool upgradeA1;
	bool upgradeA2;
	bool upgradeB1;
	bool upgradeB2;
	bool upgradeDuo;
	name upgrades[5];
	bool discovered;
	int spriteRLoffs;

	override void AttachToOwner(Actor other) {

		Super.AttachToOwner(other);

		upgradeA1 = other.CountInv(upgrades[0]);
		upgradeA2 = other.CountInv(upgrades[1]);
		upgradeB1 = other.CountInv(upgrades[2]);
		upgradeB2 = other.CountInv(upgrades[3]);
		upgradeDuo = other.CountInv(upgrades[4]);
	}

	// Function to update weapon sprite
	action void A_SetWeaponSprite(name weaponSprite) {

		if (!player) return;

		let psp = player.FindPSprite(PSP_WEAPON);

		if (!psp) return;

		psp.Sprite = GetSpriteIndex(weaponSprite);
	}

	action state A_Discovery() {

		if (!invoker.discovered) {

			invoker.discovered = true;

			return ResolveState('discovery');
		}

		return null;
	}

	action void A_Lower2(int lowerspeed = 6) {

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

	action void A_Raise2(int raisespeed = 6) {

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

	action void A_SetRaiseZeroPos() {

		let player = player;

		if (!player) return;

		if (!player.ReadyWeapon) return;

		let psp = player.GetPSprite(PSP_WEAPON);
		if (!psp) return;

		psp.y = WEAPONBOTTOM + invoker.spriteRLoffs;
	}

	default {

		weapon.weaponscalex 0.8;
		weapon.weaponscaley 0.8;
	}

	states {

		discovery:
			TNT1 A 0;
			goto select;
		select:
			TNT1 A 0;
			stop;
	}
}
