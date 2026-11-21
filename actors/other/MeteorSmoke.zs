class MeteorSmoke : Actor {

	default {

		renderStyle "Add";
		alpha 0.9;
		scale 0.5;
		vspeed 1;

		+RANDOMIZE;
		+NOGRAVITY;
	}

	states {

		spawn:
			CSMS AAAAAAAAAAA 2 {
				A_FadeOut(frandom(0.05, 0.3));
				scale *= 1.2;
			}
			stop;
	}
}