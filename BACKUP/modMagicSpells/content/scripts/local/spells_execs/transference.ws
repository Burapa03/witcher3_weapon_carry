state Transference in W3MagicVigil
{
	var damage_action			 						: W3DamageAction;
	var damage_value									: float;
	var actors 											: array<CActor>;
	var i												: int;
	var main_effect, effect_entity, quileg_stream		: CEntity;
	var target											: CActor; 
	var entities 										: array<CGameplayEntity>; 
	var position 										: Vector;
	var rotation 										: EulerAngles;
	var targetRotation                                  : EulerAngles;
	var slotMatrix 										: Matrix;
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var distance										: float;
	var CustomEffect									: SCustomEffectParams;
	var castDir											: Vector;
	var targetPosition									: Vector;
	var teleportPosition								: Vector;
	var camerastat										: CStaticCamera;
	var camera 											: CCustomCamera;
	var actorlock_orig									: bool;
	var anim_names										: array<name>;
	var anim_name										: name;
	
	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("monster_dettlaff_vampire.bnk") )
		{
			theSound.SoundLoadBank( "monster_dettlaff_vampire.bnk", false );
		}
	
		
		/*
		if ( parent.spell_name == 'assassin_tornado' )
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
		else*/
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
		
		if ( parent.spell_name == 'space_distort_spell' )
		{
			space_distort_spell_start();
		}
		else
		if ( parent.spell_name == 'death_harbinger' )
		{
			death_harbinger_spell();
		}
		else
		if ( parent.spell_name == 'theta_weapon' )
		{
			theta_weapon_spell();
		}
		else
		{
			GetMagicEffectLeft().PlayEffect('transference_hand');
			GetMagicEffectLeft().StopEffect('transference_hand');
		}
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
		}
		if ( animEventName == 'cast_throw' )
		{
			if ( parent.spell_name == 'space_distort_spell' )
			{
				//space_distort_spell_end();
			}
		}
		if ( animEventName == 'cast_end' )
		{
			cast_spells_transference();
			cast_spells_teleportation_spell();
			if ( parent.spell_name != 'space_distort_spell' )
			{
				parent.GotoState( 'Vigil_Dreaming' );
			}
		}
	}
	
	private entry function theta_weapon_spell()
	{
		var bowCheck				: bool;
	
		bowCheck = false;
		parent.customBehName = '';
	
		if ( parent.spell_name == 'theta_weapon' && is_holding_sword_spells(true) )
		{
			GetMagicVigil().set_is_in_custom_anim ( true );
		
			if ( !thePlayer.IsInCombat() )
			{
				animAndEffectTrans();
				
				Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
				
				if ( GetMagicAddCombat().GetCurrentStateName() != 'Magic_AdditionalCombat_Spear' )
				{
					GetAssassinChain().Destroy();
					
					if ( SPGetSpiritualBlade() )
					{
						SPGetSpiritualBlade().toDestroy();
					}
					if ( GetArdatBow() )
					{
						GetArdatBow().OnArdatCancelForce();
					}
					
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_Spear' );
				}
				else
				{
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_WaitingState' );
				}
			}
			else
			{
				if ( GetMagicAddCombat().GetCurrentStateName() != 'Magic_AdditionalCombat_Spear' )
				{
					GetAssassinChain().Destroy();
					
					if ( GetArdatBow() )
					{
						bowCheck = true;
						GetArdatBow().OnArdatCancel();
					}
					
					if ( SPGetSpiritualBlade() )
					{
						parent.customBehName = 'SpellsSpearBehavior';
					
						animAndEffectTrans();
						
						Sleep( 0.6 / thePlayer.GetAnimationTimeMultiplier() );
					
						SPGetSpiritualBlade().toDestroy();
						
						Sleep( 0.1 / thePlayer.GetAnimationTimeMultiplier() );
					}
					else if ( bowCheck )
					{
						while( thePlayer.GetBehaviorGraphInstanceName() != 'Gameplay' && bowCheck )
						{
							Sleep(0.001);
						}
						bowCheck = false;
						
						animAndEffectTrans();
						
						Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
					}
					else
					{
						animAndEffectTrans();
						
						Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
					}
					
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_Spear' );
				}
				else
				{
					animAndEffectTrans();
					
					Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
					
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_WaitingState' );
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
	function animAndEffectTrans()
	{
		thePlayer.PlayEffect('generic_spell_lh');
		thePlayer.StopEffect('generic_spell_lh');	
	
		parent.sett.blendIn = 0.5f;
		parent.sett.blendOut = 0.5f;
	
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_work_sword_sharpening_03', 'PLAYER_SLOT', parent.sett );
	}
	
	private entry function death_harbinger_spell()
	{
		var movementAdjustor	: CMovementAdjustor;
		var ticket 				: SMovementAdjustmentRequestTicket;
		var pos					: Vector;
		var dummy				: CEntity;
		var hitTargets			: array<CGameplayEntity>;
		var disable_force_dis	: bool;
		var wound 				: name;
		var temp 				: CR4Player;
		var weaponEntity		: CItemEntity;
		var newPos				: Vector;
		var camerastat			: CStaticCamera;
		var last_enemy			: bool;
		var at_least_one		: bool;
		var slowww				: float;
	
		parent.LockEntryFunction(true);
	
		parent.RemoveTimer( 'safelock_reset_state' );
	
		last_enemy = false;
		at_least_one = false;
	
		slowww  = 0.1;
	
		actors = thePlayer.GetNPCsAndPlayersInRange( 20, 100, , FLAG_ExcludePlayer + FLAG_OnlyAliveActors);
		
		for( i=actors.Size()-1; i>=0; i-=1)
		//for( i=0; i<actors.Size(); i+=1 )
		{	
			if ( !spells_checkAttitude( actors[i] ) )
			{
				actors.EraseFast( i );
			}
		}
		
		if ( actors.Size()>0 )
		{
			//thePlayer.SoundEvent("monster_dettlaff_vampire_movement_whoosh_med");
		
			for( i = 0; i < actors.Size(); i += 1 )
			{
				if ( actors[i].IsAlive() && actors[i].GetDistanceFromGround( 1.5 ) < 1.f && thePlayer.IsEnemyVisible( actors[i] ) && actors[i].GetGameplayVisibility() )
				{
					at_least_one = true;
				}
			}
			
			if ( at_least_one )
			{
				parent.slow_id_harbinger = -1;
			
				parent.harbinger_finished = false;
			
				gather_anims_harbinger();
			
				main_effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().Transference.transference_spell, false, thePlayer );
				main_effect.PlayEffect('smoke');
				main_effect.StopEffect('smoke');
				main_effect.SoundEvent("magic_yennefer_q310_spell_01");
				main_effect.DestroyAfter(5);
			
				GetMagicVigil().set_is_in_custom_anim ( true );
				register_cancel_input_spells();
				parent.can_interrupt = false;

				//thePlayer.EnableCharacterCollisions(false);
				thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
				thePlayer.SetCanPlayHitAnim(false);
				thePlayer.AddBuffImmunity_AllNegative('god_spells_harbinger', true);
			
				thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(false);
				//create_transference_body_trails( 5 );
				thePlayer.PlayEffect('him_smoke_orig');
				
				if ( !thePlayer.HasBuff( EET_Blizzard ) )
				{
					theGame.SetTimeScale( slowww, theGame.GetTimescaleSource(ETS_ThrowingAim), theGame.GetTimescalePriority(ETS_ThrowingAim) );
					if ( !thePlayer.HasBuff( EET_EyeOfTheStorm ) )
					{
						parent.slow_id_harbinger = thePlayer.SetAnimationSpeedMultiplier( 1 / theGame.GetTimeScale() );
					}
				}
				
				for( i = 0; i < actors.Size(); i += 1 )
				{
					if ( actors[i].IsAlive() && actors[i].GetDistanceFromGround( 1.5 ) < 1.f && thePlayer.IsEnemyVisible( actors[i] ) && actors[i].GetGameplayVisibility() )
					{
						parent.create_transference_body_trails2( 2 );
						
						if ( i == actors.Size()-1 )
						{
							last_enemy = true;
						}
						spells_slide_to_enemies( actors[i], last_enemy );
					}
				}
				
				if ( last_enemy ) 
				{ 
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}
				
				thePlayer.ResetAnimationSpeedMultiplier( parent.slow_id_harbinger );
				theGame.RemoveTimeScale( theGame.GetTimescaleSource(ETS_ThrowingAim) );
				
				parent.can_interrupt = true;
				
				//thePlayer.EnableCharacterCollisions(true);
				thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
				thePlayer.SetCanPlayHitAnim(true);
				thePlayer.RemoveBuffImmunity_AllNegative('god_spells_harbinger');
				
				thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
				thePlayer.DestroyEffect('him_smoke_orig');
				
				theGame.GetEntitiesByTag('transference_body_trails_effects_spells', ents_destroy );
				for( i=0; i<ents_destroy.Size(); i+=1 )
				{
					ents_destroy[i].RemoveTag('transference_body_trails_effects_spells');
					ents_destroy[i].StopAllEffectsAfter(2);
					ents_destroy[i].BreakAttachment();
					ents_destroy[i].DestroyAfter(8);
				}
				
				parent.harbinger_finished = true;
				parent.LockEntryFunction(false);
				Sleep ( 1 / thePlayer.GetAnimationTimeMultiplier() );
			}
		}
		parent.LockEntryFunction(false);
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	private latent function spells_slide_to_enemies( enemy : CActor, last_enemy : bool )
	{
		var movementAdjustor			: CMovementAdjustor;
		var ticket 						: SMovementAdjustmentRequestTicket;
		var pos							: Vector;
		var sleep0, sleep1, slide		: float;
		
		//if ( last_enemy ) { enemy.PlayEffect('yrden_shock'); }
		
		pos = enemy.GetWorldPosition() + VecFromHeading( AngleNormalize180( thePlayer.GetHeading() - NodeToNodeAngleDistance( enemy, thePlayer ) ) );
		
		
		sleep0 = 0.1;
		sleep1 = 0.5;
		
		anim_name = anim_names[ RandRange( anim_names.Size(), 1 ) ];
		parent.sett.blendIn = 0.3f;
		parent.sett.blendOut = 0.5f;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( anim_name, 'PLAYER_SLOT', parent.sett );
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		
		movementAdjustor.CancelAll();
		ticket = movementAdjustor.CreateNewRequest( 'spells_slide_to_enemies' );
		movementAdjustor.MaxRotationAdjustmentSpeed(ticket, 1000000.f);
		movementAdjustor.AdjustmentDuration(ticket, 0.2 / thePlayer.GetAnimationTimeMultiplier()  );
		movementAdjustor.RotateTowards(ticket,enemy);
		
		Sleep( sleep0 / thePlayer.GetAnimationTimeMultiplier() );	
		
		thePlayer.SoundEvent("monster_dettlaff_vampire_movement_whoosh_med");
		movementAdjustor.CancelAll();
		ticket = movementAdjustor.CreateNewRequest( 'spells_slide_to_enemies' );
		movementAdjustor.MaxRotationAdjustmentSpeed(ticket, 1000000.f);
		movementAdjustor.AdjustmentDuration(ticket, 0.15 / thePlayer.GetAnimationTimeMultiplier() );
		//movementAdjustor.AdjustLocationVertically( ticket, true );
		movementAdjustor.SlideTowards(ticket, enemy, 1.f );
		movementAdjustor.RotateTowards(ticket,enemy);
		
		Sleep( sleep1 * 0.5  / thePlayer.GetAnimationTimeMultiplier() );	
		
		deal_damage_harbinger( enemy );
		
		Sleep( sleep1 * 0.5 / thePlayer.GetAnimationTimeMultiplier() );	
	}
	
	private function deal_damage_harbinger( target : CActor )
	{
		var disable_force_dis	: bool;
		var wound 				: name;
		var temp 				: CR4Player;
		var effect				: CEntity;
		var attAction 			: W3Action_Attack;
		var animData			: CPreAttackEventData;
	
		animData = GetMagicVigil().tempPreAttackAnimData;
	
		position = target.GetBoneWorldPosition( spells_get_pelvis_name( target ) );		
		rotation = thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetCurrentlyHeldSword()).GetWorldRotation();
		
		effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, position, rotation );
		effect.PlayEffect('assassin_slash_aard');
		effect.DestroyAfter(3);
		
		target.AddAbility( 'DisableFinishers', true );
		thePlayer.AddAbility( 'ForceDismemberment' );
		
		attAction = new W3Action_Attack in theGame.damageMgr;
		attAction.Init( (CGameplayEntity)thePlayer, target, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
		theGame.params.ATTACK_NAME_LIGHT, thePlayer.GetName(), EHRT_Light, false, false, theGame.params.ATTACK_NAME_LIGHT, animData.swingType, animData.swingDir, true, false, false, false,,,,,);
		
		attAction.SetSoundAttackType( 'wpn_slice' );
		
		theGame.damageMgr.ProcessAction( attAction );	

		/*
		if( !target.IsAlive() )
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Killed" + "</font>"  );
		}
		
		if ( ( (CNewNPC)actor).IsShielded( NULL ) )
		{
			( (CNewNPC)actor).ProcessShieldDestruction();
		}
		*/

		delete attAction;
		
		target.RemoveAbility( 'DisableFinishers' );
		thePlayer.RemoveAbility( 'ForceDismemberment' );
	}
	
	private function gather_anims_harbinger()
	{
		anim_names.Clear();
		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_1_lp_40ms' );		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_1_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_2_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_2_rp_40ms' );		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_3_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_3_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_4_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_4_rp_40ms' );		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_5_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_5_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_6_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_6_rp_40ms' );		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_7_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_7_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_8_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_9_lp_40ms' );		
	}
	
	
	private entry function space_distort_spell_start()
	{
		if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) && parent.actor.GetDistanceFromGround( 1.5 ) < 1.f )
		{
			GetMagicVigil().set_is_in_tel_spell( true );
		
			set_player_invulnerable__teleport_spells();
		
			actorlock_orig = thePlayer.IsActorLockedToTarget();
			
			/*
			if ( !actorlock_orig )
			{
				thePlayer.LockActorToTarget(true, true);
			}
			*/
			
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
			
			parent.AddTimer('space_distort_spell_end2', 0.8 );
			parent.AddTimer('teleport_spells_remove_timescales', 0.8 );
		
			main_effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().Transference.transference_spell, false, thePlayer );
			main_effect.PlayEffect('smoke');
			main_effect.StopEffect('smoke');
			main_effect.SoundEvent("magic_yennefer_q310_spell_01");
			main_effect.DestroyAfter(5);
			
			create_transference_body_trails( 1 );
			
			
			camerastat = (CStaticCamera)theGame.CreateEntity( getQSSpawner().Transference.camera_cust, theCamera.GetCameraPosition() - theCamera.GetCameraForward()*4, theCamera.GetCameraRotation() );
			camerastat.deactivationDuration = 0.2;
			camerastat.activationDuration = 0.2;
			camerastat.fadeStartDuration = 0.2;
			camerastat.fadeEndDuration = 0.2;
			camerastat.AddTag('stat_cam_test_spell');
			camerastat.Run();
			camerastat.DestroyAfter(2);
			
			theGame.SetTimeScale(0.4, theGame.GetTimescaleSource(ETS_ThrowingAim), theGame.GetTimescalePriority(ETS_ThrowingAim) );
			
			parent.AddTimer('space_distort_spell_end', 0.2 );
		}
		else
		{
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	
	private function set_player_invulnerable__teleport_spells()
	{
		thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
		thePlayer.SetCanPlayHitAnim(false);
		thePlayer.AddBuffImmunity_AllNegative('god_spells_teleport', true);
		//thePlayer.EnableCharacterCollisions(false);
	}
	private function create_transference_body_trails( stoptime : float )	
	{
		var bonenames			: array< name >;

		bonenames.Clear();
		bonenames.PushBack( 'head' );	
		bonenames.PushBack( 'l_foot' );	
		bonenames.PushBack( 'r_foot' );	
		bonenames.PushBack( 'r_bicep2' );	
		bonenames.PushBack( 'l_bicep2' );	
		bonenames.PushBack( 'r_forearm' );	
		bonenames.PushBack( 'l_forearm' );	
		bonenames.PushBack( 'r_kneeRoll' );	
		bonenames.PushBack( 'l_kneeRoll' );	
		
		for( i = 0; i < bonenames.Size(); i += 1 )
		{
			effect_entity = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().Transference.transference_spell, bonenames[i], true, thePlayer );
			effect_entity.PlayEffect('trails');
			effect_entity.StopAllEffectsAfter( stoptime );
			effect_entity.DestroyAfter( stoptime + 4 );
		}
	}
	
	private function cast_spells_transference()
	{
		var t  					: float;
		var portal				: CEntity;
	
		if ( parent.spell_name == 'transference_spell' )
		{
		
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
			{
				targetPosition = parent.actor.GetWorldPosition();
				targetRotation = parent.actor.GetWorldRotation();
				targetRotation.Yaw = RandRangeF( 180.0, -180.0 );
				castDir = thePlayer.GetHeadingVector();
				
				
				if ( VecDistance(thePlayer.GetWorldPosition(), parent.actor.GetWorldPosition()) <= 5 )
				{
					portal = theGame.CreateEntity( getQSSpawner().Transference.spells_portal, targetPosition );
					portal.PlayEffect('teleport');
					portal.StopAllEffects();
					portal.DestroyAfter( 0.5 );
					
					distance = 13;
					
					for ( t = distance; t > 1; t -= 0.2 )
					{
						teleportPosition = TraceFloor( thePlayer.GetWorldPosition() + castDir * t );
						
						if ( theGame.GetWorld().NavigationFindSafeSpot( teleportPosition, 1, 1, position ) )
						{
							if ( TestLineOfSight_spells( position ) )
							{
								parent.actor.TeleportWithRotation( position, targetRotation);
								portal = theGame.CreateEntity( getQSSpawner().Transference.spells_portal, position );
								portal.PlayEffect('teleport');
								portal.StopAllEffects();
								portal.DestroyAfter( 1 );
								break;
							}
						}
					}
				}
				else
				{
					distance = 5;
					
					portal = theGame.CreateEntity( getQSSpawner().Transference.spells_portal, targetPosition );
					portal.PlayEffect('teleport');
					portal.StopAllEffects();
					portal.DestroyAfter( 1 );
					
					for ( t = 2; t <= distance; t += 0.2 )
					{
						teleportPosition = TraceFloor( thePlayer.GetWorldPosition() + castDir * t );
						
						if ( theGame.GetWorld().NavigationFindSafeSpot( teleportPosition, 1, 1, position ) )
						{
							if ( TestLineOfSight_spells( position ) )
							{
								parent.actor.TeleportWithRotation( position, targetRotation);
								portal = theGame.CreateEntity( getQSSpawner().Transference.spells_portal, position );
								portal.PlayEffect('teleport');
								portal.StopAllEffects();
								portal.DestroyAfter( 0.5 );
								break;
							}
						}
					}
				}
				
				damage_action = new W3DamageAction in this;
				damage_action.Initialize(thePlayer,parent.actor,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
				damage_action.SetProcessBuffsIfNoDamage(true);
				damage_action.AddEffectInfo( EET_Stagger ); 
				
				theGame.damageMgr.ProcessAction( damage_action );
				delete damage_action;
				
				Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
			}
		}
	}
	
	private entry function cast_spells_teleportation_spell()
	{
		var teleport		: SpellsTransferenceVortex;
	
		if ( parent.spell_name == 'teleportation_spell' )
		{
			theGame.GetEntityByTag( 'transference_teleportation' ).Destroy();
			teleport = NULL;
			
			teleport = (SpellsTransferenceVortex)theGame.CreateEntity( getQSSpawner().Transference.transference_vortex, 
			TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*3 ) + Vector( 0, 0, 1.5 ), thePlayer.GetWorldRotation() );
			teleport.AddTag('transference_teleportation');
			teleport.DestroyAfter( 120 );
			
			theGame.RequestAutoSave( "fast travel", true ); 
			
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}


statemachine class SpellsTransferenceVortex extends CGameplayEntity
{
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		GotoState('spells_transference_teleport_state');
	}
}

state spells_transference_teleport_state in SpellsTransferenceVortex
{
	var mapManager 			: CCommonMapManager;
	var area				: int;
	var type				: int;
	var destWorldPath		: string;
	var id					: int;
	var currWorld			: CWorld;
	var initData 			: W3MapInitData;
	var rootMenu			: CR4Menu;
	var position			: Vector;
	var active 			: bool;

	event OnEnterState( prevStateName : name )
	{
		active = true;
	
		if ( !theSound.SoundIsBankLoaded("monster_wraith.bnk") )
		{
			theSound.SoundLoadBank( "monster_wraith.bnk", true );
		}
	}
	
	event OnAreaEnter( area : CTriggerAreaComponent, activator : CComponent )
	{
		if( activator.GetEntity() == thePlayer && active )
		{
			active = false;
			process_transference_teleportation();
		}
	}
	
	private entry function process_transference_teleportation()
	{
		thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(false);
		
		initData = new W3MapInitData in parent;
		initData.SetUsedFastTravelEntity( parent );
		initData.ignoreSaveSystem = true;
		initData.setDefaultState('FastTravel');

		theGame.RequestMenuWithBackground( 'MapMenu', 'CommonMenu', initData );
		
		theGame.GetGuiManager().ShowNotification( GetLocStringByKeyExt( "spells_teleportation_map_tooltip" ), 10000 );
		
		Sleep(0.5);
		
		if ( VecDistance2D(thePlayer.GetWorldPosition(), parent.GetWorldPosition() ) > 5 )
		{
			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion( true );
			parent.Destroy();
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "was_fastTraveled" + "</font>"  );
		}
		else
		{
			process_transference_teleportation_to_pin();
		}
	}
	
	private entry function process_transference_teleportation_to_pin()
	{
		mapManager = theGame.GetCommonMapManager();
		mapManager.GetIdOfFirstUser1MapPin( id );
		currWorld = theGame.GetWorld();
		if ( mapManager.GetUserMapPinByIndex( mapManager.GetUserMapPinIndexById( id ), id, area, position.X, position.Y, type ) )
		{
			destWorldPath = mapManager.GetWorldPathFromAreaType( area );
			if (destWorldPath == "" || destWorldPath == currWorld.GetPath() )
			{
				thePlayer.GetRootAnimatedComponent().FreezePoseFadeIn( 0.1 / thePlayer.GetAnimationTimeMultiplier() );
				thePlayer.PlayEffect('transference_disappear');
				set_player_invulnerable_transference_teleport_spell( true );
				thePlayer.BlockAllActions( 'transference_teleport_spell_block', true );
				Sleep(1);
				thePlayer.SetVisibility( false );
				
				currWorld.NavigationComputeZ( position, -500.f, 500.f, position.Z );
				currWorld.NavigationFindSafeSpot( position, 0.5f, 200.f, position );
			
				thePlayer.Teleport( position );
				
				while( !currWorld.NavigationComputeZ( position, -1000.f, 1000.f, position.Z ) )
				{
					Sleep( 0.1 );
				}
				
				/*
				if ( !thePlayer.IsInWaterTrigger() )
				{
					while( !currWorld.NavigationFindSafeSpot( position, 2.0f, 200.f, position ) )
					{
						//theGame.witcherLog.AddMessage("<font size=\"40\">" + "NO SAFE SPOT " + "</font>"  );
						Sleep( 0.1 );
					}
				}
				*/
				thePlayer.Teleport( position );
				//Sleep( 0.1 );
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "NavigationComputeZ " + "</font>"  );
				
				if ( !currWorld.NavigationFindSafeSpot( position, 2.0f, 20.f, position ) )
				{
					//theGame.witcherLog.AddMessage("<font size=\"40\">" + "NO SAFE SPOT " + "</font>"  );
					/*if ( currWorld.NavigationFindSafeSpot( position, 2.0f, 200.f, position ) )
					{
						//theGame.witcherLog.AddMessage("<font size=\"40\">" + "SAFE SPOT 200 FOUND " + "</font>"  );
						Sleep( 0.1 );
					}
					else */
					if ( thePlayer.IsInWaterTrigger() )
					{
						//theGame.witcherLog.AddMessage("<font size=\"40\">" + "IS IN WATER " + "</font>"  );
						position.Z = currWorld.GetWaterLevel( position );
						//Sleep( 0.1 );
					}
					else
					{
						position = parent.GetWorldPosition();
					
						theGame.GetGuiManager().ShowNotification( GetLocStringByKeyExt( "spells_teleportation_tooltip_back" ), 5000 );
					}
				}
				else
				{
					//theGame.witcherLog.AddMessage("<font size=\"40\">" + "SAFE SPOT FOUND" + "</font>"  );
				}
				
				
				thePlayer.Teleport( position );
				Sleep( 1 );
				
				thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
				thePlayer.GetRootAnimatedComponent().UnfreezePoseFadeOut( 1 );
				thePlayer.BlockAllActions( 'transference_teleport_spell_block', false );
				set_player_invulnerable_transference_teleport_spell( false );
				thePlayer.SetVisibility( true );
				thePlayer.PlayEffect('transference_appear');
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "TELEPORTED " + "</font>"  );
				thePlayer.SoundEvent('monster_wraith_VFX_disappear');
				Sleep( 1 );
				thePlayer.DestroyEffect('transference_appear');
				thePlayer.DestroyEffect('transference_disappear');
				parent.DestroyAfter(1);
			}
			else
			{
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "WRONG MAP PIN " + "</font>"  );
				theGame.GetGuiManager().ShowNotification( GetLocStringByKeyExt( "spells_teleportation_tooltip_wrong" ), 5000 );
				parent.DestroyAfter(1);
			}
		}
		else
		{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Use signposts for teleporting to other regions  " + "</font>"  );
			//thePlayer.TeleportWithRotation( parent.GetWorldPosition() - parent.GetWorldForward()*3, thePlayer.GetWorldRotation() );
			//theGame.GetGuiManager().ShowNotification( "Use signposts for teleporting to other regions", 5000 );
			theGame.GetGuiManager().ShowNotification( GetLocStringByKeyExt( "spells_teleportation_tooltip_wrong" ), 5000 );
			parent.DestroyAfter(1);
		}
		
		thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
	}
	
	private function set_player_invulnerable_transference_teleport_spell( val : bool )
	{
		if ( val )
		{
			thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
			thePlayer.SetCanPlayHitAnim(false);
			thePlayer.AddBuffImmunity_AllNegative('transference_teleport_spell', true);
		}
		else
		{
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('transference_teleport_spell');
		}
	}
}


