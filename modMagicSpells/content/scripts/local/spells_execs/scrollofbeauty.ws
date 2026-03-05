state ScrollofBeauty in W3MagicVigil
{
	var damage_action			 						: W3DamageAction;
	var damage_value									: float;
	var actors 											: array<CActor>;
	var i												: int;
	var main_effect, effect_entity, effect_entity2		: CEntity;
	var target											: CActor; 
	var entities 										: array<CGameplayEntity>; 
	var position 										: Vector;
	var rotation 										: EulerAngles;
	var slotMatrix 										: Matrix;
	var energy_area   									: SpellsArenaDancers;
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
	var anim_names										: array<name>;


	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_ciri.bnk") )
		{
			theSound.SoundLoadBank( "magic_ciri.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("monster_golem_dao.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem_dao.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("qu_ep1_601.bnk") )
		{
			theSound.SoundLoadBank( "qu_ep1_601.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_man_mage.bnk") )
		{
			theSound.SoundLoadBank( "magic_man_mage.bnk", false );
		}
	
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
		
		if ( parent.spell_name == 'death_from_behind' )
		{
			gather_anims_beauty();
			death_from_behind_spell();
		}
		else
		if ( parent.spell_name == 'moon_dagger' )
		{
			beautiful_moon_dagger_spell();
		}
		else
		if ( parent.spell_name == 'sand_pillars' )
		{
			sand_pillars_spell();
		}
		else
		if ( parent.spell_name == 'ardat_bow' )
		{
			ardat_bow_start();
		}
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
		}
		else if ( animEventName == 'cast_throw' )
		{
			cast_spells_beauty();
			thePlayer.RemoveCustomOrientationTarget( 'MagicSpells' );
		}
		else if ( animEventName == 'cast_end' )
		{
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private entry function ardat_bow_start()
	{
		var ardat : ArdatBowSpells;
		
		if ( !GetArdatBow() 
			&& thePlayer.GetBIsCombatActionAllowed() 
			&& is_holding_sword_spells()
			&& !thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering()
			&& !thePlayer.IsHoldingItemInLHand()
			)
		{
			if ( !thePlayer.IsInCombat() )
			{
				GetAssassinChain().Destroy();
			
				if ( GetMagicAddCombat().active )
				{
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_WaitingState' );
				}
				if ( SPGetSpiritualBlade() )
				{
					SPGetSpiritualBlade().toDestroy();
				}
			}
			else
			{
				GetMagicVigil().set_is_in_custom_anim ( true );
			
				GetAssassinChain().Destroy();
			
				if ( SPGetSpiritualBlade() )
				{
					animAndEffectBeauty();
					
					Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
				
					SPGetSpiritualBlade().toDestroy();
				}
				
				if ( GetMagicAddCombat().active )
				{
					animAndEffectBeauty();
					
					Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
					
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_WaitingState' );
				}
				
				while( thePlayer.GetBehaviorGraphInstanceName() != 'Gameplay' )
				{
					Sleep(0.001);
				}
				
			}
			
			ardat = (ArdatBowSpells)theGame.CreateEntity( getQSSpawner().ScrollofBeauty.bow_of_ardat, thePlayer.GetWorldPosition() );
			ardat.AddTag('spells_ardat_bow_entity');
			
			//Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
		else if ( GetArdatBow() )
		{
			GetArdatBow().OnArdatCancel();
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
		}
		parent.GotoState( 'Vigil_Dreaming' );
	}
	function animAndEffectBeauty()
	{
		thePlayer.PlayEffect('generic_spell_lh');
		thePlayer.StopEffect('generic_spell_lh');	
	
		parent.sett.blendIn = 0.5f;
		parent.sett.blendOut = 0.5f;
	
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_work_sword_sharpening_03', 'PLAYER_SLOT', parent.sett );
	}
	
	private entry function sand_pillars_spell()
	{
		var sleep0			: float;
		var sleep1			: float;
		var hasTarget		: int;
		
		effect_entity = theGame.CreateEntity( getQSSpawner().ScrollofBeauty.scroll_of_beauty_effects, thePlayer.GetWorldPosition() );
		effect_entity.PlayEffect('trails'); effect_entity.PlayEffect('trails');
		effect_entity.StopAllEffectsAfter(1);
		//effect_entity.StopAllEffects();
		effect_entity.DestroyAfter(7);
		
		GetMagicEffectLeft().PlayEffect('assassin_hand_simple');
		GetMagicEffectRight().PlayEffect('assassin_hand_simple');
		
		register_cancel_input_spells();
		GetMagicVigil().set_is_in_custom_anim ( true );
		parent.can_interrupt = false;
		
		sleep0 = 2;
		sleep1 = 0.7;
		
		parent.sett.blendIn = 0.5f;
		parent.sett.blendOut = 0.5f;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'utility_regeneration_edit', 'PLAYER_SLOT', parent.sett );
		
		Sleep( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
		thePlayer.SoundEvent("magic_man_prepare");
		parent.can_interrupt = true;
		
		
		Sleep( sleep0 / thePlayer.GetAnimationTimeMultiplier() );
		
		Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		
			hasTarget = 0;
		
			actors = thePlayer.GetNPCsAndPlayersInRange( 15, 100, , FLAG_OnlyAliveActors );
			
			for( i = 0; i < actors.Size(); i += 1 )
			{
				target = actors[i];
				
				if ( spells_checkAttitude( target ) )
				{
					hasTarget += 1;
				
					rotation = EulerAngles(	0, 0, 0 );
					rotation.Roll += -90;
					
					effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().ScrollofBeauty.fireentity_effects, target.PredictWorldPosition( 0.2 ), target.GetWorldRotation() );
					
					effect_entity2 = theGame.CreateEntity( getQSSpawner().ScrollofBeauty.scroll_of_beauty_effects, TraceFloor( target.GetWorldPosition() ), rotation  );
					effect_entity2.PlayEffect('venom');
					effect_entity2.DestroyAfter(7);
					
					target.OnAardHit( NULL );
					
					damage_value = get_damage_value_for_blasts( target, GetMagicVigil().get_magic_spellpower() );
					//theGame.witcherLog.AddMessage("Spellpower Final  " + GetMagicVigil().get_magic_spellpower() );
					
					damage_action =  new W3DamageAction in this;
					damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_Heavy,CPS_Undefined,false, false, true, false );
					damage_action.SetProcessBuffsIfNoDamage(true);
					damage_action.SetCanPlayHitParticle( true );
					damage_action.SetHitAnimationPlayType(EAHA_Default);
					
					damage_action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage_value );
					damage_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage_value * 0.5 );
					damage_action.AddEffectInfo( EET_Knockdown, 2 ); 
					
					if ( spells_can_dismember( target ) )
					{
						damage_action.SetForceExplosionDismemberment();
					}
					
					theGame.damageMgr.ProcessAction( damage_action );
					delete damage_action;
				}
			}
			if ( hasTarget > 0 ) { effect_entity.SoundEvent("magic_man_sand_gust"); }

		
		Sleep( sleep1 / thePlayer.GetAnimationTimeMultiplier() );
		
		//thePlayer.PlayEffect('yrden_shock');
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	private entry function beautiful_moon_dagger_spell()
	{
		var sleep0			: float;
		var sleep1			: float;
		var proj 			: W3ThrownDaggerSpell;
		var euler_attach	: EulerAngles;
		var anim			: name;
	
		vector_attach = Vector( 0.5, 0, 0 );
		euler_attach = EulerAngles(	0, -90,	0 );
		
		effect_entity = theGame.CreateEntity( getQSSpawner().ScrollofBeauty.scroll_of_beauty_effects, parent.GetWorldPosition() );
		effect_entity.CreateAttachment( GetMagicEffectLeft(), , vector_attach );																
		effect_entity.PlayEffect('throw');
		effect_entity.StopAllEffects();
		effect_entity.DestroyAfter(5);
		
		if ( thePlayer.GetCombatIdleStance() == 0 )
		{
			anim = 'daggerthrow_custom';
			sleep0 = 0.68;
			sleep1 = 0.70;
		}
		else
		{
			anim = 'throwDaggerRight_custom';
			sleep0 = 0.75;
			sleep1 = 0.60;
			thePlayer.SetCombatIdleStance( 0.f );
		}
		
		register_cancel_input_spells();
		GetMagicVigil().set_is_in_custom_anim ( true );
		parent.can_interrupt = false;
		
		if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
		{
			parent.AddTimer('rotate_towards_target', 0.0001, true );
		}

		parent.templatename = "dlc\magicspellsrev\data\entities\scroll_of_beauty_throwable.w2ent";
		proj = (W3ThrownDaggerSpell)theGame.CreateEntity( getQSSpawner().ScrollofBeauty.scroll_of_beauty_throwable, thePlayer.GetWorldPosition() );
		proj.AddTag( 'spells_custom_projs' );
		proj.AddTag( 'spells_from_sign' );
		proj.Init(thePlayer);
		proj.CreateAttachment( GetMagicEffectLeft(), , vector_attach, euler_attach );
		proj.SoundEvent("monster_golem_dao_mv_foley_heavy");
		proj.AddTimer('safelock_destroy', 1 );
	
			parent.sett.blendIn = 0.5f;
			parent.sett.blendOut = 0.5f;
		
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( anim, 'PLAYER_SLOT', parent.sett );
			Sleep ( sleep0 / thePlayer.GetAnimationTimeMultiplier() );
	
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
			{
				targetPosition = parent.actor.GetBoneWorldPosition( spells_get_pelvis_name( parent.actor ) );
				targetPosition.Z += 0.3;
				
				proj.BreakAttachment();
				proj.PlayEffect('trail');
				proj.ShootProjectileAtPosition(0, 35, targetPosition );
				proj.DestroyAfter(10);
				proj.SoundEvent("q601_dagger_throw");
				proj.RemoveTimer('safelock_destroy');
				
				Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
			}
			else
			{
				position = thePlayer.GetWorldPosition();
				position.Z -= 10;
				proj.BreakAttachment();
				proj.Teleport( position );
				proj.DestroyAfter(2);
			}
			
		GetMagicVigil().RemoveTimer( 'rotate_towards_target' );	
		//thePlayer.PlayEffect('yrden_shock');
		parent.can_interrupt = true;
		
		Sleep ( sleep1 / thePlayer.GetAnimationTimeMultiplier() );
		
		//thePlayer.PlayEffect('yrden_shock');
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	private entry function death_from_behind_spell()
	{
		var camerastat										: CStaticCamera;
		var attack_name										: name;
	
		if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) && parent.actor.GetDistanceFromGround( 1.5 ) < 1.f )
		{
			GetMagicVigil().set_is_in_tel_spell( true );
		
			
			parent.common_effect = theGame.CreateEntity( getQSSpawner().ScrollofBeauty.scroll_of_beauty_effects, parent.GetWorldPosition() );
			parent.common_effect.CreateAttachment( thePlayer );
			parent.common_effect.PlayEffect('kinda_blur');
			parent.common_effect.StopAllEffectsAfter(0.5);
			parent.common_effect.DestroyAfter(5);
			
			parent.common_effect.SoundEvent("magic_ciri_disappear");
			
			set_player_invulnerable__teleport__beauty_spells();
			
			parent.can_interrupt = false;
		
			parent.sett.blendIn = 0.2f;
			parent.sett.blendOut = 0.5f;
			
			if ( is_holding_sword_spells() )
			{
				register_cancel_input_spells();
				GetMagicVigil().set_is_in_custom_anim ( true );
				attack_name = anim_names[ RandRange( anim_names.Size(), 1 ) ];
				//theGame.witcherLog.AddMessage( "SIZE " + (string)anim_names.Size() );
				//theGame.witcherLog.AddMessage( "NAME 0 " + (string)anim_names[0] );
				
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( attack_name, 'PLAYER_SLOT', parent.sett );
				
				parent.AddTimer('safelock_reset_state', 2 / thePlayer.GetAnimationTimeMultiplier() );
			}
			
			parent.hardlock = thePlayer.IsHardLockEnabled();
			if ( !parent.hardlock )
			{
				thePlayer.HardLockToTarget(true);
				parent.AddTimer('reset_teleport_hardlock_spells', 0.7 );
				parent.actor = thePlayer.GetTarget();
			}
			
			parent.cameralock_orig = thePlayer.IsCameraLockedToTarget();
			if ( !parent.cameralock_orig )
			{
				thePlayer.LockCameraToTarget(true);
				parent.AddTimer('reset_teleport_camera_spells', 0.7 );
			}
			
			parent.AddTimer('death_from_behind_spell_end2', 0.8 / thePlayer.GetAnimationTimeMultiplier() );
			parent.AddTimer('teleport_spells_remove_timescales', 0.8 / thePlayer.GetAnimationTimeMultiplier() );
			
			camerastat = (CStaticCamera)theGame.CreateEntity( getQSSpawner().ScrollofBeauty.camera_cust, theCamera.GetCameraPosition() - theCamera.GetCameraForward()*4, theCamera.GetCameraRotation() );
			camerastat.deactivationDuration = 0.2;
			camerastat.activationDuration = 0.2;
			camerastat.fadeStartDuration = 0.2;
			camerastat.fadeEndDuration = 0.2;
			camerastat.AddTag('stat_cam_test_spell');
			camerastat.Run();
			camerastat.DestroyAfter(2);
			
			//theGame.SetTimeScale(0.4, 'Geralt_teleport_spellz', 80, false );
			theGame.SetTimeScale(0.4, theGame.GetTimescaleSource(ETS_ThrowingAim), theGame.GetTimescalePriority(ETS_ThrowingAim) );
			
			parent.AddTimer('death_from_behind_spell_effect', 0.1 / thePlayer.GetAnimationTimeMultiplier() );
			parent.AddTimer('death_from_behind_spell_end', 0.3 / thePlayer.GetAnimationTimeMultiplier() );
			parent.AddTimer('death_from_behind_spell_interrupt', 0.75 / thePlayer.GetAnimationTimeMultiplier() );
			
		}
		else
		{
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	private function set_player_invulnerable__teleport__beauty_spells()
	{
		thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
		thePlayer.SetCanPlayHitAnim(false);
		thePlayer.AddBuffImmunity_AllNegative('god_spells_teleport_beauty', true);
		
		parent.AddTimer('set_player_invisible_beauty', 0.1 / thePlayer.GetAnimationTimeMultiplier() );
	}
	
	function gather_anims_beauty()
	{
		anim_names.Clear();
		
		
		anim_names.PushBack(			'man_geralt_sword_attack_strong_1_rp_70ms' 		);		//vert		!	45		r d
		anim_names.PushBack(			'man_geralt_sword_attack_strong_2_lp_70ms' 		);		//vert		! 	-65		l d 	
		anim_names.PushBack(			'man_geralt_sword_attack_strong_4_rp_70ms' 		);		//ver		!	-40		r u
		anim_names.PushBack(			'man_geralt_sword_attack_strong_5_rp_70ms' 		);		//ver		!	-60		l d spin
		anim_names.PushBack(			'man_geralt_sword_attack_strong_8_lp_70ms' 		);		//ver		!	-40		r u spin
		anim_names.PushBack(			'man_geralt_sword_attack_strong_9_lp_70ms' 		);		//ver		!	35		r d jump
		anim_names.PushBack(			'man_geralt_sword_attack_strong_10_rp_70ms'		);		//ver		!	-35		l d jump
		
		/*
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_1_rp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_2_rp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_3_rp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_4_rp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_5_rp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_6_rp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_7_rp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_8_rp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_9_rp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_10_rp_70ms' );		
		
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_1_lp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_2_lp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_3_lp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_4_lp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_5_lp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_6_lp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_7_lp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_8_lp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_9_lp_70ms' 	);
		anim_names.PushBack( 	'man_geralt_sword_attack_strong_10_lp_70ms'	);
		*/
	}

	private function cast_spells_beauty()
	{
		switch( parent.spell_name )
		{
			case 'arena_of_dancers':
				{
					theGame.GetEntitiesByTag('arena_dancers_spells',ents_destroy);
					for( i=0; i<ents_destroy.Size(); i+=1 )
					{
						ents_destroy[i].AddTimer('destroy_energy_area',0.0f);
					} 	
						
					thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
					position = MatrixGetTranslation(slotMatrix);
					rotation = thePlayer.GetWorldRotation();
					
					duration = 15;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
					
					parent.templatename = "dlc\magicspellsrev\data\entities\scroll_of_beauty_arena.w2ent";
						
					energy_area = (SpellsArenaDancers)theGame.CreateEntity( getQSSpawner().ScrollofBeauty.scroll_of_beauty_arena, TraceFloor( position ), rotation );
					energy_area.AddTimer('destroy_energy_area', duration );
					energy_area.AddTag('arena_dancers_spells');
					energy_area.AddTag( 'spells_from_sign' );
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}

				break;
			default:		
				break;
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}