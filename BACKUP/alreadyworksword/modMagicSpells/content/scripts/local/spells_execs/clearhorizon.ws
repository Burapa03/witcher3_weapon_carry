state ClearHorizonSpell in W3MagicVigil
{
	var damage_action			 						: W3DamageAction;
	var damage_value									: float;
	var actors 											: array<CActor>;
	var i												: int;
	var main_effect, effect_entity  					: CEntity;
	var target											: CActor; 
	var entities 										: array<CGameplayEntity>; 
	var position 										: Vector;
	var rotation 										: EulerAngles;
	var slotMatrix 										: Matrix;
	var energy_area   									: SpellsEnergyArea;
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var CustomEffect									: SCustomEffectParams;
	var castDir											: Vector;
	var targetPosition									: Vector;
	var fireball										: W3FireGnosisFireball;
	var boneRotation 									: EulerAngles;
	var bonePosition 									: Vector;
	var dummy											: CEntity;
	var dummy_proj                                      : W3EnergyDummy;
	var custom_anim										: name;
	var cast_hand										: CEntity;
	var vector_attach 									: Vector;
	var randRoll										: float;
	var thread 											: CEntity;
	var threadEnd										: CEntity;
	var invis_applied									: bool;

	event OnEnterState( prevStateName : name )
	{
		invis_applied = false;
		if ( parent.spell_name == 'hook_spell' )
		{
			if ( parent.actor && parent.actor.IsAlive() )
			{
				thePlayer.SetSlideTarget( parent.actor );
				parent.AddTimer('rotate_towards_target', 0.0001, true );
			}
		}
		else
		if ( parent.act_signtype == ST_Axii )
		{
			if ( parent.actor && parent.actor.IsAlive() )
			{
				thePlayer.SetSlideTarget( parent.actor );
			}
			else
			{
				thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
			}
		}
		else
		if ( !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_to_camera') )
		{
			if ( !GetMagicVigil().IsAlt() )
			{
				if ( parent.actor && parent.actor.IsAlive() )
				{
					thePlayer.SetSlideTarget( parent.actor );
				}
				else
				{
					thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
				}
			}
		}
		else
		{
			thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
		}
		
		if ( parent.alternate )
		{
			thePlayer.PushState( 'camera_hack' );     
		}
		
		if ( parent.spell_name == 'blade_of_ulacile' )
		{
			blade_of_ulacile_spell();
		}
		else
		if ( parent.spell_name == 'hitokiri' )
		{
			spiritual_blade_spell();
		}
	}
	
	private entry function spiritual_blade_spell()
	{
		var blade					: SpellsSpiritualBlade;
		var bowCheck				: bool;
		
		bowCheck = false;
		parent.customBehName = '';
		
		if ( parent.spell_name == 'hitokiri' && is_holding_sword_spells(true) )
		{
			GetMagicVigil().set_is_in_custom_anim ( true );
		
			if ( !thePlayer.IsInCombat() )
			{
				animAndEffectClearHor();
				
				Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
				
				//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', parent.sett );
				
				if ( !SPGetSpiritualBlade().active )
				{
					GetAssassinChain().Destroy();
					
					if ( GetArdatBow() )
					{
						GetArdatBow().OnArdatCancelForce();
					}
					
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_WaitingState' );
					
					blade = (SpellsSpiritualBlade)theGame.CreateEntity( getQSSpawner().ClearHorizonSpell.spiritualblade, thePlayer.GetWorldPosition() );
					blade.AddTag('spells_spiritual_blade');
				}
				else
				{
					SPGetSpiritualBlade().toDestroy();
				}
			}
			else
			{
				if ( !SPGetSpiritualBlade().active )
				{
					GetAssassinChain().Destroy();
					
					if ( GetArdatBow() )
					{
						bowCheck = true;
						GetArdatBow().OnArdatCancel();
					}
					
					if ( GetMagicAddCombat().GetCurrentStateName() != 'Magic_AdditionalCombat_WaitingState' )
					{
						parent.customBehName = 'SpellsSpearBehavior2HGrip';
						
						animAndEffectClearHor();
						Sleep( 0.6 / thePlayer.GetAnimationTimeMultiplier() );
						
						GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_WaitingState' );
					}
					else if ( bowCheck )
					{
						while( thePlayer.GetBehaviorGraphInstanceName() != 'Gameplay' )
						{
							Sleep(0.001);
						}
						bowCheck = false;
						
						animAndEffectClearHor();
						Sleep( 0.6 / thePlayer.GetAnimationTimeMultiplier() );
					}
					else
					{
						animAndEffectClearHor();
						Sleep( 0.6 / thePlayer.GetAnimationTimeMultiplier() );
					}
					
					
					blade = (SpellsSpiritualBlade)theGame.CreateEntity( getQSSpawner().ClearHorizonSpell.spiritualblade, thePlayer.GetWorldPosition() );
					blade.AddTag('spells_spiritual_blade');
				}
				else
				{
					animAndEffectClearHor();
					
					Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
					
					SPGetSpiritualBlade().toDestroy();
				}
			}
			
			//Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
		}
		
		parent.GotoState( 'Vigil_Dreaming' );
	}
	function animAndEffectClearHor()
	{
		// Prevent the casting animation/effect from triggering for the invisibility spell.
		if ( parent.spell_name == 'invisibility_spell' )
		{
			return;
		}

		thePlayer.PlayEffect('generic_spell_lh');
		thePlayer.StopEffect('generic_spell_lh');
	}

	function animAndEffectTransCopy()
	{
    	thePlayer.PlayEffect('generic_spell_lh');
    	thePlayer.StopEffect('generic_spell_lh');
	}
	
	
	private entry function blade_of_ulacile_spell()
	{
		var UlacileSword					: SpellsUlacileSword;
		var effect_l						: CEntity;
	
		if ( parent.spell_name == 'blade_of_ulacile' && is_holding_sword_spells() )
		{
			if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
			{
				theSound.SoundLoadBank( "magic_yennefer.bnk", true );
			}
			if ( !theSound.SoundIsBankLoaded("magic_sorceress.bnk") )
			{
				theSound.SoundLoadBank( "magic_sorceress.bnk", true );
			}
			
		
			GetMagicVigil().set_is_in_custom_anim ( true );
		
			thePlayer.PlayEffect('generic_spell_lh');
			thePlayer.StopEffect('generic_spell_lh');	
	
			parent.sett.blendIn = 0.5f;
			parent.sett.blendOut = 0.5f;
		
			//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_teleport_out_addCSpells', 'PLAYER_SLOT', parent.sett );
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_work_sword_sharpening_03', 'PLAYER_SLOT', parent.sett );
			
			Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
			
			if ( !SPGetUlacileBlade_1() )
			{
				GetAssassinChain().Destroy();
				thePlayer.RemoveBuff( EET_LukatielSword );
				
				UlacileSword = (SpellsUlacileSword)theGame.CreateEntity( getQSSpawner().ClearHorizonSpell.ulacile_tome_sword, thePlayer.GetWorldPosition() );
				UlacileSword.CreateAttachment( thePlayer, 'r_weapon' );
				UlacileSword.AddTag('spells_blade_of_ulacile');
				UlacileSword.AddTag('spells_blade_of_ulacile_first');
			}
			else
			{
				SPGetUlacileBlade_1().Spells_internalDestroySword();
				SPGetUlacileBlade_2().Spells_internalDestroySword();
			}
			
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
		}
		
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
			if ( parent.spell_name == 'hook_spell' )
			{
				cast_hook_spell_ulacile();
			}
			else if ( parent.spell_name == 'invisibility_spell' )
			{
				if ( !invis_applied )
				{
					cast_spells_clear_horizon();
					invis_applied = true;
					parent.GotoState( 'Vigil_Dreaming' );
				}
			}
		}
		else if ( animEventName == 'cast_throw' )
		{
			if ( parent.spell_name == 'invisibility_spell' && invis_applied )
			{
				// already applied: do nothing (animation prevented by animAndEffectClearHor)
			}
			else
			{
				cast_spells_clear_horizon();
			}
		}
		else if ( animEventName == 'cast_end' )
		{
			if ( parent.spell_name == 'hook_spell' )
			{
				cast_hook_spell_ulacile_end();
			}
			else
			{
				parent.GotoState( 'Vigil_Dreaming' );
			}
		}
	}
	
	private function cast_hook_spell_ulacile()
	{
		var component : CComponent; 
	
		if ( parent.actor && parent.actor.IsAlive() )
		{
			parent.internalRestriction = true;
		
			//theGame.witcherLog.AddMessage("cast_hook_spell_ulacile " );
			
			if ( !theSound.SoundIsBankLoaded("monster_dettlaff_vampire.bnk") )
			{
				theSound.SoundLoadBank( "monster_dettlaff_vampire.bnk", true );
			}
			
			thread = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().ClearHorizonSpell.threadSpell, 'l_middle1', true, thePlayer );
			thread.DestroyAfter(2);
			
			component = parent.actor.GetComponent('torso3effect');
			if ( component )
			{
				thread.PlayEffect('thread', component );
				//theGame.witcherLog.AddMessage("component " );
			}
			else
			{
				threadEnd = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().ClearHorizonSpell.threadSpell, true, parent.actor );
				threadEnd.DestroyAfter(2);
				
				thread.PlayEffect('thread', threadEnd );
			}
			thePlayer.SoundEvent("cmb_petard_throw_swoosh");
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			parent.GotoState( 'Vigil_Dreaming' );
		}
		
	}
	private entry function cast_hook_spell_ulacile_end()
	{
		var asett		 		: SAnimatedComponentSlotAnimationSettings;
		var timeN				: float; 
		var ticket 				: SMovementAdjustmentRequestTicket;
		var movementAdjustor	: CMovementAdjustor;
		var dmg_action 			: W3DamageAction;
		var minSlideDistance	: float;
		var startTime			: float;
		var pullPos				: Vector;
		var knockdown			: bool;
			
		timeN = 0.4 / thePlayer.GetAnimationTimeMultiplier();
	
		//theGame.witcherLog.AddMessage("cast_hook_spell_ulacile_end " );
		parent.RemoveTimer( 'safelock_reset_state' );
		
		asett.blendIn = 0.3f;
		asett.blendOut = 0.5f;
	
		thePlayer.SoundEvent("cmb_weapon_swoosh_heavy_slow");
		
		minSlideDistance = ( ((CMovingPhysicalAgentComponent)thePlayer.GetMovingAgentComponent()).GetCapsuleRadius()
							+	((CMovingPhysicalAgentComponent)parent.actor.GetMovingAgentComponent()).GetCapsuleRadius() + 1 );
	
		
		GetMagicVigil().set_is_in_custom_anim ( true );
		if ( theInput.GetActionValue('GI_AxisLeftY') > 0.25 )
		{
			((SpellsUlacileThread) thread).setTargetAxii( parent.actor );
		
			thread.DestroyAfter(0.7);
			threadEnd.DestroyAfter(0.7);
			GetMagicVigil().ulacileThreadTransfer( parent.actor.GetNearestPointInBothPersonalSpaces( thePlayer.GetWorldPosition() ), parent.actor, true );
		
			/*
			parent.LockEntryFunction(true);
		
				thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
				thePlayer.SetCanPlayHitAnim(false);
				thePlayer.AddBuffImmunity_AllNegative('spells_new_roll', true);
				thePlayer.EnableCharacterCollisions(false);
				thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(false);
				
				//thePlayer.PlayEffect('him_smoke_ardent');
				thePlayer.SoundEvent("monster_dettlaff_vampire_movement_whoosh_med");
				//parent.create_new_roll_body_trails( true );
				//parent.create_new_roll_body_trails( false );
		
			asett.blendIn = 0.2f;
			asett.blendOut = 0.5f;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_dodge_pirouette_rp_f_01_spells', 'PLAYER_SLOT', asett );
			//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_approach_attack_1_spells', 'PLAYER_SLOT', asett );
			
			
			Sleep( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
			
			movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
			ticket = movementAdjustor.CreateNewRequest( 'hook_grasp');
			movementAdjustor.AdjustLocationVertically( ticket, true );
			movementAdjustor.AdjustmentDuration( ticket, timeN );
			movementAdjustor.SlideTowards( ticket, parent.actor, minSlideDistance, minSlideDistance );
			
			Sleep( timeN );
			
				//thePlayer.DestroyEffect('him_smoke_ardent');
				thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );
				thePlayer.SetCanPlayHitAnim(true);
				thePlayer.RemoveBuffImmunity_AllNegative('spells_new_roll');
				thePlayer.EnableCharacterCollisions(true);
				thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
				
				
			parent.LockEntryFunction(false);
			*/
		}
		else
		{
			if ( thePlayer.GetCombatIdleStance() == 0.f )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_ger_sword_axii_fail_lp', 'PLAYER_SLOT', asett );
			}
			else
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_ger_sword_axii_fail_rp', 'PLAYER_SLOT', asett );
			}
			
			((SpellsUlacileThread) thread).setTarget( parent.actor );
			
			Sleep( 0.4 / thePlayer.GetAnimationTimeMultiplier() );
			
			if ( !parent.actor.IsHuman() )
			{
				parent.actor.RequestCriticalAnimStop();
			}
			
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', asett );
			
			thread.DestroyAllEffects();
			threadEnd.DestroyAllEffects();
			thread.DestroyAfter(2);
			threadEnd.DestroyAfter(2);
		}
		
		Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		
		parent.internalRestriction = false;
		
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	private function cast_spells_clear_horizon()
	{
    	var player : W3PlayerWitcher;   // ประกาศบนสุด

    	switch( parent.spell_name )
    	{
        	case 'invisibility_spell':
        	{
            	player = GetWitcherPlayer();

            	if ( player.HasBuff(EET_Invisibilityspell) )
            	{
					player.RemoveBuff(EET_Invisibilityspell);
					return;
            	}

            	duration = 9999.0;

            	CustomEffect.effectType = EET_Invisibilityspell;
            	CustomEffect.creator = player;
            	CustomEffect.duration = duration;

            	player.AddEffectCustom(CustomEffect);

            	Spells_drain_stamina(parent.stamina_cost, parent.stamina_delay, parent.signskill);
        	}
        	break;

        	default:
        	break;
    	}
	}
	
	event OnLeaveState( nextStateName : name )
	{
		//thread.Destroy();
		//threadEnd.Destroy();
		parent.internalRestriction = false;
	}
}

statemachine class SpellsUlacileThread extends CEntity 
{	
	var actor 			: CActor;
	var actorAxii		: CActor;
	var rightVec		: Vector;

	event OnSpawned( spawnData : SEntitySpawnData )
	{
	}
	
	function setTarget( act : CActor )
	{
		actor = act;
		
		GotoState('SpellsUlacileThreadState');
	}
	
	function setTargetAxii( act : CActor )
	{
		var dmg_action 	: W3DamageAction;
	
		actorAxii = act;
		
		dmg_action = new W3DamageAction in theGame;
		dmg_action.Initialize(NULL,actorAxii,GetMagicVigil(),thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false,false,true,false);	
		dmg_action.SetProcessBuffsIfNoDamage(true);
		dmg_action.AddEffectInfo( EET_Confusion, 20 );
		theGame.damageMgr.ProcessAction( dmg_action );
		delete dmg_action;
		
		LogCritical("Spells <--> Axii Added, time = " + theGame.GetEngineTimeAsSeconds() );
	}
	
	event OnDestroyed()
	{
		if ( actorAxii )
		{
			actorAxii.RemoveBuff( EET_Confusion, true );
			//actorAxii.CriticalStateAnimStopped( true );
			LogCritical("Spells <--> Axii Removed, time = " + theGame.GetEngineTimeAsSeconds() );
		}
	}
}
state SpellsUlacileThreadState in SpellsUlacileThread
{
	var startTime		: float;
	var stopWatch		: bool;
	var ragdollPos		: Vector;
	var boneMatrix		: Matrix;
	var boneIndex		: int;
	var pullPos			: Vector;
	
	event OnEnterState( prevStateName : name )
	{
		//theGame.witcherLog.AddMessage("SpellsUlacileThread OnEnterState");
		SpellsUlacileThreadStateProcess();
	}
	
	protected entry function SpellsUlacileThreadStateProcess()
	{
		var acc				: float;
		var distB			: float;
		var distTo			: float;
		var affPos			: Vector;
		var actPos			: Vector;
		var dmg_action 		: W3DamageAction;
		var slowID			: int;
		var outPosition		: Vector;
		var	outNormal		: Vector;
		var pSpace			: float;
		var Safe			: bool;
		var params 			: SCustomEffectParams;
		var type 			: EEffectType; 
	
		slowID = -1;
		Safe = true;
	
		pSpace = ((CMovingPhysicalAgentComponent)parent.actor.GetMovingAgentComponent()).GetCapsuleRadius();
	
		pullPos = TraceFloor( thePlayer.GetNearestPointInBothPersonalSpaces( parent.actor.GetWorldPosition() ) );
		if ( !theGame.GetWorld().NavigationFindSafeSpot( pullPos, pSpace, pSpace*3 , outPosition ) )
		{
			//theGame.witcherLog.AddMessage( "UnSafe" ); 
			Safe = false;
		}
		
		actPos 	= parent.actor.GetWorldPosition();
		distB	= VecDistance( actPos, pullPos );
		
		parent.actor.AddAbility( 'DisableFinishers', true );
		
		if ( Safe )
		{
			if ( !parent.actor.IsHuman() )
			{
				if ( parent.actor.IsImmuneToBuff( EET_Knockdown ) )
				{
					type = EET_Stagger;
				}
				else
				{
					type = EET_Knockdown;
				}
			}
			else
			{
				type = EET_Stagger;
				slowID = parent.actor.SetAnimationSpeedMultiplier( 1.5 );
			}
			
			
			params.effectType = type;
			params.sourceName = thePlayer;
			params.duration = 10;
			parent.actor.AddEffectCustom(params);
		}
		
		acc 		= distB / 0.75;
		startTime 	= theGame.GetEngineTimeAsSeconds();
		
		parent.actor.GetRootAnimatedComponent().SetUseExtractedMotion( false );
		while( ( startTime + 0.75 ) > theGame.GetEngineTimeAsSeconds() )
		{
			actPos = parent.actor.GetWorldPosition();
			distTo = VecDistance( actPos, pullPos );
			affPos = actPos + VecNormalize( pullPos - actPos  ) * acc * theTimer.timeDelta;
			
			if ( theGame.GetWorld().StaticTrace( affPos + Vector( 0, 0, 1 ), affPos - Vector( 0, 0, 0 ), outPosition, outNormal ) )
			{
				affPos = outPosition;
			}

			if ( VecDistance( actPos, affPos ) < distTo )
			{
				parent.actor.Teleport( affPos );
			}
			
			Sleep( theTimer.timeDelta );
		}
		parent.actor.GetRootAnimatedComponent().SetUseExtractedMotion( true );
		
		//theGame.witcherLog.AddMessage("watch end" );
		if ( slowID != -1 )
		{
			parent.actor.ResetAnimationSpeedMultiplier( slowID );
		}
		
		parent.actor.RemoveAbility( 'DisableFinishers' );
	}
	
	function TestStaticTrace_spells( pos : Vector ) : bool
	{
		var traceStartPos, traceEndPos, traceEffect, normal : Vector;
		
		traceStartPos = thePlayer.GetWorldPosition();
		traceEndPos = pos;
		
		traceStartPos.Z += 0.3;
		traceEndPos.Z += 0.3;
		
		if( theGame.GetWorld().StaticTrace( traceStartPos, traceEndPos, traceEffect, normal ) )
		{
			if( traceEndPos == traceEffect )
			{
				return true;
			}
			return false;
		}
		else
		{
			return true;
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}


statemachine class SpellsUlacileSword extends CGameplayEntity 
{	
	var addSword				: SpellsUlacileSword;
	var attachedToBlades		: bool;
	var attachedToSPBlade		: bool;
	var euler_sword			: EulerAngles;
	var rend					: CEntity;
	var effectActive			: bool;
		
	timer function rendEffectTeleport(deltaTime : float, id : int) 
	{
		if ( rend )
		{
			rend.Teleport( rend.GetWorldPosition() + Vector( 0, 0, 0.0001 ) );
		}
		else
		{
			RemoveTimer('rendEffectTeleport');
		}
	}
	
	function ulacileRend()
	{
		var i 						: int;
		var damage_action 		: W3DamageAction;
		var damage_value			: float;
		var rendEff				: CEntity;
		var rendActors				: array<CActor>;
		var rendVictim				: CActor;
		
		rend = (CEntity)theGame.CreateEntity( getQSSpawner().ClearHorizonSpell.ulacile_tome_sword_rend, TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*2 ) + Vector( 0, 0, 0.1) );
		rend.PlayEffect('energy_lightning_light');
		rend.SoundEvent("magic_yennefer_cast");
		rend.DestroyAfter(3);
		AddTimer('rendEffectTeleport', 0.01, true );
		
		rendActors = thePlayer.GetNPCsAndPlayersInCone(15, VecHeading(thePlayer.GetHeadingVector()), 270, 20, , FLAG_OnlyAliveActors );
		
		for( i = 0; i < rendActors.Size(); i += 1 )
		{
			rendVictim = rendActors[i];
			if ( spells_checkAttitude( rendVictim ) )
			{
				rendEff = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, rendVictim );
				rendEff.PlayEffect( 'old_gods_hit' );
				rendEff.SoundEvent("magic_man_fx_lightning");
				rendEff.DestroyAfter(5);
				
				if ( rendVictim.GetComponent('torso3effect') )
				{
					rend.PlayEffect('energy_lightning', rendVictim.GetComponent('torso3effect') );
				}
				else
				{
					rend.PlayEffect('energy_lightning', rendEff );
				}
				
				damage_value = get_swords_damage_light();
				//theGame.witcherLog.AddMessage("damage " + damage_value );
				damage_value += damage_value * thePlayer.GetSpecialAttackTimeRatio();
				//theGame.witcherLog.AddMessage("damage calc " + damage_value );
				
				damage_action =  new W3DamageAction in this;
				damage_action.Initialize(thePlayer,rendVictim,thePlayer,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
				damage_action.SetProcessBuffsIfNoDamage(true);
				damage_action.SetHitReactionType(EHRT_Heavy);
				damage_action.SetHitEffect('');
				damage_action.SetHitEffect('', true );
				damage_action.SetHitEffect('', false, true);
				damage_action.SetHitEffect('', true, true);
				damage_action.SetHitAnimationPlayType(EAHA_Default);
				
				damage_action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage_value );
				
				if ( RandF() <= 0.2 )
				{
					damage_action.AddEffectInfo( EET_Confusion, 3 );
					rendVictim.PlayEffect('hit_electric_quen');
				}
				
				if ( spells_can_dismember( rendVictim ) )
				{
					damage_action.SetForceExplosionDismemberment();
				}
				
				theGame.damageMgr.ProcessAction( damage_action );
				delete damage_action;
			}
		}
	}
	
	function Spells_internalDestroySword()
	{
		//theGame.witcherLog.AddMessage("Spells_internalDestroySword");
		if ( HasTag('spells_blade_of_ulacile_first') )
		{
			SPGetUlacileBlade_2().Spells_internalDestroySword();
		}
		if ( HasTag('spells_blade_of_ulacile_second') )
		{
			BreakAttachment();
			Teleport( Vector( 0, 0, 0 ) );
		}
		
		//GotoState('SpellsMeteorFireSword_StateEmpty');
		RemoveTag('spells_blade_of_ulacile_first');
		RemoveTag('spells_blade_of_ulacile_second');
		RemoveTimers();
		StopAllEffects();
		DestroyAfter(3);
		
		SoundEvent("magic_sorceress_vfx_lightning_fx_loop_stop");
	}

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_02.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_02.bnk", true );
		}
		
		SPGetFlameOfDawn_1().Spells_internalDestroySword();
		SPGetFlameOfDawn_2().Spells_internalDestroySword();
		SPGetWinterBlade_1().Spells_internalDestroySword();
		SPGetWinterBlade_2().Spells_internalDestroySword();
		SPGetPoisonBlade_1().Spells_internalDestroySword();
		SPGetPoisonBlade_2().Spells_internalDestroySword();
		SPGetIceBlade_1().Spells_internalDestroySword();
		SPGetIceBlade_2().Spells_internalDestroySword();
		SPGetVampiricFlame_1().Spells_internalDestroySword();
		SPGetVampiricFlame_2().Spells_internalDestroySword();
		
		AddTimer('watcher', 0.01, true );
		AddTimer('play_effect', 0.2, true );
		effectActive = true;
		
		SoundEvent("magic_sorceress_vfx_lightning_fx_loop_start");
	}
	
	timer function play_effect(deltaTime : float, id : int) 
	{
		PlayEffect('1');
		//PlayEffect('2');
		if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' && HasTag('spells_blade_of_ulacile_first') )
		{
			PlayEffect('1_1');
			//PlayEffect('2_2');
		}
	}
	
	timer function watcher(deltaTime : float, id : int) 
	{
		if ( effectActive && ( GetMagicVigil().dodge_lock || SPGetSpiritualBlade().sakuraEmpbrace ) )
		{
			effectActive = false;
			DestroyAllEffects();
			RemoveTimer('play_effect');
		}
		if ( !effectActive && !GetMagicVigil().dodge_lock && !SPGetSpiritualBlade().sakuraEmpbrace )
		{
			effectActive = true;
			AddTimer('play_effect', 0.2, true );
		}
		
	
		if ( HasTag('spells_blade_of_ulacile_first') )
		{
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
			{	
				if ( !attachedToBlades && !SPGetUlacileBlade_2() && !attachedToSPBlade )
				{
					attachedToBlades = true;
				
					addSword = (SpellsUlacileSword)theGame.CreateEntity( getQSSpawner().ClearHorizonSpell.ulacile_tome_sword, thePlayer.GetWorldPosition() );
					addSword.CreateAttachment( GetMagicAddCombat().l_bladeA, 'trail', Vector( 0, 0, -0.6 ) );
					addSword.AddTag('spells_blade_of_ulacile_second');
					
					BreakAttachment();
					CreateAttachment( GetMagicAddCombat().r_blade, 'trail', Vector( 0, 0, -0.6 ) );
				}
			}
			else
			{	
				if ( attachedToBlades )
				{
					attachedToBlades = false;
					
					SPGetUlacileBlade_2().Spells_internalDestroySword();
					
					BreakAttachment();
					CreateAttachment( thePlayer, 'r_weapon' );
				}
			}
			
			if ( SPGetSpiritualBlade().active )
			{
				if ( !attachedToSPBlade )
				{
					//theGame.witcherLog.AddMessage("attachedToSPBlade YES");
				
					attachedToSPBlade = true;
				
					BreakAttachment();
					euler_sword.Roll = -11; euler_sword.Pitch = 0; euler_sword.Yaw = 0; 
					
					CreateAttachment( SPGetSpiritualBlade(),  , Vector( 0.03, 0, 0.5 ), euler_sword );
				}
			}
			else
			{	
				if ( attachedToSPBlade )
				{
					//theGame.witcherLog.AddMessage("attachedToSPBlade NO");
				
					attachedToSPBlade = false;
					
					BreakAttachment();
					CreateAttachment( thePlayer, 'r_weapon' );
				}
			}
		}
		
		if (
				( !is_holding_sword_spells() && !thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering() )
			||	thePlayer.GetCurrentStateName() == 'CombatFists' 
			||	thePlayer.IsSwimming()
			//|| 	thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering()
			||	thePlayer.HasBuff( EET_LukatielSword )
			|| 	GetAssassinChain()
			//||	GetMagicVigil().is_inside_energy
			//|| 	GetMagicVigil().is_inside_veil
			|| 	GetBloodForm()
			|| 	thePlayer.IsUsingBoat()
			//|| 	thePlayer.IsUsingHorse()
			|| 	thePlayer.IsUsingVehicle()
			||	thePlayer.GetCurrentStateName()== 'Meditation' 
			|| 	thePlayer.GetCurrentStateName()== 'MeditationWaiting' 
			|| 	thePlayer.GetCurrentStateName()== 'W3EEMeditation' 
			||	thePlayer.GetCurrentStateName()== 'AlchemyBrewing'
			)
		{
			SPGetUlacileBlade_1().Spells_internalDestroySword();
			SPGetUlacileBlade_2().Spells_internalDestroySword();
		}
	}
}
function SPGetUlacileBlade_1() : SpellsUlacileSword
{
	var sword 			 : SpellsUlacileSword;
	
	sword = (SpellsUlacileSword)theGame.GetEntityByTag( 'spells_blade_of_ulacile_first' );
	return sword;
}
function SPGetUlacileBlade_2() : SpellsUlacileSword
{
	var sword 			 : SpellsUlacileSword;
	
	sword = (SpellsUlacileSword)theGame.GetEntityByTag( 'spells_blade_of_ulacile_second' );
	return sword;
}







function SPGetSpiritualBlade() : SpellsSpiritualBlade
{
	var sword 			 : SpellsSpiritualBlade;
	
	sword = (SpellsSpiritualBlade)theGame.GetEntityByTag( 'spells_spiritual_blade' );
	return sword;
}
function SPGetSpiritualBladeTrails() : CEntity
{
	var trails 			 : CEntity;
	
	trails = (CEntity)theGame.GetEntityByTag( 'SPSpiritualBladeTrails' );
	return trails;
}
function SPGetSpiritualBladeTrailsLong() : CEntity
{
	var trails 			 : CEntity;
	
	trails = (CEntity)theGame.GetEntityByTag( 'SPSpiritualBladeTrailsLong' );
	return trails;
}




statemachine class SpellsSpiritualBlade extends CEntity 
{	
	var behActive								: bool;
	var attachedToBlades						: bool;
	var blade 									: CEntity;
	var pressTimeH, pressTimeL				: float;
	var doubleTap_window						: float;
	var doubleTap								: bool;
	var active									: bool;
	var trails, trailsLong					: CEntity;
	var hitsCount								: int;
	var target 								: CActor;
	var bladeRotation							: EulerAngles;
	var specialLongTrail						: bool;
	var isInHitAnimation						: bool;
	var animArrayHorizont						: array< name >;
	var animArrayVertikal						: array< name >;
	var interrupted							: bool;
	var canInterrupt							: bool;
	var doingSpecialMeleeHorizontal			: bool;
	var doingSpecialMeleeVertikal			: bool;
	var doingSpecialMelee						: bool;
	var actionBlockingExceptions 			: array<EInputActionBlock>;
	var actorTarget							: CActor;
	var vertAngle								: float;
	var test_i									: int;
	var teleportPos 							: Vector;
	var specialAction							: bool;
	var specialCharge							: bool;
	var specialProjectile						: bool;
	var specialLineProjectile				: bool;
	var specialGroundCast						: bool;
	var cannotDoSpecialSlash					: bool;
	var prevState								: name;
	var wasInBeh								: bool;
	var projectileAnim						: name;
	var projectileAngle						: float;
	var animArrayProjectile					: array< name >;
	var trailsTemp								: CEntityTemplate;
	var trailsLongTemp						: CEntityTemplate;
	var forceTemp								: CEntityTemplate;
	var effectsTemp							: CEntityTemplate;
	var bladeTemp								: CEntityTemplate;
	var projectileTemp						: CEntityTemplate;
	var projectileEffTemp						: CEntityTemplate;
	var projectileCost						: float;
	var chargeCost								: float;
	var fastSlashes							: bool;
	var fastSlashesStarted					: bool;
	var rotOffset								: float;
	var groundHit								: bool;
	var sakura 								: bool;
	var sakuraEmpbrace						: bool;
	var sakuraCanAdjustCam					: bool;
	var bladeGlow								: name;
	var bladeSpecial							: name;
	var cannotDoNormalAttacks				: bool;

	function setProjAngle( val : float )
	{
		projectileAngle = val;
	}

	function setProjAnim( val : name )
	{
		projectileAnim = val;
	}

	function setTest_I( val : int )
	{
		test_i = val;
	}

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		cannotDoNormalAttacks = false;
	
		bladeGlow 		= 'default_nope';
		bladeSpecial 	= 'special_attack_glow';
	
		projectileCost 	= 50; 
		chargeCost 		= 20;
	
		projectileAnim = 'man_geralt_sword_attack_strong_10_rp_70ms_spells';
	
		if ( !theSound.SoundIsBankLoaded("ep2_setbonus_lynx.bnk") )
		{
			theSound.SoundLoadBank( "ep2_setbonus_lynx.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("monster_golem.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("magic_man_mage.bnk") )
		{
			theSound.SoundLoadBank( "magic_man_mage.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("monster_spriggan.bnk") )
		{
			theSound.SoundLoadBank( "monster_spriggan.bnk", true );
		}
		
		
		/*
		if ( !theSound.SoundIsBankLoaded("magic_olgierd.bnk") )
		{
			theSound.SoundLoadBank( "magic_olgierd.bnk", true );
		}
		*/
		
		//actionBlockingExceptions.PushBack( EIAB_Parry 				);
		actionBlockingExceptions.PushBack( EIAB_Movement 				);
		actionBlockingExceptions.PushBack( EIAB_RunAndSprint 			);
	
		isInHitAnimation = false;
	
		specialLongTrail = false;
	
		hitsCount = 0;
	
		doubleTap_window = 0.4;
	
		GotoState('SpellsSpiritualBlade_State');
		
		
	}

	timer function watching(deltaTime : float, id : int) 
	{
		thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).DestroyAllEffects();
		thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).SetHideInGame( true );
		
		if ( wasInBeh && thePlayer.GetBehaviorGraphInstanceName() != 'SpellsSpearBehavior2HGrip' )
		{
			OnAttackHit();
		}
		
		if ( thePlayer.IsInCombat() && thePlayer.GetBehaviorGraphInstanceName() == 'Gameplay' && !thePlayer.IsHoldingItemInLHand() && !theGame.IsDialogOrCutscenePlaying() )
		{
			OnCombatStarted();
		}
		else if ( ( /*!thePlayer.IsInCombat() ||*/ thePlayer.IsHoldingItemInLHand() ) 
				&& !thePlayer.IsPerformingFinisher() && !GetMagicAddCombat().checkForFinisher()	&& thePlayer.GetBehaviorGraphInstanceName() == 'SpellsSpearBehavior2HGrip' )
		{
			OnCombatEnded();
		}
		
		checkForCancel();
		
		checkStanceHack();
	}
	
	var currentWeapon : EPlayerWeapon;
	function checkStanceHack()
	{
		currentWeapon = thePlayer.GetCurrentMeleeWeaponType();
		
		if ( currentWeapon == PW_Steel )
		{
			if ( thePlayer.GetBehaviorVariable( 'playerWeapon' ) != (int)PW_Steel )
			{
				thePlayer.SetBehaviorVariable( 'playerWeapon', (int)PW_Steel );
			}
		}
		else
		if ( currentWeapon == PW_Silver )
		{
			if ( thePlayer.GetBehaviorVariable( 'playerWeapon' ) != (int)PW_Silver )
			{
				thePlayer.SetBehaviorVariable( 'playerWeapon', (int)PW_Silver );
			}
		}
	}

	event OnCombatStarted(){}
	event OnCombatEnded(){}
	
	function setDelayedStagger( actor : CActor )
	{
		target = actor;
		AddTimer('delayedStagger', 0.1 );
	}
	timer function delayedStagger(deltaTime : float, id : int) 
	{
		target.AddEffectDefault(EET_Stagger, thePlayer, 'ReflexParryPerformed');
	}
	
	function SetRotation()
	{
		bladeRotation = blade.GetWorldRotation();
	}
	
	function IncrementHits()
	{
		var effN	: name;
	
		hitsCount += 1;
		//theGame.witcherLog.AddMessage( "hitsCount = " + hitsCount );
		
		if( hitsCount == 1 )	{ effN = '1'; 								}
		if( hitsCount == 2 )	{ effN = '2'; 								}
		if( hitsCount == 3 )	{ effN = '3'; 								}
		if( hitsCount == 4 )	{ effN = '5'; PlayTrail( 'trail_aeron' ); 	}
		
		StopBladeEffect();
		PlayBladeEffect( effN );
	}
	function ResetHits()
	{
		SoundEvent("ep2_setskill_lynx_activate");
		SoundEvent("ep2_setskill_lynx_activate");
	
	
		hitsCount = 0;
		SPGetSpiritualBladeTrails().StopEffect( 'trail_aeron' );
		StopBladeEffect();
		
		PlayBladeEffect( 'appear_blink_hit_final' );
	}
	
	function PlayTrail( n : name )
	{
		SPGetSpiritualBladeTrails().PlayEffect( n );
	}
	function StopTrail()
	{
		SPGetSpiritualBladeTrails().StopAllEffects();
	}
	
	var trailEffectName : name;
	function PlayTrailLongTimerSet( n : name, time : float )
	{
		trailEffectName = n;
		AddTimer('PlayTrailLongTimer', time / thePlayer.GetAnimationTimeMultiplier() );
	}
	timer function PlayTrailLongTimer( deltaTime : float , id : int)
	{
		PlayTrailLong( trailEffectName );
	}
	function PlayTrailLong( n : name )
	{
		SPGetSpiritualBladeTrailsLong().PlayEffect( n );
		
		specialLongTrail = true;
	}
	
	timer function deAttachSpecialLongTrail(deltaTime : float, id : int) 
	{
		deAttachTrail();
	}
	function deAttachTrail()
	{
		SPGetSpiritualBladeTrailsLong().BreakAttachment();
		SPGetSpiritualBladeTrailsLong().RemoveTag('SPSpiritualBladeTrailsLong');
		SPGetSpiritualBladeTrailsLong().DestroyAfter(10);
		createTrails();
	}
	timer function resetSpecialLongTrail(deltaTime : float, id : int) 
	{
		SPGetSpiritualBladeTrailsLong().StopAllEffects();
	}
	
	timer function playWhooshSoundL( deltaTime : float , id : int)
	{
		//this.SoundEvent("magic_olgierd_sabre_whoosh_faster");
		this.SoundEvent("monster_golem_cmb_swoosh_light");
		//this.SoundEvent("monster_golem_cmb_swoosh_medium");
	}
	
	timer function playWhooshSound( deltaTime : float , id : int)
	{
		//this.SoundEvent("magic_olgierd_sabre_whoosh_faster");
		this.SoundEvent("monster_golem_cmb_swoosh_medium");
		//this.SoundEvent("monster_golem_cmb_swoosh_medium");
	}
	timer function playWhooshSoundSimple( deltaTime : float , id : int)
	{
		thePlayer.SoundEvent("cmb_weapon_swoosh_heavy_slow");
	}
	
	
	function PlayBladeEffect( n : name )
	{
		if ( !thePlayer.HasBuff( EET_Invisibilityspell ) && !GetMagicVigil().is_inside_energy )
		{
			blade.DestroyAllEffects();
			blade.PlayEffect( n );
		}
	}
	timer function StopBladeEffectTimer( deltaTime : float , id : int)
	{
		StopBladeEffect();
	}
	function StopBladeEffect()
	{
		//blade.StopAllEffects();
		if ( !thePlayer.HasBuff( EET_Invisibilityspell ) && !GetMagicVigil().is_inside_energy )
		{
			blade.DestroyAllEffects();
			blade.PlayEffect( bladeGlow );
		}
	}
	
	timer function fire_line_effect( deltaTime : float , id : int)
	{
		PlayEffect('line_fire');
	}
	
	function createTrails()
	{
		var vector_attach	: Vector;
		var euler_attach 	: EulerAngles;
		
		euler_attach.Roll = 	-11; 
		euler_attach.Pitch = 	0; 
		euler_attach.Yaw = 		0; 
		
		vector_attach.X = -0.05; 
		vector_attach.Y = 0; 
		vector_attach.Z = 0.85;
		
		if ( !trailsTemp )
		{
			trailsTemp = getQSSpawner().ClearHorizonSpell.spiritualblade_trails;
		}
		if ( !trailsLongTemp )
		{
			trailsLongTemp = getQSSpawner().ClearHorizonSpell.spiritualblade_trails_special;
		}
		
		
		if ( !SPGetSpiritualBladeTrails() )
		{
			trails = theGame.CreateEntity( trailsTemp, thePlayer.GetWorldPosition() );
			trails.CreateAttachment( this, , vector_attach, euler_attach );
			trails.AddTag('SPSpiritualBladeTrails');
		}
		
		if ( !SPGetSpiritualBladeTrailsLong() )
		{
			trailsLong = theGame.CreateEntity( trailsLongTemp, thePlayer.GetWorldPosition() );
			trailsLong.CreateAttachment( this, , vector_attach, euler_attach );
			trailsLong.AddTag('SPSpiritualBladeTrailsLong');
		}
	}
	
	function reAttachBase()
	{
		var vector_attach	: Vector;
		var euler_attach 	: EulerAngles;
		
		euler_attach.Roll =  0;
		euler_attach.Pitch = 0;
		euler_attach.Yaw =   0;
		
		vector_attach.X = 0;
		vector_attach.Y = 0;
		vector_attach.Z = -0.25;	// 0.6
		//StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'sp_blade_pos_z' ) );	
		BreakAttachment();
		CreateAttachment( thePlayer, 'r_weapon', vector_attach, euler_attach );
	}
	
	function toDestroy()
	{
		StopBladeEffect();
	
		RemoveTag('spells_spiritual_blade');
	
		FactsAdd("vigil_addCombat_blades_deactivated",,1);
		
		active = false;
	
		RemoveTimer('watching');
		RemoveTimer('rotate_towards_');
		unRegisterInputs();
		
		thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetItemFromSlot('r_weapon')).SetHideInGame( false );
		
		OnCombatEnded();
		
		blade.BreakAttachment();
		blade.Teleport( thePlayer.GetWorldPosition() - Vector( 0, 0, -100 ) );
		blade.DestroyAfter( 0.5 );
		
		SPGetSpiritualBladeTrails().DestroyAfter( 1 );
		SPGetSpiritualBladeTrailsLong().DestroyAfter( 1 );
		
		DestroyAllEffects();
		PlayEffect('appear_blink');
		SoundEvent("sign_aard_warmup");
		AddTimer('cancel_blade', 0.2 );
		
		thePlayer.BlockAllActions( 'MagicSpellsSpiritualBlade', false );
		
	}
	
	timer function cancel_blade(deltaTime : float, id : int) 
	{
		Teleport( thePlayer.GetWorldPosition() - Vector( 0, 0, -100 ) );
		DestroyAfter( 0.1 );
		trails.DestroyAfter( 0.1 );
	}
	
	function checkForCancel()
	{
		if (
			!is_holding_sword_spells()
		||	thePlayer.GetCurrentStateName() == 'CombatFists' 
		||	thePlayer.IsSwimming()
		|| 	thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering()
		//||	thePlayer.HasBuff( EET_LukatielSword )
		|| 	GetAssassinChain()
		//||	GetMagicVigil().is_inside_energy
		//|| 	GetMagicVigil().is_inside_veil
		|| 	GetBloodForm()
		|| 	thePlayer.IsUsingBoat()
		|| 	thePlayer.IsUsingHorse()
		|| 	thePlayer.IsUsingVehicle()
		||	thePlayer.GetCurrentStateName()== 'Meditation' 
		|| 	thePlayer.GetCurrentStateName()== 'MeditationWaiting' 
		|| 	thePlayer.GetCurrentStateName()== 'W3EEMeditation' 
		||	thePlayer.GetCurrentStateName()== 'AlchemyBrewing'
		
		||  GetMagicAddCombat().GetCurrentStateName() != 'Magic_AdditionalCombat_WaitingState'
		)
		{
			toDestroy();
		}
	}
	
	function registerInputs()
	{
		theInput.RegisterListener( this,								'OnLightAttack',  						'AttackLight' );
		theInput.RegisterListener( this,								'OnHeavyAttack', 						'AttackHeavy' );
																													
		theInput.RegisterListener( this,								'OnLightAttackAlt',  					'AttackWithAlternateLight' );
		theInput.RegisterListener( this,								'OnHeavyAttackAlt', 					'AttackWithAlternateHeavy' );
		
		FactsAdd("MagicSpellsCOMBATAssumedControls",, 1 );
	}
	
	function unRegisterInputs()
	{
		if ( !GetArdatBow().ardat_bow_active && !GetMagicDreamer().active )
		{
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackLight', 					'AttackLight' );
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackHeavy', 					'AttackHeavy' );
																												
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackWithAlternateLight', 		'AttackWithAlternateLight' );
			theInput.RegisterListener( thePlayer.GetInputHandler(), 	'OnCbtAttackWithAlternateHeavy', 		'AttackWithAlternateHeavy' );
		}
		else if ( GetArdatBow().ardat_bow_active )
		{
			GetArdatBow().Register_Ardat_Keys_MainState();
		}
		else if ( GetMagicDreamer().active )
		{
			register_swordless_input_spells();
		}
		
		FactsAdd("MagicSpellsCOMBATLeftControls",, 1 );
	}
	
	event OnAttackHit( optional manageBeh : bool ){}
	
	timer function resetHitAnim(deltaTime : float, id : int) 
	{
		isInHitAnimation = false;
	}
	
	event OnLightAttackAlt( action : SInputAction )
	{
		CbtAttackPC( action, false);
	}
	
	event OnHeavyAttackAlt( action : SInputAction )
	{
		CbtAttackPC( action, true);
	}
	
	function CbtAttackPC( action : SInputAction, isHeavy : bool )
	{
		var switchAttackType : bool;
		
		switchAttackType = GetMagicAddCombat().ShouldSwitchAttack_spells_combat();
		
		if ( !theInput.LastUsedPCInput() )
		{
			return;
		}
		
		if ( thePlayer.IsCiri() )
		{
		}
		else
		{
			if ( switchAttackType != isHeavy) 
			{
				OnHeavyAttack( action );
			}
			else
			{
				OnLightAttack( action );
			}
		}
	}
	
	event OnLightAttack( action : SInputAction )
	{
		finalPressedButton( action, false );
	}
	
	event OnHeavyAttack( action : SInputAction )
	{
		finalPressedButton( action, true );
	}
	
	function finalPressedButton( action : SInputAction, heavy : bool )
	{
		if ( !specialAction )
		{
			if ( IsPressed(action) && theInput.IsActionPressed('LockAndGuard') )
			{
				doingSpecialMeleeHorizontal	= false;
				doingSpecialMeleeVertikal	= false;
			
				if ( !isInHitAnimation && thePlayer.IsActionAllowed(EIAB_HeavyAttacks) 
						&& !thePlayer.IsPerformingFinisher() && !GetMagicAddCombat().checkForFinisher() 
							&& thePlayer.GetBehaviorVariable( 'combatActionType' ) != 8 && thePlayer.GetBIsInputAllowed() )
				{
					if ( spells_has_enough_stamina_custom ( 10 ) )
					{
						if ( !heavy )
						{
							OnSpecialActionPressed( false, true );
							return;
						}
						else
						{
							//&& ( !thePlayer.IsCurrentlyDodging() || thePlayer.GetBIsInputAllowed() || thePlayer.GetBIsCombatActionAllowed() )
							OnSpecialActionPressed( false );
							return;
						}
					}
					else
					{
						thePlayer.SoundEvent("gui_no_stamina");
					}
				}
			}
			
			if ( thePlayer.IsInCombat() )
			{
				if ( IsPressed(action) && heavy &&
					!isInHitAnimation && thePlayer.IsActionAllowed(EIAB_HeavyAttacks) 
						&& !thePlayer.IsPerformingFinisher() && !GetMagicAddCombat().checkForFinisher() 
							&& thePlayer.GetBehaviorVariable( 'combatActionType' ) != 8 && ( thePlayer.GetBIsInputAllowed() || thePlayer.GetCombatAction() == EBAT_HeavyAttack ) )
				{
					if( pressTimeL + doubleTap_window >= theGame.GetEngineTimeAsSeconds() )
					{
						if ( spells_has_enough_stamina_custom( getHeavySpecialCost() ) )
						{
							doubleTap = true;
							OnSpecialActionPressed( true );
							return;
						}
						else
						{
							thePlayer.SoundEvent("gui_no_stamina");
						}
					}
					else
					{
						doubleTap = false;
					}
					pressTimeL = theGame.GetEngineTimeAsSeconds();
				}
			}
			
			PlayBladeEffect( bladeGlow );

			if ( !cannotDoNormalAttacks )
			{
				if ( !heavy )
				{
					thePlayer.GetInputHandler().OnCbtAttackLight( action );
				}
				else
				{
					thePlayer.GetInputHandler().OnCbtAttackHeavy( action );
				}
			}
		}
	}
	
	var heavySpecialCost	: float;
	function getHeavySpecialCost() : float
	{
		switch( GetWitcherPlayer().GetEquippedSign() )
		{
			case ST_Yrden:
				{
					heavySpecialCost = 80;	// Sakura
				}
				break;
			case ST_Quen:
				{
					heavySpecialCost = 80;	// Cross
				}
				break;
			case ST_Igni:
				{
					heavySpecialCost = 50;	// Projectile
				}
				break;
			case ST_Axii:
				{
					heavySpecialCost = 80;		// Ground Hit
				}
				break;
			case ST_Aard:
				{	
					heavySpecialCost = 50;	// Charge
				}
				break;
			default:		
				break;
		}
		
		//heavySpecialCost = 0;					// debug
		
		return heavySpecialCost;
		//fastSlashes();
	} 	
	
	event OnManualAimKeyPressedAndReleased()
	{
		var forward, side 		: float;
	
		forward	= theInput.GetActionValue('GI_AxisLeftY');
		
		
		if ( !isInHitAnimation && thePlayer.IsActionAllowed(EIAB_HeavyAttacks) 
			&& !thePlayer.IsPerformingFinisher() && !GetMagicAddCombat().checkForFinisher() 
			&& thePlayer.GetBehaviorVariable( 'combatActionType' ) != 8 && ( thePlayer.GetBIsInputAllowed() || thePlayer.GetCombatAction() == EBAT_HeavyAttack ) )
		{
			if ( forward < -0.25 )
			{
				/*
				if ( spells_has_enough_stamina_custom ( projectileCost ) )
				{
					//OnSpecialActionPressedCustom( true );
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
				}
				*/
				
				if ( bladeGlow == 'moon' )
				{
					bladeGlow 		= 'default_nope';
					bladeSpecial 	= 'special_attack_glow';
				}
				else
				{
					bladeGlow 		= 'moon';
					bladeSpecial 	= 'special_attack_glow';
				}
				
				PlayBladeEffect( bladeGlow );
				SoundEvent("sign_aard_warmup");
			}
			else
			if ( forward > 0.25 )
			{
				/*
				if ( spells_has_enough_stamina_custom ( chargeCost ) )
				{
					//OnSpecialActionPressedCustom( false );
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
				}
				*/
				
				if ( bladeGlow == 'pulse' )
				{
					bladeGlow 		= 'default_nope';
					bladeSpecial 	= 'special_attack_glow';
				}
				else
				{
					bladeGlow 		= 'pulse';
					bladeSpecial 	= 'special_attack_glow';
				}
				
				PlayBladeEffect( bladeGlow );
				SoundEvent("sign_aard_warmup");
			}
		}
	}
	
	event OnSpecialActionPressed( heavy : bool, optional horizont : bool ){}
	event OnSpecialActionPressedCustom( projectile : bool ){}
	event OnSlashPreAttackEventEnd( wait : float, animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo ){}
	event OnSpecialChargeDamage( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo ){}
	event OnFastSlashDamage( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo ){}
	event OnGroundHitStart( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo ){}
	event OnGroundHitEnd( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo ){}
	event OnSakuraDamage( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo ){}
	
	
	
	var l_minSlideDistance 	: float;
	var speedSlide				: float;
	timer function slide_towards_target( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
	
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		movementAdjustor.CancelAll();
		ticket_spell = movementAdjustor.CreateNewRequest( 'spells_slide_to_spiritual_slash' );
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 500 );
		movementAdjustor.MaxLocationAdjustmentSpeed( ticket_spell, speedSlide );
		movementAdjustor.AdjustLocationVertically( ticket_spell, true );
		movementAdjustor.SlideTowards(ticket_spell, actorTarget, l_minSlideDistance, l_minSlideDistance );
		movementAdjustor.RotateTowards( ticket_spell, actorTarget );
	}
	
	var sakuraAtPlace	: bool;
	var sakuraPos		: Vector;
	var sakuraHead		: float;
	timer function slide_towards_target_sakura( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		var slidePos																: Vector;
	
		if ( thePlayer.GetVisibility() )
		{
			thePlayer.SetVisibility ( false );
		}
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		movementAdjustor.CancelAll();
		ticket_spell = movementAdjustor.CreateNewRequest( 'spells_slide_to_spiritual_slash' );
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 500 );
		movementAdjustor.MaxLocationAdjustmentSpeed( ticket_spell, MaxF( 20, speedSlide ) );
		//movementAdjustor.AdjustLocationVertically( ticket_spell, true );
		slidePos = actorTarget.GetWorldPosition() - actorTarget.GetWorldForward()*2;
		//movementAdjustor.SlideTo(ticket_spell, slidePos );
		movementAdjustor.SlideTo(ticket_spell, sakuraPos );
		movementAdjustor.RotateTo( ticket_spell, sakuraHead );
		
		
		if ( VecDistanceSquared2D( thePlayer.GetWorldPosition(), sakuraPos ) < 0.1*0.1 )
		{
			sakuraAtPlace = true;
			RemoveTimer('slide_towards_target_sakura');
		}
		
		/*
		if ( actorTarget.IsAttackerAtBack( thePlayer ) )
		{
			sakuraAtPlace = true;
			RemoveTimer('slide_towards_target_sakura');
		}
		*/
	}

	
	timer function rotate_towards_( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		ticket_spell = movementAdjustor.CreateNewRequest( 'Spells_rotation_sp_blade');
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 500 );
		movementAdjustor.MaxLocationAdjustmentSpeed( ticket_spell, 500 );
		if ( actorTarget && actorTarget.IsAlive() 
		&& ( !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_swordspells_to_camera') 
			|| theGame.GetEntityByTag('firstFastSlashTarget_Confirmed') || specialProjectile ) )
		{
			movementAdjustor.RotateTowards( ticket_spell, actorTarget, rotOffset );
		}
		else
		{
			movementAdjustor.RotateTo( ticket_spell, VecHeading( theCamera.GetCameraDirection() ) + rotOffset );
		}
	}
	
	function findTargetActorSpells()
	{
		var tmpActorTarget : CActor;
	
		actorTarget = NULL;
		
		tmpActorTarget = ((CActor) thePlayer.GetCombatActionTarget( EBAT_LightAttack ));
		
		if ( spells_checkAttitude( tmpActorTarget ) )
		{
			actorTarget = tmpActorTarget;
		}
		
		if ( !actorTarget )
		{
			if ( (CActor)thePlayer.GetDisplayTarget() && thePlayer.IsDisplayTargetTargetable() )
			{
				tmpActorTarget = (CActor)thePlayer.GetDisplayTarget();	
			}
			else if ( (CActor)thePlayer.GetTarget() )
			{
				tmpActorTarget = (CActor)thePlayer.GetTarget();
			}
			else if( !tmpActorTarget && thePlayer.IsCombatMusicEnabled() )
			{
				tmpActorTarget = thePlayer.moveTarget;	
			}
			
			if ( spells_checkAttitude( tmpActorTarget ) )
			{
				actorTarget = tmpActorTarget;
			}
		}
	}
	
	function fill_animArrayHorizontal()
	{
		animArrayHorizont.Clear();
			//animArrayHorizont.PushBack(			'man_geralt_sword_attack_strong_1_lp_70ms_spells' 			);	
			//animArrayHorizont.PushBack(			'man_geralt_sword_attack_strong_3_lp_70ms_spells' 			);
		animArrayHorizont.PushBack(			'man_geralt_sword_attack_strong_3_rp_70ms_spells' 			);	
			//animArrayHorizont.PushBack(			'man_geralt_sword_attack_strong_6_rp_70ms_spells' 			);	
		//animArrayHorizont.PushBack(			'man_geralt_sword_attack_strong_6_lp_70ms_spells' 			);	
			//animArrayHorizont.PushBack(			'man_geralt_sword_attack_strong_9_rp_70ms_spells' 			);	
		animArrayHorizont.PushBack(			'man_geralt_sword_attack_strong_8_rp_70ms_spells' 			);
	}
	var lastHorizontalInd	: int;
	function chooseHorizontalAnim()	:	name
	{
		var i 				: int;
		var attackName 		: name;
	
		if ( animArrayHorizont.Size() <= 0 )
		{
			fill_animArrayHorizontal();
		}
		
		i = RandDifferent( lastHorizontalInd, animArrayHorizont.Size() );
		attackName = animArrayHorizont[ i ];
		//animArrayHorizont.EraseFast( i );
		lastHorizontalInd = i;
		
		return attackName;
	}
	
	function fill_animArrayVertikal()
	{
		animArrayVertikal.Clear();
		
		//animArrayVertikal.PushBack(			'man_npc_longsword_attack_h_02_lp_spells'							);
		//animArrayVertikal.PushBack(			'man_npc_longsword_attack_h_05_rp_spells'							);
		
		animArrayVertikal.PushBack(			'man_npc_longsword_attack_l_06_lp_spells'							);	
		animArrayVertikal.PushBack(			'man_npc_sword_2hand_attack_l_1_spells'							);	
		
		animArrayVertikal.PushBack(			'man_geralt_sword_attack_heavy_special_rp_end_spells'				);	
		animArrayVertikal.PushBack(			'man_geralt_sword_attack_heavy_special_lp_end_spells'				);	

		//animArrayVertikal.PushBack(			'man_geralt_sword_attack_strong_1_rp_70ms_spells' 					);	
		//animArrayVertikal.PushBack(			'man_geralt_sword_attack_strong_8_lp_70ms_spells' 					);	
		//animArrayVertikal.PushBack(			'man_geralt_sword_attack_strong_9_lp_70ms_spells' 					);
		//animArrayVertikal.PushBack(			'man_geralt_sword_attack_strong_10_rp_70ms_spells'					);

		
		//animArrayVertikal.PushBack(			'man_geralt_sword_attack_fast_2_lp_40ms_spells'						);	
		//animArrayVertikal.PushBack(			'man_geralt_sword_attack_fast_6_lp_40ms_spells'						);
		//animArrayVertikal.PushBack(			'man_geralt_sword_attack_fast_6_rp_40ms_spells'						);
	}
	var lastVertikalInd	: int;
	function chooseVertikalAnim()	:	name
	{
		var i 			: int;
		var attackName 		: name;
	
		if ( animArrayVertikal.Size() <= 0 )
		{
			fill_animArrayVertikal();
		}
		
		//i = RandRange( animArrayVertikal.Size() );
		i = RandDifferent( lastVertikalInd, animArrayVertikal.Size() );
		attackName = animArrayVertikal[ i ];
		//animArrayVertikal.EraseFast( i );
		lastVertikalInd = i;
		
		//attackName = animArrayVertikal[ test_i ];
		
		if ( 	attackName == 'man_npc_longsword_attack_h_02_lp_spells'  )
					{ vertAngle = -10; }
		if (	attackName == 'man_npc_longsword_attack_h_05_rp_spells' )
					{ vertAngle = -15; }
		if (	attackName == 'man_npc_sword_2hand_attack_l_1_spells' )
					{ vertAngle = 35; }
		if (	attackName == 'man_geralt_sword_attack_strong_1_rp_70ms_spells' )
					{ vertAngle = -40; }
		if (	attackName == 'man_geralt_sword_attack_strong_8_lp_70ms_spells' )
					{ vertAngle = 40; }
		if (	attackName == 'man_geralt_sword_attack_strong_9_lp_70ms_spells' )
					{ vertAngle = -40; }
		if (	attackName == 'man_geralt_sword_attack_strong_10_rp_70ms_spells' )
					{ vertAngle = 30; }
		if ( 	attackName == 'man_npc_longsword_attack_l_06_lp_spells'  )
					{ vertAngle = -10; }
					
		if (	attackName == 'man_geralt_sword_attack_heavy_special_rp_end_spells' )
					{ vertAngle = 10; }
		if ( 	attackName == 'man_geralt_sword_attack_heavy_special_lp_end_spells'  )
					{ vertAngle = -15; }
		
		
		return attackName;
	}
	
	function fill_animArrayProjectile()
	{
		animArrayProjectile.Clear();
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_1_rp_70ms_spells' 		);		//vert		!	45		r d
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_1_lp_70ms_spells' 		);		//hor		!	-65		l d	
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_2_lp_70ms_spells' 		);		//vert		! 	-65		l d 	
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_3_rp_70ms_spells' 		);		//hor		!	80		r h
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_4_rp_70ms_spells' 		);		//ver		!	-40		r u
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_5_rp_70ms_spells' 		);		//ver		!	-60		l d spin
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_6_lp_70ms_spells' 		);		//hor		! 	70		r d spin
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_8_lp_70ms_spells' 		);		//ver		!	-40		r u spin
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_9_rp_70ms_spells' 		);		//hor		!	80		l h spin 
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_9_lp_70ms_spells' 		);		//ver		!	35		r d jump
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_10_rp_70ms_spells'		);		//ver		!	-35		l d jump
		animArrayProjectile.PushBack(			'man_geralt_sword_attack_strong_10_lp_70ms_spells'		);		//hor		!	-45		l d jump
	}
	function chooseSlashProjectileAnim()
	{
		var i 				: int;
		var attackName 		: name;
		var angle 			: float;
	
		if ( animArrayProjectile.Size() <= 0 )
		{
			fill_animArrayProjectile();
		}
		
		i = RandRange( animArrayProjectile.Size() );
		attackName = animArrayProjectile[ i ];
		animArrayProjectile.EraseFast( i );
		
		if ( 	attackName == 'man_geralt_sword_attack_strong_1_rp_70ms_spells'  )
					{ angle = 45; }
		if (	 attackName == 'man_geralt_sword_attack_strong_1_lp_70ms_spells' )
					{ angle = -65; }
		if (	 attackName == 'man_geralt_sword_attack_strong_2_lp_70ms_spells' )
					{ angle = -65; }
		if (	 attackName == 'man_geralt_sword_attack_strong_3_rp_70ms_spells' )
					{ angle = 80; }
		if (	 attackName == 'man_geralt_sword_attack_strong_4_rp_70ms_spells' )
					{ angle = -40; }
		if (	 attackName == 'man_geralt_sword_attack_strong_5_rp_70ms_spells' )
					{ angle = -60; }
		if (	 attackName == 'man_geralt_sword_attack_strong_6_lp_70ms_spells' )
					{ angle = 70; }
		if (	 attackName == 'man_geralt_sword_attack_strong_8_lp_70ms_spells' )
					{ angle = -40; }
		if (	 attackName == 'man_geralt_sword_attack_strong_9_rp_70ms_spells' )
					{ angle = 80; }
		if (	 attackName == 'man_geralt_sword_attack_strong_9_lp_70ms_spells' )
					{ angle = 35; }
		if (	 attackName == 'man_geralt_sword_attack_strong_10_rp_70ms_spells' )
					{ angle = -35; }
		if (	 attackName == 'man_geralt_sword_attack_strong_10_lp_70ms_spells' )
					{ angle = -45; }
		
		projectileAnim	= attackName;
		projectileAngle	= angle;
	}
}
state SpellsSpiritualBlade_State in SpellsSpiritualBlade
{
	event OnEnterState( prevStateName : name )
	{
		SpiritualBlade_State_Start();
	}
	
	event OnAttackHit( optional manageBeh : bool )
	{
		//theGame.witcherLog.AddMessage("OnAttackHit" );
	
		parent.RemoveTimer( 'resetHitAnim' );
		parent.isInHitAnimation = true;
		parent.AddTimer( 'resetHitAnim', 0.7 / thePlayer.GetAnimationTimeMultiplier() );
		
		
		GetMagicVigil().set_is_in_custom_anim( false );
		
		thePlayer.BlockAllActions( 'MagicSpellsSpiritualBlade', false );
		
		parent.RemoveTimer('rotate_towards_');
		
		parent.StopBladeEffect();
		
		parent.RemoveTimer( 'PlayTrailLongTimer' );
		SPGetSpiritualBladeTrailsLong().DestroyEffect('trail_heavy_sp');
		SPGetSpiritualBladeTrailsLong().DestroyEffect('trail_heavy_sp2');
		SPGetSpiritualBladeTrailsLong().DestroyEffect('heavy_trail_extended_fx');
		
		if ( !manageBeh )
		{
			exitSpecials();
		}
		
		
		parent.doingSpecialMeleeHorizontal	= false;
		parent.doingSpecialMeleeVertikal	= false;
		parent.doingSpecialMelee 			= false;
		parent.cannotDoSpecialSlash 		= false;
		parent.wasInBeh 					= false;
		parent.interrupted 					= true;
		parent.specialAction 				= false;
	}
	
	event OnSpecialActionPressed( heavy : bool, optional horizont : bool )
	{
		parent.cannotDoNormalAttacks = true;
	
		thePlayer.PauseStaminaRegen( 'SpellsAddCombatAction' );
	
		parent.RemoveTimer('deAttachSpecialLongTrail');
		parent.AddTimer('deAttachSpecialLongTrail', 0.0 );
	
		parent.RemoveTimer('StopBladeEffectTimer');
		parent.RemoveTimer('cannotDoNormalAttacks_timer');
	
		parent.specialAction 		= true;
	
		parent.wasInBeh = false;
		if ( thePlayer.GetBehaviorGraphInstanceName() == 'SpellsSpearBehavior2HGrip' ) { parent.wasInBeh = true; }
		
		thePlayer.SetGuarded(false);
		thePlayer.OnGuardedReleased();	
		
		thePlayer.BlockAllActions( 'MagicSpellsSpiritualBlade', true, parent.actionBlockingExceptions );
		
		parent.PlayBladeEffect( parent.bladeSpecial );
		
		if ( !heavy )
		{
			SpecialSlashPressed( horizont );
		}
		else
		{
			chooseHeavySpecial();
		}
	}
	
	function SpecialSlashPressed( optional horizont : bool )
	{
		var sett 		: SAnimatedComponentSlotAnimationSettings;
		var animName 	: name;
	
		Spells_drain_stamina_custom( 10, 0.5 );
	
		parent.doingSpecialMelee 			= true;
	
		parent.findTargetActorSpells();
		
		parent.AddTimer('rotate_towards_', 0.0001, true );
		
		if ( horizont )
		{
			parent.doingSpecialMeleeHorizontal	= true;
			animName = parent.chooseHorizontalAnim();
		}
		else
		{
			parent.doingSpecialMeleeVertikal	= true;
			animName = parent.chooseVertikalAnim();
		}
		
		sett.blendIn = 0.2f;
		sett.blendOut = 0.5f;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( animName, 'PLAYER_SLOT', sett );
		GetMagicVigil().set_is_in_custom_anim( true );
	
		OnSpecialSlashPressedProcess();
	}
	
	entry function OnSpecialSlashPressedProcess()
	{
		//theGame.witcherLog.AddMessage("SLASH START" );
		
		Sleep( 0.9 / thePlayer.GetAnimationTimeMultiplier() );
		
		//theGame.witcherLog.AddMessage("SLASH END" );
		exitSpecials();
	}
	event OnSlashPreAttackEventEnd( wait : float, animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo )
	{
		parent.cannotDoSpecialSlash = false;
		
		//parent.AddTimer('deAttachSpecialLongTrail', 0.2 / thePlayer.GetAnimationTimeMultiplier() );
		parent.RemoveTimer('rotate_towards_');
		doAttackSlash( animData, animInfo );
		SlashPreAttackEventEnd( 0.2 );
		//exitSpecials();
	}
	entry function SlashPreAttackEventEnd( wait : float )
	{
		//theGame.witcherLog.AddMessage("SLASH START" );
		
		Sleep( wait / thePlayer.GetAnimationTimeMultiplier() );
		parent.deAttachTrail();
		//theGame.witcherLog.AddMessage("SLASH END" );
		exitSpecials();
	}
	function doAttackSlash( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo )
	{
		var i 				: int;
		var actors			: array<CActor>;
		var actor			: CActor;
		var posPL			: Vector;
		var posAct			: Vector;
		var attAction 		: W3Action_Attack;
	
		if ( parent.doingSpecialMeleeHorizontal )
		{
			actors = thePlayer.GetNPCsAndPlayersInCone(3.3, VecHeading(thePlayer.GetHeadingVector()), 210, 100, ,  FLAG_OnlyAliveActors);
		}
		if ( parent.doingSpecialMeleeVertikal )
		{
			actors = thePlayer.GetNPCsAndPlayersInCone(2.3, VecHeading(thePlayer.GetHeadingVector()), 25, 100, ,  FLAG_OnlyAliveActors);
		}
		
		if ( actors.Size() > 0 )
		{
			posPL = thePlayer.GetWorldPosition();
			posPL.Z += 0.8;
			for( i=actors.Size()-1; i>=0; i-=1)
			{	
				posAct = actors[i].GetWorldPosition();
				if ( AbsF( posAct.Z - posPL.Z ) > 2.5 )
				{
					actors.EraseFast( i );
				}
				if ( !spells_checkAttitude( actors[i] ) )
				{
					actors.EraseFast( i );
				}
			}
		}
			
		if ( actors.Size() > 0 )
		{
			thePlayer.AddAbility( 'ForceDismemberment' );
		
			for( i = 0; i < actors.Size(); i += 1 )
			{
				actor = actors[i];
				
				actor.AddAbility( 'DisableFinishers', true );
			
				attAction = new W3Action_Attack in theGame.damageMgr;
				attAction.Init( (CGameplayEntity)thePlayer, actor, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
				theGame.params.ATTACK_NAME_HEAVY, thePlayer.GetName(), EHRT_Heavy, true, true, theGame.params.ATTACK_NAME_HEAVY, animData.swingType, animData.swingDir, true, false, false, false, , , , , );
				/*
				attAction.SetAttackAnimName( GetAnimNameFromEventAnimInfo( animInfo ) );
				attAction.SetHitTime( GetLocalAnimTimeFromEventAnimInfo( animInfo ) );
				attAction.SetWeaponEntity( thePlayer.GetInventory().GetItemEntityUnsafe( thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ) ) );
				attAction.SetWeaponSlot( 'r_weapon' );
				*/
				if ( parent.doingSpecialMeleeHorizontal )
				{
					attAction.SetSoundAttackType( 'wpn_slice' );
					//attAction.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, attAction.GetDamageValueTotal() * 0.05 );
					//attAction.SetCriticalHit();
					//attAction.SetIgnoreArmor( true );
				}
				else
				if ( parent.doingSpecialMeleeVertikal )
				{
					attAction.SetSoundAttackType( 'wpn_stab' );
					//attAction.SetCriticalHit();
					//attAction.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, attAction.GetDamageValueTotal() * 0.2 );
				}
				
				theGame.damageMgr.ProcessAction( attAction );	
		
				if( !actor.IsAlive() )
				{
					//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Killed" + "</font>"  );
				}
				
				/*
				if ( ( (CNewNPC)actor).IsShielded( NULL ) )
				{
					( (CNewNPC)actor).ProcessShieldDestruction();
				}
				*/
		
				delete attAction;
				
				actor.RemoveAbility( 'DisableFinishers' );
			}
			
			thePlayer.RemoveAbility( 'ForceDismemberment' );
		}
	}
	
	
	var continueFastSlash 	: bool;
	var fastSlashesActors		: array<CActor>;
	function chooseHeavySpecial()
	{
		switch( GetWitcherPlayer().GetEquippedSign() )
		{
			case ST_Aard:
				{
					ChargeAttack();
				}
				break;
			case ST_Axii:
				{
					Ground();
				}
				break;
			case ST_Igni:
				{
					SpiritualProjectile();
				}
				break;
			case ST_Quen:
				{
					Cross();
				}
				break;
			case ST_Yrden:
				{
					SakuraGeist();
				}
				break;
			default:	exitSpecials();		
				break;
		}
	} 	
		//asword3(4)
	
		//asword(12)
		//asword3(7)
		
	entry function SpiritualProjectile()
	{
		var sleepTime, sleepTime2			: float;
		var newPos							: Vector;
		var sett 							: SAnimatedComponentSlotAnimationSettings;
		var projectile	 					: SpiritualBladeProjectile;
		var projAngles						: EulerAngles;
		
		parent.findTargetActorSpells();
		
		if ( !theSound.SoundIsBankLoaded("monster_golem_dao.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem_dao.bnk", true );
		}
	
		parent.chooseSlashProjectileAnim();
	
		sleepTime = /*StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'debug_proj_timer' ) );*/	0.7;
		sleepTime2 = /*StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'debug_proj_timer2' ) );*/	0.1;
	
		parent.specialProjectile 	= true;
		
		sett.blendIn = 0.2f;
		sett.blendOut = 0.5f;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( parent.projectileAnim, 'PLAYER_SLOT', sett );
		GetMagicVigil().set_is_in_custom_anim( true );
		
		parent.AddTimer('rotate_towards_', 0.0001, true );
		
		Sleep( sleepTime / thePlayer.GetAnimationTimeMultiplier() );
		
		parent.RemoveTimer('rotate_towards_');
		
		//projAngles 	= parent.GetWorldRotation();
		projAngles.Roll 	= parent.projectileAngle;
		projAngles.Pitch 	= 0;
		projAngles.Yaw 		= 0;
		
		projectile = (SpiritualBladeProjectile)theGame.CreateEntity( parent.projectileTemp, parent.GetWorldPosition() );
		projectile.Init(thePlayer);
		projectile.AddTag('spells_custom_projs');
		projectile.SoundEvent("monster_golem_dao_cmb_swoosh_heavy");
		
		if ( parent.actorTarget && parent.actorTarget.IsAlive() 
			&& spells_checkAttitude( parent.actorTarget ) 
			&& thePlayer.IsEnemyVisible( parent.actorTarget )
			&& parent.actorTarget.GetGameplayVisibility()
			)
		{
			//projectile.ShootProjectileAtPosition( 0, 30, parent.actorTarget.GetBoneWorldPosition( spells_get_pelvis_name( parent.actorTarget ) ) + Vector( 0, 0, 0.5 ) );
			newPos = parent.actorTarget.GetBoneWorldPosition( spells_get_pelvis_name( parent.actorTarget ) ) + Vector( 0, 0, 0.5 );
			projectile.ShootProjectileAtPosition( 0, 30, VecInterpolate( parent.GetWorldPosition(), newPos, 5 ) );
		}
		else
		{
			projectile.ShootProjectileAtPosition( 0, 30, thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*10 + Vector( 0, 0, 2 ) );
		}
		//projectile.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
		
		
		projectile.initEffect( projAngles );
		//Spells_drain_stamina_custom( 30, 0.5 );
		Spells_drain_stamina_custom( parent.heavySpecialCost, 0.5 );
		
		Sleep( sleepTime2 / thePlayer.GetAnimationTimeMultiplier() );
		
		//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
		
		exitSpecials();
	}
	
	entry function ChargeAttack()
	{
		var sleepTime, sleepTime2			: float;
		var movementAdjustor				: CMovementAdjustor;
		var ticket 							: SMovementAdjustmentRequestTicket;
		var sett 							: SAnimatedComponentSlotAnimationSettings;
		var minSlideDistance				: float;
		
		parent.findTargetActorSpells();
		
		if ( parent.actorTarget && parent.actorTarget.IsAlive() 
			&& spells_checkAttitude( parent.actorTarget ) 
			&& parent.actorTarget.GetDistanceFromGround( 1.5 ) < 1.f 
			&& thePlayer.IsEnemyVisible( parent.actorTarget )
			&& parent.actorTarget.GetGameplayVisibility()
			)
		{
			Spells_drain_stamina_custom( parent.heavySpecialCost, 0.5 );
		
			thePlayer.SoundEvent("magic_yennefer_q310_spell_03");
			
			thePlayer.AddAbility( 'ForceDismemberment' );
		
			parent.specialCharge = true;
		
			sleepTime = 0.6;
			sleepTime2 = 0.25;
			
			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(false);
			sett.blendIn = 0.2f;
			sett.blendOut = 0.5f;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_approach_attack_1_spells', 'PLAYER_SLOT', sett );
			GetMagicVigil().set_is_in_custom_anim( true );
			
			thePlayer.GotoState('camera_spiritual_slash_state');
			
			minSlideDistance = ((CMovingPhysicalAgentComponent)thePlayer.GetMovingAgentComponent()).GetCapsuleRadius()
							+	((CMovingPhysicalAgentComponent)parent.actorTarget.GetMovingAgentComponent()).GetCapsuleRadius();
			
			/*
			movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
			movementAdjustor.CancelAll();
			ticket = movementAdjustor.CreateNewRequest( 'spells_slide_to_spiritual_slash' );
			movementAdjustor.AdjustmentDuration( ticket, sleepTime / thePlayer.GetAnimationTimeMultiplier() );
			movementAdjustor.AdjustLocationVertically( ticket, true );
			movementAdjustor.SlideTowards(ticket, parent.actorTarget, minSlideDistance, minSlideDistance );
			movementAdjustor.RotateTowards( ticket, parent.actorTarget );
			*/
			parent.l_minSlideDistance = minSlideDistance;
			parent.speedSlide = VecDistance( thePlayer.GetWorldPosition(), parent.actorTarget.GetWorldPosition() ) / sleepTime;
			parent.AddTimer('slide_towards_target', 0.0001, true );
			
			
			Sleep( sleepTime / thePlayer.GetAnimationTimeMultiplier() );
			
			parent.RemoveTimer('slide_towards_target');
			
			//theGame.witcherLog.AddMessage("sliding over " );
			
			Sleep( sleepTime2 / thePlayer.GetAnimationTimeMultiplier() );
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
		}
		
		exitSpecials();
	}
	event OnSpecialChargeDamage( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo )
	{
		var i 						: int;
		var actors					: array<CGameplayEntity>;
		var actor					: CActor;
		var attAction 				: W3Action_Attack;
		var attack_name_buff		: name;
	
		thePlayer.GatherEntitiesInAttackRange( actors, 'runeword2_light' );	
			
		if ( actors.Size() > 0 )
		{
			//effect.SoundEvent("sign_igni_charge_begin");
			
			thePlayer.AddAbility( 'ForceDismemberment' );
			
			for( i = 0; i < actors.Size(); i += 1 )
			{
				actor = (CActor)actors[i];
				
				if ( spells_checkAttitude( actor ) )
				{
					actor.AddAbility( 'DisableFinishers', true );
					
					if ( RandF() < 0.2 )
					{
						attack_name_buff = 'attack_heavy_knockdown';
					}
					else
					{
						attack_name_buff = 'attack_heavy';
					}
					
					attAction = new W3Action_Attack in theGame.damageMgr;
					attAction.Init( (CGameplayEntity)thePlayer, actor, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
					theGame.params.ATTACK_NAME_LIGHT, thePlayer.GetName(), EHRT_Heavy, true, true, theGame.params.ATTACK_NAME_LIGHT, animData.swingType, animData.swingDir, true, false, false, false,,,,,);
					/*
					attAction.SetAttackAnimName( GetAnimNameFromEventAnimInfo( animInfo ) );
					attAction.SetHitTime( GetLocalAnimTimeFromEventAnimInfo( animInfo ) );
					attAction.SetWeaponEntity( thePlayer.GetInventory().GetItemEntityUnsafe( thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ) ) );
					attAction.SetWeaponSlot( 'r_weapon' );
					*/
					
					attAction.SetSoundAttackType( 'wpn_slice' );
					
					theGame.damageMgr.ProcessAction( attAction );	
			
					if( !actor.IsAlive() )
					{
						//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Killed" + "</font>"  );
					}
					
					/*
					if ( ( (CNewNPC)actor).IsShielded( NULL ) )
					{
						( (CNewNPC)actor).ProcessShieldDestruction();
					}
					*/
			
					delete attAction;
					
					actor.RemoveAbility( 'DisableFinishers' );
				}
			}
			
			thePlayer.RemoveAbility( 'ForceDismemberment' );
		}
	}
		
		
		
	var swordDistort	: CEntity;
	entry function Ground()
	{
		var euler_swordDistort	: EulerAngles;
	
		/*
		if ( !theSound.SoundIsBankLoaded("monster_nazair_guard.bnk") )
		{
			theSound.SoundLoadBank( "monster_nazair_guard.bnk", true );
		}
		*/
		
		if ( !parent.effectsTemp )
		{
			parent.effectsTemp = getQSSpawner().ClearHorizonSpell.sp_blade_effects;
		}
		euler_swordDistort.Roll = -11; euler_swordDistort.Pitch = 0; euler_swordDistort.Yaw = 0; 
		swordDistort = theGame.CreateEntity( parent.effectsTemp, thePlayer.GetWorldPosition() );
		swordDistort.CreateAttachment( parent,  , Vector( -0.05, 0, 1.0 ), euler_swordDistort );
		swordDistort.PlayEffect('distort');
		swordDistort.SoundEvent("magic_man_prepare");
		swordDistort.DestroyAfter(2);
		
		parent.groundHit		= true;
		
		//thePlayer.AddAbility( 'ForceDismemberment' );
		
		parent.findTargetActorSpells();
		
		parent.AddTimer('rotate_towards_', 0.0001, true );
		
		thePlayer.BlockAction( EIAB_Movement, 'MagicSpellsSpiritualBlade' );
		thePlayer.RaiseForceEvent('ForceIdle');
	
		GetMagicVigil().set_is_in_custom_anim( true );
	
		thePlayer.DetachBehavior( 'SpellsSpiritualBladeAttack' );
		thePlayer.AttachBehaviorSync( 'SpellsSpiritualBladeAttack' );
		
		thePlayer.SetBehaviorVariable( 'AttackType', 7, true );
		thePlayer.SetBehaviorVariable( 'signType', 0.5 );
		thePlayer.RaiseForceEvent( 'Attack' );
	}
	event OnGroundHitStart( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo )
	{
		parent.RemoveTimer('rotate_towards_');
		
		thePlayer.SetBehaviorVariable( 'signType', 2.8 );
		parent.SoundEvent("cmb_wildhunt_boss_weapon_swoosh");
	}
	event OnGroundHitEnd( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo )
	{
		GCameraShake( 0.3, false, thePlayer.GetWorldPosition() );
	
		GroundHitEnd();
	}
	entry function GroundHitEnd()
	{
		var animsett 			: SAnimatedComponentSlotAnimationSettings;
		var groundBlast		: CEntity;
		var idlePose			: name;
		var ents 				: array<CGameplayEntity>;
		var rot 				: EulerAngles;
		
		Spells_drain_stamina_custom( parent.heavySpecialCost, 0.5 );
		
		swordDistort.Destroy();
		
		rot = thePlayer.GetWorldRotation();
		rot.Yaw -= 60;
		//rot.Pitch +=90;
		
		groundBlast = theGame.CreateEntity( parent.effectsTemp, TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*1.8 ), rot );
		groundBlast.PlayEffect('blade_ground_hit');
		//groundBlast.SoundEvent("monster_nazair_guard_combat_hits_ground");
		groundBlast.SoundEvent("magic_man_push");
		groundBlast.DestroyAfter(7);
		
		FindGameplayEntitiesInRange( ents, groundBlast, /*1.7*/ 2.0, 10, , FLAG_OnlyAliveActors );
		actualGroundHitDamage( ents );
	
		thePlayer.SetBehaviorVariable( 'signType', 1 );
	
		Sleep( 0.2 / thePlayer.GetAnimationTimeMultiplier() );
		
		exitSpecials();
	}
	function actualGroundHitDamage( ents : array<CGameplayEntity> )
	{
		var i 						: int;
		var actor					: CActor;
		var attAction 				: W3Action_Attack;
		var damage_action 		: W3DamageAction;
		var damage_value			: float;
		var attack_name_buff		: name;
		var dismember				: bool;
		var force 					: CEntity;
	
		dismember = false;
	
		for( i=ents.Size()-1; i>=0; i-=1)
		{	
			if ( !spells_checkAttitude( (CActor)ents[i] ) )
			{
				ents.EraseFast( i );
			}
		}
	
		for( i = 0; i < ents.Size(); i += 1 )
		{
			actor = (CActor)ents[i];
			
			actor.AddAbility( 'DisableFinishers', true );
			
			/*
			if ( RandF() < 0.2 )
			{
				attack_name_buff = 'attack_heavy_knockdown';
			}
			else
			{
				attack_name_buff = 'attack_heavy_stagger';
			}
			
			attAction = new W3Action_Attack in theGame.damageMgr;
			attAction.Init( (CGameplayEntity)thePlayer, actor, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
			theGame.params.ATTACK_NAME_HEAVY, thePlayer.GetName(), EHRT_Heavy, false, false, theGame.params.ATTACK_NAME_HEAVY, AST_Vertical, ASD_UpDown, true, false, false, false, , , , , );

			attAction.SetSoundAttackType( '' );
			//attAction.SetCriticalHit();
			
			if ( RandF() < 0.4 
				&& !actor.HasBuff( EET_Knockdown ) && !actor.HasBuff( EET_HeavyKnockdown ) 
				&& !actor.GetIsRecoveringFromKnockdown() && !actor.HasBuff( EET_Ragdoll ) )
			{
				attAction.AddEffectInfo( EET_HeavyKnockdown, 2 );;
			}
			else
			{
				attAction.AddEffectInfo( EET_LongStagger, 2 );;
			}
			
			if ( spells_can_dismember( actor ) )
			{
				//attAction.SetForceExplosionDismemberment();
			}
			
			//attAction.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, get_swords_damage_heavy(0)*2 );
			
			theGame.damageMgr.ProcessAction( attAction );	
			
			if ( ( (CNewNPC)actor).IsShielded( NULL ) )
			{
				( (CNewNPC)actor).ProcessShieldDestruction();
			}
	
			delete attAction;
			*/
			
			damage_action =  new W3DamageAction in this;
			damage_action.Initialize(thePlayer,actor,thePlayer,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
			damage_action.SetProcessBuffsIfNoDamage(true);
			damage_action.SetHitReactionType(EHRT_Heavy);
			//damage_action.SetHitEffect('');
			//damage_action.SetHitEffect('', true );
			//damage_action.SetHitEffect('', false, true);
			//damage_action.SetHitEffect('', true, true);
			damage_action.SetHitAnimationPlayType(EAHA_Default);
			
			damage_value = get_swords_damage_heavy( 0 );
			
			damage_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, damage_value * 5 );
			
			if ( RandF() < 0.4 
				&& !actor.HasBuff( EET_Knockdown ) && !actor.HasBuff( EET_HeavyKnockdown ) 
				&& !actor.GetIsRecoveringFromKnockdown() && !actor.HasBuff( EET_Ragdoll ) )
			{
				damage_action.AddEffectInfo( EET_HeavyKnockdown, 2 );;
			}
			else
			{
				damage_action.AddEffectInfo( EET_LongStagger, 2 );;
			}
			
			if ( spells_can_dismember( actor, true ) )
			{
				damage_action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( damage_action );
			delete damage_action;
			
			if ( !actor.IsAlive() )
			{
				dismember = true;
			}
			
			actor.RemoveAbility( 'DisableFinishers' );
		}
		
		if ( !dismember )
		{
			if ( !parent.forceTemp )
			{
				parent.forceTemp = getQSSpawner().ClearHorizonSpell.explosion_dismember_force;
			}
			force = theGame.CreateEntity( parent.forceTemp, parent.GetWorldPosition(), , , , true );
			force.DestroyAfter( 5.f );
		}
	}
	
	var slowedActor	: CActor;
	var slowdownID		: int;
	entry function Cross()
	{
		var animsett 			: SAnimatedComponentSlotAnimationSettings;
		var idlePose			: name;
	
		manageFastSlashActors( true );
		thePlayer.AddAbility( 'ForceDismemberment' );
	
		continueFastSlash					= false;
		parent.fastSlashes				= true;
		parent.fastSlashesStarted		= true;
		
		parent.findTargetActorSpells();
		
		parent.rotOffset = -5;
		parent.AddTimer('rotate_towards_', 0.0001, true );
		
		thePlayer.BlockAction( EIAB_Movement, 'MagicSpellsSpiritualBlade' );
	
		thePlayer.RaiseForceEvent('ForceIdle');
	
		GetMagicVigil().set_is_in_custom_anim( true );
	
		thePlayer.DetachBehavior( 'SpellsSpiritualBladeAttack' );
		thePlayer.AttachBehaviorSync( 'SpellsSpiritualBladeAttack' );
		
		thePlayer.SetBehaviorVariable( 'AttackType', 2, true );
		thePlayer.SetBehaviorVariable( 'signType', 1 );
		thePlayer.RaiseForceEvent( 'Attack' );
		
		Sleep( 0.4 / thePlayer.GetAnimationTimeMultiplier() );
		
		thePlayer.SetBehaviorVariable( 'signType', 2 );
		
		Sleep( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
		
		parent.fastSlashesStarted		= false;
		
		Spells_drain_stamina_custom( parent.heavySpecialCost, 0.5 );
		
		slowedActor = (CActor)theGame.GetEntityByTag('firstFastSlashTarget_Confirmed');
		if ( slowedActor || continueFastSlash )
		{
			//slowdownID = slowedActor.SetAnimationSpeedMultiplier( 0.1 );

		
			/*
			if ( theGame.GetEntityByTag('blade_delayed_stagger') )
			{
				Sleep( 0.02 );
				theGame.RemoveTimeScale( theGame.GetTimescaleSource(ETS_FinisherInput) );
			}
			*/
			
			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion( false );
			
			parent.rotOffset = 3;
			
			thePlayer.SetBehaviorVariable( 'AttackType', 3, true );
			thePlayer.SetBehaviorVariable( 'signType', 1.5 );
			thePlayer.RaiseForceEvent( 'Attack' );
			
			Sleep( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
			
			thePlayer.SetBehaviorVariable( 'AttackType', 4, true );
			thePlayer.SetBehaviorVariable( 'signType', 1.5 );
			thePlayer.RaiseForceEvent( 'Attack' );
			
			Sleep( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
			
			
			
			
			/*
			thePlayer.SetBehaviorVariable( 'AttackType', 7, true );
			thePlayer.SetBehaviorVariable( 'signType', 1.5 );
			thePlayer.RaiseForceEvent( 'Attack' );
			
			Sleep( 0.1 / thePlayer.GetAnimationTimeMultiplier() );
			
			thePlayer.SetBehaviorVariable( 'signType', 1 );
			
			Sleep( 0.6 / thePlayer.GetAnimationTimeMultiplier() );
			*/
			
			
			/*
			parent.rotOffset = -2;
			
			thePlayer.SetBehaviorVariable( 'AttackType', 5, true );
			thePlayer.SetBehaviorVariable( 'signType', 1.5 );
			thePlayer.RaiseForceEvent( 'Attack' );
			
			Sleep( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
			
			thePlayer.SetBehaviorVariable( 'AttackType', 6, true );
			thePlayer.SetBehaviorVariable( 'signType', 1.5 );
			thePlayer.RaiseForceEvent( 'Attack' );
			
			Sleep( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
			*/
			
			
		}
		
		exitSpecials();
	}
	event OnFastSlashDamage( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo )
	{
		var i 				: int;
		var actors			: array<CActor>;
		var ents			: array<CGameplayEntity>;
		var posPL			: Vector;
		var posAct			: Vector;
	
		actors.Clear();
		if ( GetAnimNameFromEventAnimInfo(animInfo) == 'man_npc_longsword_attack_h_01_lp_spells' )
		{
			//thePlayer.GatherEntitiesInAttackRange( ents, 'slash_long' );	
			actors = thePlayer.GetNPCsAndPlayersInCone(1.9, VecHeading(thePlayer.GetHeadingVector()), 10, 100, ,  FLAG_OnlyAliveActors);
			
			for( i=ents.Size()-1; i>=0; i-=1)
			{
				if ( ((CActor)ents[i]) )
				{
					actors.PushBack( ((CActor)ents[i]) );
				}
			}
			
			posPL = thePlayer.GetWorldPosition();
			posPL.Z += 0.8;
			for( i=actors.Size()-1; i>=0; i-=1)
			{	
				posAct = actors[i].GetWorldPosition();
				if ( AbsF( posAct.Z - posPL.Z ) > 2.5 )
				{
					actors.EraseFast( i );
				}
				if ( !spells_checkAttitude( actors[i] ) )
				{
					actors.EraseFast( i );
				}
			}
			
			if ( actors.Size() > 0 )
			{
				for( i=0; i<actors.Size(); i+=1 )
				{
					actors[i].AddTag('firstFastSlashTarget');
				}
				
				actualFastSlashDamage( actors, animData, true, true );
			}
			
			actors = thePlayer.GetNPCsAndPlayersInCone(1.9, VecHeading(thePlayer.GetHeadingVector()), 210, 100, ,  FLAG_OnlyAliveActors);
			
			posPL = thePlayer.GetWorldPosition();
			posPL.Z += 0.8;
			for( i=actors.Size()-1; i>=0; i-=1)
			{	
				posAct = actors[i].GetWorldPosition();
				if ( AbsF( posAct.Z - posPL.Z ) > 2.5 )
				{
					actors.EraseFast( i );
				}
				if ( !spells_checkAttitude( actors[i] ) )
				{
					actors.EraseFast( i );
				}
			}
			
			if ( actors.Size() > 0 )
			{
				continueFastSlash = true;
			}
		}
		else
		{
			actors = thePlayer.GetNPCsAndPlayersInCone(1.9, VecHeading(thePlayer.GetHeadingVector()), 210, 100, ,  FLAG_OnlyAliveActors);
			
			posPL = thePlayer.GetWorldPosition();
			posPL.Z += 0.8;
			for( i=actors.Size()-1; i>=0; i-=1)
			{	
				posAct = actors[i].GetWorldPosition();
				if ( AbsF( posAct.Z - posPL.Z ) > 2.5 )
				{
					actors.EraseFast( i );
				}
				if ( !spells_checkAttitude( actors[i] ) )
				{
					actors.EraseFast( i );
				}
			}
			
			if ( actors.Size() > 0 )
			{
				actualFastSlashDamage( actors, animData, false, false);
			}
		}
	}
	function actualFastSlashDamage( actors : array<CActor>, animData : CPreAttackEventData, canParry : bool, canDodge : bool  )
	{
		var i 				: int;
		var actor			: CActor;
		var attAction 		: W3Action_Attack;
	
		for( i = 0; i < actors.Size(); i += 1 )
		{
			actor = actors[i];
			
			attAction = new W3Action_Attack in theGame.damageMgr;
			attAction.Init( (CGameplayEntity)thePlayer, actor, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
			theGame.params.ATTACK_NAME_LIGHT, thePlayer.GetName(), EHRT_Heavy, canParry, canDodge, theGame.params.ATTACK_NAME_LIGHT, animData.swingType, animData.swingDir, true, false, false, false, , , , , );

			attAction.SetSoundAttackType( 'wpn_slice' );
			//attAction.SetCriticalHit();
			
			theGame.damageMgr.ProcessAction( attAction );	
			
			if ( ( (CNewNPC)actor).IsShielded( NULL ) )
			{
				( (CNewNPC)actor).ProcessShieldDestruction();
			}
	
			delete attAction;
		}
	}
	
	function manageFastSlashActors( val : bool )
	{
		var i 	: int;
		
		if ( val )
		{
			fastSlashesActors = thePlayer.GetNPCsAndPlayersInRange( 20, , , FLAG_OnlyAliveActors );
			for( i = 0; i < fastSlashesActors.Size(); i += 1 )
			{
				fastSlashesActors[i].AddAbility( 'DisableFinishers', true );
			}
		}
		else
		{
			//slowedActor.ResetAnimationSpeedMultiplier( slowdownID );
		
			for( i = 0; i < fastSlashesActors.Size(); i += 1 )
			{
				/*
				if ( fastSlashesActors[i].HasTag( 'firstFastSlashTarget_Confirmed' ) )
				{
					fastSlashesActors[i].GetRootAnimatedComponent().SetUseExtractedMotion( true );
				}
				*/
				
				fastSlashesActors[i].RemoveAbility( 'DisableFinishers' );
				fastSlashesActors[i].RemoveTag( 'firstFastSlashTarget' );
				fastSlashesActors[i].RemoveTag( 'firstFastSlashTarget_Confirmed' );
				fastSlashesActors[i].RemoveTag( 'blade_delayed_stagger' );
			}
			fastSlashesActors.Clear();
		}
	}
	
	
	entry function SakuraGeist()
	{
		var sleepTime, sleepTime2		: float;
		var movementAdjustor				: CMovementAdjustor;
		var ticket 						: SMovementAdjustmentRequestTicket;
		var sett 							: SAnimatedComponentSlotAnimationSettings;
		var minSlideDistance				: float;
		var pos, newPos, actPos			: Vector;
		var telEff							: CEntity;
		var camerastat						: CStaticCamera;
		var camRot							: EulerAngles;
		
		parent.findTargetActorSpells();
		
		if ( parent.actorTarget && parent.actorTarget.IsAlive() 
			&& spells_checkAttitude( parent.actorTarget ) 
			&& parent.actorTarget.GetDistanceFromGround( 1.5 ) < 1.f 
			&& thePlayer.IsEnemyVisible( parent.actorTarget )
			&& parent.actorTarget.GetGameplayVisibility()
			)
		{
			sleepTime = 0.6;
			sleepTime2 = 0.25;
			
			parent.sakuraAtPlace 				= false;
			parent.sakura 						= true;
			parent.sakuraEmpbrace 			= true;
			parent.sakuraCanAdjustCam 		= false;
			
			Spells_drain_stamina_custom( parent.heavySpecialCost, 0.5 );
		
			camerastat = (CStaticCamera)theGame.CreateEntity( getQSSpawner().ClearHorizonSpell.camera_cust, theCamera.GetCameraPosition() - theCamera.GetCameraForward()*1 + Vector( 0, 0, 1 ) , theCamera.GetCameraRotation() );
			camerastat.deactivationDuration = 0;
			camerastat.activationDuration = 3;
			camerastat.fadeStartDuration = 0;
			camerastat.fadeEndDuration = 0;
			camerastat.AddTag('stat_cam_test_spell');
			camerastat.Run();
			camerastat.DestroyAfter(5);
		
			if ( !parent.effectsTemp )
			{
				parent.effectsTemp = getQSSpawner().ClearHorizonSpell.sp_blade_effects;
			}
			telEff = theGame.CreateEntity( parent.effectsTemp, thePlayer.GetWorldPosition() + Vector( 0, 0, 0.3 ), thePlayer.GetWorldRotation() );
			telEff.PlayEffect('teleport_appear');
			telEff.PlayEffect('teleport_appear');
			telEff.SoundEvent("monster_spriggan_combat_leaves_rise");
			telEff.DestroyAfter(7);
		
			thePlayer.AddAbility( 'ForceDismemberment' );
			thePlayer.GotoState('camera_spiritual_slash_state');
			thePlayer.SoundEvent("magic_yennefer_q310_spell_03");
			thePlayer.BlockAction( EIAB_Movement, 'MagicSpellsSpiritualBlade' );
			thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
			thePlayer.SetCanPlayHitAnim(false);
			thePlayer.AddBuffImmunity_AllNegative('sakura_geist', true);
			thePlayer.EnableCharacterCollisions(false);
			
			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(false);
			sett.blendIn = 1.0f;
			sett.blendOut = 0.5f;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_teleport_in_addCSpells', 'PLAYER_SLOT', sett );
			
			Sleep( 0.6 / thePlayer.GetAnimationTimeMultiplier() );
			
			parent.blade.DestroyAllEffects();
			thePlayer.SetVisibility ( false );
			
			Sleep( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
			
			sett.blendIn = 0.2f;
			sett.blendOut = 0.5f;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_npc_longsword_idle_lp', 'PLAYER_SLOT', sett );
		
			actPos = parent.actorTarget.GetWorldPosition();
			//parent.sakuraPos = parent.actorTarget.PredictWorldPosition( sleepTime ) - parent.actorTarget.GetWorldForward() * 1.5;
			parent.sakuraPos = TraceFloor( actPos - parent.actorTarget.GetWorldForward() * 1.5 );
			if( !theGame.GetWorld().NavigationFindSafeSpot( parent.sakuraPos, 0.3, 0.3 , newPos ) )
			{
				theGame.GetWorld().NavigationFindSafeSpot( parent.sakuraPos, 0.3, 3 , newPos );
				parent.sakuraPos = TraceFloor( newPos );
			}
			//parent.sakuraHead = parent.actorTarget.GetHeading();
			
			//parent.speedSlide = VecDistance( thePlayer.GetWorldPosition(), actPos ) / sleepTime;
			//parent.AddTimer('slide_towards_target_sakura', 0.0001, true );
			
			thePlayer.TeleportWithRotation( parent.sakuraPos, parent.actorTarget.GetWorldRotation() );
			parent.sakuraCanAdjustCam 		= true;
			
			/*
			while( !parent.sakuraAtPlace && parent.actorTarget.IsAlive() )
			{
				Sleep( 0.01 );
			}
			*/
			//thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
			
			
			//Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
			
			Sleep( 0.01 / thePlayer.GetAnimationTimeMultiplier() );
		
			theGame.GetGameCamera().Activate( 0.7 );
		
			Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
			
			telEff = theGame.CreateEntity( parent.effectsTemp, thePlayer.GetWorldPosition() + Vector( 0, 0, 0.3 ), thePlayer.GetWorldRotation() );
			telEff.PlayEffect('teleport_appear_out');
			telEff.PlayEffect('teleport_appear_out');
			telEff.SoundEvent("monster_spriggan_combat_leaves_fall");
			telEff.SoundEvent("monster_spriggan_combat_leaves_fall");
			telEff.DestroyAfter(7);
			
			Sleep( 0.15 / thePlayer.GetAnimationTimeMultiplier() );
			
			thePlayer.SetVisibility ( true );
			parent.PlayBladeEffect( parent.bladeSpecial );
			parent.sakuraEmpbrace = false;
			
			
			//thePlayer.DestroyEffect('disappear_custom_spells_spiritual');
			
			if ( parent.actorTarget.IsAlive() )
			{
				minSlideDistance = ((CMovingPhysicalAgentComponent)thePlayer.GetMovingAgentComponent()).GetCapsuleRadius()
								+	((CMovingPhysicalAgentComponent)parent.actorTarget.GetMovingAgentComponent()).GetCapsuleRadius();
			
				movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
				movementAdjustor.CancelAll();
				ticket = movementAdjustor.CreateNewRequest( 'Spells_rotation_sakura');
				movementAdjustor.MaxRotationAdjustmentSpeed( ticket, 1080 );
				movementAdjustor.AdjustmentDuration(ticket, 0.2 / thePlayer.GetAnimationTimeMultiplier() );
				movementAdjustor.RotateTowards( ticket, parent.actorTarget );
				movementAdjustor.SlideTowards(ticket, parent.actorTarget, minSlideDistance, minSlideDistance );
				
				sett.blendIn = 0.3f;
				sett.blendOut = 0.5f;
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_attack_fast_back_1_rp_40ms_spells', 'PLAYER_SLOT', sett );
			
				if ( !theGame.IsDialogOrCutscenePlaying() )
				{
					thePlayer.GotoState('Combat');
				}
				else
				{
					thePlayer.PopState();
				}
			
				Sleep( 1 / thePlayer.GetAnimationTimeMultiplier() );
			}
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
		}
		
		exitSpecials();
	}
	event OnSakuraDamage( animData : CPreAttackEventData, animInfo : SAnimationEventAnimInfo )
	{
		var i 						: int;
		var actors					: array<CGameplayEntity>;
		var actor					: CActor;
		var attAction 				: W3Action_Attack;
		var attack_name_buff		: name;
		var effect					: CEntity;
		var force 					: CEntity;
	
		FindGameplayEntitiesInCone( actors, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetHeadingVector() ), 10, 1.9, 999 );
		
		if ( actors.Size() > 0 )
		{
			//effect.SoundEvent("sign_igni_charge_begin");
			
			for( i = 0; i < actors.Size(); i += 1 )
			{
				actor = (CActor)actors[i];
				
				if ( spells_checkAttitude( actor ) )
				{
					actor.AddAbility( 'DisableFinishers', true );
					
					attAction = new W3Action_Attack in theGame.damageMgr;
					attAction.Init( (CGameplayEntity)thePlayer, actor, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
					theGame.params.ATTACK_NAME_HEAVY, thePlayer.GetName(), EHRT_Heavy, false, false, theGame.params.ATTACK_NAME_HEAVY, animData.swingType, animData.swingDir, true, false, false, false,,,,,);
					
					attAction.SetSoundAttackType( 'wpn_slice' );
					
					if ( !actor.HasBuff( EET_Knockdown ) && !actor.HasBuff( EET_HeavyKnockdown ) 
							&& !actor.GetIsRecoveringFromKnockdown() && !actor.HasBuff( EET_Ragdoll ) )
					{
						attAction.AddEffectInfo( EET_HeavyKnockdown, 0.5 );
						
						effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation_1_hit_vampherd, false, actor );
						effect.PlayEffect( 'mutation_1_hit_aard' );
						effect.DestroyAfter(2);
					}
					
					if ( spells_can_dismember( actor ) )
					{
						//attAction.SetForceExplosionDismemberment();
					}
					
					theGame.damageMgr.ProcessAction( attAction );	
			
					if( !actor.IsAlive() )
					{
						//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Killed" + "</font>"  );
					}
					
					/*
					if ( ( (CNewNPC)actor).IsShielded( NULL ) )
					{
						( (CNewNPC)actor).ProcessShieldDestruction();
					}
					*/
			
					delete attAction;
					
					actor.RemoveAbility( 'DisableFinishers' );
				}
			}
		}
	}
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	entry function exitSpecials()
	{
		var animsett	: SAnimatedComponentSlotAnimationSettings;
		var idlePose	: name;
	
		parent.LockEntryFunction( true );
		exitSpecialsActual();
		
		parent.LockEntryFunction( false );
	}
	latent function exitSpecialsActual()
	{
		var entities 	: array<CEntity>;
		var i 			: int;
		var animsett	: SAnimatedComponentSlotAnimationSettings;
		var idlePose	: name;
		
		//theGame.witcherLog.AddMessage("exitSpecials" );
		
		if ( parent.groundHit )
		{
			parent.groundHit		= false;
			
			thePlayer.DetachBehavior( 'SpellsSpiritualBladeAttack' );
			//thePlayer.RemoveAbility( 'ForceDismemberment' );
			
			if ( thePlayer.GetCombatIdleStance() == 0.f ) { idlePose = 'man_npc_longsword_idle_rp'; } else { idlePose = 'man_npc_longsword_idle_lp'; }

			animsett.blendIn = 1;
			animsett.blendOut = 1;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', animsett );
			
			animsett.blendIn = 1;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', animsett );

			Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );

			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
			
			swordDistort.Destroy();
			
			GetMagicVigil().set_is_in_custom_anim( false );
		}
		
		if ( parent.fastSlashes )
		{
			parent.rotOffset = 0;
			
			parent.fastSlashes				= false;
			parent.fastSlashesStarted		= false;
			continueFastSlash 				= false;
			
			thePlayer.DetachBehavior( 'SpellsSpiritualBladeAttack' );
			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion( true );
			
			if ( thePlayer.GetCombatIdleStance() == 0.f ) { idlePose = 'man_npc_longsword_idle_rp'; } else { idlePose = 'man_npc_longsword_idle_lp'; }

			animsett.blendIn = 1;
			animsett.blendOut = 1;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', animsett );
			
			animsett.blendIn = 1;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', animsett );

			Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );

			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
			
			
			manageFastSlashActors( false );
			thePlayer.RemoveAbility( 'ForceDismemberment' );
			
			GetMagicVigil().set_is_in_custom_anim( false );
		}
		
		if ( parent.doingSpecialMelee )
		{
			GetMagicVigil().set_is_in_custom_anim( false );
			
			parent.doingSpecialMeleeHorizontal	= false;
			parent.doingSpecialMeleeVertikal	= false;
			parent.doingSpecialMelee 			= false;
		}
		
		if ( parent.specialCharge )
		{
			GetMagicVigil().set_is_in_custom_anim( false );
		
			parent.RemoveTimer('slide_towards_target');
			
			thePlayer.RemoveAbility( 'ForceDismemberment' );
		
			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
			
			if ( !theGame.IsDialogOrCutscenePlaying() )
			{
				thePlayer.GotoState('Combat');
			}
			else
			{
				thePlayer.PopState();
			}
			parent.specialCharge = false;
		}
		
		if ( parent.specialProjectile )
		{
			GetMagicVigil().set_is_in_custom_anim( false );
		
			parent.specialProjectile = false;
		}
		
		if ( parent.specialLineProjectile )
		{
			GetMagicVigil().set_is_in_custom_anim( false );
			
			parent.specialLineProjectile = false;
			
			parent.RemoveTimer('fire_line_effect');
		}
		
		if ( parent.specialGroundCast )
		{
			GetMagicVigil().set_is_in_custom_anim( false );
			
			parent.specialGroundCast = false;
		}
		
		if ( parent.sakura )
		{
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		
			thePlayer.SetVisibility ( true );
			//thePlayer.DestroyEffect('disappear_custom_spells_spiritual');
			thePlayer.EnableCharacterCollisions(true);
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('sakura_geist');
		
			parent.RemoveTimer('slide_towards_target_sakura');
			
			thePlayer.RemoveAbility( 'ForceDismemberment' );
		
			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
			
			if ( thePlayer.GetCurrentStateName() == 'camera_spiritual_slash_state' )
			{
				if ( !theGame.IsDialogOrCutscenePlaying() )
				{
					thePlayer.GotoState('Combat');
				}
				else
				{
					thePlayer.PopState();
				}
			}
			parent.sakura = false;
			parent.sakuraEmpbrace = false;
		}
		
		parent.RemoveTimer('rotate_towards_');
		
		parent.specialAction 				= false;
		parent.wasInBeh 					= false;
		
		parent.AddTimer('StopBladeEffectTimer', 0.5 / thePlayer.GetAnimationTimeMultiplier() );
		//parent.StopBladeEffect();
		parent.AddTimer('cannotDoNormalAttacks_timer', 0.2 / thePlayer.GetAnimationTimeMultiplier() );
		
		thePlayer.BlockAllActions( 'MagicSpellsSpiritualBlade', false );
		
		if ( theInput.IsActionPressed('LockAndGuard') )
		{
			if ( thePlayer.bLAxisReleased )
				thePlayer.ResetRawPlayerHeading();
			thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
			thePlayer.SetGuarded(true);				
			thePlayer.OnPerformGuard();
		}
		
		thePlayer.ResumeStaminaRegen( 'SpellsAddCombatAction' );
	}
	timer function cannotDoNormalAttacks_timer(deltaTime : float, id : int) 
	{
		parent.cannotDoNormalAttacks = false;
		//thePlayer.SetupCombatAction( EBAT_LightAttack, BS_Pressed );
		//thePlayer.EvadePressed(EBAT_Roll);
	}
	
	
	
	
	
	entry function SpiritualBlade_State_Start()
	{
		/*
		while ( thePlayer.GetBehaviorGraphInstanceName() != 'Gameplay' )
		{
			Sleep( 0.1 );
		}
		*/
		parent.LockEntryFunction( true );
		
		if ( !parent.trailsTemp )
		{
			parent.trailsTemp = getQSSpawner().ClearHorizonSpell.spiritualblade_trails;
		}
		if ( !parent.trailsLongTemp )
		{
			parent.trailsLongTemp = getQSSpawner().ClearHorizonSpell.spiritualblade_trails_special;
		}
		if ( !parent.effectsTemp )
		{
			parent.effectsTemp = getQSSpawner().ClearHorizonSpell.sp_blade_effects;
		}
		if ( !parent.forceTemp )
		{
			parent.forceTemp = getQSSpawner().ClearHorizonSpell.explosion_dismember_force;
		}
		if ( !parent.bladeTemp )
		{
			parent.bladeTemp = getQSSpawner().ClearHorizonSpell.spiritualblade_blade;
		}
		if ( !parent.projectileTemp )
		{
			parent.projectileTemp = getQSSpawner().ClearHorizonSpell.spiritual_blade_projectile;
		}
		if ( !parent.projectileEffTemp )
		{
			parent.projectileEffTemp = getQSSpawner().ClearHorizonSpell.spiritual_blade_projectile_effect;
		}
		
		SpiritualBlade_State_Proceed();
		
		parent.LockEntryFunction( false );
	}
	
	function SpiritualBlade_State_Proceed()
	{
		var vector_attach	: Vector;
		var euler_attach 	: EulerAngles;
	
		parent.AddTimer('watching', 0.01, true );
		parent.registerInputs();
		parent.active = true;
		
		FactsAdd("vigil_addCombat_blades_activated",,1);
		

		parent.reAttachBase();
		
		vector_attach.X = 0;
		vector_attach.Y = 0;
		vector_attach.Z = 0.32;
		euler_attach.Roll = -6;
		euler_attach.Pitch = 0;
		euler_attach.Yaw = 0;
		parent.blade = theGame.CreateEntity( parent.bladeTemp, thePlayer.GetWorldPosition() );
		parent.blade.CreateAttachment( parent, , Vector( -0.005, 0, 0.32 ), euler_attach );
		parent.blade.PlayEffect( parent.bladeGlow );
		parent.blade.PreloadEffect('moon');
		parent.blade.PreloadEffect('pulse');
		
		parent.createTrails();
		
		parent.PlayEffect('appear_blink');
		parent.SoundEvent("sign_aard_warmup");
		
		if ( GetMagicVigil().is_inside_energy )
		{
			parent.PlayEffect( 'invisible' );
			parent.blade.PlayEffect( 'invisible' );
		}
		
		/*
		euler_attach.Roll = 0;
		euler_attach.Pitch = 10;
		euler_attach.Yaw = 0;
		
		vector_attach.X = 0;
		vector_attach.Y = 0.04;
		vector_attach.Z = -0.2;
		*/
		
		//spear anim scale 1,1,0.23	z: 0
		// att z: 0.32, roll: -6, genichiro - 1.5,1.5,1
		
		
		
		
		
	}
	
	
	
	event OnCombatStarted()
	{
		enter2HGripBeh();
	}
	entry function enter2HGripBeh()
	{
		var animsett						: SAnimatedComponentSlotAnimationSettings;
		var stupidArray : array< name >;
	
		//theGame.witcherLog.AddMessage("enter2HGripBeh" );
	
		parent.LockEntryFunction(true);
		
		OnAttackHit( true );
		exitSpecialsActual();
		
		stupidArray.Clear();
		
		animsett.blendIn = 1;
		animsett.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );
		
		animsett.blendIn = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );

		Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		
		stupidArray.PushBack( 'SpellsSpearBehavior2HGrip' );
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		
		thePlayer.GotoState( 'Combat' );
		thePlayer.SetPlayerCombatStance( PCS_AlertNear, true );
		
		parent.LockEntryFunction(false);
		
	}
	
	event OnCombatEnded()
	{
		if ( thePlayer.GetBehaviorGraphInstanceName() == 'SpellsSpearBehavior2HGrip' )
		{
			exit2HGripBeh();
		}
	}
	entry function exit2HGripBeh()
	{
		var animsett						: SAnimatedComponentSlotAnimationSettings;
		var stupidArray : array< name >;
	
		//theGame.witcherLog.AddMessage("exit2HGripBeh" );
		parent.LockEntryFunction(true);
		
		OnAttackHit( true );
		exitSpecialsActual();
		
		stupidArray.Clear();
		
		/*
		animsett.blendIn = 0.5;
		animsett.blendOut = 0.5;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );
		
		animsett.blendIn = 0.5;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'locomotion_idle', 'PLAYER_SLOT', animsett );

		Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		*/
		
		if ( GetMagicVigil().customBehName != '' )
		{
			stupidArray.PushBack( GetMagicVigil().customBehName );
		}
		else
		{
			stupidArray.PushBack( 'Gameplay' );
		}
		thePlayer.ActivateAndSyncBehaviors( stupidArray );
		
		if ( 	!thePlayer.IsSwimming()
			&&	!theGame.IsDialogOrCutscenePlaying() 
			&& 	!thePlayer.IsInNonGameplayCutscene()
			&& 	!thePlayer.IsInGameplayScene()
			&& 	!theGame.IsCurrentlyPlayingNonGameplayScene()
			&& 	thePlayer.IsInCombat() 
			) 
		{
			thePlayer.GotoState( 'Combat' );
			thePlayer.SetPlayerCombatStance( PCS_AlertNear, true );
		}
		
		parent.LockEntryFunction(false);
	}
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	event OnLeaveState( nextStateName : name )
	{
		
	}
}


state camera_spiritual_slash_state in CR4Player extends ExtendedMovable 
{
	var was_in_combat			: bool;
	var camera 					: CCustomCamera;
	var init_pos				: Vector;

	event OnEnterState( prevStateName : name )
	{
		init_pos = thePlayer.GetWorldPosition();
		thePlayer.EnableManualCameraControl( false, 'spells_slash_spiritual' );
		//theGame.witcherLog.AddMessage("camera_slash_state " );
		super.OnEnterState(prevStateName);
	}
	
	event OnGameCameraTick( out moveData : SCameraMovementData, dt : float )
	{	
		camera = (CCustomCamera)theCamera.GetTopmostCameraObject();
		camera.SetAllowAutoRotation( true );
		UpdateCameraInteriorSlashSpiritual( moveData, dt );
		return true;
			//super.OnGameCameraTick( moveData, dt );
	}
	
	event OnGameCameraPostTick( out moveData : SCameraMovementData, dt : float )
	{
			//moveData.pivotRotationController.SetDesiredHeading( moveData.pivotRotationValue.Yaw );
			//moveData.pivotRotationController.SetDesiredPitch( moveData.pivotRotationValue.Pitch );
		
			//parent.OnGameCameraPostTick( moveData, dt );
		UpdateCameraInteriorSlashSpiritual( moveData, dt );
		return true;
			//super.OnGameCameraPostTick( moveData, dt );
	}
	
	event OnLeaveState( nextStateName : name )
	{
		//theGame.witcherLog.AddMessage("return state " );

	
		thePlayer.EnableManualCameraControl( true, 'spells_slash_spiritual' );
		super.OnLeaveState(nextStateName);
	}
	
	protected function UpdateCameraInteriorSlashSpiritual( out moveData : SCameraMovementData, timeDelta : float )
	{
		var destYaw : float;
		var targetPos : Vector;
		var playerToTargetVector : Vector;
		var playerToTargetAngles : EulerAngles;
		var playerToTargetPitch : float;
		var _tempVelocity : float;
		var playerChestPosition, displayTargetChestPosition : Vector;
		var boneIdx : int = -1;
		var actorDispTarget : CActor;
		
		if ( !SPGetSpiritualBlade().sakuraCanAdjustCam && SPGetSpiritualBlade().sakura )	{ return; }
		
		theGame.GetGameCamera().ChangePivotRotationController( 'CombatInterior' );
		theGame.GetGameCamera().ChangePivotDistanceController( 'Default' );
		theGame.GetGameCamera().ChangePivotPositionController( 'Default' );		
		
		moveData.pivotRotationController = theGame.GetGameCamera().GetActivePivotRotationController();
		moveData.pivotDistanceController = theGame.GetGameCamera().GetActivePivotDistanceController();
		moveData.pivotPositionController = theGame.GetGameCamera().GetActivePivotPositionController();
		
		DampFloatSpring(interiorCameraDesiredPositionMult, _tempVelocity, 10.f, 0.7f, timeDelta);
		
		moveData.pivotPositionController.SetDesiredPosition( parent.GetWorldPosition(), interiorCameraDesiredPositionMult ); 
		moveData.pivotDistanceController.SetDesiredDistance( 3.5f );
			
				/*
				if ( GetMagicVigil().actor )
				{
					playerToTargetVector = GetMagicVigil().actor.GetWorldPosition() - parent.GetWorldPosition();
					moveData.pivotRotationController.SetDesiredHeading( VecHeading( playerToTargetVector ), 0.5f );
				}
				else
					moveData.pivotRotationController.SetDesiredHeading( moveData.pivotRotationValue.Yaw, 0.5f );
				*/
				
		playerToTargetVector = parent.GetHeadingVector();
		moveData.pivotRotationController.SetDesiredHeading( VecHeading( playerToTargetVector ) , 2.f );
		
		
		if ( AbsF( playerToTargetVector.Z ) <= 1.f )
		{
			if ( parent.IsGuarded() )
				moveData.pivotRotationController.SetDesiredPitch( -25.f );
			else
				moveData.pivotRotationController.SetDesiredPitch( -15.f );
		}
		else
		{
			playerToTargetAngles = VecToRotation( playerToTargetVector );
			playerToTargetPitch = playerToTargetAngles.Pitch + 10;
			
			
			
			moveData.pivotRotationController.SetDesiredPitch( playerToTargetPitch * -1, 0.5f );
		}
	
		moveData.pivotPositionController.offsetZ = 1.55f;
		DampVectorSpring( moveData.cameraLocalSpaceOffset, moveData.cameraLocalSpaceOffsetVel, Vector( 0.f, -3.f, 0.f ), 0.1f, timeDelta );
	}	
}


class SpiritualBladeProjectile extends W3AdvancedProjectile
{
	var name0, name1, name2, name3	: name;
	var actorVictim					: CActor;
	var ent 						: CEntity;
	var poseffect,posttest			: Vector;
	var entities					: array< CGameplayEntity >;
	var i 							: Int;
	var effect 						: CEntity;
	var attAction 					: W3Action_Attack;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		effect = theGame.CreateEntity( SPGetSpiritualBlade().projectileEffTemp, GetWorldPosition() );
	}
	
	timer function check_for_cancel(deltaTime : float, id : int) 
	{
		RemoveTimers();
		Destroy();
	}
	
	timer function play_effect2(deltaTime : float, id : int) 
	{
		PlayEffect( name0 );
		PlayEffect( name1 );
		
	}

	event OnProjectileInit()
	{
		AddTimer('check_targets_aard', 0.0001, true );
	
		StopAllEffectsAfter(5);
		DestroyAfter(7);
		/*
		name0 = 'effects_90';
		name1 = 'effects_901';
		name2 = 'effects_902';
		
		PlayEffect( name0 );
		PlayEffect( name1 );
		PlayEffect( name2 );
		*/
		
	}
	
	function initEffect( angles : EulerAngles )
	{
		effect.CreateAttachment( this,,, angles );
	
		effect.PlayEffect( 'trail' );
		effect.PlayEffect( 'shoot' );
		AddTimer('play_effect', 0.025, true );
	}
	
	timer function play_effect(deltaTime : float, id : int) 
	{
		effect.PlayEffect( 'shoot' );
	}
	
	
	timer function check_targets_aard( deltaTime : float , id : int)
	{
		entities.Clear();
		FindGameplayEntitiesInSphere( entities, this.GetWorldPosition(), 1, 10 );
	
		if ( entities.Size() > 0 )
		{
			thePlayer.AddAbility( 'ForceDismemberment' );
		
			for( i = 0; i < entities.Size(); i += 1 )
			{
				victim = entities[i];
				
				if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
				{
					
					collidedEntities.PushBack(victim);
					
					victim.AddAbility( 'DisableFinishers', true );
				
					attAction = new W3Action_Attack in theGame.damageMgr;
					attAction.Init( (CGameplayEntity)thePlayer, victim, this, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
					'attack_heavy', thePlayer.GetName(), EHRT_Heavy, false, false, theGame.params.ATTACK_NAME_HEAVY, AST_NotSet, ASD_NotSet, true, false, false, false,,,,,);
					
					if ( RandF() < 0.4 )
					{
						attAction.AddEffectInfo( EET_Bleeding, 3 );
					}
					
					victim.SoundEvent("cmb_play_ger_stab_in");
					
					theGame.damageMgr.ProcessAction( attAction );	
			
					delete attAction;
					
					victim.RemoveAbility( 'DisableFinishers' );
					
				}
			}
			
			thePlayer.RemoveAbility( 'ForceDismemberment' );
		}
	}
	
	event OnDestroyed()
	{
		//theGame.witcherLog.AddMessage("AARD PROJ DESTROYED");
		RemoveTimer('check_targets_aard');
	}
}


function processSpiritualDamage( action : W3DamageAction )
{
	var bonePosition									: Vector;
	var boneRotation, rotation						: EulerAngles;
	var effect											: CEntity;
	var monsterCategory 								: EMonsterCategory;
	var tmpName 										: name;
	var tmpBool 										: bool;

	if( SPGetSpiritualBlade() )
	{
		if ( action.victim == thePlayer && SPGetSpiritualBlade().bladeGlow == 'moon' )
		{
			//theGame.GetMonsterParamsForActor( ((CActor) action.attacker), monsterCategory, tmpName, tmpBool, tmpBool, tmpBool );
			//if ( monsterCategory == MC_Specter || monsterCategory == MC_Vampire || monsterCategory == MC_Cursed || monsterCategory == MC_Magicals )
			//{
				action.processedDmg.vitalityDamage += action.processedDmg.vitalityDamage * 0.5;
			//}
		}
	
		if ( action.victim == thePlayer && action.IsActionMelee() && ((W3Action_Attack) action).IsParried() )
		{
			//SPGetSpiritualBlade().RemoveTimer('StopBladeEffectTimer');
			
			//if ( SPGetSpiritualBlade().bladeGlow != 'moon' /*&& SPGetSpiritualBlade().bladeGlow != 'pulse'*/ )
			//{
				SPGetSpiritualBlade().PlayEffect( 'sparks' );
			//}
			
			//SPGetSpiritualBlade().PlayBladeEffect( '2' );
			//SPGetSpiritualBlade().AddTimer('StopBladeEffectTimer', 0.5 );
		}
		
		/*
		if ( action.attacker == thePlayer && action.IsActionMelee() && ((W3Action_Attack) action).IsParried() )
		{
			SPGetSpiritualBlade().setDelayedStagger( ((CActor) action.victim) );
		}
		*/
		
		if ( action.attacker == thePlayer && action.IsActionMelee() )
		{
			addSpiritualDamage( action );
		
			if ( SPGetSpiritualBlade().doingSpecialMelee || SPGetSpiritualBlade().specialCharge )
			{
				if ( action.DealsAnyDamage() )
				{
					((CActor) action.victim).GetBoneWorldPositionAndRotationByIndex( ((CActor) action.victim).GetTorsoBoneIndex(), bonePosition, boneRotation );
					
					rotation	 		= ((CActor) action.victim).GetWorldRotation();
					rotation.Pitch 	= 0;
					
					if ( SPGetSpiritualBlade().doingSpecialMeleeHorizontal )
					{
						//theGame.witcherLog.AddMessage( "horizontal"  );
						rotation.Roll 	= 90;
					}
					else if ( SPGetSpiritualBlade().doingSpecialMeleeVertikal )
					{
						//theGame.witcherLog.AddMessage( "vertikal"  );
						rotation.Roll 	= SPGetSpiritualBlade().vertAngle;
					}
					else if ( SPGetSpiritualBlade().specialCharge )
					{
						//theGame.witcherLog.AddMessage( "vertikal"  );
						//rotation.Roll 	= SPGetSpiritualBlade().vertAngle;
						rotation.Roll = 70;
					}
					
					
					effect = theGame.CreateEntity( getQSSpawner().CommonSpells.explosions, bonePosition, rotation );
					effect.PlayEffect('slash_red');
					effect.DestroyAfter(3);		
					
					//theGame.witcherLog.AddMessage( ((W3Action_Attack) action).GetAttackAnimName()  );
					//theGame.witcherLog.AddMessage( SPGetSpiritualBlade().doingSpecialMelee  );
					//theGame.witcherLog.AddMessage( SPGetSpiritualBlade().doingSpecialMeleeHorizontal  );
					//theGame.witcherLog.AddMessage( action.GetSwingDirection()  );
				}
				else
				if ( ((W3Action_Attack) action).IsParried() )
				{
					SPGetSpiritualBlade().setDelayedStagger( ((CActor) action.victim) );
				}
			}
			
			if ( SPGetSpiritualBlade().fastSlashes )
			{
				//theGame.witcherLog.AddMessage( "fastslash"  );
			
				if ( ((W3Action_Attack) action).IsParried() )
				{
					/*
					theGame.RemoveTimeScale( theGame.GetTimescaleSource(ETS_FinisherInput) );
					theGame.SetTimeScale( 0.1, theGame.GetTimescaleSource(ETS_FinisherInput), theGame.GetTimescalePriority(ETS_FinisherInput), false );
					*/
					
					SPGetSpiritualBlade().setDelayedStagger( ((CActor) action.victim) );
					((CActor) action.victim).AddTag('blade_delayed_stagger');
				}
				
				if ( action.victim.HasTag('firstFastSlashTarget') && ( ((W3Action_Attack) action).IsParried() || action.DealsAnyDamage() ) )
				{
					action.victim.AddTag('firstFastSlashTarget_Confirmed');
					//action.victim.GetRootAnimatedComponent().SetUseExtractedMotion( false );
				}
				
				if ( !((W3Action_Attack) action).WasDodged() )
				{
					action.AddEffectInfo( EET_SpellsSlowDownCritical, 2 );
					
					if ( ( (CNewNPC)action.victim).IsShielded( NULL ) )
					{
						( (CNewNPC)action.victim).ProcessShieldDestruction();
					}
				}
			}
		}
	}
}

function addSpiritualDamage( action : W3DamageAction )
{
	var dmgMult										: float;
	var monsterCategory 								: EMonsterCategory;
	var tmpName 										: name;
	var tmpBool 										: bool;
	var healMult										: float;

	if ( action.DealsAnyDamage() )
	{
		if ( SPGetSpiritualBlade().doingSpecialMeleeHorizontal )
		{
			dmgMult = 0.05;
		}
		
		if ( SPGetSpiritualBlade().doingSpecialMeleeVertikal )
		{
			dmgMult = 0.2;
		}
		
		if ( SPGetSpiritualBlade().specialCharge )
		{
			dmgMult = 0.0;
		}
		
		if ( SPGetSpiritualBlade().groundHit )
		{
			dmgMult = 4.0;
		}
		
		if ( SPGetSpiritualBlade().fastSlashes )
		{
			dmgMult = 1.0;
		}
		
		if ( SPGetSpiritualBlade().sakura )
		{
			dmgMult = 2.0;
		}
	}
	
	if(	((CActor) action.victim).UsesEssence() )
	{	
		action.processedDmg.essenceDamage += action.processedDmg.essenceDamage * dmgMult;
	}
	else
	{
		action.processedDmg.vitalityDamage += action.processedDmg.vitalityDamage * dmgMult;
	}
	
	if ( SPGetSpiritualBlade().bladeGlow == 'moon' && !((SpiritualBladeProjectile)action.causer) )
	{
		dmgMult = 1.0;
		if(	((CActor) action.victim).UsesEssence() )
		{	
			action.processedDmg.essenceDamage += action.processedDmg.essenceDamage * dmgMult;
		}
		else
		{
			action.processedDmg.vitalityDamage += action.processedDmg.vitalityDamage * dmgMult;
		}
	
		/*
		theGame.GetMonsterParamsForActor( ((CActor) action.victim), monsterCategory, tmpName, tmpBool, tmpBool, tmpBool);
		if ( monsterCategory == MC_Specter || monsterCategory == MC_Vampire || monsterCategory == MC_Cursed || monsterCategory == MC_Magicals )
		{
			dmgMult = 0.5;
			if(	((CActor) action.victim).UsesEssence() )
			{	
				action.processedDmg.essenceDamage += action.processedDmg.essenceDamage * dmgMult;
			}
			else
			{
				action.processedDmg.vitalityDamage += action.processedDmg.vitalityDamage * dmgMult;
			}
			
			//theGame.witcherLog.AddMessage("monsterCategory = " + monsterCategory );
		}
		else
		{
			dmgMult = 0.5;
			if(	((CActor) action.victim).UsesEssence() )
			{	
				action.processedDmg.essenceDamage -= action.processedDmg.essenceDamage * dmgMult;
			}
			else
			{
				action.processedDmg.vitalityDamage -= action.processedDmg.vitalityDamage * dmgMult;
			}
		}
		
		if ( ((CActor) action.victim).HasAbility( 'ShadowFormActive' ) )
		{
			dmgMult = 9;
			if(	((CActor) action.victim).UsesEssence() )
			{	
				action.processedDmg.essenceDamage += action.processedDmg.essenceDamage * dmgMult;
			}
			else
			{
				action.processedDmg.vitalityDamage += action.processedDmg.vitalityDamage * dmgMult;
			}
			
			//theGame.witcherLog.AddMessage("Shadow Form " );
		}
		*/
	}
	
	if ( SPGetSpiritualBlade().bladeGlow == 'pulse' && !((SpiritualBladeProjectile)action.causer) )
	{
		dmgMult = 0.5;
		if(	((CActor) action.victim).UsesEssence() )
		{	
			action.processedDmg.essenceDamage -= action.processedDmg.essenceDamage * dmgMult;
		}
		else
		{
			action.processedDmg.vitalityDamage -= action.processedDmg.vitalityDamage * dmgMult;
		}
		
		if ( thePlayer.IsDoingSpecialAttack( true ) )
		{
			healMult = 0.02;
		}
		else
		if ( thePlayer.IsDoingSpecialAttack( false ) )
		{
			healMult = 0.004;
		}
		else
		if ( ((CActor)action.attacker).IsLightAttack( ((W3Action_Attack)action).GetAttackName() ) )
		{
			healMult = 0.01;
		}
		else
		if ( ((CActor)action.attacker).IsHeavyAttack( ((W3Action_Attack)action).GetAttackName() ) )
		{
			healMult = 0.013;
		}
		else
		{
			healMult = 0.002;
		}
		
		//theGame.witcherLog.AddMessage("healMult = " + healMult );
		
		GetWitcherPlayer().GainStat( BCS_Vitality, MinF( GetWitcherPlayer().GetMaxHealth()*healMult, action.GetDamageDealt() ) );
	}
}