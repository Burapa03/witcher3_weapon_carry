class W3Effect_BloodLeash extends CBaseGameplayEffect
{	
	var effect_entity  		: CEntity;
	var second_effect		: SCustomEffectParams;
	
	default isPositive = false;
	default isNeutral = false;
	default isNegative = true;
	default effectType = EET_BloodLeash;
	default attributeName = 'BloodLeash';
		
	event OnEffectAdded(optional customParams : W3BuffCustomParams)
	{
		if ( target.HasTag( 'spells_custom_enemy_new' ) ) 	{ return false; }
		if ( !check_for_restraining_spells( ((CActor) target) ) )	{ return false; }
		
		super.OnEffectAdded(customParams);	
		
		effect_entity = theGame.CreateEntity( getQSSpawner().BloodMoonSpells.blood_moon_leash, target.GetWorldPosition(), target.GetWorldRotation() );
		effect_entity.PlayEffect('dust2');							
		target.EnablePathEngineAgent(false);
	}

	event OnEffectRemoved()
	{
		super.OnEffectRemoved();
		
		effect_entity.StopAllEffects();
		effect_entity.DestroyAfter(5);
		
		if ( !target.HasBuff( EET_Rootstrain ) )
		{
			target.EnablePathEngineAgent(true);
		}
	}
}