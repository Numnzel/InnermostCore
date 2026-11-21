class WRCCSEnergy : WeaponResourceController {

	override void BeginPlay() {

		resource = "CSEnergy";
		idleConditions = true;
		idleTime = TICRATE * ENERGY_WAITSEC;
		rateTime = ENERGY_TICRATE;
		rateAmount = -1;
	}
}
