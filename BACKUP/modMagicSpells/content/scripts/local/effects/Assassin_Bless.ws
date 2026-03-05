class W3Effect_AssassinBless extends CBaseGameplayEffect
{	
	var effect_entity    : CEntity;

	default isPositive = true;
	default isNeutral = false;
	default isNegative = false;
	default effectType = EET_AssassinBless;
	default attributeName = 'AssassinBless';
		
	event OnEffectAdded(optional customParams : W3BuffCustomParams)
	{
		super.OnEffectAdded(customParams);	
		
		GetMagicVigil().AddTimer('assassin_check_for_attacks', 0.0001, true );
	}
	event OnEffectRemoved()
	{
		super.OnEffectRemoved();
	}
}