class W3Effect_Abysswatcher extends CBaseGameplayEffect
{	
	default isPositive = true;
	default isNeutral = false;
	default isNegative = false;
	default effectType = EET_Abysswatcher;
	default attributeName = 'Abysswatcher';
		
	event OnEffectAdded(optional customParams : W3BuffCustomParams)
	{
		super.OnEffectAdded(customParams);
		target.PlayEffect( 'demonic_possession' );
		target.StopEffect( 'demonic_possession' );
		target.SoundEvent('qu_nml_108_disappear_ghost');
		target.SoundEvent('qu_nml_108_disappear_ghost');
	}
	
	event OnEffectRemoved()
	{
		super.OnEffectRemoved();
	}
}