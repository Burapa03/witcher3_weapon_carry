class W3Effect_EET_SeekerSpell extends CBaseGameplayEffect
{
	var effect_entity 	: CEntity;
	var seeker			: SpellsVigilSeeker;
	var ents			: array< CEntity >;
	
	default isPositive = true;
	default isNeutral = false;
	default isNegative = false;
	default effectType = EET_SeekerSpell;
	default attributeName = 'SeekerSpell';
		
	event OnEffectAdded(optional customParams : W3BuffCustomParams)
	{
		super.OnEffectAdded(customParams);	
		
		effect_entity = theGame.CreateEntity( getQSSpawner().TomeOfCarrying.carrying_items_clue, thePlayer.GetWorldPosition() );
		effect_entity.PlayEffect('seeker_effect');
		effect_entity.DestroyAfter(5);
		effect_entity.SoundEvent('magic_geralt_healing_oneshot');
		
		if ( !theGame.GetEntityByTag( 'spells_item_seeker' ) )
		{
			seeker = (SpellsVigilSeeker)theGame.CreateEntity( getQSSpawner().TomeOfCarrying.vigil_seeker, thePlayer.GetWorldPosition() );
			seeker.CreateAttachment( thePlayer );
			seeker.AddTag('spells_item_seeker');
		}
		
		theGame.GetEntitiesByTag('spells_following_clue', ents );
		if ( ents.Size() <=0 && !theGame.GetEntityByTag( 'spells_following_clue_hidden' ) )
		{
			theGame.GetGuiManager().ShowNotification( "No magical artifacts in the current region", 5000 );
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "No magical atifacts in the current region" + "</font>"  );
		}
	}
	
	public function OnTimeUpdated(dt : float)
	{
		if ( !theGame.GetEntityByTag( 'spells_item_seeker' ) )
		{
			seeker = (SpellsVigilSeeker)theGame.CreateEntity( getQSSpawner().TomeOfCarrying.vigil_seeker, thePlayer.GetWorldPosition() );
			seeker.CreateAttachment( thePlayer );
			seeker.AddTag('spells_item_seeker');
		}
		
		super.OnTimeUpdated(dt);
	}
	
	event OnEffectRemoved()
	{
		super.OnEffectRemoved();	
		
		theGame.GetEntityByTag( 'spells_item_seeker' ).Destroy();
	}
}