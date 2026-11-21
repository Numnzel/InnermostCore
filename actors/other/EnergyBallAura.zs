class EnergyBallAura : Actor {

	/*
	array<Actor> victims;

	override int SpecialMissileHit (Actor victim) {

		if (victim && target && target.target &&
			victim != target.target && victim.bSHOOTABLE && victims.Find(victim) == victims.Size() && CheckSight(victim, SF_IGNOREVISIBILITY|SF_IGNOREWATERBOUNDARY)) {

			victim.DamageMobj(self, target, 150, 'Energy');
			victims.Push(victim);
		}

		return MHIT_PASS;
	}
	*/

	default {

		radius 6;
		height 8;
		scale 3.0;
		renderStyle "Add";
		alpha 0.15;

		+NOINTERACTION;
	}

	states {

		spawn:
			APBX BBBCCCDDD 1 nodelay bright {

				if (target) SetOrigin(target.pos, true);
			}
			loop;
		death:
			TNT1 A 0;
			stop;
	}
}