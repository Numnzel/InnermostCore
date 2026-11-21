class FireMeteor : Actor {

	default {

		speed 10;
		radius 8;
		height 10;
		damage 15;
		scale 1.3;
		renderStyle "Add";
		alpha 1.0;
		decal "Scorch";

		PROJECTILE;
		+RANDOMIZE;
	}

	states {

		Spawn:
			BAL1 ABABABABABABABABAB 4 bright;
		Death:
			BAL1 CDE 6 bright;
			stop;
	}
}