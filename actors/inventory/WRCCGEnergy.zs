class WRCCGEnergy : WeaponResourceController {

	override void BeginPlay() {

		resource = "CGEnergy";
		idleConditions = true;
		idleTime = TICRATE * ENERGY_WAITSEC;
		rateTime = ENERGY_TICRATE;
		rateAmount = -1;
	}

	override void DoOnStart() {

		if (linkedWeapon && linkedWeapon.upgradeA2) {

			rateAmount = -rateAmount;
			idleTime = 1;
		}
	}

	override bool CheckIdleConditions() {

		if (linkedWeapon && linkedWeapon.upgradeA2)
			idleConditions = owner.vel.x != 0 || owner.vel.y != 0;

		return idleConditions;
	}
}