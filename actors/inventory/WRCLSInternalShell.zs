class WRCLSInternalShell : WeaponResourceController {

	name exchange;

	override void BeginPlay() {

		resource = "InternalShell";
		exchange = "Shell";
		idleConditions = false;
		idleTime = TICRATE * 2;
		rateTime = idleTime;
		rateAmount = 1;
	}

	override bool CheckIdleConditions() {

		if (linkedWeapon && linkedWeapon.upgradeB1)
			idleConditions = owner.CountInv(resource) < GetAmmoCapacity(resource) && owner.player.ReadyWeapon == linkedWeapon;

		return idleConditions;
	}

	override int AddAmount(int amount, bool restart) {

		if (!owner) return -99999;

		int change;

		if (owner.CountInv(exchange) > 0 && owner.CountInv(resource) < GetAmmoCapacity(resource)) {

			owner.TakeInventory(exchange, 1);
			change = super.AddAmount(amount, restart);
		}

		return change;
	}
}
