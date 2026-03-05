class W3Effect_Rootstrain extends CBaseGameplayEffect
{	
	var effect_entity  		: CEntity;
	var second_effect		: SCustomEffectParams;
	var sound				: CEntity;
	
	default isPositive = false;
	default isNeutral = false;
	default isNegative = true;
	default effectType = EET_Rootstrain;
	default attributeName = 'Rootstrain';
		
	event OnEffectAdded(optional customParams : W3BuffCustomParams)
	{
		if ( target.HasTag( 'spells_custom_enemy_new' ) ) 	{ return false; }
		if ( !check_for_restraining_spells( ((CActor) target) ) )	{ return false; }
	
		super.OnEffectAdded(customParams);	
		
		effect_entity = theGame.CreateEntity( getQSSpawner().ForestWitchSpells.forest_witch_rootstrain, target.GetWorldPosition(), target.GetWorldRotation() );
												
		effect_entity.StopAllEffectsAfter(60);
		effect_entity.DestroyAfter(65);
												
		sound = theGame.CreateEntity( getQSSpawner().CommonSpells.dummy_light_ent, target.GetWorldPosition() );
		sound.SoundEvent("monster_archespor_combat_bulb_root");
		sound.DestroyAfter(60);
		/*
		second_effect.effectType = EET_Immobilized;
		second_effect.creator = thePlayer;
		second_effect.sourceName = "forest_witch";
		second_effect.duration = 999;
		target.AddEffectCustom(second_effect);
		*/
		target.EnablePathEngineAgent(false);
	}

	event OnEffectRemoved()
	{
		super.OnEffectRemoved();
		
		sound.Destroy();
		
		effect_entity.StopAllEffects();
		effect_entity.DestroyAfter(5);
		
		if ( !target.HasBuff( EET_BloodLeash ) )
		{
			target.EnablePathEngineAgent(true);
		}
		
		target.RemoveAllBuffsWithSource("forest_witch");
	}
}