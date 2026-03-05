class W3Effect_CarrySpell extends CBaseGameplayEffect
{
	default isPositive = true;
	default isNeutral = false;
	default isNegative = false;
	default effectType = EET_CarrySpell;
	default attributeName = 'CarrySpell';
		
	event OnEffectAdded(optional customParams : W3BuffCustomParams)
	{
		super.OnEffectAdded(customParams);	
	}
	
	event OnEffectRemoved()
	{
		super.OnEffectRemoved();	
		GetWitcherPlayer().UpdateEncumbrance();		
	}
}