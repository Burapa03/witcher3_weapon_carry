state Vigil_Casting in W3MagicVigil
{
	var actionBlockingExceptions : array<EInputActionBlock>;
	
	event OnEnterState( prevStateName : name )
	{
		parent.sp_stream_effects.Clear();
	
		if ( parent.filling_custom_spell_book )
		{
			MemorizeBookSpell( parent.spell_name );
			
			parent.GotoState( 'Vigil_Dreaming' );
			return true;
		}
	
		theGame.GetBehTreeReactionManager().CreateReactionEventIfPossible( thePlayer, 'CastSignAction', -1, 8.0f, -1.f, -1, true );
		
		parent.findActorTarget();
	
		actionBlockingExceptions.PushBack( EIAB_Movement 		);
		actionBlockingExceptions.PushBack( EIAB_RunAndSprint 	);
	  //actionBlockingExceptions.PushBack( EIAB_Roll 			);		
	  //actionBlockingExceptions.PushBack( EIAB_Dodge 			);
		actionBlockingExceptions.PushBack( EIAB_Climb 			);
		actionBlockingExceptions.PushBack( EIAB_Slide 			);
		actionBlockingExceptions.PushBack( EIAB_Sprint		 	);
	  //actionBlockingExceptions.PushBack( EIAB_Parry 			);
		
		thePlayer.BlockAllActions( 'MagicSpells', true, actionBlockingExceptions );
		
		parent.AddTimer( 'safelock_reset_state', 3 );
		spells_notifyStealthInternal( parent.spell_name );
		
		/*
		if ( parent.state_name == 'SwordRingSpells' )
		{
			thePlayer.SetBehaviorVariable	( 'combatActionType', (int)CAT_Attack );
			thePlayer.RaiseForceEvent	 	( 'CombatAction' );
		}
		else*/
		
		if ( parent.state_name != 'SwordRingSpells' 
			&& parent.spell_name != 'death_from_behind' 
			&& parent.spell_name != 'moon_dagger' 
			&& parent.spell_name != 'sand_pillars' 
			&& parent.spell_name != 'light_source_spell' 
			&& parent.spell_name != 'ardat_bow' 
			&& parent.spell_name != 'zeitgeist' 
			&& parent.spell_name != 'death_harbinger' 
			&& parent.spell_name != 'ardent'
			&& parent.spell_name != 'hybernation'
			&& parent.spell_name != 'assassin_chain'
			&& parent.spell_name != 'theta_weapon'
			&& parent.spell_name != 'ephemeral_blades'
			
			&& parent.spell_name != 'flame_of_dawn'
			&& parent.spell_name != 'blade_of_ulacile'
			&& parent.spell_name != 'blade_of_winter'
			&& parent.spell_name != 'poison_blade'
			&& parent.spell_name != 'ice_blade'
			&& parent.spell_name != 'hitokiri'
			&& parent.spell_name != 'vampiric_flame'
			
			&& parent.spell_name != 'stone_projectile'
			&& parent.spell_name != 'iceentity_projectile'
			&& parent.spell_name != 'fireflies'
			
			)
		{
			if ( parent.alternate && !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_to_camera') )
			{
				GetWitcherPlayer().OnRaiseSignEvent();
			}
			
			thePlayer.SetBehaviorVariable	( 'alternateSignCast', parent.alt );
			thePlayer.SetBehaviorVariable	( 'SignNum', (int)parent.act_signtype );
			thePlayer.SetBehaviorVariable	( 'combatActionType', (int)CAT_CastSign );
			thePlayer.RaiseForceEvent	 	( 'CombatAction' );
			thePlayer.SetBehaviorVariable	( 'IsCastingSign', 1 );
		}
		
		if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'disable_bloom_spells') )
		{
			if ( theGame.GetInGameConfigWrapper().GetVarValue('PostProcess', 'AllowBloom') )
			{
				parent.bloom_disabled = true;
				theGame.GetInGameConfigWrapper().SetVarValue('PostProcess', 'AllowBloom', "false" );
			}
		}
		
		parent.GotoState( parent.state_name );
	}
}

state Vigil_Dreaming in W3MagicVigil
{
	var boneRotation 							: EulerAngles;
	var bonePosition 							: Vector;
	var effect									: CEntity;
	var entities								: array< CEntity >;
	var i										: int;
	var ents_destroy							: array< CEntity >;
	
	
	event OnEnterState( prevStateName : name )
	{
		parent.customBehName = '';
	
		if ( parent.ardent_action )
		{
			parent.ardent_action = false;
			parent.ardent_end();
		}
	
		if ( thePlayer.GetCurrentStateName() == 'camera_slash_state' )
		{
			thePlayer.PopState();
			thePlayer.DestroyEffect('him_smoke_slash');
		}
		if ( parent.spell_name == 'death_harbinger' && !parent.harbinger_finished )
		{
			thePlayer.ResetAnimationSpeedMultiplier( parent.slow_id_harbinger );
			theGame.RemoveTimeScale( theGame.GetTimescaleSource(ETS_ThrowingAim) );
			
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('god_spells_harbinger');

			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
			thePlayer.DestroyEffect('him_smoke_orig');

			theGame.GetEntitiesByTag('transference_body_trails_effects_spells', ents_destroy );
			for( i=0; i<ents_destroy.Size(); i+=1 )
			{
				ents_destroy[i].RemoveTag('transference_body_trails_effects_spells');
				ents_destroy[i].StopAllEffectsAfter(1);
				ents_destroy[i].DestroyAfter(7);
			}

			//theGame.GetGuiManager().ShowNotification( "HACK FIX" );
		}
		
	
	
		parent.RemoveTimer( 'safelock_reset_state' );
	
		GetMagicEffectLeft().StopEffect('ma_valerie_');
		GetMagicEffectLeft().StopEffect('ma_winter_heavy');
		GetMagicEffectLeft().StopEffect('ma_quileg_heavy');
		//GetMagicEffectLeft().StopEffect('ma_valerie_1');
	
		GetMagicEffectLeft().StopEffect('assassin_hand_simple');
		GetMagicEffectRight().StopEffect('assassin_hand_simple');
	
		if ( parent.bloom_disabled )
		{
			parent.AddTimer('spells_enable_bloom', 2/*, , , , , true*/ );
		}
	
		if ( parent.alternate )
		{
			interrupt_stream();
		}
	
		thePlayer.BlockAllActions( 'MagicSpells', false);		

		thePlayer.RemoveCustomOrientationTarget( 'MagicSpells' );
		
		parent.RemoveTimer( 'rotate_towards_target' );
		parent.RemoveTimer( 'rotate_towards_camera' );

		thePlayer.SetBehaviorVariable	( 'IsCastingSign', 0 );
		parent.spell_name = '';
		parent.state_name = '';
		parent.is_in_custom_anim = false;
		//parent.is_in_custom_anim_sword = false;
		
		parent.set_is_in_custom_anim(false);
		
		parent.can_interrupt = false;
		
		if ( parent.cancelInputRegistered )
		{
			unregister_cancel_input_spells();
		}
		//theGame.witcherLog.AddMessage("Vigil Dreaming    "  );
		
		theGame.GetEntitiesByTag('spells_destroy_immediately',entities);
		for( i=0; i<entities.Size(); i+=1 )
		{
			entities[i].RemoveTag('spells_destroy_immediately');
			entities[i].StopAllEffects();
			entities[i].DestroyAfter(5);
		} 	
	}
	
	private function interrupt_stream()
	{
		var i								: int;
		var ents_destroy					: array< CEntity >;
		var ent_destr 	 	   				: CEntity;
		
		
		thePlayer.SetBehaviorVariable	( 'alternateSignCast', 0 );
		thePlayer.SetBehaviorVariable	( 'IsCastingSign', 0 );
		parent.alternate = false;
		
		if ( thePlayer.GetCurrentStateName() == 'camera_hack' )
		{
			thePlayer.PopState();
		}
		
		theGame.GetEntityByTag( 'spells_stream_collision' ).StopAllEffects();
		theGame.GetEntityByTag( 'spells_stream_collision' ).DestroyAfter(3);
		theGame.GetEntityByTag( 'spells_stream_collision' ).RemoveTag( 'spells_stream_collision' );
		
		GetMagicEffectLeft().SoundEvent("monster_dettlaff_monster_combat_trap_trapped_LP_stop");
		GetMagicEffectLeft().SoundEvent("magic_eredin_meteorite_marker_loop_stop");
		GetMagicEffectLeft().SoundEvent("monster_golem_ice_vfx_trail_loop_stop");
		//GetMagicEffectLeft().SoundEvent("magic_yennefer_necromancy_loop_stop");
		
		theGame.GetEntityByTag( 'spells_stream_collision_sound' ).Destroy();
		theGame.GetEntityByTag( 'spells_stream_collision_sound1' ).Destroy();
		theGame.GetEntityByTag( 'spells_stream_collision_sound2' ).DestroyAfter(1);
		theGame.GetEntityByTag( 'spells_stream_collision_sound2' ).RemoveTag( 'spells_stream_collision_sound2' );
		
		
		
		theGame.GetEntitiesByTag('spells_alt_stream',ents_destroy);
		for( i=0; i<ents_destroy.Size(); i+=1 )
		{
			ent_destr = ents_destroy[i];
			ent_destr.RemoveTag('spells_alt_stream');
			ent_destr.StopAllEffects();
			ent_destr.DestroyAfter(3);
		} 	
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}

state Vigil_Nightmare in W3MagicVigil
{
	event OnEnterState( prevStateName : name )
	{
		//theGame.witcherLog.AddMessage("Vigil_Nightmare");
		
		if ( parent.is_in_custom_anim )
		{
			react_to_damage();
		}
		else
		{
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private entry function react_to_damage()
	{
		//thePlayer.SoundSwitch( "opponent_weapon_type", 'empty');
		//thePlayer.SoundSwitch( "opponent_weapon_size", '');
		
		//theGame.witcherLog.AddMessage("Vigil_Nightmare CONTINUE");
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );

		Sleep(0.1f);
		
		if ( GetWitcherPlayer().GetStat(BCS_Vitality) <=0 )
		{
			thePlayer.RaiseForceEvent( 'Death' );
		}
		else 
		{
			/*
			thePlayer.SetBehaviorVariable( 'HitReactionDirection',	(int)thePlayer.GetBehaviorVariable('HitReactionDirection') 	);
			thePlayer.SetBehaviorVariable( 'isAttackReflected', 	thePlayer.GetBehaviorVariable('isAttackReflected')			);
			thePlayer.SetBehaviorVariable( 'HitReactionType', 		(int)thePlayer.GetBehaviorVariable('HitReactionType') 		);
			thePlayer.SetBehaviorVariable( 'HitReactionWeapon', 	thePlayer.GetBehaviorVariable('HitReactionWeapon') 			);
			thePlayer.SetBehaviorVariable( 'HitSwingDirection',		(int)thePlayer.GetBehaviorVariable('HitSwingDirection') 	); 
			thePlayer.SetBehaviorVariable( 'HitSwingType',			(int)thePlayer.GetBehaviorVariable('HitSwingType') 			);
			*/
			
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + thePlayer.GetBehaviorVariable( 'HitReactionType' ) + "</font>"  );
			
			if ( !GetMagicAddCombat().bladesBehavior )
			{
				if ( thePlayer.GetBehaviorVariable( 'HitReactionType' ) == 0 )
				{
					thePlayer.SetBehaviorVariable( 'HitReactionType', parent.spellsHRT ); 
				}
				
				thePlayer.SetHitReactionDirection( parent.actor_attacker );
				
				thePlayer.SoundSwitch( "opponent_weapon_type", 'empty');
				thePlayer.SoundSwitch("opponent_weapon_size", '');
				thePlayer.RaiseForceEvent( 'Hit' );
				thePlayer.SoundSwitch( "opponent_weapon_type", 'empty');
				thePlayer.SoundSwitch("opponent_weapon_size", '');
				//thePlayer.OnRangedForceHolster( true );
				//GetWitcherPlayer().SetCustomRotation( 'Hit', VecHeading( parent.actor_attacker.GetWorldPosition() - thePlayer.GetWorldPosition() ), 1080.f, 0.1f, false );
				thePlayer.CriticalEffectAnimationInterrupted("OnDbgHit");
				
				//thePlayer.SetBehaviorVariable( 'HitReactionType', 0 );
			}
			else
			{
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "BLADES BEH" + "</font>"  );
			}
		}
		
		parent.GotoState( 'Vigil_Dreaming' );
	}
}

state Vigil_watching_animation in W3PlayerWitcher
{
	var dmg_act 		: W3DamageAction;
	var dmg : float;
	var attacker : CGameplayEntity ;
	var melee, ranged, sign, env 		: bool;
	var hrt : EHitReactionType;
	
	event OnEnterState( prevStateName : name )
	{
		//theGame.witcherLog.AddMessage("OnEnterState Vigil_watching_animation");
	}
	
	
	event OnTakeDamage( action : W3DamageAction ) 
	{
		if ( action.victim == thePlayer && action.DealsAnyDamage() && !((W3Effect_Toxicity) action.causer) )
		{
			dmg = action.processedDmg.vitalityDamage;
			attacker = action.attacker;
			hrt = action.GetHitReactionType();
			melee = action.IsActionMelee();
			ranged = action.IsActionRanged();
			sign = action.IsActionWitcherSign();
			env = action.IsActionEnvironment();
			//dmg_act = action;
			GetMagicVigil().PushState('Vigil_Dreaming');
			react_to_damage_spells( action );
			//theGame.witcherLog.AddMessage("OnTakeDamage");
		}
	}
	
	private entry function react_to_damage_spells( action : W3DamageAction )
	{
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );

		Sleep(0.1f);
		thePlayer.RaiseForceEvent( 'Hit' );
		//parent.OnTakeDamage( dmg_act );
		//theGame.witcherLog.AddMessage("react_to_damage_spells");	
	
		dmg_act = new W3DamageAction in theGame.damageMgr;
		dmg_act.Initialize( attacker, thePlayer, GetMagicVigil(), thePlayer.GetName(), hrt, CPS_Undefined, melee, ranged, sign, env );
		dmg_act.SetUnderwaterDisplayDamageHack();
		dmg_act.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, dmg );
		theGame.damageMgr.ProcessAction( dmg_act );
		delete dmg_act;
		
		thePlayer.PopState();	
		
		
		/*
			thePlayer.SetBehaviorVariable( 'HitReactionDirection',	(int)thePlayer.GetBehaviorVariable('HitReactionDirection') 	);
			thePlayer.SetBehaviorVariable( 'isAttackReflected', 	thePlayer.GetBehaviorVariable('isAttackReflected')			);
			thePlayer.SetBehaviorVariable( 'HitReactionType', 		(int)thePlayer.GetBehaviorVariable('HitReactionType') 		);
			thePlayer.SetBehaviorVariable( 'HitReactionWeapon', 	thePlayer.GetBehaviorVariable('HitReactionWeapon') 			);
			thePlayer.SetBehaviorVariable( 'HitSwingDirection',		(int)thePlayer.GetBehaviorVariable('HitSwingDirection') 	); 
			thePlayer.SetBehaviorVariable( 'HitSwingType',			(int)thePlayer.GetBehaviorVariable('HitSwingType') 			);
			
		*/
			
			
	}
	
	
	event OnLeaveState( nextStateName : name )
	{
		//theGame.witcherLog.AddMessage("OnLeaveState Vigil_watching_animation");
	}
}