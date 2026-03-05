class W3Effect_LukatielSword extends CBaseGameplayEffect
{
	default isPositive = true;
	default isNeutral = false;
	default isNegative = false;
	default effectType = EET_LukatielSword;
	default attributeName = 'LukatielSword';
	default isPausedDuringDialogAndCutscene = false;
		
	event OnEffectAdded(optional customParams : W3BuffCustomParams)
	{
		super.OnEffectAdded(customParams);
		
		if ( !theSound.SoundIsBankLoaded("qu_ep1_605.bnk") )
		{
			theSound.SoundLoadBank( "qu_ep1_605.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_09.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_09.bnk", false );
		}
	}
	
	public function OnTimeUpdated(dt : float)
	{
		GetMagicVigil().watchingLukatiel();
		GetMagicVigil().spells_watch_xbow();
	
		super.OnTimeUpdated(dt);
	}
	
	event OnEffectRemoved()
	{
		GetMagicVigil().destroyXbowFX();
		GetMagicVigil().destroySwordFX();
	
		super.OnEffectRemoved();			
	}
	
	
}