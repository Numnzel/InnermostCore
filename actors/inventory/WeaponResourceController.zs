class WeaponResourceController : Inventory abstract {

	name resource; // resource name
	bool idleConditions; // conditions needed to enable resource change
	int idleTime; // time needed without changes to start rate change
	int rateTime; // time of rate change (speed of change)
	int rateAmount; // amount of resource changed
	UpgradeableWeapon linkedWeapon; // weapon linked to this WRC

	protected int timerIdle; // internal timer for starting resource change
	protected int timerRate; // internal timer for managing the change rate

	override void DoEffect() {

		super.DoEffect();

		if (!owner) return;

		// If too idle...
		if (CheckIdleConditions())
			DoIdleEffects();
		else
			RestartTimer();

		if (!linkedWeapon) {

			A_TakeInventory(resource);
			Destroy();
		}
	}

	virtual bool CheckIdleConditions() {

		return idleConditions;
	}

	virtual void DoIdleEffects() {

		timerIdle++;
		timerRate++;

		if (timerIdle >= idleTime && timerRate >= rateTime) {

			ChangeAmount(rateAmount, false);
			timerRate = 0;
		}
	}

	virtual void DoOnStart() {} // Override to do initializing actions

	virtual int AddAmount(int amount, bool restart = true) {

		if (!owner) return -99999;

		int change = GetAmount();

		owner.A_GiveInventory(resource, amount);

		change = GetAmount() - change;

		if (restart)
			RestartTimer();

		return change;
	}

	virtual int RemoveAmount(int amount, bool restart = true) {

		if (!owner) return -99999;

		int change = GetAmount();

		owner.A_TakeInventory(resource, amount);

		change -= GetAmount();

		if (restart)
			RestartTimer();

		return change;
	}

	virtual int ChangeAmount(int amount, bool restart = true) {

		if (amount < 0)
			return RemoveAmount(amount, restart);
		if (amount > 0)
			return AddAmount(amount, restart);

		return 0;
	}

	void RestartTimer() {

		timerIdle = 0;
	}

	int GetAmount() {

		if (!owner) return -99999;

		return owner.CountInv(resource);
	}

	bool CheckAmount(int amount) {

		return (GetAmount() >= amount);
	}

	default {

		inventory.maxamount 1;

		+INVENTORY.UNDROPPABLE;
		+INVENTORY.UNTOSSABLE;
		+INVENTORY.PERSISTENTPOWER;
	}
}
