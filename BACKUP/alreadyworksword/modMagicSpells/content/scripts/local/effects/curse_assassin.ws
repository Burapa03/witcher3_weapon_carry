class W3Effect_CurseOfAssassin extends CBaseGameplayEffect
{	
	var effect_entity    : CEntity;

	default isPositive = false;
	default isNeutral = false;
	default isNegative = true;
	default effectType = EET_CurseOfAssassin;
	default attributeName = 'CurseOfAssassin';
		
	event OnEffectAdded(optional customParams : W3BuffCustomParams)
	{
		if ( target.HasTag( 'spells_custom_enemy_new' ) ) { return false; }
	
		super.OnEffectAdded(customParams);	
		
		target.PlayEffect( 'demonic_possession' );
		
	}
	event OnEffectRemoved()
	{
		super.OnEffectRemoved();
		
		target.StopEffect( 'demonic_possession' );
	}
}