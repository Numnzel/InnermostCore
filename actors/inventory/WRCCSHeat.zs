class WRCCSHeat : WeaponResourceController {

	override void BeginPlay() {

		resource = "CSHeat";
		idleConditions = true;
		idleTime = TICRATE * HEAT_WAITSEC;
		rateTime = HEAT_TICRATE;
		rateAmount = -1;
	}
}