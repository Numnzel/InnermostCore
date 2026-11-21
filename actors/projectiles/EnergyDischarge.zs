class EnergyDischarge : Actor {

	default {

		speed 0;
		radius 3;
		height 64;
		damage 30;
		scale 0.5;
		renderStyle "Add";
		alpha 1.0;

		PROJECTILE;
		+BRIGHT;
		-ACTIVATEIMPACT;
		-ACTIVATEPCROSS;
	}

	states {

		Spawn:
			CSLI B 5;
		Death:
			CSLI B 1;
			loop;
	}
}