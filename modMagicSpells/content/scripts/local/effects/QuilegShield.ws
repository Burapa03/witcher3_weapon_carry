class W3Effect_QuilegShield extends CBaseGameplayEffect
{	
	var effect_entity    : CEntity;

	default isPositive = true;
	default isNeutral = false;
	default isNegative = false;
	default effectType = EET_QuilegShield;
	default attributeName = 'QuilegShield';
		
	event OnEffectAdded(optional customParams : W3BuffCustomParams)
	{
		super.OnEffectAdded(customParams);	
		
		initFX();
	}
	event OnEffectRemoved()
	{
		super.OnEffectRemoved();
		
		effect_entity.StopAllEffects();
		effect_entity.DestroyAfter(2);
		effect_entity.SoundEvent("fx_monster_nest_fire_small_stop");
	}
	
	public function OnTimeUpdated(dt : float)
	{
		if ( !effect_entity )
		{
			initFX();
		}
	
		super.OnTimeUpdated(dt);
	}
	
	function initFX()
	{
		if ( !theSound.SoundIsBankLoaded("fx_fire.bnk") )
		{
			theSound.SoundLoadBank( "fx_fire.bnk", false );
		}
		
		if ( !getQSSpawner().CommonSpells.fin ) { return; }
		
		effect_entity = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().CommonSpells.quileg_effects, 'torso', true, target );
		effect_entity.PlayEffect( 'quileg_shield' );
		effect_entity.PlayEffect( 'quileg_shield_trails' );
		effect_entity.SoundEvent("fx_monster_nest_fire_small_start");
	}
}