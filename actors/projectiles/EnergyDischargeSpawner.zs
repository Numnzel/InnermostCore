class EnergyDischargeSpawner : EnergyDischarge {

	Array<actor> discharges;

	override void PostBeginPlay() {

		DischargeGenerate();
	}

	override void Tick() {

		if (GetAge() > 5)
			DischargeFadeOut();

		Super.Tick();
	}

	void DischargeGenerate() {

		actor discharge;
		int zpos;
		int i;

		do {
			zpos = pos.z + (height * ++i);
			discharge = Spawn("EnergyDischarge", (pos.x, pos.y, zpos));
			discharges.Push(discharge);
		}
		until (zpos > discharge.GetZAt(0,0,0,GZF_CEILING) || i >= 64)
	}

	void DischargeFadeOut() {

		alpha -= 0.1;

		for (int i; i < discharges.Size(); i++)
			discharges[i].alpha = alpha;

		if (alpha <= 0) {

			for (int i; i < discharges.Size(); i++)
				discharges[i].Destroy();

			Destroy();
		}
	}
}