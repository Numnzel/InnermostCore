class EnergyBallGFX : Actor {

	default {

		+NOGRAVITY;
		+NOINTERACTION;
	}

	states {

		spawn:
			APBX BCD 3 bright;
			stop;
	}
}